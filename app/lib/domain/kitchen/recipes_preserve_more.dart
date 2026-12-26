import '../../l10n/bi.dart';
import 'recipe.dart';
import 'recipes.dart';

// Weitere Wege, Gemüse und Obst haltbar zu machen: Fermentieren, Dörren
// und süß-sauer Einlegen. Eigene Rezepte der App nach klassischen
// Haushaltsverfahren; Kalorien rechnet die App aus den Zutaten.

const preserveMoreRecipes = <Recipe>[
  Recipe(
    id: 'sauerkraut',
    kind: RecipeKind.preserve,
    method: PreserveMethod.ferment,
    title: Bi('Sauerkraut im Glas', 'Sauerkraut in jars'),
    summary: Bi(
      'Weißkohl und Salz, sonst nichts. Die Milchsäurebakterien erledigen '
          'den Rest, ganz ohne Strom.',
      'White cabbage and salt, nothing else. Lactic acid bacteria do the '
          'rest, with no power at all.',
    ),
    energy: {CookingEnergy.none},
    portions: 4,
    portionLabel: Bi('Glas (500 ml)', 'jar (500 ml)'),
    lines: [
      RecipeLine(
        Ingredient.cabbage,
        2000,
        Bi(
          '2 kg Weißkohl (ohne Strunk und äußere Blätter gewogen)',
          '2 kg (4.4 lb) white cabbage (weighed without core and outer '
              'leaves)',
        ),
      ),
      RecipeLine(
        Ingredient.salt,
        40,
        Bi(
          '40 g Salz ohne Jod und Fluor (2 % vom Kohl)',
          '40 g (1.4 oz) non-iodized salt (2 % of the cabbage)',
        ),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          'nach Wunsch 1 TL Kümmel und einige Wacholderbeeren',
          '1 tsp caraway seeds and a few juniper berries, optional',
        ),
      ),
    ],
    steps: [
      Bi(
        'Gläser und Hände gründlich säubern. Zwei schöne äußere Kohlblätter '
            'beiseitelegen.',
        'Clean the jars and your hands thoroughly. Set aside two nice outer '
            'cabbage leaves.',
      ),
      Bi(
        'Kohl vierteln, den Strunk herausschneiden und in feine Streifen '
            'hobeln. Abwiegen und 2 % Salz abmessen: auf 1 kg Kohl 20 g.',
        'Quarter the cabbage, cut out the core and slice it finely. Weigh it '
            'and measure 2 % salt: 20 g per kilogram of cabbage.',
      ),
      Bi(
        'Kohl mit Salz und Gewürzen in einer großen Schüssel 5 bis 10 '
            'Minuten kräftig kneten, bis reichlich Saft austritt.',
        'Knead the cabbage with the salt and spices in a large bowl for 5 to '
            '10 minutes until plenty of juice comes out.',
      ),
      Bi(
        'Portionsweise fest in die Gläser stopfen, bis der Saft über dem '
            'Kohl steht. Oben 3 cm frei lassen. Ein Kohlblatt obenauf legen '
            'und mit einem kleinen Gewicht (z. B. einem sauberen Stein im '
            'Beutel oder einem kleinen Glas) unter die Lake drücken.',
        'Pack it tightly into the jars bit by bit until the juice covers '
            'the cabbage. Leave 3 cm (1¼ in) at the top. Put a cabbage leaf '
            'on top and press it under the brine with a small weight (such as '
            'a clean stone in a bag or a small jar).',
      ),
      Bi(
        'Gläser nur locker verschließen (Gärgase müssen entweichen) und auf '
            'einen Teller stellen. 3 bis 5 Tage bei 18 bis 22 °C gären '
            'lassen, dann 2 bis 4 Wochen kühler (um 15 °C).',
        'Close the jars only loosely (fermentation gases must escape) and '
            'stand them on a plate. Ferment at 18 to 22 °C (64 to 72 °F) for '
            '3 to 5 days, then 2 to 4 weeks somewhere cooler (around 15 °C, '
            '59 °F).',
      ),
      Bi(
        'Täglich prüfen, dass der Kohl unter der Lake bleibt, sonst etwas '
            'Salzwasser (2 %) nachgießen. Weißer Belag auf der Lake '
            '(Kahmhefe) ist harmlos und wird abgeschöpft. Riecht es faulig '
            'oder wächst farbiger, pelziger Schimmel, alles wegwerfen.',
        'Check daily that the cabbage stays under the brine, otherwise top '
            'up with a little salt water (2 %). A white film on the brine '
            '(kahm yeast) is harmless and can be skimmed off. If it smells '
            'rotten or colored, fuzzy mold grows, throw it all away.',
      ),
    ],
    keeps: Bi(
      'Fertig vergoren, fest verschlossen und kühl gelagert (Keller oder '
          'Kühlschrank) mehrere Monate. Ohne Kühlung gärt es langsam weiter '
          'und wird saurer.',
      'Once fermented, closed tightly and stored cool (cellar or fridge), it '
          'keeps for several months. Without cooling it slowly keeps '
          'fermenting and gets more sour.',
    ),
    history: Bi(
      'Gesäuertes Kraut ist seit Jahrhunderten Wintervorrat in Mittel- und '
          'Osteuropa. Auf Schiffen half es gegen Skorbut: James Cook nahm '
          'auf seinen Reisen im 18. Jahrhundert fässerweise Sauerkraut mit, '
          'weil es auch nach Monaten noch Vitamin C enthält.',
      'Soured cabbage has been a winter staple in Central and Eastern '
          'Europe for centuries. At sea it helped against scurvy: on his '
          '18th-century voyages James Cook took barrels of sauerkraut along, '
          'because it still contains vitamin C after months.',
    ),
  ),
  Recipe(
    id: 'dried_apples',
    kind: RecipeKind.preserve,
    method: PreserveMethod.dry,
    title: Bi('Getrocknete Apfelringe', 'Dried apple rings'),
    summary: Bi(
      'Süßer Snack ohne Zucker, leicht und platzsparend. Im Backofen oder '
          'an der Schnur in warmer Luft.',
      'A sweet snack with no added sugar, light and compact. In the oven or '
          'on a string in warm air.',
    ),
    energy: {CookingEnergy.oven, CookingEnergy.none},
    portions: 6,
    portionLabel: Bi('Handvoll (ca. 25 g)', 'handful (about 25 g)'),
    lines: [
      RecipeLine(
        Ingredient.apples,
        1000,
        Bi(
          '1 kg säuerliche Äpfel (ergibt etwa 150 g Ringe)',
          '1 kg (2.2 lb) tart apples (makes about 150 g of rings)',
        ),
      ),
      RecipeLine(
        Ingredient.lemonJuice,
        50,
        Bi(
          'Saft einer Zitrone in 1 l Wasser',
          'juice of one lemon in 1 l (1 qt) of water',
        ),
      ),
    ],
    steps: [
      Bi(
        'Äpfel waschen, das Kerngehäuse ausstechen und in 3 bis 5 mm dünne '
            'Ringe schneiden. Schälen ist nicht nötig.',
        'Wash the apples, core them and cut them into rings 3 to 5 mm '
            '(⅛ to ¼ in) thick. No need to peel.',
      ),
      Bi(
        'Ringe kurz ins Zitronenwasser legen, damit sie hell bleiben, dann '
            'gut abtropfen lassen.',
        'Dip the rings briefly in the lemon water so they stay light, then '
            'drain them well.',
      ),
      Bi(
        'Im Backofen: nebeneinander auf Gitter oder Backpapier legen, bei '
            '50 bis 60 °C Umluft 6 bis 8 Stunden trocknen. Einen Kochlöffel '
            'in die Tür klemmen, damit die Feuchtigkeit entweicht.',
        'In the oven: lay them side by side on racks or parchment paper and dry '
            'at 50 to 60 °C (120 to 140 °F) with the fan on for 6 to 8 hours. '
            'Wedge a wooden spoon in the door so the moisture can escape.',
      ),
      Bi(
        'Ohne Strom: Ringe auf eine saubere Schnur fädeln und mit Abstand an '
            'einem warmen, luftigen, trockenen Ort aufhängen, z. B. über dem '
            'Ofen. Das dauert einige Tage.',
        'Without power: thread the rings onto a clean string with gaps '
            'between them and hang them in a warm, airy, dry place, for '
            'example above the stove. This takes a few days.',
      ),
      Bi(
        'Fertig sind sie, wenn sie sich ledrig anfühlen und beim Biegen kein '
            'Saft mehr austritt. Vor dem Verpacken ganz auskühlen lassen.',
        'They are done when they feel leathery and no juice comes out when '
            'you bend them. Let them cool completely before packing.',
      ),
    ],
    keeps: Bi(
      'Luftdicht in Gläsern oder Dosen, trocken und dunkel gelagert 6 bis 12 '
          'Monate. Ab und zu nachsehen: Bildet sich Feuchtigkeit oder '
          'Schimmel, wegwerfen.',
      'Airtight in jars or tins, stored dry and dark, 6 to 12 months. Check '
          'now and then: if moisture or mold appears, throw them out.',
    ),
    history: Bi(
      'Dörrobst ist eine der ältesten Vorratsformen überhaupt. Früher hingen '
          'Apfelringe an Schnüren über dem Küchenherd oder trockneten auf '
          'Horden im Backofen, wenn nach dem Brotbacken die Restwärme blieb.',
      'Dried fruit is one of the oldest ways of keeping food. Apple rings '
          'used to hang on strings above the kitchen stove or dry on racks in '
          'the bread oven, using the leftover heat after baking.',
    ),
  ),
  Recipe(
    id: 'pickled_beets',
    kind: RecipeKind.preserve,
    title: Bi('Rote Bete süß-sauer', 'Sweet and sour beets'),
    summary: Bi(
      'Klassische Beilage zu Kartoffeln und Brot, kräftig im Geschmack und '
          'schön rot.',
      'A classic side dish for potatoes and bread, full of flavor and a '
          'deep red.',
    ),
    energy: {CookingEnergy.stove},
    portions: 4,
    portionLabel: Bi('Glas (500 ml)', 'jar (500 ml)'),
    canning: Canning(celsius: 90, minutes: 30),
    lines: [
      RecipeLine(
        Ingredient.beets,
        1000,
        Bi(
          '1 kg Rote Bete (gekocht und geschält gewogen)',
          '1 kg (2.2 lb) beets (weighed cooked and peeled)',
        ),
      ),
      RecipeLine(
        Ingredient.vinegar,
        350,
        Bi(
          '350 ml Branntweinessig (5 % Säure)',
          '350 ml (1½ cups) distilled white vinegar (5 % acidity)',
        ),
      ),
      RecipeLine(
        Ingredient.water,
        150,
        Bi('150 ml Wasser', '150 ml (⅔ cup) water'),
      ),
      RecipeLine(
        Ingredient.sugar,
        100,
        Bi('100 g Zucker', '100 g (3.5 oz) sugar'),
      ),
      RecipeLine(Ingredient.salt, 10, Bi('2 TL Salz', '2 tsp salt')),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          '1 Zwiebel in Ringen, 1 TL Senfkörner, 2 Lorbeerblätter, 4 Nelken',
          '1 onion in rings, 1 tsp mustard seeds, 2 bay leaves, 4 cloves',
        ),
      ),
    ],
    steps: [
      jarsPrepStep,
      Bi(
        'Rote Bete mit Schale in Wasser 40 bis 60 Minuten weich kochen, kalt '
            'abschrecken und die Haut abziehen (Handschuhe schützen vor roten '
            'Fingern). In Scheiben oder Würfel schneiden.',
        'Boil the beets in their skins for 40 to 60 minutes until tender, '
            'rinse under cold water and slip off the skins (gloves keep your '
            'fingers from turning red). Cut into slices or cubes.',
      ),
      Bi(
        'Essig, Wasser, Zucker, Salz und Gewürze aufkochen. Die Essigmenge '
            'nicht verringern: Sie macht das Gemüse sauer genug fürs '
            'Wasserbad.',
        'Bring the vinegar, water, sugar, salt and spices to a boil. Do not '
            'reduce the amount of vinegar: it makes the vegetables acidic '
            'enough for a water bath.',
      ),
      Bi(
        'Rote Bete mit den Zwiebelringen in die Gläser schichten und mit dem '
            'heißen Sud bedecken. Oben 2 cm frei lassen.',
        'Layer the beets and onion rings in the jars and cover them with the '
            'hot brine. Leave 2 cm (¾ in) at the top.',
      ),
      jarsCloseStep,
    ],
    keeps: keepsJar,
    history: Bi(
      'Rote Bete war lange ein typisches Wintergemüse: Sie hält sich im '
          'Keller in Sand eingeschlagen, und sauer eingelegt stand sie in '
          'vielen Haushalten das ganze Jahr auf dem Tisch.',
      'Beets were long a typical winter vegetable: they keep in the cellar '
          'packed in sand, and pickled they were on the table all year in '
          'many households.',
    ),
  ),
];
