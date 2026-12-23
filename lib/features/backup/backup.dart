import 'dart:convert';
import 'dart:typed_data';

import '../habits/model/habit.dart';
import '../habits/model/habit_days.dart';
import '../habits/model/slip_event.dart';

/// Why a file couldn't be restored, worded for the person who picked it.
class BackupException implements Exception {
  final String message;
  const BackupException(this.message);
}

/// Everything worth keeping if the phone is lost, as a readable JSON file.
///
/// Dates are written as local wall-clock times with no offset, so a day logged
/// as the 21st is still the 21st when restored in another time zone.
class Backup {
  static const _format = 1;

  final List<Habit> habits;
  final List<String> badges;

  const Backup({required this.habits, required this.badges});

  Uint8List encode() {
    final json = {
      'app': 'outgrow',
      'format': _format,
      'savedAt': DateTime.now().toIso8601String(),
      'habits': [
        for (final h in habits)
          {
            'id': h.id,
            'name': h.name,
            'category': h.category,
            'startDate': h.startDate.toIso8601String(),
            'cleanDays': [for (final d in h.checkInDates) d.toIso8601String()],
            'slipDays': [for (final d in h.slipDates) d.toIso8601String()],
            'slips': [
              for (final s in h.slipEvents)
                {
                  'date': s.date.toIso8601String(),
                  'triggers': s.triggers,
                  if (s.note != null) 'note': s.note,
                  'timeKnown': s.timeKnown,
                },
            ],
          },
      ],
      'badges': badges,
    };
    return utf8.encode(const JsonEncoder.withIndent('  ').convert(json));
  }

  /// Reads the whole file before returning, so a damaged one changes nothing.
  factory Backup.decode(Uint8List bytes) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const BackupException("That file isn't an Outgrow backup.");
    }
    if (json is! Map || json['app'] != 'outgrow') {
      throw const BackupException("That file isn't an Outgrow backup.");
    }
    if (json['format'] case final int format when format > _format) {
      throw const BackupException('That backup is from a newer version of Outgrow. Update the app, then try again.');
    }

    DateTime date(Object? value) => DateTime.parse(value as String);
    try {
      return Backup(
        habits: [
          for (final h in json['habits'] as List)
            Habit(
              id: h['id'] as String,
              name: h['name'] as String,
              category: h['category'] as String,
              startDate: date(h['startDate']),
              checkInDates: [for (final d in h['cleanDays'] as List) date(d)],
              slipDates: [for (final d in h['slipDays'] as List) date(d)],
              slipEvents: [
                for (final s in h['slips'] as List)
                  SlipEvent(
                    date: date(s['date']),
                    triggers: s['triggers'] as String,
                    note: s['note'] as String?,
                    timeKnown: s['timeKnown'] as bool,
                  ),
              ],
            ),
        ],
        badges: [for (final b in json['badges'] as List) b as String],
      );
    } catch (_) {
      // Missing or mistyped fields surface as TypeErrors, not just exceptions.
      throw const BackupException('That backup is damaged, so nothing was restored.');
    }
  }

  /// The habits that restoring this backup over [current] would add or change.
  /// Only fills gaps: anything already logged on this phone is kept.
  List<Habit> changesTo(List<Habit> current) {
    final here = {for (final h in current) h.id: h};
    final changes = <Habit>[];
    for (final saved in habits) {
      final existing = here[saved.id];
      final change = existing == null ? saved : _fillGaps(existing, saved);
      if (change != null) changes.add(change);
    }
    return changes;
  }

  static Habit? _fillGaps(Habit here, Habit saved) {
    final logged = {...here.checkInDates, ...here.slipDates}.map(dateOnly).toSet();
    bool isMissing(DateTime d) => !logged.contains(dateOnly(d));

    final clean = saved.checkInDates.where(isMissing).toList();
    final slips = saved.slipDates.where(isMissing).toList();
    if (clean.isEmpty && slips.isEmpty) return null;

    return Habit(
      id: here.id,
      name: here.name,
      category: here.category,
      startDate: saved.startDate.isBefore(here.startDate) ? saved.startDate : here.startDate,
      lastActivityDate: here.lastActivityDate,
      checkInDates: [...here.checkInDates, ...clean]..sort(),
      slipDates: [...here.slipDates, ...slips]..sort(),
      slipEvents: [...here.slipEvents, ...saved.slipEvents.where((e) => isMissing(e.date))]
        ..sort((a, b) => a.date.compareTo(b.date)),
    );
  }
}
