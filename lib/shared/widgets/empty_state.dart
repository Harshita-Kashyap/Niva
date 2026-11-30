import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Friendly empty state: a softly floating emoji on a gradient halo,
/// one sentence, one clear action.
class EmptyState extends StatefulWidget {
  const EmptyState({super.key, required this.emoji, required this.title, this.message, this.actionLabel, this.onAction});
  final String emoji;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState> with SingleTickerProviderStateMixin {
  late final AnimationController _float =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat(reverse: true);

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final reduce = MediaQuery.of(context).disableAnimations;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _float,
            builder: (_, child) => Transform.translate(
              offset: Offset(0, reduce ? 0 : -6 * Curves.easeInOut.transform(_float.value)),
              child: child,
            ),
            child: Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [colors.primarySoft, colors.primarySoft.withValues(alpha: 0)]),
              ),
              child: Text(widget.emoji, style: const TextStyle(fontSize: 44)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(widget.title, style: text.titleLarge, textAlign: TextAlign.center),
          if (widget.message != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(widget.message!, style: text.bodyMedium, textAlign: TextAlign.center),
          ],
          if (widget.actionLabel != null) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: widget.onAction, child: Text(widget.actionLabel!)),
          ],
        ],
      ),
    );
  }
}
