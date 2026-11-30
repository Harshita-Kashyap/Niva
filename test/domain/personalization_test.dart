import 'package:flutter_test/flutter_test.dart';
import 'package:niva/core/utils/time_format.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/frequency.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/reminders/reminder_planner.dart';
import 'package:niva/domain/routine_templates.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';

void main() {
  group('Frequency.fromTimesPerDays', () {
    test('every day', () {
      final f = Frequency.fromTimesPerDays(1, 1);
      expect(f.type, FrequencyType.daily);
      expect(f.describe(), 'Every day');
    });
    test('times == days collapses to daily', () {
      expect(Frequency.fromTimesPerDays(7, 7).type, FrequencyType.daily);
    });
    test('once every N days', () {
      final f = Frequency.fromTimesPerDays(1, 3);
      expect((f.type, f.target, f.window), (FrequencyType.everyNDays, 1, 3));
      expect(f.describe(), 'Every 3 days');
    });
    test('N per window', () {
      final f = Frequency.fromTimesPerDays(3, 7);
      expect((f.type, f.target, f.window), (FrequencyType.timesPerWindow, 3, 7));
      expect(f.describe(), '3 times a week');
      expect(Frequency.fromTimesPerDays(2, 10).describe(), '2 times every 10 days');
    });
    test('friendly names', () {
      expect(Frequency.fromTimesPerDays(1, 7).describe(), 'Once a week');
      expect(Frequency.fromTimesPerDays(1, 30).describe(), 'Once a month');
    });
    test('invalid input is clamped, never throws', () {
      final f = Frequency.fromTimesPerDays(9, 4); // more times than days
      expect(f.type, FrequencyType.daily);
      expect(Frequency.fromTimesPerDays(0, 0).type, FrequencyType.daily);
    });
  });

  group('time format', () {
    test('friendly', () {
      expect(friendlyTime('07:30'), '7:30 AM');
      expect(friendlyTime('00:05'), '12:05 AM');
      expect(friendlyTime('12:00'), '12:00 PM');
      expect(friendlyTime('21:30'), '9:30 PM');
    });
    test('invalid -> null', () {
      expect(friendlyTime(null), isNull);
      expect(friendlyTime('25:00'), isNull);
      expect(friendlyTime('abc'), isNull);
    });
    test('round trip', () {
      final t = parseHm(toHm(7, 5))!;
      expect((t.hour, t.minute), (7, 5));
    });
  });

  test('every template is valid and schedulable', () {
    for (final t in routineTemplates) {
      final f = Frequency.fromTimesPerDays(t.times, t.days);
      expect(t.name, isNotEmpty);
      if (t.time != null) expect(parseHm(t.time), isNotNull, reason: t.name);
      final now = DateTime(2026, 9, 28, 9);
      final r = RoutineRule(
        id: t.name, name: t.name, category: t.category, frequencyType: f.type,
        targetCount: f.target, windowDays: f.window, createdAt: now, updatedAt: now);
      expect(() => RoutineScheduler.evaluate(rule: r, completionDates: const [], now: now), returnsNormally);
    }
  });

  group('timed reminders', () {
    final now = DateTime(2026, 9, 28, 9);
    RoutineRule rule(String name, {String? time, FrequencyType type = FrequencyType.daily, int target = 1, int window = 1, String? tiny}) =>
        RoutineRule(id: name, name: name, category: RoutineCategory.skin, frequencyType: type,
            targetCount: target, windowDays: window, preferredTime: time, tinyVersion: tiny,
            emoji: '🌸', createdAt: now, updatedAt: now);
    eval(RoutineRule r, {List<DateTime> done = const []}) =>
        RoutineScheduler.evaluate(rule: r, completionDates: done, now: now);

    test('daily timed routine: today (if time ahead) + next days', () {
      final out = ReminderPlanner.timedReminders([eval(rule('Sunscreen', time: '20:00'))], now);
      expect(out.length, 3);
      expect(out.first.at, DateTime(2026, 9, 28, 20));
    });
    test('time already passed today skips today', () {
      final out = ReminderPlanner.timedReminders([eval(rule('Sunscreen', time: '08:00'))], now);
      expect(out.first.at, DateTime(2026, 9, 29, 8));
    });
    test('done today -> no reminder today', () {
      final out = ReminderPlanner.timedReminders([eval(rule('Sunscreen', time: '20:00'), done: [now])], now);
      expect(out.first.at.day, 29);
    });
    test('weekly routine done yesterday is not nagged tomorrow', () {
      final r = rule('Mask', time: '20:00', type: FrequencyType.timesPerWindow, window: 7);
      final out = ReminderPlanner.timedReminders([eval(r, done: [DateTime(2026, 9, 27, 20)])], now);
      expect(out, isEmpty); // next due ~4 Oct, beyond the 3-day horizon
    });
    test('routines without a time never get a timed reminder', () {
      expect(ReminderPlanner.timedReminders([eval(rule('A'))], now), isEmpty);
    });
    test('daily check-in leaves timed routines to their own reminder', () {
      expect(ReminderPlanner.bodyForToday([eval(rule('A', time: '20:00'))]), isNull);
      expect(ReminderPlanner.bodyForToday([eval(rule('B'))]), contains('B'));
    });
    test('ids are stable and distinct', () {
      expect(ReminderPlanner.stableId('x|0'), ReminderPlanner.stableId('x|0'));
      expect(ReminderPlanner.stableId('x|0'), isNot(ReminderPlanner.stableId('x|1')));
    });
  });
}
