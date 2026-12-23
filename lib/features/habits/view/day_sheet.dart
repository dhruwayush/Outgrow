import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/page_body.dart';
import '../model/habit_days.dart';
import '../provider/habits_provider.dart';

/// Logs, or clears, days other than today. Given several [days], it moves on to
/// the next after each clean one.
Future<void> showDaySheet(BuildContext context, {required String habitId, required List<DateTime> days}) {
  return showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
    builder: (_) => _DaySheet(habitId: habitId, days: days),
  );
}

class _DaySheet extends ConsumerStatefulWidget {
  final String habitId;
  final List<DateTime> days;
  const _DaySheet({required this.habitId, required this.days});

  @override
  ConsumerState<_DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends ConsumerState<_DaySheet> {
  var _index = 0;

  DateTime get _day => widget.days[_index];

  Future<void> _logClean() async {
    HapticFeedback.lightImpact();
    await ref.read(habitsProvider.notifier).checkIn(widget.habitId, on: _day);
    if (!mounted) return;
    if (_index + 1 < widget.days.length) {
      setState(() => _index++);
    } else {
      Navigator.pop(context);
    }
  }

  void _logSlip() {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    router.push('/slip/${widget.habitId}?day=${DateFormat('yyyy-MM-dd').format(_day)}');
  }

  Future<void> _clear() async {
    await ref.read(habitsProvider.notifier).clearDay(widget.habitId, _day);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final habit = ref.watch(habitsProvider).asData?.value.where((h) => h.id == widget.habitId).firstOrNull;
    if (habit == null) return const SizedBox.shrink();
    final mark = habit.markOn(_day);
    final status = switch (mark) {
      DayMark.clean => 'Logged as a clean day',
      DayMark.slip => 'Logged as a slip',
      DayMark.none => 'Nothing logged yet',
    };
    final position = widget.days.length > 1 ? ' · ${_index + 1} of ${widget.days.length}' : '';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 0, AppTheme.gutter, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${habit.name}$position', style: context.text.bodyMedium?.copyWith(color: context.muted)),
            const SizedBox(height: 2),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(DateFormat('EEEE, d MMMM').format(_day), style: context.text.headlineMedium),
            ),
            const SizedBox(height: 6),
            Text(status, style: context.text.bodyLarge?.copyWith(color: context.muted)),
            const SizedBox(height: 24),
            if (mark == DayMark.none)
              ChoicePair(
                first: OutlinedButton(onPressed: _logSlip, child: const Text('I slipped')),
                second: FilledButton(onPressed: _logClean, child: const Text("I didn't")),
              )
            else
              OutlinedButton(onPressed: _clear, child: const Text('Clear this day')),
          ],
        ),
      ),
    );
  }
}
