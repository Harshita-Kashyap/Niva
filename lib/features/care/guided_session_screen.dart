import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/guided_plan.dart';
import '../../domain/models/routine_with_status.dart';
import '../../shared/widgets/sparkle_burst.dart';

/// "Do it with me": a calm timer that walks you through the steps.
/// Logging happens only when you choose — closing never records anything.
class GuidedSessionScreen extends ConsumerStatefulWidget {
  const GuidedSessionScreen({super.key, required this.item, this.plan});
  final RoutineWithStatus item;

  /// Injected in tests; normally built from the routine's guide.
  final GuidedPlan? plan;

  @override
  ConsumerState<GuidedSessionScreen> createState() =>
      _GuidedSessionScreenState();
}

class _GuidedSessionScreenState extends ConsumerState<GuidedSessionScreen> {
  late final GuidedPlan _plan =
      widget.plan ??
      GuidedPlan.fromGuide(
        ref.read(journalProvider).guides[widget.item.rule.id],
        widget.item.rule.name,
      );
  Timer? _timer;
  int _elapsed = 0;
  bool _running = false;
  bool _logged = false;
  int _lastStep = 0;
  final _burst = GlobalKey<SparkleBurstState>();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    setState(() => _running = true);
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _tick() {
    if (!mounted) return;
    setState(() => _elapsed++);
    final step = _plan.stepIndexAt(_elapsed);
    if (step != _lastStep) {
      _lastStep = step;
      HapticFeedback.mediumImpact();
    }
    if (_plan.finished(_elapsed)) {
      _timer?.cancel();
      _running = false;
      HapticFeedback.heavyImpact();
      _burst.currentState?.play();
    }
  }

  void _nextStep() {
    final next = _plan.stepIndexAt(_elapsed) + 1;
    if (next >= _plan.steps.length) {
      setState(() => _elapsed = _plan.totalSeconds);
      _timer?.cancel();
      _running = false;
      _burst.currentState?.play();
    } else {
      setState(() => _elapsed = _plan.stepStart(next));
    }
  }

  Future<void> _logAndClose() async {
    await ref
        .read(routineRepositoryProvider)
        .recordCompletion(widget.item.rule.id);
    if (!mounted) return;
    setState(() => _logged = true);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final done = _plan.finished(_elapsed);
    final step = _plan.stepIndexAt(_elapsed);
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.item.rule.emoji} ${widget.item.rule.name}'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            // Smaller ring on short screens so everything fits without
            // scrolling where possible.
            final ringSize = viewport.maxHeight < 640 ? 170.0 : 240.0;
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: IntrinsicHeight(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: [
                            const Spacer(),
                            Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                SizedBox(
                                  width: ringSize,
                                  height: ringSize,
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(end: _plan.progress(_elapsed)),
                                    duration: AppMotion.quick,
                                    builder: (_, v, __) => CustomPaint(
                                      painter: _TimerPainter(
                                        v,
                                        colors.primary,
                                        colors.divider,
                                      ),
                                      child: Center(
                                        child: Text(
                                          done
                                              ? 'Done'
                                              : GuidedPlan.clock(
                                                  _plan.remaining(_elapsed),
                                                ),
                                          key: const ValueKey('clock'),
                                          style: text.displayMedium?.copyWith(
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SparkleBurst(
                                  key: _burst,
                                  trigger: 0,
                                  color: colors.accent,
                                  size: ringSize * 1.33,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              'STEP ${step + 1} OF ${_plan.steps.length}',
                              style: text.labelLarge,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AnimatedSwitcher(
                              duration: AppMotion.standard,
                              transitionBuilder: (c, a) => FadeTransition(
                                opacity: a,
                                child: SlideTransition(
                                  position: Tween(
                                    begin: const Offset(0, 0.15),
                                    end: Offset.zero,
                                  ).animate(a),
                                  child: c,
                                ),
                              ),
                              child: Text(
                                done
                                    ? 'Lovely. That was time for you.'
                                    : _plan.steps[step],
                                key: ValueKey('$step-$done'),
                                textAlign: TextAlign.center,
                                style: text.headlineMedium,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var i = 0; i < _plan.steps.length; i++)
                                  AnimatedContainer(
                                    duration: AppMotion.quick,
                                    margin: const EdgeInsets.all(3),
                                    width: i == step ? 18 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: i <= step
                                          ? colors.primary
                                          : colors.divider,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                              ],
                            ),
                            const Spacer(),
                            if (!done) ...[
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _running ? _pause : _start,
                                  icon: Icon(
                                    _running ? Icons.pause : Icons.play_arrow,
                                  ),
                                  label: Text(
                                    _running
                                        ? 'Pause'
                                        : (_elapsed == 0 ? 'Start' : 'Resume'),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextButton(
                                onPressed: _nextStep,
                                child: Text(
                                  step + 1 >= _plan.steps.length
                                      ? 'Finish early'
                                      : 'Next step',
                                ),
                              ),
                            ] else ...[
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _logged ? null : _logAndClose,
                                  icon: const Icon(Icons.check),
                                  label: const Text('Log it as done'),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                                child: const Text('Close without logging'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TimerPainter extends CustomPainter {
  _TimerPainter(this.progress, this.color, this.track);
  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - 10,
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        p..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimerPainter old) =>
      old.progress != progress || old.color != color;
}