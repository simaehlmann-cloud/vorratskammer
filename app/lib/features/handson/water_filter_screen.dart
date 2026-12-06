import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/hands_on.dart';
import '../../domain/handson/water_filter.dart';
import '../../state/providers.dart';
import 'step_player.dart';

Future<void> showWaterFilter(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const WaterFilterScreen()));

class WaterFilterScreen extends ConsumerWidget {
  const WaterFilterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(handsOnById('water_filter').title.of(s))),
      body: ListView(
        key: const ValueKey('water-filter'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(waterFilterIntro.of(s)),
          const SizedBox(height: 12),
          StepPlayer(
            id: 'filter',
            steps: waterFilterSteps,
            aspectRatio: 1,
            painter: (step, t, loop, dark) =>
                WaterFilterPainter(step: step, t: t, loop: loop, dark: dark),
          ),
          const SizedBox(height: 12),
          Text(waterFilterSource.of(s), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Schichten von unten (Flaschenhals) nach oben: Schritt, oben, unten.
const _layers = [
  (1, 66.0, 77.0), // Stoff
  (2, 56.0, 66.0), // Holzkohle
  (3, 47.0, 56.0), // feiner Sand
  (3, 40.0, 47.0), // grober Sand
  (4, 31.0, 40.0), // Kies
];

class WaterFilterPainter extends CustomPainter {
  WaterFilterPainter({
    required this.step,
    required this.t,
    required this.loop,
    required this.dark,
  });

  final int step;
  final double t;
  final double loop;
  final bool dark;

  static Path bottle() => Path()
    ..moveTo(30, 8)
    ..lineTo(70, 8)
    ..lineTo(70, 56)
    ..cubicTo(70, 64, 56, 66, 55.5, 70)
    ..lineTo(55.5, 77)
    ..lineTo(44.5, 77)
    ..lineTo(44.5, 70)
    ..cubicTo(44, 66, 30, 64, 30, 56)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 100;
    canvas.save();
    canvas.scale(k);
    if (step == waterFilterSteps.length - 1) {
      _boil(canvas);
    } else {
      _filter(canvas);
    }
    canvas.restore();
  }

  double _appear(int layerStep) =>
      layerStep < step ? 1 : (layerStep == step ? t : 0);

  void _filter(Canvas canvas) {
    final b = bottle();
    final ink = dark ? const Color(0xFFCFD8DC) : const Color(0xFF455A64);

    // Aufhängung.
    final string = Paint()
      ..color = ink.withValues(alpha: 0.6)
      ..strokeWidth = 0.5;
    canvas.drawLine(const Offset(30, 8), const Offset(50, 0), string);
    canvas.drawLine(const Offset(70, 8), const Offset(50, 0), string);

    // Becher.
    final cup = Path()
      ..moveTo(38, 84)
      ..lineTo(62, 84)
      ..lineTo(60, 98)
      ..lineTo(40, 98)
      ..close();
    final pouring = step >= 5;
    if (pouring) {
      final level = 98 - 9 * (step == 5 ? t : 1.0);
      canvas.save();
      canvas.clipPath(cup);
      canvas.drawRect(
        Rect.fromLTRB(30, level, 70, 98),
        Paint()..color = const Color(0xFF8FC6EA).withValues(alpha: 0.85),
      );
      canvas.restore();
    }
    canvas.drawPath(
      cup,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = ink,
    );

    // Schichten im Flascheninneren.
    canvas.save();
    canvas.clipPath(b);
    canvas.drawPath(
      b,
      Paint()
        ..color = (dark ? Colors.white : const Color(0xFFDDEFF7)).withValues(
          alpha: dark ? 0.06 : 0.5,
        ),
    );
    for (final (i, (st, top, bottom)) in _layers.indexed) {
      final a = _appear(st);
      if (a <= 0) continue;
      // Zwei Schichten im selben Schritt nacheinander.
      final sub = (st == 3)
          ? (i == 2 ? (a * 2).clamp(0.0, 1.0) : ((a - 0.5) * 2).clamp(0.0, 1.0))
          : a;
      if (sub <= 0) continue;
      final y = bottom - (bottom - top) * sub;
      _layer(canvas, i, Rect.fromLTRB(28, y, 72, bottom));
    }
    if (pouring) {
      // Schmutzwasser oben, das langsam einsickert.
      final level = 31 - 14 * (step == 5 ? t : 1.0);
      canvas.drawRect(
        Rect.fromLTRB(28, level, 72, 31),
        Paint()..color = const Color(0xFF9C7A4A).withValues(alpha: 0.7),
      );
    }
    canvas.restore();

    // Flaschenwand mit Glanz.
    canvas.drawPath(
      b,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = ink,
    );
    canvas.drawLine(
      const Offset(33, 12),
      const Offset(33, 52),
      Paint()
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.6),
    );

    if (pouring) {
      // Braune Tropfen fallen oben hinein, klare unten heraus.
      for (var i = 0; i < 3; i++) {
        final p = (loop + i / 3) % 1;
        _drop(canvas, Offset(46 + i * 4, -2 + p * 16), const Color(0xFF9C7A4A));
        _drop(
          canvas,
          Offset(50, 78 + ((loop * 1.5 + i / 3) % 1) * 12),
          const Color(0xFF6FB3E0),
        );
      }
    }
  }

  void _drop(Canvas canvas, Offset c, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - 1.8)
      ..quadraticBezierTo(c.dx + 1.3, c.dy, c.dx, c.dy + 1)
      ..quadraticBezierTo(c.dx - 1.3, c.dy, c.dx, c.dy - 1.8);
    canvas.drawPath(path, Paint()..color = color);
  }

  void _layer(Canvas canvas, int i, Rect r) {
    final rnd = math.Random(i * 13 + 1);
    switch (i) {
      case 0: // Stoff
        canvas.drawRect(r, Paint()..color = const Color(0xFFF2EEE6));
        final p = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.3
          ..color = const Color(0xFFBDB6A8);
        for (var y = r.top + 1.5; y < r.bottom; y += 2) {
          final path = Path()..moveTo(r.left, y);
          for (var x = r.left; x < r.right; x += 3) {
            path.quadraticBezierTo(x + 0.75, y - 0.6, x + 1.5, y);
            path.quadraticBezierTo(x + 2.25, y + 0.6, x + 3, y);
          }
          canvas.drawPath(path, p);
        }
      case 1: // Holzkohle
        canvas.drawRect(r, Paint()..color = const Color(0xFF2B2B2B));
        for (var n = 0; n < 60; n++) {
          final c = Offset(
            r.left + rnd.nextDouble() * r.width,
            r.top + rnd.nextDouble() * r.height,
          );
          canvas.drawRect(
            Rect.fromCenter(center: c, width: 1.6, height: 1.1),
            Paint()
              ..color = Color.lerp(
                const Color(0xFF111111),
                const Color(0xFF555555),
                rnd.nextDouble(),
              )!,
          );
        }
      case 2 || 3: // Sand
        canvas.drawRect(
          r,
          Paint()
            ..color = i == 2
                ? const Color(0xFFE8D7A9)
                : const Color(0xFFD1B57C),
        );
        for (var n = 0; n < (i == 2 ? 140 : 80); n++) {
          canvas.drawCircle(
            Offset(
              r.left + rnd.nextDouble() * r.width,
              r.top + rnd.nextDouble() * r.height,
            ),
            i == 2 ? 0.25 : 0.45,
            Paint()..color = const Color(0xFF9E8152),
          );
        }
      default: // Kies
        canvas.drawRect(r, Paint()..color = const Color(0xFFBFC3C7));
        for (var y = r.top + 1.2; y < r.bottom + 1; y += 2.2) {
          for (var x = r.left + (rnd.nextDouble() * 2); x < r.right; x += 2.6) {
            final o = Rect.fromCenter(
              center: Offset(x, y),
              width: 2.2 + rnd.nextDouble() * 0.8,
              height: 1.7 + rnd.nextDouble() * 0.5,
            );
            canvas.drawOval(
              o,
              Paint()
                ..color = Color.lerp(
                  const Color(0xFF7E858C),
                  const Color(0xFFC9CDD1),
                  rnd.nextDouble(),
                )!,
            );
          }
        }
    }
  }

  /// Letzter Schritt: Topf auf dem Feuer, Wasser sprudelt.
  void _boil(Canvas canvas) {
    final a = t;
    // Flammen.
    for (var i = 0; i < 5; i++) {
      final ph = (loop + i * 0.2) % 1;
      final h = (10 + 3 * math.sin(ph * 2 * math.pi)) * a;
      final x = 38 + i * 6.0;
      final path = Path()
        ..moveTo(x - 3, 90)
        ..quadraticBezierTo(x - 3, 90 - h * 0.6, x, 90 - h)
        ..quadraticBezierTo(x + 3, 90 - h * 0.6, x + 3, 90)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xFFFFE27A), Color(0xFFFF8C2B), Color(0xCCD9381E)],
          ).createShader(Rect.fromLTRB(x - 3, 90 - h, x + 3, 90)),
      );
    }
    // Topf.
    final pot = RRect.fromRectAndCorners(
      const Rect.fromLTRB(26, 44, 74, 82),
      bottomLeft: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
    );
    canvas.drawRRect(
      pot,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF6E7378), Color(0xFFB8BEC4), Color(0xFF5A5F64)],
          stops: [0, 0.4, 1],
        ).createShader(pot.outerRect),
    );
    canvas.drawRect(
      const Rect.fromLTRB(24, 42, 76, 46),
      Paint()..color = const Color(0xFF4A4F54),
    );
    // Wasser mit Blasen.
    canvas.drawOval(
      const Rect.fromLTRB(27, 43, 73, 49),
      Paint()..color = const Color(0xFF8FC6EA),
    );
    final rnd = math.Random(5);
    for (var i = 0; i < 14; i++) {
      final ph = (loop * (1 + rnd.nextDouble()) + rnd.nextDouble()) % 1;
      final x = 30 + rnd.nextDouble() * 40;
      final r = (0.6 + ph * 1.4) * a;
      canvas.drawCircle(
        Offset(x, 46 + (rnd.nextDouble() - 0.5) * 3),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.4
          ..color = Colors.white.withValues(alpha: 1 - ph * 0.6),
      );
    }
    // Dampf.
    for (var i = 0; i < 3; i++) {
      final ph = (loop + i / 3) % 1;
      final path = Path()..moveTo(38 + i * 12.0, 40 - ph * 6);
      for (var j = 1; j <= 4; j++) {
        path.relativeQuadraticBezierTo(j.isEven ? 3 : -3, -2.5, 0, -5);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round
          ..color = (dark ? Colors.white : const Color(0xFF90A4AE)).withValues(
            alpha: (1 - ph) * 0.7 * a,
          ),
      );
    }
    // Uhr: 1 Minute.
    final clock = const Offset(84, 22);
    canvas.drawCircle(
      clock,
      9,
      Paint()..color = dark ? const Color(0xFF37474F) : Colors.white,
    );
    canvas.drawCircle(
      clock,
      9,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFF455A64),
    );
    canvas.drawArc(
      Rect.fromCircle(center: clock, radius: 7),
      -math.pi / 2,
      2 * math.pi * ((loop + 0.001) % 1) * a,
      true,
      Paint()..color = const Color(0xFF66BB6A).withValues(alpha: 0.8),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: '1′',
        style: TextStyle(
          fontSize: 6,
          fontWeight: FontWeight.w700,
          color: dark ? Colors.white : const Color(0xFF263238),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, clock - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(WaterFilterPainter old) =>
      old.step != step || old.t != t || old.loop != loop || old.dark != dark;
}
