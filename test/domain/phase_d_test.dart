import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niva/core/l10n/app_strings.dart';
import 'package:niva/domain/app_settings.dart';
import 'package:niva/domain/coming_up.dart';
import 'package:niva/domain/cycle_awareness.dart';
import 'package:niva/domain/enums.dart';
import 'package:niva/domain/guided_plan.dart';
import 'package:niva/domain/insights/tag_insights.dart';
import 'package:niva/domain/journal_state.dart';
import 'package:niva/domain/models/completion_record.dart';
import 'package:niva/domain/models/routine_rule.dart';
import 'package:niva/domain/models/routine_with_status.dart';
import 'package:niva/domain/product.dart';
import 'package:niva/domain/scheduler/routine_scheduler.dart';
import 'package:niva/domain/season.dart';
import 'package:niva/shared/widgets/routine_card.dart';

void main() {
  final now = DateTime(2026, 11, 4, 9);

  RoutineWithStatus ev(String id, {String? tiny, FrequencyType type = FrequencyType.daily, bool done = false}) {
    final r = RoutineRule(
      id: id, name: id, category: RoutineCategory.body, frequencyType: type, targetCount: 1, windowDays: type == FrequencyType.daily ? 1 : 7,
      tinyVersion: tiny, emoji: '🌸', createdAt: now, updatedAt: now);
    return RoutineScheduler.evaluate(rule: r, completionDates: done ? [now] : const [], now: now);
  }

  group('JournalState v2', () {
    test('round trip keeps cycle modes, guides, colours and tags', () {
      final s = const JournalState()
          .withCycleMode('wax', CycleMode.pauseOnPeriod)
          .withGuide('mask', const Guide(minutes: 15, steps: ['Cleanse', 'Apply', 'Rinse']))
          .withColor('mask', 0xFF8B6BB1)
          .withCheckIn(now, const CheckIn(mood: 4, energy: 2))
          .withTags(now, ['breakout', 'dry_skin']);
      final back = JournalState.decode(s.encode());
      expect(back.cycleModeOf('wax'), CycleMode.pauseOnPeriod);
      expect(back.cycleModeOf('other'), CycleMode.none);
      expect(back.guides['mask']!.steps, ['Cleanse', 'Apply', 'Rinse']);
      expect(back.guides['mask']!.minutes, 15);
      expect(back.colors['mask'], 0xFF8B6BB1);
      expect(back.checkInFor(now)!.tags, ['breakout', 'dry_skin']);
    });
    test('old v1 blobs (no new fields) still load', () {
      final s = JournalState.decode('{"v":1,"why":{"a":"b"},"intentions":{},"picks":{},"checkIns":{"2026-11-04":{"m":3,"e":2}}}');
      expect(s.why['a'], 'b');
      expect(s.checkInFor(now)!.tags, isEmpty);
      expect(s.guides, isEmpty);
    });
    test('tags need an existing check-in', () {
      expect(const JournalState().withTags(now, ['x']).checkIns, isEmpty);
    });
    test('clearing cycle mode / colour / guide removes the entry', () {
      var s = const JournalState().withCycleMode('a', CycleMode.gentleOnPeriod).withColor('a', 1).withGuide('a', const Guide(minutes: 5, steps: ['x']));
      s = s.withCycleMode('a', CycleMode.none).withColor('a', null).withGuide('a', null);
      expect(s.cycleModes, isEmpty);
      expect(s.colors, isEmpty);
      expect(s.guides, isEmpty);
    });
    test('out-of-range cycle mode index is safe', () {
      final s = JournalState.decode('{"cycleModes":{"a":99}}');
      expect(s.cycleModeOf('a'), CycleMode.gentleOnPeriod);
    });
  });

  group('CycleAwareness', () {
    final journal = const JournalState()
        .withCycleMode('wax', CycleMode.pauseOnPeriod)
        .withCycleMode('run', CycleMode.gentleOnPeriod);
    final items = [ev('wax'), ev('run', tiny: '10 min walk'), ev('read')];

    test('nothing changes when not on your period', () {
      final out = CycleAwareness.apply(items, journal, onPeriodToday: false);
      expect(out.map((r) => r.actionPriority), items.map((r) => r.actionPriority));
    });
    test('pause mode rests the routine on period days', () {
      final out = CycleAwareness.apply(items, journal, onPeriodToday: true);
      final wax = out.firstWhere((r) => r.rule.id == 'wax');
      expect(wax.actionPriority, ActionPriority.later);
      expect(wax.subtitle, CycleAwareness.restingText);
    });
    test('gentle mode keeps it available but suggests the tiny version', () {
      final run = CycleAwareness.apply(items, journal, onPeriodToday: true).firstWhere((r) => r.rule.id == 'run');
      expect(run.actionPriority, isNot(ActionPriority.later));
      expect(run.subtitle, contains('10 min walk'));
    });
    test('unlinked and already-done routines are untouched', () {
      final done = ev('wax', done: true);
      final out = CycleAwareness.apply([done, ev('read')], journal, onPeriodToday: true);
      expect(out[0].subtitle, done.subtitle);
      expect(out[1].subtitle, ev('read').subtitle);
    });
    test('forecast leaves paused routines off predicted period days', () {
      final days = ComingUp.compute(
        [ev('wax'), ev('read')],
        now,
        pausedOnPeriod: {'wax'},
        isPeriodDay: (d) => d.day == 6 || d.day == 7,
      );
      expect(days[2].items.map((r) => r.rule.id), ['read']); // Nov 6
      expect(days[3].items.map((r) => r.rule.id), ['read']); // Nov 7
      expect(days[4].items.map((r) => r.rule.id), containsAll(['wax', 'read']));
    });
  });

  group('GuidedPlan', () {
    const plan = GuidedPlan(steps: ['a', 'b', 'c'], totalSeconds: 90);
    test('steps split the time evenly', () {
      expect(plan.stepSeconds, 30);
      expect(plan.stepIndexAt(0), 0);
      expect(plan.stepIndexAt(29), 0);
      expect(plan.stepIndexAt(30), 1);
      expect(plan.stepIndexAt(89), 2);
      expect(plan.stepIndexAt(500), 2); // never out of range
      expect(plan.stepStart(2), 60);
    });
    test('remaining, progress, finished', () {
      expect(plan.remaining(30), 60);
      expect(plan.remaining(999), 0);
      expect(plan.progress(45), 0.5);
      expect(plan.finished(89), isFalse);
      expect(plan.finished(90), isTrue);
    });
    test('clock format', () {
      expect(GuidedPlan.clock(65), '01:05');
      expect(GuidedPlan.clock(0), '00:00');
    });
    test('fallback and from guide', () {
      final f = GuidedPlan.fromGuide(null, 'Mask');
      expect(f.steps, ['Mask']);
      expect(f.totalSeconds, 300);
      final g = GuidedPlan.fromGuide(const Guide(minutes: 2, steps: []), 'Mask');
      expect(g.steps, ['Mask']);
      expect(g.totalSeconds, 120);
    });
  });

  group('TagInsights', () {
    CompletionRecord done(int day) =>
        CompletionRecord(id: 'c$day', routineId: 'night', completedAt: DateTime(2026, 10, day, 21));
    Map<String, CheckIn> checkIns(Set<int> tagged) => {
          for (var d = 1; d <= 14; d++)
            JournalState.dayKey(DateTime(2026, 10, d)):
                CheckIn(mood: 3, energy: 2, tags: tagged.contains(d) ? ['breakout'] : const []),
        };
    final logs = [for (final d in [1, 2, 3, 4, 5, 11, 12, 13, 14]) done(d)];

    test('finds "more breakouts when skincare was skipped"', () {
      final out = TagInsights.compute(checkIns({8, 9, 10}), logs);
      expect(out, isNotEmpty);
      expect(out.first.tag, 'breakout');
      expect(out.first.routineId, 'night');
      expect(out.first.gap, greaterThan(0.3));
      final text = TagInsights.sentence(out.first, 'Night skincare');
      expect(text, contains('Night skincare'));
      expect(text, contains('not proof'));
    });
    test('no pattern when the tag appears on routine days', () {
      expect(TagInsights.compute(checkIns({2, 6, 12}), logs), isEmpty);
    });
    test('needs enough check-ins and tag days', () {
      final few = {for (var d = 1; d <= 5; d++) JournalState.dayKey(DateTime(2026, 10, d)): const CheckIn(mood: 3, energy: 2, tags: ['breakout'])};
      expect(TagInsights.compute(few, logs), isEmpty);
      expect(TagInsights.compute(checkIns({8, 9}), logs), isEmpty);
    });
    test('labels', () {
      expect(tagLabel('breakout'), contains('Breakout'));
      expect(tagLabel('unknown_tag'), 'unknown_tag');
    });
  });

  group('Product', () {
    test('addMonths clamps to month end', () {
      expect(Product.addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
      expect(Product.addMonths(DateTime(2027, 1, 31), 1), DateTime(2027, 2, 28));
      expect(Product.addMonths(DateTime(2028, 1, 31), 1), DateTime(2028, 2, 29));
      expect(Product.addMonths(DateTime(2026, 11, 15), 3), DateTime(2027, 2, 15));
    });
    test('status over time', () {
      final p = Product(id: 'a', name: 'Serum', openedOn: DateTime(2026, 5, 4), shelfLifeMonths: 6);
      expect(p.expiresOn, DateTime(2026, 11, 4));
      expect(p.status(DateTime(2026, 6, 1)), ProductStatus.ok);
      expect(p.status(DateTime(2026, 10, 20)), ProductStatus.soon);
      expect(p.daysLeft(DateTime(2026, 10, 20)), 15);
      expect(p.status(DateTime(2026, 11, 5)), ProductStatus.expired);
      expect(const Product(id: 'b', name: 'New').status(now), ProductStatus.unopened);
      expect(p.copyWith(finishedOn: now).status(now), ProductStatus.finished);
      expect(Product(id: 'c', name: 'Cream', openedOn: now).status(now), ProductStatus.ok); // no shelf life known
    });
    test('used fraction and cost per use', () {
      final p = Product(id: 'a', name: 'S', openedOn: DateTime(2026, 1, 1), shelfLifeMonths: 4, price: 600);
      expect(p.usedFraction(DateTime(2026, 3, 1)), closeTo(0.49, 0.02)); // 59 of 120 days
      expect(p.usedFraction(DateTime(2027, 1, 1)), 1.0);
      expect(p.costPerUse(30), 20.0);
      expect(p.costPerUse(0), isNull);
      expect(const Product(id: 'x', name: 'x').costPerUse(5), isNull);
    });
    test('state: upsert, remove, expiring soon, serialisation', () {
      final a = Product(id: 'a', name: 'A', openedOn: DateTime(2026, 5, 4), shelfLifeMonths: 6);
      final b = const Product(id: 'b', name: 'B');
      var s = const ProductsState().upsert(a).upsert(b);
      expect(s.items.length, 2);
      s = s.upsert(a.copyWith(name: 'A2'));
      expect(s.items.length, 2);
      expect(s.items.first.name, 'A2');
      expect(s.expiringSoon(DateTime(2026, 10, 25)).map((p) => p.id), ['a']);
      final back = ProductsState.decode(s.encode());
      expect(back.items.first.name, 'A2');
      expect(back.items.first.expiresOn, DateTime(2026, 11, 4));
      expect(s.remove('a').items.single.id, 'b');
    });
    test('corrupt data never throws', () {
      expect(ProductsState.decode('garbage').items, isEmpty);
      expect(ProductsState.decode(null).items, isEmpty);
    });
  });

  group('Season', () {
    test('months map to India-friendly seasons', () {
      expect(seasonOf(DateTime(2026, 4, 10)), Season.summer);
      expect(seasonOf(DateTime(2026, 7, 10)), Season.monsoon);
      expect(seasonOf(DateTime(2026, 10, 31)), Season.autumn);
      expect(seasonOf(DateTime(2026, 11, 4)), Season.autumn);
      expect(seasonOf(DateTime(2026, 12, 25)), Season.winter);
      expect(seasonOf(DateTime(2026, 2, 1)), Season.winter);
    });
    test('growth stages are the same thresholds in every season', () {
      for (final s in Season.values) {
        expect(s.stages.length, 4);
        expect(stageEmoji(s, 0), s.stages[0]);
        expect(stageEmoji(s, 3), s.stages[1]);
        expect(stageEmoji(s, 6), s.stages[2]);
        expect(stageEmoji(s, 10), s.stages[3]);
        expect(s.label, isNotEmpty);
        expect(s.particle, isNotEmpty);
      }
    });
  });

  group('AppStrings', () {
    test('every key has English and Hindi text', () {
      final en = AppStrings(const Locale('en')), hi = AppStrings(const Locale('hi'));
      for (final k in AppStrings.keys) {
        expect(en.get(k).trim(), isNotEmpty, reason: k);
        expect(hi.get(k).trim(), isNotEmpty, reason: k);
      }
    });
    test('Hindi differs from English for navigation', () {
      final hi = AppStrings(const Locale('hi'));
      expect(hi.get('nav_home'), 'होम');
      expect(hi.get('right_now'), isNot('Right now'));
    });
    test('unknown key falls back to the key', () {
      expect(AppStrings(const Locale('en')).get('nope'), 'nope');
    });
    test('settings language', () {
      expect(const AppSettings().language, 'en');
      expect(const AppSettings().copyWith(language: 'hi').language, 'hi');
    });
  });

  test('colour override helper', () {
    expect(colorOverrideFor({'a': 0xFF112233}, 'a'), const Color(0xFF112233));
    expect(colorOverrideFor({'a': 1}, 'b'), isNull);
  });
}
