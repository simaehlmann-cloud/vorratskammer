import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/strings.dart';
import '../../state/providers.dart';
import '../settings/language_flag.dart';
import 'legal_texts.dart';
import '../common/page_layout.dart';

/// Zeigt Impressum oder Datenschutzerklärung in der aktuellen Sprache;
/// ein Tipp auf die Flagge wechselt sie direkt auf der Seite. Text ist
/// markierbar, damit sich Anschrift und E-Mail kopieren lassen.
class LegalPage extends ConsumerWidget {
  const LegalPage(this.document_, {super.key});

  /// [imprint] oder [privacyPolicy].
  final LegalDocument Function({required bool en}) document_;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final document = document_(
      en: ref.watch(languageProvider) == AppLanguage.en,
    );
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: FittedTitle(document.title),
        actions: const [LanguageFlagButton()],
      ),
      body: SelectionArea(
        child: ListView(
          padding: readingInsets(
            context,
            const EdgeInsets.fromLTRB(16, 8, 16, 32),
          ),
          children: [
            Text(document.asOf, style: theme.textTheme.bodySmall),
            for (final s in document.sections)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(s.title, style: theme.textTheme.titleMedium),
                    ),
                    for (final p in s.paragraphs) _Paragraph(p),
                    for (final b in s.bullets)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•  '),
                            Expanded(child: Text(b)),
                          ],
                        ),
                      ),
                    for (final p in s.trailing) _Paragraph(p),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.text);
  final String text;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.only(top: 8), child: Text(text));
}
