import '../scenarios/scenario.dart';

/// Bereiche des Vorratsraums. Jeder Bereich ist im Raum eine Klickfläche.
/// Namen stehen in `S.category`.
enum Category { water, food, energy, info, health, documents, goBag }

/// Besondere Rolle eines Artikels in der Berechnung.
enum ItemRole { none, stove, fuel }

/// Woher die Empfehlung stammt: Behörde oder Vorsorge-Community.
enum ItemOrigin { authority, community }

/// Artikelvorlage aus dem Katalog (`assets/catalog/<land>.json`).
class CatalogItem {
  const CatalogItem({
    required this.id,
    required this.category,
    required this.name,
    required this.unit,
    String? unitPlural,
    this.liters = 0,
    this.kcal = 0,
    this.needsCooking = false,
    this.role = ItemRole.none,
    this.target,
    this.isChecklist = false,
    this.scenarios = const {},
    this.isCustom = false,
    this.barcode,
    this.cookingSet,
    this.optional = false,
    this.note,
    this.origin = ItemOrigin.authority,
    this.step = 1,
    this.unitShort,
  }) : _unitPlural = unitPlural ?? unit;

  final String id;
  final Category category;
  final String name;

  /// Einheit im Singular („Flasche“).
  final String unit;
  final String _unitPlural;

  /// Einheit passend zur Menge: 1 Flasche, 2 Flaschen, 1,5 Flaschen.
  String unitFor(double quantity) => quantity == 1 ? unit : _unitPlural;

  /// Liter Trinkwasser pro Einheit.
  final double liters;

  /// Kilokalorien pro Einheit.
  final double kcal;

  /// Muss gekocht werden (relevant im Szenario Stromausfall).
  final bool needsCooking;

  final ItemRole role;

  /// Sollmenge für Ausstattungsartikel (z. B. 1 Taschenlampe). Bei einigen
  /// Artikeln hängt sie vom Haushalt ab (household_targets.dart). `null` = Menge ergibt sich aus der Berechnung.
  final int? target;

  /// Abhak-Punkt (erledigt ja/nein) statt Mengenangabe, z. B. für
  /// Dokumentenmappe und Notfallrucksack.
  final bool isChecklist;

  /// Nur in diesen Szenarien relevant (leer = immer), z. B. Feuchttücher
  /// beim Trinkwasserausfall.
  final Set<Scenario> scenarios;

  bool relevantIn(Scenario s) => scenarios.isEmpty || scenarios.contains(s);

  /// Vom Nutzer angelegt (Pro), nicht aus dem Katalog.
  final bool isCustom;

  /// EAN/GTIN, wenn per Barcode angelegt.
  final String? barcode;

  /// Kocher und Brennstoff gehören zusammen (z. B. `camping`: Kocher +
  /// Kartusche, `grill`: Gasgrill + Gasflasche). Kochen ohne Strom geht,
  /// sobald zu einem Set beides da ist.
  final String? cookingSet;

  /// Ergänzung: erklärt und erfassbar, zählt aber nicht zur Abdeckung und
  /// erscheint nicht als Lücke (z. B. Notstromaggregat).
  final bool optional;

  /// Erläuterung oder Sicherheitshinweis, in der Sprache des Katalogs.
  final String? note;

  final ItemOrigin origin;

  /// Schrittweite für Plus und Minus (z. B. 5 Liter, halbe Raummeter).
  final double step;

  /// Einheit kurz an der Zahl („l“, „× 20 l“, „rm“). `null` = Einheit als
  /// Wort.
  final String? unitShort;

  String get unitPlural => _unitPlural;

  /// Gleicher Artikel mit anderer Sollmenge (wächst mit dem Haushalt).
  CatalogItem withTarget(int target) =>
      _copy(unit: unit, unitPlural: _unitPlural, target: target);

  /// Gleicher Artikel mit anderer Einheit (Brennholz: vom Nutzer gewählt).
  CatalogItem withUnit(
    String unit,
    String unitPlural, {
    String? short,
    double? step,
  }) => _copy(unit: unit, unitPlural: unitPlural, step: step, short: short);

