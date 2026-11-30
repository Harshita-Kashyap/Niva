import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/dates.dart';
import '../../domain/models/cycle_settings.dart';
import '../../domain/models/period_entry.dart';
import '../../domain/scheduler/cycle_calculator.dart';
import '../../shared/widgets/animated_entrance.dart';
import '../../shared/widgets/skeleton.dart';
import '../../shared/widgets/number_stepper.dart';
import 'month_calendar.dart';

class RhythmScreen extends ConsumerWidget {
  const RhythmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(periodEntriesProvider);
    final cfg = ref.watch(cycleSettingsProvider);
    return SafeArea(
      child: entriesAsync.when(
        skipLoadingOnReload: true,
        loading: () => const ListSkeleton(count: 3),
        error: (e, _) => Center(child: Text('Something went wrong: $e')),
        data: (entries) {
          final stats = ref.watch(cycleStatsProvider);
          final current = ref.watch(currentPeriodProvider);
          final reversed = entries.reversed.toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 120),
            children: [
              FadeSlideIn(
                child: Row(
                  children: [
                    Expanded(child: Text(context.tr('rhythm_title'), style: Theme.of(context).textTheme.displayMedium)),
                    IconButton(
                      tooltip: 'Cycle settings',
                      icon: const Icon(Icons.tune),
                      onPressed: () => showCycleSettingsSheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              FadeSlideIn(
                index: 1,
                child: stats == null
                    ? _EmptyCycleCard(onAdd: () => showPeriodSheet(context))
                    : _CycleCard(stats: stats, current: current, cfg: cfg),
              ),
              const SizedBox(height: AppSpacing.xl),
              FadeSlideIn(
                index: 2,
                child: MonthCalendar(
                  entries: entries,
                  completions: ref.watch(completionsProvider).value ?? const [],
                  stats: stats,
                  defaultPeriodLength: cfg.periodLength,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(context.tr('period_history'), style: Theme.of(context).textTheme.labelLarge),
                  TextButton.icon(
                    onPressed: () => showPeriodSheet(context),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(context.tr('add_period')),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.smd),
              if (reversed.isEmpty)
                Text('Nothing logged yet.', style: Theme.of(context).textTheme.bodyMedium)
              else
                for (var i = 0; i < reversed.length; i++)
                  FadeSlideIn(
                    key: ValueKey(reversed[i].id),
                    index: i,
                    child: _HistoryTile(
                      entry: reversed[i],
                      previous: i + 1 < reversed.length ? reversed[i + 1] : null,
                      defaultLength: cfg.periodLength,
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.entry, required this.previous, required this.defaultLength});
  final PeriodEntryModel entry;
  final PeriodEntryModel? previous;
  final int defaultLength;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final df = DateFormat('MMM d');
    final len = entry.recordedLength;
    final end = entry.endDate != null ? df.format(entry.endDate!) : 'ongoing';
    final gap = previous == null ? null : daysBetween(previous!.startDate, entry.startDate);
    final detail = [
      if (len != null) '$len day${len == 1 ? '' : 's'}',
      if (gap != null) '$gap-day cycle',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
        decoration: BoxDecoration(color: AppColors.of(context).surface, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            const Text('🌸'),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${df.format(entry.startDate)} — $end', style: Theme.of(context).textTheme.bodyLarge),
                  if (detail.isNotEmpty) Text(detail, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit period',
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: () => showPeriodSheet(context, existing: entry),
            ),
            IconButton(
              tooltip: 'Delete period',
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => _confirmDelete(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Remove this entry?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Keep')),
          TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Remove')),
        ],
      ),
    );
    if (ok == true) await ref.read(periodRepositoryProvider).deletePeriod(entry.id);
  }
}

class _EmptyCycleCard extends StatelessWidget {
  const _EmptyCycleCard({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: AppColors.of(context).surface, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          const Text('🌸', style: TextStyle(fontSize: 36)),
          const SizedBox(height: AppSpacing.sm),
          Text('When did your last period start?', style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Add it once and Niva estimates your next one. It learns your real cycle as you log more.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: Text(context.tr('add_last_period'))),
        ],
      ),
    );
  }
}

class _CycleCard extends ConsumerWidget {
  const _CycleCard({required this.stats, required this.current, required this.cfg});
  final CycleStats stats;
  final PeriodEntryModel? current;
  final CycleSettings cfg;

  String _headline() {
    final d = stats.daysUntilNext;
    if (d > 1) return 'Next period in $d days';
    if (d == 1) return 'Next period tomorrow';
    if (d == 0) return 'Expected today';
    final late = -d;
    return 'Expected $late day${late == 1 ? '' : 's'} ago';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final df = DateFormat('MMM d');
    final window = '${df.format(stats.predictedWindowStart)} – ${df.format(stats.predictedWindowEnd)}';
    final basis = stats.basedOnSettings
        ? 'Based on your ${cfg.cycleLength}-day setting. Log your next period to personalise this.'
        : 'Your range ${stats.min}–${stats.max} days · recent average ~${stats.recentAverage.round()} days';
    final repo = ref.read(periodRepositoryProvider);
    final today = dayOnly(DateTime.now());
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: colors.cycle.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('your_cycle'), style: text.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Text('Day ${stats.currentCycleDay} · ${stats.estimatedPhase}*', style: text.headlineMedium),
          const SizedBox(height: AppSpacing.md),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(_headline(), key: ValueKey(_headline()), style: text.titleLarge),
          ),
          const SizedBox(height: 2),
          Text(stats.isLate ? 'Cycles vary — log it when it starts.' : 'Likely window: $window', style: text.bodyLarge),
          const SizedBox(height: AppSpacing.md),
          Text(basis, style: text.bodySmall),
          const SizedBox(height: AppSpacing.xs),
          Text('*Estimated from your own entries, not a medical prediction.', style: text.bodySmall),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (current == null)
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.water_drop_outlined, size: 18),
                  label: Text(context.tr('period_started')),
                  onPressed: () async {
                    HapticFeedback.mediumImpact();
                    await repo.addPeriod(startDate: today);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Logged. Take it gently 🌸'), duration: Duration(seconds: 3)));
                    }
                  },
                )
              else
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.check, size: 18),
                  label: Text(context.tr('period_ended')),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    // Guard: an end can't precede the start.
                    repo.updatePeriod(current!.id, endDate: today.isBefore(dayOnly(current!.startDate)) ? current!.startDate : today);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── sheets ─────────────────────────

Future<void> showPeriodSheet(BuildContext context, {PeriodEntryModel? existing}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _PeriodSheet(existing: existing),
    );

Future<void> showCycleSettingsSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _CycleSettingsSheet(),
    );

class _CycleSettingsSheet extends ConsumerWidget {
  const _CycleSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = ref.watch(cycleSettingsProvider);
    final notifier = ref.read(cycleSettingsProvider.notifier);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg,
          AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Cycle settings', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Your usual numbers. Niva uses them until you have logged two periods, then learns from your real history. Period length also applies to entries without an end date.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          NumberStepper(
            label: 'Cycle length',
            value: cfg.cycleLength,
            min: CycleSettings.minCycle,
            max: CycleSettings.maxCycle,
            onChanged: (v) => notifier.update(cycleLength: v),
          ),
          const SizedBox(height: AppSpacing.md),
          NumberStepper(
            label: 'Period length',
            value: cfg.periodLength,
            min: CycleSettings.minPeriod,
            max: CycleSettings.maxPeriod,
            onChanged: (v) => notifier.update(periodLength: v),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
        ],
      ),
    );
  }
}

