import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:vorratskammer/data/purchase/in_app_purchase_store.dart';
import 'package:vorratskammer/data/purchase/pro_store.dart';

/// Der echte Store-Code gegen einen nachgebauten App Store.
void main() {
  late _FakeIap iap;
  late InAppPurchaseStore store;
  late List<ProStoreEvent> events;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    iap = _FakeIap();
    store = InAppPurchaseStore(iap);
    events = [];
    store.events.listen(events.add);
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await store.dispose();
  });

  test('Kauf schaltet frei und wird beim Store abgeschlossen', () async {
    expect(await store.price(), '5,99 €');
    expect(await store.buy(), isTrue);
    iap.push(PurchaseStatus.purchased, pendingComplete: true);
    await pumpEventQueue();
    expect(events.single, isA<ProUnlocked>());
    expect(iap.completed, 1);
  });

  test('Abbruch, Warten auf Eltern und Fehler schalten nichts frei', () async {
    for (final s in [
      PurchaseStatus.canceled,
      PurchaseStatus.pending,
      PurchaseStatus.error,
    ]) {
      iap.push(s);
    }
    await pumpEventQueue();
    expect(events, [isA<ProCanceled>(), isA<ProPending>(), isA<ProFailed>()]);
  });

  test('fremdes Produkt schaltet nichts frei', () async {
    iap.push(PurchaseStatus.purchased, id: 'etwas_anderes');
    await pumpEventQueue();
    expect(events, isEmpty);
  });

  test('offline: kein Preis, kein Kauf, später klappt es', () async {
    iap.offline = true;
    expect(await store.price(), isNull);
    expect(await store.buy(), isFalse);
    iap.offline = false;
    expect(await store.price(), '5,99 €');
  });

  test('Wiederherstellen mit und ohne früheren Kauf', () async {
    await store.restore();
    await pumpEventQueue();
    expect(events.single, isA<ProNothingToRestore>());

    events.clear();
    iap.owned = true;
    await store.restore();
    await pumpEventQueue();
    expect(events.single, isA<ProUnlocked>());
  });

  test('Wiederherstellen ohne Netz meldet einen Fehler', () async {
    iap.offline = true;
    await store.restore();
    await pumpEventQueue();
    expect(events.single, isA<ProFailed>());
  });
}

class _FakeIap implements InAppPurchase {
  bool offline = false;
  bool owned = false;
  int completed = 0;
  final _stream = StreamController<List<PurchaseDetails>>.broadcast();

  void push(
    PurchaseStatus status, {
    String id = ProStore.productId,
    bool pendingComplete = false,
  }) => _stream.add([
    PurchaseDetails(
      productID: id,
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: '',
        source: 'app_store',
      ),
      transactionDate: null,
      status: status,
    )..pendingCompletePurchase = pendingComplete,
  ]);

  void _checkNet() {
    if (offline) throw PlatformException(code: 'offline');
  }

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _stream.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async {
    _checkNet();
    return ProductDetailsResponse(
      productDetails: [
        ProductDetails(
          id: ProStore.productId,
          title: 'Vollversion',
          description: '',
          price: '5,99 €',
          rawPrice: 5.99,
          currencyCode: 'EUR',
        ),
      ],
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    _checkNet();
    return true;
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    _checkNet();
    if (owned) push(PurchaseStatus.restored);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async => completed++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
