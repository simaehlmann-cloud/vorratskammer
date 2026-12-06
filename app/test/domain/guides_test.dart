import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/domain/kitchen/kitchen_areas.dart';
import 'package:vorratskammer/domain/kitchen/kitchen_guide.dart';
import 'package:vorratskammer/domain/kitchen/recipe.dart';
import 'package:vorratskammer/domain/kitchen/recipes.dart';
import 'package:vorratskammer/domain/medicine/medicine_cabinet.dart';
import 'package:vorratskammer/domain/outdoor/outdoor_guide.dart';
import 'package:vorratskammer/domain/outdoor/car_guide.dart';
import 'package:vorratskammer/domain/outdoor/forest_guide.dart';
import 'package:vorratskammer/features/common/guide_icons.dart';
import 'package:vorratskammer/features/scene/scene_layouts.dart';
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
      final waterBath = recipes.where(
        (r) =>
            r.kind == RecipeKind.preserve &&
            r.method == PreserveMethod.waterBath,
      );
      expect(waterBath.length, greaterThanOrEqualTo(5));
      for (final r in waterBath) {
        expect(r.canning, isNotNull, reason: r.id);
        expect(r.acidEnoughForWaterBath, isTrue, reason: r.id);
        expect(r.canning!.celsius, inInclusiveRange(80, 100), reason: r.id);
      }
      // Nur Wasserbad-Rezepte haben eine Einkochzeit, und nur Haltbares
      // hat überhaupt eine.
      for (final r in recipes) {
        if (r.canning != null) {
          expect(r.kind, RecipeKind.preserve, reason: r.id);
          expect(r.method, PreserveMethod.waterBath, reason: r.id);
        }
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

    test('Fermentieren: 1,5 bis 2,5 % Salz, kein Erhitzen, Lake-Hinweis', () {
      final ferments = recipes.where((r) => r.method == PreserveMethod.ferment);
      expect(ferments, isNotEmpty);
      for (final r in ferments) {
        expect(r.saltPercentOfVegetables, inInclusiveRange(1.5, 2.5));
        expect(r.energy, {CookingEnergy.none}, reason: r.id);
        final de = r.steps.map((s) => s.de).join(' ');
        expect(de, contains('unter der Lake'), reason: r.id);
        expect(de, contains('Schimmel'), reason: r.id);
      }
    });

    test('alle Bereiche haben Rezepte, Feuer-Rezepte warnen', () {
      for (final kind in RecipeKind.values) {
        expect(
          recipes.where((r) => r.kind == kind),
          isNotEmpty,
          reason: '$kind',
        );
      }
      for (final r in recipes.where((r) => r.kind == RecipeKind.campfire)) {
        expect(r.energy, contains(CookingEnergy.fire), reason: r.id);
        expect(r.note?.de, contains('Waldbrand'), reason: r.id);
        expect(r.note?.en, contains('burn ban'), reason: r.id);
      }
      // Feuer-Rezepte sind nach Kochgeschirr sortiert, jedes kommt vor.
      final fire = recipes.where((r) => r.kind == RecipeKind.campfire);
      for (final r in fire) {
        expect(r.vessel, isNotNull, reason: r.id);
      }
      for (final v in Vessel.values) {
        expect(
          fire.where((r) => r.vessel == v).length,
          greaterThanOrEqualTo(3),
        );
      }
      // Nur Feuer-Rezepte haben ein Kochgeschirr.
      for (final r in recipes.where((r) => r.kind != RecipeKind.campfire)) {
        expect(r.vessel, isNull, reason: r.id);
        expect(r.dutchOven, isNull, reason: r.id);
      }
      // Campingkocher drinnen: Hinweis auf Kohlenmonoxid.
      expect(recipeById('lentil_stew').note!.de, contains('Kohlenmonoxid'));
      expect(recipeById('haybox_rice').note!.de, contains('Bacillus cereus'));
    });

    test('neue Rezepte: Kalorien plausibel gerechnet', () {
      // 2 kg Kohl à 25 kcal auf 4 Gläser.
      expect(recipeById('sauerkraut').kcalPerPortion, closeTo(125, 0.01));
      // 500 g Mehl, 7 g Hefe, 5 g Zucker, 30 g Öl auf 10 Stockbrote.
      expect(
        recipeById('stick_bread').kcalPerPortion,
        closeTo((1700 + 22.4 + 20 + 264) / 10, 0.01),
      );
    });

    test('mehr Rezepte: Dutch Oven, Kessel, Vorrat', () {
      expect(recipes.length, greaterThanOrEqualTo(28));
      // 500 g Erbsen à 340, 500 g Kartoffeln à 77, 200 g Möhren à 36,
      // 100 g Zwiebel à 40, 20 g Öl à 880 auf 6 Teller.
      expect(
        recipeById('kettle_pea_soup').kcalPerPortion,
        closeTo((1700 + 385 + 72 + 40 + 176) / 6, 0.01),
      );
      // Trockenrezepte ohne Wasserbad, Suppe im Glas mit Kohlenmonoxid-Hinweis.
      expect(recipeById('fruit_leather').method, PreserveMethod.dry);
      expect(recipeById('fruit_leather').canning, isNull);
      expect(recipeById('soup_in_jar').note!.de, contains('Kohlenmonoxid'));
      expect(recipeById('crispbread').kind, RecipeKind.bar);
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
      for (final s in [
        kitchenSafety,
        kitchenBasics,
        kitchenHistory,
        kitchenFerment,
        kitchenNoPower,
      ]) {
        for (final p in s.paragraphs) {
          expect(p.en, isNot(p.de));
        }
      }
    });
  });

  group('Küchenbereiche und Ratgeber draußen', () {
    test('jeder Küchenbereich hat Symbol und Inhalt', () {
      for (final area in KitchenArea.values) {
        expect(guideIcons.keys, contains(area.icon), reason: area.name);
        expect(
          area.recipeKind != null || area.sections.isNotEmpty,
          isTrue,
          reason: area.name,
        );
        expect(area.title.en, isNot(area.title.de));
      }
      // Jede Rezeptart hat einen Ort: Küche oder Feuerstelle.
      final places = {
        for (final a in KitchenArea.values) ?a.recipeKind,
        for (final s in outdoorSpots) ?s.recipeKind,
      };
      expect(places, containsAll(RecipeKind.values));
    });

    test('Holz und Feuer: Kernaussagen stehen drin, beide Sprachen', () {
      final spots = {for (final s in outdoorSpots) s.id: s};
      expect(spots['fire']!.recipeKind, RecipeKind.campfire);
      String de(List<GuideSection> l) =>
          l.expand((s) => s.paragraphs).map((p) => p.de).join(' ');
      final wood = de(spots['woodpile']!.sections);
      expect(wood, contains('20 %'));
      expect(wood, contains('25 %'));
      expect(wood, contains('quer zur Faser'));
      expect(wood, contains('10 cm'));
      final fire = de(spots['fire']!.sections);
      expect(fire, contains('100 m'));
      expect(fire, contains('Spiritus'));
      expect(fire, contains('Kohlenmonoxid'));
      expect(fire, contains('Briketts'));
      for (final spot in outdoorSpots) {
        for (final section in spot.sections) {
          for (final p in section.paragraphs) {
            expect(p.de.trim(), isNotEmpty, reason: section.id);
            expect(p.en, isNot(p.de), reason: section.id);
          }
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

  group('Auto und Wald', () {
    test('IDs eindeutig, Symbole bekannt, jeder Platz im Bild', () {
      for (final (spots, rects) in [
        (carSpots, carSpotRects),
        (forestSpots, forestSpotRects),
      ]) {
        expect(spots.map((s) => s.id).toSet(), hasLength(spots.length));
        for (final spot in spots) {
          expect(guideIcons.keys, contains(spot.icon), reason: spot.id);
          expect(rects.keys, contains(spot.id), reason: spot.id);
          for (final t in [spot.title, ...spot.text]) {
            expect(t.de.trim(), isNotEmpty, reason: spot.id);
            expect(t.en.trim(), isNotEmpty, reason: spot.id);
          }
          for (final section in spot.sections) {
            for (final p in section.paragraphs) {
              expect(p.en, isNot(p.de), reason: section.id);
            }
          }
        }
        for (final r in rects.values) {
          expect(r.left, greaterThanOrEqualTo(0));
          expect(r.top, greaterThanOrEqualTo(0));
          expect(r.right, lessThanOrEqualTo(1));
          expect(r.bottom, lessThanOrEqualTo(1));
        }
      }
      expect(outdoorSpotRects.keys, contains('car'));
      expect(carSpotRects.keys, contains('drive'));
      expect(forestSpotRects.keys, contains('car'));
    });

    test('Rechtliche Kernaussagen für Deutschland stehen drin', () {
      String de(List<OutdoorSpot> l) => [
        for (final s in l) ...[
          ...s.text.map((t) => t.de),
          for (final sec in s.sections) ...sec.paragraphs.map((p) => p.de),
        ],
      ].join(' ');
      final car = de(carSpots);
      expect(car, contains('240 Liter'));
      expect(car, contains('20 Liter Benzin'));
      expect(car, contains('UN-'));
      expect(car, contains('Kohlenmonoxid'));
      expect(car, contains('DIN 13164'));
      expect(car, contains('blankes Metallteil'));
      final forest = de(forestSpots);
      expect(forest, contains('Wilderei'));
      expect(forest, contains('§ 42a'));
      expect(forest, contains('100 m'));
      expect(forest, contains('112'));
      expect(forest, contains('abkochen'));
    });
  });
}
