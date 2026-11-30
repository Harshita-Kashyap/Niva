import 'dart:async';

import '../../core/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/enums.dart';
import '../../domain/models/routine_with_status.dart';
import '../../core/theme/app_motion.dart';
import '../../shared/widgets/animated_entrance.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/time_format.dart';
import '../../shared/widgets/daily_orb.dart';
import '../../shared/widgets/skeleton.dart';
import '../../shared/widgets/routine_actions.dart';
import '../../shared/widgets/routine_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../domain/journal_state.dart';
import '../../domain/coming_up.dart';
import '../../domain/cycle_awareness.dart';
import 'coming_up_strip.dart';
import 'home_cards.dart';
import 'quick_log_sheet.dart';
import 'what_should_i_do_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _armMidnight();
  }

  /// If the app stays open across midnight, refresh so "today" really is today.
  void _armMidnight() {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 0, 2);
    _midnight?.cancel();
    _midnight = Timer(next.difference(now), () {
      if (!mounted) return;
      ref.invalidate(routinesProvider);
      setState(() {});
      _armMidnight();
    });
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Statuses are computed against "today"; if the app stayed alive past
  /// midnight the list would be stale, so recompute whenever we come back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(routinesProvider);
      _armMidnight();
    }
  }


  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return context.tr('greet_morning');
    if (hour < 17) return context.tr('greet_afternoon');
    return context.tr('greet_evening');
  }

  @override
  Widget build(BuildContext context) {
    final routinesAsync = ref.watch(todayRoutinesProvider);
    final dateLabel = DateFormat('EEEE · d MMMM').format(DateTime.now()).toUpperCase();

    return SafeArea(
      child: routinesAsync.when(
        skipLoadingOnReload: true,
        loading: () => const HomeSkeleton(),
        error: (e, _) => Center(child: Text('Something went wrong: $e')),
        data: (routines) {
          final now = DateTime.now();
          final journal = ref.watch(journalProvider);
          final active = routines.where((r) => r.status != RoutineStatus.paused).toList();
          final byId = {for (final r in active) r.rule.id: r};
          final focus = [for (final id in journal.intentionsFor(now)) if (byId[id] != null) byId[id]!];
          final focusIds = focus.map((r) => r.rule.id).toSet();
          final planned = [for (final id in journal.picksFor(now)) if (byId[id] != null) byId[id]!];
          final plannedIds = planned.map((r) => r.rule.id).toSet();
          bool dueToday(RoutineWithStatus r) =>
              !r.completedToday &&
              r.status != RoutineStatus.skipped &&
              (r.actionPriority == ActionPriority.now || r.actionPriority == ActionPriority.soon);
          final settings = ref.watch(settingsProvider);
          final onVacation = settings.onVacation(now);
          final pending = (onVacation ? <RoutineWithStatus>[] : active.where(dueToday).toList())
            ..sort((a, b) {
              final c = a.actionPriority.index.compareTo(b.actionPriority.index);
              if (c != 0) return c;
              // This week's focus first, then routines with a set time (earliest first).
              final fa = focusIds.contains(a.rule.id) ? 0 : 1, fb = focusIds.contains(b.rule.id) ? 0 : 1;
              if (fa != fb) return fa.compareTo(fb);
              final ta = a.rule.preferredTime ?? '99:99', tb = b.rule.preferredTime ?? '99:99';
              return ta.compareTo(tb);
            });
          final doneToday = active.where((r) => r.completedToday).toList();
          // The orb counts only what matters today (due + done + your picks), so it can always fill.
          final relevant = {...pending.map((r) => r.rule.id), ...doneToday.map((r) => r.rule.id), ...planned.where((r) => r.status != RoutineStatus.skipped).map((r) => r.rule.id)};
          final current = doneToday.length;
          final target = relevant.length.clamp(1, 999);
          final restPending = pending.where((r) => !plannedIds.contains(r.rule.id)).toList();
          final restDone = doneToday.where((r) => !plannedIds.contains(r.rule.id)).toList();
          final nextPick = planned.where((r) => !r.completedToday && r.status != RoutineStatus.skipped).firstOrNull;
          final rightNow = nextPick ?? (restPending.isNotEmpty ? restPending.first : null);
          final planRest = planned.where((r) => r != rightNow).toList();
          final comingUp = restPending.where((r) => r != rightNow).toList();
          final touchedThisWeek = ref
              .watch(completionsProvider)
              .value
              ?.where((c) => !c.completedAt.isBefore(DateTime.parse(JournalState.weekKey(now))))
              .map((c) => c.routineId)
              .toSet() ??
              <String>{};
          Widget card(RoutineWithStatus r, int i) => FadeSlideIn(
                key: ValueKey('${r.rule.id}-${r.completedToday}'),
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: RoutineCard(
                    item: r,
                    onToggle: () => _toggle(r),
                    onMore: () => showRoutineActions(context, ref, r),
                    onSnooze: () => snoozeWithUndo(context, ref, r),
                    accentOverride: colorOverrideFor(journal.colors, r.rule.id),
                  ),
                ),
              );
          var n = 0;
          return Stack(children: [
            // Soft brand glow behind the greeting
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 340,
              child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: AppColors.of(context).glow))),
            ),
            RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(routinesProvider);
              await Future<void>.delayed(const Duration(milliseconds: 450));
            },
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 120),
            children: [
              FadeSlideIn(
                index: n++,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dateLabel, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      ref.watch(userNameProvider).isEmpty ? _greeting : '$_greeting, ${ref.watch(userNameProvider)}',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (ref.watch(onPeriodTodayProvider)) ...[
                FadeSlideIn(
                  index: n++,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.of(context).cycle.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        const Text('🌸', style: TextStyle(fontSize: 22)),
                        const SizedBox(width: AppSpacing.smd),
                        Expanded(
                          child: Text('Period days. Go gently. Your plans are lighter today.',
                              style: Theme.of(context).textTheme.bodyLarge),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (onVacation)
                FadeSlideIn(
                  index: n++,
                  child: _VacationCard(
                    until: addDays(settings.vacationUntil!, 1),
                    onResume: () => ref.read(settingsProvider.notifier).endVacation(),
                  ),
                )
              else
                FadeSlideIn(index: n++, child: Center(child: DailyOrb(current: current, target: target))),
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(
                index: n++,
                child: FocusCard(
                  focus: focus,
                  touchedThisWeek: touchedThisWeek,
                  onEdit: () => showPickRoutinesSheet(
                    context,
                    title: context.tr('whats_matters'),
                    subtitle: 'Pick up to 3. They\'ll come first on Home until Sunday.',
                    candidates: active,
                    selected: focus.map((r) => r.rule.id).toList(),
                    onSave: ref.read(journalProvider.notifier).setIntentions,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (planned.isEmpty && pending.length > 3) ...[
                FadeSlideIn(
                  index: n++,
                  child: _PlanPrompt(
                    count: pending.length,
                    onPick: () => showPickRoutinesSheet(
                      context,
                      title: 'Your 3 for today',
                      subtitle: 'Feeling stretched? Choose what you\'ll really do. The rest can wait.',
                      candidates: [...pending, ...active.where((r) => !dueToday(r) && !r.completedToday)],
                      selected: const [],
                      onSave: ref.read(journalProvider.notifier).setPicks,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              SectionHeader(context.tr('right_now')),
              const SizedBox(height: AppSpacing.smd),
              AnimatedSwitcher(
                duration: AppMotion.standard,
                switchInCurve: AppMotion.enter,
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(a),
                    child: c,
                  ),
                ),
                child: rightNow != null
                    ? _RightNowCard(
                        key: ValueKey(rightNow.rule.id),
                        item: rightNow,
                        why: journal.why[rightNow.rule.id],
                        accentOverride: colorOverrideFor(journal.colors, rightNow.rule.id),
                        onDone: () => _toggle(rightNow),
                        onMore: () => showRoutineActions(context, ref, rightNow),
                      )
                    : const _AllCaughtUpCard(key: ValueKey('caught-up')),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (planRest.isNotEmpty) ...[
                Row(children: [
                  Expanded(child: SectionHeader(context.tr('your_plan'))),
                  TextButton(
                    onPressed: () => showPickRoutinesSheet(
                      context,
                      title: 'Your 3 for today',
                      subtitle: 'Change your mind any time.',
                      candidates: active,
                      selected: planned.map((r) => r.rule.id).toList(),
                      onSave: ref.read(journalProvider.notifier).setPicks,
                    ),
                    child: Text(context.tr('edit')),
                  ),
                ]),
                const SizedBox(height: AppSpacing.smd),
                AnimatedSize(
                  duration: AppMotion.standard,
                  curve: AppMotion.enter,
                  alignment: Alignment.topCenter,
                  child: Column(children: [for (final r in planRest) card(r, n++)]),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (comingUp.isNotEmpty) ...[
                SectionHeader(context.tr(planned.isEmpty ? 'also_today' : 'also_due')),
                const SizedBox(height: AppSpacing.smd),
                AnimatedSize(
                  duration: AppMotion.standard,
                  curve: AppMotion.enter,
                  alignment: Alignment.topCenter,
                  child: Column(children: [for (final r in comingUp) card(r, n++)]),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (restDone.isNotEmpty) ...[
                SectionHeader(context.tr('done_today')),
                const SizedBox(height: AppSpacing.smd),
                AnimatedSize(
                  duration: AppMotion.standard,
                  curve: AppMotion.enter,
                  alignment: Alignment.topCenter,
                  child: Column(children: [for (final r in restDone) card(r, 0)]),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (!onVacation) ...[
                SectionHeader(context.tr('next7')),
                const SizedBox(height: AppSpacing.smd),
                FadeSlideIn(
                  index: n++,
                  child: ComingUpStrip(
                    days: ComingUp.compute(
                      active,
                      now,
                      pausedOnPeriod: {
                        for (final r in active)
                          if (CycleAwareness.pausedOnPeriodDays(journal, r.rule.id)) r.rule.id,
                      },
                      isPeriodDay: ref.watch(periodDayCheckProvider),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              if (now.hour >= 17 || doneToday.isNotEmpty) ...[
                const FadeSlideIn(child: CheckInCard()),
                const SizedBox(height: AppSpacing.xl),
              ],
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () => showQuickLogSheet(context),
                    icon: const Icon(Icons.add_task),
                    label: Text(context.tr('log_something')),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showWhatShouldIDoSheet(context),
                    icon: const Text('✦'),
                    label: Text(context.tr('what_should')),
                  ),
                ],
              ),
            ],
          ),
          ),
          ]);
        },
      ),
    );
  }

  void _toggle(RoutineWithStatus item) {
    final repo = ref.read(routineRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
    if (item.completedToday) {
      repo.removeTodaysCompletion(item.rule.id);
      return;
    }
    repo.recordCompletion(item.rule.id);
    messenger.showSnackBar(SnackBar(
      content: Text('${item.rule.name} logged ✓'),
      duration: const Duration(seconds: 4),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => repo.removeTodaysCompletion(item.rule.id),
      ),
    ));
  }
}

class _RightNowCard extends StatelessWidget {
  const _RightNowCard({super.key, required this.item, required this.onDone, required this.onMore, this.why, this.accentOverride});
  final RoutineWithStatus item;
  final String? why;
  final Color? accentOverride;
  final VoidCallback onDone;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final accent = accentOverride ?? categoryColor(context, item.rule.category);
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final time = friendlyTime(item.rule.preferredTime);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppShadows.lifted(context),
        border: AppShadows.hairline(context, colors.divider),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withValues(alpha: 0.22), colors.surface],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onMore,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: colors.surface.withValues(alpha: 0.8)),
                    child: Text(item.rule.emoji, style: const TextStyle(fontSize: 26)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.rule.name, style: text.headlineMedium?.copyWith(fontSize: 24)),
                      const SizedBox(height: 2),
                      Text(time == null ? item.subtitle : '$time · ${item.subtitle}', style: text.bodySmall),
                    ]),
                  ),
                ]),
                if (why != null && why!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text('“$why”', style: text.bodyLarge?.copyWith(fontStyle: FontStyle.italic, color: colors.textSecondary)),
                ],
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      onDone();
                    },
                    icon: const Icon(Icons.check),
                    label: Text(context.tr('done')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllCaughtUpCard extends StatelessWidget {
  const _AllCaughtUpCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Text('🌿', style: TextStyle(fontSize: 28)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Nothing urgent right now. Take it easy.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanPrompt extends StatelessWidget {
  const _PlanPrompt({required this.count, required this.onPick});
  final int count;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onPick,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(children: [
            const Text('🗒️', style: TextStyle(fontSize: 24)),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$count things are due', style: Theme.of(context).textTheme.titleMedium),
                Text('Pick your 3 for today — the rest can wait.', style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}

class _VacationCard extends StatelessWidget {
  const _VacationCard({required this.until, required this.onResume});
  final DateTime until;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(gradient: colors.signature, borderRadius: BorderRadius.circular(28)),
      child: Column(
        children: [
          const Text('🌴', style: TextStyle(fontSize: 44)),
          const SizedBox(height: AppSpacing.sm),
          Text(context.tr('vacation_mode'),
              style: text.headlineMedium?.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text('Nothing is due. Rest until ${DateFormat('EEEE d MMMM').format(until)}.',
              textAlign: TextAlign.center, style: text.bodyLarge?.copyWith(color: Colors.white)),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: onResume,
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white70)),
            child: Text(context.tr('resume_now')),
          ),
        ],
      ),
    );
  }
}
