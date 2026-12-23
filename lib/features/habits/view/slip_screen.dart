import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/growth_ring.dart';
import '../../../core/widgets/page_body.dart';
import '../model/habit_days.dart';
import '../provider/habits_provider.dart';

class SlipScreen extends ConsumerStatefulWidget {
  final String habitId;

  /// The day being filled in, or null for today.
  final DateTime? day;
  const SlipScreen({super.key, required this.habitId, this.day});

  @override
  ConsumerState<SlipScreen> createState() => _SlipScreenState();
}

class _SlipScreenState extends ConsumerState<SlipScreen> {
  static const _triggers = ['Stress', 'Boredom', 'Social pressure', 'Tired', 'Just felt like it'];

  final _noteController = TextEditingController();
  final Set<String> _selected = {};

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _logSlip() async {
    final note = _noteController.text.trim();
    try {
      await ref.read(habitsProvider.notifier).slip(
            widget.habitId,
            _triggers.where(_selected.contains).join(', '),
            note: note.isEmpty ? null : note,
            on: widget.day,
          );
      if (mounted) context.pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("The slip wasn't saved. Try again.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final habit = ref.watch(habitsProvider).asData?.value.where((h) => h.id == widget.habitId).firstOrNull;
    final marks = habit?.recentMarks() ?? const <DayMark>[];
    // The ring as it will look once this is logged.
    final now = DateTime.now();
    final day = widget.day ?? now;
    final preview = [
      for (final (i, mark) in marks.indexed)
        isSameDay(addDays(now, i + 1 - marks.length), day) ? DayMark.slip : mark,
    ];

    return Scaffold(
      appBar: AppBar(leading: const CloseButton()),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageBody(
                padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 0, AppTheme.gutter, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text('It happens.', style: context.text.headlineLarge),
                        ),
                      ),
                      if (!context.hasLargeText) GrowthRing(marks: preview, size: 104, growIn: true, semanticLabel: ''),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${dayName(day)} adds an amber leaf. Every clean day you have logged stays on the ring.',
                    style: context.text.bodyLarge?.copyWith(color: context.muted),
                  ),
                  const SizedBox(height: 28),
                  Text('What set it off?', style: context.text.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 2, // Chips already pad themselves to a 48dp target.
                    children: [
                      for (final trigger in _triggers)
                        FilterChip(
                          label: Text(trigger),
                          labelStyle: context.text.labelLarge?.copyWith(
                            color: _selected.contains(trigger) ? context.colors.onPrimary : context.colors.onSurface,
                          ),
                          selected: _selected.contains(trigger),
                          onSelected: (on) => setState(() => on ? _selected.add(trigger) : _selected.remove(trigger)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text('Anything you noticed?', style: context.text.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    minLines: 3,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(hintText: 'Around 4pm I felt…'),
                  ),
                  const SizedBox(height: 8),
                  Text('Both are optional.', style: context.text.bodySmall),
                ],
              ),
            ),
            BottomAction(child: FilledButton(onPressed: _logSlip, child: const Text('Log slip'))),
          ],
        ),
      ),
    );
  }
}
