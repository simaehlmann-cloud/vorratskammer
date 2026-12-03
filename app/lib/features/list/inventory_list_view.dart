import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/inventory/catalog.dart';
import '../../state/providers.dart';
import '../detail_card/category_info.dart';
import '../detail_card/item_row.dart';

/// Listenansicht: gleichwertige Alternative zum Raum, gut für Screenreader
/// und schnelle Pflege.
class InventoryListView extends ConsumerWidget {
  const InventoryListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(appDataProvider).value;
    final result = ref.watch(supplyResultProvider);
    if (data == null || result == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final c in Category.values) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Semantics(
              header: true,
              child: Row(
                children: [
                  Icon(categoryInfo[c]!.icon, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(c.label, style: theme.textTheme.titleMedium),
                  ),
                  Text(
                    '${(result.coverageOf(c) * 100).round()} %',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.forRatio(result.coverageOf(c)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final item in data.catalog.inCategory(c)) ItemRow(item: item),
        ],
      ],
    );
  }
}
