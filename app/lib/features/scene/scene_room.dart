import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../state/providers.dart';
import '../common/collapsible_card.dart';
import '../common/night_dim.dart';
import '../common/page_layout.dart';

/// Ein antippbarer Platz in einem gerenderten Nebenraum (Küche, draußen).
class SceneSpot {
  const SceneSpot({
    required this.id,
    required this.rect,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  /// Kennung für Tests (`scene-<id>`).
  final String id;

  /// Klickfläche relativ zum Bild (0..1).
  final Rect rect;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// Gerendertes Raumbild mit Schildern über den Plätzen. Wie der
/// Vorratsraum: nie beschnitten, höchstens [maxHeight] hoch. Später
/// genannte Plätze liegen obenauf (Vordergrund).
class SceneRoom extends StatelessWidget {
  const SceneRoom({
    super.key,
    required this.asset,
    required this.aspectRatio,
    required this.spots,
    this.maxHeight,
    this.semanticLabel,
    this.onFullscreen,
    this.fullscreenTooltip,
    this.alignment = Alignment.topCenter,
  });

  final String asset;
  final double aspectRatio;
  final List<SceneSpot> spots;
  final double? maxHeight;

  /// Zeigt unten links einen Vollbild-Knopf, wenn gesetzt.
  final VoidCallback? onFullscreen;
  final String? fullscreenTooltip;

  /// Lage des Bildes im verfügbaren Platz.
  final AlignmentGeometry alignment;

  /// Dieselbe Szene mit anderer Höhe, Lage und Vollbild-Knopf.
  SceneRoom sized({
    double? maxHeight,
    VoidCallback? onFullscreen,
    String? fullscreenTooltip,
    AlignmentGeometry alignment = Alignment.topCenter,
  }) => SceneRoom(
    asset: asset,
    aspectRatio: aspectRatio,
    spots: spots,
    semanticLabel: semanticLabel,
    maxHeight: maxHeight,
    onFullscreen: onFullscreen,
    fullscreenTooltip: fullscreenTooltip,
    alignment: alignment,
  );

  /// Beschreibung des Bildes für Screenreader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxHeight == null
              ? double.infinity
              : maxHeight! * aspectRatio,
        ),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              return ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Semantics(
                        image: true,
                        label: semanticLabel,
                        child: Image.asset(
                          asset,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.medium,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                          ),
                        ),
                      ),
                    ),
                    const Positioned.fill(child: NightDim()),
                    for (final spot in spots)
                      Positioned(
                        left: spot.rect.left * size.width,
                        top: spot.rect.top * size.height,
                        width: spot.rect.width * size.width,
                        height: spot.rect.height * size.height,
                        child: _SpotHotspot(spot: spot, sceneWidth: size.width),
                      ),
                    if (onFullscreen case final open?)
                      // Links unten: Rechts unten liegen in den Szenen oft
                      // Plätze (Warndreieck, Bach, Aggregat).
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: IconButton.filledTonal(
                          key: const ValueKey('scene-fullscreen'),
                          tooltip: fullscreenTooltip,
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

class _SpotHotspot extends StatelessWidget {
  const _SpotHotspot({required this.spot, required this.sceneWidth});

  final SceneSpot spot;

  /// Breite des ganzen Bildes, bestimmt die Schriftgröße der Schilder.
  final double sceneWidth;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: spot.label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('scene-${spot.id}'),
          borderRadius: BorderRadius.circular(12),
          onTap: spot.onTap,
          child: LayoutBuilder(
            builder: (context, box) {
              // Auf großen Bildern (iPad) darf die Schrift mitwachsen.
              final fontSize = sceneWidth > 640 ? 13.0 : 11.0;
              final style = TextStyle(
                color: const Color(0xFF2F3B2E),
                fontSize: fontSize,
                height: 1.15,
                fontWeight: FontWeight.w700,
              );
              // Der Name steht nur da, wenn er ohne Verkleinern in höchstens
              // zwei Zeilen passt. Sonst genügt das Symbol; der Name steht
              // dann im Tooltip und im Label für Screenreader.
              final labelWidth = box.maxWidth - 8 - 16 - 19;
              final compact = !textFits(
                context,
                spot.label,
                style,
                width: labelWidth,
                maxLines: 2,
                maxHeight: box.maxHeight - 12,
              );
              return Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                  child: Tooltip(
                    message: spot.label,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 5 : 8,
                          vertical: compact ? 5 : 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xEBFFFFFF),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: Color(0x33000000), blurRadius: 4),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(spot.icon, size: 15, color: AppColors.seed),
                            if (!compact) ...[
                              const SizedBox(width: 4),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: labelWidth,
                                ),
                                child: Text(
                                  spot.label,
                                  maxLines: 2,
                                  textWidthBasis: TextWidthBasis.longestLine,
                                  style: style,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Raum oben, darunter eine kurze Einleitung und die Plätze als
/// eingeklappte Liste (für kleine Bildschirme und Screenreader). Im
/// Querformat stehen Raum und Liste nebeneinander. Der Knopf unten links
/// im Bild öffnet die Szene im Vollbild.
class SceneScaffold extends ConsumerWidget {
  const SceneScaffold({
    super.key,
    required this.title,
    required this.room,
    required this.intro,
    required this.tiles,
    this.footer = const [],
  });

  final String title;

  /// Die Szene; Höhe, Lage und Vollbild-Knopf setzt das Gerüst.
  final SceneRoom room;
  final String intro;

  /// Die Plätze als Liste, standardmäßig eingeklappt.
  final List<Widget> tiles;

  /// Weitere Inhalte unter der Liste (z. B. „Losfahren“).
  final List<Widget> footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    void fullscreen() => showSceneFullscreen(context, room, title: title);
    List<Widget> below({required bool roomy}) => [
      Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(intro)),
      CollapsibleCard(
        id: 'scene-list',
        title: s.sceneListTitle,
        leading: Icons.list_alt_outlined,
        count: tiles.length,
        // Auf dem iPad ist neben oder unter dem Bild Platz genug.
        initiallyExpanded: roomy,
        expandLabel: s.expand,
        collapseLabel: s.collapse,
        children: tiles,
      ),
      ...footer,
    ];
    return Scaffold(
      appBar: AppBar(title: FittedTitle(title)),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth > box.maxHeight * 1.2 && box.maxWidth >= 700;
            if (wide) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: room.sized(
                        maxHeight: box.maxHeight - 32,
                        onFullscreen: fullscreen,
                        fullscreenTooltip: s.sceneFullscreen,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ListView(children: below(roomy: true)),
                    ),
                  ],
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                room.sized(
                  maxHeight: box.maxHeight * 0.6,
                  onFullscreen: fullscreen,
                  fullscreenTooltip: s.sceneFullscreen,
                ),
                const SizedBox(height: 12),
                ...below(roomy: box.maxWidth >= 700),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Öffnet eine Szene bildschirmfüllend, wie den Vorratsraum: Querformat
/// erlaubt, Zoomen mit zwei Fingern, Plätze bleiben antippbar.
Future<void> showSceneFullscreen(
  BuildContext context,
  SceneRoom room, {
  required String title,
}) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => SceneFullscreen(room: room, title: title),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class SceneFullscreen extends ConsumerStatefulWidget {
  const SceneFullscreen({super.key, required this.room, required this.title});

  final SceneRoom room;
  final String title;

  @override
  ConsumerState<SceneFullscreen> createState() => _SceneFullscreenState();
}

class _SceneFullscreenState extends ConsumerState<SceneFullscreen> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          LayoutBuilder(
            builder: (context, box) => InteractiveViewer(
              maxScale: 4,
              child: Center(
                child: widget.room.sized(
                  maxHeight: box.maxHeight,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton.filledTonal(
                  key: const ValueKey('scene-fullscreen-close'),
                  tooltip: s.sceneFullscreenClose(widget.title),
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Eintrag der Platzliste unter dem Raum.
class SceneAreaTile extends StatelessWidget {
  const SceneAreaTile({
    super.key,
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: ValueKey('area-$id'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: FittedTitle(title),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
