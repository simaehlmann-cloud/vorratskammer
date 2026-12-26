import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/kitchen/kitchen_areas.dart';
import '../../domain/kitchen/kitchen_guide.dart';
import '../../domain/kitchen/recipe.dart';
import '../../domain/kitchen/recipes.dart';
import '../../l10n/strings.dart';
import '../../state/providers.dart';
import '../common/guide_icons.dart';
import '../scene/scene_layouts.dart';
import '../scene/scene_room.dart';
import 'recipe_screen.dart';
import '../common/page_layout.dart';

Future<void> showKitchen(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const KitchenScreen()));

Future<void> showKitchenArea(BuildContext context, KitchenArea area) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => KitchenAreaScreen(area: area)),
    );

/// Die Küche hinter der Tür im Vorratsraum: ein eigener, gerenderter Raum.
/// Jedes Möbel führt zu einem Bereich mit Rezepten und Wissen.
class KitchenScreen extends ConsumerWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return SceneScaffold(
      title: s.kitchenTitle,
      room: SceneRoom(
        asset: kitchenAsset,
        aspectRatio: sceneAspectRatio,
        semanticLabel: s.kitchenTitle,
        spots: [
          for (final MapEntry(key: area, value: rect)
              in kitchenSpotRects.entries)
            SceneSpot(
              id: area.name,
              rect: rect,
              icon: guideIcon(area.icon),
              label: area.title.of(s),
              onTap: () => showKitchenArea(context, area),
            ),
        ],
      ),
      intro: s.sceneHint,
      tiles: [
        for (final area in KitchenArea.values)
          SceneAreaTile(
            id: area.name,
            icon: guideIcon(area.icon),
            title: area.title.of(s),
            subtitle: area.subtitle.of(s),
            onTap: () => showKitchenArea(context, area),
          ),
      ],
    );
  }
}

/// Ein Bereich der Küche: Einleitung, Rezepte und Ratgeber.
class KitchenAreaScreen extends ConsumerWidget {
  const KitchenAreaScreen({super.key, required this.area});

  final KitchenArea area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final kind = area.recipeKind;
    final header = switch (area) {
      KitchenArea.preserve => [
        _Paragraph(kitchenIntro.of(s)),
        SafetyBanner(text: s.kitchenSafetyShort),
      ],
      KitchenArea.stove => [_Paragraph(s.kitchenBarsIntro)],
      KitchenArea.camping => [_Paragraph(s.kitchenNoPowerIntro)],
      KitchenArea.knowledge => const <Widget>[],
    };
    return Scaffold(
      appBar: AppBar(title: FittedTitle(area.title.of(s))),
      body: ListView(
        padding: readingInsets(
          context,
          const EdgeInsets.fromLTRB(16, 16, 16, 32),
        ),
        children: [
          if (kitchenSpotRects[area] case final rect?) ...[
            RoundedPicture(
              asset: kitchenAsset,
              aspectRatio: 2,
              crop: PictureCrop(rect, sceneAspectRatio),
            ),
            const SizedBox(height: 16),
          ],
          ...header,
          if (kind != null)
            for (final r in recipes.where((r) => r.kind == kind))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RecipeCard(recipe: r, s: s),
              ),
          if (kind != null && area.sections.isNotEmpty)
            const SizedBox(height: 12),
          for (final section in area.sections)
            GuideSectionView(section: section, s: s),
        ],
      ),
    );
  }
}

class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe, required this.s});

  final Recipe recipe;
  final S s;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('recipe-${recipe.id}'),
        onTap: () => showRecipe(context, recipe),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 104,
                    child: RoundedPicture(
                      asset: recipeAsset(recipe.id),
                      aspectRatio: 1,
                      radius: 12,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title.of(s),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          recipe.summary.of(s),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              RecipeBadges(recipe: recipe, s: s),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kalorien je Portion, Energiebedarf und ggf. Wasserbad als kleine Chips.
class RecipeBadges extends StatelessWidget {
  const RecipeBadges({super.key, required this.recipe, required this.s});

  final Recipe recipe;
  final S s;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget chip(IconData icon, String text, {bool highlight = false}) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: highlight
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14),
              const SizedBox(width: 4),
              Flexible(child: Text(text, style: const TextStyle(fontSize: 12))),
            ],
          ),
        );
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        chip(
          Icons.restaurant_outlined,
          s.kcalPerPortion(recipe.kcalPerPortion, recipe.portionLabel.of(s)),
        ),
        for (final e in CookingEnergy.values)
          if (recipe.energy.contains(e))
            chip(
              _energyIcon(e),
              s.energy(e),
              highlight:
                  e == CookingEnergy.none ||
                  e == CookingEnergy.camping ||
                  e == CookingEnergy.fire,
            ),
        if (recipe.canning case final c?)
          chip(Icons.thermostat_outlined, s.waterBath(c.celsius, c.minutes)),
        if (recipe.kind == RecipeKind.preserve &&
            recipe.method != PreserveMethod.waterBath)
          chip(
            recipe.method == PreserveMethod.ferment
                ? Icons.bubble_chart_outlined
                : Icons.air_outlined,
            s.preserveMethod(recipe.method),
          ),
      ],
    );
  }
}

IconData _energyIcon(CookingEnergy e) => switch (e) {
  CookingEnergy.none => Icons.power_off_outlined,
  CookingEnergy.stove => Icons.soup_kitchen_outlined,
  CookingEnergy.oven => Icons.microwave_outlined,
  CookingEnergy.camping => Icons.propane_outlined,
  CookingEnergy.fire => Icons.local_fire_department_outlined,
};

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(text));
}

/// Hervorgehobener Sicherheitshinweis über einer Liste.
class SafetyBanner extends StatelessWidget {
  const SafetyBanner({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ratgeberabschnitt mit Überschrift, Absätzen und Quelle.
class GuideSectionView extends StatelessWidget {
  const GuideSectionView({super.key, required this.section, required this.s});

  final GuideSection section;
  final S s;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      key: ValueKey('guide-${section.id}'),
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(section.title.of(s), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final p in section.paragraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(p.of(s)),
            ),
          if (section.source case final source?)
            Text(source.of(s), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
