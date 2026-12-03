import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/strings.dart';
import '../../state/providers.dart';

/// Flagge der aktuellen Sprache; ein Tipp wechselt Deutsch ↔ Englisch.
/// Die Flaggen sind gezeichnet, weil Windows Flaggen-Emojis nicht zeigt.
class LanguageFlagButton extends ConsumerWidget {
  const LanguageFlagButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    final next = language == AppLanguage.de ? AppLanguage.en : AppLanguage.de;
    return IconButton(
      key: const ValueKey('language-flag'),
      tooltip: next == AppLanguage.en
          ? 'Deutsch · switch to English'
          : 'English · auf Deutsch wechseln',
      onPressed: () => ref.read(languageSettingProvider.notifier).set(next),
      icon: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: 28,
          height: 18,
          child: CustomPaint(painter: _FlagPainter(language)),
        ),
      ),
    );
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter(this.language);

  final AppLanguage language;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint();
    if (language == AppLanguage.de) {
      const colors = [Color(0xFF000000), Color(0xFFDD0000), Color(0xFFFFCE00)];
      for (var i = 0; i < 3; i++) {
        p.color = colors[i];
        canvas.drawRect(Rect.fromLTWH(0, h * i / 3, w, h / 3 + 0.5), p);
      }
      return;
    }
    // Vereinfachte US-Flagge: 7 rote, 6 weiße Streifen, blaues Feld.
    final stripe = h / 13;
    for (var i = 0; i < 13; i++) {
      p.color = i.isEven ? const Color(0xFFB22234) : const Color(0xFFFFFFFF);
      canvas.drawRect(Rect.fromLTWH(0, stripe * i, w, stripe + 0.5), p);
    }
    p.color = const Color(0xFF3C3B6E);
    final canton = Rect.fromLTWH(0, 0, w * 0.4, stripe * 7);
    canvas.drawRect(canton, p);
    p.color = const Color(0xFFFFFFFF);
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        canvas.drawCircle(
          Offset(
            canton.width * (col + 0.5) / 3,
            canton.height * (row + 0.5) / 3,
          ),
          0.7,
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.language != language;
}
