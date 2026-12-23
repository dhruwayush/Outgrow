import 'package:hive/hive.dart';

part 'slip_event.g.dart';

@HiveType(typeId: 1)
class SlipEvent extends HiveObject {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final String triggers; // Comma separated string or specific trigger

  @HiveField(2)
  final String? note;

  /// False when the slip was filled in on a later day, so only the date in
  /// [date] means anything.
  @HiveField(3, defaultValue: true)
  final bool timeKnown;

  SlipEvent({
    required this.date,
    required this.triggers,
    this.note,
    this.timeKnown = true,
  });
}
