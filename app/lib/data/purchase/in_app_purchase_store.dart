import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'pro_store.dart';

/// Einmalkauf über App Store / Google Play (Paket `in_app_purchase`).
///
/// Prüfung der Belege erfolgt lokal durch den Store-Client; eine
/// Server-Prüfung ist für einen 5,99-€-Einmalkauf ohne Konto bewusst
/// nicht vorgesehen (siehe docs/RISIKEN.md).
class InAppPurchaseStore implements ProStore {
  InAppPurchaseStore([InAppPurchase? iap])
    : _iap = iap ?? InAppPurchase.instance {
    if (supported) {
      _sub = _iap.purchaseStream.listen(
        _onPurchases,
        onError: (Object e) => _events.add(const ProFailed('Store-Fehler')),
      );
    }
  }

  final InAppPurchase _iap;
  final _events = StreamController<ProStoreEvent>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? _product;
  bool _restoring = false;
  bool _restoredSomething = false;

  @override
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Stream<ProStoreEvent> get events => _events.stream;

  /// Obergrenze je Store-Anfrage. Ohne sie hängt das Kaufblatt bei
  /// schlechtem Netz endlos auf „Preis wird geladen …“.
  static const timeout = Duration(seconds: 15);

  /// Lädt das Produkt. Ein Fehlschlag wird nicht gemerkt, der nächste
  /// Aufruf fragt den Store erneut (Knopf „Erneut versuchen“).
  Future<ProductDetails?> _load() async {
    if (_product != null) return _product;
    if (!supported) return null;
    if (!await _iap.isAvailable().timeout(timeout)) return null;
    final res = await _iap
        .queryProductDetails({ProStore.productId})
        .timeout(timeout);
    if (res.error != null) {
      debugPrint('Store: Produkt nicht geladen: ${res.error}');
    } else if (res.notFoundIDs.isNotEmpty) {
      debugPrint('Store: unbekannte Produkt-IDs ${res.notFoundIDs}');
    }
    return _product = res.productDetails
        .where((p) => p.id == ProStore.productId)
        .firstOrNull;
  }

  @override
  Future<String?> price() async {
    try {
      return (await _load())?.price;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> buy() async {
    final ProductDetails? p;
    try {
      p = await _load();
    } catch (_) {
      return false;
    }
    if (p == null) return false;
    try {
      return await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: p),
      );
    } catch (e) {
      // StoreKit 2 meldet Kauffehler als Ausnahme. Den Grund zeigen statt
      // still zu scheitern, damit niemand vor einem stummen Knopf steht.
      _events.add(ProFailed(_reason(e)));
      return false;
    }
  }

  @override
  Future<void> restore() async {
    if (!supported) return;
    _restoring = true;
    _restoredSomething = false;
    try {
      await _iap.restorePurchases();
      // Der Store meldet Treffer über den Stream; kommt nichts, war nichts.
      await Future<void>.delayed(const Duration(seconds: 3));
      if (_restoring && !_restoredSomething) {
        _events.add(const ProNothingToRestore());
      }
    } catch (_) {
      _events.add(const ProFailed('Wiederherstellen fehlgeschlagen'));
    } finally {
      _restoring = false;
    }
  }

  static String _reason(Object e) => switch (e) {
    PlatformException(:final message?) when message.isNotEmpty => message,
    IAPError(:final message) when message.isNotEmpty => message,
    _ => 'Store-Fehler',
  };

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      if (p.productID != ProStore.productId) continue;
      switch (p.status) {
        case PurchaseStatus.pending:
          _events.add(const ProPending());
        case PurchaseStatus.purchased:
          _events.add(const ProUnlocked(restored: false));
        case PurchaseStatus.restored:
          _restoredSomething = true;
          _events.add(const ProUnlocked(restored: true));
        case PurchaseStatus.canceled:
          _events.add(const ProCanceled());
        case PurchaseStatus.error:
          _events.add(ProFailed(p.error?.message ?? 'Kauf fehlgeschlagen'));
      }
      // Ohne Abschluss erstattet Google Play den Kauf nach drei Tagen.
      if (p.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(p);
        } catch (_) {}
      }
    }
  }

  @override
  Future<void> dispose() async {
    await _sub?.cancel();
    await _events.close();
  }
}
