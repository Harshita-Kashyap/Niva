import 'package:flutter_test/flutter_test.dart';
import 'package:niva/domain/insights/checkin_insights.dart';
import 'package:niva/domain/insights/timing_insights.dart';
import 'package:niva/domain/insights/weekly_recap.dart';
import 'package:niva/domain/journal_state.dart';
import 'package:niva/domain/models/completion_record.dart';

CompletionRecord c(String routine, DateTime at) =>
    CompletionRecord(id: '${routine}_$at', routineId: routine, completedAt: at);

void main() {
  // Wed 4 Nov 2026
  final now = DateTime(2026, 11, 4, 20);

  group('JournalState', () {
    test('week key is the Monday', () {
      expect(JournalState.weekKey(DateTime(2026, 11, 4)), '2026-11-02');
      expect(JournalState.weekKey(DateTime(2026, 11, 2)), '2026-11-02');
      expect(JournalState.weekKey(DateTime(2026, 11, 8)), '2026-11-02'); // Sunday
      expect(JournalState.weekKey(DateTime(2026, 11, 9)), '2026-11-09');
    });
    test('intentions and picks are capped at 3', () {
      final s = const JournalState()
          .withIntentions(now, ['a', 'b', 'c', 'd'])
          .withPicks(now, ['1', '2', '3', '4', '5']);
      expect(s.intentionsFor(now), ['a', 'b', 'c']);
      expect(s.picksFor(now), ['1', '2', '3']);
    });
    test('intentions persist across the week, picks only for their day', () {
      final s = const JournalState().withIntentions(now, ['a']).withPicks(now, ['x']);
      expect(s.intentionsFor(DateTime(2026, 11, 8)), ['a']);
      expect(s.intentionsFor(DateTime(2026, 11, 9)), isEmpty);
      expect(s.picksFor(DateTime(2026, 11, 5)), isEmpty);
    });
    test('why: set, trim, clear', () {
      var s = const JournalState().withWhy('r', '  stronger hair ');
      expect(s.why['r'], 'stronger hair');
      s = s.withWhy('r', '   ');
      expect(s.why.containsKey('r'), isFalse);
    });
    test('encode/decode round trip', () {
      final s = const JournalState()
          .withWhy('r', 'why')
          .withIntentions(now, ['a', 'b'])
          .withPicks(now, ['a'])
          .withCheckIn(now, const CheckIn(mood: 4, energy: 2));
      final back = JournalState.decode(s.encode());
      expect(back.why['r'], 'why');
      expect(back.intentionsFor(now), ['a', 'b']);
      expect(back.picksFor(now), ['a']);
      expect(back.checkInFor(now)!.mood, 4);
      expect(back.checkInFor(now)!.energy, 2);
    });
    test('corrupt or empty data never throws', () {
      expect(JournalState.decode('not json').checkIns, isEmpty);
      expect(JournalState.decode(null).why, isEmpty);
      expect(JournalState.decode('{"checkIns": 5}').checkIns, isEmpty);
    });
    test('check-in values are clamped on load', () {
      final s = JournalState.decode('{"checkIns":{"2026-11-04":{"m":99,"e":-4}}}');
      expect(s.checkInFor(now)!.mood, 5);
      expect(s.checkInFor(now)!.energy, 1);
    });
    test('pruning drops stale picks but keeps recent check-ins', () {
      final old = DateTime(2026, 9, 1);
      final s = const JournalState()
          .withPicks(old, ['x'])
          .withPicks(now, ['y'])
          .withCheckIn(old, const CheckIn(mood: 3, energy: 2))
          .pruned(now);
      expect(s.picksFor(old), isEmpty);
      expect(s.picksFor(now), ['y']);
      expect(s.checkInFor(old), isNotNull);
    });
  });

  group('TimingInsights', () {
    DateTime at(int day, int h, int m) => DateTime(2026, 10, day, h, m);
    test('clustered evening logs -> rounded median', () {
      final logs = [at(1, 21, 5), at(2, 21, 20), at(3, 20, 50), at(4, 21, 10), at(5, 21, 40), at(6, 21, 0)];
      expect(TimingInsights.suggestedTime(logs), '21:15');
    });
    test('too few samples -> null', () {
      expect(TimingInsights.suggestedTime([at(1, 9, 0), at(2, 9, 0)]), isNull);
    });
    test('scattered times -> null', () {
      final logs = [at(1, 7, 0), at(2, 13, 0), at(3, 19, 0), at(4, 8, 0), at(5, 22, 0), at(6, 15, 0)];
      expect(TimingInsights.suggestedTime(logs), isNull);
    });
    test('back-filled entries (exactly 12:00:00) are ignored', () {
      final logs = [for (var d = 1; d <= 8; d++) at(d, 12, 0)];
      expect(TimingInsights.suggestedTime(logs), isNull);
    });
  });

  group('WeeklyRecap', () {
    test('counts this week vs last, active days, top routine, focus', () {
      final logs = [
        c('a', DateTime(2026, 11, 4, 9)),
        c('a', DateTime(2026, 11, 3, 9)),
        c('b', DateTime(2026, 11, 3, 18)),
        c('a', DateTime(2026, 10, 30, 9)),
        c('z', DateTime(2026, 10, 25, 9)), // previous week
      ];
      final r = WeeklyRecap.compute(logs, now, intentionIds: ['a', 'q']);
      expect(r.total, 4);
      expect(r.lastWeekTotal, 1);
      expect(r.activeDays, 3);
      expect(r.topRoutineId, 'a');
      expect(r.intentionsTouched, 1);
      expect(r.intentionsTotal, 2);
      expect(r.headline(), contains('more than last week'));
    });
    test('quiet week is kind, not scolding', () {
      final r = WeeklyRecap.compute([], now);
      expect(r.total, 0);
      expect(r.headline(), contains('waiting'));
    });
  });

  group('Mood vs care', () {
    Map<String, CheckIn> days(List<int> moods) => {
          for (var i = 0; i < moods.length; i++)
            JournalState.dayKey(DateTime(2026, 10, 1 + i)): CheckIn(mood: moods[i], energy: 2),
        };
    test('needs enough check-ins', () {
      expect(CheckInInsights.moodVsCare(days([3, 4, 5]), []), isNull);
    });
    test('better mood on high-care days is reported', () {
      final moods = [2, 5, 2, 5, 2, 5, 2, 5];
      final logs = <CompletionRecord>[];
      for (var i = 0; i < moods.length; i++) {
        final n = moods[i] == 5 ? 4 : 1;
        for (var k = 0; k < n; k++) {
          logs.add(c('r$k', DateTime(2026, 10, 1 + i, 9 + k)));
        }
      }
      final m = CheckInInsights.moodVsCare(days(moods), logs)!;
      expect(m.diff, greaterThan(0.4));
      expect(m.sentence(), contains('better'));
    });
    test('identical care every day -> null (no comparison possible)', () {
      final logs = [for (var i = 0; i < 8; i++) c('a', DateTime(2026, 10, 1 + i, 9))];
      expect(CheckInInsights.moodVsCare(days([3, 3, 4, 4, 3, 3, 4, 4]), logs), isNull);
    });
  });
}
