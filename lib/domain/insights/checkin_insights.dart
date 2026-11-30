import '../../core/utils/dates.dart';
import '../journal_state.dart';
import '../models/completion_record.dart';

class MoodInsight {
  const MoodInsight({required this.moodOnCareDays, required this.moodOnQuietDays, required this.samples});
  final double moodOnCareDays;
  final double moodOnQuietDays;
  final int samples;

  double get diff => moodOnCareDays - moodOnQuietDays;

  String sentence() {
    if (diff >= 0.4) return 'Your days feel better when you make time for care (avg mood ${moodOnCareDays.toStringAsFixed(1)} vs ${moodOnQuietDays.toStringAsFixed(1)}).';
    if (diff <= -0.4) return 'Your mood doesn\'t depend on how much you do — rest days count too.';
    return 'Your mood stays steady whether you do a lot or a little. Be kind to yourself either way.';
  }
}

class CheckInInsights {
  CheckInInsights._();

  /// Compares mood on days with above-average care vs the rest.
  /// Needs >= [minDays] check-ins and both groups non-empty, else null.
  static MoodInsight? moodVsCare(
    Map<String, CheckIn> checkIns,
    List<CompletionRecord> completions, {
    int minDays = 7,
  }) {
    if (checkIns.length < minDays) return null;
    final perDay = <String, int>{};
    for (final c in completions) {
      final k = JournalState.dayKey(dayOnly(c.completedAt));
      perDay[k] = (perDay[k] ?? 0) + 1;
    }
    final counts = [for (final k in checkIns.keys) perDay[k] ?? 0];
    final mean = counts.reduce((a, b) => a + b) / counts.length;
    final hi = <int>[], lo = <int>[];
    checkIns.forEach((k, c) => ((perDay[k] ?? 0) > mean ? hi : lo).add(c.mood));
    if (hi.isEmpty || lo.isEmpty) return null;
    double avg(List<int> l) => l.reduce((a, b) => a + b) / l.length;
    return MoodInsight(moodOnCareDays: avg(hi), moodOnQuietDays: avg(lo), samples: checkIns.length);
  }
}
