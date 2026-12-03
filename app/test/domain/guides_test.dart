import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/kitchen/kitchen_guide.dart';
import 'package:vorratskammer/domain/kitchen/recipe.dart';
import 'package:vorratskammer/domain/kitchen/recipes.dart';
import 'package:vorratskammer/domain/medicine/medicine_cabinet.dart';
import 'package:vorratskammer/domain/outdoor/outdoor_guide.dart';
import 'package:vorratskammer/features/common/guide_icons.dart';
import 'package:vorratskammer/l10n/bi.dart';

import '../helpers.dart';

/// Alle Texte eines Rezepts, für Prüfungen über beide Sprachen.
Iterable<Bi> _texts(Recipe r) => [
  r.title,
  r.summary,
  r.portionLabel,
  r.keeps,
  ...r.steps,
  for (final l in r.lines) l.text,
  ?r.history,
  ?r.note,
];

void main() {
  group('Rezepte', () {
    test('IDs eindeutig, beide Arten vorhanden', () {
      expect(recipes.map((r) => r.id).toSet(), hasLength(recipes.length));
      expect(recipes.where((r) => r.kind == RecipeKind.preserve), isNotEmpty);
      expect(recipes.where((r) => r.kind == RecipeKind.bar), isNotEmpty);
    });

    test('jeder Text ist auf Deutsch und Englisch da und verschieden', () {
      for (final r in recipes) {
        for (final t in _texts(r)) {
          expect(t.de.trim(), isNotEmpty, reason: r.id);
          expect(t.en.trim(), isNotEmpty, reason: r.id);
        }
        expect(r.title.en, isNot(r.title.de), reason: r.id);
        expect(r.steps, isNotEmpty, reason: r.id);
      }
    });

    test('Kalorien werden aus den Zutaten gerechnet', () {
      final pears = recipeById('pears');
      // 1000 g Birnen à 55 + 150 g Zucker à 400 + 30 ml Zitronensaft à 25.
      expect(pears.kcalTotal, closeTo(550 + 600 + 7.5, 0.01));
      expect(pears.kcalPerPortion, closeTo(1157.5 / 4, 0.01));
      final hardtack = recipeById('hardtack');
      expect(hardtack.kcalPerPortion, closeTo(170, 0.01));
      for (final r in recipes) {
        expect(r.kcalPerPortion, inInclusiveRange(50, 600), reason: r.id);
      }
    });

    test('Sicherheit: Einkochrezepte sind sauer genug fürs Wasserbad', () {
      for (final r in recipes.where((r) => r.kind == RecipeKind.preserve)) {
        expect(r.canning, isNotNull, reason: r.id);
        expect(r.acidEnoughForWaterBath, isTrue, reason: r.id);
        expect(r.canning!.celsius, inInclusiveRange(80, 100), reason: r.id);
      }
      // Gegenprobe: Gurken ohne Essig wären nicht sicher.
      const unsafe = Recipe(
        id: 'x',
        kind: RecipeKind.preserve,
        title: Bi('', ''),
        summary: Bi('', ''),
        energy: {},
        portions: 1,
        portionLabel: Bi('', ''),
        lines: [RecipeLine(Ingredient.cucumbers, 1000, Bi('', ''))],
        steps: [],
        keeps: Bi('', ''),
      );
      expect(unsafe.acidEnoughForWaterBath, isFalse);
    });

    test('Rezepte mit Honig warnen vor Honig für Babys', () {
      for (final r in recipes) {
        if (r.lines.any((l) => l.ingredient == Ingredient.honey)) {
          expect(r.note?.de, contains('Babys'), reason: r.id);
        }
      }
    });

    test('es gibt Riegel ohne Strom, mit Gaskocher und mit Backofen', () {
      final bars = recipes.where((r) => r.kind == RecipeKind.bar);
      expect(
        bars.where((r) => r.energy.contains(CookingEnergy.none)),
        isNotEmpty,
      );
      expect(
        bars.where((r) => r.energy.contains(CookingEnergy.camping)),
        isNotEmpty,
      );
      expect(
        bars.where((r) => r.energy.contains(CookingEnergy.oven)),
        isNotEmpty,
      );
    });

    test('Wasserbad-Schritt nennt °C und auf Englisch auch °F', () {
      final step = waterBathStep(const Canning(celsius: 90, minutes: 30));
      expect(step.de, contains('90 °C'));
      expect(step.de, contains('30'));
      expect(step.en, contains('194 °F'));
    });
  });

  group('Ratgeber Küche', () {
    test('Botulismus-Abschnitt nennt die wichtigsten Punkte', () {
      final de = kitchenSafety.paragraphs.map((p) => p.de).join(' ');
      expect(de, contains('121 °C'));
      expect(de, contains('zweimal'));
      expect(de, contains('nicht probieren'));
      expect(de, contains('112'));
      expect(kitchenSafety.source!.de, contains('BfR'));
      for (final s in [kitchenSafety, kitchenBasics, kitchenHistory]) {
        for (final p in s.paragraphs) {
          expect(p.en, isNot(p.de));
        }
      }
    });
  });

  group('Hausapotheke', () {
    test('IDs eindeutig, jedes Fach belegt, Symbole bekannt', () {
      expect(
        cabinetItems.map((i) => i.id).toSet(),
        hasLength(cabinetItems.length),
      );
      for (final shelf in CabinetShelf.values) {
        expect(cabinetItems.where((i) => i.shelf == shelf), isNotEmpty);
      }
      for (final i in cabinetItems) {
        expect(guideIcons.keys, contains(i.icon), reason: i.id);
      }
    });

    test('keine Heilversprechen, keine Dosierungen', () {
      final forbidden = RegExp(
        r'\b(heilt|heilen|garantiert|cures?|heals?|guaranteed|\d+\s?mg)\b',
        caseSensitive: false,
      );
      for (final i in cabinetItems) {
        for (final t in [i.name, i.what, i.tip]) {
          expect(forbidden.hasMatch(t.de), isFalse, reason: '${i.id}: ${t.de}');
          expect(forbidden.hasMatch(t.en), isFalse, reason: '${i.id}: ${t.en}');
        }
      }
      expect(cabinetDisclaimer.de, contains('Apotheke'));
      expect(cabinetDisclaimer.en, contains('pharmac'));
    });
  });

  group('Verknüpfte Katalogartikel', () {
    final catalog = loadTestAppData().catalog;

    test('Hausapotheke und Draußen zeigen nur existierende Artikel', () {
      for (final i in cabinetItems) {
        if (i.catalogId case final id?) {
          expect(catalog[id], isNotNull, reason: i.id);
        }
      }
      for (final spot in outdoorSpots) {
        expect(guideIcons.keys, contains(spot.icon), reason: spot.id);
        for (final id in spot.catalogIds) {
          expect(catalog[id], isNotNull, reason: '${spot.id}: $id');
        }
      }
    });

    test('Grill und Aggregat bringen ihre Sicherheitshinweise mit', () {
      for (final id in ['gas_grill', 'generator']) {
        expect(catalog[id]!.note, contains('Freien'), reason: id);
      }
    });
  });
}
