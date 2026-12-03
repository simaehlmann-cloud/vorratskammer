/// Bereiche des Vorratsraums. Jeder Bereich ist im Raum eine Klickfläche.
enum Category {
  water('Wasser'),
  food('Lebensmittel'),
  energy('Energie & Licht'),
  info('Radio & Information'),
  health('Hausapotheke & Hygiene'),
  documents('Dokumentenmappe'),
  goBag('Notfallrucksack');

  const Category(this.label);
  final String label;
}

/// Besondere Rolle eines Artikels in der Berechnung.
enum ItemRole { none, stove, fuel }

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

  /// Sollmenge für Ausstattungsartikel (z. B. 1 Taschenlampe), unabhängig
  /// von der Haushaltsgröße. `null` = Menge ergibt sich aus der Berechnung.
  final int? target;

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
  );
}

class Catalog {
  Catalog(List<CatalogItem> items) : _byId = {for (final i in items) i.id: i};

  final Map<String, CatalogItem> _byId;

  Iterable<CatalogItem> get items => _byId.values;

  CatalogItem? operator [](String id) => _byId[id];

  Iterable<CatalogItem> inCategory(Category c) =>
      items.where((i) => i.category == c);

  factory Catalog.fromJson(Map<String, dynamic> json) => Catalog([
    for (final i in json['items'] as List)
      CatalogItem.fromJson(i as Map<String, dynamic>),
  ]);
}
