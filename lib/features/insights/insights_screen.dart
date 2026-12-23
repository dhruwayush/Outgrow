import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/growth_ring.dart';
import '../../core/widgets/page_body.dart';
import '../habits/model/habit_days.dart';
import '../habits/provider/habits_provider.dart';
import 'slip_patterns.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(habitsProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => LoadError(onRetry: () => ref.invalidate(habitsProvider)),
          data: (habits) {
            final patterns = SlipPatterns.of(habits);
            return PageBody(
              children: [
                Semantics(header: true, child: Text('Insights', style: context.text.headlineLarge)),
                const SizedBox(height: 8),
                if (patterns.slips == 0)
                  _NothingYet(cleanDays: patterns.cleanDays)
                else ...[
                  Text(
                    '${countOf(patterns.cleanDays, 'clean day')} and ${countOf(patterns.slips, 'slip')} logged so far.',
                    style: context.text.bodyLarge?.copyWith(color: context.muted),
                  ),
                  const SizedBox(height: 24),
                  if (patterns.byTime.any((n) => n > 0)) ...[
                    _TimeChart(patterns: patterns),
                    const SizedBox(height: 16),
                  ],
                  if (patterns.triggers.isNotEmpty) _TriggerChart(patterns: patterns),
                ],
              ],
            );
          },
        );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String caption;
  final Widget child;
  const _ChartCard({required this.title, required this.caption, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: context.text.titleLarge),
            const SizedBox(height: 2),
            Text(caption, style: context.text.bodySmall),
            const SizedBox(height: 20),
            child,
          ],
        ),
      ),
    );
  }
}

class _TimeChart extends StatelessWidget {
  static const _plotHeight = 112.0;

  final SlipPatterns patterns;
  const _TimeChart({required this.patterns});

  @override
  Widget build(BuildContext context) {
    final peak = patterns.peakTime;
    final most = patterns.byTime.reduce((a, b) => a > b ? a : b);
    const times = SlipPatterns.timesOfDay;

    return _ChartCard(
      title: peak == null ? 'When slips happen' : 'Most slips come ${_inThe(times[peak].label)}',
      caption: 'Slips by the time you logged them',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, time) in times.indexed)
            Expanded(
              child: Semantics(
                label: '${time.label}, ${countOf(patterns.byTime[i], 'slip')}',
                excludeSemantics: true,
                child: Column(
                  children: [
                    Container(
                      height: _plotHeight + 24,
                      alignment: Alignment.bottomCenter,
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.colors.outlineVariant))),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${patterns.byTime[i]}', style: context.text.labelLarge, textScaler: TextScaler.noScaling),
                          const SizedBox(height: 4),
                          Container(
                            width: 24,
                            height: _plotHeight * 0.9 * patterns.byTime[i] / most,
                            decoration: BoxDecoration(
                              color: context.leaves.slip,
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(time.label, style: context.text.labelSmall, textScaler: TextScaler.noScaling)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        time.hours,
                        style: context.text.labelSmall?.copyWith(color: context.muted),
                        textScaler: TextScaler.noScaling,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _inThe(String time) => time == 'Night' ? 'at night' : 'in the ${time.toLowerCase()}';
}

class _TriggerChart extends StatelessWidget {
  final SlipPatterns patterns;
  const _TriggerChart({required this.patterns});

  @override
  Widget build(BuildContext context) {
    final top = patterns.topTrigger;
    final most = patterns.triggers.first.$2;

    return _ChartCard(
      title: top == null ? 'What sets them off' : '$top comes up most',
      caption: 'Times you picked each trigger',
      child: Column(
        children: [
          for (final (trigger, count) in patterns.triggers)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(trigger, style: context.text.labelLarge)),
                        Text('$count', style: context.text.labelLarge),
                      ],
                    ),
                    const SizedBox(height: 6),
                    FractionallySizedBox(
                      widthFactor: count / most,
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: context.leaves.slip,
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NothingYet extends StatelessWidget {
  final int cleanDays;
  const _NothingYet({required this.cleanDays});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Column(
        children: [
          GrowthRing(
            marks: List.filled(cleanDays.clamp(0, GrowthRing.slots), DayMark.clean),
            size: 160,
            semanticLabel: '',
          ),
          const SizedBox(height: 24),
          Text(
            cleanDays == 0 ? 'Nothing logged yet' : 'No slips to learn from yet',
            style: context.text.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'If you log a slip, the time of day and what set it off show up here.',
            style: context.text.bodyLarge?.copyWith(color: context.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
