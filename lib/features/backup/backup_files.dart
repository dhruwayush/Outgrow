import 'dart:typed_data';

import 'package:android_file_picker/android_file_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final backupFilesProvider = Provider((ref) => const BackupFiles());

/// The phone's own save and open dialogs, so a backup can go to Downloads,
/// Drive, iCloud or anywhere else without the app needing storage access.
class BackupFiles {
  const BackupFiles();

  /// False if the dialog was closed without saving.
  Future<bool> save(String name, Uint8List bytes) async =>
      await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: 'application/json') != null;

  /// Null if the dialog was closed without choosing a file. Any type can be
  /// chosen, because some cloud drives don't label JSON files as JSON.
  Future<Uint8List?> open() async => (await FilePicker.pickFile())?.readAsBytes();

  /// A file chosen just before Android closed the app to free memory, which it
  /// can do while the dialog is open. Null if there isn't one.
  Future<Uint8List?> openInterrupted() async {
    if (FilePickerPlatform.instance case final FilePickerAndroid android) {
      final files = (await android.retrieveLostData())?.files ?? const [];
      if (files.isNotEmpty) return files.first.readAsBytes();
    }
    return null;
  }
}
