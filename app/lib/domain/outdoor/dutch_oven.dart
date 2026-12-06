import '../kitchen/recipe.dart';

// Briketts-Rechner für den Dutch Oven.
//
// Faustregel der Hersteller (Lodge, Petromax): Für rund 180 °C so viele
// Briketts wie der doppelte Durchmesser in Zoll, beim 12-Zoll-Topf also 24.
// Jedes Brikett mehr oder weniger ändert die Temperatur um etwa 7 °C
// (Lodge: 2 Briketts je 25 °F). Gilt für normale Holzkohlebriketts bei
// 15 bis 25 °C Außentemperatur ohne Wind. Wie die Glut verteilt wird, hängt
// vom Garen ab: Backen braucht Hitze von oben, Köcheln von unten.

/// Übliche Topfgrößen, Innendurchmesser in Zoll (Dutch Ovens werden auch
/// in Deutschland meist in Zoll verkauft).
const dutchOvenSizes = [8, 10, 12, 14, 16];

const minCelsius = 140;
const maxCelsius = 230;

/// Grad Celsius je Brikett.
const celsiusPerBriquette = 7;

/// Wie lange Holzkohlebriketts gleichmäßig heizen, bevor neue nachgelegt
/// werden müssen (Minuten).
const briquetteLifeMinutes = 45;

/// Alle so viele Minuten Topf und Deckel gegeneinander drehen.
const turnEveryMinutes = 15;

/// Ungefähr cm für die Anzeige neben den Zoll.
int inchToCm(int inch) => (inch * 2.54).round();

class BriquetteSplit {
  const BriquetteSplit({required this.top, required this.bottom});

  final int top;
  final int bottom;
  int get total => top + bottom;
}

/// Anteil der Glut auf dem Deckel je Garart.
double topShare(HeatMode mode) => switch (mode) {
  HeatMode.bake => 2 / 3,
  HeatMode.roast => 1 / 2,
  HeatMode.stew => 1 / 4,
  HeatMode.fry => 0,
};

/// Wie viele Briketts oben und unten für [celsius] im Topf mit
/// [diameterInch] Zoll. [coldOrWindy]: unter 10 °C draußen oder Wind
/// kosten Hitze, darum etwa 15 % mehr (mindestens 2).
BriquetteSplit briquettes({
  required int diameterInch,
  required int celsius,
  required HeatMode mode,
  bool coldOrWindy = false,
}) {
  final c = celsius.clamp(minCelsius, maxCelsius);
  var total = 2 * diameterInch + ((c - 180) / celsiusPerBriquette).round();
  if (coldOrWindy) {
    final extra = (total * 0.15).ceil();
    total += extra < 2 ? 2 : extra;
  }
  final top = (total * topShare(mode)).round();
  return BriquetteSplit(top: top, bottom: total - top);
}

enum TimerCue {
  /// Topf und Deckel je eine Vierteldrehung gegeneinander drehen.
  turn,

  /// Frische Glut nachlegen.
  refill,

  /// Garzeit um: nachschauen.
  done,
}

class TimerEvent {
  const TimerEvent(this.minute, this.cue);

  final int minute;
  final TimerCue cue;

  @override
  bool operator ==(Object other) =>
      other is TimerEvent && other.minute == minute && other.cue == cue;

  @override
  int get hashCode => Object.hash(minute, cue);

  @override
  String toString() => 'TimerEvent($minute, $cue)';
}

/// Was während [minutes] Garzeit wann zu tun ist. Drehen alle 15 Minuten,
/// neue Glut nach 45 Minuten (nur wenn danach noch mehr als 10 Minuten zu
/// garen sind), am Ende „fertig“. Fällt Drehen und Nachlegen zusammen, gilt
/// Nachlegen (dabei wird ohnehin gedreht).
List<TimerEvent> dutchOvenSchedule(int minutes) {
  final events = <TimerEvent>[];
  for (var m = turnEveryMinutes; m < minutes; m += turnEveryMinutes) {
    final refill = m % briquetteLifeMinutes == 0 && minutes - m > 10;
    events.add(TimerEvent(m, refill ? TimerCue.refill : TimerCue.turn));
  }
  events.add(TimerEvent(minutes, TimerCue.done));
  return events;
}
