import 'package:flutter/material.dart';
import '../../core/theme/app_motion.dart';

/// Fades and slides its child up once, when first inserted. [index] staggers
/// siblings (50 ms each, capped) so lists "pour in" instead of popping.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0, this.dy = 14});

  final Widget child;
  final int index;
  final double dy;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    final delayMs = (widget.index.clamp(0, 8)) * 50;
    final total = AppMotion.standard.inMilliseconds + delayMs;
    _c = AnimationController(vsync: this, duration: Duration(milliseconds: total));
    _t = CurvedAnimation(
      parent: _c,
      curve: Interval(delayMs / total, 1, curve: AppMotion.enter),
    );
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respect the system "remove animations" setting.
    if (MediaQuery.of(context).disableAnimations) return widget.child;
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(offset: Offset(0, widget.dy * (1 - _t.value)), child: child),
      ),
    );
  }
}
