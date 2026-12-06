import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/purchase/pro_store.dart';

void main() {
  test('PreviewProStore zeigt den Preis, kauft aber nichts', () async {
    const store = PreviewProStore('5,99 €');
    expect(store.supported, isTrue);
    expect(await store.price(), '5,99 €');
    expect(await store.buy(), isFalse);
    await store.restore();
    expect(await store.events.isEmpty, isTrue);
  });
}
