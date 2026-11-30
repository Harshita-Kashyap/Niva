import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niva/core/l10n/app_strings.dart';
import 'package:niva/core/theme/app_colors.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/guided_plan.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';
import 'package:niva/features/care/guided_session_screen.dart';
import 'package:niva/shared/widgets/garden_view.dart';
import 'package:niva/shared/widgets/routine_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget host(Widget child, {Locale locale = const Locale('en')}) =>
    ProviderScope(
      child: MaterialApp(
        locale: locale, // was hardcoded to 'hi', so the parameter was ignored
        supportedLocales: AppStrings.supported,
        localizationsDelegates: const [
          AppStrings.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          extensions: const [AppColors.light],
        ),
        home: child,
      ),
    );

void main() {
  final now = DateTime.now();
  final rule = RoutineRule(
    id: 'mask',
    name: 'Face mask',
    category: RoutineCategory.skin,
    frequencyType: FrequencyType.daily,
    targetCount: 1,
    windowDays: 1,
    emoji: '🧖',
    createdAt: now,
    updatedAt: now,
  );
  final item = RoutineScheduler.evaluate(
    rule: rule,
    completionDates: const [],
    now: now,
  );

  group('GuidedSessionScreen', () {
    const plan = GuidedPlan(
      steps: ['Cleanse', 'Apply mask', 'Rinse'],
      totalSeconds: 3,
    );

    testWidgets('start, advance through the steps, finish', (t) async {
      SharedPreferences.setMockInitialValues({});
      await t.pumpWidget(host(GuidedSessionScreen(item: item, plan: plan)));
      expect(find.text('Cleanse'), findsOneWidget);
      expect(find.text('00:03'), findsOneWidget);
      expect(find.text('STEP 1 OF 3'), findsOneWidget);

      await t.tap(find.text('Start'));
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Apply mask'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);

      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Log it as done'), findsOneWidget);
      expect(find.text('Close without logging'), findsOneWidget);
    });

    testWidgets('pause stops the clock; next step jumps ahead', (t) async {
      SharedPreferences.setMockInitialValues({});
      await t.pumpWidget(
        host(
          GuidedSessionScreen(
            item: item,
            plan: const GuidedPlan(steps: ['a', 'b', 'c'], totalSeconds: 90),
          ),
        ),
      );
      await t.tap(find.text('Start'));
      await t.pump(const Duration(seconds: 2));
      await t.tap(find.text('Pause'));
      await t.pump();
      expect(find.text('01:28'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      expect(find.text('01:28'), findsOneWidget); // paused: no change
      await t.tap(find.text('Next step'));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('STEP 2 OF 3'), findsOneWidget);
      expect(find.text('01:00'), findsOneWidget);
    });
  });

  testWidgets('RoutineCard accepts a colour override', (t) async {
    await t.pumpWidget(
      host(
        Scaffold(
          body: Center(
            child: RoutineCard(
              item: item,
              onToggle: () {},
              accentOverride: Colors.teal,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Face mask'), findsOneWidget);
  });

  testWidgets('Hindi locale translates via context.tr', (t) async {
    late String text;
    Widget probe() => Builder(
          builder: (c) {
            text = c.tr('nav_home');
            return const SizedBox();
          },
        );

    await t.pumpWidget(host(probe(), locale: const Locale('hi')));
    await t.pumpAndSettle(); // let the async localization delegate load
    expect(text, 'होम');

    await t.pumpWidget(host(probe(), locale: const Locale('en')));
    await t.pumpAndSettle();
    expect(text, 'Home');
  });

  testWidgets('GardenView shows the season banner and renders with no data', (
    t,
  ) async {
    await t.pumpWidget(
      host(
        Scaffold(
          body: SingleChildScrollView(
            child: GardenView(completions: const [], routines: [item]),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('garden is resting'), findsOneWidget);
    expect(find.byType(GardenView), findsOneWidget);
    await t.pumpWidget(host(const SizedBox())); // dispose repeating controller
  });
}