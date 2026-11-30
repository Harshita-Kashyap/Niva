import 'package:flutter_test/flutter_test.dart';
import 'package:niva/core/security/authenticator.dart';
import 'package:niva/domain/app_settings.dart';
import 'package:niva/domain/coming_up.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/models/routine_with_status.dart';
import 'package:niva/domain/reminder_rules.dart';
import 'package:niva/domain/reminders/reminder_planner.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';

void main() {
  final now = DateTime(2026, 11, 4, 9); // Wed

  RoutineRule rule(String name,
          {FrequencyType type = FrequencyType.daily, int target = 1, int window = 1, int? minGap, String? time, bool enabled = true}) =>
      RoutineRule(
        id: name, name: name, category: RoutineCategory.skin, frequencyType: type,
        targetCount: target, windowDays: window, minimumGapDays: minGap, preferredTime: time,
        enabled: enabled, emoji: '🌸', createdAt: now, updatedAt: now);
  RoutineWithStatus ev(RoutineRule r, {List<DateTime> done = const []}) =>
      RoutineScheduler.evaluate(rule: r, completionDates: done, now: now);
  DateTime daysAgo(int n) => DateTime(2026, 11, 4 - n, 9);

  group('ComingUp', () {
    test('daily routine appears every day', () {
      final days = ComingUp.compute([ev(rule('A'))], now);
      expect(days.length, 7);
      expect(days.every((d) => d.items.length == 1), isTrue);
    });
    test('daily done today starts tomorrow', () {
      final days = ComingUp.compute([ev(rule('A'), done: [now])], now);
      expect(days.first.items, isEmpty);
      expect(days[1].items.length, 1);
    });
    test('weekly routine lands on its next-due day and repeats by its gap', () {
      // 1x/7d done 5 days ago -> next due in 2 days; then +7 (outside window)
      final r = ev(rule('Mask', type: FrequencyType.timesPerWindow, window: 7), done: [daysAgo(5)]);
      final days = ComingUp.compute([r], now);
      final idx = [for (var i = 0; i < 7; i++) if (days[i].items.isNotEmpty) i];
      expect(idx, [2]);
    });
    test('2x/7d repeats every ~4 days inside the week', () {
      final r = ev(rule('Hair', type: FrequencyType.timesPerWindow, target: 2, window: 7), done: [daysAgo(3)]);
      final days = ComingUp.compute([r], now);
      final idx = [for (var i = 0; i < 7; i++) if (days[i].items.isNotEmpty) i];
      expect(idx, [1, 5]); // 4 Nov - 3d + 4d = 5 Nov, then +4 days
    });
    test('overdue routines are shown today, not in the past', () {
      final r = ev(rule('Old', type: FrequencyType.timesPerWindow, window: 7), done: [daysAgo(30)]);
      expect(ComingUp.compute([r], now).first.items.length, 1);
    });
    test('snoozed routine moves to its snooze day', () {
      final r = ev(rule('S', type: FrequencyType.timesPerWindow, window: 7), done: [daysAgo(20)])
          .copyWith(snoozedUntil: DateTime(2026, 11, 5));
      final days = ComingUp.compute([r], now);
      expect(days.first.items, isEmpty);
      expect(days[1].items.length, 1);
    });
    test('paused routines never appear', () {
      final r = ev(rule('P', enabled: false));
      expect(ComingUp.compute([r], now).every((d) => d.items.isEmpty), isTrue);
    });
  });

  group('Consistency ring data', () {
    test('counts distinct active days in the last 7', () {
      final r = ev(rule('A'), done: [daysAgo(0), daysAgo(0), daysAgo(1), daysAgo(3), daysAgo(8)]);
      expect(r.activeDaysLast7, 3); // today, yesterday, 3 days ago (8 days ago excluded)
    });
    test('never resets to zero abruptly — drifts down as days pass', () {
      expect(ev(rule('A'), done: [daysAgo(6)]).activeDaysLast7, 1);
      expect(ev(rule('A'), done: [daysAgo(7)]).activeDaysLast7, 0);
    });
    test('only shown for things you do most days', () {
      expect(ev(rule('D')).showsConsistency, isTrue);
      expect(ev(rule('W', type: FrequencyType.timesPerWindow, window: 7)).showsConsistency, isFalse);
      expect(ev(rule('4x', type: FrequencyType.timesPerWindow, target: 4, window: 7)).showsConsistency, isTrue);
    });
  });

  group('ReminderRules', () {
    test('overnight quiet window wraps midnight', () {
      const r = ReminderRules(quietStartMin: 22 * 60, quietEndMin: 7 * 60);
      expect(r.allows(DateTime(2026, 11, 4, 23)), isFalse);
      expect(r.allows(DateTime(2026, 11, 4, 3)), isFalse);
      expect(r.allows(DateTime(2026, 11, 4, 7)), isTrue); // end is exclusive
      expect(r.allows(DateTime(2026, 11, 4, 12)), isTrue);
    });
    test('same-day quiet window', () {
      const r = ReminderRules(quietStartMin: 13 * 60, quietEndMin: 15 * 60);
      expect(r.allows(DateTime(2026, 11, 4, 14)), isFalse);
      expect(r.allows(DateTime(2026, 11, 4, 15)), isTrue);
    });
    test('no quiet hours configured allows everything', () {
      expect(const ReminderRules().allows(DateTime(2026, 11, 4, 3)), isTrue);
    });
    test('vacation blocks through its last day inclusive', () {
      final r = ReminderRules(vacationUntil: DateTime(2026, 11, 6));
      expect(r.allows(DateTime(2026, 11, 6, 20)), isFalse);
      expect(r.allows(DateTime(2026, 11, 7, 8)), isTrue);
      expect(r.vacationActive(DateTime(2026, 11, 4)), isTrue);
    });
    test('timed reminders honour quiet hours and vacation', () {
      final items = [ev(rule('Night', time: '23:00')), ev(rule('Day', time: '12:00'))];
      const quiet = ReminderRules(quietStartMin: 22 * 60, quietEndMin: 7 * 60);
      final out = ReminderPlanner.timedReminders(items, now, rules: quiet);
      expect(out.every((r) => r.title.contains('Day')), isTrue);
      final vac = ReminderRules(vacationUntil: DateTime(2026, 11, 5));
      final out2 = ReminderPlanner.timedReminders(items, now, rules: vac);
      expect(out2.every((r) => r.at.day >= 6), isTrue);
    });
  });

  group('AppSettings', () {
    test('quiet rules only apply when enabled', () {
      expect(const AppSettings().rules.allows(DateTime(2026, 11, 4, 23)), isTrue);
      expect(const AppSettings(quietEnabled: true).rules.allows(DateTime(2026, 11, 4, 23)), isFalse);
    });
    test('gentle day is for today only', () {
      final s = AppSettings(gentleDay: DateTime(2026, 11, 4, 8));
      expect(s.gentleToday(DateTime(2026, 11, 4, 22)), isTrue);
      expect(s.gentleToday(DateTime(2026, 11, 5, 1)), isFalse);
    });
    test('vacation helpers and clearing', () {
      final s = AppSettings(vacationUntil: DateTime(2026, 11, 6));
      expect(s.onVacation(now), isTrue);
      expect(s.copyWith(clearVacation: true).onVacation(now), isFalse);
    });
  });

  group('shouldRelock', () {
    final t = DateTime(2026, 11, 4, 10);
    test('relocks only after the grace period', () {
      expect(shouldRelock(pausedAt: t, now: t.add(const Duration(seconds: 10))), isFalse);
      expect(shouldRelock(pausedAt: t, now: t.add(const Duration(seconds: 45))), isTrue);
    });
    test('never relocks without a pause', () {
      expect(shouldRelock(pausedAt: null, now: t), isFalse);
    });
  });
}
