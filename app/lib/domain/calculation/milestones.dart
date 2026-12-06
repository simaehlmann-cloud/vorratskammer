import '../inventory/catalog.dart';
import '../scenarios/scenario.dart';
import 'supply_calculator.dart';

/// Ein Stand des Vorrats, aus dem sich Fortschritte ablesen lassen.
class SupplySnapshot {
  const SupplySnapshot({
    required this.scenario,
    required this.targetDays,
    required this.household,
    required this.daysCovered,
    required this.completeCategories,
  });

  factory SupplySnapshot.of(SupplyResult r, String household) => SupplySnapshot(
    scenario: r.scenario,
    targetDays: r.targetDays,
    household: household,
    daysCovered: r.daysCovered,
    completeCategories: {
      for (final c in Category.values)
        if (r.coverageOf(c) >= 1) c,
    },
  );

  final Scenario scenario;
  final int targetDays;

  /// Haushalt als Schlüssel (z. B. JSON): Ändert er sich, ist ein Sprung
  /// in den Tagen kein Verdienst des Auffüllens.
  final String household;
  final int daysCovered;
  final Set<Category> completeCategories;
}

/// Was gefeiert wird, vom größten zum kleinsten Erfolg.
sealed class Milestone {
  const Milestone();
}

/// Ziel erreicht: alle Tage versorgt.
class GoalReached extends Milestone {
  const GoalReached(this.days);
  final int days;
}

/// Ein Bereich ist komplett (z. B. Erste Hilfe).
class CategoryComplete extends Milestone {
  const CategoryComplete(this.category);
  final Category category;
}

/// Eine Zwischenmarke (3 bzw. 7 Tage) überschritten.
class DaysReached extends Milestone {
  const DaysReached(this.days, this.target);
  final int days;
  final int target;
}

/// Zwischenmarken für Tage: 3 Tage nennt das BBK als Minimum, 7 als
/// halbe Strecke zum Ziel von 10 Tagen.
const dayMarks = [3, 7];

/// Der Fortschritt von [prev] zu [next], der einen kleinen Erfolgsmoment
/// verdient, sonst `null`. Gefeiert wird nur, wenn sich allein der Vorrat
/// geändert hat: Szenario, Zieltage oder Haushalt müssen gleich sein.
/// Bei Evakuierung zählt nur der Notfallrucksack.
Milestone? milestoneBetween(SupplySnapshot? prev, SupplySnapshot next) {
  if (prev == null) return null;
  if (prev.scenario != next.scenario ||
      prev.targetDays != next.targetDays ||
      prev.household != next.household) {
    return null;
  }
  final evacuation = next.scenario == Scenario.evacuation;
  if (!evacuation &&
      prev.daysCovered < next.targetDays &&
      next.daysCovered >= next.targetDays) {
    return GoalReached(next.targetDays);
  }
  final newlyComplete = [
    for (final c in Category.values)
      if (next.completeCategories.contains(c) &&
          !prev.completeCategories.contains(c) &&
          next.scenario.focus.contains(c))
        c,
  ];
  // Wasser und Essen stecken schon in den Tagen; Bereiche mit Ausstattung
  // zuerst.
  final equipment = newlyComplete.where(
    (c) => c != Category.water && c != Category.food,
  );
  if (equipment.isNotEmpty) return CategoryComplete(equipment.first);
  if (evacuation) return null;
  for (final mark in dayMarks.reversed) {
    if (mark < next.targetDays &&
        prev.daysCovered < mark &&
        next.daysCovered >= mark) {
      return DaysReached(mark, next.targetDays);
    }
  }
  return null;
}
