import 'dart:ui' show Locale;

import '../core/format.dart';
import '../domain/inventory/catalog.dart';
import '../domain/kitchen/recipe.dart';
import '../domain/outdoor/dutch_oven.dart';
import '../domain/outdoor/firewood.dart';
import '../domain/scenarios/scenario.dart';

/// Unterstützte Sprachen der Oberfläche.
enum AppLanguage {
  de,
  en;

  /// Deutsch für deutschsprachige Geräte, sonst Englisch.
  static AppLanguage fromLocale(Locale locale) =>
      locale.languageCode == 'de' ? de : en;

  static AppLanguage? tryParse(String? code) => switch (code) {
    'de' => de,
    'en' => en,
    _ => null,
  };
}

/// Alle Texte der App in Deutsch und Englisch, nebeneinander gepflegt.
/// Dazu Zahlen, Daten und Wassermengen passend zu Sprache und Land
/// ([imperial]: Gallonen für die USA).
///
/// Bewusst ohne Codegenerator: Jeder Text steht genau einmal hier, der
/// Compiler findet fehlende Stellen, und beide Sprachen lassen sich
/// nebeneinander prüfen.
class S {
  const S(this.language, {this.imperial = false});

  static const de = S(AppLanguage.de);
  static const en = S(AppLanguage.en);

  final AppLanguage language;
  final bool imperial;

  bool get isEn => language == AppLanguage.en;
  String _t(String de, String en) => isEn ? en : de;

  // ---------------------------------------------------------------------
  // Zahlen, Daten, Einheiten

  /// Ganze Zahl mit Tausendertrennzeichen, aufgerundet.
  String int_(double v) => formatInt(v, thousands: isEn ? ',' : '.');

  /// Menge ohne überflüssige Nachkommastellen.
  String qty(double v) => formatQty(v, decimal: isEn ? '.' : ',');

  /// Ungerundet, für Eingabefelder.
  String exact(double v) => formatExact(v, decimal: isEn ? '.' : ',');

  String date(DateTime d) => isEn ? formatDateUs(d) : formatDate(d);

  static const litersPerGallon = 3.785411784;

  /// Wassermenge, aufgerundet: „22 l“ oder „5.9 gal“.
  String water(double liters) => imperial
      ? '${qty((liters / litersPerGallon * 10 - epsilon).ceil() / 10)} gal'
      : '${int_(liters)} l';

  /// Wassermenge mit Nachkommastelle, für Bestände: „1,5 l“, „0.4 gal“.
  String waterQty(double liters) => imperial
      ? '${qty((liters / litersPerGallon * 10).round() / 10)} gal'
      : '${qty(liters)} l';

  String percent(double ratio) => '${(ratio * 100).round()} %';

  String days(int n) =>
      _t(n == 1 ? '1 Tag' : '$n Tage', n == 1 ? '1 day' : '$n days');

  /// Zahl mit passender Ein- oder Mehrzahl: „1 Kind“, „2 Kinder“.
  static String _count(int n, String one, String many) =>
      '$n ${n == 1 ? one : many}';

  // ---------------------------------------------------------------------
  // App

  String get appTitle => _t(
    'Vorratskammer – Notvorrat einfach planen',
    'Vorratskammer – emergency supplies made simple',
  );
  String get appName => 'Vorratskammer';
  String get cancel => _t('Abbrechen', 'Cancel');
  String get yes => _t('Ja', 'Yes');
  String get expand => _t('Ausklappen', 'Expand');
  String get collapse => _t('Einklappen', 'Collapse');
  String get pressBackAgainToExit =>
      _t('Zum Beenden erneut „Zurück“ drücken', 'Press back again to exit');
  String get delete => _t('Löschen', 'Delete');
  String get save => _t('Speichern', 'Save');
  String get close => _t('Schließen', 'Close');
  String get later => _t('Später', 'Later');
  String get more => _t('Mehr', 'More');
  String get less => _t('Weniger', 'Fewer');
  String increase(String what) => _t('$what erhöhen', 'Increase $what');
  String decrease(String what) => _t('$what verringern', 'Decrease $what');
  String edit(String what) => _t('$what bearbeiten', 'Edit $what');

  // ---------------------------------------------------------------------
  // Bereiche und Szenarien

  String category(Category c) => switch (c) {
    Category.water => _t('Wasser', 'Water'),
    Category.food => _t('Lebensmittel', 'Food'),
    Category.energy => _t('Energie & Licht', 'Power & light'),
    Category.info => _t('Radio & Information', 'Radio & information'),
    Category.health => _t('Hausapotheke & Hygiene', 'First aid & hygiene'),
    Category.documents => _t('Dokumentenmappe', 'Document folder'),
    Category.goBag => _t('Notfallrucksack', 'Go bag'),
  };

  String categoryWhy(Category c) => switch (c) {
    Category.water => _t(
      'Ohne Trinkwasser hält der Mensch nur wenige Tage durch. '
          'Die Empfehlung umfasst Trinken und etwas Wasser zum Kochen.',
      'People can only last a few days without drinking water. The '
          'recommendation covers drinking and some water for cooking.',
    ),
    Category.food => _t(
      'Lebensmittel, die lange halten und auch kalt gegessen werden können, '
          'machen den Haushalt unabhängig.',
      'Food that keeps for a long time and can be eaten cold makes your '
          'household independent.',
    ),
    Category.energy => _t(
      'Bei Stromausfall braucht ihr Licht und, wenn ihr kochen wollt, '
          'eine Kochstelle mit Brennstoff.',
      'In a power outage you need light and, if you want to cook, a stove '
          'with fuel.',
    ),
    Category.info => _t(
      'Ein batterie- oder kurbelbetriebenes Radio bringt Behördeninformationen, '
          'auch wenn Handynetz und Internet ausfallen.',
      'A battery or hand-crank radio brings official information even when '
          'the cell network and internet are down.',
    ),
    Category.health => _t(
      'Hausapotheke und Hygieneartikel verhindern, dass kleine Probleme im '
          'Ernstfall groß werden.',
      'A first aid kit and hygiene supplies keep small problems from '
          'becoming big ones in an emergency.',
    ),
    Category.documents => _t(
      'Wichtige Dokumente griffbereit und als Kopie zu haben, spart nach '
          'einem Notfall viel Zeit.',
      'Having important documents at hand, and as copies, saves a lot of '
          'time after an emergency.',
    ),
    Category.goBag => _t(
      'Wenn ihr die Wohnung schnell verlassen müsst, zählt ein fertig '
          'gepackter Rucksack.',
      'If you have to leave home quickly, a ready-packed bag is what '
          'counts.',
    ),
  };

  String categoryTip(Category c) => switch (c) {
    Category.water => _t(
      'Wasser kühl und dunkel lagern und das Mindesthaltbarkeitsdatum im '
          'Blick behalten.',
      'Store water in a cool, dark place and keep an eye on the best-before '
          'date.',
    ),
    Category.food => _t(
      'Kaufen, was ihr ohnehin esst, und im Alltag nach dem Prinzip '
          '„Was zuerst abläuft, wird zuerst gegessen“ verbrauchen.',
      'Buy what you normally eat and use it up day to day: whatever expires '
          'first gets eaten first.',
    ),
    Category.energy => _t(
      'Kocher nur nach Herstellerangabe drinnen und bei offenem Fenster '
          'nutzen, Grill und Aggregat nur im Freien: Kohlenmonoxid ist '
          'geruchlos und lebensgefährlich. Nie mit Grill oder Kocher heizen.',
      'Use stoves indoors only if the maker allows it and with a window '
          'open; grills and generators outdoors only: carbon monoxide is '
          'odorless and deadly. Never heat with a grill or stove.',
    ),
    Category.info => _t(
      'Batterien regelmäßig prüfen, zum Beispiel bei jeder Zeitumstellung.',
      'Check batteries regularly, for example whenever the clocks change.',
    ),
    Category.health => _t(
      'Persönlich benötigte Medikamente mit der Ärztin oder dem Arzt '
          'besprechen. Die App gibt keine Dosierungshinweise.',
      'Discuss any medication you need with your doctor. The app gives no '
          'dosage advice.',
    ),
    Category.documents => _t(
      'Ausweise, Urkunden, Versicherungen und Impfpass gesammelt in einer '
          'wasserdichten Mappe aufbewahren. Dazu gehört ein kurzer '
          'Familien-Notfallplan: Treffpunkt, Abholung der Kinder, Nachbarn.',
      'Keep IDs, certificates, insurance papers and vaccination records '
          'together in a waterproof folder. Add a short family emergency '
          'plan: meeting point, picking up the kids, neighbors.',
    ),
    Category.goBag => _t(
      'Einen Rucksack pro Person packen und griffbereit in der Nähe der '
          'Haustür lagern, damit beide Hände frei bleiben. Zweimal im Jahr '
          'nachsehen: Passen die Kleider noch, sind Essen, Medikamente und '
          'Batterien frisch?',
      'Pack one backpack per person and keep it near the front door, so '
          'both hands stay free. Check it twice a year: do the clothes still '
          'fit, are food, medication and batteries fresh?',
    ),
  };

  String hotspotLabel(String category, int percent) =>
      _t('$category, $percent Prozent', '$category, $percent percent');

  String scenario(Scenario s) => switch (s) {
    Scenario.standard => _t('Standard', 'Standard'),
    Scenario.blackout => _t('Stromausfall', 'Power outage'),
    Scenario.waterOutage => _t('Trinkwasserausfall', 'No tap water'),
    Scenario.evacuation => _t('Evakuierung', 'Evacuation'),
  };

