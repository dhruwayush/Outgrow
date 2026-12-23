import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:outgrow/features/backup/backup.dart';
import 'package:outgrow/features/habits/model/habit.dart';
import 'package:outgrow/features/habits/model/habit_days.dart';
import 'package:outgrow/features/habits/model/slip_event.dart';

/// Writes habits the way version 1.0.0 did, with stored streak counters.
class _OldHabitAdapter extends TypeAdapter<Habit> {
  @override
  int get typeId => 0;
  @override
  Habit read(BinaryReader reader) => throw UnimplementedError();
  @override
  void write(BinaryWriter writer, Habit h) {
    final fields = [h.id, h.name, h.category, h.startDate, 9, 11, h.checkInDates, h.slipDates, null, h.slipEvents];
    writer.writeByte(fields.length);
    for (final (i, field) in fields.indexed) {
      writer
        ..writeByte(i)
        ..write(field);
    }
  }
}

class _OldSlipAdapter extends TypeAdapter<SlipEvent> {
  @override
  int get typeId => 1;
  @override
  SlipEvent read(BinaryReader reader) => throw UnimplementedError();
  @override
  void write(BinaryWriter writer, SlipEvent s) => writer
    ..writeByte(3)
    ..writeByte(0)
    ..write(s.date)
    ..writeByte(1)
    ..write(s.triggers)
    ..writeByte(2)
    ..write(s.note);
}

Uint8List _bytes(Object json) => utf8.encode(jsonEncode(json));

Matcher _refusesWith(String text) =>
    throwsA(isA<BackupException>().having((e) => e.message, 'message', contains(text)));

void main() {
  final slip = SlipEvent(date: DateTime(2026, 12, 21, 23, 5), triggers: 'Stress, Tired', note: 'Café “late” 🌙');
  final habit = Habit(
    id: 'a',
    name: 'धूम्रपान',
    category: 'smoking',
    startDate: DateTime(2026, 12, 20, 8),
    checkInDates: [DateTime(2026, 12, 20, 9), DateTime(2026, 12, 22, 12)],
    slipDates: [slip.date],
    slipEvents: [slip],
  );

  test('a backup restores everything on an empty phone', () {
    final backup = Backup.decode(Backup(habits: [habit], badges: ['first_step']).encode());
    final restored = backup.changesTo([]).single;
    expect(
      (restored.id, restored.name, restored.category, restored.startDate),
      (habit.id, habit.name, habit.category, habit.startDate),
    );
    expect(restored.checkInDates, habit.checkInDates);
    expect(restored.slipDates, habit.slipDates);
    final event = restored.slipEvents.single;
    expect((event.date, event.triggers, event.note, event.timeKnown), (slip.date, slip.triggers, slip.note, true));
    expect(backup.badges, ['first_step']);
  });

  test('restoring over existing habits only fills gaps', () {
    final here = Habit(
      id: 'a',
      name: 'Smoking',
      category: 'smoking',
      startDate: DateTime(2026, 12, 21),
      checkInDates: [DateTime(2026, 12, 21, 9), DateTime(2026, 12, 23, 9)],
    );
    final merged = Backup(habits: [habit], badges: []).changesTo([here]).single;
    expect(merged.name, 'Smoking');
    expect(merged.firstDay, DateTime(2026, 12, 20));
    // The 21st was already logged clean here, so the backup's slip is ignored.
    expect(merged.slipDates, isEmpty);
    expect(merged.slipEvents, isEmpty);
    expect(merged.streakOn(DateTime(2026, 12, 23)), 4);

    expect(Backup(habits: [habit], badges: []).changesTo([merged]), isEmpty);
  });

  test('files that are not usable backups are refused with a reason', () {
    expect(() => Backup.decode(Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0])), _refusesWith("isn't an Outgrow backup"));
    expect(() => Backup.decode(_bytes([1, 2])), _refusesWith("isn't an Outgrow backup"));
    expect(() => Backup.decode(_bytes({'app': 'other'})), _refusesWith("isn't an Outgrow backup"));
    expect(() => Backup.decode(_bytes({'app': 'outgrow', 'format': 2})), _refusesWith('newer version'));
    expect(
      () => Backup.decode(_bytes({'app': 'outgrow', 'format': 1, 'habits': [{'id': 7}], 'badges': []})),
      _refusesWith('damaged'),
    );
  });

  test('habits saved by version 1.0.0 still open', () async {
    final dir = await Directory.systemTemp.createTemp('outgrow_test');
    addTearDown(() => dir.delete(recursive: true));
    Hive.init(dir.path);
    Hive.registerAdapter(_OldHabitAdapter());
    Hive.registerAdapter(_OldSlipAdapter());
    await (await Hive.openBox<Habit>('habits')).put('a', habit);
    await Hive.close();

    Hive.registerAdapter(HabitAdapter(), override: true);
    Hive.registerAdapter(SlipEventAdapter(), override: true);
    final box = await Hive.openBox<Habit>('habits');
    addTearDown(Hive.close);
    final opened = box.get('a')!;
    expect(opened.checkInDates, habit.checkInDates);
    expect(opened.slipEvents.single.note, slip.note);
    expect(opened.slipEvents.single.timeKnown, isTrue);
    expect(opened.streakOn(DateTime(2026, 12, 22)), 1);
  });
}
