import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/household/household_targets.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';

import '../helpers.dart';

void main() {
  test('Decken, Masken und Papier wachsen mit dem Haushalt', () {
    const one = Household(adults: 1);
    const eight = Household(adults: 4, children: 3, babies: 1);
    expect(householdTarget('blankets', one), 1);
    expect(householdTarget('blankets', eight), 8);
    expect(householdTarget('masks', eight), 21);
    expect(
      householdTarget('toilet_paper', const Household(adults: 4)),
      10,
      reason: 'vier Personen, zehn Tage: wie bisher im Katalog',
    );
    expect(
      householdTarget('toilet_paper', one.copyWith(targetDays: 3)),
      greaterThanOrEqualTo(2),
    );
    // Ein Radio reicht für alle.
    expect(householdTarget('crank_radio', eight), isNull);
  });

  test('jede Regel gehört zu einem Katalogartikel mit Sollmenge', () {
    final catalog = loadTestAppData().catalog;
    for (final id in [
      'blankets',
      'masks',
      'toilet_paper',
      'soap',
      'wet_wipes',
      'disposable_dishes',
    ]) {
      expect(catalog[id]?.target, isNotNull, reason: id);
      expect(householdTarget(id, const Household()), greaterThan(0));
    }
  });

  test('andere Sollmenge lässt den Rest des Artikels unverändert', () {
    final Catalog catalog = loadTestAppData().catalog;
    final item = catalog['blankets']!;
    final changed = item.withTarget(8);
    expect(changed.toJson(), {...item.toJson(), 'target': 8});
    expect(changed.step, item.step);
  });
}
