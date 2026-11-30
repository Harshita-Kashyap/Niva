import '../../core/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/id.dart';
import '../../core/utils/time_format.dart';
import '../../core/theme/app_colors.dart';
import '../../domain/cycle_awareness.dart';
import '../../domain/enums.dart';
import '../../domain/journal_state.dart';
import '../../domain/frequency.dart';
import '../../domain/models/routine_rule.dart';
import '../../domain/models/routine_with_status.dart';
import '../../domain/routine_templates.dart';
import '../../shared/widgets/animated_entrance.dart';
import '../../shared/widgets/number_stepper.dart';

const _categories = [
  (RoutineCategory.hair, '🌿', 'Hair'),
  (RoutineCategory.skin, '🌸', 'Skin'),
  (RoutineCategory.body, '🫧', 'Body'),
  (RoutineCategory.movement, '🧘', 'Movement'),
  (RoutineCategory.windDown, '🌙', 'Mind'),
  (RoutineCategory.learning, '📚', 'Learning'),
  (RoutineCategory.custom, '✨', 'Custom'),
];

const _quickFrequencies = [
  ('Every day', 1, 1),
  ('Every 2 days', 1, 2),
  ('Every 3 days', 1, 3),
  ('2× a week', 2, 7),
  ('3× a week', 3, 7),
  ('Once a week', 1, 7),
  ('Every 2 weeks', 1, 14),
  ('Once a month', 1, 30),
];

const _emojiChoices = [
  '🌿', '🌸', '🫧', '🧘', '🌙', '📚', '✨', '🧴', '💧', '💆', '💅', '🧖', '🪥', '🛁', '🧼', '💊',
  '🥗', '🍎', '🏃', '🚶', '🏋️', '🚴', '🏊', '🧠', '📓', '✍️', '🎧', '🎨', '🎹', '📞', '🪴', '🐾',
  '🧹', '🧺', '🗓️', '💤', '☀️', '🕯️', '☕', '🍵',
];

const _timeChoices = [
  ('Morning', '07:30'),
  ('Afternoon', '13:00'),
  ('Evening', '19:00'),
  ('Night', '21:30'),
];

class AddRoutineScreen extends ConsumerStatefulWidget {
  const AddRoutineScreen({super.key, this.existing});
  final RoutineWithStatus? existing;

  @override
  ConsumerState<AddRoutineScreen> createState() => _AddRoutineScreenState();
}

class _AddRoutineScreenState extends ConsumerState<AddRoutineScreen> {
  final _name = TextEditingController();
  final _tiny = TextEditingController();
  final _why = TextEditingController();
  final _steps = TextEditingController();
  CycleMode _cycleMode = CycleMode.none;
  int? _color; // ARGB override, null = category colour
  int _guideMinutes = 0; // 0 = no guide
  RoutineCategory _category = RoutineCategory.hair;
  String? _emoji; // null => category default
  int _times = 3, _days = 7;
  RoutinePriority _priority = RoutinePriority.normal;
  int? _minGap;
  String? _time; // "HH:mm"
  String? _followsId;
  bool _saving = false;
  String? _nameError;

  bool get _editing => widget.existing != null;
  String get _categoryEmoji => _categories.firstWhere((c) => c.$1 == _category).$2;
  String get _shownEmoji => _emoji ?? _categoryEmoji;

