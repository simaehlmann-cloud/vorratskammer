import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/hands_on.dart';
import '../../domain/kitchen/recipes.dart';
import '../../domain/outdoor/outdoor_guide.dart';
import '../../state/providers.dart';
import '../common/guide_icons.dart';
import '../detail_card/item_row.dart';
import '../handson/hands_on_screen.dart';
import '../kitchen/kitchen_screen.dart';
import '../scene/scene_layouts.dart';
import '../scene/scene_room.dart';
import 'car_screen.dart';
import 'firewood_calculator.dart';

Future<void> showOutdoor(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const OutdoorScreen()));

Future<void> showOutdoorSpot(BuildContext context, OutdoorSpot spot) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => OutdoorSpotScreen(spot: spot)),
    );

/// Der Außenbereich hinter der Tür: ein eigener, gerenderter Raum mit
/// Holzunterstand, Feuerstelle, Grill, Aggregat, Regentonne und Löscher.
class OutdoorScreen extends ConsumerWidget {
  const OutdoorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final byId = {for (final spot in outdoorSpots) spot.id: spot};
    return SceneScaffold(
      title: s.outdoorTitle,
      room: SceneRoom(
        asset: outdoorAsset,
        aspectRatio: sceneAspectRatio,
        semanticLabel: s.outdoorTitle,
        spots: [
          for (final MapEntry(key: id, value: rect) in outdoorSpotRects.entries)
            if (id == 'car')
              SceneSpot(
                id: id,
                rect: rect,
                icon: Icons.directions_car_outlined,
                label: s.carSpot,
                onTap: () => showCar(context),
              )
            else if (byId[id] case final spot?)
              SceneSpot(
                id: id,
                rect: rect,
                icon: guideIcon(spot.icon),
                label: spot.title.of(s),
                onTap: () => showOutdoorSpot(context, spot),
              ),
        ],
      ),
      intro: outdoorIntro.of(s),
      tiles: [
        for (final spot in outdoorSpots)
          SceneAreaTile(
            id: spot.id,
            icon: guideIcon(spot.icon),
            title: spot.title.of(s),
            subtitle: spot.text.first.of(s),
            onTap: () => showOutdoorSpot(context, spot),
          ),
        SceneAreaTile(
          id: 'car',
          icon: Icons.directions_car_outlined,
          title: s.carSpot,
          subtitle: s.carSpotSubtitle,
          onTap: () => showCar(context),
        ),
      ],
    );
  }
}

/// Ein Platz draußen: kurzer Text, Ratgeber, Rezepte und die passenden
/// Artikel zum Eintragen (mit ihren Sicherheitshinweisen aus dem Katalog).
class OutdoorSpotScreen extends ConsumerWidget {
  const OutdoorSpotScreen({super.key, required this.spot});

  final OutdoorSpot spot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final catalog = ref.watch(catalogProvider);
    final theme = Theme.of(context);
    final kind = spot.recipeKind;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(text, style: theme.textTheme.titleLarge),
    );
    return Scaffold(
      appBar: AppBar(title: Text(spot.title.of(s))),
      body: ListView(
        key: ValueKey('outdoor-${spot.id}'),
        padding: const EdgeInsets.only(top: 16, bottom: 32),
        children: [
          for (final p in spot.text)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(p.of(s)),
            ),
          if (spot.firewoodCalculator) ...[
            const SizedBox(height: 8),
            const FirewoodCalculator(),
          ],
          if (kind != null) ...[
            heading(s.outdoorRecipes),
            for (final r in recipes.where((r) => r.kind == kind))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: RecipeCard(recipe: r, s: s),
              ),
          ],
          if (spot.handsOn.isNotEmpty) ...[
            heading(HandsOnTexts.title.of(s)),
            for (final id in spot.handsOn)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HandsOnTile(guide: handsOnById(id), s: s),
              ),
          ],
          if (spot.sections.isNotEmpty) ...[
            if (kind != null) heading(s.outdoorMore),
            for (final section in spot.sections)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GuideSectionView(section: section, s: s),
              ),
          ],
          if (catalog != null && spot.catalogIds.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(s.outdoorEdit, style: theme.textTheme.labelLarge),
            ),
            for (final id in spot.catalogIds)
              if (catalog[id] case final item?) ItemRow(item: item),
          ],
        ],
      ),
    );
  }
}