  String scenarioDescription(Scenario s) => switch (s) {
    Scenario.standard => _t(
      'Normalfall: Strom und Leitungswasser funktionieren. Es zählt alles, '
          'was du eingetragen hast.',
      'Normal case: power and tap water work. Everything you entered '
          'counts.',
    ),
    Scenario.blackout => _t(
      'Kein Strom: Herd, Kühlschrank und Licht fallen aus. Was gekocht '
          'werden muss (Nudeln, Reis), zählt nur mit Campingkocher und Gas. '
          'Licht und Radio rücken in den Blick.',
      'No power: stove, fridge and lights are out. Anything that needs '
          'cooking (pasta, rice) only counts with a camping stove and gas. '
          'Light and radio come into focus.',
    ),
    Scenario.waterOutage => _t(
      'Kein Leitungswasser: Trinken nur aus dem Vorrat, Hygiene ohne '
          'Wasser. Feuchttücher und Einweggeschirr kommen auf die Liste.',
      'No tap water: drinking only from your supply, hygiene without water. '
          'Wet wipes and disposable dishes are added to the list.',
    ),
    Scenario.evacuation => _t(
      'Ihr müsst schnell weg: Es zählt nur, was in den Notfallrucksack '
          'passt, und die Dokumentenmappe.',
      'You have to leave fast: only what fits in the go bag counts, plus '
          'the document folder.',
    ),
  };

  // ---------------------------------------------------------------------
  // Startseite

  String get menuList => _t('Liste', 'List');
  String get menuRoom => _t('Raum', 'Room');
  String get roomFullscreen => _t('Raum im Vollbild', 'Room in full screen');
  String get roomFullscreenClose =>
      _t('Vollbild schließen', 'Close full screen');
  String get menuHousehold => _t('Haushalt', 'Household');
  String get menuAddItem =>
      _t('Eigenen Artikel / Barcode', 'Own item / barcode');
  String get menuReminders => _t('Erinnerungen', 'Reminders');
  String get menuSync => _t('Mit Familie teilen', 'Share with family');
  String get menuPro => _t('Vollversion', 'Full version');
  String get proTitle =>
      _t('Vorratskammer Vollversion', 'Vorratskammer full version');
  String get menuShoppingPdf =>
      _t('Einkaufsliste als PDF', 'Shopping list as PDF');
  String get menuInventoryPdf =>
      _t('Bestandsliste als PDF', 'Inventory as PDF');
  String get menuAbout => _t('Über Vorratskammer', 'About Vorratskammer');
  String get menuSettings => _t('Einstellungen', 'Settings');
  String get menuDemo => _t('Beispielvorrat laden', 'Load sample supplies');
  String get menuClear => _t('Vorrat leeren', 'Clear supplies');
  String get confirmDemoTitle =>
      _t('Beispielvorrat laden?', 'Load sample supplies?');
  String get confirmDemoText => _t(
    'Dein aktueller Vorrat wird dabei ersetzt.',
    'This replaces your current supplies.',
  );
  String get confirmClearTitle => _t('Vorrat leeren?', 'Clear supplies?');
  String get confirmClearText => _t(
    'Alle erfassten Vorräte werden gelöscht. Das lässt sich nicht '
        'rückgängig machen.',
    'All recorded supplies will be deleted. This cannot be undone.',
  );
  String loadError(Object e) => _t(
    'Die Empfehlungen konnten nicht geladen werden.\n$e',
    'The recommendations could not be loaded.\n$e',
  );

  String goBagPacked(double ratio) => _t(
    'Notfallrucksack zu ${(ratio * 100).round()} % gepackt',
    'Go bag ${(ratio * 100).round()} % packed',
  );
  String goBagHint(int bagDone, int bagAll, int docsDone, int docsAll) => _t(
    '$bagDone von $bagAll Punkten erledigt · Dokumente $docsDone von $docsAll',
    '$bagDone of $bagAll items done · documents $docsDone of $docsAll',
  );
  String daysCovered(int days, int target) =>
      _t('$days von $target Tagen versorgt', '$days of $target days covered');
  String get goalReached =>
      _t('Ziel erreicht. Prima!', 'Goal reached. Well done!');
  String bottleneckWater(double missingLiters) => _t(
    'Engpass: Wasser – es fehlen ${water(missingLiters)}',
    'Bottleneck: water, ${water(missingLiters)} missing',
  );
  String get bottleneckFoodNoStove => _t(
    'Engpass: Essen – ohne Kocher und Brennstoff bleibt Kochbares liegen',
    'Bottleneck: food. Without a stove and fuel, food that needs cooking '
        'stays unused',
  );
  String bottleneckFood(double kcal) => _t(
    'Engpass: Essen – es fehlen ca. ${int_(kcal)} kcal',
    'Bottleneck: food, about ${int_(kcal)} kcal missing',
  );
  String people(int n, {required bool pets}) => _t(
    '$n ${n == 1 ? 'Person' : 'Personen'}${pets ? ' + Haustiere' : ''}',
    '$n ${n == 1 ? 'person' : 'people'}${pets ? ' + pets' : ''}',
  );
  String scenarioLocked(String label) =>
      _t('$label (Vollversion)', '$label (full version)');
  String scenarioProReason(String label) =>
      _t('Das Szenario $label', 'The $label scenario');
  String disclaimer(String source, String asOf, {required bool unverified}) =>
      _t(
        'Richtwerte ohne Gewähr, orientiert an: $source (Stand $asOf).'
            '${unverified ? ' Einige Werte sind Schätzungen.' : ''}',
        'Guide values without guarantee, based on: $source (as of $asOf).'
            '${unverified ? ' Some values are estimates.' : ''}',
      );

  // Szenario-Wirkung
  String impactDayChange(int days, int base) => _t(
    ' Damit reicht der Vorrat ${this.days(days)} statt ${this.days(base)}.',
    ' Your supplies now last ${this.days(days)} instead of ${this.days(base)}.',
  );
  String impactKcalLost(double kcal, String dayChange) => _t(
    'Ohne Kocher und Gas fallen ${int_(kcal)} kcal weg.$dayChange',
    'Without a stove and gas, ${int_(kcal)} kcal drop out.$dayChange',
  );
  String get impactStoveOk => _t(
    'Kocher und Gas sind da: Alles bleibt nutzbar.',
    'Stove and gas are there: everything stays usable.',
  );
  String get impactNothingToCook => _t(
    'Du hast nichts eingetragen, das gekocht werden muss. Für '
        'Nudeln oder Reis bräuchtest du Kocher und Gas.',
    'You have nothing entered that needs cooking. For pasta or rice you '
        'would need a stove and gas.',
  );
  String impactHygiene(double now, double base) => _t(
    'Hygiene: ${percent(now)} statt ${percent(base)}, weil Feuchttücher und '
        'Einweggeschirr dazukommen.',
    'Hygiene: ${percent(now)} instead of ${percent(base)}, because wet '
        'wipes and disposable dishes are added.',
  );
  String impactEvacuation(double bag, int docsDone, int docsAll) => _t(
    'Notfallrucksack ${percent(bag)}, Dokumente $docsDone von $docsAll. '
        'Der Vorrat zu Hause zählt hier nicht.',
    'Go bag ${percent(bag)}, documents $docsDone of $docsAll. Supplies at '
        'home do not count here.',
  );

  // ---------------------------------------------------------------------
  // Lücken

  String get gapsEvacuationDone =>
      _t('Rucksack und Mappe sind bereit', 'Go bag and folder are ready');
  String get gapsEvacuation => _t(
    'Was für die Evakuierung noch fehlt',
    'Still missing for an evacuation',
  );
  String gapsAllThere(int days) => _t(
    'Alles da für ${this.days(days)}',
    'Everything there for ${this.days(days)}',
  );
  String gapsTitle(int days) => _t(
    'Was für ${this.days(days)} noch fehlt',
    'Still missing for ${this.days(days)}',
  );
  String gapsMore(int n) => _t(
    '+ $n weitere – vollständig in der Einkaufsliste',
    '+ $n more, full list in the shopping list',
  );
  String expiryBanner(int soon, int expired) {
    final parts = [
      if (expired > 0)
        _t(
          expired == 1 ? '1 Vorrat abgelaufen' : '$expired Vorräte abgelaufen',
          expired == 1 ? '1 item expired' : '$expired items expired',
        ),
      if (soon > 0)
        _t(
          soon == 1 ? '1 läuft bald ab' : '$soon laufen bald ab',
          soon == 1 ? '1 expiring soon' : '$soon expiring soon',
        ),
    ];
    return '${parts.join(', ')}. ${_t('Jetzt aufbrauchen und nachkaufen', 'Use up and restock')}';
  }

  String get expiryTitle => _t('Bald aufbrauchen', 'Use up soon');
  String get expiryHint => _t(
    'Was bald abläuft, jetzt im Alltag verbrauchen und frisch nachkaufen. '
        'So bleibt der Vorrat immer frisch, und nichts wird weggeworfen. '
        'Abgelaufenes zählt nicht mehr zum Vorrat. Viele Lebensmittel sind '
        'nach dem MHD noch gut: ansehen, riechen, probieren. Antippen, um '
        'Menge oder MHD anzupassen.',
    'Use up what expires soon in everyday meals and buy fresh. That keeps '
        'your supplies fresh and nothing goes to waste. Expired items no '
        'longer count. Many foods are still fine after the best-before date: '
        'look, smell, taste. Tap to change the amount or date.',
  );
  String get expiryNone => _t(
    'Nichts läuft in den nächsten 30 Tagen ab.',
    'Nothing expires in the next 30 days.',
  );
  String expiryDays(int days) => days < 0
      ? _t('seit ${-days} T.', '${-days} d ago')
      : days == 0
      ? _t('heute', 'today')
      : _t('noch $days T.', '$days d left');