  @override
  void initState() {
    super.initState();
    final e = widget.existing?.rule;
    if (e != null) {
      _name.text = e.name;
      _category = e.category;
      _emoji = e.emoji;
      _priority = e.priority;
      _minGap = e.minimumGapDays;
      _tiny.text = e.tinyVersion ?? '';
      final j = ref.read(journalProvider);
      _why.text = j.why[e.id] ?? '';
      _cycleMode = j.cycleModeOf(e.id);
      _color = j.colors[e.id];
      final g = j.guides[e.id];
      if (g != null) {
        _guideMinutes = g.minutes;
        _steps.text = g.steps.join('\n');
      }
      _time = e.preferredTime;
      if (e.frequencyType == FrequencyType.daily) {
        _times = 1;
        _days = 1;
      } else {
        _times = e.targetCount;
        _days = e.windowDays;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _tiny.dispose();
    _why.dispose();
    _steps.dispose();
    super.dispose();
  }

  void _applyTemplate(RoutineTemplate t) => setState(() {
        _name.text = t.name;
        _category = t.category;
        _emoji = t.emoji;
        _times = t.times;
        _days = t.days;
        _tiny.text = t.tiny ?? '';
        _time = t.time;
        _nameError = null;
      });

  Future<void> _pickEmoji() async {
    final custom = TextEditingController();
    final chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pick an icon', style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final e in _emojiChoices)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => Navigator.pop(ctx, e),
                      child: SizedBox(width: 48, height: 48, child: Center(child: Text(e, style: const TextStyle(fontSize: 26)))),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: custom,
                decoration: InputDecoration(
                  labelText: 'Or type any emoji',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.check),
                    onPressed: () {
                      final t = custom.text.trim();
                      if (t.isNotEmpty) Navigator.pop(ctx, t.characters.first);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    custom.dispose();
    if (chosen != null) setState(() => _emoji = chosen);
  }

  Future<void> _pickTime() async {
    final t = parseHm(_time);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: t?.hour ?? 8, minute: t?.minute ?? 0),
    );
    if (picked != null) setState(() => _time = toHm(picked.hour, picked.minute));
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Give it a name');
      return;
    }
    setState(() => _saving = true);
    try {
      final f = Frequency.fromTimesPerDays(_times, _days);
      final now = DateTime.now();
      final old = widget.existing?.rule;
      final rule = RoutineRule(
        id: old?.id ?? newId('routine'),
        name: name,
        category: _category,
        frequencyType: f.type,
        targetCount: f.target,
        windowDays: f.window,
        priority: _priority,
        minimumGapDays: _minGap,
        tinyVersion: _tiny.text.trim().isEmpty ? null : _tiny.text.trim(),
        createdAt: old?.createdAt ?? now,
        updatedAt: now,
        emoji: _shownEmoji,
        preferredTime: _time,
        carryOver: old?.carryOver ?? false,
        enabled: old?.enabled ?? true,
      );
      final repo = ref.read(routineRepositoryProvider);
      if (_editing) {
        await repo.updateRoutine(rule);
      } else {
        await repo.addRoutine(rule);
        if (_followsId != null) await repo.addDependency(parentId: _followsId!, childId: rule.id);
      }
      final j = ref.read(journalProvider.notifier);
      await j.setWhy(rule.id, _why.text);
      await j.setCycleMode(rule.id, _cycleMode);
      await j.setColor(rule.id, _color);
      final steps = _steps.text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      await j.setGuide(rule.id, _guideMinutes > 0 || steps.isNotEmpty ? Guide(minutes: _guideMinutes > 0 ? _guideMinutes : 5, steps: steps) : null);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save: $e')));
      }
    }
  }

  Widget _label(String text, {String? hint}) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text, style: Theme.of(context).textTheme.titleMedium),
            if (hint != null) Text(hint, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final f = Frequency.fromTimesPerDays(_times, _days);
    final isQuick = _quickFrequencies.any((q) => q.$2 == _times && q.$3 == _days);
    final others = (ref.watch(routinesProvider).value ?? [])
        .where((r) => r.rule.id != widget.existing?.rule.id)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(_editing ? 'edit_routine' : 'new_routine'))),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (!_editing) ...[
                  _label('Start from an idea', hint: 'Tap one to pre-fill everything. You can change it all.'),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: routineTemplates.length,
                      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (_, i) {
                        final t = routineTemplates[i];
                        return ActionChip(label: Text('${t.emoji} ${t.name}'), onPressed: () => _applyTemplate(t));
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                _label('Name'),
                Row(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Change icon',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: _pickEmoji,
                        child: Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: Theme.of(context).dividerColor),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                            child: Text(_shownEmoji, key: ValueKey(_shownEmoji), style: const TextStyle(fontSize: 28)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.smd),
                    Expanded(
                      child: TextField(
                        controller: _name,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (_) => _nameError == null ? null : setState(() => _nameError = null),
                        decoration: InputDecoration(
                          hintText: 'e.g. Hair oiling',
                          errorText: _nameError,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Category', hint: 'Sets the colour and where it appears in Care.'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final c in _categories)
                      ChoiceChip(
                        label: Text('${c.$2} ${c.$3}'),
                        selected: _category == c.$1,
                        onSelected: (_) => setState(() => _category = c.$1),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('How often?', hint: 'Niva paces it for you — no fixed weekdays, no guilt.'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final q in _quickFrequencies)
                      ChoiceChip(
                        label: Text(q.$1),
                        selected: _times == q.$2 && _days == q.$3,
                        onSelected: (_) => setState(() {
                          _times = q.$2;
                          _days = q.$3;
                        }),
                      ),
                    ChoiceChip(
                      label: const Text('Custom'),
                      selected: !isQuick,
                      onSelected: (_) => setState(() {
                        if (isQuick) {
                          _times = 2;
                          _days = 10;
                        }
                      }),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: !isQuick
                      ? Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.md),
                          child: Column(
                            children: [
                              NumberStepper(
                                  label: 'Times',
                                  value: _times,
                                  min: 1,
                                  max: _days,
                                  suffix: '×',
                                  onChanged: (v) => setState(() => _times = v)),
                              const SizedBox(height: AppSpacing.sm),
                              NumberStepper(
                                  label: 'Within',
                                  value: _days,
                                  min: 1,
                                  max: 180,
                                  onChanged: (v) => setState(() {
                                        _days = v;
                                        if (_times > v) _times = v;
                                      })),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text('→ ${f.describe()}', style: text.bodyMedium),
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Why does this matter to you? (optional)', hint: 'Shown on the days you need a reminder of the reason.'),
                TextField(
                  controller: _why,
                  maxLength: 80,
                  decoration: const InputDecoration(hintText: 'e.g. so my hair grows back stronger'),
                ),
                const SizedBox(height: AppSpacing.md),
                _label('Time of day (optional)',
                    hint: 'Orders your day. With reminders on, Niva nudges you at this time.'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    ChoiceChip(label: const Text('Anytime'), selected: _time == null, onSelected: (_) => setState(() => _time = null)),
                    for (final t in _timeChoices)
                      ChoiceChip(
                        label: Text(t.$1),
                        selected: _time == t.$2,
                        onSelected: (_) => setState(() => _time = t.$2),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.schedule, size: 16),
                      label: Text(_time != null && !_timeChoices.any((t) => t.$2 == _time)
                          ? friendlyTime(_time)!
                          : 'Pick time'),
                      onPressed: _pickTime,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Colour (optional)', hint: 'Overrides the category colour on cards.'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final c in [AppColors.of(context).primary, AppColors.of(context).hair, AppColors.of(context).skin, AppColors.of(context).body, AppColors.of(context).movement, AppColors.of(context).windDown, AppColors.of(context).learning, AppColors.of(context).cycle, AppColors.of(context).custom])
                      Semantics(
                        button: true,
                        selected: _color == c.toARGB32(),
                        label: 'Colour',
                        child: InkResponse(
                          onTap: () => setState(() => _color = _color == c.toARGB32() ? null : c.toARGB32()),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: _color == c.toARGB32() ? Theme.of(context).colorScheme.onSurface : Colors.transparent, width: 2.5),
                            ),
                            child: _color == c.toARGB32() ? const Icon(Icons.check, size: 18, color: Colors.white) : null,
                          ),
                        ),
                      ),
                    if (_color != null) TextButton(onPressed: () => setState(() => _color = null), child: const Text('Auto')),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Cycle link (optional)', hint: 'Let this routine respect your period.'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final m in CycleMode.values)
                      ChoiceChip(
                        label: Text(CycleAwareness.label(m)),
                        selected: _cycleMode == m,
                        onSelected: (_) => setState(() => _cycleMode = m),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Guided "Do it with me" (optional)', hint: 'A timer and steps, one per line. Start it from the routine\'s menu.'),
                NumberStepper(
                  label: 'Timer',
                  value: _guideMinutes,
                  min: 0,
                  max: 120,
                  suffix: _guideMinutes == 0 ? 'off' : 'min',
                  onChanged: (v) => setState(() => _guideMinutes = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _steps,
                  minLines: 3,
                  maxLines: 8,
                  decoration: const InputDecoration(hintText: 'Cleanse\nApply the mask\nWait\nRinse and moisturise'),
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Tiny version (optional)', hint: 'What counts on a low-energy day.'),
                TextField(
                  controller: _tiny,
                  decoration: const InputDecoration(hintText: 'e.g. just apply oil, no massage'),
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Rest between (optional)', hint: 'Minimum days before it can be due again.'),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final g in const [null, 1, 2, 3, 5, 7])
                      ChoiceChip(
                        label: Text(g == null ? 'None' : '$g day${g == 1 ? '' : 's'}'),
                        selected: _minGap == g,
                        onSelected: (_) => setState(() => _minGap = g),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                _label('Importance', hint: 'High items surface first; low ones never feel urgent.'),
                SegmentedButton<RoutinePriority>(
                  showSelectedIcon: false,
                  segments: [
                    for (final p in RoutinePriority.values)
                      ButtonSegment(value: p, label: Text(p.name[0].toUpperCase() + p.name.substring(1))),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (s) => setState(() => _priority = s.first),
                ),
                if (!_editing && others.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xl),
                  _label('Follows another routine? (optional)', hint: 'e.g. Conditioner after Shampoo.'),
                  DropdownButton<String?>(
                    isExpanded: true,
                    value: _followsId,
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text('No, it stands alone')),
                      for (final r in others)
                        DropdownMenuItem<String?>(value: r.rule.id, child: Text('After ${r.rule.name}')),
                    ],
                    onChanged: (v) => setState(() => _followsId = v),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl),
                FadeSlideIn(
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(_editing ? 'Save changes' : 'Save routine'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
