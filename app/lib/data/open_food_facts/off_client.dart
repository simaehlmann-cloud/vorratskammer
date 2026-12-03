import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Prüft eine EAN/GTIN (8, 12, 13 oder 14 Ziffern) inklusive Prüfziffer.
bool isValidGtin(String code) {
  if (!RegExp(r'^\d+$').hasMatch(code)) return false;
  if (!const {8, 12, 13, 14}.contains(code.length)) return false;
  var sum = 0;
  // Von rechts: Prüfziffer ausgenommen, Gewichte abwechselnd 3 und 1.
  for (var i = code.length - 2, w = 3; i >= 0; i--, w = 4 - w) {
    sum += int.parse(code[i]) * w;
  }
  final check = (10 - sum % 10) % 10;
  return check == int.parse(code[code.length - 1]);
}

/// Ergebnis einer Produktsuche, bereits auf das reduziert, was die App
/// für einen eigenen Artikel braucht.
class OffProduct {
  const OffProduct({
    required this.barcode,
    required this.name,
    this.kcalPerUnit,
    this.litersPerUnit,
  });

  final String barcode;
  final String name;

  /// Kilokalorien pro Packung, wenn Nährwert und Füllmenge bekannt sind.
  final double? kcalPerUnit;

  /// Liter pro Packung bei Getränken (Füllmenge in ml).
  final double? litersPerUnit;
}

sealed class OffLookup {
  const OffLookup();
}

class OffFound extends OffLookup {
  const OffFound(this.product);
  final OffProduct product;
}

class OffNotFound extends OffLookup {
  const OffNotFound();
}

/// Netzwerkfehler, Zeitüberschreitung oder unerwartete Antwort. Die App
/// bleibt offline nutzbar; der Artikel wird dann von Hand angelegt.
class OffFailed extends OffLookup {
  const OffFailed(this.reason);
  final String reason;
}

/// Minimaler Client für die Open-Food-Facts-API (Daten unter ODbL).
///
/// Es wird nur die Barcode-Nummer übertragen, keine Nutzerdaten. Der
/// User-Agent nennt die App, aber keine Kontaktdaten des Nutzers.
class OffClient {
  OffClient(this._http, {this.timeout = const Duration(seconds: 8)});

  final http.Client _http;
  final Duration timeout;

  static const userAgent = 'Vorratskammer/1.0 (Flutter; offline-first app)';
  static const _fields =
      'product_name,product_name_de,generic_name,brands,'
      'product_quantity,product_quantity_unit,nutriments';

  Future<OffLookup> lookup(String barcode) async {
    if (!isValidGtin(barcode)) return const OffFailed('Ungültiger Barcode');
    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$barcode.json',
      {'fields': _fields},
    );
    final http.Response res;
    try {
      res = await _http
          .get(uri, headers: {'User-Agent': userAgent})
          .timeout(timeout);
    } on TimeoutException {
      return const OffFailed('Zeitüberschreitung');
    } catch (_) {
      return const OffFailed('Keine Verbindung');
    }
    if (res.statusCode == 404) return const OffNotFound();
    if (res.statusCode != 200) {
      return OffFailed('Serverantwort ${res.statusCode}');
    }
    try {
      final json = jsonDecode(utf8.decode(res.bodyBytes));
      if (json is! Map<String, dynamic>) return const OffFailed('Antwort');
      if (json['status'] != 1) return const OffNotFound();
      final p = json['product'];
      if (p is! Map<String, dynamic>) return const OffNotFound();
      return OffFound(parseProduct(barcode, p));
    } catch (_) {
      return const OffFailed('Antwort nicht lesbar');
    }
  }

  /// Wandelt ein OFF-Produkt um. Öffentlich für Tests.
  static OffProduct parseProduct(String barcode, Map<String, dynamic> p) {
    String? str(Object? v) {
      final s = v is String ? v.trim() : null;
      return s == null || s.isEmpty ? null : s;
    }

    double? num_(Object? v) => switch (v) {
      num n => n.toDouble(),
      String s => double.tryParse(s.replaceAll(',', '.')),
      _ => null,
    };

    final baseName =
        str(p['product_name_de']) ??
        str(p['product_name']) ??
        str(p['generic_name']) ??
        'Produkt $barcode';
    final brand = str(p['brands'])?.split(',').first.trim();
    final name = brand != null && !baseName.contains(brand)
        ? '$brand $baseName'
        : baseName;

    final qty = num_(p['product_quantity']);
    final unit = str(p['product_quantity_unit'])?.toLowerCase() ?? 'g';
    final nutr = p['nutriments'];
    final kcal100 = nutr is Map ? num_(nutr['energy-kcal_100g']) : null;

    // Plausibilität: Füllmengen über 25 kg/l sind fast immer Tippfehler.
    final validQty = qty != null && qty > 0 && qty <= 25000;
    double? kcalPerUnit;
    if (validQty && kcal100 != null && kcal100 >= 0 && kcal100 <= 900) {
      kcalPerUnit = (kcal100 * qty / 100).roundToDouble();
    }
    double? liters;
    // OFF normalisiert `product_quantity` auf g bzw. ml.
    if (validQty && unit == 'ml') liters = qty / 1000;
    return OffProduct(
      barcode: barcode,
      name: name.length > 60 ? '${name.substring(0, 59)}…' : name,
      kcalPerUnit: kcalPerUnit == 0 ? null : kcalPerUnit,
      litersPerUnit: liters,
    );
  }
}
