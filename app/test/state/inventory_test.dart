import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/state/providers.dart';

void main() {
  late ProviderContainer c;
  late InMemoryStore store;
  InventoryNotifier inv() => c.read(inventoryProvider.notifier);
  List<Batch> batches() => c.read(inventoryProvider);

  setUp(() {
    store = InMemoryStore();
    c = ProviderContainer(
      overrides: [appStoreProvider.overrideWithValue(store)],
    );
    c.read(persistenceProvider);
  });
  tearDown(() => c.dispose());

  test('Start mit gespeichertem Zustand', () {
    final pre = ProviderContainer(
      overrides: [
        initialStateProvider.overrideWithValue(
          const PersistedState(
            onboarded: true,
            household: Household(adults: 3),
            batches: [Batch(id: 'x', itemId: 'candles', quantity: 4)],
          ),
        ),
      ],
    );
    addTearDown(pre.dispose);
    expect(pre.read(onboardedProvider), isTrue);
    expect(pre.read(householdProvider).adults, 3);
    expect(pre.read(inventoryProvider).single.quantity, 4);
  });

  test('addBatch legt Charge mit MHD und Lagerort an, trimmt Text', () {
    inv().addBatch(
      'water_bottle_1_5',
      6,
      bestBefore: DateTime(2027),
      location: '  Keller ',
    );
    expect(batches().single.location, 'Keller');
    inv().addBatch('water_bottle_1_5', 2, location: '   ');
    expect(batches().last.location, isNull);
    inv().addBatch('water_bottle_1_5', 0);
    expect(batches(), hasLength(2), reason: 'Menge 0 wird ignoriert');
  });

  test('updateBatch ersetzt, Menge 0 entfernt', () {
    inv().addBatch('candles', 5);
    final b = batches().single;
    inv().updateBatch(b.copyWith(quantity: 7));
    expect(batches().single.quantity, 7);
    inv().updateBatch(b.copyWith(quantity: 0));
    expect(batches(), isEmpty);
  });

  test('withoutBestBefore / withoutLocation löschen nur ihr Feld', () {
    final b = Batch(
      id: 'a',
      itemId: 'x',
      quantity: 1,
      bestBefore: DateTime(2027),
      location: 'Keller',
    );
    expect(b.withoutBestBefore().bestBefore, isNull);
    expect(b.withoutBestBefore().location, 'Keller');
    expect(b.withoutLocation().location, isNull);
    expect(b.withoutLocation().bestBefore, DateTime(2027));
  });

  test('adjust(-) zieht zuerst von der früher ablaufenden Charge ab', () {
    inv().addBatch('stew_800', 2, bestBefore: DateTime(2028));
    inv().addBatch('stew_800', 2, bestBefore: DateTime(2027));
    inv().adjust('stew_800', -3);
    expect(batches().single.bestBefore, DateTime(2028));
    expect(batches().single.quantity, 1);
  });

  test('adjust(+) landet nie in einer Charge mit MHD', () {
    inv().addBatch('stew_800', 2, bestBefore: DateTime(2020));
    inv().adjust('stew_800', 1);
    expect(batches(), hasLength(2));
    expect(batches().last.bestBefore, isNull);
  });

  test('jede Änderung wird gespeichert, der letzte Stand gewinnt', () async {
    inv().addBatch('candles', 1);
    inv().adjust('candles', 1);
    c.read(householdProvider.notifier).update((h) => h.copyWith(adults: 4));
    c.read(onboardedProvider.notifier).complete();
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(store.saves, 4);
    expect(store.state.batches.single.quantity, 2);
    expect(store.state.household.adults, 4);
    expect(store.state.onboarded, isTrue);
  });

  test('Änderungen bekommen einen Zeitstempel für den Familien-Sync', () {
    var now = DateTime(2026, 12, 3, 10);
    final t = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(t.dispose);
    final n = t.read(inventoryProvider.notifier);
    n.addBatch('candles', 2);
    expect(t.read(inventoryProvider).single.updatedAt, now);

    now = DateTime(2026, 12, 4, 8);
    n.adjust('candles', -1);
    expect(t.read(inventoryProvider).single.updatedAt, now);

    now = DateTime(2026, 12, 5, 8);
    final b = t.read(inventoryProvider).single;
    n.updateBatch(b.copyWith(location: 'Keller'));
    expect(t.read(inventoryProvider).single.updatedAt, now);
    expect(
      Batch.tryFromJson(t.read(inventoryProvider).single.toJson())!.updatedAt,
      now,
    );
  });
}
