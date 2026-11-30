import 'dart:math' as math;
import 'package:flutter/material.dart';

/// One-shot celebration: little four-point stars fly outwards and fade.
/// Call [SparkleBurstState.play] via a GlobalKey, or rebuild with a new
/// [trigger] value to replay.
class SparkleBurst extends StatefulWidget {
  const SparkleBurst({super.key, required this.trigger, required this.color, this.size = 220});

  final int trigger;
  final Color color;
  final double size;

  @override
  State<SparkleBurst> createState() => SparkleBurstState();
}

class SparkleBurstState extends State<SparkleBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  void play() => _c.forward(from: 0);

  @override
  void didUpdateWidget(covariant SparkleBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) play();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          size: Size.square(widget.size),
          painter: _BurstPainter(_c.value, widget.color),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.color);
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final c = size.center(Offset.zero);
    final eased = Curves.easeOutCubic.transform(t);
    final fade = (1 - t).clamp(0.0, 1.0);
    for (var i = 0; i < 10; i++) {
      final a = (i / 10) * 2 * math.pi + 0.3;
      final dist = size.width * (0.25 + 0.25 * eased) + (i.isEven ? 14 : 0) * eased;
      final p = c + Offset(math.cos(a), math.sin(a)) * dist;
      final r = (i.isEven ? 9.0 : 6.0) * (1 - 0.4 * t);
      final path = Path();
      for (var k = 0; k < 8; k++) {
        final rr = k.isEven ? r : r * 0.28;
        final ang = math.pi / 4 * k - math.pi / 2;
        final pt = p + Offset(math.cos(ang), math.sin(ang)) * rr;
        k == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: fade));
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.t != t || old.color != color;
}
