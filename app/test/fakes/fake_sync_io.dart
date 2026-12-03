import 'dart:typed_data';

import 'package:vorratskammer/data/sync/sync_io.dart';

class FakeSyncIo implements SyncIo {
  FakeSyncIo({this.toPick});

  /// Was `pick()` liefert; `null` = Auswahl abgebrochen.
  Uint8List? toPick;
  final exported = <({Uint8List bytes, String fileName})>[];

  @override
  Future<void> export(
    Uint8List bytes,
    String fileName, {
    String? subject,
  }) async => exported.add((bytes: bytes, fileName: fileName));

  @override
  Future<Uint8List?> pick({String? title}) async => toPick;
}
