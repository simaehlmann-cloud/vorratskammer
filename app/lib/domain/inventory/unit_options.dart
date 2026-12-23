import '../../l10n/bi.dart';

/// Eine wählbare Einheit für einen Artikel, z. B. Liter oder Kanister zu
/// 20 Litern. [factor] ist die Menge in der Grundeinheit des Artikels
/// (Liter, kg Gas, Wh), damit sich der Vorrat beim Wechsel umrechnen lässt.
class UnitOption {
  const UnitOption(
    this.id,
    this.name,
    this.plural,
    this.short, {
    this.factor = 1,
    this.step = 1,
  });

  final String id;

  /// Einheit als Wort (Einzahl, Mehrzahl) für Chargen und PDF.
  final Bi name;
  final Bi plural;

  /// Kurz an der Zahl, z. B. „l“ oder „× 20 l“.
  final Bi short;

  /// Menge in der Grundeinheit je 1 dieser Einheit.
  final double factor;

  /// Schrittweite für Plus und Minus.
  final double step;
}

const _liter = UnitOption(
  'l',
  Bi('Liter', 'liter'),
  Bi('Liter', 'liters'),
  Bi('l', 'l'),
  step: 5,
);

UnitOption _can(int liters) => UnitOption(
  'can$liters',
  Bi('Kanister ($liters l)', 'can ($liters l)'),
  Bi('Kanister ($liters l)', 'cans ($liters l)'),
  Bi('× $liters l', '× $liters l'),
  factor: liters.toDouble(),
);

UnitOption _bottle(int kg) => UnitOption(
  'bottle$kg',
  Bi('Gasflasche ($kg kg)', 'gas bottle ($kg kg)'),
  Bi('Gasflaschen ($kg kg)', 'gas bottles ($kg kg)'),
  Bi('× $kg kg', '× $kg kg'),
  factor: kg.toDouble(),
);

/// Artikel mit wählbarer Einheit. Die erste Einheit ist der Standard.
/// Brennholz hat einen eigenen Rechner (Holzart und Feuchte), siehe
/// `domain/outdoor/firewood.dart`.
final Map<String, List<UnitOption>> unitOptions = {
  // Grundeinheit Liter.
  'fuel_canister': [_liter, _can(5), _can(10), _can(20)],
  // Grundeinheit kg Gas; in Deutschland sind 11-kg-Flaschen üblich.
  'propane_bottle': [
    _bottle(11),
    _bottle(5),
    _bottle(33),
    const UnitOption(
      'kg',
      Bi('kg Gas', 'kg of gas'),
      Bi('kg Gas', 'kg of gas'),
      Bi('kg', 'kg'),
    ),
  ],
  // Grundeinheit Wattstunden (Kapazität laut Typenschild).
  'power_station': const [
    UnitOption('wh', Bi('Wh', 'Wh'), Bi('Wh', 'Wh'), Bi('Wh', 'Wh'), step: 100),
    UnitOption(
      'kwh',
      Bi('kWh', 'kWh'),
      Bi('kWh', 'kWh'),
      Bi('kWh', 'kWh'),
      factor: 1000,
      step: 0.5,
    ),
  ],
  // Selbst abgefülltes Wasser: Plus zählt 5 Liter.
  'water_own': const [_liter],
  'lamp_oil': const [
    UnitOption(
      'l',
      Bi('Liter', 'liter'),
      Bi('Liter', 'liters'),
      Bi('l', 'l'),
      step: 0.5,
    ),
  ],
  'spirit_fuel': const [
    UnitOption(
      'l',
      Bi('Liter', 'liter'),
      Bi('Liter', 'liters'),
      Bi('l', 'l'),
      step: 0.5,
    ),
  ],
};

/// Gewählte Einheit oder der Standard.
UnitOption? unitOptionFor(String itemId, String? choice) {
  final options = unitOptions[itemId];
  if (options == null) return null;
  return options.where((o) => o.id == choice).firstOrNull ?? options.first;
}

/// Rechnet eine Menge von einer Einheit in eine andere um. Gerundet wird
/// nur das Rechenrauschen: 5 Liter → 0,25 Kanister → wieder 5 Liter.
double convertUnit(double quantity, UnitOption from, UnitOption to) =>
    cleanQuantity(quantity * from.factor / to.factor);

/// Entfernt Rechenrauschen (0,30000000000000004 → 0,3), ohne kleine Mengen
/// auf 0 zu runden.
double cleanQuantity(double v) => double.parse(v.toStringAsFixed(12));

/// Energie, die eine Powerstation an ein Handy abgibt: rund 15 Wh je
/// Vollladung (Akku 12–19 Wh plus Wandlungsverluste).
const whPerPhoneCharge = 15.0;

/// Nutzbarer Anteil der Nennkapazität einer Powerstation (Wechselrichter).
const powerStationEfficiency = 0.85;

/// Verbrauch eines kleinen Notstromaggregats (2–3 kW) bei halber Last.
const generatorLitersPerHour = 1.0;
