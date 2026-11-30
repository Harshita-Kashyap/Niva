import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/app_info.dart';
import '../core/theme/app_theme.dart';
import '../features/onboarding/onboarding_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import '../core/l10n/app_strings.dart';
import 'lock_gate.dart';
import 'main_shell.dart';
import 'providers.dart';

class NivaApp extends ConsumerStatefulWidget {
  const NivaApp({super.key});

  @override
  ConsumerState<NivaApp> createState() => _NivaAppState();
}

class _NivaAppState extends ConsumerState<NivaApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final i = p.getInt('theme_mode');
      if (i != null && i >= 0 && i < ThemeMode.values.length && mounted) {
        setState(() => _themeMode = ThemeMode.values[i]);
      }
    });
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    SharedPreferences.getInstance().then((p) => p.setInt('theme_mode', mode.index));
  }

  @override
  Widget build(BuildContext context) {
    final init = ref.watch(appInitProvider);
    final lang = ref.watch(settingsProvider.select((s) => s.language));
    Intl.defaultLocale = lang; // dates (weekday names, month names) follow the language

    return MaterialApp(
      locale: Locale(lang),
      supportedLocales: AppStrings.supported,
      localizationsDelegates: const [
        AppStrings.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // Desktop: allow click-and-drag scrolling and trackpad/touch alike.
      scrollBehavior: const _AllDevicesScrollBehavior(),
      // Large system fonts are respected up to 1.4x; beyond that fixed-height
      // widgets (nav bar, chips) would clip.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final dark = Theme.of(context).brightness == Brightness.dark;
        // Status/navigation bars blend into the page instead of showing a hard strip.
        final overlay = SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        );
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          child: MediaQuery(
            data: mq.copyWith(textScaler: mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.4)),
            child: LockGate(child: child ?? const SizedBox.shrink()),
          ),
        );
      },
      home: init.when(
        loading: () => const Scaffold(body: Center(child: Text('◌', style: TextStyle(fontSize: 48)))),
        error: (e, _) => Scaffold(body: Center(child: Text('Could not open your data: $e'))),
        data: (_) => ref.watch(onboardedProvider).when(
              loading: () => const Scaffold(),
              error: (_, __) => MainShell(themeMode: _themeMode, onThemeModeChanged: _setThemeMode),
              data: (done) => done
                  ? MainShell(themeMode: _themeMode, onThemeModeChanged: _setThemeMode)
                  : OnboardingScreen(onDone: () => ref.invalidate(onboardedProvider)),
            ),
      ),
    );
  }
}

class _AllDevicesScrollBehavior extends MaterialScrollBehavior {
  const _AllDevicesScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
