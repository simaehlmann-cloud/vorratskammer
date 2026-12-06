import 'dart:ui' show Locale;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/standards/country_standard.dart';
import 'package:vorratskammer/l10n/strings.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

void main() {
  test('Zahlen und Daten je Sprache', () {
    expect(S.de.int_(16110), '16.110');
    expect(S.en.int_(16110), '16,110');
    expect(S.de.qty(1.5), '1,5');
    expect(S.en.qty(1.5), '1.5');
    expect(S.de.date(DateTime(2026, 12, 3)), '03.12.2026');
    expect(S.en.date(DateTime(2026, 12, 3)), '12/03/2026');
  });

  test('Wasser in Litern oder Gallonen', () {
    expect(S.de.water(22), '22 l');
    const us = S(AppLanguage.en, imperial: true);
    expect(us.water(22), '5.9 gal'); // 22 / 3,785 = 5,81 → aufgerundet 5,9
    expect(us.waterQty(3.785411784), '1 gal');
    expect(us.gapWaterHint(22), 'e.g. 6 one-gallon jugs');
    expect(S.en.gapWaterHint(22), 'e.g. 15 bottles of 1.5 l');
  });

  test('alle Bereiche und Szenarien sind übersetzt', () {
    for (final c in Category.values) {
      expect(S.en.category(c), isNot(S.de.category(c)));
      expect(S.en.categoryWhy(c), isNot(S.de.categoryWhy(c)));
      expect(S.en.categoryTip(c), isNot(S.de.categoryTip(c)));
    }
  });

  test('jeder Katalogartikel hat einen englischen Namen', () {
    final json = _json('assets/catalog/de.json');
    final de = Catalog.fromJson(json);
    final en = Catalog.fromJson(json, language: 'en');
    for (final item in de.items) {
      final e = en[item.id]!;
      expect(e.name, isNotEmpty, reason: item.id);
      // Maßeinheiten wie Wh heißen in beiden Sprachen gleich.
      if (const {'Wh', 'kg', 'l'}.contains(item.unit)) continue;
      expect(e.unit, isNot(item.unit), reason: item.id);
    }
    expect(en['stew_800']!.unitFor(2), 'cans');
    expect(en['flashlight']!.unitFor(1), 'piece');
    expect(en['doc_id']!.unitFor(2), 'done');
  });

  test('Quellenname und Hinweis auf Englisch, falls vorhanden', () {
    final ch = _json('assets/standards/ch.json');
    expect(
      CountryStandard.fromJson(ch, language: 'en').hint,
      startsWith('Swiss recommendation'),
    );
    expect(
      CountryStandard.fromJson(ch).hint,
      startsWith('Schweizer Empfehlung'),
    );
    expect(
      CountryStandard.fromJson(
        _json('assets/standards/us.json'),
        language: 'en',
      ).hint,
      startsWith('US recommendation'),
    );
    for (final c in ['de', 'at', 'ch']) {
      final s = CountryStandard.fromJson(_json('assets/standards/$c.json'));
      final e = CountryStandard.fromJson(
        _json('assets/standards/$c.json'),
        language: 'en',
      );
      expect(e.sourceName, isNot(s.sourceName), reason: c);
    }
  });

  test('USA rechnet in Gallonen', () {
    const us = S(AppLanguage.en, imperial: true);
    expect(us.bottleneckWater(3.785411784 * 10), contains('10 gal'));
  });

  test('Sprache aus dem Gerät', () {
    expect(AppLanguage.fromLocale(const Locale('de', 'AT')), AppLanguage.de);
    expect(AppLanguage.fromLocale(const Locale('en', 'US')), AppLanguage.en);
    expect(AppLanguage.fromLocale(const Locale('fr')), AppLanguage.en);
    expect(AppLanguage.tryParse('xx'), isNull);
  });
}
