import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/enums.dart';
import '../../domain/models/completion_record.dart';
import '../../domain/season.dart';
import '../../domain/models/routine_with_status.dart';
import 'routine_card.dart';

/// The reward metaphor: care grows a plant per area over the last 30 days.
/// Plants only grow. Nothing wilts, dies, or resets — a quiet garden is
/// just resting.
class GardenView extends StatelessWidget {
  const GardenView({super.key, required this.completions, required this.routines});

  final List<CompletionRecord> completions;
  final List<RoutineWithStatus> routines;

  static const _labels = {
    RoutineCategory.hair: 'Hair',
    RoutineCategory.skin: 'Skin',
    RoutineCategory.body: 'Body',
    RoutineCategory.movement: 'Movement',
    RoutineCategory.windDown: 'Mind',
    RoutineCategory.learning: 'Learning',
    RoutineCategory.cycle: 'Cycle',
    RoutineCategory.custom: 'Custom',
  };

  static double _size(int n) => n < 3 ? 30 : n < 6 ? 36 : n < 10 ? 42 : 48;

  @override
  Widget build(BuildContext context) {
    final season = seasonOf(DateTime.now());
    return Column(
      children: [
        _SeasonBanner(season: season),
        const SizedBox(height: AppSpacing.md),
        _grid(context, season),
      ],
    );
  }

  Widget _grid(BuildContext context, Season season) {
    final colors = AppColors.of(context);
    final now = DateTime.now();
    final since = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));
    final categoryById = {for (final r in routines) r.rule.id: r.rule.category};

    final counts = <RoutineCategory, int>{};
    for (final c in completions.where((c) => !c.completedAt.isBefore(since))) {
      final cat = categoryById[c.routineId];
      if (cat != null) counts[cat] = (counts[cat] ?? 0) + 1;
    }

    if (counts.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(24)),
        child: Column(
          children: [
            const Text('🪴', style: TextStyle(fontSize: 36)),
            const SizedBox(height: AppSpacing.sm),
            Text('Your garden is resting. It will be here when you are.',
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
    }

    final entries = counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(24)),
      child: Wrap(
        spacing: AppSpacing.smd,
        runSpacing: AppSpacing.smd,
        alignment: WrapAlignment.center,
        children: [
          for (final e in entries)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.ambient,
              curve: AppMotion.playful,
              builder: (context, t, child) => Transform.scale(scale: t, child: child),
              child: Container(
                width: 92,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  color: categoryColor(context, e.key).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Text(stageEmoji(season, e.value), style: TextStyle(fontSize: _size(e.value))),
                    const SizedBox(height: 4),
                    Text(_labels[e.key]!, style: Theme.of(context).textTheme.bodyMedium),
                    Text('${e.value}×', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Season card with gently drifting particles (rain, leaves, snow, sparkles).
class _SeasonBanner extends StatefulWidget {
  const _SeasonBanner({required this.season});
  final Season season;

  @override
  State<_SeasonBanner> createState() => _SeasonBannerState();
}

class _SeasonBannerState extends State<_SeasonBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final reduce = MediaQuery.of(context).disableAnimations;
    final tint = switch (widget.season) {
      Season.summer => colors.movement,
      Season.monsoon => colors.body,
      Season.autumn => colors.skin,
      Season.winter => colors.windDown,
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tint.withValues(alpha: 0.28), tint.withValues(alpha: 0.08)],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, __) => CustomPaint(painter: _ParticlePainter(widget.season.particle, reduce ? 0.3 : _c.value)),
                ),
              ),
            ),
            Row(children: [
              Text(widget.season.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.season.label, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(widget.season.blurb, style: text.bodySmall),
                ]),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter(this.glyph, this.t);
  final String glyph;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const count = 12;
    for (var i = 0; i < count; i++) {
      final seed = (i * 0.6180339) % 1.0; // evenly scattered, deterministic
      final phase = (t + seed) % 1.0;
      final x = size.width * ((seed * 7) % 1.0) + math.sin(phase * 2 * math.pi + i) * 8;
      final y = size.height * phase;
      final opacity = math.sin(phase * math.pi) * 0.5;
      final tp = TextPainter(
        text: TextSpan(text: glyph, style: TextStyle(fontSize: 12 + (i % 3) * 3, color: Colors.white.withValues(alpha: opacity))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) => old.t != t || old.glyph != glyph;
}
