/// Unterstützte Länder. Der Katalog ist vorerst für alle Länder gemeinsam
/// (`de`), die Behördenwerte liegen je Land in
/// `assets/standards/<code>.json`.
class Country {
  const Country(this.code, this.name, {required this.defaultDays});

  final String code;
  final String name;

  /// Muss mit `defaultDays` in der Standard-Datei übereinstimmen (Test).
  final int defaultDays;

  String get catalogFile => 'de';
}

const countries = [
  Country('de', 'Deutschland', defaultDays: 10),
  Country('at', 'Österreich', defaultDays: 14),
  Country('ch', 'Schweiz', defaultDays: 7),
  Country('us', 'USA', defaultDays: 3),
];

Country countryByCode(String code) =>
    countries.firstWhere((c) => c.code == code, orElse: () => countries.first);
