import 'package:animations/animations.dart';
import '../../core/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/enums.dart';
import '../../domain/models/routine_with_status.dart';
import '../../shared/widgets/routine_actions.dart';
import '../../shared/widgets/animated_entrance.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/skeleton.dart';
import '../../shared/widgets/routine_card.dart';
import '../../shared/widgets/section_header.dart';
import 'add_routine_screen.dart';

class CareScreen extends ConsumerStatefulWidget {
  const CareScreen({super.key});

  @override
  ConsumerState<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends ConsumerState<CareScreen> {
  RoutineCategory _expanded = RoutineCategory.hair;

  static const _categories = [
    (RoutineCategory.hair, '🌿', 'Hair'),
    (RoutineCategory.skin, '🌸', 'Skin'),
    (RoutineCategory.body, '🫧', 'Body'),
  ];

  @override
  Widget build(BuildContext context) {
    final routinesAsync = ref.watch(routinesProvider);

    return SafeArea(
      child: routinesAsync.when(
        skipLoadingOnReload: true,
        loading: () => const ListSkeleton(),
        error: (e, _) => Center(child: Text('Something went wrong: $e')),
        data: (routines) {
          List<RoutineWithStatus> forCategory(RoutineCategory c) =>
              routines.where((r) => r.rule.category == c).toList();

          // Anything outside the three headline categories (movement,
          // learning, windDown, custom) shows up in its own section below.
          final other = routines
              .where((r) => !_categories.map((c) => c.$1).contains(r.rule.category) &&
                  r.rule.category != RoutineCategory.cycle)
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 120),
            children: [
              Text(context.tr('care_title'), style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: _categories.map((c) {
                  final selected = _expanded == c.$1;
                  final accent = categoryColor(context, c.$1);
                  final count = forCategory(c.$1).length;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                      child: GestureDetector(
                        onTap: () => setState(() => _expanded = c.$1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: 96,
                          decoration: BoxDecoration(
                            color: selected
                                ? accent.withValues(alpha: 0.16)
                                : AppColors.of(context).surface,
                            borderRadius: AppRadius.cardRadius,
                            border: selected ? Border.all(color: accent, width: 1.5) : null,
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(c.$2, style: const TextStyle(fontSize: 26)),
                              const SizedBox(height: 6),
                              Text(c.$3, style: Theme.of(context).textTheme.titleMedium),
                              Text('$count routine${count == 1 ? '' : 's'}',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionHeader(_categories.firstWhere((c) => c.$1 == _expanded).$3),
              const SizedBox(height: AppSpacing.smd),
              if (forCategory(_expanded).isEmpty)
                EmptyState(
                  emoji: _categories.firstWhere((c) => c.$1 == _expanded).$2,
                  title: 'Nothing here yet',
                  message: 'Add a routine, or pick one of the ready-made ideas.',
                  actionLabel: context.tr('add_routine'),
                  onAction: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddRoutineScreen())),
                )
              else
                for (final e in forCategory(_expanded).indexed)
                  FadeSlideIn(
                    key: ValueKey('${_expanded.name}-${e.$2.rule.id}'),
                    index: e.$1,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: RoutineCard(
                        item: e.$2,
                        onToggle: () => _toggle(e.$2),
                        onMore: () => showRoutineActions(context, ref, e.$2),
                        onSnooze: () => snoozeWithUndo(context, ref, e.$2),
                        accentOverride: colorOverrideFor(ref.watch(journalProvider).colors, e.$2.rule.id),
                      ),
                    ),
                  ),
              if (other.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader('Everything else'),
                const SizedBox(height: AppSpacing.smd),
                ...other.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: RoutineCard(
                        item: r,
                        onToggle: () => _toggle(r),
                        onMore: () => showRoutineActions(context, ref, r),
                        onSnooze: () => snoozeWithUndo(context, ref, r),
                        accentOverride: colorOverrideFor(ref.watch(journalProvider).colors, r.rule.id)),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              // Material "container transform": the button expands into the form.
              OpenContainer<void>(
                transitionDuration: AppMotion.emphasis,
                closedElevation: 0,
                openElevation: 0,
                closedColor: Colors.transparent,
                openColor: AppColors.of(context).canvas,
                middleColor: AppColors.of(context).canvas,
                closedShape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                closedBuilder: (context, open) => OutlinedButton.icon(
                  onPressed: open,
                  icon: const Icon(Icons.add),
                  label: Text(context.tr('add_routine')),
                ),
                openBuilder: (context, close) => const AddRoutineScreen(),
              ),
            ],
          );
        },
      ),
    );
  }

  void _toggle(RoutineWithStatus item) {
    final repo = ref.read(routineRepositoryProvider);
    if (item.completedToday) {
      repo.removeTodaysCompletion(item.rule.id);
    } else {
      repo.recordCompletion(item.rule.id);
    }
  }
}
