import '../../domain/reminders/reminder_planner.dart';

/// Plattform-Schnittstelle für lokale Erinnerungen.
abstract interface class ReminderScheduler {
  /// `false` z. B. im Browser: dort gibt es keine geplanten Benachrichtigungen.
  bool get supported;

  /// Fragt die Erlaubnis an. `true`, wenn Benachrichtigungen erlaubt sind.
  Future<bool> requestPermission();

  /// Ersetzt alle geplanten Erinnerungen durch [reminders].
  Future<void> replaceAll(List<PlannedReminder> reminders);
}

class NoopReminderScheduler implements ReminderScheduler {
  const NoopReminderScheduler();

  @override
  bool get supported => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {}
}
