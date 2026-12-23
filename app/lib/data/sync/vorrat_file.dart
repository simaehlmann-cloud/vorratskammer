import 'dart:convert';
import 'dart:typed_data';

import '../../core/format.dart';
import '../../domain/household/household.dart';
import '../../domain/inventory/batch.dart';
import '../../domain/inventory/catalog.dart';
import '../../domain/inventory/unit_options.dart';
import '../../domain/outdoor/firewood.dart';

/// Austauschdatei für den Familien-Sync (`.vorrat`): JSON mit Haushalt,
/// Chargen und eigenen Artikeln. Gerätebezogenes (Pro-Kauf, Erinnerungen,
/// Onboarding) bleibt bewusst draußen.
class VorratFile {
  const VorratFile({
    required this.exportedAt,
    required this.household,
    required this.batches,
    required this.customItems,
  });

  static const format = 'vorratskammer';
  static const version = 1;
  static const extension = 'vorrat';

  final DateTime exportedAt;
  final Household household;
  final List<Batch> batches;
  final List<CatalogItem> customItems;

  Map<String, dynamic> toJson() => {
    'format': format,
    'version': version,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'household': household.toJson(),
    'batches': [for (final b in batches) b.toJson()],
    'customItems': [for (final i in customItems) i.toJson()],
  };

  Uint8List encode() => Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent('  ').convert(toJson())),
  );

  /// Dateiname wie `Vorratskammer-2026-12-03.vorrat`.
  String get fileName => 'Vorratskammer-${isoDate(exportedAt)}.$extension';

  /// Liest eine Datei. Wirft [VorratFileException], wenn es keine
  /// Vorratskammer-Datei ist oder sie zu neu ist.
  static VorratFile decode(List<int> bytes) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } catch (_) {
      throw const VorratFileException.notOurs();
    }
    if (json is! Map<String, dynamic> || json['format'] != format) {
      throw const VorratFileException.notOurs();
    }
    final v = json['version'];
    if (v is! int || v > version) {
      throw const VorratFileException.tooNew();
    }
    final h = json['household'];
    final b = json['batches'];
    final c = json['customItems'];
    return VorratFile(
      exportedAt:
          DateTime.tryParse('${json['exportedAt']}')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      household: h is Map<String, dynamic>
          ? Household.fromJson(h)
          : const Household(),
      batches: Batch.listFromJson(b),
      customItems: CatalogItem.customListFromJson(c),
    );
  }
}

/// Datei unlesbar ([tooNew] = aus einer neueren App-Version). Die
/// Meldung ist deutsch; die Oberfläche übersetzt anhand von [tooNew].
class VorratFileException extends FormatException {
  const VorratFileException.notOurs()
    : tooNew = false,
      super('Die Datei ist keine Vorratskammer-Datei.');

  const VorratFileException.tooNew()
    : tooNew = true,
      super(
        'Die Datei stammt aus einer neueren App-Version. Bitte die App '
        'aktualisieren.',
      );

  final bool tooNew;
}

enum ImportMode {
  /// Neue Chargen und Artikel kommen dazu. Gibt es eine Charge auf beiden
  /// Geräten, gilt die zuletzt geänderte Fassung. Nichts wird gelöscht,
  /// der Haushalt bleibt.
  merge,

  /// Vorrat, eigene Artikel und Haushalt komplett aus der Datei.
  replace,
}

class ImportResult {
  const ImportResult({
    required this.household,
    required this.batches,
    required this.customItems,
    required this.added,
    required this.updated,
  });

  final Household household;
  final List<Batch> batches;
  final List<CatalogItem> customItems;
  final int added;
  final int updated;
}

/// Führt den lokalen Stand mit einer Datei zusammen. Chargen zu Artikeln,
/// die es weder im Katalog noch als eigene Artikel gibt, werden verworfen.
ImportResult applyImport({
  required VorratFile file,
  required ImportMode mode,
  required Household household,
  required List<Batch> batches,
  required List<CatalogItem> customItems,
  required bool Function(String itemId) isCatalogItem,
}) {
  final items = <String, CatalogItem>{
    if (mode == ImportMode.merge)
      for (final i in customItems) i.id: i,
    for (final i in file.customItems)
      if (!isCatalogItem(i.id)) i.id: i,
  };
  bool known(String id) => isCatalogItem(id) || items.containsKey(id);

  final incoming = [
    for (final b in file.batches)
      if (known(b.itemId)) b,
  ];
  if (mode == ImportMode.replace) {
    return ImportResult(
      household: file.household,
      batches: incoming,
      customItems: items.values.toList(),
      added: incoming.length,
      updated: 0,
    );
  }

  final byId = {for (final b in batches) b.id: b};
  var added = 0, updated = 0;
  for (final raw in incoming) {
    final b = _inLocalUnit(raw, file.household, household);
    final old = byId[b.id];
    if (old == null) {
      added++;
      byId[b.id] = b;
    } else if (_isNewer(b, old) && !b.sameContentAs(old)) {
      updated++;
      byId[b.id] = b;
    }
  }
  return ImportResult(
    household: household,
    batches: byId.values.toList(),
    customItems: items.values.toList(),
    added: added,
    updated: updated,
  );
}

/// Rechnet eine Charge in die Einheit dieses Geräts um. Zählt das andere
/// Gerät in Kanistern und dieses in Litern, wären 2 Kanister sonst 2 Liter.
Batch _inLocalUnit(Batch b, Household theirs, Household ours) {
  if (b.itemId == firewoodId) {
    if (theirs.firewoodUnit == ours.firewoodUnit) return b;
    return b.copyWith(
      quantity: cleanQuantity(
        convertWood(
          amount: b.quantity,
          from: theirs.firewoodUnit,
          to: ours.firewoodUnit,
          species: theirs.firewoodSpecies,
        ),
      ),
    );
  }
  final from = unitOptionFor(b.itemId, theirs.unitChoices[b.itemId]);
  final to = unitOptionFor(b.itemId, ours.unitChoices[b.itemId]);
  if (from == null || to == null || from.id == to.id) return b;
  return b.copyWith(quantity: convertUnit(b.quantity, from, to));
}

/// Die Datei gewinnt, wenn sie jünger ist oder Zeitstempel fehlen (Daten
/// aus älteren Versionen); die lokale Fassung nur, wenn sie nachweislich
/// jünger ist.
bool _isNewer(Batch incoming, Batch local) {
  final a = incoming.updatedAt, b = local.updatedAt;
  if (a == null || b == null) return b == null;
  return !a.isBefore(b);
}
