import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/kitchen/recipe.dart';
import '../../domain/outdoor/dutch_oven.dart';
import '../../l10n/strings.dart';
import '../../state/providers.dart';
import '../../core/feedback.dart';

/// Briketts-Rechner mit Bild (Deckel und Boden von oben, glühende
/// Briketts) und Zeitschaltuhr, die ans Drehen und Nachlegen erinnert.
/// Mit [initial] aus einem Rezept vorbelegt.
class DutchOvenCalculator extends ConsumerStatefulWidget {
  const DutchOvenCalculator({
    super.key,
    this.initial,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
  });

  final DutchOvenHeat? initial;
  final EdgeInsets margin;

  /// Uhr für die Zeitschaltuhr; Tests setzen eine eigene.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  @override
  ConsumerState<DutchOvenCalculator> createState() =>
      _DutchOvenCalculatorState();
}

class _DutchOvenCalculatorState extends ConsumerState<DutchOvenCalculator>
    with AutomaticKeepAliveClientMixin {
  // Die Liste darf Rechner und laufende Uhr beim Scrollen nicht verwerfen.
  @override
  bool get wantKeepAlive => true;

  int _inch = 12;
  late int _celsius = widget.initial?.celsius ?? 180;
  late HeatMode _mode = widget.initial?.mode ?? HeatMode.bake;
  bool _cold = false;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final split = briquettes(
      diameterInch: _inch,
      celsius: _celsius,
      mode: _mode,
      coldOrWindy: _cold,
    );

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(text, style: theme.textTheme.labelLarge),
    );

    return Card(
      key: const ValueKey('dutch-oven-calculator'),
      margin: widget.margin,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_fire_department_outlined,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.dutchOvenTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            label(s.dutchOvenSize),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final inch in dutchOvenSizes)
                  ChoiceChip(
                    key: ValueKey('do-size-$inch'),
                    label: Text(s.dutchOvenSizeLabel(inch, inchToCm(inch))),
                    selected: inch == _inch,
                    onSelected: (_) => setState(() => _inch = inch),
                  ),
              ],
            ),
            label(s.dutchOvenMode),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in HeatMode.values)
                  ChoiceChip(
                    key: ValueKey('do-mode-${m.name}'),
                    label: Text(s.heatMode(m)),
                    selected: m == _mode,
                    onSelected: (_) => setState(() => _mode = m),
                  ),
              ],
            ),
            label('${s.dutchOvenTemp}: ${s.celsiusLabel(_celsius)}'),
            Slider(
              key: const ValueKey('do-temp'),
              value: _celsius.toDouble(),
              min: minCelsius.toDouble(),
              max: maxCelsius.toDouble(),
              divisions: (maxCelsius - minCelsius) ~/ 10,
              label: s.celsiusLabel(_celsius),
              onChanged: (v) => setState(() => _celsius = v.round()),
            ),
            SwitchListTile(
              key: const ValueKey('do-cold'),
              contentPadding: EdgeInsets.zero,
              title: Text(s.dutchOvenCold),
              value: _cold,
              onChanged: (v) => setState(() => _cold = v),
            ),
            const SizedBox(height: 8),
            _BriquetteDiagram(split: split, inch: _inch, s: s),
            const SizedBox(height: 8),
            Center(
              child: Text(
                s.dutchOvenTotal(split.total),
                key: const ValueKey('do-total'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(s.dutchOvenNote, style: theme.textTheme.bodySmall),
            const Divider(height: 32),
            _CookingTimer(initialMinutes: widget.initial?.minutes ?? 45, s: s),
          ],
        ),
      ),
    );
  }
}

/// Deckel und Boden von oben, mit so vielen glühenden Briketts wie
/// berechnet. Die Glut flackert leicht.
class _BriquetteDiagram extends StatefulWidget {
  const _BriquetteDiagram({
    required this.split,
    required this.inch,
    required this.s,
  });

  final BriquetteSplit split;
  final int inch;
  final S s;

  @override
  State<_BriquetteDiagram> createState() => _BriquetteDiagramState();
}

class _BriquetteDiagramState extends State<_BriquetteDiagram>
    with SingleTickerProviderStateMixin {
  late final _glow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void initState() {
    super.initState();
    // Keine Dauer-Animation in Tests und bei „Bewegung reduzieren“.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduce && !_inTest) _glow.repeat();
    });
  }

  /// Widget-Tests warten auf Ruhe (pumpAndSettle); eine Dauer-Animation
  /// würde sie nie enden lassen.
  static final bool _inTest =
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final theme = Theme.of(context);
    Widget part(String title, int count, bool lid) => Expanded(
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: AnimatedBuilder(
              animation: _glow,
              builder: (_, _) => CustomPaint(
                painter: BriquettePainter(
                  count: count,
                  lid: lid,
                  scale: 0.7 + 0.3 * (widget.inch - 8) / 8,
                  phase: _glow.value,
                  dark: theme.brightness == Brightness.dark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: theme.textTheme.labelLarge),
          Text(
            s.briquetteCount(count),
            key: ValueKey(lid ? 'do-top' : 'do-bottom'),
            style: theme.textTheme.titleLarge,
          ),
        ],
      ),
    );
    return Semantics(
      label:
          '${s.dutchOvenLid}: ${s.briquetteCount(widget.split.top)}, '
          '${s.dutchOvenBottom}: ${s.briquetteCount(widget.split.bottom)}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            part(s.dutchOvenLid, widget.split.top, true),
            const SizedBox(width: 12),
            part(s.dutchOvenBottom, widget.split.bottom, false),
          ],
        ),
      ),
    );
  }
}

