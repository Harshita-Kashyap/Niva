import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/coming_up.dart';

/// Seven small day cells: what's expected on each of the next days.
/// Informational only; tap a day for the list.
class ComingUpStrip extends StatelessWidget {
  const ComingUpStrip({super.key, required this.days});
  final List<ComingUpDay> days;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        for (var i = 0; i < days.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _DayCell(day: days[i], isToday: i == 0, colors: colors, text: text),
            ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.isToday, required this.colors, required this.text});
  final ComingUpDay day;
  final bool isToday;
  final AppColors colors;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    final n = day.items.length;
    final label = DateFormat('EEEE d MMMM').format(day.day);
    return Semantics(
      button: true,
      label: '$label, $n expected',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          showModalBottomSheet(
            context: context,
            showDragHandle: true,
            useSafeArea: true,
            isScrollControlled: true,
            builder: (_) => _DaySheet(day: day),
          );
        },
        child: AnimatedContainer(
          duration: AppMotion.standard,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isToday ? colors.primarySoft : colors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(DateFormat('E').format(day.day).substring(0, 1), style: text.bodySmall),
              const SizedBox(height: 2),
              Text('${day.day.day}',
                  style: text.titleMedium?.copyWith(color: isToday ? colors.primary : colors.textPrimary)),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: AppMotion.quick,
                child: n == 0
                    ? SizedBox(key: const ValueKey('none'), height: 8, child: Center(child: Container(width: 4, height: 4, decoration: BoxDecoration(color: colors.divider, shape: BoxShape.circle))))
                    : Container(
                        key: ValueKey(n),
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                        decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(10)),
                        child: Text('$n', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DaySheet extends StatelessWidget {
  const _DaySheet({required this.day});
  final ComingUpDay day;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(DateFormat('EEEE, d MMMM').format(day.day), style: text.titleLarge),
          const SizedBox(height: 4),
          Text('Expected, not required — plans bend.', style: text.bodySmall),
          const SizedBox(height: AppSpacing.md),
          if (day.items.isEmpty)
            Text('A free day. Nothing expected.', style: text.bodyLarge)
          else
            for (final r in day.items)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Text(r.rule.emoji, style: const TextStyle(fontSize: 24)),
                title: Text(r.rule.name),
              ),
        ],
      ),
    );
  }
}
