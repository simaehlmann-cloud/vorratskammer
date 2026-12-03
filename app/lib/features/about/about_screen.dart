import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/providers.dart';

/// Quellen, Haftungshinweis und Datenschutz in Kurzform.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  static const _unverifiedLabels = {
    'water': 'Wassermenge',
    'energy': 'Kalorien pro Tag',
    'memberFactors': 'Faktoren für Kinder und Babys',
    'pets': 'Wasserbedarf von Haustieren',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final std = ref.watch(appDataProvider).value?.standard;
    final theme = Theme.of(context);

    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Quellen & Hinweise')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          section('Haftungshinweis', const [
            Text(
              'Die App berechnet Richtwerte auf Grundlage öffentlicher '
              'Empfehlungen. Sie ersetzt keine Beratung und gibt keine '
              'Garantie, dass ein Vorrat im Ernstfall ausreicht. Die '
              'App ist kein Angebot einer Behörde. Medizinische Fragen, '
              'insbesondere zu Medikamenten, klärt bitte mit Ärztin, Arzt '
              'oder Apotheke.',
            ),
          ]),
          if (std != null)
            section('Quelle der Empfehlungen', [
              Text(std.sourceName),
              if (std.hint != null) ...[
                const SizedBox(height: 4),
                Text(std.hint!),
              ],
              const SizedBox(height: 4),
              SelectableText(std.sourceUrl, style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                'Stand der Quelle: ${std.sourceAsOf} · '
                'Datenversion: ${std.version}',
                style: theme.textTheme.bodySmall,
              ),
              if (std.unverifiedValues.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Noch nicht gegen die Quelle geprüft (Annahmen):',
                  style: theme.textTheme.bodyMedium,
                ),
                for (final v in std.unverifiedValues)
                  Text('• ${_unverifiedLabels[v] ?? v}'),
              ],
            ]),
          section('Datenschutz', const [
            Text(
              'Alle Angaben bleiben auf diesem Gerät. Es gibt kein Konto, '
              'keine Cloud, keine Werbung und kein Tracking. Nur wenn du '
              'einen Barcode nachschlägst, wird diese Nummer an Open Food '
              'Facts gesendet. Erinnerungen plant das Gerät selbst, ohne '
              'Server.',
            ),
          ]),
          section('Produktdaten', const [
            Text(
              'Barcode-Suche mit Daten von Open Food Facts '
              '(openfoodfacts.org). Die Datenbank steht unter der Open '
              'Database License (ODbL), einzelne Inhalte unter der Database '
              'Contents License. Angaben ohne Gewähr.',
            ),
          ]),
        ],
      ),
    );
  }
}
