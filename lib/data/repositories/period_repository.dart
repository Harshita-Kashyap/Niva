import 'package:drift/drift.dart';
import '../../core/utils/id.dart';
import '../../domain/models/period_entry.dart';
import '../local/app_database.dart';

class PeriodRepository {
  PeriodRepository(this._db);
  final AppDatabase _db;

  PeriodEntryModel _fromRow(PeriodEntryRow row) => PeriodEntryModel(
        id: row.id,
        startDate: row.startDate,
        endDate: row.endDate,
        notes: row.notes,
      );

  /// Sorted ascending by start date — CycleCalculator expects that order.
  Stream<List<PeriodEntryModel>> watchAll() {
    return (_db.select(_db.periodEntries)
          ..orderBy([(t) => OrderingTerm(expression: t.startDate)]))
        .watch()
        .map((rows) => rows.map(_fromRow).toList());
  }

  Future<void> addPeriod({required DateTime startDate, DateTime? endDate, String? notes}) {
    return _db.into(_db.periodEntries).insert(
          PeriodEntriesCompanion.insert(
            id: newId('period'),
            startDate: startDate,
            endDate: Value(endDate),
            notes: Value(notes),
          ),
        );
  }

  /// [clearEnd] sets the end date back to null (period in progress).
  Future<void> updatePeriod(String id,
      {DateTime? startDate, DateTime? endDate, String? notes, bool clearEnd = false}) {
    return (_db.update(_db.periodEntries)..where((t) => t.id.equals(id))).write(
      PeriodEntriesCompanion(
        startDate: startDate != null ? Value(startDate) : const Value.absent(),
        endDate: clearEnd ? const Value(null) : (endDate != null ? Value(endDate) : const Value.absent()),
        notes: notes != null ? Value(notes) : const Value.absent(),
      ),
    );
  }

  Future<void> deletePeriod(String id) {
    return (_db.delete(_db.periodEntries)..where((t) => t.id.equals(id))).go();
  }
}
