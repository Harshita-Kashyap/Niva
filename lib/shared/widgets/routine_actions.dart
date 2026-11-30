import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers.dart';
import '../../domain/enums.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/time_format.dart';
import '../../domain/insights/timing_insights.dart';
import '../../domain/models/routine_with_status.dart';
import '../../features/care/add_routine_screen.dart';
import '../../features/care/guided_session_screen.dart';

/// Everything you can do with one routine, in one scrollable sheet.
/// Every destructive-ish action (skip, snooze, log) offers an Undo.
Future<void> showRoutineActions(BuildContext context, WidgetRef ref, RoutineWithStatus item) {
  final repo = ref.read(routineRepositoryProvider);
  final messenger = ScaffoldMessenger.of(context);
  final paused = item.status == RoutineStatus.paused;
  final skipped = item.status == RoutineStatus.skipped;
  final snoozed = item.snoozedUntil != null;

  final why = ref.read(journalProvider).why[item.rule.id];
  final suggestion = item.rule.preferredTime != null
      ? null
      : TimingInsights.suggestedTime([
          for (final c in ref.read(completionsProvider).value ?? const [])
            if (c.routineId == item.rule.id) c.completedAt,
        ]);

  void toast(String text, {VoidCallback? undo}) {
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(text),
        duration: const Duration(seconds: 4),
        action: undo == null ? null : SnackBarAction(label: 'Undo', onPressed: undo),
      ));
  }

  return showModalBottomSheet(
    context: context,
    sheetAnimationStyle: AnimationStyle(duration: AppMotion.standard, curve: AppMotion.playful, reverseCurve: AppMotion.exit),
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Text('${item.rule.emoji} ${item.rule.name}', style: Theme.of(ctx).textTheme.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(item.subtitle, style: Theme.of(ctx).textTheme.bodySmall),
          ),
          if (why != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('“$why”',
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
            ),
          if (suggestion != null)
            ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text('You usually do this around ${friendlyTime(suggestion)}'),
              subtitle: const Text('Set it as this routine\'s time of day?'),
              onTap: () {
                Navigator.pop(ctx);
                repo.updateRoutine(item.rule.copyWith(preferredTime: suggestion));
                toast('Time set to ${friendlyTime(suggestion)}');
              },
            ),
          if (!paused)
            ListTile(
              leading: const Icon(Icons.play_circle_outline),
              title: Text(ctx.tr('do_with_me')),
              subtitle: Text(ref.read(journalProvider).guides.containsKey(item.rule.id)
                  ? 'Guided steps and a timer'
                  : 'A calm 5-minute timer (add steps when you edit)'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => GuidedSessionScreen(item: item)));
              },
            ),
          if (!item.completedToday && !paused)
            ListTile(
              leading: const Icon(Icons.spa_outlined),
              title: Text(ctx.tr('tiny_version')),
              subtitle: Text(item.rule.tinyVersion ?? 'Counts as care. Something is enough.'),
              onTap: () {
                Navigator.pop(ctx);
                repo.recordCompletion(item.rule.id, type: CompletionType.minimum);
                toast('Tiny version logged ✓', undo: () => repo.removeTodaysCompletion(item.rule.id));
              },
            ),
          if (!paused)
            ListTile(
              leading: const Icon(Icons.event_available_outlined),
              title: Text(ctx.tr('log_other_day')),
              subtitle: const Text('Forgot to tap? Add it for a past date.'),
              onTap: () async {
                Navigator.pop(ctx);
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: now.subtract(const Duration(days: 1)),
                  firstDate: now.subtract(const Duration(days: 120)),
                  lastDate: now,
                  helpText: 'When did you do ${item.rule.name}?',
                );
                if (picked == null) return;
                await repo.recordCompletion(item.rule.id, on: picked);
                toast('Logged for ${DateFormat('EEE, d MMM').format(picked)} ✓',
                    undo: () => repo.removeCompletionsOn(item.rule.id, picked));
              },
            ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(ctx.tr('edit')),
            onTap: () {
              Navigator.pop(ctx);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddRoutineScreen(existing: item)));
            },
          ),
          if (!item.completedToday && !paused && !snoozed)
            ListTile(
              leading: const Icon(Icons.schedule_outlined),
              title: Text(ctx.tr('remind_tomorrow')),
              onTap: () {
                Navigator.pop(ctx);
                repo.snoozeUntilTomorrow(item.rule.id);
                toast('Back tomorrow', undo: () => repo.cancelSnooze(item.rule.id));
              },
            ),
          if (snoozed)
            ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: Text(ctx.tr('bring_back')),
              onTap: () {
                Navigator.pop(ctx);
                repo.cancelSnooze(item.rule.id);
              },
            ),
          if (!item.completedToday && !paused && !skipped)
            ListTile(
              leading: const Icon(Icons.skip_next_outlined),
              title: Text(ctx.tr('skip_today')),
              onTap: () async {
                Navigator.pop(ctx);
                final id = await repo.skipRoutine(item.rule.id);
                toast('Skipped for today', undo: () => repo.undoSkip(id));
              },
            ),
          if (skipped)
            ListTile(
              leading: const Icon(Icons.undo),
              title: Text(ctx.tr('undo_skip')),
              onTap: () {
                Navigator.pop(ctx);
                repo.clearTodaysSkips(item.rule.id);
              },
            ),
          ListTile(
            leading: Icon(paused ? Icons.play_arrow_outlined : Icons.pause_outlined),
            title: Text(ctx.tr(paused ? 'resume' : 'pause')),
            onTap: () {
              Navigator.pop(ctx);
              repo.setEnabled(item.rule.id, paused);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(ctx.tr('delete_routine')),
            onTap: () async {
              Navigator.pop(ctx);
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: Text('Delete ${item.rule.name}?'),
                  content: const Text('Its history will be removed too. You could pause it instead.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Keep')),
                    TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Delete')),
                  ],
                ),
              );
              if (ok == true) repo.deleteRoutine(item.rule.id);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Swipe-left / quick path: snooze until tomorrow, with Undo.
void snoozeWithUndo(BuildContext context, WidgetRef ref, RoutineWithStatus item) {
  final repo = ref.read(routineRepositoryProvider);
  repo.snoozeUntilTomorrow(item.rule.id);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      content: Text('${item.rule.name} · back tomorrow'),
      duration: const Duration(seconds: 4),
      action: SnackBarAction(label: 'Undo', onPressed: () => repo.cancelSnooze(item.rule.id)),
    ));
}
