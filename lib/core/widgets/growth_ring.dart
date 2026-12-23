import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/habits/model/habit_days.dart';
import '../theme/theme.dart';

/// A habit's last 30 days as a vine growing round a ring.
///
/// Each clean day grows a green leaf. A slip grows a smaller amber one, and the
/// vine carries on past it. Days with nothing logged leave a bare node.
class GrowthRing extends StatefulWidget {
  static const int slots = 30;

  final List<DayMark> marks;
  final double size;
  final Widget? child;

  /// Draws the vine in from the start when first shown.
  final bool growIn;

  /// Read out by screen readers in place of the drawing.
  final String? semanticLabel;

  /// Colours for use on [AppTheme.deepForest].
  final bool onDark;

  const GrowthRing({
    super.key,
    required this.marks,
    required this.size,
    this.child,
    this.growIn = false,
    this.semanticLabel,
    this.onDark = false,
  });

  @override
  State<GrowthRing> createState() => _GrowthRingState();
}

class _GrowthRingState extends State<GrowthRing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, value: 1);
  bool _onlyLast = false;
  bool _started = false;

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.growIn && !_reduceMotion) _play(onlyLast: false);
  }

  @override
  void didUpdateWidget(GrowthRing old) {
    super.didUpdateWidget(old);
    final before = old.marks.isEmpty ? DayMark.none : old.marks.last;
    final after = widget.marks.isEmpty ? DayMark.none : widget.marks.last;
    if (before == DayMark.none && after != DayMark.none && !_reduceMotion) _play(onlyLast: true);
  }

  void _play({required bool onlyLast}) {
    _onlyLast = onlyLast;
    _controller
      ..duration = Duration(milliseconds: onlyLast ? 600 : 1100)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leaves = context.leaves;
    return Semantics(
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _GrowthRingPainter(
            marks: widget.marks,
            progress: _controller,
            onlyLast: _onlyLast,
            clean: widget.onDark ? AppTheme.deepForestLeaf : leaves.clean,
            slip: widget.onDark ? const Color(0xFFE8B75A) : leaves.slip,
            track: widget.onDark ? const Color(0xFF356149) : leaves.track,
          ),
          child: widget.child == null ? null : Center(child: widget.child),
        ),
      ),
    );
  }
}

class _GrowthRingPainter extends CustomPainter {
  final List<DayMark> marks;
  final Animation<double> progress;
  final bool onlyLast;
  final Color clean;
  final Color slip;
  final Color track;

  _GrowthRingPainter({
    required this.marks,
    required this.progress,
    required this.onlyLast,
    required this.clean,
    required this.slip,
    required this.track,
  }) : super(repaint: progress);

  static const _step = 2 * math.pi / GrowthRing.slots;

  /// How many days behind the growing tip a leaf takes to open.
  static const _leafLag = 3;

  /// The vine is rooted at the bottom, like the stem in the logo.
  static const _root = math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = size.center(Offset.zero);
    final radius = s * 0.41;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.02;

    canvas.drawCircle(center, radius, stroke..color = track);

    final visible = marks.sublist(math.max(0, marks.length - GrowthRing.slots));
    // The vine reaches as far as the last day with something logged.
    final count = visible.lastIndexWhere((m) => m != DayMark.none) + 1;
    if (count == 0) return;

    // Position of the growing tip, counted in days.
    final eased = Curves.easeInOutCubic.transform(progress.value);
    // It runs past the end so the last leaves have time to open fully.
    final tip = onlyLast ? count - 1 + eased : (count + _leafLag) * eased;

    if (tip > 0) {
      canvas.drawArc(rect, _root, _step * math.min(tip, count.toDouble()), false, stroke..color = clean);
    }

    for (var i = 0; i < count; i++) {
      final growth = onlyLast
          ? (i < count - 1 ? 1.0 : Curves.easeOutBack.transform(progress.value))
          : ((tip - i) / _leafLag).clamp(0.0, 1.0);
      if (growth <= 0) continue;
      _drawDay(canvas, center, radius, s, i, visible[i], growth);
    }
  }

  void _drawDay(Canvas canvas, Offset center, double radius, double s, int i, DayMark mark, double growth) {
    final angle = _root + _step * (i + 0.5);
    canvas
      ..save()
      ..translate(center.dx + radius * math.cos(angle), center.dy + radius * math.sin(angle))
      // Local x now points along the vine, in the direction it grows, and
      // negative y points out of the ring.
      ..rotate(angle + math.pi / 2);

    if (mark == DayMark.none) {
      canvas.drawCircle(Offset.zero, s * 0.014 * growth, Paint()..color = track);
      canvas.restore();
      return;
    }

    final outward = i.isEven;
    final isClean = mark == DayMark.clean;
    final length = s * (isClean ? 0.125 : 0.1) * growth;
    final width = s * (isClean ? 0.055 : 0.05) * growth;
    // Slips droop back towards the root so they read by shape, not just colour.
    final lean = isClean ? 0.75 : 2.2;
    canvas.rotate(outward ? -lean : lean);
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.35, -width, length, 0)
      ..quadraticBezierTo(length * 0.35, width, 0, 0)
      ..close();
    canvas.drawPath(leaf, Paint()..color = isClean ? clean : slip);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GrowthRingPainter old) =>
      old.marks != marks || old.onlyLast != onlyLast || old.clean != clean || old.slip != slip || old.track != track;
}
