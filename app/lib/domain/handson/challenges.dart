import '../../l10n/bi.dart';

/// Eine Mitmach-Probe zum Abhaken. Sind alle Aufgaben erledigt, gibt es
/// das Abzeichen. Ideen nach BBK-Ratgeber „Katastrophenalarm“ und dem
/// Aufruf, die Vorsorge einmal im Alltag zu testen.
class Challenge {
  const Challenge({
    required this.id,
    required this.icon,
    required this.badge,
    required this.title,
    required this.intro,
    required this.tasks,
    required this.tip,
  });

  final String id;

  /// Name eines Material-Symbols (siehe guide_icons.dart).
  final String icon;

  /// Farbe des Abzeichens (ARGB).
  final int badge;
  final Bi title;
  final Bi intro;
  final List<ChallengeTask> tasks;

  /// Was man aus der Probe mitnimmt.
  final Bi tip;

  /// Schlüssel einer Aufgabe im Speicher.
  String keyOf(ChallengeTask t) => '$id/${t.id}';

  int doneCount(Set<String> done) =>
      tasks.where((t) => done.contains(keyOf(t))).length;

  bool isComplete(Set<String> done) => doneCount(done) == tasks.length;
}

class ChallengeTask {
  const ChallengeTask(this.id, this.text);

  final String id;
  final Bi text;
}

/// Entfernt gespeicherte Häkchen, die zu keiner bekannten Aufgabe mehr
/// gehören (z. B. nach einem Update mit geänderten Aufgaben).
Set<String> knownChallengeKeys(Iterable<String> raw) {
  final valid = {
    for (final c in challenges)
      for (final t in c.tasks) c.keyOf(t),
  };
  return {
    for (final k in raw)
      if (valid.contains(k)) k,
  };
}

Challenge challengeById(String id) => challenges.firstWhere((c) => c.id == id);

