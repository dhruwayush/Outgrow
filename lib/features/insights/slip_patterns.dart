import '../habits/model/habit.dart';
import '../habits/model/habit_days.dart';

/// What all logged slips, across habits, have in common.
class SlipPatterns {
  static const timesOfDay = [
    (label: 'Morning', hours: '6am–12pm'),
    (label: 'Afternoon', hours: '12–5pm'),
    (label: 'Evening', hours: '5–9pm'),
    (label: 'Night', hours: '9pm–6am'),
  ];

  final int slips;
  final int cleanDays;

  /// Most common first.
  final List<(String, int)> triggers;

  /// Counts in the order of [timesOfDay], leaving out slips filled in later.
  final List<int> byTime;

  const SlipPatterns._(this.slips, this.cleanDays, this.triggers, this.byTime);

  factory SlipPatterns.of(List<Habit> habits) {
    final counts = <String, int>{};
    final byTime = List.filled(timesOfDay.length, 0);
    var slips = 0;

    for (final event in habits.expand((h) => h.slipEvents)) {
      slips++;
      if (event.timeKnown) byTime[_timeIndex(event.date.hour)]++;
      for (final trigger in event.triggers.split(', ').where((t) => t.isNotEmpty)) {
        counts[trigger] = (counts[trigger] ?? 0) + 1;
      }
    }

    return SlipPatterns._(
      slips,
      habits.fold(0, (sum, h) => sum + h.cleanDays.length),
      [for (final e in counts.entries) (e.key, e.value)]..sort((a, b) => b.$2.compareTo(a.$2)),
      byTime,
    );
  }

  static int _timeIndex(int hour) => switch (hour) {
        >= 6 && < 12 => 0,
        >= 12 && < 17 => 1,
        >= 17 && < 21 => 2,
        _ => 3,
      };

  /// The one trigger seen more than any other, or null if it's a tie.
  String? get topTrigger {
    if (triggers.isEmpty) return null;
    if (triggers.length > 1 && triggers[1].$2 == triggers[0].$2) return null;
    return triggers.first.$1;
  }

  /// Index into [timesOfDay] of the clear peak, or null if it's a tie.
  int? get peakTime {
    final most = byTime.reduce((a, b) => a > b ? a : b);
    if (most == 0 || byTime.where((n) => n == most).length > 1) return null;
    return byTime.indexOf(most);
  }
}
