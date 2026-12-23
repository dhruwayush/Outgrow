import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final backupFilesProvider = Provider((ref) => const BackupFiles());

/// The phone's own save and open dialogs, so a backup can go to Downloads,
/// Drive or anywhere else without the app needing storage access.
class BackupFiles {
  const BackupFiles();

  /// False if the dialog was closed without saving.
  Future<bool> save(String name, Uint8List bytes) async =>
      await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: 'application/json') != null;

  /// Null if the dialog was closed without choosing a file. Any type can be
  /// chosen, because some cloud drives don't label JSON files as JSON.
  Future<Uint8List?> open() async => (await FilePicker.pickFile())?.readAsBytes();
}
