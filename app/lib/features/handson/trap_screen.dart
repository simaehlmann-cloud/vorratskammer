import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/hands_on.dart';
import '../../domain/handson/trap_principles.dart';
import '../../l10n/bi.dart';
import '../../l10n/strings.dart';
import '../../state/providers.dart';
import 'step_player.dart';

Future<void> showTrapPrinciples(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const TrapScreen()));

/// Fallen nur als Prinzip: Skizzen, die einmal ablaufen, mit
/// Rechtshinweis vorneweg.
class TrapScreen extends ConsumerWidget {
  const TrapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(handsOnById('traps').title.of(s))),
      body: ListView(
        key: const ValueKey('traps'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            key: const ValueKey('traps-legal'),
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.gavel, color: theme.colorScheme.onErrorContainer),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TrapTexts.legalTitle.of(s),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          TrapTexts.legal.of(s),
                          style: TextStyle(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(TrapTexts.intro.of(s)),
          const SizedBox(height: 12),
          for (final p in TrapPrinciple.values) _PrincipleCard(p: p, s: s),
          const SizedBox(height: 8),
          Text(TrapTexts.betterTitle.of(s), style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final b in TrapTexts.better)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(b.of(s))),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Text(TrapTexts.sources.of(s), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _PrincipleCard extends StatefulWidget {
  const _PrincipleCard({required this.p, required this.s});

  final TrapPrinciple p;
  final S s;

  @override
  State<_PrincipleCard> createState() => _PrincipleCardState();
}

class _PrincipleCardState extends State<_PrincipleCard>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
    value: 1,
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      if (loopAnimationsAllowed(context)) _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final p = widget.p;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: dark ? const Color(0xFF2B2F27) : const Color(0xFFF1EEE4),
            child: AspectRatio(
              aspectRatio: 100 / 62,
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  key: ValueKey('trap-${p.name}'),
                  painter: TrapPainter(
                    principle: p,
                    t: _c.value,
                    dark: dark,
                    label: (b) => b.of(s),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title.of(s), style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(p.how.of(s)),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.block, size: 18, color: theme.colorScheme.error),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        p.law.of(s),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: ValueKey('trap-replay-${p.name}'),
              onPressed: () => _c.forward(from: 0),
              icon: const Icon(Icons.replay),
              label: Text(TrapTexts.replay.of(s)),
            ),
          ),
        ],
      ),
    );
  }
}

double _seg(double t, double a, double b) =>
    Curves.easeInOut.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// Skizzen der drei Prinzipien im Raster 100 × 62. [t] 0..1 spielt den
/// Ablauf einmal ab; bei 1 steht der Endzustand.
class TrapPainter extends CustomPainter {
  TrapPainter({
    required this.principle,
    required this.t,
    required this.dark,
    required this.label,
  });

  final TrapPrinciple principle;
  final double t;
  final bool dark;
  final String Function(Bi) label;

