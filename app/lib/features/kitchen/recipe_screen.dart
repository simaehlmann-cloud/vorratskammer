import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/kitchen/recipe.dart';
import '../../domain/kitchen/recipes.dart';
import '../../state/providers.dart';
import '../outdoor/dutch_oven_calculator.dart';
import 'kitchen_screen.dart';
import '../common/page_layout.dart';

Future<void> showRecipe(BuildContext context, Recipe recipe) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => RecipeScreen(recipe: recipe)));

/// Ein Rezept: Zutaten, Kalorien, Schritte, Haltbarkeit und Geschichte.
class RecipeScreen extends ConsumerWidget {
  const RecipeScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final steps = [
      ...recipe.steps,
      // Einkochrezepte enden immer mit Wasserbad und Deckelkontrolle.
      if (recipe.canning case final c?) ...[waterBathStep(c), jarsCheckStep],
    ];

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(text, style: theme.textTheme.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(title: FittedTitle(recipe.title.of(s))),
      body: ListView(
        padding: readingInsets(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 32),
        ),
        children: [
          RoundedPicture(
            key: const Key('recipe-picture'),
            asset: recipeAsset(recipe.id),
            aspectRatio: 1.6,
            semanticLabel: recipe.title.of(s),
          ),
          const SizedBox(height: 12),
          Text(recipe.summary.of(s)),
          const SizedBox(height: 12),
          RecipeBadges(recipe: recipe, s: s),
          heading(s.recipeIngredients),
          for (final line in recipe.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(line.text.of(s))),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            s.kcalTotal(
              recipe.kcalTotal,
              recipe.portions,
              recipe.portionLabel.of(s),
            ),
            key: const Key('recipe-kcal'),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(s.kcalNote, style: theme.textTheme.bodySmall),
          heading(s.recipeSteps),
          for (final (i, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(step.of(s))),
                ],
              ),
            ),
          if (recipe.dutchOven case final heat?) ...[
            const SizedBox(height: 12),
            DutchOvenCalculator(
              key: ValueKey('recipe-dutch-oven-${recipe.id}'),
              initial: heat,
              margin: EdgeInsets.zero,
            ),
          ],
          heading(s.recipeKeeps),
          Text(recipe.keeps.of(s)),
          if (recipe.note case final note?) ...[
            heading(s.recipeNote),
            Text(note.of(s)),
          ],
          if (recipe.history case final history?) ...[
            heading(s.recipeHistory),
            Text(history.of(s)),
          ],
          const SizedBox(height: 24),
          Text(s.recipeOwn, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
