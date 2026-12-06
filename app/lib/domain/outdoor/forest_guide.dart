import '../../l10n/bi.dart';
import '../kitchen/kitchen_guide.dart';
import 'outdoor_guide.dart';

// Waldlichtung: Draußen überleben, wenn das Haus keine Option ist, und
// Wissen für Outdoor-Touren. Mit den Regeln für Deutschland: Zelten,
// Feuer und Fallen sind im Wald meist verboten. Stand 2026.

const forestIntro = Bi(
  'Mit dem Auto in den Wald: Hier geht es ums Draußen-Überleben mit '
      'Zelt, Tarp, Feuer und Wasser. Das meiste davon ist Wissen für '
      'Touren und den echten Notfall. In Deutschland sind Zelten, Feuer und '
      'Fallen im Wald fast überall verboten; die Hinweise stehen bei den '
      'Plätzen. Tippe auf einen Platz, um mehr zu erfahren.',
  'By car into the forest: this is about surviving outdoors with tent, '
      'tarp, fire and water. Most of it is knowledge for trips and a real '
      'emergency. Camping, fires and traps are restricted in many forests; '
      'check local rules. Tap a spot to learn more.',
);

const forestLawNote = GuideSection(
  id: 'forest_law',
  title: Bi('Was im Wald erlaubt ist', 'What is allowed in the forest'),
  paragraphs: [
    Bi(
      'Betreten zur Erholung ist erlaubt (Bundeswaldgesetz § 14). Zelten und '
          'Übernachten im Zelt regeln die Länder, meist ist es verboten. '
          'Legal geht es auf Trekking- und Biwakplätzen, die viele '
          'Naturparks anbieten, oder mit Erlaubnis des Waldbesitzers.',
      'Walking in the forest is generally allowed. Camping is regulated '
          'locally and often only permitted at designated sites or with the '
          'owner’s permission. In US national forests, dispersed camping is '
          'often allowed; state parks usually require a campsite.',
    ),
    Bi(
      'Offenes Feuer ist im Wald und meist bis 100 m zum Waldrand verboten, '
          'außer an ausgewiesenen Feuerstellen. Bei hohem '
          'Waldbrandgefahrenindex (Deutscher Wetterdienst) auch dort.',
      'Open fires are usually banned in forests except at designated fire '
          'rings, and banned entirely during fire restrictions. Check the '
          'current fire danger before you go.',
    ),
  ],
  source: Bi(
    'Quellen: Bundeswaldgesetz § 14; Landeswaldgesetze; DWD '
        'Waldbrandgefahrenindex.',
    'Sources: US Forest Service; local regulations.',
  ),
);

