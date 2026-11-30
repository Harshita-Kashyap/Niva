import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/insights/checkin_insights.dart';
import '../../domain/insights/tag_insights.dart';
import '../../domain/insights/weekly_recap.dart';
import '../../shared/widgets/animated_entrance.dart';
import '../../shared/widgets/garden_view.dart';
import '../../shared/widgets/section_header.dart';

/// Patterns, not a leaderboard: no streaks, no scores, no comparisons.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final completions = ref.watch(completionsProvider).value ?? [];
    final routines = ref.watch(routinesProvider).value ?? [];
    final today = DateTime.now();
    final startToday = DateTime(today.year, today.month, today.day);

    final days = List.generate(7, (i) => startToday.subtract(Duration(days: 6 - i)));
    final counts = days
        .map((d) => completions
            .where((c) => c.completedAt.year == d.year && c.completedAt.month == d.month && c.completedAt.day == d.day)
            .length)
        .toList();
    final maxCount = counts.fold<int>(1, (m, c) => c > m ? c : m);
    final weekTotal = counts.fold<int>(0, (a, b) => a + b);

    final since = startToday.subtract(const Duration(days: 29));
    final perRoutine = <String, int>{};
    for (final c in completions.where((c) => !c.completedAt.isBefore(since))) {
      perRoutine[c.routineId] = (perRoutine[c.routineId] ?? 0) + 1;
    }
    final names = {for (final r in routines) r.rule.id: '${r.rule.emoji} ${r.rule.name}'};
    final top = perRoutine.entries.where((e) => names.containsKey(e.key)).toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final byWeekday = List.filled(7, 0);
    var recentTotal = 0;
    for (final c in completions.where((c) => !c.completedAt.isBefore(since))) {
      byWeekday[c.completedAt.weekday - 1]++;
      recentTotal++;
    }
    const dayNames = ['Mondays', 'Tuesdays', 'Wednesdays', 'Thursdays', 'Fridays', 'Saturdays', 'Sundays'];
    var bestDay = 0;
    for (var i = 1; i < 7; i++) {
      if (byWeekday[i] > byWeekday[bestDay]) bestDay = i;
    }

    final journal = ref.watch(journalProvider);
    final recap = WeeklyRecap.compute(completions, today, intentionIds: journal.intentionsFor(today));
    final mood = CheckInInsights.moodVsCare(journal.checkIns, completions);
    final patterns = TagInsights.compute(journal.checkIns, completions).take(2).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 120),
        children: [
          Text(context.tr('insights_title'), style: Theme.of(context).textTheme.displayMedium),
          const SizedBox(height: AppSpacing.xl),
          FadeSlideIn(child: _RecapCard(recap: recap, topName: recap.topRoutineId == null ? null : names[recap.topRoutineId])),
          const SizedBox(height: AppSpacing.lg),
          FadeSlideIn(index: 1, child: _MoodCard(insight: mood, checkInCount: journal.checkIns.length)),
          if (patterns.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            FadeSlideIn(
              index: 2,
              child: _PatternsCard(
                lines: [for (final p in patterns) TagInsights.sentence(p, names[p.routineId] ?? 'that routine')],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader('Your garden'),
          const SizedBox(height: AppSpacing.smd),
          GardenView(completions: completions, routines: routines),
          const SizedBox(height: AppSpacing.xl),
          const SectionHeader('This week'),
          const SizedBox(height: AppSpacing.smd),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weekTotal == 0
                      ? 'A quiet week. Whenever you\'re ready, you return.'
                      : 'You cared for yourself $weekTotal time${weekTotal == 1 ? '' : 's'} this week.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 110,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < 7; i++)
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              // Bars grow in sequence on first show, then glide when data changes.
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: counts[i] == 0 ? 6.0 : 8 + 70 * counts[i] / maxCount),
                                duration: Duration(milliseconds: 450 + i * 70),
                                curve: AppMotion.enter,
                                builder: (_, h, __) => Container(
                                  width: 18,
                                  height: h,
                                  decoration: BoxDecoration(
                                    color: counts[i] == 0 ? colors.divider : colors.primary,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(DateFormat('E').format(days[i]).substring(0, 1),
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (recentTotal >= 5) ...[
            const SectionHeader('A pattern'),
            const SizedBox(height: AppSpacing.smd),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(16)),
              child: Text(
                'You tend to care for yourself most on ${dayNames[bestDay]}. Notice what makes those days easier.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          const SectionHeader('Most tended, last 30 days'),
          const SizedBox(height: AppSpacing.smd),
          if (top.isEmpty)
            Text('Nothing recorded yet.', style: Theme.of(context).textTheme.bodyMedium)
          else
            ...top.take(5).map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        Expanded(child: Text(names[e.key]!, style: Theme.of(context).textTheme.bodyLarge)),
                        Text('${e.value}×', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

class _RecapCard extends StatelessWidget {
  const _RecapCard({required this.recap, required this.topName});
  final WeeklyRecap recap;
  final String? topName;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: colors.primary.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('your_week'), style: text.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(recap.headline(), style: text.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        if (topName != null) Text('Most loved: $topName', style: text.bodyMedium),
        if (recap.intentionsTotal > 0)
          Text('Focus: ${recap.intentionsTouched} of ${recap.intentionsTotal} touched this week', style: text.bodyMedium),
      ]),
    );
  }
}

class _MoodCard extends StatelessWidget {
  const _MoodCard({required this.insight, required this.checkInCount});
  final MoodInsight? insight;
  final int checkInCount;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('mood_care'), style: text.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          insight != null
              ? insight!.sentence()
              : checkInCount == 0
                  ? 'Answer “How was today?” on Home in the evening. After a week, patterns show up here.'
                  : '${7 - checkInCount > 0 ? 7 - checkInCount : 0} more check-ins and Niva can show how care and mood relate.',
          style: text.bodyLarge,
        ),
      ]),
    );
  }
}

class _PatternsCard extends StatelessWidget {
  const _PatternsCard({required this.lines});
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: colors.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('patterns'), style: text.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        for (final l in lines) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: Text(l, style: text.bodyLarge)),
      ]),
    );
  }
}
