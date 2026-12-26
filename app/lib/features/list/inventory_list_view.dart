import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/inventory/catalog.dart';
import '../../state/providers.dart';
import '../detail_card/category_info.dart';
import '../detail_card/item_row.dart';
import '../common/page_layout.dart';

/// Listenansicht: gleichwertige Alternative zum Raum, gut für Screenreader
/// und schnelle Pflege.
class InventoryListView extends ConsumerWidget {
  const InventoryListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final result = ref.watch(supplyResultProvider);
    final scenario = ref.watch(scenarioProvider);
    final s = ref.watch(stringsProvider);
    if (catalog == null || result == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final theme = Theme.of(context);
    return ListView(
      padding: readingInsets(context, const EdgeInsets.only(bottom: 24)),
      children: [
        for (final c in Category.values.where(scenario.focus.contains)) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Semantics(
              header: true,
              child: Row(
                children: [
                  Icon(categoryInfo[c]!.icon, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.category(c),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    s.percent(result.coverageOf(c)),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.asText(
                        AppColors.forRatio(result.coverageOf(c)),
                        theme.brightness,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final item in catalog.inCategory(c))
            if (item.relevantIn(scenario) && !item.optional)
              ItemRow(item: item),
          for (final item in catalog.inCategory(c))
            if (item.relevantIn(scenario) && item.optional) ItemRow(item: item),
        ],
      ],
    );
  }
}
