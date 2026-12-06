import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/kitchen/recipe.dart';
import 'package:vorratskammer/domain/kitchen/recipes.dart';
import 'package:vorratskammer/domain/outdoor/dutch_oven.dart';
import 'package:vorratskammer/features/outdoor/dutch_oven_calculator.dart';

void main() {
  group('Briketts-Rechner', () {
    test('Faustregel: doppelter Durchmesser in Zoll ergibt 180 °C', () {
      for (final inch in dutchOvenSizes) {
        final b = briquettes(
          diameterInch: inch,
          celsius: 180,
          mode: HeatMode.bake,
        );
        expect(b.total, 2 * inch, reason: '$inch');
      }
      // Der 12-Zoll-Topf zum Backen: 16 oben, 8 unten, wie im Brotrezept.
      final bread = briquettes(
        diameterInch: 12,
        celsius: 180,
        mode: HeatMode.bake,
      );
      expect((bread.top, bread.bottom), (16, 8));
    });

    test('heißer heißt mehr Briketts, etwa eines je 7 °C', () {
      int total(int c) =>
          briquettes(diameterInch: 12, celsius: c, mode: HeatMode.roast).total;
      expect(total(200), 27);
      expect(total(160), 21);
      expect(total(230) > total(220), isTrue);
      // Außerhalb des Bereichs wird begrenzt.
      expect(total(400), total(maxCelsius));
      expect(total(0), total(minCelsius));
    });

    test('Verteilung je Garart', () {
      BriquetteSplit b(HeatMode m) =>
          briquettes(diameterInch: 12, celsius: 180, mode: m);
      expect(b(HeatMode.bake).top, greaterThan(b(HeatMode.bake).bottom));
      expect(b(HeatMode.roast).top, b(HeatMode.roast).bottom);
      expect(b(HeatMode.stew).bottom, greaterThan(b(HeatMode.stew).top * 2));
      expect(b(HeatMode.fry).top, 0);
      for (final m in HeatMode.values) {
        for (final inch in dutchOvenSizes) {
          for (var c = minCelsius; c <= maxCelsius; c += 10) {
            final x = briquettes(diameterInch: inch, celsius: c, mode: m);
            expect(x.top, greaterThanOrEqualTo(0));
            expect(x.bottom, greaterThanOrEqualTo(3), reason: '$m $inch $c');
          }
        }
      }
    });

    test('kalt oder windig: etwa 15 % mehr, mindestens 2', () {
      final calm = briquettes(
        diameterInch: 12,
        celsius: 180,
        mode: HeatMode.bake,
      );
      final cold = briquettes(
        diameterInch: 12,
        celsius: 180,
        mode: HeatMode.bake,
        coldOrWindy: true,
      );
      expect(cold.total, calm.total + 4);
      final small = briquettes(
        diameterInch: 8,
        celsius: 140,
        mode: HeatMode.bake,
        coldOrWindy: true,
      );
      expect(
        small.total,
        briquettes(diameterInch: 8, celsius: 140, mode: HeatMode.bake).total +
            2,
      );
    });

    test('Bild: so viele Briketts wie gerechnet, alle im Topf', () {
      for (final lid in [true, false]) {
        for (var n = 0; n <= 40; n++) {
          final pts = BriquettePainter.layout(n, lid: lid);
          expect(pts, hasLength(n));
          for (final p in pts) {
            expect(p.distance, lessThanOrEqualTo(0.85));
          }
        }
      }
    });
  });

  group('Zeitschaltuhr', () {
    test('Drehen alle 15 Minuten, Nachlegen nach 45, Ende', () {
      expect(dutchOvenSchedule(60), const [
        TimerEvent(15, TimerCue.turn),
        TimerEvent(30, TimerCue.turn),
        TimerEvent(45, TimerCue.refill),
        TimerEvent(60, TimerCue.done),
      ]);
      // Kurz vor Schluss lohnt kein Nachlegen mehr.
      expect(dutchOvenSchedule(50)[2], const TimerEvent(45, TimerCue.turn));
      expect(dutchOvenSchedule(10), const [TimerEvent(10, TimerCue.done)]);
      expect(dutchOvenSchedule(45).last, const TimerEvent(45, TimerCue.done));
      final long = dutchOvenSchedule(120);
      expect(long.where((e) => e.cue == TimerCue.refill).map((e) => e.minute), [
        45,
        90,
      ]);
    });

    test('Rezepte mit Dutch-Oven-Hitze passen in den Rechner', () {
      final withHeat = recipes.where((r) => r.dutchOven != null).toList();
      expect(withHeat.length, greaterThanOrEqualTo(4));
      for (final r in withHeat) {
        final h = r.dutchOven!;
        expect(r.vessel, Vessel.dutchOven, reason: r.id);
        expect(h.celsius, inInclusiveRange(minCelsius, maxCelsius));
        expect(h.minutes % 5, 0, reason: r.id);
        expect(h.minutes, inInclusiveRange(10, 240), reason: r.id);
      }
    });
  });
}
