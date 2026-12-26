import '../../l10n/bi.dart';
import '../kitchen/kitchen_guide.dart';

// Ratgeber für draußen: Brennholz (Feuchte, Lagerung, Trocknung) und
// Kochen über offenem Feuer (Sicherheit, Feuer anlegen, Kessel am Dreibein,
// Dutch Oven). Zahlen sind Richtwerte aus den genannten Quellen.

const woodMoisture = GuideSection(
  id: 'wood_moisture',
  title: Bi('Holzfeuchte richtig messen', 'Measuring wood moisture'),
  paragraphs: [
    Bi(
      'Frisch geschlagenes Holz besteht etwa zur Hälfte aus Wasser. Gut '
          'brennt es erst, wenn die Holzfeuchte unter 20 % liegt. In '
          'Deutschland schreibt die 1. BImSchV für Kamin- und Kachelöfen vor, '
          'dass Scheitholz weniger als 25 % Feuchte hat, gemessen am '
          'Trockengewicht.',
      'Freshly cut wood is about half water. It only burns well once the '
          'moisture content is below 20 %. In the US, the EPA recommends '
          'below 20 %; German law (1. BImSchV) requires firewood for stoves to '
          'be below 25 %, measured against its dry weight.',
    ),
    Bi(
      'Ein Feuchtemessgerät mit zwei Nadeln kostet wenig. So misst es '
          'richtig: Ein Scheit aus der Mitte des Stapels nehmen, einige Tage '
          'bei Zimmertemperatur liegen lassen, frisch spalten und in der '
          'Mitte der Spaltfläche quer zur Faser messen. Drei Messungen, der '
          'Mittelwert zählt. An der Außenseite gemessen wirkt Holz trockener, '
          'als es ist.',
      'A two-pin moisture meter is cheap. How to measure correctly: take a '
          'log from the middle of the stack, leave it at room temperature for '
          'a few days, split it and measure in the middle of the fresh face, '
          'across the grain. Take three readings and use the average. '
          'Measured on the outside, wood seems drier than it is.',
    ),
    Bi(
      'Ohne Messgerät helfen Anzeichen: Trockenes Holz ist leichter, hat '
          'Risse an den Stirnseiten, die Rinde löst sich, und zwei Scheite '
          'klingen beim Aneinanderschlagen hell statt dumpf. Zischt oder '
          'schäumt es im Feuer, ist es zu nass.',
      'Without a meter, look for signs: dry wood is lighter, has cracks on '
          'the ends, the bark comes loose, and two logs knocked together '
          'sound sharp rather than dull. If it hisses or foams in the fire, '
          'it is too wet.',
    ),
  ],
  source: Bi(
    'Quellen: 1. BImSchV § 3; Bayerische Landesanstalt für Wald und '
        'Forstwirtschaft, Merkblatt 20 „Scheitholz“; Umweltbundesamt.',
    'Sources: US EPA Burn Wise; German 1. BImSchV § 3; Bavarian State '
        'Institute of Forestry, leaflet 20 “Firewood”.',
  ),
);