  Color get ink => dark ? const Color(0xFFE6E1D3) : const Color(0xFF3B3528);
  Color get wood => dark ? const Color(0xFFB08A5B) : const Color(0xFF8A6239);
  Color get accent => const Color(0xFFD9822B);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 100;
    canvas.save();
    canvas.scale(k);
    switch (principle) {
      case TrapPrinciple.deadfall:
        _deadfall(canvas);
      case TrapPrinciple.snare:
        _snare(canvas);
      case TrapPrinciple.fishTrap:
        _fishTrap(canvas);
    }
    canvas.restore();
  }

  void _text(
    Canvas canvas,
    Bi b,
    Offset at, {
    Color? color,
    bool center = true,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: label(b),
        style: TextStyle(
          fontSize: 3.6,
          fontWeight: FontWeight.w600,
          color: color ?? ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
  }

  void _pointer(Canvas canvas, Offset tip, double alpha) {
    if (alpha <= 0) return;
    final p = Paint()..color = accent.withValues(alpha: alpha);
    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(tip.dx + 3, tip.dy - 6)
        ..lineTo(tip.dx + 1.2, tip.dy - 5.6)
        ..lineTo(tip.dx + 3.4, tip.dy - 11)
        ..lineTo(tip.dx + 1.4, tip.dy - 11.6)
        ..lineTo(tip.dx - 0.6, tip.dy - 6.2)
        ..lineTo(tip.dx - 2.4, tip.dy - 7)
        ..close(),
      p,
    );
  }

  void _ground(Canvas canvas, double y) {
    canvas.drawLine(
      Offset(4, y),
      Offset(96, y),
      Paint()
        ..color = ink.withValues(alpha: 0.5)
        ..strokeWidth = 0.8,
    );
    final grass = Paint()
      ..color = const Color(0xFF6F8F4A)
      ..strokeWidth = 0.6
      ..strokeCap = StrokeCap.round;
    for (var x = 6.0; x < 96; x += 7.3) {
      canvas.drawLine(Offset(x, y), Offset(x - 1, y - 2.2), grass);
      canvas.drawLine(Offset(x + 1, y), Offset(x + 1.8, y - 2.6), grass);
    }
  }

  void _stick(Canvas canvas, Offset a, Offset b, [double w = 1.6]) {
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = wood
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round,
    );
  }

  void _deadfall(Canvas canvas) {
    const groundY = 50.0;
    _ground(canvas, groundY);
    final touch = _seg(t, 0.30, 0.45);
    final fall = _seg(t, 0.48, 0.62);

    // Last: dreht um ihr rechtes Ende auf dem Boden.
    const pivot = Offset(82, groundY);
    const len = 54.0;
    final up = math.asin((groundY - 26) / len);
    final angle = up * (1 - fall);
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(angle);
    final stone = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-len, -6, len, 6),
      const Radius.circular(2.4),
    );
    canvas.drawRRect(
      stone,
      Paint()..color = dark ? const Color(0xFF8E9289) : const Color(0xFF9A9D94),
    );
    canvas.drawRRect(
      stone,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = ink.withValues(alpha: 0.6),
    );
    canvas.restore();

    // Stütze und Auslöser kippen weg.
    final propTop = Offset(31, groundY - (groundY - 26) * (1 - fall) - 3);
    final propBase = Offset(31 - 10 * fall, groundY);
    _stick(canvas, propBase, propTop + Offset(-14 * fall, 6 * fall));
    final trigEnd = Offset(50 - 6 * fall, groundY - 3 + 3 * fall);
    _stick(canvas, Offset(31 - 4 * fall, groundY - 3), trigEnd, 1.2);
    if (fall == 0) {
      // Kerbe, in der der Auslöser hängt
      canvas.drawCircle(
        const Offset(31, groundY - 3),
        1.1,
        Paint()..color = accent.withValues(alpha: 0.4 + 0.6 * touch),
      );
    }

    _pointer(
      canvas,
      Offset(50 + 8 * (1 - touch), groundY - 4 - 10 * (1 - touch)),
      1 - _seg(t, 0.62, 0.75),
    );

    _text(canvas, TrapTexts.weight, Offset(58, 22 + 22 * fall));
    _text(canvas, TrapTexts.prop, const Offset(20, 36));
    _text(canvas, TrapTexts.trigger, const Offset(44, 57));
  }

  void _snare(Canvas canvas) {
    const y = 34.0;
    _ground(canvas, 54);
    final pull = _seg(t, 0.35, 0.75);
    final r = 13 - 10 * pull;
    const eye = Offset(46, y);
    final c = Offset(eye.dx - r, y);

    // Pflock rechts, an dem die Schnur endet
    _stick(canvas, const Offset(86, 54), const Offset(86, 20), 2.6);

    final wire = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = dark ? const Color(0xFFC8CCD0) : const Color(0xFF5E6670);
    canvas.drawCircle(c, r, wire);
    canvas.drawCircle(eye, 1.6, wire..strokeWidth = 0.9);
    final end = Offset(84 - 8 * pull, y - 6 + 2 * pull);
    canvas.drawPath(
      Path()
        ..moveTo(eye.dx, eye.dy)
        ..quadraticBezierTo(66, y + 6 * (1 - pull), end.dx, end.dy),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = wire.color,
    );

    // Zugpfeil am Ende
    final a = _seg(t, 0.2, 0.35) * (1 - _seg(t, 0.8, 0.95));
    if (a > 0) {
      final p = Paint()
        ..color = accent.withValues(alpha: a)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      final from = Offset(62, y - 12);
      final to = Offset(74 + 4 * pull, y - 12);
      canvas.drawLine(from, to, p);
      canvas.drawPath(
        Path()
          ..moveTo(to.dx + 2.6, to.dy)
          ..lineTo(to.dx - 1, to.dy - 2.2)
          ..lineTo(to.dx - 1, to.dy + 2.2)
          ..close(),
        Paint()..color = accent.withValues(alpha: a),
      );
      _text(canvas, TrapTexts.pull, Offset(68, y - 17), color: accent);
    }
    _text(canvas, TrapTexts.loop, Offset(c.dx, y + r + 5));
  }

  void _fishTrap(Canvas canvas) {
    const top = 16.0, bottom = 48.0, left = 30.0, right = 90.0;
    const mid = (top + bottom) / 2;
    // Wasser
    canvas.drawRect(
      const Rect.fromLTWH(0, 8, 100, 50),
      Paint()
        ..color = (dark ? const Color(0xFF2D4A5A) : const Color(0xFFCFE3EC))
            .withValues(alpha: 0.7),
    );
    final mesh = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5
      ..color = ink.withValues(alpha: 0.35);
    for (var x = left + 6; x < right; x += 6) {
      canvas.drawLine(Offset(x, top), Offset(x, bottom), mesh);
    }
    for (var y = top + 6; y < bottom; y += 6) {
      canvas.drawLine(Offset(left, y), Offset(right, y), mesh);
    }
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = wood;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTRB(left, top, right, bottom),
        const Radius.circular(6),
      ),
      frame,
    );
    // Trichter
    final funnel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = accent;
    canvas.drawLine(const Offset(left, top), const Offset(48, mid - 3), funnel);
    canvas.drawLine(
      const Offset(left, bottom),
      const Offset(48, mid + 3),
      funnel,
    );

    // Fisch: schwimmt durch den Trichter und kreist dann in der Kammer.
    Offset pos;
    double dir;
    final inT = _seg(t, 0.05, 0.4);
    if (t < 0.4) {
      pos = Offset(6 + 50 * inT, mid);
      dir = 0;
    } else {
      final a = (t - 0.4) / 0.6 * 2 * math.pi * 1.3;
      pos = Offset(
        70 + 14 * math.cos(a - math.pi),
        mid + 9 * math.sin(a - math.pi),
      );
      dir = math.atan2(9 * math.cos(a - math.pi), -14 * math.sin(a - math.pi));
      // Übergang ohne Sprung vom Eintritt in die Kreisbahn
      final blend = _seg(t, 0.4, 0.5);
      pos = Offset.lerp(const Offset(56, mid), pos, blend)!;
    }
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(dir);
    final fish = Paint()..color = const Color(0xFF6E8FA3);
    canvas.drawOval(const Rect.fromLTWH(-4.5, -2, 9, 4), fish);
    canvas.drawPath(
      Path()
        ..moveTo(-4, 0)
        ..lineTo(-7.2, -2.2)
        ..lineTo(-7.2, 2.2)
        ..close(),
      fish,
    );
    canvas.drawCircle(const Offset(2.6, -0.5), 0.5, Paint()..color = ink);
    canvas.restore();

    _text(canvas, TrapTexts.funnel, const Offset(38, 54));
    _text(canvas, TrapTexts.chamber, const Offset(76, 11));
  }

  @override
  bool shouldRepaint(TrapPainter old) =>
      old.t != t || old.principle != principle || old.dark != dark;
}
