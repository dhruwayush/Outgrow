import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/page_body.dart';
import '../../habits/model/habit.dart';
import '../../habits/model/habit_days.dart';
import '../../habits/provider/habits_provider.dart';
import '../../habits/view/day_sheet.dart';

/// Streak lengths that earn the full-screen moment. Every other clean day is
/// marked by the new leaf growing in place.
const milestoneStreaks = {3, 7, 14, 30, 60, 90, 180, 365};

/// Today's check-in for one habit: two choices, then what was logged and a way
/// to take it back. Recent days that were missed are offered below.
class CheckInActions extends ConsumerWidget {
  final Habit habit;
  const CheckInActions({super.key, required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateTime.now();
    final mark = habit.markOn(today);
    final missed = habit.missedDays();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 250),
          child: mark == DayMark.none
              ? ChoicePair(
                  key: const ValueKey('ask'),
                  first: OutlinedButton(
                    onPressed: () => context.push('/slip/${habit.id}'),
                    child: const Text('I slipped', textAlign: TextAlign.center),
                  ),
                  second: FilledButton(
                    onPressed: () => _logClean(context, ref),
                    child: const Text("I didn't today", textAlign: TextAlign.center),
                  ),
                )
              : _Logged(
                  key: const ValueKey('logged'),
                  mark: mark,
                  onUndo: () => ref.read(habitsProvider.notifier).clearDay(habit.id, today),
                ),
        ),
        if (missed.isNotEmpty) _Missed(habit: habit, days: missed),
      ],
    );
  }

  Future<void> _logClean(BuildContext context, WidgetRef ref) async {
    HapticFeedback.lightImpact();
    await ref.read(habitsProvider.notifier).checkIn(habit.id);
    if (!context.mounted) return;

    final updated = ref.read(habitsProvider).asData?.value.where((h) => h.id == habit.id).firstOrNull;
    if (updated == null) return;
    if (updated.cleanDays.length == 1 || milestoneStreaks.contains(updated.currentStreak)) {
      context.push('/success', extra: updated);
    }
  }
}

class _Missed extends StatelessWidget {
  final Habit habit;
  final List<DateTime> days;
  const _Missed({required this.habit, required this.days});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              days.length == 1 ? "${dayName(days.single)} isn't logged" : "${days.length} recent days aren't logged",
              style: context.text.bodyMedium?.copyWith(color: context.muted),
            ),
          ),
          TextButton(
            onPressed: () => showDaySheet(context, habitId: habit.id, days: days),
            child: const Text('Fill in'),
          ),
        ],
      ),
    );
  }
}

class _Logged extends StatelessWidget {
  final DayMark mark;
  final VoidCallback onUndo;
  const _Logged({super.key, required this.mark, required this.onUndo});

  @override
  Widget build(BuildContext context) {
    final isClean = mark == DayMark.clean;
    final background = isClean ? context.leaves.cleanSoft : context.leaves.slipSoft;
    final foreground = isClean ? context.colors.onPrimaryContainer : context.leaves.onSlipSoft;

    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.only(left: 16, right: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Icon(isClean ? Icons.check_circle : Icons.eco, size: 20, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isClean ? 'Clean today' : 'Slip logged today',
              style: context.text.labelLarge?.copyWith(color: foreground),
            ),
          ),
          TextButton(
            onPressed: onUndo,
            style: TextButton.styleFrom(foregroundColor: foreground),
            child: const Text('Undo'),
          ),
        ],
      ),
    );
  }
}
