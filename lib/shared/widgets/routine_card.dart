import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/time_format.dart';
import '../../domain/enums.dart';
import '../../domain/models/routine_with_status.dart';

/// Colour override from the journal's `colors` map, or null.
Color? colorOverrideFor(Map<String, int> colors, String routineId) =>
    colors[routineId] == null ? null : Color(colors[routineId]!);

/// Returns the accent color for a category from the current theme.
Color categoryColor(BuildContext context, RoutineCategory category) {
  final c = AppColors.of(context);
  switch (category) {
    case RoutineCategory.hair:
      return c.hair;
    case RoutineCategory.skin:
      return c.skin;
    case RoutineCategory.body:
      return c.body;
    case RoutineCategory.movement:
      return c.movement;
    case RoutineCategory.windDown:
      return c.windDown;
    case RoutineCategory.learning:
      return c.learning;
    case RoutineCategory.cycle:
      return c.cycle;
    case RoutineCategory.custom:
      return c.custom;
  }
}

/// A standard routine row: emoji, name, gentle status subtitle, and a
/// completion circle. The completed state is driven by the real database
/// via [item.completedToday] — [onToggle] is expected to persist the
/// change (record or undo a completion) rather than just update local UI.
class RoutineCard extends StatelessWidget {
  const RoutineCard({
    super.key,
    required this.item,
    this.onToggle,
    this.onLongPress,
    this.onMore,
    this.onSnooze,
    this.accentOverride,
  });

  final RoutineWithStatus item;
  final VoidCallback? onToggle;
  final VoidCallback? onLongPress;

  /// Opens the actions sheet. Also fired by tapping the card body.
  final VoidCallback? onMore;

  /// Swipe left = "remind me tomorrow". When null, only swipe-right works.
  final VoidCallback? onSnooze;

  /// Per-routine colour chosen by the person (null = category colour).
  final Color? accentOverride;

  @override
  Widget build(BuildContext context) {
    final accent = accentOverride ?? categoryColor(context, item.rule.category);
    final colors = AppColors.of(context);
    final done = item.completedToday;
    final paused = item.status == RoutineStatus.paused;
    final open = onMore ?? onLongPress;
    final time = friendlyTime(item.rule.preferredTime);
    final subtitle = time == null ? item.subtitle : '$time · ${item.subtitle}';
    final radius = AppRadius.cardRadius;

    final card = AnimatedOpacity(
      duration: AppMotion.standard,
      opacity: (done || paused) ? 0.62 : 1,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: radius,
          boxShadow: AppShadows.soft(context),
          border: AppShadows.hairline(context, colors.divider),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: open,
              onLongPress: onLongPress ?? onMore,
              child: Stack(
                children: [
                  // Category accent edge
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 4,
                    child: AnimatedContainer(
                      duration: AppMotion.standard,
                      color: done ? accent.withValues(alpha: 0.35) : accent,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md + 4, AppSpacing.sm, AppSpacing.xs, AppSpacing.sm),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [accent.withValues(alpha: 0.26), accent.withValues(alpha: 0.08)],
                            ),
                          ),
                          child: Text(item.rule.emoji, style: const TextStyle(fontSize: 20)),
                        ),
                        const SizedBox(width: AppSpacing.smd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.rule.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 2),
                              AnimatedSwitcher(
                                duration: AppMotion.micro,
                                child: Text(subtitle,
                                    key: ValueKey(subtitle),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodySmall),
                              ),
                            ],
                          ),
                        ),
                        if (!paused && item.showsConsistency)
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: _ConsistencyRing(days: item.activeDaysLast7, color: accent, track: colors.divider),
                          ),
                        if (!paused)
                          _CheckCircle(
                            done: done,
                            accent: accent,
                            idle: colors.textSecondary.withValues(alpha: 0.35),
                            label: done ? 'Undo ${item.rule.name}' : 'Mark ${item.rule.name} done',
                            onTap: onToggle,
                          )
                        else
                          const Padding(padding: EdgeInsets.all(12), child: Icon(Icons.pause_circle_outline, size: 24)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (paused || onToggle == null) {
      return Semantics(container: true, label: '${item.rule.name}. $subtitle', child: card);
    }

    final canSnooze = onSnooze != null && !done;
    return Semantics(
      container: true,
      label: '${item.rule.name}. $subtitle',
      child: Dismissible(
        key: ValueKey('swipe-${item.rule.id}'),
        direction: canSnooze ? DismissDirection.horizontal : DismissDirection.startToEnd,
        dismissThresholds: const {DismissDirection.startToEnd: 0.32, DismissDirection.endToStart: 0.32},
        // Never actually removes the card: it springs back after triggering the action.
        confirmDismiss: (dir) async {
          HapticFeedback.mediumImpact();
          if (dir == DismissDirection.startToEnd) {
            onToggle!();
          } else {
            onSnooze?.call();
          }
          return false;
        },
        background: _SwipeBackground(
          alignment: Alignment.centerLeft,
          color: done ? colors.textSecondary : colors.success,
          icon: done ? Icons.undo : Icons.check,
          label: done ? 'Undo' : 'Done',
        ),
        secondaryBackground: _SwipeBackground(
          alignment: Alignment.centerRight,
          color: colors.warning,
          icon: Icons.schedule,
          label: 'Tomorrow',
        ),
        child: card,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.alignment, required this.color, required this.icon, required this.label});
  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final left = alignment == Alignment.centerLeft;
    // Readable on both dark and light state colours.
    final fg = ThemeData.estimateBrightnessForColor(color) == Brightness.dark ? Colors.white : const Color(0xFF1F1B24);
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.9), borderRadius: AppRadius.cardRadius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: left
            ? [Icon(icon, color: fg), const SizedBox(width: 8), Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600))]
            : [Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600)), const SizedBox(width: 8), Icon(icon, color: fg)],
      ),
    );
  }
}

