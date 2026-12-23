import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/page_body.dart';
import '../../gamification/badges_provider.dart';
import '../model/habit_days.dart';

/// Three minutes to wait out an urge. The wave settles as the time runs down.
class UrgesScreen extends ConsumerStatefulWidget {
  const UrgesScreen({super.key});

  @override
  ConsumerState<UrgesScreen> createState() => _UrgesScreenState();
}

class _UrgesScreenState extends ConsumerState<UrgesScreen> with SingleTickerProviderStateMixin {
  static const _length = Duration(minutes: 3);

  late final AnimationController _timer = AnimationController(
    vsync: this,
    duration: _length,
    // It is a clock, so it must run in real time even with animations off.
    animationBehavior: AnimationBehavior.preserve,
  );
  final Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    _timer
      ..addStatusListener((status) {
        if (status != AnimationStatus.completed) return;
        HapticFeedback.mediumImpact();
        _rodeItOut();
        setState(() {});
      })
      ..forward();
  }

  @override
  void dispose() {
    _timer.dispose();
    super.dispose();
  }

  void _rodeItOut() => ref.read(badgesProvider.notifier).unlock('urge_surfer');

  void _toggle(String id) {
    setState(() => _done.contains(id) ? _done.remove(id) : _done.add(id));
    if (_done.contains(id)) _rodeItOut();
  }

  void _restart() {
    _timer.forward(from: 0);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final finished = _timer.isCompleted;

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
                    child: Text(finished ? 'You rode it out.' : 'Ride the wave.', style: context.text.headlineLarge),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    finished
                        ? 'If it is still there, take another three minutes.'
                        : 'Urges rise, peak and fade. Stay with this one for three minutes.',
                    style: context.text.bodyLarge?.copyWith(color: context.muted),
                  ),
                  const SizedBox(height: 20),
                  _WaveTimer(timer: _timer, length: _length),
                  if (finished) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: _restart, child: const Text('Another three minutes')),
                  ],
                  const SizedBox(height: 28),
                  Text('While you wait', style: context.text.titleMedium),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.air, color: context.colors.primary),
                          title: Text('Breathe', style: context.text.titleMedium),
                          subtitle: const Text('Follow four slow rounds'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            _rodeItOut();
                            context.push('/urges/breathe');
                          },
                        ),
                        const Divider(indent: 16, endIndent: 16),
                        _CheckTile(
                          icon: Icons.water_drop_outlined,
                          title: 'Drink some water',
                          subtitle: 'A full glass, slowly',
                          done: _done.contains('water'),
                          onChanged: () => _toggle('water'),
                        ),
                        const Divider(indent: 16, endIndent: 16),
                        _CheckTile(
                          icon: Icons.directions_walk,
                          title: 'Move somewhere else',
                          subtitle: 'Another room, or outside',
                          done: _done.contains('move'),
                          onChanged: () => _toggle('move'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            BottomAction(
              child: FilledButton(
                onPressed: () {
                  _rodeItOut();
                  context.pop();
                },
                child: const Text('The urge has passed'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;
  final VoidCallback onChanged;

  const _CheckTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.done,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: done,
      onChanged: (_) => onChanged(),
      secondary: Icon(icon, color: context.colors.primary),
      title: Text(title, style: context.text.titleMedium),
      subtitle: Text(subtitle),
    );
  }
}

class _WaveTimer extends StatelessWidget {
  final AnimationController timer;
  final Duration length;
  const _WaveTimer({required this.timer, required this.length});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: ColoredBox(
        color: AppTheme.deepForest,
        child: SizedBox(
          height: 220,
          child: AnimatedBuilder(
            animation: timer,
            builder: (context, _) {
              final left = (length.inSeconds * (1 - timer.value)).ceil();
              final minutes = left ~/ 60;
              final seconds = left % 60;
              return CustomPaint(
                painter: _WavePainter(
                  seconds: still ? 0 : timer.value * length.inSeconds,
                  strength: 1 - timer.value,
                ),
                child: Align(
                  alignment: const Alignment(0, -0.55),
                  child: Text(
                    '$minutes:${seconds.toString().padLeft(2, '0')}',
                    semanticsLabel: '${countOf(minutes, 'minute')} ${countOf(seconds, 'second')} left',
                    textScaler: TextScaler.noScaling,
                    style: context.text.displayLarge?.copyWith(
                      color: AppTheme.onDeepForest,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  /// Time since the start, which moves the waves along.
  final double seconds;

  /// 1 at the start of the urge, 0 once it has passed.
  final double strength;

  const _WavePainter({required this.seconds, required this.strength});

  @override
  void paint(Canvas canvas, Size size) {
    const layers = [
      (color: Color(0xFF2A5F44), level: 0.60, waves: 1.1, speed: 0.55, phase: 0.0),
      (color: Color(0xFF3B7A59), level: 0.70, waves: 1.4, speed: 0.75, phase: 2.1),
      (color: Color(0xFF559A74), level: 0.82, waves: 1.0, speed: 0.95, phase: 4.0),
    ];
    for (final layer in layers) {
      final amplitude = size.height * (0.012 + 0.088 * strength);
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width + 4; x += 4) {
        final angle = x / size.width * layer.waves * 2 * math.pi + seconds * layer.speed + layer.phase;
        path.lineTo(x, size.height * layer.level + amplitude * math.sin(angle));
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = layer.color);
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.seconds != seconds || old.strength != strength;
}
