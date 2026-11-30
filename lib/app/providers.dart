import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/dates.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local/app_database.dart';
import '../data/repositories/period_repository.dart';
import '../data/repositories/routine_repository.dart';
import '../domain/app_settings.dart';
import '../domain/cycle_awareness.dart';
import '../domain/journal_state.dart';
import '../domain/models/completion_record.dart';
import '../domain/product.dart';
import '../domain/models/cycle_settings.dart';
import '../domain/models/period_entry.dart';
import '../domain/models/routine_with_status.dart';
import '../domain/scheduler/cycle_calculator.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final routineRepositoryProvider = Provider<RoutineRepository>((ref) {
  return RoutineRepository(ref.watch(databaseProvider));
});

final periodRepositoryProvider = Provider<PeriodRepository>((ref) {
  return PeriodRepository(ref.watch(databaseProvider));
});

/// Runs once at startup: seeds default routines if the database is empty.
/// The UI gates on this before showing the shell.
final appInitProvider = FutureProvider<void>((ref) async {
  final repo = ref.watch(routineRepositoryProvider);
  await repo.seedIfEmpty();
  await repo.purgeStaleOverrides();
});

final onboardedProvider = FutureProvider<bool>((ref) async {
  final p = await SharedPreferences.getInstance();
  return p.getBool('onboarded') ?? false;
});

/// Live, scheduler-evaluated routine list. Every screen reads from this
/// single source of truth rather than querying the database directly.
final routinesProvider = StreamProvider<List<RoutineWithStatus>>((ref) {
  return ref.watch(routineRepositoryProvider).watchAllWithStatus();
});

final completionsProvider = StreamProvider<List<CompletionRecord>>((ref) {
  return ref.watch(routineRepositoryProvider).watchCompletions();
});

final periodEntriesProvider = StreamProvider<List<PeriodEntryModel>>((ref) {
  return ref.watch(periodRepositoryProvider).watchAll();
});

/// True while the latest logged period is ongoing (assumes 5 days when no
/// end date was logged). Drives the gentler-day behaviour.
/// Cycle defaults (usual cycle length + period duration), persisted locally.
class CycleSettingsNotifier extends Notifier<CycleSettings> {
  @override
  CycleSettings build() {
    _load();
    return const CycleSettings();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = const CycleSettings()
        .copyWith(cycleLength: p.getInt('cycle_len'), periodLength: p.getInt('period_len'));
  }

  Future<void> update({int? cycleLength, int? periodLength}) async {
    state = state.copyWith(cycleLength: cycleLength, periodLength: periodLength);
    final p = await SharedPreferences.getInstance();
    await p.setInt('cycle_len', state.cycleLength);
    await p.setInt('period_len', state.periodLength);
  }
}

final cycleSettingsProvider =
    NotifierProvider<CycleSettingsNotifier, CycleSettings>(CycleSettingsNotifier.new);

final onPeriodTodayProvider = Provider<bool>((ref) {
  final entries = ref.watch(periodEntriesProvider).value;
  if (entries == null || entries.isEmpty) return false;
  final len = ref.watch(cycleSettingsProvider).periodLength;
  return entries.any((e) => e.covers(dayOnly(DateTime.now()), len));
});

/// The period (if any) that is happening today.
final currentPeriodProvider = Provider((ref) {
  final entries = ref.watch(periodEntriesProvider).value ?? const [];
  final len = ref.watch(cycleSettingsProvider).periodLength;
  for (final e in entries.reversed) {
    if (e.covers(DateTime.now(), len)) return e;
  }
  return null;
});

final cycleStatsProvider = Provider<CycleStats?>((ref) {
  final entries = ref.watch(periodEntriesProvider).value;
  if (entries == null) return null;
  final cfg = ref.watch(cycleSettingsProvider);
  return CycleCalculator.compute(entries,
      defaultCycleLength: cfg.cycleLength, defaultPeriodLength: cfg.periodLength);
});

/// Optional first name used in the Home greeting. Stored only on this device.
class UserNameNotifier extends Notifier<String> {
  @override
  String build() {
    _load();
    return '';
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = p.getString('user_name') ?? '';
  }

  Future<void> set(String name) async {
    state = name.trim();
    final p = await SharedPreferences.getInstance();
    await p.setString('user_name', state);
  }
}

final userNameProvider = NotifierProvider<UserNameNotifier, String>(UserNameNotifier.new);

/// Why-notes, weekly intentions, today's picks and evening check-ins.
/// One versioned JSON blob in SharedPreferences (no DB schema change needed).
class JournalNotifier extends Notifier<JournalState> {
  static const _key = 'journal_v1';

  @override
  JournalState build() {
    _load();
    return const JournalState();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = JournalState.decode(p.getString(_key));
  }

