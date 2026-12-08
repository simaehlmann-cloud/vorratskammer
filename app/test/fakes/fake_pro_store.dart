import 'dart:async';

import 'package:vorratskammer/data/purchase/pro_store.dart';

class FakeProStore implements ProStore {
  FakeProStore({this.priceText = '5,99 €', this.result});

  String? priceText;

  /// Ereignis, das `buy()` auslöst (null = Kauf startet nicht).
  ProStoreEvent? result;
  ProStoreEvent restoreResult = const ProNothingToRestore();

  /// Fehler, den `buy()` meldet, bevor es `false` liefert (wie StoreKit 2).
  String? buyError;
  int buys = 0, restores = 0, priceCalls = 0;
  final _events = StreamController<ProStoreEvent>.broadcast(sync: true);

  void emit(ProStoreEvent e) => _events.add(e);

  @override
  bool get supported => true;

  @override
  Stream<ProStoreEvent> get events => _events.stream;

  @override
  Future<String?> price() async {
    priceCalls++;
    return priceText;
  }

  @override
  Future<bool> buy() async {
    buys++;
    if (buyError case final e?) {
      emit(ProFailed(e));
      return false;
    }
    final r = result;
    if (r == null) return false;
    emit(r);
    return true;
  }

  @override
  Future<void> restore() async {
    restores++;
    emit(restoreResult);
  }

  @override
  Future<void> dispose() => _events.close();
}
