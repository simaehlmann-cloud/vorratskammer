import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

/// Plattformzugriff für Export/Import, im Test ersetzbar.
abstract interface class SyncIo {
  /// Teilt die Datei (Handy: Teilen-Menü, Browser: Download).
  Future<void> export(Uint8List bytes, String fileName, {String? subject});

  /// Lässt eine Datei wählen. `null` bei Abbruch.
  Future<Uint8List?> pick({String? title});
}

class PlatformSyncIo implements SyncIo {
  const PlatformSyncIo();

  @override
  Future<void> export(
    Uint8List bytes,
    String fileName, {
    String? subject,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, mimeType: 'application/json', name: fileName),
        ],
        fileNameOverrides: [fileName],
        subject: subject,
      ),
    );
  }

  @override
  Future<Uint8List?> pick({String? title}) async {
    final files = await FilePicker.pickFiles(dialogTitle: title);
    if (files.isEmpty) return null;
    return files.first.readAsBytes();
  }
}
