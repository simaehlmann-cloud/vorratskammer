import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/kitchen/kitchen_guide.dart';
import '../../domain/kitchen/recipe.dart';
import '../../domain/kitchen/recipes.dart';
import '../../l10n/strings.dart';
import '../../state/providers.dart';
import 'recipe_screen.dart';

Future<void> showKitchen(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const KitchenScreen()));

/// Die Küche hinter der Tür im Vorratsraum: Kochen auf Vorrat mit Rezepten,
/// Kalorien, Geschichte und Lebensmittelsicherheit.
class KitchenScreen extends ConsumerWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.kitchenTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: s.kitchenTabPreserve),
              Tab(text: s.kitchenTabBars),
              Tab(text: s.kitchenTabKnowledge),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RecipeList(
              kind: RecipeKind.preserve,
              header: [
                _Paragraph(kitchenIntro.of(s)),
                _SafetyBanner(text: s.kitchenSafetyShort),
              ],
            ),
            _RecipeList(
              kind: RecipeKind.bar,
              header: [_Paragraph(s.kitchenBarsIntro)],
            ),
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                for (final section in [
                  kitchenSafety,
                  kitchenBasics,
                  kitchenHistory,
                ])
                  GuideSectionView(section: section, s: s),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeList extends ConsumerWidget {
  const _RecipeList({required this.kind, required this.header});

  final RecipeKind kind;
  final List<Widget> header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final list = recipes.where((r) => r.kind == kind);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        ...header,
        for (final r in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: RecipeCard(recipe: r, s: s),
          ),
      ],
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
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(recipe.title.of(s), style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(recipe.summary.of(s), style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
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
          Icons.local_fire_department_outlined,
          s.kcalPerPortion(recipe.kcalPerPortion, recipe.portionLabel.of(s)),
        ),
        for (final e in CookingEnergy.values)
          if (recipe.energy.contains(e))
            chip(
              _energyIcon(e),
              s.energy(e),
              highlight: e == CookingEnergy.none || e == CookingEnergy.camping,
            ),
        if (recipe.canning case final c?)
          chip(Icons.thermostat_outlined, s.waterBath(c.celsius, c.minutes)),
      ],
    );
  }
}

IconData _energyIcon(CookingEnergy e) => switch (e) {
  CookingEnergy.none => Icons.power_off_outlined,
  CookingEnergy.stove => Icons.soup_kitchen_outlined,
  CookingEnergy.oven => Icons.microwave_outlined,
  CookingEnergy.camping => Icons.local_fire_department_outlined,
};

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(text));
}

class _SafetyBanner extends StatelessWidget {
  const _SafetyBanner({required this.text});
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
