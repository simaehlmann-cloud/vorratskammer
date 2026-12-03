import 'package:material_ui/material_ui.dart';

import 'legal_texts.dart';

/// Zeigt Impressum oder Datenschutzerklärung. Text ist markierbar, damit
/// sich Anschrift und E-Mail kopieren lassen.
class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.document, this.actions});

  final LegalDocument document;

  /// Zusätzliche AppBar-Aktionen, z. B. der Sprachumschalter.
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(document.title), actions: actions),
      body: SelectionArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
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
