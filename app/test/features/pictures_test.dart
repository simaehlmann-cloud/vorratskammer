import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/kitchen/recipes.dart';
import 'package:vorratskammer/domain/outdoor/car_guide.dart';
import 'package:vorratskammer/domain/outdoor/forest_guide.dart';
import 'package:vorratskammer/domain/outdoor/outdoor_guide.dart';
import 'package:vorratskammer/features/common/page_layout.dart';
import 'package:vorratskammer/features/scene/scene_layouts.dart';

void main() {
  test('jedes Rezept hat ein Bild, und keins liegt unbenutzt herum', () {
    final wanted = {for (final r in recipes) '${r.id}.webp'};
    final there = {
      for (final f in Directory('assets/recipes').listSync())
        f.uri.pathSegments.last,
    };
    expect(there, wanted);
  });

  test('jeder Platz draußen, am Auto und im Wald zeigt seinen Ausschnitt', () {
    for (final spot in [...outdoorSpots, ...carSpots, ...forestSpots]) {
      expect(spotPicture(spot), isNotNull, reason: spot.id);
    }
    // Zwei Feuerstellen, zwei Bilder.
    final here = outdoorSpots.firstWhere((s) => s.id == 'fire');
    final there = forestSpots.firstWhere((s) => s.id == 'fire');
    expect(spotPicture(here)!.$1, outdoorAsset);
    expect(spotPicture(there)!.$1, forestAsset);
  });

  test('Ausschnitte liegen im Bild und enthalten die Mitte des Platzes', () {
    const inside = Rect.fromLTRB(-1e-9, -1e-9, 1 + 1e-9, 1 + 1e-9);
    for (final rect in [
      ...kitchenSpotRects.values,
      ...outdoorSpotRects.values,
      ...carSpotRects.values,
      ...forestSpotRects.values,
    ]) {
      for (final aspect in [1.0, 1.6, 2.0]) {
        final w = PictureCrop(rect, sceneAspectRatio).windowFor(aspect);
        expect(inside.contains(w.topLeft), isTrue, reason: '$rect $aspect');
        expect(inside.contains(w.bottomRight), isTrue, reason: '$rect $aspect');
        expect(w.contains(rect.center), isTrue, reason: '$rect $aspect');
        expect(w.width * sceneAspectRatio / w.height, closeTo(aspect, 1e-6));
      }
    }
  });
}
