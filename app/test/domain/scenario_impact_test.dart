import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/domain/calculation/supply_calculator.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/domain/scenarios/scenario_impact.dart';

import '../helpers.dart';

void main() {
  final data = loadTestAppData();
  final calc = SupplyCalculator(data.standard, data.catalog);
  var n = 0;
  Batch b(String id, double q) => Batch(id: 'b${n++}', itemId: id, quantity: q);

  String? impact(List<Batch> batches, Scenario s) {
    SupplyResult run(Scenario x) => calc.calculate(
      household: const Household(adults: 1),
      batches: batches,
      scenario: x,
      today: DateTime(2026, 12, 3),
    );
    return scenarioImpact(run(s), run(Scenario.standard));
  }

  final food = [
    b('water_canister_10', 2),
    b('pasta_500', 10),
    b('oats_500', 2),
  ];

  test('Standard: kein Hinweis', () {
    expect(impact(food, Scenario.standard), isNull);
  });

  test('Stromausfall ohne Kocher: kcal und Tage im Vergleich', () {
    final t = impact(food, Scenario.blackout)!;
    expect(t, contains('17.500 kcal weg'));
    expect(t, contains('1 Tag statt 9 Tage'));
  });

  test('Stromausfall mit Kocher und Gas: alles nutzbar', () {
    final t = impact([
      ...food,
      b('stove', 1),
      b('gas_cartridge', 2),
    ], Scenario.blackout)!;
    expect(t, contains('Alles bleibt nutzbar'));
  });

  test('Stromausfall ohne Kochpflichtiges: Hinweis auf Kocher', () {
    expect(impact([b('oats_500', 2)], Scenario.blackout), contains('Kocher'));
  });

  test('Trinkwasserausfall: Hygiene sinkt durch zusätzliche Artikel', () {
    final t = impact([
      b('soap', 2),
      b('toilet_paper', 10),
    ], Scenario.waterOutage)!;
    expect(t, startsWith('Hygiene:'));
    expect(t, contains('statt'));
  });

  test('Evakuierung: Rucksack und Dokumente', () {
    final t = impact([b('bag_ready', 1), b('doc_id', 1)], Scenario.evacuation)!;
    expect(t, contains('Notfallrucksack 7 %'));
    expect(t, contains('Dokumente 1 von 12'));
  });

  test('jedes Szenario hat Name und Erklärung in beiden Sprachen', () {
    for (final strings in const [S.de, S.en]) {
      for (final s in Scenario.values) {
        expect(strings.scenario(s), isNotEmpty);
        expect(strings.scenarioDescription(s), isNotEmpty);
      }
    }
    expect(S.en.scenarioDescription(Scenario.blackout), startsWith('No power'));
  });
}
