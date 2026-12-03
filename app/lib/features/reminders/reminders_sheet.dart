import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/reminders/reminder_planner.dart';
import '../../state/providers.dart';

Future<void> showRemindersSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const RemindersSheet(),
    );

/// Einstellungen und Vorschau der lokalen MHD-Erinnerungen.
class RemindersSheet extends ConsumerStatefulWidget {
  const RemindersSheet({super.key});

  @override
  ConsumerState<RemindersSheet> createState() => _RemindersSheetState();
}

class _RemindersSheetState extends ConsumerState<RemindersSheet> {
  bool _busy = false;
  String? _note;

  Future<void> _toggle(bool on) async {
    final notifier = ref.read(remindersEnabledProvider.notifier);
    if (!on) {
      notifier.set(false);
      setState(() => _note = null);
      return;
    }
    setState(() => _busy = true);
    final granted = await ref
        .read(reminderSchedulerProvider)
        .requestPermission();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = granted ? null : ref.read(stringsProvider).remindersDenied;
    });
    if (granted) notifier.set(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheduler = ref.watch(reminderSchedulerProvider);
    final enabled = ref.watch(remindersEnabledProvider);
    final planned = ref.watch(plannedRemindersProvider);
    final s = ref.watch(stringsProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.reminders, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(s.remindersIntro),
            const SizedBox(height: 8),
            if (!scheduler.supported)
              Text(
                s.remindersWeb,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              )
            else
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.remindersSwitch),
                value: enabled,
                onChanged: _busy ? null : _toggle,
              ),
            if (_note != null)
              Text(
                _note!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            const SizedBox(height: 16),
            Text(s.upNext, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            for (final r in planned.take(5)) _ReminderTile(reminder: r),
            if (planned.length > 5)
              Text(
                s.andMore(planned.length - 5),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}

class _ReminderTile extends ConsumerWidget {
  const _ReminderTile({required this.reminder});

  final PlannedReminder reminder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(switch (reminder.kind) {
      ReminderKind.soon => Icons.schedule,
      ReminderKind.expires => Icons.event_busy_outlined,
      ReminderKind.checkup => Icons.fact_check_outlined,
    }),
    title: Text(
      '${ref.watch(stringsProvider).date(reminder.at)} · ${reminder.title}',
    ),
    subtitle: Text(reminder.body),
  );
}
