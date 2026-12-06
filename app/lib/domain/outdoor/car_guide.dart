import '../../l10n/bi.dart';
import '../kitchen/kitchen_guide.dart';
import 'outdoor_guide.dart';

// Das Auto in der Einfahrt: Ausrüstung, die im Auto liegt, und was das
// Auto selbst im Notfall kann (Radio, Strom, Wärme, Fahrt in Sicherheit).
// Rechtliche Angaben für Deutschland, Stand 2026; Quellen je Abschnitt.

const carIntro = Bi(
  'Das Auto ist im Notfall mehr als ein Fahrzeug: Es hat ein Radio, eine '
      'Batterie zum Laden und bringt euch weg, wenn ihr das Haus verlassen '
      'müsst. Tippe auf einen Gegenstand, um mehr zu erfahren. Über den '
      'Feldweg geht es in den Wald.',
  'In an emergency your car is more than transport: it has a radio, a '
      'battery for charging, and it gets you away if you have to leave home. '
      'Tap an item to learn more. The dirt road leads into the forest.',
);

const carSpots = <OutdoorSpot>[
  OutdoorSpot(
    id: 'tank',
    icon: 'local_gas_station',
    title: Bi('Tank mindestens halb voll', 'Keep the tank half full'),
    text: [
      Bi(
        'Bei Stromausfall stehen auch die Zapfsäulen still. Wer den Tank nie '
            'unter die Hälfte fallen lässt, kommt im Ernstfall noch '
            'mehrere hundert Kilometer weit, etwa zu Verwandten außerhalb '
            'des betroffenen Gebiets.',
        'In a power outage, the fuel pumps stop too. If you never let the '
            'tank drop below half, you can still drive several hundred '
            'kilometers in an emergency, for example to relatives outside '
            'the affected area.',
      ),
      Bi(
        'Ein Elektroauto möglichst nicht unter 50 % entladen lassen. Für '
            'die Fahrt im Winter mit Heizung rund ein Drittel mehr '
            'Verbrauch einplanen.',
        'Keep an electric car above 50 % charge. In winter, with the heating '
            'on, plan for about a third more consumption.',
      ),
    ],
  ),
  OutdoorSpot(
    id: 'fuel',
    icon: 'oil_barrel',
    title: Bi('Benzin- und Dieselkanister', 'Gasoline and diesel cans'),
    text: [
      Bi(
        'Ein Reservekanister bringt das Auto zur nächsten Tankstelle und das '
            'Notstromaggregat durch die Nacht. Nur Kanister mit UN- oder '
            'RKK-Prüfzeichen verwenden, nie Getränkeflaschen.',
        'A spare can gets the car to the next gas station and the generator '
            'through the night. Only use approved fuel cans (UN or DOT/CARB '
            'marked), never drink bottles.',
      ),
    ],
    catalogIds: ['fuel_canister'],
    sections: [carFuelRules],
  ),
  OutdoorSpot(
    id: 'radio',
    icon: 'radio',
    title: Bi('Autoradio', 'Car radio'),
    text: [
      Bi(
        'Fällt der Strom aus, ist das Autoradio oft die schnellste Quelle für '
            'Warnungen und Hinweise der Behörden. Regionale Sender von '
            'UKW oder DAB+ melden, wo es Hilfe, Wasser oder Wärme gibt.',
        'When the power is out, the car radio is often the quickest source '
            'of warnings and official advice. Local FM or DAB+ stations '
            'report where to find help, water or warmth.',
      ),
      Bi(
        'Ein Radio braucht wenig Strom: Einige Stunden mit ausgeschaltetem '
            'Motor schafft eine gesunde Batterie. Danach den Motor kurz '
            'laufen lassen, aber nur im Freien, nie in der Garage: '
            'Kohlenmonoxid ist geruchlos und tödlich.',
        'A radio uses little power: a healthy battery handles a few hours with '
            'the engine off. Then run the engine for a while, but only '
            'outdoors, never in the garage: carbon monoxide is odorless and '
            'deadly.',
      ),
    ],
    catalogIds: ['crank_radio'],
  ),
  OutdoorSpot(
    id: 'phone',
    icon: 'charging_station',
    title: Bi('Handy laden im Auto', 'Charging phones in the car'),
    text: [
      Bi(
        'Über USB oder die 12-V-Steckdose lädt das Auto Handys und '
            'Powerbanks. Ein Handy aufladen kostet die Starterbatterie kaum '
            'etwas. Wer viel laden will, lädt bei laufendem Motor oder '
            'während der Fahrt.',
        'Through USB or the 12 V socket, the car charges phones and power '
            'banks. Charging one phone barely touches the starter battery. '
            'For more, charge with the engine running or while driving.',
      ),
      Bi(
        'Ein Spannungswandler (Wechselrichter, 150 bis 300 W) macht aus 12 V '
            '230 V für Laptop oder Lampe. Mehr Leistung zieht die Batterie '
            'schnell leer, dann springt das Auto nicht mehr an.',
        'A power inverter (150 to 300 W) turns 12 V into household voltage '
            'for a laptop or lamp. More load drains the battery fast, and then '
            'the car won’t start.',
      ),
    ],
    catalogIds: ['powerbank', 'power_station'],
  ),
  OutdoorSpot(
    id: 'jumper',
    icon: 'cable',
    title: Bi('Überbrückungskabel', 'Jumper cables'),
    text: [
      Bi(
        'Springt das Auto nicht an, hilft ein zweites Auto mit '
            'Überbrückungskabel. Gute Kabel haben mindestens 16 mm² '
            'Querschnitt, für Diesel 25 mm² (Norm DIN 72553). Ohne '
            'zweites Auto hilft eine Starthilfe-Powerbank.',
        'If the car won’t start, a second car with jumper cables helps. Good '
            'cables are at least 4 gauge, for diesels 2 gauge or thicker. '
            'Without a second car, a jump starter pack helps.',
      ),
    ],
    sections: [carJumpStart],
  ),
  OutdoorSpot(
    id: 'charger',
    icon: 'battery_charging_full',
    title: Bi('Batterieladegerät', 'Battery charger'),
    text: [
      Bi(
        'Ein Erhaltungsladegerät hält die Starterbatterie im Winter und bei '
            'langen Standzeiten voll. Moderne Geräte erkennen den '
            'Batterietyp (auch AGM und EFB) und laden ohne Aufsicht.',
        'A maintenance charger keeps the starter battery full in winter and '
            'during long periods without driving. Modern units detect the '
            'battery type (including AGM and EFB) and charge unattended.',
      ),
      Bi(
        'Im Stromausfall braucht es selbst Strom, etwa aus einer '
            'Powerstation. Wichtiger ist dann: Batterie nicht mit Radio und '
            'Licht leer laufen lassen.',
        'During an outage it needs power itself, for example from a power '
            'station. Then what matters more: don’t drain the battery with '
            'radio and lights.',
      ),
    ],
    catalogIds: ['power_station'],
  ),
  OutdoorSpot(
    id: 'safety',
    icon: 'warning_amber',
    title: Bi(
      'Warndreieck, Warnweste, Verbandkasten',
      'Warning triangle, vest, first aid kit',
    ),
    text: [
      Bi(
        'In Deutschland Pflicht in jedem Auto: Warndreieck, mindestens eine '
            'Warnweste (besser eine je Sitz) und ein Verbandkasten nach DIN '
            '13164. Seit 2022 gehören auch zwei Mund-Nasen-Masken hinein.',
        'In Germany, required in every car: warning triangle, at least one '
            'high-visibility vest (better one per seat) and a first aid kit to '
            'DIN 13164. Good practice everywhere, required in much of Europe.',
      ),
      Bi(
        'Das Warndreieck auf der Landstraße rund 100 m, auf der Autobahn '
            'rund 200 m hinter dem Auto aufstellen; Warnweste schon beim '
            'Aussteigen anziehen.',
        'Place the triangle about 100 m (330 ft) behind the car on rural '
            'roads and about 200 m (650 ft) on highways; put on the vest '
            'before you get out.',
      ),
    ],
    catalogIds: ['first_aid_kit'],
  ),
  OutdoorSpot(
    id: 'carkit',
    icon: 'luggage',
    title: Bi('Notfallbox im Kofferraum', 'Emergency box in the trunk'),
    text: [
      Bi(
        'Eine Kiste im Kofferraum, die immer dort bleibt: Wolldecke oder '
            'Schlafsack, Wasser, ein paar Riegel, Taschenlampe, '
            'Ladekabel, Handschuhe, etwas Bargeld und eine Straßenkarte '
            'aus Papier. Im Winter dazu Eiskratzer, Mütze und eine kleine '
            'Schaufel.',
        'A box that always stays in the trunk: wool blanket or sleeping bag, '
            'water, a few bars, flashlight, charging cable, gloves, some cash '
            'and a paper road map. In winter add an ice scraper, a hat and a '
            'small shovel.',
      ),
      Bi(
        'Wer im Stau oder Schnee festsitzt, bleibt im Auto, lässt den Motor '
            'nur kurz zum Aufwärmen laufen und hält den Auspuff frei von '
            'Schnee.',
        'If you are stuck in a traffic jam or snow, stay in the car, run the '
            'engine only briefly to warm up and keep the exhaust pipe clear '
            'of snow.',
      ),
    ],
    catalogIds: ['blankets', 'water_bottle_1_5', 'flashlight'],
  ),
  OutdoorSpot(
    id: 'tow',
    icon: 'link',
    title: Bi('Abschleppseil', 'Tow rope'),
    text: [
      Bi(
        'Zum Abschleppen ist ein Seil oder eine Stange erlaubt, höchstens 5 m '
            'Abstand zwischen den Autos; das Seil mit einem roten Lappen '
            'kenntlich machen. Beide Autos schalten den Warnblinker ein.',
        'A rope or tow bar may be used for towing, with at most 5 m (16 ft) '
            'between the cars; mark the rope with a red cloth. Both cars turn '
            'on their hazard lights.',
      ),
      Bi(
        'Im gezogenen Auto die Zündung einschalten, damit Lenkradschloss und '
            'Bremslichter funktionieren. Ohne laufenden Motor lenken und '
            'bremsen sich viele Autos sehr schwer.',
        'In the towed car, switch on the ignition so the steering unlocks and '
            'the brake lights work. Without the engine running, many cars '
            'steer and brake very heavily.',
      ),
    ],
  ),
];

