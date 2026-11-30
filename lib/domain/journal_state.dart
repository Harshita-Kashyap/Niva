import 'dart:convert';
import '../core/utils/dates.dart';

/// How the day felt. mood 1 (rough) … 5 (great); energy 1 (low) … 3 (high).
/// [tags] are optional skin/hair/body notes ("breakout", "frizzy", …).
class CheckIn {
  const CheckIn({required this.mood, required this.energy, this.tags = const []});
  final int mood;
  final int energy;
  final List<String> tags;

  CheckIn copyWith({int? mood, int? energy, List<String>? tags}) =>
      CheckIn(mood: mood ?? this.mood, energy: energy ?? this.energy, tags: tags ?? this.tags);

  Map<String, dynamic> toJson() => {'m': mood, 'e': energy, if (tags.isNotEmpty) 't': tags};
  factory CheckIn.fromJson(Map<String, dynamic> j) => CheckIn(
        mood: (j['m'] as num).toInt().clamp(1, 5),
        energy: (j['e'] as num).toInt().clamp(1, 3),
        tags: [for (final t in (j['t'] as List? ?? const [])) t as String],
      );
}

/// How a routine reacts to your period.
enum CycleMode { none, pauseOnPeriod, gentleOnPeriod }

/// Optional step-by-step guide + timer for "Do it with me".
class Guide {
  const Guide({required this.minutes, required this.steps});
  final int minutes; // total time, 1..120
  final List<String> steps;

  Map<String, dynamic> toJson() => {'min': minutes, 'steps': steps};
  factory Guide.fromJson(Map<String, dynamic> j) => Guide(
        minutes: (j['min'] as num).toInt().clamp(1, 120),
        steps: [for (final s in (j['steps'] as List? ?? const [])) s as String],
      );
}

/// Everything personal that is *not* a routine rule: why-notes, weekly
/// intentions, today's picks, evening check-ins, cycle links, guides and
/// colour overrides. Immutable, JSON-able, backward compatible.
class JournalState {
  const JournalState({
    this.why = const {},
    this.intentions = const {},
    this.picks = const {},
    this.checkIns = const {},
    this.cycleModes = const {},
    this.guides = const {},
    this.colors = const {},
  });

  final Map<String, String> why; // routineId -> text
  final Map<String, List<String>> intentions; // weekKey -> routineIds (max 3)
  final Map<String, List<String>> picks; // dayKey -> routineIds (max 3)
  final Map<String, CheckIn> checkIns; // dayKey -> check-in
  final Map<String, int> cycleModes; // routineId -> CycleMode index
  final Map<String, Guide> guides; // routineId -> guide
  final Map<String, int> colors; // routineId -> ARGB colour override

  static const maxFocus = 3;

  /// "2026-11-05"
  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Key of the Monday that starts the week containing [d].
  static String weekKey(DateTime d) => dayKey(addDays(dayOnly(d), -(d.weekday - 1)));

  List<String> intentionsFor(DateTime d) => intentions[weekKey(d)] ?? const [];
  List<String> picksFor(DateTime d) => picks[dayKey(d)] ?? const [];
  CheckIn? checkInFor(DateTime d) => checkIns[dayKey(d)];
  CycleMode cycleModeOf(String routineId) {
    final i = cycleModes[routineId] ?? 0;
    return CycleMode.values[i.clamp(0, CycleMode.values.length - 1)];
  }

  JournalState withWhy(String routineId, String text) {
    final m = {...why};
    final t = text.trim();
    if (t.isEmpty) {
      m.remove(routineId);
    } else {
      m[routineId] = t;
    }
    return _copy(why: m);
  }

  JournalState withIntentions(DateTime d, List<String> ids) =>
      _copy(intentions: {...intentions, weekKey(d): ids.take(maxFocus).toList()});

  JournalState withPicks(DateTime d, List<String> ids) =>
      _copy(picks: {...picks, dayKey(d): ids.take(maxFocus).toList()});

