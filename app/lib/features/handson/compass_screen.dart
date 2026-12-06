import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/compass.dart';
import '../../domain/handson/hands_on.dart';
import '../../state/providers.dart';

Future<void> showCompassTrainer(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CompassScreen()));

enum _Phase { setBearing, align, done }

/// Kompass-Übung zum Anfassen: erst am Ring die Marschzahl einstellen, dann
/// den ganzen Kompass drehen, bis die Nadel in der Hütte liegt.
class CompassScreen extends ConsumerStatefulWidget {
  const CompassScreen({super.key});

  @override
  ConsumerState<CompassScreen> createState() => _CompassScreenState();
}

class _CompassScreenState extends ConsumerState<CompassScreen> {
  int _task = 0;
  _Phase _phase = _Phase.setBearing;

  /// Eingestellte Marschzahl (Ring).
  double _bearing = 0;

  /// Drehung des ganzen Kompasses (Blickrichtung), 0 = Norden.
  double _body = 0;
  double? _lastAngle;

  bool get _allDone => _task >= compassTasks.length;
  int get _target => compassTasks[_task.clamp(0, compassTasks.length - 1)];

  void _onPanStart(Offset local, Size size) {
    _lastAngle = _angleAt(local, size);
  }

  double _angleAt(Offset local, Size size) {
    final c = size.center(Offset.zero);
    final v = local - c;
    return math.atan2(v.dx, -v.dy) * 180 / math.pi;
  }

  void _onPanUpdate(Offset local, Size size) {
    if (_lastAngle == null || _phase == _Phase.done || _allDone) return;
    final a = _angleAt(local, size);
    var delta = a - _lastAngle!;
    if (delta > 180) delta -= 360;
    if (delta < -180) delta += 360;
    _lastAngle = a;
    setState(() {
      if (_phase == _Phase.setBearing) {
        // Der Ring folgt dem Finger.
        _bearing = normalizeDeg(_bearing - delta);
        if (angleDistance(_bearing, _target.toDouble()) <= bearingTolerance) {
          _bearing = _target.toDouble();
          _phase = _Phase.align;
          _lastAngle = null;
          HapticFeedback.mediumImpact();
        }
      } else {
        _body = normalizeDeg(_body + delta);
        if (angleDistance(_body, _bearing) <= alignTolerance) {
          _body = _bearing;
          _phase = _Phase.done;
          _lastAngle = null;
          HapticFeedback.heavyImpact();
        }
      }
    });
  }

