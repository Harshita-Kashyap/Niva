import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niva/app/lock_gate.dart';
import 'package:niva/app/providers.dart';
import 'package:niva/core/security/authenticator.dart';
import 'package:niva/core/theme/app_colors.dart';
import 'package:niva/domain/coming_up.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';
import 'package:niva/features/home/coming_up_strip.dart';
import 'package:niva/features/profile/calm_controls.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuth implements Authenticator {
  FakeAuth(this.results);
  final List<AuthResult> results;
  int calls = 0;
  @override
  Future<AuthResult> authenticate(String reason) async => results[calls++ < results.length ? calls - 1 : results.length - 1];
}

Widget host(Widget child, {List<Override> overrides = const []}) => ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true, extensions: const [AppColors.light]),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

void main() {
  testWidgets('ComingUpStrip shows 7 days and opens a day sheet', (t) async {
    final now = DateTime.now();
    final rule = RoutineRule(
      id: 'a', name: 'Sunscreen', category: RoutineCategory.skin, frequencyType: FrequencyType.daily,
      targetCount: 1, windowDays: 1, emoji: '🧴', createdAt: now, updatedAt: now);
    final item = RoutineScheduler.evaluate(rule: rule, completionDates: const [], now: now);
    final days = ComingUp.compute([item], now);
    await t.pumpWidget(host(ComingUpStrip(days: days)));
    expect(find.byType(InkWell), findsNWidgets(7));
    await t.tap(find.byType(InkWell).first);
    await t.pumpAndSettle();
    expect(find.text('Sunscreen'), findsOneWidget);
  });

  group('LockGate', () {
    testWidgets('lock off: app is shown immediately', (t) async {
      SharedPreferences.setMockInitialValues({});
      await t.pumpWidget(host(const SizedBox.shrink(), overrides: [authenticatorProvider.overrideWithValue(FakeAuth([AuthResult.success]))]));
      await t.pumpWidget(ProviderScope(
        overrides: [authenticatorProvider.overrideWithValue(FakeAuth([AuthResult.success]))],
        child: MaterialApp(
          theme: ThemeData(extensions: const [AppColors.light]),
          home: const LockGate(child: Text('secret home')),
        ),
      ));
      await t.pumpAndSettle();
      expect(find.text('secret home'), findsOneWidget);
      expect(find.text('Niva is locked'), findsNothing);
    });

    testWidgets('lock on: first attempt fails, retry succeeds, home revealed', (t) async {
      SharedPreferences.setMockInitialValues({'app_lock': true});
      final auth = FakeAuth([AuthResult.failed, AuthResult.success]);
      await t.pumpWidget(ProviderScope(
        overrides: [authenticatorProvider.overrideWithValue(auth)],
        child: MaterialApp(
          theme: ThemeData(extensions: const [AppColors.light]),
          home: const LockGate(child: Text('secret home')),
        ),
      ));
      await t.pumpAndSettle();
      expect(find.text('Niva is locked'), findsOneWidget);
      expect(find.textContaining('didn\'t work'), findsOneWidget);
      await t.tap(find.text('Unlock'));
      await t.pumpAndSettle();
      expect(find.text('Niva is locked'), findsNothing);
      expect(auth.calls, 2);
    });

    testWidgets('device auth unavailable: offers a way out so nobody is locked out', (t) async {
      SharedPreferences.setMockInitialValues({'app_lock': true});
      await t.pumpWidget(ProviderScope(
        overrides: [authenticatorProvider.overrideWithValue(FakeAuth([AuthResult.unavailable]))],
        child: MaterialApp(
          theme: ThemeData(extensions: const [AppColors.light]),
          home: const LockGate(child: Text('secret home')),
        ),
      ));
      await t.pumpAndSettle();
      expect(find.text('Turn off app lock'), findsOneWidget);
      await t.tap(find.text('Turn off app lock'));
      await t.pumpAndSettle();
      expect(find.text('Niva is locked'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('app_lock'), isFalse);
    });
  });

  group('CalmControls', () {
    testWidgets('quiet hours switch persists and reveals the time rows', (t) async {
      SharedPreferences.setMockInitialValues({});
      late ProviderContainer c;
      await t.pumpWidget(host(Builder(builder: (ctx) {
        c = ProviderScope.containerOf(ctx);
        return const CalmControls();
      })));
      await t.pumpAndSettle();
      expect(find.text('From'), findsNothing);
      await t.tap(find.text('Quiet hours'));
      await t.pumpAndSettle();
      expect(c.read(settingsProvider).quietEnabled, isTrue);
      expect(find.text('From'), findsOneWidget);
      expect((await SharedPreferences.getInstance()).getBool('quiet_on'), isTrue);
    });

    testWidgets('gentle day toggles for today', (t) async {
      SharedPreferences.setMockInitialValues({});
      late ProviderContainer c;
      await t.pumpWidget(host(Builder(builder: (ctx) {
        c = ProviderScope.containerOf(ctx);
        return const CalmControls();
      })));
      await t.pumpAndSettle();
      await t.tap(find.text('Gentle day'));
      await t.pumpAndSettle();
      expect(c.read(settingsProvider).gentleToday(DateTime.now()), isTrue);
    });

    testWidgets('app lock refuses to turn on if device auth fails', (t) async {
      SharedPreferences.setMockInitialValues({});
      late ProviderContainer c;
      await t.pumpWidget(host(
        Builder(builder: (ctx) {
          c = ProviderScope.containerOf(ctx);
          return const CalmControls();
        }),
        overrides: [authenticatorProvider.overrideWithValue(FakeAuth([AuthResult.unavailable]))],
      ));
      await t.pumpAndSettle();
      await t.tap(find.text('App lock'));
      await t.pumpAndSettle();
      expect(c.read(settingsProvider).lockEnabled, isFalse);
    });

    testWidgets('app lock turns on after a successful confirmation', (t) async {
      SharedPreferences.setMockInitialValues({});
      late ProviderContainer c;
      await t.pumpWidget(host(
        Builder(builder: (ctx) {
          c = ProviderScope.containerOf(ctx);
          return const CalmControls();
        }),
        overrides: [authenticatorProvider.overrideWithValue(FakeAuth([AuthResult.success]))],
      ));
      await t.pumpAndSettle();
      await t.tap(find.text('App lock'));
      await t.pumpAndSettle();
      expect(c.read(settingsProvider).lockEnabled, isTrue);
    });
  });
}
