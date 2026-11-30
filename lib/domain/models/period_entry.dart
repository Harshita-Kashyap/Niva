import '../../core/utils/dates.dart';

class PeriodEntryModel {
  const PeriodEntryModel({
    required this.id,
    required this.startDate,
    this.endDate,
    this.notes,
  });

  final String id;
  final DateTime startDate;
  final DateTime? endDate;
  final String? notes;

  /// Last day of bleeding. When the user hasn't recorded an end, we assume
  /// the usual duration from their settings.
  DateTime effectiveEnd(int defaultLength) =>
      endDate != null ? dayOnly(endDate!) : addDays(startDate, defaultLength - 1);

  /// Length in days if an end was recorded (inclusive), else null.
  int? get recordedLength =>
      endDate == null ? null : daysBetween(startDate, endDate!) + 1;

  /// True when [day] falls inside this period.
  bool covers(DateTime day, int defaultLength) {
    final d = dayOnly(day);
    return !d.isBefore(dayOnly(startDate)) && !d.isAfter(effectiveEnd(defaultLength));
  }
}
