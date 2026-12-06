import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/calculation/gaps.dart';
import 'package:vorratskammer/domain/calculation/shopping_text.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/domain/calculation/supply_calculator.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';

import '../helpers.dart';

void main() {
  final data = loadTestAppData();
  final calc = SupplyCalculator(data.standard, data.catalog);
  final today = DateTime(2026, 12, 3);

  List<Gap> gapsFor(List<Batch> batches, {Scenario s = Scenario.standard}) {
    final r = calc.calculate(
      household: const Household(adults: 1),
      batches: batches,
      scenario: s,
      today: today,
    );
    return computeGaps(
      result: r,
      scenario: s,
      catalog: data.catalog,
      batches: batches,
      today: today,
    );
  }

  test('leerer Vorrat: Wasser, Essen und jeder Ausstattungsartikel', () {
    final g = gapsFor(const []);
    expect(g.first.category, Category.water);
    expect(g.first.title, '20 l Wasser');
    expect(g.first.hint, 'z. B. 14 Flaschen à 1,5 l');
    expect(g[1].category, Category.food);
    expect(g[1].title, 'ca. 22.000 kcal Lebensmittel');
    // Kochstelle als ein Punkt, Ergänzungen nicht als Lücke.
    expect(g[2].title, startsWith('Kochstelle'));
    final equipment = data.catalog.items.where(
      (i) =>
          i.category != Category.water &&
          i.category != Category.food &&
          i.role == ItemRole.none &&
          !i.optional &&
          i.relevantIn(Scenario.standard),
    );
    expect(g.where((x) => x.itemId != null), hasLength(equipment.length));
    expect(g.any((x) => x.itemId == 'generator'), isFalse);
    expect(g.any((x) => x.itemId == 'stove'), isFalse);
  });

  test('Teilmenge: „noch N“, erfüllte Artikel fehlen in der Liste', () {
    final g = gapsFor(const [
      Batch(id: 'a', itemId: 'candles', quantity: 4),
      Batch(id: 'b', itemId: 'flashlight', quantity: 1),
    ]);
    expect(g.firstWhere((x) => x.itemId == 'candles').hint, 'noch 6 Stück');
    expect(g.where((x) => x.itemId == 'flashlight'), isEmpty);
  });

  test('abgelaufene Ausstattung zählt nicht als vorhanden', () {
    final g = gapsFor([
      Batch(
        id: 'a',
        itemId: 'first_aid_kit',
        quantity: 1,
        bestBefore: DateTime(2026, 1, 1),
      ),
    ]);
    expect(g.where((x) => x.itemId == 'first_aid_kit'), hasLength(1));
  });

  test('Stromausfall ohne Kocher nennt die Kochstelle', () {
    final g = gapsFor(const [
      Batch(id: 'a', itemId: 'pasta_500', quantity: 5),
    ], s: Scenario.blackout);
    expect(g.any((x) => x.title.startsWith('Kochstelle')), isTrue);
    final std = gapsFor(const [
      Batch(id: 'a', itemId: 'pasta_500', quantity: 5),
    ]);
    expect(std.any((x) => x.title.startsWith('Kochstelle')), isTrue);
  });

  test('Gasgrill mit Gasflasche ersetzt den Campingkocher', () {
    final g = gapsFor(const [
      Batch(id: 'a', itemId: 'pasta_500', quantity: 5),
      Batch(id: 'b', itemId: 'gas_grill', quantity: 1),
      Batch(id: 'c', itemId: 'propane_bottle', quantity: 1),
    ], s: Scenario.blackout);
    expect(g.any((x) => x.title.startsWith('Kochstelle')), isFalse);
  });

  test(
    'Grill ohne Gasflasche reicht nicht, Kartusche passt nicht zum Grill',
    () {
      final g = gapsFor(const [
        Batch(id: 'b', itemId: 'gas_grill', quantity: 1),
        Batch(id: 'c', itemId: 'gas_cartridge', quantity: 3),
      ], s: Scenario.blackout);
      expect(g.any((x) => x.title.startsWith('Kochstelle')), isTrue);
    },
  );

  test('Einheiten passen zur Menge', () {
    final g = gapsFor(const [
      Batch(id: 'a', itemId: 'toilet_paper', quantity: 9),
    ]);
    expect(
      g.firstWhere((x) => x.itemId == 'toilet_paper').hint,
      'noch 1 Rolle',
    );
    expect(
      gapsFor(const []).firstWhere((x) => x.itemId == 'toilet_paper').hint,
      'fehlt (10 Rollen)',
    );
    final water = data.catalog['water_bottle_1_5']!;
    expect(water.unitFor(1), 'Flasche');
    expect(water.unitFor(2), 'Flaschen');
    expect(water.unitFor(1.5), 'Flaschen');
  });

  test('Trinkwasserausfall: Feuchttücher zählen nur dort', () {
    expect(gapsFor(const []).any((g) => g.itemId == 'wet_wipes'), isFalse);
    final g = gapsFor(const [], s: Scenario.waterOutage);
    expect(g.any((x) => x.itemId == 'wet_wipes'), isTrue);
    expect(g.any((x) => x.category == Category.water), isTrue);
    expect(g.any((x) => x.category == Category.energy), isFalse);
  });

  test('Evakuierung: nur Rucksack und Dokumente, als Abhak-Punkte', () {
    final g = gapsFor(const [], s: Scenario.evacuation);
    expect(g.map((x) => x.category).toSet(), {
      Category.goBag,
      Category.documents,
    });
    expect(g.every((x) => x.hint == 'noch offen'), isTrue);
  });

  group('Einkaufsliste als Text', () {
    test('nach Bereichen gruppiert, abgehakt markiert, mit Kopf und Fuß', () {
      final g = gapsFor(const []);
      final groups = gapsByCategory(g);
      expect(groups.keys.first, Category.water);
      expect(groups.values.expand((l) => l), hasLength(g.length));

      final text = shoppingListText(
        gaps: g,
        s: S.de,
        targetDays: 10,
        checked: {gapKey(g.first)},
      );
      final lines = text.split('\n');
      expect(lines.first, 'Einkaufsliste Notvorrat (10 Tage)');
      expect(text, contains('☑ 20 l Wasser – z. B. 14 Flaschen à 1,5 l'));
      expect(text, contains('☐ ca. 22.000 kcal Lebensmittel'));
      expect(lines.last, 'Erstellt mit Vorratskammer');
      // Jede Lücke steht genau einmal drin.
      expect(
        lines.where((l) => l.startsWith('☐') || l.startsWith('☑')),
        hasLength(g.length),
      );
    });

    test('Schlüssel sind eindeutig und stabil', () {
      final g = gapsFor(const []);
      final keys = g.map(gapKey).toList();
      expect(keys.toSet(), hasLength(keys.length));
      expect(gapsFor(const []).map(gapKey).toList(), keys);
    });

    test('Englisch', () {
      final text = shoppingListText(
        gaps: gapsFor(const []),
        s: S.en,
        targetDays: 3,
      );
      expect(text, startsWith('Emergency supplies shopping list (3 days)'));
      expect(text, endsWith('Made with Vorratskammer'));
    });
  });
}