const carFuelRules = GuideSection(
  id: 'car_fuel_rules',
  title: Bi('Wie viel Kraftstoff ist erlaubt?', 'How much fuel is allowed?'),
  paragraphs: [
    Bi(
      'Im Auto: höchstens 60 Liter je Kanister und 240 Liter je Fahrzeug. Der '
          'ADAC rät, nicht mehr als 10 Liter mitzunehmen. Kanister im '
          'Kofferraum mit Spanngurten sichern, möglichst weit weg von den '
          'Insassen. Im Ausland gelten oft strengere Grenzen (Österreich '
          '10 Liter, Schweiz 25 Liter).',
      'In Germany a car may carry at most 60 liters per can and 240 liters in '
          'total; the German automobile club advises no more than 10 liters. '
          'In the US, local fire codes usually limit cans to 5 gallons each. '
          'Secure cans in the trunk with straps, as far from passengers as '
          'possible.',
    ),
    Bi(
      'In der Garage: je nach Bundesland, in Bayern und Baden-Württemberg z. B. '
          'bis 200 Liter Diesel, aber nur 20 Liter Benzin in dicht '
          'verschlossenen, bruchsicheren Behältern. Nicht im Keller oder in '
          'der Wohnung lagern.',
      'In the garage: check your local fire code. Store gasoline in a '
          'detached garage or shed, never in the basement or living space.',
    ),
    Bi(
      'Haltbarkeit: Benzin und Diesel halten im vollen, dicht verschlossenen '
          'Kanister etwa ein Jahr. Danach in den Tank füllen und den Kanister '
          'neu befüllen, so bleibt der Vorrat frisch.',
      'Shelf life: gasoline and diesel keep for about a year in a full, '
          'sealed can. Then pour it into the tank and refill the can, so the '
          'supply stays fresh.',
    ),
  ],
  source: Bi(
    'Quelle: ADAC, „Kraftstoff im Reservekanister: Was ist erlaubt?“ '
        '(GGVSEB/ADR 1.1.3.1; Garagenverordnungen der Länder).',
    'Source: ADAC (German automobile club); ADR 1.1.3.1; US: NFPA 30.',
  ),
);

