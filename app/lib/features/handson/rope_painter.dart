import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/handson/rope.dart';

/// Ein abgetastetes Seil: Punkte in Pixeln mit Höhe z.
class _Sampled {
  _Sampled(this.points, this.z, this.color);

  final List<Offset> points;
  final List<double> z;
  final int color;

  double get length {
    var l = 0.0;
    for (var i = 1; i < points.length; i++) {
      l += (points[i] - points[i - 1]).distance;
    }
    return l;
  }

  /// Nur die ersten [fraction] der Länge, am Ende genau abgeschnitten.
  _Sampled cut(double fraction) {
    if (fraction >= 1) return this;
    final target = length * fraction.clamp(0.0, 1.0);
    final p = <Offset>[points.first];
    final z = <double>[this.z.first];
    var l = 0.0;
    for (var i = 1; i < points.length; i++) {
      final d = (points[i] - points[i - 1]).distance;
      if (l + d >= target) {
        final t = d == 0 ? 0.0 : (target - l) / d;
        p.add(Offset.lerp(points[i - 1], points[i], t)!);
        z.add(this.z[i - 1] + (this.z[i] - this.z[i - 1]) * t);
        break;
      }
      l += d;
      p.add(points[i]);
      z.add(this.z[i]);
    }
    return _Sampled(p, z, color);
  }
}

/// Catmull-Rom-Kurve durch die Punkte, [perSegment] Stützstellen je
/// Abschnitt. z wird weich zwischen den Punkten übergeblendet.
List<(Offset, double)> sampleRope(List<RopePoint> pts, {int perSegment = 20}) {
  if (pts.length < 2) {
    return [for (final p in pts) (Offset(p.x, p.y), p.z)];
  }
  final out = <(Offset, double)>[];
  RopePoint at(int i) => pts[i.clamp(0, pts.length - 1)];
  for (var i = 0; i < pts.length - 1; i++) {
    final p0 = at(i - 1), p1 = at(i), p2 = at(i + 1), p3 = at(i + 2);
    for (var k = 0; k < perSegment; k++) {
      final t = k / perSegment;
      final t2 = t * t, t3 = t2 * t;
      double cr(double a, double b, double c, double d) =>
          0.5 *
          (2 * b +
              (-a + c) * t +
              (2 * a - 5 * b + 4 * c - d) * t2 +
              (-a + 3 * b - 3 * c + d) * t3);
      final s = t * t * (3 - 2 * t);
      out.add((
        Offset(cr(p0.x, p1.x, p2.x, p3.x), cr(p0.y, p1.y, p2.y, p3.y)),
        p1.z + (p2.z - p1.z) * s,
      ));
    }
  }
  final last = pts.last;
  out.add((Offset(last.x, last.y), last.z));
  return out;
}

/// Zeichnet Seile wie echte gedrehte Seile: dunkler Rand, Farbe, Glanz und
/// schräge Drehung. Kreuzungen stimmen, weil kurze Stücke nach Höhe z
/// sortiert gezeichnet werden. [progress] (0..1) legt fest, wie weit die
/// beweglichen Seilenden schon gelegt sind.
class RopePainter extends CustomPainter {
  RopePainter({
    required this.scene,
    required this.progress,
    required this.dark,
    this.showTip = true,
  });

  final RopeScene scene;
  final double progress;
  final bool dark;
  final bool showTip;

