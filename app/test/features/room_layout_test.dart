import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/features/room/room_layout.dart';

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
}
