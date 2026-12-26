import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart' show CachingAssetBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/data/sync/vorrat_file.dart';
import 'package:vorratskammer/domain/calculation/supply_calculator.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/outdoor/firewood.dart';
import 'package:vorratskammer/domain/reminders/reminder_planner.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/features/export_pdf/pdf_documents.dart';
import 'package:vorratskammer/features/export_pdf/pdf_export.dart';
import 'package:vorratskammer/state/providers.dart';

import '../fakes/fake_scheduler.dart';
import '../helpers.dart';

/// Was mit dem Vorrat passiert, wenn etwas schiefgeht: abgebrochene
/// Schreibvorgänge, voller Speicher, beschädigte und fremde Dateien.
void main() {
  final data = loadTestAppData();
  const pasta = Batch(id: '1', itemId: 'pasta_500', quantity: 3);

  group('Sicherung', () {
    late SharedPreferencesAsync prefs;
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = SharedPreferencesAsync();
    });

    test('erster Start ist kein Problem', () async {
      final s = await SharedPrefsStore().load();
      expect(s.onboarded, isFalse);
      expect(s.problem, isNull);
    });

    test('Speicher nicht lesbar ist kein erster Start', () async {
      SharedPreferencesAsyncPlatform.instance = _UnreadablePrefs();
      final s = await SharedPrefsStore().load();
      expect(s.problem, LoadProblem.unreadable);
    });

    test('beschädigter Stand: Sicherung gilt, Rohdaten bleiben', () async {
      final store = SharedPrefsStore();
      await store.save(const PersistedState(onboarded: true, batches: [pasta]));
      expect((await store.load()).problem, isNull);

      final whole = (await prefs.getString(SharedPrefsStore.key))!;
      final cut = whole.substring(0, whole.length ~/ 2);
      await prefs.setString(SharedPrefsStore.key, cut);
      final s = await store.load();
      expect(s.problem, LoadProblem.restoredBackup);
      expect(s.onboarded, isTrue);
      expect(s.batches.single.quantity, 3);
      expect(await prefs.getString(SharedPrefsStore.brokenKey), cut);
    });

    test('Stand verschwunden: Sicherung gilt', () async {
      final store = SharedPrefsStore();
      await store.save(const PersistedState(onboarded: true, batches: [pasta]));
      await store.load();
      await prefs.remove(SharedPrefsStore.key);
      expect((await store.load()).batches, hasLength(1));
    });

    test('nichts lesbar: Hinweis statt Absturz', () async {
      await prefs.setString(SharedPrefsStore.key, '{"batches": [');
      expect((await SharedPrefsStore().load()).problem, LoadProblem.unreadable);
    });

    test('Kopien lassen sich löschen', () async {
      final store = SharedPrefsStore();
      await store.save(const PersistedState(onboarded: true));
      await store.load();
      await store.deleteBackups();
      expect(await prefs.getKeys(), {SharedPrefsStore.key});
    });
  });

  test('Speicher voll: Hinweis, erneuter Versuch sichert alles', () async {
    final store = _FullStore();
    final c = ProviderContainer(
      overrides: [appStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    c.read(persistenceProvider);
    c.read(inventoryProvider.notifier).addBatch('pasta_500', 2);
    await pumpEventQueue();
    expect(c.read(saveFailedProvider), isTrue);

    store.full = false;
    c.read(saveFailedProvider.notifier).retry();
    await pumpEventQueue();
    expect(c.read(saveFailedProvider), isFalse);
    expect(store.last!.batches.single.quantity, 2);
  });

  test('gescheiterte Erinnerungen werden nachgeholt', () async {
    final scheduler = _FailingOnce();
    final c = ProviderContainer(
      overrides: [
        appDataProvider.overrideWith((ref) => data),
        reminderSchedulerProvider.overrideWithValue(scheduler),
      ],
    );
    addTearDown(c.dispose);
    await c.read(appDataProvider.future);
    c.read(reminderSyncProvider);
    c.read(remindersEnabledProvider.notifier).set(true);
    await pumpEventQueue();
    expect(scheduler.calls, isEmpty);
    // Gleicher Plan, trotzdem ein neuer Versuch.
    c.read(inventoryProvider.notifier).replaceAll(const []);
    await pumpEventQueue();
    expect(scheduler.calls, hasLength(1));
  });

  test('beschädigte Daten: lesen, rechnen und speichern geht immer', () {
    final random = Random(1);
    final base = jsonDecode(
      jsonEncode(
        PersistedState(
          onboarded: true,
          household: const Household(unitChoices: {'fuel_canister': 'can20'}),
          batches: [
            for (var i = 0; i < 5; i++)
              Batch(
                id: '$i',
                itemId: 'pasta_500',
                quantity: i + 1,
                bestBefore: DateTime(2027),
                location: 'Keller',
                updatedAt: DateTime(2026),
              ),
          ],
          customItems: const [
            CatalogItem(
              id: 'custom_1',
              category: Category.food,
              name: 'X',
              unit: 'Stück',
              kcal: 100,
              isCustom: true,
            ),
          ],
        ).toJson(),
      ),
    );
    const junk = <Object?>[
      null, -1, 0, 1e308, 'x', true, <Object?>[], <String, Object?>{}, //
      1.5, 99999999999, 'custom_1',
    ];
    Object? mutate(Object? j) {
      if (random.nextInt(12) == 0) return junk[random.nextInt(junk.length)];
      return switch (j) {
        Map<String, dynamic>() => {
          for (final e in j.entries)
            if (random.nextInt(25) != 0) e.key: mutate(e.value),
        },
        List() => [for (final e in j) mutate(e)],
        _ => j,
      };
    }

    for (var i = 0; i < 5000; i++) {
      final s = SharedPrefsStore.decode(jsonEncode(mutate(base)));
      SharedPrefsStoreTestHook.encode(s);
      final r =
          SupplyCalculator(
            data.standard,
            data.catalog.withCustom(s.customItems),
          ).calculate(
            household: s.household,
            batches: s.batches,
            scenario: Scenario.blackout,
            today: DateTime(2026, 12, 3),
          );
      expect(r.daysCovered, greaterThanOrEqualTo(0));
    }
  });

  test('unendliche Mengen und doppelte IDs kommen nicht in den Vorrat', () {
    const raw =
        '{"onboarded":true,"batches":['
        '{"id":"a","itemId":"pasta_500","quantity":1e999},'
        '{"id":"b","itemId":"pasta_500","quantity":1},'
        '{"id":"b","itemId":"pasta_500","quantity":4}]}';
    final s = SharedPrefsStore.decode(raw);
    expect(s.batches.map((b) => (b.id, b.quantity)), [('b', 4)]);
    expect(() => SharedPrefsStoreTestHook.encode(s), returnsNormally);
  });

  group('Familien-Sync rechnet Einheiten um', () {
    Batch importOne(Batch b, Household theirs, Household ours) => applyImport(
      file: VorratFile(
        exportedAt: DateTime(2026),
        household: theirs,
        batches: [b],
        customItems: const [],
      ),
      mode: ImportMode.merge,
      household: ours,
      batches: const [],
      customItems: const [],
      isCatalogItem: (id) => data.catalog[id] != null,
    ).batches.single;

    test('2 Kanister à 20 l werden 40 Liter', () {
      final b = importOne(
        const Batch(id: 'k', itemId: 'fuel_canister', quantity: 2),
        const Household(unitChoices: {'fuel_canister': 'can20'}),
        const Household(),
      );
      expect(b.quantity, 40);
    });

    test('1 Cord Holz wird rund 3,6 Raummeter', () {
      final b = importOne(
        const Batch(id: 'h', itemId: firewoodId, quantity: 1),
        const Household(country: 'us'),
        const Household(),
      );
      expect(b.quantity, closeTo(3.6, 0.1));
    });
  });

  test('Bestandsliste mit 3000 Chargen und Sonderzeichen', () async {
    final batches = [
      for (var i = 0; i < 3000; i++)
        Batch(
          id: '$i',
          itemId: data.catalog.items.elementAt(i % 20).id,
          quantity: 1,
          location: 'Łódź – Keller’s „Regal“ €',
        ),
    ];
    final fonts = await loadPdfFonts(_DiskBundle());
    final warnings = <String>[];
    final pdf = await _capturePrints(
      warnings,
      () => PdfDocuments(
        standard: data.standard,
        catalog: data.catalog,
        household: const Household(),
        today: DateTime(2026, 12, 3),
        fonts: fonts,
        result: SupplyCalculator(data.standard, data.catalog).calculate(
          household: const Household(),
          batches: batches,
          scenario: Scenario.standard,
          today: DateTime(2026, 12, 3),
        ),
      ).inventoryList(batches),
    );
    expect(pdf.length, greaterThan(10000));
    expect(warnings, isEmpty, reason: 'Zeichen ohne Schrift werden Kästchen');
  });
}

Future<T> _capturePrints<T>(List<String> into, Future<T> Function() body) =>
    runZoned(
      body,
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => into.add(line),
      ),
    );

class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}

/// Jeder Lesezugriff scheitert (z. B. Gerät noch gesperrt).
base class _UnreadablePrefs extends InMemorySharedPreferencesAsync {
  _UnreadablePrefs() : super.empty();

  @override
  Future<String?> getString(String key, SharedPreferencesOptions options) =>
      throw StateError('gesperrt');
}

class _FullStore implements AppStore {
  bool full = true;
  PersistedState? last;

  @override
  Future<PersistedState> load() async => const PersistedState();

  @override
  Future<void> save(PersistedState state) async {
    if (full) throw const FileSystemException('No space left on device');
    last = state;
  }

  @override
  Future<void> deleteBackups() async {}
}

class _FailingOnce extends FakeScheduler {
  bool _failed = false;

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    if (!_failed) {
      _failed = true;
      throw Exception('Dienst nicht bereit');
    }
    return super.replaceAll(reminders);
  }
}
