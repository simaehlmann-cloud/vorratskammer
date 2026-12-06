/// Ein Punkt einer Seilbahn im Zeichenraum 0..100 (x) × 0..[ropeHeight]
/// (y). [z] sagt, was oben liegt: Wo sich zwei Seilstücke kreuzen, liegt
/// das mit dem größeren z oben. z < 0 heißt hinter einem Pfahl.
class RopePoint {
  const RopePoint(this.x, this.y, [this.z = 0]);

  final double x;
  final double y;
  final double z;
}

/// Ein Seil (oder Seilstück). [animated]: Dieses Ende wird Schritt für
/// Schritt gelegt; sonst liegt das Seil von Anfang an da.
class RopeStrand {
  const RopeStrand(this.points, {this.animated = true, this.color = 0});

  final List<RopePoint> points;
  final bool animated;

  /// Farbe: 0 = Seil 1 (orange), 1 = Seil 2 (blau).
  final int color;
}

/// Was das Seil festhält.
enum RopeProp {
  none,

  /// Senkrechter Pfahl oder Baum in der Mitte ([RopeScene.propX]).
  pole,

  /// Waagrechte Stange (z. B. Firstleine, Ast).
  bar,

  /// Hering im Boden, unten.
  peg,
}

/// Ein Bild aus einem oder zwei Seilen und optional einem Pfahl.
class RopeScene {
  const RopeScene({
    required this.strands,
    this.prop = RopeProp.none,
    this.propX = 50,
    this.propY = 35,
    this.height = 70,
  });

  final List<RopeStrand> strands;
  final RopeProp prop;

  /// Lage des Pfahls (x) bzw. der Stange (y).
  final double propX;
  final double propY;

  /// Höhe des Zeichenraums (Breite immer 100).
  final double height;
}
