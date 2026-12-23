import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/reminders/reminder_planner.dart';
import '../../l10n/strings.dart';
import 'reminder_scheduler.dart';

/// Lokale Benachrichtigungen auf Android und iOS. Kein Server, kein Push.
class LocalNotificationsScheduler implements ReminderScheduler {
  LocalNotificationsScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    S strings = S.de,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _details = NotificationDetails(
         android: AndroidNotificationDetails(
           'mhd',
           strings.notificationChannel,
           channelDescription: strings.notificationChannelDescription,
         ),
         iOS: const DarwinNotificationDetails(),
       );

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _ready;

  final NotificationDetails _details;

  @override
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Einmal je Start; nach einem Fehler beim nächsten Aufruf erneut.
  Future<void> _init() async {
    try {
      await (_ready ??= _setUp());
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  Future<void> _setUp() async {
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Berlin'));
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (!supported) return false;
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> replaceAll(List<PlannedReminder> reminders) async {
    if (!supported) return;
    await _init();
    await _plugin.cancelAllPendingNotifications();
    for (final r in reminders) {
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        notificationDetails: _details,
        // Ungefähre Zeit reicht und braucht keine Sonderberechtigung.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: r.title,
        body: r.body,
      );
    }
  }
}
