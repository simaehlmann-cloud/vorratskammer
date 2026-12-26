import '../../l10n/bi.dart';
import 'recipe.dart';
import 'recipes_campfire.dart';
import 'recipes_campfire_more.dart';
import 'recipes_pantry.dart';
import 'recipes_preserve_more.dart';
import 'recipes_storage.dart';

// Alle Rezepte sind für die App selbst geschrieben. Es sind klassische
// Haushaltsverfahren (Einkochen, Mus, Essiggurken, Haferriegel,
// Schiffszwieback), keine Kopien fremder Rezepte. Kalorien rechnet die App
// aus den Zutaten (siehe Ingredient), sie sind Richtwerte.

const jarsPrepStep = Bi(
  'Gläser, Deckel und Gummiringe heiß ausspülen. Gläser ohne Risse und '
      'Ränder ohne Macken verwenden.',
  'Rinse jars, lids and rubber rings with hot water. Only use jars without '
      'cracks and rims without chips.',
);

const jarsCloseStep = Bi(
  'Glasränder mit einem sauberen Tuch abwischen, Gummiring und Deckel '
      'auflegen und mit Klammern verschließen.',
  'Wipe the rims with a clean cloth, put on the rubber ring and lid and '
      'close with clips.',
);

/// Wasserbad-Schritt mit Temperatur (für Englisch auch in °F) und Dauer.
Bi waterBathStep(Canning c) => Bi(
  'Gläser in den Einkochtopf stellen, Wasser bis etwa drei Viertel der '
      'Glashöhe einfüllen. Auf ${c.celsius} °C erhitzen und ${c.minutes} '
      'Minuten halten (Thermometer oder Einkochautomat).',
  'Place the jars in the canning pot and add water to about three quarters '
      'of their height. Heat to ${c.celsius} °C '
      '(${(c.celsius * 9 / 5 + 32).round()} °F) and hold for ${c.minutes} '
      'minutes (use a thermometer or an automatic canner).',
);

const jarsCheckStep = Bi(
  'Gläser im Wasser etwas abkühlen lassen, herausnehmen und bei '
      'Raumtemperatur auskühlen lassen. Erst dann die Klammern abnehmen: '
      'Der Deckel muss fest sitzen. Gläser, deren Deckel sich löst, in den '
      'Kühlschrank stellen und in wenigen Tagen aufbrauchen.',
  'Let the jars cool a little in the water, take them out and let them cool '
      'at room temperature. Only then remove the clips: the lid must be '
      'tight. Put any jar whose lid comes off in the fridge and use it up '
      'within a few days.',
);

const keepsJar = Bi(
  'Kühl und dunkel gelagert am besten innerhalb eines Jahres aufbrauchen. '
      'Geöffnet in den Kühlschrank.',
  'Stored cool and dark, best used within a year. Keep in the fridge once '
      'opened.',
);

const _honeyNote = Bi(
  'Honig ist nichts für Babys unter einem Jahr, weil er Sporen von '
      'Botulismus-Bakterien enthalten kann. Für sie Sirup nehmen.',
  'Honey is not for babies under one year old because it can contain '
      'spores of botulism bacteria. Use syrup for them.',
);

