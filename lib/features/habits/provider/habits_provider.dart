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
      // Refresh list
      state = AsyncValue.data(await _repository.getHabits());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> checkIn(String habitId) async {
    // Logic for "I didn't do this today" (Success)
    // Update streak, add checkInDate
    // This is business logic, maybe belongs here or in separate use case.
    // For MVP, here is fine.
    
    final currentList = state.asData?.value;
    if (currentList == null) return;
    
    final habit = currentList.firstWhere((h) => h.id == habitId);
    final now = DateTime.now();
    
    if (habit.markOn(now) != DayMark.none) return; // One entry per day.

    final newHabit = habit.copyWith(
      currentStreak: habit.currentStreak + 1,
      bestStreak: (habit.currentStreak + 1 > habit.bestStreak) 
          ? habit.currentStreak + 1 
          : habit.bestStreak,
      checkInDates: [...habit.checkInDates, now],
      lastActivityDate: now,
    );
    
    // Badge Logic
    final newStreak = habit.currentStreak + 1;
    if (newStreak >= 1) ref.read(badgesProvider.notifier).unlock('first_step');
    if (newStreak >= 7) ref.read(badgesProvider.notifier).unlock('week_warrior');
    
    await _repository.updateHabit(newHabit);
    state = AsyncValue.data(await _repository.getHabits()); 
  }

  Future<void> slip(String habitId, String trigger, {String? note}) async {
     // Logic for Slip
     // Reset current streak, but keep best. Log slip date.
     final currentList = state.asData?.value;
    if (currentList == null) return;
    
    final habit = currentList.firstWhere((h) => h.id == habitId);
    final now = DateTime.now();
    if (habit.markOn(now) != DayMark.none) return;

    final newHabit = habit.copyWith(
      currentStreak: 0,
      slipDates: [...habit.slipDates, now],
      lastActivityDate: now,
      slipEvents: [...habit.slipEvents, SlipEvent(date: now, triggers: trigger, note: note)],
    );

    // Badge Logic
    ref.read(badgesProvider.notifier).unlock('honest_tracker');

    await _repository.updateHabit(newHabit);
    state = AsyncValue.data(await _repository.getHabits());
  }

  /// Takes back whatever was logged today, so a mis-tap is never permanent.
  Future<void> undoToday(String habitId) =>
      _update(habitId, (habit) => habit.withoutLogOn(DateTime.now()));

  Future<void> renameHabit(String habitId, String name) =>
      _update(habitId, (habit) => habit.copyWith(name: name));

  Future<void> _update(String habitId, Habit Function(Habit) change) async {
    final habit = state.asData?.value.where((h) => h.id == habitId).firstOrNull;
    if (habit == null) return;
    await _repository.updateHabit(change(habit));
    state = AsyncValue.data(await _repository.getHabits());
  }

  Future<void> deleteHabit(String habitId) async {
    await _repository.deleteHabit(habitId);
    state = AsyncValue.data(await _repository.getHabits());
  }
}
