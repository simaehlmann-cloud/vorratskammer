import 'package:material_ui/material_ui.dart';

import '../../domain/kitchen/kitchen_areas.dart';

// Klickflächen der Nebenräume, aus den Blender-Szenen berechnet
// (art/blender/build_kueche.py, build_draussen.py; Raster 1000 × 700) und
// von Hand so beschnitten, dass sie sich kaum überlappen. Reihenfolge =
// Stapelung: Spätere Einträge liegen im Vordergrund.

const _w = 1000.0, _h = 700.0;
Rect _r(double l, double t, double r, double b) =>
    Rect.fromLTRB(l / _w, t / _h, r / _w, b / _h);

const sceneAspectRatio = _w / _h;

const kitchenAsset = 'assets/rooms/kueche.webp';
const outdoorAsset = 'assets/rooms/draussen.webp';

final kitchenSpotRects = <KitchenArea, Rect>{
  KitchenArea.preserve: _r(460, 29, 766, 566),
  KitchenArea.stove: _r(214, 137, 460, 400),
  KitchenArea.knowledge: _r(796, 125, 986, 387),
  KitchenArea.camping: _r(27, 330, 415, 612),
};

/// Plätze draußen, nach `OutdoorSpot.id`.
final outdoorSpotRects = <String, Rect>{
  'woodpile': _r(0, 105, 330, 537),
  'rain_barrel': _r(373, 205, 503, 345),
  'grill': _r(667, 303, 934, 537),
  'extinguisher': _r(735, 225, 805, 350),
  'fire': _r(285, 330, 627, 630),
  'generator': _r(684, 468, 896, 619),
};
