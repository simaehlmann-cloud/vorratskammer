import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/expiry.dart';
import 'package:vorratskammer/l10n/strings.dart';

import '../helpers.dart';

void main() {
  final catalog = loadTestAppData().catalog;
  final today = DateTime(2026, 12, 3, 15, 30);
  Batch b(String id, String item, DateTime? bb, {double q = 1}) =>
      Batch(id: id, itemId: item, quantity: q, bestBefore: bb);

  test('nur bald ablaufende und abgelaufene, das früheste zuerst', () {
    final list = expiringBatches(
      catalog: catalog,
      today: today,
      batches: [
        b('ok', 'pasta_500', DateTime(2027, 6, 1)),
        b('none', 'rice_500', null),
        b('soon', 'oats_500', DateTime(2026, 12, 20)),
        b('today', 'stew_800', DateTime(2026, 12, 3)),
        b('old', 'beans_400', DateTime(2026, 11, 1)),
        b('edge', 'nuts_200', DateTime(2027, 1, 2)), // genau 30 Tage
        b('empty', 'fish_can_200', DateTime(2026, 12, 5), q: 0),
        b('unknown', 'gibt_es_nicht', DateTime(2026, 12, 5)),
      ],
    );
    expect(list.map((e) => e.batch.id), ['old', 'today', 'soon', 'edge']);
    expect(list.first.expired, isTrue);
    expect(list.first.daysLeft, -32);
    expect(list[1].daysLeft, 0);
    expect(list[1].expired, isFalse);
    expect(list.last.daysLeft, bestBeforeWarningDays);
  });

  test('Texte für Hinweis und Tage', () {
    expect(
      S.de.expiryBanner(2, 1),
      '1 Vorrat abgelaufen, 2 laufen bald ab. Jetzt aufbrauchen und '
      'nachkaufen',
    );
    expect(S.de.expiryBanner(1, 0), startsWith('1 läuft bald ab.'));
    expect(S.en.expiryBanner(0, 3), startsWith('3 items expired.'));
    expect(S.de.expiryDays(-4), 'seit 4 T.');
    expect(S.de.expiryDays(0), 'heute');
    expect(S.en.expiryDays(12), '12 d left');
  });
}
