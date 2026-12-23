import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/core/format.dart';
import 'package:vorratskammer/domain/calculation/supply_calculator.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/expiry.dart';
import 'package:vorratskammer/domain/inventory/unit_options.dart';
import 'package:vorratskammer/domain/reminders/reminder_planner.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/domain/standards/country_standard.dart';
import 'package:vorratskammer/state/providers.dart';

import '../helpers.dart';

/// Rechnen an den Rändern: exakt passender Vorrat, Zeitumstellung,
/// Schalttage und kleine Mengen. Die CI läuft mit TZ=Europe/Berlin, sonst
/// prüfte sie die Zeitumstellung nicht.
void main() {
  final data = loadTestAppData();

  test('genau passender Vorrat reicht genau so viele Tage', () {
    for (final country in ['de', 'at', 'ch', 'us']) {
      final d = loadTestAppData(country: country);
      final calc = SupplyCalculator(d.standard, d.catalog);
      for (var i = 0; i < 6 * 5 * 3 * 3 * 3; i++) {
        final h = Household(
          adults: 1 + i % 6,
          children: i ~/ 6 % 5,
          babies: i ~/ 30 % 3,
          pets: {PetType.dog: i ~/ 90 % 3, PetType.cat: i ~/ 270 % 3},
          country: country,
        );
        for (final target in d.standard.dayOptions) {
          // Auf Milliliter aufgerundet, wie man es eintippen würde.
          final need =
              (calc.waterNeedPerDay(h) * target * 1000 - 1e-6).ceil() / 1000;
          final r = calc.calculate(
            household: h.copyWith(targetDays: target),
            scenario: Scenario.standard,
            today: DateTime(2026, 12, 3),
            batches: [
              Batch(id: 'w', itemId: 'water_own', quantity: need),
              const Batch(id: 'f', itemId: 'oil_1000', quantity: 9999),
            ],
          );
          expect(r.daysCovered, target, reason: '$country ${h.toJson()}');
          expect(r.waterMissing, 0);
        }
      }
    }
  });

  test('Tage bis MHD und Erinnerung stimmen über vier Jahre', () {
    Batch until(DateTime day) =>
        Batch(id: 'x', itemId: 'pasta_500', quantity: 1, bestBefore: day);
    for (var i = 0; i < 1500; i++) {
      final today = DateTime(2026, 12, 3 + i, 12);
      for (final off in [0, 1, 2, 29, 30, 31]) {
        final list = expiringBatches(
          batches: [until(addCalendarDays(today, off))],
          catalog: data.catalog,
          today: today,
        );
        if (off <= bestBeforeWarningDays) {
          expect(list.single.daysLeft, off, reason: '$today');
        } else {
          expect(list, isEmpty, reason: '$today');
        }
      }
      final soon = planReminders(
        batches: [until(addCalendarDays(today, 60))],
        catalog: data.catalog,
        now: today,
      ).firstWhere((r) => r.kind == ReminderKind.soon);
      expect(
        soon.at,
        DateTime(today.year, today.month, today.day + 60 - 30, 9),
      );
    }
  });

  test('Einheit hin und zurück ergibt dieselbe Menge', () {
    for (final options in unitOptions.values) {
      for (final from in options) {
        for (final to in options) {
          for (final q in [0.3, 1.0, 5.0, 30.0, 250.0]) {
            final there = convertUnit(q, from, to);
            expect(there, greaterThan(0), reason: '$q ${from.id}→${to.id}');
            expect(convertUnit(there, to, from), closeTo(q, 1e-6));
          }
        }
      }
    }
  });

  test('viele kleine Schritte hinterlassen keine Reste', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final inv = c.read(inventoryProvider.notifier);
    for (var i = 0; i < 10; i++) {
      inv.adjust('spirit_fuel', 0.1);
    }
    expect(quantityOf(c.read(inventoryProvider), 'spirit_fuel'), 1);
    for (var i = 0; i < 10; i++) {
      inv.adjust('spirit_fuel', -0.1);
    }
    expect(c.read(inventoryProvider), isEmpty);
  });

  test('ein neuer Tag kommt in der App an', () {
    var now = DateTime(2026, 12, 3, 23);
    final c = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(c.dispose);
    expect(c.read(todayProvider).day, 3);
    now = DateTime(2026, 12, 5, 8);
    c.invalidate(todayProvider);
    expect(c.read(todayProvider).day, 5);
  });

  test('sehr viele MHD: der Vorrats-Check bleibt im Plan', () {
    final plan = planReminders(
      batches: [
        for (var i = 0; i < 200; i++)
          Batch(
            id: '$i',
            itemId: 'pasta_500',
            quantity: 1,
            bestBefore: DateTime(2027, 1, 10 + i % 100),
          ),
      ],
      catalog: data.catalog,
      now: DateTime(2026, 12, 3),
    );
    expect(plan.where((r) => r.kind == ReminderKind.checkup), hasLength(1));
    expect(plan.map((r) => r.id).toSet(), hasLength(plan.length));
  });

  test('Zahlen lesen und zeigen', () {
    expect(formatQty(0.75), '0,75');
    expect(formatQty(2), '2');
    expect(formatQty(0.001), '<0,01');
    expect(formatQty(100.5), '100,5');
    expect(formatExact(0.333), '0,333');
    expect(formatExact(100), '100');
    expect(parseDecimal('1.234,5'), 1234.5);
    expect(parseDecimal('1,234.5'), 1234.5);
    expect(parseDecimal('1.750'), 1.75);
    expect(parseDecimal('1.750', grouped: true), 1750);
    expect(parseDecimal('0.750', grouped: true), 0.75);
    expect(parseDecimal('1.2.3'), isNull);
  });
}
