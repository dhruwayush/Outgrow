import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/services/notification_service.dart';
import '../habits/model/habit.dart';
import '../habits/model/habit_days.dart';
import '../habits/provider/habits_provider.dart';

class Reminder {
  /// Evening, because the question is how the day went.
  static const defaultTime = TimeOfDay(hour: 20, minute: 0);

  final bool wanted;
  final TimeOfDay time;

  /// Whether the phone lets Outgrow show notifications.
  final bool allowed;

  /// Whether it arrives at the minute rather than up to an hour late.
  final bool onTime;

  const Reminder({required this.wanted, required this.time, required this.allowed, required this.onTime});

  bool get isOn => wanted && allowed;

  Reminder copyWith({bool? wanted, TimeOfDay? time, bool? allowed, bool? onTime}) => Reminder(
        wanted: wanted ?? this.wanted,
        time: time ?? this.time,
        allowed: allowed ?? this.allowed,
        onTime: onTime ?? this.onTime,
      );
}

/// When the reminder should next show, or null if there is nothing to ask
/// about. Once every habit is logged for today it waits until tomorrow.
DateTime? nextReminder(List<Habit> habits, TimeOfDay time, DateTime now) {
  if (habits.isEmpty) return null;
  DateTime at(int daysAhead) => DateTime(now.year, now.month, now.day + daysAhead, time.hour, time.minute);
  final isLogged = habits.every((h) => h.markOn(now) != DayMark.none);
  return isLogged || !at(0).isAfter(now) ? at(1) : at(0);
}

final reminderProvider = NotifierProvider<ReminderNotifier, Reminder>(ReminderNotifier.new);

class ReminderNotifier extends Notifier<Reminder> {
  static const _wantedKey = 'reminder_on';
  static const _minutesKey = 'reminder_minutes';

  Box get _box => Hive.box('settings');
  NotificationService get _service => ref.read(notificationServiceProvider);
  Future<void> _queue = Future.value();

  @override
  Reminder build() {
    // Logging, adding or deleting a habit can change when the next one is due.
    ref.listen(habitsProvider, (_, next) {
      if (next.hasValue && !next.isLoading) refresh();
    });
    final minutes = _box.get(_minutesKey) as int?;
    return Reminder(
      wanted: _box.get(_wantedKey, defaultValue: true) as bool,
      time: minutes == null ? Reminder.defaultTime : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      allowed: false,
      onTime: true, // Until the phone says otherwise.
    );
  }

  /// Turns the reminder on or off. False if the phone is blocking notifications.
  Future<bool> setWanted(bool wanted) async {
    await _box.put(_wantedKey, wanted);
    state = state.copyWith(wanted: wanted);
    if (!wanted) {
      await refresh();
      return true;
    }
    return askPermission();
  }

  Future<void> setTime(TimeOfDay time) async {
    await _box.put(_minutesKey, time.hour * 60 + time.minute);
    state = state.copyWith(time: time);
    await refresh();
  }

  /// Asks the phone to allow notifications, unless reminders were turned off.
  Future<bool> askPermission() async {
    if (!state.wanted || !_service.isSupported) return false;
    try {
      await _service.requestPermission();
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
    await refresh();
    return state.allowed;
  }

  /// Opens the phone's setting that lets the reminder arrive at the minute.
  Future<void> askToBeOnTime() async {
    try {
      await _service.requestOnTime();
    } catch (e) {
      debugPrint('On-time alarm request failed: $e');
    }
    await refresh();
  }

  /// Brings the scheduled reminder in line with the settings, the habits and the
  /// phone's current time zone. Runs one at a time so the latest state wins.
  Future<void> refresh() => _queue = _queue.then((_) async {
        if (!_service.isSupported || !ref.mounted) return;
        try {
          final allowed = await _service.isAllowed();
          final onTime = await _service.isOnTime();
          if (!ref.mounted) return;
          state = state.copyWith(allowed: allowed, onTime: onTime);

          final habits = ref.read(habitsProvider).asData?.value;
          if (habits == null) return; // Still loading, or failed: leave it as it is.
          final next = state.isOn ? nextReminder(habits, state.time, DateTime.now()) : null;
          await (next == null ? _service.cancelDaily() : _service.scheduleDaily(next));
        } catch (e) {
          debugPrint('Daily reminder not updated: $e');
        }
      });
}
