import 'dart:async';
import 'package:drift/drift.dart';
import '../../core/utils/dates.dart';
import '../../core/utils/id.dart';
import '../../domain/enums.dart';
import '../../domain/models/completion_record.dart';
import '../../domain/models/routine_rule.dart';
import '../../domain/models/routine_with_status.dart';
import '../../domain/scheduler/routine_scheduler.dart';
import '../local/app_database.dart';
import '../seed/seed_data.dart';

class RoutineRepository {
  RoutineRepository(this._db);
  final AppDatabase _db;

  RoutineRule _ruleFromRow(RoutineRow row) => RoutineRule(
        id: row.id,
        name: row.name,
        category: row.category,
        frequencyType: row.frequencyType,
        targetCount: row.targetCount,
        windowDays: row.windowDays,
        carryOver: row.carryOver,
        minimumGapDays: row.minimumGapDays,
        priority: row.priority,
        preferredTime: row.preferredTime,
        enabled: row.enabled,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        emoji: row.emoji,
        tinyVersion: row.tinyVersion,
      );

  /// Seeds a starter set of routines the first time the app runs on a
  /// device. Safe to call every launch — it's a no-op once any routine
  /// exists.
  Future<void> seedIfEmpty() async {
    final existing = await _db.select(_db.routines).get();
    if (existing.isNotEmpty) return;
    await _db.transaction(() async {
      for (final rule in buildSeedRoutines()) {
        await addRoutine(rule);
      }
    });
  }

  /// Snoozes whose "back on" date has passed are dead weight — drop them.
  Future<void> purgeStaleOverrides() {
    final today = dayOnly(DateTime.now());
    return (_db.delete(_db.scheduleOverrides)..where((o) => o.newDate.isSmallerThanValue(today))).go();
  }

  Future<void> addRoutine(RoutineRule rule) {
    return _db.into(_db.routines).insert(
          RoutinesCompanion.insert(
            id: rule.id,
            name: rule.name,
            category: rule.category,
            frequencyType: rule.frequencyType,
            targetCount: Value(rule.targetCount),
            windowDays: Value(rule.windowDays),
            carryOver: Value(rule.carryOver),
            minimumGapDays: Value(rule.minimumGapDays),
            priority: rule.priority,
            preferredTime: Value(rule.preferredTime),
            emoji: Value(rule.emoji),
            tinyVersion: Value(rule.tinyVersion),
            enabled: Value(rule.enabled),
            createdAt: rule.createdAt,
            updatedAt: rule.updatedAt,
          ),
        );
  }

