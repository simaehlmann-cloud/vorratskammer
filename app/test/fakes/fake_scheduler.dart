import 'package:vorratskammer/data/reminders/reminder_scheduler.dart';
import 'package:vorratskammer/domain/reminders/reminder_planner.dart';

class FakeScheduler implements ReminderScheduler {
  FakeScheduler({this.grant = true, this.supported = true});

  bool grant;
  @override
  final bool supported;
  int permissionRequests = 0;
  final calls = <List<PlannedReminder>>[];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grant;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async =>
      calls.add(reminders);
}
