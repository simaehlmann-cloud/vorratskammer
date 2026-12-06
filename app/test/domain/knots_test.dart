import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/handson/hands_on.dart';
import 'package:vorratskammer/domain/handson/knots.dart';
import 'package:vorratskammer/domain/outdoor/forest_guide.dart';
import 'package:vorratskammer/features/common/guide_icons.dart';
import 'package:vorratskammer/features/handson/rope_painter.dart';

void main() {
  test('fünf Knoten, eindeutig, zweisprachig', () {
    expect(knots, hasLength(5));
    expect(knots.map((k) => k.id).toSet(), hasLength(knots.length));
    for (final k in knots) {
      for (final t in [
        k.title,
        k.use,
        k.check,
        for (final st in k.steps) st.text,
      ]) {
        expect(t.de.trim(), isNotEmpty, reason: k.id);
        expect(t.en.trim(), isNotEmpty, reason: k.id);
        expect(t.de, isNot(t.en), reason: k.id);
      }
    }
  });

  test('Schritte laufen vorwärts und enden am Seilende', () {
    for (final k in knots) {
      final moving = k.scene.strands.firstWhere((s) => s.animated);
      expect(k.steps.length, inInclusiveRange(3, 5), reason: k.id);
      var last = 0;
      for (final st in k.steps) {
        expect(st.untilPoint, greaterThan(last), reason: k.id);
        last = st.untilPoint;
      }
      expect(
        last,
        moving.points.length - 1,
        reason: '${k.id}: letzter Schritt',
      );
      // Jeder Schritt legt ein sichtbares Stück Seil.
      var prev = 0.0;
      for (final st in k.steps) {
        final f = ropeFraction(moving, st.untilPoint);
        expect(f - prev, greaterThan(0.05), reason: '${k.id} ${st.untilPoint}');
        prev = f;
      }
      expect(prev, closeTo(1, 1e-9));
    }
  });

  test('alle Punkte liegen im Bild', () {
    for (final k in knots) {
      for (final strand in k.scene.strands) {
        for (final p in strand.points) {
          expect(p.x, inInclusiveRange(0, 100), reason: k.id);
          expect(p.y, inInclusiveRange(0, k.scene.height), reason: k.id);
          expect(p.z, inInclusiveRange(-1, 1), reason: k.id);
        }
      }
    }
  });

  test('Kreuzknoten: zwei Seile, Achter und Palstek mit Kreuzungen', () {
    final reef = knots.firstWhere((k) => k.id == 'reef_knot');
    expect(reef.scene.strands.map((s) => s.color).toSet(), {0, 1});
    for (final k in knots) {
      final zs = k.scene.strands.expand((s) => s.points).map((p) => p.z);
      // Ohne „oben“ und „unten“ wäre es kein Knoten.
      expect(zs.any((z) => z > 0), isTrue, reason: k.id);
      expect(zs.any((z) => z < 0), isTrue, reason: k.id);
    }
  });

  test('Mitmach-Anleitungen: Symbole bekannt, im Wald verlinkt', () {
    for (final g in handsOnGuides) {
      expect(guideIcons.keys, contains(g.icon), reason: g.id);
      expect(g.title.de, isNot(g.title.en));
    }
    final linked = forestSpots.expand((s) => s.handsOn).toSet();
    expect(linked, contains('knots'));
    for (final id in linked) {
      expect(handsOnGuides.map((g) => g.id), contains(id));
    }
  });
}
