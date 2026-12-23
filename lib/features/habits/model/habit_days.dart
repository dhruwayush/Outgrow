import 'package:intl/intl.dart';

import 'habit.dart';

enum DayMark { clean, slip, none }

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Calendar arithmetic rather than Durations, so DST changes don't skip days.
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Day-by-day reading of a habit's log. A day holding both a slip and a clean
/// check-in counts as a slip.
extension HabitDays on Habit {
  Set<DateTime> get slipDays => slipDates.map(dateOnly).toSet();

  Set<DateTime> get cleanDays => checkInDates.map(dateOnly).toSet().difference(slipDays);

  DayMark markOn(DateTime day) {
    if (slipDates.any((d) => isSameDay(d, day))) return DayMark.slip;
    if (checkInDates.any((d) => isSameDay(d, day))) return DayMark.clean;
    return DayMark.none;
  }

  /// The earliest day this habit can have something logged on.
  DateTime get firstDay {
    var first = dateOnly(startDate);
    for (final d in [...checkInDates, ...slipDates]) {
      if (d.isBefore(first)) first = dateOnly(d);
    }
    return first;
  }

  /// Clean calendar days in a row up to today. Today only counts once it is
  /// logged, and doesn't break the run until it is over.
  int get currentStreak => streakOn(DateTime.now());

  int streakOn(DateTime today) {
    final clean = cleanDays;
    var day = dateOnly(today);
    if (markOn(day) == DayMark.none) day = addDays(day, -1);
    var streak = 0;
    while (clean.contains(day)) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  /// The longest unbroken run of clean calendar days.
  int get bestStreak {
    final clean = cleanDays;
    var best = 0;
    for (final day in clean) {
      if (clean.contains(addDays(day, -1))) continue; // Not where a run begins.
      var length = 1;
      while (clean.contains(addDays(day, length))) {
        length++;
      }
      if (length > best) best = length;
    }
    return best;
  }

  /// Days before today, newest first, that nothing was logged on. Older gaps
  /// stay reachable from the calendar without being brought up every day.
  List<DateTime> missedDays({int within = 7, DateTime? now}) {
    final today = now ?? DateTime.now();
    final first = firstDay;
    return [
      for (var i = 1; i <= within; i++)
        if (addDays(today, -i) case final day when !day.isBefore(first) && markOn(day) == DayMark.none) day,
    ];
  }

  /// One mark per day, oldest first and ending today, covering at most the
  /// last [window] days and never starting before the habit did.
  List<DayMark> recentMarks({int window = 30, DateTime? now}) {
    final today = now ?? DateTime.now();
    final first = firstDay;
    return [
      for (var i = window - 1; i >= 0; i--)
        if (addDays(today, -i) case final day when !day.isBefore(first)) markOn(day),
    ];
  }

  /// The same habit with anything logged on [day] removed.
  Habit withoutLogOn(DateTime day) => copyWith(
        checkInDates: checkInDates.where((d) => !isSameDay(d, day)).toList(),
        slipDates: slipDates.where((d) => !isSameDay(d, day)).toList(),
        slipEvents: slipEvents.where((e) => !isSameDay(e.date, day)).toList(),
      );
}

String countOf(int n, String singular, [String? plural]) => '$n ${n == 1 ? singular : plural ?? '${singular}s'}';

/// "Yesterday", "Monday" within the last week, otherwise "3 December".
String dayName(DateTime day, {DateTime? now}) {
  final today = now ?? DateTime.now();
  if (isSameDay(day, today)) return 'Today';
  if (isSameDay(day, addDays(today, -1))) return 'Yesterday';
  final isThisWeek = day.isAfter(addDays(today, -7)) && day.isBefore(today);
  return DateFormat(isThisWeek ? 'EEEE' : 'd MMMM').format(day);
}
