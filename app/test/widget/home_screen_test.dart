import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/state/providers.dart';

import '../helpers.dart';

void main() {
  final today = DateTime(2026, 12, 3);
  final appData = loadTestAppData();

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    bool onboarded = true,
  }) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final container = ProviderContainer(
      overrides: [
        todayProvider.overrideWithValue(today),
        appDataProvider.overrideWithValue(AsyncValue.data(appData)),
        initialStateProvider.overrideWithValue(
          PersistedState(onboarded: onboarded),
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

  testWidgets('leerer Vorrat zeigt 0 von 10 Tagen und Engpass Wasser', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('0 von 10 Tagen versorgt'), findsOneWidget);
    expect(find.textContaining('Engpass: Wasser'), findsOneWidget);
  });

  testWidgets('Beispielvorrat: Wasser begrenzt auf 4 Tage', (tester) async {
    final c = await pumpApp(tester);
    c.read(inventoryProvider.notifier).loadDemo(today);
    await tester.pumpAndSettle();
    // 18 l / 4 l pro Tag = 4,5 → 4 Tage.
    expect(find.text('4 von 10 Tagen versorgt'), findsOneWidget);
    expect(find.textContaining('Engpass: Wasser'), findsOneWidget);
  });

  testWidgets('Stromausfall ohne Kocher senkt die Tage, Essen wird Engpass', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    c.read(inventoryProvider.notifier).loadDemo(today);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stromausfall'));
    await tester.pumpAndSettle();
    expect(find.text('2 von 10 Tagen versorgt'), findsOneWidget);
    expect(find.textContaining('Engpass: Essen'), findsOneWidget);
  });

  testWidgets('Tippen auf Wasser öffnet Detailkarte, + erhöht die Menge', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('hotspot-water')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reicht für 0 von 10 Tagen'), findsOneWidget);

    await tester.tap(find.byTooltip('Wasserkanister 10 l erhöhen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Reicht für 2 von 10 Tagen'), findsOneWidget);
  });

  testWidgets('Listenansicht zeigt alle Bereiche', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Liste'));
    await tester.pumpAndSettle();
    expect(find.text('Nudeln 500 g'), findsOneWidget);
    expect(find.text('Lebensmittel'), findsOneWidget);
  });

  testWidgets('Haushalt ändern verändert den Bedarf', (tester) async {
    final c = await pumpApp(tester);
    c.read(inventoryProvider.notifier).loadDemo(today);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Haushalt'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Erwachsene verringern'));
    await tester.pumpAndSettle();
    // 1 Erwachsener: 18 l / 2 l = 9 Tage Wasser, Essen 27.890 / 2.200 = 12,7.
    expect(find.text('9 von 10 Tagen versorgt'), findsOneWidget);
    // Mindestens 1 Erwachsener.
    final minus = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.remove_circle_outline).first,
    );
    expect(minus.onPressed, isNull);
  });

  testWidgets('erster Start zeigt Onboarding, danach die Startseite', (
    tester,
  ) async {
    await pumpApp(tester, onboarded: false);
    expect(find.text('Notvorrat einfach planen'), findsOneWidget);
    await tester.tap(find.byTooltip('Kinder (2–12 Jahre) erhöhen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Los geht’s'));
    await tester.pumpAndSettle();
    expect(find.text('0 von 10 Tagen versorgt'), findsOneWidget);
    expect(find.text('3 Personen'), findsOneWidget);
  });

  testWidgets('Charge bearbeiten: neue Charge, Lagerort, löschen', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('hotspot-water')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wasserkanister 10 l'));
    await tester.pumpAndSettle();
    expect(find.text('Noch nichts erfasst.'), findsOneWidget);

    await tester.tap(find.text('Neue Charge'));
    await tester.pumpAndSettle();
    expect(c.read(inventoryProvider).single.quantity, 1);

    await tester.enterText(find.byType(TextField), 'Keller');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(c.read(inventoryProvider).single.location, 'Keller');

    await tester.tap(find.byTooltip('Charge löschen'));
    await tester.pumpAndSettle();
    expect(c.read(inventoryProvider), isEmpty);
  });

  testWidgets('Vorrat leeren fragt vorher nach', (tester) async {
    final c = await pumpApp(tester);
    c.read(inventoryProvider.notifier).loadDemo(today);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vorrat leeren'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(c.read(inventoryProvider), isNotEmpty);

    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vorrat leeren'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ja'));
    await tester.pumpAndSettle();
    expect(c.read(inventoryProvider), isEmpty);
  });

  testWidgets('Quellen-Seite nennt Quelle und ungeprüfte Werte', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quellen & Hinweise'));
    await tester.pumpAndSettle();
    expect(find.text('Haftungshinweis'), findsOneWidget);
    expect(find.textContaining('Kalorien pro Tag'), findsOneWidget);
  });
}
