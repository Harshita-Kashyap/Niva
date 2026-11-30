/// User-chosen defaults. Used until there is enough history (2+ periods) to
/// learn the real cycle length; the period duration is also the fallback for
/// entries without a recorded end date.
class CycleSettings {
  const CycleSettings({this.cycleLength = 28, this.periodLength = 5});

  static const minCycle = 20, maxCycle = 60, minPeriod = 1, maxPeriod = 15;

  final int cycleLength;
  final int periodLength;

  CycleSettings copyWith({int? cycleLength, int? periodLength}) => CycleSettings(
        cycleLength: (cycleLength ?? this.cycleLength).clamp(minCycle, maxCycle),
        periodLength: (periodLength ?? this.periodLength).clamp(minPeriod, maxPeriod),
      );
}
