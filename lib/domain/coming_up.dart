import '../core/utils/dates.dart';
import 'enums.dart';
import 'models/routine_with_status.dart';

class ComingUpDay {
  const ComingUpDay(this.day, this.items);
  final DateTime day;
  final List<RoutineWithStatus> items;
}

/// "What's expected on each of the next days" — projected from each routine's
/// next-due date and pacing gap. Purely informational, never a promise.
class ComingUp {
  ComingUp._();

  static List<ComingUpDay> compute(
    List<RoutineWithStatus> all,
    DateTime now, {
    int days = 7,
    Set<String> pausedOnPeriod = const {},
    bool Function(DateTime day)? isPeriodDay,
  }) {
    final today = dayOnly(now);
    final buckets = List.generate(days, (_) => <RoutineWithStatus>[]);
    bool held(RoutineWithStatus r, int i) =>
        pausedOnPeriod.contains(r.rule.id) && isPeriodDay != null && isPeriodDay(addDays(today, i));
    for (final r in all) {
      if (r.status == RoutineStatus.paused) continue;
      final rule = r.rule;
      if (rule.frequencyType == FrequencyType.daily) {
        for (var i = 0; i < days; i++) {
          if (i == 0 && (r.completedToday || r.status == RoutineStatus.skipped)) continue;
          if (held(r, i)) continue;
          buckets[i].add(r);
        }
        continue;
      }
      var first = today;
      if (r.snoozedUntil != null) {
        first = dayOnly(r.snoozedUntil!);
      } else if (r.nextDue != null) {
        first = dayOnly(r.nextDue!);
      }
      if (first.isBefore(today)) first = today;
      if (r.completedToday && !first.isAfter(today)) first = addDays(today, 1);
      final ideal = (rule.windowDays / rule.targetCount).round();
      final gap = [1, ideal, rule.minimumGapDays ?? 0].reduce((a, b) => a > b ? a : b);
      for (var d = daysBetween(today, first); d < days; d += gap) {
        if (!held(r, d)) buckets[d].add(r);
      }
    }
    return [for (var i = 0; i < days; i++) ComingUpDay(addDays(today, i), buckets[i])];
  }
}
