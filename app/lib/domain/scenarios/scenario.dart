import '../inventory/catalog.dart';

/// Szenario-Filter („Was passiert bei …?“).
enum Scenario {
  standard('Standard', pro: false),
  blackout('Stromausfall', pro: false),
  waterOutage('Trinkwasserausfall', pro: true),
  evacuation('Evakuierung', pro: true);

  const Scenario(this.label, {required this.pro});
  final String label;

  /// Nur mit Pro nutzbar. Stromausfall bleibt bewusst kostenlos.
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

  /// Kurze Erklärung, was das Szenario annimmt und was sich ändert.
  String get description => switch (this) {
    Scenario.standard =>
      'Normalfall: Strom und Leitungswasser funktionieren. Es zählt alles, '
          'was du eingetragen hast.',
    Scenario.blackout =>
      'Kein Strom: Herd, Kühlschrank und Licht fallen aus. Was gekocht '
          'werden muss (Nudeln, Reis), zählt nur mit Campingkocher und Gas. '
          'Licht und Radio rücken in den Blick.',
    Scenario.waterOutage =>
      'Kein Leitungswasser: Trinken nur aus dem Vorrat, Hygiene ohne '
          'Wasser. Feuchttücher und Einweggeschirr kommen auf die Liste.',
    Scenario.evacuation =>
      'Ihr müsst schnell weg: Es zählt nur, was in den Notfallrucksack '
          'passt, und die Dokumentenmappe.',
  };
}
