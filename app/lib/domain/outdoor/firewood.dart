import '../../l10n/bi.dart';

// Brennholz-Rechner: Energie je Holzart, Menge und Feuchte.
//
// Grundlage: LWF Bayern, Merkblatt 12 „Der Energieinhalt von Holz“ und
// Merkblatt 20 „Scheitholz“. Heizwert eines Kilogramms Holz mit dem
// Wassergehalt w (bezogen auf das Gesamtgewicht):
//   Hu(w) = (1 − w) · Hu(atro) − w · 0,68 kWh
// Die 0,68 kWh je kg Wasser kostet das Verdampfen. Ein Festmeter enthält
// die Trockenmasse der Holzart; nasses Holz ist schwerer, aber nicht
// energiereicher. Raummaße sind Anhaltswerte (Holz ist kein Würfel).

/// Holzarten mit Trockendichte (kg Trockenmasse je Festmeter) und
/// Heizwert des darrtrockenen Holzes (kWh/kg).
enum WoodSpecies {
  beech(Bi('Buche', 'Beech'), 558, 5.0, hardwood: true),
  oak(Bi('Eiche', 'Oak'), 571, 5.0, hardwood: true),
  birch(Bi('Birke', 'Birch'), 526, 5.0, hardwood: true),
  pine(Bi('Kiefer', 'Pine'), 431, 5.2, hardwood: false),
  spruce(Bi('Fichte', 'Spruce'), 379, 5.2, hardwood: false),
  poplar(Bi('Pappel', 'Poplar'), 353, 5.0, hardwood: true);

  const WoodSpecies(
    this.label,
    this.dryDensity,
    this.dryHeatingValue, {
    required this.hardwood,
  });

  final Bi label;

  /// kg Trockenmasse je Festmeter (ohne Schwund).
  final double dryDensity;

  /// Heizwert bei 0 % Wassergehalt, kWh/kg.
  final double dryHeatingValue;
  final bool hardwood;
}

/// Raummaße für Brennholz, umgerechnet in Festmeter (Holz ohne Luft).
enum WoodUnit {
  /// Festmeter: 1 m³ massives Holz.
  solid(1.0),

  /// Raummeter oder Ster: 1 m³ geschichtete Scheite.
  stacked(0.7),

  /// Schüttraummeter: 1 m³ lose geschüttete Scheite (Merkblatt 0,45–0,5).
  loose(0.47),

  /// US-Cord: 128 ft³ geschichtet = 3,62 m³.
  cord(3.62 * 0.7),

  /// Kilogramm, z. B. Säcke aus dem Baumarkt. Wie viel Holz das ist,
  /// hängt von Holzart und Feuchte ab (siehe [solidMeters]).
  kilogram(0);

  const WoodUnit(this.solidPerUnit);

  /// Festmeter je Raumeinheit; 0 bei [kilogram].
  final double solidPerUnit;

  bool get isMass => this == kilogram;

  /// Schrittweite für Plus/Minus: halbe Raummeter, 5 kg.
  double get step => isMass ? 5 : 0.5;
}

/// Katalog-ID des Brennholz-Vorrats.
const firewoodId = 'firewood';

/// Feuchte, mit der ein Vorrat gerechnet wird, solange nichts gemessen
/// ist: gut getrocknetes Scheitholz.
const stockMoisture = 0.18;

/// Festmeter (Holz ohne Luft) einer Menge.
double solidMeters({
  required double amount,
  required WoodUnit unit,
  required WoodSpecies species,
  double moisture = stockMoisture,
}) {
  if (!unit.isMass) return amount * unit.solidPerUnit;
  final w = waterContentFromMoisture(moisture.clamp(0, 2));
  return amount * (1 - w) / species.dryDensity;
}

/// Rechnet eine Menge in eine andere Einheit um (gleiche Holzmenge).
double convertWood({
  required double amount,
  required WoodUnit from,
  required WoodUnit to,
  required WoodSpecies species,
  double moisture = stockMoisture,
}) {
  if (from == to) return amount;
  final solid = solidMeters(
    amount: amount,
    unit: from,
    species: species,
    moisture: moisture,
  );
  if (to.isMass) {
    final w = waterContentFromMoisture(moisture.clamp(0, 2));
    return solid * species.dryDensity / (1 - w);
  }
  return solid / to.solidPerUnit;
}

/// Energie für das Verdampfen von 1 kg Wasser, kWh.
const _evaporation = 0.68;

/// Heizöl: rund 10 kWh je Liter.
const kwhPerLiterOil = 10.0;

/// Typischer Kaminofen für die Reichweite in der Vorratsliste.
const typicalStoveKw = 6.0;

/// Heizstunden am Tag, mit denen der Rechner die Reichweite schätzt.
const heatingHoursPerDay = 8.0;

/// Tage, die ein Vorrat einen typischen Kaminofen heizt.
double stockHeatingDays({
  required double amount,
  required WoodUnit unit,
  required WoodSpecies species,
}) => computeFirewood(
  species: species,
  amount: amount,
  unit: unit,
  moisture: stockMoisture,
).heatingDays(stoveKw: typicalStoveKw, hoursPerDay: heatingHoursPerDay);

/// Wirkungsgrad eines guten Kaminofens.
const stoveEfficiency = 0.75;

/// Wassergehalt (Anteil am Gesamtgewicht) aus der Holzfeuchte, die ein
/// Messgerät anzeigt (Anteil am Trockengewicht). 25 % Feuchte = 20 %
/// Wassergehalt.
double waterContentFromMoisture(double moisture) => moisture / (1 + moisture);

/// Ergebnis des Rechners.
class FirewoodResult {
  const FirewoodResult({
    required this.waterContent,
    required this.kwhPerKg,
    required this.weightKg,
    required this.kwh,
  });

  /// Wassergehalt (0..1).
  final double waterContent;

  /// Heizwert je kg bei dieser Feuchte.
  final double kwhPerKg;

  /// Gewicht der Menge bei dieser Feuchte.
  final double weightKg;

  /// Energieinhalt (Heizwert) der Menge.
  final double kwh;

  /// Entspricht so vielen Litern Heizöl.
  double get oilLiters => kwh / kwhPerLiterOil;

  /// Nutzbare Wärme im Ofen.
  double get usefulKwh => kwh * stoveEfficiency;

  /// So viele Tage heizt ein Ofen mit [stoveKw], der [hoursPerDay] Stunden
  /// täglich mit voller Leistung läuft.
  double heatingDays({required double stoveKw, required double hoursPerDay}) =>
      usefulKwh / (stoveKw * hoursPerDay);
}

FirewoodResult computeFirewood({
  required WoodSpecies species,
  required double amount,
  required WoodUnit unit,
  required double moisture,
}) {
  final w = waterContentFromMoisture(moisture.clamp(0, 2));
  final perKg = (1 - w) * species.dryHeatingValue - w * _evaporation;
  final solid = solidMeters(
    amount: amount,
    unit: unit,
    species: species,
    moisture: moisture,
  );
  final weight = solid * species.dryDensity / (1 - w);
  return FirewoodResult(
    waterContent: w,
    kwhPerKg: perKg,
    weightKg: weight,
    kwh: weight * perKg,
  );
}

/// Grenze der 1. BImSchV für Scheitholz: Holzfeuchte unter 25 %.
const legalMoistureLimit = 0.25;

/// Gut brennt Holz ab dieser Feuchte (entspricht ca. 15 % Wassergehalt).
const goodMoisture = 0.20;
