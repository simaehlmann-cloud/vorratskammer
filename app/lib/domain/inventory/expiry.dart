import 'batch.dart';
import 'catalog.dart';

/// Eine Charge, die bald abläuft oder schon abgelaufen ist.
class ExpiringBatch {
  const ExpiringBatch({
    required this.item,
    required this.batch,
    required this.daysLeft,
  });

  final CatalogItem item;
  final Batch batch;

  /// Tage bis zum MHD; 0 heißt heute, negativ abgelaufen.
  final int daysLeft;

  bool get expired => daysLeft < 0;
}

/// Alle Chargen mit MHD in den nächsten [bestBeforeWarningDays] Tagen oder
/// schon abgelaufen, das früheste zuerst. Leere Chargen und unbekannte
/// Artikel fallen weg.
List<ExpiringBatch> expiringBatches({
  required Iterable<Batch> batches,
  required Catalog catalog,
  required DateTime today,
}) {
  final day = DateTime(today.year, today.month, today.day);
  final list = <ExpiringBatch>[
    for (final b in batches)
      if (b.bestBefore case final bb?)
        if (b.quantity > 0 && b.statusOn(today) != BestBeforeStatus.ok)
          if (catalog[b.itemId] case final item?)
            ExpiringBatch(
              item: item,
              batch: b,
              daysLeft: DateTime(
                bb.year,
                bb.month,
                bb.day,
              ).difference(day).inDays,
            ),
  ];
  list.sort((a, b) {
    final c = a.daysLeft.compareTo(b.daysLeft);
    return c != 0 ? c : a.item.name.compareTo(b.item.name);
  });
  return list;
}
