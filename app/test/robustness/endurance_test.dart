import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/data/open_food_facts/off_client.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/data/purchase/pro_store.dart';
import 'package:vorratskammer/data/sync/vorrat_file.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/unit_options.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/features/custom_items/custom_item_screen.dart';
import 'package:vorratskammer/features/gaps/gaps_card.dart';
import 'package:vorratskammer/features/kitchen/kitchen_screen.dart';
import 'package:vorratskammer/features/medicine/medicine_cabinet_screen.dart';
import 'package:vorratskammer/features/outdoor/outdoor_screen.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/state/providers.dart';

import '../fakes/fake_pro_store.dart';
import '../fakes/fake_scheduler.dart';
import '../fakes/fake_sync_io.dart';
import '../helpers.dart';

/// Tausende zufällige Handlungen. Die Startzahlen sind fest, ein Fehler
/// lässt sich also genau wiederholen. Länger laufen lassen:
/// `flutter test --dart-define=MONKEY_STEPS=2000 --dart-define=MONKEY_SEEDS=9 …`
const _steps = int.fromEnvironment('MONKEY_STEPS', defaultValue: 150);
const _seeds = int.fromEnvironment('MONKEY_SEEDS', defaultValue: 2);

void main() {
  final data = loadTestAppData();
  final now = DateTime(2026, 12, 3, 12);

  test('5000 zufällige Änderungen halten den Bestand stimmig', () async {
    final random = Random(7);
    final store = InMemoryStore();
    final c = ProviderContainer(
      overrides: [
        appStoreProvider.overrideWithValue(store),
        appDataProvider.overrideWithValue(AsyncValue.data(data)),
        clockProvider.overrideWithValue(() => now),
        reminderSchedulerProvider.overrideWithValue(FakeScheduler()),
      ],
    );
    addTearDown(c.dispose);
    c
      ..read(persistenceProvider)
      ..read(reminderSyncProvider);
    final inv = c.read(inventoryProvider.notifier);
    final home = c.read(householdProvider.notifier);
    final ids = [for (final i in data.catalog.items) i.id];
    T pick<T>(List<T> list) => list[random.nextInt(list.length)];

    for (var step = 0; step < 5000; step++) {
      final id = pick(ids);
      final batches = c.read(inventoryProvider);
      switch (random.nextInt(9)) {
        case 0 || 1:
          inv.addBatch(
            id,
            random.nextInt(200) / 10,
            bestBefore: random.nextBool()
                ? DateTime(2026, 6, random.nextInt(2000))
                : null,
          );
        case 2 || 3:
          final before = quantityOf(batches, id);
          final delta = (random.nextInt(200) - 100) / 10;
          inv.adjust(id, delta);
          expect(
            quantityOf(c.read(inventoryProvider), id),
            closeTo(max(0, before + delta), 1e-6),
          );
        case 4:
          inv.setTotal(id, random.nextInt(50) / 2);
        case 5:
          if (batches.isNotEmpty) {
            inv.updateBatch(
              pick(batches).copyWith(quantity: random.nextInt(9).toDouble()),
            );
          }
        case 6:
          if (batches.isNotEmpty) inv.removeBatch(pick(batches).id);
        case 7:
          home.update(
            (h) => h.copyWith(
              adults: 1 + random.nextInt(20),
              children: random.nextInt(20),
              babies: random.nextInt(20),
              targetDays: pick([3, 10, 14, 28]),
            ),
          );
        case 8:
          final unit = pick(unitOptions.keys.toList());
          final h = c.read(householdProvider);
          final from = unitOptionFor(unit, h.unitChoices[unit])!;
          final to = pick(unitOptions[unit]!);
          inv.convert(unit, (q) => convertUnit(q, from, to));
          home.update(
            (h) => h.copyWith(unitChoices: {...h.unitChoices, unit: to.id}),
          );
      }
      final after = c.read(inventoryProvider);
      expect(after.every((b) => b.quantity > 0), isTrue);
      expect(after.map((b) => b.id).toSet(), hasLength(after.length));
      c.read(scenarioProvider.notifier).select(pick(Scenario.values));
      final r = c.read(supplyResultProvider)!;
      expect(r.daysCovered, greaterThanOrEqualTo(0));
      expect(r.waterMissing, greaterThanOrEqualTo(0));
      expect(r.kcalMissing, greaterThanOrEqualTo(0));
      c.read(gapsProvider);
    }
    await pumpEventQueue();
    List<Object> rows(List<Batch> l) => [for (final b in l) b.toJson()];
    expect(rows(store.state.batches), rows(c.read(inventoryProvider)));

    // Datei hin und zurück ändert nichts.
    final file = VorratFile.decode(
      c.read(syncControllerProvider).snapshot().encode(),
    );
    final merged = c.read(syncControllerProvider).apply(file, ImportMode.merge);
    expect((merged.added, merged.updated), (0, 0));
  });

  for (final pro in [true, false]) {
    for (var seed = 1; seed <= _seeds; seed++) {
      testWidgets(
        '$_steps zufällige Tipps, ${pro ? 'Vollversion' : 'gratis'}, Lauf $seed',
        (tester) async {
          await _monkey(tester, pro: pro, seed: seed);
        },
        timeout: const Timeout(Duration(minutes: 20)),
      );
    }
  }
}