const woodStorage = GuideSection(
  id: 'wood_storage',
  title: Bi('Brennholz richtig lagern', 'Storing firewood'),
  paragraphs: [
    Bi(
      'Sonnig und windig, oben ein Dach, die Seiten offen: Wind trocknet '
          'mehr als Sonne. Die Südwest- oder Westseite eines Hauses ist oft '
          'ideal. Holz nie rundum in Folie wickeln, darunter schimmelt es.',
      'Sunny and windy, a roof on top, the sides open: wind dries more than '
          'sun. The southwest or west side of a house is often ideal. Never '
          'wrap wood all round in plastic; it goes moldy underneath.',
    ),
    Bi(
      'Unten Luft lassen: Den Stapel auf Paletten oder Kanthölzer setzen, '
          'mindestens 10 cm über dem Boden. Zur Hauswand eine Handbreit '
          'Abstand halten, damit Luft dahinter zieht und die Wand trocken '
          'bleibt.',
      'Leave air underneath: stack on pallets or timbers at least 10 cm '
          '(4 in) off the ground. Keep a hand’s width from the house wall so '
          'air flows behind and the wall stays dry.',
    ),
    Bi(
      'Gespalten und locker stapeln, die Rinde nach oben, die Enden als '
          'Kreuzstapel. Frisches Holz gehört nicht in Keller oder Garage. '
          'Erst ein bis zwei Tage vor dem Verbrennen eine Tagesration ins '
          'Haus holen, damit sie sich erwärmt und trocken anbrennt.',
      'Split the wood and stack it loosely, bark side up, with criss-cross '
          'stacks at the ends. Fresh wood does not belong in the basement or '
          'garage. Bring a day’s supply indoors only one or two days before '
          'burning so it warms up and lights dry.',
    ),
    Bi(
      'Nur naturbelassenes Holz verbrennen. Lackiertes, imprägniertes oder '
          'beschichtetes Holz, Spanplatten und Paletten mit Aufdruck geben '
          'giftige Abgase ab und sind verboten.',
      'Only burn untreated wood. Painted, pressure-treated or coated wood, '
          'chipboard and printed pallets release toxic fumes and are not '
          'allowed.',
    ),
  ],
);

const woodDrying = GuideSection(
  id: 'wood_drying',
  title: Bi('Wie lange Holz trocknen muss', 'How long wood needs to dry'),
  paragraphs: [
    Bi(
      'Gespalten, luftig und überdacht gelagert, gelten diese Richtwerte: '
          'Fichte, Kiefer und Pappel etwa ein Jahr, Buche, Birke und Esche '
          'eineinhalb bis zwei Jahre, Eiche zwei Jahre und mehr. Ungespalten '
          'dauert es deutlich länger.',
      'Split, airy and under a roof, these are rough guides: spruce, pine '
          'and poplar about one year, beech, birch and ash one and a half to '
          'two years, oak two years or more. Unsplit, it takes much longer.',
    ),
    Bi(
      'Am besten im Frühjahr spalten und aufsetzen, dann trocknet es den '
          'ganzen Sommer. Für die Vorsorge lohnt sich ein Vorrat für ein bis '
          'zwei Winter, damit immer trockenes Holz bereitliegt.',
      'Ideally split and stack it in spring so it dries all summer. For '
          'preparedness, keep enough for one or two winters so there is '
          'always dry wood ready.',
    ),
    Bi(
      'Hartholz wie Buche und Eiche brennt lange und gibt eine gleichmäßige '
          'Glut, gut zum Kochen. Nadelholz brennt schnell und heiß an, '
          'funkt aber wegen des Harzes und taugt eher zum Anzünden.',
      'Hardwood such as beech and oak burns long and gives even embers, '
          'good for cooking. Softwood lights fast and hot but throws sparks '
          'because of the resin and is better for kindling.',
    ),
  ],
);

