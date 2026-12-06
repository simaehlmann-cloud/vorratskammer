/// Farbschema der Oberfläche.
enum ThemeChoice {
  /// Wie das Gerät (Standard).
  system,
  light,
  dark;

  static ThemeChoice parse(Object? v) => switch (v) {
    'light' => light,
    'dark' => dark,
    _ => system,
  };
}

/// Persönliche Einstellungen, die nichts am Vorrat ändern.
///
/// Gespeichert wird nur, was vom Standard abweicht, damit alte und neue
/// App-Versionen dieselbe Datei lesen können.
class AppSettings {
  const AppSettings({
    this.theme = ThemeChoice.system,
    this.haptics = true,
    this.celebrations = true,
    this.timerSound = true,
  });

  /// System, hell oder dunkel.
  final ThemeChoice theme;

  /// Kurzes Vibrieren bei Takt, Kompass, Erfolgen und Zeitschaltuhr.
  final bool haptics;

  /// Erfolgsmeldung, wenn ein Bereich vollständig ist oder ein Meilenstein
  /// erreicht wird.
  final bool celebrations;

  /// Signalton der Zeitschaltuhr (Dutch Oven).
  final bool timerSound;

  bool get isDefault =>
      theme == ThemeChoice.system && haptics && celebrations && timerSound;

  AppSettings copyWith({
    ThemeChoice? theme,
    bool? haptics,
    bool? celebrations,
    bool? timerSound,
  }) => AppSettings(
    theme: theme ?? this.theme,
    haptics: haptics ?? this.haptics,
    celebrations: celebrations ?? this.celebrations,
    timerSound: timerSound ?? this.timerSound,
  );

  Map<String, dynamic> toJson() => {
    if (theme != ThemeChoice.system) 'theme': theme.name,
    if (!haptics) 'haptics': false,
    if (!celebrations) 'celebrations': false,
    if (!timerSound) 'timerSound': false,
  };

  /// Liest tolerant: Unbekanntes fällt auf den Standard zurück.
  factory AppSettings.fromJson(Object? json) {
    if (json is! Map) return const AppSettings();
    return AppSettings(
      theme: ThemeChoice.parse(json['theme']),
      haptics: json['haptics'] != false,
      celebrations: json['celebrations'] != false,
      timerSound: json['timerSound'] != false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.theme == theme &&
      other.haptics == haptics &&
      other.celebrations == celebrations &&
      other.timerSound == timerSound;

  @override
  int get hashCode => Object.hash(theme, haptics, celebrations, timerSound);
}
