import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/strings.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../domain/calculation/supply_calculator.dart';
import '../../domain/inventory/catalog.dart';
import '../../state/providers.dart';
import '../../domain/inventory/custom_item.dart';
import '../custom_items/custom_item_screen.dart';
import '../../domain/medicine/health_notice.dart';
import '../common/health_notice.dart';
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
    final s = ref.watch(stringsProvider);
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
                child: Text(
                  s.category(category),
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_progressText(s, category, result)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  color: AppColors.forRatio(ratio),
                  semanticsLabel: s.progressLabel(s.category(category)),
                ),
              ),
              const SizedBox(height: 16),
              Text(s.categoryWhy(category), style: theme.textTheme.bodyMedium),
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
                    Expanded(child: Text(s.categoryTip(category))),
                  ],
                ),
              ),
              if (category == Category.health)
                const HealthNotice(
                  kind: HealthNoticeKind.medicine,
                  margin: EdgeInsets.only(top: 8),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final item
            in catalog
                .inCategory(category)
                .where((i) => i.relevantIn(scenario) && !i.optional))
          ItemRow(item: item),
        if (catalog.inCategory(category).any((i) => i.optional)) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(s.optionalHeader, style: theme.textTheme.titleSmall),
          ),
          for (final item
              in catalog
                  .inCategory(category)
                  .where((i) => i.relevantIn(scenario) && i.optional))
            ItemRow(item: item),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: OutlinedButton.icon(
            onPressed: () {
              if (requirePro(context, ref, reason: s.proReasonCustom)) {
                showCustomItemScreen(context, category: category);
              }
            },
            icon: const Icon(Icons.add),
            label: Text(
              isChecklistCategory(category) ? s.addOwnPoint : s.addOwnItem,
            ),
          ),
        ),
      ],
    );
  }

  static String _progressText(S s, Category c, SupplyResult r) {
    String days(double d) => d.isInfinite ? '–' : '${wholeDays(d)}';
    return switch (c) {
      Category.water => s.waterProgress(
        days(r.waterDays),
        r.targetDays,
        r.waterAvailable,
      ),
      Category.food => s.foodProgress(
        days(r.foodDays),
        r.targetDays,
        stoveMissing: r.kcalExcludedByScenario > 0,
      ),
      _ => s.equipmentProgress(
        r.equipment[c]?.complete ?? 0,
        r.equipment[c]?.items ?? 0,
      ),
    };
  }
}
