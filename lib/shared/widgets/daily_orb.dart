import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'animated_count.dart';
import 'sparkle_burst.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// The home screen's signature element: "4 / 7 cared for today" as a soft,
/// slightly organic ring rather than a percentage or a stock progress
/// indicator. This represents today's care, not a score.
class DailyOrb extends StatefulWidget {
  const DailyOrb({
    super.key,
    required this.current,
    required this.target,
    this.size = 220,
  });

  final int current;
  final int target;
  final double size;

  @override
  State<DailyOrb> createState() => _DailyOrbState();
}

class _DailyOrbState extends State<DailyOrb> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _progress;
  late final AnimationController _breath =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  final _burst = GlobalKey<SparkleBurstState>();

  double get _ratio =>
      widget.target == 0 ? 0 : (widget.current / widget.target).clamp(0, 1).toDouble();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppMotion.ambient);
    _progress = Tween<double>(begin: 0, end: _ratio)
        .animate(CurvedAnimation(parent: _controller, curve: AppMotion.ambientCurve));
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant DailyOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current != widget.current || oldWidget.target != widget.target) {
      final newRatio = _ratio;
      final wasComplete = oldWidget.target > 0 && oldWidget.current >= oldWidget.target;
      if (newRatio >= 1 && !wasComplete && widget.target > 0 && widget.current > oldWidget.current) {
        HapticFeedback.mediumImpact();
        WidgetsBinding.instance.addPostFrameCallback((_) => _burst.currentState?.play());
      }
      _progress = Tween<double>(begin: _progress.value, end: newRatio).animate(
        CurvedAnimation(parent: _controller, curve: AppMotion.ambientCurve),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final done = widget.target > 0 && widget.current >= widget.target;
    final orb = AnimatedBuilder(
      animation: Listenable.merge([_progress, _breath]),
      builder: (context, _) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _OrbPainter(
              progress: _progress.value,
              trackColor: colors.divider,
              progressColor: colors.primary,
              gradient: [colors.primary, colors.hair, colors.skin],
              glowColor: colors.primary,
              breath: MediaQuery.of(context).disableAnimations ? 0.5 : Curves.easeInOut.transform(_breath.value),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: AppMotion.quick,
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: c)),
                    child: done
                        ? Text('All done', key: const ValueKey('done'), style: Theme.of(context).textTheme.headlineMedium)
                        : Row(
                            key: const ValueKey('count'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedCount(value: widget.current, style: Theme.of(context).textTheme.headlineMedium),
                              Text(' / ${widget.target}', style: Theme.of(context).textTheme.headlineMedium),
                            ],
                          ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    done ? 'You cared for yourself ✨' : 'cared for today',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    return Semantics(
      label: '${widget.current} of ${widget.target} routines done today',
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          orb,
          SparkleBurst(key: _burst, trigger: 0, color: colors.primary, size: widget.size * 1.35),
        ],
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.gradient,
    required this.glowColor,
    required this.breath,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final List<Color> gradient; // arc colours, start -> end
  final Color glowColor;
  final double breath; // 0..1 breathing phase

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Breathing inner glow: soft, slow, only meaningful once something is done.
    final glowStrength = 0.10 + 0.10 * breath + 0.12 * progress;
    canvas.drawCircle(
      center,
      radius * (0.78 + 0.04 * breath),
      Paint()
        ..shader = RadialGradient(colors: [glowColor.withValues(alpha: glowStrength), glowColor.withValues(alpha: 0)])
            .createShader(rect),
    );

    const gap = 0.06; // the "broken loop" brand motif
    const startAngle = -math.pi / 2 + gap * math.pi;
    final sweep = (2 * math.pi) * (1 - gap * 2);
    const stroke = 14.0;

    canvas.drawArc(
      rect,
      startAngle,
      sweep,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );

    if (progress > 0) {
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + sweep,
          colors: gradient,
          transform: const GradientRotation(0),
        ).createShader(rect);
      canvas.drawArc(rect, startAngle, sweep * progress.clamp(0.0, 1.0), false, arc);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) =>
      old.progress != progress || old.trackColor != trackColor || old.breath != breath || old.glowColor != glowColor;
}
