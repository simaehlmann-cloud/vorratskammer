import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/data/open_food_facts/off_client.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/settings/app_settings.dart';
import 'package:vorratskammer/features/common/night_dim.dart';
import 'package:vorratskammer/features/onboarding/onboarding_screen.dart';
import 'package:vorratskammer/features/settings/settings_screen.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/state/providers.dart';

import '../../fakes/fake_pro_store.dart';
import '../../helpers.dart';

void main() {
  Future<(ProviderContainer, InMemoryStore)> pumpApp(
    WidgetTester tester, {
    Size size = const Size(430, 932),
    PersistedState? initial,
    AppLanguage language = AppLanguage.de,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final persist = InMemoryStore();
    final container = ProviderContainer(
      overrides: [
        todayProvider.overrideWithValue(DateTime(2026, 12, 6)),
        deviceLanguageProvider.overrideWithValue(language),
        appDataProvider.overrideWith(
          (ref) => loadTestAppData(language: ref.watch(languageProvider).name),
        ),
        initialStateProvider.overrideWithValue(
          initial ?? const PersistedState(onboarded: true),
        ),
        appStoreProvider.overrideWithValue(persist),
        proStoreProvider.overrideWithValue(FakeProStore()),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 6, 12)),
        offClientProvider.overrideWithValue(
          OffClient(MockClient((_) async => http.Response('{}', 200))),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VorratskammerApp(),
      ),
    );
    await tester.pumpAndSettle();
    return (container, persist);
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Einstellungen'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  Future<void> scrollTo(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(
      f,
      300,
      scrollable: find
          .descendant(
            of: find.byType(SettingsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness;

  testWidgets('Menü öffnet die Einstellungen', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    for (final t in ['Darstellung', 'Farbschema', 'Sprache']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
  });

  testWidgets('Dunkelmodus wirkt sofort und wird gespeichert', (tester) async {
    final (c, persist) = await pumpApp(tester);
    await openSettings(tester);
    expect(brightness(tester), Brightness.light);

    await tester.tap(find.text('Dunkel'));
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.dark);
    expect(c.read(settingsProvider).theme, ThemeChoice.dark);
    await tester.pump(const Duration(milliseconds: 10));
    expect((await persist.load()).settings.theme, ThemeChoice.dark);

    await tester.tap(find.text('Hell'));
    await tester.pumpAndSettle();
    expect(brightness(tester), Brightness.light);

    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    expect(c.read(settingsProvider).theme, ThemeChoice.system);
  });

  testWidgets('gespeicherter Dunkelmodus gilt ab dem Start, Raum gedämpft', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initial: const PersistedState(
        onboarded: true,
        settings: AppSettings(theme: ThemeChoice.dark),
      ),
    );
    final dim = tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey('night-dim')).first,
    );
    expect(
      (dim.decoration as BoxDecoration?)?.color ?? NightDim.color,
      NightDim.color,
    );
    final ctx = tester.element(find.byKey(const ValueKey('night-dim')).first);
    expect(Theme.of(ctx).brightness, Brightness.dark);
  });

  testWidgets('hell: Raumbild bleibt unverändert', (tester) async {
    await pumpApp(tester);
    final ctx = tester.element(find.byKey(const ValueKey('night-dim')).first);
    expect(Theme.of(ctx).brightness, Brightness.light);
  });

  testWidgets('Sprache: Wie Gerät, Deutsch, Englisch', (tester) async {
    final (c, _) = await pumpApp(tester);
    await openSettings(tester);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(c.read(languageSettingProvider), AppLanguage.en);
    await tester.tap(find.text('Like device'));
    await tester.pumpAndSettle();
    expect(c.read(languageSettingProvider), isNull);
    expect(find.text('Einstellungen'), findsOneWidget);
  });

  testWidgets('Schalter für Vibration, Erfolge und Ton', (tester) async {
    final (c, persist) = await pumpApp(tester);
    await openSettings(tester);
    for (final key in [
      'settings-haptics',
      'settings-celebrations',
      'settings-timer-sound',
    ]) {
      final f = find.byKey(ValueKey(key));
      await scrollTo(tester, f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }
    final s = c.read(settingsProvider);
    expect(s.haptics, isFalse);
    expect(s.celebrations, isFalse);
    expect(s.timerSound, isFalse);
    await tester.pump(const Duration(milliseconds: 10));
    expect((await persist.load()).settings, s);
  });

  testWidgets('Haushalt zeigt Zusammenfassung und öffnet das Blatt', (
    tester,
  ) async {
    await pumpApp(tester);
    await openSettings(tester);
    final tile = find.byKey(const ValueKey('settings-household'));
    await scrollTo(tester, tile);
    expect(
      find.textContaining('Deutschland · 2 Personen · 10 Tage'),
      findsOneWidget,
    );
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('Land'), findsWidgets);
  });

  testWidgets('Status Vollversion und Kauf wiederherstellen', (tester) async {
    final (c, _) = await pumpApp(tester);
    await openSettings(tester);
    final tile = find.byKey(const ValueKey('settings-pro'));
    await scrollTo(tester, tile);
    expect(
      find.textContaining('in dieser Testversion freigeschaltet'),
      findsOneWidget,
    );
    c.read(proProvider.notifier).set(false);
    await tester.pumpAndSettle();
    expect(find.text('Du nutzt die Gratisversion.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-restore')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kein früherer Kauf'), findsOneWidget);
  });

  testWidgets('App zurücksetzen löscht alles und startet die Einrichtung', (
    tester,
  ) async {
    final (c, persist) = await pumpApp(
      tester,
      initial: const PersistedState(
        onboarded: true,
        proPurchased: true,
        language: 'de',
        challenges: {'x/y'},
        remindersEnabled: true,
        household: Household(adults: 4, country: 'at'),
        settings: AppSettings(theme: ThemeChoice.dark, haptics: false),
      ),
    );
    c.read(inventoryProvider.notifier).setTotal('pasta_500', 3);
    await tester.pumpAndSettle();
    await openSettings(tester);
    final tile = find.byKey(const ValueKey('settings-reset'));
    await scrollTo(tester, tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    // Abbrechen ändert nichts.
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(c.read(inventoryProvider), isNotEmpty);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zurücksetzen'));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(c.read(inventoryProvider), isEmpty);
    expect(c.read(householdProvider), const Household());
    expect(c.read(challengesProvider), isEmpty);
    expect(c.read(settingsProvider), const AppSettings());
    expect(c.read(remindersEnabledProvider), isFalse);
    // Kauf und Sprache bleiben.
    expect(c.read(proPurchasedProvider), isTrue);
    expect(c.read(languageSettingProvider), AppLanguage.de);
    await tester.pump(const Duration(milliseconds: 10));
    final saved = await persist.load();
    expect(saved.onboarded, isFalse);
    expect(saved.batches, isEmpty);
    expect(saved.proPurchased, isTrue);
  });

  testWidgets('passt ohne Überlauf auf ein kleines Handy (360×640)', (
    tester,
  ) async {
    await pumpApp(tester, size: const Size(360, 640));
    await openSettings(tester);
    await scrollTo(tester, find.byKey(const ValueKey('settings-about')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('englische Fassung', (tester) async {
    await pumpApp(tester, language: AppLanguage.en);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Colour scheme'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
  });
}
