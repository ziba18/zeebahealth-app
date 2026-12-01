// Web: no app folder. Every call is a no-op (see local_files.dart).
import 'dart:typed_data';

/// Copies [sourcePath] into `<documents>/<folder>/<fileName>`; returns the new path, or null when not possible.
Future<String?> copyIntoAppFolder(
  String sourcePath,
  String folder,
  String fileName,
) async => null;

/// Deletes the file if it exists; never throws.
Future<void> deleteFileQuietly(String path) async {}

/// Writes [bytes] to a new file in the temporary folder; returns its path, or null when not possible.
Future<String?> writeTempFile(Uint8List bytes, String fileName) async => null;

/// Absolute path of `<documents>/<folder>` (not created), or null when there is no app folder.
Future<String?> appFolderPath(String folder) async => null;
