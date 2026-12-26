import '../../l10n/bi.dart';
import 'recipe.dart';
import 'recipes_campfire.dart';

// Mehr Kochen über dem Feuer: Dutch Oven, Kessel am Dreibein und Brot aus
// der Pfanne. Alles aus Zutaten, die lange im Vorrat halten. Eigene Rezepte
// der App; Kalorien rechnet die App aus den Zutaten.

const _lidLifter = Bi(
  'Deckel immer mit dem Deckelheber oder Lederhandschuhen anheben und '
      'dabei die Asche vom Deckel nicht in den Topf kippen.',
  'Always lift the lid with a lid lifter or leather gloves, without '
      'tipping the ash from the lid into the pot.',
);

const moreCampfireRecipes = <Recipe>[
  Recipe(
    id: 'dutch_oven_potatoes',
    kind: RecipeKind.campfire,
    vessel: Vessel.dutchOven,
    dutchOven: DutchOvenHeat(celsius: 190, minutes: 60, mode: HeatMode.roast),
    title: Bi('Schichtkartoffeln aus dem Dutch Oven', 'Dutch oven potato bake'),
    summary: Bi(
      'Kartoffeln, Zwiebeln und Möhren in Schichten, unten knusprig und oben '
          'weich. Braucht nur Glut und Geduld.',
      'Layers of potatoes, onions and carrots, crisp at the bottom and soft '
          'on top. All it needs is coals and patience.',
    ),
    energy: {CookingEnergy.fire, CookingEnergy.oven},
    portions: 4,
    portionLabel: Bi('Teller', 'plate'),
    lines: [
      RecipeLine(
        Ingredient.potatoes,
        1500,
        Bi('1,5 kg festkochende Kartoffeln', '1.5 kg (3.3 lb) waxy potatoes'),
      ),
      RecipeLine(Ingredient.onion, 200, Bi('2 Zwiebeln', '2 onions')),
      RecipeLine(
        Ingredient.carrots,
        300,
        Bi('300 g Möhren', '300 g (10 oz) carrots'),
      ),
      RecipeLine(Ingredient.oil, 40, Bi('4 EL Öl', '4 tbsp oil')),
      RecipeLine(
        Ingredient.water,
        150,
        Bi(
          '150 ml Wasser mit 1 TL Gemüsebrühe',
          '150 ml water with 1 tsp vegetable stock powder',
        ),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          'Salz, Pfeffer, Rosmarin oder Thymian',
          'salt, pepper, rosemary or thyme',
        ),
      ),
    ],
    steps: [
      Bi(
        'Kartoffeln und Möhren in 3 mm dünne Scheiben schneiden, Zwiebeln in '
            'Ringe. Schälen ist nicht nötig, gut waschen reicht.',
        'Slice the potatoes and carrots 3 mm (⅛ in) thin and the onions into '
            'rings. No need to peel; a good wash is enough.',
      ),
      Bi(
        'Den Boden des Dutch Oven mit 2 EL Öl ausstreichen. Abwechselnd '
            'Kartoffeln, Möhren und Zwiebeln schichten, jede Lage salzen und '
            'würzen.',
        'Brush the bottom of the Dutch oven with 2 tbsp oil. Layer potatoes, '
            'carrots and onions in turn, seasoning each layer.',
      ),
      Bi(
        'Brühe angießen, restliches Öl darüberträufeln, Deckel drauf.',
        'Pour in the stock, drizzle the rest of the oil over the top and put '
            'the lid on.',
      ),
      Bi(
        'Glut halb unter den Topf, halb auf den Deckel (der Rechner unten '
            'zeigt die Zahl). Etwa 60 Minuten garen, alle 15 Minuten Topf und '
            'Deckel eine Vierteldrehung gegeneinander drehen.',
        'Put half the coals under the pot and half on the lid (the '
            'calculator below shows how many). Cook for about 60 minutes, '
            'turning the pot and the lid a quarter turn in opposite '
            'directions every 15 minutes.',
      ),
      Bi(
        'Mit einem Messer in die Mitte stechen: Gleitet es leicht durch, '
            'sind die Kartoffeln gar.',
        'Push a knife into the middle: if it slides through easily, the '
            'potatoes are done.',
      ),
      _lidLifter,
    ],
    keeps: Bi(
      'Frisch essen. Kartoffeln halten kühl, dunkel und luftig gelagert '
          'mehrere Monate, Möhren in feuchtem Sand im Keller ebenso.',
      'Eat fresh. Potatoes keep for several months stored cool, dark and '
          'airy; carrots likewise in damp sand in a cellar.',
    ),
    note: fireNote,
  ),
  Recipe(
    id: 'dutch_oven_crumble',
    kind: RecipeKind.campfire,
    vessel: Vessel.dutchOven,
    dutchOven: DutchOvenHeat(celsius: 180, minutes: 35, mode: HeatMode.bake),
    title: Bi('Apfel-Crumble aus dem Dutch Oven', 'Dutch oven apple crumble'),
    summary: Bi(
      'Warme Äpfel unter knusprigen Haferstreuseln. Der Nachtisch, für den '
          'die Glut vom Abendessen reicht.',
      'Warm apples under a crunchy oat topping. A dessert that the coals '
          'left over from dinner can bake.',
    ),
    energy: {CookingEnergy.fire, CookingEnergy.oven},
    portions: 8,
    portionLabel: Bi('Portion', 'serving'),
    lines: [
      RecipeLine(
        Ingredient.apples,
        1000,
        Bi('1 kg Äpfel', '1 kg (2.2 lb) apples'),
      ),
      RecipeLine(
        Ingredient.oats,
        150,
        Bi('150 g Haferflocken', '150 g (1½ cups) rolled oats'),
      ),
      RecipeLine(
        Ingredient.flour,
        100,
        Bi('100 g Mehl', '100 g (¾ cup) flour'),
      ),
      RecipeLine(
        Ingredient.butter,
        120,
        Bi(
          '120 g Butter oder Butterschmalz aus dem Glas',
          '120 g (½ cup) butter or ghee from a jar',
        ),
      ),
      RecipeLine(
        Ingredient.brownSugar,
        100,
        Bi('100 g brauner Zucker', '100 g (½ cup) brown sugar'),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi('1 TL Zimt, 1 Prise Salz', '1 tsp cinnamon, 1 pinch of salt'),
      ),
    ],
    steps: [
      Bi(
        'Äpfel entkernen, in Spalten schneiden und mit dem Zimt in den Dutch '
            'Oven geben. Am besten Backpapier unterlegen.',
        'Core the apples, cut them into wedges and put them in the Dutch '
            'oven with the cinnamon. Lining it with parchment paper helps.',
      ),
      Bi(
        'Haferflocken, Mehl, Zucker, Salz und Butter mit den Fingern zu '
            'Streuseln zerreiben und über die Äpfel streuen.',
        'Rub the oats, flour, sugar, salt and butter together with your '
            'fingers into crumbs and scatter them over the apples.',
      ),
      Bi(
        'Zwei Drittel der Glut auf den Deckel, ein Drittel darunter. Etwa 35 '
            'Minuten backen, bis die Streusel goldbraun sind. Nach 15 Minuten '
            'einmal Topf und Deckel drehen.',
        'Two thirds of the coals on the lid, one third underneath. Bake for '
            'about 35 minutes until the topping is golden. Turn the pot and '
            'the lid once after 15 minutes.',
      ),
      _lidLifter,
    ],
    keeps: Bi(
      'Frisch und warm am besten. Äpfel halten im kühlen Keller bis ins '
          'Frühjahr; statt frischer Äpfel gehen auch 2 Gläser Apfelkompott '
          'oder eingekochte Birnen aus dem Vorrat.',
      'Best fresh and warm. Apples keep in a cool cellar until spring; '
          'instead of fresh apples, use 2 jars of applesauce or canned pears '
          'from your supplies.',
    ),
    note: fireNote,
  ),
  Recipe(
    id: 'dutch_oven_rice',
    kind: RecipeKind.campfire,
    vessel: Vessel.dutchOven,
    dutchOven: DutchOvenHeat(celsius: 170, minutes: 30, mode: HeatMode.stew),
    title: Bi('Reistopf mit Bohnen und Mais', 'Rice pot with beans and corn'),
    summary: Bi(
      'Ein Topf, alles aus dem Regal: Reis, Dosenbohnen, Mais und Tomaten. '
          'Satt für vier mit wenig Arbeit.',
      'One pot, everything from the shelf: rice, canned beans, corn and '
          'tomatoes. Feeds four with little effort.',
    ),
    energy: {CookingEnergy.fire, CookingEnergy.camping, CookingEnergy.stove},
    portions: 4,
    portionLabel: Bi('Teller', 'plate'),
    lines: [
      RecipeLine(
        Ingredient.rice,
        300,
        Bi('300 g Langkornreis', '300 g (1½ cups) long-grain rice'),
      ),
      RecipeLine(
        Ingredient.kidneyBeans,
        500,
        Bi(
          '2 Dosen Kidneybohnen (abgetropft 500 g)',
          '2 cans kidney beans (500 g / 18 oz drained)',
        ),
      ),
      RecipeLine(
        Ingredient.corn,
        280,
        Bi(
          '1 Dose Mais (abgetropft 280 g)',
          '1 can corn (280 g / 10 oz drained)',
        ),
      ),
      RecipeLine(
        Ingredient.cannedTomatoes,
        800,
        Bi('2 Dosen gehackte Tomaten', '2 cans chopped tomatoes'),
      ),
      RecipeLine(Ingredient.onion, 100, Bi('1 Zwiebel', '1 onion')),
      RecipeLine(Ingredient.oil, 20, Bi('2 EL Öl', '2 tbsp oil')),
      RecipeLine(
        Ingredient.water,
        500,
        Bi(
          '500 ml Wasser mit 2 TL Gemüsebrühe',
          '500 ml (2 cups) water with 2 tsp stock powder',
        ),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          'Paprikapulver, Kreuzkümmel, Salz, Chili nach Geschmack',
          'paprika, cumin, salt, chili to taste',
        ),
      ),
    ],
    steps: [
      Bi(
        'Den Dutch Oven ohne Deckel auf die Glut stellen, Öl erhitzen und die '
            'gehackte Zwiebel glasig braten.',
        'Set the Dutch oven on the coals without the lid, heat the oil and '
            'fry the chopped onion until soft.',
      ),
      Bi(
        'Reis dazugeben und 1 Minute mitrösten. Tomaten, Brühe und Gewürze '
            'einrühren.',
        'Add the rice and toast it for 1 minute. Stir in the tomatoes, '
            'stock and spices.',
      ),
      Bi(
        'Bohnen und Mais abspülen und obenauf legen, nicht unterrühren. '
            'Deckel drauf, ein Viertel der Glut auf den Deckel, den Rest '
            'darunter.',
        'Rinse the beans and corn and lay them on top without stirring. Put '
            'the lid on, a quarter of the coals on top, the rest underneath.',
      ),
      Bi(
        'Etwa 25 bis 30 Minuten garen, bis der Reis die Flüssigkeit '
            'aufgesogen hat. Dann einmal umrühren und 5 Minuten ruhen lassen.',
        'Cook for about 25 to 30 minutes until the rice has soaked up the '
            'liquid. Stir once and let it rest for 5 minutes.',
      ),
    ],
    keeps: Bi(
      'Frisch essen. Reste abgedeckt kühl stellen und am nächsten Tag gut '
          'durcherhitzen. Reis, Dosen und Gewürze halten im Vorrat zwei bis '
          'drei Jahre.',
      'Eat fresh. Cover leftovers, keep them cool and reheat thoroughly the '
          'next day. Rice, cans and spices keep two to three years in your '
          'supplies.',
    ),
    note: fireNote,
  ),
  Recipe(
    id: 'kettle_goulash',
    kind: RecipeKind.campfire,
    vessel: Vessel.kettle,
    title: Bi('Kesselgulasch aus dem Vorrat', 'Pantry kettle goulash'),
    summary: Bi(
      'Gulaschsuppe mit Rindfleisch aus dem Glas, Kartoffeln und viel '
          'Paprika. Wärmt nach einem kalten Tag draußen.',
      'Goulash soup with beef from a jar, potatoes and plenty of paprika. '
          'Warms you up after a cold day outside.',
    ),
    energy: {CookingEnergy.fire, CookingEnergy.camping, CookingEnergy.stove},
    portions: 6,
    portionLabel: Bi('Teller', 'bowl'),
    lines: [
      RecipeLine(
        Ingredient.cannedBeef,
        800,
        Bi(
          '2 Gläser Rindfleisch im eigenen Saft (je 400 g)',
          '2 jars or cans of beef in its own juice (400 g / 14 oz each)',
        ),
      ),
      RecipeLine(
        Ingredient.potatoes,
        1000,
        Bi('1 kg Kartoffeln', '1 kg (2.2 lb) potatoes'),
      ),
      RecipeLine(Ingredient.onion, 300, Bi('3 Zwiebeln', '3 onions')),
      RecipeLine(
        Ingredient.cannedTomatoes,
        400,
        Bi('1 Dose gehackte Tomaten', '1 can chopped tomatoes'),
      ),
      RecipeLine(Ingredient.oil, 30, Bi('3 EL Öl', '3 tbsp oil')),
      RecipeLine(
        Ingredient.water,
        1500,
        Bi(
          '1,5 l Wasser mit 3 TL Brühe',
          '1.5 l (1½ qt) water with 3 tsp stock powder',
        ),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          '2 EL Paprikapulver edelsüß, Kümmel, Majoran, Salz, Pfeffer',
          '2 tbsp sweet paprika, caraway, marjoram, salt, pepper',
        ),
      ),
    ],
    steps: [
      Bi(
        'Kessel tief über die Flammen hängen. Öl erhitzen und die gewürfelten '
            'Zwiebeln darin goldbraun braten. Das dauert 10 Minuten und macht '
            'den Geschmack.',
        'Hang the kettle low over the flames. Heat the oil and fry the diced '
            'onions until golden. This takes 10 minutes and makes the '
            'flavor.',
      ),
      Bi(
        'Kessel kurz vom Feuer nehmen, Paprikapulver unterrühren (es wird '
            'bitter, wenn es anbrennt), dann sofort Tomaten und Brühe '
            'dazugießen.',
        'Take the kettle off the fire for a moment and stir in the paprika '
            '(it turns bitter if it burns), then pour in the tomatoes and '
            'stock straight away.',
      ),
      Bi(
        'Kartoffeln würfeln und hineingeben, Kessel etwas höher hängen und '
            '20 Minuten köcheln lassen.',
        'Dice the potatoes and add them, hang the kettle a little higher and '
            'simmer for 20 minutes.',
      ),
      Bi(
        'Rindfleisch mit Saft dazugeben, würzen und noch 10 Minuten ziehen '
            'lassen. Es ist schon gar und muss nur heiß werden.',
        'Add the beef with its juice, season and let it heat through for '
            'another 10 minutes. It is already cooked and only needs to get '
            'hot.',
      ),
    ],
    keeps: Bi(
      'Frisch essen; schmeckt aufgewärmt am zweiten Tag noch besser, wenn '
          'die Reste über Nacht kühl stehen. Rindfleisch im Glas hält im '
          'Vorrat zwei bis drei Jahre.',
      'Eat fresh; it tastes even better reheated on day two if the '
          'leftovers are kept cool overnight. Beef in jars or cans keeps two '
          'to three years in your supplies.',
    ),
    note: fireNote,
    history: Bi(
      'Gulasch kommt von den ungarischen Rinderhirten, den gulyás. Sie '
          'kochten Fleisch mit Zwiebeln im Kessel über offenem Feuer und '
          'trockneten es sogar für unterwegs. Paprika kam erst im 18. '
          'Jahrhundert dazu.',
      'Goulash comes from the Hungarian cattle herders, the gulyás. They '
          'cooked meat with onions in a kettle over an open fire and even '
          'dried it for the road. Paprika was only added in the 18th '
          'century.',
    ),
  ),
  Recipe(
    id: 'kettle_pea_soup',
    kind: RecipeKind.campfire,
    vessel: Vessel.kettle,
    title: Bi('Erbsensuppe aus dem Kessel', 'Split pea soup from the kettle'),
    summary: Bi(
      'Getrocknete Erbsen halten jahrelang und werden im Kessel zu einer '
          'dicken, sättigenden Suppe. Ohne Einweichen.',
      'Dried split peas keep for years and turn into a thick, filling soup '
          'in the kettle. No soaking needed.',
    ),
    energy: {CookingEnergy.fire, CookingEnergy.camping, CookingEnergy.stove},
    portions: 6,
    portionLabel: Bi('Teller', 'bowl'),
    lines: [
      RecipeLine(
        Ingredient.splitPeas,
        500,
        Bi('500 g geschälte, halbe Erbsen', '500 g (1.1 lb) split peas'),
      ),
      RecipeLine(
        Ingredient.potatoes,
        500,
        Bi('500 g Kartoffeln', '500 g (1.1 lb) potatoes'),
      ),
      RecipeLine(Ingredient.carrots, 200, Bi('2 Möhren', '2 carrots')),
      RecipeLine(Ingredient.onion, 100, Bi('1 Zwiebel', '1 onion')),
      RecipeLine(Ingredient.oil, 20, Bi('2 EL Öl', '2 tbsp oil')),
      RecipeLine(
        Ingredient.water,
        2500,
        Bi(
          '2,5 l Wasser mit 4 TL Brühe',
          '2.5 l (2½ qt) water with 4 tsp stock powder',
        ),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          'Majoran, Salz, Pfeffer; nach Wunsch Würstchen aus dem Glas',
          'marjoram, salt, pepper; sausages from a jar, optional',
        ),
      ),
    ],
    steps: [
      Bi(
        'Erbsen in einem Sieb abspülen, bis das Wasser klar bleibt.',
        'Rinse the peas in a sieve until the water runs clear.',
      ),
      Bi(
        'Zwiebel im Öl andünsten, Erbsen und Brühe dazugeben und aufkochen. '
            'Den Schaum, der sich oben bildet, mit einem Löffel abschöpfen.',
        'Soften the onion in the oil, add the peas and stock and bring to '
            'the boil. Skim off the foam that forms on top with a spoon.',
      ),
      Bi(
        'Kessel höher hängen, sodass die Suppe nur leise köchelt, und 40 '
            'Minuten garen. Ab und zu bis zum Boden umrühren: Erbsen setzen '
            'sich gern ab und brennen an.',
        'Hang the kettle higher so the soup only simmers gently and cook for '
            '40 minutes. Stir down to the bottom now and then: peas like to '
            'settle and burn.',
      ),
      Bi(
        'Kartoffeln und Möhren würfeln, dazugeben und weitere 20 Minuten '
            'köcheln, bis die Erbsen zerfallen. Würzen.',
        'Dice the potatoes and carrots, add them and simmer for another 20 '
            'minutes until the peas fall apart. Season.',
      ),
    ],
    keeps: Bi(
      'Abgedeckt und kühl zwei Tage; sie dickt beim Stehen nach, dann etwas '
          'Wasser zugeben. Getrocknete Erbsen halten trocken und dunkel '
          'gelagert mehrere Jahre.',
      'Covered and cool for two days; it thickens as it stands, so add a '
          'little water. Dried peas keep for several years stored dry and '
          'dark.',
    ),
    note: fireNote,
    history: Bi(
      'Die Erbswurst, gepresstes Erbsenmehl mit Speck und Gewürzen, wurde '
          '1867 in Berlin erfunden und war im Deutsch-Französischen Krieg '
          'Notverpflegung der Soldaten. Sie gilt als eine der ersten '
          'Fertigsuppen der Welt.',
      'The Erbswurst, a compressed roll of pea flour with bacon and spices, '
          'was invented in Berlin in 1867 and served as an emergency ration '
          'for soldiers in the Franco-Prussian War. It is considered one of '
          'the world’s first instant soups.',
    ),
  ),
  Recipe(
    id: 'kettle_pasta',
    kind: RecipeKind.campfire,
    vessel: Vessel.kettle,
    title: Bi('Nudeln aus einem Topf', 'One-pot pasta'),
    summary: Bi(
      'Nudeln garen direkt in der Tomatensoße. Spart Wasser, Brennstoff und '
          'Abwasch.',
      'The pasta cooks right in the tomato sauce. Saves water, fuel and '
          'washing dishes.',
    ),
    energy: {CookingEnergy.fire, CookingEnergy.camping, CookingEnergy.stove},
    portions: 4,
    portionLabel: Bi('Teller', 'plate'),
    lines: [
      RecipeLine(
        Ingredient.pasta,
        500,
        Bi('500 g kurze Nudeln (Penne, Fusilli)', '500 g (1.1 lb) short pasta'),
      ),
      RecipeLine(
        Ingredient.cannedTomatoes,
        800,
        Bi('2 Dosen gehackte Tomaten', '2 cans chopped tomatoes'),
      ),
      RecipeLine(Ingredient.onion, 100, Bi('1 Zwiebel', '1 onion')),
      RecipeLine(Ingredient.oil, 30, Bi('3 EL Olivenöl', '3 tbsp olive oil')),
      RecipeLine(
        Ingredient.water,
        900,
        Bi(
          '900 ml Wasser mit 2 TL Brühe',
          '900 ml (3¾ cups) water with 2 tsp stock powder',
        ),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          'Knoblauch, Oregano, Salz, Pfeffer',
          'garlic, oregano, salt, pepper',
        ),
      ),
    ],
    steps: [
      Bi(
        'Zwiebel und Knoblauch im Öl glasig dünsten.',
        'Soften the onion and garlic in the oil.',
      ),
      Bi(
        'Tomaten, Brühe, Oregano und die trockenen Nudeln dazugeben, alles '
            'aufkochen.',
        'Add the tomatoes, stock, oregano and the dry pasta and bring '
            'everything to the boil.',
      ),
      Bi(
        'Bei kleiner Hitze 12 bis 15 Minuten köcheln und alle 2 Minuten '
            'umrühren, bis die Nudeln weich sind und die Soße dick ist. Wird '
            'es zu trocken, einen Schluck Wasser nachgießen.',
        'Simmer over low heat for 12 to 15 minutes, stirring every 2 '
            'minutes, until the pasta is soft and the sauce is thick. If it '
            'gets too dry, add a splash of water.',
      ),
    ],
    keeps: Bi(
      'Frisch essen. Trockene Nudeln halten im Vorrat zwei bis drei Jahre, '
          'Dosentomaten ebenso.',
      'Eat fresh. Dry pasta keeps two to three years in your supplies, '
          'canned tomatoes likewise.',
    ),
    note: fireNote,
  ),
  Recipe(
    id: 'bannock',
    kind: RecipeKind.campfire,
    vessel: Vessel.pan,
    title: Bi('Bannock, das Pfannenbrot', 'Bannock, frying-pan bread'),
    summary: Bi(
      'Brot ohne Hefe und ohne Ofen, in 20 Minuten aus der Pfanne. Die '
          'trockene Mischung hält im Beutel monatelang.',
      'Bread without yeast or an oven, ready in 20 minutes from a pan. The '
          'dry mix keeps for months in a bag.',
    ),
    energy: {CookingEnergy.fire, CookingEnergy.camping, CookingEnergy.stove},
    portions: 6,
    portionLabel: Bi('Stück', 'piece'),
    lines: [
      RecipeLine(
        Ingredient.flour,
        300,
        Bi('300 g Mehl', '300 g (2½ cups) flour'),
      ),
      RecipeLine(
        Ingredient.milkPowder,
        30,
        Bi('3 EL Milchpulver', '3 tbsp milk powder'),
      ),
      RecipeLine(
        Ingredient.bakingPowder,
        15,
        Bi('1 Päckchen Backpulver (15 g)', '1 tbsp baking powder (15 g)'),
      ),
      RecipeLine(Ingredient.salt, 5, Bi('1 TL Salz', '1 tsp salt')),
      RecipeLine(Ingredient.oil, 30, Bi('3 EL Öl', '3 tbsp oil')),
      RecipeLine(
        Ingredient.water,
        200,
        Bi('etwa 200 ml Wasser', 'about 200 ml (¾ cup) water'),
      ),
    ],
    steps: [
      Bi(
        'Zu Hause vorbereiten: Mehl, Milchpulver, Backpulver und Salz in '
            'einen Gefrierbeutel füllen und beschriften. So ist die '
            'Backmischung immer griffbereit.',
        'Prepare at home: put the flour, milk powder, baking powder and salt '
            'in a freezer bag and label it. That way the mix is always ready '
            'to go.',
      ),
      Bi(
        'Wasser nach und nach direkt in den Beutel geben und kneten, bis ein '
            'weicher, nicht klebriger Teig entsteht.',
        'Add the water bit by bit straight into the bag and knead until you '
            'have a soft dough that is not sticky.',
      ),
      Bi(
        'Den Teig zu einem 2 cm dicken Fladen in Pfannengröße drücken.',
        'Press the dough into a flat round 2 cm (¾ in) thick, the size of '
            'the pan.',
      ),
      Bi(
        'Öl in der Pfanne über mäßiger Glut erhitzen, nicht über Flammen. '
            'Fladen 8 bis 10 Minuten je Seite backen, bis er goldbraun ist und '
            'beim Klopfen hohl klingt.',
        'Heat the oil in the pan over moderate coals, not flames. Bake the '
            'round for 8 to 10 minutes per side until golden and it sounds '
            'hollow when tapped.',
      ),
    ],
    keeps: Bi(
      'Die trockene Mischung hält im verschlossenen Beutel 6 Monate. Das '
          'fertige Brot frisch essen oder am selben Tag.',
      'The dry mix keeps for 6 months in a sealed bag. Eat the bread fresh '
          'or the same day.',
    ),
    note: fireNote,
    history: Bi(
      'Bannock kam mit schottischen Pelzhändlern nach Kanada. Dort wurde es '
          'zum Brot der Trapper, Kanufahrer und der indigenen Völker, weil '
          'Mehl, Fett und Backpulver leicht sind und nicht verderben.',
      'Bannock came to Canada with Scottish fur traders. It became the bread '
          'of trappers, canoeists and Indigenous peoples, because flour, fat '
          'and baking powder are light and do not spoil.',
    ),
  ),
  Recipe(
    id: 'pan_fried_potatoes',
    kind: RecipeKind.campfire,
    vessel: Vessel.pan,
    title: Bi('Bratkartoffeln aus der Eisenpfanne', 'Skillet fried potatoes'),
    summary: Bi(
      'Am Vortag gekochte Kartoffeln, in der Gusseisenpfanne über der Glut '
          'knusprig gebraten. Einfach, billig und satt machend.',
      'Potatoes boiled the day before, fried crisp in a cast-iron skillet '
          'over the coals. Simple, cheap and filling.',
    ),
    energy: {CookingEnergy.fire, CookingEnergy.camping, CookingEnergy.stove},
    portions: 3,
    portionLabel: Bi('Teller', 'plate'),
    lines: [
      RecipeLine(
        Ingredient.potatoes,
        1000,
        Bi(
          '1 kg festkochende Kartoffeln, am Vortag gekocht',
          '1 kg (2.2 lb) waxy potatoes, boiled the day before',
        ),
      ),
      RecipeLine(Ingredient.onion, 200, Bi('2 Zwiebeln', '2 onions')),
      RecipeLine(
        Ingredient.oil,
        50,
        Bi('5 EL Öl oder Schmalz', '5 tbsp oil or lard'),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          'Salz, Pfeffer, Kümmel oder Majoran',
          'salt, pepper, caraway or marjoram',
        ),
      ),
    ],
    steps: [
      Bi(
        'Die kalten Kartoffeln pellen und in 5 mm dicke Scheiben schneiden. '
            'Kalt zerfallen sie nicht.',
        'Peel the cold potatoes and cut them into slices 5 mm (¼ in) thick. '
            'Cold potatoes do not fall apart.',
      ),
      Bi(
        'Die Pfanne auf dem Rost über gleichmäßiger Glut 5 Minuten '
            'vorheizen, dann das Öl hinein. Es ist heiß genug, wenn es leicht '
            'Schlieren zieht.',
        'Preheat the skillet on the grate over even coals for 5 minutes, '
            'then add the oil. It is hot enough when it shimmers.',
      ),
      Bi(
        'Kartoffeln in einer Lage hineinlegen und 8 Minuten nicht bewegen, '
            'damit sich eine Kruste bildet. Dann wenden.',
        'Lay the potatoes in a single layer and leave them alone for 8 '
            'minutes so a crust forms. Then turn them.',
      ),
      Bi(
        'Zwiebelringe dazugeben und weitere 8 bis 10 Minuten braten, bis '
            'alles goldbraun ist. Erst zum Schluss salzen.',
        'Add the onion rings and fry for another 8 to 10 minutes until '
            'everything is golden. Salt only at the end.',
      ),
    ],
    keeps: Bi(
      'Frisch essen. Gekochte Kartoffeln halten abgedeckt im Kühlen zwei '
          'bis drei Tage, rohe kühl und dunkel mehrere Monate.',
      'Eat fresh. Boiled potatoes keep covered and cool for two to three '
          'days, raw ones for several months cool and dark.',
    ),
    note: fireNote,
  ),
];