  Future<void> _commit(JournalState next) async {
    state = next.pruned(DateTime.now());
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, state.encode());
  }

  Future<void> setWhy(String routineId, String text) => _commit(state.withWhy(routineId, text));
  Future<void> setIntentions(List<String> ids) => _commit(state.withIntentions(DateTime.now(), ids));
  Future<void> setPicks(List<String> ids) => _commit(state.withPicks(DateTime.now(), ids));
  Future<void> setCheckIn(int mood, int energy) {
    // Keep any tags already chosen today.
    final old = state.checkInFor(DateTime.now());
    return _commit(state.withCheckIn(DateTime.now(), CheckIn(mood: mood, energy: energy, tags: old?.tags ?? const [])));
  }

  Future<void> setTags(List<String> tags) => _commit(state.withTags(DateTime.now(), tags));
  Future<void> setCycleMode(String routineId, CycleMode mode) => _commit(state.withCycleMode(routineId, mode));
  Future<void> setGuide(String routineId, Guide? guide) => _commit(state.withGuide(routineId, guide));
  Future<void> setColor(String routineId, int? argb) => _commit(state.withColor(routineId, argb));
}

final journalProvider = NotifierProvider<JournalNotifier, JournalState>(JournalNotifier.new);

/// Quiet hours, vacation, gentle day, app lock, private notifications.
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    _load();
    return const AppSettings();
  }

  static DateTime? _date(SharedPreferences p, String k) {
    final s = p.getString(k);
    return s == null ? null : DateTime.tryParse(s);
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = AppSettings(
      quietEnabled: p.getBool('quiet_on') ?? false,
      quietStartMin: p.getInt('quiet_start') ?? 22 * 60,
      quietEndMin: p.getInt('quiet_end') ?? 7 * 60,
      vacationUntil: _date(p, 'vacation_until'),
      gentleDay: _date(p, 'gentle_day'),
      lockEnabled: p.getBool('app_lock') ?? false,
      privateNotifications: p.getBool('private_notifs') ?? false,
      language: p.getString('lang') ?? 'en',
    );
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('quiet_on', state.quietEnabled);
    await p.setInt('quiet_start', state.quietStartMin);
    await p.setInt('quiet_end', state.quietEndMin);
    state.vacationUntil == null
        ? await p.remove('vacation_until')
        : await p.setString('vacation_until', state.vacationUntil!.toIso8601String());
    state.gentleDay == null
        ? await p.remove('gentle_day')
        : await p.setString('gentle_day', state.gentleDay!.toIso8601String());
    await p.setBool('app_lock', state.lockEnabled);
    await p.setBool('private_notifs', state.privateNotifications);
    await p.setString('lang', state.language);
  }

  Future<void> _set(AppSettings s) async {
    state = s;
    await _save();
  }

  Future<void> setQuiet({bool? enabled, int? startMin, int? endMin}) =>
      _set(state.copyWith(quietEnabled: enabled, quietStartMin: startMin, quietEndMin: endMin));
  Future<void> startVacation(DateTime until) => _set(state.copyWith(vacationUntil: until));
  Future<void> endVacation() => _set(state.copyWith(clearVacation: true));
  Future<void> setGentleToday(bool on) =>
      _set(on ? state.copyWith(gentleDay: DateTime.now()) : state.copyWith(clearGentle: true));
  Future<void> setLock(bool on) => _set(state.copyWith(lockEnabled: on));
  Future<void> setPrivateNotifications(bool on) => _set(state.copyWith(privateNotifications: on));
  Future<void> setLanguage(String code) => _set(state.copyWith(language: code));
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

/// Routines as they should be treated *today*: period-linked routines rest or
/// go gentle on period days. Home, the widget and reminders all use this.
final todayRoutinesProvider = Provider<AsyncValue<List<RoutineWithStatus>>>((ref) {
  final routines = ref.watch(routinesProvider);
  final journal = ref.watch(journalProvider);
  final onPeriod = ref.watch(onPeriodTodayProvider);
  return routines.whenData((r) => CycleAwareness.apply(r, journal, onPeriodToday: onPeriod));
});

/// True if [day] falls inside the predicted/recorded period (for forecasts).
final periodDayCheckProvider = Provider<bool Function(DateTime)>((ref) {
  final entries = ref.watch(periodEntriesProvider).value ?? const [];
  final cfg = ref.watch(cycleSettingsProvider);
  final stats = ref.watch(cycleStatsProvider);
  return (DateTime day) {
    if (entries.any((e) => e.covers(day, cfg.periodLength))) return true;
    if (stats == null) return false;
    final start = dayOnly(stats.predictedNextStart);
    final d = dayOnly(day);
    return !d.isBefore(start) && !d.isAfter(addDays(start, stats.periodLength - 1));
  };
});

/// Product shelf: opened date, shelf life, price, linked routine.
class ProductsNotifier extends Notifier<ProductsState> {
  static const _key = 'products_v1';

  @override
  ProductsState build() {
    _load();
    return const ProductsState();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    state = ProductsState.decode(p.getString(_key));
  }

  Future<void> _commit(ProductsState next) async {
    state = next;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, state.encode());
  }

  Future<void> save(Product p) => _commit(state.upsert(p));
  Future<void> delete(String id) => _commit(state.remove(id));
}

final productsProvider = NotifierProvider<ProductsNotifier, ProductsState>(ProductsNotifier.new);