  static const _ropeColors = [
    (Color(0xFFE8833A), Color(0xFF8A3E0C), Color(0xFFFFC28A)),
    (Color(0xFF3F7CC4), Color(0xFF173C6B), Color(0xFF9CC4F0)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 100, size.height / scene.height);
    final dx = (size.width - 100 * scale) / 2;
    final dy = (size.height - scene.height * scale) / 2;
    Offset map(Offset p) => Offset(dx + p.dx * scale, dy + p.dy * scale);
    final width = 3.4 * scale;

    final ropes = <_Sampled>[];
    for (final strand in scene.strands) {
      final s = sampleRope(strand.points);
      final sampled = _Sampled(
        [for (final (p, _) in s) map(p)],
        [for (final (_, z) in s) z],
        strand.color,
      );
      ropes.add(strand.animated ? sampled.cut(progress) : sampled);
    }

    // Kurze Stücke, nach Höhe sortiert. Gleich hohe Stücke behalten die
    // Reihenfolge entlang des Seils.
    final chunks = <(double, int, int, int)>[]; // z, Seil, Index, Reihenfolge
    var order = 0;
    for (final (r, rope) in ropes.indexed) {
      for (var i = 1; i < rope.points.length; i++) {
        chunks.add(((rope.z[i - 1] + rope.z[i]) / 2, r, i, order++));
      }
    }
    chunks.sort((a, b) {
      final c = a.$1.compareTo(b.$1);
      return c != 0 ? c : a.$4.compareTo(b.$4);
    });

    final propPaint = _paintProp(canvas, size, scale, map);
    var propDrawn = scene.prop == RopeProp.none;

    // Schatten unter allen Seilen.
    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: dark ? 0.35 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 1.1
      ..strokeCap = StrokeCap.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 0.5);
    for (final rope in ropes) {
      if (rope.points.length < 2) continue;
      final path = Path()
        ..addPolygon([
          for (final p in rope.points) p + Offset(width * 0.25, width * 0.4),
        ], false);
      canvas.drawPath(path, shadow);
    }

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = width;
    final fill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = width * 0.74;
    final shine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..strokeWidth = width * 0.16;
    final twist = Paint()
      ..strokeWidth = math.max(1, width * 0.1)
      ..strokeCap = StrokeCap.round;

    // Seilenden rund zeichnen (Anfang und Ende jedes Seils).
    void endCap(_Sampled rope, int i) {
      final (base, edge, _) = _ropeColors[rope.color];
      final p = rope.points[i];
      canvas.drawCircle(p, width / 2, Paint()..color = edge);
      canvas.drawCircle(p, width * 0.37, Paint()..color = base);
    }

    // Abstand entlang des Seils für die Drehung.
    final along = [
      for (final rope in ropes)
        () {
          final d = <double>[0];
          for (var i = 1; i < rope.points.length; i++) {
            d.add(d.last + (rope.points[i] - rope.points[i - 1]).distance);
          }
          return d;
        }(),
    ];

    for (final (z, r, i, _) in chunks) {
      if (!propDrawn && z >= 0) {
        propPaint();
        propDrawn = true;
      }
      final rope = ropes[r];
      final (base, edge, light) = _ropeColors[rope.color];
      final a = rope.points[i - 1];
      final b = rope.points[i];
      if ((b - a).distance < 0.01) continue;
      // Ein Hauch Überlappung nach vorn schließt Lücken in Kurven, ohne
      // dass der Rand quer über das vorige Stück läuft.
      final dir = (b - a) / (b - a).distance;
      final b2 = b + dir * 0.6;
      final a2 = a - dir * 0.2;
      if (i == 1) endCap(rope, 0);
      canvas.drawLine(a2, b2, outline..color = edge);
      canvas.drawLine(a2, b2, fill..color = base);
      final n = Offset(-dir.dy, dir.dx);
      canvas.drawLine(
        a2 - n * width * 0.16,
        b2 - n * width * 0.16,
        shine..color = light.withValues(alpha: 0.7),
      );
      // Schräge Rillen alle 0,9 Seilbreiten.
      final step = width * 0.9;
      final d0 = along[r][i - 1], d1 = along[r][i];
      var k = (d0 / step).ceil() * step;
      while (k < d1) {
        final t = (k - d0) / (d1 - d0);
        final p = Offset.lerp(a, b, t)!;
        canvas.drawLine(
          p + n * width * 0.34 - dir * width * 0.18,
          p - n * width * 0.34 + dir * width * 0.18,
          twist..color = edge.withValues(alpha: 0.55),
        );
        k += step;
      }
      if (i == rope.points.length - 1) endCap(rope, i);
    }
    if (!propDrawn) propPaint();

