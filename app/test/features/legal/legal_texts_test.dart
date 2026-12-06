import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/settings/app_settings.dart';
import 'package:vorratskammer/features/legal/legal_texts.dart';

void main() {
  for (final en in [false, true]) {
    final lang = en ? 'EN' : 'DE';

    group('Rechtstexte $lang', () {
      final imp = imprint(en: en);
      final priv = privacyPolicy(en: en);

      test('Impressum enthält alle Pflichtangaben', () {
        final t = imp.plainText;
        expect(t, contains(ProviderInfo.business));
        expect(t, contains(ProviderInfo.owner));
        expect(t, contains(ProviderInfo.street));
        expect(t, contains(ProviderInfo.city));
        expect(t, contains(ProviderInfo.email));
        expect(t, contains(ProviderInfo.vatId));
        expect(t, contains('§ 5 DDG'));
        expect(t, contains('§ 18'));
      });

      test('Datenschutz nennt Verantwortlichen und Kontakt', () {
        final t = priv.plainText;
        expect(t, contains(ProviderInfo.owner));
        expect(t, contains(ProviderInfo.street));
        expect(t, contains(ProviderInfo.email));
      });

      test('Datenschutz nennt jede Stelle, die Daten erhalten kann', () {
        final t = priv.plainText;
        for (final term in [
          'Open Food Facts',
          'ML Kit',
          'GitHub',
          'fonts.gstatic.com',
          'Apple',
          'Google Play',
          '.vorrat',
          'Niedersachsen',
        ]) {
          expect(t, contains(term), reason: term);
        }
      });

      test('Datenschutz nennt die neuen Einstellungen', () {
        final t = priv.plainText;
        for (final term
            in en
                ? ['colour scheme', 'vibration', 'timer sound', 'Reset app']
                : [
                    'Farbschema',
                    'Vibration',
                    'Zeitschaltuhr',
                    'App zurücksetzen',
                  ]) {
          expect(t, contains(term), reason: term);
        }
      });

      test('keine leeren Abschnitte oder Absätze', () {
        for (final doc in [imp, priv]) {
          for (final s in doc.sections) {
            expect(s.title.trim(), isNotEmpty);
            expect(
              [...s.paragraphs, ...s.bullets, ...s.trailing],
              isNotEmpty,
              reason: s.title,
            );
            for (final p in [...s.paragraphs, ...s.bullets, ...s.trailing]) {
              expect(p.trim(), isNotEmpty, reason: s.title);
              expect(p, isNot(contains('  ')), reason: p);
            }
          }
        }
      });
    });
  }

  test('beide Sprachen haben gleich viele Abschnitte', () {
    expect(
      privacyPolicy(en: true).sections.length,
      privacyPolicy(en: false).sections.length,
    );
    expect(
      imprint(en: true).sections.length,
      imprint(en: false).sections.length,
    );
  });

  // Wächter: Baut jemand eine neue Internetverbindung ein, schlägt dieser
  // Test fehl, bis die Datenschutzerklärung den Host nennt.
  test('jeder Host im Code steht in der Datenschutzerklärung', () {
    final hostPattern = RegExp(
      r'''Uri\.https\(\s*'([^']+)'|Uri\.parse\(\s*'https?://([^/']+)''',
    );
    final hosts = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('features/legal')) continue;
      for (final m in hostPattern.allMatches(f.readAsStringSync())) {
        hosts.add(m.group(1) ?? m.group(2)!);
      }
    }
    expect(hosts, isNotEmpty, reason: 'Muster findet den OFF-Client nicht');
    for (final en in [false, true]) {
      final t = privacyPolicy(en: en).plainText;
      for (final h in hosts) {
        expect(t, contains(h), reason: '$h fehlt (${en ? 'EN' : 'DE'})');
      }
    }
  });

  // Wächter: Neue gespeicherte Felder müssen in Abschnitt 3 auftauchen.
  test('jedes gespeicherte Feld ist in der Datenschutzerklärung erfasst', () {
    const documented = {
      'schema', // technische Versionsnummer, kein Inhalt
      'onboarded',
      'household',
      'batches',
      'customItems',
      'remindersEnabled',
      'proPurchased',
      'language',
      'challenges',
      'settings', // Farbschema, Vibration, Erfolgsmeldungen, Ton
    };
    expect(
      const PersistedState(
        language: 'en',
        challenges: {'x/y'},
        settings: AppSettings(theme: ThemeChoice.dark),
      ).toJson().keys.toSet(),
      documented,
      reason:
          'Neues Feld gespeichert? Datenschutzerklärung Abschnitt 3 '
          'ergänzen und dann diese Liste.',
    );
  });
}
