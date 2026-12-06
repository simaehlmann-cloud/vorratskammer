import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vorratskammer/domain/medicine/health_notice.dart';
import 'package:vorratskammer/features/handson/first_aid_screen.dart';
import 'package:vorratskammer/l10n/strings.dart';
import 'package:vorratskammer/state/providers.dart';

/// Hinweis bei Gesundheitsinhalten: ersetzt keinen Kurs und keine
/// ärztliche Beratung, im Notfall 112 (USA 911).
void main() {
  group('Notrufnummer', () {
    test('112 in Europa, 911 in den USA', () {
      expect(emergencyNumber('de'), '112');
      expect(emergencyNumber('at'), '112');
      expect(emergencyNumber('ch'), '112');
      expect(emergencyNumber('us'), '911');
    });

    test('Texte nennen Kurs, Arzt und Nummer in beiden Sprachen', () {
      final aid = HealthNoticeTexts.of(HealthNoticeKind.firstAid, '112');
      expect(aid.de, contains('Erste-Hilfe-Kurs'));
      expect(aid.de, contains('ärztliche Beratung'));
      expect(aid.de, contains('112'));
      expect(aid.en, contains('first aid course'));
      expect(aid.en, contains('medical advice'));
      final med = HealthNoticeTexts.of(HealthNoticeKind.medicine, '911');
      expect(med.de, contains('ärztliche Beratung'));
      expect(med.en, contains('call 911'));
    });
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    AppLanguage language = AppLanguage.de,
    String country = 'de',
    Size size = const Size(430, 932),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          countryProvider.overrideWithValue(country),
          stringsProvider.overrideWithValue(
            S(language, imperial: country == 'us'),
          ),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
  }

  final notice = find.byKey(const ValueKey('health-notice'));

  testWidgets('Erste Hilfe: Hinweis über allen Reitern, auch beim Trainer', (
    tester,
  ) async {
    await pump(tester, const FirstAidScreen());
    expect(notice.hitTestable(), findsOneWidget);
    expect(
      find.textContaining(
        'ersetzt keinen Erste-Hilfe-Kurs',
        findRichText: true,
      ),
      findsNothing,
    );
    expect(
      find.textContaining(
        'Ersetzt keinen Erste-Hilfe-Kurs',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.textContaining('112', findRichText: true), findsWidgets);
    // Der Trainer bleibt ganz sichtbar und bedienbar.
    expect(
      find.byKey(const ValueKey('cpr-press')).hitTestable(),
      findsOneWidget,
    );

    for (final tab in ['tab-steps', 'tab-recovery']) {
      await tester.tap(find.byKey(ValueKey(tab)));
      await tester.pump(const Duration(seconds: 1));
      expect(notice.hitTestable(), findsOneWidget, reason: tab);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Erste Hilfe auf Englisch in den USA: 911', (tester) async {
    await pump(
      tester,
      const FirstAidScreen(),
      language: AppLanguage.en,
      country: 'us',
    );
    expect(
      find.textContaining('call 911 right away', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('first aid course', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('Hinweis ist für Screenreader ein Satz', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const FirstAidScreen());
    expect(
      find.bySemanticsLabel(RegExp('Ersetzt keinen Erste-Hilfe-Kurs.*112')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('Takt-Trainer passt mit Hinweis auf kleine Bildschirme', (
    tester,
  ) async {
    for (final size in const [
      Size(320, 568), // kleines Handy hochkant
      Size(844, 390), // Handy quer
    ]) {
      await pump(tester, const FirstAidScreen(), size: size);
      // Eine Zeile über den Reitern, ganz im Bild.
      final rect = tester.getRect(notice);
      expect(rect.height, lessThan(40), reason: '$size');
      expect(rect.bottom, lessThan(size.height / 2), reason: '$size');
      expect(
        find.textContaining('Notfall: 112', findRichText: true),
        findsOneWidget,
        reason: '$size',
      );
      expect(
        find.byKey(const ValueKey('cpr-press')).hitTestable(),
        findsOneWidget,
        reason: '$size',
      );
      expect(tester.takeException(), isNull, reason: '$size');
    }
  });
}
