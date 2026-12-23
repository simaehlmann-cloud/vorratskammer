import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/handson/first_aid.dart';
import '../common/health_notice.dart';
import '../../domain/handson/hands_on.dart';
import '../../l10n/bi.dart';
import '../../state/providers.dart';
import 'step_player.dart';
import '../../core/feedback.dart';

Future<void> showFirstAid(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const FirstAidScreen()));

/// Erste Hilfe zum Üben: Prüfen, Rufen, Drücken mit Takt-Trainer, der
/// Notruf als Karten zum Aufklappen und die stabile Seitenlage.
class FirstAidScreen extends ConsumerWidget {
  const FirstAidScreen({super.key});

  /// Unter dieser Höhe (Platz unter den Reitern) steht der
  /// Gesundheitshinweis in einer Zeile.
  static const compactBelow = 560.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    Widget heading(Bi text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(text.of(s), style: theme.textTheme.titleLarge),
    );
    final title = handsOnById('first_aid').title.of(s);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            IconButton(
              key: const ValueKey('exercise-info'),
              tooltip: HandsOnTexts.info.of(s),
              icon: const Icon(Icons.info_outline),
              onPressed: () => showExerciseInfo(context, title, [
                ...infoSection(context, null, FirstAidTexts.intro.of(s)),
                Text(
                  FirstAidTexts.source.of(s),
                  style: theme.textTheme.bodySmall,
                ),
              ]),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(
                key: const ValueKey('tab-cpr'),
                text: FirstAidTexts.tabTrainer.of(s),
              ),
              Tab(
                key: const ValueKey('tab-steps'),
                text: FirstAidTexts.tabSteps.of(s),
              ),
              Tab(
                key: const ValueKey('tab-recovery'),
                text: FirstAidTexts.tabRecovery.of(s),
              ),
            ],
          ),
        ),
        // Der Hinweis steht über allen drei Reitern und scrollt nicht mit,
        // so ist er auch beim Takt-Trainer im Vollbild immer zu sehen.
        body: LayoutBuilder(
          builder: (context, box) => Column(
            children: [
              SafeArea(
                top: false,
                bottom: false,
                // Wenig Höhe (kleines Handy, quer): eine Zeile, damit der
                // Takt-Trainer weiter ohne Scrollen passt.
                child: HealthNotice(
                  compact: box.maxHeight < compactBelow || largeText(context),
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                ),
              ),
              Expanded(
                child: TabBarView(
                  key: const ValueKey('first-aid'),
                  children: [
                    const SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: ExerciseViewport(child: CprTrainer()),
                      ),
                    ),
                    ListView(
                      key: const ValueKey('first-aid-steps'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                      children: [
                        heading(FirstAidTexts.cprTitle),
                        for (final (i, step) in FirstAidTexts.cprSteps.indexed)
                          _NumberedRow(n: i + 1, text: step.of(s)),
                        heading(FirstAidTexts.callTitle),
                        Text(FirstAidTexts.callIntro.of(s)),
                        const SizedBox(height: 8),
                        for (final (id, q, a) in FirstAidTexts.callQuestions)
                          Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ExpansionTile(
                              key: ValueKey('call-$id'),
                              leading: const Icon(Icons.phone_in_talk_outlined),
                              title: Text(q.of(s)),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                12,
                              ),
                              expandedAlignment: Alignment.centerLeft,
                              children: [Text(a.of(s))],
                            ),
                          ),
                      ],
                    ),
                    ListView(
                      key: const ValueKey('first-aid-recovery'),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                      children: [
                        heading(FirstAidTexts.recoveryTitle),
                        for (final (i, step)
                            in FirstAidTexts.recoverySteps.indexed)
                          _NumberedRow(n: i + 1, text: step.of(s)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberedRow extends StatelessWidget {
  const _NumberedRow({required this.n, required this.text});

  final int n;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 12,
          child: Text('$n', style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

/// Takt-Trainer: Die Hände drücken im Takt von 110 pro Minute, du tippst
/// mit und siehst deinen Takt.
class CprTrainer extends ConsumerStatefulWidget {
  const CprTrainer({super.key});

  /// Uhr für den Takt; Tests setzen eine eigene.
  @visibleForTesting
  static DateTime Function() now = DateTime.now;

  @override
  ConsumerState<CprTrainer> createState() => _CprTrainerState();
}

class _CprTrainerState extends ConsumerState<CprTrainer>
    with SingleTickerProviderStateMixin {
  late final _beat = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (60000 / cprBeatRate).round()),
  );
  final _taps = <DateTime>[];
  int _count = 0;
  double _press = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loopAnimationsAllowed(context)) {
      if (!_beat.isAnimating) _beat.repeat();
    } else {
      _beat.stop();
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  void _tap() {
    buzz(context, Buzz.light);
    final now = CprTrainer.now();
    setState(() {
      if (_taps.isNotEmpty &&
          now.difference(_taps.last) > const Duration(seconds: 2)) {
        _taps.clear();
      }
      _taps.add(now);
      _count++;
      _press = 1;
    });
    Future<void>.delayed(const Duration(milliseconds: 140), () {
      if (mounted) setState(() => _press = 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final rate = cprRate(_taps);
    final fb = rate == null ? null : cprFeedback(rate);
    final fbColor = switch (fb) {
      CprFeedback.good => const Color(0xFF2E7D32),
      null => scheme.onSurfaceVariant,
      _ => const Color(0xFFE65100),
    };

    return Column(
      key: const ValueKey('cpr-trainer'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          FirstAidTexts.trainerHint.of(s),
          key: const ValueKey('cpr-hint'),
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        ExercisePicture(
          aspectRatio: 1.6,
          child: AnimatedBuilder(
            animation: _beat,
            builder: (_, _) => CustomPaint(
              painter: CprPainter(
                beat: _beat.isAnimating ? _beat.value : 0.25,
                userPress: _press,
                dark: dark,
                depthLabel: FirstAidTexts.depth.of(s),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 72),
          // Der Knopf leuchtet auf, wenn die Hände im Bild drücken: Dann
          // tippen.
          child: AnimatedBuilder(
            animation: _beat,
            builder: (context, child) {
              final b = _beat.value;
              final down = _beat.isAnimating && b < 0.45
                  ? math.sin(b / 0.45 * math.pi)
                  : 0.0;
              return FilledButton.icon(
                key: const ValueKey('cpr-press'),
                style: FilledButton.styleFrom(
                  backgroundColor: Color.lerp(
                    scheme.error,
                    const Color(0xFFFF8A65),
                    down,
                  ),
                  foregroundColor: scheme.onError,
                  textStyle: theme.textTheme.titleLarge,
                ),
                onPressed: _tap,
                icon: const Icon(Icons.touch_app, size: 28),
                label: Text(FirstAidTexts.press.of(s)),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          FirstAidTexts.count(_count).of(s),
          key: const ValueKey('cpr-count'),
          textAlign: TextAlign.center,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 28),
          child: rate == null
              ? null
              : Text(
                  '${FirstAidTexts.rate(rate.round()).of(s)} · '
                  '${FirstAidTexts.feedback(fb!).of(s)}',
                  key: const ValueKey('cpr-rate'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(color: fbColor),
                ),
        ),
      ],
    );
  }
}

/// Brustkorb von der Seite mit zwei Händen, die im Takt drücken, und
/// einer Tiefenanzeige 5–6 cm.
class CprPainter extends CustomPainter {
  CprPainter({
    required this.beat,
    required this.userPress,
    required this.dark,
    required this.depthLabel,
  });

  final double beat;
  final double userPress;
  final bool dark;
  final String depthLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 160;
    canvas.save();
    canvas.scale(k);
    // Drücken: kurz runter, länger entlasten (wie bei echter Massage).
    final down = beat < 0.45 ? math.sin(beat / 0.45 * math.pi) : 0.0;
    final press = math.max(down, userPress);
    final skin = dark ? const Color(0xFFB98C6E) : const Color(0xFFE8B996);
    final shirt = dark ? const Color(0xFF5C7A99) : const Color(0xFF8DB3D9);

    // Boden.
    canvas.drawRect(
      const Rect.fromLTRB(0, 88, 160, 100),
      Paint()..color = dark ? const Color(0xFF3E3E3E) : const Color(0xFFD7CCC8),
    );
    // Liegender Oberkörper (von der Seite): Brustkorb gibt nach.
    final chestTop = 58 + press * 6;
    final body = Path()
      ..moveTo(18, 88)
      ..lineTo(18, 70)
      ..quadraticBezierTo(22, 62, 40, 60)
      ..quadraticBezierTo(70, chestTop - 2, 95, chestTop)
      ..quadraticBezierTo(118, 60, 132, 66)
      ..lineTo(140, 88)
      ..close();
    canvas.drawPath(body, Paint()..color = shirt);
    // Kopf.
    canvas.drawCircle(const Offset(150, 76), 10, Paint()..color = skin);
    canvas.drawRect(
      const Rect.fromLTRB(136, 70, 142, 84),
      Paint()..color = skin,
    );

    // Arme und Hände des Helfers von oben.
    final handY = chestTop - 2;
    final arm = Paint()
      ..color = dark ? const Color(0xFF7E6A5A) : const Color(0xFF6D4C41)
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(90, handY - 4), Offset(84, 6), arm);
    canvas.drawLine(Offset(98, handY - 4), Offset(104, 6), arm);
    final hands = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(94, handY - 4), width: 22, height: 9),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(hands, Paint()..color = skin);
    canvas.drawRRect(
      hands,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Colors.black26,
    );

    // Tiefenanzeige.
    const gx = 122.0;
    final ink = dark ? Colors.white70 : const Color(0xFF455A64);
    final zone = Rect.fromLTRB(gx, 58 + 5, gx + 4, 58 + 6.5);
    canvas.drawLine(
      const Offset(gx + 2, 50),
      const Offset(gx + 2, 70),
      Paint()
        ..strokeWidth = 0.8
        ..color = ink,
    );
    canvas.drawRect(
      zone.inflate(0.5),
      Paint()..color = const Color(0xFF66BB6A),
    );
    canvas.drawCircle(
      Offset(gx + 2, chestTop),
      1.8,
      Paint()..color = const Color(0xFFE53935),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: depthLabel,
        style: TextStyle(fontSize: 6, color: ink, fontWeight: FontWeight.w600),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(gx + 6, 60));

    // Herzschlag-Puls.
    final pulse = 1 + 0.15 * down;
    _heart(canvas, const Offset(24, 22), 9 * pulse);
    canvas.restore();
  }

  void _heart(Canvas canvas, Offset c, double s) {
    final path = Path()
      ..moveTo(c.dx, c.dy + s * 0.9)
      ..cubicTo(
        c.dx - s * 1.4,
        c.dy,
        c.dx - s * 0.9,
        c.dy - s * 1.1,
        c.dx,
        c.dy - s * 0.35,
      )
      ..cubicTo(
        c.dx + s * 0.9,
        c.dy - s * 1.1,
        c.dx + s * 1.4,
        c.dy,
        c.dx,
        c.dy + s * 0.9,
      );
    canvas.drawPath(path, Paint()..color = const Color(0xFFE53935));
  }

  @override
  bool shouldRepaint(CprPainter old) =>
      old.beat != beat ||
      old.userPress != userPress ||
      old.dark != dark ||
      old.depthLabel != depthLabel;
}
