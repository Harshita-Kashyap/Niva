import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niva/app/providers.dart';
import 'package:niva/features/home/home_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:niva/core/theme/app_colors.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/models/routine_with_status.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';
import 'package:niva/shared/widgets/animated_entrance.dart';
import 'package:niva/shared/widgets/number_stepper.dart';
import 'package:niva/shared/widgets/routine_card.dart';

/// Plain theme (no GoogleFonts => no network in tests) + our colour extension.
Widget host(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true, extensions: const [AppColors.light]),
      home: Scaffold(body: Center(child: child)),
    );

RoutineWithStatus makeItem({bool done = false}) {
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
  return RoutineScheduler.evaluate(rule: rule, completionDates: done ? [now] : const [], now: now);
}

void main() {
  testWidgets('RoutineCard shows name + subtitle and toggles via check', (t) async {
    var toggled = 0, opened = 0;
    await t.pumpWidget(host(RoutineCard(item: makeItem(), onToggle: () => toggled++, onMore: () => opened++)));
    expect(find.text('Hair mask'), findsOneWidget);
    expect(find.text("Today's opportunity"), findsOneWidget);

    await t.tap(find.byType(InkResponse)); // the 48dp check target
    await t.pump();
    expect(toggled, 1);
    expect(opened, 0);

    await t.tap(find.text('Hair mask'));
    await t.pump();
    expect(opened, 1);
  });

  testWidgets('RoutineCard completed state offers Undo semantics', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(host(RoutineCard(item: makeItem(done: true), onToggle: () {})));
    expect(find.bySemanticsLabel(RegExp('Undo Hair mask')), findsOneWidget);
    handle.dispose();
    expect(find.text('Done today ✓'), findsOneWidget);
  });

  testWidgets('check target is at least 48x48', (t) async {
    await t.pumpWidget(host(RoutineCard(item: makeItem(), onToggle: () {})));
    final size = t.getSize(find.byType(InkResponse).first);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('FadeSlideIn ends fully visible', (t) async {
    await t.pumpWidget(host(const FadeSlideIn(index: 3, child: Text('hi'))));
    await t.pumpAndSettle();
    final o = t.widget<Opacity>(find.ancestor(of: find.text('hi'), matching: find.byType(Opacity)).first);
    expect(o.opacity, 1);
  });

  testWidgets('NumberStepper respects min/max and reports changes', (t) async {
    var v = 5;
    await t.pumpWidget(host(StatefulBuilder(
      builder: (c, set) => NumberStepper(label: 'Period', value: v, min: 4, max: 6, onChanged: (n) => set(() => v = n)),
    )));
    await t.tap(find.byIcon(Icons.add));
    await t.pumpAndSettle();
    expect(v, 6);
    expect(t.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add)).onPressed, isNull); // at max
    await t.tap(find.byIcon(Icons.remove));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.remove));
    await t.pumpAndSettle();
    expect(v, 4);
  });

  testWidgets('CheckInCard saves after mood + energy and shows thanks', (t) async {
    SharedPreferences.setMockInitialValues({});
    late ProviderContainer container;
    await t.pumpWidget(ProviderScope(
      child: Builder(builder: (context) {
        container = ProviderScope.containerOf(context);
        return host(const CheckInCard());
      }),
    ));
    expect(find.text('How was today?'), findsOneWidget);
    await t.tap(find.text('🙂'));
    await t.pump();
    expect(find.text('How was today?'), findsOneWidget); // energy still missing
    await t.tap(find.textContaining('Okay'));
    await t.pumpAndSettle();
    expect(find.textContaining('Checked in'), findsOneWidget);
    final saved = container.read(journalProvider).checkInFor(DateTime.now())!;
    expect(saved.mood, 4);
    expect(saved.energy, 2);
  });
}
