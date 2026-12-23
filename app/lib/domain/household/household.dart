import '../outdoor/firewood.dart';
import '../standards/countries.dart';
import '../standards/country_standard.dart';

/// Haushaltsprofil: wer versorgt werden muss und für wie lange.
class Household {
  const Household({
    this.adults = 2,
    this.children = 0,
    this.babies = 0,
    this.pets = const {},
    this.targetDays = 10,
    this.country = 'de',
    this.firewoodUnitChoice,
    this.firewoodSpecies = WoodSpecies.beech,
    this.unitChoices = const {},
  }) : assert(adults >= 0 && children >= 0 && babies >= 0),
       assert(targetDays > 0);

  final int adults;
  final int children;
  final int babies;
  final Map<PetType, int> pets;
  final int targetDays;

  /// Ländercode (`de`, `at`, `ch`) für Behördenwerte.
  final String country;

  /// Vom Nutzer gewählte Brennholz-Einheit; `null` = Standard.
  final WoodUnit? firewoodUnitChoice;

  /// Einheit, in der das Brennholz im Vorrat gezählt wird. Ohne eigene
  /// Wahl: Raummeter, in den USA Cord.
  WoodUnit get firewoodUnit =>
      firewoodUnitChoice ??
      (country == 'us' ? WoodUnit.cord : WoodUnit.stacked);

  /// Holzart des Brennholz-Vorrats (für Reichweite und Umrechnung).
  final WoodSpecies firewoodSpecies;

  /// Gewählte Einheit je Artikel (Artikel-ID → Einheit-ID aus
  /// `unitOptions`), z. B. `fuel_canister` → `can20`.
  final Map<String, String> unitChoices;

  int get people => adults + children + babies;

  int countOf(MemberType type) => switch (type) {
    MemberType.adult => adults,
    MemberType.child => children,
    MemberType.baby => babies,
  };

  Household copyWith({
    int? adults,
    int? children,
    int? babies,
    Map<PetType, int>? pets,
    int? targetDays,
    String? country,
    WoodUnit? firewoodUnit,
    WoodSpecies? firewoodSpecies,
    Map<String, String>? unitChoices,
  }) => Household(
    adults: adults ?? this.adults,
    children: children ?? this.children,
    babies: babies ?? this.babies,
    pets: pets ?? this.pets,
    targetDays: targetDays ?? this.targetDays,
    country: country ?? this.country,
    firewoodUnitChoice: firewoodUnit ?? firewoodUnitChoice,
    firewoodSpecies: firewoodSpecies ?? this.firewoodSpecies,
    unitChoices: unitChoices ?? this.unitChoices,
  );

  Map<String, dynamic> toJson() => {
    'adults': adults,
    'children': children,
    'babies': babies,
    'pets': {for (final e in pets.entries) e.key.name: e.value},
    'targetDays': targetDays,
    'country': country,
    if (firewoodUnitChoice != null) 'firewoodUnit': firewoodUnitChoice!.name,
    if (firewoodSpecies != WoodSpecies.beech)
      'firewoodSpecies': firewoodSpecies.name,
    if (unitChoices.isNotEmpty) 'units': unitChoices,
  };

  /// Liest gespeicherte Daten tolerant: unbekannte Haustiere und
  /// ungültige Werte werden verworfen statt die App abstürzen zu lassen.
  factory Household.fromJson(Map<String, dynamic> json) {
    int read(String k, int fallback, {int min = 0}) {
      final v = json[k];
      return v is int && v >= min && v <= 1000 ? v : fallback;
    }

    final pets = <PetType, int>{};
    final raw = json['pets'];
    if (raw is Map) {
      for (final e in raw.entries) {
        final type = PetType.values.where((t) => t.name == e.key).firstOrNull;
        if (type != null && e.value is int && (e.value as int) > 0) {
          pets[type] = e.value as int;
        }
      }
    }
    return Household(
      adults: read('adults', 2),
      children: read('children', 0),
      babies: read('babies', 0),
      pets: pets,
      targetDays: read('targetDays', 10, min: 1),
      country: countryByCode(
        json['country'] is String ? json['country'] as String : 'de',
      ).code,
      firewoodUnitChoice: _byName(WoodUnit.values, json['firewoodUnit']),
      firewoodSpecies:
          _byName(WoodSpecies.values, json['firewoodSpecies']) ??
          WoodSpecies.beech,
      unitChoices: {
        if (json['units'] case final Map<String, dynamic> units)
          for (final e in units.entries)
            if (e.value is String) e.key: e.value as String,
      },
    );
  }
}

T? _byName<T extends Enum>(List<T> values, Object? name) =>
    values.where((v) => v.name == name).firstOrNull;
