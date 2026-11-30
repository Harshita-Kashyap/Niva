import 'package:flutter/material.dart';
import '../../core/l10n/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/insights/tag_insights.dart';
import '../../domain/journal_state.dart';
import '../../domain/models/routine_with_status.dart';

/// Multi-select (max [max]) list of routines. Used for "This week's focus"
/// and "Your 3 for today".
Future<void> showPickRoutinesSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required List<RoutineWithStatus> candidates,
  required List<String> selected,
  required Future<void> Function(List<String> ids) onSave,
  int max = JournalState.maxFocus,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _PickSheet(
        title: title, subtitle: subtitle, candidates: candidates, selected: selected, onSave: onSave, max: max),
  );
}

class _PickSheet extends StatefulWidget {
  const _PickSheet({
    required this.title,
    required this.subtitle,
    required this.candidates,
    required this.selected,
    required this.onSave,
    required this.max,
  });
  final String title, subtitle;
  final List<RoutineWithStatus> candidates;
  final List<String> selected;
  final Future<void> Function(List<String>) onSave;
  final int max;

  @override
  State<_PickSheet> createState() => _PickSheetState();
}

class _PickSheetState extends State<_PickSheet> {
  late final List<String> _sel = [...widget.selected];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.title, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(widget.subtitle, style: text.bodySmall),
          ]),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final r in widget.candidates)
                CheckboxListTile(
                  value: _sel.contains(r.rule.id),
                  secondary: Text(r.rule.emoji, style: const TextStyle(fontSize: 22)),
                  title: Text(r.rule.name),
                  subtitle: Text(r.subtitle),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      if (_sel.length < widget.max) {
                        _sel.add(r.rule.id);
                      } else {
                        HapticFeedback.heavyImpact();
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(SnackBar(content: Text('Up to ${widget.max} — that\'s the point.')));
                      }
                    } else {
                      _sel.remove(r.rule.id);
                    }
                  }),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () async {
                await widget.onSave(_sel);
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(_sel.isEmpty ? 'Clear' : 'Save (${_sel.length}/${widget.max})'),
            ),
          ),
        ),
      ],
    );
  }
}

/// "This week I want to…" — 1–3 routines to put first.
class FocusCard extends ConsumerWidget {
  const FocusCard({super.key, required this.focus, required this.touchedThisWeek, required this.onEdit});
  final List<RoutineWithStatus> focus;
  final Set<String> touchedThisWeek;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    if (focus.isEmpty) {
      return Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(children: [
              const Text('🎯', style: TextStyle(fontSize: 24)),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.tr('whats_matters'), style: text.titleMedium),
                  Text('Pick up to 3 routines to put first.', style: text.bodySmall),
                ]),
              ),
              const Icon(Icons.chevron_right),
            ]),
          ),
        ),
      );
    }
    final touched = focus.where((r) => touchedThisWeek.contains(r.rule.id)).length;
    return Material(
      color: colors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(context.tr('this_week_focus'), style: text.labelLarge)),
              Text('$touched of ${focus.length}', style: text.bodySmall),
            ]),
            const SizedBox(height: AppSpacing.sm),
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: [
              for (final r in focus)
                Chip(
                  avatar: touchedThisWeek.contains(r.rule.id)
                      ? const Icon(Icons.check_circle, size: 18)
                      : Text(r.rule.emoji),
                  label: Text(r.rule.name),
                  visualDensity: VisualDensity.compact,
                ),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// 10-second evening check-in: mood + energy, two taps.
class CheckInCard extends ConsumerStatefulWidget {
  const CheckInCard({super.key});

  @override
  ConsumerState<CheckInCard> createState() => _CheckInCardState();
}

class _CheckInCardState extends ConsumerState<CheckInCard> {
  static const moods = ['😞', '🙁', '😐', '🙂', '😄'];
  static const energies = [('🌱', 'Low'), ('🌿', 'Okay'), ('⚡', 'High')];
  int? _mood, _energy;
  bool _editing = false;

  Future<void> _maybeSave() async {
    if (_mood == null || _energy == null) return;
    await ref.read(journalProvider.notifier).setCheckIn(_mood! + 1, _energy! + 1);
    HapticFeedback.mediumImpact();
    if (mounted) setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final saved = ref.watch(journalProvider).checkInFor(DateTime.now());
    final showSaved = saved != null && !_editing;
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(20)),
        child: showSaved
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('${moods[saved.mood - 1]} ${energies[saved.energy - 1].$1}', style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: AppSpacing.smd),
                  Expanded(child: Text(context.tr('checked_in'), style: text.bodyLarge)),
                  TextButton(
                    onPressed: () => setState(() {
                      _mood = saved.mood - 1;
                      _energy = saved.energy - 1;
                      _editing = true;
                    }),
                    child: Text(context.tr('change')),
                  ),
                ]),
                const SizedBox(height: AppSpacing.xs),
                Text('Skin, hair or body notes (optional)', style: text.bodySmall),
                const SizedBox(height: AppSpacing.xs),
                Wrap(spacing: AppSpacing.sm, runSpacing: 2, children: [
                  for (final t in checkInTags)
                    FilterChip(
                      label: Text(t.$2),
                      selected: saved.tags.contains(t.$1),
                      onSelected: (on) {
                        final next = [...saved.tags];
                        if (on) {
                          next.add(t.$1);
                        } else {
                          next.remove(t.$1);
                        }
                        ref.read(journalProvider.notifier).setTags(next);
                      },
                    ),
                ]),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.tr('how_was_today'), style: text.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var i = 0; i < moods.length; i++)
                    Semantics(
                      button: true,
                      selected: _mood == i,
                      label: 'Mood ${i + 1} of 5',
                      child: InkResponse(
                        radius: 28,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _mood = i);
                          _maybeSave();
                        },
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 160),
                          scale: _mood == i ? 1.3 : 1,
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: Opacity(
                                opacity: _mood == null || _mood == i ? 1 : 0.45,
                                child: Text(moods[i], style: const TextStyle(fontSize: 28)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ]),
                const SizedBox(height: AppSpacing.xs),
                Wrap(spacing: AppSpacing.sm, children: [
                  for (var i = 0; i < energies.length; i++)
                    ChoiceChip(
                      label: Text('${energies[i].$1} ${energies[i].$2} energy'),
                      selected: _energy == i,
                      onSelected: (_) {
                        setState(() => _energy = i);
                        _maybeSave();
                      },
                    ),
                ]),
              ]),
      ),
    );
  }
}
