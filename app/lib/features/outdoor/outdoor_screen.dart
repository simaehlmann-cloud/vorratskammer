import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/outdoor/outdoor_guide.dart';
import '../../state/providers.dart';
import '../common/guide_icons.dart';
import '../detail_card/item_row.dart';

Future<void> showOutdoor(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const OutdoorScreen()));

/// Der Außenbereich hinter der Tür: Grill, Holzstapel, Aggregat, Regentonne.
/// Die passenden Artikel lassen sich direkt hier im Vorrat eintragen; ihre
/// Sicherheitshinweise kommen aus dem Katalog (Info-Symbol der Zeile).
class OutdoorScreen extends ConsumerWidget {
  const OutdoorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final catalog = ref.watch(catalogProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.outdoorTitle)),
      body: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(outdoorIntro.of(s)),
          ),
          for (final spot in outdoorSpots) ...[
            Padding(
              key: ValueKey('outdoor-${spot.id}'),
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                children: [
                  Icon(guideIcon(spot.icon), color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      spot.title.of(s),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
            for (final p in spot.text)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(p.of(s)),
              ),
            if (catalog != null && spot.catalogIds.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Text(s.outdoorEdit, style: theme.textTheme.labelLarge),
              ),
              for (final id in spot.catalogIds)
                if (catalog[id] case final item?) ItemRow(item: item),
            ],
          ],
        ],
      ),
    );
  }
}
