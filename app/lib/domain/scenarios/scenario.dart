import '../inventory/catalog.dart';

/// Szenario-Filter („Was passiert bei …?“). Texte stehen in `S`.
enum Scenario {
  standard(pro: false),
  blackout(pro: true),
  waterOutage(pro: true),
  evacuation(pro: true);

  const Scenario({required this.pro});

  /// Nur mit der Vollversion nutzbar. Gratis bleibt nur der Normalfall.
  final bool pro;

  /// Bereiche, auf die das Szenario den Blick lenkt.
  Set<Category> get focus => switch (this) {
    Scenario.standard => Category.values.toSet(),
    // Zu Hause ohne Strom: Rucksack und Mappe treten zurück.
    Scenario.blackout => {
      Category.water,
      Category.food,
      Category.energy,
      Category.info,
      Category.health,
    },
    Scenario.waterOutage => {Category.water, Category.food, Category.health},
    Scenario.evacuation => {Category.goBag, Category.documents},
  };
}
