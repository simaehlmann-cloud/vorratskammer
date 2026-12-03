import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

/// Plattformzugriff für Export/Import, im Test ersetzbar.
abstract interface class SyncIo {
  /// Teilt die Datei (Handy: Teilen-Menü, Browser: Download).
  Future<void> export(Uint8List bytes, String fileName);

  /// Lässt eine Datei wählen. `null` bei Abbruch.
  Future<Uint8List?> pick();
}

class PlatformSyncIo implements SyncIo {
  const PlatformSyncIo();

  @override
  Future<void> export(Uint8List bytes, String fileName) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, mimeType: 'application/json', name: fileName),
        ],
        fileNameOverrides: [fileName],
        subject: 'Vorratskammer – Vorrat',
      ),
    );
  }

  @override
  Future<Uint8List?> pick() async {
    final files = await FilePicker.pickFiles(
      dialogTitle: 'Vorratskammer-Datei wählen',
    );
    if (files.isEmpty) return null;
    return files.first.readAsBytes();
  }
}
