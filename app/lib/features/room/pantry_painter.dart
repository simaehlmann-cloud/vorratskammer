import 'package:material_ui/material_ui.dart';

import 'room_layout.dart';

/// Gezeichneter Platzhalter der Speisekammer (Vektor). Wird ersetzt, sobald
/// die gerenderten Raum-Ebenen aus Blender vorliegen.
class PantryPainter extends CustomPainter {
  const PantryPainter();

  static const _wall = Color(0xFFF1E6D3);
  static const _wallShade = Color(0xFFE4D3B8);
  static const _floor = Color(0xFFB98B5E);
  static const _floorDark = Color(0xFF9C7149);
  static const _wood = Color(0xFF8A5A35);
  static const _woodLight = Color(0xFFA9744A);
  static const _ink = Color(0xFF4A3B2C);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / pantryLayoutSize.width,
      size.height / pantryLayoutSize.height,
    );
    final p = Paint();

    // Wand und Boden
    p.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [_wall, _wallShade],
    ).createShader(const Rect.fromLTWH(0, 0, 1000, 560));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 1000, 560), p);
    p.shader = null;
    p.color = _floor;
    canvas.drawRect(const Rect.fromLTWH(0, 560, 1000, 140), p);
    p.color = _floorDark;
    for (var x = 0.0; x < 1000; x += 125) {
      canvas.drawRect(Rect.fromLTWH(x, 560, 2, 140), p);
    }
    p.color = _ink.withValues(alpha: 0.18);
    canvas.drawRect(const Rect.fromLTWH(0, 556, 1000, 6), p);

    _shelfUnit(canvas);
    _wallShelfLeft(canvas);
    _waterCrates(canvas);
    _radioShelf(canvas);
    _firstAid(canvas);
    _documentTable(canvas);
    _backpack(canvas);
    canvas.restore();
  }

  void _shelfUnit(Canvas c) {
    final p = Paint()..color = _wood;
    // Seitenwände
    c.drawRect(const Rect.fromLTWH(310, 90, 16, 510), p);
    c.drawRect(const Rect.fromLTWH(674, 90, 16, 510), p);
    // Böden
    p.color = _woodLight;
    for (final y in [90.0, 220.0, 350.0, 480.0, 584.0]) {
      c.drawRect(Rect.fromLTWH(310, y, 380, 14), p);
    }
    // Inhalt: Gläser, Dosen, Packungen
    _cans(c, 340, 220, const Color(0xFFB5483B), 6);
    _boxes(c, 340, 350, const Color(0xFFE2B24A), 5);
    _jars(c, 340, 480, 6);
    _boxes(c, 340, 584, const Color(0xFF6C8E5E), 4);
  }

  void _cans(Canvas c, double x, double floorY, Color color, int n) {
    final p = Paint();
    for (var i = 0; i < n; i++) {
      final r = Rect.fromLTWH(x + i * 54, floorY - 70, 44, 70);
      p.color = color;
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)), p);
      p.color = Colors.white.withValues(alpha: 0.85);
      c.drawRect(Rect.fromLTWH(r.left, r.top + 24, r.width, 22), p);
      p.color = Colors.black.withValues(alpha: 0.15);
      c.drawRect(Rect.fromLTWH(r.left, r.top, r.width, 5), p);
    }
  }

  void _boxes(Canvas c, double x, double floorY, Color color, int n) {
    final p = Paint();
    for (var i = 0; i < n; i++) {
      final h = 80.0 + (i.isEven ? 16 : 0);
      final r = Rect.fromLTWH(x + i * 64, floorY - h, 56, h);
      p.color = color;
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(3)), p);
      p.color = Colors.white.withValues(alpha: 0.7);
      c.drawRect(Rect.fromLTWH(r.left + 8, r.top + 16, r.width - 16, 18), p);
    }
  }

  void _jars(Canvas c, double x, double floorY, int n) {
    final p = Paint();
    for (var i = 0; i < n; i++) {
      final r = Rect.fromLTWH(x + i * 54, floorY - 78, 44, 66);
      p.color = const Color(0xFFD9C8A0);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), p);
      p.color = const Color(0xFF7A5A3A);
      c.drawRect(Rect.fromLTWH(r.left + 4, floorY - 92, r.width - 8, 14), p);
    }
  }

  void _wallShelfLeft(Canvas c) {
    final p = Paint()..color = _woodLight;
    c.drawRect(const Rect.fromLTWH(50, 286, 210, 12), p);
    // Kiste mit Kerzen und Taschenlampe
    p.color = const Color(0xFF6E7F8C);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(70, 216, 120, 70),
        const Radius.circular(6),
      ),
      p,
    );
    p.color = const Color(0xFFFFF6DC);
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTWH(200 + i * 18.0, 220, 10, 66), p);
    }
    p.color = const Color(0xFFF2A93B);
    for (var i = 0; i < 3; i++) {
      c.drawOval(Rect.fromLTWH(201 + i * 18.0, 204, 8, 14), p);
    }
    p.color = const Color(0xFF2F3A44);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(84, 178, 90, 30),
        const Radius.circular(8),
      ),
      p,
    );
  }

  void _waterCrates(Canvas c) {
    final p = Paint();
    for (final (dx, dy) in [(60.0, 540.0), (160.0, 540.0), (100.0, 440.0)]) {
      p.color = const Color(0xFF3B6E8F);
      final crate = Rect.fromLTWH(dx, dy, 100, 100);
      c.drawRRect(RRect.fromRectAndRadius(crate, const Radius.circular(6)), p);
      // Flaschen hell, damit sie auch vor dunklem Grund nach Wasser aussehen.
      p.color = const Color(0xFFCFEAF7);
      for (var i = 0; i < 3; i++) {
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(dx + 10 + i * 30, dy - 30, 22, 48),
            const Radius.circular(8),
          ),
          p,
        );
      }
      p.color = const Color(0xFF2B4F68);
      c.drawRect(Rect.fromLTWH(dx, dy + 40, 100, 6), p);
    }
  }

  void _radioShelf(Canvas c) {
    final p = Paint()..color = _woodLight;
    c.drawRect(const Rect.fromLTWH(730, 218, 220, 12), p);
    p.color = const Color(0xFF8B3A2E);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(770, 140, 140, 78),
        const Radius.circular(10),
      ),
      p,
    );
    p.color = const Color(0xFF2E2A26);
    c.drawCircle(const Offset(810, 180), 24, p);
    p.color = const Color(0xFFEAD9B5);
    c.drawRect(const Rect.fromLTWH(846, 160, 50, 16), p);
    p
      ..color = const Color(0xFF2E2A26)
      ..strokeWidth = 3;
    c.drawLine(const Offset(900, 140), const Offset(930, 110), p);
  }

  void _firstAid(Canvas c) {
    final p = Paint()..color = Colors.white;
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(770, 270, 140, 120),
      const Radius.circular(10),
    );
    c.drawRRect(box, p);
    p
      ..color = _ink.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    c.drawRRect(box, p);
    p
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF3E8E5A);
    c.drawRect(const Rect.fromLTWH(826, 296, 28, 68), p);
    c.drawRect(const Rect.fromLTWH(806, 316, 68, 28), p);
  }

  void _documentTable(Canvas c) {
    final p = Paint()..color = _wood;
    c.drawRect(const Rect.fromLTWH(720, 540, 150, 12), p);
    c.drawRect(const Rect.fromLTWH(730, 552, 10, 88), p);
    c.drawRect(const Rect.fromLTWH(850, 552, 10, 88), p);
    p.color = const Color(0xFF3F5C8C);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(740, 470, 104, 70),
        const Radius.circular(4),
      ),
      p,
    );
    p.color = const Color(0xFFF6F0E2);
    c.drawRect(const Rect.fromLTWH(752, 462, 80, 10), p);
  }

  void _backpack(Canvas c) {
    final p = Paint()..color = const Color(0xFFD06A3A);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(880, 500, 100, 150),
        const Radius.circular(26),
      ),
      p,
    );
    p.color = const Color(0xFFB0552C);
    c.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(896, 570, 68, 60),
        const Radius.circular(12),
      ),
      p,
    );
    p
      ..color = const Color(0xFF7A3A1E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    c.drawArc(const Rect.fromLTWH(905, 478, 50, 44), 3.14, 3.14, false, p);
  }

  @override
  bool shouldRepaint(covariant PantryPainter oldDelegate) => false;
}
