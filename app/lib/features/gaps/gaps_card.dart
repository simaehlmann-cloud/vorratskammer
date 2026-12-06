import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/calculation/gaps.dart';
import '../../domain/scenarios/scenario.dart';
import '../../state/providers.dart';
import '../detail_card/category_info.dart';
import '../detail_card/detail_sheet.dart';
import '../shopping/shopping_list_screen.dart';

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
    strings: ref.watch(stringsProvider),
  );
});

/// „Was noch fehlt“: die wichtigsten Lücken, je Zeile antippbar.
/// Standardmäßig eingeklappt, damit der Vorratsraum bzw. die Liste im
/// Mittelpunkt bleibt; der Pfeil in der Kopfzeile klappt die Lücken aus.
/// Die vollständige Liste gibt es als PDF.
class GapsCard extends ConsumerStatefulWidget {
  const GapsCard({super.key, this.initiallyExpanded = false});

  /// Nur für Tests und Sonderfälle; in der App startet die Karte zu.
  final bool initiallyExpanded;

  static const visible = 6;

  @override
  ConsumerState<GapsCard> createState() => _GapsCardState();
}

class _GapsCardState extends ConsumerState<GapsCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final r = ref.watch(supplyResultProvider);
    final gaps = ref.watch(gapsProvider);
    final s = ref.watch(stringsProvider);
    if (r == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final shown = gaps.take(GapsCard.visible).toList();
    final more = gaps.length - shown.length;
    final canExpand = gaps.isNotEmpty;
    final expanded = canExpand && _expanded;

    final title = r.scenario == Scenario.evacuation
        ? (gaps.isEmpty ? s.gapsEvacuationDone : s.gapsEvacuation)
        : gaps.isEmpty
        ? s.gapsAllThere(r.targetDays)
        : s.gapsTitle(r.targetDays);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: canExpand,
            expanded: canExpand ? expanded : null,
            child: InkWell(
              key: const ValueKey('gaps-header'),
              onTap: canExpand
                  ? () => setState(() => _expanded = !_expanded)
                  : null,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(title, style: theme.textTheme.titleMedium),
                    ),
                    if (canExpand) ...[
                      _CountBadge(count: gaps.length),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          semanticLabel: expanded ? s.collapse : s.expand,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: expanded
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final g in shown)
                          ListTile(
                            dense: true,
                            leading: Icon(
                              categoryInfo[g.category]!.icon,
                              color: AppColors.forRatio(
                                r.coverageOf(g.category),
                              ),
                            ),
                            title: Text(g.title),
                            subtitle: Text(g.hint),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => showCategorySheet(context, g.category),
                          ),
                        if (more > 0)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                            child: Text(
                              s.gapsMore(more),
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                          child: TextButton.icon(
                            key: const ValueKey('open-shopping-list'),
                            icon: const Icon(Icons.shopping_cart_outlined),
                            label: Text(s.shoppingOpen),
                            onPressed: () => showShoppingList(context),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Anzahl der offenen Punkte, damit man auch eingeklappt sieht, ob etwas
/// fehlt.
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$count',
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: scheme.onSecondaryContainer),
      ),
    );
  }
}
