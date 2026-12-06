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
    'Zum Ausprobieren: Knoten und mehr',
    'Try it yourself: knots and more',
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

  static Bi stepOf(int i, int n) => Bi('Schritt $i von $n', 'Step $i of $n');
}
