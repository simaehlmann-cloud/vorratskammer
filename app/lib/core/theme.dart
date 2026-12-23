import 'package:material_ui/material_ui.dart';

/// Ruhige, warme Farbwelt: Vorsorge ohne Alarmstimmung.
class AppColors {
  static const seed = Color(0xFF5B7B5A); // Salbeigrün
  static const good = Color(0xFF3E8E5A);
  static const warn = Color(0xFFE0A526);
  static const bad = Color(0xFFC8553D);

  /// Ampelfarbe für einen Erfüllungsgrad 0..1.
  static Color forRatio(double ratio) {
    if (ratio >= 1) return good;
    if (ratio >= 0.5) return warn;
    return bad;
  }

  /// Dieselbe Farbe, gut lesbar als Schrift auf hellem bzw. dunklem Grund
  /// (Kontrast mindestens 4,5 : 1). Gelb auf Weiß käme sonst nur auf 2 : 1.
  static Color asText(Color color, Brightness brightness) =>
      brightness == Brightness.dark
      ? Color.lerp(color, Colors.white, 0.35)!
      : Color.lerp(color, Colors.black, color == warn ? 0.45 : 0.2)!;
}

/// Sehr große Schrift (Bedienungshilfen)? Dann scrollen Seiten, die sonst
/// ganz auf den Bildschirm passen, statt unten abgeschnitten zu werden.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 16 * 1.3;

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.seed,
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    visualDensity: VisualDensity.standard,
    cardTheme: const CardThemeData(margin: EdgeInsets.zero),
  );
}