const forestSpots = <OutdoorSpot>[
  OutdoorSpot(
    id: 'fire',
    icon: 'local_fire_department',
    title: Bi('Feuer machen', 'Making fire'),
    text: [
      Bi(
        'Feuer braucht drei Dinge: Brennstoff, Hitze und Luft. Darum immer '
            'in drei Stufen sammeln, bevor der erste Funke fliegt: Zunder '
            '(Birkenrinde, trockenes Gras, Watte mit Vaseline), Anzündholz '
            'so dünn wie ein Streichholz bis daumendick, dann Brennholz.',
        'Fire needs three things: fuel, heat and air. So gather three stages '
            'before the first spark: tinder (birch bark, dry grass, cotton '
            'with petroleum jelly), kindling from matchstick to thumb thick, '
            'then fuel wood.',
      ),
    ],
    catalogIds: ['matches'],
    sections: [forestFireSteel, forestFireOut, forestLawNote],
    handsOn: ['fire'],
  ),
  OutdoorSpot(
    id: 'tools',
    icon: 'handyman',
    title: Bi(
      'Feuerstahl, Messer, Säge, Paracord',
      'Fire steel, knife, saw, paracord',
    ),
    text: [
      Bi(
        'Ein Feuerstahl zündet auch nass und bei Wind, tausende Male. Ein '
            'feststehendes Messer, eine Klappsäge und 15 bis 30 m Paracord '
            'decken fast alles ab, was beim Lagerbau anfällt.',
        'A fire steel lights even when wet or windy, thousands of times. A '
            'fixed-blade knife, a folding saw and 50 to 100 ft of paracord '
            'cover almost everything needed to set up camp.',
      ),
      Bi(
        'Paracord 550 trägt rund 250 kg und hat sieben Innenfäden, die sich '
            'einzeln als Nähgarn oder Angelschnur nutzen lassen. Drei Knoten '
            'reichen: Palstek (feste Schlaufe), Spannknoten (verstellbare '
            'Abspannung) und Webeleinstek (am Baum).',
        'Paracord 550 holds about 550 lb and has seven inner strands you can '
            'use as sewing thread or fishing line. Three knots are enough: '
            'bowline (fixed loop), taut-line hitch (adjustable guy line) and '
            'clove hitch (on a tree).',
      ),
      Bi(
        'Messer: In Deutschland ist das Führen von Einhandmessern und '
            'feststehenden Klingen über 12 cm in der Öffentlichkeit verboten '
            '(§ 42a Waffengesetz), außer mit berechtigtem Interesse wie '
            'Wandern oder Camping. Im Rucksack transportieren, in '
            'Waffenverbotszonen gar nicht.',
        'Knives: check local laws; many places restrict carrying certain '
            'blades in public. Carry it in the pack, not on the belt, in '
            'towns.',
      ),
    ],
    handsOn: ['knots'],
  ),
  OutdoorSpot(
    id: 'tarp',
    icon: 'roofing',
    title: Bi('Tarp und Lager bauen', 'Tarp and building camp'),
    text: [
      Bi(
        'Ein Tarp (etwa 3 × 3 m) ist leichter als ein Zelt und schnell '
            'aufgebaut: Firstleine aus Paracord straff zwischen zwei Bäume, '
            'Tarp darüber, die Seiten mit Heringen schräg abspannen. Die '
            'offene Seite zeigt vom Wind weg.',
        'A tarp (about 10 × 10 ft) is lighter than a tent and quick to pitch: '
            'tie a ridgeline of paracord taut between two trees, drape the '
            'tarp over it and stake the sides at an angle. The open side '
            'faces away from the wind.',
      ),
    ],
    sections: [forestCampSite],
    handsOn: ['knots'],
  ),
  OutdoorSpot(
    id: 'tent',
    icon: 'camping',
    title: Bi('Zelt', 'Tent'),
    text: [
      Bi(
        'Ein Zelt schützt vor Regen, Wind und Insekten und hält nachts einige '
            'Grad wärmer. Den Aufbau zu Hause im Garten üben, dann klappt er '
            'auch im Dunkeln und bei Regen.',
        'A tent protects from rain, wind and insects and keeps you a few '
            'degrees warmer at night. Practice pitching it in the garden, so '
            'it works in the dark and in the rain.',
      ),
      Bi(
        'Gut abspannen, damit das Außenzelt nicht am Innenzelt anliegt, und '
            'beide Lüftungen öffnen gegen Kondenswasser. Nie im Zelt kochen '
            'oder mit Gas heizen: Kohlenmonoxid.',
        'Guy it out well so the fly doesn’t touch the inner tent, and open '
            'both vents against condensation. Never cook or heat with gas '
            'inside the tent: carbon monoxide.',
      ),
    ],
    sections: [forestLawNote],
  ),
  OutdoorSpot(
    id: 'sleep',
    icon: 'bed',
    title: Bi('Schlafsack, Isomatte, Decke', 'Sleeping bag, pad, blanket'),
    text: [
      Bi(
        'Die meiste Wärme geht nachts in den Boden. Eine gute Isomatte ist '
            'darum wichtiger als ein dicker Schlafsack. Je höher ihr R-Wert, '
            'desto besser: ab 4 auch im Winter.',
        'Most heat is lost into the ground at night. A good sleeping pad '
            'matters more than a thick sleeping bag. The higher its R-value, '
            'the better: 4 or more for winter.',
      ),
      Bi(
        'Beim Schlafsack zählt die Komforttemperatur nach EN ISO 23537, nicht '
            'die Extremtemperatur. Trocken halten, Mütze aufsetzen, eine '
            'Wolldecke oder Rettungsdecke als zusätzliche Schicht.',
        'For the sleeping bag, go by the comfort rating (EN ISO 23537), not '
            'the extreme rating. Keep it dry, wear a hat, add a wool blanket '
            'or emergency blanket as an extra layer.',
      ),
    ],
    catalogIds: ['blankets'],
  ),
  OutdoorSpot(
    id: 'water',
    icon: 'water_drop',
    title: Bi('Wasser finden und aufbereiten', 'Finding and treating water'),
    text: [
      Bi(
        'Bachwasser sieht oft sauber aus, kann aber Keime und Parasiten '
            'enthalten. Am sichersten: sprudelnd abkochen (mindestens eine '
            'Minute). Ein Wasserfilter entfernt Bakterien und Parasiten, '
            'aber keine Chemikalien und meist keine Viren.',
        'Stream water often looks clean but can carry germs and parasites. '
            'Safest: bring to a rolling boil (at least one minute). A water '
            'filter removes bacteria and parasites, but not chemicals and '
            'usually not viruses.',
      ),
      Bi(
        'Wasser oberhalb von Feldern, Weiden und Straßen schöpfen, fließend '
            'statt stehend. Trübes Wasser erst durch ein Tuch gießen und '
            'absetzen lassen.',
        'Collect water upstream of fields, pastures and roads, from flowing '
            'rather than still water. Pour cloudy water through a cloth first '
            'and let it settle.',
      ),
    ],
    catalogIds: ['water_filter'],
    handsOn: ['water_filter'],
  ),
  OutdoorSpot(
    id: 'navigation',
    icon: 'explore',
    title: Bi('Karte, Kompass, Notruf', 'Map, compass, emergency call'),
    text: [
      Bi(
        'Handyakku und Netz sind draußen schnell weg. Eine Wanderkarte aus '
            'Papier und ein Kompass funktionieren immer. Offline-Karten vor '
            'der Tour aufs Handy laden und den Flugmodus nutzen, das spart '
            'Akku.',
        'Phone battery and signal vanish quickly outdoors. A paper map and a '
            'compass always work. Download offline maps before the trip and '
            'use airplane mode to save battery.',
      ),
      Bi(
        'Notruf 112 funktioniert in jedem Netz. In vielen deutschen Wäldern '
            'stehen Rettungspunkte mit Nummer: Die Nummer am Telefon nennen, '
            'dann finden Rettungskräfte euch schnell.',
        'Emergency number 112 works in Europe on any network (911 in the US). '
            'Many German forests have numbered rescue points: give the '
            'number on the phone and rescuers find you quickly.',
      ),
    ],
    handsOn: ['compass', 'first_aid'],
  ),
  OutdoorSpot(
    id: 'traps',
    icon: 'gpp_maybe',
    title: Bi('Fallen', 'Traps'),
    text: [
      Bi(
        'In Deutschland dürfen nur Jägerinnen und Jäger mit Fallenlehrgang '
            'im eigenen Revier Fallen stellen. Alles andere ist Wilderei '
            '(§ 292 StGB) und verstößt gegen das Tierschutzgesetz. Die '
            'Falle im Bild ist nur als Prinzip gezeigt und nicht '
            'scharf.',
        'Trapping is strictly regulated almost everywhere and usually needs a '
            'license and the landowner’s permission. Illegal traps are '
            'poaching and cause animal suffering. The trap in the picture is '
            'shown in principle only and not set.',
      ),
    ],
    sections: [forestTrapsKnowledge],
    handsOn: ['traps'],
  ),
];