  Future<void> updateRoutine(RoutineRule rule) {
    return (_db.update(_db.routines)..where((r) => r.id.equals(rule.id))).write(
      RoutinesCompanion(
        name: Value(rule.name),
        category: Value(rule.category),
        frequencyType: Value(rule.frequencyType),
        targetCount: Value(rule.targetCount),
        windowDays: Value(rule.windowDays),
        priority: Value(rule.priority),
        minimumGapDays: Value(rule.minimumGapDays),
        tinyVersion: Value(rule.tinyVersion),
        emoji: Value(rule.emoji),
        preferredTime: Value(rule.preferredTime),
        carryOver: Value(rule.carryOver),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> setEnabled(String routineId, bool enabled) {
    return (_db.update(_db.routines)..where((r) => r.id.equals(routineId))).write(
      RoutinesCompanion(enabled: Value(enabled), updatedAt: Value(DateTime.now())),
    );
  }

  Future<void> deleteRoutine(String routineId) async {
    await (_db.delete(_db.completions)..where((t) => t.routineId.equals(routineId))).go();
    await (_db.delete(_db.routineSkips)..where((t) => t.routineId.equals(routineId))).go();
    await (_db.delete(_db.scheduleOverrides)..where((t) => t.routineId.equals(routineId))).go();
    await (_db.delete(_db.routineDependencies)
          ..where((t) => t.parentRoutineId.equals(routineId) | t.childRoutineId.equals(routineId)))
        .go();
    await (_db.delete(_db.routines)..where((r) => r.id.equals(routineId))).go();
  }

  /// Records "I did this now". Uses `normal` completion type — the
  /// minimum/partial/manual distinction is exposed once the UI grows a
  /// richer completion sheet.
  /// Logs a completion. [on] lets the user backfill a past day; a past day
  /// is stored at noon so it can never straddle midnight in any time zone.
  Future<void> recordCompletion(String routineId,
      {CompletionType type = CompletionType.normal, DateTime? on}) {
    final now = DateTime.now();
    final at = (on == null || isSameDay(on, now)) ? now : DateTime(on.year, on.month, on.day, 12);
    return _db.into(_db.completions).insert(
          CompletionsCompanion.insert(
            id: newId('completion'),
            routineId: routineId,
            completedAt: at,
            type: type,
          ),
        );
  }

  Future<void> removeCompletionsOn(String routineId, DateTime day) async {
    final start = dayOnly(day);
    final end = addDays(start, 1);
    await (_db.delete(_db.completions)
          ..where((c) =>
              c.routineId.equals(routineId) &
              c.completedAt.isBiggerOrEqualValue(start) &
              c.completedAt.isSmallerThanValue(end)))
        .go();
  }

  Future<void> removeTodaysCompletion(String routineId) =>
      removeCompletionsOn(routineId, DateTime.now());

  Future<String> skipRoutine(String routineId, {String? reason, DateTime? date}) async {
    final id = newId('skip');
    await _db.into(_db.routineSkips).insert(
          RoutineSkipsCompanion.insert(
            id: id,
            routineId: routineId,
            date: date ?? DateTime.now(),
            reason: Value(reason),
          ),
        );
    return id;
  }

  Future<void> undoSkip(String skipId) =>
      (_db.delete(_db.routineSkips)..where((t) => t.id.equals(skipId))).go();

  /// Removes any skip recorded for today (used by "Undo skip" in the sheet).
  Future<void> clearTodaysSkips(String routineId) async {
    final start = dayOnly(DateTime.now());
    await (_db.delete(_db.routineSkips)
          ..where((t) =>
              t.routineId.equals(routineId) &
              t.date.isBiggerOrEqualValue(start) &
              t.date.isSmallerThanValue(addDays(start, 1))))
        .go();
  }

  List<RoutineWithStatus> _evaluateAll(
    List<RoutineRow> routineRows,
    List<CompletionRow> completionRows,
    List<RoutineSkipRow> skipRows,
    List<RoutineDependencyRow> depRows,
    List<ScheduleOverrideRow> overrideRows,
  ) {
    final done = <String, List<DateTime>>{};
    for (final c in completionRows) {
      done.putIfAbsent(c.routineId, () => []).add(c.completedAt);
    }
    final skips = <String, List<DateTime>>{};
    for (final k in skipRows) {
      skips.putIfAbsent(k.routineId, () => []).add(k.date);
    }
    final now = DateTime.now();
    final byId = <String, RoutineWithStatus>{
      for (final row in routineRows)
        row.id: RoutineScheduler.evaluate(
          rule: _ruleFromRow(row),
          completionDates: done[row.id] ?? const [],
          skipDates: skips[row.id] ?? const [],
          now: now,
        ),
    };

    // Dependencies: a child follows its parent. Once the parent is done
    // today the child becomes NOW; a hard child waits until then.
    for (final dep in depRows) {
      final parent = byId[dep.parentRoutineId];
      final child = byId[dep.childRoutineId];
      if (parent == null || child == null || child.completedToday) continue;
      if (parent.completedToday) {
        byId[child.rule.id] = child.copyWith(
            actionPriority: ActionPriority.now, subtitle: 'Follows ${parent.rule.name}');
      } else if (dep.dependencyType == DependencyType.hard) {
        byId[child.rule.id] = child.copyWith(
            actionPriority: ActionPriority.optional, subtitle: 'After ${parent.rule.name}');
      }
    }

    // "Remind me tomorrow": push a routine out of NOW/SOON until its date.
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final today = DateTime(now.year, now.month, now.day);
    for (final o in overrideRows) {
      final item = byId[o.routineId];
      if (item == null || item.completedToday) continue;
      final until = DateTime(o.newDate.year, o.newDate.month, o.newDate.day);
      if (until.isAfter(today)) {
        byId[item.rule.id] = item.copyWith(
            actionPriority: ActionPriority.later,
            subtitle: 'Back on ${days[until.weekday - 1]}',
            snoozedUntil: until);
      }
    }

    final result = byId.values.toList();
    // Most urgent first, then alphabetical — Care lists read like a to-do list.
    result.sort((a, b) {
      final c = a.actionPriority.index.compareTo(b.actionPriority.index);
      return c != 0 ? c : a.rule.name.toLowerCase().compareTo(b.rule.name.toLowerCase());
    });
    return result;
  }

  /// Replaces any previous snooze so they never accumulate.
  Future<void> snoozeUntilTomorrow(String routineId) async {
    final now = DateTime.now();
    await cancelSnooze(routineId);
    await _db.into(_db.scheduleOverrides).insert(
          ScheduleOverridesCompanion.insert(
            id: newId('override'),
            routineId: routineId,
            originalDate: now,
            newDate: addDays(now, 1),
            createdAt: now,
          ),
        );
  }

  Future<void> cancelSnooze(String routineId) =>
      (_db.delete(_db.scheduleOverrides)..where((o) => o.routineId.equals(routineId))).go();

  Future<void> addDependency({required String parentId, required String childId}) {
    return _db.into(_db.routineDependencies).insert(
          RoutineDependenciesCompanion.insert(
            id: newId('dep'),
            parentRoutineId: parentId,
            childRoutineId: childId,
            dependencyType: DependencyType.hard,
            trigger: 'completed',
            requirement: 'hard',
          ),
        );
  }

  Stream<List<CompletionRecord>> watchCompletions() {
    return _db.select(_db.completions).watch().map((rows) => rows
        .map((r) => CompletionRecord(
            id: r.id, routineId: r.routineId, completedAt: r.completedAt, type: r.type, notes: r.notes))
        .toList());
  }

  /// Live stream of every routine, re-evaluated whenever routines,
  /// completions, skips or dependencies change.
  /// Re-evaluates when any table changes. Bursts of changes (e.g. seeding)
  /// are coalesced into one emit, and only the last ~13 months of history is
  /// read — enough for every window the scheduler supports.
  Stream<List<RoutineWithStatus>> watchAllWithStatus() {
    late final StreamController<List<RoutineWithStatus>> controller;
    final subs = <StreamSubscription<dynamic>>[];
    Timer? debounce;
    Future<void> emit() async {
      final cutoff = addDays(DateTime.now(), -400);
      final r = await _db.select(_db.routines).get();
      final c = await (_db.select(_db.completions)
            ..where((t) => t.completedAt.isBiggerOrEqualValue(cutoff)))
          .get();
      final k = await _db.select(_db.routineSkips).get();
      final d = await _db.select(_db.routineDependencies).get();
      final o = await _db.select(_db.scheduleOverrides).get();
      if (!controller.isClosed) controller.add(_evaluateAll(r, c, k, d, o));
    }

    void schedule() {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 40), emit);
    }

    controller = StreamController<List<RoutineWithStatus>>.broadcast(
      onListen: () {
        emit();
        subs.addAll([
          _db.select(_db.routines).watch().listen((_) => schedule()),
          _db.select(_db.completions).watch().listen((_) => schedule()),
          _db.select(_db.routineSkips).watch().listen((_) => schedule()),
          _db.select(_db.routineDependencies).watch().listen((_) => schedule()),
          _db.select(_db.scheduleOverrides).watch().listen((_) => schedule()),
        ]);
      },
      onCancel: () {
        debounce?.cancel();
        for (final s in subs) {
          s.cancel();
        }
        subs.clear();
      },
    );
    return controller.stream;
  }
}
