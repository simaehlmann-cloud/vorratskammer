import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/data/persistence/app_store.dart';
import 'package:vorratskammer/domain/handson/challenges.dart';
import 'package:vorratskammer/domain/handson/trap_principles.dart';
import 'package:vorratskammer/features/common/guide_icons.dart';
import 'package:vorratskammer/l10n/bi.dart';
import 'package:vorratskammer/state/providers.dart';

void _bilingual(Iterable<Bi> texts) {
  for (final t in texts) {
    expect(t.de.trim(), isNotEmpty);
    expect(t.en.trim(), isNotEmpty);
    expect(t.de, isNot(t.en));
  }
}

void main() {
  test('Proben: eindeutige IDs, zweisprachig, Symbole vorhanden', () {
    expect(challenges.map((c) => c.id).toSet(), hasLength(challenges.length));
    expect(challenges.first.id, 'power_weekend');
    for (final c in challenges) {
      expect(guideIcons.keys, contains(c.icon), reason: c.id);
      expect(c.tasks.length, inInclusiveRange(4, 8), reason: c.id);
      expect(
        c.tasks.map((t) => t.id).toSet(),
        hasLength(c.tasks.length),
        reason: c.id,
      );
      _bilingual([c.title, c.intro, c.tip, ...c.tasks.map((t) => t.text)]);
      // Keine Probe verlangt etwas Gefährliches in Innenräumen.
      final cook = c.tasks.where((t) => t.text.de.contains('Campingkocher'));
      for (final t in cook) {
        expect(t.text.de, contains('nie in geschlossenen Räumen'));
      }
    }
  });

  test('Fortschritt und Abzeichen', () {
    final c = challengeById('water_day');
    final done = <String>{};
    expect(c.doneCount(done), 0);
    expect(c.isComplete(done), isFalse);
    for (final t in c.tasks) {
      done.add(c.keyOf(t));
    }
    expect(c.isComplete(done), isTrue);
    // Häkchen anderer Proben zählen nicht mit.
    expect(challengeById('power_weekend').doneCount(done), 0);
  });

  test('unbekannte gespeicherte Häkchen werden verworfen', () {
    expect(knownChallengeKeys(['water_day/drink', 'weg/alt', 'water_day/xx']), {
      'water_day/drink',
    });
  });

  test('Häkchen werden gespeichert und wieder geladen', () {
    const state = PersistedState(challenges: {'water_day/drink', 'a/b'});
    final json = state.toJson();
    expect(json['challenges'], ['a/b', 'water_day/drink']);
    final back = PersistedState.fromJson(json);
    expect(back.challenges, {'a/b', 'water_day/drink'});
    // Leer: Feld fehlt, alte Dateien ohne Feld laden ohne Fehler.
    expect(const PersistedState().toJson().containsKey('challenges'), isFalse);
    expect(
      PersistedState.fromJson({'challenges': 'kaputt'}).challenges,
      isEmpty,
    );
    expect(
      PersistedState.fromJson({
        'challenges': [1, 'x/y', null],
      }).challenges,
      {'x/y'},
    );
    // copyWith behält Sprache und Häkchen.
    final copy = const PersistedState(
      language: 'en',
      challenges: {'x/y'},
    ).copyWith(onboarded: true);
    expect(copy.language, 'en');
    expect(copy.challenges, {'x/y'});
  });

  test('Notifier: abhaken, abwählen, Probe zurücksetzen, speichern', () async {
    final store = InMemoryStore();
    final container = ProviderContainer(
      overrides: [
        appStoreProvider.overrideWithValue(store),
        initialStateProvider.overrideWithValue(
          const PersistedState(challenges: {'go_bag_drill/timer', 'alt/x'}),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(persistenceProvider);
    final n = container.read(challengesProvider.notifier);
    expect(container.read(challengesProvider), {'go_bag_drill/timer'});
    n.toggle('water_day/drink');
    n.toggle('water_day/cook');
    n.toggle('water_day/cook');
    expect(container.read(challengesProvider), {
      'go_bag_drill/timer',
      'water_day/drink',
    });
    n.reset(challengeById('water_day'));
    expect(container.read(challengesProvider), {'go_bag_drill/timer'});
    await Future<void>.delayed(Duration.zero);
    final saved = await store.load();
    expect(saved.challenges, {'go_bag_drill/timer'});
  });

  test('Fallen: nur Prinzip, mit Rechtslage je Art', () {
    for (final p in TrapPrinciple.values) {
      _bilingual([p.title, p.how, p.law]);
    }
    expect(TrapPrinciple.snare.law.de, contains('für alle verboten'));
    expect(TrapTexts.legal.de, contains('§ 292 StGB'));
    expect(TrapTexts.legal.de, contains('Schlingen sind ganz verboten'));
    _bilingual([
      TrapTexts.intro,
      TrapTexts.legal,
      TrapTexts.legalShort,
      ...TrapTexts.better,
    ]);
    // Keine Maße in den Texten: Prinzip, keine Bauanleitung.
    final all = [
      for (final p in TrapPrinciple.values) ...[p.how.de, p.how.en],
    ].join(' ');
    expect(RegExp(r'\d+\s?(cm|mm|m)\b').hasMatch(all), isFalse);
  });
}