  void _next() {
    setState(() {
      _task++;
      _phase = _Phase.setBearing;
      _body = 0;
      _bearing = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    final instruction = _allDone
        ? CompassTexts.badge
        : switch (_phase) {
            _Phase.setBearing => CompassTexts.setBearing(_target),
            _Phase.align => CompassTexts.turnYourself,
            _Phase.done => CompassTexts.walk(_target),
          };

    return Scaffold(
      appBar: AppBar(title: Text(handsOnById('compass').title.of(s))),
      body: ListView(
        key: const ValueKey('compass'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(compassIntro.of(s)),
          const SizedBox(height: 12),
          if (!_allDone)
            Text(
              CompassTexts.task(_task + 1, compassTasks.length).of(s),
              style: theme.textTheme.labelLarge,
            ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: ColoredBox(
              color: dark ? const Color(0xFF2E3A2C) : const Color(0xFFE9EFDC),
              child: AspectRatio(
                aspectRatio: 1,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final size = box.biggest;
                    // Listener liest die Drehung direkt; der leere
                    // GestureDetector gewinnt das Ziehen gegen die
                    // scrollende Liste, damit die Seite stillhält.
                    return Listener(
                      key: const ValueKey('compass-dial'),
                      onPointerDown: (e) => _onPanStart(e.localPosition, size),
                      onPointerMove: (e) => _onPanUpdate(e.localPosition, size),
                      onPointerUp: (_) => _lastAngle = null,
                      onPointerCancel: (_) => _lastAngle = null,
                      child: GestureDetector(
                        onVerticalDragUpdate: (_) {},
                        onHorizontalDragUpdate: (_) {},
                        child: Semantics(
                          label:
                              '${CompassTexts.bearing.of(s)}: '
                              '${_bearing.round()}°',
                          child: CustomPaint(
                            size: size,
                            painter: CompassPainter(
                              bearing: _bearing,
                              body: _body,
                              highlightRing: _phase == _Phase.setBearing,
                              aligned: _phase == _Phase.done,
                              dark: dark,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${CompassTexts.bearing.of(s)}: ${_bearing.round()}° · '
              '${cardinal(_bearing).of(s)}',
              key: const ValueKey('compass-bearing'),
              style: theme.textTheme.titleMedium,
            ),
          ),
          Center(
            child: Text(
              CompassTexts.dragHint.of(s),
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            key: ValueKey('compass-phase-${_allDone ? 'badge' : _phase.name}'),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _phase == _Phase.done || _allDone
                  ? scheme.primaryContainer
                  : scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _allDone
                      ? Icons.military_tech
                      : (_phase == _Phase.done
                            ? Icons.check_circle
                            : Icons.touch_app_outlined),
                  color: scheme.primary,
                  size: _allDone ? 36 : 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    instruction.of(s),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_phase == _Phase.done && !_allDone)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                key: const ValueKey('compass-next'),
                onPressed: _next,
                icon: const Icon(Icons.chevron_right),
                iconAlignment: IconAlignment.end,
                label: Text(
                  _task == compassTasks.length - 1
                      ? HandsOnTexts.done.of(s)
                      : CompassTexts.nextTask.of(s),
                ),
              ),
            ),
          if (_allDone)
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                key: const ValueKey('compass-restart'),
                onPressed: () => setState(() {
                  _task = 0;
                  _phase = _Phase.setBearing;
                  _body = 0;
                  _bearing = 0;
                }),
                icon: const Icon(Icons.replay),
                label: Text(CompassTexts.restart.of(s)),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            CompassTexts.moreTitle.of(s),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          for (final p in CompassTexts.more)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(p.of(s))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Plattenkompass von oben. [body]: Drehung von Platte und Gehäuse,
/// [bearing]: eingestellte Marschzahl. Die Nadel zeigt immer nach oben
/// (Norden).
class CompassPainter extends CustomPainter {
  CompassPainter({
    required this.bearing,
    required this.body,
    required this.highlightRing,
    required this.aligned,
    required this.dark,
  });

  final double bearing;
  final double body;
  final bool highlightRing;
  final bool aligned;
  final bool dark;

  static double _rad(double deg) => deg * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 100;
    canvas.save();
    canvas.scale(k);
    const c = Offset(50, 52);
    final ink = dark ? Colors.white70 : const Color(0xFF37474F);

    // Norden der „Karte“.
    _text(canvas, 'N', const Offset(92, 6), 5, ink, bold: true);
    canvas.drawLine(
      const Offset(92, 16),
      const Offset(92, 10),
      Paint()
        ..color = ink
        ..strokeWidth = 0.6,
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(_rad(body));

    // Grundplatte.
    final plate = RRect.fromRectAndRadius(
      const Rect.fromLTRB(-19, -44, 19, 34),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      plate.shift(const Offset(0.8, 1.2)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
    );
    canvas.drawRRect(
      plate,
      Paint()..color = const Color(0xFFDCEBF5).withValues(alpha: 0.88),
    );
    canvas.drawRRect(
      plate,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = const Color(0xFF607D8B),
    );
    // Lineal links.
    for (var y = -40.0; y <= 30; y += 2) {
      final long = (y.round() % 10) == 0;
      canvas.drawLine(
        Offset(-19, y),
        Offset(long ? -15.5 : -17.3, y),
        Paint()
          ..strokeWidth = 0.3
          ..color = const Color(0xFF37474F),
      );
    }
    // Marschrichtungspfeil.
    final arrow = Path()
      ..moveTo(0, -42)
      ..lineTo(4, -34)
      ..lineTo(1.2, -34)
      ..lineTo(1.2, -22)
      ..lineTo(-1.2, -22)
      ..lineTo(-1.2, -34)
      ..lineTo(-4, -34)
      ..close();
    canvas.drawPath(
      arrow,
      Paint()
        ..color = aligned ? const Color(0xFF2E7D32) : const Color(0xFF37474F),
    );

    // Gehäuse mit Ring.
    const r = 17.0;
    canvas.drawCircle(
      Offset.zero,
      r + 3.2,
      Paint()
        ..color = highlightRing
            ? const Color(0xFF263238)
            : const Color(0xFF37474F),
    );
    if (highlightRing) {
      canvas.drawCircle(
        Offset.zero,
        r + 3.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = const Color(0xFFFFC107),
      );
    }
    canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xFFF7FBFD));
    // Index-Strich oben (an der Platte fest).
    canvas.drawLine(
      Offset(0, -(r + 3.2)),
      Offset(0, -(r + 5.5)),
      Paint()
        ..strokeWidth = 0.9
        ..color = const Color(0xFFD32F2F),
    );

    // Der Ring dreht sich gegen die Platte: Marschzahl oben am Index.
    canvas.save();
    canvas.rotate(_rad(-bearing));
    for (var d = 0; d < 360; d += 2) {
      final long = d % 10 == 0;
      final a = _rad(d.toDouble());
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(
        dir * (r + 3.2),
        dir * (r + (long ? 1.6 : 2.3)),
        Paint()
          ..strokeWidth = 0.25
          ..color = Colors.white,
      );
    }
    for (var d = 0; d < 360; d += 30) {
      final label = switch (d) {
        0 => 'N',
        90 => 'O',
        180 => 'S',
        270 => 'W',
        _ => '$d',
      };
      final a = _rad(d.toDouble());
      canvas.save();
      canvas.rotate(a);
      _text(
        canvas,
        label,
        Offset(0, -(r - 2.6)),
        d % 90 == 0 ? 3.0 : 2.2,
        d == 0 ? const Color(0xFFD32F2F) : const Color(0xFF263238),
        bold: d % 90 == 0,
      );
      canvas.restore();
    }
    // Nordlinien und die „Hütte“ (Einnordungspfeil).
    final meridian = Paint()
      ..strokeWidth = 0.25
      ..color = const Color(0xFFD32F2F).withValues(alpha: 0.5);
    for (final x in [-8.0, -4.0, 4.0, 8.0]) {
      final h = math.sqrt(r * r - x * x) - 4;
      canvas.drawLine(Offset(x, -h), Offset(x, h), meridian);
    }
    final hut = Path()
      ..moveTo(0, -12.5)
      ..lineTo(3.2, -7)
      ..lineTo(3.2, 9)
      ..lineTo(-3.2, 9)
      ..lineTo(-3.2, -7)
      ..close();
    canvas.drawPath(
      hut,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = const Color(0xFFD32F2F),
    );
    canvas.restore();
    canvas.restore();

    // Magnetnadel: immer nach Norden (oben).
    canvas.save();
    canvas.translate(c.dx, c.dy);
    final north = Path()
      ..moveTo(0, -11.5)
      ..lineTo(2, 0)
      ..lineTo(-2, 0)
      ..close();
    final south = Path()
      ..moveTo(0, 11.5)
      ..lineTo(2, 0)
      ..lineTo(-2, 0)
      ..close();
    canvas.drawPath(
      north.shift(const Offset(0.4, 0.6)),
      Paint()..color = Colors.black.withValues(alpha: 0.2),
    );
    canvas.drawPath(north, Paint()..color = const Color(0xFFE53935));
    canvas.drawPath(south, Paint()..color = const Color(0xFFECEFF1));
    canvas.drawPath(
      south,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.3
        ..color = const Color(0xFF90A4AE),
    );
    canvas.drawCircle(Offset.zero, 1, Paint()..color = const Color(0xFF455A64));
    canvas.restore();

    if (aligned) {
      // Blickrichtung als gestrichelte Linie ins Gelände.
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(_rad(body));
      final p = Paint()
        ..strokeWidth = 0.8
        ..color = const Color(0xFF2E7D32);
      for (var y = -46.0; y > -70; y -= 4) {
        canvas.drawLine(Offset(0, y), Offset(0, y - 2), p);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  void _text(
    Canvas canvas,
    String text,
    Offset center,
    double size,
    Color color, {
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(CompassPainter old) =>
      old.bearing != bearing ||
      old.body != body ||
      old.highlightRing != highlightRing ||
      old.aligned != aligned ||
      old.dark != dark;
}
