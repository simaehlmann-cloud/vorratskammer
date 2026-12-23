import '../../core/format.dart';
import '../household/household.dart';
import '../inventory/batch.dart';
import '../inventory/catalog.dart';
import '../scenarios/scenario.dart';
import '../standards/country_standard.dart';

/// Was die Versorgungsdauer begrenzt.
enum Bottleneck { water, food, none }

/// Ergebnis der Berechnung für Haushalt, Bestand und Szenario.
class SupplyResult {
  const SupplyResult({
    required this.scenario,
    required this.targetDays,
    required this.waterNeedPerDay,
    required this.waterAvailable,
    required this.kcalNeedPerDay,
    required this.kcalAvailable,
    required this.kcalExcludedByScenario,
    required this.hasCookingSetup,
    required this.equipment,
  });

  final Scenario scenario;
  final int targetDays;
  final double waterNeedPerDay;
  final double waterAvailable;
  final double kcalNeedPerDay;
  final double kcalAvailable;

  /// Kalorien, die im gewählten Szenario nicht nutzbar sind
  /// (z. B. Nudeln ohne Kocher bei Stromausfall).
  final double kcalExcludedByScenario;

  final bool hasCookingSetup;

  /// Ist/Soll der Ausstattungsartikel je Bereich.
  final Map<Category, CategoryCoverage> equipment;

  double get waterDays =>
      waterNeedPerDay <= 0 ? double.infinity : waterAvailable / waterNeedPerDay;

  double get foodDays =>
      kcalNeedPerDay <= 0 ? double.infinity : kcalAvailable / kcalNeedPerDay;

  /// Versorgte Tage: der Engpass entscheidet, abgerundet auf ganze Tage
  /// (bewusst konservativ).
  int get daysCovered {
    final d = waterDays < foodDays ? waterDays : foodDays;
    if (d.isInfinite) return targetDays;
    return wholeDays(d);
  }

  Bottleneck get bottleneck {
    if (daysCovered >= targetDays) return Bottleneck.none;
    return waterDays <= foodDays ? Bottleneck.water : Bottleneck.food;
  }

  double get waterMissing =>
      _missing(waterNeedPerDay * targetDays, waterAvailable);

  double get kcalMissing =>
      _missing(kcalNeedPerDay * targetDays, kcalAvailable);

  /// Anteil 0..1 je Bereich, für Fortschrittsbalken und Ampel im Raum.
  double coverageOf(Category c) => switch (c) {
    Category.water => _ratio(waterDays, targetDays),
    Category.food => _ratio(foodDays, targetDays),
    _ => equipment[c]?.ratio ?? 0,
  };

  static double _missing(double need, double have) =>
      need - have > epsilon ? need - have : 0;

  static double _ratio(double have, int need) =>
      have.isInfinite || have + epsilon >= need
      ? 1
      : (have / need).clamp(0, 1).toDouble();
}

/// Ausstattung eines Bereichs. Jeder Artikel zählt gleich viel, egal ob
/// sein Soll 1 Taschenlampe oder 12 Batterien ist.
class CategoryCoverage {
  const CategoryCoverage({
    required this.complete,
    required this.items,
    required this.ratio,
  });

  /// Artikel, deren Soll erreicht ist.
  final int complete;

  /// Anzahl empfohlener Artikel im Bereich.
  final int items;

  /// Durchschnittlicher Erfüllungsgrad 0..1 über alle Artikel.
  final double ratio;
}

/// Reine Berechnungslogik ohne UI. Wird vollständig per Unit-Test abgesichert.
class SupplyCalculator {
  const SupplyCalculator(this.standard, this.catalog);

  final CountryStandard standard;
  final Catalog catalog;

  SupplyResult calculate({
    required Household household,
    required List<Batch> batches,
    required Scenario scenario,
    required DateTime today,
  }) {
    // Abgelaufene Chargen zählen nicht mit.
    final usable = [
      for (final b in batches)
        if (b.statusOn(today) != BestBeforeStatus.expired) b,
    ];

    double qtyWhere(bool Function(CatalogItem) test) {
      var sum = 0.0;
      for (final b in usable) {
        final item = catalog[b.itemId];
        if (item != null && test(item)) sum += b.quantity;
      }
      return sum;
    }

    // Kochen ohne Strom: zu einem Set (Campingkocher, Gasgrill, …) sind
    // Gerät und Brennstoff vorhanden.
    final sets = {
      for (final i in catalog.items)
        if (i.role != ItemRole.none) i.cookingSet,
    };
    bool has(String? set, ItemRole role) =>
        qtyWhere((i) => i.role == role && i.cookingSet == set) > 0;
    final hasCookingSetup = sets.any(
      (s) => has(s, ItemRole.stove) && has(s, ItemRole.fuel),
    );
    final canCook = scenario == Scenario.standard || hasCookingSetup;

    var water = 0.0, kcal = 0.0, excluded = 0.0;
    for (final b in usable) {
      final item = catalog[b.itemId];
      if (item == null) continue;
      water += item.liters * b.quantity;
      final k = item.kcal * b.quantity;
      if (item.needsCooking && !canCook) {
        excluded += k;
      } else {
        kcal += k;
      }
    }

    final equipment = <Category, CategoryCoverage>{};
    for (final c in Category.values) {
      if (c == Category.water || c == Category.food) continue;
      var complete = 0, items = 0;
      var sum = 0.0;
      for (final item in catalog.inCategory(c)) {
        if (!item.relevantIn(scenario) || item.optional) continue;
        // Kocher und Brennstoff zählen zusammen als ein Punkt (s. u.).
        if (item.role != ItemRole.none) continue;
        final target = item.target ?? 1;
        final q = qtyWhere((i) => i.id == item.id);
        final r = (q / target).clamp(0.0, 1.0);
        items++;
        sum += r;
        if (r >= 1) complete++;
      }
      if (catalog.inCategory(c).any((i) => i.role != ItemRole.none)) {
        items++;
        if (hasCookingSetup) {
          sum += 1;
          complete++;
        }
      }
      equipment[c] = CategoryCoverage(
        complete: complete,
        items: items,
        ratio: items == 0 ? 1 : sum / items,
      );
    }

    return SupplyResult(
      scenario: scenario,
      targetDays: household.targetDays,
      waterNeedPerDay: waterNeedPerDay(household),
      waterAvailable: water,
      kcalNeedPerDay: kcalNeedPerDay(household),
      kcalAvailable: kcal,
      kcalExcludedByScenario: excluded,
      hasCookingSetup: hasCookingSetup,
      equipment: equipment,
    );
  }

  double waterNeedPerDay(Household h) {
    var liters = 0.0;
    for (final t in MemberType.values) {
      liters +=
          h.countOf(t) *
          standard.memberFactors[t]!.water *
          standard.waterLitersPerAdultDay;
    }
    h.pets.forEach((pet, count) {
      liters += count * (standard.petWaterLitersPerDay[pet] ?? 0);
    });
    return liters;
  }

  double kcalNeedPerDay(Household h) {
    var kcal = 0.0;
    for (final t in MemberType.values) {
      kcal +=
          h.countOf(t) *
          standard.memberFactors[t]!.energy *
          standard.kcalPerAdultDay;
    }
    return kcal;
  }
}
