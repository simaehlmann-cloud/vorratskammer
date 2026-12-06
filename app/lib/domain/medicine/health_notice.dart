import '../../l10n/bi.dart';

// Hinweis bei allen Gesundheitsinhalten (Erste Hilfe, Takt-Trainer,
// Hausapotheke): Die App ersetzt weder Kurs noch Arzt, und im Notfall
// zählt nur der Anruf. Die Nummer richtet sich nach dem gewählten Land.

/// Notrufnummer für den Rettungsdienst im gewählten Land: 911 in den USA,
/// sonst 112 (gilt in ganz Europa, auch in der Schweiz).
String emergencyNumber(String country) => country == 'us' ? '911' : '112';

/// Welcher Hinweis passt: bei Übungen auch der Kurs, bei Arzneimitteln
/// nur die ärztliche Beratung.
enum HealthNoticeKind { firstAid, medicine }

abstract final class HealthNoticeTexts {
  static Bi of(HealthNoticeKind kind, String number) => switch (kind) {
    HealthNoticeKind.firstAid => Bi(
      'Ersetzt keinen Erste-Hilfe-Kurs und keine ärztliche Beratung. '
          'Im echten Notfall sofort $number anrufen.',
      'Not a substitute for a first aid course or medical advice. '
          'In a real emergency, call $number right away.',
    ),
    HealthNoticeKind.medicine => Bi(
      'Ersetzt keine ärztliche Beratung. Im Notfall sofort $number '
          'anrufen.',
      'Not a substitute for medical advice. In an emergency, call '
          '$number right away.',
    ),
  };

  /// Kurzform in einer Zeile, wenn wenig Platz ist (kleines Handy, quer).
  /// Die Nummer steht vorn, damit sie nie abgeschnitten wird.
  static Bi short(String number) => Bi(
    'Notfall: $number · Kein Ersatz für Kurs oder Arzt',
    'Emergency: $number · No substitute for a course or doctor',
  );
}
