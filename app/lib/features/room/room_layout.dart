import 'package:material_ui/material_ui.dart';

import '../../domain/inventory/catalog.dart';

/// Ein Raum-Theme: Hintergrund + Klickflächen in relativen Koordinaten
/// (0..1). Ist [background] gesetzt, zeigt der Raum das gerenderte Bild
/// (Blender), sonst den gezeichneten Platzhalter. Über dem Hintergrund
/// liegen je Bereich Füllstands-Ebenen ([fillLayers]).
/// Türen im Vorratsraum, die zu eigenen Seiten führen.
enum RoomDoor { kitchen, outdoor }

class RoomLayout {
  const RoomLayout({
    required this.name,
    required this.aspectRatio,
    required this.hotspots,
    this.background,
    this.fillLayerDir,
    this.fillLayers = const {},
    this.lightSource,
    this.doors = const {},
  });

  final String name;
  final double aspectRatio;
  final Map<Category, Rect> hotspots;

  /// Asset-Pfad des gerenderten Raumbilds im Seitenverhältnis
  /// [aspectRatio]. `null` zeigt den gezeichneten Platzhalter.
  final String? background;

  /// Ordner der Füllstands-Ebenen: `<dir>/<kategorie>_<stufe>.webp`.
  final String? fillLayerDir;

  /// Ausschnitt jeder Füllstands-Ebene im Raum (relativ, 0..1).
  final Map<Category, Rect> fillLayers;

  /// Lage der Laterne (relativ), Mittelpunkt des Lichtscheins bei
  /// Stromausfall. `null`: kein Lichtschein.
  final Offset? lightSource;

  /// Türen zu Nebenräumen (Küche, draußen), im Bild als Möbel gerendert.
  /// Liegen über den Bereichs-Klickflächen.
  final Map<RoomDoor, Rect> doors;

  /// Asset der Ebene für [category] in [level] (1–4), sonst `null`.
  String? fillLayerAsset(Category category, int level) {
    final dir = fillLayerDir;
    if (dir == null || level < 1 || !fillLayers.containsKey(category)) {
      return null;
    }
    return '$dir/${category.name}_$level.webp';
  }
}

/// Füllstufe aus der Abdeckung: 0 leer, 1 fast leer, 2 halb voll,
/// 3 fast voll, 4 voll.
int fillLevel(double ratio) {
  if (ratio <= 0) return 0;
  if (ratio < 0.375) return 1;
  if (ratio < 0.625) return 2;
  if (ratio < 0.875) return 3;
  return 4;
}

/// Raumkoordinaten: 1000 × 700 Einheiten.
const _w = 1000.0, _h = 700.0;
Rect _r(double l, double t, double r, double b) =>
    Rect.fromLTRB(l / _w, t / _h, r / _w, b / _h);

const pantryLayoutSize = Size(_w, _h);

/// Klickflächen aus der Blender-Szene berechnet und so beschnitten, dass sie
/// sich kaum überlappen (siehe docs/OPTIK.md).
/// Reihenfolge = Stapelung: Spätere Einträge liegen im Vordergrund.
final pantryLayout = RoomLayout(
  name: 'Speisekammer',
  aspectRatio: _w / _h,
  background: 'assets/rooms/speisekammer/basis.webp',
  fillLayerDir: 'assets/rooms/speisekammer',
  lightSource: const Offset(0.127, 0.207),
  hotspots: {
    Category.food: _r(398, 28, 700, 515),
    Category.water: _r(113, 286, 392, 521),
    Category.energy: _r(80, 80, 245, 200),
    Category.info: _r(740, 94, 908, 238),
    Category.health: _r(766, 242, 894, 418),
    Category.documents: _r(620, 380, 775, 488),
    Category.goBag: _r(705, 470, 822, 652),
  },
  // Ausschnitte der Füllstands-Ebenen aus render_ebenen.py (ebenen.json).
  // Türen aus der Blender-Szene (Zonen kitchenDoor/outdoorDoor), auf den
  // sichtbaren Teil beschnitten: die Küchentür über den Wasserkisten, die
  // Tür nach draußen links neben dem Wandbrett.
  doors: {
    RoomDoor.kitchen: _r(252, 0, 398, 290),
    RoomDoor.outdoor: _r(0, 70, 82, 540),
  },
  fillLayers: {
    Category.food: _r(375.8, 66.8, 670.5, 490.4),
    Category.water: _r(110.7, 282.8, 402.5, 519),
    Category.energy: _r(100.6, 77.1, 241, 181.3),
    Category.info: _r(746.3, 90.4, 899.8, 232.5),
    Category.health: _r(765.6, 353.7, 894.1, 418.2),
    Category.documents: _r(629.8, 376.8, 767.3, 497.9),
    Category.goBag: _r(701.4, 458.2, 825.5, 655),
  },
);
