import '../../l10n/bi.dart';

/// Fach im geöffneten Medizinschrank, von oben nach unten: Verbandmaterial,
/// Werkzeug, Pflege, Arzneimittel und Papiere.
enum CabinetShelf { top, upper, lower, bottom }

/// Ein antippbarer Gegenstand im Medizinschrank. Bewusst ohne
/// Heilversprechen und ohne Dosierungen: Die App erklärt, wofür etwas da
/// ist, und verweist für alles Medizinische auf Arztpraxis und Apotheke.
class CabinetItem {
  const CabinetItem({
    required this.id,
    required this.shelf,
    required this.icon,
    required this.name,
    required this.what,
    required this.tip,
    this.catalogId,
  });

  final String id;
  final CabinetShelf shelf;

  /// Name eines Material-Symbols, wird im Widget aufgelöst. So bleibt die
  /// Domäne frei von Flutter.
  final String icon;
  final Bi name;

  /// Wofür ist es da?
  final Bi what;

  /// Worauf achten?
  final Bi tip;

  /// Passender Katalogartikel, falls er im Vorrat gezählt wird.
  final String? catalogId;
}

const cabinetItems = <CabinetItem>[
  // Oberes Fach: Verbandmaterial
  CabinetItem(
    id: 'plasters',
    shelf: CabinetShelf.top,
    icon: 'healing',
    name: Bi('Pflaster', 'Adhesive bandages'),
    what: Bi(
      'Für kleine Schnitte und Schürfwunden. Praktisch ist eine Mischung '
          'aus Streifen in verschiedenen Größen und Pflaster zum Zuschneiden.',
      'For small cuts and scrapes. A mix of strips in different sizes and a '
          'roll you can cut to size is handy.',
    ),
    tip: Bi(
      'Wunden vorher mit klarem Wasser ausspülen. Große, tiefe oder stark '
          'verschmutzte Wunden gehören in ärztliche Hände.',
      'Rinse wounds with clean water first. Large, deep or very dirty '
          'wounds need a doctor.',
    ),
    catalogId: 'first_aid_kit',
  ),
  CabinetItem(
    id: 'dressings',
    shelf: CabinetShelf.top,
    icon: 'medical_services',
    name: Bi('Verband und Binden', 'Dressings and gauze'),
    what: Bi(
      'Sterile Wundauflagen und Binden decken größere Wunden ab. Bei '
          'starker Blutung sofort fest auf die Wunde drücken und einen '
          'Druckverband anlegen.',
      'Sterile pads and bandages cover larger wounds. For heavy bleeding, '
          'press firmly on the wound at once and apply a pressure bandage.',
    ),
    tip: Bi(
      'Ein fertiger Verbandkasten nach DIN 13157 (Betrieb) oder DIN 13164 '
          '(Auto) deckt das Verbandmaterial gut ab. Sterile Teile haben ein '
          'Ablaufdatum.',
      'A ready-made first aid kit covers the dressings well. Sterile items '
          'have an expiry date.',
    ),
    catalogId: 'first_aid_kit',
  ),
  CabinetItem(
    id: 'triangular',
    shelf: CabinetShelf.top,
    icon: 'change_history',
    name: Bi('Dreiecktuch', 'Triangular bandage'),
    what: Bi(
      'Vielseitig: als Armschlinge, zum Polstern oder um einen Verband zu '
          'befestigen.',
      'Versatile: as an arm sling, for padding or to hold a dressing in '
          'place.',
    ),
    tip: Bi(
      'Wie es geht, zeigt ein Erste-Hilfe-Kurs. Eine Auffrischung alle paar '
          'Jahre lohnt sich.',
      'A first aid course shows you how. A refresher every few years is '
          'worth it.',
    ),
  ),
  CabinetItem(
    id: 'rescue_blanket',
    shelf: CabinetShelf.top,
    icon: 'crop_square',
    name: Bi('Rettungsdecke', 'Emergency blanket'),
    what: Bi(
      'Die dünne Folie hält Körperwärme zurück, etwa bei einer verletzten '
          'Person, die auf Hilfe wartet.',
      'The thin foil keeps body heat in, for example for an injured person '
          'waiting for help.',
    ),
    tip: Bi(
      'Klein, leicht und günstig. Eine zweite passt in den Notfallrucksack.',
      'Small, light and cheap. Put a second one in the go bag.',
    ),
  ),
  // Werkzeug, Messen und Pflege
  CabinetItem(
    id: 'gloves',
    shelf: CabinetShelf.upper,
    icon: 'back_hand',
    name: Bi('Einmalhandschuhe', 'Disposable gloves'),
    what: Bi(
      'Schützen Helfende und Verletzte vor Keimen beim Versorgen von Wunden.',
      'Protect helpers and the injured from germs when treating wounds.',
    ),
    tip: Bi(
      'Mehrere Paare bereithalten, bei Latexallergie Nitril wählen.',
      'Keep several pairs; choose nitrile if anyone is allergic to latex.',
    ),
  ),
  CabinetItem(
    id: 'scissors',
    shelf: CabinetShelf.upper,
    icon: 'content_cut',
    name: Bi(
      'Schere, Pinzette, Zeckenzange',
      'Scissors, tweezers, tick remover',
    ),
    what: Bi(
      'Zum Zuschneiden von Verband und Pflaster, für Splitter und Zecken.',
      'For cutting dressings and tape, and for splinters and ticks.',
    ),
    tip: Bi(
      'Zecken langsam und gerade herausziehen. Bei Rötung, die sich '
          'ausbreitet, oder Fieber in den Wochen danach zur Ärztin oder zum '
          'Arzt.',
      'Pull ticks out slowly and straight. See a doctor if a spreading rash '
          'or fever appears in the weeks after.',
    ),
  ),
  CabinetItem(
    id: 'thermometer',
    shelf: CabinetShelf.upper,
    icon: 'thermostat',
    name: Bi('Fieberthermometer', 'Thermometer'),
    what: Bi(
      'Zeigt, ob jemand Fieber hat, und hilft, den Verlauf im Blick zu '
          'behalten.',
      'Shows whether someone has a fever and helps you keep track of how '
          'it develops.',
    ),
    tip: Bi(
      'Ein digitales Thermometer mit Ersatzbatterie. Bei hohem oder '
          'anhaltendem Fieber, besonders bei Kindern, ärztlichen Rat holen.',
      'A digital thermometer with a spare battery. Get medical advice for a '
          'high or lasting fever, especially in children.',
    ),
    catalogId: 'thermometer',
  ),
  CabinetItem(
    id: 'disinfectant',
    shelf: CabinetShelf.lower,
    icon: 'sanitizer',
    name: Bi('Wunddesinfektion', 'Wound antiseptic'),
    what: Bi(
      'Zum Reinigen kleiner Wunden, nachdem sie ausgespült wurden.',
      'For cleaning small wounds after rinsing them.',
    ),
    tip: Bi(
      'Ein Mittel, das für Wunden gedacht ist, nicht Flächendesinfektion. '
          'Welches passt, sagt die Apotheke.',
      'Use a product meant for wounds, not a surface disinfectant. The '
          'pharmacist can tell you which one suits you.',
    ),
  ),
  CabinetItem(
    id: 'cold_pack',
    shelf: CabinetShelf.lower,
    icon: 'ac_unit',
    name: Bi('Sofort-Kältekompresse', 'Instant cold pack'),
    what: Bi(
      'Wird durch Knicken kalt, auch ohne Strom und Tiefkühler. Für '
          'Prellungen und Verstauchungen.',
      'Gets cold when you squeeze it, even without power or a freezer. For '
          'bruises and sprains.',
    ),
    tip: Bi(
      'Nie direkt auf die Haut legen, immer ein Tuch dazwischen.',
      'Never put it directly on the skin; always wrap it in a cloth.',
    ),
  ),
  // Unteres Fach: Arzneimittel und Papiere
  CabinetItem(
    id: 'pain_fever',
    shelf: CabinetShelf.bottom,
    icon: 'medication',
    name: Bi('Mittel gegen Schmerzen und Fieber', 'Pain and fever relief'),
    what: Bi(
      'Gängige rezeptfreie Mittel gehören in die meisten Hausapotheken.',
      'Common over-the-counter products belong in most home medicine '
          'cabinets.',
    ),
    tip: Bi(
      'Welches Mittel zu euch passt, auch für Kinder, besprecht ihr in der '
          'Apotheke oder Arztpraxis. Die App nennt bewusst keine Wirkstoffe '
          'und Dosierungen. Packungsbeilage aufheben.',
      'Ask your pharmacist or doctor which product suits your family, '
          'including children. The app deliberately names no active '
          'ingredients or doses. Keep the package leaflet.',
    ),
  ),
  CabinetItem(
    id: 'electrolytes',
    shelf: CabinetShelf.lower,
    icon: 'water_drop',
    name: Bi('Elektrolyt-Lösung', 'Oral rehydration salts'),
    what: Bi(
      'Pulver zum Auflösen in Wasser. Ersetzt Salze und Flüssigkeit bei '
          'Durchfall oder Erbrechen.',
      'Powder to dissolve in water. Replaces salts and fluid lost through '
          'diarrhea or vomiting.',
    ),
    tip: Bi(
      'Bei Säuglingen, Kleinkindern, älteren Menschen oder wenn es nicht '
          'besser wird, früh ärztlichen Rat holen.',
      'For babies, small children, older people, or if it doesn’t get '
          'better, get medical advice early.',
    ),
  ),
  CabinetItem(
    id: 'personal_meds',
    shelf: CabinetShelf.bottom,
    icon: 'vaccines',
    name: Bi('Persönliche Medikamente', 'Personal medication'),
    what: Bi(
      'Was jemand im Haushalt regelmäßig braucht, sollte für einige Tage '
          'mehr im Haus sein, falls Apotheken geschlossen sind.',
      'Anything someone in your household takes regularly should be on hand '
          'for a few extra days in case pharmacies are closed.',
    ),
    tip: Bi(
      'Wie groß die Reserve sein darf und wie sie gelagert wird, mit der '
          'Ärztin oder dem Arzt besprechen. Rezepte rechtzeitig holen.',
      'Discuss with your doctor how large a reserve makes sense and how to '
          'store it. Get prescriptions in good time.',
    ),
    catalogId: 'bag_meds',
  ),
  CabinetItem(
    id: 'med_list',
    shelf: CabinetShelf.bottom,
    icon: 'description',
    name: Bi(
      'Medikamentenplan und Notrufnummern',
      'Medication list and emergency numbers',
    ),
    what: Bi(
      'Ein Zettel mit Medikamenten, Allergien und wichtigen Nummern hilft '
          'Helfern, wenn das Handy leer ist.',
      'A note with medications, allergies and important numbers helps '
          'responders when your phone is dead.',
    ),
    tip: Bi(
      'Notruf 112 (USA: 911). Die Nummer des Giftnotrufs eures Bundeslands '
          'bzw. Landes dazuschreiben.',
      'Emergency number 112 (US: 911). Add the number of your local poison '
          'control center.',
    ),
  ),
];

/// Hinweis unter dem Schrank: kein Ersatz für ärztlichen Rat.
const cabinetDisclaimer = Bi(
  'Die Hinweise ersetzen keine ärztliche Beratung. Fragt bei Beschwerden in '
      'der Arztpraxis oder Apotheke nach. Abgelaufene Arzneimittel nicht mehr '
      'verwenden; wie man sie entsorgt, weiß die Apotheke. Im Notfall 112 '
      '(USA: 911).',
  'This information does not replace medical advice. If you have symptoms, '
      'ask your doctor or pharmacist. Don’t use expired medicines; your '
      'pharmacy knows how to dispose of them. In an emergency call 112 '
      '(US: 911).',
);
