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

  /// Scrollt zu [text] und tippt darauf.
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.scrollUntilVisible(
      find.text(text),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('zeigt Version und Einträge', (tester) async {
    await pump(tester);
    expect(find.text('Über Vorratskammer'), findsOneWidget);
    expect(find.text('Version 1.2.3 (45)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Open-Source-Lizenzen'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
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
    await tapText(tester, 'Impressum');
    expect(find.text('Angaben gemäß § 5 DDG'), findsOneWidget);
    expect(find.textContaining(ProviderInfo.street), findsOneWidget);
  });

  testWidgets('öffnet Datenschutz und lässt sich bis zum Ende scrollen', (
    tester,
  ) async {
    await pump(tester);
    await tapText(tester, 'Datenschutz');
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
    await tapText(tester, 'Quellen & Hinweise');
    expect(find.text('Haftungshinweis'), findsOneWidget);
  });

  testWidgets('englische Fassung', (tester) async {
    await pump(tester, en: true);
    expect(find.text('About Vorratskammer'), findsOneWidget);
    await tapText(tester, 'Privacy policy');
    expect(find.text('1. Controller'), findsOneWidget);
  });

  testWidgets('Flagge wechselt die Sprache direkt im Impressum', (
    tester,
  ) async {
    await pump(tester);
    await tapText(tester, 'Impressum');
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

  testWidgets('beschreibt Räume, Szenarien und Anleitungen', (tester) async {
    await pump(tester);
    for (final t in [
      'Was die App kann',
      'Die Räume',
      'Szenarien: Was passiert bei …?',
      'Anleitungen zum Mitmachen',
      'Gratis und Vollversion',
    ]) {
      await tester.scrollUntilVisible(
        find.text(t),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(t), findsOneWidget, reason: t);
    }
  });

  Future<void> showEditions(WidgetTester tester) => tester.scrollUntilVisible(
    find.byKey(const Key('about-status')),
    300,
    scrollable: find.byType(Scrollable).first,
  );

  testWidgets('Vollversion aktiv (Testversion): Inhalt bleibt sichtbar', (
    tester,
  ) async {
    await pump(tester);
    await showEditions(tester);
    expect(find.text('Vollversion, einmalig 5,99 €'), findsOneWidget);
    expect(find.text('Hausapotheke mit Erklärungen'), findsOneWidget);
    expect(
      find.textContaining('in dieser Testversion freigeschaltet'),
      findsWidgets,
    );
  });

  testWidgets('gekauft und gratis zeigen den passenden Stand', (tester) async {
    await pump(tester);
    final c = ProviderScope.containerOf(
      tester.element(find.byType(AboutAppScreen)),
    );
    c.read(proProvider.notifier).set(false);
    await tester.pumpAndSettle();
    await showEditions(tester);
    expect(find.textContaining('Du nutzt die Gratisversion.'), findsOneWidget);
    await tester.ensureVisible(find.text('Vollversion ansehen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vollversion ansehen'));
    await tester.pumpAndSettle();
    expect(find.text('Vorratskammer Vollversion'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    c.read(proPurchasedProvider.notifier).set(true);
    c.read(proProvider.notifier).set(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('Vollversion gekauft'), findsOneWidget);
  });

  testWidgets('Englisch: Preis und Abschnitte', (tester) async {
    await pump(tester, en: true);
    await showEditions(tester);
    expect(find.text('Full version, one-time €5.99'), findsOneWidget);
  });

  testWidgets('kleines Handy: kein Überlauf', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          deviceLanguageProvider.overrideWithValue(AppLanguage.de),
          appVersionProvider.overrideWith((ref) async => '1.0.0'),
          appDataProvider.overrideWithValue(AsyncValue.data(loadTestAppData())),
        ],
        child: const MaterialApp(home: AboutAppScreen()),
      ),
    );
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Kontakt'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
