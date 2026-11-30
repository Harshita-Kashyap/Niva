import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../../domain/reminder_rules.dart';
import '../../domain/reminders/reminder_planner.dart';
import '../app_info.dart';

/// One gentle daily check-in, plus an optional nudge at the preferred time of
/// routines that have one. Everything is re-planned on every data change.
class NotificationService {
  NotificationService._();
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _baseId = 100;

  /// [onBackground] must be a top-level `@pragma('vm:entry-point')` function:
  /// it runs in its own isolate when a notification button is tapped.
  static Future<void> init({
    DidReceiveBackgroundNotificationResponseCallback? onBackground,
    DidReceiveNotificationResponseCallback? onForeground,
  }) async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: onForeground,
      onDidReceiveBackgroundNotificationResponse: onBackground,
    );
  }

  static Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? true;
  }

  /// Schedules one-shot reminders for the next [days] days at [hour]:[minute].
  /// One-shots (re-planned whenever data changes or the app opens) avoid DST
  /// drift and let today's text reflect what is actually due. Pass
  /// [todayBody] = null to stay silent today (nothing due / all done).
  static Future<void> scheduleUpcoming(int hour, int minute,
      {required String? todayBody,
      int days = 7,
      String fallbackBody = '',
      List<TimedReminder> timed = const [],
      ReminderRules rules = const ReminderRules(),
      bool private = false}) async {
    await cancel();
    final now = DateTime.now();
    for (var i = 0; i < days; i++) {
      final t = DateTime(now.year, now.month, now.day + i, hour, minute);
      if (!t.isAfter(now) || !rules.allows(t)) continue;
      final raw = i == 0 ? todayBody : fallbackBody;
      if (raw == null) continue;
      // Private mode: nothing about your routines on the lock screen.
      final body = private ? 'You have a gentle reminder.' : raw;
      await _plugin.zonedSchedule(
        _baseId + i,
        AppInfo.name,
        body,
        tz.TZDateTime.from(t, tz.UTC), // same instant; one-shot so no DST drift
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'niva_daily',
            'Daily check-in',
            channelDescription: 'One gentle reminder a day',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
    for (final r in timed) {
      await _plugin.zonedSchedule(
        r.id,
        private ? AppInfo.name : r.title,
        private ? 'You have a gentle reminder.' : r.body,
        tz.TZDateTime.from(r.at, tz.UTC),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'niva_routines',
            'Routine reminders',
            channelDescription: 'A nudge at the time you chose for a routine',
            // One-tap answers without opening the app.
            actions: [
              AndroidNotificationAction('done', 'Done ✓', showsUserInterface: false, cancelNotification: true),
              AndroidNotificationAction('tomorrow', 'Tomorrow', showsUserInterface: false, cancelNotification: true),
            ],
          ),
        ),
        payload: r.routineId,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// We are the only scheduler, so wipe everything (daily + timed).
  static Future<void> cancel() => _plugin.cancelAll();
}