  CatalogItem _copy({
    required String unit,
    required String unitPlural,
    int? target,
    double? step,
    String? short,
  }) => CatalogItem(
    id: id,
    category: category,
    name: name,
    unit: unit,
    unitPlural: unitPlural,
    liters: liters,
    kcal: kcal,
    needsCooking: needsCooking,
    role: role,
    target: target ?? this.target,
    isChecklist: isChecklist,
    scenarios: scenarios,
    isCustom: isCustom,
    barcode: barcode,
    cookingSet: cookingSet,
    optional: optional,
    note: note,
    origin: origin,
    step: step ?? this.step,
    unitShort: short ?? unitShort,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'category': category.name,
    'name': name,
    'unit': unit,
    if (_unitPlural != unit) 'unitPlural': _unitPlural,
    if (liters > 0) 'liters': liters,
    if (kcal > 0) 'kcal': kcal,
    if (needsCooking) 'needsCooking': true,
    if (role != ItemRole.none) 'role': role.name,
    if (target != null) 'target': target,
    if (isChecklist) 'kind': 'check',
    if (scenarios.isNotEmpty) 'scenarios': [for (final s in scenarios) s.name],
    if (isCustom) 'custom': true,
    if (barcode != null) 'barcode': barcode,
    if (cookingSet != null) 'cookingSet': cookingSet,
    if (optional) 'optional': true,
    if (note != null) 'note': note,
    if (origin == ItemOrigin.community) 'origin': 'C',
  };

  /// `null`, wenn der Eintrag beschädigt ist (nur für gespeicherte eigene
  /// Artikel relevant; der mitgelieferte Katalog wird im Test geprüft).
  /// Liest eigene Artikel aus Speicher oder Datei. Beschädigte fallen weg,
  /// bei doppelter ID gilt der letzte, und alle gelten als eigene Artikel,
  /// damit sie sich bearbeiten und löschen lassen.
  static List<CatalogItem> customListFromJson(Object? json) => {
    if (json is List)
      for (final i
          in json
              .map(
                (x) => x is Map<String, dynamic> ? {...x, 'custom': true} : x,
              )
              .map(tryFromJson)
              .nonNulls)
        i.id: i,
  }.values.toList();

  static CatalogItem? tryFromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    try {
      final item = CatalogItem.fromJson(json);
      bool ok(double v) => v >= 0 && v <= 1e6;
      return ok(item.liters) && ok(item.kcal) ? item : null;
    } catch (_) {
      return null;
    }
  }

  factory CatalogItem.fromJson(Map<String, dynamic> json) => CatalogItem(
    id: json['id'] as String,
    category: Category.values.byName(json['category'] as String),
    name: json['name'] as String,
    unit: json['unit'] as String,
    unitPlural: json['unitPlural'] as String?,
    liters: (json['liters'] as num?)?.toDouble() ?? 0,
    kcal: (json['kcal'] as num?)?.toDouble() ?? 0,
    needsCooking: json['needsCooking'] as bool? ?? false,
    role: ItemRole.values.byName(json['role'] as String? ?? 'none'),
    target: json['target'] as int?,
    isChecklist: json['kind'] == 'check',
    scenarios: {
      for (final n in (json['scenarios'] as List?) ?? const [])
        Scenario.values.byName(n as String),
    },
    isCustom: json['custom'] == true,
    barcode: json['barcode'] as String?,
    cookingSet: json['cookingSet'] as String?,
    optional: json['optional'] == true,
    note: json['note'] as String?,
    origin: json['origin'] == 'C' ? ItemOrigin.community : ItemOrigin.authority,
  );
}

class Catalog {
  Catalog(List<CatalogItem> items) : _byId = {for (final i in items) i.id: i};

  /// Katalog plus eigene Artikel. Eigene Artikel können keine
  /// Katalogartikel überschreiben.
  Catalog withCustom(Iterable<CatalogItem> custom) => Catalog([
    ...items,
    for (final c in custom)
      if (!_byId.containsKey(c.id)) c,
  ]);

  final Map<String, CatalogItem> _byId;

  /// Ersetzt einen Artikel gleicher ID (Reihenfolge bleibt).
  Catalog replacing(CatalogItem item) =>
      Catalog([for (final i in items) i.id == item.id ? item : i]);

  Iterable<CatalogItem> get items => _byId.values;

  CatalogItem? operator [](String id) => _byId[id];

  Iterable<CatalogItem> inCategory(Category c) =>
      items.where((i) => i.category == c);

  /// Liest den Katalog. Für andere Sprachen als Deutsch überschreibt ein
  /// Block wie `"en": {"name": …, "unit": …, "unitPlural": …}` je Artikel
  /// die deutschen Texte.
  factory Catalog.fromJson(
    Map<String, dynamic> json, {
    String language = 'de',
  }) => Catalog([
    for (final i in json['items'] as List)
      CatalogItem.fromJson(_localized(i as Map<String, dynamic>, language)),
  ]);

  static Map<String, dynamic> _localized(
    Map<String, dynamic> item,
    String language,
  ) {
    final overlay = language == 'de' ? null : item[language];
    if (overlay is! Map<String, dynamic>) return item;
    return {
      ...item,
      for (final key in const ['name', 'unit', 'unitPlural', 'note'])
        if (overlay[key] is String) key: overlay[key],
      // Ohne eigene Mehrzahl gilt die Einzahl der Übersetzung.
      if (overlay['unit'] is String && overlay['unitPlural'] is! String)
        'unitPlural': overlay['unit'],
    };
  }
}
