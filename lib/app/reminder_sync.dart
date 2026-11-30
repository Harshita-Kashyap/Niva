import 'package:shared_preferences/shared_preferences.dart';
import '../core/notifications/notification_service.dart';
import '../domain/app_settings.dart';
import '../domain/models/routine_with_status.dart';
import '../domain/reminders/reminder_planner.dart';

/// Re-plans every upcoming notification from current data. Called whenever
/// routines or settings change, and when the reminder switch/time changes.
/// Silent no-op when reminders are off or the platform has no notifications.
Future<void> syncReminders({
  required List<RoutineWithStatus> routines,
  required AppSettings settings,
}) async {
  try {
    final p = await SharedPreferences.getInstance();
    if (!(p.getBool('reminder_on') ?? false)) return;
    final now = DateTime.now();
    final rules = settings.rules;
    await NotificationService.scheduleUpcoming(
      p.getInt('reminder_h') ?? 20,
      p.getInt('reminder_m') ?? 0,
      todayBody: rules.vacationActive(now) ? null : ReminderPlanner.bodyForToday(routines),
      fallbackBody: ReminderPlanner.fallbackBody,
      timed: ReminderPlanner.timedReminders(routines, now, rules: rules),
      rules: rules,
      private: settings.privateNotifications,
    );
  } catch (_) {}
}
