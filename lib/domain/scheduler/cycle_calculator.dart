import 'dart:math';
import '../../core/utils/dates.dart';
import '../models/period_entry.dart';

class CycleStats {
  const CycleStats({
    required this.cycleLengths,
    required this.mean,
    required this.median,
    required this.min,
    required this.max,
    required this.stdDev,
    required this.recentAverage,
    required this.predictedNextStart,
    required this.predictedWindowStart,
    required this.predictedWindowEnd,
    required this.currentCycleDay,
    required this.estimatedPhase,
    required this.periodLength,
    required this.basedOnSettings,
    required this.daysUntilNext,
  });

  final List<int> cycleLengths;
  final double mean;
  final double median;
  final int min;
  final int max;
  final double stdDev;
  final double recentAverage;
  final DateTime predictedNextStart;
  final DateTime predictedWindowStart;
  final DateTime predictedWindowEnd;
  final int currentCycleDay;
  final String estimatedPhase; // always labelled "Estimated" in the UI

  /// Duration (days) used for the latest period.
  final int periodLength;

  /// True while we have < 2 periods and rely on the user's settings.
  final bool basedOnSettings;

  /// Days until predicted start (negative = predicted date already passed).
  final int daysUntilNext;

  bool get isLate => daysUntilNext < 0;
}

class CycleCalculator {
  CycleCalculator._();

  static const _minPlausible = 10, _maxPlausible = 120;

  /// Works from a single logged period (using [defaultCycleLength]) and
  /// learns from history once 2+ periods exist. Returns null only when no
  /// period has started yet. Entries starting in the future are ignored.
  static CycleStats? compute(
    List<PeriodEntryModel> entries, {
    DateTime? now,
    int defaultCycleLength = 28,
    int defaultPeriodLength = 5,
  }) {
    final today = dayOnly(now ?? DateTime.now());
    final sorted = entries.where((e) => !dayOnly(e.startDate).isAfter(today)).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    if (sorted.isEmpty) return null;

    final lengths = <int>[];
    for (var i = 1; i < sorted.length; i++) {
      final l = daysBetween(sorted[i - 1].startDate, sorted[i].startDate);
      if (l >= _minPlausible && l <= _maxPlausible) lengths.add(l);
    }
    final basedOnSettings = lengths.isEmpty;
    final src = basedOnSettings ? [defaultCycleLength] : lengths;

    final mean = src.reduce((a, b) => a + b) / src.length;
    final s = [...src]..sort();
    final median = s.length.isOdd
        ? s[s.length ~/ 2].toDouble()
        : (s[s.length ~/ 2 - 1] + s[s.length ~/ 2]) / 2;
    final variance = src.map((l) => pow(l - mean, 2)).reduce((a, b) => a + b) / src.length;
    final stdDev = sqrt(variance);
    final recentSlice = src.length <= 3 ? src : src.sublist(src.length - 3);
    final recentAverage = recentSlice.reduce((a, b) => a + b) / recentSlice.length;

    final last = sorted.last;
    final lastStart = dayOnly(last.startDate);
    final cycleLen = recentAverage.round();
    final predictedNext = addDays(lastStart, cycleLen);
    // Wider window when the user's cycles vary more.
    final halfWindow = max(2, min(5, stdDev.round()));

    final periodLen = last.recordedLength ?? defaultPeriodLength;
    final day = daysBetween(lastStart, today) + 1;
    final ovulationDay = (cycleLen - 14).clamp(periodLen + 1, max(periodLen + 1, cycleLen));
    final String phase;
    if (day <= periodLen) {
      phase = 'Period';
    } else if (day < ovulationDay) {
      phase = 'Follicular';
    } else if (day <= ovulationDay + 2) {
      phase = 'Ovulation';
    } else {
      phase = 'Luteal';
    }

    return CycleStats(
      cycleLengths: lengths,
      mean: mean,
      median: median,
      min: s.first,
      max: s.last,
      stdDev: stdDev,
      recentAverage: recentAverage,
      predictedNextStart: predictedNext,
      predictedWindowStart: addDays(predictedNext, -halfWindow),
      predictedWindowEnd: addDays(predictedNext, halfWindow),
      currentCycleDay: day,
      estimatedPhase: phase,
      periodLength: periodLen,
      basedOnSettings: basedOnSettings,
      daysUntilNext: daysBetween(today, predictedNext),
    );
  }
}
