import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/data/open_food_facts/off_client.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/handson/challenges.dart';
import 'package:vorratskammer/domain/handson/knots.dart';
import 'package:vorratskammer/domain/household/household.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/domain/inventory/catalog.dart';
import 'package:vorratskammer/domain/kitchen/kitchen_areas.dart';
import 'package:vorratskammer/domain/kitchen/recipes.dart';
import 'package:vorratskammer/domain/outdoor/outdoor_guide.dart';
import 'package:vorratskammer/domain/settings/app_settings.dart';
import 'package:vorratskammer/domain/standards/country_standard.dart';
import 'package:vorratskammer/features/about/about_screen.dart';
import 'package:vorratskammer/features/batches/batch_editor.dart';
import 'package:vorratskammer/features/custom_items/custom_item_screen.dart';
import 'package:vorratskammer/features/detail_card/detail_sheet.dart';
import 'package:vorratskammer/features/expiry/expiry_screen.dart';
import 'package:vorratskammer/features/handson/challenge_screen.dart';
import 'package:vorratskammer/features/handson/compass_screen.dart';
import 'package:vorratskammer/features/handson/fire_lay_screen.dart';
import 'package:vorratskammer/features/handson/first_aid_screen.dart';
import 'package:vorratskammer/features/handson/hands_on_screen.dart';
import 'package:vorratskammer/features/handson/knot_screen.dart';
import 'package:vorratskammer/features/handson/trap_screen.dart';
import 'package:vorratskammer/features/handson/water_filter_screen.dart';
import 'package:vorratskammer/features/home/home_screen.dart';
import 'package:vorratskammer/features/household/household_sheet.dart';
import 'package:vorratskammer/features/kitchen/kitchen_screen.dart';
import 'package:vorratskammer/features/kitchen/recipe_screen.dart';
import 'package:vorratskammer/features/legal/about_app_screen.dart';
import 'package:vorratskammer/features/legal/legal_page.dart';
import 'package:vorratskammer/features/legal/legal_texts.dart';
import 'package:vorratskammer/features/medicine/medicine_cabinet_screen.dart';
import 'package:vorratskammer/features/onboarding/onboarding_screen.dart';
import 'package:vorratskammer/features/outdoor/car_screen.dart';
import 'package:vorratskammer/features/outdoor/forest_screen.dart';
import 'package:vorratskammer/features/outdoor/outdoor_screen.dart';
import 'package:vorratskammer/features/pro/pro_sheet.dart';
import 'package:vorratskammer/features/reminders/reminders_sheet.dart';
import 'package:vorratskammer/features/settings/settings_screen.dart';
import 'package:vorratskammer/features/shopping/shopping_list_screen.dart';
import 'package:vorratskammer/features/sync/sync_sheet.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/state/providers.dart';

import '../fakes/fake_pro_store.dart';
import '../fakes/fake_scheduler.dart';
import '../helpers.dart';

/// Alle 30 Kombinationen statt 10: `--dart-define=SWEEP_ALL=true`.
const _all = bool.fromEnvironment('SWEEP_ALL');

/// Jede Seite der App in allen Größen, Sprachen und Schriftgrößen: Nichts
/// darf überlaufen oder abstürzen, und alles Antippbare braucht einen
/// Namen für den Screenreader.
void main() {
  setUpAll(_loadFonts);

  const scales = [1.0, 2.0, 3.1];
  var turn = 0;
  const sizes = {
    'kleines Handy': Size(320, 568),
    'Handy': Size(393, 852),
    'Handy quer': Size(852, 393),
    'iPad': Size(1032, 1376),
    'iPad geteilt': Size(507, 1376),
  };

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final language in AppLanguage.values) {
      // Sonst je Größe und Sprache eine Schriftgröße, reihum.
      for (final scale in _all ? scales : [scales[turn++ % 3]]) {
        testWidgets('$name ${language.name} Schrift ×$scale', (tester) async {
          await _sweep(tester, size: size, language: language, scale: scale);
        });
      }
    }
  }

  testWidgets('Alles Antippbare hat einen Namen', (tester) async {
    final handle = tester.ensureSemantics();
    await _sweep(
      tester,
      size: const Size(393, 852),
      language: AppLanguage.de,
      scale: 1,
      theme: ThemeChoice.dark,
      check: () async {
        final e = await labeledTapTargetGuideline.evaluate(tester);
        return e.passed ? null : e.reason;
      },
    );
    handle.dispose();
  });
}

/// Echte Schriften: Die Testschrift ist viel breiter und meldete
/// Überläufe, die es auf Geräten nicht gibt.
Future<void> _loadFonts() async {
  Future<ByteData> file(String path) async =>
      ByteData.sublistView(File(path).readAsBytesSync());
  final roboto = FontLoader('Roboto')
    ..addFont(file('assets/fonts/Roboto-Regular.ttf'))
    ..addFont(file('assets/fonts/Roboto-Bold.ttf'));
  await roboto.load();
}

