import '../../l10n/bi.dart';

// Drei Arten, ein Feuer aufzuschichten. Gemeinsame Regeln (Erlaubnis,
// Abstand, Löschen) stehen im Ratgeber draußen und im Wald; hier geht es um
// den Aufbau zum Nachmachen.

enum FireLay {
  tipi(
    Bi('Tipi', 'Teepee'),
    Bi(
      'Brennt schnell und heiß an, gut zum Kochen von Wasser. Braucht viel '
          'Nachschub.',
      'Catches quickly and burns hot, good for boiling water. Needs plenty '
          'of feeding.',
    ),
    [
      Bi(
        'Platz vorbereiten: Feuerschale oder erlaubte Feuerstelle, Boden '
            'frei von Laub, ein Eimer Wasser daneben.',
        'Prepare the spot: a fire pit or permitted fireplace, ground clear '
            'of leaves, a bucket of water next to it.',
      ),
      Bi(
        'Eine Handvoll Zunder in die Mitte: Birkenrinde, trockenes Gras oder '
            'Watte mit Vaseline.',
        'A handful of tinder in the middle: birch bark, dry grass or cotton '
            'with petroleum jelly.',
      ),
      Bi(
        'Streichholzdünnes Anzündholz wie ein Zelt darüberstellen, oben '
            'zusammenlehnen.',
        'Stand matchstick-thin kindling over it like a tent, leaning '
            'together at the top.',
      ),
      Bi(
        'Daumendicke Stöcke außen anlehnen. Auf der Windseite eine Lücke '
            'lassen, durch die du anzündest.',
        'Lean thumb-thick sticks around the outside. Leave a gap on the '
            'windward side to light it through.',
      ),
      Bi(
        'Unten am Zunder anzünden. Die Flammen steigen nach oben und fassen '
            'das Holz. Erst nachlegen, wenn es richtig brennt.',
        'Light the tinder at the bottom. The flames climb and catch the '
            'wood. Only add more once it is burning well.',
      ),
    ],
  ),
  logCabin(
    Bi('Blockhaus', 'Log cabin'),
    Bi(
      'Brennt gleichmäßig und bildet viel Glut: ideal für Dutch Oven, Pfanne '
          'und Rost.',
      'Burns evenly and makes lots of coals: ideal for a Dutch oven, pan and '
          'grill grate.',
    ),
    [
      Bi(
        'Platz vorbereiten wie immer: Feuerschale, freier Boden, Wasser '
            'bereit.',
        'Prepare the spot as always: fire pit, clear ground, water ready.',
      ),
      Bi(
        'In der Mitte ein kleines Tipi aus Zunder und Anzündholz bauen.',
        'Build a small teepee of tinder and kindling in the middle.',
      ),
      Bi(
        'Zwei Scheite links und rechts daneben legen.',
        'Lay two logs on either side of it.',
      ),
      Bi(
        'Zwei Scheite quer darüber, wie bei einem Blockhaus. Immer '
            'abwechselnd, nach oben etwas dünner.',
        'Two logs crosswise on top, like a log cabin. Keep alternating, a '
            'little thinner towards the top.',
      ),
      Bi(
        'Noch eine Lage, dann das Tipi innen anzünden. Das Blockhaus brennt '
            'gleichmäßig zur Glut herunter.',
        'One more layer, then light the teepee inside. The cabin burns down '
            'evenly into coals.',
      ),
    ],
  ),
  upsideDown(
    Bi('Kopffeuer', 'Upside-down fire'),
    Bi(
      'Brennt von oben nach unten, lange und fast rauchfrei, ohne '
          'Nachlegen. Gut für den Abend am Feuer.',
      'Burns from the top down, for a long time and with almost no smoke, '
          'without feeding. Good for an evening by the fire.',
    ),
    [
      Bi(
        'Platz vorbereiten: Feuerschale, freier Boden, Wasser bereit.',
        'Prepare the spot: fire pit, clear ground, water ready.',
      ),
      Bi(
        'Die dicksten Scheite dicht nebeneinander als unterste Lage.',
        'Lay the thickest logs close together as the bottom layer.',
      ),
      Bi(
        'Quer darüber eine Lage dünnerer Scheite.',
        'A layer of thinner logs crosswise on top.',
      ),
      Bi(
        'Dann Anzündholz, oben am dünnsten.',
        'Then kindling, thinnest at the top.',
      ),
      Bi(
        'Ganz oben Zunder, oben anzünden. Das Feuer frisst sich langsam '
            'nach unten und braucht stundenlang nichts.',
        'Tinder right on top, light it there. The fire slowly eats its way '
            'down and needs nothing for hours.',
      ),
    ],
  );

  const FireLay(this.title, this.use, this.steps);

  final Bi title;
  final Bi use;
  final List<Bi> steps;
}

const fireLaysIntro = Bi(
  'Wie das Holz liegt, entscheidet, wie das Feuer brennt. Probier die drei '
      'Arten im Garten in der Feuerschale aus, am besten bei Windstille.',
  'How you stack the wood decides how the fire burns. Try all three in a '
      'fire pit in the garden, ideally when there is no wind.',
);

const fireLaysSafety = Bi(
  'Nur in Feuerschale oder an erlaubter Feuerstelle, nie im Wald und nie '
      'bei Waldbrandgefahr. Ein Eimer Wasser steht immer bereit, und das '
      'Feuer brennt nie unbeaufsichtigt. Zum Löschen Wasser darüber, '
      'umrühren, nochmal Wasser, bis nichts mehr zischt.',
  'Only in a fire pit or at a permitted fireplace, never in the woods and '
      'never when there is a fire danger warning. Keep a bucket of water '
      'ready and never leave the fire unattended. To put it out, pour water '
      'on, stir, and pour again until nothing hisses.',
);
