import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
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
    setState(() => _busy = true);
    try {
      final file = ref.read(syncControllerProvider).snapshot();
      await ref.read(syncIoProvider).export(file.encode(), file.fileName);
      if (!mounted) return;
      _say('Datei ${file.fileName} erstellt.');
    } catch (e) {
      if (!mounted) return;
      _say('Teilen hat nicht geklappt: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    setState(() => _busy = true);
    VorratFile? file;
    try {
      final bytes = await ref.read(syncIoProvider).pick();
      if (bytes == null) return;
      file = VorratFile.decode(bytes);
    } on FormatException catch (e) {
      if (mounted) _say(e.message, error: true);
      return;
    } catch (e) {
      if (mounted) _say('Die Datei ließ sich nicht öffnen: $e', error: true);
      return;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;

    final mode = await _askMode(file);
    if (mode == null || !mounted) return;
    final result = ref.read(syncControllerProvider).apply(file, mode);
    _say(switch (mode) {
      ImportMode.replace =>
        'Vorrat ersetzt: ${_count(result.batches.length)} übernommen.',
      ImportMode.merge =>
        result.added == 0 && result.updated == 0
            ? 'Alles schon aktuell, nichts geändert.'
            : 'Zusammengeführt: ${_count(result.added)} neu, '
                  '${_count(result.updated)} aktualisiert.',
    });
  }

  static String _count(int n) => n == 1 ? '1 Eintrag' : '$n Einträge';

  Future<ImportMode?> _askMode(VorratFile file) {
    final pets = file.household.pets.values.fold(0, (a, b) => a + b);
    return showDialog<ImportMode>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Datei übernehmen?'),
        content: Text(
          'Stand vom ${formatDate(file.exportedAt)}\n'
          '${_count(file.batches.length)} im Vorrat'
          '${file.customItems.isEmpty ? '' : ', ${file.customItems.length} eigene Artikel'}\n'
          'Haushalt: ${file.household.people} Personen'
          '${pets > 0 ? ' + Haustiere' : ''}\n\n'
          'Zusammenführen ergänzt deinen Vorrat und behält deinen Haushalt. '
          'Ersetzen übernimmt alles aus der Datei, auch den Haushalt.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImportMode.replace),
            child: const Text('Ersetzen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, ImportMode.merge),
            child: const Text('Zusammenführen'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Mit der Familie teilen', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Schicke deinen Vorrat als Datei per Messenger, E-Mail oder '
              'AirDrop. Auf dem anderen Gerät öffnest du hier „Datei '
              'importieren“. Es gibt keinen Server, die Datei geht nur an '
              'die Menschen, denen du sie schickst.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _export,
              icon: const Icon(Icons.ios_share),
              label: const Text('Vorrat teilen'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy ? null : _import,
              icon: const Icon(Icons.file_open_outlined),
              label: const Text('Datei importieren'),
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
            Text(
              'Gut zu wissen: Beim Zusammenführen gilt pro Eintrag die zuletzt '
              'geänderte Fassung. Was auf einem Gerät gelöscht wurde, bleibt '
              'auf dem anderen erhalten. Soll ein Gerät genau den Stand des '
              'anderen haben, wähle „Ersetzen“.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
