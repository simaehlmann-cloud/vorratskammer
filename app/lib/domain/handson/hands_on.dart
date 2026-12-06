import '../../l10n/bi.dart';

/// Eine Anleitung zum Ausprobieren und Nachmachen, mit Bild oder
/// Animation statt nur Text. Die Bildschirme dazu stehen in
/// `features/handson/`.
class HandsOnGuide {
  const HandsOnGuide({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final String id;

  /// Name eines Material-Symbols (siehe guide_icons.dart).
  final String icon;
  final Bi title;
  final Bi subtitle;
}

const handsOnGuides = <HandsOnGuide>[
  HandsOnGuide(
    id: 'knots',
    icon: 'link',
    title: Bi('Knoten Schritt für Schritt', 'Knots step by step'),
    subtitle: Bi(
      'Fünf Knoten, die draußen fast alles abdecken, als Animation zum '
          'Mitknoten.',
      'Five knots that cover almost everything outdoors, animated so you can '
          'tie along.',
    ),
  ),
  HandsOnGuide(
    id: 'fire',
    icon: 'local_fire_department',
    title: Bi('Feuer aufbauen: drei Arten', 'Building a fire: three ways'),
    subtitle: Bi(
      'Tipi, Blockhaus und Kopffeuer zum Nachbauen, Holz für Holz.',
      'Teepee, log cabin and upside-down fire to build along, stick by '
          'stick.',
    ),
  ),
  HandsOnGuide(
    id: 'water_filter',
    icon: 'water',
    title: Bi('Wasserfilter selbst bauen', 'Build a water filter'),
    subtitle: Bi(
      'Aus Flasche, Holzkohle, Sand und Kies, Schicht für Schicht. Und warum '
          'du danach trotzdem abkochst.',
      'From a bottle, charcoal, sand and gravel, layer by layer. And why you '
          'still boil it afterwards.',
    ),
  ),
  HandsOnGuide(
    id: 'compass',
    icon: 'explore',
    title: Bi('Kompass: einstellen und einnorden', 'Compass: set and orient'),
    subtitle: Bi(
      'Dreh selbst am Kompass: drei Übungen mit Abzeichen, dazu Norden ohne '
          'Kompass finden.',
      'Turn the compass yourself: three exercises with a badge, plus '
          'finding north without a compass.',
    ),
  ),
  HandsOnGuide(
    id: 'first_aid',
    icon: 'medical_services',
    title: Bi('Erste Hilfe üben', 'Practise first aid'),
    subtitle: Bi(
      'Herzdruckmassage im richtigen Takt, Notruf 112 und stabile '
          'Seitenlage.',
      'Chest compressions at the right rate, the emergency call and the '
          'recovery position.',
    ),
  ),
  HandsOnGuide(
    id: 'challenges',
    icon: 'military_tech',
    title: Bi('Proben mit Abzeichen', 'Challenges with badges'),
    subtitle: Bi(
      'Wochenende ohne Strom, ein Tag nur Vorratswasser und mehr: abhaken und '
          'Abzeichen sammeln.',
      'A weekend without power, a day on stored water and more: tick off and '
          'collect badges.',
    ),
  ),
  HandsOnGuide(
    id: 'traps',
    icon: 'gpp_maybe',
    title: Bi('Fallen: nur das Prinzip', 'Traps: the principle only'),
    subtitle: Bi(
      'Wie Stellholz, Schlinge und Reuse funktionieren, als Skizze. Und warum '
          'du sie in Deutschland nicht stellen darfst.',
      'How deadfalls, snares and fish traps work, as sketches. And why you '
          'must not set them.',
    ),
  ),
];

HandsOnGuide handsOnById(String id) =>
    handsOnGuides.firstWhere((g) => g.id == id);

/// Texte der Mitmach-Bildschirme.
abstract final class HandsOnTexts {
  static const title = Bi('Zum Ausprobieren', 'Try it yourself');
  static const intro = Bi(
    'Anleitungen zum Nachmachen, am besten mit einem Stück Schnur in der Hand. '
        'Üben, solange alles ruhig ist: Im Notfall sitzen nur Handgriffe, die '
        'man schon einmal gemacht hat.',
    'Guides to follow along, ideally with a piece of cord in your hand. '
        'Practise while things are calm: in an emergency only the moves you '
        'have done before come naturally.',
  );
  static const openAll = Bi(
    'Zum Ausprobieren: Knoten, Feuer, Kompass …',
    'Try it yourself: knots, fire, compass …',
  );
  static const next = Bi('Weiter', 'Next');
  static const back = Bi('Zurück', 'Back');
  static const replay = Bi('Von vorn abspielen', 'Play from the start');
  static const useFor = Bi('Wofür', 'What for');
  static const check = Bi('Sitzt er richtig?', 'Is it right?');
  static const done = Bi('Geschafft!', 'Done!');
  static const knotsIntro = Bi(
    'Nimm eine Schnur oder einen Schnürsenkel und knote mit. Mit „Weiter“ '
        'legt sich das Seil Schritt für Schritt, das leuchtende Ende zeigt, '
        'wo es hingeht.',
    'Grab a cord or a shoelace and tie along. “Next” lays the rope step by '
        'step; the glowing end shows where it goes.',
  );

  static const safety = Bi('Sicherheit', 'Safety');
  static const info = Bi('Hintergrund und Tipps', 'Background and tips');
  static const sources = Bi('Quellen', 'Sources');
  static const pressNext = Bi(
    'Tippe auf „Weiter“, dann baut sich das Bild Schritt für Schritt auf.',
    'Tap “Next” and the picture builds up step by step.',
  );

  static Bi stepOf(int i, int n) => Bi('Schritt $i von $n', 'Step $i of $n');
}
