import '../../l10n/bi.dart';
import '../kitchen/kitchen_guide.dart';

// Ratgeber zu Grill, Aggregat, Regentonne und Feuerlöscher. Kurz halten:
// Wer hier nachliest, hat vielleicht gerade keinen Strom.

const grillCooking = GuideSection(
  id: 'grill_cooking',
  title: Bi('Kochen auf dem Grill', 'Cooking on the grill'),
  paragraphs: [
    Bi(
      'Töpfe und Pfannen ganz aus Metall nehmen, denn Kunststoffgriffe '
          'schmelzen. Deckel auf den Topf und Haube zu: So kocht es schneller '
          'und braucht weniger Gas.',
      'Use pots and pans made entirely of metal, because plastic handles '
          'melt. Put the lid on the pot and close the hood: it cooks faster '
          'and uses less gas.',
    ),
    Bi(
      'Plant Mahlzeiten, bei denen alles in einem Topf gart, und kocht Wasser '
          'gleich für die Thermoskanne mit. Zuerst kommt auf den Tisch, was '
          'im Kühlschrank ohne Strom verderben würde.',
      'Plan meals that cook in one pot and boil extra water for a thermos '
          'while you are at it. Eat first what would spoil in the fridge '
          'without power.',
    ),
    Bi(
      'Holzkohle glüht noch viele Stunden nach. Asche erst nach einem Tag und '
          'nur in einen Metalleimer mit Deckel leeren, der im Freien steht. '
          'Auch ein fast erloschener Grill gehört nie in die Wohnung.',
      'Charcoal keeps glowing for many hours. Wait a day before emptying the '
          'ashes, and only into a metal bucket with a lid that stands '
          'outdoors. Never bring a grill inside, even if it seems to be out.',
    ),
  ],
);

const propaneCheck = GuideSection(
  id: 'propane_check',
  title: Bi('Gasflasche anschließen und prüfen', 'Connecting the propane tank'),
  paragraphs: [
    Bi(
      'Vor dem Anschließen alle Flammen aus. Danach Seifenwasser auf die '
          'Verbindungen streichen und das Ventil öffnen: Steigen Blasen auf, '
          'ist die Stelle undicht. Ventil schließen und nachziehen. Nie mit '
          'dem Feuerzeug suchen.',
      'Put out all flames before connecting. Then brush soapy water on the '
          'connections and open the valve: rising bubbles mean a leak. Close '
          'the valve and tighten the connection. Never look for a leak with a '
          'lighter.',
    ),
    Bi(
      'Schlauch auf Risse prüfen, auf dem Aufdruck steht das Baujahr. Nach '
          'dem Kochen immer das Ventil an der Flasche schließen. Wie voll sie '
          'ist, zeigt die Waage: Das Leergewicht steht auf der Flasche.',
      'Check the hose for cracks; the year it was made is printed on it. '
          'Always close the valve on the tank after cooking. A scale shows how '
          'full it is: the empty weight is stamped on the tank.',
    ),
  ],
);

/// CDC „Use a Generator Safely“ (20 Fuß); Land Steiermark, Infobroschüre
/// Notstromaggregate 2023 (mindestens 3 m). Hier gilt der größere Abstand.
const generatorPlacement = GuideSection(
  id: 'generator_placement',
  title: Bi('Richtig aufstellen', 'Where to put it'),
  paragraphs: [
    Bi(
      'Das Abgas enthält Kohlenmonoxid. Man riecht es nicht, und es tötet in '
          'Minuten. Das Aggregat steht deshalb immer im Freien, mindestens '
          '6 Meter von Fenstern, Türen und Lüftungen entfernt. Garage, '
          'Carport, Balkon und überdachter Eingang sind tabu, auch bei '
          'offenem Tor.',
      'The exhaust contains carbon monoxide. You cannot smell it, and it kills '
          'within minutes. The generator therefore always stands outdoors, at '
          'least 20 feet (6 m) from windows, doors and vents. Garages, '
          'carports, balconies and covered entrances are off limits, even '
          'with the door open.',
    ),
    Bi(
      'Auf ebenen, festen Boden stellen, weg von Holzwänden und trockenem '
          'Gras, und vor Regen schützen, ohne es einzuhausen. Im Haus warnt '
          'ein Kohlenmonoxid-Melder mit Batterie.',
      'Place it on level, firm ground, away from wooden walls and dry grass, '
          'and shield it from rain without boxing it in. Inside the house, a '
          'battery-powered carbon monoxide alarm warns you.',
    ),
    Bi(
      'Kopfschmerzen, Schwindel oder Übelkeit? Sofort alle ins Freie und den '
          'Notruf wählen.',
      'Headache, dizziness or nausea? Get everyone outside at once and call '
          'the emergency number.',
    ),
  ],
  source: Bi(
    'Quellen: CDC, Use a Generator Safely; Land Steiermark, Infobroschüre '
        'Notstromaggregate (2023).',
    'Sources: CDC, Use a Generator Safely; State of Styria, brochure on '
        'emergency generators (2023).',
  ),
);

