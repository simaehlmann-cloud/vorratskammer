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
import 'package:vorratskammer/features/shopping/shopping_list_screen.dart';

import '../helpers.dart';

/// Einkaufsliste aus den Lücken: abhaken, teilen, eintragen.
void main() {
  final shared = <(String, String)>[];
  setUp(shared.clear);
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
        textSharerProvider.overrideWithValue((text, subject) async {
          shared.add((text, subject));
        }),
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

  testWidgets('aus „Was noch fehlt“: abhaken, als Text teilen, eintragen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('gaps-header')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const ValueKey('gaps-header')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('open-shopping-list')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-shopping-list')));
    await tester.pumpAndSettle();

    expect(find.text('Einkaufsliste'), findsOneWidget);
    final progress = find.byKey(const ValueKey('shopping-progress'));
    expect(tester.widget<Text>(progress).data, startsWith('0 von '));
    // Wasser steht ganz oben und lässt sich abhaken.
    final water = find.textContaining('Wasser').first;
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(progress).data, startsWith('1 von '));
    expect(water, findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('shopping-share')));
    await tester.pumpAndSettle();
    expect(shared, hasLength(1));
    expect(shared.single.$1, startsWith('Einkaufsliste Notvorrat (10 Tage)'));
    expect(shared.single.$1, contains('☑ '));
    expect(shared.single.$2, 'Einkaufsliste Notvorrat');

    // Haken wieder entfernen.
    await tester.tap(find.text('Haken entfernen'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(progress).data, startsWith('0 von '));

    // Haus-Symbol öffnet die Detailkarte des Bereichs zum Eintragen.
    await tester.tap(find.byTooltip('Im Vorrat eintragen').first);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('Haken bleiben, auch wenn man die Liste schließt', (
    tester,
  ) async {
    final c = await pumpApp(tester, language: AppLanguage.en);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shopping list'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pumpAndSettle();
    expect(c.read(shoppingCheckedProvider), hasLength(1));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shopping list'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('shopping-progress'))).data,
      startsWith('1 of '),
    );
  });
}
