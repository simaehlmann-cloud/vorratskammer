import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/handson/hands_on.dart';
import '../../l10n/bi.dart';
import '../../state/providers.dart';
import '../common/page_layout.dart';

/// Zeichnet ein Bild zum Schritt [step] (-1 = vor dem ersten Schritt).
/// [t]: 0..1, wie weit der Übergang in diesen Schritt ist. [loop]: läuft
/// ständig 0..1 für Flammen, Tropfen und Ähnliches.
typedef StepPainterBuilder = CustomPainter Function(
  int step,
  double t,
  double loop,
  bool dark,
);

/// Dauer-Animationen nur in der echten App: Widget-Tests warten sonst
/// vergeblich auf Ruhe, und „Bewegung reduzieren“ wird respektiert.
bool loopAnimationsAllowed(BuildContext context) {
  final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final inTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
  return !reduce && !inTest;
}

/// Bildanleitung zum Durchtippen: großes Bild, Punkte, Schritttext, Weiter
/// und Zurück. Jeder Schritt baut das Bild animiert weiter auf. Braucht
/// eine feste Höhe (z. B. in [ExerciseScaffold]): Das Bild füllt, was
/// Text und Knöpfe übrig lassen, damit nichts gescrollt werden muss.
class StepPlayer extends ConsumerStatefulWidget {
  const StepPlayer({
    super.key,
    required this.id,
    required this.steps,
    required this.painter,
    required this.aspectRatio,
    this.startHint,
    this.background,
  });

  final String id;
  final List<Bi> steps;
  final StepPainterBuilder painter;
  final double aspectRatio;

  /// Text vor dem ersten Schritt.
  final Bi? startHint;
  final Color? background;

  @override
  ConsumerState<StepPlayer> createState() => _StepPlayerState();
}

class _StepPlayerState extends ConsumerState<StepPlayer>
    with TickerProviderStateMixin {
  int _step = 0;
  late final _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );
  late final _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loopAnimationsAllowed(context)) {
      if (!_loop.isAnimating) _loop.repeat();
    } else {
      _loop.stop();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _loop.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    setState(() => _step = step);
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _enter.value = 1;
    } else {
      _enter.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final n = widget.steps.length;
    final last = _step == n - 1;
    final id = widget.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExercisePicture(
          aspectRatio: widget.aspectRatio,
          background: widget.background,
          child: Semantics(
            label: _step < 0
                ? widget.startHint?.of(s)
                : widget.steps[_step].of(s),
            child: AnimatedBuilder(
              animation: Listenable.merge([_enter, _loop]),
              builder: (_, _) => CustomPaint(
                key: ValueKey('$id-canvas'),
                painter: widget.painter(
                  _step,
                  Curves.easeOutCubic.transform(_enter.value),
                  _loop.value,
                  dark,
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
        Container(
          key: ValueKey('$id-step-$_step'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_step >= 0)
                Text(
                  HandsOnTexts.stepOf(_step + 1, n).of(s),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              if (_step >= 0) const SizedBox(height: 4),
              Text(
                _step < 0
                    ? (widget.startHint ?? HandsOnTexts.pressNext).of(s)
                    : widget.steps[_step].of(s),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: ValueKey('$id-back'),
              onPressed: _step <= 0 ? null : () => _goTo(_step - 1),
              icon: const Icon(Icons.chevron_left),
              label: Text(HandsOnTexts.back.of(s)),
            ),
            if (last)
              FilledButton.tonalIcon(
                key: ValueKey('$id-replay'),
                onPressed: () => _goTo(0),
                icon: const Icon(Icons.replay),
                label: Text(HandsOnTexts.replay.of(s)),
              )
            else
              FilledButton.icon(
                key: ValueKey('$id-next'),
                onPressed: () => _goTo(_step + 1),
                icon: const Icon(Icons.chevron_right),
                label: Text(HandsOnTexts.next.of(s)),
                iconAlignment: IconAlignment.end,
              ),
          ],
        ),
      ],
    );
  }
}

/// Bild einer Übung: so groß, wie der Platz erlaubt, im festen
/// Seitenverhältnis, mittig.
class ExercisePicture extends StatelessWidget {
  const ExercisePicture({
    super.key,
    required this.aspectRatio,
    required this.child,
    this.background,
  });

  final double aspectRatio;
  final Widget child;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final picture = Center(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ColoredBox(
            color:
                background ??
                (dark ? const Color(0xFF2A2C28) : const Color(0xFFF4F1EA)),
            child: child,
          ),
        ),
      ),
    );
    if (!largeText(context)) return Expanded(child: picture);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      child: picture,
    );
  }
}

/// Lässt eine Übung bei sehr großer Schrift scrollen. Sonst füllt sie
/// genau den Platz.
class ExerciseViewport extends StatelessWidget {
  const ExerciseViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      largeText(context) ? SingleChildScrollView(child: child) : child;
}

/// Rahmen für eine Übung im Vollbild: oben optional eine Auswahl, darunter
/// die Übung, die den ganzen Rest füllt. Einleitung, Sicherheit und
/// Quellen liegen hinter dem Info-Knopf, damit die Übung ohne Scrollen
/// auf den Bildschirm passt.
class ExerciseScaffold extends ConsumerWidget {
  const ExerciseScaffold({
    super.key,
    required this.title,
    required this.bodyKey,
    required this.child,
    this.top,
    this.info = const [],
    this.infoIcon = Icons.info_outline,
  });

  final String title;
  final Key bodyKey;
  final Widget child;
  final Widget? top;

  /// Inhalt des Info-Blatts.
  final List<Widget> info;
  final IconData infoIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return Scaffold(
      appBar: AppBar(
        title: FittedTitle(title),
        actions: [
          if (info.isNotEmpty)
            IconButton(
              key: const ValueKey('exercise-info'),
              tooltip: HandsOnTexts.info.of(s),
              icon: Icon(infoIcon),
              onPressed: () => showExerciseInfo(context, title, info),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          key: bodyKey,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: ExerciseViewport(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (top != null) ...[top!, const SizedBox(height: 8)],
                if (largeText(context)) child else Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hintergrundtexte einer Übung als Blatt von unten.
Future<void> showExerciseInfo(
  BuildContext context,
  String title,
  List<Widget> info,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.6,
    maxChildSize: 0.92,
    builder: (context, controller) => ListView(
      key: const ValueKey('exercise-info-sheet'),
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...info,
      ],
    ),
  ),
);

/// Überschrift und Absatz für das Info-Blatt.
List<Widget> infoSection(BuildContext context, String? heading, String text) {
  final theme = Theme.of(context);
  return [
    if (heading != null) ...[
      Text(heading, style: theme.textTheme.titleMedium),
      const SizedBox(height: 4),
    ],
    Text(text),
    const SizedBox(height: 16),
  ];
}
