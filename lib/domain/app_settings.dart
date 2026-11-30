import '../core/utils/dates.dart';
import 'reminder_rules.dart';

/// Calm controls + privacy switches. Persisted in SharedPreferences.
class AppSettings {
  const AppSettings({
    this.quietEnabled = false,
    this.quietStartMin = 22 * 60,
    this.quietEndMin = 7 * 60,
    this.vacationUntil,
    this.gentleDay,
    this.lockEnabled = false,
    this.privateNotifications = false,
    this.language = 'en',
  });

  final bool quietEnabled;
  final int quietStartMin;
  final int quietEndMin;
  final DateTime? vacationUntil;
  final DateTime? gentleDay; // the day gentle mode was switched on
  final bool lockEnabled;
  final bool privateNotifications;
  final String language; // 'en' | 'hi'

  ReminderRules get rules => ReminderRules(
        quietStartMin: quietEnabled ? quietStartMin : null,
        quietEndMin: quietEnabled ? quietEndMin : null,
        vacationUntil: vacationUntil,
      );

  bool onVacation(DateTime now) => rules.vacationActive(now);
  bool gentleToday(DateTime now) => gentleDay != null && isSameDay(gentleDay!, now);

  AppSettings copyWith({
    bool? quietEnabled,
    int? quietStartMin,
    int? quietEndMin,
    DateTime? vacationUntil,
    bool clearVacation = false,
    DateTime? gentleDay,
    bool clearGentle = false,
    bool? lockEnabled,
    bool? privateNotifications,
    String? language,
  }) =>
      AppSettings(
        quietEnabled: quietEnabled ?? this.quietEnabled,
        quietStartMin: quietStartMin ?? this.quietStartMin,
        quietEndMin: quietEndMin ?? this.quietEndMin,
        vacationUntil: clearVacation ? null : (vacationUntil ?? this.vacationUntil),
        gentleDay: clearGentle ? null : (gentleDay ?? this.gentleDay),
        lockEnabled: lockEnabled ?? this.lockEnabled,
        privateNotifications: privateNotifications ?? this.privateNotifications,
        language: language ?? this.language,
      );
}
