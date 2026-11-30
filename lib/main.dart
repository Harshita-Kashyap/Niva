import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app/niva_app.dart';
import 'app/notification_actions.dart';
import 'app/widget_sync.dart';
import 'package:home_widget/home_widget.dart';
import 'core/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await initializeDateFormatting(); // all locales (English + Hindi dates)
  try {
    await NotificationService.init(onBackground: notificationBackgroundHandler);
  } catch (_) {
    // Notifications are optional; never block app start.
  }
  try {
    // Lets the widget's "Done ✓" button work while the app is closed.
    await HomeWidget.registerInteractivityCallback(widgetBackgroundCallback);
  } catch (_) {
    // Not on Android / widgets unsupported — ignore.
  }
  runApp(const ProviderScope(child: NivaApp()));
}