const fireSafety = GuideSection(
  id: 'fire_safety',
  title: Bi('Sicher mit offenem Feuer', 'Open fire safety'),
  paragraphs: [
    Bi(
      'Feuer gehört in eine Feuerschale, einen Feuerkorb oder eine '
          'gemauerte Feuerstelle, auf Pflaster, Kies oder Erde, nie auf '
          'trockenes Gras. Mehrere Meter Abstand zu Haus, Hecke, Holzstapel, '
          'Gartenmöbeln und Gasflasche halten.',
      'A fire belongs in a fire bowl, fire basket or built fireplace, on '
          'paving, gravel or bare soil, never on dry grass. Keep several '
          'meters away from the house, hedges, woodpile, garden furniture and '
          'propane tank.',
    ),
    Bi(
      'Im Wald und in Waldnähe (in den meisten Bundesländern im Umkreis von '
          '100 m) ist offenes Feuer verboten, außer an ausgewiesenen '
          'Grillplätzen. Bei Trockenheit gelten oft zusätzliche Verbote; den '
          'Waldbrandgefahrenindex des Deutschen Wetterdienstes und die Regeln '
          'der Gemeinde beachten.',
      'Open fires are banned in and near woods (in most German states within '
          '100 m) except at designated sites. In the US, check local burn '
          'bans and fire danger ratings. In dry weather extra bans often '
          'apply.',
    ),
    Bi(
      'Nie mit Spiritus oder Benzin anzünden: Das gibt Stichflammen. Ein '
          'Eimer Wasser, eine Löschdecke oder ein Feuerlöscher stehen '
          'bereit. Kinder und Haustiere nie unbeaufsichtigt am Feuer lassen. '
          'Bei starkem Wind kein Feuer machen.',
      'Never light it with alcohol or gasoline: it causes flash flames. Keep '
          'a bucket of water, a fire blanket or an extinguisher ready. Never '
          'leave children or pets unattended by the fire. No fire in strong '
          'wind.',
    ),
    Bi(
      'Zum Schluss die Glut mit Wasser ablöschen, umrühren und noch einmal '
          'löschen, bis nichts mehr zischt. Asche erst nach ein bis zwei '
          'Tagen in einem Metalleimer entsorgen. Glühende Kohle, Grill oder '
          'Dutch Oven nie ins Haus, ins Zelt oder in die Garage holen: '
          'Kohlenmonoxid ist unsichtbar und geruchlos.',
      'At the end, douse the embers with water, stir and douse again until '
          'nothing hisses. Only dispose of ash after one or two days, in a '
          'metal bucket. Never bring glowing charcoal, a grill or a Dutch oven '
          'into the house, tent or garage: carbon monoxide is invisible and '
          'odorless.',
    ),
  ],
  source: Bi(
    'Quellen: Deutscher Feuerwehrverband und vfdb, „Feuer im Freien“; '
        'Landeswaldgesetze (z. B. Art. 17 BayWaldG).',
    'Sources: German Fire Brigade Association and vfdb, “Fire outdoors”; '
        'US Forest Service campfire safety.',
  ),
);

const fireBuilding = GuideSection(
  id: 'fire_building',
  title: Bi('Ein gutes Kochfeuer', 'A good cooking fire'),
  paragraphs: [
    Bi(
      'Unten Anzünder (Anzündwolle, Birkenrinde), darüber dünnes, trockenes '
          'Reisig und Späne, dann fingerdicke Stöcke als Zelt oder kleines '
          'Blockhaus. Erst wenn das gut brennt, größere Scheite nachlegen.',
      'Put fire starter (wood wool, birch bark) at the bottom, thin dry '
          'twigs and shavings on top, then finger-thick sticks as a teepee or '
          'small log cabin. Only add larger logs once that burns well.',
    ),
    Bi(
      'Gekocht wird über Glut, nicht in hohen Flammen. Nach 30 bis 45 '
          'Minuten ist genug Glut da. Eine Seite für die Glut, die andere '
          'zum Nachlegen: So bleibt die Hitze gleichmäßig.',
      'Cook over embers, not in tall flames. After 30 to 45 minutes there '
          'are enough embers. Keep one side for embers and the other for '
          'adding wood: that keeps the heat even.',
    ),
  ],
);

