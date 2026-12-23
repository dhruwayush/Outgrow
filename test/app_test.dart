import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:outgrow/features/habits/model/habit.dart';
import 'package:outgrow/features/habits/provider/habits_provider.dart';
import 'package:outgrow/features/habits/repository/habits_repository.dart';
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
  Future<void> deleteHabit(String id) async => _habits.remove(id);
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
      currentStreak: 4,
      bestStreak: 4,
      checkInDates: [for (var i = 4; i >= 1; i--) _daysAgo(i)],
    );

Future<_MemoryRepository> _open(WidgetTester tester, List<Habit> habits, {bool onboarded = true}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await Hive.box('settings').put('onboarding_seen', onboarded);
  final repository = _MemoryRepository(habits);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [habitsRepositoryProvider.overrideWithValue(repository)],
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
