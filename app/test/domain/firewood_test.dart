import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/outdoor/firewood.dart';

/// Werte aus LWF Bayern, Merkblatt 12 (kWh je Raummeter) und 20.
void main() {
  double perRm(WoodSpecies sp, double waterContent) => computeFirewood(
    species: sp,
    amount: 1,
    unit: WoodUnit.stacked,
    // Wassergehalt → Holzfeuchte, wie ein Messgerät sie anzeigt.
    moisture: waterContent / (1 - waterContent),
  ).kwh;

  test('kWh je Raummeter stimmen mit dem LWF-Merkblatt überein', () {
    final expected = <WoodSpecies, Map<double, int>>{
      WoodSpecies.spruce: {0.15: 1348, 0.20: 1333, 0.30: 1304, 0.50: 1199},
      WoodSpecies.pine: {0.15: 1533, 0.20: 1516, 0.30: 1483},
      WoodSpecies.beech: {0.15: 1907, 0.20: 1885, 0.30: 1841, 0.50: 1687},
      WoodSpecies.oak: {0.15: 1951, 0.20: 1929},
      WoodSpecies.poplar: {0.15: 1206, 0.20: 1192},
      WoodSpecies.birch: {0.15: 1798, 0.20: 1777},
    };
    for (final MapEntry(key: sp, value: rows) in expected.entries) {
      for (final MapEntry(key: w, value: kwh) in rows.entries) {
        expect(perRm(sp, w), closeTo(kwh, 8), reason: '${sp.name} $w');
      }
    }
  });

  test('Holzfeuchte 25 % entspricht 20 % Wassergehalt', () {
    expect(waterContentFromMoisture(0.25), closeTo(0.20, 1e-9));
    expect(waterContentFromMoisture(1.0), closeTo(0.50, 1e-9));
  });

  test('Heizwert je kg sinkt mit der Feuchte (Merkblatt-Tabelle)', () {
    double perKg(double w) => computeFirewood(
      species: WoodSpecies.beech,
      amount: 1,
      unit: WoodUnit.solid,
      moisture: w / (1 - w),
    ).kwhPerKg;
    expect(perKg(0.15), closeTo(4.15, 0.01));
    expect(perKg(0.20), closeTo(3.86, 0.01));
    expect(perKg(0.50), closeTo(2.16, 0.01));
  });

  test('Raummaße: Schüttraummeter enthält weniger Holz als Raummeter', () {
    double kwh(WoodUnit u) => computeFirewood(
      species: WoodSpecies.beech,
      amount: 1,
      unit: u,
      moisture: 0.18,
    ).kwh;
    expect(kwh(WoodUnit.loose), lessThan(kwh(WoodUnit.stacked)));
    expect(kwh(WoodUnit.stacked), lessThan(kwh(WoodUnit.solid)));
    // 1 Cord ≈ 3,6 Raummeter.
    expect(kwh(WoodUnit.cord) / kwh(WoodUnit.stacked), closeTo(3.62, 0.01));
  });

  test('1 Ster Buche ≈ 190 Liter Heizöl, Heiztage plausibel', () {
    final r = computeFirewood(
      species: WoodSpecies.beech,
      amount: 1,
      unit: WoodUnit.stacked,
      moisture: 0.25,
    );
    expect(r.oilLiters, closeTo(190, 5));
    // 6-kW-Ofen, 8 h am Tag: 48 kWh/Tag bei 75 % Wirkungsgrad.
    expect(r.heatingDays(stoveKw: 6, hoursPerDay: 8), closeTo(29.4, 0.5));
  });

  test('Kilogramm: Umrechnung hängt von Holzart ab und ist umkehrbar', () {
    final kg = convertWood(
      amount: 1,
      from: WoodUnit.stacked,
      to: WoodUnit.kilogram,
      species: WoodSpecies.beech,
    );
    // 0,7 fm × 558 kg / (1 − 15,3 % Wasser) ≈ 461 kg.
    expect(kg, closeTo(461, 1));
    expect(
      convertWood(
        amount: kg,
        from: WoodUnit.kilogram,
        to: WoodUnit.stacked,
        species: WoodSpecies.beech,
      ),
      closeTo(1, 1e-9),
    );
    // Fichte ist leichter: gleiche Kilos = mehr Raummeter.
    expect(
      convertWood(
        amount: 461,
        from: WoodUnit.kilogram,
        to: WoodUnit.stacked,
        species: WoodSpecies.spruce,
      ),
      greaterThan(1.4),
    );
    // Energie hängt am Gewicht, nicht an der Einheit.
    final byKg = computeFirewood(
      species: WoodSpecies.beech,
      amount: kg,
      unit: WoodUnit.kilogram,
      moisture: stockMoisture,
    );
    final byRm = computeFirewood(
      species: WoodSpecies.beech,
      amount: 1,
      unit: WoodUnit.stacked,
      moisture: stockMoisture,
    );
    expect(byKg.kwh, closeTo(byRm.kwh, 1e-6));
    expect(WoodUnit.kilogram.step, 5);
    expect(WoodUnit.stacked.step, 0.5);
  });
}