  String celebrateGoal(int days) => _t(
    'Geschafft! Euer Vorrat reicht jetzt ${this.days(days)}.',
    'Done! Your supplies now last ${this.days(days)}.',
  );
  String celebrateCategory(String category) => _t(
    '$category ist komplett. Gut gemacht!',
    '$category is complete. Well done!',
  );
  String celebrateDays(int days, int target) => _t(
    '${this.days(days)} geschafft, noch ${this.days(target - days)} bis zum Ziel.',
    '${this.days(days)} covered, ${this.days(target - days)} more to go.',
  );
  String get shoppingOpen => _t('Einkaufsliste öffnen', 'Open shopping list');
  String get shoppingHint => _t(
    'Im Laden abhaken, was im Wagen liegt. Zu Hause über das Haus-Symbol '
        'eintragen, dann verschwindet der Punkt von der Liste.',
    'Tick off what is in your cart. At home, add it with the house icon '
        'and it disappears from the list.',
  );
  String shoppingInCart(int n, int total) =>
      _t('$n von $total im Wagen', '$n of $total in the cart');
  String get shoppingReset => _t('Haken entfernen', 'Clear ticks');
  String get shoppingShareText => _t('Als Text teilen', 'Share as text');
  String get shoppingAddHome => _t('Im Vorrat eintragen', 'Add to supplies');
  String get shoppingEmpty => _t(
    'Nichts mehr zu kaufen. Dein Vorrat ist komplett.',
    'Nothing left to buy. Your supplies are complete.',
  );
  String shoppingTextHeader(int days) => _t(
    'Einkaufsliste Notvorrat ($days Tage)',
    'Emergency supplies shopping list ($days days)',
  );
  String get shoppingTextFooter =>
      _t('Erstellt mit Vorratskammer', 'Made with Vorratskammer');
  String gapWaterTitle(double liters) =>
      _t('${water(liters)} Wasser', '${water(liters)} of water');
  String gapWaterHint(double liters) => imperial
      ? _t(
          'z. B. ${(liters / litersPerGallon - epsilon).ceil()} Gallonen-Kanister',
          'e.g. ${_count((liters / litersPerGallon - epsilon).ceil(), 'one-gallon jug', 'one-gallon jugs')}',
        )
      : _t(
          'z. B. ${_count((liters / 1.5 - epsilon).ceil(), 'Flasche', 'Flaschen')} à 1,5 l',
          'e.g. ${_count((liters / 1.5 - epsilon).ceil(), 'bottle', 'bottles')} of 1.5 l',
        );
  String get gapStoveTitle =>
      _t('Kochstelle für den Stromausfall', 'A way to cook in a power outage');
  String get gapStoveHint => _t(
    'Campingkocher mit Kartuschen, Spirituskocher oder Gasgrill mit '
        'Gasflasche (nur im Freien). Sonst bleiben Nudeln und Reis liegen.',
    'Camping stove with canisters, alcohol stove, or gas grill with a '
        'propane tank (outdoors only). Otherwise pasta and rice stay unused.',
  );
  String gapFoodTitle(double kcal) => _t(
    'ca. ${int_(kcal)} kcal Lebensmittel',
    'about ${int_(kcal)} kcal of food',
  );
  String gapFoodHint(int stews, int oats) => _t(
    'z. B. $stews Eintopf-Konserven oder $oats Packungen Haferflocken',
    'e.g. $stews cans of stew or $oats packs of oats',
  );
  String get gapOpen => _t('noch offen', 'still open');
  String gapMissing(int n, String unit) =>
      _t('fehlt ($n $unit)', 'missing ($n $unit)');
  String gapStill(int n, String unit) => _t('noch $n $unit', '$n more $unit');

  // ---------------------------------------------------------------------
  // Detailkarte und Artikel

  String waterProgress(String days, int target, double available) => _t(
    'Reicht für $days von $target Tagen (${waterQty(available)} vorhanden)',
    'Lasts $days of $target days (${waterQty(available)} on hand)',
  );
  String foodProgress(String days, int target, {required bool stoveMissing}) =>
      _t(
        'Reicht für $days von $target Tagen'
            '${stoveMissing ? ' – ohne Kocher nicht alles nutzbar' : ''}',
        'Lasts $days of $target days'
            '${stoveMissing ? ', not all usable without a stove' : ''}',
      );
  String equipmentProgress(int done, int all) =>
      _t('$done von $all Artikeln vollständig', '$done of $all items complete');
  String progressLabel(String category) =>
      _t('$category Fortschritt', '$category progress');
  String get addOwnPoint => _t('Eigenen Punkt hinzufügen', 'Add your own item');
  String get addOwnItem =>
      _t('Eigenen Artikel hinzufügen', 'Add your own item');
  String get proReasonCustom =>
      _t('Eigene Artikel anlegen', 'Adding your own items');
  String perUnitWater(double liters, String unit) =>
      _t('${waterQty(liters)} je $unit', '${waterQty(liters)} per $unit');
  String perUnitKcal(double kcal, String unit) =>
      _t('${int_(kcal)} kcal je $unit', '${int_(kcal)} kcal per $unit');
  String target(int n) => _t('Soll: $n', 'Target: $n');
  String get expired => _t('abgelaufen', 'expired');
  String get expiresSoon => _t('MHD bald erreicht', 'best-before date soon');
  String get unusableWithoutStove =>
      _t('ohne Kocher nicht nutzbar', 'unusable without a stove');

  // Chargen
  String get editItem => _t('Artikel bearbeiten', 'Edit item');
  String get nothingYet => _t('Noch nichts erfasst.', 'Nothing recorded yet.');
  String batchTotal(String qty, String unit, int batches) => _t(
    'Insgesamt $qty $unit in $batches ${batches == 1 ? 'Charge' : 'Chargen'}',
    '$qty $unit in total in $batches ${batches == 1 ? 'batch' : 'batches'}',
  );
  String get newBatch => _t('Neue Charge', 'New batch');
  String get bestBefore => _t('Mindesthaltbarkeitsdatum', 'Best-before date');
  String get quantityDecrease => _t('Menge verringern', 'Decrease quantity');
  String get quantityIncrease => _t('Menge erhöhen', 'Increase quantity');
  String get deleteBatch => _t('Charge löschen', 'Delete batch');
  String get setBestBefore => _t('MHD setzen', 'Set best-before date');
  String bestBeforeOn(DateTime d, {required bool expired}) => _t(
    'MHD ${date(d)}${expired ? ' (abgelaufen)' : ''}',
    'Best before ${date(d)}${expired ? ' (expired)' : ''}',
  );
  String get removeBestBefore => _t('MHD entfernen', 'Remove best-before date');
  String get location => _t('Lagerort', 'Location');
  String get locationHint => _t(
    'z. B. Keller, Regal hinten rechts',
    'e.g. basement, back right shelf',
  );

  // ---------------------------------------------------------------------
  // Haushalt

  String get household => _t('Euer Haushalt', 'Your household');
  String get country => _t('Land', 'Country');
  String countryName(String code) => switch (code) {
    'de' => _t('Deutschland', 'Germany'),
    'at' => _t('Österreich', 'Austria'),
    'ch' => _t('Schweiz', 'Switzerland'),
    'us' => 'USA',
    _ => code.toUpperCase(),
  };
  String get adults => _t('Erwachsene', 'Adults');
  String get children => _t('Kinder (2–12 Jahre)', 'Children (2–12 years)');
  String get babies => _t('Babys und Kleinkinder', 'Babies and toddlers');
  String get dogs => _t('Hunde', 'Dogs');
  String get cats => _t('Katzen', 'Cats');
  String get planFor => _t('Vorsorge für', 'Plan for');
  String dayOption(int d, {required bool recommended}) => _t(
    '${days(d)}${recommended ? ' (Empfehlung)' : ''}',
    '${days(d)}${recommended ? ' (recommended)' : ''}',
  );

  // Onboarding
  String get onboardingTitle =>
      _t('Notvorrat einfach planen', 'Emergency supplies made simple');
  String get onboardingIntro => _t(
    'Sag uns kurz, wer bei euch wohnt. Daraus berechnen wir, '
        'wie viele Tage euer Vorrat im Ernstfall reicht.',
    'Tell us who lives with you. From that we work out how many days your '
        'supplies would last in an emergency.',
  );
  String get onboardingPrivacy => _t(
    'Alle Angaben bleiben auf diesem Gerät. Kein Konto, keine '
        'Cloud. Die Mengen sind Richtwerte nach öffentlichen '
        'Empfehlungen, ohne Gewähr.',
    'Everything stays on this device. No account, no cloud. Amounts are '
        'guide values based on public recommendations, without guarantee.',
  );
  String get start => _t('Los geht’s', 'Get started');

  // ---------------------------------------------------------------------
  // PDF

  String get pdfFailed => _t(
    'Das PDF konnte nicht erstellt werden.',
    'The PDF could not be created.',
  );
  String get shoppingList => _t('Einkaufsliste', 'Shopping list');
  String get inventoryList => _t('Bestandsliste', 'Inventory');
  String get shoppingListTitle =>
      _t('Einkaufsliste Notvorrat', 'Emergency supplies shopping list');
  String get inventoryListTitle =>
      _t('Bestandsliste Notvorrat', 'Emergency supplies inventory');
  String nothingMissing(int days) => _t(
    'Es fehlt nichts für $days Tage. Prima!',
    'Nothing is missing for $days days. Well done!',
  );
  String get noSuppliesYet =>
      _t('Noch keine Vorräte erfasst.', 'No supplies recorded yet.');
  List<String> get inventoryHeaders => isEn
      ? const ['Area', 'Item', 'Quantity', 'Best before', 'Location']
      : const ['Bereich', 'Artikel', 'Menge', 'MHD', 'Lagerort'];
  String get soonShort => _t('bald', 'soon');
  String asOf(DateTime d) => _t('Stand ${date(d)}', 'As of ${date(d)}');
  String pdfSummary({
    required int adults,
    required int children,
    required int babies,
    required int pets,
    required int target,
    required int covered,
  }) => _t(
    'Haushalt: ${[_count(adults, 'Erwachsener', 'Erwachsene'), if (children > 0) _count(children, 'Kind', 'Kinder'), if (babies > 0) _count(babies, 'Baby', 'Babys'), if (pets > 0) _count(pets, 'Haustier', 'Haustiere')].join(', ')}. '
        'Ziel: ${days(target)}. Aktuell versorgt: ${days(covered)}.',
    'Household: ${[_count(adults, 'adult', 'adults'), if (children > 0) _count(children, 'child', 'children'), if (babies > 0) _count(babies, 'baby', 'babies'), if (pets > 0) _count(pets, 'pet', 'pets')].join(', ')}. '
        'Goal: ${days(target)}. Currently covered: ${days(covered)}.',
  );
  String pdfFooter(String source, String asOf) => _t(
    'Richtwerte ohne Gewähr, orientiert an: $source (Stand $asOf). '
        'Erstellt mit Vorratskammer.',
    'Guide values without guarantee, based on: $source (as of $asOf). '
        'Made with Vorratskammer.',
  );
  String page(int n, int of) => _t('Seite $n von $of', 'Page $n of $of');

  // ---------------------------------------------------------------------
  // Pro

