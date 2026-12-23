import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/growth_ring.dart';
import '../../core/widgets/page_body.dart';
import '../backup/backup_actions.dart';
import '../check_in/view/check_in_actions.dart';
import '../habits/model/habit.dart';
import '../habits/model/habit_category.dart';
import '../habits/model/habit_days.dart';
import '../habits/provider/habits_provider.dart';
import '../insights/insights_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) resumeRestore(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: const [_TodayView(), InsightsScreen(), ProfileScreen()],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.eco_outlined), selectedIcon: Icon(Icons.eco), label: 'Today'),
          NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class _TodayView extends ConsumerWidget {
  const _TodayView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(habitsProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => LoadError(onRetry: () => ref.invalidate(habitsProvider)),
          data: (habits) => habits.isEmpty ? const _NoHabits() : _HabitList(habits: habits),
        );
  }
}

class _HabitList extends StatelessWidget {
  final List<Habit> habits;
  const _HabitList({required this.habits});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final waiting = habits.where((h) => h.markOn(now) == DayMark.none).length;

    return PageBody(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(DateFormat('EEEE, d MMMM').format(now), style: context.text.bodyMedium?.copyWith(color: context.muted)),
            ),
            IconButton.filledTonal(
              onPressed: () => context.push('/create-habit'),
              tooltip: 'Add a habit',
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(
            waiting == 0 ? "That's today logged." : '${countOf(waiting, 'check-in')} left today',
            style: context.text.headlineLarge,
          ),
        ),
        const SizedBox(height: 20),
        const _UrgeBanner(),
        const SizedBox(height: 16),
        for (final habit in habits) ...[
          _HabitCard(key: ValueKey(habit.id), habit: habit),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

/// Help with an urge is the one thing here that can't wait, so it sits above
/// the check-ins rather than inside a habit.
class _UrgeBanner extends StatelessWidget {
  const _UrgeBanner();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.deepForest,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/urges'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              const Icon(Icons.waves, color: AppTheme.deepForestLeaf),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "I'm feeling an urge",
                  style: context.text.titleMedium?.copyWith(color: AppTheme.onDeepForest),
                ),
              ),
              const Icon(Icons.arrow_forward, size: 20, color: AppTheme.onDeepForestMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  final Habit habit;
  const _HabitCard({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final streak = habit.currentStreak;

    return Card(
      child: InkWell(
        onTap: () => context.push('/habit/${habit.id}'),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  GrowthRing(
                    marks: habit.recentMarks(),
                    size: context.hasLargeText ? 64 : 96,
                    growIn: true,
                    semanticLabel: '',
                    child: Icon(HabitCategory.fromKey(habit.category).icon, size: context.hasLargeText ? 20 : 26, color: context.muted),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(habit.name, style: context.text.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          switch (streak) {
                            0 when habit.missedDays().isNotEmpty => 'Fill in the missing days to pick up your run',
                            0 => 'Ready for a fresh start',
                            _ => '${countOf(streak, 'clean day')} in a row',
                          },
                          style: context.text.bodyMedium,
                        ),
                        if (habit.bestStreak > streak)
                          Text('Best run: ${countOf(habit.bestStreak, 'day')}', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  if (!context.hasLargeText) Icon(Icons.chevron_right, color: context.muted),
                ],
              ),
              const SizedBox(height: 16),
              CheckInActions(habit: habit),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoHabits extends ConsumerWidget {
  const _NoHabits();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const GrowthRing(marks: [], size: 160, semanticLabel: ''),
                    const SizedBox(height: 28),
                    Text('What do you want to outgrow?', style: context.text.headlineMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    Text(
                      'Add one habit. Each day you go without it grows a leaf on its ring.',
                      style: context.text.bodyLarge?.copyWith(color: context.muted),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    FilledButton(onPressed: () => context.push('/create-habit'), child: const Text('Add a habit')),
                    const SizedBox(height: 8),
                    TextButton(onPressed: () => restoreBackup(context, ref), child: const Text('Restore a backup')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
