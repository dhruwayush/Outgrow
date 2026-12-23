import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/theme.dart';

enum _Phase {
  inhale('Breathe in', 4),
  hold('Hold', 7),
  exhale('Breathe out', 8);

  final String label;
  final int seconds;
  const _Phase(this.label, this.seconds);
}

/// Four rounds of 4-7-8 breathing, led by a flower that opens and closes.
class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends State<BreathingScreen> with SingleTickerProviderStateMixin {
  static const _rounds = 4;
  static final _roundSeconds = _Phase.values.fold(0, (sum, p) => sum + p.seconds);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(seconds: _roundSeconds * _rounds),
    // The motion is the instruction here, so it keeps real time regardless.
    animationBehavior: AnimationBehavior.preserve,
  );
  _Phase? _lastPhase;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_onTick)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) setState(() {});
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// A tap on each change of phase, so it can be followed with eyes closed.
  void _onTick() {
    final phase = _position.phase;
    if (phase != _lastPhase) {
      _lastPhase = phase;
      HapticFeedback.lightImpact();
    }
  }

  ({int round, _Phase phase, double progress}) get _position {
    final elapsed = _controller.value * _roundSeconds * _rounds;
    final round = math.min(elapsed ~/ _roundSeconds, _rounds - 1);
    var inRound = elapsed - round * _roundSeconds;
    for (final phase in _Phase.values) {
      if (inRound < phase.seconds) return (round: round, phase: phase, progress: inRound / phase.seconds);
      inRound -= phase.seconds;
    }
    return (round: round, phase: _Phase.exhale, progress: 1);
  }

  @override
  Widget build(BuildContext context) {
    final finished = _controller.isCompleted;
    final title = context.text.headlineLarge?.copyWith(color: AppTheme.onDeepForest);
    final caption = context.text.bodyLarge?.copyWith(color: AppTheme.onDeepForestMuted);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.deepForest,
        body: SafeArea(
          child: Column(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(padding: EdgeInsets.all(4), child: CloseButton(color: AppTheme.onDeepForest)),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final (:round, :phase, :progress) = _position;
                    final eased = Curves.easeInOutSine.transform(progress);
                    final open = switch (phase) {
                      _Phase.inhale => eased,
                      _Phase.hold => 1.0,
                      _Phase.exhale => 1 - eased,
                    };
                    final secondsLeft = math.max(1, (phase.seconds * (1 - progress)).ceil());

                    return Column(
                      children: [
                        const Spacer(),
                        Semantics(
                          liveRegion: true,
                          child: Text(finished ? 'Nicely done.' : phase.label, style: title),
                        ),
                        const SizedBox(height: 8),
                        Text(finished ? 'Four rounds complete' : 'Round ${round + 1} of $_rounds', style: caption),
                        const SizedBox(height: 24),
                        Flexible(
                          flex: 6,
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: CustomPaint(
                              painter: _FlowerPainter(open: open),
                              child: finished
                                  ? null
                                  : Center(
                                      child: ExcludeSemantics(
                                        child: Text(
                                          '$secondsLeft',
                                          textScaler: TextScaler.noScaling,
                                          style: context.text.displayMedium?.copyWith(color: AppTheme.deepForest),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppTheme.gutter, 8, AppTheme.gutter, 16),
                child: finished
                    ? FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.onDeepForest,
                          foregroundColor: AppTheme.deepForest,
                        ),
                        onPressed: () => context.pop(),
                        child: const Text('Done'),
                      )
                    : Text("Close your eyes if you like. You'll feel a tap at each change.", style: caption, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlowerPainter extends CustomPainter {
  /// 0 is a closed bud, 1 a flower in full bloom.
  final double open;
  const _FlowerPainter({required this.open});

  static const _petals = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final reach = size.shortestSide * (0.24 + 0.23 * open);
    final width = reach * 0.42;

    final petal = Path()
      ..moveTo(0, 0)
      ..cubicTo(reach * 0.3, -width, reach * 0.75, -width * 0.8, reach, 0)
      ..cubicTo(reach * 0.75, width * 0.8, reach * 0.3, width, 0, 0)
      ..close();
    final paint = Paint()..color = AppTheme.deepForestLeaf.withValues(alpha: 0.42);

    for (var i = 0; i < _petals; i++) {
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        // A slight turn as it opens, like a bud unfurling.
        ..rotate(i * 2 * math.pi / _petals - math.pi / 2 + open * 0.3)
        ..drawPath(petal, paint)
        ..restore();
    }
    canvas.drawCircle(center, size.shortestSide * 0.13, Paint()..color = AppTheme.onDeepForest);
  }

  @override
  bool shouldRepaint(_FlowerPainter old) => old.open != open;
}