/// 48dp touch target around a 28dp circle that "pops" when completed.
class _CheckCircle extends StatefulWidget {
  const _CheckCircle({
    required this.done,
    required this.accent,
    required this.idle,
    required this.label,
    required this.onTap,
  });

  final bool done;
  final Color accent;
  final Color idle;
  final String label;
  final VoidCallback? onTap;

  @override
  State<_CheckCircle> createState() => _CheckCircleState();
}

class _CheckCircleState extends State<_CheckCircle> with SingleTickerProviderStateMixin {
  late final AnimationController _pop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 60),
  ]).animate(_pop);

  @override
  void didUpdateWidget(covariant _CheckCircle old) {
    super.didUpdateWidget(old);
    if (!old.done && widget.done) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: widget.done,
      label: widget.label,
      child: InkResponse(
        radius: 28,
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                widget.onTap!();
              },
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: ScaleTransition(
              scale: _scale,
              child: AnimatedContainer(
                duration: AppMotion.standard,
                curve: AppMotion.playful,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.done ? widget.accent : Colors.transparent,
                  border: Border.all(color: widget.done ? widget.accent : widget.idle, width: 2),
                ),
                child: AnimatedScale(
                  duration: AppMotion.micro,
                  scale: widget.done ? 1 : 0,
                  child: const Icon(Icons.check, size: 16, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "5 of the last 7 days" — a forgiving consistency ring. It fills as you
/// show up and simply drifts back down on quiet weeks; it never says "0 streak".
class _ConsistencyRing extends StatelessWidget {
  const _ConsistencyRing({required this.days, required this.color, required this.track});
  final int days;
  final Color color;
  final Color track;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Semantics(
      label: '$days of the last 7 days',
      child: Tooltip(
        message: '$days of the last 7 days',
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: days / 7),
          duration: reduce ? Duration.zero : AppMotion.emphasis,
          curve: AppMotion.enter,
          builder: (_, v, __) => SizedBox(
            width: 30,
            height: 30,
            child: CustomPaint(
              painter: _RingPainter(v, color, track),
              child: Center(
                child: Text('$days',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track);
  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, base..color = track);
    if (value > 0) canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value.clamp(0.0, 1.0), false, base..color = color);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value || old.color != color || old.track != track;
}
