import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/calculation/gaps.dart';
import '../../domain/scenarios/scenario.dart';
import '../../state/providers.dart';
import '../detail_card/category_info.dart';
import '../detail_card/detail_sheet.dart';

/// Lücken bis zum Ziel, abgeleitet aus Ergebnis, Szenario und Bestand.
final gapsProvider = Provider<List<Gap>>((ref) {
  final result = ref.watch(supplyResultProvider);
  final catalog = ref.watch(catalogProvider);
  if (result == null || catalog == null) return const [];
  return computeGaps(
    result: result,
    scenario: ref.watch(scenarioProvider),
    catalog: catalog,
    batches: ref.watch(inventoryProvider),
    today: ref.watch(todayProvider),
  );
});

/// „Was noch fehlt“: die wichtigsten Lücken, je Zeile antippbar.
/// Die vollständige Liste gibt es als PDF.
class GapsCard extends ConsumerWidget {
  const GapsCard({super.key});

  static const _visible = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(supplyResultProvider);
    final gaps = ref.watch(gapsProvider);
    if (r == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final shown = gaps.take(_visible).toList();
    final more = gaps.length - shown.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                r.scenario == Scenario.evacuation
                    ? (gaps.isEmpty
                          ? 'Rucksack und Mappe sind bereit'
                          : 'Was für die Evakuierung noch fehlt')
                    : gaps.isEmpty
                    ? 'Alles da für ${r.targetDays} Tage'
                    : 'Was für ${r.targetDays} Tage noch fehlt',
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final g in shown)
              ListTile(
                dense: true,
                leading: Icon(
                  categoryInfo[g.category]!.icon,
                  color: AppColors.forRatio(r.coverageOf(g.category)),
                ),
                title: Text(g.title),
                subtitle: Text(g.hint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showCategorySheet(context, g.category),
              ),
            if (more > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  '+ $more weitere – vollständig in der Einkaufsliste (PDF)',
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