const carJumpStart = GuideSection(
  id: 'car_jump_start',
  title: Bi(
    'Starthilfe in der richtigen Reihenfolge',
    'Jump-starting step by step',
  ),
  paragraphs: [
    Bi(
      '1. Rotes Kabel an den Pluspol der leeren Batterie. 2. Das andere Ende '
          'an den Pluspol der Spenderbatterie. 3. Schwarzes Kabel an den '
          'Minuspol der Spenderbatterie. 4. Das andere Ende an ein blankes '
          'Metallteil im Motorraum des Pannenautos, nicht an dessen Minuspol.',
      '1. Red cable to the positive terminal of the dead battery. 2. Other end '
          'to the positive terminal of the donor battery. 3. Black cable to '
          'the negative terminal of the donor battery. 4. Other end to bare '
          'metal in the engine bay of the dead car, not to its negative '
          'terminal.',
    ),
    Bi(
      'Spenderauto starten, kurz laufen lassen, dann das Pannenauto starten. '
          'Abklemmen in umgekehrter Reihenfolge: zuerst Schwarz am '
          'Pannenauto. Kabel nie über bewegliche Teile führen.',
      'Start the donor car, let it run briefly, then start the dead car. '
          'Disconnect in reverse order: black on the dead car first. Keep '
          'cables away from moving parts.',
    ),
  ],
  source: Bi('Quelle: ADAC, Starthilfe richtig geben.', 'Source: ADAC.'),
);
