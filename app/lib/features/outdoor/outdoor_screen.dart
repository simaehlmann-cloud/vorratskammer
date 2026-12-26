import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/hands_on.dart';
import '../../domain/kitchen/recipe.dart';
import '../../domain/kitchen/recipes.dart';
import '../../l10n/strings.dart';
import '../../domain/outdoor/outdoor_guide.dart';
import '../../state/providers.dart';
import '../common/guide_icons.dart';
import '../detail_card/item_row.dart';
import '../handson/hands_on_screen.dart';
import '../kitchen/kitchen_screen.dart';
import '../scene/scene_layouts.dart';
import '../scene/scene_room.dart';
import 'car_screen.dart';
import 'dutch_oven_calculator.dart';
import 'firewood_calculator.dart';
import '../common/page_layout.dart';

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
    final items = [
      if (catalog != null && spot.catalogIds.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(s.outdoorEdit, style: theme.textTheme.labelLarge),
        ),
        for (final id in spot.catalogIds)
          if (catalog[id] case final item?) ItemRow(item: item),
      ],
    ];
    return Scaffold(
      appBar: AppBar(title: FittedTitle(spot.title.of(s))),
      body: ListView(
        key: ValueKey('outdoor-${spot.id}'),
        padding: readingInsets(
          context,
          const EdgeInsets.only(top: 16, bottom: 32),
        ),
        children: [
          if (spotPicture(spot) case (final asset, final rect)?)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: RoundedPicture(
                asset: asset,
                aspectRatio: 2,
                crop: PictureCrop(rect, sceneAspectRatio),
              ),
            ),
          for (final p in spot.text)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(p.of(s)),
            ),
          if (spot.firewoodCalculator) ...[
            const SizedBox(height: 8),
            const FirewoodCalculator(),
            // Vorrat gleich unter dem Rechner, der ihn übernehmen kann.
            ...items,
          ],
          if (kind != null) ...[
            heading(s.outdoorRecipes),
            _RecipeList(kind: kind, s: s),
          ],
          if (spot.dutchOvenCalculator) ...[
            const SizedBox(height: 8),
            const DutchOvenCalculator(),
          ],
          if (spot.handsOn.isNotEmpty) ...[
            heading(HandsOnTexts.title.of(s)),
            for (final id in spot.handsOn)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HandsOnTile(guide: handsOnById(id), s: s),
              ),
          ],
          // Eintragen vor dem Ratgeber, damit man dafür nicht erst durch
          // lange Texte scrollt.
          if (!spot.firewoodCalculator && kind == null) ...items,
          if (spot.sections.isNotEmpty) ...[
            if (kind == null) const SizedBox(height: 12),
            if (kind != null) heading(s.outdoorMore),
            for (final section in spot.sections)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GuideSectionView(section: section, s: s),
              ),
          ],
          if (kind != null) ...items,
        ],
      ),
    );
  }
}

/// Rezepte eines Platzes; bei Feuer-Rezepten mit Filter nach Kochgeschirr
/// (Dutch Oven, Kessel, Pfanne und Stock).
class _RecipeList extends StatefulWidget {
  const _RecipeList({required this.kind, required this.s});

  final RecipeKind kind;
  final S s;

  @override
  State<_RecipeList> createState() => _RecipeListState();
}

class _RecipeListState extends State<_RecipeList> {
  Vessel? _vessel;

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    // Nach Kochgeschirr geordnet (Pfanne und Stock, Dutch Oven, Kessel),
    // innerhalb in der Reihenfolge der Rezeptliste.
    final ofKind = recipes.where((r) => r.kind == widget.kind);
    final all = [
      for (final v in Vessel.values) ...ofKind.where((r) => r.vessel == v),
      ...ofKind.where((r) => r.vessel == null),
    ];
    final vessels = Vessel.values
        .where((v) => all.any((r) => r.vessel == v))
        .toList();
    final shown = _vessel == null
        ? all
        : all.where((r) => r.vessel == _vessel).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vessels.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  key: const ValueKey('vessel-all'),
                  label: Text(s.outdoorVesselAll),
                  selected: _vessel == null,
                  onSelected: (_) => setState(() => _vessel = null),
                ),
                for (final v in vessels)
                  ChoiceChip(
                    key: ValueKey('vessel-${v.name}'),
                    label: Text(s.vessel(v)),
                    selected: _vessel == v,
                    onSelected: (_) => setState(() => _vessel = v),
                  ),
              ],
            ),
          ),
        for (final r in shown)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: RecipeCard(recipe: r, s: s),
          ),
      ],
    );
  }
}
