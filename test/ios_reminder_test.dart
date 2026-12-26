import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outgrow/core/services/notification_service.dart';

/// What the app asks an iPhone to do, in the order it asks.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    IOSFlutterLocalNotificationsPlugin.registerWith();
    calls.clear();
    binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(const MethodChannel('dexterous.com/flutter/local_notifications'), (call) async {
        calls.add(call);
        return switch (call.method) {
          'initialize' || 'requestPermissions' => true,
          'checkPermissions' => {
              for (final kind in ['', 'Sound', 'Alert', 'Badge', 'Provisional', 'Critical']) 'is${kind}Enabled': kind == '',
            },
          _ => null,
        };
      })
      ..setMockMethodCallHandler(
        const MethodChannel('flutter_timezone'),
        (call) async => {'identifier': 'America/New_York'},
      );
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('starting up does not show the permission prompt', () async {
    final service = NotificationService();
    expect(service.isSupported, isTrue);
    expect(await service.isAllowed(), isTrue);
    expect(await service.isOnTime(), isTrue);
    final setup = calls.firstWhere((c) => c.method == 'initialize').arguments as Map;
    expect(setup['requestAlertPermission'], isFalse);
    expect(calls.where((c) => c.method == 'requestPermissions'), isEmpty);
  });

  test('each day gets its own reminder, at the same time on the clock', () async {
    await NotificationService().scheduleDaily(DateTime.utc(2027, 3, 12, 1)); // 20:00 on the 11th in New York.
    final sent = [for (final c in calls) if (c.method == 'zonedSchedule') c.arguments as Map];

    expect(sent, hasLength(NotificationService.iosDays));
    expect(NotificationService.iosDays, lessThanOrEqualTo(64));
    expect({for (final s in sent) s['id']}, hasLength(sent.length));
    // None repeat: a repeating one would ignore the day it should start on.
    expect(sent.every((s) => s['matchDateTimeComponents'] == null), isTrue);
    expect(sent.first['scheduledDateTime'], startsWith('2027-03-11T20:00:00'));
    // The clocks go forward on the 14th.
    expect(sent[5]['scheduledDateTime'], startsWith('2027-03-16T20:00:00'));
    expect(sent.last['scheduledDateTime'], startsWith('2027-05-09T20:00:00'));
  });
}
