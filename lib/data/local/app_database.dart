import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../../domain/enums.dart';

part 'app_database.g.dart';

/// Stores a Dart enum as its `.name` string. Keeps enums as the single
/// source of truth in domain/enums.dart rather than duplicating int codes.
class EnumConverter<T extends Enum> extends TypeConverter<T, String> {
  const EnumConverter(this.values);
  final List<T> values;

  @override
  T fromSql(String fromDb) => values.firstWhere((e) => e.name == fromDb, orElse: () => values.first);

  @override
  String toSql(T value) => value.name;
}

@DataClassName('RoutineRow')
class Routines extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get category => text().map(const EnumConverter(RoutineCategory.values))();
  TextColumn get frequencyType => text().map(const EnumConverter(FrequencyType.values))();
  IntColumn get targetCount => integer().withDefault(const Constant(1))();
  IntColumn get windowDays => integer().withDefault(const Constant(1))();
  BoolColumn get carryOver => boolean().withDefault(const Constant(false))();
  IntColumn get minimumGapDays => integer().nullable()();
  TextColumn get priority => text().map(const EnumConverter(RoutinePriority.values))();
  TextColumn get preferredTime => text().nullable()();
  TextColumn get emoji => text().withDefault(const Constant('🌿'))();
  TextColumn get tinyVersion => text().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CompletionRow')
class Completions extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().references(Routines, #id)();
  DateTimeColumn get completedAt => dateTime()();
  TextColumn get type => text().map(const EnumConverter(CompletionType.values))();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RoutineSkipRow')
class RoutineSkips extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().references(Routines, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get reason => text().nullable()(); // optional — you don't owe your app an explanation

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ScheduleOverrideRow')
class ScheduleOverrides extends Table {
  TextColumn get id => text()();
  TextColumn get routineId => text().references(Routines, #id)();
  DateTimeColumn get originalDate => dateTime()();
  DateTimeColumn get newDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RoutineDependencyRow')
class RoutineDependencies extends Table {
  TextColumn get id => text()();
  TextColumn get parentRoutineId => text().references(Routines, #id)();
  TextColumn get childRoutineId => text().references(Routines, #id)();
  TextColumn get dependencyType => text().map(const EnumConverter(DependencyType.values))();
  TextColumn get trigger => text()();
  TextColumn get requirement => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PeriodEntryRow')
class PeriodEntries extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get notes => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Routines,
  Completions,
  RoutineSkips,
  ScheduleOverrides,
  RoutineDependencies,
  PeriodEntries,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For tests: pass `NativeDatabase.memory()`.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        // Plain SQL (no codegen needed): speeds up "history of routine X".
        beforeOpen: (details) async {
          await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_completions_routine_time ON completions (routine_id, completed_at)');
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.addColumn(routines, routines.tinyVersion);
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'niva.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
