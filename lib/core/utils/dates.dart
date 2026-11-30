/// DST-safe calendar helpers. Never use `Duration(days: n)` arithmetic or
/// `difference().inDays` on local DateTimes for *calendar* maths: on a
/// daylight-saving day a "day" is 23 or 25 hours.
DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// Whole calendar days from [a] to [b] (positive when b is later).
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
