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
}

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
