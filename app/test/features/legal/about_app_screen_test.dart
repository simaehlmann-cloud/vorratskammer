import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/features/legal/about_app_screen.dart';
import 'package:vorratskammer/features/legal/legal_texts.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/state/providers.dart';

import '../../helpers.dart';

void main() {
  Future<void> pump(WidgetTester tester, {bool en = false}) async {
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceLanguageProvider.overrideWithValue(
            en ? AppLanguage.en : AppLanguage.de,
          ),
          appVersionProvider.overrideWith((ref) async => '1.2.3 (45)'),
          appDataProvider.overrideWithValue(AsyncValue.data(loadTestAppData())),
        ],
        child: const MaterialApp(home: AboutAppScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('zeigt Version und Einträge', (tester) async {
    await pump(tester);
    expect(find.text('Über Vorratskammer'), findsOneWidget);
    expect(find.text('Version 1.2.3 (45)'), findsOneWidget);
    for (final t in [
      'Quellen & Hinweise',
      'Datenschutz',
      'Impressum',
      'Open-Source-Lizenzen',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
  });

  testWidgets('öffnet Impressum mit Anschrift', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Impressum'));
    await tester.pumpAndSettle();
    expect(find.text('Angaben gemäß § 5 DDG'), findsOneWidget);
    expect(find.textContaining(ProviderInfo.street), findsOneWidget);
  });

  testWidgets('öffnet Datenschutz und lässt sich bis zum Ende scrollen', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Datenschutz'));
    await tester.pumpAndSettle();
    expect(find.text('Datenschutzerklärung'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('13. Kontakt'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('13. Kontakt'), findsOneWidget);
  });

  testWidgets('öffnet die bestehende Quellen-Seite', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Quellen & Hinweise'));
    await tester.pumpAndSettle();
    expect(find.text('Haftungshinweis'), findsOneWidget);
  });

  testWidgets('englische Fassung', (tester) async {
    await pump(tester, en: true);
    expect(find.text('About Vorratskammer'), findsOneWidget);
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(find.text('1. Controller'), findsOneWidget);
  });

  testWidgets('Flagge wechselt die Sprache direkt im Impressum', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Impressum'));
    await tester.pumpAndSettle();
    expect(find.text('Angaben gemäß § 5 DDG'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('language-flag')));
    await tester.pumpAndSettle();
    expect(find.text('Legal notice'), findsOneWidget);
    expect(
      find.text('Information pursuant to § 5 DDG (German law)'),
      findsOneWidget,
    );
    // Zurück: auch die Über-Seite ist nun englisch.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('About Vorratskammer'), findsOneWidget);
  });
}
