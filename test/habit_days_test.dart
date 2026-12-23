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

  test('undoing a slip restores the streak it broke', () {
    final habit = _habit(
      start: DateTime(2026, 12, 20),
      clean: [DateTime(2026, 12, 20), DateTime(2026, 12, 21), DateTime(2026, 12, 22)],
      slips: [SlipEvent(date: today, triggers: 'Stress')],
    ).withoutLogOn(today);
    expect(habit.currentStreak, 3);
    expect(habit.bestStreak, 3);
    expect(habit.slipDates, isEmpty);
    expect(habit.slipEvents, isEmpty);
  });

  test('undoing a clean day takes one off the streak and keeps an older best', () {
    final habit = _habit(
      start: DateTime(2026, 12, 18),
      clean: [for (final d in [18, 19, 20, 22, 23]) DateTime(2026, 12, d)],
      slips: [SlipEvent(date: DateTime(2026, 12, 21), triggers: '')],
    ).withoutLogOn(today);
    expect(habit.currentStreak, 1);
    expect(habit.bestStreak, 3);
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
