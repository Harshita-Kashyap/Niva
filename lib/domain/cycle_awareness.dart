import 'enums.dart';
import 'journal_state.dart';
import 'models/routine_with_status.dart';

/// Makes routines respect the body's rhythm.
/// * [CycleMode.pauseOnPeriod]: rests on period days (waxing, intense workouts…).
/// * [CycleMode.gentleOnPeriod]: still available, but suggests the tiny version.
class CycleAwareness {
  CycleAwareness._();

  static const restingText = 'Resting during your period';

  /// Rewrites today's view of routines. Only changes anything on period days.
  static List<RoutineWithStatus> apply(
    List<RoutineWithStatus> routines,
    JournalState journal, {
    required bool onPeriodToday,
  }) {
    if (!onPeriodToday || journal.cycleModes.isEmpty) return routines;
    return [
      for (final r in routines)
        switch (journal.cycleModeOf(r.rule.id)) {
          CycleMode.pauseOnPeriod when !r.completedToday && r.status != RoutineStatus.paused =>
            r.copyWith(actionPriority: ActionPriority.later, subtitle: restingText),
          CycleMode.gentleOnPeriod when !r.completedToday && r.status != RoutineStatus.paused =>
            r.copyWith(
              subtitle: r.rule.tinyVersion == null || r.rule.tinyVersion!.isEmpty
                  ? 'Go gently today'
                  : 'Gentle day · ${r.rule.tinyVersion}',
            ),
          _ => r,
        },
    ];
  }

  /// For the 7-day forecast: should this routine be left off [isPeriodDay] days?
  static bool pausedOnPeriodDays(JournalState journal, String routineId) =>
      journal.cycleModeOf(routineId) == CycleMode.pauseOnPeriod;

  static String label(CycleMode m) => switch (m) {
        CycleMode.none => 'Not linked',
        CycleMode.pauseOnPeriod => 'Rest on period days',
        CycleMode.gentleOnPeriod => 'Go gentle on period days',
      };
}
