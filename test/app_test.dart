import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:outgrow/core/services/notification_service.dart';
import 'package:outgrow/features/backup/backup.dart';
import 'package:outgrow/features/backup/backup_files.dart';
import 'package:outgrow/features/habits/model/habit.dart';
import 'package:outgrow/features/habits/model/habit_days.dart';
import 'package:outgrow/features/habits/provider/habits_provider.dart';
import 'package:outgrow/features/habits/repository/habits_repository.dart';
import 'package:outgrow/features/reminders/reminder_provider.dart';
import 'package:outgrow/main.dart';

class _MemoryRepository implements HabitsRepository {
  final Map<String, Habit> _habits;
  _MemoryRepository(List<Habit> habits) : _habits = {for (final h in habits) h.id: h};

  @override
  Future<List<Habit>> getHabits() async => _habits.values.toList();
  @override
  Future<void> addHabit(Habit habit) async => _habits[habit.id] = habit;
  @override
  Future<void> updateHabit(Habit habit) async => _habits[habit.id] = habit;
  @override
  Future<void> putAll(List<Habit> habits) async => _habits.addAll({for (final h in habits) h.id: h});
  @override
  Future<void> deleteHabit(String id) async => _habits.remove(id);
}

/// A phone that records what is scheduled instead of scheduling it.
class _FakeNotifications extends NotificationService {
  bool allowed;
  int asked = 0;
  bool onTime = true;
  DateTime? next;
  _FakeNotifications({this.allowed = true});

  @override
  bool get isSupported => true;
  @override
  Future<bool> isAllowed() async => allowed;
  @override
  Future<bool> requestPermission() async {
    asked++;
    return allowed;
  }

  @override
  Future<bool> isOnTime() async => onTime;
  @override
  Future<void> requestOnTime() async => onTime = true;
  @override
  Future<void> scheduleDaily(DateTime first) async => next = first;
  @override
  Future<void> cancelDaily() async => next = null;
}

class _FakeFiles implements BackupFiles {
  Uint8List? file;
  Uint8List? interrupted;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    file = bytes;
    return true;
  }

  @override
  Future<Uint8List?> open() async => file;
  @override
  Future<Uint8List?> openInterrupted() async => interrupted;
}

DateTime _daysAgo(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day - days, 9);
}

/// Four clean days up to yesterday, so today's check-in makes five and does not
/// land on a milestone.
Habit _smoking() => Habit(
      id: 'a',
      name: 'Smoking',
      category: 'smoking',
      startDate: _daysAgo(4),
      checkInDates: [for (var i = 4; i >= 1; i--) _daysAgo(i)],
    );