const challenges = <Challenge>[
  Challenge(
    id: 'power_weekend',
    icon: 'power_off',
    badge: 0xFFF2A900,
    title: Bi('Wochenende ohne Strom', 'A weekend without power'),
    intro: Bi(
      'Ein Samstag und Sonntag, an dem ihr so tut, als wäre der Strom weg. '
          'Kühlschrank und Gefriertruhe laufen weiter, alles andere bleibt '
          'aus. So merkt ihr in Ruhe, was fehlt.',
      'One Saturday and Sunday where you act as if the power is out. Fridge '
          'and freezer keep running, everything else stays off. That way '
          'you calmly find out what is missing.',
    ),
    tasks: [
      ChallengeTask(
        'light',
        Bi(
          'Abends nur Taschenlampe, Stirnlampe oder Laterne benutzen.',
          'Use only flashlights, headlamps or lanterns in the evening.',
        ),
      ),
      ChallengeTask(
        'cook',
        Bi(
          'Eine warme Mahlzeit ohne Herd kochen, mit Campingkocher draußen '
              'oder auf dem Balkon, nie in geschlossenen Räumen.',
          'Cook one hot meal without the stove, on a camping stove outdoors '
              'or on the balcony, never indoors.',
        ),
      ),
      ChallengeTask(
        'radio',
        Bi(
          'Nachrichten über das Batterie- oder Kurbelradio hören und den '
              'Sender für eure Region notieren.',
          'Listen to the news on a battery or crank radio and note the '
              'station for your region.',
        ),
      ),
      ChallengeTask(
        'phone',
        Bi(
          'Handys nur über Powerbank oder Solarlader aufladen.',
          'Charge phones only from a power bank or solar charger.',
        ),
      ),
      ChallengeTask(
        'fridge',
        Bi(
          'Einen Tag lang den Kühlschrank so selten wie möglich öffnen. '
              'Vorher überlegen, was ihr braucht.',
          'For one day open the fridge as rarely as possible. Plan what you '
              'need beforehand.',
        ),
      ),
      ChallengeTask(
        'warm',
        Bi(
          'Einen Abend ohne Heizung auskommen: Decken, warme Getränke, alle '
              'in einem Raum.',
          'Spend one evening without heating: blankets, hot drinks, everyone '
              'in one room.',
        ),
      ),
      ChallengeTask(
        'fun',
        Bi(
          'Ein Spiel, Buch oder Gespräch ohne Bildschirm, auch für die '
              'Kinder.',
          'A game, a book or a talk without screens, kids included.',
        ),
      ),
      ChallengeTask(
        'notes',
        Bi(
          'Aufschreiben, was gefehlt hat, und es auf die Einkaufsliste '
              'setzen.',
          'Write down what was missing and put it on the shopping list.',
        ),
      ),
    ],
    tip: Bi(
      'Fast jede Familie entdeckt dabei etwas: leere Batterien, kein '
          'Dosenöffner ohne Strom, zu wenig Licht im Bad.',
      'Almost every family discovers something: flat batteries, no manual '
          'can opener, too little light in the bathroom.',
    ),
  ),
  Challenge(
    id: 'water_day',
    icon: 'water_drop',
    badge: 0xFF2E7DBA,
    title: Bi('Ein Tag nur Vorratswasser', 'One day on stored water'),
    intro: Bi(
      'Einen Tag lang kommt kein Wasser aus dem Hahn, nur aus euren '
          'Flaschen und Kanistern. Die Toilette darf ihr ausnahmsweise '
          'normal spülen.',
      'For one day no water comes from the tap, only from your bottles and '
          'canisters. You may flush the toilet as usual.',
    ),
    tasks: [
      ChallengeTask(
        'mark',
        Bi(
          'Morgens notieren, wie viel Wasser ihr im Vorrat habt.',
          'In the morning, note how much water you have stored.',
        ),
      ),
      ChallengeTask(
        'drink',
        Bi(
          'Trinken und Kaffee oder Tee nur aus dem Vorrat.',
          'Drinks, coffee and tea only from the supply.',
        ),
      ),
      ChallengeTask(
        'cook',
        Bi(
          'Ein Gericht kochen, das wenig Wasser braucht, zum Beispiel Nudeln '
              'im Topf mit Deckel.',
          'Cook a dish that needs little water, such as pasta in a covered '
              'pot.',
        ),
      ),
      ChallengeTask(
        'wash',
        Bi(
          'Hände waschen und Zähne putzen mit Becher und Waschschüssel.',
          'Wash hands and brush teeth with a cup and a basin.',
        ),
      ),
      ChallengeTask(
        'dishes',
        Bi(
          'Geschirr mit einer Schüssel Spülwasser abwaschen.',
          'Wash the dishes in a single bowl of water.',
        ),
      ),
      ChallengeTask(
        'count',
        Bi(
          'Abends nachmessen: Wie viele Liter hat jede Person gebraucht? '
              'Zum Trinken und Kochen rechnen Behörden je nach Land mit 2 bis '
              '3 Litern pro Person und Tag.',
          'In the evening, measure: how many liters did each person use? '
              'Agencies plan with 2 to 3 liters per person per day for '
              'drinking and cooking, in the US with one gallon including '
              'hygiene.',
        ),
      ),
    ],
    tip: Bi(
      'Die meisten brauchen mehr als gedacht. Ein Kanister mit Hahn spart '
          'beim Händewaschen viel.',
      'Most people need more than they think. A canister with a tap saves a '
          'lot when washing hands.',
    ),
  ),
  Challenge(
    id: 'pantry_cooking',
    icon: 'bakery_dining',
    badge: 0xFFB5562C,
    title: Bi('Drei Tage aus dem Vorrat', 'Three days from the pantry'),
    intro: Bi(
      'Drei Tage nicht einkaufen und nur kochen, was im Vorrat steht. Dabei '
          'wird gleichzeitig das Älteste aufgebraucht.',
      'Three days without shopping, cooking only from your supply. The '
          'oldest items get used up along the way.',
    ),
    tasks: [
      ChallengeTask(
        'plan',
        Bi(
          'Einen Speiseplan aus dem Vorrat schreiben, das kürzeste MHD '
              'zuerst.',
          'Write a meal plan from your supply, earliest best-before first.',
        ),
      ),
      ChallengeTask(
        'breakfast',
        Bi(
          'Frühstück ohne frisches Brot, etwa Haferflocken oder Knäckebrot.',
          'Breakfast without fresh bread, such as oats or crispbread.',
        ),
      ),
      ChallengeTask(
        'recipe',
        Bi(
          'Ein Rezept aus der Küche der App nachkochen.',
          'Cook one recipe from the app’s kitchen.',
        ),
      ),
      ChallengeTask(
        'no_shop',
        Bi(
          'Drei Tage ohne Einkauf durchhalten.',
          'Get through three days without shopping.',
        ),
      ),
      ChallengeTask(
        'restock',
        Bi(
          'Was verbraucht wurde, im Vorrat austragen und nachkaufen.',
          'Remove what you used from the supply and buy it again.',
        ),
      ),
    ],
    tip: Bi(
      'So bleibt der Vorrat frisch: Was ihr gern esst, wird auch '
          'aufgebraucht.',
      'This keeps your supply fresh: what you like to eat actually gets '
          'eaten.',
    ),
  ),
  Challenge(
    id: 'go_bag_drill',
    icon: 'luggage',
    badge: 0xFF4F7A3A,
    title: Bi('Probe-Aufbruch', 'Grab-and-go drill'),
    intro: Bi(
      'Ihr müsst das Haus in zehn Minuten verlassen, etwa wegen eines '
          'Brands in der Nachbarschaft. Klappt das?',
      'You have to leave home within ten minutes, for instance because of a '
          'fire nearby. Can you do it?',
    ),
    tasks: [
      ChallengeTask(
        'timer',
        Bi(
          'Stoppuhr starten: Notfallrucksack und Dokumentenmappe in zehn '
              'Minuten an der Tür.',
          'Start a timer: grab bag and document folder at the door within '
              'ten minutes.',
        ),
      ),
      ChallengeTask(
        'check',
        Bi(
          'Rucksack ausräumen und prüfen: Ist alles noch haltbar, passt die '
              'Kleidung den Kindern noch?',
          'Unpack the bag and check: is everything still in date, do the '
              'children’s clothes still fit?',
        ),
      ),
      ChallengeTask(
        'walk',
        Bi(
          'Mit gepacktem Rucksack zum vereinbarten Treffpunkt gehen.',
          'Walk to your agreed meeting point with the packed bag.',
        ),
      ),
      ChallengeTask(
        'pets',
        Bi(
          'Haustiere mitdenken: Transportbox, Leine, Futter für drei Tage.',
          'Think of pets: carrier, lead, food for three days.',
        ),
      ),
      ChallengeTask(
        'contacts',
        Bi(
          'Wichtige Telefonnummern auf Papier im Rucksack haben.',
          'Keep important phone numbers on paper in the bag.',
        ),
      ),
    ],
    tip: Bi(
      'Beim ersten Mal dauert es fast immer länger als zehn Minuten. Danach '
          'wisst ihr genau, was griffbereit liegen muss.',
      'The first time it almost always takes longer than ten minutes. '
          'Afterwards you know exactly what needs to be at hand.',
    ),
  ),
  Challenge(
    id: 'campfire_evening',
    icon: 'local_fire_department',
    badge: 0xFFC23B22,
    title: Bi('Lagerfeuer-Abend', 'Campfire evening'),
    intro: Bi(
      'Ein Abend draußen, an einer erlaubten Feuerstelle im Garten oder auf '
          'dem Grillplatz. Hier kommt alles aus „Zum Ausprobieren“ zusammen.',
      'An evening outside at a permitted fire pit in the garden or at a '
          'picnic area with a fire pit. Everything from “Try it yourself” comes together '
          'here.',
    ),
    tasks: [
      ChallengeTask(
        'knots',
        Bi(
          'Eine Plane mit Mastwurf und Spannknoten aufspannen.',
          'Pitch a tarp with a clove hitch and a taut-line hitch.',
        ),
      ),
      ChallengeTask(
        'fire',
        Bi(
          'Ein Feuer nach Anleitung aufbauen und mit einem Streichholz '
              'anzünden.',
          'Build a fire from the guide and light it with one match.',
        ),
      ),
      ChallengeTask(
        'cook',
        Bi(
          'Ein Rezept aus Dutch Oven, Kessel oder Pfanne kochen.',
          'Cook a recipe in a Dutch oven, kettle or pan.',
        ),
      ),
      ChallengeTask(
        'compass',
        Bi(
          'Mit dem Kompass Norden bestimmen und mit dem Sonnenstand '
              'vergleichen.',
          'Find north with the compass and compare it with the sun.',
        ),
      ),
      ChallengeTask(
        'out',
        Bi(
          'Das Feuer vollständig löschen: Wasser drauf, umrühren, Hand '
              'drüberhalten, bis nichts mehr warm ist.',
          'Put the fire out completely: water, stir, hold your hand over it '
              'until nothing is warm.',
        ),
      ),
    ],
    tip: Bi(
      'Wer das einmal entspannt gemacht hat, schafft es auch bei Regen und '
          'Kälte.',
      'Once you have done it relaxed, you can also manage it in rain and '
          'cold.',
    ),
  ),
];

