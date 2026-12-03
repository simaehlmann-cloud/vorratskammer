import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/core/format.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/inventory/custom_item.dart';

void main() {
  test('Lebensmittel behält nur kcal und Kochen', () {
    final i = buildCustomItem(
      id: 'x',
      category: Category.food,
      name: '  Linsen ',
      unit: 'Dose',
      liters: 2,
      kcal: 600,
      needsCooking: true,
      target: 5,
    );
    expect(i.name, 'Linsen');
    expect(i.kcal, 600);
    expect(i.liters, 0);
    expect(i.needsCooking, isTrue);
    expect(i.target, isNull);
    expect(i.isCustom, isTrue);
  });

  test('Ausstattung: Sollmenge mindestens 1, Einheit Standard Stück', () {
    final i = buildCustomItem(
      id: 'x',
      category: Category.energy,
      name: 'Stirnlampe',
      unit: ' ',
      kcal: 100,
      target: 0,
    );
    expect(i.unit, 'Stück');
    expect(i.kcal, 0);
    expect(i.target, 1);
  });

  test('Rucksack und Dokumente werden Abhak-Punkte', () {
    final i = buildCustomItem(
      id: 'x',
      category: Category.goBag,
      name: 'Ersatzbrille',
      target: 4,
    );
    expect(i.isChecklist, isTrue);
    expect(i.target, 1);
    expect(i.unit, 'erledigt');
  });

  test('ID aus Barcode stabil, sonst aus Zeit; JSON-Rundreise', () {
    expect(
      customItemId(barcode: '4006381333931', now: DateTime(2026)),
      'custom_ean_4006381333931',
    );
    expect(customItemId(now: DateTime(2026)), startsWith('custom_'));
    final i = buildCustomItem(
      id: 'custom_ean_1',
      category: Category.water,
      name: 'Wasser 0,75 l',
      unit: 'Flasche',
      liters: 0.75,
      barcode: '96385074',
    );
    final back = CatalogItem.fromJson(i.toJson());
    expect(back.liters, 0.75);
    expect(back.barcode, '96385074');
    expect(back.isCustom, isTrue);
  });

  test('parseDecimal versteht Komma und Punkt', () {
    expect(parseDecimal('1,5'), 1.5);
    expect(parseDecimal(' 2.25 '), 2.25);
    expect(parseDecimal('1 000'), 1000);
    expect(parseDecimal(''), isNull);
    expect(parseDecimal('abc'), isNull);
  });
}
