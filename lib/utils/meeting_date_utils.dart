class MeetingDateUtils {
  MeetingDateUtils._();

  /// Returns the Friday (at 00:00:00) for the week containing [reference].
  /// - Friday -> same day
  /// - Saturday..Thursday -> the most recent Friday
  static DateTime getFridayForDate([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final dateOnly = DateTime(now.year, now.month, now.day);
    final daysSinceFriday = (dateOnly.weekday - DateTime.friday + 7) % 7;
    return dateOnly.subtract(Duration(days: daysSinceFriday));
  }

  /// Returns a canonical meeting ID string for that week's Friday (`YYYY-MM-DD`).
  static String meetingIdForDate([DateTime? reference]) {
    final friday = getFridayForDate(reference);
    final month = friday.month.toString().padLeft(2, '0');
    final day = friday.day.toString().padLeft(2, '0');
    return '${friday.year}-$month-$day';
  }

  /// Checks whether two dates belong to the same Friday meeting week.
  static bool isSameMeetingWeek(DateTime a, DateTime b) {
    final fa = getFridayForDate(a);
    final fb = getFridayForDate(b);
    return fa.year == fb.year && fa.month == fb.month && fa.day == fb.day;
  }

  /// Returns all Fridays between [start] and [end] inclusive (snapping to Fridays).
  static List<DateTime> getFridaysInRange(DateTime start, DateTime end) {
    final first = getFridayForDate(start);
    final last = getFridayForDate(end);
    if (first.isAfter(last)) return [];

    final fridays = <DateTime>[];
    var current = first;
    while (!current.isAfter(last)) {
      fridays.add(current);
      current = current.add(const Duration(days: 7));
    }
    return fridays;
  }
}
