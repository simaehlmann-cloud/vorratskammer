import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../domain/inventory/expiry.dart';
import '../../state/providers.dart';
import '../batches/batch_editor.dart';
import '../detail_card/category_info.dart';
import '../common/page_layout.dart';

/// Bald ablaufende und abgelaufene Chargen.
final expiringProvider = Provider<List<ExpiringBatch>>((ref) {
  final catalog = ref.watch(catalogProvider);
  if (catalog == null) return const [];
  return expiringBatches(
    batches: ref.watch(inventoryProvider),
    catalog: catalog,
    today: ref.watch(todayProvider),
  );
});

Future<void> showExpiry(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const ExpiryScreen()));

/// Schmaler Hinweis auf der Startseite, nur wenn etwas bald abläuft.
class ExpiryBanner extends ConsumerWidget {
  const ExpiryBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(expiringProvider);
    if (list.isEmpty) return const SizedBox.shrink();
    final s = ref.watch(stringsProvider);
    final expired = list.where((e) => e.expired).length;
    final color = expired > 0 ? AppColors.bad : AppColors.warn;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Material(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: const ValueKey('expiry-banner'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => showExpiry(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.event_busy_outlined, color: color, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.expiryBanner(list.length - expired, expired),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// „Bald aufbrauchen“: was abläuft, mit Tagen bis zum MHD. Antippen öffnet
/// die Chargen zum Anpassen (verbraucht, nachgekauft, neues MHD).
class ExpiryScreen extends ConsumerWidget {
  const ExpiryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final list = ref.watch(expiringProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.expiryTitle)),
      body: list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  s.expiryNone,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            )
          : ListView(
              padding: readingInsets(
                context,
                const EdgeInsets.only(bottom: 32),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Text(s.expiryHint),
                ),
                for (final e in list)
                  ListTile(
                    key: ValueKey('expiry-${e.batch.id}'),
                    leading: Icon(
                      categoryInfo[e.item.category]!.icon,
                      color: e.expired ? AppColors.bad : AppColors.warn,
                    ),
                    title: Text(e.item.name),
                    subtitle: Text(
                      '${s.qty(e.batch.quantity)} ${e.item.unitFor(e.batch.quantity)} · '
                      '${s.bestBeforeOn(e.batch.bestBefore!, expired: e.expired)}',
                    ),
                    trailing: Text(
                      s.expiryDays(e.daysLeft),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: e.expired
                            ? AppColors.asText(
                                AppColors.bad,
                                Theme.of(context).brightness,
                              )
                            : null,
                      ),
                    ),
                    onTap: () => showBatchEditor(context, e.item),
                  ),
              ],
            ),
    );
  }
}
