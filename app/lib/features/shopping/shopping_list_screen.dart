import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme.dart';
import '../../domain/calculation/shopping_text.dart';
import '../../state/providers.dart';
import '../detail_card/category_info.dart';
import '../detail_card/detail_sheet.dart';
import '../export_pdf/pdf_export.dart';
import '../gaps/gaps_card.dart';
import '../common/page_layout.dart';

Future<void> showShoppingList(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const ShoppingListScreen()));

/// Was im Laden schon im Wagen liegt. Bewusst nur im Speicher: Erledigt ist
/// ein Eintrag erst, wenn er zu Hause im Vorrat eingetragen ist; dann
/// verschwindet die Lücke von selbst.
class ShoppingCheckedNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void toggle(String key) =>
      state = state.contains(key) ? ({...state}..remove(key)) : {...state, key};

  void clear() => state = const {};
}

final shoppingCheckedProvider =
    NotifierProvider<ShoppingCheckedNotifier, Set<String>>(
      ShoppingCheckedNotifier.new,
    );

/// Teilt Text über das System (WhatsApp, Notizen …); in Tests ersetzbar.
final textSharerProvider = Provider<Future<void> Function(String, String)>(
  (ref) =>
      (text, subject) =>
          SharePlus.instance.share(ShareParams(text: text, subject: subject)),
);

/// Die Einkaufsliste in der App: alle Lücken nach Bereich, zum Abhaken im
/// Laden, als Text oder PDF teilbar.
class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final gaps = ref.watch(gapsProvider);
    final result = ref.watch(supplyResultProvider);
    final checked = ref.watch(shoppingCheckedProvider);
    final theme = Theme.of(context);
    final keys = {for (final g in gaps) gapKey(g)};
    final inCart = checked.where(keys.contains).length;
    final groups = gapsByCategory(gaps);

    Future<void> shareText() => ref.read(textSharerProvider)(
      shoppingListText(
        gaps: gaps,
        s: s,
        targetDays: result?.targetDays ?? 0,
        checked: checked,
      ),
      s.shoppingListTitle,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(s.shoppingList),
        actions: [
          if (gaps.isNotEmpty) ...[
            IconButton(
              key: const ValueKey('shopping-share'),
              tooltip: s.shoppingShareText,
              icon: const Icon(Icons.share_outlined),
              onPressed: shareText,
            ),
            IconButton(
              key: const ValueKey('shopping-pdf'),
              tooltip: s.menuShoppingPdf,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => exportPdf(context, ref, PdfKind.shopping),
            ),
          ],
        ],
      ),
      body: gaps.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 64,
                      color: AppColors.forRatio(1),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.shoppingEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(s.shoppingHint),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.shoppingInCart(inCart, gaps.length),
                          key: const ValueKey('shopping-progress'),
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                      if (inCart > 0)
                        TextButton(
                          onPressed: () => ref
                              .read(shoppingCheckedProvider.notifier)
                              .clear(),
                          child: Text(s.shoppingReset),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: LinearProgressIndicator(
                    value: inCart / gaps.length,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                for (final MapEntry(key: c, value: list) in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Row(
                      children: [
                        Icon(
                          categoryInfo[c]!.icon,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.category(c),
                            style: theme.textTheme.titleSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  for (final g in list)
                    _ShoppingRow(
                      checkKey: gapKey(g),
                      title: g.title,
                      hint: g.hint,
                      checked: checked.contains(gapKey(g)),
                      onOpen: () => showCategorySheet(context, g.category),
                    ),
                ],
              ],
            ),
    );
  }
}

class _ShoppingRow extends ConsumerWidget {
  const _ShoppingRow({
    required this.checkKey,
    required this.title,
    required this.hint,
    required this.checked,
    required this.onOpen,
  });

  final String checkKey;
  final String title;
  final String hint;
  final bool checked;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final theme = Theme.of(context);
    return ListTile(
      key: ValueKey('shopping-$checkKey'),
      leading: Checkbox(
        value: checked,
        semanticLabel: title,
        onChanged: (_) =>
            ref.read(shoppingCheckedProvider.notifier).toggle(checkKey),
      ),
      title: Text(
        title,
        style: checked
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant,
              )
            : null,
      ),
      subtitle: Text(hint),
      onTap: () => ref.read(shoppingCheckedProvider.notifier).toggle(checkKey),
      trailing: IconButton(
        tooltip: s.shoppingAddHome,
        icon: const Icon(Icons.add_home_outlined),
        onPressed: onOpen,
      ),
    );
  }
}
