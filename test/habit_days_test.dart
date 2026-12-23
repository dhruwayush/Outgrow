import 'package:flutter_test/flutter_test.dart';
import 'package:outgrow/features/habits/model/habit.dart';
import 'package:outgrow/features/habits/model/habit_days.dart';
import 'package:outgrow/features/habits/model/slip_event.dart';
import 'package:outgrow/features/insights/slip_patterns.dart';

Habit _habit({
  required DateTime start,
  List<DateTime> clean = const [],
  List<SlipEvent> slips = const [],
}) =>
    Habit(
      id: 'h',
      name: 'Smoking',
      category: 'smoking',
      startDate: start,
      checkInDates: clean,
      slipDates: [for (final s in slips) s.date],
      slipEvents: slips,
    );

void main() {
  final today = DateTime(2026, 12, 23, 18);

  test('recentMarks runs from the first day to today, oldest first', () {
    final habit = _habit(
      start: DateTime(2026, 12, 20, 8),
      clean: [DateTime(2026, 12, 20, 9), DateTime(2026, 12, 22, 23)],
      slips: [SlipEvent(date: DateTime(2026, 12, 21), triggers: '')],
    );
    expect(habit.recentMarks(now: today), [DayMark.clean, DayMark.slip, DayMark.clean, DayMark.none]);
  });

  test('recentMarks covers at most the last 30 days', () {
    expect(_habit(start: DateTime(2025, 1, 1)).recentMarks(now: today), hasLength(30));
  });

  List<DateTime> days(List<int> december) => [for (final d in december) DateTime(2026, 12, d, 9)];

  test('a streak follows the calendar: a missed day ends it, filling it in joins it up', () {
    final gap = _habit(start: DateTime(2026, 12, 18), clean: days([18, 19, 20, 22, 23]));
    expect(gap.streakOn(today), 2);
    expect(gap.bestStreak, 3);
    expect(gap.missedDays(now: today), [DateTime(2026, 12, 21)]);

    final filled = _habit(start: DateTime(2026, 12, 18), clean: days([18, 19, 20, 21, 22, 23]));
    expect(filled.streakOn(today), 6);
    expect(filled.bestStreak, 6);
    expect(filled.missedDays(now: today), isEmpty);
  });

  test('today not being logged yet does not end a streak, but a slip does', () {
    final habit = _habit(start: DateTime(2026, 12, 20), clean: days([20, 21, 22]));
    expect(habit.streakOn(today), 3);
    expect(habit.streakOn(DateTime(2026, 12, 24)), 0);

    final slipped = _habit(
      start: DateTime(2026, 12, 20),
      clean: days([20, 21, 22]),
      slips: [SlipEvent(date: today, triggers: 'Stress')],
    );
    expect(slipped.streakOn(today), 0);
    expect(slipped.bestStreak, 3);
    expect(slipped.withoutLogOn(today).streakOn(today), 3);
  });

  test('a day logged twice counts once, and a slip outweighs a clean check-in', () {
    final habit = _habit(
      start: DateTime(2026, 12, 21),
      clean: [...days([21, 21, 22, 23])],
      slips: [SlipEvent(date: DateTime(2026, 12, 21, 22), triggers: '')],
    );
    expect(habit.streakOn(today), 2);
    expect(habit.cleanDays, hasLength(2));
    expect(habit.markOn(DateTime(2026, 12, 21)), DayMark.slip);
  });

  test('missed days stop at the first day and look back a week', () {
    expect(_habit(start: today).missedDays(now: today), isEmpty);
    expect(_habit(start: DateTime(2026, 11, 1)).missedDays(now: today), hasLength(7));
  });

  test('streaks run across a clock change', () {
    final march = [for (var d = 1; d <= 31; d++) DateTime(2026, 3, d, 23, 30)];
    expect(_habit(start: march.first, clean: march).streakOn(DateTime(2026, 3, 31, 23, 59)), 31);
  });

  test('a slip filled in later does not count towards a time of day', () {
    final patterns = SlipPatterns.of([
      _habit(start: today, slips: [SlipEvent(date: DateTime(2026, 12, 1, 12), triggers: 'Stress', timeKnown: false)]),
    ]);
    expect(patterns.slips, 1);
    expect(patterns.topTrigger, 'Stress');
    expect(patterns.byTime, everyElement(0));
  });

  test('SlipPatterns names a clear leader and stays quiet on a tie', () {
    final clear = SlipPatterns.of([
      _habit(start: today, slips: [
        SlipEvent(date: DateTime(2026, 12, 1, 23), triggers: 'Stress, Tired'),
        SlipEvent(date: DateTime(2026, 12, 2, 2), triggers: 'Stress'),
      ]),
    ]);
    expect(clear.topTrigger, 'Stress');
    expect(SlipPatterns.timesOfDay[clear.peakTime!].label, 'Night');

    final tied = SlipPatterns.of([
      _habit(start: today, slips: [
        SlipEvent(date: DateTime(2026, 12, 1, 9), triggers: 'Stress'),
        SlipEvent(date: DateTime(2026, 12, 2, 14), triggers: 'Tired'),
      ]),
    ]);
    expect(tied.topTrigger, isNull);
    expect(tied.peakTime, isNull);
  });
}
