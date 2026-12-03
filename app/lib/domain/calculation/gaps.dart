import '../../core/format.dart';
import '../inventory/batch.dart';
import '../inventory/catalog.dart';
import '../scenarios/scenario.dart';
import 'supply_calculator.dart';

/// Eine konkrete Lücke bis zum Ziel. Grundlage für die Lückenliste in der
/// App und die druckbare Einkaufsliste.
class Gap {
  const Gap({
    required this.category,
    required this.title,
    required this.hint,
    this.itemId,
  });

  final Category category;
  final String title;
  final String hint;

  /// Gesetzt, wenn die Lücke genau einen Katalogartikel betrifft.
  final String? itemId;
}

/// Richtwerte für die Beispielrechnung „z. B. N Flaschen“.
const _bottleLiters = 1.5;
const _stewKcal = 640.0;
const _oatsKcal = 1850.0;

List<Gap> computeGaps({
  required SupplyResult result,
  required Scenario scenario,
  required Catalog catalog,
  required List<Batch> batches,
  required DateTime today,
}) {
  final gaps = <Gap>[];
  final focus = scenario.focus;

  if (focus.contains(Category.water) && result.waterMissing > 0) {
    gaps.add(
      Gap(
        category: Category.water,
        title: '${formatInt(result.waterMissing)} l Wasser',
        hint:
            'z. B. ${(result.waterMissing / _bottleLiters).ceil()} '
            'Flaschen à 1,5 l',
      ),
    );
  }

  if (scenario == Scenario.blackout &&
      !result.hasCookingSetup &&
      result.kcalExcludedByScenario > 0) {
    gaps.add(
      const Gap(
        category: Category.energy,
        title: 'Kochstelle für den Stromausfall',
        hint:
            'Campingkocher und Gaskartuschen, sonst bleiben Nudeln und '
            'Reis liegen',
      ),
    );
  }

  if (focus.contains(Category.food) && result.kcalMissing > 0) {
    gaps.add(
      Gap(
        category: Category.food,
        title: 'ca. ${formatInt(result.kcalMissing)} kcal Lebensmittel',
        hint:
            'z. B. ${(result.kcalMissing / _stewKcal).ceil()} '
            'Eintopf-Konserven oder '
            '${(result.kcalMissing / _oatsKcal).ceil()} Packungen '
            'Haferflocken',
      ),
    );
  }

  // Ausstattung: jeder Artikel mit Soll einzeln, damit die Liste
  // direkt im Laden abgehakt werden kann.
  for (final c in Category.values) {
    if (c == Category.water || c == Category.food) continue;
    if (!focus.contains(c)) continue;
    for (final item in catalog.inCategory(c)) {
      if (!item.relevantIn(scenario)) continue;
      final target = item.target ?? 1;
      var have = 0.0;
      for (final b in batches) {
        if (b.itemId == item.id &&
            b.statusOn(today) != BestBeforeStatus.expired) {
          have += b.quantity;
        }
      }
      if (have < target) {
        final missing = (target - have).ceil();
        gaps.add(
          Gap(
            category: c,
            itemId: item.id,
            title: item.name,
            hint: item.isChecklist
                ? 'noch offen'
                : have == 0
                ? 'fehlt ($missing ${item.unitFor(missing.toDouble())})'
                : 'noch $missing ${item.unitFor(missing.toDouble())}',
          ),
        );
      }
    }
  }
  return gaps;
}
