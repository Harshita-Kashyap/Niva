import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/providers.dart';
import '../../core/app_info.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/dates.dart';
import '../../domain/enums.dart';
import '../../domain/models/cycle_settings.dart';
import '../../shared/widgets/animated_entrance.dart';
import '../../shared/widgets/number_stepper.dart';

/// 3 short intro pages, then two optional "teach Niva about you" pages so the
/// first day already shows accurate due dates and a cycle estimate.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _page = 0;
  bool _reverse = false;

  // Setup answers
  final Map<String, int> _lastDoneDaysAgo = {}; // routineId -> days ago
  DateTime? _lastPeriod;
  int _cycleLen = 28;
  int _periodLen = 5;
  bool _saving = false;

  static const _intro = [
    ('◌', 'Welcome to ${AppInfo.name}', 'A place you return to. Your routines, energy and days may change. Niva stays.'),
    ('🌿', 'You don\'t fail. You return.', 'No streaks to break, no guilt. Missed a while? Your routines simply wait for you.'),
    ('🪴', 'Care grows a garden', 'Every bit of care grows something. Tiny versions count. Nothing ever wilts.'),
  ];
  static const _pageCount = 5; // 3 intro + last-done + cycle

  bool get _isLast => _page == _pageCount - 1;

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final routines = ref.read(routineRepositoryProvider);
      final today = dayOnly(DateTime.now());
      for (final e in _lastDoneDaysAgo.entries) {
        await routines.recordCompletion(e.key, on: addDays(today, -e.value));
      }
      if (_lastPeriod != null) {
        final end = addDays(_lastPeriod!, _periodLen - 1);
        await ref.read(periodRepositoryProvider).addPeriod(
              startDate: _lastPeriod!,
              endDate: end.isAfter(today) ? null : end,
            );
      }
      await ref.read(cycleSettingsProvider.notifier).update(cycleLength: _cycleLen, periodLength: _periodLen);
      final p = await SharedPreferences.getInstance();
      await p.setBool('onboarded', true);
    } catch (_) {
      // Never trap someone in onboarding because of a storage hiccup.
    }
    widget.onDone();
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _go(_page + 1);
    }
  }

  void _go(int to) {
    if (to < 0 || to >= _pageCount || to == _page) return;
    HapticFeedback.selectionClick();
    setState(() {
      _reverse = to < _page;
      _page = to;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppColors.of(context).glow),
        child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _isLast ? 0 : 1,
                      child: TextButton(onPressed: _isLast ? null : _finish, child: const Text('Skip')),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      // Swipe left/right to move between steps.
                      onHorizontalDragEnd: (d) {
                        final v = d.primaryVelocity ?? 0;
                        if (v < -300) _go(_page + 1);
                        if (v > 300) _go(_page - 1);
                      },
                      // Material "shared axis" transition between steps.
                      child: PageTransitionSwitcher(
                        duration: AppMotion.emphasis,
                        reverse: _reverse,
                        transitionBuilder: (child, animation, secondary) => SharedAxisTransition(
                          animation: animation,
                          secondaryAnimation: secondary,
                          transitionType: SharedAxisTransitionType.horizontal,
                          fillColor: Colors.transparent,
                          child: child,
                        ),
                        child: KeyedSubtree(key: ValueKey(_page), child: _pageAt(context, _page)),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _pageCount; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.all(4),
                          width: i == _page ? 20 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _next,
                      child: Text(_isLast ? 'Begin' : (_page == 2 ? 'Set me up' : 'Next')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }

  Widget _pageAt(BuildContext context, int i) {
    final text = Theme.of(context).textTheme;
    if (i < _intro.length) {
      final p = _intro[i];
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _FloatingEmoji(p.$1),
              const SizedBox(height: AppSpacing.lg),
              Text(p.$2, textAlign: TextAlign.center, style: text.displayMedium),
              const SizedBox(height: AppSpacing.md),
              Text(p.$3, textAlign: TextAlign.center, style: text.bodyLarge),
            ],
          ),
        ),
      );
    }
    return i == 3 ? _lastDonePage(context) : _cyclePage(context);
  }

  // ── page 4: when did you last do each? ──
  Widget _lastDonePage(BuildContext context) {
    final routines = (ref.watch(routinesProvider).value ?? const [])
        .where((r) => r.rule.frequencyType != FrequencyType.daily)
        .toList();
    const options = [('Today', 0), ('Yesterday', 1), ('3 days ago', 3), ('A week ago', 7), ('2+ weeks', 16)];
    final text = Theme.of(context).textTheme;
    return ListView(
      children: [
        Text('When did you last…', style: text.displayMedium),
        const SizedBox(height: AppSpacing.xs),
        Text('So your first day is accurate. Skip any you\'re unsure about.', style: text.bodyMedium),
        const SizedBox(height: AppSpacing.md),
        for (final r in routines)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${r.rule.emoji} ${r.rule.name}', style: text.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final o in options)
                      ChoiceChip(
                        label: Text(o.$1),
                        selected: _lastDoneDaysAgo[r.rule.id] == o.$2,
                        onSelected: (sel) => setState(() {
                          if (sel) {
                            _lastDoneDaysAgo[r.rule.id] = o.$2;
                          } else {
                            _lastDoneDaysAgo.remove(r.rule.id);
                          }
                        }),
                      ),
                  ],
                ),
              ],
            ),
          ),
        if (routines.isEmpty) Text('Nothing to set up — you\'re ready.', style: text.bodyMedium),
      ],
    );
  }

  // ── page 5: cycle ──
  Widget _cyclePage(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final today = dayOnly(DateTime.now());
    Future<void> pick() async {
      final d = await showDatePicker(
        context: context,
        initialDate: _lastPeriod ?? today,
        firstDate: addDays(today, -365),
        lastDate: today,
        helpText: 'First day of your last period',
      );
      if (d != null) setState(() => _lastPeriod = dayOnly(d));
    }

    return ListView(
      children: [
        Text('Your cycle 🌸', style: text.displayMedium),
        const SizedBox(height: AppSpacing.xs),
        Text('Optional. Private, stored only on this phone. Lets Niva soften plans on period days and estimate the next one.',
            style: text.bodyMedium),
        const SizedBox(height: AppSpacing.lg),
        Text('Last period started', style: text.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.xs, children: [
          ChoiceChip(
              label: const Text('Today'),
              selected: _lastPeriod == today,
              onSelected: (_) => setState(() => _lastPeriod = today)),
          ChoiceChip(
              label: const Text('A week ago'),
              selected: _lastPeriod == addDays(today, -7),
              onSelected: (_) => setState(() => _lastPeriod = addDays(today, -7))),
          ActionChip(
            avatar: const Icon(Icons.calendar_today_outlined, size: 16),
            label: Text(_lastPeriod == null ? 'Pick a date' : DateFormat('MMM d').format(_lastPeriod!)),
            onPressed: pick,
          ),
          if (_lastPeriod != null)
            TextButton(onPressed: () => setState(() => _lastPeriod = null), child: const Text('Clear')),
        ]),
        const SizedBox(height: AppSpacing.lg),
        NumberStepper(
            label: 'Usual cycle',
            value: _cycleLen,
            min: CycleSettings.minCycle,
            max: CycleSettings.maxCycle,
            onChanged: (v) => setState(() => _cycleLen = v)),
        const SizedBox(height: AppSpacing.md),
        NumberStepper(
            label: 'Period lasts',
            value: _periodLen,
            min: CycleSettings.minPeriod,
            max: CycleSettings.maxPeriod,
            onChanged: (v) => setState(() => _periodLen = v)),
        const SizedBox(height: AppSpacing.md),
        FadeSlideIn(
          child: Text('Not sure? Keep the defaults — you can change them any time in Rhythm.', style: text.bodySmall),
        ),
      ],
    );
  }
}

/// Emoji that floats gently — the intro's only decoration.
class _FloatingEmoji extends StatefulWidget {
  const _FloatingEmoji(this.emoji);
  final String emoji;

  @override
  State<_FloatingEmoji> createState() => _FloatingEmojiState();
}

class _FloatingEmojiState extends State<_FloatingEmoji> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))..repeat(reverse: true);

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
      builder: (_, child) => Transform.translate(
        offset: Offset(0, reduce ? 0 : -8 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
      child: Container(
        width: 140,
        height: 140,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [colors.primarySoft, colors.primarySoft.withValues(alpha: 0)]),
        ),
        child: Text(widget.emoji, style: const TextStyle(fontSize: 68)),
      ),
    );
  }
}
