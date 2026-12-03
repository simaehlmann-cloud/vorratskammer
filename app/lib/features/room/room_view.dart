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
  const RoomView({super.key, this.layout});

  final RoomLayout? layout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = layout ?? pantryLayout;
    final result = ref.watch(supplyResultProvider);
    final scenario = ref.watch(scenarioProvider);
    final focus = scenario.focus;

    return Align(
      alignment: Alignment.topCenter,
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
                  // Stromausfall: Licht aus.
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        color: scenario == Scenario.blackout
                            ? const Color(0x73101828)
                            : const Color(0x00101828),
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
                ],
              ),
            );
          },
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
