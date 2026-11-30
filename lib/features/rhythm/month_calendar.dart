import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/models/completion_record.dart';
import '../../domain/models/period_entry.dart';
import '../../domain/scheduler/cycle_calculator.dart';

/// Month view: period days (filled), the estimated next-period window
/// (outlined), days you cared for yourself (dot), and today (ring).
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.entries,
    required this.completions,
    required this.stats,
    this.defaultPeriodLength = 5,
  });

  final List<PeriodEntryModel> entries;
  final List<CompletionRecord> completions;
  final CycleStats? stats;
  final int defaultPeriodLength;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  static int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  void _shift(int delta) => setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final periodDays = <int>{};
    for (final e in widget.entries) {
      final start = DateTime(e.startDate.year, e.startDate.month, e.startDate.day);
      final end = e.effectiveEnd(widget.defaultPeriodLength);
      for (var d = start; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) {
        periodDays.add(_key(d));
      }
    }
    final careDays = {for (final c in widget.completions) _key(c.completedAt)};

    final predicted = <int>{};
    final s = widget.stats;
    if (s != null) {
      final a = DateTime(s.predictedWindowStart.year, s.predictedWindowStart.month, s.predictedWindowStart.day);
      final b = DateTime(s.predictedWindowEnd.year, s.predictedWindowEnd.month, s.predictedWindowEnd.day);
      for (var d = a; !d.isAfter(b); d = DateTime(d.year, d.month, d.day + 1)) {
        predicted.add(_key(d));
      }
    }

    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = (_month.weekday + 6) % 7; // Monday first
    final cells = lead + daysInMonth;
    final rows = (cells / 7).ceil();
    final todayKey = _key(DateTime.now());

    Widget dayCell(int index) {
      final day = index - lead + 1;
      if (day < 1 || day > daysInMonth) return const Expanded(child: SizedBox(height: 44));
      final date = DateTime(_month.year, _month.month, day);
      final k = _key(date);
      final isPeriod = periodDays.contains(k);
      final isPredicted = predicted.contains(k) && !isPeriod;
      final isToday = k == todayKey;
      return Expanded(
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isPeriod ? colors.cycle.withValues(alpha: 0.35) : null,
                border: isToday
                    ? Border.all(color: colors.primary, width: 2)
                    : isPredicted
                        ? Border.all(color: colors.cycle, width: 1.5)
                        : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$day', style: textTheme.bodyMedium?.copyWith(color: colors.textPrimary)),
                  if (careDays.contains(k))
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => _shift(-1)),
              Expanded(
                child: Text(DateFormat('MMMM yyyy').format(_month),
                    textAlign: TextAlign.center, style: textTheme.titleMedium),
              ),
              IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _shift(1)),
            ],
          ),
          Row(
            children: [
              for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(child: Center(child: Text(d, style: textTheme.bodySmall))),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (var r = 0; r < rows; r++) Row(children: [for (var c = 0; c < 7; c++) dayCell(r * 7 + c)]),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            children: [
              _Legend(color: colors.cycle.withValues(alpha: 0.35), label: 'Period'),
              _Legend(color: Colors.transparent, border: colors.cycle, label: 'Estimated'),
              _Legend(color: colors.primary, label: 'Care', small: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, this.border, this.small = false});
  final Color color;
  final Color? border;
  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final size = small ? 8.0 : 12.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: border != null ? Border.all(color: border!, width: 1.5) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
