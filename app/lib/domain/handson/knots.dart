import '../../l10n/bi.dart';
import 'rope.dart';

/// Ein Schritt beim Knoten: Bis zu welchem Punkt des beweglichen Seils
/// gelegt ist, und was zu tun ist.
class KnotStep {
  const KnotStep(this.untilPoint, this.text);

  /// Index in [RopeStrand.points] des beweglichen Seils.
  final int untilPoint;
  final Bi text;
}

class Knot {
  const Knot({
    required this.id,
    required this.title,
    required this.use,
    required this.scene,
    required this.steps,
    required this.check,
  });

  final String id;
  final Bi title;

  /// Wofür man ihn braucht.
  final Bi use;
  final RopeScene scene;
  final List<KnotStep> steps;

  /// Woran man erkennt, dass er richtig sitzt.
  final Bi check;
}

const knots = <Knot>[
  Knot(
    id: 'figure_eight',
    title: Bi('Achterknoten', 'Figure-eight knot'),
    use: Bi(
      'Stopperknoten am Seilende: Er verhindert, dass ein Seil durch eine '
          'Öse oder einen Ring rutscht, und lässt sich auch nach Last noch '
          'lösen.',
      'A stopper knot at the end of a rope: it keeps the rope from slipping '
          'through an eyelet or ring and still unties after loading.',
    ),
    scene: RopeScene(
      height: 70,
      strands: [
        RopeStrand([
          RopePoint(2, 45),
          RopePoint(25, 45),
          RopePoint(45, 45),
          RopePoint(62, 45),
          RopePoint(78, 40),
          RopePoint(85, 25),
          RopePoint(75, 12),
          RopePoint(60, 12),
          RopePoint(48, 30),
          RopePoint(42, 47, 1),
          RopePoint(38, 60),
          RopePoint(27, 62),
          RopePoint(21, 52),
          RopePoint(26, 44, -1),
          RopePoint(34, 30),
          RopePoint(45, 25),
          RopePoint(52, 24, 1),
          RopePoint(66, 27),
          RopePoint(80, 31, -1),
          RopePoint(96, 34),
        ]),
      ],
    ),
    steps: [
      KnotStep(
        7,
        Bi(
          'Das Seilende nach rechts legen und zu einer großen Schlaufe nach '
              'oben umbiegen.',
          'Lay the end to the right and bend it up into a large loop.',
        ),
      ),
      KnotStep(
        13,
        Bi(
          'Das Ende über das Seil nach unten führen und einmal hinten um das '
              'Seil herum: So entsteht die Acht.',
          'Take the end down over the rope and once around behind it: this '
              'makes the eight.',
        ),
      ),
      KnotStep(
        19,
        Bi(
          'Das Ende von vorn durch die erste Schlaufe stecken.',
          'Push the end through the first loop from the front.',
        ),
      ),
    ],
    check: Bi(
      'Festziehen: Von der Seite sieht man eine liegende Acht. Das Ende '
          'sollte mindestens eine Handbreit überstehen.',
      'Pull it tight: from the side you see an eight lying down. Leave at '
          'least a hand’s width of tail.',
    ),
  ),
  Knot(
    id: 'clove_hitch',
    title: Bi('Mastwurf (Webeleinstek)', 'Clove hitch'),
    use: Bi(
      'Schnell an Baum, Pfahl oder Stange befestigt, etwa für die '
          'Firstleine vom Tarp. Lässt sich leicht nachstellen.',
      'Quickly ties a line to a tree, post or pole, for example a tarp '
          'ridgeline. Easy to adjust.',
    ),
    scene: RopeScene(
      height: 70,
      prop: RopeProp.pole,
      propX: 50,
      strands: [
        RopeStrand([
          RopePoint(2, 34, 0.3),
          RopePoint(30, 33, 0.3),
          RopePoint(47, 31, 0.3),
          RopePoint(55, 28.5, 0.3),
          RopePoint(59.5, 25, 0),
          RopePoint(55, 21.5, -1),
          RopePoint(48, 19, -1),
          RopePoint(43, 17, -0.3),
          RopePoint(40.5, 14, 0.5),
          RopePoint(44, 12, 1),
          RopePoint(48, 17, 1),
          RopePoint(54, 34, 1),
          RopePoint(56.5, 44, 1),
          RopePoint(59.5, 48.5, 0.3),
          RopePoint(56, 51.5, -0.5),
          RopePoint(50, 49, -1),
          RopePoint(45, 46, -1),
          RopePoint(42.2, 43, -0.3),
          RopePoint(40.5, 39.5, 0.3),
          RopePoint(45, 37.5, 0.3),
          RopePoint(60, 37.5, 0.3),
          RopePoint(80, 38),
          RopePoint(97, 39),
        ]),
      ],
    ),
    steps: [
      KnotStep(
        8,
        Bi(
          'Das Seil einmal um den Pfahl legen.',
          'Pass the rope once around the post.',
        ),
      ),
      KnotStep(
        12,
        Bi(
          'Vorn schräg über das eigene Seil kreuzen: Das gibt das X.',
          'Cross diagonally over your own rope at the front: that makes the '
              'X.',
        ),
      ),
      KnotStep(
        17,
        Bi(
          'Ein zweites Mal um den Pfahl herum.',
          'Go around the post a second time.',
        ),
      ),
      KnotStep(
        22,
        Bi(
          'Das Ende unter dem X durchstecken, sodass es neben dem anderen '
              'Ende in die Gegenrichtung herauskommt.',
          'Tuck the end under the X so it comes out next to the other end, '
              'pointing the opposite way.',
        ),
      ),
    ],
    check: Bi(
      'Beide Enden kommen parallel unter dem X heraus, in entgegengesetzte '
          'Richtungen. Hält nur unter Zug; zur Sicherheit einen halben Schlag '
          'dazu.',
      'Both ends come out parallel under the X, in opposite directions. It '
          'only holds under load; add a half hitch to be safe.',
    ),
  ),
  Knot(
    id: 'bowline',
    title: Bi('Palstek', 'Bowline'),
    use: Bi(
      'Die feste Schlaufe, die sich nicht zuzieht: zum Aufhängen, um einen '
          'Baum, zur Rettung um den Körper. Hält unter Last und geht danach '
          'trotzdem wieder auf.',
      'The fixed loop that does not tighten: for hanging things up, around a '
          'tree, or around a person in a rescue. Holds under load and still '
          'unties afterwards.',
    ),
    scene: RopeScene(
      height: 86,
      strands: [
        RopeStrand([
          RopePoint(50, 0),
          RopePoint(50, 12),
          RopePoint(50, 22, 0),
          RopePoint(50, 34, 0),
          RopePoint(45, 42),
          RopePoint(36, 41),
          RopePoint(31, 32),
          RopePoint(35, 24),
          RopePoint(42, 21, 0),
          RopePoint(50, 20.5, 1),
          RopePoint(58, 22),
          RopePoint(64, 30),
          RopePoint(66, 48),
          RopePoint(66, 66),
          RopePoint(50, 82),
          RopePoint(34, 70),
          RopePoint(30, 55),
          RopePoint(33, 47),
          RopePoint(37, 43),
          RopePoint(40, 41.5, -1),
          RopePoint(41, 33),
          RopePoint(41, 21, 1),
          RopePoint(41, 12),
          RopePoint(45, 7, -1),
          RopePoint(50, 6, -1),
          RopePoint(55, 7, -1),
          RopePoint(59, 12),
          RopePoint(56, 21.5, 1),
          RopePoint(52, 27),
          RopePoint(50, 30, 1),
          RopePoint(46, 35),
          RopePoint(45.5, 41.5, -1),
          RopePoint(47, 50),
          RopePoint(48, 60),
        ]),
      ],
    ),
    steps: [
      KnotStep(
        10,
        Bi(
          'Eine kleine Schlaufe legen, das Ende liegt dabei oben. Das ist das '
              'Kaninchenloch, das Seil darüber der Baum.',
          'Make a small loop with the end lying on top. This is the rabbit '
              'hole, and the rope above it is the tree.',
        ),
      ),
      KnotStep(
        22,
        Bi(
          'Eine große Schlaufe in der gewünschten Größe lassen und das Ende '
              'von hinten durch das Kaninchenloch nach oben führen: Das '
              'Kaninchen kommt aus dem Bau.',
          'Leave a big loop of the size you want and bring the end up through '
              'the rabbit hole from behind: the rabbit comes out of its hole.',
        ),
      ),
      KnotStep(
        27,
        Bi('Hinten um den Baum herum.', 'Around the back of the tree.'),
      ),
      KnotStep(
        33,
        Bi(
          'Und wieder zurück ins Loch: Das Ende läuft neben sich selbst nach '
              'unten in die große Schlaufe.',
          'And back down the hole: the end runs down beside itself into the '
              'big loop.',
        ),
      ),
    ],
    check: Bi(
      'Am Ende und der Schlaufe gegeneinander festziehen. Das Ende liegt '
          'innen in der großen Schlaufe; liegt es außen, ist es ein '
          'unsicherer „linker“ Palstek.',
      'Tighten by pulling the end and the loop against the standing part. '
          'The end lies inside the big loop; if it is outside, it is a less '
          'secure left-hand bowline.',
    ),
  ),
  Knot(
    id: 'reef_knot',
    title: Bi('Kreuzknoten', 'Reef knot'),
    use: Bi(
      'Verbindet zwei gleich dicke Seilenden, etwa um ein Bündel, einen '
          'Verband oder einen Sack. Nicht für Lasten, an denen jemand hängt.',
      'Joins two ends of the same thickness, for example around a bundle, a '
          'bandage or a sack. Not for loads that someone hangs from.',
    ),
    scene: RopeScene(
      height: 70,
      strands: [
        RopeStrand([
          RopePoint(2, 29),
          RopePoint(20, 29),
          RopePoint(32, 29, -1),
          RopePoint(40, 29),
          RopePoint(48, 29, 1),
          RopePoint(58, 29),
          RopePoint(64, 31),
          RopePoint(66, 34, -1),
          RopePoint(67, 37),
          RopePoint(66, 41, 1),
          RopePoint(62, 44.5),
          RopePoint(55, 45.5),
          RopePoint(48, 45.5, -1),
          RopePoint(40, 45.5),
          RopePoint(32, 45.5, 1),
          RopePoint(20, 45.5),
          RopePoint(2, 45.5),
        ], animated: false),
        RopeStrand([
          RopePoint(98, 33.5),
          RopePoint(80, 33.5),
          RopePoint(66, 33.5, 1),
          RopePoint(55, 33),
          RopePoint(50, 31),
          RopePoint(46, 27, -1),
          RopePoint(39, 23),
          RopePoint(33, 26),
          RopePoint(31, 30, 1),
          RopePoint(29.5, 37),
          RopePoint(31, 44, -1),
          RopePoint(36, 50),
          RopePoint(44, 49),
          RopePoint(48, 46, 1),
          RopePoint(52, 42.5),
          RopePoint(58, 41),
          RopePoint(66.5, 41, -1),
          RopePoint(80, 41),
          RopePoint(98, 41),
        ], color: 1),
      ],
    ),
    steps: [
      KnotStep(
        3,
        Bi(
          'Mit dem orangen Seil eine Bucht legen (eine U-Form). Das blaue '
              'Ende von rechts darüber durch die Bucht führen.',
          'Make a bight (a U shape) in the orange rope. Bring the blue end '
              'from the right over it into the bight.',
        ),
      ),
      KnotStep(
        8,
        Bi(
          'Unter dem oberen orangen Strang durch und links herum.',
          'Under the upper orange strand and around to the left.',
        ),
      ),
      KnotStep(
        13,
        Bi(
          'Über und unter dem unteren Strang zurück: Beide blauen Enden '
              'kommen auf derselben Seite heraus.',
          'Back over and under the lower strand: both blue ends come out on '
              'the same side.',
        ),
      ),
      KnotStep(
        18,
        Bi(
          'Durch die Bucht wieder nach rechts. Merksatz: rechts über links, '
              'links über rechts.',
          'Back through the bight to the right. Remember: right over left, '
              'left over right.',
        ),
      ),
    ],
    check: Bi(
      'Beide Enden einer Farbe liegen auf derselben Seite und parallel. '
          'Liegen sie quer, ist es ein Altweiberknoten, der rutscht.',
      'Both ends of each color lie on the same side and parallel. If they '
          'stick out crosswise, it is a granny knot, which slips.',
    ),
  ),
  Knot(
    id: 'taut_line',
    title: Bi('Spannknoten', 'Taut-line hitch'),
    use: Bi(
      'Für Zeltleinen und Tarp-Abspannungen: Der Knoten lässt sich an der '
          'Leine verschieben, um nachzuspannen, und hält, sobald Zug drauf '
          'ist.',
      'For tent guy lines and tarp lines: the knot slides along the line to '
          'tighten it and holds as soon as it is under load.',
    ),
    scene: RopeScene(
      height: 86,
      prop: RopeProp.peg,
      propX: 50,
      propY: 66,
      strands: [
        RopeStrand([
          RopePoint(40, 0),
          RopePoint(40, 20),
          RopePoint(40, 50),
          RopePoint(40, 64),
          RopePoint(42, 69, -1),
          RopePoint(50, 71.5, -1),
          RopePoint(58, 69, -1),
          RopePoint(60, 62),
          RopePoint(60, 45),
          RopePoint(58, 37),
          RopePoint(52, 34.5),
          RopePoint(46, 34),
          RopePoint(40, 34, 1),
          RopePoint(34, 33.5),
          RopePoint(32.5, 36.5),
          RopePoint(34.5, 39.5),
          RopePoint(40, 40, -1),
          RopePoint(46, 40.5),
          RopePoint(48, 43),
          RopePoint(46, 45.5),
          RopePoint(40, 46, 1),
          RopePoint(34, 46),
          RopePoint(32.5, 49),
          RopePoint(34.5, 52),
          RopePoint(40, 52.5, -1),
          RopePoint(46, 53),
          RopePoint(50, 51),
          RopePoint(52, 42),
          RopePoint(52, 34, 1),
          RopePoint(51, 24),
          RopePoint(46, 21),
          RopePoint(40, 20, 1),
          RopePoint(34, 19.5),
          RopePoint(32.5, 22.5),
          RopePoint(34.5, 25.5),
          RopePoint(40, 26, -1),
          RopePoint(46, 26.5),
          RopePoint(52, 27.5, -1),
          RopePoint(60, 28),
          RopePoint(72, 29),
        ]),
      ],
    ),
    steps: [
      KnotStep(
        11,
        Bi(
          'Die Leine vom Zelt um den Hering legen und das Ende wieder nach '
              'oben führen.',
          'Pass the line from the tent around the peg and bring the end back '
              'up.',
        ),
      ),
      KnotStep(
        19,
        Bi(
          'Das Ende einmal um die Leine wickeln, innerhalb der Schlaufe, in '
              'Richtung Hering.',
          'Wrap the end once around the line, inside the loop, towards the '
              'peg.',
        ),
      ),
      KnotStep(
        25,
        Bi(
          'Ein zweites Mal daneben wickeln, ebenfalls innerhalb der Schlaufe.',
          'Wrap it a second time next to the first, also inside the loop.',
        ),
      ),
      KnotStep(
        39,
        Bi(
          'Dann außerhalb der Schlaufe, oberhalb der Wicklungen, ein drittes '
              'Mal herum und das Ende unter sich selbst durchziehen.',
          'Then go around once more outside the loop, above the wraps, and '
              'tuck the end under itself.',
        ),
      ),
    ],
    check: Bi(
      'Den Knoten vom Hering weg zum Zelt schieben spannt die Leine, zum '
          'Hering hin lockert sie. Unter Zug darf er nicht von selbst rutschen.',
      'Sliding the knot away from the peg, towards the tent, tightens the '
          'line; towards the peg loosens it. Under load it must not slip by '
          'itself.',
    ),
  ),
];
