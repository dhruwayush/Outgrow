import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../reminders/reminder_provider.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/page_body.dart';
import '../model/habit_category.dart';
import '../provider/habits_provider.dart';

class CreateHabitScreen extends ConsumerStatefulWidget {
  const CreateHabitScreen({super.key});

  @override
  ConsumerState<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends ConsumerState<CreateHabitScreen> {
  final _nameController = TextEditingController();
  HabitCategory? _category;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _pick(HabitCategory category) {
    // Only replace the name if it came from a suggestion, never typed text.
    final name = _nameController.text.trim();
    final isSuggested = name.isEmpty || HabitCategory.values.any((c) => c.label == name);
    setState(() => _category = category);
    if (isSuggested) _nameController.text = category == HabitCategory.other ? '' : category.label;
  }

  Future<void> _addHabit() async {
    final reminder = ref.read(reminderProvider.notifier);
    final isFirst = ref.read(habitsProvider).asData?.value.isEmpty ?? false;
    await ref.read(habitsProvider.notifier).addHabit(
          _nameController.text.trim(),
          (_category ?? HabitCategory.other).key,
        );
    if (mounted) context.pop();
    // Asked for here, once there is something to be reminded about.
    if (isFirst) await reminder.askPermission();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const CloseButton()),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageBody(
                padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 0, AppTheme.gutter, 24),
                children: [
                  Semantics(
                    header: true,
                    child: Text('What do you want to outgrow?', style: context.text.headlineLarge),
                  ),
                  const SizedBox(height: 24),
                  Text('Pick one', style: context.text.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 2, // Chips already pad themselves to a 48dp target.
                    children: [
                      for (final category in HabitCategory.values)
                        ChoiceChip(
                          avatar: Icon(
                            category.icon,
                            size: 18,
                            color: _category == category ? context.colors.onPrimary : context.colors.primary,
                          ),
                          label: Text(category.label),
                          labelStyle: context.text.labelLarge?.copyWith(
                            color: _category == category ? context.colors.onPrimary : context.colors.onSurface,
                          ),
                          selected: _category == category,
                          onSelected: (_) => _pick(category),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text('Name it your way', style: context.text.titleMedium),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(hintText: 'Late-night scrolling'),
                  ),
                ],
              ),
            ),
            BottomAction(
              child: ValueListenableBuilder(
                valueListenable: _nameController,
                builder: (_, value, _) => FilledButton(
                  onPressed: value.text.trim().isEmpty ? null : _addHabit,
                  child: const Text('Add habit'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