/// Dutch Oven von oben: beim Deckel der gusseiserne Deckel mit Griff und
/// Briketts darauf, beim Boden die Briketts im Ring und darüber der
/// Topfumriss (gestrichelt), damit man sieht, wohin sie gehören.
class BriquettePainter extends CustomPainter {
  BriquettePainter({
    required this.count,
    required this.lid,
    required this.scale,
    required this.phase,
    required this.dark,
  });

  final int count;
  final bool lid;
  final double scale;
  final double phase;
  final bool dark;

  /// Positionen der Briketts in Einheiten des Topfradius: zuerst ein Ring
  /// am Rand, was nicht passt, in einen inneren Ring (beim Deckel um den
  /// Griff herum).
  static List<Offset> layout(int count, {required bool lid}) {
    if (count <= 0) return const [];
    final outerR = lid ? 0.80 : 0.72;
    const innerR = 0.48;
    final outerMax = lid ? 14 : 12;
    final outer = math.min(count, outerMax);
    final inner = count - outer;
    final out = <Offset>[];
    void ring(int n, double r, double start) {
      for (var i = 0; i < n; i++) {
        final a = start + 2 * math.pi * i / n;
        out.add(Offset(math.cos(a) * r, math.sin(a) * r));
      }
    }

    ring(outer, outerR, -math.pi / 2);
    if (inner > 0) {
      // Was auch innen nicht passt, kommt in die Mitte (nur beim Boden;
      // auf dem Deckel sitzt dort der Griff).
      final innerMax = lid ? 10 : 9;
      final n = math.min(inner, innerMax);
      ring(n, innerR, -math.pi / 2 + math.pi / math.max(n, 1));
      final rest = inner - n;
      if (rest > 0) ring(rest, lid ? 0.3 : 0.2, 0);
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 * scale * 0.95;
    final iron = dark ? const Color(0xFF3A3A3C) : const Color(0xFF2B2B2D);

    // Boden: Aschebett und gestrichelter Topfumriss.
    if (!lid) {
      canvas.drawCircle(
        c,
        r * 1.02,
        Paint()
          ..color = dark ? const Color(0xFF4A4642) : const Color(0xFFD9D3CB),
      );
    } else {
      // Deckel: Gusseisen mit Rand und Schatten.
      canvas.drawCircle(
        c.translate(0, r * 0.04),
        r,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [iron.withValues(alpha: 1), const Color(0xFF151516)],
            stops: const [0.6, 1],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
      canvas.drawCircle(
        c,
        r * 0.92,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.05
          ..color = const Color(0xFF444446),
      );
      // Bügelgriff in der Mitte.
      final handle = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: r * 0.42, height: r * 0.12),
        Radius.circular(r * 0.06),
      );
      canvas.drawRRect(handle, Paint()..color = const Color(0xFF5A5A5E));
    }

    final bw = r * 0.17;
    final bh = r * 0.13;
    for (final (i, p) in layout(count, lid: lid).indexed) {
      final center = c + p * r;
      final flicker = 0.75 + 0.25 * math.sin(2 * math.pi * (phase + i * 0.137));
      canvas.drawCircle(
        center,
        bw * 0.95,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFF8A2A).withValues(alpha: 0.55 * flicker),
              const Color(0x00FF6A00),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: bw * 0.95)),
      );
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: bw, height: bh),
        Radius.circular(bh * 0.45),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(
                const Color(0xFF8E8A86),
                const Color(0xFFFFB066),
                0.25 * flicker,
              )!,
              const Color(0xFF4E4A47),
            ],
          ).createShader(rect.outerRect),
      );
      canvas.drawRRect(
        rect.deflate(bh * 0.18),
        Paint()
          ..color = Color.lerp(
            const Color(0xFFE2501B),
            const Color(0xFFFFC04D),
            flicker - 0.75,
          )!.withValues(alpha: 0.85),
      );
    }

    if (!lid) {
      final path = Path()
        ..addOval(Rect.fromCircle(center: c, radius: r * 0.86));
      final dash = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = dark ? Colors.white70 : const Color(0xFF2B2B2D);
      for (final metric in path.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 12) {
          canvas.drawPath(metric.extractPath(d, d + 7), dash);
        }
      }
      // Drei Füße des Topfes.
      for (var k = 0; k < 3; k++) {
        final a = -math.pi / 2 + k * 2 * math.pi / 3;
        canvas.drawCircle(
          c + Offset(math.cos(a), math.sin(a)) * r * 0.86,
          r * 0.05,
          Paint()..color = dark ? Colors.white54 : const Color(0xFF2B2B2D),
        );
      }
    }
  }

  @override
  bool shouldRepaint(BriquettePainter old) =>
      old.count != count ||
      old.lid != lid ||
      old.scale != scale ||
      old.phase != phase ||
      old.dark != dark;
}

