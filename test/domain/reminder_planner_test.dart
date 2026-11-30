import 'package:flutter_test/flutter_test.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/reminders/reminder_planner.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';

void main() {
  final now = DateTime(2026, 9, 28, 12);
  RoutineRule r(String name) => RoutineRule(
        id: name,
        name: name,
        category: RoutineCategory.custom,
        frequencyType: FrequencyType.daily,
        targetCount: 1,
        windowDays: 1,
        emoji: '🌿',
        createdAt: now,
        updatedAt: now,
      );
  eval(RoutineRule rule, {bool done = false}) => RoutineScheduler.evaluate(
      rule: rule, completionDates: done ? [now] : const [], now: now);

  test('silent when nothing is due', () {
    expect(ReminderPlanner.bodyForToday([eval(r('A'), done: true)]), isNull);
    expect(ReminderPlanner.bodyForToday([]), isNull);
  });
  test('names the single due item', () {
    expect(ReminderPlanner.bodyForToday([eval(r('Reading'))]), contains('Reading'));
  });
  test('summarises several', () {
    final body = ReminderPlanner.bodyForToday([eval(r('A')), eval(r('B')), eval(r('C'))])!;
    expect(body, contains('2 more'));
  });
  test('paused routines never nag', () {
    expect(ReminderPlanner.bodyForToday([eval(r('A').copyWith(enabled: false))]), isNull);
  });
}
