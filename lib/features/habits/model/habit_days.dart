import 'habit.dart';

enum DayMark { clean, slip, none }

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Day-by-day reading of a habit's log.
extension HabitDays on Habit {
  DayMark markOn(DateTime day) {
    if (checkInDates.any((d) => isSameDay(d, day))) return DayMark.clean;
    if (slipDates.any((d) => isSameDay(d, day))) return DayMark.slip;
    return DayMark.none;
  }

  /// One mark per day, oldest first and ending today, covering at most the
  /// last [window] days and never starting before the habit did.
  List<DayMark> recentMarks({int window = 30, DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    var first = dateOnly(startDate);
    for (final d in [...checkInDates, ...slipDates]) {
      if (d.isBefore(first)) first = dateOnly(d);
    }
    // Calendar arithmetic rather than Durations, so DST changes don't skip days.
    final marks = <DayMark>[];
    for (var i = window - 1; i >= 0; i--) {
      final day = DateTime(today.year, today.month, today.day - i);
      if (!day.isBefore(first)) marks.add(markOn(day));
    }
    return marks;
  }

  /// The same habit with anything logged on [day] removed and its streaks
  /// worked out again from what is left.
  Habit withoutLogOn(DateTime day) {
    final clean = checkInDates.where((d) => !isSameDay(d, day)).toList();
    final slips = slipDates.where((d) => !isSameDay(d, day)).toList();
    final log = [
      for (final d in clean) (d, true),
      for (final d in slips) (d, false),
    ]..sort((a, b) => a.$1.compareTo(b.$1));

    var current = 0;
    var best = 0;
    for (final (_, wasClean) in log) {
      current = wasClean ? current + 1 : 0;
      if (current > best) best = current;
    }

    return copyWith(
      checkInDates: clean,
      slipDates: slips,
      slipEvents: slipEvents.where((e) => !isSameDay(e.date, day)).toList(),
      currentStreak: current,
      bestStreak: best,
    );
  }
}

String countOf(int n, String singular, [String? plural]) => '$n ${n == 1 ? singular : plural ?? '${singular}s'}';
