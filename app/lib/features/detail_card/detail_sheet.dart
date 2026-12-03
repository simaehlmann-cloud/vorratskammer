import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../domain/calculation/supply_calculator.dart';
import '../../domain/inventory/catalog.dart';
import '../../state/providers.dart';
import '../../domain/inventory/custom_item.dart';
import '../custom_items/custom_item_screen.dart';
import '../pro/pro_sheet.dart';
import 'category_info.dart';
import 'item_row.dart';

Future<void> showCategorySheet(BuildContext context, Category category) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) =>
          CategoryDetail(category: category, controller: controller),
    ),
  );
}

/// Detailkarte eines Bereichs: Ist/Soll, Hintergrund, Praxistipp, Artikel.
class CategoryDetail extends ConsumerWidget {
  const CategoryDetail({super.key, required this.category, this.controller});

  final Category category;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final result = ref.watch(supplyResultProvider);
    final scenario = ref.watch(scenarioProvider);
    if (catalog == null || result == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final info = categoryInfo[category]!;
    final ratio = result.coverageOf(category);
    final theme = Theme.of(context);

    return ListView(
      controller: controller,
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Icon(info.icon, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(category.label, style: theme.textTheme.titleLarge),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_progressText(category, result)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  color: AppColors.forRatio(ratio),
                  semanticsLabel: '${category.label} Fortschritt',
                ),
              ),
              const SizedBox(height: 16),
              Text(info.why, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(info.tip)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final item
            in catalog
                .inCategory(category)
                .where((i) => i.relevantIn(scenario)))
          ItemRow(item: item),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: OutlinedButton.icon(
            onPressed: () {
              if (requirePro(context, ref, reason: 'Eigene Artikel anlegen')) {
                showCustomItemScreen(context, category: category);
              }
            },
            icon: const Icon(Icons.add),
            label: Text(
              isChecklistCategory(category)
                  ? 'Eigenen Punkt hinzufügen'
                  : 'Eigenen Artikel hinzufügen',
            ),
          ),
        ),
      ],
    );
  }

  static String _progressText(Category c, SupplyResult r) {
    String days(double d) => d.isInfinite ? '–' : d.floor().toString();
    return switch (c) {
      Category.water =>
        'Reicht für ${days(r.waterDays)} von ${r.targetDays} Tagen '
            '(${formatQty(r.waterAvailable)} l vorhanden)',
      Category.food =>
        'Reicht für ${days(r.foodDays)} von ${r.targetDays} Tagen'
            '${r.kcalExcludedByScenario > 0 ? ' – ohne Kocher nicht alles nutzbar' : ''}',
      _ =>
        '${r.equipment[c]?.complete ?? 0} von ${r.equipment[c]?.items ?? 0} '
            'Artikeln vollständig',
    };
  }
}