const fireKettle = GuideSection(
  id: 'fire_kettle',
  title: Bi('Feuertopf am Dreibein', 'Kettle on a tripod'),
  paragraphs: [
    Bi(
      'Ein gusseiserner Kessel hängt an einer Kette mit Haken unter dem '
          'Dreibein. Über die Kettenglieder lässt sich die Hitze regeln: '
          'tiefer zum Anbraten und Aufkochen, höher zum Köcheln. Das Dreibein '
          'auf ebenem Boden fest aufstellen und den Kessel höchstens zu zwei '
          'Dritteln füllen.',
      'A cast-iron kettle hangs from a chain and hook under the tripod. The '
          'chain links let you control the heat: lower for searing and '
          'boiling, higher for simmering. Set the tripod up firmly on level '
          'ground and fill the kettle no more than two thirds.',
    ),
    Bi(
      'Henkel und Deckel werden heiß: Lederhandschuhe und einen langen '
          'Holzlöffel benutzen. Gusseisen nach dem Kochen nur mit heißem '
          'Wasser und Bürste reinigen, gut trocknen und dünn einölen, dann '
          'rostet es nicht.',
      'Handles and lids get hot: use leather gloves and a long wooden spoon. '
          'Clean cast iron after cooking with just hot water and a brush, dry '
          'it well and oil it thinly so it does not rust.',
    ),
  ],
);

const fireDutchOven = GuideSection(
  id: 'fire_dutch_oven',
  title: Bi('Hitze im Dutch Oven', 'Heat in a Dutch oven'),
  paragraphs: [
    Bi(
      'Faustregel: Doppelter Durchmesser in Zoll ergibt die Zahl der '
          'Briketts für etwa 180 °C. Ein 12-Zoll-Topf (ca. 30 cm) braucht '
          'also 24 Briketts. Jedes Brikett mehr oder weniger ändert die '
          'Temperatur um ungefähr 7 °C.',
      'Rule of thumb: twice the diameter in inches gives the number of '
          'briquettes for about 350 °F (180 °C). A 12-inch pot therefore needs '
          '24. Each briquette more or less changes the temperature by roughly '
          '13 °F (7 °C).',
    ),
    Bi(
      'Verteilen nach Gericht: Backen ein Drittel unten, zwei Drittel '
          'oben. Schmoren halb und halb. Köcheln und Eintopf drei Viertel '
          'unten, ein Viertel oben. Braten mit offenem Deckel, alles unten. Bei Wind und Kälte braucht '
          'es mehr Glut.',
      'Spread them by dish: baking one third below, two thirds on top. '
          'Roasting half and half. Simmering and stews three quarters below, '
          'one quarter on top. Frying with the lid off, all below. Wind and cold need more coals.',
    ),
    Bi(
      'Briketts im Anzündkamin 20 bis 30 Minuten durchglühen lassen, bis '
          'sie grau überzogen sind. Den Topf auf eine feuerfeste Unterlage '
          'stellen, nicht auf den Rasen, und den Deckel mit dem Deckelheber '
          'anheben.',
      'Let the briquettes glow through in a chimney starter for 20 to 30 '
          'minutes until they are covered in gray ash. Put the pot on a '
          'fireproof base, not on the lawn, and lift the lid with a lid '
          'lifter.',
    ),
  ],
);

const woodUnits = GuideSection(
  id: 'wood_units',
  title: Bi(
    'Raummeter, Ster, Schüttraummeter, Festmeter',
    'Cords, stacked and loose cubic meters',
  ),
  paragraphs: [
    Bi(
      'Festmeter (fm): 1 m³ massives Holz ohne Lücken, so wird im Wald '
          'gemessen. Raummeter (rm), auch Ster: 1 m³ ordentlich geschichtete '
          'Scheite, mit Luft dazwischen; das sind etwa 0,7 Festmeter. '
          'Schüttraummeter (srm): 1 m³ lose geschüttete Scheite, etwa 0,45 '
          'bis 0,5 Festmeter.',
      'Solid cubic meter (fm): 1 m³ of wood without gaps, as measured in the '
          'forest. Stacked cubic meter (rm or stere): 1 m³ of neatly stacked '
          'logs with air between them, about 0.7 solid m³. Loose cubic meter '
          '(srm): 1 m³ of logs tipped into a pile, about 0.45 to 0.5 solid '
          'm³. In the US, wood is sold by the cord: a stack of 4 × 4 × 8 ft '
          '(128 ft³, about 3.6 stacked m³).',
    ),
    Bi(
      'Beim Kauf zählt deshalb nicht nur der Preis, sondern das Maß: Ein '
          'Schüttraummeter enthält rund ein Drittel weniger Holz als ein '
          'Raummeter. Faustregel: 1 rm ≈ 1,4 srm (Scheite 33 cm).',
      'So when buying, the unit matters as much as the price: a loose cubic '
          'meter holds about a third less wood than a stacked one. Beware of '
          'a “face cord” or “rick”: it is only one row deep and often just a '
          'third of a full cord.',
    ),
  ],
  source: Bi(
    'Quelle: LWF Bayern, Merkblatt 12 „Der Energieinhalt von Holz“ und '
        'Merkblatt 20 „Scheitholz“. Anhaltswerte.',
    'Source: Bavarian State Institute of Forestry (LWF), leaflets 12 and 20. '
        'Guide values.',
  ),
);

