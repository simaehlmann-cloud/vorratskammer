import '../../core/format.dart';
import '../calculation/supply_calculator.dart';
import '../inventory/catalog.dart';
import 'scenario.dart';

/// Konkrete Auswirkung des Szenarios auf den eigenen Vorrat, verglichen
/// mit dem Normalfall. `null`, wenn es nichts Konkretes zu sagen gibt.
String? scenarioImpact(SupplyResult scenario, SupplyResult standard) {
  String pct(double r) => '${(r * 100).round()} %';
  final days = scenario.daysCovered, base = standard.daysCovered;
  final dayChange = days != base
      ? ' Damit reicht der Vorrat $days statt $base Tage.'
      : '';

  switch (scenario.scenario) {
    case Scenario.standard:
      return null;
    case Scenario.blackout:
      if (scenario.kcalExcludedByScenario > 0) {
        return 'Ohne Kocher und Gas fallen '
            '${formatInt(scenario.kcalExcludedByScenario)} kcal weg.'
            '$dayChange';
      }
      if (scenario.hasCookingSetup) {
        return 'Kocher und Gas sind da: Alles bleibt nutzbar.';
      }
      return 'Du hast nichts eingetragen, das gekocht werden muss. Für '
          'Nudeln oder Reis bräuchtest du Kocher und Gas.';
    case Scenario.waterOutage:
      final h = scenario.coverageOf(Category.health);
      final hb = standard.coverageOf(Category.health);
      if ((h - hb).abs() < 0.005) return null;
      return 'Hygiene: ${pct(h)} statt ${pct(hb)}, weil Feuchttücher und '
          'Einweggeschirr dazukommen.';
    case Scenario.evacuation:
      final docs = scenario.equipment[Category.documents];
      return 'Notfallrucksack ${pct(scenario.coverageOf(Category.goBag))}, '
          'Dokumente ${docs?.complete ?? 0} von ${docs?.items ?? 0}. '
          'Der Vorrat zu Hause zählt hier nicht.';
  }
}
