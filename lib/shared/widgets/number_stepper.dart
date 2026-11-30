import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// Label + [−] value [+] with 48dp buttons. Used for cycle/period lengths.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.suffix = 'days',
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final String suffix;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context).textTheme;
    void step(int d) {
      final v = (value + d).clamp(min, max);
      if (v != value) {
        HapticFeedback.selectionClick();
        onChanged(v);
      }
    }

    return Row(
      children: [
        Expanded(child: Text(label, style: theme.bodyLarge)),
        IconButton.filledTonal(
          tooltip: 'Decrease $label',
          onPressed: value > min ? () => step(-1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 84,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: c)),
            child: Text(
              '$value $suffix',
              key: ValueKey(value),
              textAlign: TextAlign.center,
              style: theme.titleMedium?.copyWith(color: colors.textPrimary),
            ),
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Increase $label',
          onPressed: value < max ? () => step(1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Small vertical gap helper used in sheets.
const sheetGap = SizedBox(height: AppSpacing.md);
