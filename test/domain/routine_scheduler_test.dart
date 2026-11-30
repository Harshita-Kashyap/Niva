import 'package:flutter_test/flutter_test.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';

RoutineRule rule(FrequencyType t, int target, int window,
        {int? minGap, RoutinePriority p = RoutinePriority.normal, String name = 'Test'}) =>
    RoutineRule(
      id: name,
      name: name,
      category: RoutineCategory.hair,
      frequencyType: t,
      targetCount: target,
      windowDays: window,
      minimumGapDays: minGap,
      priority: p,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

void main() {
  final now = DateTime(2026, 9, 28, 12);
  DateTime daysAgo(int d, [int hour = 9]) => DateTime(2026, 9, 28 - d, hour);

  group('daily', () {
    final r = rule(FrequencyType.daily, 1, 1);
    test('due until done, then completed; next due tomorrow', () {
      expect(RoutineScheduler.evaluate(rule: r, completionDates: [], now: now).status, RoutineStatus.due);
      final done = RoutineScheduler.evaluate(rule: r, completionDates: [now], now: now);
      expect(done.status, RoutineStatus.completed);
      expect(done.nextDue, DateTime(2026, 9, 29));
    });
    test('yesterday does not carry debt', () {
      final e = RoutineScheduler.evaluate(rule: r, completionDates: [daysAgo(1)], now: now);
      expect(e.status, RoutineStatus.due);
      expect(e.neverDone, isFalse);
    });
    test('skip today', () {
      final e = RoutineScheduler.evaluate(rule: r, completionDates: [], skipDates: [now], now: now);
      expect(e.status, RoutineStatus.skipped);
    });
    test('paused wins over everything', () {
      final p = r.copyWith(enabled: false);
      expect(RoutineScheduler.evaluate(rule: p, completionDates: [], skipDates: [now], now: now).status,
          RoutineStatus.paused);
    });
  });

  group('timesPerWindow (2 per 7 days, ideal gap 3.5d)', () {
    final r = rule(FrequencyType.timesPerWindow, 2, 7);
    test('never done is neutral, not overdue', () {
      final e = RoutineScheduler.evaluate(rule: r, completionDates: [], now: now);
      expect(e.status, RoutineStatus.dueSoon);
      expect(e.neverDone, isTrue);
      expect(e.subtitle, 'Not logged yet');
    });
    test('done yesterday: on track with last-done + next-due copy', () {
      final e = RoutineScheduler.evaluate(rule: r, completionDates: [daysAgo(1)], now: now);
      expect(e.status, RoutineStatus.onTrack);
      expect(e.subtitle, contains('yesterday'));
      expect(e.nextDue, DateTime(2026, 10, 1)); // 27 Sep + round(3.5)=4 days
    });
    test('progresses on track -> dueSoon -> due -> overdue as days pass', () {
      RoutineStatus at(int ago) =>
          RoutineScheduler.evaluate(rule: r, completionDates: [daysAgo(ago)], now: now).status;
      expect(at(1), RoutineStatus.onTrack);
      expect(at(3), RoutineStatus.dueSoon);
      expect(at(4), RoutineStatus.due);
      expect(at(6), RoutineStatus.overdue);
    });
    test('late-night completion counts as a whole calendar day ago next morning', () {
      final lastNight = DateTime(2026, 9, 27, 23, 30);
      final morning = DateTime(2026, 9, 28, 7);
      final e = RoutineScheduler.evaluate(rule: r, completionDates: [lastNight], now: morning);
      expect(e.subtitle, contains('yesterday'));
    });
    test('target reached inside window stays on track', () {
      final e = RoutineScheduler.evaluate(rule: r, completionDates: [daysAgo(2), daysAgo(5)], now: now);
      expect(e.status, RoutineStatus.onTrack);
    });
    test('done today shows completed with honest copy', () {
      final e = RoutineScheduler.evaluate(rule: r, completionDates: [now], now: now);
      expect(e.status, RoutineStatus.completed);
      expect(e.subtitle, 'Done today ✓');
    });
  });

  test('minimum gap keeps routine on track', () {
    final r = rule(FrequencyType.timesPerWindow, 3, 7, minGap: 2);
    final e = RoutineScheduler.evaluate(rule: r, completionDates: [daysAgo(1)], now: now);
    expect(e.status, RoutineStatus.onTrack);
  });

  test('low priority due items are demoted to SOON', () {
    final r = rule(FrequencyType.daily, 1, 1, p: RoutinePriority.low);
    expect(RoutineScheduler.evaluate(rule: r, completionDates: [], now: now).actionPriority,
        ActionPriority.soon);
  });

  group('getNextBestActions', () {
    final all = [
      for (var i = 0; i < 4; i++)
        RoutineScheduler.evaluate(
            rule: rule(FrequencyType.daily, 1, 1, name: 'R$i'), completionDates: const [], now: now),
    ];
    test('time budget limits count', () {
      expect(RoutineScheduler.getNextBestActions(all: all, energy: 'normal', minutes: 5).length, 1);
      expect(RoutineScheduler.getNextBestActions(all: all, energy: 'normal', minutes: 20).length, 3);
    });
    test('gentle day trims one; low energy trims one; never below 1', () {
      expect(RoutineScheduler.getNextBestActions(all: all, energy: 'normal', minutes: 20, gentleDay: true).length, 2);
      expect(RoutineScheduler.getNextBestActions(all: all, energy: 'low', minutes: 5, gentleDay: true).length, 1);
    });
    test('completed and paused never suggested', () {
      final done = RoutineScheduler.evaluate(
          rule: rule(FrequencyType.daily, 1, 1, name: 'D'), completionDates: [now], now: now);
      expect(RoutineScheduler.getNextBestActions(all: [done], energy: 'high', minutes: 60), isEmpty);
    });
  });
}
