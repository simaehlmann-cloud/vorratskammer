import '../../l10n/bi.dart';

// Kompass-Übung: Marschzahl einstellen und den Kompass einnorden
// („Rot in die Hütte“). Rechnet in Grad, 0 = Norden, im Uhrzeigersinn.

/// Winkel auf 0 ≤ a < 360.
double normalizeDeg(double a) {
  final r = a % 360;
  return r < 0 ? r + 360 : r;
}

/// Kürzester Abstand zweier Richtungen, 0..180.
double angleDistance(double a, double b) {
  final d = (normalizeDeg(a) - normalizeDeg(b)).abs();
  return d > 180 ? 360 - d : d;
}

/// Toleranz beim Einstellen der Marschzahl und beim Einnorden.
const bearingTolerance = 2.0;
const alignTolerance = 4.0;

/// Himmelsrichtung zu einer Marschzahl (8 Richtungen).
Bi cardinal(double deg) {
  const names = [
    Bi('Norden', 'north'),
    Bi('Nordosten', 'northeast'),
    Bi('Osten', 'east'),
    Bi('Südosten', 'southeast'),
    Bi('Süden', 'south'),
    Bi('Südwesten', 'southwest'),
    Bi('Westen', 'west'),
    Bi('Nordwesten', 'northwest'),
  ];
  return names[((normalizeDeg(deg) + 22.5) ~/ 45) % 8];
}

/// Übungen: Marschzahlen, die eingestellt und dann gelaufen werden.
const compassTasks = [90, 225, 310];

const compassIntro = Bi(
  'Ein Plattenkompass zeigt dir eine Richtung, auch ohne Handy und Netz. '
      'Übe hier die zwei Handgriffe, die du draußen brauchst: Marschzahl '
      'einstellen und einnorden. Die rote Nadel zeigt immer nach Norden.',
  'A baseplate compass shows you a direction, even with no phone or '
      'signal. Practise the two moves you need outdoors: set the bearing '
      'and orient the compass. The red needle always points north.',
);

abstract final class CompassTexts {
  static Bi setBearing(int deg) => Bi(
    'Schritt 1: Dreh am Gehäuse (Ring), bis oben an der Markierung $deg° '
        'steht.',
    'Step 1: turn the housing (the ring) until $deg° is at the mark at the '
        'top.',
  );
  static const turnYourself = Bi(
    'Schritt 2: Jetzt dreh den ganzen Kompass (dich selbst), bis die rote '
        'Nadel genau in der Hütte liegt: im roten Umriss-Pfeil.',
    'Step 2: now turn the whole compass (yourself) until the red needle '
        'sits exactly inside the red outline arrow.',
  );
  static Bi walk(int deg) => Bi(
    'Richtig! Der Pfeil auf der Platte zeigt jetzt nach $deg°. Such dir in '
        'dieser Richtung einen Baum oder Felsen und geh hin.',
    'Correct! The arrow on the baseplate now points to $deg°. Pick a tree '
        'or rock in that direction and walk to it.',
  );
  static const nextTask = Bi('Nächste Übung', 'Next exercise');
  static const restart = Bi('Nochmal üben', 'Practise again');
  static const badge = Bi(
    'Kompass-Abzeichen: Du kannst Marschzahlen einstellen und einnorden.',
    'Compass badge: you can set bearings and orient your compass.',
  );
  static Bi task(int i, int n) => Bi('Übung $i von $n', 'Exercise $i of $n');
  static const bearing = Bi('Marschzahl', 'Bearing');
  static const dragHint = Bi(
    'Mit dem Finger im Kreis ziehen.',
    'Drag your finger in a circle.',
  );
  static const moreTitle = Bi('Ohne Kompass', 'Without a compass');
  static const more = [
    Bi(
      'Sonne: Gegen 13 Uhr Sommerzeit (12 Uhr Winterzeit) steht sie in '
          'Deutschland im Süden. Morgens im Osten, abends im Westen.',
      'Sun: around solar noon it is due south in the northern hemisphere. '
          'In the morning it is in the east, in the evening in the west.',
    ),
    Bi(
      'Uhr: Den kleinen Zeiger auf die Sonne richten. Die Mitte zwischen '
          'ihm und der 12 (Sommerzeit: der 1) zeigt nach Süden.',
      'Watch: point the hour hand at the sun. Halfway between it and 12 '
          '(1 during daylight saving time) is south.',
    ),
    Bi(
      'Entfernung: 100 m sind etwa 60 bis 70 Doppelschritte. Zähl deine '
          'einmal auf einer bekannten Strecke ab.',
      'Distance: 100 m (330 ft) is about 60 to 70 double steps. Count yours '
          'once over a known distance.',
    ),
    Bi(
      'Moos an Bäumen ist keine verlässliche Nordseite, es wächst dort, wo '
          'es feucht ist.',
      'Moss on trees is not a reliable sign of north; it grows wherever it '
          'is damp.',
    ),
  ];
}
