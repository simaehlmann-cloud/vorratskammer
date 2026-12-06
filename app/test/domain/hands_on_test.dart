import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/handson/compass.dart';
import 'package:vorratskammer/domain/handson/fire_lays.dart';
import 'package:vorratskammer/domain/handson/first_aid.dart';
import 'package:vorratskammer/domain/handson/hands_on.dart';
import 'package:vorratskammer/domain/handson/water_filter.dart';
import 'package:vorratskammer/domain/outdoor/forest_guide.dart';
import 'package:vorratskammer/domain/outdoor/outdoor_guide.dart';
import 'package:vorratskammer/features/common/guide_icons.dart';
import 'package:vorratskammer/l10n/bi.dart';

void _bilingual(Iterable<Bi> texts) {
  for (final t in texts) {
    expect(t.de.trim(), isNotEmpty);
    expect(t.en.trim(), isNotEmpty);
    expect(t.de, isNot(t.en));
  }
}

void main() {
  test('alle Mitmach-Anleitungen sind da und verlinkt', () {
    expect(handsOnGuides.map((g) => g.id), [
      'knots',
      'fire',
      'water_filter',
      'compass',
      'first_aid',
      'challenges',
      'traps',
    ]);
    for (final g in handsOnGuides) {
      expect(guideIcons.keys, contains(g.icon), reason: g.id);
      _bilingual([g.title, g.subtitle]);
    }
    final linked = {
      ...forestSpots.expand((s) => s.handsOn),
      ...outdoorSpots.expand((s) => s.handsOn),
    };
    // Jede Anleitung ist von einem Platz aus erreichbar.
    expect(linked, containsAll(handsOnGuides.map((g) => g.id)));
  });

  test('Feuerarten: Schritte zweisprachig, Sicherheit genannt', () {
    for (final lay in FireLay.values) {
      expect(lay.steps.length, 5, reason: lay.name);
      _bilingual([lay.title, lay.use, ...lay.steps]);
    }
    expect(fireLaysSafety.de, contains('Waldbrandgefahr'));
    expect(fireLaysSafety.de, contains('Wasser'));
  });

  test('Wasserfilter endet mit Abkochen, nennt Minute und Höhe', () {
    _bilingual(waterFilterSteps);
    final last = waterFilterSteps.last;
    expect(last.de, contains('nicht keimfrei'));
    expect(last.de, contains('1 Minute'));
    expect(last.de, contains('2.000 m'));
    expect(last.en, contains('rolling boil'));
    expect(waterFilterSource.de, contains('WHO'));
  });

  group('Kompass', () {
    test('Winkel normalisieren und Abstand', () {
      expect(normalizeDeg(-90), 270);
      expect(normalizeDeg(725), 5);
      expect(angleDistance(350, 10), 20);
      expect(angleDistance(10, 350), 20);
      expect(angleDistance(90, 270), 180);
      expect(angleDistance(-45, 315), 0);
    });

    test('Himmelsrichtungen', () {
      expect(cardinal(0).de, 'Norden');
      expect(cardinal(359).de, 'Norden');
      expect(cardinal(90).de, 'Osten');
      expect(cardinal(225).de, 'Südwesten');
      expect(cardinal(310).en, 'northwest');
    });

    test('Übungen sind verschieden und nicht Norden', () {
      expect(compassTasks.toSet(), hasLength(compassTasks.length));
      for (final t in compassTasks) {
        expect(angleDistance(t.toDouble(), 0), greaterThan(alignTolerance));
      }
      _bilingual([
        CompassTexts.setBearing(90),
        CompassTexts.turnYourself,
        CompassTexts.walk(90),
        CompassTexts.badge,
        ...CompassTexts.more,
      ]);
    });
  });

  group('Erste Hilfe', () {
    final t0 = DateTime(2026, 12, 6, 12);
    List<DateTime> taps(int n, int ms) => [
      for (var i = 0; i < n; i++) t0.add(Duration(milliseconds: i * ms)),
    ];

    test('Takt aus den Drückern', () {
      expect(cprRate(taps(2, 545)), isNull);
      expect(cprRate(taps(5, 545)), closeTo(110, 0.5));
      expect(cprRate(taps(10, 500)), closeTo(120, 0.01));
      // Nur die letzten sechs zählen.
      final mixed = [
        ...taps(4, 1000),
        ...taps(6, 500).map((d) => d.add(const Duration(seconds: 5))),
      ];
      expect(cprRate(mixed), closeTo(120, 0.01));
      // Lange Pausen ergeben keinen Takt.
      expect(cprRate(taps(3, 3000)), isNull);
    });

    test('Rückmeldung nach ERC: 100 bis 120 pro Minute', () {
      expect(cprFeedback(90), CprFeedback.faster);
      expect(cprFeedback(100), CprFeedback.good);
      expect(cprFeedback(120), CprFeedback.good);
      expect(cprFeedback(130), CprFeedback.slower);
      expect(FirstAidTexts.cprSteps[2].de, contains('5 bis 6 cm'));
      expect(FirstAidTexts.cprSteps[2].de, contains('100 bis 120'));
      expect(FirstAidTexts.cprSteps[1].de, contains('112'));
      expect(
        FirstAidTexts.source.de,
        contains('European Resuscitation Council'),
      );
    });

    test('Texte zweisprachig', () {
      _bilingual([
        FirstAidTexts.intro,
        ...FirstAidTexts.cprSteps,
        ...FirstAidTexts.recoverySteps,
        for (final (_, q, a) in FirstAidTexts.callQuestions) ...[q, a],
      ]);
    });
  });
}