/// Texte rund um die Proben.
abstract final class ChallengeTexts {
  static const title = Bi('Proben mit Abzeichen', 'Challenges with badges');
  static const subtitle = Bi(
    'Wochenende ohne Strom, ein Tag nur Vorratswasser und mehr: abhaken '
        'und Abzeichen sammeln.',
    'A weekend without power, a day on stored water and more: tick off and '
        'collect badges.',
  );
  static const intro = Bi(
    'Vorsorge zeigt erst im Alltag, ob sie trägt. Sucht euch eine Probe aus, '
        'hakt ab, was ihr geschafft habt, und holt euch das Abzeichen. Die '
        'Häkchen bleiben auf dem Gerät gespeichert.',
    'You only see whether your preparations hold up in everyday life. Pick a '
        'challenge, tick off what you managed and earn the badge. Your ticks '
        'are saved on this device.',
  );
  static const earned = Bi('Abzeichen verdient!', 'Badge earned!');
  static const learned = Bi('Was ihr mitnehmt', 'What you take away');
  static const reset = Bi('Neu beginnen', 'Start over');
  static const badges = Bi('Deine Abzeichen', 'Your badges');

  static Bi progress(int done, int all) =>
      Bi('$done von $all erledigt', '$done of $all done');
  static Bi badgeCount(int n, int all) =>
      Bi('$n von $all Abzeichen', '$n of $all badges');
}
