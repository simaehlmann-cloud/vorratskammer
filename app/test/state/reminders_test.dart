import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/reminders/reminder_planner.dart';
import 'package:vorratskammer/state/providers.dart';

import '../fakes/fake_scheduler.dart';
import '../helpers.dart';

void main() {
  final appData = loadTestAppData();
  final now = DateTime(2026, 12, 3, 12);

  ProviderContainer make(FakeScheduler s, {bool enabled = false}) {
    final c = ProviderContainer(
      overrides: [
        appDataProvider.overrideWithValue(AsyncValue.data(appData)),
        clockProvider.overrideWithValue(() => now),
        reminderSchedulerProvider.overrideWithValue(s),
        initialStateProvider.overrideWithValue(
          PersistedState(remindersEnabled: enabled),
        ),
      ],
    );
    addTearDown(c.dispose);
    c.read(reminderSyncProvider);
    return c;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('ausgeschaltet beim Start: Plattform wird nicht angefasst', () async {
    final s = FakeScheduler();
    final c = make(s);
    c.read(inventoryProvider.notifier).addBatch('pasta_500', 1);
    await settle();
    expect(s.calls, isEmpty);
  });

  test('eingeschaltet: plant beim Start und bei Änderungen neu', () async {
    final s = FakeScheduler();
    final c = make(s, enabled: true);
    await settle();
    expect(s.calls.single.single.kind, ReminderKind.checkup);

    final inv = c.read(inventoryProvider.notifier);
    inv.addBatch('pasta_500', 1);
    final id = c.read(inventoryProvider).single.id;
    inv.updateBatch(
      c
          .read(inventoryProvider)
          .single
          .copyWith(bestBefore: DateTime(2027, 2, 15)),
    );
    await settle();
    expect(s.calls.last.length, 3);

    // Menge ändern ohne Auswirkung auf die Termine: kein neues Planen.
    final before = s.calls.length;
    inv.adjust('pasta_500', 1);
    await settle();
    expect(s.calls.length, before);
    expect(c.read(inventoryProvider).any((b) => b.id == id), isTrue);
  });

  test('ausschalten löscht alle geplanten Erinnerungen', () async {
    final s = FakeScheduler();
    final c = make(s, enabled: true);
    await settle();
    c.read(remindersEnabledProvider.notifier).set(false);
    await settle();
    expect(s.calls.last, isEmpty);
  });

  test('Einstellung wird gespeichert', () async {
    final store = InMemoryStore();
    final c = ProviderContainer(
      overrides: [appStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    c.read(persistenceProvider);
    c.read(remindersEnabledProvider.notifier).set(true);
    await settle();
    final loaded = await store.load();
    expect(loaded.remindersEnabled, isTrue);
    expect(
      PersistedState.fromJson(
        const PersistedState(remindersEnabled: true).toJson(),
      ).remindersEnabled,
      isTrue,
    );
    expect(PersistedState.fromJson(const {}).remindersEnabled, isFalse);
  });

  test('Batch ohne Änderung an MHD bleibt Batch', () {
    // Sicherstellen, dass copyWith das MHD setzt (Grundlage oben).
    const b = Batch(id: 'a', itemId: 'pasta_500', quantity: 1);
    expect(b.copyWith(bestBefore: DateTime(2027)).bestBefore, DateTime(2027));
  });
}
