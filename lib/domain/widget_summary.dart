import '../core/utils/dates.dart';
import 'enums.dart';
import 'journal_state.dart';
import 'models/routine_with_status.dart';

/// Everything the Android home-screen widget shows, computed from routines.
/// Pure and testable; the widget itself only renders these fields.
class WidgetSummary {
  const WidgetSummary({
    required this.title,
    required this.next,
    required this.sub,
    required this.nextId,
    required this.percent,
    required this.hasNext,
    required this.dateKey,
  });

  final String title; // "Today · 3/5"
  final String next; // "🧴 Sunscreen" / "All done ✨"
  final String sub; // "+2 more"
  final String nextId; // routine the Done button marks ('' when none)
  final int percent; // 0..100
  final bool hasNext; // show the Done button?
  final String dateKey; // lets the widget detect a stale (previous-day) snapshot

  /// [hideNames] keeps routine names off the home screen when the person
  /// uses App lock or private notifications.
  static WidgetSummary build(
    List<RoutineWithStatus> all,
    DateTime now, {
    bool onVacation = false,
    bool hideNames = false,
  }) {
    final key = JournalState.dayKey(dayOnly(now));
    if (onVacation) {
      return WidgetSummary(
          title: 'Vacation mode', next: 'Rest well 🌴', sub: 'Nothing is due', nextId: '', percent: 0, hasNext: false, dateKey: key);
    }
    final active = all.where((r) => r.status != RoutineStatus.paused).toList();
    final pending = active
        .where((r) =>
            !r.completedToday &&
            r.status != RoutineStatus.skipped &&
            (r.actionPriority == ActionPriority.now || r.actionPriority == ActionPriority.soon))
        .toList()
      ..sort((a, b) {
        final c = a.actionPriority.index.compareTo(b.actionPriority.index);
        if (c != 0) return c;
        return (a.rule.preferredTime ?? '99:99').compareTo(b.rule.preferredTime ?? '99:99');
      });
    final done = active.where((r) => r.completedToday).length;
    final target = done + pending.length;
    final percent = target == 0 ? 0 : (done * 100 / target).round();
    final title = target == 0 ? 'Today' : 'Today · $done/$target';

    if (pending.isEmpty) {
      return WidgetSummary(
        title: title,
        next: done > 0 ? 'All done ✨' : 'Nothing due 🌿',
        sub: done > 0 ? 'You cared for yourself today' : 'Enjoy the free time',
        nextId: '',
        percent: done > 0 ? 100 : 0,
        hasNext: false,
        dateKey: key,
      );
    }
    final first = pending.first;
    return WidgetSummary(
      title: title,
      next: hideNames ? 'Open Niva' : '${first.rule.emoji} ${first.rule.name}',
      sub: hideNames
          ? '${pending.length} to do'
          : pending.length > 1
              ? '+${pending.length - 1} more today'
              : 'Next up',
      nextId: hideNames ? '' : first.rule.id,
      percent: percent,
      hasNext: !hideNames,
      dateKey: key,
    );
  }
}
