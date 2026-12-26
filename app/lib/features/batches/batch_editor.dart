import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../domain/inventory/batch.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/inventory/unit_options.dart';
import '../../state/providers.dart';
import '../custom_items/custom_item_screen.dart';

Future<void> showBatchEditor(BuildContext context, CatalogItem item) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => BatchEditor(item: item),
    );

/// Alle Chargen eines Artikels: Menge, MHD und Lagerort pflegen.
class BatchEditor extends ConsumerWidget {
  const BatchEditor({super.key, required this.item});

  final CatalogItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final batches = [
      for (final b in ref.watch(inventoryProvider))
        if (b.itemId == item.id) b,
    ]..sort(_byExpiry);
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final total = quantityOf(batches, item.id);

    return SafeArea(
      // Baut nur die sichtbaren Chargen: Mit hundert Chargen brauchte das
      // Blatt sonst mehrere Sekunden.
      child: CustomScrollView(
        shrinkWrap: true,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.name, style: theme.textTheme.titleLarge),
                    ),
                    if (item.isCustom)
                      IconButton(
                        tooltip: s.editItem,
                        onPressed: () {
                          // Blatt schließen, dann mit dem weiterlebenden
                          // Navigator das Formular öffnen.
                          final nav = Navigator.of(context)..pop();
                          nav.push(
                            MaterialPageRoute<void>(
                              fullscreenDialog: true,
                              builder: (_) => CustomItemScreen(existing: item),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_outlined),
                      ),
                  ],
                ),
                Text(
                  batches.isEmpty
                      ? s.nothingYet
                      : s.batchTotal(
                          s.qty(total),
                          item.unitFor(total),
                          batches.length,
                        ),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: batches.length,
              itemBuilder: (_, i) => _BatchTile(
                key: ValueKey(batches[i].id),
                batch: batches[i],
                item: item,
                today: today,
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              8,
              16,
              16 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            sliver: SliverToBoxAdapter(
              child: OutlinedButton.icon(
                onPressed: () => ref
                    .read(inventoryProvider.notifier)
                    .addBatch(item.id, item.step),
                icon: const Icon(Icons.add),
                label: Text(s.newBatch),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static int _byExpiry(Batch a, Batch b) {
    final x = a.bestBefore, y = b.bestBefore;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return x.compareTo(y);
  }
}

class _BatchTile extends ConsumerStatefulWidget {
  const _BatchTile({
    super.key,
    required this.batch,
    required this.item,
    required this.today,
  });

  final Batch batch;
  final CatalogItem item;
  final DateTime today;

  @override
  ConsumerState<_BatchTile> createState() => _BatchTileState();
}

class _BatchTileState extends ConsumerState<_BatchTile> {
  late final TextEditingController _location = TextEditingController(
    text: widget.batch.location ?? '',
  );

  @override
  void dispose() {
    _location.dispose();
    super.dispose();
  }

  InventoryNotifier get _inv => ref.read(inventoryProvider.notifier);

  Future<void> _pickDate() async {
    final current = widget.batch.bestBefore;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? addCalendarDays(widget.today, 365),
      // Ein vorhandenes Datum liegt immer im Rahmen, sonst stürzt der
      // Kalender ab (z. B. sehr altes MHD aus einer Datei).
      firstDate: DateTime(
        min(widget.today.year - 5, current?.year ?? widget.today.year),
      ),
      lastDate: DateTime(
        max(widget.today.year + 30, current?.year ?? widget.today.year),
        12,
        31,
      ),
      helpText: ref.read(stringsProvider).bestBefore,
    );
    if (picked == null || !mounted) return;
    // Während der Dialog offen war, kann sich die Charge geändert haben:
    // den aktuellen Stand nehmen, nicht den beim Öffnen.
    final latest = _latest;
    if (latest != null) _inv.updateBatch(latest.copyWith(bestBefore: picked));
  }

  Batch? get _latest => ref
      .read(inventoryProvider)
      .where((x) => x.id == widget.batch.id)
      .firstOrNull;

  /// Speichert bei jedem Zeichen, damit der Ort auch dann bleibt, wenn das
  /// Blatt mit der Zurück-Taste geschlossen wird.
  void _saveLocation() {
    final text = _location.text.trim();
    final b = _latest;
    if (b == null || text == (b.location ?? '')) return;
    _inv.updateBatch(
      text.isEmpty ? b.withoutLocation() : b.copyWith(location: text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.batch;
    final s = ref.watch(stringsProvider);
    final step = widget.item.step;
    final status = b.statusOn(widget.today);
    final color = switch (status) {
      BestBeforeStatus.expired => AppColors.bad,
      BestBeforeStatus.soon => AppColors.warn,
      BestBeforeStatus.ok => Theme.of(context).colorScheme.outline,
    };

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${s.qty(b.quantity)} ${widget.item.unitFor(b.quantity)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: s.quantityDecrease,
                  onPressed: () => _inv.updateBatch(
                    b.copyWith(
                      quantity: cleanQuantity(max(0, b.quantity - step)),
                    ),
                  ),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                IconButton(
                  tooltip: s.quantityIncrease,
                  onPressed: () => _inv.updateBatch(
                    b.copyWith(quantity: cleanQuantity(b.quantity + step)),
                  ),
                  icon: const Icon(Icons.add_circle_outline),
                ),
                IconButton(
                  tooltip: s.deleteBatch,
                  onPressed: () => _inv.removeBatch(b.id),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: status == BestBeforeStatus.ok
                          ? null
                          : AppColors.asText(
                              color,
                              Theme.of(context).brightness,
                            ),
                      side: BorderSide(color: color),
                    ),
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text(
                      b.bestBefore == null
                          ? s.setBestBefore
                          : s.bestBeforeOn(
                              b.bestBefore!,
                              expired: status == BestBeforeStatus.expired,
                            ),
                    ),
                  ),
                ),
                if (b.bestBefore != null)
                  IconButton(
                    tooltip: s.removeBestBefore,
                    onPressed: () => _inv.updateBatch(b.withoutBestBefore()),
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextField(
                controller: _location,
                decoration: InputDecoration(
                  labelText: s.location,
                  hintText: s.locationHint,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.done,
                onChanged: (_) => _saveLocation(),
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
