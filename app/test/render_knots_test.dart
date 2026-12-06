import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/domain/handson/fire_lays.dart';
import 'package:vorratskammer/domain/handson/knots.dart';
import 'package:vorratskammer/features/handson/compass_screen.dart';
import 'package:vorratskammer/features/handson/fire_lay_screen.dart';
import 'package:vorratskammer/features/handson/rope_painter.dart';
import 'package:vorratskammer/features/handson/water_filter_screen.dart';

Future<void> _save(
  String name,
  double w,
  double h,
  CustomPainter painter, {
  bool grid = false,
}) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.drawRect(
    Rect.fromLTWH(0, 0, w, h),
    Paint()..color = const Color(0xFFF4F1EA),
  );
  painter.paint(c, Size(w, h));
  if (grid) {
    // Gitter alle 10 Einheiten zum Ausrichten.
    final g = Paint()..color = const Color(0x22000000);
    for (var x = 0.0; x <= w; x += w / 10) {
      c.drawLine(Offset(x, 0), Offset(x, h), g);
    }
    for (var y = 0.0; y <= h; y += w / 10) {
      c.drawLine(Offset(0, y), Offset(w, y), g);
    }
  }
  final img = await rec.endRecording().toImage(w.toInt(), h.toInt());
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File('build/knots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
}

/// Nur zum Entwerfen: rendert Knoten und Bildanleitungen als PNG nach
/// build/knots/. Aufruf: RENDER_KNOTS=1 flutter test test/render_knots_test.dart
void main() {
  test('Bilder zum Nachjustieren', () async {
    Directory('build/knots').createSync(recursive: true);
    for (final k in knots) {
      await _save(
        k.id,
        600,
        6.0 * k.scene.height,
        RopePainter(scene: k.scene, progress: 1, dark: false),
        grid: true,
      );
    }
    for (final lay in FireLay.values) {
      for (var st = 0; st < lay.steps.length; st++) {
        await _save(
          'fire_${lay.name}_$st',
          600,
          396,
          FireLayPainter(lay: lay, step: st, t: 1, loop: 0.3, dark: false),
        );
      }
    }
    for (var st = 0; st < 7; st++) {
      await _save(
        'filter_$st',
        500,
        500,
        WaterFilterPainter(step: st, t: 1, loop: 0.35, dark: false),
      );
    }
    await _save(
      'compass_set',
      500,
      500,
      CompassPainter(
        bearing: 135,
        body: 0,
        highlightRing: true,
        aligned: false,
        dark: false,
      ),
    );
    await _save(
      'compass_done',
      500,
      500,
      CompassPainter(
        bearing: 135,
        body: 135,
        highlightRing: false,
        aligned: true,
        dark: false,
      ),
    );
  }, skip: !Platform.environment.containsKey('RENDER_KNOTS'));
}
