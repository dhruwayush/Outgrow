import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:integration_test/integration_test.dart';
import 'package:outgrow/core/services/notification_service.dart';
import 'package:outgrow/main.dart' as app;

/// Runs the real app on an iPhone simulator, with nothing faked. Each test
/// expects a fresh install, so the workflow gives each its own iPhone.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Long enough for the workflow to take a picture of the screen.
  Future<void> look(WidgetTester tester, {int seconds = 3}) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, {bool reminders = false}) async {
    await Hive.initFlutter();
    await (await Hive.openBox('settings')).put('reminder_on', reminders);
    app.main();
    await look(tester);
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await look(tester);
  }

  Future<void> addFirstHabit(WidgetTester tester) async {
    await tap(tester, 'Next');
    await tap(tester, 'Next');
    await tap(tester, 'Add your first habit');
    await tap(tester, 'Sugar');
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await look(tester);
  }

  testWidgets('walk', (tester) async {
    await open(tester);
    await addFirstHabit(tester);
    await tap(tester, "I didn't today");
    expect(find.text('Your first clean day.'), findsOneWidget);
    await tap(tester, 'Done');
    expect(find.text('Clean today'), findsOneWidget);
    await tap(tester, "I'm feeling an urge");
    expect(find.text('Ride the wave.'), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await look(tester);
    await tap(tester, 'Insights');
    await tap(tester, 'Settings');
    expect(find.text('Remind me to check in'), findsOneWidget);
    await tap(tester, 'Dark');
  });

  testWidgets('permission', (tester) async {
    await open(tester, reminders: true);
    await addFirstHabit(tester); // The phone asks about notifications here.
    await look(tester);
  });

  testWidgets('backup', (tester) async {
    await open(tester);
    await addFirstHabit(tester);
    await tap(tester, 'Settings');
    await tap(tester, 'Save a backup'); // The phone's own save sheet.
    await look(tester);
  });

  testWidgets('reminders', (tester) async {
    final plugin = FlutterLocalNotificationsPlugin();
    final service = NotificationService();
    await service.isAllowed();
    // Quiet permission, which needs no answer from anyone.
    await plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()!
        .requestPermissions(alert: true, sound: true, provisional: true);
    final now = DateTime.now();
    await service.scheduleDaily(DateTime(now.year, now.month, now.day + 1, 20));
    expect(await plugin.pendingNotificationRequests(), hasLength(NotificationService.iosDays));
    await service.cancelDaily();
    expect(await plugin.pendingNotificationRequests(), isEmpty);

    // The app only ever picks whole minutes, so wait for the next one that
    // leaves enough time to schedule it.
    final soon = DateTime.now().add(const Duration(seconds: 75));
    final due = DateTime(soon.year, soon.month, soon.day, soon.hour, soon.minute);
    await service.scheduleDaily(due);
    await look(tester, seconds: due.difference(DateTime.now()).inSeconds + 6);
    final shown = await plugin.getActiveNotifications();
    debugPrint('Reminders shown: ${shown.map((n) => n.title).toList()}');
    expect(shown.single.title, 'How did today go?');
  });
}
