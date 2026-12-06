import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/data/open_food_facts/off_client.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/inventory/batch.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/main.dart';
import 'package:vorratskammer/state/providers.dart';

import '../helpers.dart';

/// Hinweis auf bald ablaufende Vorräte.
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

  testWidgets('Hinweis erscheint nur bei bald ablaufenden Vorräten', (
    tester,
  ) async {
    final c = await pumpApp(tester);
    final banner = find.byKey(const ValueKey('expiry-banner'));
    expect(banner, findsNothing);

    final inv = c.read(inventoryProvider.notifier);
    inv.replaceAll([
      Batch(
        id: 'a',
        itemId: 'oats_500',
        quantity: 2,
        bestBefore: DateTime(2026, 12, 20),
      ),
      Batch(
        id: 'b',
        itemId: 'beans_400',
        quantity: 1,
        bestBefore: DateTime(2026, 11, 1),
      ),
      Batch(
        id: 'c',
        itemId: 'pasta_500',
        quantity: 3,
        bestBefore: DateTime(2028, 1, 1),
      ),
    ]);
    await tester.pumpAndSettle();
    expect(banner, findsOneWidget);
    expect(
      find.text(
        '1 Vorrat abgelaufen, 1 läuft bald ab. Jetzt aufbrauchen und '
        'nachkaufen',
      ),
      findsOneWidget,
    );

    await tester.tap(banner);
    await tester.pumpAndSettle();
    expect(find.text('Bald aufbrauchen'), findsOneWidget);
    expect(find.byKey(const ValueKey('expiry-b')), findsOneWidget);
    expect(find.byKey(const ValueKey('expiry-a')), findsOneWidget);
    expect(find.byKey(const ValueKey('expiry-c')), findsNothing);
    expect(find.text('seit 32 T.'), findsOneWidget);
    expect(find.text('noch 17 T.'), findsOneWidget);
    // Abgelaufenes steht oben.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('expiry-b'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('expiry-a'))).dy),
    );

    // Antippen öffnet die Chargen zum Anpassen.
    await tester.tap(find.byKey(const ValueKey('expiry-a')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);

    // Verbraucht: Liste und Hinweis aktualisieren sich.
    inv.replaceAll(
      c.read(inventoryProvider).where((b) => b.id == 'c').toList(),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 100));
    await tester.pumpAndSettle();
    expect(
      find.text('Nichts läuft in den nächsten 30 Tagen ab.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(banner, findsNothing);
  });
}