    // Spitze des Seils, das gerade gelegt wird, leuchtet.
    if (showTip && progress > 0 && progress < 1) {
      for (final (k, strand) in scene.strands.indexed) {
        if (!strand.animated || ropes[k].points.isEmpty) continue;
        final tip = ropes[k].points.last;
        canvas.drawCircle(
          tip,
          width * 1.3,
          Paint()
            ..color = const Color(0xFFFFE08A).withValues(alpha: 0.75)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, width * 0.6),
        );
        endCap(ropes[k], ropes[k].points.length - 1);
      }
    }
  }

  /// Liefert eine Funktion, die Pfahl, Stange oder Hering zeichnet.
  VoidCallback _paintProp(
    Canvas canvas,
    Size size,
    double scale,
    Offset Function(Offset) map,
  ) {
    switch (scene.prop) {
      case RopeProp.none:
        return () {};
      case RopeProp.pole:
        return () {
          final top = map(Offset(scene.propX, 0));
          final bottom = map(Offset(scene.propX, scene.height));
          final w = 13 * scale;
          final rect = Rect.fromLTRB(
            top.dx - w / 2,
            top.dy,
            top.dx + w / 2,
            bottom.dy,
          );
          canvas.drawRect(
            rect,
            Paint()
              ..shader = const LinearGradient(
                colors: [
                  Color(0xFF5B3F28),
                  Color(0xFFA27B55),
                  Color(0xFF4A3220),
                ],
                stops: [0, 0.45, 1],
              ).createShader(rect),
          );
          final grain = Paint()
            ..color = const Color(0x553A2614)
            ..strokeWidth = 1;
          for (var y = rect.top + 6; y < rect.bottom; y += 14 * scale) {
            canvas.drawLine(
              Offset(rect.left + w * 0.2, y),
              Offset(rect.left + w * 0.35, y + 6 * scale),
              grain,
            );
          }
        };
      case RopeProp.bar:
        return () {
          final left = map(Offset(0, scene.propY));
          final right = map(Offset(100, scene.propY));
          final h = 9 * scale;
          final rect = Rect.fromLTRB(
            left.dx,
            left.dy - h / 2,
            right.dx,
            left.dy + h / 2,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, Radius.circular(h / 2)),
            Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFA27B55), Color(0xFF5B3F28)],
              ).createShader(rect),
          );
        };
      case RopeProp.peg:
        return () {
          final top = map(Offset(scene.propX, scene.propY));
          final ground = map(Offset(0, scene.propY + 14));
          final groundRight = map(Offset(100, scene.propY + 14));
          // Boden.
          canvas.drawRect(
            Rect.fromLTRB(ground.dx, ground.dy, groundRight.dx, size.height),
            Paint()
              ..color = dark
                  ? const Color(0xFF3D4A33)
                  : const Color(0xFFB9C9A0),
          );
          final w = 4 * scale;
          final path = Path()
            ..moveTo(top.dx - w, top.dy)
            ..lineTo(top.dx + w, top.dy)
            ..lineTo(top.dx + w * 0.6, ground.dy + 8 * scale)
            ..lineTo(top.dx, ground.dy + 12 * scale)
            ..lineTo(top.dx - w * 0.6, ground.dy + 8 * scale)
            ..close();
          canvas.drawPath(path, Paint()..color = const Color(0xFF8E9399));
          canvas.drawRect(
            Rect.fromLTWH(
              top.dx - w * 1.4,
              top.dy - 2 * scale,
              w * 2.8,
              3 * scale,
            ),
            Paint()..color = const Color(0xFF6E737A),
          );
        };
    }
  }

  @override
  bool shouldRepaint(RopePainter old) =>
      old.scene != scene ||
      old.progress != progress ||
      old.dark != dark ||
      old.showTip != showTip;
}

/// Anteil der Seillänge bis zum Punkt [pointIndex] (0..1), passend zur
/// Abtastung im Painter.
double ropeFraction(RopeStrand strand, int pointIndex, {int perSegment = 20}) {
  final s = sampleRope(strand.points, perSegment: perSegment);
  double len(int upto) {
    var l = 0.0;
    for (var i = 1; i <= upto && i < s.length; i++) {
      l += (s[i].$1 - s[i - 1].$1).distance;
    }
    return l;
  }

  final total = len(s.length - 1);
  if (total == 0) return 1;
  return (len(pointIndex * perSegment) / total).clamp(0.0, 1.0);
}
