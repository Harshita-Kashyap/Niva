import '../../core/utils/dates.dart';
import '../../core/utils/time_format.dart';
import '../enums.dart';
import '../reminder_rules.dart';
import '../models/routine_with_status.dart';

/// Pure, testable: decides what the daily nudge should say (or whether to
/// stay silent). No plugin / platform imports so it's unit-testable.
class ReminderPlanner {
  ReminderPlanner._();

  static const fallbackBody = 'A gentle check-in 🌿 See what feels right today.';

  /// Items worth nudging about: due now/soon, not done, not skipped/paused.
  static List<RoutineWithStatus> dueItems(List<RoutineWithStatus> all) => all
      .where((r) =>
          !r.completedToday &&
          r.status != RoutineStatus.paused &&
          r.status != RoutineStatus.skipped &&
          (r.actionPriority == ActionPriority.now || r.actionPriority == ActionPriority.soon))
      .toList()
    ..sort((a, b) => a.actionPriority.index.compareTo(b.actionPriority.index));

  /// Body for *today's* reminder. Null => nothing due, don't notify.
  /// Routines with their own time of day get their own nudge, so the general
  /// check-in only talks about the rest.
  static String? bodyForToday(List<RoutineWithStatus> all) {
    final due = dueItems(all).where((r) => r.rule.preferredTime == null).toList();
    if (due.isEmpty) return null;
    final first = '${due.first.rule.emoji} ${due.first.rule.name}';
    if (due.length == 1) return '$first is ready when you are.';
    final rest = due.length - 1;
    return '$first and $rest more today. Tap to log what you did.';
  }

  /// Individual reminders for routines that have a preferred time.
  /// Looks [days] days ahead: a routine is included for a day when it is
  /// expected due by then (and, today, not already done / skipped / paused).
  static List<TimedReminder> timedReminders(List<RoutineWithStatus> all, DateTime now, {int days = 3, ReminderRules rules = const ReminderRules()}) {
    final out = <TimedReminder>[];
    for (final r in all) {
      final t = parseHm(r.rule.preferredTime);
      if (t == null || r.status == RoutineStatus.paused) continue;
      for (var i = 0; i < days; i++) {
        final day = addDays(dayOnly(now), i);
        final at = DateTime(day.year, day.month, day.day, t.hour, t.minute);
        if (!at.isAfter(now) || !rules.allows(at)) continue;
        if (i == 0) {
          if (r.completedToday || r.status == RoutineStatus.skipped) continue;
          if (r.snoozedUntil != null) continue;
        }
        final due = r.nextDue;
        final isDue = r.rule.frequencyType == FrequencyType.daily ||
            (due != null && !dayOnly(due).isAfter(day)) ||
            r.neverDone;
        if (!isDue) continue;
        out.add(TimedReminder(
          routineId: r.rule.id,
          id: stableId('${r.rule.id}|$i'),
          at: at,
          title: '${r.rule.emoji} ${r.rule.name}',
          body: r.rule.tinyVersion == null ? 'Ready when you are.' : 'Tiny version: ${r.rule.tinyVersion}',
        ));
      }
    }
    out.sort((a, b) => a.at.compareTo(b.at));
    return out.take(40).toList(); // stay well below Android's 500-alarm limit
  }

  /// Deterministic positive 31-bit id (String.hashCode is not stable across runs).
  static int stableId(String s) {
    var h = 17;
    for (final c in s.codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    return 1000 + h % 1000000000;
  }
}

class TimedReminder {
  final String routineId;
  const TimedReminder({required this.routineId, required this.id, required this.at, required this.title, required this.body});
  final int id;
  final DateTime at;
  final String title;
  final String body;
}
