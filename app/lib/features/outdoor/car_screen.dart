import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/outdoor/car_guide.dart';
import '../../state/providers.dart';
import '../common/guide_icons.dart';
import '../scene/scene_layouts.dart';
import '../scene/scene_room.dart';
import 'forest_screen.dart';
import 'outdoor_screen.dart';

Future<void> showCar(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CarScreen()));

/// Das Auto in der Einfahrt: Heckklappe offen, Ausrüstung daneben. Jeder
/// Gegenstand führt zu einer Infoseite; der Feldweg führt in den Wald.
class CarScreen extends ConsumerWidget {
  const CarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final byId = {for (final spot in carSpots) spot.id: spot};
    return SceneScaffold(
      title: s.carTitle,
      room: SceneRoom(
        asset: carAsset,
        aspectRatio: sceneAspectRatio,
        semanticLabel: s.carTitle,
        spots: [
          for (final MapEntry(key: id, value: rect) in carSpotRects.entries)
            if (id == 'drive')
              SceneSpot(
                id: id,
                rect: rect,
                icon: Icons.forest_outlined,
                label: s.carDrive,
                onTap: () => showForest(context),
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
      intro: carIntro.of(s),
      tiles: [
        for (final spot in carSpots)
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
          child: FilledButton.icon(
            key: const ValueKey('car-drive'),
            onPressed: () => showForest(context),
            icon: const Icon(Icons.forest_outlined),
            label: Text(s.carDrive),
          ),
        ),
      ],
    );
  }
}
