import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/handson/hands_on.dart';
import '../../domain/handson/knots.dart';
import '../../domain/handson/rope.dart';
import '../../state/providers.dart';
import 'rope_painter.dart';
import 'step_player.dart';
import '../common/page_layout.dart';

Future<void> showKnots(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const KnotListScreen()));

/// Alle Knoten mit fertigem Bild als Vorschau.
class KnotListScreen extends ConsumerWidget {
  const KnotListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: FittedTitle(handsOnById('knots').title.of(s))),
      body: ListView(
        key: const ValueKey('knot-list'),
        padding: readingInsets(
          context,
          const EdgeInsets.fromLTRB(16, 8, 16, 32),
        ),
        children: [
          Text(HandsOnTexts.knotsIntro.of(s)),
          const SizedBox(height: 16),
          for (final k in knots)
            Card(
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                key: ValueKey('knot-${k.id}'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => KnotScreen(knot: k)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 110,
                      height: 96,
                      color: _paper(dark),
                      child: CustomPaint(
                        painter: RopePainter(
                          scene: k.scene,
                          progress: 1,
                          dark: dark,
                          showTip: false,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              k.title.of(s),
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              k.use.of(s),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Color _paper(bool dark) =>
    dark ? const Color(0xFF2A2C28) : const Color(0xFFF4F1EA);

/// Ein Knoten zum Mitknoten: Das Seil legt sich Schritt für Schritt.
class KnotScreen extends ConsumerStatefulWidget {
  const KnotScreen({super.key, required this.knot});

  final Knot knot;

  @override
  ConsumerState<KnotScreen> createState() => _KnotScreenState();
}

class _KnotScreenState extends ConsumerState<KnotScreen>
    with SingleTickerProviderStateMixin {
  /// -1 = noch nichts gelegt (nur die festen Seile), dann Schritt 0..n-1.
  int _step = -1;
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  double _from = 0;
  double _to = 0;

  RopeStrand get _moving => widget.knot.scene.strands.firstWhere(
    (s) => s.animated,
    orElse: () => widget.knot.scene.strands.first,
  );

  double _fractionFor(int step) =>
      step < 0 ? 0 : ropeFraction(_moving, widget.knot.steps[step].untilPoint);

  /// Vor dem ersten Schritt zeigt das Bild den fertigen Knoten.
  bool get _preview => _step < 0;

  double get _progress => _preview
      ? 1
      : _from + (_to - _from) * Curves.easeInOut.transform(_anim.value);

  void _goTo(int step) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    setState(() {
      _from = _preview ? 0 : _progress;
      _step = step;
      _to = _fractionFor(step);
    });
    if (reduce) {
      _anim.value = 1;
    } else {
      _anim.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final k = widget.knot;
    final n = k.steps.length;
    final finished = _step == n - 1;

    return ExerciseScaffold(
      title: k.title.of(s),
      bodyKey: ValueKey('knot-screen-${k.id}'),
      info: [
        ...infoSection(context, HandsOnTexts.useFor.of(s), k.use.of(s)),
        ...infoSection(context, HandsOnTexts.check.of(s), k.check.of(s)),
        ...infoSection(context, null, HandsOnTexts.knotsIntro.of(s)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExercisePicture(
            aspectRatio: 100 / k.scene.height,
            background: _paper(dark),
            child: Semantics(
              label: _step < 0 ? k.title.of(s) : k.steps[_step].text.of(s),
              child: AnimatedBuilder(
                animation: _anim,
                builder: (_, _) => CustomPaint(
                  key: const ValueKey('knot-canvas'),
                  painter: RopePainter(
                    scene: k.scene,
                    progress: _progress,
                    dark: dark,
                    showTip: !_preview,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < n; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _step ? 22 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: i <= _step
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Container(
              key: ValueKey('knot-step-$_step'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: finished
                    ? scheme.primaryContainer
                    : scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: _step < 0
                  ? Text(
                      k.use.of(s),
                      style: TextStyle(color: scheme.onSecondaryContainer),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          HandsOnTexts.stepOf(_step + 1, n).of(s),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          k.steps[_step].text.of(s),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        if (finished) ...[
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 18,
                                color: scheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  k.check.of(s),
                                  key: const ValueKey('knot-check'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('knot-back'),
                onPressed: _step < 0 ? null : () => _goTo(_step - 1),
                icon: const Icon(Icons.chevron_left),
                label: Text(HandsOnTexts.back.of(s)),
              ),
              if (finished)
                FilledButton.tonalIcon(
                  key: const ValueKey('knot-replay'),
                  onPressed: () {
                    _step = -1;
                    _goTo(0);
                  },
                  icon: const Icon(Icons.replay),
                  label: Text(HandsOnTexts.replay.of(s)),
                )
              else
                FilledButton.icon(
                  key: const ValueKey('knot-next'),
                  onPressed: () => _goTo(_step + 1),
                  icon: const Icon(Icons.chevron_right),
                  label: Text(HandsOnTexts.next.of(s)),
                  iconAlignment: IconAlignment.end,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