  List<String> get proFeatures => isEn
      ? const [
          'Kitchen with recipes for preserving and cooking without power',
          'Outside: fire pit, firewood calculator, grill, generator',
          'Car and forest: fuel, jump-starting, outdoor survival',
          'First aid cabinet with explanations',
          'Power outage, no tap water and evacuation scenarios',
          'Your own items and barcode scanning',
          'Hands-on guides, exercises and challenges with badges',
        ]
      : const [
          'Küche mit Rezepten zum Einkochen und Kochen ohne Strom',
          'Draußen: Feuerstelle, Brennholz-Rechner, Grill, Aggregat',
          'Auto und Wald: Kanister, Starthilfe, Outdoor-Überleben',
          'Hausapotheke mit Erklärungen',
          'Szenarien Stromausfall, Trinkwasserausfall und Evakuierung',
          'Eigene Artikel und Barcode-Scan',
          'Mitmach-Anleitungen, Übungen und Proben mit Abzeichen',
        ];
  String get proUnlocked => _t(
    'Die Vollversion ist freigeschaltet. Danke!',
    'The full version is unlocked. Thank you!',
  );
  String get proUnlockedTest => _t(
    'Die Vollversion ist in dieser Testversion freigeschaltet.',
    'The full version is unlocked in this test version.',
  );
  String proReason(String reason) => _t(
    '$reason gehört zur Vollversion.',
    '$reason is part of the full version.',
  );
  String get proReasonKitchen => _t('Die Küche', 'The kitchen');
  String get proReasonOutdoor => _t('Der Bereich draußen', 'The outdoor area');
  String get proReasonCabinet =>
      _t('Die Hausapotheke', 'The first aid cabinet');
  String get proTerms => _t(
    'Einmalkauf, kein Abo, keine Werbung. Gratis bleiben der Vorratsraum '
        'im Normalfall, Erinnerungen, PDF-Export und Datei-Sync.',
    'One-time purchase, no subscription, no ads. The pantry in the standard '
        'scenario, reminders, PDF export and file sync stay free.',
  );
  String get priceLoading => _t('Preis wird geladen …', 'Loading price …');
  String get storeRetry => _t(
    'Store nicht erreichbar – erneut versuchen',
    'Store not reachable – try again',
  );
  String unlockFor(String price) =>
      _t('Vollversion für $price freischalten', 'Unlock for $price');
  String get restorePurchase => _t('Kauf wiederherstellen', 'Restore purchase');
  String get buyInApp => _t(
    'Der Kauf ist in der App auf Android und iPhone möglich.',
    'You can buy the full version in the app on Android and iPhone.',
  );
  String get proRestored => _t(
    'Die Vollversion wurde wiederhergestellt. Danke!',
    'The full version was restored. Thank you!',
  );
  String get proThanks => _t(
    'Die Vollversion ist freigeschaltet. Danke für deine Unterstützung!',
    'The full version is unlocked. Thanks for your support!',
  );
  String get proPending => _t(
    'Zahlung ausstehend. Die Vollversion wird freigeschaltet, sobald '
        'der Store sie bestätigt.',
    'Payment pending. The full version unlocks as soon as the store '
        'confirms it.',
  );

  /// Leere [message]: Der Store hat keinen Grund genannt.
  String proFailed(String message) => message.isEmpty
      ? _t(
          'Das hat nicht geklappt. Bitte später erneut versuchen.',
          'That did not work. Please try again later.',
        )
      : _t('Das hat nicht geklappt: $message', 'That did not work: $message');
  String get proNothingToRestore => _t(
    'Kein früherer Kauf gefunden. Bist du mit demselben '
        'Store-Konto angemeldet?',
    'No earlier purchase found. Are you signed in with the same store '
        'account?',
  );
  String get proBuyUnavailable => _t(
    'Der Kauf ist gerade nicht möglich. Bitte später erneut '
        'versuchen.',
    'Buying is not possible right now. Please try again later.',
  );

  // ---------------------------------------------------------------------
  // Erinnerungen

  String get reminders => _t('Erinnerungen', 'Reminders');
  String get remindersIntro => _t(
    'Die App erinnert dich 30 Tage vor dem MHD und am MHD-Tag um '
        '9 Uhr, gebündelt pro Tag. Dazu zweimal im Jahr (1. März und '
        '1. September) an den Vorrats-Check. Alles wird auf dem Gerät '
        'geplant, ohne Server.',
    'The app reminds you 30 days before the best-before date and on the '
        'day itself at 9 am, bundled per day. Twice a year (March 1 and '
        'September 1) it also reminds you to check your supplies. '
        'Everything is scheduled on the device, without a server.',
  );
  String get remindersWeb => _t(
    'Im Browser gibt es keine geplanten Erinnerungen. Nutze dafür '
        'die App auf Android oder iPhone.',
    'The browser cannot schedule reminders. Use the app on Android or '
        'iPhone for that.',
  );
  String get remindersSwitch => _t('MHD-Erinnerungen', 'Best-before reminders');
  String get remindersDenied => _t(
    'Benachrichtigungen sind nicht erlaubt. Du kannst sie in den '
        'Einstellungen deines Telefons für Vorratskammer erlauben.',
    'Notifications are not allowed. You can allow them for Vorratskammer '
        'in your phone settings.',
  );
  String get upNext => _t('Als Nächstes', 'Up next');
  String andMore(int n) => _t('und $n weitere', 'and $n more');
  String reminderTitleSoon(int days) =>
      _t('MHD in $days Tagen', 'Best before in $days days');
  String get reminderTitleExpires =>
      _t('MHD heute erreicht', 'Best-before date is today');
  String get reminderTitleCheckup => _t('Vorrats-Check', 'Supply check');
  String get reminderCheckupTitle =>
      _t('Halbjährlicher Vorrats-Check', 'Half-yearly supply check');
  String get reminderCheckupBody => _t(
    'Batterien testen, Powerbanks laden, Wasser und MHD prüfen, '
        'Notfallrucksack durchsehen.',
    'Test batteries, charge power banks, check water and best-before '
        'dates, go through the go bag.',
  );
  String reminderBody(List<String> names) {
    final shown = names.take(3).join(', ');
    final rest = names.length - 3;
    final list = rest > 0
        ? _t('$shown und $rest weitere', '$shown and $rest more')
        : shown;
    return _t(
      '$list. Jetzt verbrauchen und nachkaufen.',
      '$list. Use them up now and restock.',
    );
  }

  String get notificationChannel =>
      _t('MHD-Erinnerungen', 'Best-before reminders');
  String get notificationChannelDescription => _t(
    'Hinweise, wenn Vorräte bald ablaufen',
    'Notices when supplies are about to expire',
  );

  // ---------------------------------------------------------------------
  // Familien-Sync

  String get syncTitle =>
      _t('Mit der Familie teilen', 'Share with your family');
  String get syncIntro => _t(
    'Schicke deinen Vorrat als Datei per Messenger, E-Mail oder '
        'AirDrop. Auf dem anderen Gerät öffnest du hier „Datei '
        'importieren“. Es gibt keinen Server, die Datei geht nur an '
        'die Menschen, denen du sie schickst.',
    'Send your supplies as a file via messenger, email or AirDrop. On the '
        'other device, open “Import file” here. There is no server: the '
        'file only goes to the people you send it to.',
  );
  String get syncShare => _t('Vorrat teilen', 'Share supplies');
  String get syncImport => _t('Datei importieren', 'Import file');
  String get syncShareSubject =>
      _t('Vorratskammer – Vorrat', 'Vorratskammer supplies');
  String get syncPickTitle =>
      _t('Vorratskammer-Datei wählen', 'Choose a Vorratskammer file');
  String syncCreated(String file) =>
      _t('Datei $file erstellt.', 'Created $file.');
  String syncShareFailed(Object e) =>
      _t('Teilen hat nicht geklappt: $e', 'Sharing did not work: $e');
  String syncOpenFailed(Object e) => _t(
    'Die Datei ließ sich nicht öffnen: $e',
    'The file could not be opened: $e',
  );
  String get syncNotOurFile => _t(
    'Die Datei ist keine Vorratskammer-Datei.',
    'This is not a Vorratskammer file.',
  );
  String get syncTooNew => _t(
    'Die Datei stammt aus einer neueren App-Version. Bitte die App '
        'aktualisieren.',
    'The file comes from a newer version of the app. Please update the app.',
  );
  String entries(int n) => _t(
    n == 1 ? '1 Eintrag' : '$n Einträge',
    n == 1 ? '1 entry' : '$n entries',
  );
  String syncReplaced(int n) => _t(
    'Vorrat ersetzt: ${entries(n)} übernommen.',
    'Supplies replaced: ${entries(n)} taken over.',
  );
  String get syncUpToDate => _t(
    'Alles schon aktuell, nichts geändert.',
    'Already up to date, nothing changed.',
  );
  String syncMerged(int added, int updated) => _t(
    'Zusammengeführt: ${entries(added)} neu, ${entries(updated)} aktualisiert.',
    'Merged: ${entries(added)} new, ${entries(updated)} updated.',
  );
  String get syncDialogTitle => _t('Datei übernehmen?', 'Use this file?');
  String syncDialogBody({
    required DateTime exportedAt,
    required int batches,
    required int customItems,
    required int people,
    required bool pets,
  }) => _t(
    'Stand vom ${date(exportedAt)}\n'
        '${entries(batches)} im Vorrat'
        '${customItems == 0 ? '' : ', ${_count(customItems, 'eigener Artikel', 'eigene Artikel')}'}\n'
        'Haushalt: ${this.people(people, pets: pets)}\n\n'
        'Zusammenführen ergänzt deinen Vorrat und behält deinen Haushalt. '
        'Ersetzen übernimmt alles aus der Datei, auch den Haushalt.',
    'From ${date(exportedAt)}\n'
        '${entries(batches)} in supplies'
        '${customItems == 0 ? '' : ', ${_count(customItems, 'own item', 'own items')}'}\n'
        'Household: ${this.people(people, pets: pets)}\n\n'
        'Merge adds to your supplies and keeps your household. Replace '
        'takes everything from the file, including the household.',
  );
  String get syncReplace => _t('Ersetzen', 'Replace');
  String get syncMerge => _t('Zusammenführen', 'Merge');
  String get syncNote => _t(
    'Gut zu wissen: Beim Zusammenführen gilt pro Eintrag die zuletzt '
        'geänderte Fassung. Was auf einem Gerät gelöscht wurde, bleibt '
        'auf dem anderen erhalten. Soll ein Gerät genau den Stand des '
        'anderen haben, wähle „Ersetzen“.',
    'Good to know: when merging, the most recently changed version of each '
        'entry wins. Anything deleted on one device stays on the other. If '
        'one device should match the other exactly, choose “Replace”.',
  );

