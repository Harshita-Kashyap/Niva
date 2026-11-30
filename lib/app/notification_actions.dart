import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../data/local/app_database.dart';
import '../data/repositories/routine_repository.dart';

/// Handles the "Done ✓" / "Tomorrow" buttons on a routine reminder.
/// Runs in a background isolate (app may be closed), so it opens its own
/// short-lived database connection. The UI refreshes next time the app opens.
@pragma('vm:entry-point')
Future<void> notificationBackgroundHandler(NotificationResponse response) async {
  final id = response.payload;
  final action = response.actionId;
  if (id == null || id.isEmpty || (action != 'done' && action != 'tomorrow')) return;
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final db = AppDatabase();
  try {
    final repo = RoutineRepository(db);
    if (action == 'done') {
      await repo.recordCompletion(id);
    } else {
      await repo.snoozeUntilTomorrow(id);
    }
  } finally {
    await db.close();
  }
}
