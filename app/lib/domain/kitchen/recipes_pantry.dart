import '../../l10n/bi.dart';
import 'recipe.dart';

// Vorratsküche: Gerichte aus dem, was ohnehin im Regal steht, mit wenig
// Energie (Campingkocher, Kochkiste) oder ganz ohne Kochen. Eigene Rezepte
// der App; Kalorien rechnet die App aus den Zutaten.

const pantryRecipes = <Recipe>[
  Recipe(
    id: 'lentil_stew',
    kind: RecipeKind.pantry,
    title: Bi('Rote-Linsen-Eintopf', 'Red lentil stew'),
    summary: Bi(
      'Rote Linsen brauchen kein Einweichen und sind in 15 Minuten gar. '
          'Ideal für den Campingkocher.',
      'Red lentils need no soaking and cook in 15 minutes. Ideal for a '
          'camping stove.',
    ),
    energy: {CookingEnergy.camping, CookingEnergy.stove},
    portions: 4,
    portionLabel: Bi('Teller', 'bowl'),
    lines: [
      RecipeLine(
        Ingredient.redLentils,
        250,
        Bi('250 g rote Linsen', '250 g (9 oz) red lentils'),
      ),
      RecipeLine(
        Ingredient.cannedTomatoes,
        400,
        Bi(
          '1 Dose gehackte Tomaten (400 g)',
          '1 can chopped tomatoes (400 g / 14 oz)',
        ),
      ),
      RecipeLine(
        Ingredient.onion,
        100,
        Bi('1 Zwiebel, gewürfelt', '1 onion, diced'),
      ),
      RecipeLine(Ingredient.oil, 20, Bi('2 EL Öl', '2 tbsp oil')),
      RecipeLine(
        Ingredient.water,
        900,
        Bi(
          '900 ml Wasser mit 2 TL Gemüsebrühe (Pulver)',
          '900 ml water with 2 tsp vegetable stock powder',
        ),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          '1 TL Paprikapulver, ½ TL Kreuzkümmel, Salz, Pfeffer',
          '1 tsp paprika, ½ tsp cumin, salt, pepper',
        ),
      ),
    ],
    steps: [
      Bi(
        'Linsen in einem Sieb abspülen, bis das Wasser klar bleibt.',
        'Rinse the lentils in a sieve until the water runs clear.',
      ),
      Bi(
        'Öl im Topf erhitzen, Zwiebel darin glasig dünsten, Gewürze kurz '
            'mitrösten.',
        'Heat the oil in the pot, sweat the onion until translucent and '
            'briefly toast the spices.',
      ),
      Bi(
        'Linsen, Tomaten und Brühe dazugeben, aufkochen und mit Deckel bei '
            'kleiner Flamme 12 bis 15 Minuten köcheln, bis die Linsen zerfallen. '
            'Ab und zu umrühren.',
        'Add the lentils, tomatoes and stock, bring to a boil and simmer '
            'covered on a low flame for 12 to 15 minutes until the lentils '
            'fall apart. Stir now and then.',
      ),
      Bi(
        'Gas sparen: nach 5 Minuten Kochen den Topf in die Kochkiste stellen '
            'und 30 Minuten ziehen lassen.',
        'To save gas: after 5 minutes of boiling, put the pot in the hay box '
            'and let it stand for 30 minutes.',
      ),
    ],
    keeps: Bi(
      'Frisch essen. Reste abgedeckt kühl stellen und am nächsten Tag '
          'durcherhitzen. Die trockenen Zutaten halten im Vorrat ein bis zwei '
          'Jahre.',
      'Eat it fresh. Cover leftovers, keep them cool and reheat thoroughly '
          'the next day. The dry ingredients keep for one to two years in '
          'your supplies.',
    ),
    note: Bi(
      'Campingkocher nur dort benutzen, wo der Hersteller es erlaubt, und '
          'immer bei offenem Fenster: Beim Verbrennen entsteht '
          'Kohlenmonoxid.',
      'Only use a camping stove where the maker allows it, and always with '
          'a window open: burning produces carbon monoxide.',
    ),
  ),
  Recipe(
    id: 'haybox_rice',
    kind: RecipeKind.pantry,
    title: Bi('Reis aus der Kochkiste', 'Hay box rice'),
    summary: Bi(
      'Nur wenige Minuten auf der Flamme, den Rest gart die Restwärme. Spart '
          'bis zu drei Viertel des Brennstoffs.',
      'Only a few minutes on the flame; leftover heat does the rest. Saves '
          'up to three quarters of the fuel.',
    ),
    energy: {CookingEnergy.camping, CookingEnergy.stove},
    portions: 4,
    portionLabel: Bi('Portion', 'serving'),
    lines: [
      RecipeLine(
        Ingredient.rice,
        250,
        Bi('250 g Langkornreis', '250 g (9 oz) long-grain rice'),
      ),
      RecipeLine(
        Ingredient.water,
        500,
        Bi('500 ml Wasser', '500 ml (2 cups) water'),
      ),
      RecipeLine(Ingredient.salt, 3, Bi('½ TL Salz', '½ tsp salt')),
    ],
    steps: [
      Bi(
        'Kochkiste vorbereiten: eine Kiste, Kühlbox oder einen Wäschekorb '
            'dick mit Decken, Kissen oder Schlafsack auspolstern, sodass der '
            'Topf rundum eingepackt werden kann.',
        'Prepare the hay box: line a crate, cooler or laundry basket '
            'thickly with blankets, pillows or a sleeping bag so the pot can '
            'be wrapped all around.',
      ),
      Bi(
        'Reis, Wasser und Salz in einem Topf mit gut schließendem Deckel '
            'aufkochen und 3 Minuten sprudelnd kochen lassen.',
        'Bring the rice, water and salt to a boil in a pot with a '
            'tight-fitting lid and let it boil hard for 3 minutes.',
      ),
      Bi(
        'Topf mit Deckel sofort in die Kochkiste stellen, rundum einpacken '
            'und 30 bis 40 Minuten nicht öffnen.',
        'Put the covered pot into the hay box at once, wrap it up all around '
            'and leave it closed for 30 to 40 minutes.',
      ),
    ],
    keeps: Bi(
      'Gekochten Reis bald essen und nicht stundenlang lauwarm stehen '
          'lassen. Reste rasch abkühlen, kühl lagern und innerhalb eines Tages '
          'gut durcherhitzt aufbrauchen.',
      'Eat cooked rice soon and do not leave it lukewarm for hours. Cool '
          'leftovers quickly, keep them cold and use them within a day, '
          'reheated thoroughly.',
    ),
    note: Bi(
      'Die Kochkiste klappt auch mit Nudeln, Kartoffeln, Haferbrei und '
          'Eintöpfen. Wichtig ist, dass alles zu Beginn richtig kocht und die '
          'Kiste dann schnell geschlossen wird. In Reis können Sporen von '
          'Bacillus cereus überleben, deshalb nicht lange lauwarm '
          'aufbewahren. Getrocknete Bohnen vorher einweichen und 30 Minuten '
          'sprudelnd kochen, sonst sind sie giftig.',
      'The hay box also works for pasta, potatoes, porridge and stews. What '
          'matters is that everything boils properly at the start and the box '
          'is closed quickly. Spores of Bacillus cereus can survive in rice, '
          'so do not keep it lukewarm for long. Soak dried beans and boil '
          'them hard for 30 minutes first, otherwise they are toxic.',
    ),
    history: Bi(
      'Die Kochkiste war um 1900 und in beiden Weltkriegen weit verbreitet, '
          'als Kohle und Gas knapp waren. Früher wurde sie mit Heu '
          'ausgepolstert, daher der englische Name „hay box“.',
      'The hay box was widespread around 1900 and in both world wars, when '
          'coal and gas were scarce. It used to be padded with hay, hence '
          'the English name.',
    ),
  ),
  Recipe(
    id: 'soaked_oats',
    kind: RecipeKind.pantry,
    title: Bi('Haferflocken ohne Kochen', 'No-cook oats'),
    summary: Bi(
      'Abends einweichen, morgens essen. Satt machendes Frühstück ganz ohne '
          'Energie.',
      'Soak in the evening, eat in the morning. A filling breakfast that '
          'needs no energy at all.',
    ),
    energy: {CookingEnergy.none},
    portions: 1,
    portionLabel: Bi('Schale', 'bowl'),
    lines: [
      RecipeLine(
        Ingredient.oats,
        80,
        Bi('80 g Haferflocken', '80 g (1 cup) rolled oats'),
      ),
      RecipeLine(
        Ingredient.milkPowder,
        20,
        Bi('2 EL Milchpulver', '2 tbsp powdered milk'),
      ),
      RecipeLine(
        Ingredient.water,
        200,
        Bi('200 ml Trinkwasser', '200 ml (generous ¾ cup) drinking water'),
      ),
      RecipeLine(
        Ingredient.raisins,
        20,
        Bi(
          '1 EL Rosinen oder anderes Trockenobst',
          '1 tbsp raisins or other dried fruit',
        ),
      ),
    ],
    steps: [
      Bi(
        'Milchpulver im Wasser glatt rühren.',
        'Stir the powdered milk into the water until smooth.',
      ),
      Bi(
        'Haferflocken und Rosinen dazugeben, umrühren und abgedeckt über '
            'Nacht (mindestens 4 Stunden) quellen lassen.',
        'Add the oats and raisins, stir and leave covered overnight (at '
            'least 4 hours) to soften.',
      ),
      Bi(
        'Nach Geschmack mit Zimt, Nüssen oder einem Klecks Marmelade '
            'aus dem Vorrat verfeinern.',
        'Add cinnamon, nuts or a spoonful of jam from your supplies to '
            'taste.',
      ),
    ],
    keeps: Bi(
      'Eingeweicht am selben Tag essen. Trocken gemischt (Flocken, '
          'Milchpulver, Obst) hält die Mischung im Glas mehrere Monate.',
      'Once soaked, eat it the same day. Mixed dry (oats, powdered milk, '
          'fruit), it keeps for several months in a jar.',
    ),
    note: Bi(
      'Nur Trinkwasser aus dem Vorrat oder abgekochtes Wasser verwenden, '
          'kein Leitungswasser, wenn es eine Abkochempfehlung gibt.',
      'Only use drinking water from your supplies or boiled water, not tap '
          'water when there is a boil-water advisory.',
    ),
  ),
  Recipe(
    id: 'skillet_flatbread',
    kind: RecipeKind.pantry,
    title: Bi('Pfannenbrot ohne Hefe', 'Skillet flatbread'),
    summary: Bi(
      'Frisches Brot aus Mehl, Wasser und Backpulver, in der Pfanne auf dem '
          'Campingkocher gebacken.',
      'Fresh bread from flour, water and baking powder, cooked in a skillet '
          'on a camping stove.',
    ),
    energy: {CookingEnergy.camping, CookingEnergy.stove},
    portions: 6,
    portionLabel: Bi('Fladen', 'flatbread'),
    lines: [
      RecipeLine(
        Ingredient.flour,
        300,
        Bi('300 g Mehl (Type 550 oder Vollkorn)', '300 g (2⅓ cups) flour'),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi('2 TL Backpulver, ½ TL Salz', '2 tsp baking powder, ½ tsp salt'),
      ),
      RecipeLine(
        Ingredient.water,
        180,
        Bi('180 ml Wasser', '180 ml (¾ cup) water'),
      ),
      RecipeLine(Ingredient.oil, 20, Bi('2 EL Öl', '2 tbsp oil')),
    ],
    steps: [
      Bi(
        'Mehl, Backpulver und Salz mischen. Wasser und Öl dazugeben und zu '
            'einem weichen, nicht klebenden Teig kneten.',
        'Mix the flour, baking powder and salt. Add the water and oil and '
            'knead into a soft dough that does not stick.',
      ),
      Bi(
        'In 6 Stücke teilen und jedes etwa 5 mm dünn ausrollen oder flach '
            'drücken.',
        'Divide into 6 pieces and roll or press each one out to about 5 mm '
            '(¼ in) thick.',
      ),
      Bi(
        'In einer Pfanne ohne Fett bei mittlerer Hitze je Seite 2 bis 3 '
            'Minuten backen, bis sich braune Flecken bilden und der Fladen '
            'aufgeht.',
        'Cook in a dry skillet over medium heat for 2 to 3 minutes per side '
            'until brown spots appear and the bread puffs up.',
      ),
    ],
    keeps: Bi(
      'Am besten frisch. In ein Tuch gewickelt bleibt es einen Tag weich.',
      'Best fresh. Wrapped in a cloth it stays soft for a day.',
    ),
    history: Bi(
      'Fladenbrote gehören zu den ältesten Broten der Welt. Ohne Ofen und '
          'ohne Sauerteig, nur auf heißem Stein oder Blech gebacken, waren '
          'sie überall dort Alltag, wo Brennstoff knapp war.',
      'Flatbreads are among the oldest breads in the world. Baked without '
          'an oven or sourdough, just on a hot stone or griddle, they were '
          'everyday food wherever fuel was scarce.',
    ),
  ),
];