/// Zeitschaltuhr: zählt die Garzeit herunter und meldet sich zum Drehen,
/// Nachlegen und am Ende. Rechnet mit der echten Uhrzeit, damit sie auch
/// nach einer Pause im Hintergrund stimmt.
class _CookingTimer extends StatefulWidget {
  const _CookingTimer({required this.initialMinutes, required this.s});

  final int initialMinutes;
  final S s;

  @override
  State<_CookingTimer> createState() => _CookingTimerState();
}

class _CookingTimerState extends State<_CookingTimer> {
  late int _minutes = widget.initialMinutes;
  Duration _before = Duration.zero;
  DateTime? _since;
  Timer? _ticker;
  final _fired = <TimerEvent>{};
  TimerEvent? _alert;

  bool get _running => _since != null;

  Duration get _elapsed =>
      _before +
      (_since == null
          ? Duration.zero
          : DutchOvenCalculator.now().difference(_since!));

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() => _since = DutchOvenCalculator.now());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _pause() {
    _ticker?.cancel();
    setState(() {
      _before = _elapsed;
      _since = null;
    });
  }

  void _reset() {
    _ticker?.cancel();
    setState(() {
      _before = Duration.zero;
      _since = null;
      _fired.clear();
      _alert = null;
    });
  }

  void _tick() {
    if (!mounted) return;
    final secs = _elapsed.inSeconds;
    TimerEvent? due;
    for (final e in dutchOvenSchedule(_minutes)) {
      if (e.minute * 60 <= secs && !_fired.contains(e)) {
        _fired.add(e);
        due = e;
      }
    }
    if (due != null) {
      buzz(context, Buzz.heavy);
      timerAlert(context);
      _alert = due;
      if (due.cue == TimerCue.done) {
        _ticker?.cancel();
        _before = Duration(minutes: _minutes);
        _since = null;
      }
    }
    setState(() {});
  }

  String _clock(Duration d) {
    final m = d.inMinutes;
    final sec = d.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = Duration(minutes: _minutes);
    var elapsed = _elapsed;
    if (elapsed > total) elapsed = total;
    final left = total - elapsed;
    final started = _running || _before > Duration.zero;
    final next = dutchOvenSchedule(_minutes)
        .where((e) => e.minute * 60 > elapsed.inSeconds)
        .firstOrNull;

    return Column(
      key: const ValueKey('do-timer'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.timer_outlined, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(s.timerTitle, style: theme.textTheme.titleMedium),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(s.timerMinutes, style: theme.textTheme.labelLarge),
            ),
            IconButton(
              key: const ValueKey('do-min-less'),
              tooltip: '−5',
              onPressed: started || _minutes <= 5
                  ? null
                  : () => setState(() => _minutes -= 5),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text(s.minutesLabel(_minutes), key: const ValueKey('do-min')),
            IconButton(
              key: const ValueKey('do-min-more'),
              tooltip: '+5',
              onPressed: started || _minutes >= 240
                  ? null
                  : () => setState(() => _minutes += 5),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: SizedBox(
            width: 168,
            height: 168,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: elapsed.inSeconds / total.inSeconds,
                  strokeWidth: 10,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _clock(left),
                      key: const ValueKey('do-clock'),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_alert case final alert?)
          Container(
            key: const ValueKey('do-alert'),
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  alert.cue == TimerCue.done
                      ? Icons.check_circle_outline
                      : Icons.rotate_right,
                  color: scheme.onTertiaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.timerCue(alert.cue),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onTertiaryContainer,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _alert = null),
                  child: Text(s.timerOk),
                ),
              ],
            ),
          )
        else if (next != null && left > Duration.zero)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              s.timerNext(
                s.timerCue(next.cue),
                _clock(Duration(minutes: next.minute) - elapsed),
              ),
              key: const ValueKey('do-next'),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            // Volle Breite, damit die Knöpfe mittig stehen.
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                key: const ValueKey('do-startstop'),
                onPressed: left == Duration.zero
                    ? null
                    : (_running ? _pause : _start),
                icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                label: Text(
                  _running
                      ? s.timerPause
                      : (started ? s.timerResume : s.timerStart),
                ),
              ),
              OutlinedButton(
                key: const ValueKey('do-reset'),
                onPressed: started ? _reset : null,
                child: Text(s.timerReset),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(s.timerKeepOpen, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
