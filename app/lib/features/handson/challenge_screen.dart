import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/challenges.dart';
import '../../state/providers.dart';
import '../common/guide_icons.dart';
import '../../core/feedback.dart';
import '../common/page_layout.dart';

Future<void> showChallenges(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const ChallengeListScreen()));

/// Alle Proben mit den gesammelten Abzeichen oben.
class ChallengeListScreen extends ConsumerWidget {
  const ChallengeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final done = ref.watch(challengesProvider);
    final theme = Theme.of(context);
    final earned = challenges.where((c) => c.isComplete(done)).length;
    return Scaffold(
      appBar: AppBar(title: Text(ChallengeTexts.title.of(s))),
      body: ListView(
        key: const ValueKey('challenges'),
        padding: readingInsets(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 32),
        ),
        children: [
          Text(ChallengeTexts.intro.of(s)),
          const SizedBox(height: 16),
          Text(ChallengeTexts.badges.of(s), style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            ChallengeTexts.badgeCount(earned, challenges.length).of(s),
            key: const ValueKey('badge-count'),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in challenges)
                Semantics(
                  label: c.title.of(s),
                  child: SizedBox(
                    width: 58,
                    height: 70,
                    child: CustomPaint(
                      painter: BadgePainter(
                        color: Color(c.badge),
                        icon: guideIcon(c.icon),
                        progress: c.doneCount(done) / c.tasks.length,
                        dark: theme.brightness == Brightness.dark,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          for (final c in challenges)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                key: ValueKey('challenge-${c.id}'),
                contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 10),
                leading: Icon(
                  c.isComplete(done) ? Icons.verified : guideIcon(c.icon),
                  color: Color(c.badge),
                ),
                title: FittedTitle(c.title.of(s)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: c.doneCount(done) / c.tasks.length,
                      color: Color(c.badge),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ChallengeTexts.progress(
                        c.doneCount(done),
                        c.tasks.length,
                      ).of(s),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ChallengeScreen(challenge: c),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Eine Probe zum Abhaken mit großem Abzeichen.
class ChallengeScreen extends ConsumerWidget {
  const ChallengeScreen({super.key, required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final done = ref.watch(challengesProvider);
    final theme = Theme.of(context);
    final c = challenge;
    final count = c.doneCount(done);
    final complete = c.isComplete(done);
    final color = Color(c.badge);

    void toggle(ChallengeTask t) {
      final wasComplete = c.isComplete(ref.read(challengesProvider));
      ref.read(challengesProvider.notifier).toggle(c.keyOf(t));
      if (!wasComplete && c.isComplete(ref.read(challengesProvider))) {
        buzz(context, Buzz.medium);
      }
    }

    return Scaffold(
      appBar: AppBar(title: FittedTitle(c.title.of(s))),
      body: ListView(
        key: ValueKey('challenge-screen-${c.id}'),
        padding: readingInsets(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 32),
        ),
        children: [
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: count / c.tasks.length),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, p, _) => AnimatedScale(
                scale: complete ? 1.08 : 1,
                duration: const Duration(milliseconds: 400),
                curve: Curves.elasticOut,
                child: SizedBox(
                  width: 150,
                  height: 180,
                  child: CustomPaint(
                    key: const ValueKey('challenge-badge'),
                    painter: BadgePainter(
                      color: color,
                      icon: guideIcon(c.icon),
                      progress: p,
                      dark: theme.brightness == Brightness.dark,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              complete
                  ? ChallengeTexts.earned.of(s)
                  : ChallengeTexts.progress(count, c.tasks.length).of(s),
              key: const ValueKey('challenge-progress'),
              style: complete
                  ? theme.textTheme.titleMedium?.copyWith(color: color)
                  : theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 12),
          Text(c.intro.of(s)),
          const SizedBox(height: 8),
          for (final t in c.tasks)
            CheckboxListTile(
              key: ValueKey('challenge-task-${t.id}'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: color,
              value: done.contains(c.keyOf(t)),
              title: Text(t.text.of(s)),
              onChanged: (_) => toggle(t),
            ),
          const SizedBox(height: 8),
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ChallengeTexts.learned.of(s),
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(c.tip.of(s)),
                ],
              ),
            ),
          ),
          if (count > 0) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('challenge-reset'),
                onPressed: () => ref.read(challengesProvider.notifier).reset(c),
                icon: const Icon(Icons.restart_alt),
                label: Text(ChallengeTexts.reset.of(s)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Abzeichen: Medaille mit Bändern. Unfertig grau mit Fortschrittsring,
/// fertig in Farbe mit Glanz.
class BadgePainter extends CustomPainter {
  BadgePainter({
    required this.color,
    required this.icon,
    required this.progress,
    required this.dark,
  });

  final Color color;
  final IconData icon;

  /// 0..1
  final double progress;
  final bool dark;

  bool get complete => progress >= 0.999;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width / 2, size.height / 2.4);
    final c = Offset(size.width / 2, r + 2);
    final grey = dark ? const Color(0xFF5A5F58) : const Color(0xFFC9CDC5);
    final main = complete ? color : grey;
    final deep = Color.lerp(main, Colors.black, 0.3)!;

    // Bänder
    final ribbon = Paint()
      ..color = complete ? deep : grey.withValues(alpha: 0.8);
    for (final side in [-1.0, 1.0]) {
      final x = c.dx + side * r * 0.35;
      final top = c.dy + r * 0.55;
      final bottom = math.min(size.height - 1, c.dy + r * 1.35);
      canvas.drawPath(
        Path()
          ..moveTo(x - r * 0.22, top)
          ..lineTo(x + r * 0.22, top)
          ..lineTo(x + r * 0.22 + side * r * 0.12, bottom)
          ..lineTo(x + side * r * 0.12, bottom - r * 0.18)
          ..lineTo(x - r * 0.22 + side * r * 0.12, bottom)
          ..close(),
        ribbon,
      );
    }

    // Zackenrand
    const teeth = 16;
    final outer = Path();
    for (var i = 0; i < teeth * 2; i++) {
      final a = i * math.pi / teeth - math.pi / 2;
      final rr = i.isEven ? r * 0.98 : r * 0.88;
      final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? outer.moveTo(p.dx, p.dy) : outer.lineTo(p.dx, p.dy);
    }
    outer.close();
    canvas.drawPath(outer, Paint()..color = main);

    // Innenfläche
    final inner = r * 0.72;
    canvas.drawCircle(
      c,
      inner,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.5),
          colors: complete
              ? [Color.lerp(color, Colors.white, 0.45)!, color]
              : [
                  dark ? const Color(0xFF3B3F3A) : Colors.white,
                  dark ? const Color(0xFF2F332E) : const Color(0xFFEDEFEA),
                ],
        ).createShader(Rect.fromCircle(center: c, radius: inner)),
    );
    canvas.drawCircle(
      c,
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.05
        ..color = complete ? Colors.white.withValues(alpha: 0.7) : grey,
    );

    // Fortschrittsring
    if (!complete && progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * 0.8),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * 0.1
          ..color = color,
      );
    }

    // Symbol
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: r * 0.8,
          color: complete
              ? Colors.white
              : (dark ? const Color(0xFF9AA096) : const Color(0xFF8D938A)),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));

    // Glanz
    if (complete) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: inner * 0.82),
        math.pi * 1.1,
        math.pi * 0.45,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * 0.07
          ..color = Colors.white.withValues(alpha: 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(BadgePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.icon != icon ||
      old.dark != dark;
}
