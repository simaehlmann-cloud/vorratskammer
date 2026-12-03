import '../../l10n/strings.dart';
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

/// Richtwerte für die Beispielrechnung „z. B. N Konserven“.
const _stewKcal = 640.0;
const _oatsKcal = 1850.0;

List<Gap> computeGaps({
  required SupplyResult result,
  required Scenario scenario,
  required Catalog catalog,
  required List<Batch> batches,
  required DateTime today,
  S strings = S.de,
}) {
  final s = strings;
  final gaps = <Gap>[];
  final focus = scenario.focus;

  if (focus.contains(Category.water) && result.waterMissing > 0) {
    gaps.add(
      Gap(
        category: Category.water,
        title: s.gapWaterTitle(result.waterMissing),
        hint: s.gapWaterHint(result.waterMissing),
      ),
    );
  }

  if (focus.contains(Category.food) && result.kcalMissing > 0) {
    gaps.add(
      Gap(
        category: Category.food,
        title: s.gapFoodTitle(result.kcalMissing),
        hint: s.gapFoodHint(
          (result.kcalMissing / _stewKcal).ceil(),
          (result.kcalMissing / _oatsKcal).ceil(),
        ),
      ),
    );
  }

  if (focus.contains(Category.energy) && !result.hasCookingSetup) {
    gaps.add(
      Gap(
        category: Category.energy,
        title: s.gapStoveTitle,
        hint: s.gapStoveHint,
      ),
    );
  }

  // Ausstattung: jeder Artikel mit Soll einzeln, damit die Liste
  // direkt im Laden abgehakt werden kann.
  for (final c in Category.values) {
    if (c == Category.water || c == Category.food) continue;
    if (!focus.contains(c)) continue;
    for (final item in catalog.inCategory(c)) {
      if (!item.relevantIn(scenario) || item.optional) continue;
      if (item.role != ItemRole.none) continue; // Kochstelle, s. o.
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
                ? s.gapOpen
                : have == 0
                ? s.gapMissing(missing, item.unitFor(missing.toDouble()))
                : s.gapStill(missing, item.unitFor(missing.toDouble())),
          ),
        );
      }
    }
  }
  return gaps;
}
