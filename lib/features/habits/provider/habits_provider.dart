import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/habit.dart';
import '../model/habit_days.dart';
import '../model/slip_event.dart';
import '../repository/habits_repository.dart';
import '../../gamification/badges_provider.dart';

final habitsRepositoryProvider = Provider((ref) => HabitsRepository());

final habitsProvider = AsyncNotifierProvider<HabitsNotifier, List<Habit>>(() {
  return HabitsNotifier();
});

class HabitsNotifier extends AsyncNotifier<List<Habit>> {
  late HabitsRepository _repository;

  @override
  Future<List<Habit>> build() async {
    _repository = ref.watch(habitsRepositoryProvider);
    return _repository.getHabits();
  }

  Future<void> addHabit(String name, String category) async {
    try {
      final habit = Habit.create(name: name, category: category);
      await _repository.addHabit(habit);
      state = AsyncValue.data(await _repository.getHabits());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Logs a clean day: today, or [on] an earlier day that was missed.
  Future<void> checkIn(String habitId, {DateTime? on}) async {
    final habit = _loggable(habitId, on);
    if (habit == null) return;

    final updated = habit.copyWith(
      checkInDates: [...habit.checkInDates, _stamp(on)]..sort(),
      lastActivityDate: DateTime.now(),
    );
    await _save(updated);

    final badges = ref.read(badgesProvider.notifier);
    badges.unlock('first_step');
    if (updated.bestStreak >= 7) badges.unlock('week_warrior');
  }

  /// Logs a slip: today, or [on] an earlier day that was missed.
  Future<void> slip(String habitId, String trigger, {String? note, DateTime? on}) async {
    final habit = _loggable(habitId, on);
    if (habit == null) return;

    final date = _stamp(on);
    final event = SlipEvent(date: date, triggers: trigger, note: note, timeKnown: _isToday(on));
    await _save(habit.copyWith(
      slipDates: [...habit.slipDates, date]..sort(),
      slipEvents: [...habit.slipEvents, event]..sort((a, b) => a.date.compareTo(b.date)),
      lastActivityDate: DateTime.now(),
    ));

    ref.read(badgesProvider.notifier).unlock('honest_tracker');
  }

  /// Takes back whatever was logged on [day], so a mis-tap is never permanent.
  Future<void> clearDay(String habitId, DateTime day) async {
    final habit = _find(habitId);
    if (habit != null) await _save(habit.withoutLogOn(day));
  }

  Future<void> renameHabit(String habitId, String name) async {
    final habit = _find(habitId);
    if (habit != null) await _save(habit.copyWith(name: name));
  }

  Future<void> deleteHabit(String habitId) async {
    await _repository.deleteHabit(habitId);
    state = AsyncValue.data(await _repository.getHabits());
  }

  /// Adds habits, replacing any that share an id.
  Future<void> putAll(List<Habit> habits) async {
    await _repository.putAll(habits);
    state = AsyncValue.data(await _repository.getHabits());
  }

  Habit? _find(String habitId) => state.asData?.value.where((h) => h.id == habitId).firstOrNull;

  /// The habit, if it exists and [on] is a day it could still be logged on:
  /// one entry a day, nothing in the future or before the habit began.
  Habit? _loggable(String habitId, DateTime? on) {
    final habit = _find(habitId);
    final now = DateTime.now();
    final day = dateOnly(on ?? now);
    if (habit == null || day.isAfter(now) || day.isBefore(habit.firstDay)) return null;
    return habit.markOn(day) == DayMark.none ? habit : null;
  }

  bool _isToday(DateTime? on) => on == null || isSameDay(on, DateTime.now());

  /// Now for today. Earlier days get noon, which stays on the same date if the
  /// phone later moves a few time zones.
  DateTime _stamp(DateTime? on) => _isToday(on) ? DateTime.now() : DateTime(on!.year, on.month, on.day, 12);

  Future<void> _save(Habit habit) async {
    await _repository.updateHabit(habit);
    state = AsyncValue.data(await _repository.getHabits());
  }
}
