import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niva/core/theme/app_colors.dart';
import 'package:niva/core/theme/app_shadows.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/models/routine_with_status.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';
import 'package:niva/shared/widgets/animated_count.dart';
import 'package:niva/shared/widgets/empty_state.dart';
import 'package:niva/shared/widgets/routine_card.dart';
import 'package:niva/shared/widgets/skeleton.dart';

Widget host(Widget child, {Brightness b = Brightness.light}) => MaterialApp(
  theme: ThemeData(
    useMaterial3: true,
    brightness: b,
    extensions: [b == Brightness.light ? AppColors.light : AppColors.dark],
  ),
  home: Scaffold(body: Center(child: child)),
);

RoutineWithStatus item({bool done = false}) {
  final now = DateTime.now();
  final rule = RoutineRule(
    id: 'r1',
    name: 'Hair mask',
    category: RoutineCategory.hair,
    frequencyType: FrequencyType.daily,
    targetCount: 1,
    windowDays: 1,
    emoji: '🌿',
    createdAt: now,
    updatedAt: now,
  );
  return RoutineScheduler.evaluate(
    rule: rule,
    completionDates: done ? [now] : const [],
    now: now,
  );
}

void main() {
  testWidgets('AnimatedCount rolls to the value and to a new one', (t) async {
    var v = 5;
    await t.pumpWidget(
      host(
        StatefulBuilder(
          builder: (c, set) => Column(
            children: [
              AnimatedCount(value: v),
              TextButton(
                onPressed: () => set(() => v = 8),
                child: const Text('go'),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);
    await t.tap(find.text('go'));
    await t.pumpAndSettle();
    expect(find.text('8'), findsOneWidget);
  });

  testWidgets('Skeletons render and animate without errors', (t) async {
    await t.pumpWidget(
      host(const SizedBox(height: 600, width: 400, child: HomeSkeleton())),
    );
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(SkeletonBox), findsWidgets);
    await t.pumpWidget(
      host(const SizedBox()),
    ); // disposes the repeating controllers
  });

  testWidgets('EmptyState shows copy and fires the action', (t) async {
    var tapped = 0;
    await t.pumpWidget(
      host(
        EmptyState(
          emoji: '🌿',
          title: 'Nothing here yet',
          message: 'Add one',
          actionLabel: 'Add routine',
          onAction: () => tapped++,
        ),
      ),
    );
    await t.pump();
    expect(find.text('Nothing here yet'), findsOneWidget);
    await t.tap(find.text('Add routine'));
    expect(tapped, 1);
    await t.pumpWidget(host(const SizedBox()));
  });

  group('RoutineCard swipe', () {
    testWidgets('swipe right marks done and the card springs back', (t) async {
      var done = 0, snooze = 0;
      await t.pumpWidget(
        host(
          RoutineCard(
            item: item(),
            onToggle: () => done++,
            onSnooze: () => snooze++,
          ),
        ),
      );
      await t.drag(find.byType(Dismissible), const Offset(600, 0));
      await t.pumpAndSettle();
      expect(done, 1);
      expect(snooze, 0);
      expect(find.text('Hair mask'), findsOneWidget); // never removed
    });

    testWidgets('swipe left snoozes', (t) async {
      var done = 0, snooze = 0;
      await t.pumpWidget(
        host(
          RoutineCard(
            item: item(),
            onToggle: () => done++,
            onSnooze: () => snooze++,
          ),
        ),
      );
      await t.drag(find.byType(Dismissible), const Offset(-600, 0));
      await t.pumpAndSettle();
      expect(snooze, 1);
      expect(done, 0);
    });

    testWidgets(
      'a completed card can be un-done by swiping right but not snoozed',
      (t) async {
        var done = 0, snooze = 0;
        await t.pumpWidget(
          host(
            RoutineCard(
              item: item(done: true),
              onToggle: () => done++,
              onSnooze: () => snooze++,
            ),
          ),
        );
        await t.drag(find.byType(Dismissible), const Offset(-600, 0));
        await t.pumpAndSettle();
        expect(snooze, 0);
        await t.drag(find.byType(Dismissible), const Offset(600, 0));
        await t.pumpAndSettle();
        expect(done, 1);
      },
    );

    testWidgets('renders in dark mode too', (t) async {
      await t.pumpWidget(
        host(
          RoutineCard(item: item(), onToggle: () {}),
          b: Brightness.dark,
        ),
      );
      expect(find.text('Hair mask'), findsOneWidget);
    });
  });

  testWidgets('AppShadows: shadow in light, hairline in dark', (t) async {
    late BuildContext light, dark;

    await t.pumpWidget(
      host(
        Builder(
          builder: (c) {
            light = c;
            return const SizedBox();
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(AppShadows.soft(light), isNotEmpty);
    expect(AppShadows.hairline(light, Colors.grey), isNull);

    // Tear the light tree down so the dark one is built from scratch.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      host(
        Builder(
          builder: (c) {
            dark = c;
            return const SizedBox();
          },
        ),
        b: Brightness.dark,
      ),
    );
    await t.pumpAndSettle();
    expect(AppShadows.soft(dark), isEmpty);
    expect(AppShadows.hairline(dark, Colors.grey), isNotNull);
  });
}
