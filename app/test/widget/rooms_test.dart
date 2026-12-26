import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/data/open_food_facts/off_client.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/handson/challenges.dart';
import 'package:vorratskammer/domain/handson/knots.dart';
import 'package:vorratskammer/domain/inventory/unit_options.dart';
import 'package:vorratskammer/features/handson/first_aid_screen.dart';
import 'package:vorratskammer/features/handson/hands_on_screen.dart';
import 'package:vorratskammer/features/handson/knot_screen.dart';
import 'package:vorratskammer/features/outdoor/dutch_oven_calculator.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/state/providers.dart';

import '../helpers.dart';

/// Küche, Draußen und Hausapotheke: Türen und Schrank im Vorratsraum.
/// Scrollt [finder] ins Bild und tippt darauf.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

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

  testWidgets('Küchentür öffnet die Küche als eigenen Raum', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-kitchen')));
    await tester.pumpAndSettle();
    expect(find.text('Küche'), findsOneWidget);
    // Die Liste unter dem Bild startet eingeklappt.
    expect(find.byKey(const ValueKey('area-preserve')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('collapsible-scene-list')));
    await tester.pumpAndSettle();
    // Jedes Möbel ist antippbar und steht auch als Liste darunter.
    for (final id in ['preserve', 'stove', 'camping', 'knowledge']) {
      expect(find.byKey(ValueKey('scene-$id')), findsOneWidget, reason: id);
      expect(find.byKey(ValueKey('area-$id')), findsOneWidget, reason: id);
    }

    // Einmachregal im Bild: Rezepte zum Haltbarmachen.
    await tester.tap(find.byKey(const ValueKey('scene-preserve')));
    await tester.pumpAndSettle();
    expect(find.text('Einmachregal'), findsOneWidget);
    expect(find.text('Eingekochte Birnen'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('recipe-pears')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('recipe-kcal')), 200);
    expect(find.text('Zutaten'), findsOneWidget);
    expect(
      find.text('Insgesamt ca. 1.158 kcal, ergibt 4 × Glas (500\u00A0ml)'),
      findsOneWidget,
    );
    // Wasserbad und Deckelkontrolle werden als Schritte ergänzt.
    await tester.scrollUntilVisible(
      find.textContaining('Auf 90\u00A0°C erhitzen'),
      200,
    );
    expect(find.textContaining('30\u00A0Minuten'), findsWidgets);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('recipe-sauerkraut')),
      200,
    );
    expect(find.text('fermentiert, ohne Hitze'), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Herd: Riegel und Zwieback (Liste bleibt ausgeklappt).
    await tester.tap(find.byKey(const ValueKey('area-stove')));
    await tester.pumpAndSettle();
    expect(find.text('Haferriegel ohne Backen'), findsOneWidget);
    expect(find.text('ohne Strom'), findsWidgets);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Campingkocher: Vorratsküche ohne Strom mit Kochkiste.
    await tester.tap(find.byKey(const ValueKey('scene-camping')));
    await tester.pumpAndSettle();
    expect(find.text('Rote-Linsen-Eintopf'), findsOneWidget);
    expect(find.text('Reis aus der Kochkiste'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Energie sparen beim Kochen'),
      200,
    );
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Tafel: Wissen mit Botulismus-Abschnitt.
    await tester.tap(find.byKey(const ValueKey('scene-knowledge')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Botulismus'), findsWidgets);
  });

  testWidgets('Draußen ist ein eigener Raum mit Feuerstelle und Holz', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    expect(find.text('Draußen'), findsOneWidget);
    for (final id in [
      'woodpile',
      'fire',
      'grill',
      'generator',
      'rain_barrel',
      'extinguisher',
    ]) {
      expect(find.byKey(ValueKey('scene-$id')), findsOneWidget, reason: id);
    }

    // Feuerstelle: Rezepte fürs Feuer und Sicherheitsregeln.
    await tester.tap(find.byKey(const ValueKey('scene-fire')));
    await tester.pumpAndSettle();
    expect(find.text('Feuerstelle'), findsOneWidget);
    expect(find.text('Stockbrot'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('recipe-stick_bread')));
    await tester.pumpAndSettle();
    expect(find.text('offenes Feuer'), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Sicher mit offenem Feuer'), 300);
    await tester.scrollUntilVisible(find.text('Hitze im Dutch Oven'), 300);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Holzunterstand: Holzfeuchte und Brennholz eintragen.
    await tester.tap(find.byKey(const ValueKey('scene-woodpile')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Holzfeuchte richtig messen'),
      300,
    );
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Grill: Artikel direkt eintragen.
    await tester.tap(find.byKey(const ValueKey('scene-grill')));
    await tester.pumpAndSettle();
    expect(find.text('Gasgrill (nur im Freien)'), findsOneWidget);
    await tester.tap(find.byTooltip('Gasgrill (nur im Freien) erhöhen'));
    await tester.pumpAndSettle();
    expect(quantityOf(c.read(inventoryProvider), 'gas_grill'), 1);
  });

  testWidgets('Feuerstelle: Rezepte nach Kochgeschirr, Briketts und Uhr', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 6, 12);
    DutchOvenCalculator.now = () => now;
    addTearDown(() => DutchOvenCalculator.now = DateTime.now);
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-fire')));
    await tester.pumpAndSettle();

    // Filter: nur Kessel-Rezepte.
    await tester.tap(find.byKey(const ValueKey('vessel-kettle')));
    await tester.pumpAndSettle();
    expect(find.text('Erbsensuppe aus dem Kessel'), findsOneWidget);
    expect(find.text('Stockbrot'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('vessel-all')));
    await tester.pumpAndSettle();
    expect(find.text('Stockbrot'), findsOneWidget);

    // Rechner an der Feuerstelle: 12 Zoll, 180 °C, Backen = 16 + 8.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('do-total')),
      300,
    );
    expect(find.text('Zusammen 24 Briketts'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('do-size-14')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('do-size-14')));
    await tester.pumpAndSettle();
    expect(find.text('Zusammen 28 Briketts'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('do-mode-fry')));
    await tester.tap(find.byKey(const ValueKey('do-mode-fry')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('do-top'))).data,
      '0 Briketts',
    );
    // Hoch- und wieder runterscrollen: die Auswahl bleibt erhalten.
    await tester.scrollUntilVisible(find.text('Stockbrot'), -300);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('do-total')),
      300,
    );
    expect(find.text('Zusammen 28 Briketts'), findsOneWidget);

    // Rezept mit Dutch-Oven-Hitze: Rechner vorbelegt, Uhr meldet Drehen.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('recipe-dutch_oven_potatoes')),
      -300,
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('recipe-dutch_oven_potatoes')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recipe-dutch_oven_potatoes')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('do-startstop')),
      300,
    );
    // 190 °C, Schmoren: 24 + 1 = 25 Briketts, 13 oben (gerundet), 12 unten.
    expect(find.text('Zusammen 25 Briketts'), findsOneWidget);
    expect(find.text('60 Min.'), findsOneWidget);
    expect(find.text('60:00'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('do-reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('do-startstop')));
    await tester.pump();
    now = now.add(const Duration(minutes: 15, seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('do-alert')), findsOneWidget);
    expect(find.textContaining('Vierteldrehung'), findsOneWidget);
    expect(find.text('44:59'), findsOneWidget);
    // Pause hält die Uhr an, auch wenn Zeit vergeht.
    await tester.tap(find.byKey(const ValueKey('do-startstop')));
    await tester.pump();
    now = now.add(const Duration(minutes: 10));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('44:59'), findsOneWidget);
    // Weiter bis zum Ende: „Fertig?“ und die Uhr steht.
    await tester.tap(find.byKey(const ValueKey('do-startstop')));
    await tester.pump();
    now = now.add(const Duration(minutes: 46));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Fertig?'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('do-reset')));
    await tester.pump();
    expect(find.text('60:00'), findsOneWidget);
  });

  testWidgets('Hausapotheke öffnet sich, Gegenstände zeigen Infos', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('hotspot-health')));
    await tester.pumpAndSettle();
    expect(find.text('Hausapotheke'), findsOneWidget);
    expect(find.byTooltip('Schrank schließen'), findsOneWidget);
    // Hinweis gleich oben: ersetzt keine ärztliche Beratung, Notruf 112.
    expect(
      find
          .textContaining(
            'Ersetzt keine ärztliche Beratung. Im Notfall sofort 112',
            findRichText: true,
          )
          .hitTestable(),
      findsOneWidget,
    );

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
    // Auch die Detailkarte der Hausapotheke trägt den Hinweis.
    expect(find.byKey(const ValueKey('health-notice')), findsNWidgets(2));
  });

  testWidgets('Küche, Draußen und Hausapotheke auch über das Menü', (
    tester,
  ) async {
    await pumpApp(tester, language: AppLanguage.en);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kitchen: cooking for your pantry'));
    await tester.pumpAndSettle();
    expect(find.text('Kitchen'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('collapsible-scene-list')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('area-preserve')));
    await tester.pumpAndSettle();
    expect(find.text('Canned pears'), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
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

  testWidgets('Plätze in Küche und draußen sind beschriftet (Englisch)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, language: AppLanguage.en);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Fire pit'), findsWidgets);
    expect(find.bySemanticsLabel('Woodshed'), findsWidgets);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('door-kitchen')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Preserving shelf'), findsWidgets);
    handle.dispose();
  });

  testWidgets('Küche im Querformat: Raum und Liste nebeneinander', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('door-kitchen')));
    await tester.pumpAndSettle();
    // Neben dem Bild ist Platz: Die Liste ist gleich ausgeklappt.
    final room = tester.getRect(find.byKey(const ValueKey('scene-preserve')));
    final tile = tester.getRect(find.byKey(const ValueKey('area-preserve')));
    expect(tile.left, greaterThan(room.right - 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Draußen: Liste klappt auf, Bild geht ins Vollbild', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('area-woodpile')), findsNothing);
    expect(find.text('Alle Plätze als Liste'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('collapsible-scene-list')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('area-woodpile')), findsOneWidget);
    // Wieder zuklappen.
    await tester.tap(find.byKey(const ValueKey('collapsible-scene-list')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('area-woodpile')), findsNothing);

    // Vollbild: Plätze bleiben antippbar, ✕ schließt.
    await tester.tap(find.byKey(const ValueKey('scene-fullscreen')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('scene-fullscreen-close')),
      findsOneWidget,
    );
    final full = tester.getRect(find.byKey(const ValueKey('scene-fire')));
    await tester.tap(find.byKey(const ValueKey('scene-fire')));
    await tester.pumpAndSettle();
    expect(find.text('Stockbrot'), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const ValueKey('scene-fire'))), full);
    await tester.tap(find.byKey(const ValueKey('scene-fullscreen-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('scene-fullscreen-close')), findsNothing);
    expect(find.text('Draußen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Küche im Vollbild nutzt Querformat ganz aus', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-kitchen')));
    await tester.pumpAndSettle();
    final small = tester.getRect(find.byKey(const ValueKey('scene-preserve')));
    await tester.binding.setSurfaceSize(const Size(932, 430));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-fullscreen')));
    await tester.pumpAndSettle();
    final big = tester.getRect(find.byKey(const ValueKey('scene-preserve')));
    expect(big.height, greaterThan(small.height));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Draußen → Auto → Wald und zurück', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-car')));
    await tester.pumpAndSettle();
    expect(find.text('Auto'), findsOneWidget);

    // Kanister: Infos und Regeln.
    await tester.tap(find.byKey(const ValueKey('scene-fuel')));
    await tester.pumpAndSettle();
    expect(find.text('Benzin- und Dieselkanister'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('240\u00A0Liter'), 300);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Starthilfe über die Liste.
    await tester.tap(find.byKey(const ValueKey('collapsible-scene-list')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('area-jumper')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('area-jumper')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('blankes Metallteil'),
      300,
    );
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Losfahren in den Wald.
    await tester.ensureVisible(find.byKey(const ValueKey('car-drive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('car-drive')));
    await tester.pumpAndSettle();
    expect(find.text('Wald'), findsOneWidget);
    for (final id in ['tent', 'sleep', 'tarp', 'fire', 'tools', 'water']) {
      expect(find.byKey(ValueKey('scene-$id')), findsOneWidget, reason: id);
    }
    await tester.tap(find.byKey(const ValueKey('scene-traps')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Wilderei'), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Mit dem Auto im Bild zurück.
    await tester.tap(find.byKey(const ValueKey('scene-car')));
    await tester.pumpAndSettle();
    expect(find.text('Auto'), findsOneWidget);
    expect(find.text('Wald'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Wald: Knoten zum Mitknoten, Schritt für Schritt', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-car')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('car-drive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('car-drive')));
    await tester.pumpAndSettle();

    // Werkzeug-Platz verlinkt die Knoten.
    await tester.tap(find.byKey(const ValueKey('scene-tools')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('hands-on-knots')),
      300,
    );
    await tester.tap(find.byKey(const ValueKey('hands-on-knots')));
    await tester.pumpAndSettle();
    expect(find.text('Palstek'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('knot-bowline')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('knot-canvas')), findsOneWidget);
    expect(find.byKey(const ValueKey('knot-back')), findsOneWidget);

    // Vier Schritte bis zum Prüfen.
    for (var i = 1; i <= 4; i++) {
      await tester.ensureVisible(find.byKey(const ValueKey('knot-next')));
      await tester.tap(find.byKey(const ValueKey('knot-next')));
      await tester.pumpAndSettle();
      expect(find.text('Schritt $i von 4'), findsOneWidget);
    }
    expect(find.textContaining('Kaninchenloch'), findsNothing);
    expect(find.textContaining('zurück ins Loch'), findsOneWidget);
    expect(find.byKey(const ValueKey('knot-next')), findsNothing);
    // Vollbild: Prüfhinweis ohne Scrollen sichtbar.
    expect(
      find.byKey(const ValueKey('knot-check')).hitTestable(),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('knot-screen-bowline')),
        matching: find.byType(Scrollable),
      ),
      findsNothing,
    );
    // Zurück und von vorn.
    await tester.ensureVisible(find.byKey(const ValueKey('knot-back')));
    await tester.tap(find.byKey(const ValueKey('knot-back')));
    await tester.pumpAndSettle();
    expect(find.text('Schritt 3 von 4'), findsOneWidget);
    for (var i = 0; i < 1; i++) {
      await tester.tap(find.byKey(const ValueKey('knot-next')));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.byKey(const ValueKey('knot-replay')));
    await tester.tap(find.byKey(const ValueKey('knot-replay')));
    await tester.pumpAndSettle();
    expect(find.text('Schritt 1 von 4'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Alle Knoten lassen sich öffnen und bis zum Ende durchtippen.
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    for (final id in [
      'figure_eight',
      'clove_hitch',
      'reef_knot',
      'taut_line',
    ]) {
      await tester.scrollUntilVisible(find.byKey(ValueKey('knot-$id')), 200);
      await tester.tap(find.byKey(ValueKey('knot-$id')));
      await tester.pumpAndSettle();
      while (find.byKey(const ValueKey('knot-next')).evaluate().isNotEmpty) {
        await tester.ensureVisible(find.byKey(const ValueKey('knot-next')));
        await tester.tap(find.byKey(const ValueKey('knot-next')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('knot-replay')), findsOneWidget);
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Zum Ausprobieren: Feuer, Wasserfilter, Kompass, Erste Hilfe', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 6, 12);
    CprTrainer.now = () => now;
    addTearDown(() => CprTrainer.now = DateTime.now);
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-car')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('car-drive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('car-drive')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('forest-hands-on')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('forest-hands-on')));
    await tester.pumpAndSettle();

    Future<void> open(String id) async {
      await tester.scrollUntilVisible(
        find.byKey(ValueKey('hands-on-$id')),
        200,
      );
      await tester.tap(find.byKey(ValueKey('hands-on-$id')));
      await tester.pumpAndSettle();
    }

    Future<void> stepThrough(String id) async {
      while (find.byKey(ValueKey('$id-next')).evaluate().isNotEmpty) {
        await tester.ensureVisible(find.byKey(ValueKey('$id-next')));
        await tester.tap(find.byKey(ValueKey('$id-next')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(ValueKey('$id-replay')), findsOneWidget);
    }

    Future<void> back() async {
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
    }

    // Feuer: alle drei Arten bis zum Anzünden.
    await open('fire');
    await stepThrough('fire');
    expect(find.textContaining('Unten am Zunder anzünden'), findsOneWidget);
    for (final lay in ['logCabin', 'upsideDown']) {
      await tester.tap(find.byKey(ValueKey('fire-lay-$lay')));
      await tester.pumpAndSettle();
      // Neue Art beginnt von vorn.
      expect(find.byKey(const ValueKey('fire-step-0')), findsOneWidget);
      await stepThrough('fire');
    }
    expect(find.textContaining('Ganz oben Zunder'), findsOneWidget);
    await back();

    // Wasserfilter: letzter Schritt ist Abkochen.
    await open('water_filter');
    await stepThrough('filter');
    expect(find.textContaining('nicht keimfrei'), findsOneWidget);
    await back();

    // Kompass: Ring auf 90° drehen, dann einnorden.
    await open('compass');
    final dial = find.byKey(const ValueKey('compass-dial'));
    await tester.ensureVisible(dial);
    await tester.pumpAndSettle();
    final box = tester.getRect(dial);
    final c = box.center;
    final r = box.width * 0.3;
    Future<void> turn(double fromDeg, double toDeg) async {
      Offset at(double d) {
        final a = d * math.pi / 180;
        return c + Offset(math.sin(a), -math.cos(a)) * r;
      }

      final g = await tester.startGesture(at(fromDeg));
      final steps = ((toDeg - fromDeg).abs() / 5).ceil();
      for (var i = 1; i <= steps; i++) {
        await g.moveTo(at(fromDeg + (toDeg - fromDeg) * i / steps));
        await tester.pump();
      }
      await g.up();
      await tester.pumpAndSettle();
    }

    // Ring gegen den Uhrzeigersinn: 90° kommt nach oben.
    await turn(90, 0);
    expect(find.text('Marschzahl: 90° · Osten'), findsOneWidget);
    expect(find.byKey(const ValueKey('compass-phase-align')), findsOneWidget);
    // Jetzt sich selbst um 90° nach rechts drehen.
    await turn(0, 90);
    expect(find.byKey(const ValueKey('compass-phase-done')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('compass-next')));
    await tester.tap(find.byKey(const ValueKey('compass-next')));
    await tester.pumpAndSettle();
    expect(find.text('Übung 2 von 3'), findsOneWidget);
    expect(find.text('Marschzahl: 0° · Norden'), findsOneWidget);
    await back();

    // Erste Hilfe: Takt-Trainer misst 110 pro Minute.
    await open('first_aid');
    expect(
      find.textContaining(
        'Ersetzt keinen Erste-Hilfe-Kurs',
        findRichText: true,
      ),
      findsOneWidget,
    );
    // Der Takt-Trainer füllt den ersten Reiter, ohne Scrollen.
    expect(
      find.byKey(const ValueKey('cpr-press')).hitTestable(),
      findsOneWidget,
    );
    expect(find.textContaining('auf den roten Knopf'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byKey(const ValueKey('cpr-press')));
      await tester.pump(const Duration(milliseconds: 200));
      now = now.add(const Duration(milliseconds: 545));
    }
    await tester.pumpAndSettle();
    expect(find.text('6 Mal gedrückt'), findsOneWidget);
    expect(find.textContaining('Genau richtig'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tab-steps')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('call-place')),
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('first-aid-steps')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('call-place')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('call-place')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Rettungspunkt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Proben mit Abzeichen und Fallenprinzip', (tester) async {
    final c = await pumpApp(tester);
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    showHandsOn(nav.context);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('hands-on-challenges')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('hands-on-challenges')));
    await tester.pumpAndSettle();
    expect(find.text('0 von 5 Abzeichen'), findsOneWidget);
    expect(find.text('Wochenende ohne Strom'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('challenge-water_day')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('challenge-water_day')));
    await tester.pumpAndSettle();
    final water = challengeById('water_day');
    for (final t in water.tasks) {
      final box = find.byKey(ValueKey('challenge-task-${t.id}'));
      await tester.scrollUntilVisible(box, 150);
      await tester.ensureVisible(box);
      await tester.pumpAndSettle();
      await tester.tap(box);
      await tester.pumpAndSettle();
    }
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('challenge-progress')),
      -300,
    );
    expect(find.text('Abzeichen verdient!'), findsOneWidget);
    expect(c.read(challengesProvider), hasLength(water.tasks.length));
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.text('1 von 5 Abzeichen'), findsOneWidget);

    // Zurücksetzen nimmt das Abzeichen wieder weg.
    await tester.tap(find.byKey(const ValueKey('challenge-water_day')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('challenge-reset')),
      200,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('challenge-reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('challenge-reset')));
    await tester.pumpAndSettle();
    expect(c.read(challengesProvider), isEmpty);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();

    // Fallen: Rechtshinweis oben, drei Skizzen, Info-Blatt.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('hands-on-traps')),
      200,
    );
    await tester.tap(find.byKey(const ValueKey('hands-on-traps')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('traps-legal')), findsOneWidget);
    expect(find.byKey(const ValueKey('trap-deadfall')), findsOneWidget);
    for (final p in ['snare', 'fishTrap']) {
      await tester.tap(find.byKey(ValueKey('trap-tab-$p')));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('trap-$p')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('trap-replay')));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('Fischereischein'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('traps-legal')));
    await tester.pumpAndSettle();
    expect(find.textContaining('§ 292 StGB'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Übungen passen auch auf kleine Handys ohne Scrollen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await tester.pumpAndSettle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    for (final id in [
      'fire',
      'water_filter',
      'compass',
      'first_aid',
      'traps',
    ]) {
      openHandsOn(nav.context, id);
      await tester.pumpAndSettle();
      // Durch alle Schritte tippen, falls es einen Schrittspieler gibt.
      for (final p in ['fire', 'filter']) {
        while (find
            .byKey(ValueKey('$p-next'))
            .hitTestable()
            .evaluate()
            .isNotEmpty) {
          await tester.tap(find.byKey(ValueKey('$p-next')));
          await tester.pumpAndSettle();
        }
      }
      expect(tester.takeException(), isNull, reason: id);
      // Info-Blatt mit Hintergrund und Quellen.
      await tester.tap(find.byKey(const ValueKey('exercise-info')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('exercise-info-sheet')), findsOneWidget);
      await tester.tapAt(const Offset(180, 40));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
    }
    for (final k in knots) {
      nav.push(MaterialPageRoute<void>(builder: (_) => KnotScreen(knot: k)));
      await tester.pumpAndSettle();
      while (find.byKey(const ValueKey('knot-next')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('knot-next')));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: k.id);
      expect(
        find.byKey(const ValueKey('knot-check')).hitTestable(),
        findsOneWidget,
      );
      nav.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Wald auf Englisch, auch über den Feldweg im Bild', (
    tester,
  ) async {
    await pumpApp(tester, language: AppLanguage.en);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-car')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-drive')));
    await tester.pumpAndSettle();
    expect(find.text('Forest'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('scene-fire')));
    await tester.pumpAndSettle();
    expect(find.text('Making fire'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Gratisversion: Türen und Menü zeigen Schloss und Kaufblatt', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final c = await pumpApp(tester);
    c.read(proProvider.notifier).set(false);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel('Tür: Küche, Teil der Vollversion'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsWidgets);

    // Tür nach draußen: Kaufblatt statt Raum.
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    expect(find.text('Vorratskammer Vollversion'), findsOneWidget);
    expect(
      find.text('Der Bereich draußen gehört zur Vollversion.'),
      findsOneWidget,
    );
    expect(find.textContaining('Auto und Wald'), findsOneWidget);
    await tester.tap(find.text('Später'));
    await tester.pumpAndSettle();
    expect(find.text('Draußen'), findsNothing);

    // Menü: Küche gesperrt.
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Küche: Kochen auf Vorrat'));
    await tester.pumpAndSettle();
    expect(find.text('Die Küche gehört zur Vollversion.'), findsOneWidget);
    await tester.tap(find.text('Später'));
    await tester.pumpAndSettle();

    // Hausapotheke-Fach öffnet ohne Vollversion die normale Detailkarte.
    await tester.tap(find.byKey(const ValueKey('hotspot-health')));
    await tester.pumpAndSettle();
    expect(find.text('Hausapotheke'), findsNothing);
    expect(find.text('Erste-Hilfe-Set'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('Mit Vollversion öffnen sich die Türen direkt', (tester) async {
    final c = await pumpApp(tester);
    expect(c.read(proProvider), isTrue);
    await tester.tap(find.byKey(const ValueKey('door-kitchen')));
    await tester.pumpAndSettle();
    expect(find.text('Küche'), findsOneWidget);
    expect(find.text('Vorratskammer Vollversion'), findsNothing);
  });

  testWidgets('Holzunterstand: Brennholz-Rechner mit Raummeter und Feuchte', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-woodpile')));
    await tester.pumpAndSettle();
    expect(find.text('Brennholz-Rechner'), findsOneWidget);
    String kwh() => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const ValueKey('wood-kwh')),
            matching: find.textContaining('kWh'),
          ),
        )
        .data!;
    // Start: 2 rm Buche, 18 % Holzfeuchte.
    expect(find.text('2 rm'), findsOneWidget);
    expect(kwh(), '3.810 kWh');
    expect(
      find.text('Trocken genug: brennt sauber und heizt gut.'),
      findsOneWidget,
    );

    await tapVisible(tester, find.byKey(const ValueKey('wood-spruce')));
    await tester.pumpAndSettle();
    expect(kwh(), '2.690 kWh');
    await tapVisible(tester, find.byKey(const ValueKey('unit-loose')));
    await tester.pumpAndSettle();
    // Gleiche Holzmenge: 2 rm ≈ 3 srm.
    expect(find.text('3 srm'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('wood-more')));
    await tester.pumpAndSettle();
    expect(find.text('3,5 srm'), findsOneWidget);

    // Nasses Holz: Hinweis auf die 1. BImSchV.
    await tester.ensureVisible(find.byKey(const ValueKey('wood-moisture')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('wood-moisture')),
      const Offset(400, 0),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('1. BImSchV'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Raummeter, Ster, Schüttraummeter, Festmeter'),
      300,
    );
    await tester.scrollUntilVisible(find.text('Brennwert nach Holzart'), 300);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Brennholz-Rechner auf Englisch kennt Cord', (tester) async {
    await pumpApp(tester, language: AppLanguage.en);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-woodpile')));
    await tester.pumpAndSettle();
    expect(find.text('Firewood calculator'), findsOneWidget);
    await tapVisible(tester, find.byKey(const ValueKey('unit-cord')));
    await tester.pumpAndSettle();
    // 2 stacked m³ ≈ half a cord.
    expect(find.text('0.5 cord'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Brennholz im Vorrat: Einheit wählbar, Menge wird umgerechnet', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-woodpile')));
    await tester.pumpAndSettle();

    // Standard: Raummeter, Plus zählt halbe Raummeter.
    final plus = find.byTooltip('Brennholz für vorhandenen Kaminofen erhöhen');
    await tester.scrollUntilVisible(plus, 300);
    await tester.ensureVisible(plus);
    await tester.pumpAndSettle();
    await tester.tap(plus);
    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(quantityOf(c.read(inventoryProvider), 'firewood'), 1);
    expect(find.text('Raummeter (Ster)'), findsWidgets);
    expect(find.text('1 rm', findRichText: true), findsOneWidget);
    expect(find.textContaining('Buche · reicht ca. 29 Tage'), findsOneWidget);

    // Auf Kilogramm umstellen: 1 rm Buche ≈ 461 kg.
    await tester.ensureVisible(find.byKey(const ValueKey('firewood-unit')));
    await tester.tap(find.byKey(const ValueKey('firewood-unit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('firewood-unit-kilogram')).last);
    await tester.pumpAndSettle();
    expect(c.read(householdProvider).firewoodUnit.name, 'kilogram');
    expect(
      quantityOf(c.read(inventoryProvider), 'firewood'),
      closeTo(460.9, 0.05),
    );
    expect(find.text('Vorrat umgerechnet: 460,9 kg'), findsOneWidget);
    expect(find.text('460,9 kg', findRichText: true), findsOneWidget);
    // Gleiche Holzmenge, gleiche Reichweite.
    expect(find.textContaining('reicht ca. 29 Tage'), findsOneWidget);
    // Hinweis abwarten, er liegt über der Zeile.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.ensureVisible(plus);
    await tester.pumpAndSettle();
    await tester.tap(plus);
    await tester.pumpAndSettle();
    expect(
      quantityOf(c.read(inventoryProvider), 'firewood'),
      closeTo(465.9, 0.05),
    );
    expect(c.read(catalogProvider)!['firewood']!.unitFor(2), 'kg');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Brennholz-Rechner übernimmt Menge und Holzart in den Vorrat', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-woodpile')));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(const ValueKey('wood-oak')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('unit-loose')));
    await tapVisible(tester, find.byKey(const ValueKey('unit-loose')));
    await tester.pumpAndSettle();
    final save = find.byKey(const ValueKey('wood-save-stock'));
    await tapVisible(tester, save);
    final h = c.read(householdProvider);
    expect(h.firewoodUnit.name, 'loose');
    expect(h.firewoodSpecies.name, 'oak');
    // 2 rm werden zu 3 srm (gleiche Holzmenge, auf halbe gerundet).
    expect(quantityOf(c.read(inventoryProvider), 'firewood'), 3);
    expect(
      find.text('Brennholz-Vorrat: 3 Schüttraummeter Eiche'),
      findsOneWidget,
    );
    expect(find.text('Schüttraummeter'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Kraftstoff, Powerstation, Gasflasche: Einheiten wählbar', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('door-outdoor')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('scene-generator')));
    await tester.pumpAndSettle();

    // Kraftstoff in Litern, Plus zählt 5 Liter.
    final fuelPlus = find.byTooltip('Kraftstoff im Reservekanister erhöhen');
    await tester.scrollUntilVisible(fuelPlus, 300);
    await tester.ensureVisible(fuelPlus);
    await tester.pumpAndSettle();
    await tester.tap(fuelPlus);
    await tester.tap(fuelPlus);
    await tester.pumpAndSettle();
    expect(quantityOf(c.read(inventoryProvider), 'fuel_canister'), 10);
    expect(find.text('10 l', findRichText: true), findsOneWidget);
    expect(find.textContaining('reicht ca. 10 h im Aggregat'), findsOneWidget);

    // Auf Kanister zu 5 l umstellen: 10 l = 2 Kanister.
    await tester.ensureVisible(
      find.byKey(const ValueKey('unit-fuel_canister')),
    );
    await tester.tap(find.byKey(const ValueKey('unit-fuel_canister')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('unit-fuel_canister-can5')).last,
    );
    await tester.pumpAndSettle();
    expect(c.read(householdProvider).unitChoices['fuel_canister'], 'can5');
    expect(quantityOf(c.read(inventoryProvider), 'fuel_canister'), 2);
    expect(find.text('2 ×\u00A05\u00A0l', findRichText: true), findsOneWidget);
    expect(find.textContaining('reicht ca. 10 h im Aggregat'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Powerstation in Wh, Plus zählt 100 Wh.
    final psPlus = find.byTooltip(
      'Powerstation (Akku), ggf. mit Solarpanel erhöhen',
    );
    await tester.scrollUntilVisible(psPlus, 300);
    await tester.ensureVisible(psPlus);
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(psPlus);
    }
    await tester.pumpAndSettle();
    expect(quantityOf(c.read(inventoryProvider), 'power_station'), 500);
    expect(find.text('500 Wh', findRichText: true), findsOneWidget);
    // 500 Wh × 85 % / 15 Wh ≈ 28 Ladungen.
    expect(find.textContaining('ca. 28 Handy-Ladungen'), findsOneWidget);
    expect(c.read(catalogProvider)!['power_station']!.unitFor(500), 'Wh');
    expect(tester.takeException(), isNull);
  });

  test('Gasflaschen: Standard 11 kg, Umrechnung über kg', () {
    final o = unitOptions['propane_bottle']!;
    expect(o.first.id, 'bottle11');
    final kg = o.firstWhere((u) => u.id == 'kg');
    final five = o.firstWhere((u) => u.id == 'bottle5');
    expect(convertUnit(2, o.first, kg), 22);
    expect(convertUnit(2, o.first, five), closeTo(4.4, 1e-9));
    expect(unitOptionFor('propane_bottle', 'unbekannt'), o.first);
    expect(unitOptionFor('candles', null), isNull);
  });
}
