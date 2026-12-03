import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/inventory/catalog.dart';
import '../domain/standards/countries.dart';
import '../domain/standards/country_standard.dart';
import '../l10n/strings.dart';

/// Unveränderliche Stammdaten eines Landes: Behördenstandard + Artikelkatalog.
class AppData {
  const AppData({required this.standard, required this.catalog});

  final CountryStandard standard;
  final Catalog catalog;

  static Future<AppData> load(
    AssetBundle bundle, {
    String country = 'de',
    AppLanguage language = AppLanguage.de,
  }) async {
    Future<Map<String, dynamic>> read(String path) async =>
        jsonDecode(await bundle.loadString(path)) as Map<String, dynamic>;

    final results = await Future.wait([
      read('assets/standards/$country.json'),
      read('assets/catalog/${countryByCode(country).catalogFile}.json'),
    ]);
    return AppData(
      standard: CountryStandard.fromJson(results[0], language: language.name),
      catalog: Catalog.fromJson(results[1], language: language.name),
    );
  }
}
