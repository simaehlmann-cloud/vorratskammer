import 'dart:convert';
import 'dart:io';

import 'package:vorratskammer/data/app_data.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/standards/country_standard.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

/// Stammdaten synchron aus den echten Asset-Dateien.
AppData loadTestAppData({String country = 'de', String language = 'de'}) =>
    AppData(
      standard: CountryStandard.fromJson(
        _json('assets/standards/$country.json'),
        language: language,
      ),
      catalog: Catalog.fromJson(
        _json('assets/catalog/de.json'),
        language: language,
      ),
    );
