import '../../l10n/bi.dart';
import '../kitchen/kitchen_guide.dart';
import '../kitchen/recipe.dart';
import 'outdoor_fire_guide.dart';
import 'outdoor_safety_guide.dart';

/// Ein Platz im Außenbereich (Grill, Holzstapel, Aggregat …) mit kurzem
/// Text und den passenden Katalogartikeln. Die Sicherheitshinweise der
/// Artikel stehen nur einmal im Katalog und werden hier mit angezeigt.
class OutdoorSpot {
  const OutdoorSpot({
    required this.id,
    required this.icon,
    required this.title,
    required this.text,
    this.catalogIds = const [],
    this.sections = const [],
    this.recipeKind,
    this.firewoodCalculator = false,
    this.handsOn = const [],
    this.dutchOvenCalculator = false,
  });

  final String id;

  /// Name eines Material-Symbols, wird im Widget aufgelöst.
  final String icon;
  final Bi title;
  final List<Bi> text;
  final List<String> catalogIds;

  /// Ausführlicher Ratgeber für diesen Platz (z. B. Holzfeuchte).
  final List<GuideSection> sections;

  /// Rezepte, die hier zubereitet werden (Feuerstelle).
  final RecipeKind? recipeKind;

  /// Zeigt den Brennholz-Rechner (Holzunterstand).
  final bool firewoodCalculator;

  /// Mitmach-Anleitungen zu diesem Platz (IDs aus hands_on.dart).
  final List<String> handsOn;

  /// Zeigt den Briketts-Rechner mit Zeitschaltuhr (Feuerstelle).
  final bool dutchOvenCalculator;
}

const outdoorIntro = Bi(
  'Draußen steht, was drinnen nichts zu suchen hat: alles, was mit offener '
      'Flamme oder Motor arbeitet. Bei Stromausfall wird die Feuerstelle zur '
      'Küche und der Holzstapel zur Heizung, wenn ein Kaminofen da ist. Tippe '
      'auf einen Platz, um mehr zu erfahren.',
  'Outside is where everything goes that has no place indoors: anything '
      'with an open flame or an engine. In a power outage the fire pit '
      'becomes your kitchen, and the woodpile your heating if you have a '
      'wood stove. Tap a spot to learn more.',
);

const outdoorSpots = <OutdoorSpot>[
  OutdoorSpot(
    id: 'fire',
    icon: 'local_fire_department',
    title: Bi('Feuerstelle', 'Fire pit'),
    text: [
      Bi(
        'Über offenem Feuer lässt sich ohne Strom und Gas kochen und backen: '
            'mit dem Kessel am Dreibein, im Dutch Oven in der Glut oder ganz '
            'einfach mit Stockbrot. Gekocht wird über Glut, nicht in hohen '
            'Flammen.',
        'You can cook and bake over an open fire without power or gas: with '
            'a kettle on a tripod, in a Dutch oven in the embers, or simply '
            'with bread on a stick. Cook over embers, not in tall flames.',
      ),
    ],
    catalogIds: ['fire_extinguisher'],
    sections: [fireSafety, fireBuilding, fireKettle, fireDutchOven],
    recipeKind: RecipeKind.campfire,
    handsOn: ['fire', 'challenges'],
    dutchOvenCalculator: true,
  ),
  OutdoorSpot(
    id: 'woodpile',
    icon: 'forest',
    title: Bi('Holzunterstand', 'Woodshed'),
    text: [
      Bi(
        'Brennholz lohnt sich nur mit Kamin- oder Kachelofen, für die '
            'Feuerschale oder den Dutch Oven. Entscheidend ist, dass es '
            'trocken ist: Feuchtes Holz qualmt, heizt schlecht und verrußt '
            'den Schornstein.',
        'Firewood only makes sense with a wood or tiled stove, a fire pit or '
            'a Dutch oven. What matters is that it is dry: damp wood smokes, '
            'heats poorly and clogs the chimney with soot.',
      ),
    ],
    catalogIds: ['firewood', 'co_detector'],
    sections: [
      woodUnits,
      woodSpeciesGuide,
      woodMoisture,
      woodStorage,
      woodDrying,
    ],
    firewoodCalculator: true,
  ),
  OutdoorSpot(
    id: 'grill',
    icon: 'outdoor_grill',
    title: Bi('Grill', 'Grill'),
    text: [
      Bi(
        'Ein Gas- oder Holzkohlegrill kocht, wenn der Herd ausfällt: Suppe '
            'aufwärmen, Nudeln kochen, Wasser abkochen. Ein Topf mit Deckel '
            'spart Brennstoff.',
        'A gas or charcoal grill cooks when the stove is out: heat soup, cook '
            'pasta, boil water. A pot with a lid saves fuel.',
      ),
      Bi(
        'Nur im Freien betreiben, nie in Wohnung, Garage, Zelt oder '
            'Wintergarten und auch nicht zum Heizen. Gasflaschen aufrecht und '
            'gut belüftet lagern, nicht im Keller: Flüssiggas ist schwerer '
            'als Luft und sammelt sich am Boden.',
        'Only use it outdoors, never in the home, garage, tent or sunroom, '
            'and never for heating. Store propane tanks upright in a '
            'well-ventilated place, not in the basement: propane is heavier '
            'than air and collects at floor level.',
      ),
    ],
    catalogIds: ['gas_grill', 'propane_bottle'],
    sections: [grillCooking, propaneCheck],
  ),
  OutdoorSpot(
    id: 'generator',
    icon: 'electrical_services',
    title: Bi('Notstromaggregat', 'Generator'),
    text: [
      Bi(
        'Ein Aggregat ist kein Muss. Für Handy, Radio und Licht reicht oft '
            'eine Powerstation. Wer eins hat: draußen aufstellen, Abstand zu '
            'Fenstern und Türen, Kraftstoff sicher lagern.',
        'A generator is not a must. A power station is often enough for '
            'phone, radio and lights. If you have one: set it up outside, '
            'away from windows and doors, and store fuel safely.',
      ),
    ],
    catalogIds: ['generator', 'fuel_canister', 'power_station'],
    sections: [generatorPlacement, generatorUse],
    handsOn: ['challenges'],
  ),
  OutdoorSpot(
    id: 'rain_barrel',
    icon: 'water',
    title: Bi('Regentonne', 'Rain barrel'),
    text: [
      Bi(
        'Regenwasser ist kein Trinkwasser, aber gut für die Toilettenspülung, '
            'zum Putzen und für den Garten. So bleibt der Trinkwasservorrat '
            'zum Trinken und Kochen.',
        'Rainwater is not drinking water, but it is fine for flushing the '
            'toilet, cleaning and the garden. That leaves your drinking '
            'water supply for drinking and cooking.',
      ),
      Bi(
        'Mit Deckel abdecken, damit keine Kinder hineinfallen und keine '
            'Mücken brüten.',
        'Keep it covered so no children can fall in and no mosquitoes breed.',
      ),
    ],
    sections: [rainFlushing, rainDrinking],
  ),
  OutdoorSpot(
    id: 'extinguisher',
    icon: 'fire_extinguisher',
    title: Bi('Feuerlöscher', 'Fire extinguisher'),
    text: [
      Bi(
        'Wo mit Flamme gekocht und geheizt wird, gehört ein Feuerlöscher oder '
            'Löschspray in Reichweite, am besten an der Tür nach draußen.',
        'Where you cook and heat with a flame, keep a fire extinguisher or '
            'spray within reach, ideally by the door to the outside.',
      ),
    ],
    catalogIds: ['fire_extinguisher'],
    sections: [extinguisherUse, greaseFire, extinguisherChoice],
  ),
];
