import 'catalog.dart';

/// Bereiche, in denen eigene Artikel als Abhak-Punkt angelegt werden.
bool isChecklistCategory(Category c) =>
    c == Category.documents || c == Category.goBag;

/// Stabile ID für eigene Artikel: per Barcode eindeutig, sonst per Zeit.
String customItemId({String? barcode, required DateTime now}) =>
    barcode != null && barcode.isNotEmpty
    ? 'custom_ean_$barcode'
    : 'custom_${now.microsecondsSinceEpoch}';

/// Baut einen eigenen Artikel und setzt nur die Felder, die für den
/// Bereich eine Bedeutung haben (Liter nur bei Wasser, kcal nur bei
/// Lebensmitteln, Sollmenge nur bei Ausstattung).
CatalogItem buildCustomItem({
  required String id,
  required Category category,
  required String name,
  String unit = 'Stück',
  String fallbackUnit = 'Stück',
  String doneUnit = 'erledigt',
  double liters = 0,
  double kcal = 0,
  bool needsCooking = false,
  int? target,
  String? barcode,
}) {
  final checklist = isChecklistCategory(category);
  final trimmedUnit = unit.trim();
  return CatalogItem(
    id: id,
    category: category,
    name: name.trim(),
    unit: checklist
        ? doneUnit
        : trimmedUnit.isEmpty
        ? fallbackUnit
        : trimmedUnit,
    liters: category == Category.water ? liters : 0,
    kcal: category == Category.food ? kcal : 0,
    needsCooking: category == Category.food && needsCooking,
    target: checklist
        ? 1
        : category == Category.water || category == Category.food
        ? null
        : (target != null && target > 0 ? target : 1),
    isChecklist: checklist,
    isCustom: true,
    barcode: barcode == null || barcode.isEmpty ? null : barcode,
  );
}
