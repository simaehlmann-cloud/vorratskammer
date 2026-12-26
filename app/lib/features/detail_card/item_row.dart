import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../batches/batch_editor.dart';
import '../common/page_layout.dart';
import '../custom_items/custom_item_screen.dart';
import '../../domain/inventory/batch.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/inventory/unit_options.dart';
import '../../domain/outdoor/firewood.dart';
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
      // „1 l je Liter“ sagt nichts.
      if (item.liters > 0 && item.liters != 1)
        s.perUnitWater(item.liters, item.unit),
      if (item.kcal > 0) s.perUnitKcal(item.kcal, item.unit),
      if (item.target != null && !item.optional) s.target(item.target!),
      if (item.optional) s.optionalTag,
    ];
    final info = item.note == null ? null : _InfoButton(item: item);
    final isWood = item.id == firewoodId && !item.isCustom;
    final household = ref.watch(householdProvider);
    final step = item.step;
    final options = item.isCustom ? null : unitOptions[item.id];
    final option = options == null
        ? null
        : unitOptionFor(item.id, household.unitChoices[item.id]);
    // Menge in der Grundeinheit (Liter, Wh) für die Reichweite.
    final base = qty * (option?.factor ?? 1);
    if (qty > 0 && item.id == 'power_station') {
      notes.add(
        s.phoneCharges(base * powerStationEfficiency / whPerPhoneCharge),
      );
    }
    if (qty > 0 && item.id == 'fuel_canister') {
      notes.add(s.generatorHours(base / generatorLitersPerHour));
    }
    // Einheit an der Zahl; „Stück“ versteht sich von selbst.
    final unitLabel =
        item.unitShort ??
        (item.unit == s.defaultUnit ? null : item.unitFor(qty));
    if (isWood && qty > 0) {
      notes.add(
        s.firewoodReach(
          household.firewoodSpecies.label.of(s),
          stockHeatingDays(
            amount: qty,
            unit: household.firewoodUnit,
            species: household.firewoodSpecies,
          ),
        ),
      );
    }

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

    final stepper = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: s.decrease(item.name),
          onPressed: qty > 0 ? () => notifier.adjust(item.id, -step) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: unitLabel == null ? 32 : 72,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                text: s.qty(qty),
                children: [
                  if (unitLabel != null)
                    TextSpan(
                      text: ' $unitLabel',
                      style: theme.textTheme.labelSmall,
                    ),
                ],
              ),
              key: const ValueKey('item-qty'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
              semanticsLabel: '${s.qty(qty)} ${item.unitFor(qty)}',
            ),
          ),
        ),
        IconButton(
          tooltip: s.increase(item.name),
          onPressed: () => notifier.adjust(item.id, step),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );

    final hasPicker =
        isWood || (options != null && options.length > 1 && option != null);
    final picker = isWood
        ? _WoodUnitPicker(unit: household.firewoodUnit)
        : hasPicker
        ? _UnitPicker(item: item, options: options!, current: option!)
        : null;
    final notesText = Text(
      [
        ...notes,
        if (status == BestBeforeStatus.expired) s.expired,
        if (status == BestBeforeStatus.soon) s.expiresSoon,
        if (blackoutBlocked) s.unusableWithoutStove,
      ].join(' · '),
      style: theme.textTheme.bodySmall,
    );
    final name = keepUnits(item.name);
    final dot = _StatusDot(status: status, blocked: blackoutBlocked);
    void open() => showBatchEditor(context, item);

    return LayoutBuilder(
      builder: (context, box) {
        // Platz für den Namen neben Zähler und Info-Knopf.
        final beside =
            box.maxWidth -
            (16 + 24 + 16) - // Rand, Punkt (ListTile: mind. 24), Abstand
            (16 + 16) - // Abstand und Rand rechts
            (unitLabel == null ? 32 : 72) -
            2 * 48 -
            (info == null ? 0 : 40);
        if (!(hasPicker && box.maxWidth < 600) &&
            textFits(
              context,
              name,
              theme.textTheme.bodyLarge,
              width: beside,
              maxLines: 2,
            )) {
          return ListTile(
            onTap: open,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: dot,
            title: Text(name),
            subtitle: picker != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [notesText, picker],
                  )
                : notesText,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [?info, stepper],
            ),
          );
        }
        // Sonst hat der Name die ganze Breite für sich, und der Zähler steht
        // darunter. Nebeneinander brachen lange Namen („Notstromaggregat“)
        // auf dem Handy mitten im Wort um.
        return ListTile(
          onTap: open,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          titleAlignment: ListTileTitleAlignment.titleHeight,
          leading: dot,
          title: Row(
            children: [
              Expanded(child: Text(name)),
              ?info,
            ],
          ),
          subtitle: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [notesText, ?picker],
                ),
              ),
              stepper,
            ],
          ),
        );
      },
    );
  }
}

