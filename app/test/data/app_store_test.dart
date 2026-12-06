import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/outdoor/firewood.dart';
import 'package:vorratskammer/domain/standards/country_standard.dart';

void main() {
  group('PersistedState', () {
    test('Rundreise über JSON verliert nichts', () {
      final state = PersistedState(
        onboarded: true,
        household: const Household(
          adults: 2,
          children: 1,
          babies: 1,
          pets: {PetType.dog: 1},
          targetDays: 14,
        ),
        batches: [
          Batch(
            id: 'a',
            itemId: 'water_bottle_1_5',
            quantity: 6,
            bestBefore: DateTime(2027, 5, 31),
            location: 'Keller',
          ),
          const Batch(id: 'b', itemId: 'candles', quantity: 2.5),
        ],
      );
      final back = SharedPrefsStore.decode(jsonEncode(state.toJson()));
      expect(back.onboarded, isTrue);
      expect(back.household.children, 1);
      expect(back.household.pets, {PetType.dog: 1});
      expect(back.household.targetDays, 14);
      expect(back.batches, hasLength(2));
      expect(back.batches.first.bestBefore, DateTime(2027, 5, 31));
      expect(back.batches.first.location, 'Keller');
      expect(back.batches.last.quantity, 2.5);
      expect(back.batches.last.bestBefore, isNull);
    });

    test('Brennholz-Einheit und Holzart werden gespeichert', () {
      const h = Household(
        firewoodUnitChoice: WoodUnit.kilogram,
        firewoodSpecies: WoodSpecies.oak,
      );
      final back = Household.fromJson(
        jsonDecode(jsonEncode(h.toJson())) as Map<String, dynamic>,
      );
      expect(back.firewoodUnit, WoodUnit.kilogram);
      expect(back.firewoodSpecies, WoodSpecies.oak);
      // Ohne Wahl: Raummeter, in den USA Cord; Unbekanntes wird verworfen.
      expect(const Household().firewoodUnit, WoodUnit.stacked);
      expect(const Household(country: 'us').firewoodUnit, WoodUnit.cord);
      final broken = Household.fromJson({
        'firewoodUnit': 'barrel',
        'firewoodSpecies': 42,
      });
      expect(broken.firewoodUnit, WoodUnit.stacked);
      expect(broken.firewoodSpecies, WoodSpecies.beech);
    });

    test('MHD wird ohne Uhrzeit gespeichert', () {
      final json = Batch(
        id: 'a',
        itemId: 'x',
        quantity: 1,
        bestBefore: DateTime(2027, 1, 2, 23, 59),
      ).toJson();
      expect(json['bestBefore'], '2027-01-02');
    });

    test('leerer oder kaputter Speicher ergibt frischen Zustand', () {
      for (final raw in [null, '', 'kein json', '[]', '42']) {
        final s = SharedPrefsStore.decode(raw);
        expect(s.onboarded, isFalse, reason: '$raw');
        expect(s.batches, isEmpty, reason: '$raw');
      }
    });

    test('beschädigte Chargen werden übersprungen, gute bleiben', () {
      final raw = jsonEncode({
        'schema': 1,
        'onboarded': true,
        'household': {
          'adults': -3,
          'targetDays': 0,
          'pets': {'drache': 2},
        },
        'batches': [
          {'id': 'ok', 'itemId': 'candles', 'quantity': 3},
          {'id': 'neg', 'itemId': 'candles', 'quantity': -1},
          {'itemId': 'candles', 'quantity': 1},
          'quatsch',
          {'id': 'd', 'itemId': 'candles', 'quantity': 1, 'bestBefore': 'x'},
        ],
      });
      final s = SharedPrefsStore.decode(raw);
      expect(s.batches.map((b) => b.id), ['ok', 'd']);
      expect(s.batches.last.bestBefore, isNull);
      expect(s.household.adults, 2, reason: 'ungültig → Standardwert');
      expect(s.household.targetDays, 10);
      expect(s.household.pets, isEmpty);
    });
  });
}