class _PeriodSheet extends ConsumerStatefulWidget {
  const _PeriodSheet({this.existing});
  final PeriodEntryModel? existing;

  @override
  ConsumerState<_PeriodSheet> createState() => _PeriodSheetState();
}

class _PeriodSheetState extends ConsumerState<_PeriodSheet> {
  late DateTime _start = dayOnly(widget.existing?.startDate ?? DateTime.now());
  late int _length = widget.existing?.recordedLength ?? ref.read(cycleSettingsProvider).periodLength;
  String? _error;

  Future<void> _pickDate() async {
    final today = dayOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: addDays(today, -365 * 3),
      lastDate: today, // a period can't have started in the future
      helpText: 'First day of your period',
    );
    if (picked != null) {
      setState(() {
      _start = dayOnly(picked);
      _error = null;
    });
    }
  }

  Future<void> _save() async {
    final repo = ref.read(periodRepositoryProvider);
    final entries = ref.read(periodEntriesProvider).value ?? const <PeriodEntryModel>[];
    // Duplicate guard: two starts within a week are almost surely the same period.
    final clash = entries.any((e) =>
        e.id != widget.existing?.id && daysBetween(e.startDate, _start).abs() < 7);
    if (clash) {
      setState(() => _error = 'You already have a period starting within a week of this date. Edit that one instead.');
      return;
    }
    final today = dayOnly(DateTime.now());
    final end = addDays(_start, _length - 1);
    // A period that's still in progress has no end yet — we assume the usual length.
    final DateTime? endDate = end.isAfter(today) ? null : end;
    if (widget.existing != null) {
      await repo.updatePeriod(widget.existing!.id, startDate: _start, endDate: endDate, clearEnd: endDate == null);
    } else {
      await repo.addPeriod(startDate: _start, endDate: endDate);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('EEE, MMM d, yyyy');
    final end = addDays(_start, _length - 1);
    final ongoing = end.isAfter(dayOnly(DateTime.now()));
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.existing == null ? 'Add a period' : 'Edit period', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text('First day', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          Wrap(spacing: AppSpacing.sm, children: [
            ActionChip(label: const Text('Today'), onPressed: () => setState(() => _start = dayOnly(DateTime.now()))),
            ActionChip(
                label: const Text('Yesterday'),
                onPressed: () => setState(() => _start = addDays(dayOnly(DateTime.now()), -1))),
          ]),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(df.format(_start)),
          ),
          const SizedBox(height: AppSpacing.lg),
          NumberStepper(
            label: 'It lasted',
            value: _length,
            min: CycleSettings.minPeriod,
            max: CycleSettings.maxPeriod,
            onChanged: (v) => setState(() => _length = v),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            ongoing
                ? 'Still ongoing — we\'ll assume $_length days until you tap "Period ended".'
                : 'Ends ${DateFormat('MMM d').format(end)}.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: AppSpacing.lg),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
