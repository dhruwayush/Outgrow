import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../gamification/badges_provider.dart';
import '../habits/model/habit_days.dart';
import '../habits/provider/habits_provider.dart';
import '../reminders/reminder_provider.dart';
import 'backup.dart';
import 'backup_files.dart';

const lastBackupKey = 'last_backup';

DateTime? lastBackup() => DateTime.tryParse(Hive.box('settings').get(lastBackupKey, defaultValue: '') as String);

Future<void> saveBackup(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final now = DateTime.now();
  try {
    final backup = Backup(habits: await ref.read(habitsProvider.future), badges: ref.read(badgesProvider));
    final name = 'outgrow-backup-${DateFormat('yyyy-MM-dd').format(now)}.json';
    if (!await ref.read(backupFilesProvider).save(name, backup.encode())) return;
    await Hive.box('settings').put(lastBackupKey, now.toIso8601String());
    messenger.showSnackBar(const SnackBar(content: Text('Backup saved.')));
  } catch (e) {
    debugPrint('Backup failed: $e');
    messenger.showSnackBar(const SnackBar(content: Text("The backup wasn't saved. Try another folder.")));
  }
}

Future<void> restoreBackup(BuildContext context, WidgetRef ref) =>
    _restore(context, ref, ref.read(backupFilesProvider).open);

/// Finishes a restore that was cut short by the app being closed.
Future<void> resumeRestore(BuildContext context, WidgetRef ref) =>
    _restore(context, ref, ref.read(backupFilesProvider).openInterrupted);

Future<void> _restore(BuildContext context, WidgetRef ref, Future<Uint8List?> Function() openFile) async {
  final messenger = ScaffoldMessenger.of(context);
  // Read now: the page that asked may be gone once habits appear.
  final habits = ref.read(habitsProvider.notifier);
  final badges = ref.read(badgesProvider.notifier);
  final reminder = ref.read(reminderProvider.notifier);
  final current = ref.read(habitsProvider.future);

  void say(String message) => messenger.showSnackBar(SnackBar(content: Text(message)));
  try {
    final bytes = await openFile();
    if (bytes == null) return;
    final backup = Backup.decode(bytes);
    final changes = backup.changesTo(await current);
    if (changes.isNotEmpty) await habits.putAll(changes);
    for (final badge in backup.badges) {
      await badges.unlock(badge);
    }
    say(changes.isEmpty ? 'Everything in that backup is already here.' : 'Restored ${countOf(changes.length, 'habit')}.');
    if (changes.isNotEmpty) await reminder.askPermission();
  } on BackupException catch (e) {
    say(e.message);
  } catch (e) {
    debugPrint('Restore failed: $e');
    say("That file couldn't be opened. Nothing was changed.");
  }
}
