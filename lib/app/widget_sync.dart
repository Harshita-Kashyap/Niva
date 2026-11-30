import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local/app_database.dart';
import '../data/repositories/routine_repository.dart';
import '../domain/app_settings.dart';
import '../domain/models/routine_with_status.dart';
import '../domain/widget_summary.dart';

const _qualifiedName = 'com.example.niva.NivaWidgetProvider';

/// Pushes the latest snapshot to the Android home-screen widget.
/// Never throws: on platforms without widget support it is a silent no-op.
Future<void> pushWidget(WidgetSummary s) async {
  try {
    await HomeWidget.saveWidgetData<String>('widget_title', s.title);
    await HomeWidget.saveWidgetData<String>('widget_next', s.next);
    await HomeWidget.saveWidgetData<String>('widget_sub', s.sub);
    await HomeWidget.saveWidgetData<String>('widget_next_id', s.nextId);
    await HomeWidget.saveWidgetData<String>('widget_date', s.dateKey);
    await HomeWidget.saveWidgetData<int>('widget_percent', s.percent);
    await HomeWidget.saveWidgetData<int>('widget_has_next', s.hasNext ? 1 : 0);
    await HomeWidget.updateWidget(qualifiedAndroidName: _qualifiedName);
  } catch (_) {}
}

/// Called whenever routines or settings change (see MainShell).
Future<void> syncWidget({required List<RoutineWithStatus> routines, required AppSettings settings}) {
  final now = DateTime.now();
  return pushWidget(WidgetSummary.build(
    routines,
    now,
    onVacation: settings.onVacation(now),
    hideNames: settings.lockEnabled || settings.privateNotifications,
  ));
}

/// Runs in a background isolate when "Done ✓" is tapped on the widget:
/// marks the routine shown on the widget, then refreshes the widget.
@pragma('vm:entry-point')
Future<void> widgetBackgroundCallback(Uri? uri) async {
  if (uri?.host != 'done') return;
  WidgetsFlutterBinding.ensureInitialized();
  final id = await HomeWidget.getWidgetData<String>('widget_next_id');
  if (id == null || id.isEmpty) return;
  final db = AppDatabase();
  try {
    final repo = RoutineRepository(db);
    await repo.recordCompletion(id);
    final routines = await repo.watchAllWithStatus().first;
    final p = await SharedPreferences.getInstance();
    final vac = DateTime.tryParse(p.getString('vacation_until') ?? '');
    final settings = AppSettings(
      vacationUntil: vac,
      lockEnabled: p.getBool('app_lock') ?? false,
      privateNotifications: p.getBool('private_notifs') ?? false,
    );
    await syncWidget(routines: routines, settings: settings);
  } finally {
    await db.close();
  }
}