Map<String, Widget Function()> _pages(Catalog catalog) => {
  'Start': HomeScreen.new,
  'Einrichtung': OnboardingScreen.new,
  'Einkaufsliste': ShoppingListScreen.new,
  'Ablauf': ExpiryScreen.new,
  'Einstellungen': SettingsScreen.new,
  'Über': AboutAppScreen.new,
  'Quellen': AboutScreen.new,
  'Datenschutz': () => const LegalPage(privacyPolicy),
  'Impressum': () => const LegalPage(imprint),
  'Neuer Artikel': CustomItemScreen.new,
  'Küche': KitchenScreen.new,
  for (final a in KitchenArea.values)
    'Küche ${a.name}': () => KitchenAreaScreen(area: a),
  for (final r in recipes) 'Rezept ${r.id}': () => RecipeScreen(recipe: r),
  'Draußen': OutdoorScreen.new,
  for (final o in outdoorSpots)
    'Draußen ${o.id}': () => OutdoorSpotScreen(spot: o),
  'Auto': CarScreen.new,
  'Wald': ForestScreen.new,
  'Mitmachen': HandsOnScreen.new,
  'Knoten': KnotListScreen.new,
  for (final k in knots) 'Knoten ${k.id}': () => KnotScreen(knot: k),
  'Feuer': FireLayScreen.new,
  'Wasserfilter': WaterFilterScreen.new,
  'Kompass': CompassScreen.new,
  'Fallen': TrapScreen.new,
  'Erste Hilfe': FirstAidScreen.new,
  'Proben': ChallengeListScreen.new,
  for (final c in challenges)
    'Probe ${c.id}': () => ChallengeScreen(challenge: c),
  'Hausapotheke': MedicineCabinetScreen.new,
  for (final (name, sheet) in [
    ('Haushalt', const HouseholdSheet()),
    ('Erinnerungen', const RemindersSheet()),
    ('Teilen', const SyncSheet()),
    ('Vollversion', const ProSheet(reason: 'Grund')),
    ('Chargen', BatchEditor(item: catalog['pasta_500']!)),
    for (final c in Category.values)
      ('Bereich ${c.name}', CategoryDetail(category: c)),
  ])
    'Blatt $name': () => Scaffold(
      body: SafeArea(
        child: Align(alignment: Alignment.bottomCenter, child: sheet),
      ),
    ),
};

Future<void> _sweep(
  WidgetTester tester, {
  required Size size,
  required AppLanguage language,
  required double scale,
  ThemeChoice theme = ThemeChoice.light,
  Future<String?> Function()? check,
}) async {
  final data = loadTestAppData(language: language.name);
  final today = DateTime(2026, 12, 3, 12);
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final container = ProviderContainer(
    overrides: [
      deviceLanguageProvider.overrideWithValue(language),
      appDataProvider.overrideWithValue(AsyncValue.data(data)),
      clockProvider.overrideWithValue(() => today),
      reminderSchedulerProvider.overrideWithValue(FakeScheduler()),
      proStoreProvider.overrideWithValue(FakeProStore()),
      offClientProvider.overrideWithValue(
        OffClient(MockClient((_) async => http.Response('{}', 200))),
      ),
      initialStateProvider.overrideWithValue(
        PersistedState(
          onboarded: true,
          settings: AppSettings(theme: theme),
          household: const Household(
            adults: 4,
            children: 3,
            babies: 1,
            pets: {PetType.dog: 2, PetType.cat: 1},
          ),
          batches: [
            const Batch(id: '1', itemId: 'water_bottle_1_5', quantity: 12),
            Batch(
              id: '2',
              itemId: 'pasta_500',
              quantity: 1234.25,
              bestBefore: DateTime(2026, 12),
              location: 'Kellerregal ganz hinten links neben der Tür',
            ),
            const Batch(id: '3', itemId: 'custom_1', quantity: 2),
          ],
          customItems: const [
            CatalogItem(
              id: 'custom_1',
              category: Category.food,
              name: 'Donaudampfschifffahrtsgesellschaftskapitänsmützensuppe X',
              unit: 'Großverbraucherdose',
              kcal: 900,
              isCustom: true,
            ),
          ],
        ),
      ),
    ],
  );
  addTearDown(container.dispose);

  final problems = <String>[];
  var page = 'Start';
  final original = FlutterError.onError;
  FlutterError.onError = (d) {
    final where = RegExp(r'\w+:file:\S*?/lib/(\S+)').firstMatch('$d')?[1];
    problems.add('$page: ${d.exceptionAsString().split('\n').first} ($where)');
  };
  try {
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VorratskammerApp(),
      ),
    );
    Future<void> settle() async {
      // Dauerhafte Animationen: feste Zeit statt „bis nichts mehr läuft“.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }

    Future<void> inspect() async {
      if (await check?.call() case final problem?) {
        problems.add('$page: $problem');
      }
    }

    await settle();
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    for (final MapEntry(key: name, value: build) in _pages(
      container.read(catalogProvider)!,
    ).entries) {
      page = name;
      nav
          .push(
            PageRouteBuilder<void>(
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
              pageBuilder: (_, _, _) => build(),
            ),
          )
          .ignore();
      await settle();
      await inspect();
      // Schon beim Aufbau gescheitert: Ohne Layout geht kein Blättern.
      if (problems.any((p) => p.startsWith('$name: '))) {
        nav.pop();
        await settle();
        continue;
      }
      // Bis ans Ende blättern, damit auch die unteren Zeilen gebaut werden.
      for (var i = 0; i < 40; i++) {
        final open = tester
            .stateList<ScrollableState>(
              find.byType(Scrollable).hitTestable(at: Alignment.center),
            )
            .where(
              (s) =>
                  s.position.axis == Axis.vertical &&
                  s.position.pixels < s.position.maxScrollExtent - 1,
            )
            .toList();
        if (open.isEmpty) break;
        for (final s in open) {
          final p = s.position;
          p.jumpTo(
            (p.pixels + p.viewportDimension * 0.8).clamp(0, p.maxScrollExtent),
          );
        }
        await tester.pump();
        await inspect();
      }
      nav.pop();
      await settle();
    }
    await tester.pumpWidget(const SizedBox());
  } finally {
    FlutterError.onError = original;
  }
  expect(
    problems.toSet().toList(),
    isEmpty,
    reason: problems.toSet().join('\n'),
  );
}
