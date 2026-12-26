import '../../l10n/bi.dart';

// Erste Hilfe zum Üben: Herzdruckmassage im richtigen Takt, Notruf und
// stabile Seitenlage. Grundlage: ERC-Leitlinien 2025 (Notruf sofort, noch
// vor der Atemkontrolle; 100–120 pro Minute, 5–6 cm tief), Kampagne „Prüfen. Rufen. Drücken.“ des German Resuscitation
// Council, DRK. Ersetzt keinen Erste-Hilfe-Kurs.

/// Zieltakt der Herzdruckmassage (pro Minute).
const cprMinRate = 100;
const cprMaxRate = 120;
const cprBeatRate = 110;

enum CprFeedback { faster, good, slower }

/// Takt aus den Zeitpunkten der letzten Drücker (mindestens 3), in
/// Drückern pro Minute. `null`, solange zu wenige da sind oder die Pause
/// zu lang war.
double? cprRate(List<DateTime> taps) {
  if (taps.length < 3) return null;
  final recent = taps.length > 6 ? taps.sublist(taps.length - 6) : taps;
  final span = recent.last.difference(recent.first).inMilliseconds;
  if (span <= 0) return null;
  final perMinute = (recent.length - 1) * 60000 / span;
  // Eine Pause von über 2 Sekunden zählt nicht als Takt.
  if (perMinute < 30) return null;
  return perMinute;
}

CprFeedback cprFeedback(double rate) => rate < cprMinRate
    ? CprFeedback.faster
    : (rate > cprMaxRate ? CprFeedback.slower : CprFeedback.good);

abstract final class FirstAidTexts {
  static const intro = Bi(
    'Erste Hilfe kann jeder, und Nichtstun ist der einzige Fehler. Hier '
        'übst du den Takt der Herzdruckmassage und den Notruf. Ein '
        'Erste-Hilfe-Kurs ersetzt das nicht, er macht dich aber sicher.',
    'Anyone can give first aid, and doing nothing is the only mistake. Here '
        'you practice the rhythm of chest compressions and the emergency '
        'call. It does not replace a first aid course, but a course makes '
        'you confident.',
  );
  static const cprTitle = Bi('Prüfen, Rufen, Drücken', 'Check, call, compress');
  static const cprSteps = [
    Bi(
      'Prüfen: Laut ansprechen, an den Schultern rütteln. Keine Reaktion? '
          'Dann sofort den Notruf wählen.',
      'Check: speak loudly and shake their shoulders. No response? Then call '
          'the emergency number right away.',
    ),
    Bi(
      'Rufen: 112 anrufen, Lautsprecher an. Dabei Kopf überstrecken und '
          'höchstens 10 Sekunden prüfen: Atmet die Person normal? '
          'Schnappatmung ist keine normale Atmung. Wenn möglich jemanden '
          'einen Defibrillator (AED) holen lassen.',
      'Call: dial 112 (911 in the US) on speaker. Meanwhile tilt the head '
          'back and check for no more than 10 seconds: are they breathing '
          'normally? Gasping is not normal breathing. If possible, send '
          'someone for a defibrillator (AED).',
    ),
    Bi(
      'Drücken, wenn sie nicht normal atmet: Handballen auf die Mitte des Brustkorbs, Arme gestreckt, '
          '5 bis 6 cm tief, 100 bis 120 Mal pro Minute. Nicht aufhören, bis '
          'Hilfe da ist.',
      'Compress if not breathing normally: heel of the hand on the center of the chest, arms straight, '
          '5 to 6 cm (2 to 2.4 in) deep, 100 to 120 times a minute. Do not '
          'stop until help arrives.',
    ),
  ];
  static const trainerTitle = Bi('Takt-Trainer', 'Rhythm trainer');
  static const trainerHint = Bi(
    'Tippe unten auf den roten Knopf, jedes Mal wenn die Hände im Bild nach '
        'unten drücken und der Knopf aufleuchtet. Ziel: 100 bis 120 Mal pro '
        'Minute. „Stayin’ Alive“ von den Bee Gees hat genau diesen Takt.',
    'Tap the red button below every time the hands in the picture push down '
        'and the button lights up. Aim for 100 to 120 times a minute. '
        '“Stayin’ Alive” by the Bee Gees has exactly this beat.',
  );
  static const press = Bi('Hier im Takt tippen', 'Tap here to the beat');
  static const tabTrainer = Bi('Takt üben', 'Rhythm');
  static const tabSteps = Bi('Ablauf', 'What to do');
  static const tabRecovery = Bi('Seitenlage', 'Recovery');
  static Bi count(int n) => Bi('$n Mal gedrückt', '$n compressions');
  static Bi rate(int r) =>
      Bi('Dein Takt: $r pro Minute', 'Your rate: $r per minute');
  static Bi feedback(CprFeedback f) => switch (f) {
    CprFeedback.faster => const Bi('Etwas schneller!', 'A bit faster!'),
    CprFeedback.good => const Bi('Genau richtig!', 'Just right!'),
    CprFeedback.slower => const Bi('Etwas langsamer!', 'A bit slower!'),
  };
  static const depth = Bi('5–6 cm', '2–2.4 in');

