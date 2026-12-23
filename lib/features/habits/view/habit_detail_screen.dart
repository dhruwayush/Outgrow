import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/growth_ring.dart';
import '../../../core/widgets/page_body.dart';
import '../../check_in/view/check_in_actions.dart';
import '../model/habit.dart';
import '../model/habit_days.dart';
import '../provider/habits_provider.dart';
import 'habit_calendar.dart';

class HabitDetailScreen extends ConsumerWidget {
  final String habitId;

  const HabitDetailScreen({super.key, required this.habitId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final habit = habits.asData?.value.where((h) => h.id == habitId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (habit != null)
            PopupMenuButton<VoidCallback>(
              tooltip: 'Habit options',
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(value: () => _rename(context, ref, habit), child: const Text('Rename')),
                PopupMenuItem(value: () => _delete(context, ref, habit), child: const Text('Delete')),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: habits.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => LoadError(onRetry: () => ref.invalidate(habitsProvider)),
          // Null for the moment between deleting a habit and leaving the page.
          data: (_) => habit == null ? const SizedBox.shrink() : _HabitDetail(habit: habit),
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, Habit habit) async {
    final name = await showDialog<String>(context: context, builder: (_) => _RenameDialog(initial: habit.name));
    if (name != null && name.isNotEmpty) {
      await ref.read(habitsProvider.notifier).renameHabit(habit.id, name);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${habit.name}?'),
        content: const Text("Its ring, calendar and slip notes will be removed. This can't be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Keep habit')),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: dialogContext.colors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.pop();
    await ref.read(habitsProvider.notifier).deleteHabit(habit.id);
  }
}

class _HabitDetail extends StatelessWidget {
  final Habit habit;
  const _HabitDetail({required this.habit});

  @override
  Widget build(BuildContext context) {
    final marks = habit.recentMarks();
    final clean = marks.where((m) => m == DayMark.clean).length;
    final slips = marks.where((m) => m == DayMark.slip).length;
    final recentSlips = habit.slipEvents.reversed.take(5).toList();

    return PageBody(
      padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 0, AppTheme.gutter, 32),
      children: [
        Center(
          child: GrowthRing(
            marks: marks,
            size: 272,
            growIn: true,
            semanticLabel: '${countOf(habit.currentStreak, 'clean day')} in a row. '
                'Last ${countOf(marks.length, 'day')}: $clean clean, ${countOf(slips, 'slip')}.',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${habit.currentStreak}', style: context.text.displayLarge, textScaler: TextScaler.noScaling),
                const SizedBox(height: 2),
                Text(
                  habit.currentStreak == 1 ? 'clean day' : 'clean days',
                  style: context.text.titleMedium?.copyWith(color: context.muted),
                  textScaler: TextScaler.noScaling,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(habit.name, style: context.text.headlineMedium, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 6),
        Text(
          _progressLine(habit),
          style: context.text.bodyLarge?.copyWith(color: context.muted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        CheckInActions(habit: habit),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => context.push('/urges'),
          icon: const Icon(Icons.waves),
          label: const Text("I'm feeling an urge"),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Stat(value: habit.bestStreak, label: 'best run'),
            _Stat(value: habit.cleanDays.length, label: 'clean in total'),
            _Stat(value: habit.slipDates.length, label: habit.slipDates.length == 1 ? 'slip' : 'slips'),
          ],
        ),
        const SizedBox(height: 24),
        HabitCalendar(habit: habit),
        if (recentSlips.isNotEmpty) ...[
          const SizedBox(height: 32),
          Text('What you noticed', style: context.text.titleLarge),
          const SizedBox(height: 4),
          for (final slip in recentSlips)
            _SlipEntry(date: slip.date, triggers: slip.triggers, note: slip.note),
        ],
      ],
    );
  }
}

String _progressLine(Habit habit) {
  final streak = habit.currentStreak;
  final best = habit.bestStreak;
  if (habit.checkInDates.isEmpty && habit.slipDates.isEmpty) return 'Your first clean day grows the first leaf.';
  if (streak == 0 && habit.missedDays().isNotEmpty) return 'Fill in the missing days to pick up your run.';
  if (streak == 0) return 'Your clean days are still on the ring. Carry on from here.';
  if (streak < best) return '${countOf(best - streak, 'more day')} to match your best run.';
  return streak == 1 ? 'The first leaf is out.' : 'This is your longest run so far.';
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            Text('$value', style: context.text.headlineMedium),
            Text(label, style: context.text.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _SlipEntry extends StatelessWidget {
  final DateTime date;
  final String triggers;
  final String? note;
  const _SlipEntry({required this.date, required this.triggers, this.note});

  @override
  Widget build(BuildContext context) {
    final hasNote = note != null && note!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.eco, size: 20, color: context.leaves.slip),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(triggers.isEmpty ? 'No trigger noted' : triggers, style: context.text.titleSmall),
                if (hasNote) Text(note!, style: context.text.bodyMedium),
                Text(DateFormat('d MMMM').format(date), style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  final String initial;
  const _RenameDialog({required this.initial});

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename habit'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: _save, child: const Text('Rename')),
      ],
    );
  }
}