  JournalState withCheckIn(DateTime d, CheckIn c) => _copy(checkIns: {...checkIns, dayKey(d): c});

  /// Updates tags on an existing check-in (tags need a mood + energy first).
  JournalState withTags(DateTime d, List<String> tags) {
    final c = checkInFor(d);
    return c == null ? this : withCheckIn(d, c.copyWith(tags: tags));
  }

  JournalState withCycleMode(String routineId, CycleMode mode) {
    final m = {...cycleModes};
    if (mode == CycleMode.none) {
      m.remove(routineId);
    } else {
      m[routineId] = mode.index;
    }
    return _copy(cycleModes: m);
  }

  JournalState withGuide(String routineId, Guide? guide) {
    final m = {...guides};
    if (guide == null || guide.steps.isEmpty && guide.minutes <= 0) {
      m.remove(routineId);
    } else {
      m[routineId] = guide;
    }
    return _copy(guides: m);
  }

  JournalState withColor(String routineId, int? argb) {
    final m = {...colors};
    if (argb == null) {
      m.remove(routineId);
    } else {
      m[routineId] = argb;
    }
    return _copy(colors: m);
  }

  /// Drops old picks/intentions/check-ins so the blob stays small.
  JournalState pruned(DateTime now) {
    final cutoff = dayKey(addDays(dayOnly(now), -400));
    final pickCutoff = dayKey(addDays(dayOnly(now), -14));
    return _copy(
      intentions: {for (final e in intentions.entries) if (e.key.compareTo(cutoff) >= 0) e.key: e.value},
      picks: {for (final e in picks.entries) if (e.key.compareTo(pickCutoff) >= 0) e.key: e.value},
      checkIns: {for (final e in checkIns.entries) if (e.key.compareTo(cutoff) >= 0) e.key: e.value},
    );
  }

  JournalState _copy({
    Map<String, String>? why,
    Map<String, List<String>>? intentions,
    Map<String, List<String>>? picks,
    Map<String, CheckIn>? checkIns,
    Map<String, int>? cycleModes,
    Map<String, Guide>? guides,
    Map<String, int>? colors,
  }) =>
      JournalState(
        why: why ?? this.why,
        intentions: intentions ?? this.intentions,
        picks: picks ?? this.picks,
        checkIns: checkIns ?? this.checkIns,
        cycleModes: cycleModes ?? this.cycleModes,
        guides: guides ?? this.guides,
        colors: colors ?? this.colors,
      );

  String encode() => jsonEncode({
        'v': 2,
        'why': why,
        'intentions': intentions,
        'picks': picks,
        'checkIns': {for (final e in checkIns.entries) e.key: e.value.toJson()},
        'cycleModes': cycleModes,
        'guides': {for (final e in guides.entries) e.key: e.value.toJson()},
        'colors': colors,
      });

  /// Never throws: corrupt or unknown data simply yields an empty journal.
  static JournalState decode(String? raw) {
    if (raw == null || raw.isEmpty) return const JournalState();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      Map<String, List<String>> lists(dynamic m) => {
            for (final e in (m as Map? ?? {}).entries)
              e.key as String: [for (final x in (e.value as List)) x as String],
          };
      Map<String, int> ints(dynamic m) =>
          {for (final e in (m as Map? ?? {}).entries) e.key as String: (e.value as num).toInt()};
      return JournalState(
        why: {for (final e in (j['why'] as Map? ?? {}).entries) e.key as String: e.value as String},
        intentions: lists(j['intentions']),
        picks: lists(j['picks']),
        checkIns: {
          for (final e in (j['checkIns'] as Map? ?? {}).entries)
            e.key as String: CheckIn.fromJson((e.value as Map).cast<String, dynamic>()),
        },
        cycleModes: ints(j['cycleModes']),
        guides: {
          for (final e in (j['guides'] as Map? ?? {}).entries)
            e.key as String: Guide.fromJson((e.value as Map).cast<String, dynamic>()),
        },
        colors: ints(j['colors']),
      );
    } catch (_) {
      return const JournalState();
    }
  }
}
