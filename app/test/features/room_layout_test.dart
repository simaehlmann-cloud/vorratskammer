import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/kitchen/kitchen_areas.dart';
import 'package:vorratskammer/domain/outdoor/outdoor_guide.dart';
import 'package:vorratskammer/features/room/room_layout.dart';
import 'package:vorratskammer/features/scene/scene_layouts.dart';

/// Liest Breite und Höhe aus einem WebP-Header (VP8, VP8L, VP8X).
(int, int) _webpSize(Uint8List b) {
  final d = ByteData.sublistView(b);
  final chunk = String.fromCharCodes(b.sublist(12, 16));
  return switch (chunk) {
    'VP8 ' => (
      d.getUint16(26, Endian.little) & 0x3fff,
      d.getUint16(28, Endian.little) & 0x3fff,
    ),
    'VP8L' => (
      1 + (d.getUint16(21, Endian.little) & 0x3fff),
      1 + ((d.getUint32(21, Endian.little) >> 14) & 0x3fff),
    ),
    'VP8X' => (
      1 + (b[24] | b[25] << 8 | b[26] << 16),
      1 + (b[27] | b[28] << 8 | b[29] << 16),
    ),
    _ => throw StateError('Kein WebP: $chunk'),
  };
}

void main() {
  test('Raumbild existiert, ist WebP und passt zum Seitenverhältnis', () {
    final file = File(pantryLayout.background!);
    expect(file.existsSync(), isTrue);
    final bytes = file.readAsBytesSync();
    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP');
    // Web (GitHub Pages): Bild klein halten.
    expect(bytes.length, lessThan(400 * 1024));
    final (w, h) = _webpSize(bytes);
    expect(w / h, closeTo(pantryLayout.aspectRatio, 0.01));
  });

  test('Jede Kategorie hat eine Klickfläche im Bild', () {
    expect(pantryLayout.hotspots.keys, containsAll(Category.values));
    for (final rect in pantryLayout.hotspots.values) {
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(1));
      expect(rect.bottom, lessThanOrEqualTo(1));
      expect(rect.width * rect.height, greaterThan(0.004));
    }
  });

  test('Küche und draußen: Bilder sind WebP, klein, im Seitenverhältnis', () {
    for (final asset in [kitchenAsset, outdoorAsset]) {
      final bytes = File(asset).readAsBytesSync();
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: asset);
      expect(bytes.length, lessThan(400 * 1024), reason: asset);
      final (w, h) = _webpSize(bytes);
      expect(w / h, closeTo(sceneAspectRatio, 0.01), reason: asset);
    }
  });

  test('Küche und draußen: jeder Platz hat eine Klickfläche im Bild', () {
    expect(kitchenSpotRects.keys, containsAll(KitchenArea.values));
    // Das Auto draußen führt in die Auto-Szene, ist also kein Ratgeber-Platz.
    expect(
      outdoorSpotRects.keys.toSet(),
      {...outdoorSpots.map((s) => s.id), 'car'},
    );
    for (final rect in [
      ...kitchenSpotRects.values,
      ...outdoorSpotRects.values,
      ...carSpotRects.values,
      ...forestSpotRects.values,
    ]) {
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(1));
      expect(rect.bottom, lessThanOrEqualTo(1));
      // Groß genug für einen Finger auf dem Handy (ca. 390 px breit).
      expect(rect.width * 390, greaterThanOrEqualTo(26));
      expect(rect.height * 273, greaterThanOrEqualTo(26));
    }
  });

  test('Füllstufen aus der Abdeckung', () {
    expect(fillLevel(0), 0);
    expect(fillLevel(0.1), 1);
    expect(fillLevel(0.5), 2);
    expect(fillLevel(0.8), 3);
    expect(fillLevel(1), 4);
    expect(fillLevel(1.7), 4);
  });

  test('Jede Füllstands-Ebene existiert als WebP, alles zusammen klein', () {
    expect(pantryLayout.fillLayers.keys, containsAll(Category.values));
    var total = File(pantryLayout.background!).lengthSync();
    for (final category in pantryLayout.fillLayers.keys) {
      expect(pantryLayout.fillLayerAsset(category, 0), isNull);
      for (var level = 1; level <= 4; level++) {
        final file = File(pantryLayout.fillLayerAsset(category, level)!);
        expect(file.existsSync(), isTrue, reason: file.path);
        final bytes = file.readAsBytesSync();
        expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP');
        total += bytes.length;
      }
    }
    // Web (GitHub Pages): Raum samt Ebenen unter 1,5 MB.
    expect(total, lessThan(1536 * 1024));
  });

  test(
    'Türen zu Küche und Draußen liegen im Bild und verdecken kaum etwas',
    () {
      expect(pantryLayout.doors.keys, containsAll(RoomDoor.values));
      for (final door in pantryLayout.doors.values) {
        expect(door.left, greaterThanOrEqualTo(0));
        expect(door.top, greaterThanOrEqualTo(0));
        expect(door.right, lessThanOrEqualTo(1));
        expect(door.bottom, lessThanOrEqualTo(1));
        // Groß genug zum Antippen: auf einem 360 dp breiten Handy ≥ 28 dp.
        expect(door.width * 360, greaterThanOrEqualTo(28));
        for (final spot in pantryLayout.hotspots.values) {
          final overlap = door.intersect(spot);
          if (overlap.width <= 0 || overlap.height <= 0) continue;
          // Höchstens ein schmaler Rand überlappt mit einem Bereich.
          expect(
            overlap.width * overlap.height,
            lessThan(0.05 * spot.width * spot.height),
          );
        }
      }
    },
  );
}
