/// Ein Behördenstandard (z. B. BBK für Deutschland), geladen aus
/// `assets/standards/<land>.json`. Reine Daten, keine Flutter-Abhängigkeit.
class CountryStandard {
  const CountryStandard({
    required this.country,
    required this.version,
    required this.sourceName,
    required this.sourceUrl,
    required this.sourceAsOf,
    required this.defaultDays,
    required this.minDays,
    required this.dayOptions,
    required this.waterLitersPerAdultDay,
    required this.kcalPerAdultDay,
    required this.memberFactors,
    required this.petWaterLitersPerDay,
    required this.unverifiedValues,
    this.hint,
  });

  final String country;
  final String version;
  final String sourceName;
  final String sourceUrl;
  final String sourceAsOf;
  final int defaultDays;
  final int minDays;
  final List<int> dayOptions;
  final double waterLitersPerAdultDay;
  final double kcalPerAdultDay;

  /// Faktor je Personentyp relativ zu einem Erwachsenen.
  final Map<MemberType, MemberFactor> memberFactors;

  /// Zusätzlicher Wasserbedarf je Haustier und Tag.
  final Map<PetType, double> petWaterLitersPerDay;

  /// Namen der Werteblöcke, die noch nicht gegen die Quelle geprüft sind.
  /// Die UI zeigt dazu einen Hinweis an.
  final List<String> unverifiedValues;

  /// Optionaler Hinweis, der beim Land angezeigt wird (z. B. wie es sich
  /// von anderen Ländern unterscheidet).
  final String? hint;

  /// [language]: Texte wie `name_en` oder `hint_en` ersetzen die deutschen.
  factory CountryStandard.fromJson(
    Map<String, dynamic> json, {
    String language = 'de',
  }) {
    String? text(Map<String, dynamic> m, String key) =>
        (language == 'de' ? null : m['${key}_$language'] as String?) ??
        m[key] as String?;

    final source = json['source'] as Map<String, dynamic>;
    final water = json['water'] as Map<String, dynamic>;
    final energy = json['energy'] as Map<String, dynamic>;
    final members = json['memberFactors'] as Map<String, dynamic>;
    final pets = json['pets'] as Map<String, dynamic>;

    final unverified = <String>[
      for (final entry in {
        'water': water,
        'energy': energy,
        'memberFactors': members,
        'pets': pets,
      }.entries)
        if (entry.value['verified'] != true) entry.key,
    ];

    MemberFactor factor(String key) {
      final m = members[key] as Map<String, dynamic>;
      return MemberFactor(
        water: (m['water'] as num).toDouble(),
        energy: (m['energy'] as num).toDouble(),
      );
    }

    double petWater(String key) =>
        ((pets[key] as Map<String, dynamic>)['waterLitersPerDay'] as num)
            .toDouble();

    return CountryStandard(
      country: json['country'] as String,
      version: json['version'] as String,
      sourceName: text(source, 'name')!,
      sourceUrl: source['url'] as String,
      sourceAsOf: source['asOf'] as String,
      defaultDays: json['defaultDays'] as int,
      minDays: json['minDays'] as int,
      dayOptions: (json['dayOptions'] as List).cast<int>(),
      waterLitersPerAdultDay: (water['litersPerAdultDay'] as num).toDouble(),
      kcalPerAdultDay: (energy['kcalPerAdultDay'] as num).toDouble(),
      memberFactors: {
        MemberType.adult: factor('adult'),
        MemberType.child: factor('child'),
        MemberType.baby: factor('baby'),
      },
      petWaterLitersPerDay: {
        PetType.dog: petWater('dog'),
        PetType.cat: petWater('cat'),
        PetType.small: petWater('small'),
      },
      unverifiedValues: unverified,
      hint: text(json, 'hint'),
    );
  }
}

class MemberFactor {
  const MemberFactor({required this.water, required this.energy});
  final double water;
  final double energy;
}

enum MemberType { adult, child, baby }

enum PetType { dog, cat, small }
