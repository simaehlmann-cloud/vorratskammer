import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/handson/first_aid.dart';
import '../../domain/medicine/health_notice.dart';
import '../common/health_notice.dart';
import '../../domain/handson/hands_on.dart';
import '../../l10n/bi.dart';
import '../../state/providers.dart';
import 'step_player.dart';
import '../../core/feedback.dart';
import '../common/page_layout.dart';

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
          title: FittedTitle(title),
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
            labelPadding: const EdgeInsets.symmetric(horizontal: 8),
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
                      padding: readingInsets(
                        context,
                        const EdgeInsets.fromLTRB(16, 0, 16, 32),
                      ),
                      children: [
                        heading(FirstAidTexts.cprTitle),
                        for (final (i, step) in FirstAidTexts.cprSteps.indexed)
                          _NumberedRow(n: i + 1, text: step.of(s)),
                        heading(
                          FirstAidTexts.callTitle(
                            emergencyNumber(
                              ref.watch(
                                householdProvider.select((h) => h.country),
                              ),
                            ),
                          ),
                        ),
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
                      padding: readingInsets(
                        context,
                        const EdgeInsets.fromLTRB(16, 0, 16, 32),
                      ),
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

/// Liegende Person von der Seite und ein Helfer, der mit gestreckten Armen
/// im Takt drückt, dazu eine Tiefenanzeige 5–6 cm.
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
    final chestTop = 58 + press * 6;
    final handY = chestTop - 2;
    // Der Oberkörper des Helfers geht beim Drücken mit, die Arme bleiben
    // gestreckt.
    final lean = press * 5;
    final shoulderY = 25 + lean;

    // Helfer, kniet hinter der Person und schaut nach vorn: Hose, Pullover,
    // Hals, Kopf mit Haaren.
    final jumper = Paint()
      ..color = dark ? const Color(0xFF5F8A66) : const Color(0xFF6FA077);
    final sleeve = Paint()
      ..color = dark ? const Color(0xFF527959) : const Color(0xFF5F8E68)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    final trousers = Paint()
      ..color = dark ? const Color(0xFF3C4657) : const Color(0xFF55627A);
    canvas.drawPath(
      Path()
        ..moveTo(80, 58)
        ..lineTo(108, 58)
        ..quadraticBezierTo(124, 74, 122, 88)
        ..lineTo(66, 88)
        ..quadraticBezierTo(64, 74, 80, 58)
        ..close(),
      trousers,
    );
    canvas.drawPath(
      Path()
        ..moveTo(80, 64)
        ..quadraticBezierTo(75, 44, 76, shoulderY + 2)
        ..quadraticBezierTo(78, shoulderY - 5, 88, shoulderY - 6)
        ..lineTo(100, shoulderY - 6)
        ..quadraticBezierTo(110, shoulderY - 5, 112, shoulderY + 2)
        ..quadraticBezierTo(113, 44, 108, 64)
        ..close(),
      jumper,
    );
    final headY = shoulderY - 13;
    canvas.drawRect(
      Rect.fromLTRB(91, headY + 4, 97, shoulderY - 4),
      Paint()..color = Color.lerp(skin, Colors.black, 0.12)!,
    );
    canvas.drawCircle(Offset(94, headY), 8.2, Paint()..color = skin);
    canvas.drawPath(
      Path()
        ..addArc(
          Rect.fromCircle(center: Offset(94, headY), radius: 8.8),
          math.pi * 0.95,
          math.pi * 1.1,
        )
        ..quadraticBezierTo(94, headY - 3.5, 85.3, headY + 0.5)
        ..close(),
      Paint()..color = dark ? const Color(0xFF4A3526) : const Color(0xFF5D4030),
    );
    final eye = Paint()..color = const Color(0xFF3B2E26);
    canvas.drawCircle(Offset(91, headY + 1.6), 0.8, eye);
    canvas.drawCircle(Offset(97, headY + 1.6), 0.8, eye);

    // Liegende Person von der Seite: Beine, Oberkörper, Hals, Kopf. Der
    // Brustkorb gibt unter den Händen nach.
    canvas.drawPath(
      Path()
        ..moveTo(0, 88)
        ..lineTo(0, 80)
        ..quadraticBezierTo(20, 73, 46, 69)
        ..lineTo(52, 88)
        ..close(),
      Paint()..color = dark ? const Color(0xFF4A4F57) : const Color(0xFF6E7681),
    );
    canvas.drawPath(
      Path()
        ..moveTo(44, 88)
        ..lineTo(43, 72)
        ..quadraticBezierTo(56, 64, 76, 61)
        ..quadraticBezierTo(86, chestTop, 94, chestTop)
        ..quadraticBezierTo(104, chestTop, 113, 61)
        ..quadraticBezierTo(126, 64, 130, 72)
        ..lineTo(131, 88)
        ..close(),
      Paint()..color = shirt,
    );
    // Arm der Person liegt am Boden.
    canvas.drawLine(
      const Offset(122, 82),
      const Offset(72, 84),
      Paint()
        ..color = Color.lerp(shirt, Colors.black, 0.14)!
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(67, 84.5), 3.4, Paint()..color = skin);
    canvas.drawRect(
      const Rect.fromLTRB(129, 74, 138, 84),
      Paint()..color = Color.lerp(skin, Colors.black, 0.12)!,
    );
    canvas.drawCircle(const Offset(145, 78), 9.5, Paint()..color = skin);
    // Nase zeigt nach oben, Haare am Hinterkopf.
    canvas.drawPath(
      Path()
        ..moveTo(142, 69.5)
        ..lineTo(144.5, 65.8)
        ..lineTo(147, 69)
        ..close(),
      Paint()..color = skin,
    );
    canvas.drawArc(
      const Rect.fromLTRB(135.5, 68.5, 154.8, 87.8),
      -math.pi * 0.25,
      math.pi * 0.75,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = dark ? const Color(0xFF6B5136) : const Color(0xFF8A6844),
    );
    canvas.drawLine(
      const Offset(149, 72.6),
      const Offset(151, 73.8),
      Paint()
        ..strokeWidth = 0.9
        ..color = const Color(0xFF3B2E26),
    );

    // Gestreckte Arme und übereinandergelegte Hände, Schultern senkrecht
    // über den Händen.
    canvas.drawLine(
      Offset(79.5, shoulderY + 2),
      Offset(89.5, handY - 7),
      sleeve,
    );
    canvas.drawLine(
      Offset(108.5, shoulderY + 2),
      Offset(98.5, handY - 7),
      sleeve,
    );
    for (final (dy, w) in [(-1.0, 20.0), (-5.0, 17.0)]) {
      final hand = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(94, handY + dy), width: w, height: 6),
        const Radius.circular(3),
      );
      canvas.drawRRect(hand, Paint()..color = skin);
      canvas.drawRRect(
        hand,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = Colors.black26,
      );
    }

    // Tiefenanzeige.
    const gx = 126.0;
    final ink = dark ? Colors.white70 : const Color(0xFF455A64);
    final zone = Rect.fromLTRB(gx, 48 + 5, gx + 4, 48 + 6.5);
    canvas.drawLine(
      const Offset(gx + 2, 44),
      const Offset(gx + 2, 60),
      Paint()
        ..strokeWidth = 0.8
        ..color = ink,
    );
    canvas.drawRect(
      zone.inflate(0.5),
      Paint()..color = const Color(0xFF66BB6A),
    );
    canvas.drawCircle(
      Offset(gx + 2, chestTop - 10),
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
    tp.paint(canvas, Offset(gx + 6, 50));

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