  // ---------------------------------------------------------------------
  // Eigene Artikel und Scanner

  String get defaultUnit => _t('Stück', 'piece');
  String get unitBottle => _t('Flasche', 'bottle');
  String get unitPack => _t('Packung', 'pack');
  String get invalidEan => _t(
    'Bitte eine gültige EAN (8 oder 13 Ziffern) eingeben.',
    'Please enter a valid barcode (8, 12 or 13 digits).',
  );
  String get saveFailed => _t(
    'Deine letzte Änderung konnte nicht gespeichert werden. Vielleicht ist '
        'der Gerätespeicher voll.',
    'Your last change could not be saved. Your device storage may be full.',
  );
  String get saveRetry => _t('Erneut speichern', 'Save again');
  String get restoredBackup => _t(
    'Der letzte Stand war beschädigt. Du siehst die Sicherung vom vorigen '
        'Start. Bitte prüfe deinen Vorrat.',
    'Your latest data was damaged. You are seeing the backup from the '
        'previous start. Please check your supplies.',
  );
  String get dataUnreadable => _t(
    'Deine gespeicherten Daten waren beschädigt und ließen sich nicht lesen. '
        'Hast du eine .vorrat-Datei, kannst du sie über „Mit Familie teilen“ laden.',
    'Your saved data was damaged and could not be read. If you have a .vorrat '
        'file, you can load it via “Share with family”.',
  );
  String get alreadyCreated => _t(
    'Diesen Artikel hast du schon angelegt.',
    'You already created this item.',
  );
  String get foundAddKcal => _t(
    'Gefunden. Kalorien pro Packung bitte ergänzen.',
    'Found. Please add the calories per pack.',
  );
  String get foundCheck => _t(
    'Gefunden. Bitte Angaben kurz prüfen.',
    'Found. Please check the details.',
  );
  String get notInOff => _t(
    'Nicht in Open Food Facts. Bitte von Hand ausfüllen.',
    'Not in Open Food Facts. Please fill in by hand.',
  );
  String get offOffline => _t(
    'Gerade keine Verbindung. Du kannst alles von Hand ausfüllen.',
    'No connection right now. You can fill everything in by hand.',
  );
  String deleteItemTitle(String name) =>
      _t('„$name“ löschen?', 'Delete “$name”?');
  String get deleteItemText => _t(
    'Der Artikel und alle seine Chargen werden entfernt.',
    'The item and all its batches will be removed.',
  );
  String get ownItem => _t('Eigener Artikel', 'Your own item');
  String get deleteItem => _t('Artikel löschen', 'Delete item');
  String get barcodeOptional => _t('Barcode (optional)', 'Barcode (optional)');
  String get barcodeHelper =>
      _t('Nummer unter dem Strichcode', 'Number below the bars');
  String get barcodeInvalid =>
      _t('Kein gültiger Barcode', 'Not a valid barcode');
  String get lookupOnline => _t('Online nachschlagen', 'Look up online');
  String get scanBarcode => _t('Barcode scannen', 'Scan barcode');
  String get name => _t('Name', 'Name');
  String get nameMissing => _t('Bitte einen Namen', 'Please enter a name');
  String get area => _t('Bereich', 'Area');
  String get unit => _t('Einheit', 'Unit');
  String get unitHelper => _t(
    'z. B. Flasche, Dose, Packung, Stück',
    'e.g. bottle, can, pack, piece',
  );
  String litersPer(String unit) => _t('Liter pro $unit', 'Liters per $unit');
  String get litersMissing => _t('Bitte Liter angeben', 'Please enter liters');
  String get litersTooHigh =>
      _t('Bitte prüfen (höchstens 1000 l)', 'Please check (at most 1000 l)');
  String kcalPer(String unit) =>
      _t('Kilokalorien pro $unit', 'Calories (kcal) per $unit');
  String get kcalHelper => _t(
    'steht auf der Packung (kcal je 100 g × Gewicht)',
    'on the label (kcal per serving × servings)',
  );
  String get kcalMissing => _t('Bitte kcal angeben', 'Please enter kcal');
  String get kcalTooHigh =>
      _t('Bitte prüfen (sehr hoch)', 'Please check (very high)');
  String get needsCooking => _t('Muss gekocht werden', 'Needs cooking');
  String get needsCookingHint => _t(
    'zählt bei Stromausfall nur mit Kocher',
    'only counts in a power outage if you have a stove',
  );
  String get targetQty => _t('Sollmenge', 'Target quantity');
  String get targetQtyHelper =>
      _t('wie viele du vorrätig haben möchtest', 'how many you want to keep');
  String get atLeastOne => _t('Mindestens 1', 'At least 1');
  String get atMost999 => _t('Höchstens 999', 'At most 999');
  String get haveNow => _t('Davon jetzt vorhanden', 'On hand now');
  String get createItem => _t('Artikel anlegen', 'Create item');
  String get offLicense => _t(
    'Produktdaten: Open Food Facts, Datenbank unter Open '
        'Database License (ODbL). Angaben ohne Gewähr.',
    'Product data: Open Food Facts, database under the Open Database '
        'License (ODbL). No guarantee.',
  );
  String get scanHint => _t(
    'Barcode in den Rahmen halten. Es wird nur die Nummer '
        'an Open Food Facts gesendet.',
    'Hold the barcode inside the frame. Only the number is sent to Open '
        'Food Facts.',
  );
  String get cameraDenied => _t(
    'Kein Zugriff auf die Kamera. Du kannst ihn in den '
        'Einstellungen erlauben oder die Nummer von Hand eingeben.',
    'No access to the camera. You can allow it in settings or enter the '
        'number by hand.',
  );
  String get cameraUnavailable => _t(
    'Die Kamera ist gerade nicht verfügbar. Gib die '
        'Nummer unter dem Barcode von Hand ein.',
    'The camera is not available right now. Enter the number below the '
        'barcode by hand.',
  );
  String get enterByHand => _t('Von Hand eingeben', 'Enter by hand');

  // ---------------------------------------------------------------------
  // Ergänzungen und Hinweise zu Artikeln

  String get optionalTag => _t('Ergänzung', 'optional');
  String get optionalHeader => _t(
    'Ergänzungen (zählen nicht zum Ziel)',
    'Optional extras (do not count toward the goal)',
  );
  String get originAuthority =>
      _t('Behördlich empfohlen', 'Recommended by authorities');
  String get originCommunity => _t(
    'Tipp aus der Vorsorge-Community, nicht behördlich',
    'Tip from the preparedness community, not official',
  );
  String about(String item) => _t('Hinweis zu $item', 'About $item');
  String get ok => 'OK';

  // ---------------------------------------------------------------------
  // Quellen & Hinweise

  String get aboutTitle => _t('Quellen & Hinweise', 'Sources & notes');
  String get disclaimerTitle => _t('Haftungshinweis', 'Disclaimer');
  String get disclaimerText => _t(
    'Die App berechnet Richtwerte auf Grundlage öffentlicher '
        'Empfehlungen. Sie ersetzt keine Beratung und gibt keine '
        'Garantie, dass ein Vorrat im Ernstfall ausreicht. Die '
        'App ist kein Angebot einer Behörde. Medizinische Fragen, '
        'insbesondere zu Medikamenten, klärt bitte mit Ärztin, Arzt '
        'oder Apotheke.',
    'The app calculates guide values based on public recommendations. It '
        'does not replace advice and does not guarantee that your supplies '
        'are enough in an emergency. The app is not offered by any '
        'government agency. Please take medical questions, especially about '
        'medication, to your doctor or pharmacist.',
  );
  String get sourceTitle =>
      _t('Quelle der Empfehlungen', 'Source of the recommendations');
  String sourceAsOf(String asOf, String version) => _t(
    'Stand der Quelle: $asOf · Datenversion: $version',
    'Source as of: $asOf · data version: $version',
  );
  String get unverifiedTitle =>
      _t('Schätzwerte der App', 'Estimates made by the app');

  /// Woher die Werte stammen, die die Behörde selbst nicht nennt.
  String unverifiedLabel(String key, {required double kcal}) => switch (key) {
    'water' => _t('Wassermenge', 'Amount of water'),
    'energy' => _t(
      'Kalorien: ${int_(kcal)} kcal pro Erwachsenem und Tag. Die '
          'Landesstelle nennt keinen Tageswert; üblich sind je nach Alter und '
          'Bewegung 1.800 bis 2.500 kcal.',
      'Calories: ${int_(kcal)} kcal per adult per day. The national agency '
          'gives no daily figure; 1,800 to 2,500 kcal is usual, depending on '
          'age and activity.',
    ),
    'memberFactors' => _t(
      'Kinder von 2 bis 12 Jahren zählen beim Essen und Trinken wie drei '
          'Viertel eines Erwachsenen, Babys und Kleinkinder etwa halb so '
          'viel. Das liegt im Mittel der Referenzwerte für die Ernährung '
          '(D-A-CH). Ältere Kinder brauchen mehr, jüngere weniger.',
      'Children from 2 to 12 count as three quarters of an adult for food '
          'and drink, babies and toddlers as about half. That matches the '
          'average of the German, Austrian and Swiss dietary reference '
          'values. Older children need more, younger ones less.',
    ),
    'pets' => _t(
      'Haustiere: ${waterQty(0.6)} Wasser am Tag für einen Hund mit etwa '
          '10 kg und ${waterQty(0.2)} für eine Katze mit etwa 4 kg '
          '(ungefähr 50 bis 60 ml je Kilogramm). Für große Hunde plant '
          'mehr ein.',
      'Pets: ${waterQty(0.6)} of water a day for a dog of about '
          '${imperial ? '22 lb' : '10 kg'} and ${waterQty(0.2)} for a cat of '
          'about ${imperial ? '9 lb' : '4 kg'}. Plan more for large dogs.',
    ),
    _ => key,
  };
  String get privacyTitle => _t('Datenschutz', 'Privacy');
  String get privacyText => _t(
    'Alle Angaben bleiben auf diesem Gerät. Es gibt kein Konto, '
        'keine Cloud, keine Werbung und kein Tracking. Nur wenn du '
        'einen Barcode nachschlägst, wird diese Nummer an Open Food '
        'Facts gesendet. Erinnerungen plant das Gerät selbst, ohne '
        'Server.',
    'Everything stays on this device. There is no account, no cloud, no '
        'ads and no tracking. Only when you look up a barcode is that number '
        'sent to Open Food Facts. The device schedules reminders itself, '
        'without a server.',
  );
  String get productDataTitle => _t('Produktdaten', 'Product data');
  String get productDataText => _t(
    'Barcode-Suche mit Daten von Open Food Facts '
        '(openfoodfacts.org). Die Datenbank steht unter der Open '
        'Database License (ODbL), einzelne Inhalte unter der Database '
        'Contents License. Angaben ohne Gewähr.',
    'Barcode lookup with data from Open Food Facts (openfoodfacts.org). The '
        'database is under the Open Database License (ODbL), individual '
        'contents under the Database Contents License. No guarantee.',
  );