const generatorUse = GuideSection(
  id: 'generator_use',
  title: Bi('Anschließen, tanken, testen', 'Connecting, refueling, testing'),
  paragraphs: [
    Bi(
      'Geräte direkt am Aggregat anstecken, mit einem Verlängerungskabel für '
          'draußen (H07RN-F). Nie über eine Steckdose ins Hausnetz '
          'einspeisen: Das ist lebensgefährlich, auch für die Leute, die '
          'gerade die Leitung reparieren.',
      'Plug devices straight into the generator, using a heavy-duty outdoor '
          'extension cord. Never feed power into the house through a wall '
          'outlet: that can kill, including the people repairing the lines.',
    ),
    Bi(
      'Zusammenrechnen, was gleichzeitig läuft. Kühlschrank und Pumpe '
          'brauchen beim Anlaufen ein Mehrfaches ihrer Leistung. Für '
          'Computer und Ladegeräte eignet sich ein Aggregat mit Inverter.',
      'Add up everything that runs at the same time. Fridges and pumps draw '
          'several times their rated power when they start. For computers and '
          'chargers, choose an inverter generator.',
    ),
    Bi(
      'Zum Tanken ausschalten und abkühlen lassen. Benzin auf heißem Metall '
          'entzündet sich. Alle paar Monate eine halbe Stunde unter Last '
          'laufen lassen und Öl und Kraftstoff prüfen, sonst springt es im '
          'Ernstfall nicht an.',
      'Switch it off and let it cool before refueling. Gasoline on hot metal '
          'catches fire. Run it under load for half an hour every few months '
          'and check the oil and fuel, otherwise it may not start when you '
          'need it.',
    ),
  ],
);

const rainFlushing = GuideSection(
  id: 'rain_flushing',
  title: Bi('Toilette mit dem Eimer spülen', 'Flushing with a bucket'),
  paragraphs: [
    Bi(
      'Sechs bis neun Liter mit Schwung direkt in die Schüssel gießen, das '
          'reicht für eine Spülung. Wasser mit Laub oder Sand vorher durch '
          'ein Tuch gießen und nicht in den Spülkasten füllen.',
      'Pour 1.5 to 2.5 gallons (6 to 9 liters) briskly straight into the '
          'bowl; that is enough for one flush. Strain water with leaves or '
          'sand through a cloth first, and do not fill it into the tank.',
    ),
    Bi(
      'Nur spülen, solange das Abwasser abläuft. Steht es in der Schüssel '
          'oder gluckert es im Keller, ist der Kanal voll: dann '
          'Toilettenbeutel verwenden.',
      'Only flush as long as the drains work. If water stays in the bowl or '
          'gurgles in the basement, the sewer is backed up: use toilet bags '
          'instead.',
    ),
    Bi(
      'Eine volle 200-Liter-Tonne ergibt so rund 25 Spülungen.',
      'A full 55-gallon (200-liter) barrel gives about 25 flushes.',
    ),
  ],
);

const rainDrinking = GuideSection(
  id: 'rain_drinking',
  title: Bi('Und wenn das Trinkwasser ausgeht?', 'If drinking water runs out'),
  paragraphs: [
    Bi(
      'Wasser aus der Tonne läuft über das Dach und bringt Vogelkot, Moos und '
          'Schmutz mit. Abkochen tötet Keime, entfernt aber keine Stoffe aus '
          'Dach und Rinne. Es bleibt der allerletzte Ausweg.',
      'Water from the barrel runs off the roof and carries bird droppings, '
          'moss and dirt. Boiling kills germs but does not remove substances '
          'from the roof and gutters. It remains the very last resort.',
    ),
    Bi(
      'Besser zuerst nutzen: den Vorrat in Flaschen, Säfte und die Flüssigkeit '
          'aus Konserven, Eiswürfel, das Wasser im Warmwasserspeicher und die '
          'Trinkwasser-Notbrunnen der Stadt.',
      'Better options first: bottled supplies, juices and the liquid from '
          'cans, ice cubes, the water in your water heater, and the emergency '
          'water points set up by your city.',
    ),
  ],
);