Future<void> _monkey(
  WidgetTester tester, {
  required bool pro,
  required int seed,
}) async {
  final random = Random(seed);
  tester.view
    ..physicalSize = const Size(393, 852)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = loadTestAppData();
  final english = loadTestAppData(language: 'en');
  final c = ProviderContainer(
    overrides: [
      deviceLanguageProvider.overrideWithValue(AppLanguage.de),
      appDataProvider.overrideWith(
        (ref) => ref.watch(languageProvider) == AppLanguage.de ? data : english,
      ),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 3, 12)),
      reminderSchedulerProvider.overrideWithValue(FakeScheduler()),
      // Kauf wird immer abgebrochen: Es darf sich nichts freischalten.
      proStoreProvider.overrideWithValue(
        FakeProStore(result: const ProCanceled()),
      ),
      syncIoProvider.overrideWithValue(FakeSyncIo()),
      offClientProvider.overrideWithValue(
        OffClient(MockClient((_) async => http.Response('{}', 200))),
      ),
      initialStateProvider.overrideWithValue(
        const PersistedState(
          onboarded: true,
          household: Household(adults: 2, children: 1),
        ),
      ),
    ],
  );
  addTearDown(c.dispose);
  c.read(proProvider.notifier).set(pro);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const VorratskammerApp()),
  );
  await tester.pump(const Duration(seconds: 1));
  final nav = tester.state<NavigatorState>(find.byType(Navigator).first);

  final trail = <String>[];
  final seen = <Type>{};
  for (var step = 0; step < _steps; step++) {
    final at = Offset(
      random.nextDouble() * 393,
      // Unten ist mehr los: Blätter und Listen.
      40 + random.nextDouble() * 800,
    );
    switch (random.nextInt(10)) {
      case 0:
        trail.add('zurück');
        await nav.maybePop();
      case 1 || 2:
        trail.add('wischen $at');
        await tester.dragFrom(at, Offset(0, random.nextDouble() * 800 - 500));
      default:
        // Meist ein echtes Ziel statt ins Leere.
        final targets = find
            .byWidgetPredicate(
              (w) =>
                  w is InkResponse && w.onTap != null ||
                  w is GestureDetector && w.onTap != null,
            )
            .hitTestable()
            .evaluate()
            .toList();
        if (targets.isEmpty || random.nextInt(5) == 0) {
          trail.add('tippen $at');
          await tester.tapAt(at);
        } else {
          final e = targets[random.nextInt(targets.length)];
          final box = e.renderObject! as RenderBox;
          final center = box.localToGlobal(box.size.center(Offset.zero));
          trail.add('tippen ${e.widget.runtimeType} $center');
          await tester.tapAt(center);
        }
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final error = tester.takeException();
    if (_steps > 1000) {
      seen.addAll([
        for (final w in tester.allWidgets)
          if ('${w.runtimeType}' case final n
              when n.endsWith('Screen') ||
                  n.endsWith('Sheet') ||
                  n.endsWith('Editor') ||
                  n.endsWith('Page'))
            w.runtimeType,
      ]);
    }
    expect(
      error,
      isNull,
      reason: 'Schritt $step: ${trail.reversed.take(8).join(' ← ')}',
    );
    if (!pro) {
      for (final locked in [
        KitchenScreen,
        OutdoorScreen,
        MedicineCabinetScreen,
        CustomItemScreen,
      ]) {
        expect(
          find.byType(locked, skipOffstage: false),
          findsNothing,
          reason: 'gesperrt: ${trail.reversed.take(8).join(' ← ')}',
        );
      }
      expect(c.read(scenarioProvider), Scenario.standard);
      expect(c.read(proProvider), isFalse);
    }
  }
  if (seen.isNotEmpty) debugPrint('Besucht: $seen');
  // Offene Timer (Hinweise, Übungen) auslaufen lassen.
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(minutes: 1));
}