const woodSpeciesGuide = GuideSection(
  id: 'wood_species',
  title: Bi('Brennwert nach Holzart', 'Heat value by wood species'),
  paragraphs: [
    Bi(
      'Je Kilogramm liefern alle Hölzer fast gleich viel Wärme, rund 4 kWh '
          'bei 20 % Wassergehalt. Den Unterschied macht die Dichte: Ein '
          'Raummeter Buche oder Eiche wiegt deutlich mehr als einer aus '
          'Fichte und liefert deshalb rund 40 % mehr Wärme.',
      'Per kilogram, all wood gives off almost the same heat, around 4 kWh '
          'at 20 % water content. What makes the difference is density: a '
          'stacked cubic meter of beech or oak weighs far more than one of '
          'spruce and therefore gives around 40 % more heat.',
    ),
    Bi(
      'Richtwerte je Raummeter, lufttrocken (15 % Wassergehalt): Eiche ca. '
          '1.950 kWh, Buche ca. 1.900 kWh, Birke ca. 1.800 kWh, Kiefer ca. '
          '1.530 kWh, Fichte ca. 1.350 kWh, Pappel ca. 1.200 kWh. 1 Liter '
          'Heizöl entspricht etwa 10 kWh, ein Raummeter Buche also rund '
          '190 Litern.',
      'Guide values per stacked cubic meter, air-dry (15 % water content): '
          'oak about 1,950 kWh, beech about 1,900 kWh, birch about 1,800 kWh, '
          'pine about 1,530 kWh, spruce about 1,350 kWh, poplar about '
          '1,200 kWh. One liter of heating oil is about 10 kWh, so a stacked '
          'cubic meter of beech equals roughly 190 liters.',
    ),
    Bi(
      'Laubholz wie Buche und Eiche brennt lange und bildet viel Glut, ideal '
          'zum Heizen und für den Dutch Oven. Nadelholz wie Fichte und Kiefer '
          'zündet leicht und brennt schnell und heiß, gut zum Anfeuern; es '
          'harzt und funkt aber mehr, darum nur im geschlossenen Ofen.',
      'Hardwoods like beech and oak burn long and form lots of embers, ideal '
          'for heating and the Dutch oven. Softwoods like spruce and pine '
          'light easily and burn fast and hot, good for kindling; they spit '
          'more resin and sparks, so use them in a closed stove.',
    ),
    Bi(
      'Nasses Holz verschenkt Wärme: Bei 50 % Wassergehalt (frisch '
          'geschlagen) bleibt je Kilogramm nur gut die Hälfte, weil das '
          'Wasser erst verdampfen muss. Dazu kommen Rauch und Ruß.',
      'Wet wood wastes heat: at 50 % water content (freshly cut) only about '
          'half the energy per kilogram remains, because the water has to '
          'boil off first. On top of that come smoke and soot.',
    ),
  ],
  source: Bi(
    'Quelle: LWF Bayern, Merkblatt 12 „Der Energieinhalt von Holz“ (2024), '
        'Werte gerundet.',
    'Source: LWF Bavaria, leaflet 12 “Energy content of wood” (2024), '
        'rounded.',
  ),
);
