import '../../l10n/bi.dart';

// Fallen nur als Prinzip: keine Maße, keine Bauanleitung. In Deutschland
// dürfen nur Jägerinnen und Jäger mit Fallenlehrgang im eigenen Revier
// Fallen stellen (Landesjagdgesetze, BJagdG § 19 Abs. 1 Nr. 9); Schlingen
// sind ganz verboten (BJagdG § 19 Abs. 1 Nr. 8). Wilderei: StGB § 292. Reusen brauchen
// Fischereierlaubnis nach Landesfischereirecht. Stand 2026.

enum TrapPrinciple { deadfall, snare, fishTrap }

extension TrapPrincipleText on TrapPrinciple {
  Bi get title => switch (this) {
    TrapPrinciple.deadfall => const Bi('Stellholz', 'Deadfall'),
    TrapPrinciple.snare => const Bi('Schlinge', 'Snare'),
    TrapPrinciple.fishTrap => const Bi('Reuse', 'Fish trap'),
  };

  Bi get how => switch (this) {
    TrapPrinciple.deadfall => const Bi(
      'Eine schwere Last ruht schräg auf einer Stütze. Die Stütze hält nur, '
          'solange ein Auslöser sie in Spannung hält. Wird der Auslöser '
          'berührt, kippt die Stütze weg und die Last fällt. Das ist ein '
          'Hebel: Eine kleine Berührung gibt eine große Kraft frei.',
      'A heavy weight rests at an angle on a prop. The prop only holds while '
          'a trigger keeps it under tension. Touch the trigger and the prop '
          'gives way, the weight falls. It is a lever: a small touch '
          'releases a big force.',
    ),
    TrapPrinciple.snare => const Bi(
      'Eine Drahtschlinge zieht sich zu, sobald an ihr gezogen wird, und '
          'öffnet sich nicht mehr von selbst. Genau deshalb ist sie so '
          'grausam: Sie unterscheidet nicht zwischen Tieren und hält auch '
          'Haustiere und geschützte Arten fest.',
      'A wire loop tightens as soon as it is pulled and does not open by '
          'itself. That is exactly why it is so cruel: it cannot tell animals '
          'apart and also catches pets and protected species.',
    ),
    TrapPrinciple.fishTrap => const Bi(
      'Ein Trichter führt in eine Kammer. Hinein findet ein Fisch leicht, '
          'denn er folgt der Wand. Hinaus findet er kaum, weil die enge '
          'Öffnung mitten im Raum liegt. Dasselbe Prinzip nutzen '
          'Berufsfischer mit Reusen.',
      'A funnel leads into a chamber. A fish finds its way in easily by '
          'following the wall. It hardly finds the way out, because the '
          'narrow opening sits in the middle of the space. Professional '
          'fishers use the same principle.',
    ),
  };

  Bi get law => switch (this) {
    TrapPrinciple.deadfall => const Bi(
      'Verboten ohne Jagdschein, Fallenlehrgang und eigenes Revier.',
      'Illegal without a hunting licence, trapping course and own hunting '
          'ground in Germany.',
    ),
    TrapPrinciple.snare => const Bi(
      'In Deutschland für alle verboten, auch für Jäger.',
      'Banned in Germany for everyone, hunters included.',
    ),
    TrapPrinciple.fishTrap => const Bi(
      'Nur mit Fischereischein und Erlaubnis des Gewässerinhabers.',
      'Only with a fishing licence and the water owner’s permission.',
    ),
  };
}

abstract final class TrapTexts {
  static const intro = Bi(
    'Survival-Filme zeigen Fallen gern als schnelle Mahlzeit. Hier siehst '
        'du nur, wie sie im Prinzip funktionieren. Die Bilder sind Skizzen '
        'ohne Maße und keine Bauanleitung.',
    'Survival films like to show traps as a quick meal. Here you only see '
        'how they work in principle. The pictures are sketches without '
        'measurements, not building instructions.',
  );
  static const legalShort = Bi(
    'Nur das Prinzip: Fallen stellen ist in Deutschland ohne Jagdschein '
        'verboten, Schlingen für alle.',
    'Principle only: setting traps is illegal without a hunting licence in '
        'Germany, snares for everyone.',
  );
  static const legalTitle = Bi('Rechtslage in Deutschland', 'The law');
  static const legal = Bi(
    'Fallen stellen dürfen nur Jägerinnen und Jäger mit Fallenlehrgang im '
        'eigenen Revier, und nur mit zugelassenen Fallen. Alles andere ist '
        'Wilderei (§ 292 StGB, Freiheitsstrafe bis zu drei, in schweren '
        'Fällen bis zu fünf Jahren) und '
        'verstößt gegen das Tierschutzgesetz. Schlingen sind ganz verboten '
        '(§ 19 Bundesjagdgesetz). Das gilt auch im Notfall.',
    'In Germany only hunters with a trapping course may set traps, in their '
        'own hunting ground and only approved models. Anything else is '
        'poaching and breaks animal welfare law. Snares are banned outright. '
        'Elsewhere, rules are similarly strict: check local law before you '
        'ever think about it.',
  );
  static const betterTitle = Bi('Was wirklich hilft', 'What really helps');
  static const better = [
    Bi(
      'Proviant mitnehmen: Ein Müsliriegel hat mehr Energie, als die '
          'meisten Fallen in einer Woche bringen.',
      'Bring food: one cereal bar has more energy than most traps bring in '
          'a week.',
    ),
    Bi(
      'Angeln ist mit Fischereischein und Angelkarte erlaubt, eine gute '
          'Fähigkeit für draußen.',
      'Fishing is allowed with a licence and a permit, a good outdoor skill.',
    ),
    Bi(
      'Wildkräuter nur sammeln, wenn du sie sicher kennst. Ein Kurs bei '
          'einer Naturschule lohnt sich.',
      'Only pick wild plants you know for certain. A course at a nature '
          'school is worth it.',
    ),
  ];
  static const replay = Bi('Noch einmal zeigen', 'Show again');
  static const sources = Bi(
    'Quellen: Bundesjagdgesetz § 19; StGB § 292; Tierschutzgesetz; '
        'Landesfischereigesetze. Stand 2026.',
    'Sources: German Federal Hunting Act § 19; Criminal Code § 292; animal '
        'welfare and state fishing laws. As of 2026.',
  );

  // Beschriftungen in den Skizzen
  static const weight = Bi('Last', 'Weight');
  static const prop = Bi('Stütze', 'Prop');
  static const trigger = Bi('Auslöser', 'Trigger');
  static const loop = Bi('Schlinge', 'Loop');
  static const pull = Bi('Zug', 'Pull');
  static const funnel = Bi('Trichter', 'Funnel');
  static const chamber = Bi('Kammer', 'Chamber');
}
