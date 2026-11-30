import '../../core/utils/dates.dart';
import '../journal_state.dart';
import '../models/completion_record.dart';

/// Skin / hair / body notes you can add to the evening check-in.
const checkInTags = [
  ('breakout', '🔴 Breakout'),
  ('dry_skin', '🏜️ Dry skin'),
  ('glowing', '✨ Glowing skin'),
  ('oily_hair', '💧 Oily hair'),
  ('frizzy', '🌀 Frizzy hair'),
  ('great_hair', '💇 Great hair'),
  ('bloated', '🎈 Bloated'),
  ('cramps', '🌊 Cramps'),
];

String tagLabel(String id) => checkInTags.firstWhere((t) => t.$1 == id, orElse: () => (id, id)).$2;

class TagPattern {
  const TagPattern({
    required this.tag,
    required this.routineId,
    required this.withRoutine,
    required this.withRoutineDays,
    required this.without,
    required this.withoutDays,
  });
  final String tag;
  final String routineId;

  /// Days with the tag where the routine HAD been done in the previous 2 days / total such days.
  final int withRoutine, withRoutineDays;
  final int without, withoutDays;

  double get rateWith => withRoutineDays == 0 ? 0 : withRoutine / withRoutineDays;
  double get rateWithout => withoutDays == 0 ? 0 : without / withoutDays;
  double get gap => rateWithout - rateWith; // positive = tag is more common when routine skipped
}

/// Looks for "this note shows up more when I skipped X in the last 2 days".
/// Correlation only — the wording always says so.
class TagInsights {
  TagInsights._();

  static List<TagPattern> compute(
    Map<String, CheckIn> checkIns,
    List<CompletionRecord> completions, {
    int minCheckIns = 10,
    int minTagDays = 3,
    double minGap = 0.3,
  }) {
    if (checkIns.length < minCheckIns) return const [];
    final done = <String, Set<String>>{}; // routineId -> dayKeys done
    for (final c in completions) {
      (done[c.routineId] ??= {}).add(JournalState.dayKey(dayOnly(c.completedAt)));
    }
    final tags = <String>{for (final c in checkIns.values) ...c.tags};
    final out = <TagPattern>[];
    for (final tag in tags) {
      final tagDays = [for (final e in checkIns.entries) if (e.value.tags.contains(tag)) e.key];
      if (tagDays.length < minTagDays) continue;
      final otherDays = [for (final e in checkIns.entries) if (!e.value.tags.contains(tag)) e.key];
      for (final entry in done.entries) {
        bool doneRecently(String dayKey) {
          final d = DateTime.parse(dayKey);
          return [0, 1, 2].any((n) => entry.value.contains(JournalState.dayKey(addDays(d, -n))));
        }

        // How often is the tag present when the routine was / wasn't done recently?
        final tagWith = tagDays.where(doneRecently).length;
        final otherWith = otherDays.where(doneRecently).length;
        final withRoutineDays = tagWith + otherWith;
        final withoutDays = checkIns.length - withRoutineDays;
        if (withRoutineDays < 3 || withoutDays < 3) continue;
        final p = TagPattern(
          tag: tag,
          routineId: entry.key,
          withRoutine: tagWith,
          withRoutineDays: withRoutineDays,
          without: tagDays.length - tagWith,
          withoutDays: withoutDays,
        );
        if (p.gap >= minGap) out.add(p);
      }
    }
    out.sort((a, b) => b.gap.compareTo(a.gap));
    return out;
  }

  static String sentence(TagPattern p, String routineName) {
    final pct = (p.rateWithout * 100).round();
    final pctWith = (p.rateWith * 100).round();
    return '${tagLabel(p.tag).replaceAll(RegExp(r'^[^A-Za-z]+'), '')} showed up on $pct% of days when '
        '$routineName had been skipped for 3 days, vs $pctWith% when you\'d done it. '
        'A pattern, not proof.';
  }
}
