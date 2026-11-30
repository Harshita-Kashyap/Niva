import '../enums.dart';
import 'routine_rule.dart';

/// What screens actually render. Never persisted — always recomputed from
/// [RoutineRule] + completion history by the scheduler.
class RoutineWithStatus {
  const RoutineWithStatus({
    required this.rule,
    required this.status,
    required this.actionPriority,
    required this.subtitle,
    required this.completedToday,
    this.lastDoneAt,
    this.nextDue,
    this.neverDone = false,
    this.snoozedUntil,
    this.activeDaysLast7 = 0,
  });

  final RoutineRule rule;
  final RoutineStatus status;
  final ActionPriority actionPriority;
  final String subtitle;
  final bool completedToday;

  /// Most recent completion (any day) — "last done 3 days ago".
  final DateTime? lastDoneAt;

  /// Date this routine is expected to be due next (null when paused).
  final DateTime? nextDue;

  /// True when nothing has ever been logged — shown neutrally, never "overdue".
  final bool neverDone;

  /// Set while a "remind me tomorrow" snooze is active.
  final DateTime? snoozedUntil;

  /// Distinct days (of the last 7, today included) with at least one log.
  /// Powers the forgiving "5 of 7" ring — it never resets to zero.
  final int activeDaysLast7;

  /// The ring only makes sense for things you do most days.
  bool get showsConsistency =>
      rule.frequencyType == FrequencyType.daily || rule.targetCount * 7 >= rule.windowDays * 3;

  RoutineWithStatus copyWith({
    ActionPriority? actionPriority,
    String? subtitle,
    DateTime? snoozedUntil,
  }) =>
      RoutineWithStatus(
        rule: rule,
        status: status,
        actionPriority: actionPriority ?? this.actionPriority,
        subtitle: subtitle ?? this.subtitle,
        completedToday: completedToday,
        lastDoneAt: lastDoneAt,
        nextDue: nextDue,
        neverDone: neverDone,
        snoozedUntil: snoozedUntil ?? this.snoozedUntil,
        activeDaysLast7: activeDaysLast7,
      );
}
