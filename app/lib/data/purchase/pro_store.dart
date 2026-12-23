import 'dart:async';

/// Ereignisse rund um den Pro-Kauf.
sealed class ProStoreEvent {
  const ProStoreEvent();
}

/// Kauf oder Wiederherstellung bestätigt: Pro freischalten.
class ProUnlocked extends ProStoreEvent {
  const ProUnlocked({required this.restored});
  final bool restored;
}

/// Zahlung läuft noch (z. B. Familienfreigabe, Banküberweisung).
class ProPending extends ProStoreEvent {
  const ProPending();
}

class ProCanceled extends ProStoreEvent {
  const ProCanceled();
}

class ProFailed extends ProStoreEvent {
  const ProFailed([this.message = '']);

  /// Grund laut Store in der Sprache des Geräts; leer, wenn unbekannt.
  final String message;
}

/// Wiederherstellen fand keinen früheren Kauf.
class ProNothingToRestore extends ProStoreEvent {
  const ProNothingToRestore();
}

/// Store-Schnittstelle für den Einmalkauf. Austauschbar für Tests und
/// Plattformen ohne Store (Web).
abstract interface class ProStore {
  /// Produkt-ID in App Store Connect und Play Console.
  static const productId = 'pro';

  bool get supported;

  Stream<ProStoreEvent> get events;

  /// Lokalisierter Preis aus dem Store, `null`, wenn das Produkt (noch)
  /// nicht verfügbar ist.
  Future<String?> price();

  /// Startet den Kauf. `false`, wenn der Store ihn nicht starten konnte.
  Future<bool> buy();

  Future<void> restore();

  Future<void> dispose();
}

class NoopProStore implements ProStore {
  const NoopProStore();

  @override
  bool get supported => false;

  @override
  Stream<ProStoreEvent> get events => const Stream.empty();

  @override
  Future<String?> price() async => null;

  @override
  Future<bool> buy() async => false;

  @override
  Future<void> restore() async {}

  @override
  Future<void> dispose() async {}
}

/// Zeigt einen festen Preis an und kauft nichts. Nur für Store-Screenshots
/// (`STORE_PREVIEW_PRICE`), nie in Store-Builds.
class PreviewProStore implements ProStore {
  const PreviewProStore(this.previewPrice);

  final String previewPrice;

  @override
  bool get supported => true;

  @override
  Stream<ProStoreEvent> get events => const Stream.empty();

  @override
  Future<String?> price() async => previewPrice;

  @override
  Future<bool> buy() async => false;

  @override
  Future<void> restore() async {}

  @override
  Future<void> dispose() async {}
}
