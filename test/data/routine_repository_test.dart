import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niva/data/local/app_database.dart';
import 'package:niva/data/repositories/routine_repository.dart';
import 'package:niva/domain/enums.dart';

void main() {
  late AppDatabase db;
  late RoutineRepository repo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = RoutineRepository(db);
    await repo.seedIfEmpty();
  });
  tearDown(() => db.close());

  Future<List<dynamic>> all() => repo.watchAllWithStatus().first;

  test('seeds once (idempotent)', () async {
    final n = (await all()).length;
    await repo.seedIfEmpty();
    expect((await all()).length, n);
    expect(n, greaterThan(0));
  });

  test('complete then undo round-trips', () async {
    final id = (await all()).first.rule.id as String;
    await repo.recordCompletion(id);
    expect((await all()).firstWhere((r) => r.rule.id == id).completedToday, isTrue);
    await repo.removeTodaysCompletion(id);
    expect((await all()).firstWhere((r) => r.rule.id == id).completedToday, isFalse);
  });

  test('pause hides from due, resume restores', () async {
    final id = (await all()).first.rule.id as String;
    await repo.setEnabled(id, false);
    expect((await all()).firstWhere((r) => r.rule.id == id).status, RoutineStatus.paused);
    await repo.setEnabled(id, true);
    expect((await all()).firstWhere((r) => r.rule.id == id).status, isNot(RoutineStatus.paused));
  });

  test('delete removes routine and its history', () async {
    final id = (await all()).first.rule.id as String;
    await repo.recordCompletion(id);
    await repo.deleteRoutine(id);
    expect((await all()).any((r) => r.rule.id == id), isFalse);
    expect((await db.select(db.completions).get()).any((c) => c.routineId == id), isFalse);
  });

  test('snooze defers action to LATER', () async {
    final id = (await all()).first.rule.id as String;
    await repo.snoozeUntilTomorrow(id);
    expect((await all()).firstWhere((r) => r.rule.id == id).actionPriority, ActionPriority.later);
  });

  group('backfill, undo, cleanup', () {
    test('backfilled completion counts as last-done, not as done today', () async {
      final id = (await all()).firstWhere((r) => r.rule.name == 'Shampoo').rule.id as String;
      final twoDaysAgo = DateTime.now().subtract(const Duration(days: 2));
      await repo.recordCompletion(id, on: twoDaysAgo);
      final item = (await all()).firstWhere((r) => r.rule.id == id);
      expect(item.completedToday, isFalse);
      expect(item.neverDone, isFalse);
      expect(item.subtitle, contains('2 days ago'));
    });

    test('removeCompletionsOn only removes that day', () async {
      final id = (await all()).first.rule.id as String;
      final y = DateTime.now().subtract(const Duration(days: 1));
      await repo.recordCompletion(id, on: y);
      await repo.recordCompletion(id);
      await repo.removeCompletionsOn(id, y);
      final rows = (await db.select(db.completions).get()).where((c) => c.routineId == id);
      expect(rows.length, 1);
    });

    test('skip then undo restores the routine', () async {
      final id = (await all()).firstWhere((r) => r.rule.frequencyType == FrequencyType.daily).rule.id as String;
      final skipId = await repo.skipRoutine(id);
      expect((await all()).firstWhere((r) => r.rule.id == id).status, RoutineStatus.skipped);
      await repo.undoSkip(skipId);
      expect((await all()).firstWhere((r) => r.rule.id == id).status, RoutineStatus.due);
    });

    test('clearTodaysSkips removes skip', () async {
      final id = (await all()).firstWhere((r) => r.rule.frequencyType == FrequencyType.daily).rule.id as String;
      await repo.skipRoutine(id);
      await repo.clearTodaysSkips(id);
      expect((await all()).firstWhere((r) => r.rule.id == id).status, isNot(RoutineStatus.skipped));
    });

    test('snoozing twice keeps a single override; cancel clears it', () async {
      final id = (await all()).first.rule.id as String;
      await repo.snoozeUntilTomorrow(id);
      await repo.snoozeUntilTomorrow(id);
      expect((await db.select(db.scheduleOverrides).get()).where((o) => o.routineId == id).length, 1);
      expect((await all()).firstWhere((r) => r.rule.id == id).snoozedUntil, isNotNull);
      await repo.cancelSnooze(id);
      expect((await all()).firstWhere((r) => r.rule.id == id).snoozedUntil, isNull);
    });

    test('purgeStaleOverrides drops expired snoozes only', () async {
      final id = (await all()).first.rule.id as String;
      final now = DateTime.now();
      await db.into(db.scheduleOverrides).insert(ScheduleOverridesCompanion.insert(
          id: 'old', routineId: id, originalDate: now, newDate: now.subtract(const Duration(days: 3)), createdAt: now));
      await repo.snoozeUntilTomorrow(id); // cancels 'old' too, so re-add an expired one for a second routine
      final other = (await all()).last.rule.id as String;
      await db.into(db.scheduleOverrides).insert(ScheduleOverridesCompanion.insert(
          id: 'old2', routineId: other, originalDate: now, newDate: now.subtract(const Duration(days: 3)), createdAt: now));
      await repo.purgeStaleOverrides();
      final left = await db.select(db.scheduleOverrides).get();
      expect(left.any((o) => o.id == 'old2'), isFalse);
      expect(left.any((o) => o.routineId == id), isTrue);
    });

    test('updateRoutine persists preferredTime', () async {
      final item = (await all()).first;
      await repo.updateRoutine(item.rule.copyWith(preferredTime: '07:30'));
      expect((await all()).firstWhere((r) => r.rule.id == item.rule.id).rule.preferredTime, '07:30');
    });

    test('list is ordered most urgent first', () async {
      final list = await all();
      final idx = list.map((r) => (r.actionPriority as ActionPriority).index).toList();
      expect(idx, [...idx]..sort());
    });
  });
}
