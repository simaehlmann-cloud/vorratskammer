import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/medicine/health_notice.dart';
import '../../state/providers.dart';

/// Schmaler Hinweis bei Gesundheitsinhalten: ersetzt keinen Kurs und keine
/// ärztliche Beratung, im Notfall die Notrufnummer des gewählten Landes.
///
/// Bewusst nur Text, kein Anruf-Knopf: Beim Üben (Takt-Trainer) soll ein
/// Fehltipp nie den echten Notruf wählen.
class HealthNotice extends ConsumerWidget {
  const HealthNotice({
    super.key = const ValueKey('health-notice'),
    this.kind = HealthNoticeKind.firstAid,
    this.margin = EdgeInsets.zero,
    this.compact = false,
  });

  final HealthNoticeKind kind;
  final EdgeInsetsGeometry margin;

  /// Eine Zeile statt Kasten, für Übungen auf kleinen Bildschirmen.
  /// Screenreader lesen trotzdem den vollen Satz.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final number = emergencyNumber(ref.watch(countryProvider));
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final full = HealthNoticeTexts.of(kind, number).of(s);
    final text = compact ? HealthNoticeTexts.short(number).of(s) : full;
    final style = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    // Die Nummer fett, damit sie auch beim Überfliegen auffällt.
    final at = text.indexOf(number);
    final rich = Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, at)),
          TextSpan(
            text: number,
            style: TextStyle(fontWeight: FontWeight.w700, color: scheme.error),
          ),
          TextSpan(text: text.substring(at + number.length)),
        ],
      ),
      maxLines: compact ? 1 : null,
    );
    final icon = Icon(
      Icons.health_and_safety_outlined,
      size: compact ? 16 : 18,
      color: scheme.error,
    );
    return Padding(
      padding: margin,
      child: Semantics(
        container: true,
        label: full,
        excludeSemantics: true,
        child: compact
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(fit: BoxFit.scaleDown, child: rich),
                  ),
                ],
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                  child: Row(
                    children: [
                      icon,
                      const SizedBox(width: 8),
                      Expanded(child: rich),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
