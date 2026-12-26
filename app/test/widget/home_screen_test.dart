import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vorratskammer/core/format.dart';
import 'package:vorratskammer/data/app_data.dart';
import 'package:vorratskammer/data/open_food_facts/off_client.dart';
import 'package:vorratskammer/data/purchase/pro_store.dart';
import 'package:vorratskammer/data/reminders/reminder_scheduler.dart';
import 'package:vorratskammer/data/sync/sync_io.dart';
import 'package:vorratskammer/data/sync/vorrat_file.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/scenarios/scenario.dart';
import 'package:vorratskammer/features/gaps/gaps_card.dart';
import 'package:vorratskammer/features/home/home_screen.dart';
import 'package:vorratskammer/features/list/inventory_list_view.dart';
import 'package:vorratskammer/features/room/room_view.dart';
import 'package:vorratskammer/features/room/room_fullscreen.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/features/legal/about_app_screen.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/state/providers.dart';

import '../fakes/fake_pro_store.dart';
import '../fakes/fake_scheduler.dart';
import '../fakes/fake_sync_io.dart';
import '../helpers.dart';

void main() {
  final today = DateTime(2026, 12, 3);
  final appData = loadTestAppData();

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    bool onboarded = true,
    bool pro = true,
    http.Client? off,
    ReminderScheduler? scheduler,
    ProStore? proStore,
    AppData? appDataOverride,
    SyncIo? syncIo,
  }) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final container = ProviderContainer(
      overrides: [
        todayProvider.overrideWithValue(today),
        deviceLanguageProvider.overrideWithValue(AppLanguage.de),
        if (appDataOverride != null)
          appDataProvider.overrideWithValue(AsyncValue.data(appDataOverride))
        else
          // Wie in der App: Sprachwechsel lädt Katalog und Quelle neu.
          appDataProvider.overrideWith(
            (ref) => ref.watch(languageProvider) == AppLanguage.de
                ? appData
                : loadTestAppData(language: ref.watch(languageProvider).name),
          ),
        initialStateProvider.overrideWithValue(
          PersistedState(onboarded: onboarded),
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 3, 12)),
        if (proStore != null) proStoreProvider.overrideWithValue(proStore),
        if (syncIo != null) syncIoProvider.overrideWithValue(syncIo),
        if (scheduler != null)
          reminderSchedulerProvider.overrideWithValue(scheduler),
        offClientProvider.overrideWithValue(
          OffClient(
            off ?? MockClient((_) async => http.Response('{"status":0}', 200)),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(proProvider.notifier).set(pro);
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
    // Wirkung wird erklärt.
    expect(find.textContaining('Kein Strom'), findsOneWidget);
    expect(find.textContaining('kcal weg'), findsOneWidget);
    expect(find.textContaining('2 Tage statt 4 Tage'), findsOneWidget);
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
    expect(find.text('Wasser in eigenen Behältern'), findsOneWidget);
    // Lebensmittel folgen unter dem Wasser.
    await tester.scrollUntilVisible(
      find.text(keepUnits('Nudeln 500 g')),
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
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
    await tester.scrollUntilVisible(
      find.text('Los geht’s'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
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
    await tester.tap(find.text(keepUnits('Wasserkanister 10 l')));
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
    await tester.tap(find.text('Über Vorratskammer'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Quellen & Hinweise'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(AboutAppScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Quellen & Hinweise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quellen & Hinweise'));
    await tester.pumpAndSettle();
    expect(find.text('Haftungshinweis'), findsOneWidget);
    expect(find.text('Schätzwerte der App'), findsOneWidget);
    expect(
      find.textContaining('drei Viertel eines Erwachsenen'),
      findsOneWidget,
    );
  });

  testWidgets('ohne Pro: Evakuierung zeigt Pro-Hinweis, Szenario bleibt', (
    tester,
  ) async {
    final c = await pumpApp(tester, pro: false);
    await tester.ensureVisible(find.text('Evakuierung'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evakuierung'));
    await tester.pumpAndSettle();
    expect(find.text('Vorratskammer Vollversion'), findsOneWidget);
    expect(
      find.text('Das Szenario Evakuierung gehört zur Vollversion.'),
      findsOneWidget,
    );
    expect(c.read(scenarioProvider), Scenario.standard);
    await tester.tap(find.text('Später'));
    await tester.pumpAndSettle();
    // Auch Stromausfall gehört zur Vollversion.
    await tester.ensureVisible(find.text('Stromausfall'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stromausfall'));
    await tester.pumpAndSettle();
    expect(find.text('Vorratskammer Vollversion'), findsOneWidget);
    expect(c.read(scenarioProvider), Scenario.standard);
  });

  testWidgets('Evakuierung: Rucksack-Fortschritt, Liste nur Rucksack/Mappe', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.ensureVisible(find.text('Evakuierung'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evakuierung'));
    await tester.pumpAndSettle();
    expect(find.text('Notfallrucksack zu 0 % gepackt'), findsOneWidget);

    await tester.tap(find.byTooltip('Liste'));
    await tester.pumpAndSettle();
    expect(find.text(keepUnits('Nudeln 500 g')), findsNothing);
    expect(find.text('Dokumentenmappe angelegt'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Rucksack griffbereit'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    // Mittig holen, nicht unter dem Hinweis am unteren Rand antippen.
    await Scrollable.ensureVisible(
      tester.element(find.text('Rucksack griffbereit')),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rucksack griffbereit'));
    await tester.pumpAndSettle();
    expect(c.read(inventoryProvider).single.itemId, 'bag_ready');
    expect(find.text('Notfallrucksack zu 7 % gepackt'), findsOneWidget);
  });

  testWidgets('ohne Pro: eigener Artikel zeigt Pro-Hinweis', (tester) async {
    final c = await pumpApp(tester, pro: false);
    await tester.tap(find.byKey(const ValueKey('hotspot-food')));
    await tester.pumpAndSettle();
    final add = find.text('Eigenen Artikel hinzufügen');
    await tester.scrollUntilVisible(
      add,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.text('Vorratskammer Vollversion'), findsOneWidget);
    expect(c.read(customItemsProvider), isEmpty);
  });

  testWidgets('eigener Artikel per Barcode-Suche anlegen und löschen', (
    tester,
  ) async {
    final off = MockClient(
      (_) async => http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'status': 1,
            'product': {
              'product_name': 'Linseneintopf',
              'product_quantity': 800,
              'product_quantity_unit': 'g',
              'nutriments': {'energy-kcal_100g': 85},
            },
          }),
        ),
        200,
      ),
    );
    final c = await pumpApp(tester, off: off);
    await tester.tap(find.byKey(const ValueKey('hotspot-food')));
    await tester.pumpAndSettle();
    final add = find.text('Eigenen Artikel hinzufügen');
    await tester.scrollUntilVisible(
      add,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(add);
    await tester.pumpAndSettle();

    // Ungültiger Barcode: Hinweis, keine Anfrage.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Barcode (optional)'),
      '4006381333932',
    );
    await tester.tap(find.byTooltip('Online nachschlagen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('gültige EAN'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Barcode (optional)'),
      '4006381333931',
    );
    await tester.tap(find.byTooltip('Online nachschlagen'));
    await tester.pumpAndSettle();
    expect(find.text('Linseneintopf'), findsOneWidget);
    expect(find.text('680'), findsOneWidget);
    expect(find.textContaining('Open Database License'), findsOneWidget);

    await tester.tap(find.text('Artikel anlegen'));
    await tester.pumpAndSettle();
    final item = c.read(customItemsProvider).single;
    expect(item.id, 'custom_ean_4006381333931');
    expect(item.category, Category.food);
    expect(item.kcal, 680);
    expect(c.read(inventoryProvider).single.itemId, item.id);
    expect(c.read(supplyResultProvider)!.kcalAvailable, 680);

    // Bearbeiten über den Chargen-Editor, dann löschen.
    await tester.tap(find.text('Linseneintopf'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Artikel bearbeiten'));
    await tester.pumpAndSettle();
    expect(find.text('Artikel bearbeiten'), findsWidgets);
    await tester.tap(find.byTooltip('Artikel löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    expect(c.read(customItemsProvider), isEmpty);
    expect(c.read(inventoryProvider), isEmpty);
  });

  testWidgets('eigener Rucksack-Punkt ohne Barcode, Pflichtfelder', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('hotspot-goBag')));
    await tester.pumpAndSettle();
    final add = find.text('Eigenen Punkt hinzufügen');
    await tester.scrollUntilVisible(
      add,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Artikel anlegen'));
    await tester.pumpAndSettle();
    expect(find.text('Bitte einen Namen'), findsOneWidget);
    expect(c.read(customItemsProvider), isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Ersatzbrille',
    );
    await tester.tap(find.text('Artikel anlegen'));
    await tester.pumpAndSettle();
    final item = c.read(customItemsProvider).single;
    expect(item.isChecklist, isTrue);
    expect(c.read(inventoryProvider), isEmpty);
    expect(find.text('Ersatzbrille'), findsOneWidget);
  });

  testWidgets('Erinnerungen: im Browser nur Hinweis', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erinnerungen'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Im Browser gibt es keine'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.text('Als Nächstes'), findsOneWidget);
  });

  testWidgets('Erinnerungen: Erlaubnis verweigert, dann erteilt', (
    tester,
  ) async {
    final s = FakeScheduler(grant: false);
    final c = await pumpApp(tester, scheduler: s);
    c.read(inventoryProvider.notifier).loadDemo(today);
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Erinnerungen'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.read(remindersEnabledProvider), isFalse);
    expect(find.textContaining('nicht erlaubt'), findsOneWidget);
    expect(s.calls, isEmpty);

    s.grant = true;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.read(remindersEnabledProvider), isTrue);
    expect(s.permissionRequests, 2);
    expect(s.calls.single, isNotEmpty);
    expect(s.calls.single, c.read(plannedRemindersProvider));

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.read(remindersEnabledProvider), isFalse);
    expect(s.calls.last, isEmpty);
  });

  testWidgets('Pro kaufen aus dem gesperrten Szenario heraus', (tester) async {
    final store = FakeProStore(result: const ProUnlocked(restored: false));
    final c = await pumpApp(tester, pro: false, proStore: store);
    await tester.ensureVisible(find.text('Evakuierung'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Evakuierung'));
    await tester.pumpAndSettle();
    expect(find.text('Vollversion für 5,99 € freischalten'), findsOneWidget);

    await tester.tap(find.text('Vollversion für 5,99 € freischalten'));
    await tester.pumpAndSettle();
    expect(store.buys, 1);
    expect(c.read(proProvider), isTrue);
    expect(find.textContaining('Danke'), findsWidgets);
    expect(find.text('Kauf wiederherstellen'), findsNothing);
  });

  testWidgets('Pro: Store nicht erreichbar, erneut versuchen hilft', (
    tester,
  ) async {
    final store = FakeProStore(
      priceText: null,
      result: const ProUnlocked(restored: false),
    );
    final c = await pumpApp(tester, pro: false, proStore: store);
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vollversion'));
    await tester.pumpAndSettle();
    // Nie ein grauer Knopf ohne Ausweg: App Review wertet das als 2.1.
    final retry = find.widgetWithText(
      FilledButton,
      'Store nicht erreichbar – erneut versuchen',
    );
    expect(tester.widget<FilledButton>(retry).onPressed, isNotNull);
    expect(store.priceCalls, 1);

    store.priceText = '5,99 €';
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(store.priceCalls, 2);
    await tester.tap(find.text('Vollversion für 5,99 € freischalten'));
    await tester.pumpAndSettle();
    expect(c.read(proProvider), isTrue);
  });

  testWidgets('Pro: Wiederherstellen ohne früheren Kauf', (tester) async {
    final store = FakeProStore(priceText: null);
    await pumpApp(tester, pro: false, proStore: store);
    await tester.tap(find.byTooltip('Mehr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vollversion'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kauf wiederherstellen'));
    await tester.pumpAndSettle();
    expect(store.restores, 1);
    expect(find.textContaining('Kein früherer Kauf'), findsOneWidget);
  });

  testWidgets('Haushalt: Land wechseln übernimmt dessen Empfehlung', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byTooltip('Haushalt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Österreich'));
    await tester.pump();
    expect(c.read(householdProvider).country, 'at');
    expect(c.read(householdProvider).targetDays, 14);
    expect(c.read(countryProvider), 'at');
  });

  testWidgets('Schweiz zeigt Hinweis zur strengeren Wasserempfehlung', (
    tester,
  ) async {
    final ch = loadTestAppData(country: 'ch');
    final c = await pumpApp(tester, appDataOverride: ch);
    c
        .read(householdProvider.notifier)
        .update((h) => h.copyWith(country: 'ch', targetDays: 7));
    await tester.tap(find.byTooltip('Haushalt'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Schweizer Empfehlung'), findsOneWidget);
    expect(find.textContaining('Österreich mit 2,5 Liter'), findsOneWidget);
  });

  group('Familien-Sync', () {
    Future<void> openSync(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Mehr'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mit Familie teilen'));
      await tester.pumpAndSettle();
    }

    testWidgets('Teilen erzeugt eine lesbare .vorrat-Datei', (tester) async {
      final io = FakeSyncIo();
      final c = await pumpApp(tester, syncIo: io);
      c.read(inventoryProvider.notifier).loadDemo(today);
      await openSync(tester);
      await tester.tap(find.text('Vorrat teilen'));
      await tester.pumpAndSettle();

      final out = io.exported.single;
      expect(out.fileName, 'Vorratskammer-2026-12-03.vorrat');
      final back = VorratFile.decode(out.bytes);
      expect(back.batches, hasLength(c.read(inventoryProvider).length));
      expect(find.textContaining('erstellt'), findsOneWidget);
    });

    testWidgets('Import: Zusammenführen ergänzt den Vorrat', (tester) async {
      final file = VorratFile(
        exportedAt: DateTime(2026, 12, 2),
        household: const Household(adults: 5),
        batches: [
          Batch(id: 'fremd1', itemId: 'water_bottle_1_5', quantity: 4),
          Batch(id: 'fremd2', itemId: 'unbekannt', quantity: 1),
        ],
        customItems: const [],
      );
      final io = FakeSyncIo(toPick: file.encode());
      final c = await pumpApp(tester, syncIo: io);
      c.read(inventoryProvider.notifier).addBatch('pasta_500', 2);
      await openSync(tester);
      await tester.tap(find.text('Datei importieren'));
      await tester.pumpAndSettle();

      expect(find.text('Datei übernehmen?'), findsOneWidget);
      expect(find.textContaining('Stand vom 02.12.2026'), findsOneWidget);
      await tester.tap(find.text('Zusammenführen'));
      await tester.pumpAndSettle();

      final ids = c.read(inventoryProvider).map((b) => b.itemId);
      expect(ids, containsAll(['pasta_500', 'water_bottle_1_5']));
      expect(ids, isNot(contains('unbekannt')));
      expect(c.read(householdProvider).adults, isNot(5));
      expect(
        find.textContaining('Zusammengeführt: 1 Eintrag neu'),
        findsOneWidget,
      );
    });

    testWidgets('Import: Ersetzen übernimmt auch den Haushalt', (tester) async {
      final file = VorratFile(
        exportedAt: DateTime(2026, 12, 2),
        household: const Household(adults: 5),
        batches: [Batch(id: 'f1', itemId: 'water_bottle_1_5', quantity: 4)],
        customItems: const [],
      );
      final c = await pumpApp(
        tester,
        syncIo: FakeSyncIo(toPick: file.encode()),
      );
      c.read(inventoryProvider.notifier).addBatch('pasta_500', 2);
      await openSync(tester);
      await tester.tap(find.text('Datei importieren'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ersetzen'));
      await tester.pumpAndSettle();

      expect(c.read(inventoryProvider).map((b) => b.id), ['f1']);
      expect(c.read(householdProvider).adults, 5);
    });

    testWidgets('Import: Abbrechen ändert nichts', (tester) async {
      final file = VorratFile(
        exportedAt: DateTime(2026, 12, 2),
        household: const Household(adults: 5),
        batches: [Batch(id: 'f1', itemId: 'water_bottle_1_5', quantity: 4)],
        customItems: const [],
      );
      final c = await pumpApp(
        tester,
        syncIo: FakeSyncIo(toPick: file.encode()),
      );
      await openSync(tester);
      await tester.tap(find.text('Datei importieren'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(c.read(inventoryProvider), isEmpty);
    });

    testWidgets('fremde Datei zeigt einen verständlichen Fehler', (
      tester,
    ) async {
      final io = FakeSyncIo(toPick: Uint8List.fromList(utf8.encode('hallo')));
      await pumpApp(tester, syncIo: io);
      await openSync(tester);
      await tester.tap(find.text('Datei importieren'));
      await tester.pumpAndSettle();
      expect(find.text('Datei übernehmen?'), findsNothing);
      expect(
        find.text('Die Datei ist keine Vorratskammer-Datei.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('Flagge schaltet auf Englisch, Wahl wird gespeichert', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    expect(find.text('0 von 10 Tagen versorgt'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('language-flag')));
    await tester.pumpAndSettle();

    expect(find.text('0 of 10 days covered'), findsOneWidget);
    expect(find.textContaining('Bottleneck: water'), findsOneWidget);
    expect(find.text('Power outage'), findsOneWidget);
    expect(find.byTooltip('Water'), findsOneWidget); // Raum-Beschriftung
    expect(c.read(languageSettingProvider), AppLanguage.en);

    // Katalog und Detailkarte auf Englisch.
    await tester.tap(find.byKey(const ValueKey('hotspot-water')));
    await tester.pumpAndSettle();
    expect(find.text(keepUnits('Water container 10 l')), findsOneWidget);
    expect(find.textContaining('Lasts 0 of 10 days'), findsOneWidget);
    Navigator.of(tester.element(find.text(keepUnits('Water container 10 l'))))
        .pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('language-flag')));
    await tester.pumpAndSettle();
    expect(find.text('0 von 10 Tagen versorgt'), findsOneWidget);
  });

  testWidgets('Ergänzungen mit Hinweis: Aggregat zählt nicht zum Ziel', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('hotspot-energy')));
    await tester.pumpAndSettle();
    final sheet = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Notstromaggregat'),
      300,
      scrollable: sheet,
    );
    expect(find.text('Ergänzungen (zählen nicht zum Ziel)'), findsOneWidget);
    await tester.tap(find.byTooltip('Hinweis zu Notstromaggregat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nur im Freien'), findsOneWidget);
    expect(find.textContaining('Vorsorge-Community'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final before = c.read(supplyResultProvider)!.coverageOf(Category.energy);
    c.read(inventoryProvider.notifier).adjust('generator', 1);
    await tester.pumpAndSettle();
    expect(c.read(supplyResultProvider)!.coverageOf(Category.energy), before);
  });

  group('Was noch fehlt', () {
    Finder gapRows() => find.descendant(
      of: find.byType(GapsCard),
      matching: find.byType(ListTile),
    );

    testWidgets('startet eingeklappt und klappt per Pfeil aus und zu', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('gaps-header')),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Was für 10 Tage noch fehlt'), findsOneWidget);
      expect(gapRows(), findsNothing);
      expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('gaps-header')));
      await tester.pumpAndSettle();
      expect(gapRows(), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('gaps-header')));
      await tester.pumpAndSettle();
      expect(gapRows(), findsNothing);
    });
  });

  group('Zurück-Taste', () {
    testWidgets('erster Druck zeigt Hinweis statt die App zu schließen', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Zum Beenden erneut „Zurück“ drücken'), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('aus der Liste führt Zurück erst in den Raum', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Liste'));
      await tester.pumpAndSettle();
      expect(find.byType(InventoryListView), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(InventoryListView), findsNothing);
      expect(find.byType(RoomView), findsOneWidget);
      expect(find.text('Zum Beenden erneut „Zurück“ drücken'), findsNothing);
    });

    testWidgets('auch beim ersten Start (Einrichtung) gibt es den Hinweis', (
      tester,
    ) async {
      await pumpApp(tester, onboarded: false);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Zum Beenden erneut „Zurück“ drücken'), findsOneWidget);
    });
  });
  // Der Raum muss in jeder Fenstergröße ganz sichtbar sein (nicht
  // beschnitten, nicht höher als das Fenster).
  for (final size in const [
    Size(1860, 917),
    Size(1280, 720),
    Size(768, 1024),
    Size(412, 839),
    Size(863, 360),
  ]) {
    testWidgets('Raum passt ganz ins Fenster: ${size.width.round()}x'
        '${size.height.round()}', (tester) async {
      await pumpApp(tester);
      await tester.binding.setSurfaceSize(size);
      await tester.pumpAndSettle();
      final room = tester.getRect(
        find.descendant(
          of: find.byType(RoomView),
          matching: find.byType(AspectRatio),
        ),
      );
      expect(room.height, lessThanOrEqualTo(size.height));
      expect(room.width, lessThanOrEqualTo(size.width));
      expect(room.width / room.height, closeTo(1000 / 700, 0.01));
      if (size.height >= 520) {
        // Ohne Scrollen komplett im Bild.
        expect(room.top, greaterThanOrEqualTo(0));
        expect(room.bottom, lessThanOrEqualTo(size.height));
      }
    });
  }

  group('Vollbild', () {
    testWidgets('Knopf öffnet den Raum im Vollbild, ✕ schließt', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Raum im Vollbild'));
      await tester.pumpAndSettle();
      expect(find.byType(RoomFullscreen), findsOneWidget);
      // Im Vollbild ist der Raum breiter als auf der Startseite und
      // die Bereiche bleiben antippbar.
      expect(
        find.descendant(
          of: find.byType(RoomFullscreen),
          matching: find.byKey(const ValueKey('hotspot-water')),
        ),
        findsOneWidget,
      );
      // Füllt die Bildschirmbreite (430 px) bzw. -höhe, nicht nur eine Ecke.
      final full = tester.getRect(
        find.descendant(
          of: find.byType(RoomFullscreen),
          matching: find.byType(AspectRatio),
        ),
      );
      expect(full.width, closeTo(430, 1));
      expect(full.center.dy, closeTo(932 / 2, 1));
      await tester.binding.setSurfaceSize(const Size(932, 430));
      await tester.pumpAndSettle();
      final quer = tester.getRect(
        find.descendant(
          of: find.byType(RoomFullscreen),
          matching: find.byType(AspectRatio),
        ),
      );
      expect(quer.height, closeTo(430, 1));
      expect(quer.center.dx, closeTo(932 / 2, 1));
      await tester.binding.setSurfaceSize(const Size(430, 932));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Vollbild schließen'));
      await tester.pumpAndSettle();
      expect(find.byType(RoomFullscreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Zurück schließt das Vollbild, nicht die App', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Raum im Vollbild'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(RoomFullscreen), findsNothing);
      expect(find.text('Zum Beenden erneut „Zurück“ drücken'), findsNothing);
    });

    testWidgets('Raum steht hochkant mittig über der Lückenliste', (
      tester,
    ) async {
      await pumpApp(tester);
      final room = tester.getRect(
        find.descendant(
          of: find.byType(RoomView),
          matching: find.byType(AspectRatio),
        ),
      );
      final gaps = tester.getRect(find.byType(GapsCard));
      // Gleicher Abstand nach oben (Szenario-Info) wie nach unten (Liste),
      // höchstens Rundungsunterschiede.
      final pane = tester.getRect(find.byType(ListView).last);
      final above = room.top - pane.top;
      final below = gaps.top - 12 - room.bottom;
      expect((above - below).abs(), lessThan(2));
    });
  });
}