  /// Mit der Nummer des gewählten Landes (112 oder 911).
  static Bi callTitle(String number) =>
      Bi('Der Notruf: $number', 'The emergency call: $number');
  static const callIntro = Bi(
    '112 gilt in ganz Europa, kostenlos, auch ohne Guthaben. In den USA ist '
        'es die 911. Die Leitstelle '
        'fragt alles Wichtige ab. Leg erst auf, wenn sie es sagt.',
    '112 works across Europe (911 in the US), free of charge. The '
        'dispatcher asks for everything important. Only hang up when they '
        'tell you to.',
  );
  static const callQuestions = [
    (
      'place',
      Bi('Wo ist es passiert?', 'Where did it happen?'),
      Bi(
        'Ort, Straße, Hausnummer. Im Wald: Waldweg, Parkplatz, '
            'Rettungspunkt-Schild.',
        'Town, street, number. In the woods: trail, parking lot, emergency '
            'meeting point sign.',
      ),
    ),
    (
      'what',
      Bi('Was ist passiert?', 'What happened?'),
      Bi(
        'Unfall, Sturz, bewusstlos, Brand …',
        'Accident, fall, unconscious, fire …',
      ),
    ),
    (
      'people',
      Bi('Wie viele Verletzte?', 'How many injured?'),
      Bi('Auch Kinder oder Schwangere?', 'Any children or pregnant women?'),
    ),
    (
      'injuries',
      Bi('Welche Verletzungen?', 'What injuries?'),
      Bi(
        'Atmet die Person? Blutet sie stark? Ist sie ansprechbar?',
        'Are they breathing? Bleeding heavily? Responsive?',
      ),
    ),
    (
      'wait',
      Bi('Warten auf Rückfragen', 'Wait for questions'),
      Bi(
        'Nicht auflegen. Die Leitstelle leitet dich bei der Wiederbelebung '
            'auch am Telefon an.',
        'Do not hang up. The dispatcher can also guide you through CPR on '
            'the phone.',
      ),
    ),
  ];

  static const recoveryTitle = Bi('Stabile Seitenlage', 'Recovery position');
  static const recoverySteps = [
    Bi(
      'Nur wenn die Person bewusstlos ist, aber normal atmet. Neben ihr '
          'knien, den nahen Arm angewinkelt nach oben legen.',
      'Only if the person is unconscious but breathing normally. Kneel '
          'beside them and place the near arm bent upwards.',
    ),
    Bi(
      'Den fernen Arm vor der Brust kreuzen, Handrücken an die nahe Wange.',
      'Bring the far arm across the chest, back of the hand against the near '
          'cheek.',
    ),
    Bi(
      'Das ferne Bein am Knie anwinkeln und die Person daran zu dir drehen.',
      'Bend the far leg at the knee and roll the person towards you by it.',
    ),
    Bi(
      'Kopf überstrecken, Mund leicht nach unten, damit Erbrochenes '
          'abfließt. Atmung regelmäßig prüfen und zudecken.',
      'Tilt the head back with the mouth slightly downwards so vomit can '
          'drain. Check breathing regularly and cover them up.',
    ),
  ];
  static const source = Bi(
    'Quellen: European Resuscitation Council, Leitlinien 2025; German '
        'Resuscitation Council, „Prüfen. Rufen. Drücken.“; Deutsches Rotes '
        'Kreuz.',
    'Sources: European Resuscitation Council Guidelines 2025; American '
        'Heart Association, Hands-Only CPR; Red Cross.',
  );
}
