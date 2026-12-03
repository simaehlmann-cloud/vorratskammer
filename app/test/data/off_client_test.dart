import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vorratskammer/data/open_food_facts/off_client.dart';

void main() {
  group('isValidGtin', () {
    test('gültige Codes', () {
      expect(isValidGtin('4006381333931'), isTrue); // EAN-13
      expect(isValidGtin('5449000000996'), isTrue); // EAN-13
      expect(isValidGtin('96385074'), isTrue); // EAN-8
      expect(isValidGtin('036000291452'), isTrue); // UPC-A
    });
    test('ungültige Codes', () {
      expect(isValidGtin('4006381333932'), isFalse); // Prüfziffer falsch
      expect(isValidGtin('12345'), isFalse);
      expect(isValidGtin('40063813339a1'), isFalse);
      expect(isValidGtin(''), isFalse);
      expect(isValidGtin('400638133393100'), isFalse); // 15 Ziffern
    });
  });

  group('parseProduct', () {
    test('kcal pro Packung aus kcal/100 g und Füllmenge', () {
      final p = OffClient.parseProduct('4006381333931', {
        'product_name_de': 'Linseneintopf',
        'brands': 'Muster, Andere',
        'product_quantity': '800',
        'product_quantity_unit': 'g',
        'nutriments': {'energy-kcal_100g': 85},
      });
      expect(p.name, 'Muster Linseneintopf');
      expect(p.kcalPerUnit, 680);
      expect(p.litersPerUnit, isNull);
    });

    test('Getränk: Liter aus ml', () {
      final p = OffClient.parseProduct('5449000000996', {
        'product_name': 'Mineralwasser',
        'product_quantity': 1500,
        'product_quantity_unit': 'ml',
        'nutriments': {'energy-kcal_100g': 0},
      });
      expect(p.litersPerUnit, 1.5);
      expect(p.kcalPerUnit, isNull);
    });

    test('fehlende oder unplausible Werte werden ignoriert', () {
      final p = OffClient.parseProduct('96385074', {
        'product_quantity': 99999999,
        'nutriments': {'energy-kcal_100g': 85},
      });
      expect(p.name, 'Produkt 96385074');
      expect(p.kcalPerUnit, isNull);
    });

    test('Marke wird nicht doppelt genannt, lange Namen gekürzt', () {
      final p = OffClient.parseProduct('96385074', {
        'product_name': 'Muster ${'Haferflocken ' * 10}',
        'brands': 'Muster',
      });
      expect(p.name.startsWith('Muster Haferflocken'), isTrue);
      expect(p.name.length, 60);
    });
  });

  group('lookup', () {
    test('sendet nur Barcode und generischen User-Agent', () async {
      late http.Request seen;
      final client = OffClient(
        MockClient((req) async {
          seen = req;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'status': 1,
                'product': {
                  'product_name': 'Knäckebrot',
                  'product_quantity': 250,
                  'nutriments': {'energy-kcal_100g': 380},
                },
              }),
            ),
            200,
          );
        }),
      );
      final r = await client.lookup('4006381333931');
      expect(r, isA<OffFound>());
      expect((r as OffFound).product.name, 'Knäckebrot');
      expect(r.product.kcalPerUnit, 950);
      expect(seen.url.host, 'world.openfoodfacts.org');
      expect(seen.url.path, '/api/v2/product/4006381333931.json');
      expect(seen.headers['User-Agent'], OffClient.userAgent);
      expect(OffClient.userAgent.contains('@'), isFalse);
    });

    test('status 0 und 404 → nicht gefunden', () async {
      final a = OffClient(
        MockClient((_) async => http.Response('{"status":0}', 200)),
      );
      expect(await a.lookup('4006381333931'), isA<OffNotFound>());
      final b = OffClient(MockClient((_) async => http.Response('', 404)));
      expect(await b.lookup('4006381333931'), isA<OffNotFound>());
    });

    test('Fehler, Zeitüberschreitung, Müll → OffFailed', () async {
      final err = OffClient(
        MockClient((_) async => throw http.ClientException('offline')),
      );
      expect(await err.lookup('4006381333931'), isA<OffFailed>());

      final slow = OffClient(
        MockClient((_) => Completer<http.Response>().future),
        timeout: const Duration(milliseconds: 10),
      );
      expect(await slow.lookup('4006381333931'), isA<OffFailed>());

      final junk = OffClient(
        MockClient((_) async => http.Response('<html>', 200)),
      );
      expect(await junk.lookup('4006381333931'), isA<OffFailed>());

      final s500 = OffClient(MockClient((_) async => http.Response('', 503)));
      expect(await s500.lookup('4006381333931'), isA<OffFailed>());
    });

    test('ungültiger Barcode geht nicht ins Netz', () async {
      var calls = 0;
      final c = OffClient(
        MockClient((_) async {
          calls++;
          return http.Response('', 200);
        }),
      );
      expect(await c.lookup('123'), isA<OffFailed>());
      expect(calls, 0);
    });
  });
}
