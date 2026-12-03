import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/inventory/catalog.dart';
import '../detail_card/category_info.dart';
import '../detail_card/detail_sheet.dart';
import '../../domain/scenarios/scenario.dart';
import '../../state/providers.dart';
import 'pantry_painter.dart';
import 'room_layout.dart';

/// Der interaktive Vorratsraum: Hintergrund + Klickflächen mit Ampel.
class RoomView extends ConsumerWidget {
  const RoomView({
    super.key,
    this.layout,
    this.maxHeight,
    this.onFullscreen,
    this.alignment = Alignment.topCenter,
  });

  final RoomLayout? layout;

  /// Höchstens so hoch wird der Raum; die Breite folgt dem Seitenverhältnis,
  /// damit er immer ganz sichtbar ist (nicht beschnitten, nicht gescrollt).
  final double? maxHeight;

  /// Zeigt unten rechts einen Vollbild-Knopf, wenn gesetzt.
  final VoidCallback? onFullscreen;

  /// Lage des Raums im verfügbaren Platz.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = layout ?? pantryLayout;
    final result = ref.watch(supplyResultProvider);
    final scenario = ref.watch(scenarioProvider);
    final focus = scenario.focus;
    final blackout = scenario == Scenario.blackout;
    final lanternLit = fillLevel(result?.coverageOf(Category.energy) ?? 0) > 0;

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxHeight == null
              ? double.infinity
              : maxHeight! * room.aspectRatio,
        ),
        child: AspectRatio(
          aspectRatio: room.aspectRatio,
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ExcludeSemantics(
                        child: _RoomBackground(asset: room.background),
                      ),
                    ),
                    // Füllstände: je Bereich die passende Ebene.
                    for (final MapEntry(key: category, value: rect)
                        in room.fillLayers.entries)
                      Positioned(
                        left: rect.left * size.width,
                        top: rect.top * size.height,
                        width: rect.width * size.width,
                        height: rect.height * size.height,
                        child: ExcludeSemantics(
                          child: _FillLayer(
                            asset: room.fillLayerAsset(
                              category,
                              fillLevel(result?.coverageOf(category) ?? 0),
                            ),
                          ),
                        ),
                      ),
                    // Stromausfall: Licht aus.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          color: blackout
                              ? const Color(0x8C101828)
                              : const Color(0x00101828),
                        ),
                      ),
                    ),
                    // … nur die Laterne leuchtet, wenn eine da ist.
                    if (room.lightSource case final light?)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            opacity: blackout && lanternLit ? 1 : 0,
                            duration: const Duration(milliseconds: 600),
                            child: _LanternGlow(center: light),
                          ),
                        ),
                      ),
                    for (final MapEntry(key: category, value: rect)
                        in room.hotspots.entries)
                      Positioned(
                        left: rect.left * size.width,
                        top: rect.top * size.height,
                        width: rect.width * size.width,
                        height: rect.height * size.height,
                        // Bereiche außerhalb des Szenarios treten zurück,
                        // bleiben aber antippbar.
                        child: AnimatedOpacity(
                          opacity: focus.contains(category) ? 1 : 0.3,
                          duration: const Duration(milliseconds: 250),
                          child: _Hotspot(
                            category: category,
                            ratio: result?.coverageOf(category) ?? 0,
                          ),
                        ),
                      ),
                    if (onFullscreen case final open?)
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: IconButton.filledTonal(
                          key: const ValueKey('room-fullscreen'),
                          tooltip: ref.watch(stringsProvider).roomFullscreen,
                          icon: const Icon(Icons.fullscreen),
                          onPressed: open,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Gerendertes Raumbild; fällt auf den gezeichneten Platzhalter zurück,
/// wenn kein Bild gesetzt ist oder es nicht geladen werden kann.
class _RoomBackground extends StatelessWidget {
  const _RoomBackground({required this.asset});

  final String? asset;

  static const _placeholder = CustomPaint(painter: PantryPainter());

  @override
  Widget build(BuildContext context) {
    final path = asset;
    if (path == null) return _placeholder;
    return Image.asset(
      path,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => _placeholder,
    );
  }
}

/// Eine Füllstands-Ebene; blendet beim Stufenwechsel sanft über.
class _FillLayer extends StatelessWidget {
  const _FillLayer({required this.asset});

  final String? asset;

  @override
  Widget build(BuildContext context) {
    final path = asset;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: path == null
          ? const SizedBox.expand(key: ValueKey('leer'))
          : Image.asset(
              path,
              key: ValueKey(path),
              fit: BoxFit.fill,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) => const SizedBox.expand(),
            ),
    );
  }
}

/// Warmer Lichtschein um die Laterne bei Stromausfall.
class _LanternGlow extends StatelessWidget {
  const _LanternGlow({required this.center});

  /// Relative Lage (0..1) im Raum.
  final Offset center;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(center.dx * 2 - 1, center.dy * 2 - 1),
          radius: 0.55,
          colors: const [
            Color(0x66FFC46B),
            Color(0x26FFB04A),
            Color(0x00FFB04A),
          ],
          stops: const [0, 0.35, 1],
        ),
      ),
    );
  }
}

class _Hotspot extends ConsumerWidget {
  const _Hotspot({required this.category, required this.ratio});

  final Category category;
  final double ratio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final color = AppColors.forRatio(ratio);
    final percent = (ratio * 100).round();
    return Semantics(
      button: true,
      label: s.hotspotLabel(s.category(category), percent),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('hotspot-${category.name}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => showCategorySheet(context, category),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color.withValues(alpha: 0.55),
                width: 2,
              ),
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Tooltip(
                  message: s.category(category),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            categoryInfo[category]!.icon,
                            size: 13,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '$percent %',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
