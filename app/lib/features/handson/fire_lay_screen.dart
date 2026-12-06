import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/fire_lays.dart';
import '../../domain/handson/hands_on.dart';
import '../../state/providers.dart';
import 'step_player.dart';

Future<void> showFireLays(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const FireLayScreen()));

/// Drei Feuerarten zum Nachbauen: Das Holz fällt Schritt für Schritt an
/// seinen Platz, am Ende brennt es.
class FireLayScreen extends ConsumerStatefulWidget {
  const FireLayScreen({super.key});

  @override
  ConsumerState<FireLayScreen> createState() => _FireLayScreenState();
}

class _FireLayScreenState extends ConsumerState<FireLayScreen> {
  FireLay _lay = FireLay.tipi;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(handsOnById('fire').title.of(s))),
      body: ListView(
        key: const ValueKey('fire-lays'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(fireLaysIntro.of(s)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final lay in FireLay.values)
                ChoiceChip(
                  key: ValueKey('fire-lay-${lay.name}'),
                  label: Text(lay.title.of(s)),
                  selected: lay == _lay,
                  onSelected: (_) => setState(() => _lay = lay),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_lay.use.of(s), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          StepPlayer(
            // Neuer Zustand je Feuerart: beginnt wieder bei Schritt 0.
            key: ValueKey('fire-player-${_lay.name}'),
            id: 'fire',
            steps: _lay.steps,
            aspectRatio: 100 / 66,
            painter: (step, t, loop, dark) => FireLayPainter(
              lay: _lay,
              step: step,
              t: t,
              loop: loop,
              dark: dark,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Text(
                HandsOnTexts.safety.of(s),
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(fireLaysSafety.of(s)),
        ],
      ),
    );
  }
}

enum _Wood { tinder, kindling, stick, log }

/// Ein Holzstück im Seitenbild: als Stange von a nach b, oder als
/// Stirnseite (Kreis), wenn es auf den Betrachter zeigt.
class _Piece {
  const _Piece.bar(this.a, this.b, this.wood, this.step) : endOn = false, r = 0;
  const _Piece.end(this.a, this.r, this.step)
    : b = Offset.zero,
      wood = _Wood.log,
      endOn = true;

  final Offset a;
  final Offset b;

  /// Radius der Stirnseite.
  final double r;
  final _Wood wood;
  final int step;
  final bool endOn;
}

const _ground = 56.0;

List<_Piece> _pieces(FireLay lay) {
  switch (lay) {
    case FireLay.tipi:
      return [
        const _Piece.bar(
          Offset(50, _ground - 2),
          Offset(50, _ground - 2),
          _Wood.tinder,
          1,
        ),
        for (var i = 0; i < 7; i++)
          _Piece.bar(
            Offset(40 + i * 3.3, _ground),
            const Offset(50, 27),
            _Wood.kindling,
            2,
          ),
        for (final x in [31.0, 38.0, 62.0, 69.0])
          _Piece.bar(Offset(x, _ground), const Offset(50, 22), _Wood.stick, 3),
      ];
    case FireLay.logCabin:
      return [
        const _Piece.bar(
          Offset(50, _ground - 2),
          Offset(50, _ground - 2),
          _Wood.tinder,
          1,
        ),
        for (var i = 0; i < 5; i++)
          _Piece.bar(
            Offset(44 + i * 3, _ground),
            const Offset(50, _ground - 16),
            _Wood.kindling,
            1,
          ),
        const _Piece.end(Offset(31, _ground - 5), 5, 2),
        const _Piece.end(Offset(69, _ground - 5), 5, 2),
        const _Piece.bar(
          Offset(24, _ground - 12.75),
          Offset(76, _ground - 12.75),
          _Wood.log,
          3,
        ),
        const _Piece.end(Offset(33, _ground - 19.7), 4.2, 4),
        const _Piece.end(Offset(67, _ground - 19.7), 4.2, 4),
        const _Piece.bar(
          Offset(27, _ground - 24.85),
          Offset(73, _ground - 24.85),
          _Wood.stick,
          4,
        ),
      ];
    case FireLay.upsideDown:
      return [
        for (final x in [35.0, 45.0, 55.0, 65.0])
          _Piece.end(Offset(x, _ground - 5), 5, 1),
        const _Piece.bar(
          Offset(26, _ground - 12.75),
          Offset(74, _ground - 12.75),
          _Wood.log,
          2,
        ),
        const _Piece.bar(
          Offset(29, _ground - 16.45),
          Offset(71, _ground - 16.45),
          _Wood.stick,
          3,
        ),
        for (final x in [38.0, 46.0, 54.0, 62.0])
          _Piece.end(Offset(x, _ground - 19), 1.6, 3),
        const _Piece.bar(
          Offset(33, _ground - 21.05),
          Offset(67, _ground - 21.05),
          _Wood.kindling,
          3,
        ),
        const _Piece.bar(
          Offset(50, _ground - 22.5),
          Offset(50, _ground - 22.5),
          _Wood.tinder,
          4,
        ),
      ];
  }
}

/// Wo die Flammen am Ende sitzen und wie groß sie sind.
(Offset, double) _flame(FireLay lay) => switch (lay) {
  FireLay.tipi => (const Offset(50, _ground - 1), 1.0),
  FireLay.logCabin => (const Offset(50, _ground - 2), 0.85),
  FireLay.upsideDown => (const Offset(50, _ground - 22), 0.7),
};

class FireLayPainter extends CustomPainter {
  FireLayPainter({
    required this.lay,
    required this.step,
    required this.t,
    required this.loop,
    required this.dark,
  });

  final FireLay lay;
  final int step;
  final double t;
  final double loop;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 100;
    canvas.save();
    canvas.scale(k);

    // Boden.
    canvas.drawRect(
      const Rect.fromLTRB(0, _ground, 100, 66),
      Paint()..color = dark ? const Color(0xFF3B3328) : const Color(0xFFCDB99A),
    );
    final lit = step == lay.steps.length - 1;

    // Glut-Schein auf dem Boden.
    if (lit) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(50, _ground + 1),
          width: 60,
          height: 10,
        ),
        Paint()
          ..color = const Color(0xFFFF9A3C).withValues(alpha: 0.35 * t)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }

    if (step >= 0) {
      _stones(canvas, back: true);
      _bucket(canvas);
    }

    for (final p in _pieces(lay)) {
      if (p.step > step) continue;
      final appear = p.step == step ? t : 1.0;
      canvas.save();
      canvas.translate(0, -(1 - appear) * 14);
      _drawPiece(canvas, p, appear, lit);
      canvas.restore();
    }

    if (lit) _flames(canvas);
    if (step >= 0) _stones(canvas, back: false);
    canvas.restore();
  }

  void _stones(Canvas canvas, {required bool back}) {
    final base = dark ? const Color(0xFF7A7A78) : const Color(0xFF9C9A95);
    final rnd = math.Random(back ? 3 : 7);
    final y = back ? _ground - 1.5 : _ground + 2.5;
    for (var x = 18.0; x <= 82; x += 7.5) {
      final w = 7 + rnd.nextDouble() * 2;
      final h = back ? 4 + rnd.nextDouble() : 5 + rnd.nextDouble() * 1.5;
      final r = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
      canvas.drawOval(
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(base, Colors.white, 0.25)!,
              Color.lerp(base, Colors.black, 0.3)!,
            ],
          ).createShader(r),
      );
    }
  }

  void _bucket(Canvas canvas) {
    final r = Rect.fromLTRB(87, _ground - 9, 96, _ground + 1);
    final path = Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.right, r.top)
      ..lineTo(r.right - 1, r.bottom)
      ..lineTo(r.left + 1, r.bottom)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF5B8FC7));
    canvas.drawRect(
      Rect.fromLTRB(r.left, r.top, r.right, r.top + 1.2),
      Paint()..color = const Color(0xFF9CC4F0),
    );
    canvas.drawArc(
      Rect.fromLTRB(r.left + 0.5, r.top - 4, r.right - 0.5, r.top + 2),
      math.pi,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = const Color(0xFF3A4A5A),
    );
  }

  void _drawPiece(Canvas canvas, _Piece p, double alpha, bool lit) {
    final bark = dark ? const Color(0xFF6B4A2E) : const Color(0xFF7A5232);
    final wood = const Color(0xFFD9B47E);
    if (p.endOn) {
      final r = p.r;
      canvas.drawCircle(p.a, r, Paint()..color = bark.withValues(alpha: alpha));
      canvas.drawCircle(
        p.a,
        r * 0.8,
        Paint()..color = wood.withValues(alpha: alpha),
      );
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.25
        ..color = const Color(0xFF9C7448).withValues(alpha: alpha);
      for (final f in [0.55, 0.3]) {
        canvas.drawCircle(p.a, r * f, ring);
      }
      return;
    }
    if (p.wood == _Wood.tinder) {
      final rnd = math.Random(11);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.45
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 26; i++) {
        final a = -math.pi * (0.1 + 0.8 * rnd.nextDouble());
        final l = 2.5 + rnd.nextDouble() * 3;
        final start = p.a + Offset((rnd.nextDouble() - 0.5) * 6, 1.5);
        paint.color = Color.lerp(
          const Color(0xFFE6C66A),
          const Color(0xFFB08A3E),
          rnd.nextDouble(),
        )!.withValues(alpha: alpha);
        canvas.drawLine(
          start,
          start + Offset(math.cos(a), math.sin(a)) * l,
          paint,
        );
      }
      return;
    }
    final width = switch (p.wood) {
      _Wood.kindling => 0.9,
      _Wood.stick => 1.9,
      _Wood.log => 5.5,
      _Wood.tinder => 0.5,
    };
    final paint = Paint()
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = bark.withValues(alpha: alpha);
    canvas.drawLine(p.a, p.b, paint);
    if (width > 1.5) {
      canvas.drawLine(
        p.a + Offset(0, -width * 0.2),
        p.b + Offset(0, -width * 0.2),
        Paint()
          ..strokeWidth = width * 0.25
          ..strokeCap = StrokeCap.round
          ..color = Color.lerp(
            bark,
            Colors.white,
            0.25,
          )!.withValues(alpha: alpha),
      );
    }
  }

  void _flames(Canvas canvas) {
    final (base, scale) = _flame(lay);
    final grow = t;
    for (var i = 0; i < 7; i++) {
      final phase = (loop + i * 0.17) % 1;
      final flick = 0.8 + 0.2 * math.sin(phase * 2 * math.pi);
      final dx = (i - 3) * 2.6 * scale;
      final h = (24 - (i - 3).abs() * 4.5) * scale * flick * grow;
      final w = (5.5 - (i - 3).abs() * 0.6) * scale;
      final b = base + Offset(dx, 0);
      final tip = b + Offset(math.sin(phase * 2 * math.pi) * 1.5, -h);
      final path = Path()
        ..moveTo(b.dx - w, b.dy)
        ..quadraticBezierTo(b.dx - w, b.dy - h * 0.5, tip.dx, tip.dy)
        ..quadraticBezierTo(b.dx + w, b.dy - h * 0.5, b.dx + w, b.dy)
        ..close();
      final rect = Rect.fromLTRB(b.dx - w, tip.dy, b.dx + w, b.dy);
      canvas.drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xFFFFE27A), Color(0xFFFF8C2B), Color(0xCCD9381E)],
            stops: [0, 0.55, 1],
          ).createShader(rect)
          ..blendMode = BlendMode.srcOver,
      );
    }
    canvas.drawCircle(
      base + Offset(0, -6 * scale),
      14 * scale,
      Paint()
        ..color = const Color(0xFFFFB347).withValues(alpha: 0.25 * t)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  @override
  bool shouldRepaint(FireLayPainter old) =>
      old.lay != lay ||
      old.step != step ||
      old.t != t ||
      old.loop != loop ||
      old.dark != dark;
}
