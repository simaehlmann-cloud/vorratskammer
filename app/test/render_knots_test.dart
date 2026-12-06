import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/handson/knots.dart';
import 'package:vorratskammer/features/handson/rope_painter.dart';

/// Nur zum Entwerfen: rendert jeden Knoten fertig als PNG nach
/// build/knots/. Aufruf: RENDER_KNOTS=1 flutter test test/render_knots_test.dart
void main() {
  test('Knoten als Bild', () async {
    Directory('build/knots').createSync(recursive: true);
    for (final k in knots) {
      for (final pr in [1.0]) {
        const w = 600.0;
        final h = w * k.scene.height / 100;
        final rec = ui.PictureRecorder();
        final c = Canvas(rec);
        c.drawRect(
          Rect.fromLTWH(0, 0, w, h),
          Paint()..color = const Color(0xFFF4F1EA),
        );
        RopePainter(
          scene: k.scene,
          progress: pr,
          dark: false,
        ).paint(c, Size(w, h));
        // Gitter alle 10 Einheiten zum Ausrichten.
        final g = Paint()..color = const Color(0x22000000);
        for (var x = 0.0; x <= 100; x += 10) {
          c.drawLine(Offset(x * 6, 0), Offset(x * 6, h), g);
        }
        for (var y = 0.0; y <= k.scene.height; y += 10) {
          c.drawLine(Offset(0, y * 6), Offset(w, y * 6), g);
        }
        final img = await rec.endRecording().toImage(w.toInt(), h.toInt());
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        File('build/knots/${k.id}.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      }
    }
  });
}
