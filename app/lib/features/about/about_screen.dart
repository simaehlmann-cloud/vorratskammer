import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/providers.dart';
import '../common/page_layout.dart';

/// Quellen, Haftungshinweis und Datenschutz in Kurzform.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final std = ref.watch(appDataProvider).value?.standard;
    final s = ref.watch(stringsProvider);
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
      appBar: AppBar(title: Text(s.aboutTitle)),
      body: ListView(
        padding: readingInsets(context, const EdgeInsets.all(16)),
        children: [
          section(s.disclaimerTitle, [Text(s.disclaimerText)]),
          if (std != null)
            section(s.sourceTitle, [
              Text(std.sourceName),
              if (std.hint != null) ...[
                const SizedBox(height: 4),
                Text(std.hint!),
              ],
              const SizedBox(height: 4),
              SelectableText(std.sourceUrl, style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(
                s.sourceAsOf(std.sourceAsOf, std.version),
                style: theme.textTheme.bodySmall,
              ),
              if (std.unverifiedValues.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(s.unverifiedTitle, style: theme.textTheme.titleSmall),
                for (final v in std.unverifiedValues)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      s.unverifiedLabel(v, kcal: std.kcalPerAdultDay),
                    ),
                  ),
              ],
            ]),
          section(s.privacyTitle, [Text(s.privacyText)]),
          section(s.productDataTitle, [Text(s.productDataText)]),
        ],
      ),
    );
  }
}
