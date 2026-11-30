import '../core/utils/dates.dart';

/// When notifications are allowed: not during quiet hours, not on vacation.
class ReminderRules {
  const ReminderRules({this.quietStartMin, this.quietEndMin, this.vacationUntil});

  /// Minutes after midnight; both null = no quiet hours. May wrap past midnight.
  final int? quietStartMin;
  final int? quietEndMin;
  final DateTime? vacationUntil;

  bool vacationActive(DateTime now) =>
      vacationUntil != null && !dayOnly(now).isAfter(dayOnly(vacationUntil!));

  bool inQuietHours(DateTime t) {
    final s = quietStartMin, e = quietEndMin;
    if (s == null || e == null || s == e) return false;
    final m = t.hour * 60 + t.minute;
    return s < e ? (m >= s && m < e) : (m >= s || m < e);
  }

  bool allows(DateTime t) => !vacationActive(t) && !inQuietHours(t);
}
