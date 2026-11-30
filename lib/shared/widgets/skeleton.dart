import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Shimmering placeholder block. Replaces spinners so layouts feel
/// structured and fast while data loads.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.height = 16, this.width, this.radius = 14});
  final double height;
  final double? width;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final reduce = MediaQuery.of(context).disableAnimations;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = reduce ? 0.5 : _c.value;
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + 3 * t, 0),
              end: Alignment(-0.5 + 3 * t, 0),
              colors: [colors.surfaceTint, colors.surface, colors.surfaceTint],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton shaped like the Home screen (greeting, orb, a few cards).
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 120),
      children: const [
        SkeletonBox(height: 14, width: 120),
        SizedBox(height: AppSpacing.sm),
        SkeletonBox(height: 34, width: 240),
        SizedBox(height: AppSpacing.xl),
        Center(child: SkeletonBox(height: 200, width: 200, radius: 100)),
        SizedBox(height: AppSpacing.xl),
        SkeletonBox(height: 92, radius: 24),
        SizedBox(height: AppSpacing.md),
        SkeletonBox(height: 72, radius: 20),
        SizedBox(height: AppSpacing.sm),
        SkeletonBox(height: 72, radius: 20),
      ],
    );
  }
}

/// Generic list skeleton for Care / Rhythm.
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.count = 5});
  final int count;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const SkeletonBox(height: 34, width: 200),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < count; i++) ...[
          const SkeletonBox(height: 72, radius: 20),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}
