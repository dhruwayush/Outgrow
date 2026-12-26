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

/// The daily reminder, as far as the phone is concerned.
class NotificationService {
  static const _title = 'How did today go?';
  static const _body = 'Take a second to check in.'; // Never names a habit: lock screens are public.

  /// How many days of reminders an iPhone is given at a time. iOS keeps at most
  /// 64 waiting, and they are topped up each time the app is opened.
  static const iosDays = 60;

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  bool get isSupported => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || _isIOS);

  bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  Future<void> _init() => _ready ??= () async {
        tz.initializeTimeZones();
        await _plugin.initialize(
          const InitializationSettings(
            android: AndroidInitializationSettings('ic_notification'),
            // Asked for later, once there is a habit to be reminded about.
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestSoundPermission: false,
              requestBadgePermission: false,
            ),
          ),
        );
      }();

  Future<bool> isAllowed() async {
    await _init();
    if (_isIOS) return (await _ios?.checkPermissions())?.isEnabled ?? false;
    return await _android?.areNotificationsEnabled() ?? false;
  }

  /// Shows the system prompt if it can still be shown, and returns the outcome.
  Future<bool> requestPermission() async {
    await _init();
    if (_isIOS) return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  /// Whether the reminder can arrive at the minute. If not, Android may hold it
  /// for up to an hour to save battery. An iPhone never does.
  Future<bool> isOnTime() async {
    if (_isIOS) return true;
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
    final zone = await _localZone();
    final start = tz.TZDateTime.from(first, zone);
    if (_isIOS) {
      // A repeating iPhone reminder ignores its first date, so it would still
      // ask today after today was logged. One for each day doesn't.
      for (var i = 0; i < iosDays; i++) {
        await _schedule(i, tz.TZDateTime(zone, start.year, start.month, start.day + i, start.hour, start.minute));
      }
    } else {
      await _schedule(0, start, repeat: DateTimeComponents.time);
    }
  }

  Future<void> _schedule(int id, tz.TZDateTime when, {DateTimeComponents? repeat}) async => _plugin.zonedSchedule(
        id,
        _title,
        _body,
        when,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_reminder_channel',
            'Daily reminder',
            channelDescription: 'A nudge to check in, at the time you choose',
            color: Color(0xFF2D6A4A),
          ),
          iOS: DarwinNotificationDetails(presentBadge: false),
        ),
        // Asking for an exact alarm without permission would schedule nothing.
        androidScheduleMode:
            await isOnTime() ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: repeat,
      );

  Future<void> cancelDaily() async {
    await _init();
    await _plugin.cancelAll();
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
