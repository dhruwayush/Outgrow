import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/theme.dart';
import '../model/habit.dart';
import '../model/habit_days.dart';
import 'day_sheet.dart';

/// A month of a habit's log, browsable back to the month it began. Tapping a
/// day fills it in or clears it.
class HabitCalendar extends StatefulWidget {
  final Habit habit;
  const HabitCalendar({super.key, required this.habit});

  @override
  State<HabitCalendar> createState() => _HabitCalendarState();
}

class _HabitCalendarState extends State<HabitCalendar> {
  late DateTime _month = _monthOf(DateTime.now());

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

  void _move(int by) => setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final firstWeekday = material.firstDayOfWeekIndex; // 0 is Sunday.
    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    final blanks = (_month.weekday % 7 - firstWeekday + 7) % 7;
    final firstDay = widget.habit.firstDay;
    final now = DateTime.now();
    final canGoBack = _month.isAfter(_monthOf(firstDay));
    final canGoForward = _month.isBefore(_monthOf(now));

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: canGoBack ? () => _move(-1) : null,
                  tooltip: 'Previous month',
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    DateFormat('MMMM yyyy').format(_month),
                    style: context.text.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  onPressed: canGoForward ? () => _move(1) : null,
                  tooltip: 'Next month',
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Text(
                        material.narrowWeekdays[(firstWeekday + i) % 7],
                        style: context.text.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < blanks; i++) const SizedBox.shrink(),
                for (var i = 0; i < daysInMonth; i++)
                  if (addDays(_month, i) case final day)
                    _DayCell(
                      date: day,
                      mark: widget.habit.markOn(day),
                      onTap: day.isBefore(firstDay) || day.isAfter(now)
                          ? null
                          : () => showDaySheet(context, habitId: widget.habit.id, days: [day]),
                    ),
              ],
            ),
            const SizedBox(height: 12),
            ExcludeSemantics(
              child: Wrap(
                spacing: 20,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  _LegendItem(color: context.leaves.clean, filled: true, label: 'Clean'),
                  _LegendItem(color: context.leaves.slip, filled: false, label: 'Slip'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('Tap a day to fill it in or change it.', style: context.text.bodySmall, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final DayMark mark;

  /// Null for days that can't have anything logged.
  final VoidCallback? onTap;
  const _DayCell({required this.date, required this.mark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final leaves = context.leaves;
    final now = DateTime.now();
    final isToday = isSameDay(date, now);

    final (Color? fill, Color? border, Color ink) = switch (mark) {
      DayMark.clean => (leaves.cleanSoft, null, context.colors.onPrimaryContainer),
      DayMark.slip => (null, leaves.slip, leaves.onSlipSoft),
      DayMark.none => (null, null, onTap == null ? context.muted.withValues(alpha: 0.6) : context.colors.onSurface),
    };
    final status = switch (mark) {
      DayMark.clean => ', clean',
      DayMark.slip => ', slip',
      DayMark.none => onTap == null ? '' : ', not logged',
    };

    return Semantics(
      label: '${DateFormat('d MMMM').format(date)}$status',
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: border == null ? null : Border.all(color: border, width: 2),
            ),
            child: Text(
              '${date.day}',
              textScaler: TextScaler.noScaling,
              style: context.text.labelMedium?.copyWith(
                color: ink,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w600,
                decoration: isToday ? TextDecoration.underline : null,
                decorationColor: ink,
                decorationThickness: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final bool filled;
  final String label;
  const _LegendItem({required this.color, required this.filled, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: filled ? context.leaves.cleanSoft : null,
            shape: BoxShape.circle,
            border: filled ? null : Border.all(color: color, width: 2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: context.text.bodySmall),
      ],
    );
  }
}
