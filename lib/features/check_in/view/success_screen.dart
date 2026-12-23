import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/growth_ring.dart';
import '../../../core/widgets/page_body.dart';
import '../../habits/model/habit.dart';
import '../../habits/model/habit_days.dart';

/// Shown when a clean day brings a streak to one of the milestone lengths.
class SuccessScreen extends StatelessWidget {
  final Habit habit;

  const SuccessScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    final streak = habit.currentStreak;
    final still = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.deepForest,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppTheme.gutter),
                    child: Column(
                      children: [
                        GrowthRing(
                          marks: habit.recentMarks(),
                          size: 288,
                          growIn: true,
                          onDark: true,
                          semanticLabel: '',
                          child: Lottie.asset(
                            'assets/animations/lotus_flower.json',
                            height: 136,
                            repeat: false,
                            animate: !still,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          habit.cleanDays.length == 1 ? 'Your first clean day.' : '$streak clean days in a row.',
                          style: context.text.headlineLarge?.copyWith(color: AppTheme.onDeepForest),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          habit.name,
                          style: context.text.bodyLarge?.copyWith(color: AppTheme.onDeepForestMuted),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              BottomAction(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.onDeepForest,
                    foregroundColor: AppTheme.deepForest,
                  ),
                  onPressed: () => context.pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
