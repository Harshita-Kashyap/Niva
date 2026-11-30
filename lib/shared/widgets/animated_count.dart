import 'package:flutter/material.dart';
import '../../core/theme/app_motion.dart';

/// A number that rolls smoothly to its new value (orb count, totals, days).
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({super.key, required this.value, this.style, this.prefix = '', this.suffix = ''});
  final int value;
  final TextStyle? style;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: reduce ? Duration.zero : AppMotion.emphasis,
      curve: AppMotion.enter,
      builder: (_, v, __) => Text('$prefix$v$suffix', style: style),
    );
  }
}
