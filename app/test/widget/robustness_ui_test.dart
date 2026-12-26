import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/core/day_watcher.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/outdoor/firewood.dart';
import 'package:vorratskammer/features/batches/batch_editor.dart';
import 'package:vorratskammer/features/custom_items/custom_item_screen.dart';
import 'package:vorratskammer/features/expiry/expiry_screen.dart';
import 'package:vorratskammer/features/household/household_sheet.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/state/providers.dart';

import '../helpers.dart';

/// Bedienung an den Rändern: neuer Tag bei offener App, Zurück-Taste
/// mitten in der Eingabe, krumme Mengen.
void main() {
  final data = loadTestAppData();
  var now = DateTime(2026, 12, 3, 12);
  const s = S.de;

  Future<ProviderContainer> pump(
    WidgetTester tester,
    PersistedState initial, {
    Widget? page,
  }) async {
    now = DateTime(2026, 12, 3, 12);
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(
      overrides: [
        deviceLanguageProvider.overrideWithValue(AppLanguage.de),
        appDataProvider.overrideWithValue(AsyncValue.data(data)),
        clockProvider.overrideWithValue(() => now),
        initialStateProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const DayWatcher(child: VorratskammerApp()),
      ),
    );
    await tester.pumpAndSettle();
    if (page != null) {
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(MaterialPageRoute<void>(builder: (_) => page))
          .ignore();
      await tester.pumpAndSettle();
    }
    return c;
  }

  final milk = Batch(
    id: 'm',
    itemId: 'pasta_500',
    quantity: 1,
    bestBefore: DateTime(2026, 12, 4),
  );

  testWidgets('eigener Artikel ohne Einheitenfeld schließt sauber', (
    tester,
  ) async {
    // Rucksack und Dokumente haben kein Feld „Einheit“.
    await pump(
      tester,
      const PersistedState(onboarded: true),
      page: const CustomItemScreen(initialCategory: Category.goBag),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CustomItemScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nach Tagen im Hintergrund stimmt das Datum', (tester) async {
    final c = await pump(
      tester,
      PersistedState(onboarded: true, batches: [milk]),
    );
    expect(c.read(expiringProvider).single.expired, isFalse);
    now = DateTime(2026, 12, 9, 8);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(c.read(expiringProvider).single.expired, isTrue);
  });

  testWidgets('um Mitternacht wechselt das Datum von selbst', (tester) async {
    final c = await pump(tester, const PersistedState(onboarded: true));
    now = DateTime(2026, 12, 4, 0, 0, 1);
    await tester.pump(const Duration(hours: 12, seconds: 1));
    expect(c.read(todayProvider).day, 4);
  });

  testWidgets('Lagerort bleibt, auch wenn man gleich zurückgeht', (
    tester,
  ) async {
    final c = await pump(
      tester,
      PersistedState(onboarded: true, batches: [milk]),
      page: Scaffold(body: BatchEditor(item: data.catalog['pasta_500']!)),
    );
    await tester.enterText(find.byType(TextField), 'Keller');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(c.read(inventoryProvider).single.location, 'Keller');
  });

  testWidgets('Kalender öffnet auch bei uraltem MHD', (tester) async {
    await pump(
      tester,
      PersistedState(
        onboarded: true,
        batches: [milk.copyWith(bestBefore: DateTime(2001, 5))],
      ),
      page: Scaffold(body: BatchEditor(item: data.catalog['pasta_500']!)),
    );
    await tester.tap(find.byIcon(Icons.event_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  group('eigener Artikel', () {
    const juice = CatalogItem(
      id: 'custom_1',
      category: Category.water,
      name: 'Saft',
      unit: 'Flasche',
      liters: 0.33,
      isCustom: true,
      barcode: '4006381333931',
    );

    testWidgets('Speichern ohne Änderung rundet nichts', (tester) async {
      final c = await pump(
        tester,
        const PersistedState(onboarded: true, customItems: [juice]),
        page: const CustomItemScreen(existing: juice),
      );
      expect(find.text('0,33'), findsOneWidget);
      await tester.ensureVisible(find.text(s.save));
      await tester.tap(find.text(s.save));
      await tester.pumpAndSettle();
      expect(c.read(customItemsProvider).single.liters, 0.33);
    });

    testWidgets('gleicher Barcode überschreibt nichts', (tester) async {
      final c = await pump(
        tester,
        const PersistedState(onboarded: true, customItems: [juice]),
        page: const CustomItemScreen(initialCategory: Category.water),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, s.barcodeOptional),
        juice.barcode!,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, s.name),
        'Anderes',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, s.litersPer(s.defaultUnit)),
        '1',
      );
      await tester.ensureVisible(find.text(s.createItem));
      await tester.tap(find.text(s.createItem));
      await tester.pumpAndSettle();
      expect(find.byType(CustomItemScreen), findsOneWidget);
      expect(c.read(customItemsProvider).single.name, 'Saft');
    });
  });

  testWidgets('Landwechsel lässt vorhandenes Brennholz in Ruhe', (
    tester,
  ) async {
    final c = await pump(
      tester,
      const PersistedState(
        onboarded: true,
        batches: [Batch(id: 'h', itemId: firewoodId, quantity: 3)],
      ),
      page: const Scaffold(body: HouseholdSheet()),
    );
    await tester.tap(find.text(s.countryName('us')));
    await tester.pumpAndSettle();
    expect(c.read(countryProvider), 'us');
    expect(c.read(householdProvider).firewoodUnit, WoodUnit.stacked);
    expect(const Household(country: 'us').firewoodUnit, WoodUnit.cord);
  });

  testWidgets('Hinweis nach beschädigtem Stand verschwindet mit OK', (
    tester,
  ) async {
    await pump(
      tester,
      const PersistedState(
        onboarded: true,
        problem: LoadProblem.restoredBackup,
      ),
    );
    expect(find.text(s.restoredBackup), findsOneWidget);
    await tester.tap(find.text(s.ok));
    await tester.pumpAndSettle();
    expect(find.text(s.restoredBackup), findsNothing);
  });
}