  // ---------------------------------------------------------------------
  // Über Vorratskammer, Impressum, Datenschutz

  String get aboutAppTitle => _t('Über Vorratskammer', 'About Vorratskammer');
  String get aboutAppTagline =>
      _t('Notvorrat einfach planen', 'Plan your emergency supply with ease');
  String aboutAppVersion(String v) => 'Version $v';
  String get aboutAppIntro => _t(
    'Vorratskammer zeigt, wie lange dein Vorrat reicht und was fehlt, auf '
        'Grundlage behördlicher Empfehlungen. Die App funktioniert offline, '
        'ohne Konto, und deine Daten bleiben auf diesem Gerät.',
    'Vorratskammer shows how long your supplies last and what is missing, '
        'based on official recommendations. It works offline, without an '
        'account, and keeps your data on this device.',
  );
  String get aboutSourcesSubtitle => _t(
    'Empfehlungen, Haftungshinweis, Produktdaten',
    'Recommendations, disclaimer, product data',
  );
  String get privacyPolicyTitle => _t('Datenschutz', 'Privacy policy');
  String get imprintTitle => _t('Impressum', 'Legal notice');
  String get licensesTitle =>
      _t('Open-Source-Lizenzen', 'Open-source licenses');
  String get contactTitle => _t('Kontakt', 'Contact');

  // ---------------------------------------------------------------------
  // Ausführliche Beschreibung auf „Über Vorratskammer“

  String get aboutWhatTitle => _t('Was die App kann', 'What the app does');
  List<String> get aboutWhatItems => isEn
      ? const [
          'Enter your household once. The app calculates how much water, '
              'food and other supplies you need, based on the official '
              'recommendations of your country (Germany, Austria, '
              'Switzerland or the USA).',
          'Add what you have, with quantity, best-before date and storage '
              'place. The pantry fills up visibly, and a traffic light shows '
              'how many days each area lasts.',
          'Everything that is missing ends up on a shopping list, also as a '
              'PDF to print.',
          'Reminders tell you before something expires, so you eat it in '
              'time and replace it.',
          'Share your supplies with your family as a file, without an '
              'account or cloud.',
        ]
      : const [
          'Haushalt einmal eingeben: Die App rechnet aus, wie viel Wasser, '
              'Lebensmittel und weiteren Vorrat ihr braucht, nach den '
              'behördlichen Empfehlungen deines Landes (Deutschland, '
              'Österreich, Schweiz oder USA).',
          'Vorrat eintragen, mit Menge, Mindesthaltbarkeit und Lagerort. Der '
              'Vorratsraum füllt sich sichtbar, eine Ampel zeigt, wie viele '
              'Tage jeder Bereich reicht.',
          'Was fehlt, landet auf der Einkaufsliste, auch als PDF zum '
              'Ausdrucken.',
          'Erinnerungen melden sich, bevor etwas abläuft, damit du es '
              'rechtzeitig verbrauchst und ersetzt.',
          'Mit der Familie teilen per Datei, ohne Konto und ohne Cloud.',
        ];
  String get aboutRoomsTitle => _t('Die Räume', 'The rooms');
  List<(String, String)> get aboutRooms => isEn
      ? const [
          (
            'Pantry',
            'Shelves for water, food, hygiene and health, light and energy, '
                'information, go bag and documents.',
          ),
          (
            'Kitchen',
            'Recipes from your supplies, preserving, and cooking without '
                'power.',
          ),
          (
            'Outside',
            'Fire pit, Dutch oven with briquette calculator and timer, '
                'grill, generator and firewood calculator.',
          ),
          (
            'Car and forest',
            'Fuel cans, jump-starting, car emergency kit and outdoor '
                'survival with legal notes.',
          ),
          ('First aid cabinet', 'What belongs in it, with short explanations.'),
        ]
      : const [
          (
            'Vorratsraum',
            'Regale für Wasser, Lebensmittel, Hygiene und Gesundheit, Licht '
                'und Energie, Information, Notfallrucksack und Dokumente.',
          ),
          ('Küche', 'Rezepte aus dem Vorrat, Einkochen und Kochen ohne Strom.'),
          (
            'Draußen',
            'Feuerstelle, Dutch Oven mit Briketts-Rechner und '
                'Zeitschaltuhr, Grill, Aggregat und Brennholz-Rechner.',
          ),
          (
            'Auto und Wald',
            'Kanister, Starthilfe, Notfallset fürs Auto und '
                'Outdoor-Überleben mit Rechtshinweisen.',
          ),
          ('Hausapotheke', 'Was hineingehört, mit kurzen Erklärungen.'),
        ];
  String get aboutScenariosTitle =>
      _t('Szenarien: Was passiert bei …?', 'Scenarios: what happens if …?');
  List<(String, String)> get aboutScenarios => isEn
      ? const [
          ('Standard', 'Your supply for the chosen number of days.'),
          (
            'Power outage',
            'The room goes dark. What matters now: light, cooking without '
                'power, radio.',
          ),
          ('No tap water', 'Focus on drinking water, food and hygiene.'),
          (
            'Evacuation',
            'Go bag and documents: what you grab when you have to leave.',
          ),
        ]
      : const [
          ('Normalfall', 'Dein Vorrat für die gewählte Zahl an Tagen.'),
          (
            'Stromausfall',
            'Der Raum wird dunkel. Wichtig sind jetzt Licht, Kochen ohne '
                'Strom und Radio.',
          ),
          (
            'Trinkwasserausfall',
            'Blick auf Trinkwasser, Lebensmittel und Hygiene.',
          ),
          (
            'Evakuierung',
            'Notfallrucksack und Dokumente: was du greifst, wenn du los '
                'musst.',
          ),
        ];
  String get aboutGuidesTitle =>
      _t('Anleitungen zum Mitmachen', 'Hands-on guides');
  String get aboutGuidesText => _t(
    'Rezepte für Feuer, Dutch Oven und Vorrat. Knoten als Animation, '
        'Feuer aufbauen, Wasserfilter bauen, Kompass-Trainer und Erste '
        'Hilfe mit Takt für die Herzdruckmassage. Proben mit Abzeichen '
        'machen Üben zum Spiel, zum Beispiel „Wochenende ohne Strom“.',
    'Recipes for fire, Dutch oven and pantry. Knots as animations, '
        'building a fire, making a water filter, a compass trainer and first '
        'aid with a beat for chest compressions. Challenges with badges turn '
        'practice into a game, for example “A weekend without power”.',
  );

  // Gratis und Vollversion

  String get editionsTitle =>
      _t('Gratis und Vollversion', 'Free and full version');
  String get editionFree => _t('Gratis', 'Free');
  List<String> get freeFeatures => isEn
      ? const [
          'Pantry in the standard scenario',
          'Shopping list and PDF export',
          'Best-before reminders',
          'Sharing with your family by file',
        ]
      : const [
          'Vorratsraum im Normalfall',
          'Einkaufsliste und PDF-Export',
          'Erinnerungen an das Mindesthaltbarkeitsdatum',
          'Mit der Familie teilen per Datei',
        ];
  String editionFull(String price) =>
      _t('Vollversion, einmalig $price', 'Full version, one-time $price');

  String get proTermsShort => _t(
    'Einmalkauf, kein Abo, keine Werbung. Zusätzlich zu allem aus Gratis:',
    'One-time purchase, no subscription, no ads. On top of everything free:',
  );

  /// Preis, solange der Store keinen liefert (Web, Test, Ladefehler).
  String get fallbackPrice => _t('5,99 €', '€5.99');
  String get statusLabel => _t('Dein Stand', 'Your status');
  String get statusFree =>
      _t('Du nutzt die Gratisversion.', 'You are using the free version.');
  String get statusPurchased => _t(
    'Vollversion gekauft. Danke für deine Unterstützung!',
    'Full version purchased. Thanks for your support!',
  );
  String get statusTestUnlocked => _t(
    'Vollversion in dieser Testversion freigeschaltet. Im Store ist sie '
        'ein Einmalkauf.',
    'Full version unlocked in this test version. In the store it is a '
        'one-time purchase.',
  );
  String get showFullVersion => _t('Vollversion ansehen', 'See full version');

  // ---------------------------------------------------------------------
  // Einstellungen