/// Einheit des Brennholz-Vorrats. Beim Wechsel wird die vorhandene Menge
/// umgerechnet, damit es dieselbe Holzmenge bleibt.
class _WoodUnitPicker extends ConsumerWidget {
  const _WoodUnitPicker({required this.unit});

  final WoodUnit unit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final units = [
      WoodUnit.stacked,
      WoodUnit.loose,
      WoodUnit.solid,
      WoodUnit.kilogram,
      if (s.isEn || unit == WoodUnit.cord) WoodUnit.cord,
    ];
    return Align(
      alignment: Alignment.centerLeft,
      child: PopupMenuButton<WoodUnit>(
        key: const ValueKey('firewood-unit'),
        tooltip: s.firewoodUnitPick,
        initialValue: unit,
        onSelected: (to) => changeFirewoodUnit(context, ref, to),
        itemBuilder: (_) => [
          for (final u in units)
            PopupMenuItem(
              key: ValueKey('firewood-unit-${u.name}'),
              value: u,
              child: Text(s.woodUnit(u)),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  s.woodUnit(unit),
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
              ),
              Icon(
                Icons.arrow_drop_down,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Einheit für Kraftstoff, Gasflaschen, Powerstation … Beim Wechsel wird
/// der Vorrat umgerechnet (2 Kanister à 20 l → 40 Liter).
class _UnitPicker extends ConsumerWidget {
  const _UnitPicker({
    required this.item,
    required this.options,
    required this.current,
  });

  final CatalogItem item;
  final List<UnitOption> options;
  final UnitOption current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final color = Theme.of(context).colorScheme.primary;
    return Align(
      alignment: Alignment.centerLeft,
      child: PopupMenuButton<UnitOption>(
        key: ValueKey('unit-${item.id}'),
        tooltip: s.unitPick(item.name),
        initialValue: current,
        onSelected: (to) {
          if (to.id == current.id) return;
          ref
              .read(inventoryProvider.notifier)
              .convert(item.id, (q) => convertUnit(q, current, to));
          ref
              .read(householdProvider.notifier)
              .update(
                (h) =>
                    h.copyWith(unitChoices: {...h.unitChoices, item.id: to.id}),
              );
          final total = quantityOf(ref.read(inventoryProvider), item.id);
          if (total > 0) {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(
                content: Text(
                  s.unitConverted(
                    '${s.qty(total)} ${(total == 1 ? to.name : to.plural).of(s)}',
                  ),
                ),
              ),
            );
          }
        },
        itemBuilder: (_) => [
          for (final o in options)
            PopupMenuItem(
              key: ValueKey('unit-${item.id}-${o.id}'),
              value: o,
              child: Text(o.plural.of(s)),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  current.plural.of(s),
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: color),
                ),
              ),
              Icon(Icons.arrow_drop_down, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stellt die Brennholz-Einheit um und rechnet den Vorrat um.
void changeFirewoodUnit(BuildContext context, WidgetRef ref, WoodUnit to) {
  final household = ref.read(householdProvider);
  final from = household.firewoodUnit;
  if (from == to) return;
  final species = household.firewoodSpecies;
  ref
      .read(inventoryProvider.notifier)
      .convert(
        firewoodId,
        (q) => cleanQuantity(
          convertWood(amount: q, from: from, to: to, species: species),
        ),
      );
  ref
      .read(householdProvider.notifier)
      .update((h) => h.copyWith(firewoodUnit: to));
  final total = quantityOf(ref.read(inventoryProvider), firewoodId);
  if (total > 0) {
    final s = ref.read(stringsProvider);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          s.firewoodConverted('${s.qty(total)} ${s.woodUnitName(to, total)}'),
        ),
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
