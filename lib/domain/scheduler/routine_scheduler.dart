import '../../core/utils/dates.dart';
import '../enums.dart';
import '../models/routine_rule.dart';
import '../models/routine_with_status.dart';


/// Deterministic, offline, testable. Given a rule and its completion
/// history, always produces the same status for the same inputs.
class RoutineScheduler {
  RoutineScheduler._();

  /// Builds the full [RoutineWithStatus] for one routine.
  static RoutineWithStatus evaluate({
    required RoutineRule rule,
    required List<DateTime> completionDates,
    List<DateTime> skipDates = const [],
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final sorted = [...completionDates]..sort((a, b) => b.compareTo(a));
    final completedToday = sorted.any((d) => isSameDay(d, today));

    final skippedToday = skipDates.any((d) => isSameDay(d, today));
    var status = _computeStatus(rule: rule, sorted: sorted, now: today, completedToday: completedToday);
    if (skippedToday && !completedToday && status != RoutineStatus.paused) status = RoutineStatus.skipped;
    final priority = _computeActionPriority(rule: rule, status: status);
    final neverDone = sorted.isEmpty && rule.frequencyType != FrequencyType.daily;
    final nextDue = _nextDue(rule: rule, sorted: sorted, now: today, status: status);
    final subtitle = _subtitleFor(
        rule: rule, sorted: sorted, now: today, status: status, nextDue: nextDue, neverDone: neverDone);

    return RoutineWithStatus(
      rule: rule,
      status: status,
      actionPriority: priority,
      subtitle: subtitle,
      completedToday: completedToday,
      lastDoneAt: sorted.isEmpty ? null : sorted.first,
      nextDue: nextDue,
      neverDone: neverDone,
      activeDaysLast7: sorted
          .map((d) => daysBetween(d, today))
          .where((n) => n >= 0 && n <= 6)
          .toSet()
          .length,
    );
  }

  static RoutineStatus _computeStatus({
    required RoutineRule rule,
    required List<DateTime> sorted, // descending
    required DateTime now,
    required bool completedToday,
  }) {
    if (!rule.enabled) return RoutineStatus.paused;

    if (rule.frequencyType == FrequencyType.daily) {
      // "Today = one opportunity" — no carry-over debt from yesterday.
      return completedToday ? RoutineStatus.completed : RoutineStatus.due;
    }

    final windowStart = now.subtract(Duration(days: rule.windowDays));
    final inWindow = sorted.where((d) => d.isAfter(windowStart)).toList();
    final count = inWindow.length;

    if (completedToday) return RoutineStatus.completed;
    if (count >= rule.targetCount) return RoutineStatus.onTrack;

    // Rolling-window pacing heuristic: compare the gap since the last
    // completion to the "ideal" gap implied by target/window, rather than
    // snapping to Monday–Sunday calendar weeks.
    final idealGapDays = rule.windowDays / rule.targetCount;
    final lastCompletion = sorted.isEmpty ? null : sorted.first;
    // Fresh install / new routine: no history means we simply don't know.
    // Surface it gently as "due soon" instead of guilt-tripping with "overdue".
    if (lastCompletion == null) return RoutineStatus.dueSoon;
    final daysSinceLast = daysBetween(lastCompletion, now).toDouble();

    // Rest between: too soon since last time means nothing is due yet.
    final gap = rule.minimumGapDays;
    if (gap != null && daysSinceLast < gap) {
      return RoutineStatus.onTrack;
    }

    final ratio = daysSinceLast / idealGapDays;
    if (ratio < 0.7) return RoutineStatus.onTrack;
    if (ratio < 1.0) return RoutineStatus.dueSoon;
    if (ratio < 1.5) return RoutineStatus.due;
    return RoutineStatus.overdue;
  }

  static ActionPriority _computeActionPriority({
    required RoutineRule rule,
    required RoutineStatus status,
  }) {
    switch (status) {
      case RoutineStatus.completed:
      case RoutineStatus.paused:
      case RoutineStatus.skipped:
        return ActionPriority.optional;
      case RoutineStatus.overdue:
      case RoutineStatus.due:
        return rule.priority == RoutinePriority.low ? ActionPriority.soon : ActionPriority.now;
      case RoutineStatus.dueSoon:
        return rule.priority == RoutinePriority.low ? ActionPriority.later : ActionPriority.soon;
      case RoutineStatus.onTrack:
        return ActionPriority.later;
    }
  }

  /// Kind, non-judgmental copy — "the database can be strict, the UI can
  /// be kind."
  static String _subtitleFor({
    required RoutineRule rule,
    required List<DateTime> sorted,
    required DateTime now,
    required RoutineStatus status,
    DateTime? nextDue,
    bool neverDone = false,
  }) {
    if (neverDone && status != RoutineStatus.paused && status != RoutineStatus.skipped) {
      return 'Not logged yet';
    }
    if (rule.frequencyType == FrequencyType.daily) {
      switch (status) {
        case RoutineStatus.completed:
          return 'Done today ✓';
        case RoutineStatus.paused:
          return 'Paused';
        case RoutineStatus.skipped:
          return 'Skipped for today';
        default:
          return 'Today\'s opportunity';
      }
    }

    final windowStart = now.subtract(Duration(days: rule.windowDays));
    final count = sorted.where((d) => d.isAfter(windowStart)).length;

    switch (status) {
      case RoutineStatus.completed:
        return 'Done today ✓';
      case RoutineStatus.onTrack:
        final last = sorted.isEmpty ? null : daysBetween(sorted.first, now);
        final lastTxt = last == null ? '' : 'Last done ${_ago(last)} · ';
        final due = nextDue == null ? '' : 'next ${_when(nextDue, now)}';
        return '$lastTxt$due'.trim().isEmpty ? '$count of ${rule.targetCount} this window' : '$lastTxt$due';
      case RoutineStatus.paused:
        return 'Paused';
      case RoutineStatus.skipped:
        return 'Skipped this time';
      case RoutineStatus.dueSoon:
        return 'Due ${nextDue == null ? 'soon' : _when(nextDue, now)}';
      case RoutineStatus.due:
        return '${rule.targetCount - count} more needed this window';
      case RoutineStatus.overdue:
        final d = sorted.isEmpty ? null : daysBetween(sorted.first, now);
        return d == null ? 'Ready when you are' : 'Last done ${_ago(d)}';
    }
  }

  static String _ago(int days) => days <= 0 ? 'today' : days == 1 ? 'yesterday' : '$days days ago';

  static String _when(DateTime due, DateTime now) {
    final diff = daysBetween(now, due);
    if (diff <= 0) return 'today';
    if (diff == 1) return 'tomorrow';
    return 'in $diff days';
  }

  /// Expected next due date from the pacing rule: last completion + ideal
  /// gap (respecting minimumGapDays). Null for paused routines.
  static DateTime? _nextDue({
    required RoutineRule rule,
    required List<DateTime> sorted,
    required DateTime now,
    required RoutineStatus status,
  }) {
    if (status == RoutineStatus.paused) return null;
    final today = dayOnly(now);
    if (rule.frequencyType == FrequencyType.daily) {
      return status == RoutineStatus.completed ? addDays(today, 1) : today;
    }
    if (sorted.isEmpty) return today;
    final ideal = (rule.windowDays / rule.targetCount).round().clamp(1, 366);
    final gap = ideal > (rule.minimumGapDays ?? 0) ? ideal : rule.minimumGapDays!;
    final due = addDays(sorted.first, gap);
    return due.isBefore(today) ? today : due;
  }

  /// getNextBestActions(): a small deterministic plan given energy + time,
  /// never an LLM call. Sorted NOW > SOON > LATER, filtered by how much can
  /// realistically be offered for the given time/energy budget.
  static List<RoutineWithStatus> getNextBestActions({
    required List<RoutineWithStatus> all,
    required String energy, // 'low' | 'normal' | 'high'
    required int minutes,
    bool gentleDay = false, // e.g. period days: lighter, softer plan
  }) {
    final candidates = all.where((r) => !r.completedToday && r.status != RoutineStatus.paused).toList()
      ..sort((a, b) {
        final order = {
          ActionPriority.now: 0,
          ActionPriority.soon: 1,
          ActionPriority.later: 2,
          ActionPriority.optional: 3,
        };
        final cmp = order[a.actionPriority]!.compareTo(order[b.actionPriority]!);
        if (cmp != 0) return cmp;
        if (gentleDay) {
          final ga = a.rule.category == RoutineCategory.movement ? 1 : 0;
          final gb = b.rule.category == RoutineCategory.movement ? 1 : 0;
          if (ga != gb) return ga.compareTo(gb);
        }
        return b.rule.priority.index.compareTo(a.rule.priority.index);
      });

    var maxItems = switch (minutes) {
      <= 5 => 1,
      <= 10 => 2,
      <= 20 => 3,
      _ => 4,
    };
    if (energy == 'low') maxItems = (maxItems - 1).clamp(1, 4);
    if (energy == 'high') maxItems = maxItems + 1;
    if (gentleDay) maxItems = (maxItems - 1).clamp(1, 5);

    return candidates.take(maxItems).toList();
  }
}
