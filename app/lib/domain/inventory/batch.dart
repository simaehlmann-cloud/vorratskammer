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
  }) : assert(quantity >= 0);

  final String id;
  final String itemId;
  final double quantity;
  final DateTime? bestBefore;
  final String? location;

  Batch copyWith({double? quantity, DateTime? bestBefore, String? location}) =>
      Batch(
        id: id,
        itemId: itemId,
        quantity: quantity ?? this.quantity,
        bestBefore: bestBefore ?? this.bestBefore,
        location: location ?? this.location,
      );

  BestBeforeStatus statusOn(DateTime today) =>
      bestBeforeStatus(bestBefore, today);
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