const forestFireSteel = GuideSection(
  id: 'fire_steel',
  title: Bi('Mit dem Feuerstahl zünden', 'Lighting with a fire steel'),
  paragraphs: [
    Bi(
      'Zunder locker zu einem Nest formen. Den Stab mit der Spitze in den '
          'Zunder halten und den Schaber (oder Messerrücken) fest und langsam '
          'daran entlangziehen, oder den Stab zurückziehen, statt nach vorn '
          'zu schlagen: So bleibt das Nest liegen. Glimmt es, sanft '
          'anpusten.',
      'Fluff the tinder into a nest. Hold the rod with its tip in the tinder '
          'and draw the striker (or knife spine) firmly and slowly along it, '
          'or pull the rod back instead of striking forward: that keeps the '
          'nest in place. When it glows, blow gently.',
    ),
    Bi(
      'Brennt der Zunder, dünnes Anzündholz als Tipi darüberstellen, erst '
          'wenn es richtig brennt dickeres Holz nachlegen. Zu früh zu viel '
          'Holz erstickt das Feuer.',
      'Once the tinder burns, lean thin kindling over it as a tepee, and add '
          'thicker wood only when it is burning well. Too much wood too '
          'early smothers the fire.',
    ),
  ],
);

const forestFireOut = GuideSection(
  id: 'fire_out',
  title: Bi('Feuer sicher halten und löschen', 'Keeping a fire safe'),
  paragraphs: [
    Bi(
      'Nur auf mineralischem Boden oder in einer vorhandenen Feuerstelle, '
          'mit Steinkreis, weit weg von Bäumen, trockenem Gras und dem Zelt. '
          'Nie unbeaufsichtigt lassen, Löschwasser bereithalten.',
      'Only on bare mineral soil or in an existing fire ring, with stones '
          'around it, far from trees, dry grass and the tent. Never leave it '
          'unattended, keep water ready.',
    ),
    Bi(
      'Zum Löschen mit viel Wasser übergießen, umrühren, nochmal Wasser. Erst '
          'wenn die Asche mit der Hand darüber kalt ist, ist das Feuer aus. '
          'Glut im Boden kann Tage später einen Waldbrand auslösen.',
      'To put it out, drown it with water, stir, and add water again. Only '
          'when the ash feels cold with your hand above it is the fire out. '
          'Embers in the ground can start a wildfire days later.',
    ),
  ],
);

