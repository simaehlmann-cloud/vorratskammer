import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/data/open_food_facts/off_client.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/state/providers.dart';

import '../helpers.dart';

/// Erfolgsmomente beim Auffüllen.
void main() {
  final appData = loadTestAppData();

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.de,
  }) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final container = ProviderContainer(
      overrides: [
        todayProvider.overrideWithValue(DateTime(2026, 12, 3)),
        deviceLanguageProvider.overrideWithValue(language),
        appDataProvider.overrideWith(
          (ref) => language == AppLanguage.de
              ? appData
              : loadTestAppData(language: language.name),
        ),
        initialStateProvider.overrideWithValue(
          const PersistedState(onboarded: true),
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 3, 12)),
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
    return container;
  }

  testWidgets('Auffüllen zeigt Zwischenmarke, Bereich und Ziel', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    final inv = c.read(inventoryProvider.notifier);
    final toast = find.byKey(const ValueKey('celebration'));
    expect(toast, findsNothing);

    // Nur Wasser: Essen ist noch der Engpass, also noch kein Erfolg.
    inv.setTotal('water_canister_10', 4);
    await tester.pump();
    expect(toast, findsNothing);

    // Genug Essen für gut 3 Tage.
    inv.setTotal('oil_1000', 2);
    await tester.pump();
    expect(toast, findsOneWidget);
    expect(find.textContaining('3 Tage geschafft'), findsOneWidget);

    // Neuer Erfolg ersetzt den alten.
    inv.setTotal('crank_radio', 1);
    await tester.pump();
    expect(toast, findsOneWidget);
    expect(find.textContaining('ist komplett'), findsOneWidget);

    inv.setTotal('oil_1000', 6);
    await tester.pump();
    expect(
      find.text('Geschafft! Euer Vorrat reicht jetzt 10 Tage.'),
      findsOneWidget,
    );

    // Verschwindet von selbst.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(toast, findsNothing);
  });

  testWidgets('Haushalt ändern oder Sprache wechseln feiert nichts', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c.read(inventoryProvider.notifier)
      ..setTotal('water_canister_10', 8)
      ..setTotal('oil_1000', 12);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('celebration')), findsNothing);

    // Weniger Personen: mehr Tage, aber kein Verdienst des Auffüllens.
    c.read(householdProvider.notifier).update((h) => h.copyWith(adults: 1));
    await tester.pump();
    expect(find.byKey(const ValueKey('celebration')), findsNothing);

    c.read(languageSettingProvider.notifier).set(AppLanguage.en);
    await tester.pump();
    expect(find.byKey(const ValueKey('celebration')), findsNothing);
  });

  testWidgets('abgeschaltete Erfolgsmeldungen bleiben stumm', (tester) async {
    final c = await pumpApp(tester);
    c
        .read(settingsProvider.notifier)
        .update((x) => x.copyWith(celebrations: false));
    c.read(inventoryProvider.notifier)
      ..setTotal('water_canister_10', 4)
      ..setTotal('oil_1000', 2);
    await tester.pump();
    expect(find.byKey(const ValueKey('celebration')), findsNothing);
  });
}
