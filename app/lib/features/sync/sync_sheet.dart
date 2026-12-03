import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/sync/vorrat_file.dart';
import '../../state/providers.dart';

Future<void> showSyncSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => const SyncSheet(),
);

/// Familien-Sync ohne Server: Vorrat als `.vorrat`-Datei teilen und auf
/// einem anderen Gerät übernehmen.
class SyncSheet extends ConsumerStatefulWidget {
  const SyncSheet({super.key});

  @override
  ConsumerState<SyncSheet> createState() => _SyncSheetState();
}

class _SyncSheetState extends ConsumerState<SyncSheet> {
  bool _busy = false;
  String? _note;
  bool _noteIsError = false;

  void _say(String text, {bool error = false}) => setState(() {
    _note = text;
    _noteIsError = error;
  });

  Future<void> _export() async {
    final s = ref.read(stringsProvider);
    setState(() => _busy = true);
    try {
      final file = ref.read(syncControllerProvider).snapshot();
      await ref
          .read(syncIoProvider)
          .export(file.encode(), file.fileName, subject: s.syncShareSubject);
      if (!mounted) return;
      _say(s.syncCreated(file.fileName));
    } catch (e) {
      if (!mounted) return;
      _say(s.syncShareFailed(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final s = ref.read(stringsProvider);
    setState(() => _busy = true);
    VorratFile? file;
    try {
      final bytes = await ref.read(syncIoProvider).pick(title: s.syncPickTitle);
      if (bytes == null) return;
      file = VorratFile.decode(bytes);
    } on VorratFileException catch (e) {
      if (mounted) {
        _say(e.tooNew ? s.syncTooNew : s.syncNotOurFile, error: true);
      }
      return;
    } catch (e) {
      if (mounted) _say(s.syncOpenFailed(e), error: true);
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;

    final mode = await _askMode(file);
    if (mode == null || !mounted) return;
    final result = ref.read(syncControllerProvider).apply(file, mode);
    _say(switch (mode) {
      ImportMode.replace => s.syncReplaced(result.batches.length),
      ImportMode.merge =>
        result.added == 0 && result.updated == 0
            ? s.syncUpToDate
            : s.syncMerged(result.added, result.updated),
    });
  }

  Future<ImportMode?> _askMode(VorratFile file) {
    final s = ref.read(stringsProvider);
    final pets = file.household.pets.values.fold(0, (a, b) => a + b);
    return showDialog<ImportMode>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.syncDialogTitle),
        content: Text(
          s.syncDialogBody(
            exportedAt: file.exportedAt,
            batches: file.batches.length,
            customItems: file.customItems.length,
            people: file.household.people,
            pets: pets > 0,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImportMode.replace),
            child: Text(s.syncReplace),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, ImportMode.merge),
            child: Text(s.syncMerge),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.syncTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(s.syncIntro),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _export,
              icon: const Icon(Icons.ios_share),
              label: Text(s.syncShare),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy ? null : _import,
              icon: const Icon(Icons.file_open_outlined),
              label: Text(s.syncImport),
            ),
            if (_note != null) ...[
              const SizedBox(height: 12),
              Text(
                _note!,
                key: const ValueKey('sync-note'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: _noteIsError
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(s.syncNote, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