  String get settingsTitle => _t('Einstellungen', 'Settings');
  String get settingsAppearance => _t('Darstellung', 'Appearance');
  String get themeTitle => _t('Farbschema', 'Color scheme');
  String get themeSystem => _t('System', 'System');
  String get themeLight => _t('Hell', 'Light');
  String get themeDark => _t('Dunkel', 'Dark');
  String get themeHint => _t(
    'Im Dunkelmodus werden die Raumbilder leicht abgedunkelt.',
    'In dark mode the room pictures are dimmed slightly.',
  );
  String get languageTitle => _t('Sprache', 'Language');
  String get languageSystem => _t('Wie Gerät', 'Like device');
  String get settingsHousehold =>
      _t('Haushalt und Land', 'Household and country');
  String householdSummary(String country, int people, int days) => _t(
    '$country · $people ${people == 1 ? 'Person' : 'Personen'} · '
        '${this.days(days)}',
    '$country · $people ${people == 1 ? 'person' : 'people'} · ${this.days(days)}',
  );
  String get settingsNotices => _t('Hinweise', 'Notifications');
  String get remindersOn => _t('An', 'On');
  String get remindersOff => _t('Aus', 'Off');
  String get hapticsTitle => _t('Vibration', 'Vibration');
  String get hapticsSubtitle => _t(
    'Bei Takt, Kompass, Erfolgen und Zeitschaltuhr',
    'For beat, compass, successes and timer',
  );
  String get celebrationsTitle => _t('Erfolgsmeldungen', 'Success messages');
  String get celebrationsSubtitle => _t(
    'Kurzer Hinweis, wenn ein Bereich voll ist',
    'Short message when an area is complete',
  );
  String get timerSoundTitle => _t('Ton der Zeitschaltuhr', 'Timer sound');
  String get timerSoundSubtitle => _t(
    'Signal beim Dutch Oven, wenn gedreht oder fertig',
    'Dutch oven signal when to turn or when done',
  );
  String get settingsPurchase => _t('Vollversion', 'Full version');
  String get settingsData => _t('Daten', 'Data');
  String get exportData =>
      _t('Daten sichern oder teilen', 'Back up or share data');
  String get exportDataSubtitle => _t(
    'Als .vorrat-Datei, auch für die Familie',
    'As a .vorrat file, also for your family',
  );
  String get resetApp => _t('App zurücksetzen', 'Reset app');
  String get resetAppSubtitle => _t(
    'Löscht Vorrat, Haushalt, eigene Artikel, Proben und Einstellungen',
    'Deletes supplies, household, own items, challenges and settings',
  );
  String get confirmResetTitle => _t('App zurücksetzen?', 'Reset app?');
  String get confirmResetText => _t(
    'Alle Angaben auf diesem Gerät werden gelöscht und die Einrichtung '
        'startet neu. Ein Kauf der Vollversion bleibt erhalten. Tipp: '
        'Vorher unter „Daten sichern oder teilen“ eine Datei speichern.',
    'Everything on this device is deleted and setup starts again. A '
        'purchase of the full version is kept. Tip: save a file first via '
        '“Back up or share data”.',
  );
  String get reset => _t('Zurücksetzen', 'Reset');

  // ---------------------------------------------------------------------
  // Türen, Küche, Draußen, Hausapotheke

  String get doorKitchen => _t('Küche', 'Kitchen');
  String get doorOutdoor => _t('Draußen', 'Outside');
  String doorLabel(String room) => _t('Tür: $room öffnen', 'Door: open $room');
  String doorLabelLocked(String room) => _t(
    'Tür: $room, Teil der Vollversion',
    'Door: $room, part of the full version',
  );
  String get menuKitchen => _t(
    'Küche: Kochen auf Vorrat',
    'Kitchen: '
        'cooking for your pantry',
  );
  String get menuOutdoor => _t(
    'Draußen: Feuerstelle, Holz, Grill',
    'Outside: fire pit, firewood, grill',
  );
  String get menuMedicine => _t(
    'Hausapotheke öffnen',
    'Open first aid '
        'cabinet',
  );

  String get kitchenTitle => _t('Küche', 'Kitchen');
  String get kitchenSafetyShort => _t(
    'Nur säurehaltiges Obst und Essig-Gemüse im Wasserbad einkochen. '
        'Bohnen, Fleisch und Pilze brauchen mehr. Mehr an der Tafel unter '
        '„Wissen“.',
    'Only can acidic fruit and vinegar pickles in a water bath. Beans, '
        'meat and mushrooms need more. See “Background” on the chalkboard.',
  );
  String get kitchenBarsIntro => _t(
    'Riegel machen schnell satt und lassen sich mitnehmen. Manche gelingen '
        'ganz ohne Strom, andere brauchen Pfanne oder Ofen.',
    'Bars fill you up quickly and travel well. Some need no power at all, '
        'others a skillet or an oven.',
  );
  String energy(CookingEnergy e) => switch (e) {
    CookingEnergy.none => _t('ohne Strom', 'no power'),
    CookingEnergy.stove => _t('Herd', 'stove'),
    CookingEnergy.oven => _t('Backofen', 'oven'),
    CookingEnergy.camping => _t('Campingkocher', 'camping stove'),
    CookingEnergy.fire => _t('offenes Feuer', 'open fire'),
  };
  String preserveMethod(PreserveMethod m) => switch (m) {
    PreserveMethod.waterBath => _t('Wasserbad', 'water bath'),
    PreserveMethod.ferment => _t(
      'fermentiert, ohne Hitze',
      'fermented, no heat',
    ),
    PreserveMethod.dry => _t('getrocknet', 'dried'),
  };
  String get sceneHint => _t(
    'Tippe im Bild auf einen Platz oder wähle unten einen Bereich.',
    'Tap a spot in the picture or pick an area below.',
  );
  String get kitchenNoPowerIntro => _t(
    'Wenn der Strom ausfällt, kocht der Campingkocher, und die Kochkiste '
        'spart dabei Gas. Manches gelingt ganz ohne Kochen. Alle Zutaten '
        'stammen aus einem normalen Vorrat.',
    'When the power goes out, the camping stove does the cooking, and a hay '
        'box saves gas. Some things need no cooking at all. All ingredients '
        'come from ordinary supplies.',
  );
  String get sceneListTitle =>
      _t('Alle Plätze als Liste', 'All spots as a list');
  String get sceneFullscreen =>
      _t('Bild im Vollbild', 'Picture in full screen');
  String sceneFullscreenClose(String title) =>
      _t('Vollbild schließen ($title)', 'Close full screen ($title)');
  String get outdoorRecipes => _t('Rezepte fürs Feuer', 'Recipes for the fire');
  String get outdoorMore => _t('Gut zu wissen', 'Good to know');
  String kcalPerPortion(double kcal, String portion) => _t(
    'ca. ${int_(kcal)} kcal je $portion',
    'about ${int_(kcal)} kcal '
        'per $portion',
  );
  String kcalTotal(double kcal, int portions, String portion) => _t(
    'Insgesamt ca. ${int_(kcal)} kcal, ergibt $portions × $portion',
    'About ${int_(kcal)} kcal in total, makes $portions × $portion',
  );
  String get kcalNote => _t(
    'Kalorien aus den Zutaten berechnet, gerundete Richtwerte.',
    'Calories calculated from the ingredients, rounded guide values.',
  );
  String waterBath(int celsius, int minutes) => _t(
    'Wasserbad $celsius °C, $minutes Min.',
    'Water bath $celsius °C, $minutes min',
  );
  String get recipeIngredients => _t('Zutaten', 'Ingredients');
  String get recipeSteps => _t('Zubereitung', 'Method');
  String get recipeKeeps => _t('Haltbarkeit', 'Storage');
  String get recipeHistory => _t('Ein Blick zurück', 'A look back');
  String get recipeNote => _t('Gut zu wissen', 'Good to know');
  String get recipeOwn => _t(
    'Eigenes Rezept der Vorratskammer, frei nach klassischer '
        'Hausmannskost.',
    'Vorratskammer’s own recipe, based on classic home cooking.',
  );

  String get outdoorTitle => _t('Draußen', 'Outside');
  String get outdoorEdit => _t('Im Vorrat', 'In your supplies');

  String get cabinetTitle => _t('Hausapotheke', 'First aid cabinet');
  String get cabinetOpen => _t('Schrank öffnen', 'Open cabinet');
  String get cabinetClose => _t('Schrank schließen', 'Close cabinet');
  String get cabinetHint => _t(
    'Tippe auf einen Gegenstand, um mehr zu erfahren.',
    'Tap an item to learn more.',
  );
  String get cabinetStock =>
      _t('Vorrat der Hausapotheke bearbeiten', 'Edit first aid supplies');
  String get cabinetWhat => _t('Wofür?', 'What for?');
  String get cabinetTip => _t('Worauf achten?', 'What to keep in mind?');
  String cabinetInStock(String name, bool have) => have
      ? _t('$name: im Vorrat eingetragen', '$name: in your supplies')
      : _t('$name: noch nicht im Vorrat', '$name: not in your supplies yet');

  // Auto und Wald
  String get carTitle => _t('Auto', 'Car');
  String get carSpot => _t('Auto', 'Car');
  String get carSpotSubtitle => _t(
    'Kanister, Starthilfe, Radio und Handy laden, Notfallbox. Von hier geht '
        'es in den Wald.',
    'Fuel cans, jump-starting, radio and phone charging, emergency box. From '
        'here you can drive into the forest.',
  );
  String get carDrive => _t('In den Wald fahren', 'Drive into the forest');
  String get carDriveSubtitle => _t(
    'Outdoor-Überleben: Zelt, Tarp, Feuer, Wasser',
    'Outdoor survival: tent, tarp, fire, water',
  );
  String get forestTitle => _t('Wald', 'Forest');
  String get forestBack => _t('Zurück zum Auto', 'Back to the car');
  // Brennholz-Rechner
  String get firewoodCalcTitle =>
      _t('Brennholz-Rechner', 'Firewood calculator');
  String get firewoodSpecies => _t('Holzart', 'Wood species');
  String get firewoodAmount => _t('Menge', 'Amount');
  String get firewoodLess => _t('Weniger Holz', 'Less wood');
  String get firewoodMore => _t('Mehr Holz', 'More wood');
  String woodUnit(WoodUnit u) => switch (u) {
    WoodUnit.stacked => _t('Raummeter (Ster)', 'Stacked m³ (stere)'),
    WoodUnit.loose => _t('Schüttraummeter', 'Loose m³'),
    WoodUnit.solid => _t('Festmeter', 'Solid m³'),
    WoodUnit.cord => _t('Cord (USA)', 'Cord'),
    WoodUnit.kilogram => _t('Kilogramm', 'Kilograms'),
  };
  String woodUnitShort(WoodUnit u) => switch (u) {
    WoodUnit.stacked => _t('rm', 'stacked m³'),
    WoodUnit.loose => _t('srm', 'loose m³'),
    WoodUnit.solid => _t('fm', 'solid m³'),
    WoodUnit.cord => _t('Cord', 'cord'),
    WoodUnit.kilogram => 'kg',
  };

