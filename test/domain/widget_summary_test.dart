import 'package:flutter_test/flutter_test.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/models/routine_with_status.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';
import 'package:niva/domain/widget_summary.dart';

void main() {
  final now = DateTime(2026, 11, 4, 9);
  RoutineWithStatus daily(String name, {bool done = false, String? time, bool enabled = true}) {
    final r = RoutineRule(
      id: name, name: name, category: RoutineCategory.skin, frequencyType: FrequencyType.daily,
      targetCount: 1, windowDays: 1, preferredTime: time, enabled: enabled, emoji: '🌸', createdAt: now, updatedAt: now);
    return RoutineScheduler.evaluate(rule: r, completionDates: done ? [now] : const [], now: now);
  }

  test('progress, next routine and "+N more"', () {
    final s = WidgetSummary.build([daily('A', done: true), daily('B'), daily('C')], now);
    expect(s.title, 'Today · 1/3');
    expect(s.percent, 33);
    expect(s.hasNext, isTrue);
    expect(s.next, contains('B'));
    expect(s.nextId, 'B');
    expect(s.sub, '+1 more today');
    expect(s.dateKey, '2026-11-04');
  });

  test('earlier time of day comes first', () {
    final s = WidgetSummary.build([daily('Late', time: '21:00'), daily('Early', time: '07:00')], now);
    expect(s.nextId, 'Early');
  });

  test('all done', () {
    final s = WidgetSummary.build([daily('A', done: true), daily('B', done: true)], now);
    expect(s.title, 'Today · 2/2');
    expect(s.next, contains('All done'));
    expect(s.percent, 100);
    expect(s.hasNext, isFalse);
    expect(s.nextId, '');
  });

  test('nothing due and nothing done', () {
    final s = WidgetSummary.build([], now);
    expect(s.title, 'Today');
    expect(s.next, contains('Nothing due'));
    expect(s.percent, 0);
  });

  test('paused routines are ignored', () {
    final s = WidgetSummary.build([daily('A', enabled: false)], now);
    expect(s.hasNext, isFalse);
  });

  test('vacation mode shows a rest state', () {
    final s = WidgetSummary.build([daily('A')], now, onVacation: true);
    expect(s.title, 'Vacation mode');
    expect(s.hasNext, isFalse);
  });

  test('private mode hides routine names and the Done button', () {
    final s = WidgetSummary.build([daily('Therapy'), daily('Mask')], now, hideNames: true);
    expect(s.next, 'Open Niva');
    expect(s.sub, '2 to do');
    expect(s.nextId, '');
    expect(s.hasNext, isFalse);
    expect(s.title.contains('Therapy'), isFalse);
  });
}
