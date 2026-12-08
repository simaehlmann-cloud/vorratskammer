import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/providers.dart';

/// `true`, wenn Pro aktiv ist. Sonst erklärt das Pro-Blatt den Grund.
bool requirePro(BuildContext context, WidgetRef ref, {required String reason}) {
  if (ref.read(proProvider)) return true;
  showProSheet(context, reason: reason);
  return false;
}

/// Öffnet [open] nur mit Vollversion, sonst das Kaufblatt mit [reason].
Future<void> openWithPro(
  BuildContext context,
  WidgetRef ref, {
  required String reason,
  required Future<void> Function() open,
}) async {
  if (requirePro(context, ref, reason: reason)) await open();
}

/// Kaufblatt der Vollversion: Einmalkauf und Wiederherstellen.
Future<void> showProSheet(BuildContext context, {String? reason}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => ProSheet(reason: reason),
  );
}

class ProSheet extends ConsumerStatefulWidget {
  const ProSheet({super.key, this.reason});

  final String? reason;

  @override
  ConsumerState<ProSheet> createState() => _ProSheetState();
}

class _ProSheetState extends ConsumerState<ProSheet> {
  late Future<String?> _price = _loadPrice();

  Future<String?> _loadPrice() =>
      ref.read(proStoreProvider).price().catchError((Object _) => null);

  /// Preis kam nicht an (Netz, Sandbox-Anmeldung): nochmals fragen, statt
  /// einen grauen Knopf ohne Ausweg zu zeigen.
  void _retry() {
    final next = _loadPrice();
    setState(() {
      _price = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pro = ref.watch(proProvider);
    final purchased = ref.watch(proPurchasedProvider);
    final purchase = ref.watch(proPurchaseProvider);
    final store = ref.watch(proStoreProvider);
    final s = ref.watch(stringsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.proTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (pro)
            Text(purchased ? s.proUnlocked : s.proUnlockedTest)
          else if (widget.reason != null)
            Text(s.proReason(widget.reason!)),
          const SizedBox(height: 16),
          for (final f in s.proFeatures)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(f)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(s.proTerms, style: theme.textTheme.bodySmall),
          if (purchase.message != null) ...[
            const SizedBox(height: 12),
            Text(
              purchase.message!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (!purchased && store.supported) ...[
            FutureBuilder<String?>(
              future: _price,
              builder: (context, snap) {
                final waiting = snap.connectionState != ConnectionState.done;
                final price = snap.data;
                final unavailable = !waiting && price == null;
                return SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const Key('pro-buy'),
                    onPressed: purchase.busy || waiting
                        ? null
                        : unavailable
                        ? _retry
                        : () => ref.read(proPurchaseProvider.notifier).buy(),
                    child: Text(
                      waiting
                          ? s.priceLoading
                          : unavailable
                          ? s.storeRetry
                          : s.unlockFor(price!),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: purchase.busy
                    ? null
                    : () => ref.read(proPurchaseProvider.notifier).restore(),
                child: Text(s.restorePurchase),
              ),
            ),
          ] else if (!purchased && !pro)
            Text(s.buyInApp, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(pro ? s.close : s.later),
            ),
          ),
        ],
      ),
    );
  }
}