const forestCampSite = GuideSection(
  id: 'camp_site',
  title: Bi('Den richtigen Platz finden', 'Choosing the right spot'),
  paragraphs: [
    Bi(
      'Leicht erhöht und eben, nicht in einer Senke: Dort sammeln sich '
          'Kaltluft und Regenwasser. Nach oben schauen: Keine toten Äste oder '
          'kranken Bäume über dem Lager, sie brechen bei Wind.',
      'Slightly raised and level, not in a hollow: cold air and rainwater '
          'collect there. Look up: no dead branches or sick trees above the '
          'camp; they break in the wind.',
    ),
    Bi(
      'Windgeschützt hinter Büschen oder einem Hang, aber nicht direkt am '
          'Bach (Hochwasser, Feuchtigkeit, Mücken). Mindestens 50 m Abstand '
          'zum Wasser halten.',
      'Sheltered from wind behind bushes or a slope, but not right by the '
          'stream (flooding, damp, mosquitoes). Stay at least 200 ft '
          '(60 m) from water.',
    ),
  ],
);

const forestTrapsKnowledge = GuideSection(
  id: 'traps_knowledge',
  title: Bi('Wie Fallen funktionieren', 'How traps work'),
  paragraphs: [
    Bi(
      'Survival-Bücher zeigen Schlingen und Stellholz-Fallen: Ein Auslöser '
          'aus Holz hält eine Last oder eine Schlinge, bis ein Tier ihn '
          'berührt. Fallen werden an Wildwechseln aufgestellt, also an den '
          'Pfaden, die Tiere täglich nutzen.',
      'Survival books show snares and deadfall traps: a wooden trigger holds '
          'a weight or a noose until an animal touches it. Traps are set on '
          'game trails, the paths animals use every day.',
    ),
    Bi(
      'Selbst Profis fangen damit wenig. Für ein paar Tage im Freien liefert '
          'mitgebrachter Proviant weit mehr Energie als jede Falle. Wer üben '
          'will, baut die Mechanik zu Hause nach, ohne sie im Wald scharf zu '
          'stellen.',
      'Even experts catch little this way. For a few days outdoors, food you '
          'bring gives far more energy than any trap. If you want to '
          'practice, build the mechanism at home without ever setting it in '
          'the forest.',
    ),
  ],
  source: Bi(
    'Quellen: Bundesjagdgesetz § 19; StGB § 292; Tierschutzgesetz.',
    'Sources: state wildlife agencies; animal welfare laws.',
  ),
);
