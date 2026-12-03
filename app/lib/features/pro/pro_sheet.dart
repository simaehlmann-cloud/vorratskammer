import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/providers.dart';

/// `true`, wenn Pro aktiv ist. Sonst erklärt das Pro-Blatt den Grund.
bool requirePro(BuildContext context, WidgetRef ref, {required String reason}) {
  if (ref.read(proProvider)) return true;
  showProSheet(context, reason: reason);
  return false;
}

/// Hinweis auf Pro. Der Kauf selbst kommt mit der Store-Anbindung
/// (Phase 2b); bis dahin erklärt das Blatt nur, was Pro enthält.
Future<void> showProSheet(BuildContext context, {required String reason}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) {
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vorratskammer Pro', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('$reason ist Teil von Pro.'),
            const SizedBox(height: 16),
            for (final f in const [
              'Szenarien Trinkwasserausfall und Evakuierung',
              'Eigene Artikel und Barcode-Scan',
              'Weitere Raum-Designs',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(f)),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Einmalkauf, kein Abo, keine Werbung. Der Kauf wird mit dem '
              'Start im App Store freigeschaltet.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Verstanden'),
              ),
            ),
          ],
        ),
      );
    },
  );
}
