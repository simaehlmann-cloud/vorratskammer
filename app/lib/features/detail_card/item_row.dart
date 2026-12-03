import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../batches/batch_editor.dart';
import '../custom_items/custom_item_screen.dart';
import '../../domain/inventory/batch.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/scenarios/scenario.dart';
import '../../state/providers.dart';

/// Eine Artikelzeile mit Mengen-Stepper. Wird in Detailkarte und Liste genutzt.
class ItemRow extends ConsumerWidget {
  const ItemRow({super.key, required this.item});

  final CatalogItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batches = ref.watch(inventoryProvider);
    final today = ref.watch(todayProvider);
    final scenario = ref.watch(scenarioProvider);
    final result = ref.watch(supplyResultProvider);
    final qty = quantityOf(batches, item.id);
    final status = worstStatusOf(batches, item.id, today);
    final notifier = ref.read(inventoryProvider.notifier);
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    final notes = <String>[
      if (item.liters > 0) s.perUnitWater(item.liters, item.unit),
      if (item.kcal > 0) s.perUnitKcal(item.kcal, item.unit),
      if (item.target != null && !item.optional) s.target(item.target!),
      if (item.optional) s.optionalTag,
    ];
    final info = item.note == null ? null : _InfoButton(item: item);

    final blackoutBlocked =
        scenario == Scenario.blackout &&
        item.needsCooking &&
        !(result?.hasCookingSetup ?? false);

    if (item.isChecklist) {
      // Abhak-Punkt: erledigt = Menge 1, offen = keine Charge.
      final done = qty >= 1;
      return CheckboxListTile(
        value: done,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(item.name),
        secondary: item.isCustom
            ? IconButton(
                tooltip: s.edit(item.name),
                onPressed: () => showCustomItemScreen(context, existing: item),
                icon: const Icon(Icons.edit_outlined),
              )
            : info,
        onChanged: (v) {
          if (v == true && !done) notifier.adjust(item.id, 1);
          if (v == false && done) notifier.adjust(item.id, -qty);
        },
      );
    }

    return ListTile(
      onTap: () => showBatchEditor(context, item),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: _StatusDot(status: status, blocked: blackoutBlocked),
      title: Text(item.name),
      subtitle: Text(
        [
          ...notes,
          if (status == BestBeforeStatus.expired) s.expired,
          if (status == BestBeforeStatus.soon) s.expiresSoon,
          if (blackoutBlocked) s.unusableWithoutStove,
        ].join(' · '),
        style: theme.textTheme.bodySmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?info,
          IconButton(
            tooltip: s.decrease(item.name),
            onPressed: qty > 0 ? () => notifier.adjust(item.id, -1) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 32,
            child: Text(
              s.qty(qty),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
              semanticsLabel: '${s.qty(qty)} ${item.unitFor(qty)}',
            ),
          ),
          IconButton(
            tooltip: s.increase(item.name),
            onPressed: () => notifier.adjust(item.id, 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }
}

/// Zeigt Erläuterung bzw. Sicherheitshinweis und die Herkunft der
/// Empfehlung.
class _InfoButton extends ConsumerWidget {
  const _InfoButton({required this.item});

  final CatalogItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    return IconButton(
      tooltip: s.about(item.name),
      visualDensity: VisualDensity.compact,
      icon: const Icon(Icons.info_outline),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(item.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.note!),
              const SizedBox(height: 12),
              Text(
                item.origin == ItemOrigin.community
                    ? s.originCommunity
                    : s.originAuthority,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.ok),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status, required this.blocked});
  final BestBeforeStatus status;
  final bool blocked;

  @override
  Widget build(BuildContext context) {
    final color = blocked || status == BestBeforeStatus.expired
        ? AppColors.bad
        : status == BestBeforeStatus.soon
        ? AppColors.warn
        : Theme.of(context).colorScheme.outlineVariant;
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
