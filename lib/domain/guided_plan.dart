import 'dart:math';
import 'journal_state.dart';

/// Timing logic for "Do it with me": a total time split evenly across steps.
class GuidedPlan {
  const GuidedPlan({required this.steps, required this.totalSeconds});

  final List<String> steps;
  final int totalSeconds;

  /// No custom guide: one step named after the routine, 5 minutes.
  factory GuidedPlan.fallback(String routineName) =>
      GuidedPlan(steps: [routineName], totalSeconds: 5 * 60);

  factory GuidedPlan.fromGuide(Guide? g, String routineName) {
    if (g == null) return GuidedPlan.fallback(routineName);
    final steps = g.steps.isEmpty ? [routineName] : g.steps;
    return GuidedPlan(steps: steps, totalSeconds: max(1, g.minutes) * 60);
  }

  int get stepSeconds => max(1, (totalSeconds / steps.length).ceil());

  int stepIndexAt(int elapsed) => min(steps.length - 1, max(0, elapsed) ~/ stepSeconds);

  /// Elapsed seconds at which step [i] starts.
  int stepStart(int i) => min(totalSeconds, i * stepSeconds);

  int remaining(int elapsed) => max(0, totalSeconds - elapsed);

  double progress(int elapsed) => (elapsed / totalSeconds).clamp(0.0, 1.0);

  bool finished(int elapsed) => elapsed >= totalSeconds;

  /// "07:05"
  static String clock(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
}
