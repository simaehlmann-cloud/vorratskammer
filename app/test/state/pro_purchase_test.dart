import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/data/purchase/pro_store.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/state/providers.dart';

import '../fakes/fake_pro_store.dart';

void main() {
  ProviderContainer make(FakeProStore store, {InMemoryStore? persist}) {
    final c = ProviderContainer(
      overrides: [
        deviceLanguageProvider.overrideWithValue(AppLanguage.de),
        proStoreProvider.overrideWithValue(store),
        if (persist != null) appStoreProvider.overrideWithValue(persist),
      ],
    );
    addTearDown(c.dispose);
    c.read(persistenceProvider);
    c.read(proPurchaseProvider);
    // Testversion-Flag aus: so wie ein Store-Build.
    c.read(proProvider.notifier).set(false);
    return c;
  }

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('Kauf schaltet Pro frei und wird gespeichert', () async {
    final persist = InMemoryStore();
    final store = FakeProStore(result: const ProUnlocked(restored: false));
    final c = make(store, persist: persist);
    expect(c.read(proProvider), isFalse);

    await c.read(proPurchaseProvider.notifier).buy();
    await settle();
    expect(c.read(proPurchasedProvider), isTrue);
    expect(c.read(proProvider), isTrue);
    expect(c.read(proPurchaseProvider).message, contains('freigeschaltet'));
    expect((await persist.load()).proPurchased, isTrue);
  });

  test('gespeicherter Kauf gilt beim Start auch offline', () {
    final c = ProviderContainer(
      overrides: [
        initialStateProvider.overrideWithValue(
          const PersistedState(proPurchased: true),
        ),
      ],
    );
    addTearDown(c.dispose);
    expect(c.read(proPurchasedProvider), isTrue);
    expect(c.read(proProvider), isTrue);
  });

  test('ausstehend, abgebrochen, Fehler: kein Pro', () async {
    for (final e in [
      const ProPending(),
      const ProCanceled(),
      const ProFailed('Karte abgelehnt'),
    ]) {
      final c = make(FakeProStore(result: e));
      await c.read(proPurchaseProvider.notifier).buy();
      expect(c.read(proProvider), isFalse, reason: '$e');
      expect(c.read(proPurchaseProvider).busy, isFalse);
    }
    final failed = make(FakeProStore(result: const ProFailed('Karte')));
    await failed.read(proPurchaseProvider.notifier).buy();
    expect(failed.read(proPurchaseProvider).message, contains('Karte'));
  });

  test('Kauf startet nicht: verständlicher Hinweis', () async {
    final c = make(FakeProStore());
    await c.read(proPurchaseProvider.notifier).buy();
    expect(c.read(proPurchaseProvider).message, contains('nicht möglich'));
    expect(c.read(proProvider), isFalse);
  });

  test('Store nennt den Grund: der bleibt stehen', () async {
    final c = make(FakeProStore()..buyError = 'Produkt nicht verfügbar');
    await c.read(proPurchaseProvider.notifier).buy();
    final state = c.read(proPurchaseProvider);
    expect(state.busy, isFalse);
    expect(state.message, contains('Produkt nicht verfügbar'));
  });

  test('Wiederherstellen mit und ohne früheren Kauf', () async {
    final store = FakeProStore();
    final c = make(store);
    await c.read(proPurchaseProvider.notifier).restore();
    expect(c.read(proPurchaseProvider).message, contains('Kein früherer'));
    expect(c.read(proProvider), isFalse);

    store.restoreResult = const ProUnlocked(restored: true);
    await c.read(proPurchaseProvider.notifier).restore();
    expect(c.read(proProvider), isTrue);
    expect(c.read(proPurchaseProvider).message, contains('wiederhergestellt'));
  });

  test('verspätete Bestätigung (nach ausstehend) schaltet frei', () async {
    final store = FakeProStore(result: const ProPending());
    final c = make(store);
    await c.read(proPurchaseProvider.notifier).buy();
    expect(c.read(proProvider), isFalse);
    store.emit(const ProUnlocked(restored: false));
    expect(c.read(proProvider), isTrue);
  });
}
