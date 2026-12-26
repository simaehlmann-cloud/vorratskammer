import 'package:material_ui/material_ui.dart';

import '../../domain/kitchen/kitchen_areas.dart';
import '../../domain/outdoor/car_guide.dart';
import '../../domain/outdoor/forest_guide.dart';
import '../../domain/outdoor/outdoor_guide.dart';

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
  'woodpile': _r(40, 122, 292, 433),
  'rain_barrel': _r(304, 195, 398, 290),
  'grill': _r(515, 265, 707, 432),
  'extinguisher': _r(552, 205, 622, 293),
  'fire': _r(242, 284, 486, 499),
  'generator': _r(528, 383, 679, 491),
  'car': _r(712, 330, 1000, 661),
};

const carAsset = 'assets/rooms/auto.webp';
const forestAsset = 'assets/rooms/wald.webp';

/// Plätze am Auto, nach `OutdoorSpot.id` aus car_guide.dart; „drive“ ist
/// der Feldweg in den Wald (art/blender/build_auto.py).
final carSpotRects = <String, Rect>{
  'drive': _r(0, 0, 330, 230),
  'radio': _r(233, 280, 390, 400),
  'phone': _r(390, 300, 520, 410),
  'tank': _r(455, 400, 535, 475),
  'carkit': _r(560, 320, 700, 480),
  'jumper': _r(723, 430, 869, 497),
  'charger': _r(773, 497, 875, 565),
  'tow': _r(875, 490, 960, 560),
  'fuel': _r(643, 531, 782, 644),
  'safety': _r(790, 554, 930, 680),
};

/// Plätze im Wald, nach `OutdoorSpot.id` aus forest_guide.dart; „car“
/// fährt zurück (art/blender/build_wald.py).
final forestSpotRects = <String, Rect>{
  'car': _r(150, 0, 560, 250),
  'tarp': _r(360, 215, 640, 355),
  'sleep': _r(405, 355, 625, 480),
  'tent': _r(604, 351, 893, 561),
  'water': _r(560, 520, 1000, 700),
  'navigation': _r(190, 405, 290, 475),
  'traps': _r(90, 460, 190, 530),
  'tools': _r(240, 465, 365, 555),
  'fire': _r(365, 469, 529, 560),
};

/// Raumbild und Ausschnitt zu einem Platz draußen, am Auto oder im Wald.
/// Zugeordnet wird über die Liste, denn eine Feuerstelle (`fire`) gibt es
/// draußen und im Wald.
(String, Rect)? spotPicture(OutdoorSpot spot) {
  final (asset, rects) = forestSpots.contains(spot)
      ? (forestAsset, forestSpotRects)
      : carSpots.contains(spot)
      ? (carAsset, carSpotRects)
      : (outdoorAsset, outdoorSpotRects);
  final rect = rects[spot.id];
  return rect == null ? null : (asset, rect);
}
