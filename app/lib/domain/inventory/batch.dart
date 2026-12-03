import '../../core/format.dart';

/// Eine Charge: eine Menge eines Artikels mit eigenem MHD und Lagerort.
/// Mehrere Chargen desselben Artikels sind normal (3 Dosen MHD 2027,
/// 2 Dosen MHD 2028).
class Batch {
  const Batch({
    required this.id,
    required this.itemId,
    required this.quantity,
    this.bestBefore,
    this.location,
    this.updatedAt,
  }) : assert(quantity >= 0);

  final String id;
  final String itemId;
  final double quantity;
  final DateTime? bestBefore;
  final String? location;

  /// Letzte Änderung; entscheidet beim Zusammenführen zweier Geräte,
  /// welche Fassung gilt. `null` bei Daten aus älteren Versionen.
  final DateTime? updatedAt;

  Batch copyWith({
    double? quantity,
    DateTime? bestBefore,
    String? location,
    DateTime? updatedAt,
  }) => Batch(
    id: id,
    itemId: itemId,
    quantity: quantity ?? this.quantity,
    bestBefore: bestBefore ?? this.bestBefore,
    location: location ?? this.location,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  BestBeforeStatus statusOn(DateTime today) =>
      bestBeforeStatus(bestBefore, today);

  /// Entfernt MHD bzw. Lagerort (copyWith kann nicht auf `null` setzen).
  Batch withoutBestBefore() => Batch(
    id: id,
    itemId: itemId,
    quantity: quantity,
    location: location,
    updatedAt: updatedAt,
  );

  Batch withoutLocation() => Batch(
    id: id,
    itemId: itemId,
    quantity: quantity,
    bestBefore: bestBefore,
    updatedAt: updatedAt,
  );

  /// Gleicher Inhalt, unabhängig vom Änderungszeitpunkt.
  bool sameContentAs(Batch o) =>
      id == o.id &&
      itemId == o.itemId &&
      quantity == o.quantity &&
      bestBefore == o.bestBefore &&
      location == o.location;

  Map<String, dynamic> toJson() => {
    'id': id,
    'itemId': itemId,
    'quantity': quantity,
    if (bestBefore != null) 'bestBefore': isoDate(bestBefore!),
    if (location != null) 'location': location,
    if (updatedAt != null) 'updatedAt': updatedAt!.toUtc().toIso8601String(),
  };

  /// `null`, wenn der Eintrag beschädigt ist.
  static Batch? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], itemId = json['itemId'], q = json['quantity'];
    if (id is! String || itemId is! String || q is! num || q < 0) return null;
    final bb = json['bestBefore'];
    final loc = json['location'];
    final up = json['updatedAt'];
    return Batch(
      id: id,
      itemId: itemId,
      quantity: q.toDouble(),
      bestBefore: bb is String ? DateTime.tryParse(bb) : null,
      location: loc is String && loc.trim().isNotEmpty ? loc : null,
      updatedAt: up is String ? DateTime.tryParse(up)?.toLocal() : null,
    );
  }
}

enum BestBeforeStatus { ok, soon, expired }

/// Tage vor Ablauf, ab denen eine Charge gelb markiert wird.
const bestBeforeWarningDays = 30;

BestBeforeStatus bestBeforeStatus(DateTime? bestBefore, DateTime today) {
  if (bestBefore == null) return BestBeforeStatus.ok;
  final day = DateTime(today.year, today.month, today.day);
  final bb = DateTime(bestBefore.year, bestBefore.month, bestBefore.day);
  if (bb.isBefore(day)) return BestBeforeStatus.expired;
  if (bb.difference(day).inDays <= bestBeforeWarningDays) {
    return BestBeforeStatus.soon;
  }
  return BestBeforeStatus.ok;
}
