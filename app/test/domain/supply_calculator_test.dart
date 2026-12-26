import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/calculation/supply_calculator.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/domain/standards/country_standard.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final standard = CountryStandard.fromJson(_json('assets/standards/de.json'));
  final catalog = Catalog.fromJson(_json('assets/catalog/de.json'));
  final calc = SupplyCalculator(standard, catalog);
  final today = DateTime(2026, 12, 3);

  var nextId = 0;
  Batch b(String itemId, double qty, {DateTime? bestBefore}) => Batch(
    id: 'b${nextId++}',
    itemId: itemId,
    quantity: qty,
    bestBefore: bestBefore,
  );

  SupplyResult run(
    List<Batch> batches, {
    Household household = const Household(adults: 1),
    Scenario scenario = Scenario.standard,
  }) => calc.calculate(
    household: household,
    batches: batches,
    scenario: scenario,
    today: today,
  );

  group('Standard DE', () {
    test('lädt Quelle und Grundwerte', () {
      expect(standard.country, 'DE');
      expect(standard.defaultDays, 10);
      expect(standard.waterLitersPerAdultDay, 2.0);
      expect(standard.sourceUrl, startsWith('https://'));
    });

    test('markiert ungeprüfte Werte', () {
      expect(standard.unverifiedValues, isNot(contains('energy')));
      expect(standard.unverifiedValues, contains('memberFactors'));
      expect(standard.unverifiedValues, isNot(contains('water')));
    });

    test('jeder Katalogartikel hat eine gültige Kategorie', () {
      expect(catalog.items, isNotEmpty);
      for (final c in Category.values) {
        expect(catalog.inCategory(c), isNotEmpty, reason: c.name);
      }
    });
  });

  group('Bedarf', () {
    test('1 Erwachsener: 2 l Wasser und 2.200 kcal pro Tag', () {
      const h = Household(adults: 1);
      expect(calc.waterNeedPerDay(h), 2.0);
      expect(calc.kcalNeedPerDay(h), 2200);
    });

    test('Kinder, Babys und Haustiere erhöhen den Bedarf', () {
      const alone = Household(adults: 2);
      const family = Household(
        adults: 2,
        children: 1,
        babies: 1,
        pets: {PetType.dog: 1},
      );
      expect(
        calc.waterNeedPerDay(family),
        greaterThan(calc.waterNeedPerDay(alone)),
      );
      expect(
        calc.kcalNeedPerDay(family),
        greaterThan(calc.kcalNeedPerDay(alone)),
      );
    });

    test('Haustiere brauchen Wasser, aber keine Menschen-Kalorien', () {
      const h = Household(adults: 0, pets: {PetType.cat: 2});
      expect(calc.waterNeedPerDay(h), closeTo(0.4, 1e-9));
      expect(calc.kcalNeedPerDay(h), 0);
    });
  });

  group('Versorgte Tage und Engpass', () {
    test('leerer Vorrat: 0 Tage, Engpass Wasser', () {
      final r = run([]);
      expect(r.daysCovered, 0);
      expect(r.bottleneck, Bottleneck.water);
    });

    test('Wasser begrenzt, wenn genug Essen da ist', () {
      // 4 × 1,5 l = 6 l → 3 Tage; 10 × 1.750 kcal = 17.500 → 7,9 Tage.
      final r = run([b('water_bottle_1_5', 4), b('rice_500', 10)]);
      expect(r.daysCovered, 3);
      expect(r.bottleneck, Bottleneck.water);
    });

    test('Essen begrenzt, wenn genug Wasser da ist', () {
      final r = run([b('water_canister_10', 2), b('crispbread_250', 5)]);
      // 4.750 kcal / 2.200 = 2,16 → 2 Tage.
      expect(r.daysCovered, 2);
      expect(r.bottleneck, Bottleneck.food);
    });

    test('selbst abgefülltes Wasser zählt literweise', () {
      // 20 l eigene Behälter + 6 l Flaschen = 26 l / 2 l am Tag = 13 Tage.
      final r = run([b('water_own', 20), b('water_bottle_1_5', 4)]);
      expect(r.waterDays, closeTo(13, 1e-9));
    });

    test('rundet konservativ ab', () {
      // 19,5 l / 2 l = 9,75 Tage → 9.
      final r = run([b('water_bottle_1_5', 13), b('oil_1000', 3)]);
      expect(r.waterDays, closeTo(9.75, 1e-9));
      expect(r.daysCovered, 9);
    });

    test('Ziel erreicht: kein Engpass, keine Lücke', () {
      final r = run([b('water_canister_10', 2), b('oil_1000', 3)]);
      expect(r.daysCovered, greaterThanOrEqualTo(10));
      expect(r.bottleneck, Bottleneck.none);
      expect(r.waterMissing, 0);
      expect(r.kcalMissing, 0);
    });

    test('Lücke bis zum Ziel wird berechnet', () {
      final r = run([b('water_bottle_1_5', 4)]);
      expect(r.waterMissing, closeTo(20 - 6, 1e-9));
      expect(r.kcalMissing, 22000);
    });

    test('Mehrere Chargen desselben Artikels werden addiert', () {
      final r = run([b('water_bottle_1_5', 2), b('water_bottle_1_5', 2)]);
      expect(r.waterAvailable, 6);
    });

    test('unbekannte Artikel-IDs werden ignoriert statt abzustürzen', () {
      final r = run([b('gibt_es_nicht', 5)]);
      expect(r.waterAvailable, 0);
      expect(r.kcalAvailable, 0);
    });
  });

  group('MHD', () {
    test('abgelaufene Chargen zählen nicht', () {
      final r = run([
        b('water_bottle_1_5', 10, bestBefore: DateTime(2026, 12, 2)),
        b('water_bottle_1_5', 2, bestBefore: DateTime(2026, 12, 3)),
      ]);
      expect(r.waterAvailable, 3);
    });

    test('Ampel: ok, bald (≤ 30 Tage), abgelaufen', () {
      expect(bestBeforeStatus(null, today), BestBeforeStatus.ok);
      expect(
        bestBeforeStatus(DateTime(2027, 1, 3), today),
        BestBeforeStatus.ok,
      );
      expect(
        bestBeforeStatus(DateTime(2027, 1, 2), today),
        BestBeforeStatus.soon,
      );
      expect(bestBeforeStatus(today, today), BestBeforeStatus.soon);
      expect(
        bestBeforeStatus(DateTime(2026, 12, 2), today),
        BestBeforeStatus.expired,
      );
    });

    test('Uhrzeit spielt keine Rolle', () {
      expect(
        bestBeforeStatus(DateTime(2026, 12, 3), DateTime(2026, 12, 3, 23, 59)),
        BestBeforeStatus.soon,
      );
    });
  });

  group('Szenario Stromausfall', () {
    final cookingOnly = [b('water_canister_10', 2), b('pasta_500', 20)];

    test('Nudeln zählen ohne Kocher nicht', () {
      final r = run(cookingOnly, scenario: Scenario.blackout);
      expect(r.kcalAvailable, 0);
      expect(r.kcalExcludedByScenario, 35000);
      expect(r.bottleneck, Bottleneck.food);
    });

    test('Kocher ohne Brennstoff reicht nicht', () {
      final r = run([
        ...cookingOnly,
        b('stove', 1),
      ], scenario: Scenario.blackout);
      expect(r.kcalAvailable, 0);
      expect(r.hasCookingSetup, isFalse);
    });

    test('Kocher mit Gaskartusche: Nudeln zählen wieder', () {
      final r = run([
        ...cookingOnly,
        b('stove', 1),
        b('gas_cartridge', 2),
      ], scenario: Scenario.blackout);
      expect(r.kcalAvailable, 35000);
      expect(r.kcalExcludedByScenario, 0);
    });

    test('verzehrfertige Konserven zählen immer', () {
      final r = run([b('stew_800', 5)], scenario: Scenario.blackout);
      expect(r.kcalAvailable, 3200);
    });

    test('im Standard-Szenario zählen Nudeln auch ohne Kocher', () {
      final r = run(cookingOnly);
      expect(r.kcalAvailable, 35000);
    });
  });

  group('Ausstattung', () {
    test('Ist/Soll je Bereich, Überbestand wird gedeckelt', () {
      final r = run([b('crank_radio', 3)]);
      expect(r.equipment[Category.info]!.complete, 1);
      expect(r.equipment[Category.info]!.items, 1);
      expect(r.coverageOf(Category.info), 1);
    });

    test('jeder Artikel zählt gleich, unabhängig von seiner Sollmenge', () {
      // Energie: Kochstelle (ein Punkt), Taschenlampe, Kerzen (10),
      // Streichhölzer, AA (12), Powerbank, Decken, Feuerlöscher.
      // Ergänzungen (Aggregat usw.) zählen nicht. Nur Taschenlampe
      // vollständig, Kerzen zur Hälfte.
      final r = run([b('flashlight', 1), b('candles', 5), b('generator', 1)]);
      final e = r.equipment[Category.energy]!;
      expect(e.items, 8);
      expect(e.complete, 1);
      expect(e.ratio, closeTo(1.5 / 8, 1e-9));
    });

    test(
      'Kochstelle: Gasgrill + Gasflasche oder Spirituskocher + Spiritus',
      () {
        expect(
          run([b('gas_grill', 1), b('propane_bottle', 1)]).hasCookingSetup,
          isTrue,
        );
        expect(
          run([b('spirit_stove', 1), b('spirit_fuel', 1)]).hasCookingSetup,
          isTrue,
        );
        expect(
          run([b('gas_grill', 1), b('gas_cartridge', 1)]).hasCookingSetup,
          isFalse,
        );
        expect(
          run([b('stove', 1), b('propane_bottle', 1)]).hasCookingSetup,
          isFalse,
        );
      },
    );

    test('Notfallplan: drei neue Abhak-Punkte in der Dokumentenmappe', () {
      final r = run([
        b('plan_meeting_point', 1),
        b('plan_kids', 1),
        b('plan_neighbors', 1),
      ]);
      expect(r.equipment[Category.documents]!.complete, 3);
      expect(r.equipment[Category.documents]!.items, 12);
      // Kühlbox und Brennholz sind Ergänzungen.
      final e = run([b('cooler_box', 1), b('firewood', 1)]);
      expect(e.equipment[Category.energy]!.complete, 0);
    });

    test('leerer Bereich hat 0 % Abdeckung', () {
      final r = run([]);
      expect(r.coverageOf(Category.health), 0);
    });

    test('Wasser-Abdeckung ist auf 100 % gedeckelt', () {
      final r = run([b('water_canister_10', 10)]);
      expect(r.coverageOf(Category.water), 1);
    });
  });
}
