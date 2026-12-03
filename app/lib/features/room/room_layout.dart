import 'package:material_ui/material_ui.dart';

import '../../domain/inventory/catalog.dart';

/// Ein Raum-Theme: Hintergrund + Klickflächen in relativen Koordinaten
/// (0..1). So kann der gezeichnete Platzhalter später ohne Logikänderung
/// durch gerenderte Ebenen (Blender) ersetzt werden.
class RoomLayout {
  const RoomLayout({
    required this.name,
    required this.aspectRatio,
    required this.hotspots,
  });

  final String name;
  final double aspectRatio;
  final Map<Category, Rect> hotspots;
}

/// Raumkoordinaten: 1000 × 700 Einheiten.
const _w = 1000.0, _h = 700.0;
Rect _r(double l, double t, double r, double b) =>
    Rect.fromLTRB(l / _w, t / _h, r / _w, b / _h);

const pantryLayoutSize = Size(_w, _h);

final pantryLayout = RoomLayout(
  name: 'Speisekammer',
  aspectRatio: _w / _h,
  hotspots: {
    Category.energy: _r(50, 150, 260, 300),
    Category.water: _r(50, 430, 270, 640),
    Category.food: _r(310, 90, 690, 600),
    Category.info: _r(730, 110, 950, 230),
    Category.health: _r(750, 260, 930, 400),
    Category.documents: _r(720, 450, 860, 560),
    Category.goBag: _r(870, 470, 990, 660),
  },
);
