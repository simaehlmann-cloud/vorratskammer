import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/persistence/app_store.dart';
import '../../state/providers.dart';

/// Meldet, wenn sich der Stand nicht speichern oder beim Start nicht lesen
/// ließ. Sonst unsichtbar.
class StorageNotice extends ConsumerWidget {
  const StorageNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final failed = ref.watch(saveFailedProvider);
    final problem = ref.watch(loadProblemProvider);
    if (!failed && problem == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Material(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 0),
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  failed
                      ? s.saveFailed
                      : problem == LoadProblem.restoredBackup
                      ? s.restoredBackup
                      : s.dataUnreadable,
                  style: TextStyle(color: colors.onErrorContainer),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: failed
                        ? ref.read(saveFailedProvider.notifier).retry
                        : ref.read(loadProblemProvider.notifier).dismiss,
                    child: Text(failed ? s.saveRetry : s.ok),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
