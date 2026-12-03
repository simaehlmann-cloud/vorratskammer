import '../../l10n/bi.dart';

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
  });

  final String id;

  /// Name eines Material-Symbols, wird im Widget aufgelöst.
  final String icon;
  final Bi title;
  final List<Bi> text;
  final List<String> catalogIds;
}

const outdoorIntro = Bi(
  'Draußen steht, was drinnen nichts zu suchen hat: alles, was mit offener '
      'Flamme oder Motor arbeitet. Bei Stromausfall wird der Grill zur Küche '
      'und der Holzstapel zur Heizung, wenn ein Kaminofen da ist.',
  'Outside is where everything goes that has no place indoors: anything '
      'with an open flame or an engine. In a power outage the grill becomes '
      'your kitchen, and the woodpile your heating if you have a wood stove.',
);

const outdoorSpots = <OutdoorSpot>[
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
  ),
  OutdoorSpot(
    id: 'woodpile',
    icon: 'forest',
    title: Bi('Holzstapel', 'Woodpile'),
    text: [
      Bi(
        'Brennholz lohnt sich nur mit Kamin- oder Kachelofen. Es braucht ein '
            'bis zwei Jahre, bis es trocken genug ist. Feuchtes Holz qualmt, '
            'heizt schlecht und verrußt den Schornstein.',
        'Firewood only makes sense with a wood or tiled stove. It needs one '
            'to two years to dry. Damp wood smokes, heats poorly and clogs '
            'the chimney with soot.',
      ),
      Bi(
        'Den Stapel unter einem Dach lagern, von unten und hinten belüftet, '
            'mit etwas Abstand zur Hauswand. Ein günstiges Feuchtemessgerät '
            'zeigt, ob das Holz unter 20 % Restfeuchte liegt.',
        'Store the stack under a roof, with air from below and behind and '
            'some distance from the house wall. A cheap moisture meter shows '
            'whether the wood is below 20 % moisture.',
      ),
    ],
    catalogIds: ['firewood', 'co_detector'],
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
  ),
];
