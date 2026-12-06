import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/state/providers.dart';

import '../helpers.dart';

void main() {
  final appData = loadTestAppData();

  ProviderContainer make({bool pro = true, InMemoryStore? store}) {
    final c = ProviderContainer(
      overrides: [
        appDataProvider.overrideWithValue(AsyncValue.data(appData)),
        if (store != null) appStoreProvider.overrideWithValue(store),
      ],
    );
    c.read(proProvider.notifier).set(pro);
    addTearDown(c.dispose);
    return c;
  }

  const custom = CatalogItem(
    id: 'custom_4001234567890',
    category: Category.food,
    name: 'Linseneintopf',
    unit: 'Dose',
    unitPlural: 'Dosen',
    kcal: 520,
    isCustom: true,
    barcode: '4001234567890',
  );

  group('Pro', () {
    test('ohne Vollversion ist nur der Normalfall frei', () {
      final c = make(pro: false);
      final n = c.read(scenarioProvider.notifier);
      for (final s in Scenario.values.where((s) => s != Scenario.standard)) {
        expect(s.pro, isTrue, reason: s.name);
        expect(n.select(s), isFalse, reason: s.name);
        expect(c.read(scenarioProvider), Scenario.standard);
      }
      expect(n.select(Scenario.standard), isTrue);
    });

    test('fällt Pro weg, springt ein Pro-Szenario auf Standard', () {
      final c = make();
      c.read(scenarioProvider.notifier).select(Scenario.evacuation);
      expect(c.read(scenarioProvider), Scenario.evacuation);
      c.read(proProvider.notifier).set(false);
      expect(c.read(scenarioProvider), Scenario.standard);
    });

    test('der Normalfall bleibt erhalten, wenn Pro wechselt', () {
      final c = make();
      c.read(scenarioProvider.notifier).select(Scenario.standard);
      c.read(proProvider.notifier).set(false);
      expect(c.read(scenarioProvider), Scenario.standard);
    });
  });

  group('Eigene Artikel', () {
    test('landen im Katalog und zählen in der Berechnung', () {
      final c = make();
      c.read(customItemsProvider.notifier).add(custom);
      expect(c.read(catalogProvider)!['custom_4001234567890'], isNotNull);
      c.read(inventoryProvider.notifier).addBatch(custom.id, 5);
      expect(c.read(supplyResultProvider)!.kcalAvailable, 2600);
    });

    test('können keinen Katalogartikel überschreiben', () {
      final c = make();
      c
          .read(customItemsProvider.notifier)
          .add(
            const CatalogItem(
              id: 'pasta_500',
              category: Category.food,
              name: 'Fake',
              unit: 'x',
              kcal: 1,
            ),
          );
      expect(c.read(catalogProvider)!['pasta_500']!.name, 'Nudeln 500 g');
    });

    test('Löschen entfernt auch die Chargen', () {
      final c = make();
      c.read(customItemsProvider.notifier).add(custom);
      c.read(inventoryProvider.notifier).addBatch(custom.id, 2);
      c.read(inventoryProvider.notifier).addBatch('candles', 2);
      c.read(customItemsProvider.notifier).remove(custom.id);
      expect(c.read(customItemsProvider), isEmpty);
      expect(c.read(inventoryProvider).single.itemId, 'candles');
    });

    test('werden gespeichert und überstehen die JSON-Rundreise', () async {
      final store = InMemoryStore();
      final c = make(store: store);
      c.read(persistenceProvider);
      c.read(customItemsProvider.notifier).add(custom);
      await Future<void>.delayed(Duration.zero);
      final back = SharedPrefsStore.decode(
        SharedPrefsStoreTestHook.encode(store.state),
      );
      final item = back.customItems.single;
      expect(item.name, 'Linseneintopf');
      expect(item.unitFor(2), 'Dosen');
      expect(item.kcal, 520);
      expect(item.isCustom, isTrue);
      expect(item.barcode, '4001234567890');
    });

    test('kaputte eigene Artikel werden beim Laden übersprungen', () {
      final s = PersistedState.fromJson({
        'customItems': [
          {'id': 'x', 'category': 'gibtsnicht', 'name': 'a', 'unit': 'b'},
          custom.toJson(),
          42,
        ],
      });
      expect(s.customItems.map((i) => i.id), [custom.id]);
    });
  });
}
