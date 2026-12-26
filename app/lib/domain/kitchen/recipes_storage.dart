import '../../l10n/bi.dart';
import 'recipe.dart';

// Selbst gemacht und lange haltbar: Knäckebrot, Fruchtleder und Suppe im
// Glas als Fertigmischung. Eigene Rezepte der App; Kalorien rechnet die
// App aus den Zutaten.

const storageRecipes = <Recipe>[
  Recipe(
    id: 'crispbread',
    kind: RecipeKind.bar,
    title: Bi('Knäckebrot mit Saaten', 'Seeded crispbread'),
    summary: Bi(
      'Hauchdünn und knusprig gebacken. Hält luftdicht monatelang und ersetzt '
          'frisches Brot, wenn der Bäcker zu ist.',
      'Baked wafer-thin and crisp. Keeps for months airtight and replaces '
          'fresh bread when the bakery is closed.',
    ),
    energy: {CookingEnergy.oven},
    portions: 20,
    portionLabel: Bi('Scheibe', 'cracker'),
    lines: [
      RecipeLine(
        Ingredient.ryeFlour,
        150,
        Bi('150 g Roggenmehl (Type 1150)', '150 g (1¼ cups) rye flour'),
      ),
      RecipeLine(
        Ingredient.oats,
        100,
        Bi('100 g Haferflocken', '100 g (1 cup) rolled oats'),
      ),
      RecipeLine(
        Ingredient.sunflowerSeeds,
        100,
        Bi(
          '100 g Sonnenblumenkerne (oder Sesam, Leinsamen)',
          '100 g (¾ cup) sunflower seeds (or sesame, flax)',
        ),
      ),
      RecipeLine(Ingredient.oil, 50, Bi('5 EL Öl', '5 tbsp oil')),
      RecipeLine(Ingredient.salt, 8, Bi('1½ TL Salz', '1½ tsp salt')),
      RecipeLine(
        Ingredient.water,
        300,
        Bi('300 ml heißes Wasser', '300 ml (1¼ cups) hot water'),
      ),
    ],
    steps: [
      Bi(
        'Alle Zutaten verrühren und 10 Minuten quellen lassen. Der Teig ist '
            'eher ein dicker Brei, das ist richtig so.',
        'Stir all the ingredients together and leave for 10 minutes to '
            'swell. The dough is more like a thick porridge, which is right.',
      ),
      Bi(
        'Auf zwei Bleche mit Backpapier so dünn wie möglich verstreichen, '
            'etwa 2 mm. Je dünner, desto knuspriger und haltbarer.',
        'Spread it as thinly as possible over two baking sheets lined with '
            'parchment paper, about 2 mm (1/16 in). The thinner, the crisper and '
            'the longer it keeps.',
      ),
      Bi(
        'Bei 160 °C Umluft 15 Minuten backen, dann mit einem Messer in '
            'Stücke schneiden.',
        'Bake at 160 °C (320 °F) with the fan on for 15 minutes, then cut it '
            'into pieces with a knife.',
      ),
      Bi(
        'Weitere 40 bis 50 Minuten backen, bis alles trocken und hart ist. '
            'Im ausgeschalteten Ofen mit einem Kochlöffel in der Tür '
            'auskühlen lassen.',
        'Bake for another 40 to 50 minutes until everything is dry and hard. '
            'Let it cool in the switched-off oven with a wooden spoon in the '
            'door.',
      ),
    ],
    keeps: Bi(
      'Ganz trocken in Blechdose oder Glas zwei bis drei Monate. Wird es '
          'weich, 10 Minuten bei 150 °C nachbacken.',
      'Completely dry in a tin or jar for two to three months. If it goes '
          'soft, bake it again for 10 minutes at 150 °C (300 °F).',
    ),
    history: Bi(
      'In Schweden wurde Knäckebrot schon vor 1.500 Jahren gebacken: '
          'zweimal im Jahr, mit einem Loch in der Mitte, und auf Stangen '
          'unter der Decke aufgefädelt. So hielt es bis zur nächsten Ernte.',
      'Crispbread was baked in Sweden as long as 1,500 years ago: twice a '
          'year, with a hole in the middle, threaded on poles under the '
          'ceiling. That way it lasted until the next harvest.',
    ),
  ),
  Recipe(
    id: 'fruit_leather',
    kind: RecipeKind.preserve,
    method: PreserveMethod.dry,
    title: Bi(
      'Fruchtleder aus Apfel und Pflaume',
      'Apple and plum fruit leather',
    ),
    summary: Bi(
      'Fruchtmus, dünn getrocknet, bis es sich wie Leder rollen lässt. Ein '
          'Obstsnack ohne Zucker, der monatelang hält.',
      'Fruit purée dried thin until it rolls up like leather. A fruit snack '
          'without added sugar that keeps for months.',
    ),
    energy: {CookingEnergy.oven, CookingEnergy.stove},
    portions: 12,
    portionLabel: Bi('Streifen', 'strip'),
    lines: [
      RecipeLine(
        Ingredient.apples,
        1000,
        Bi('1 kg Äpfel', '1 kg (2.2 lb) apples'),
      ),
      RecipeLine(
        Ingredient.plums,
        500,
        Bi('500 g Pflaumen', '500 g (1.1 lb) plums'),
      ),
      RecipeLine(
        Ingredient.lemonJuice,
        30,
        Bi('Saft einer halben Zitrone', 'juice of half a lemon'),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi('1 TL Zimt nach Wunsch', '1 tsp cinnamon, optional'),
      ),
    ],
    steps: [
      Bi(
        'Äpfel entkernen, Pflaumen entsteinen, alles klein schneiden und mit '
            'einem Schluck Wasser 15 Minuten weich kochen.',
        'Core the apples, pit the plums, chop everything and cook with a '
            'splash of water for 15 minutes until soft.',
      ),
      Bi(
        'Fein pürieren, Zitronensaft und Zimt einrühren. Das Mus soll dick '
            'sein, sonst noch etwas einkochen.',
        'Purée finely and stir in the lemon juice and cinnamon. The purée '
            'should be thick; if not, cook it down a little more.',
      ),
      Bi(
        'Auf ein Blech mit Backpapier gleichmäßig 3 bis 4 mm dick '
            'verstreichen. Am Rand etwas dicker, dort trocknet es schneller.',
        'Spread it evenly 3 to 4 mm (⅛ in) thick over a baking sheet lined '
            'with parchment paper. Slightly thicker at the edges, which dry '
            'faster.',
      ),
      Bi(
        'Bei 60 bis 70 °C Umluft 6 bis 8 Stunden trocknen, Kochlöffel in die '
            'Ofentür klemmen. Fertig ist es, wenn es nicht mehr klebt und sich '
            'als Ganzes vom Papier lösen lässt.',
        'Dry at 60 to 70 °C (140 to 160 °F) with the fan on for 6 to 8 hours '
            'with a wooden spoon in the oven door. It is done when it is no '
            'longer sticky and peels off the paper in one piece.',
      ),
      Bi(
        'Mit dem Papier in Streifen schneiden und aufrollen.',
        'Cut it into strips with the paper and roll them up.',
      ),
    ],
    keeps: Bi(
      'Luftdicht, kühl und dunkel sechs Monate bis ein Jahr. Bilden sich '
          'Flecken oder riecht es muffig, wegwerfen.',
      'Airtight, cool and dark for six months to a year. If spots appear or '
          'it smells musty, throw it away.',
    ),
    history: Bi(
      'Getrocknetes Fruchtmus kennt man rund ums Mittelmeer und im Nahen '
          'Osten seit Jahrhunderten, etwa als Aprikosenleder Qamar al-Din, '
          'das im Fastenmonat Ramadan bis heute beliebt ist.',
      'Dried fruit purée has been known around the Mediterranean and in the '
          'Middle East for centuries, for example as the apricot leather '
          'qamar al-din, still popular during Ramadan.',
    ),
  ),
  Recipe(
    id: 'soup_in_jar',
    kind: RecipeKind.pantry,
    title: Bi('Linsensuppe im Glas', 'Lentil soup in a jar'),
    summary: Bi(
      'Fertigmischung zum Verschenken oder für den Notvorrat: alle trockenen '
          'Zutaten geschichtet im Glas. Nur Wasser dazu und 20 Minuten '
          'kochen.',
      'A ready-made mix to give away or keep in your emergency supplies: all '
          'the dry ingredients layered in a jar. Just add water and cook for '
          '20 minutes.',
    ),
    energy: {CookingEnergy.camping, CookingEnergy.stove, CookingEnergy.fire},
    portions: 3,
    portionLabel: Bi('Teller', 'bowl'),
    lines: [
      RecipeLine(
        Ingredient.redLentils,
        200,
        Bi('200 g rote Linsen', '200 g (1 cup) red lentils'),
      ),
      RecipeLine(
        Ingredient.rice,
        100,
        Bi('100 g Langkornreis', '100 g (½ cup) long-grain rice'),
      ),
      RecipeLine(
        Ingredient.spices,
        0,
        Bi(
          '2 EL getrocknete Zwiebeln, 1 EL Suppengemüse getrocknet, 1 TL '
              'Paprika, 1 TL Kreuzkümmel',
          '2 tbsp dried onion, 1 tbsp dried soup vegetables, 1 tsp paprika, '
              '1 tsp cumin',
        ),
      ),
      RecipeLine(
        Ingredient.salt,
        0,
        Bi('3 TL Gemüsebrühe (Pulver)', '3 tsp vegetable stock powder'),
      ),
      RecipeLine(
        Ingredient.water,
        1200,
        Bi('zum Kochen: 1,2 l Wasser', 'to cook: 1.2 l (5 cups) water'),
      ),
    ],
    steps: [
      Bi(
        'Ein sauberes, trockenes 500-ml-Glas nehmen. Zuerst Brühe und '
            'Gewürze, dann Linsen, getrocknetes Gemüse und Reis einschichten. '
            'Die Schichten sehen schön aus und das Glas wird voll.',
        'Take a clean, dry 500 ml (pint) jar. Layer in the stock and spices '
            'first, then the lentils, dried vegetables and rice. The layers '
            'look good and fill the jar.',
      ),
      Bi(
        'Fest verschließen und ein Etikett aufkleben: Inhalt, Datum und '
            '„Mit 1,2 l Wasser 20 Minuten kochen“.',
        'Close it tightly and add a label: contents, date and “Cook with '
            '1.2 l (5 cups) of water for 20 minutes”.',
      ),
      Bi(
        'Zum Kochen den Inhalt in 1,2 l kochendes Wasser geben, umrühren und '
            '20 Minuten bei kleiner Hitze köcheln, bis Linsen und Reis weich '
            'sind. Mit Deckel spart das Brennstoff.',
        'To cook, tip the contents into 1.2 l (5 cups) of boiling water, '
            'stir and simmer over low heat for 20 minutes until the lentils '
            'and rice are soft. A lid saves fuel.',
      ),
    ],
    keeps: Bi(
      'Dunkel und trocken gelagert ein Jahr. Das kürzeste Haltbarkeitsdatum '
          'der Zutaten zählt; schreib es aufs Etikett.',
      'Stored dark and dry, one year. The shortest best-before date of the '
          'ingredients counts; write it on the label.',
    ),
    note: Bi(
      'Campingkocher nur dort benutzen, wo der Hersteller es erlaubt, und '
          'immer bei offenem Fenster: Beim Verbrennen entsteht '
          'Kohlenmonoxid.',
      'Only use a camping stove where the maker allows it, and always with '
          'a window open: burning produces carbon monoxide.',
    ),
  ),
];
