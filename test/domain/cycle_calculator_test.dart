import 'package:flutter_test/flutter_test.dart';
import 'package:niva/domain/models/period_entry.dart';
import 'package:niva/domain/scheduler/cycle_calculator.dart';

PeriodEntryModel p(String id, DateTime start, {DateTime? end}) =>
    PeriodEntryModel(id: id, startDate: start, endDate: end);

void main() {
  final today = DateTime(2026, 9, 28, 15);

  test('no entries -> null', () {
    expect(CycleCalculator.compute([], now: today), isNull);
  });

  test('ONE period + user settings is enough to predict', () {
    final s = CycleCalculator.compute([p('a', DateTime(2026, 9, 20))],
        now: today, defaultCycleLength: 30, defaultPeriodLength: 4)!;
    expect(s.basedOnSettings, isTrue);
    expect(s.predictedNextStart, DateTime(2026, 10, 20)); // 20 Sep + 30
    expect(s.currentCycleDay, 9);
    expect(s.daysUntilNext, 22);
    expect(s.periodLength, 4);
    expect(s.isLate, isFalse);
  });

  test('learns from history once 2+ periods exist (ignores settings)', () {
    final entries = [
      p('a', DateTime(2026, 7, 1)),
      p('b', DateTime(2026, 7, 31)), // 30
      p('c', DateTime(2026, 8, 30)), // 30
    ];
    final s = CycleCalculator.compute(entries, now: today, defaultCycleLength: 21)!;
    expect(s.basedOnSettings, isFalse);
    expect(s.mean, 30);
    expect(s.predictedNextStart, DateTime(2026, 9, 29));
  });

  test('recorded end date defines period length', () {
    final s = CycleCalculator.compute(
        [p('a', DateTime(2026, 9, 25), end: DateTime(2026, 9, 27))],
        now: today)!;
    expect(s.periodLength, 3);
    expect(s.estimatedPhase, 'Follicular'); // day 4 > 3-day period
  });

  test('period phase while bleeding', () {
    final s = CycleCalculator.compute([p('a', DateTime(2026, 9, 27))], now: today)!;
    expect(s.estimatedPhase, 'Period');
  });

  test('late period is flagged with negative daysUntilNext', () {
    final s = CycleCalculator.compute([p('a', DateTime(2026, 8, 20))], now: today)!; // due 17 Sep
    expect(s.isLate, isTrue);
    expect(s.daysUntilNext, -11);
  });

  test('implausible gaps (typo / duplicate) are ignored', () {
    final entries = [
      p('a', DateTime(2026, 8, 1)),
      p('b', DateTime(2026, 8, 3)), // 2-day gap: bogus
      p('c', DateTime(2026, 8, 31)), // 28 from b
    ];
    final s = CycleCalculator.compute(entries, now: today)!;
    expect(s.cycleLengths, [28]);
  });

  test('future-dated entries are ignored', () {
    final s = CycleCalculator.compute(
        [p('a', DateTime(2026, 9, 1)), p('b', DateTime(2026, 12, 1))],
        now: today)!;
    expect(s.basedOnSettings, isTrue);
    expect(s.currentCycleDay, 28);
  });

  test('irregular cycles widen the prediction window', () {
    final steady = CycleCalculator.compute([
      p('a', DateTime(2026, 5, 1)), p('b', DateTime(2026, 5, 29)), p('c', DateTime(2026, 6, 26)),
    ], now: today)!;
    final erratic = CycleCalculator.compute([
      p('a', DateTime(2026, 1, 1)), p('b', DateTime(2026, 1, 21)), p('c', DateTime(2026, 3, 1)),
      p('d', DateTime(2026, 3, 25)), p('e', DateTime(2026, 5, 10)),
    ], now: today)!;
    int w(CycleStats s) => s.predictedWindowEnd.difference(s.predictedWindowStart).inDays;
    expect(w(erratic), greaterThan(w(steady)));
  });

  test('PeriodEntryModel.covers uses default length when no end', () {
    final e = p('a', DateTime(2026, 9, 26));
    expect(e.covers(DateTime(2026, 9, 28), 5), isTrue);
    expect(e.covers(DateTime(2026, 9, 28), 2), isFalse);
    expect(e.covers(DateTime(2026, 9, 25), 5), isFalse);
  });
}
