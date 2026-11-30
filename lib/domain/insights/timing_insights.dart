import '../../core/utils/time_format.dart';

/// Learns when you *actually* do a routine.
class TimingInsights {
  TimingInsights._();

  /// Returns "HH:mm" (rounded to 15 min) if there are >= [minSamples] logs with
  /// a real time and they cluster (middle half within 3 hours); else null.
  /// Back-filled entries are stored at exactly 12:00:00 and are ignored.
  static String? suggestedTime(List<DateTime> completions, {int minSamples = 5}) {
    final mins = [
      for (final c in completions)
        if (!(c.hour == 12 && c.minute == 0 && c.second == 0)) c.hour * 60 + c.minute,
    ]..sort();
    if (mins.length < minSamples) return null;
    final q1 = mins[mins.length ~/ 4];
    final q3 = mins[(mins.length * 3) ~/ 4];
    if (q3 - q1 > 180) return null; // too scattered to call a habit
    final median = mins[mins.length ~/ 2];
    final rounded = ((median / 15).round() * 15).clamp(0, 23 * 60 + 45);
    return toHm(rounded ~/ 60, rounded % 60);
  }
}