  /// Einheit als Wort für Vorratsliste, Chargen und PDF.
  String woodUnitName(WoodUnit u, double n) => switch (u) {
    WoodUnit.stacked => _t('Raummeter', 'stacked m³'),
    WoodUnit.loose => _t('Schüttraummeter', 'loose m³'),
    WoodUnit.solid => _t('Festmeter', 'solid m³'),
    WoodUnit.cord => n == 1 ? 'cord' : 'cords',
    WoodUnit.kilogram => 'kg',
  };
  String get firewoodUnitPick =>
      _t('Einheit für Brennholz wählen', 'Choose the firewood unit');
  String unitPick(String item) =>
      _t('Einheit für $item wählen', 'Choose the unit for $item');
  String unitConverted(String amount) =>
      _t('Vorrat umgerechnet: $amount', 'Stock converted: $amount');
  String phoneCharges(double n) => _t(
    'reicht für ca. ${int_(n.floorToDouble())} '
        '${n.floor() == 1 ? 'Handy-Ladung' : 'Handy-Ladungen'}',
    'about ${int_(n.floorToDouble())} '
        '${n.floor() == 1 ? 'phone charge' : 'phone charges'}',
  );
  String generatorHours(double h) => _t(
    'reicht ca. ${int_(h.floorToDouble())} h im Aggregat',
    'about ${int_(h.floorToDouble())} h in a generator',
  );
  String firewoodConverted(String amount) =>
      _t('Vorrat umgerechnet: $amount', 'Stock converted: $amount');
  String firewoodReach(String species, double days) => days < 1
      ? _t(
          '$species · reicht weniger als 1 Tag im Kaminofen',
          '$species · lasts less than 1 day in a wood stove',
        )
      : _t(
          '$species · reicht ca. ${int_(days.floorToDouble())} '
              '${days.floor() == 1 ? 'Tag' : 'Tage'} im Kaminofen',
          '$species · lasts about ${int_(days.floorToDouble())} '
              '${days.floor() == 1 ? 'day' : 'days'} in a wood stove',
        );
  String get firewoodFromStock =>
      _t('Startwerte aus deinem Vorrat.', 'Starting values from your stock.');
  String get firewoodSaveStock =>
      _t('Als meinen Vorrat übernehmen', 'Use as my stock');
  String firewoodSaved(String amount) =>
      _t('Brennholz-Vorrat: $amount', 'Firewood stock: $amount');
  String firewoodMoisture(String value) => _t(
    'Holzfeuchte laut Messgerät: $value',
    'Moisture reading on the meter: $value',
  );
  String firewoodWaterContent(String value) => _t(
    'Das entspricht $value Wassergehalt (Anteil Wasser am Gesamtgewicht).',
    'That is $value water content (share of water in the total weight).',
  );
  String get firewoodDry => _t(
    'Trocken genug: brennt sauber und heizt gut.',
    'Dry enough: burns cleanly and heats well.',
  );
  String get firewoodAlmost => _t(
    'Noch erlaubt, aber besser noch einige Wochen trocknen lassen.',
    'Usable, but better let it dry a few more weeks.',
  );
  String get firewoodTooWet => _t(
    'Zu nass: In Deutschland ist Scheitholz ab 25 % Holzfeuchte im Ofen '
        'nicht erlaubt (1. BImSchV). Qualmt, verrußt den Schornstein und '
        'verschenkt Wärme.',
    'Too wet: it smokes, clogs the chimney with soot and wastes heat. '
        'Burn only wood below 20 % moisture.',
  );
  String get firewoodEnergy => _t('Energieinhalt', 'Energy content');
  String get firewoodOil => _t('Entspricht Heizöl', 'Heating oil equivalent');
  String firewoodOilValue(double liters) => imperial
      ? '${qty((liters / litersPerGallon).roundToDouble())} gal'
      : _t(
          '${int_((liters / 5).round() * 5.0)} Liter',
          '${int_((liters / 5).round() * 5.0)} liters',
        );
  String get firewoodWeight => _t('Gewicht', 'Weight');
  String weightKg(double kg) => imperial
      ? '${int_((kg * 2.20462 / 10).round() * 10.0)} lb'
      : '${int_(kg)} kg';
  String get firewoodPerKg =>
      _t('Heizwert je Kilogramm', 'Heat value per kilogram');
  String get firewoodStove => _t('Kaminofen', 'Wood stove');
  String firewoodDays(int hours) => _t(
    'Reicht bei $hours Stunden am Tag für',
    'Lasts at $hours hours a day for',
  );
  String firewoodDaysValue(double days) => days < 1
      ? _t('weniger als 1 Tag', 'less than 1 day')
      : _t(
          'ca. ${int_(days.floorToDouble())} ${days.floor() == 1 ? 'Tag' : 'Tage'}',
          'about ${int_(days.floorToDouble())} ${days.floor() == 1 ? 'day' : 'days'}',
        );
  String get firewoodNote => _t(
    'Richtwerte nach LWF Bayern (Merkblätter 12 und 20): 1 rm ≈ 0,7 fm, '
        '1 srm ≈ 0,47 fm, 1 Liter Heizöl ≈ 10 kWh, Ofen mit 75 % '
        'Wirkungsgrad unter Volllast. Echte Werte schwanken je nach '
        'Scheitlänge, Stapelung und Ofen.',
    'Guide values from LWF Bavaria (leaflets 12 and 20): 1 stacked m³ ≈ '
        '0.7 solid m³, 1 loose m³ ≈ 0.47 solid m³, 1 cord ≈ 3.6 stacked m³, '
        '1 liter of heating oil ≈ 10 kWh, stove at 75 % efficiency and full '
        'output. Real values vary with log length, stacking and stove.',
  );

  // Dutch Oven: Briketts-Rechner und Zeitschaltuhr
  String get dutchOvenTitle =>
      _t('Briketts-Rechner und Uhr', 'Briquette calculator and timer');
  String get dutchOvenSize => _t('Topfgröße', 'Pot size');
  String dutchOvenSizeLabel(int inch, int cm) =>
      _t('$inch Zoll · $cm cm', '$inch in · $cm cm');
  String get dutchOvenTemp => _t('Temperatur im Topf', 'Temperature inside');
  String celsiusLabel(int c) =>
      imperial ? '${(c * 9 / 5 + 32).round()} °F' : '$c °C';
  String get dutchOvenMode => _t('Garart', 'Cooking method');
  String heatMode(HeatMode m) => switch (m) {
    HeatMode.bake => _t('Backen', 'Baking'),
    HeatMode.roast => _t('Schmoren', 'Roasting'),
    HeatMode.stew => _t('Köcheln', 'Simmering'),
    HeatMode.fry => _t('Braten', 'Frying'),
  };
  String get dutchOvenCold =>
      _t('Kalt (unter 10 °C) oder windig', 'Cold (below 50 °F) or windy');
  String get dutchOvenLid => _t('Deckel', 'Lid');
  String get dutchOvenBottom => _t('Unten', 'Below');
  String briquetteCount(int n) => _t(
    '$n ${n == 1 ? 'Brikett' : 'Briketts'}',
    '$n ${n == 1 ? 'briquette' : 'briquettes'}',
  );
  String dutchOvenTotal(int n) =>
      _t('Zusammen $n Briketts', '$n briquettes in total');
  String get dutchOvenNote => _t(
    'Faustregel der Hersteller: doppelter Durchmesser in Zoll ergibt etwa '
        '180 °C, jedes Brikett mehr oder weniger rund 7 °C. Unten die '
        'Briketts im Ring unter dem Topfrand verteilen, nie in der Mitte '
        'häufen. Mit Holzglut: etwa eine faustgroße Glutschaufel je '
        'Brikett, aber alle 20 bis 30 Minuten nachlegen.',
    'Manufacturers’ rule of thumb: twice the diameter in inches gives about '
        '350 °F, and each briquette more or less changes it by about '
        '13 °F. Spread the bottom briquettes in a ring under the rim, never '
        'heaped in the middle. With wood coals: about one fist-sized shovel '
        'of coals per briquette, topped up every 20 to 30 minutes.',
  );
  String get timerTitle => _t('Zeitschaltuhr', 'Timer');
  String get timerMinutes => _t('Garzeit', 'Cooking time');
  String minutesLabel(int m) => _t('$m Min.', '$m min');
  String get timerStart => _t('Start', 'Start');
  String get timerPause => _t('Pause', 'Pause');
  String get timerResume => _t('Weiter', 'Resume');
  String get timerReset => _t('Zurücksetzen', 'Reset');
  String get timerKeepOpen => _t(
    'Die Uhr läuft, solange die App offen ist. Sie meldet sich mit Ton und '
        'Vibration.',
    'The timer runs while the app is open. It alerts you with a sound and '
        'vibration.',
  );
  String timerCue(TimerCue c) => switch (c) {
    TimerCue.turn => _t(
      'Drehen: Topf eine Vierteldrehung nach rechts, Deckel nach links',
      'Turn: pot a quarter turn clockwise, lid counterclockwise',
    ),
    TimerCue.refill => _t(
      'Frische Glut nachlegen, dann drehen',
      'Add fresh coals, then turn',
    ),
    TimerCue.done => _t(
      'Fertig? Mit dem Deckelheber nachschauen',
      'Done? Check with the lid lifter',
    ),
  };
  String timerNext(String what, String inTime) =>
      _t('Als Nächstes in $inTime: $what', 'Next in $inTime: $what');
  String get timerOk => _t('Erledigt', 'Done');
  String get outdoorVesselAll => _t('Alle', 'All');
  String vessel(Vessel v) => switch (v) {
    Vessel.dutchOven => _t('Dutch Oven', 'Dutch oven'),
    Vessel.kettle => _t('Kessel', 'Kettle'),
    Vessel.pan => _t('Pfanne und Stock', 'Pan and stick'),
  };
}
