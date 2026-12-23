import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
// The full list: phones may report older names such as Asia/Calcutta, which the
// default list leaves out.
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final notificationServiceProvider = Provider((ref) => NotificationService());

/// The daily reminder, as far as Android is concerned.
class NotificationService {
  static const _dailyId = 0;

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> _init() => _ready ??= () async {
        tz.initializeTimeZones();
        await _plugin.initialize(
          const InitializationSettings(android: AndroidInitializationSettings('ic_notification')),
        );
      }();

  Future<bool> isAllowed() async {
    await _init();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  /// Shows the system prompt if it can still be shown, and returns the outcome.
  Future<bool> requestPermission() async {
    await _init();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  /// Whether the reminder can arrive at the minute. If not, Android may hold it
  /// for up to an hour to save battery.
  Future<bool> isOnTime() async {
    await _init();
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  /// Opens the phone's setting for on-time alarms.
  Future<void> requestOnTime() async {
    await _init();
    await _android?.requestExactAlarmsPermission();
  }

  /// Shows the reminder at [first] and at the same time every day after.
  Future<void> scheduleDaily(DateTime first) async {
    await _init();
    await _plugin.zonedSchedule(
      _dailyId,
      'How did today go?',
      'Take a second to check in.', // Never names a habit: lock screens are public.
      tz.TZDateTime.from(first, await _localZone()),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder_channel',
          'Daily reminder',
          channelDescription: 'A nudge to check in, at the time you choose',
          color: Color(0xFF2D6A4A),
        ),
      ),
      // Asking for an exact alarm without permission would schedule nothing.
      androidScheduleMode:
          await isOnTime() ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDaily() async {
    await _init();
    await _plugin.cancel(_dailyId);
  }

  Future<tz.Location> _localZone() async {
    try {
      return tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier);
    } catch (e) {
      // The same moment expressed in UTC, right until the clocks next change.
      debugPrint('Unknown time zone, scheduling in UTC: $e');
      return tz.UTC;
    }
  }
}
