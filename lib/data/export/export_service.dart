import 'dart:convert';
import 'package:drift/drift.dart';
import '../../core/utils/id.dart';
import '../../domain/enums.dart';
import '../local/app_database.dart';

/// Plain-JSON snapshot of everything the person has recorded.
/// [extras] carries non-database data (settings, journal) so one file restores everything.
Future<String> buildExportJson(AppDatabase db, {Map<String, dynamic> extras = const {}}) async {
  final routines = await db.select(db.routines).get();
  final completions = await db.select(db.completions).get();
  final skips = await db.select(db.routineSkips).get();
  final periods = await db.select(db.periodEntries).get();
  final map = {
    'app': 'Niva',
    'version': 2,
    'extras': extras,
    'exportedAt': DateTime.now().toIso8601String(),
    'routines': [
      for (final r in routines)
        {
          'id': r.id,
          'name': r.name,
          'category': r.category.name,
          'frequencyType': r.frequencyType.name,
          'targetCount': r.targetCount,
          'windowDays': r.windowDays,
          'priority': r.priority.name,
          'enabled': r.enabled,
          'emoji': r.emoji,
          'tinyVersion': r.tinyVersion,
          'preferredTime': r.preferredTime,
          'minimumGapDays': r.minimumGapDays,
          'carryOver': r.carryOver,
        }
    ],
    'completions': [
      for (final c in completions)
        {
          'routineId': c.routineId,
          'completedAt': c.completedAt.toIso8601String(),
          'type': c.type.name,
        }
    ],
    'skips': [
      for (final k in skips) {'routineId': k.routineId, 'date': k.date.toIso8601String()}
    ],
    'periods': [
      for (final p in periods)
        {
          'startDate': p.startDate.toIso8601String(),
          'endDate': p.endDate?.toIso8601String(),
        }
    ],
  };
  return const JsonEncoder.withIndent('  ').convert(map);
}

T _byName<T extends Enum>(List<T> values, Object? name) =>
    values.firstWhere((e) => e.name == name, orElse: () => values.first);

/// Restores a backup produced by [buildExportJson]. Safe to run repeatedly:
/// existing routines, completions and periods are skipped, never duplicated.
/// Returns how many new items were added.
Future<int> importFromJson(AppDatabase db, String source) async => (await importWithExtras(db, source)).added;

class ImportResult {
  const ImportResult(this.added, this.extras);
  final int added;

  /// Non-database data stored in the backup (settings, journal), to be applied by the caller.
  final Map<String, dynamic> extras;
}

Future<ImportResult> importWithExtras(AppDatabase db, String source) async {
  final data = jsonDecode(source);
  if (data is! Map || (data['app'] != 'Niva' && data['app'] != 'Ritua')) {
    throw const FormatException('That is not a valid backup');
  }
  final now = DateTime.now();
  var added = 0;

  for (final r in (data['routines'] as List? ?? const [])) {
    final id = r['id'] as String;
    final exists = await (db.select(db.routines)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (exists != null) continue;
    await db.into(db.routines).insert(RoutinesCompanion.insert(
          id: id,
          name: r['name'] as String,
          category: _byName(RoutineCategory.values, r['category']),
          frequencyType: _byName(FrequencyType.values, r['frequencyType']),
          targetCount: Value((r['targetCount'] as int?) ?? 1),
          windowDays: Value((r['windowDays'] as int?) ?? 1),
          priority: _byName(RoutinePriority.values, r['priority']),
          emoji: Value((r['emoji'] as String?) ?? '🌿'),
          tinyVersion: Value(r['tinyVersion'] as String?),
          preferredTime: Value(r['preferredTime'] as String?),
          minimumGapDays: Value(r['minimumGapDays'] as int?),
          carryOver: Value((r['carryOver'] as bool?) ?? false),
          enabled: Value((r['enabled'] as bool?) ?? true),
          createdAt: now,
          updatedAt: now,
        ));
    added++;
  }

  final routineIds = (await db.select(db.routines).get()).map((r) => r.id).toSet();
  final seen = (await db.select(db.completions).get())
      .map((c) => '${c.routineId}|${c.completedAt.toIso8601String()}')
      .toSet();
  for (final c in (data['completions'] as List? ?? const [])) {
    final rid = c['routineId'] as String;
    final at = DateTime.parse(c['completedAt'] as String);
    if (!routineIds.contains(rid) || !seen.add('$rid|${at.toIso8601String()}')) continue;
    await db.into(db.completions).insert(CompletionsCompanion.insert(
          id: newId('completion'),
          routineId: rid,
          completedAt: at,
          type: _byName(CompletionType.values, c['type']),
        ));
    added++;
  }

  final seenStarts = (await db.select(db.periodEntries).get())
      .map((p) => p.startDate.toIso8601String())
      .toSet();
  for (final p in (data['periods'] as List? ?? const [])) {
    final start = DateTime.parse(p['startDate'] as String);
    if (!seenStarts.add(start.toIso8601String())) continue;
    final end = p['endDate'] as String?;
    await db.into(db.periodEntries).insert(PeriodEntriesCompanion.insert(
          id: newId('period'),
          startDate: start,
          endDate: Value(end == null ? null : DateTime.parse(end)),
        ));
    added++;
  }
  final extras = data['extras'];
  return ImportResult(added, extras is Map ? extras.cast<String, dynamic>() : const {});
}
