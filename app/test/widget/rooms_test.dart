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

/// Küche, Draußen und Hausapotheke: Türen und Schrank im Vorratsraum.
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

  testWidgets('Küchentür öffnet die Küche mit Rezepten und Wissen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-kitchen')));
    await tester.pumpAndSettle();
    expect(find.text('Küche'), findsOneWidget);
    expect(find.text('Eingekochte Birnen'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('recipe-pears')));
    await tester.pumpAndSettle();
    expect(find.text('Zutaten'), findsOneWidget);
    expect(
      find.text('Insgesamt ca. 1.158 kcal, ergibt 4 × Glas (500 ml)'),
      findsOneWidget,
    );
    // Wasserbad und Deckelkontrolle werden als Schritte ergänzt.
    await tester.scrollUntilVisible(
      find.textContaining('Auf 90 °C erhitzen'),
      200,
    );
    expect(find.textContaining('30 Minuten'), findsWidgets);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Riegel & Co.'));
    await tester.pumpAndSettle();
    expect(find.text('Haferriegel ohne Backen'), findsOneWidget);
    expect(find.text('ohne Strom'), findsWidgets);

    await tester.tap(find.text('Wissen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Botulismus'), findsWidgets);
  });

  testWidgets('Tür nach draußen: Grill und Aggregat direkt eintragen', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    expect(find.text('Draußen'), findsOneWidget);
    expect(find.text('Gasgrill (nur im Freien)'), findsOneWidget);

    await tester.tap(find.byTooltip('Gasgrill (nur im Freien) erhöhen'));
    await tester.pumpAndSettle();
    final batches = c.read(inventoryProvider);
    expect(quantityOf(batches, 'gas_grill'), 1);

    await tester.scrollUntilVisible(find.text('Notstromaggregat'), 200);
    expect(find.text('Notstromaggregat'), findsWidgets);
  });

  testWidgets('Hausapotheke öffnet sich, Gegenstände zeigen Infos', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('hotspot-health')));
    await tester.pumpAndSettle();
    expect(find.text('Hausapotheke'), findsOneWidget);
    expect(find.byTooltip('Schrank schließen'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('cabinet-thermometer')));
    await tester.pumpAndSettle();
    expect(find.text('Wofür?'), findsOneWidget);
    expect(
      find.text('Fieberthermometer: noch nicht im Vorrat'),
      findsOneWidget,
    );
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    // Schließen und durch Tippen auf die Türen wieder öffnen.
    await tester.tap(find.byKey(const Key('cabinet-toggle')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Schrank öffnen'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cabinet-doors')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Schrank schließen'), findsOneWidget);

    // Vorrat der Hausapotheke über die bekannte Detailkarte.
    await tester.tap(find.byKey(const Key('cabinet-stock')));
    await tester.pumpAndSettle();
    expect(find.text('Erste-Hilfe-Set'), findsOneWidget);
  });

  testWidgets('Küche, Draußen und Hausapotheke auch über das Menü', (
    tester,
  ) async {
    await pumpApp(tester, language: AppLanguage.en);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kitchen: cooking for your pantry'));
    await tester.pumpAndSettle();
    expect(find.text('Canned pears'), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open first aid cabinet'));
    await tester.pumpAndSettle();
    expect(find.text('First aid cabinet'), findsOneWidget);
  });

  testWidgets('Türen sind für Screenreader beschriftet', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.bySemanticsLabel('Tür: Küche öffnen'), findsOneWidget);
    expect(find.bySemanticsLabel('Tür: Draußen öffnen'), findsOneWidget);
    handle.dispose();
  });
}
