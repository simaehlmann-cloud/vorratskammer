import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/scenarios/scenario.dart';
import '../../state/providers.dart';
import '../detail_card/category_info.dart';
import '../detail_card/detail_sheet.dart';

/// „Was noch fehlt“: konkrete Lücken bis zum Ziel, je Zeile antippbar.
/// Grundlage für die spätere druckbare Einkaufsliste (PDF).
class GapsCard extends ConsumerWidget {
  const GapsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(supplyResultProvider);
    final scenario = ref.watch(scenarioProvider);
    if (r == null) return const SizedBox.shrink();
    final theme = Theme.of(context);

    final rows = <_Gap>[
      if (r.waterMissing > 0)
        _Gap(
          Category.water,
          '${formatInt(r.waterMissing)} l Wasser',
          'z. B. ${(r.waterMissing / 1.5).ceil()} Flaschen à 1,5 l',
        ),
      if (scenario == Scenario.blackout &&
          !r.hasCookingSetup &&
          r.kcalExcludedByScenario > 0)
        const _Gap(
          Category.energy,
          'Kochstelle für den Stromausfall',
          'Campingkocher und Gaskartuschen, sonst bleiben Nudeln und Reis liegen',
        ),
      if (r.kcalMissing > 0)
        _Gap(
          Category.food,
          'ca. ${formatInt(r.kcalMissing)} kcal Lebensmittel',
          'z. B. ${(r.kcalMissing / 640).ceil()} Eintopf-Konserven oder '
              '${(r.kcalMissing / 1850).ceil()} Packungen Haferflocken',
        ),
      for (final MapEntry(key: c, value: cov) in r.equipment.entries)
        if (cov.complete < cov.items)
          _Gap(
            c,
            c.label,
            '${cov.complete} von ${cov.items} Artikeln vollständig',
          ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                rows.isEmpty
                    ? 'Alles da für ${r.targetDays} Tage'
                    : 'Was für ${r.targetDays} Tage noch fehlt',
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final g in rows)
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
          ],
        ),
      ),
    );
  }
}

class _Gap {
  const _Gap(this.category, this.title, this.hint);
  final Category category;
  final String title;
  final String hint;
}
