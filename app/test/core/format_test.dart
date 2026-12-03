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
}
