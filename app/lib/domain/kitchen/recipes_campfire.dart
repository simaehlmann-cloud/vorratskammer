import '../../l10n/bi.dart';
import 'recipe.dart';

// Kochen über offenem Feuer: Stockbrot, Dutch Oven und Feuertopf am
// Dreibein. Eigene Rezepte der App; Kalorien rechnet die App aus den
// Zutaten. Die Sicherheitsregeln fürs Feuer stehen im Ratgeber draußen
// (outdoor_guide.dart), damit sie nur einmal gepflegt werden.

const fireNote = Bi(
  'Nur in einer Feuerschale oder an einer erlaubten Feuerstelle, mit '
      'Abstand zu Haus, Hecke und Wald. Bei Waldbrandgefahr oder Feuerverbot '
      'bleibt das Feuer aus. Ein Eimer Wasser steht immer daneben.',
  'Only in a fire pit or at a permitted fireplace, away from the house, '
      'hedges and woods. When there is a fire danger warning or a burn ban, '
      'no fire. Always keep a bucket of water next to it.',
);

const campfireRecipes = <Recipe>[
  Recipe(
    id: 'stick_bread',
    kind: RecipeKind.campfire,
    title: Bi('Stockbrot', 'Campfire bread on a stick'),
    summary: Bi(
      'Hefeteig am Stock über der Glut gebacken. Macht satt und Kindern '
          'besonders Spaß.',
      'Yeast dough baked on a stick over the embers. Filling, and children '
          'love it.',
    ),
    vessel: Vessel.pan,
    energy: {CookingEnergy.fire},
    portions: 10,
    portionLabel: Bi('Stockbrot', 'stick'),
    lines: [
      RecipeLine(
        Ingredient.flour,
        500,
        Bi('500 g Mehl (Type 550)', '500 g (4 cups) all-purpose flour'),
      ),
      RecipeLine(
        Ingredient.yeast,
        7,
        Bi('1 Päckchen Trockenhefe (7 g)', '1 packet dry yeast (7 g / ¼ oz)'),
      ),
      RecipeLine(Ingredient.sugar, 5, Bi('1 TL Zucker', '1 tsp sugar')),
      RecipeLine(Ingredient.salt, 8, Bi('1½ TL Salz', '1½ tsp salt')),
      RecipeLine(
        Ingredient.water,
        280,
        Bi(
          '280 ml lauwarmes Wasser',
          '280 ml (1 cup plus 3 tbsp) lukewarm water',
        ),
      ),
      RecipeLine(Ingredient.oil, 30, Bi('3 EL Öl', '3 tbsp oil')),
    ],
    steps: [
      Bi(
        'Mehl, Hefe, Zucker und Salz mischen, Wasser und Öl dazugeben und '
            '5 Minuten zu einem glatten Teig kneten.',
        'Mix the flour, yeast, sugar and salt, add the water and oil and '
            'knead for 5 minutes into a smooth dough.',
      ),
      Bi(
        'Abgedeckt an einem warmen Ort 45 bis 60 Minuten gehen lassen. Ohne '
            'Hefe geht es auch: 1 Päckchen Backpulver statt Hefe, dann sofort '
            'weitermachen.',
        'Leave covered in a warm place for 45 to 60 minutes to rise. Without '
            'yeast it works too: use 1 packet (15 g) of baking powder instead '
            'and carry on straight away.',
      ),
      Bi(
        'Stöcke suchen: frisch, fingerdick, etwa 1 m lang, von ungiftigen '
            'Bäumen wie Hasel oder Weide. Keine Eibe, keinen Goldregen, '
            'keinen Oleander. Das vordere Ende 20 cm entrinden.',
        'Find sticks: green, finger-thick, about 1 m (3 ft) long, from '
            'non-toxic trees such as hazel or willow. No yew, laburnum or '
            'oleander. Strip the bark from the last 20 cm (8 in).',
      ),
      Bi(
        'Teig in 10 Stücke teilen, jedes zu einer langen Rolle formen und '
            'spiralförmig um das Stockende wickeln. Die Enden gut andrücken.',
        'Divide the dough into 10 pieces, roll each into a long rope and '
            'wind it in a spiral around the end of a stick. Press the ends on '
            'firmly.',
      ),
      Bi(
        'Über die Glut halten, nicht in die Flammen, und langsam drehen. '
            'Nach 10 bis 15 Minuten ist es goldbraun und klingt beim Klopfen '
            'hohl.',
        'Hold it over the embers, not in the flames, and turn it slowly. '
            'After 10 to 15 minutes it is golden brown and sounds hollow when '
            'tapped.',
      ),
    ],
    keeps: Bi(
      'Frisch vom Feuer essen. Die trockenen Zutaten lassen sich als '
          'Backmischung im Glas monatelang lagern; dann nur noch Wasser und '
          'Öl dazugeben.',
      'Eat fresh from the fire. The dry ingredients can be stored as a '
          'baking mix in a jar for months; then you only add water and oil.',
    ),
    note: fireNote,
    history: Bi(
      'Brot am Stock über dem Feuer zu backen, ist uralt. Als Stockbrot kennt '
          'man es heute vor allem vom Zeltlager der Pfadfinder und von '
          'Sommerabenden am Lagerfeuer.',
      'Baking bread on a stick over a fire is ancient. Today it is best '
          'known from scout camps and summer evenings around the campfire.',
    ),
  ),
  Recipe(
    id: 'dutch_oven_bread',
    kind: RecipeKind.campfire,
    title: Bi('Brot aus dem Dutch Oven', 'Dutch oven bread'),
    summary: Bi(
      'Ein ganzes Brot mit Kruste, gebacken mit Glut unter und auf dem '
          'Deckel.',
      'A whole crusty loaf, baked with coals below and on top of the lid.',
    ),
    vessel: Vessel.dutchOven,
    dutchOven: DutchOvenHeat(celsius: 180, minutes: 45, mode: HeatMode.bake),
    energy: {CookingEnergy.fire, CookingEnergy.oven},
    portions: 12,
    portionLabel: Bi('Scheibe', 'slice'),
    lines: [
      RecipeLine(
        Ingredient.flour,
        500,
        Bi('500 g Mehl (Type 550 oder 1050)', '500 g (4 cups) bread flour'),
      ),
      RecipeLine(
        Ingredient.yeast,
        7,
        Bi('1 Päckchen Trockenhefe (7 g)', '1 packet dry yeast (7 g / ¼ oz)'),
      ),
      RecipeLine(Ingredient.salt, 10, Bi('2 TL Salz', '2 tsp salt')),
      RecipeLine(
        Ingredient.water,
        350,
        Bi('350 ml lauwarmes Wasser', '350 ml (1½ cups) lukewarm water'),
      ),
    ],
    steps: [
      Bi(
        'Alle Zutaten zu einem weichen Teig kneten und abgedeckt 1 bis 2 '
            'Stunden gehen lassen, bis er sich verdoppelt hat.',
        'Knead all the ingredients into a soft dough and leave it covered '
            'for 1 to 2 hours until it has doubled in size.',
      ),
      Bi(
        'Zu einem runden Laib formen, auf Backpapier in den Dutch Oven '
            'setzen, Deckel drauf und noch 20 Minuten gehen lassen.',
        'Shape into a round loaf, place it on parchment paper in the Dutch '
            'oven, put the lid on and let it rise for another 20 minutes.',
      ),
      Bi(
        'Hitze einstellen: Für etwa 180 °C rechnet man so viele Briketts wie '
            'der doppelte Durchmesser in Zoll, beim 12-Zoll-Topf (ca. 30 cm) '
            'also 24. Zum Backen ein Drittel darunter (8), zwei Drittel auf '
            'den Deckel (16).',
        'Set the heat: for about 350 °F (180 °C), use as many briquettes as '
            'twice the diameter in inches, so 24 for a 12-inch pot. For '
            'baking, one third below (8) and two thirds on the lid (16).',
      ),
      Bi(
        '40 bis 50 Minuten backen. Alle 15 Minuten Topf und Deckel jeweils '
            'eine Vierteldrehung gegeneinander drehen, damit nichts '
            'anbrennt. Fertig ist es, wenn es beim Klopfen auf den Boden hohl '
            'klingt.',
        'Bake for 40 to 50 minutes. Every 15 minutes, turn the pot and the '
            'lid a quarter turn in opposite directions so nothing burns. It '
            'is done when it sounds hollow when tapped on the bottom.',
      ),
      Bi(
        'Deckel mit dem Deckelheber abnehmen, nie mit bloßen Händen: '
            'Gusseisen wird sehr heiß. Lederhandschuhe tragen.',
        'Lift the lid with a lid lifter, never with bare hands: cast iron '
            'gets extremely hot. Wear leather gloves.',
      ),
    ],
    keeps: Bi(
      'In ein Tuch gewickelt zwei bis drei Tage. Altbackenes Brot in '
          'Scheiben trocknen, dann hält es als Zwieback viele Wochen.',
      'Wrapped in a cloth, two to three days. Dry stale bread in slices; '
          'as rusks it keeps for many weeks.',
    ),
    note: fireNote,
    history: Bi(
      'Gusseiserne Töpfe mit Füßen und Deckelrand für Glut gab es schon im '
          '18. Jahrhundert. Im amerikanischen Westen wurden sie zum '
          'Standardgerät der Planwagen und Siedler; in Deutschland nennt man '
          'sie heute meist Dutch Oven oder Feuertopf.',
      'Cast-iron pots with legs and a rimmed lid for coals existed as early '
          'as the 18th century. In the American West they became standard '
          'equipment for wagon trains and settlers; in Germany they are now '
          'usually called Dutch oven or Feuertopf.',
    ),
  ),
  Recipe(
    id: 'dutch_oven_chili',
    kind: RecipeKind.campfire,
    title: Bi('Bohnentopf aus dem Dutch Oven', 'Dutch oven bean pot'),
    summary: Bi(
      'Kräftiger Eintopf nur aus Dosen und Zwiebeln, der ganz nebenbei in der '
          'Glut schmort.',
      'A hearty stew made only from cans and onions that simmers away in '
          'the embers.',
    ),
    vessel: Vessel.dutchOven,
    dutchOven: DutchOvenHeat(celsius: 160, minutes: 40, mode: HeatMode.stew),
    energy: {CookingEnergy.fire, CookingEnergy.camping, CookingEnergy.stove},
    portions: 4,
    portionLabel: Bi('Teller', 'bowl'),
    lines: [
      RecipeLine(
        Ingredient.kidneyBeans,
        500,
        Bi(
          '2 Dosen Kidneybohnen (je 250 g abgetropft)',
          '2 cans kidney beans (250 g / 9 oz each, drained)',
        ),
      ),
      RecipeLine(
        Ingredient.cannedTomatoes,
        800,
        Bi(
          '2 Dosen gehackte Tomaten (je 400 g)',
          '2 cans chopped tomatoes '
              '(400 g / 14 oz each)',
        ),
      ),
      RecipeLine(
        Ingredient.corn,
        280,
        Bi(
          '1 Dose Mais (280 g abgetropft)',
          '1 can corn (280 g / 10 oz drained)',
        ),
      ),
      RecipeLine(
        Ingredient.onion,
        200,
        Bi('2 Zwiebeln, gewürfelt', '2 onions, diced'),
      ),
      RecipeLine(Ingredient.oil, 30, Bi('3 EL Öl', '3 tbsp oil')),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          '2 TL Paprikapulver, 1 TL Kreuzkümmel, Chili, Salz, Pfeffer',
          '2 tsp paprika, 1 tsp cumin, chili, salt, pepper',
        ),
      ),
    ],
    steps: [
      Bi(
        'Dutch Oven mit etwa drei Vierteln der Glut darunter erhitzen, Öl '
            'hinein und die Zwiebeln glasig braten.',
        'Heat the Dutch oven with about three quarters of the coals underneath, '
            'add the oil and fry the onions until translucent.',
      ),
      Bi(
        'Gewürze kurz mitrösten, dann Bohnen, Mais und Tomaten dazugeben.',
        'Briefly toast the spices, then add the beans, corn and tomatoes.',
      ),
      Bi(
        'Deckel auflegen, ein paar Briketts obenauf, und 30 bis 45 Minuten '
            'köcheln lassen. Zum Köcheln gehört mehr Glut unter den Topf '
            'als auf den Deckel. Gelegentlich umrühren.',
        'Put on the lid with a few briquettes on top and let it simmer for '
            '30 to 45 minutes. For simmering, more coals go under the pot than '
            'on the lid. Stir now and then.',
      ),
      Bi(
        'Mit Stockbrot, Pfannenbrot oder Reis essen.',
        'Serve with campfire bread, flatbread or rice.',
      ),
    ],
    keeps: Bi(
      'Frisch essen. Die Dosen halten im Vorrat zwei bis drei Jahre, '
          'Zwiebeln kühl, dunkel und luftig mehrere Monate.',
      'Eat fresh. The cans keep two to three years in your supplies, onions '
          'several months stored cool, dark and airy.',
    ),
    note: fireNote,
  ),
  Recipe(
    id: 'kettle_soup',
    kind: RecipeKind.campfire,
    title: Bi('Kartoffelsuppe aus dem Kessel', 'Potato soup from the kettle'),
    summary: Bi(
      'Für viele Leute auf einmal: im Kessel am Dreibein über dem Feuer, wie '
          'früher bei der Feldküche.',
      'For a crowd at once: in a kettle hanging from a tripod over the '
          'fire, like an old field kitchen.',
    ),
    vessel: Vessel.kettle,
    energy: {CookingEnergy.fire, CookingEnergy.camping, CookingEnergy.stove},
    portions: 6,
    portionLabel: Bi('Teller', 'bowl'),
    lines: [
      RecipeLine(
        Ingredient.potatoes,
        1500,
        Bi('1,5 kg Kartoffeln', '1.5 kg (3.3 lb) potatoes'),
      ),
      RecipeLine(
        Ingredient.carrots,
        300,
        Bi('300 g Möhren', '300 g (10 oz) carrots'),
      ),
      RecipeLine(Ingredient.onion, 200, Bi('2 Zwiebeln', '2 onions')),
      RecipeLine(Ingredient.oil, 20, Bi('2 EL Öl', '2 tbsp oil')),
      RecipeLine(
        Ingredient.water,
        2000,
        Bi(
          '2 l Wasser mit 4 TL Gemüsebrühe (Pulver)',
          '2 l (2 qt) water with 4 tsp vegetable stock powder',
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
        'Kartoffeln und Möhren schälen und würfeln, Zwiebeln hacken.',
        'Peel and dice the potatoes and carrots, chop the onions.',
      ),
      Bi(
        'Den Kessel am Dreibein so hoch hängen, dass die Flammen den Boden '
            'gerade erreichen. Höher hängen heißt weniger Hitze, tiefer mehr.',
        'Hang the kettle on the tripod so the flames just reach its bottom. '
            'Hanging it higher means less heat, lower means more.',
      ),
      Bi(
        'Öl und Zwiebeln in den Kessel geben und andünsten, dann Gemüse und '
            'Brühe dazu.',
        'Put the oil and onions in the kettle and sweat them, then add the '
            'vegetables and stock.',
      ),
      Bi(
        'Zugedeckt 25 bis 30 Minuten köcheln, bis die Kartoffeln weich sind. '
            'Mit einem Holzlöffel umrühren und einen Teil zerdrücken, damit die '
            'Suppe sämig wird. Würstchen die letzten 5 Minuten mitziehen '
            'lassen.',
        'Simmer covered for 25 to 30 minutes until the potatoes are soft. '
            'Stir with a wooden spoon and mash some of it so the soup gets '
            'creamy. Let the sausages warm through for the last 5 minutes.',
      ),
    ],
    keeps: Bi(
      'Frisch essen; Reste kühl stellen und am nächsten Tag durcherhitzen. '
          'Kartoffeln lagern dunkel und kühl (4 bis 8 °C) mehrere Monate.',
      'Eat fresh; chill leftovers and reheat thoroughly the next day. '
          'Potatoes keep for several months stored dark and cool (4 to 8 °C, '
          '40 to 46 °F).',
    ),
    note: fireNote,
    history: Bi(
      'Ein Kessel über offenem Feuer war über Jahrhunderte die Küche schlechthin. '
          'Gulaschkanonen und Feldküchen versorgten später ganze Kompanien '
          'mit Eintopf aus einem einzigen großen Topf.',
      'For centuries, a kettle over an open fire simply was the kitchen. '
          'Later, field kitchens fed whole companies with stew from a single '
          'big pot.',
    ),
  ),
];
