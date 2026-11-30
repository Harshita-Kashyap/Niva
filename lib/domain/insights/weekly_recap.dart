import '../../core/utils/dates.dart';
import '../models/completion_record.dart';

class WeeklyRecap {
  const WeeklyRecap({
    required this.total,
    required this.lastWeekTotal,
    required this.activeDays,
    required this.topRoutineId,
    required this.intentionsTouched,
    required this.intentionsTotal,
  });

  final int total;
  final int lastWeekTotal;
  final int activeDays; // days (of 7) with at least one log
  final String? topRoutineId;
  final int intentionsTouched;
  final int intentionsTotal;

  /// Last 7 days including today vs the 7 before. No scores, just a gentle comparison.
  static WeeklyRecap compute(
    List<CompletionRecord> completions,
    DateTime now, {
    List<String> intentionIds = const [],
  }) {
    final today = dayOnly(now);
    final thisStart = addDays(today, -6);
    final lastStart = addDays(today, -13);
    var total = 0, last = 0;
    final days = <int>{};
    final per = <String, int>{};
    final touched = <String>{};
    for (final c in completions) {
      final d = dayOnly(c.completedAt);
      if (d.isAfter(today)) continue;
      if (!d.isBefore(thisStart)) {
        total++;
        days.add(daysBetween(thisStart, d));
        per[c.routineId] = (per[c.routineId] ?? 0) + 1;
        touched.add(c.routineId);
      } else if (!d.isBefore(lastStart)) {
        last++;
      }
    }
    String? top;
    var best = 0;
    for (final e in per.entries) {
      if (e.value > best) {
        best = e.value;
        top = e.key;
      }
    }
    return WeeklyRecap(
      total: total,
      lastWeekTotal: last,
      activeDays: days.length,
      topRoutineId: top,
      intentionsTouched: intentionIds.where(touched.contains).length,
      intentionsTotal: intentionIds.length,
    );
  }

  /// One warm sentence; never shaming.
  String headline() {
    if (total == 0) return 'A quiet week. Your routines are waiting whenever you are.';
    if (total > lastWeekTotal && lastWeekTotal > 0) {
      return 'You cared for yourself $total times — a bit more than last week.';
    }
    return 'You cared for yourself $total times across $activeDays day${activeDays == 1 ? '' : 's'}.';
  }
}
