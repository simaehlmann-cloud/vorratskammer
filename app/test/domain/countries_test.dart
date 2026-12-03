import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/calculation/supply_calculator.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/domain/standards/countries.dart';
import 'package:vorratskammer/domain/standards/country_standard.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

void main() {
  for (final c in countries) {
    test('${c.name}: Standard-Datei vollständig und stimmig', () {
      final s = CountryStandard.fromJson(
        _json('assets/standards/${c.code}.json'),
      );
      expect(s.country, c.code.toUpperCase());
      expect(s.defaultDays, c.defaultDays);
      expect(s.dayOptions, contains(s.defaultDays));
      expect(s.dayOptions.every((d) => d >= s.minDays), isTrue);
      expect(s.sourceUrl, startsWith('https://'));
      expect(s.waterLitersPerAdultDay, greaterThan(0));
      expect(File('assets/catalog/${c.catalogFile}.json').existsSync(), isTrue);
    });
  }

  test('Wasserbedarf je Land (1 Erwachsener, 20 l Vorrat)', () {
    final catalog = Catalog.fromJson(_json('assets/catalog/de.json'));
    int days(String code) {
      final s = CountryStandard.fromJson(_json('assets/standards/$code.json'));
      final r = SupplyCalculator(s, catalog).calculate(
        household: Household(adults: 1, country: code, targetDays: 14),
        batches: const [
          Batch(id: 'w', itemId: 'water_canister_10', quantity: 2),
          Batch(id: 'f', itemId: 'oil_1000', quantity: 10),
        ],
        scenario: Scenario.standard,
        today: DateTime(2026, 12, 3),
      );
      return r.waterDays.floor();
    }

    expect(days('de'), 10); // 2 l/Tag
    expect(days('at'), 8); // 2,5 l/Tag
    expect(days('ch'), 6); // 3 l/Tag
    expect(days('us'), 5); // 1 Gallone = 3,785 l/Tag
  });

  test('Land wird gespeichert, Unbekanntes fällt auf DE zurück', () {
    const h = Household(country: 'ch', targetDays: 7);
    expect(Household.fromJson(h.toJson()).country, 'ch');
    expect(Household.fromJson(const {'country': 'xx'}).country, 'de');
    expect(Household.fromJson(const {}).country, 'de');
    expect(countryByCode('zz').code, 'de');
  });
}