/// Verhalten nach ADAC „Feuerlöscher für zu Hause“ und den üblichen
/// Regeln der Feuerwehren.
const extinguisherUse = GuideSection(
  id: 'extinguisher_use',
  title: Bi('Richtig löschen', 'How to put out a fire'),
  paragraphs: [
    Bi(
      'Zuerst alle warnen und hinausbringen, dann die Feuerwehr rufen. Selbst '
          'löschen nur, wenn das Feuer noch klein ist und der Fluchtweg im '
          'Rücken frei bleibt. Bei viel Rauch: raus, Tür zu, draußen warten.',
      'First warn everyone and get them out, then call the fire department. '
          'Only fight the fire yourself while it is small and your way out '
          'behind you is clear. If there is a lot of smoke: get out, close the '
          'door, wait outside.',
    ),
    Bi(
      'Sicherung ziehen, zwei bis drei Meter Abstand halten und in kurzen '
          'Stößen auf die Glut zielen, nicht in die Flammen. Von vorn nach '
          'hinten und von unten nach oben löschen, draußen mit dem Wind im '
          'Rücken.',
      'Pull the pin, stay 6 to 10 feet (2 to 3 m) back and aim short bursts at '
          'the base of the fire, not at the flames. Work from front to back '
          'and from bottom to top, outdoors with the wind behind you.',
    ),
    Bi(
      'Ein Löscher ist schnell leer: Ein großer sprüht etwa 15 bis 30 '
          'Sekunden, ein kleiner noch kürzer. Danach die Stelle beobachten, '
          'Glut kann wieder aufflammen.',
      'An extinguisher empties fast: a large one sprays for about 15 to 30 '
          'seconds, a small one even less. Then keep an eye on the spot, '
          'because embers can flare up again.',
    ),
  ],
  source: Bi(
    'Quelle: ADAC, Feuerlöscher für zu Hause.',
    'Source: ADAC (German Automobile Club), fire extinguishers for the home.',
  ),
);

const greaseFire = GuideSection(
  id: 'grease_fire',
  title: Bi('Brennendes Fett: nie mit Wasser', 'Grease fire: never use water'),
  paragraphs: [
    Bi(
      'Wasser verdampft im heißen Fett schlagartig und reißt es als '
          'Stichflamme in die Luft. Stattdessen Herd oder Kocher aus, einen '
          'passenden Metalldeckel von der Seite auf den Topf schieben und '
          'liegen lassen, bis alles kalt ist.',
      'Water turns to steam at once in hot fat and throws it into the air as '
          'a fireball. Instead, turn off the stove, slide a fitting metal lid '
          'over the pot from the side and leave it on until everything is '
          'cold.',
    ),
    Bi(
      'Fett ist die Brandklasse F (in den USA Klasse K). Nur Löscher und '
          'Sprays mit diesem Zeichen sind dafür geeignet.',
      'Cooking fat is fire class K in the US and class F in Europe. Only '
          'extinguishers and sprays with that mark are suitable.',
    ),
  ],
);

const extinguisherChoice = GuideSection(
  id: 'extinguisher_choice',
  title: Bi('Welcher Löscher passt?', 'Which extinguisher fits?'),
  paragraphs: [
    Bi(
      'Für Wohnräume ist ein Schaumlöscher mit sechs Litern eine gute Wahl. '
          'Pulver löscht auch Gas und passt in Garage und Auto, verdirbt aber '
          'in der Wohnung Möbel und Elektronik. Ein Löschspray für die Küche '
          'ist leicht zu bedienen und hilft bei kleinen Bränden.',
      'For living areas, a multipurpose ABC extinguisher is the usual choice '
          'in the US; in Europe, a 6-liter foam model. Powder also handles gas '
          'fires and suits the garage and car, but it ruins furniture and '
          'electronics. A fire spray for the kitchen is easy to use and helps '
          'with small fires.',
    ),
    Bi(
      'Alle zwei Jahre von einem Fachbetrieb prüfen lassen und das Datum auf '
          'dem Aufkleber im Blick behalten. Bei Löschsprays gilt das '
          'aufgedruckte Ablaufdatum. Rauchmelder in jedem Schlafzimmer und im '
          'Flur wecken euch rechtzeitig.',
      'Have it checked regularly, every two years in Germany, and watch the '
          'date on the label. Fire sprays have a printed expiry date. Smoke '
          'alarms in every bedroom and the hallway wake you in time.',
    ),
  ],
);
