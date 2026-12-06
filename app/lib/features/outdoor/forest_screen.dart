import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/hands_on.dart';
import '../../domain/outdoor/forest_guide.dart';
import '../../state/providers.dart';
import '../common/guide_icons.dart';
import '../handson/hands_on_screen.dart';
import '../scene/scene_layouts.dart';
import '../scene/scene_room.dart';
import 'outdoor_screen.dart';

/// Fahrt in den Wald: Die Lichtung erscheint mit einer kurzen Blende.
Future<void> showForest(BuildContext context) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, _, _) => const ForestScreen(),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: child,
    ),
  ),
);

/// Waldlichtung zum Outdoor-Überleben: Zelt, Tarp, Feuer, Wasser, Fallen.
/// Das Auto am Waldweg bringt zurück.
class ForestScreen extends ConsumerWidget {
  const ForestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final byId = {for (final spot in forestSpots) spot.id: spot};
    void back() => Navigator.of(context).maybePop();
    return SceneScaffold(
      title: s.forestTitle,
      room: SceneRoom(
        asset: forestAsset,
        aspectRatio: sceneAspectRatio,
        semanticLabel: s.forestTitle,
        spots: [
          for (final MapEntry(key: id, value: rect) in forestSpotRects.entries)
            if (id == 'car')
              SceneSpot(
                id: id,
                rect: rect,
                icon: Icons.directions_car_outlined,
                label: s.forestBack,
                onTap: back,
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
      intro: forestIntro.of(s),
      tiles: [
        for (final spot in forestSpots)
          SceneAreaTile(
            id: spot.id,
            icon: guideIcon(spot.icon),
            title: spot.title.of(s),
            subtitle: spot.text.first.of(s),
            onTap: () => showOutdoorSpot(context, spot),
          ),
      ],
      footer: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: FilledButton.tonalIcon(
            key: const ValueKey('forest-hands-on'),
            onPressed: () => showHandsOn(context),
            icon: const Icon(Icons.back_hand_outlined),
            label: Text(HandsOnTexts.openAll.of(s)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: OutlinedButton.icon(
            key: const ValueKey('forest-back'),
            onPressed: back,
            icon: const Icon(Icons.directions_car_outlined),
            label: Text(s.forestBack),
          ),
        ),
      ],
    );
  }
}
