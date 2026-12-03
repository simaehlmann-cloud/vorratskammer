import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/sync/vorrat_file.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';

void main() {
  final t0 = DateTime(2026, 12, 1, 10);
  final t1 = DateTime(2026, 12, 2, 10);

  Batch batch(String id, double q, {String item = 'pasta_500', DateTime? at}) =>
      Batch(id: id, itemId: item, quantity: q, updatedAt: at);

  const custom = CatalogItem(
    id: 'custom_1',
    category: Category.food,
    name: 'Linsen',
    unit: 'Dose',
    isCustom: true,
  );
  bool isCatalog(String id) => id == 'pasta_500' || id == 'rice_500';

  VorratFile file({
    List<Batch> batches = const [],
    List<CatalogItem> items = const [],
    Household household = const Household(adults: 3, country: 'at'),
  }) => VorratFile(
    exportedAt: DateTime(2026, 12, 3, 9, 30),
    household: household,
    batches: batches,
    customItems: items,
  );

  group('encode/decode', () {
    test('Rundreise behält Haushalt, Chargen und eigene Artikel', () {
      final f = file(
        batches: [
          Batch(
            id: 'b1',
            itemId: 'pasta_500',
            quantity: 2,
            bestBefore: DateTime(2027, 5, 1),
            location: 'Keller',
            updatedAt: t0,
          ),
        ],
        items: [custom],
      );
      final back = VorratFile.decode(f.encode());
      expect(back.household.adults, 3);
      expect(back.household.country, 'at');
      expect(back.batches.single.location, 'Keller');
      expect(back.batches.single.bestBefore, DateTime(2027, 5, 1));
      expect(back.batches.single.updatedAt, t0);
      expect(back.customItems.single.name, 'Linsen');
      expect(back.exportedAt, DateTime(2026, 12, 3, 9, 30));
    });

    test('Dateiname enthält das Datum', () {
      expect(file().fileName, 'Vorratskammer-2026-12-03.vorrat');
    });

    test('fremde Datei wird verständlich abgelehnt', () {
      for (final bytes in [
        utf8.encode('kein json'),
        utf8.encode('[1,2]'),
        utf8.encode('{"format":"anders","version":1}'),
        [0xff, 0xfe, 0x00],
      ]) {
        expect(
          () => VorratFile.decode(bytes),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              contains('keine Vorratskammer-Datei'),
            ),
          ),
        );
      }
    });

    test('Datei aus neuerer Version wird abgelehnt', () {
      expect(
        () => VorratFile.decode(
          utf8.encode('{"format":"vorratskammer","version":99}'),
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('neueren App-Version'),
          ),
        ),
      );
    });

    test('beschädigte Einträge werden übersprungen', () {
      final f = VorratFile.decode(
        utf8.encode(
          jsonEncode({
            'format': 'vorratskammer',
            'version': 1,
            'batches': [
              {'id': 'b1', 'itemId': 'pasta_500', 'quantity': 1},
              {'id': 'b2', 'quantity': 'viel'},
              'Unsinn',
            ],
          }),
        ),
      );
      expect(f.batches.map((b) => b.id), ['b1']);
      expect(f.household.people, const Household().people);
    });
  });

  group('applyImport', () {
    test('Zusammenführen ergänzt neue Chargen und behält den Haushalt', () {
      final r = applyImport(
        file: file(batches: [batch('b2', 3)]),
        mode: ImportMode.merge,
        household: const Household(adults: 1),
        batches: [batch('b1', 1)],
        customItems: const [],
        isCatalogItem: isCatalog,
      );
      expect(r.batches.map((b) => b.id), ['b1', 'b2']);
      expect(r.household.adults, 1);
      expect(r.added, 1);
      expect(r.updated, 0);
    });

    test('bei gleicher Charge gewinnt die jüngere Fassung', () {
      final newerInFile = applyImport(
        file: file(batches: [batch('b1', 5, at: t1)]),
        mode: ImportMode.merge,
        household: const Household(),
        batches: [batch('b1', 1, at: t0)],
        customItems: const [],
        isCatalogItem: isCatalog,
      );
      expect(newerInFile.batches.single.quantity, 5);
      expect(newerInFile.updated, 1);

      final newerLocal = applyImport(
        file: file(batches: [batch('b1', 5, at: t0)]),
        mode: ImportMode.merge,
        household: const Household(),
        batches: [batch('b1', 1, at: t1)],
        customItems: const [],
        isCatalogItem: isCatalog,
      );
      expect(newerLocal.batches.single.quantity, 1);
      expect(newerLocal.updated, 0);
    });

    test('ohne Zeitstempel gewinnt die Datei, lokal datiert gewinnt', () {
      final noStamps = applyImport(
        file: file(batches: [batch('b1', 5)]),
        mode: ImportMode.merge,
        household: const Household(),
        batches: [batch('b1', 1)],
        customItems: const [],
        isCatalogItem: isCatalog,
      );
      expect(noStamps.batches.single.quantity, 5);

      final localStamped = applyImport(
        file: file(batches: [batch('b1', 5)]),
        mode: ImportMode.merge,
        household: const Household(),
        batches: [batch('b1', 1, at: t0)],
        customItems: const [],
        isCatalogItem: isCatalog,
      );
      expect(localStamped.batches.single.quantity, 1);
    });

    test('unveränderte Chargen zählen nicht als aktualisiert', () {
      final r = applyImport(
        file: file(batches: [batch('b1', 1, at: t1)]),
        mode: ImportMode.merge,
        household: const Household(),
        batches: [batch('b1', 1, at: t0)],
        customItems: const [],
        isCatalogItem: isCatalog,
      );
      expect(r.added + r.updated, 0);
    });

    test('Zusammenführen löscht nichts', () {
      final r = applyImport(
        file: file(),
        mode: ImportMode.merge,
        household: const Household(),
        batches: [batch('b1', 1)],
        customItems: [custom],
        isCatalogItem: isCatalog,
      );
      expect(r.batches, hasLength(1));
      expect(r.customItems, [custom]);
    });

    test('Ersetzen übernimmt alles aus der Datei, auch den Haushalt', () {
      final r = applyImport(
        file: file(batches: [batch('b9', 2)]),
        mode: ImportMode.replace,
        household: const Household(adults: 1),
        batches: [batch('b1', 1)],
        customItems: [custom],
        isCatalogItem: isCatalog,
      );
      expect(r.batches.map((b) => b.id), ['b9']);
      expect(r.customItems, isEmpty);
      expect(r.household.adults, 3);
      expect(r.household.country, 'at');
    });

    test('Chargen unbekannter Artikel werden verworfen', () {
      final r = applyImport(
        file: file(
          batches: [
            batch('b1', 1, item: 'gibt_es_nicht'),
            batch('b2', 1, item: 'custom_1'),
          ],
          items: [custom],
        ),
        mode: ImportMode.merge,
        household: const Household(),
        batches: const [],
        customItems: const [],
        isCatalogItem: isCatalog,
      );
      expect(r.batches.map((b) => b.id), ['b2']);
      expect(r.customItems.single.id, 'custom_1');
    });

    test('eigene Artikel überschreiben keinen Katalogartikel', () {
      const fake = CatalogItem(
        id: 'pasta_500',
        category: Category.food,
        name: 'Gefälscht',
        unit: 'x',
        isCustom: true,
      );
      final r = applyImport(
        file: file(items: [fake]),
        mode: ImportMode.merge,
        household: const Household(),
        batches: const [],
        customItems: const [],
        isCatalogItem: isCatalog,
      );
      expect(r.customItems, isEmpty);
    });
  });
}
