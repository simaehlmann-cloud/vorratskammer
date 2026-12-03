import '../../l10n/bi.dart';
import 'kitchen_guide.dart';
import 'recipe.dart';

/// Die Bereiche der Küche, je ein Möbel im Raumbild: Einmachregal, Herd,
/// Campingkocher mit Kochkiste und die Tafel mit dem Wissen.
enum KitchenArea {
  preserve(
    icon: 'shelves',
    title: Bi('Einmachregal', 'Preserving shelf'),
    subtitle: Bi(
      'Einkochen, Einlegen, Fermentieren, Dörren',
      'Canning, pickling, fermenting, drying',
    ),
    recipeKind: RecipeKind.preserve,
  ),
  stove(
    icon: 'bakery_dining',
    title: Bi('Herd und Backofen', 'Stove and oven'),
    subtitle: Bi(
      'Riegel, Zwieback und Brot auf Vorrat',
      'Bars, hardtack and bread to keep',
    ),
    recipeKind: RecipeKind.bar,
  ),
  camping(
    icon: 'propane',
    title: Bi('Kochen ohne Strom', 'Cooking without power'),
    subtitle: Bi(
      'Campingkocher, Kochkiste, ganz ohne Kochen',
      'Camping stove, hay box, no cooking at all',
    ),
    recipeKind: RecipeKind.pantry,
  ),
  knowledge(
    icon: 'menu_book',
    title: Bi('Wissen', 'Background'),
    subtitle: Bi(
      'Sicherheit, Grundlagen, Geschichte',
      'Safety, basics, history',
    ),
  );

  const KitchenArea({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.recipeKind,
  });

  /// Name eines Material-Symbols, aufgelöst über `guideIcons`.
  final String icon;
  final Bi title;
  final Bi subtitle;

  /// Rezepte, die zu diesem Bereich gehören (`null`: nur Ratgeber).
  final RecipeKind? recipeKind;

  /// Ratgeberabschnitte, die der Bereich unter den Rezepten zeigt.
  List<GuideSection> get sections => switch (this) {
    KitchenArea.preserve => const [kitchenFerment],
    KitchenArea.stove => const [],
    KitchenArea.camping => const [kitchenNoPower],
    KitchenArea.knowledge => const [
      kitchenSafety,
      kitchenBasics,
      kitchenHistory,
    ],
  };
}
