import 'package:material_ui/material_ui.dart';

import '../../domain/inventory/catalog.dart';

/// Ein Raum-Theme: Hintergrund + Klickflächen in relativen Koordinaten
/// (0..1). Ist [background] gesetzt, zeigt der Raum das gerenderte Bild
/// (Blender), sonst den gezeichneten Platzhalter.
class RoomLayout {
  const RoomLayout({
    required this.name,
    required this.aspectRatio,
    required this.hotspots,
    this.background,
  });

  final String name;
  final double aspectRatio;
  final Map<Category, Rect> hotspots;

  /// Asset-Pfad des gerenderten Raumbilds im Seitenverhältnis
  /// [aspectRatio]. `null` zeigt den gezeichneten Platzhalter.
  final String? background;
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
  background: 'assets/rooms/speisekammer.webp',
  hotspots: {
    Category.food: _r(398, 28, 700, 515),
    Category.water: _r(113, 286, 392, 521),
    Category.energy: _r(80, 80, 245, 200),
    Category.info: _r(740, 94, 908, 238),
    Category.health: _r(772, 242, 888, 370),
    Category.documents: _r(620, 380, 775, 488),
    Category.goBag: _r(715, 492, 818, 652),
  },
);