Future<_MemoryRepository> _open(WidgetTester tester, List<Habit> habits, {
  bool onboarded = true,
  _FakeNotifications? notifications,
  _FakeFiles? files,
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await Hive.box('settings').put('onboarding_seen', onboarded);
  final repository = _MemoryRepository(habits);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        habitsRepositoryProvider.overrideWithValue(repository),
        notificationServiceProvider.overrideWithValue(notifications ?? _FakeNotifications()),
        backupFilesProvider.overrideWithValue(files ?? _FakeFiles()),
      ],
      child: const OutgrowApp(),
    ),
  );
  await tester.pumpAndSettle(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 1300)); // Splash.
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  setUp(() async {
    await Hive.openBox('settings', bytes: Uint8List(0));
  });
  tearDown(Hive.close);

  testWidgets('a clean day is logged in one tap and can be undone', (tester) async {
    final repository = await _open(tester, [_smoking()]);
    expect(find.text('1 check-in left today'), findsOneWidget);

    await tester.tap(find.text("I didn't today"));
    await tester.pumpAndSettle();
    expect(find.text('Clean today'), findsOneWidget);
    expect(find.text("That's today logged."), findsOneWidget);
    expect((await repository.getHabits()).single.currentStreak, 5);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text("I didn't today"), findsOneWidget);
    expect((await repository.getHabits()).single.currentStreak, 4);
  });

  testWidgets('a slip keeps its trigger and note, and both show on the habit', (tester) async {
    final repository = await _open(tester, [_smoking()]);
    await tester.tap(find.text('I slipped'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stress'));
    await tester.enterText(find.byType(TextField), 'Long meeting');
    await tester.tap(find.text('Log slip'));
    await tester.pumpAndSettle();

    expect(find.text('Slip logged today'), findsOneWidget);
    final slip = (await repository.getHabits()).single.slipEvents.single;
    expect((slip.triggers, slip.note), ('Stress', 'Long meeting'));

    await tester.tap(find.text('Smoking'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Long meeting'), 300, scrollable: find.byType(Scrollable).last);
    expect(find.text('Long meeting'), findsOneWidget);
  });

  testWidgets('closing the slip screen logs nothing', (tester) async {
    final repository = await _open(tester, [_smoking()]);
    await tester.tap(find.text('I slipped'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text("I didn't today"), findsOneWidget);
    expect((await repository.getHabits()).single.slipDates, isEmpty);
  });

  testWidgets('missed days can be filled in from Today, which joins the streak back up', (tester) async {
    final habit = _smoking().withoutLogOn(_daysAgo(1)).withoutLogOn(_daysAgo(2));
    final repository = await _open(tester, [habit]);
    expect(find.text('Fill in the missing days to pick up your run'), findsOneWidget);
    expect(find.text("2 recent days aren't logged"), findsOneWidget);

    await tester.tap(find.text('Fill in'));
    await tester.pumpAndSettle();
    expect(find.text('Smoking · 1 of 2'), findsOneWidget);
    await tester.tap(find.text("I didn't"));
    await tester.pumpAndSettle();
    expect(find.text('Smoking · 2 of 2'), findsOneWidget);
    await tester.tap(find.text("I didn't"));
    await tester.pumpAndSettle();

    expect(find.text('Fill in'), findsNothing);
    expect(find.text('4 clean days in a row'), findsOneWidget);
    expect((await repository.getHabits()).single.checkInDates, hasLength(4));
  });

  testWidgets('a slip can be filled in for a missed day', (tester) async {
    final repository = await _open(tester, [_smoking().withoutLogOn(_daysAgo(1))]);
    expect(find.text("Yesterday isn't logged"), findsOneWidget);
    await tester.tap(find.text('Fill in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I slipped').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Yesterday adds an amber leaf'), findsOneWidget);
    await tester.tap(find.text('Boredom'));
    await tester.tap(find.text('Log slip'));
    await tester.pumpAndSettle();

    final habit = (await repository.getHabits()).single;
    expect(isSameDay(habit.slipDates.single, _daysAgo(1)), isTrue);
    expect((habit.slipEvents.single.triggers, habit.slipEvents.single.timeKnown), ('Boredom', false));
    expect(find.text("I didn't today"), findsOneWidget); // Today is still open.
  });

  testWidgets('a past day can be cleared from the calendar', (tester) async {
    final repository = await _open(tester, [_smoking()]);
    await tester.tap(find.text('Smoking'));
    await tester.pumpAndSettle();
    final day = _daysAgo(1);
    if (day.month != DateTime.now().month) {
      await tester.ensureVisible(find.byTooltip('Previous month'));
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
    }
    final cell = find.bySemanticsLabel('${DateFormat('d MMMM').format(day)}, clean');
    await tester.ensureVisible(cell);
    await tester.pumpAndSettle();
    await tester.tap(cell);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear this day'));
    await tester.pumpAndSettle();
    expect((await repository.getHabits()).single.checkInDates, hasLength(3));
  });

  test('the reminder waits for tomorrow once everything is logged', () {
    const eight = TimeOfDay(hour: 20, minute: 0);
    final now = DateTime(2026, 12, 31, 18);
    final open = Habit(id: 'a', name: 'A', category: 'other', startDate: now);
    final logged = open.copyWith(checkInDates: [now]);
    expect(nextReminder([], eight, now), isNull);
    expect(nextReminder([open], eight, now), DateTime(2026, 12, 31, 20));
    expect(nextReminder([open, logged], eight, now), DateTime(2026, 12, 31, 20));
    expect(nextReminder([logged], eight, now), DateTime(2027, 1, 1, 20));
    expect(nextReminder([open], eight, DateTime(2026, 12, 31, 20)), DateTime(2027, 1, 1, 20));
  });

  testWidgets('the reminder can be moved, turned off and on, and follows check-ins', (tester) async {
    final phone = _FakeNotifications();
    await _open(tester, [_smoking()], notifications: phone);
    expect(phone.next?.hour, 20);
    expect(phone.asked, 0); // Opening the app never prompts.

    await tester.tap(find.text("I didn't today"));
    await tester.pumpAndSettle();
    expect(isSameDay(phone.next!, addDays(DateTime.now(), 1)), isTrue);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Time'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '9');
    await tester.enterText(find.byType(TextField).last, '15');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect((phone.next!.hour, phone.next!.minute), (21, 15));
    expect(find.text('9:15 PM'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(phone.next, isNull);
    expect(find.text('Time'), findsNothing);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect((phone.next!.hour, phone.next!.minute), (21, 15));
  });

  testWidgets('on-time delivery is offered only while the phone withholds it', (tester) async {
    final phone = _FakeNotifications()..onTime = false;
    await _open(tester, [_smoking()], notifications: phone);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make it arrive on time'));
    await tester.pumpAndSettle();
    expect(phone.onTime, isTrue);
    expect(find.text('Make it arrive on time'), findsNothing);
  });

  testWidgets('blocked notifications show the reminder as off and say why', (tester) async {
    final phone = _FakeNotifications(allowed: false);
    await _open(tester, [_smoking()], notifications: phone);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.textContaining('Allow notifications for Outgrow'), findsOneWidget);
    expect(phone.next, isNull);
  });

  testWidgets('a backup survives deleting everything', (tester) async {
    final files = _FakeFiles();
    final repository = await _open(tester, [_smoking()], files: files);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save a backup'));
    await tester.pumpAndSettle();
    expect(find.text('Backup saved.'), findsOneWidget);
    expect(find.textContaining('Last saved on'), findsOneWidget);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Smoking'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Habit options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle(const Duration(seconds: 5)); // Until the snack bar goes.

    await tester.tap(find.text('Restore a backup').first);
    await tester.pumpAndSettle();
    expect(find.text('Restored 1 habit.'), findsOneWidget);
    expect(find.text('4 clean days in a row'), findsOneWidget);
    expect((await repository.getHabits()).single.checkInDates, hasLength(4));
  });

  testWidgets('a restore cut short by Android closing the app finishes on return', (tester) async {
    final files = _FakeFiles()..interrupted = Backup(habits: [_smoking()], badges: []).encode();
    await _open(tester, [], files: files);
    expect(find.text('Restored 1 habit.'), findsOneWidget);
    expect(find.text('4 clean days in a row'), findsOneWidget);
  });

  testWidgets('a habit can be renamed, then deleted', (tester) async {
    final repository = await _open(tester, [_smoking()]);
    await tester.tap(find.text('Smoking'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Habit options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Cigarettes');
    await tester.tap(find.widgetWithText(TextButton, 'Rename'));
    await tester.pumpAndSettle();
    expect(find.text('Cigarettes'), findsOneWidget);

    await tester.tap(find.byTooltip('Habit options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('What do you want to outgrow?'), findsOneWidget);
    expect(await repository.getHabits(), isEmpty);
  });

  testWidgets('the calendar moves between the first month and this one', (tester) async {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1, 10);
    await _open(tester, [
      Habit(id: 'a', name: 'Smoking', category: 'smoking', startDate: lastMonth, checkInDates: [lastMonth]),
    ]);
    await tester.tap(find.text('Smoking'));
    await tester.pumpAndSettle();
    final previous = find.byTooltip('Previous month');
    await tester.ensureVisible(previous);
    await tester.pumpAndSettle();
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text(DateFormat('MMMM yyyy').format(lastMonth)), findsOneWidget);
    await tester.tap(previous); // The habit began this month, so it stops here.
    await tester.pumpAndSettle();
    expect(find.text(DateFormat('MMMM yyyy').format(lastMonth)), findsOneWidget);
  });

  testWidgets('onboarding leads to a first habit, and its first clean day is a milestone', (tester) async {
    await _open(tester, [], onboarded: false);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add your first habit'));
    await tester.pumpAndSettle();

    final add = find.widgetWithText(FilledButton, 'Add habit');
    expect(tester.widget<FilledButton>(add).enabled, isFalse);
    await tester.tap(find.text('Sugar'));
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();

    await tester.tap(find.text("I didn't today"));
    await tester.pumpAndSettle();
    expect(find.text('Your first clean day.'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Clean today'), findsOneWidget);
  });

  testWidgets('the urge timer runs down in three minutes and the breathing finishes', (tester) async {
    await _open(tester, [_smoking()]);
    await tester.tap(find.text("I'm feeling an urge"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Ride the wave.'), findsOneWidget);
    await tester.pump(const Duration(minutes: 3));
    await tester.pump();
    expect(find.text('You rode it out.'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);

    await tester.tap(find.text('Breathe'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Breathe in'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Hold'), findsOneWidget);
    await tester.pump(const Duration(seconds: 72));
    await tester.pumpAndSettle();
    expect(find.text('Nicely done.'), findsOneWidget);
  });

  for (final mode in ['light', 'dark']) {
    testWidgets('main screens meet contrast and tap-target guidelines in $mode', (tester) async {
      await Hive.box('settings').put('theme_mode', mode);
      final semantics = tester.ensureSemantics();
      await _open(tester, [_smoking()]);
      for (final tab in ['Today', 'Insights', 'Settings']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      semantics.dispose();
    });
  }
}
