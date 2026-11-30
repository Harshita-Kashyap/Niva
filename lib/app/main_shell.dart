import 'dart:ui' show ImageFilter;

import '../core/l10n/app_strings.dart';
import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_shadows.dart';
import '../core/theme/app_spacing.dart';
import '../features/care/care_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/what_should_i_do_sheet.dart';
import '../features/insights/insights_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/rhythm/rhythm_screen.dart';
import 'providers.dart';
import 'reminder_sync.dart';
import 'widget_sync.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> with SingleTickerProviderStateMixin {
  int _index = 0;

  /// Width at which we switch from a bottom bar to a side rail (tablets,
  /// foldables, landscape phones).
  static const _wide = 720.0;
  static const _maxContent = 680.0;

  static const _navKeys = ['nav_home', 'nav_care', 'nav_rhythm', 'nav_insights', 'nav_me'];

  static const _destinations = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.spa_outlined, Icons.spa, 'Care'),
    (Icons.favorite_border, Icons.favorite, 'Rhythm'),
    (Icons.insights_outlined, Icons.insights, 'Insights'),
    (Icons.person_outline, Icons.person, 'Me'),
  ];

  late final AnimationController _swap =
      AnimationController(vsync: this, duration: AppMotion.standard)..value = 1;
  late final Animation<double> _fade = CurvedAnimation(parent: _swap, curve: Curves.easeOutCubic);

  // A getter (not a field) so Profile always sees the current theme mode.
  List<Widget> get _screens => [
        const HomeScreen(),
        const CareScreen(),
        const RhythmScreen(),
        const InsightsScreen(),
        ProfileScreen(themeMode: widget.themeMode, onThemeModeChanged: widget.onThemeModeChanged),
      ];

  @override
  void dispose() {
    _swap.dispose();
    super.dispose();
  }

  void _select(int i) {
    if (i == _index) return;
    HapticFeedback.selectionClick();
    setState(() => _index = i);
    _swap.forward(from: 0);
  }

  /// Keeps notifications and the home-screen widget in step with the data.
  Future<void> _syncReminders() async {
    final routines = ref.read(todayRoutinesProvider).value ?? const [];
    final settings = ref.read(settingsProvider);
    await syncReminders(routines: routines, settings: settings);
    await syncWidget(routines: routines, settings: settings);
  }

  /// Material "fade through": outgoing content fades, incoming fades + scales in.
  /// State of every tab is kept (IndexedStack) — only the visual swap animates.
  Widget _body() => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContent),
          child: FadeThroughTransition(
            animation: _fade,
            secondaryAnimation: kAlwaysDismissedAnimation,
            fillColor: Colors.transparent,
            child: IndexedStack(index: _index, children: _screens),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    ref.listen(todayRoutinesProvider, (_, next) {
      if (next.value != null) _syncReminders();
    });
    // Quiet hours / vacation / private-notification changes re-plan too.
    ref.listen(settingsProvider, (_, __) => _syncReminders());
    final colors = AppColors.of(context);
    final wide = MediaQuery.of(context).size.width >= _wide;

    final fab = _index == 0
        ? null // Home already shows its own "What should I do?" trigger.
        : FloatingActionButton.extended(
            onPressed: () => showWhatShouldIDoSheet(context),
            backgroundColor: colors.primary,
            foregroundColor: Colors.white,
            icon: const Text('✦', style: TextStyle(color: Colors.white)),
            label: const Text('What now?'),
          );

    if (wide) {
      return Scaffold(
        floatingActionButton: fab,
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: _select,
                labelType: NavigationRailLabelType.all,
                backgroundColor: Colors.transparent,
                indicatorColor: colors.primary.withValues(alpha: 0.18),
                destinations: [
                  for (final e in _destinations.indexed)
                    NavigationRailDestination(icon: Icon(e.$2.$1), selectedIcon: Icon(e.$2.$2), label: Text(context.tr(_navKeys[e.$1]))),
                ],
              ),
              Expanded(child: _body()),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: _body(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: fab,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContent),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: AppShadows.lifted(context),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  // Glass only here (one small, static surface) so scrolling stays smooth.
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                    child: Container(
                      height: 68,
                      decoration: BoxDecoration(
                        color: colors.surfaceRaised.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: colors.divider.withValues(alpha: 0.7)),
                      ),
                      child: LayoutBuilder(builder: (context, box) {
                        final w = box.maxWidth / _destinations.length;
                        const pillW = 64.0;
                        return Stack(
                          children: [
                            // Sliding indicator that glides between tabs
                            AnimatedPositioned(
                              duration: AppMotion.standard,
                              curve: AppMotion.emphasized,
                              left: _index * w + (w - pillW) / 2,
                              top: 9,
                              width: pillW,
                              height: 32,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.primarySoft,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                for (var i = 0; i < _destinations.length; i++)
                                  Expanded(
                                    child: _NavItem(
                                      icon: _destinations[i].$1,
                                      selectedIcon: _destinations[i].$2,
                                      label: context.tr(_navKeys[i]),
                                      selected: i == _index,
                                      color: colors.primary,
                                      idle: colors.textSecondary,
                                      onTap: () => _select(i),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.color,
    required this.idle,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final Color color;
  final Color idle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 32,
              child: Center(
                child: AnimatedScale(
                  duration: AppMotion.standard,
                  curve: AppMotion.playful,
                  scale: selected ? 1.12 : 1,
                  child: Icon(selected ? selectedIcon : icon, size: 24, color: selected ? color : idle),
                ),
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 16,
              child: AnimatedDefaultTextStyle(
                duration: AppMotion.quick,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? color : idle,
                ),
                child: Text(label, maxLines: 1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