const _classicRecipes = <Recipe>[
  // ---------------------------------------------------------------- Einkochen
  Recipe(
    id: 'pears',
    kind: RecipeKind.preserve,
    title: Bi('Eingekochte Birnen', 'Canned pears'),
    summary: Bi(
      'Birnenhälften in leichtem Zuckersirup, wie aus Omas Keller.',
      'Pear halves in light syrup, just like from grandma’s cellar.',
    ),
    energy: {CookingEnergy.stove},
    portions: 4,
    portionLabel: Bi('Glas (500 ml)', 'jar (500 ml)'),
    canning: Canning(celsius: 90, minutes: 30),
    lines: [
      RecipeLine(
        Ingredient.pears,
        1000,
        Bi(
          '1 kg feste Birnen (geschält, entkernt gewogen)',
          '1 kg (2.2 lb) firm pears (weighed peeled and cored)',
        ),
      ),
      RecipeLine(
        Ingredient.sugar,
        150,
        Bi('150 g Zucker', '150 g (5.3 oz) sugar'),
      ),
      RecipeLine(
        Ingredient.water,
        500,
        Bi('500 ml Wasser', '500 ml (2 cups) water'),
      ),
      RecipeLine(
        Ingredient.lemonJuice,
        30,
        Bi('2 EL Zitronensaft', '2 tbsp lemon juice'),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi('nach Wunsch 1 Zimtstange', '1 cinnamon stick, optional'),
      ),
    ],
    steps: [
      jarsPrepStep,
      Bi(
        'Birnen schälen, halbieren oder vierteln, Kerngehäuse entfernen. In '
            'Wasser mit einem Schuss Zitronensaft legen, damit sie hell '
            'bleiben.',
        'Peel the pears, halve or quarter them and remove the cores. Put '
            'them in water with a splash of lemon juice so they stay light.',
      ),
      Bi(
        'Wasser, Zucker, Zitronensaft und Zimt aufkochen, bis sich der Zucker '
            'gelöst hat.',
        'Bring water, sugar, lemon juice and cinnamon to a boil until the '
            'sugar has dissolved.',
      ),
      Bi(
        'Birnen dicht in die Gläser schichten und mit dem heißen Sirup '
            'übergießen, bis sie bedeckt sind. Oben 2 cm frei lassen.',
        'Pack the pears tightly into the jars and pour the hot syrup over '
            'them until covered. Leave 2 cm (¾ in) at the top.',
      ),
      jarsCloseStep,
      // Wasserbad und Kontrolle ergänzt der Bildschirm aus [canning].
    ],
    keeps: keepsJar,
    history: Bi(
      'Bevor fast jeder Haushalt eine Tiefkühltruhe hatte, war das '
          'Einkochen die wichtigste Art, die Obsternte über den Winter zu '
          'bringen. Birnen aus dem Garten oder von der Streuobstwiese kamen '
          'im Spätsommer ins Glas und standen dann in langen Reihen im '
          'Keller.',
      'Before almost every household had a freezer, canning was the main '
          'way to get the fruit harvest through the winter. Pears from the '
          'garden or the orchard went into jars in late summer and stood in '
          'long rows in the cellar.',
    ),
  ),
  Recipe(
    id: 'applesauce',
    kind: RecipeKind.preserve,
    title: Bi('Apfelmus im Glas', 'Applesauce in jars'),
    summary: Bi(
      'Passt zu Pfannkuchen, Grießbrei und Kartoffelpuffern und schmeckt '
          'auch kalt.',
      'Goes with pancakes, porridge and potato fritters, and tastes good '
          'cold too.',
    ),
    energy: {CookingEnergy.stove},
    portions: 5,
    portionLabel: Bi('Glas (250 ml)', 'jar (250 ml)'),
    canning: Canning(celsius: 90, minutes: 30),
    lines: [
      RecipeLine(
        Ingredient.apples,
        1500,
        Bi(
          '1,5 kg Äpfel (geschält, entkernt gewogen)',
          '1.5 kg (3.3 lb) apples (weighed peeled and cored)',
        ),
      ),
      RecipeLine(
        Ingredient.water,
        150,
        Bi('150 ml Wasser', '150 ml (⅔ cup) water'),
      ),
      RecipeLine(
        Ingredient.sugar,
        50,
        Bi(
          '50 g Zucker, je nach Säure der Äpfel',
          '50 g (1.8 oz) sugar, to taste',
        ),
      ),
      RecipeLine(
        Ingredient.lemonJuice,
        30,
        Bi('2 EL Zitronensaft', '2 tbsp lemon juice'),
      ),
    ],
    steps: [
      jarsPrepStep,
      Bi(
        'Äpfel schälen, entkernen und in Stücke schneiden.',
        'Peel and core the apples and cut them into pieces.',
      ),
      Bi(
        'Mit Wasser, Zucker und Zitronensaft zugedeckt etwa 15 Minuten '
            'weich kochen, dabei umrühren. Mit dem Stampfer oder Pürierstab '
            'zu Mus verarbeiten.',
        'Cook with the water, sugar and lemon juice, covered, for about 15 '
            'minutes until soft, stirring now and then. Mash or blend.',
      ),
      Bi(
        'Das heiße Mus bis 2 cm unter den Rand in die Gläser füllen.',
        'Fill the hot sauce into the jars, leaving 2 cm (¾ in) at the top.',
      ),
      jarsCloseStep,
    ],
    keeps: keepsJar,
  ),
  Recipe(
    id: 'plum_butter',
    kind: RecipeKind.preserve,
    title: Bi('Zwetschgenmus aus dem Ofen', 'Oven-baked plum butter'),
    summary: Bi(
      'Dick eingekochtes Mus mit wenig Zucker. Der Ofen nimmt einem das '
          'stundenlange Rühren ab.',
      'Thick, slow-cooked plum spread with little sugar. The oven saves '
          'you hours of stirring.',
    ),
    energy: {CookingEnergy.oven, CookingEnergy.stove},
    portions: 5,
    portionLabel: Bi('Glas (250 ml)', 'jar (250 ml)'),
    canning: Canning(celsius: 90, minutes: 30),
    lines: [
      RecipeLine(
        Ingredient.plums,
        2000,
        Bi(
          '2 kg reife Zwetschgen, entsteint',
          '2 kg (4.4 lb) ripe plums, pitted',
        ),
      ),
      RecipeLine(
        Ingredient.sugar,
        200,
        Bi('200 g Zucker', '200 g (7 oz) sugar'),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          '1 TL Zimt, nach Wunsch 2 Nelken',
          '1 tsp cinnamon, 2 cloves if you like',
        ),
      ),
    ],
    steps: [
      Bi(
        'Zwetschgen halbieren, entsteinen und mit Zucker und Gewürzen in '
            'einem Bräter mischen. Über Nacht ziehen lassen, damit Saft '
            'austritt.',
        'Halve and pit the plums and mix them with sugar and spices in a '
            'roasting pan. Leave overnight so the juice comes out.',
      ),
      Bi(
        'Ohne Deckel bei 150 °C (Ober- und Unterhitze) etwa 3 Stunden im '
            'Ofen eindicken lassen, jede halbe Stunde umrühren. Ohne Ofen: '
            'im Topf auf kleiner Flamme, dann häufiger rühren.',
        'Bake uncovered at 150 °C (300 °F) for about 3 hours, stirring every '
            'half hour. Without an oven: simmer in a pot over low heat and '
            'stir more often.',
      ),
      Bi(
        'Nelken entfernen, Mus pürieren. Es ist fertig, wenn ein Löffel '
            'davon auf einem Teller nicht mehr verläuft.',
        'Remove the cloves and blend. It is done when a spoonful on a plate '
            'no longer runs.',
      ),
      jarsPrepStep,
      Bi(
        'Kochend heiß bis 1 cm unter den Rand in die Gläser füllen.',
        'Fill boiling hot into the jars, leaving 1 cm (½ in) at the top.',
      ),
      jarsCloseStep,
    ],
    keeps: keepsJar,
    history: Bi(
      'Zwetschgenmus, in Österreich auch Powidl und in Hessen und der '
          'Pfalz Latwerge genannt, wurde früher im großen Kupferkessel im Hof '
          'gekocht. Oft rührte die ganze Familie abwechselnd einen ganzen '
          'Tag lang. Viel Zucker hatte man nicht, deshalb wurde das Mus so '
          'lange eingekocht, bis es dick genug war, um sich zu halten.',
      'Plum butter, known as Powidl in Austria, used to be '
          'cooked in a large copper kettle in the yard, with the whole '
          'family taking turns stirring for a full day. Sugar was scarce, so '
          'the fruit was cooked down until it was thick enough to keep.',
    ),
  ),
  Recipe(
    id: 'pickles',
    kind: RecipeKind.preserve,
    title: Bi('Gewürzgurken', 'Dill pickles'),
    summary: Bi(
      'Gurken in Essigsud. Der Essig sorgt für die Säure, die Gemüse '
          'sonst fehlt.',
      'Cucumbers in a vinegar brine. The vinegar adds the acid that '
          'vegetables otherwise lack.',
    ),
    energy: {CookingEnergy.stove},
    portions: 4,
    portionLabel: Bi('Glas (1 l)', 'jar (1 l)'),
    canning: Canning(celsius: 90, minutes: 30),
    lines: [
      RecipeLine(
        Ingredient.cucumbers,
        2000,
        Bi(
          '2 kg kleine Einlegegurken',
          '2 kg (4.4 lb) small pickling cucumbers',
        ),
      ),
      RecipeLine(
        Ingredient.onion,
        100,
        Bi('1 Zwiebel in Ringen', '1 onion, sliced into rings'),
      ),
      RecipeLine(
        Ingredient.vinegar,
        750,
        Bi(
          '750 ml Branntweinessig (5 % Säure)',
          '750 ml (3 cups plus 2 tbsp) white vinegar (5 % acidity)',
        ),
      ),
      RecipeLine(
        Ingredient.water,
        750,
        Bi('750 ml Wasser', '750 ml (3 cups plus 2 tbsp) water'),
      ),
      RecipeLine(
        Ingredient.sugar,
        100,
        Bi('100 g Zucker', '100 g (3.5 oz) sugar'),
      ),
      RecipeLine(Ingredient.salt, 45, Bi('3 EL Salz', '3 tbsp salt')),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          'Dill, 2 TL Senfkörner, einige Pfefferkörner',
          'dill, 2 tsp mustard seeds, a few peppercorns',
        ),
      ),
    ],
    steps: [
      Bi(
        'Gurken gründlich waschen und über Nacht in kaltes Wasser legen, '
            'damit sie knackig bleiben.',
        'Wash the cucumbers well and soak them in cold water overnight so '
            'they stay crunchy.',
      ),
      jarsPrepStep,
      Bi(
        'Gurken mit Zwiebelringen, Dill und Gewürzen fest in die Gläser '
            'schichten.',
        'Pack the cucumbers tightly into the jars with the onion rings, dill '
            'and spices.',
      ),
      Bi(
        'Essig, Wasser, Zucker und Salz aufkochen und heiß über die Gurken '
            'gießen, bis sie bedeckt sind. Die Essigmenge nicht verringern: '
            'Sie macht das Rezept erst sicher.',
        'Bring vinegar, water, sugar and salt to a boil and pour it hot over '
            'the cucumbers until covered. Do not reduce the vinegar: it is '
            'what makes this recipe safe.',
      ),
      jarsCloseStep,
    ],
    keeps: Bi(
      'Nach etwa vier Wochen durchgezogen. Kühl und dunkel gelagert am '
          'besten innerhalb eines Jahres aufbrauchen.',
      'Ready after about four weeks. Stored cool and dark, best used within '
          'a year.',
    ),
  ),

  // ------------------------------------------------------------------ Riegel
  Recipe(
    id: 'no_bake_bars',
    kind: RecipeKind.bar,
    title: Bi('Haferriegel ohne Backen', 'No-bake oat bars'),
    summary: Bi(
      'Geht ganz ohne Strom und Feuer: nur mischen, andrücken, schneiden.',
      'Needs no power and no fire: just mix, press and cut.',
    ),
    energy: {CookingEnergy.none},
    portions: 10,
    portionLabel: Bi('Riegel', 'bar'),
    lines: [
      RecipeLine(
        Ingredient.oats,
        200,
        Bi('200 g zarte Haferflocken', '200 g (7 oz) rolled oats'),
      ),
      RecipeLine(
        Ingredient.peanutButter,
        150,
        Bi(
          '150 g Erdnuss- oder anderes Nussmus',
          '150 g (5.3 oz) peanut butter or other nut butter',
        ),
      ),
      RecipeLine(
        Ingredient.honey,
        100,
        Bi(
          '100 g Honig (oder Reis- bzw. Ahornsirup)',
          '100 g (3.5 oz) honey (or rice or maple syrup)',
        ),
      ),
      RecipeLine(
        Ingredient.dates,
        100,
        Bi(
          '100 g Datteln, klein gehackt',
          '100 g (3.5 oz) dates, finely chopped',
        ),
      ),
      RecipeLine(
        Ingredient.sunflowerSeeds,
        50,
        Bi('50 g Sonnenblumenkerne', '50 g (1.8 oz) sunflower seeds'),
      ),
      RecipeLine(Ingredient.salt, 1, Bi('1 Prise Salz', '1 pinch of salt')),
    ],
    steps: [
      Bi(
        'Nussmus und Honig in einer Schüssel glatt rühren. Ist das Nussmus '
            'zu fest, das Glas vorher eine Weile in warmes Wasser stellen.',
        'Stir the nut butter and honey until smooth. If the nut butter is '
            'too firm, stand the jar in warm water for a while first.',
      ),
      Bi(
        'Haferflocken, Datteln, Kerne und Salz dazugeben und mit den Händen '
            'kneten, bis alles zusammenhält.',
        'Add oats, dates, seeds and salt and knead with your hands until '
            'everything holds together.',
      ),
      Bi(
        'In eine mit Backpapier ausgelegte Form (etwa 20 × 20 cm) fest '
            'andrücken. Mindestens eine Stunde kühl stellen, dann in 10 '
            'Riegel schneiden.',
        'Press firmly into a pan of about 20 × 20 cm (8 × 8 in) lined with '
            'parchment. Chill for at least an hour, then cut into 10 bars.',
      ),
    ],
    keeps: Bi(
      'Einzeln eingewickelt und luftdicht im Kühlschrank etwa zwei Wochen, '
          'bei Zimmertemperatur einige Tage. Für den Langzeitvorrat lieber '
          'die Zutaten lagern und die Riegel bei Bedarf frisch mischen: '
          'Haferflocken, Nussmus und Honig halten ungeöffnet viele Monate.',
      'Wrapped and airtight, about two weeks in the fridge or a few days at '
          'room temperature. For long-term supplies, store the ingredients '
          'and mix fresh bars when needed: oats, nut butter and honey keep '
          'for many months unopened.',
    ),
    note: _honeyNote,
  ),
  Recipe(
    id: 'pan_bars',
    kind: RecipeKind.bar,
    title: Bi('Knusper-Haferriegel aus der Pfanne', 'Crunchy skillet oat bars'),
    summary: Bi(
      'Klappt auf dem Herd, beim Stromausfall auch auf dem Campingkocher.',
      'Works on the stove, and on a camping stove during a power outage.',
    ),
    energy: {CookingEnergy.stove, CookingEnergy.camping},
    portions: 8,
    portionLabel: Bi('Riegel', 'bar'),
    lines: [
      RecipeLine(
        Ingredient.oats,
        200,
        Bi('200 g Haferflocken', '200 g (7 oz) oats'),
      ),
      RecipeLine(
        Ingredient.butter,
        50,
        Bi('50 g Butter', '50 g (1.8 oz) butter'),
      ),
      RecipeLine(
        Ingredient.sugar,
        80,
        Bi('80 g Zucker', '80 g (2.8 oz) sugar'),
      ),
      RecipeLine(Ingredient.honey, 60, Bi('60 g Honig', '60 g (2.1 oz) honey')),
      RecipeLine(
        Ingredient.raisins,
        50,
        Bi('50 g Rosinen', '50 g (1.8 oz) raisins'),
      ),
    ],
    steps: [
      Bi(
        'Butter in einer Pfanne schmelzen, Haferflocken darin unter Rühren '
            'goldbraun rösten (etwa 5 Minuten).',
        'Melt the butter in a skillet and toast the oats, stirring, until '
            'golden (about 5 minutes).',
      ),
      Bi(
        'Zucker und Honig dazugeben und weiterrühren, bis alles leicht '
            'karamellisiert und klebt (2 bis 3 Minuten). Vorsicht, die Masse '
            'ist sehr heiß.',
        'Add sugar and honey and keep stirring until everything caramelizes '
            'slightly and sticks together (2 to 3 minutes). Careful, the '
            'mixture is very hot.',
      ),
      Bi(
        'Rosinen unterheben, Masse auf Backpapier zu einer etwa 1 cm dicken '
            'Platte drücken, abkühlen lassen und in 8 Riegel schneiden.',
        'Fold in the raisins, press the mixture onto parchment into a slab '
            'about 1 cm (½ in) thick, let it cool and cut into 8 bars.',
      ),
    ],
    keeps: Bi(
      'In einer Blechdose trocken gelagert etwa zwei Wochen.',
      'About two weeks stored dry in a tin.',
    ),
    note: Bi(
      'Campingkocher nur nach Herstellerangabe drinnen und bei offenem '
          'Fenster benutzen, Gasgrill nur im Freien. Honig ist nichts für '
          'Babys unter einem Jahr.',
      'Use a camping stove indoors only if the maker allows it and with a '
          'window open, a gas grill outdoors only. Honey is not for babies '
          'under one year old.',
    ),
  ),
  Recipe(
    id: 'baked_bars',
    kind: RecipeKind.bar,
    title: Bi('Gebackene Müsliriegel', 'Baked granola bars'),
    summary: Bi(
      'Ein Blech voll für die Dose, fester und länger haltbar als Riegel '
          'ohne Backen.',
      'A whole tray for the tin, firmer and longer-lasting than no-bake '
          'bars.',
    ),
    energy: {CookingEnergy.oven},
    portions: 16,
    portionLabel: Bi('Riegel', 'bar'),
    lines: [
      RecipeLine(
        Ingredient.oats,
        250,
        Bi('250 g kernige Haferflocken', '250 g (9 oz) old-fashioned oats'),
      ),
      RecipeLine(
        Ingredient.nuts,
        100,
        Bi('100 g gehackte Nüsse', '100 g (3.5 oz) chopped nuts'),
      ),
      RecipeLine(
        Ingredient.raisins,
        100,
        Bi(
          '100 g Rosinen oder anderes Trockenobst',
          '100 g (3.5 oz) raisins or other dried fruit',
        ),
      ),
      RecipeLine(
        Ingredient.butter,
        100,
        Bi('100 g Butter', '100 g (3.5 oz) butter'),
      ),
      RecipeLine(
        Ingredient.brownSugar,
        100,
        Bi('100 g brauner Zucker', '100 g (3.5 oz) brown sugar'),
      ),
      RecipeLine(Ingredient.honey, 80, Bi('80 g Honig', '80 g (2.8 oz) honey')),
    ],
    steps: [
      Bi(
        'Backofen auf 175 °C (Ober- und Unterhitze) vorheizen, eine Form '
            '(etwa 20 × 30 cm) mit Backpapier auslegen.',
        'Preheat the oven to 175 °C (350 °F) and line a pan of about '
            '20 × 30 cm (8 × 12 in) with parchment.',
      ),
      Bi(
        'Butter, Zucker und Honig in einem Topf schmelzen, bis sich der '
            'Zucker gelöst hat.',
        'Melt butter, sugar and honey in a pot until the sugar has '
            'dissolved.',
      ),
      Bi(
        'Haferflocken, Nüsse und Trockenobst untermischen, in die Form '
            'drücken und 20 bis 25 Minuten goldbraun backen.',
        'Mix in the oats, nuts and dried fruit, press into the pan and bake '
            'for 20 to 25 minutes until golden.',
      ),
      Bi(
        'Noch warm in 16 Riegel schneiden, dann vollständig auskühlen lassen '
            'und erst danach aus der Form lösen.',
        'Cut into 16 bars while still warm, then let them cool completely '
            'before taking them out.',
      ),
    ],
    keeps: Bi(
      'Gut ausgekühlt in einer luftdichten Dose etwa drei Wochen.',
      'About three weeks in an airtight tin once completely cool.',
    ),
    note: _honeyNote,
    history: Bi(
      'Das Müsli stammt aus der Schweiz: Der Arzt Maximilian Bircher-Benner '
          'gab um 1900 seinen Patienten in Zürich rohe Haferflocken mit '
          'geriebenem Apfel und Nüssen. Gebackene Riegel aus ähnlichen '
          'Zutaten wurden Jahrzehnte später als Proviant für Wanderer und '
          'Sportler beliebt.',
      'Muesli comes from Switzerland: around 1900 the physician Maximilian '
          'Bircher-Benner served his patients in Zurich raw oats with grated '
          'apple and nuts. Baked bars from similar ingredients became a '
          'popular snack for hikers and athletes decades later.',
    ),
  ),
  Recipe(
    id: 'hardtack',
    kind: RecipeKind.bar,
    title: Bi('Schiffszwieback', 'Hardtack'),
    summary: Bi(
      'Nur Mehl, Wasser und Salz, so trocken gebacken, dass er sehr lange '
          'hält.',
      'Just flour, water and salt, baked so dry that it keeps for a very '
          'long time.',
    ),
    energy: {CookingEnergy.oven},
    portions: 10,
    portionLabel: Bi('Stück', 'piece'),
    lines: [
      RecipeLine(
        Ingredient.flour,
        500,
        Bi(
          '500 g Weizenmehl (Type 405 oder 550)',
          '500 g (18 oz) all-purpose flour',
        ),
      ),
      RecipeLine(
        Ingredient.water,
        200,
        Bi(
          'etwa 200 ml Wasser',
          'about '
              '200 ml (generous ¾ cup) water',
        ),
      ),
      RecipeLine(Ingredient.salt, 5, Bi('1 TL Salz', '1 tsp salt')),
    ],
    steps: [
      Bi(
        'Mehl und Salz mischen, nach und nach Wasser zugeben und zu einem '
            'festen, nicht klebenden Teig kneten.',
        'Mix flour and salt, add the water a little at a time and knead to a '
            'firm dough that does not stick.',
      ),
      Bi(
        'Etwa 1 cm dick ausrollen, in Quadrate von 8 × 8 cm schneiden und '
            'jedes mit einer Gabel mehrmals durchstechen.',
        'Roll out about 1 cm (½ in) thick, cut into 8 × 8 cm (3 × 3 in) '
            'squares and prick each one several times with a fork.',
      ),
      Bi(
        'Bei 180 °C 30 Minuten backen, wenden und weitere 30 Minuten backen.',
        'Bake at 180 °C (350 °F) for 30 minutes, turn over and bake for '
            'another 30 minutes.',
      ),
      Bi(
        'Ofen auf 100 °C herunterschalten und die Stücke ein bis zwei '
            'Stunden nachtrocknen, bis sie durch und durch hart sind. Im '
            'Ofen auskühlen lassen.',
        'Lower the oven to 100 °C (210 °F) and dry the pieces for one to two '
            'hours until they are hard all the way through. Let them cool in '
            'the oven.',
      ),
    ],
    keeps: Bi(
      'Vollständig trocken und luftdicht verpackt viele Monate. Zum Essen '
          'in Suppe, Tee oder Milch einweichen, denn er ist sehr hart.',
      'Completely dry and packed airtight, it keeps for many months. Soak '
          'in soup, tea or milk to eat it, as it is very hard.',
    ),
    history: Bi(
      'Schiffszwieback war jahrhundertelang der Proviant der Seefahrer und '
          'Soldaten. Er wurde mehrfach gebacken, bis kaum noch Wasser darin '
          'war, und überstand so monatelange Reisen. Das Wort Zwieback '
          'bedeutet wörtlich „zweimal gebacken“.',
      'For centuries, hardtack was the staple ration of sailors and '
          'soldiers. It was baked until hardly any water was left in it, so '
          'it survived voyages lasting months. The German word for rusk, '
          'Zwieback, literally means “baked twice”.',
    ),
  ),
];

/// Alle Rezepte: die klassischen aus dieser Datei, dazu Fermentieren und
/// Dörren, Vorratsküche ohne Strom und Kochen über dem Feuer.
const recipes = <Recipe>[
  ..._classicRecipes,
  ...preserveMoreRecipes,
  ...pantryRecipes,
  ...storageRecipes,
  ...campfireRecipes,
  ...moreCampfireRecipes,
];

Recipe recipeById(String id) => recipes.firstWhere((r) => r.id == id);
