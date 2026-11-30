import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models/routine_with_status.dart';
import '../../domain/scheduler/routine_scheduler.dart';

Future<void> showWhatShouldIDoSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _WhatShouldIDoSheet(),
  );
}

class _WhatShouldIDoSheet extends ConsumerStatefulWidget {
  const _WhatShouldIDoSheet();

  @override
  ConsumerState<_WhatShouldIDoSheet> createState() => _WhatShouldIDoSheetState();
}

class _WhatShouldIDoSheetState extends ConsumerState<_WhatShouldIDoSheet> {
  String? _energy;
  int? _minutes;
  List<RoutineWithStatus>? _plan;

  static const _energyOptions = [('low', '🌱', 'Low'), ('normal', '🌿', 'Normal'), ('high', '⚡', 'High')];
  static const _timeOptions = [5, 10, 20, 30];

  void _maybeGeneratePlan() {
    if (_energy == null || _minutes == null) return;
    final all = ref.read(routinesProvider).value ?? const <RoutineWithStatus>[];
    setState(() {
      _plan = RoutineScheduler.getNextBestActions(
        all: all,
        energy: _energy!,
        minutes: _minutes!,
        gentleDay: ref.read(onPeriodTodayProvider) || ref.read(settingsProvider).gentleToday(DateTime.now()),
      );
    });
  }

  void _markDone(RoutineWithStatus item) {
    ref.read(routineRepositoryProvider).recordCompletion(item.rule.id);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_plan == null) ...[
              Text('How much energy do you have?',
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _energyOptions.map((o) {
                  final selected = _energy == o.$1;
                  return _PillChoice(
                    emoji: o.$2,
                    label: o.$3,
                    selected: selected,
                    onTap: () {
                      setState(() => _energy = o.$1);
                      _maybeGeneratePlan();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('How much time?',
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _timeOptions.map((m) {
                  final selected = _minutes == m;
                  return _PillChoice(
                    label: m == 30 ? '30+' : '$m min',
                    selected: selected,
                    onTap: () {
                      setState(() => _minutes = m);
                      _maybeGeneratePlan();
                    },
                  );
                }).toList(),
              ),
            ] else if (_plan!.isEmpty) ...[
              const Text('🌿', style: TextStyle(fontSize: 32)),
              const SizedBox(height: AppSpacing.md),
              Text(
                "You're all caught up. Nothing needs you right now.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done ✨'),
              ),
            ] else ...[
              Text("Here's your little plan",
                  textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
              if (ref.read(onPeriodTodayProvider)) ...[
                const SizedBox(height: AppSpacing.sm),
                Text('A lighter plan for period days 🌸',
                    textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.lg),
              ..._plan!.asMap().entries.map((e) {
                final item = e.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      Text('${e.key + 1}. ${item.rule.emoji}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(item.rule.name, style: Theme.of(context).textTheme.bodyLarge),
                      ),
                      IconButton(
                        icon: const Icon(Icons.check_circle_outline),
                        onPressed: () => _markDone(item),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done ✨'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PillChoice extends StatelessWidget {
  const _PillChoice({this.emoji, required this.label, required this.selected, required this.onTap});
  final String? emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? colors.primary.withValues(alpha: 0.16) : Colors.transparent,
          border: Border.all(color: selected ? colors.primary : colors.divider, width: 1.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            if (emoji != null) Text(emoji!, style: const TextStyle(fontSize: 20)),
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
