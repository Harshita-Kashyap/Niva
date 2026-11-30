import 'enums.dart';

/// Turns the human sentence "N times every D days" into the scheduler's
/// (type, target, window) triple, and back into words.
class Frequency {
  const Frequency(this.type, this.target, this.window);
  final FrequencyType type;
  final int target;
  final int window;

  /// [times] is clamped to 1..[days]; doing it every day (times == days) is
  /// stored as a plain daily routine so it behaves like one everywhere.
  factory Frequency.fromTimesPerDays(int times, int days) {
    final d = days.clamp(1, 365);
    final t = times.clamp(1, d);
    if (t == d) return const Frequency(FrequencyType.daily, 1, 1);
    if (t == 1) return Frequency(FrequencyType.everyNDays, 1, d);
    return Frequency(FrequencyType.timesPerWindow, t, d);
  }

  /// "Every day", "Every 3 days", "3 times every 7 days" …
  String describe() {
    if (type == FrequencyType.daily) return 'Every day';
    if (target == 1) {
      if (window == 7) return 'Once a week';
      if (window == 14) return 'Every 2 weeks';
      if (window == 30) return 'Once a month';
      return 'Every $window days';
    }
    if (window == 7) return '$target times a week';
    return '$target times every $window days';
  }
}
