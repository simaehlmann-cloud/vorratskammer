import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/calculation/milestones.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';

SupplySnapshot snap({
  int days = 0,
  int target = 10,
  Set<Category> complete = const {},
  Scenario scenario = Scenario.standard,
  String household = 'h',
}) => SupplySnapshot(
  scenario: scenario,
  targetDays: target,
  household: household,
  daysCovered: days,
  completeCategories: complete,
);

void main() {
  test('beim ersten Stand und ohne Fortschritt nichts', () {
    expect(milestoneBetween(null, snap(days: 10)), isNull);
    expect(milestoneBetween(snap(days: 4), snap(days: 5)), isNull);
    expect(milestoneBetween(snap(days: 10), snap(days: 10)), isNull);
    // Rückschritt feiert man nicht.
    expect(milestoneBetween(snap(days: 8), snap(days: 2)), isNull);
  });

  test('Ziel erreicht schlägt alles andere', () {
    final m = milestoneBetween(
      snap(days: 2),
      snap(days: 11, complete: {Category.info}),
    );
    expect(m, isA<GoalReached>().having((g) => g.days, 'days', 10));
  });

  test('Zwischenmarken 3 und 7 Tage, die größte zählt', () {
    expect(
      milestoneBetween(snap(days: 2), snap(days: 3)),
      isA<DaysReached>().having((d) => d.days, 'days', 3),
    );
    expect(
      milestoneBetween(snap(days: 1), snap(days: 8)),
      isA<DaysReached>().having((d) => d.days, 'days', 7),
    );
    // Marken ab dem Ziel entfallen (Ziel 3 Tage: nur „Ziel erreicht“).
    expect(
      milestoneBetween(snap(days: 1, target: 3), snap(days: 3, target: 3)),
      isA<GoalReached>(),
    );
    expect(
      milestoneBetween(snap(days: 3, target: 7), snap(days: 6, target: 7)),
      isNull,
    );
  });

  test('neu kompletter Ausstattungsbereich', () {
    final m = milestoneBetween(
      snap(days: 1, complete: {Category.water}),
      snap(days: 1, complete: {Category.water, Category.health}),
    );
    expect(
      m,
      isA<CategoryComplete>().having(
        (c) => c.category,
        'category',
        Category.health,
      ),
    );
    // Wasser oder Essen allein zählen über die Tage, nicht als Bereich.
    expect(
      milestoneBetween(
        snap(days: 1),
        snap(days: 1, complete: {Category.water}),
      ),
      isNull,
    );
  });

  test('kein Erfolg, wenn sich Haushalt, Ziel oder Szenario ändern', () {
    expect(
      milestoneBetween(snap(days: 2, household: 'a'), snap(days: 10)),
      isNull,
    );
    expect(milestoneBetween(snap(days: 2, target: 14), snap(days: 10)), isNull);
    expect(
      milestoneBetween(
        snap(days: 2, scenario: Scenario.blackout),
        snap(days: 10),
      ),
      isNull,
    );
  });

  test('Evakuierung: nur Bereiche im Fokus, keine Tage', () {
    const s = Scenario.evacuation;
    expect(
      milestoneBetween(snap(days: 1, scenario: s), snap(days: 10, scenario: s)),
      isNull,
    );
    expect(
      milestoneBetween(
        snap(scenario: s),
        snap(scenario: s, complete: {Category.goBag}),
      ),
      isA<CategoryComplete>(),
    );
    expect(
      milestoneBetween(
        snap(scenario: s),
        snap(scenario: s, complete: {Category.energy}),
      ),
      s.focus.contains(Category.energy) ? isA<CategoryComplete>() : isNull,
    );
  });
}
