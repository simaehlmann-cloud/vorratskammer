import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/core/format.dart';

void main() {
  test('Tausenderpunkt und Aufrunden', () {
    expect(formatInt(0), '0');
    expect(formatInt(950), '950');
    expect(formatInt(1750), '1.750');
    expect(formatInt(33609.2), '33.610');
    expect(formatInt(1234567), '1.234.567');
  });

  test('Menge und Datum', () {
    expect(formatQty(3), '3');
    expect(formatQty(2.5), '2,5');
    expect(formatDate(DateTime(2027, 1, 5)), '05.01.2027');
    expect(isoDate(DateTime(2027, 1, 5, 23)), '2027-01-05');
  });
}
