import '../../l10n/strings.dart';
import '../calculation/supply_calculator.dart';
import '../inventory/catalog.dart';
import 'scenario.dart';

/// Konkrete Auswirkung des Szenarios auf den eigenen Vorrat, verglichen
/// mit dem Normalfall. `null`, wenn es nichts Konkretes zu sagen gibt.
String? scenarioImpact(
  SupplyResult scenario,
  SupplyResult standard, [
  S s = S.de,
]) {
  final days = scenario.daysCovered, base = standard.daysCovered;
  final dayChange = days != base ? s.impactDayChange(days, base) : '';

  switch (scenario.scenario) {
    case Scenario.standard:
      return null;
    case Scenario.blackout:
      if (scenario.kcalExcludedByScenario > 0) {
        return s.impactKcalLost(scenario.kcalExcludedByScenario, dayChange);
      }
      if (scenario.hasCookingSetup) {
        return s.impactStoveOk;
      }
      return s.impactNothingToCook;
    case Scenario.waterOutage:
      final h = scenario.coverageOf(Category.health);
      final hb = standard.coverageOf(Category.health);
      if ((h - hb).abs() < 0.005) return null;
      return s.impactHygiene(h, hb);
    case Scenario.evacuation:
      final docs = scenario.equipment[Category.documents];
      return s.impactEvacuation(
        scenario.coverageOf(Category.goBag),
        docs?.complete ?? 0,
        docs?.items ?? 0,
      );
  }
}
