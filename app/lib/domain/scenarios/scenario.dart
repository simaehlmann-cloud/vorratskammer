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
    Scenario.standard || Scenario.blackout => Category.values.toSet(),
    Scenario.waterOutage => {Category.water, Category.food, Category.health},
    Scenario.evacuation => {Category.goBag, Category.documents},
  };
}
