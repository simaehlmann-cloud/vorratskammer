import '../../l10n/bi.dart';

/// Ein Abschnitt Ratgebertext mit Überschrift und Absätzen.
class GuideSection {
  const GuideSection({
    required this.id,
    required this.title,
    required this.paragraphs,
    this.source,
  });

  final String id;
  final Bi title;
  final List<Bi> paragraphs;

  /// Quelle, auf die sich die Angaben stützen.
  final Bi? source;
}

/// Einleitung der Küche: warum Kochen auf Vorrat, kurz und ohne Panik.
const kitchenIntro = Bi(
  'Vorrat muss nicht aus Dosen vom Discounter bestehen. Vieles lässt sich '
      'selbst haltbar machen, so wie es unsere Großeltern mit der Ernte aus '
      'dem Garten getan haben. Das spart Geld, schmeckt und füllt das Regal '
      'ganz nebenbei. Eingekocht wird im Alltag, wenn Strom da ist. Für den '
      'Stromausfall gibt es Riegel, die ganz ohne Herd gelingen.',
  'Supplies don’t have to come from cans. You can preserve a lot yourself, '
      'just as our grandparents did with the harvest from the garden. It '
      'saves money, tastes good and fills the shelf along the way. Canning '
      'happens on normal days when there is power. For a power outage there '
      'are bars you can make without any stove.',
);

const kitchenHistory = GuideSection(
  id: 'history',
  title: Bi('Wie das Einkochen ins Glas kam', 'How canning got into jars'),
  paragraphs: [
    Bi(
      'Um 1800 suchte Frankreich nach einem Weg, Armee und Flotte mit '
          'haltbarem Essen zu versorgen. Der Pariser Koch Nicolas Appert '
          'fand ihn: Er füllte Lebensmittel in Flaschen, verschloss sie '
          'luftdicht und erhitzte sie im Wasserbad. 1810 veröffentlichte er '
          'sein Verfahren. Warum es funktioniert, erklärte erst Jahrzehnte '
          'später Louis Pasteur: Die Hitze tötet Keime ab, und der '
          'Verschluss lässt keine neuen hinein.',
      'Around 1800, France was looking for a way to supply its army and '
          'navy with food that would keep. The Paris cook Nicolas Appert '
          'found it: he filled food into bottles, sealed them airtight and '
          'heated them in a water bath. He published his method in 1810. Why '
          'it worked was only explained decades later by Louis Pasteur: the '
          'heat kills germs and the seal keeps new ones out.',
    ),
    Bi(
      'In Deutschland ließ sich der Chemiker Rudolf Rempel 1892 Gläser mit '
          'Gummiring und Deckel patentieren. Der Kaufmann Johann Weck '
          'erwarb das Patent und gründete 1900 mit Georg van Eyck die Firma '
          'J. Weck & Co. Die Gläser wurden so bekannt, dass „einwecken“ zum '
          'Alltagswort wurde. In den USA hatte John Landis Mason schon 1858 '
          'sein Schraubglas patentieren lassen.',
      'In Germany, the chemist Rudolf Rempel patented jars with a rubber '
          'ring and lid in 1892. The businessman Johann Weck bought the '
          'patent and in 1900 founded the company J. Weck & Co. with Georg '
          'van Eyck. The jars became so well known that “einwecken” became '
          'the everyday German word for canning. In the US, John Landis Mason '
          'had already patented his screw-top jar in 1858.',
    ),
    Bi(
      'Für die Generation unserer Großeltern war das Einkochen kein Hobby, '
          'sondern Vorsorge: In Krieg und Nachkriegszeit war Essen knapp, '
          'Kühlschränke gab es kaum. Was der Garten im Sommer hergab, kam in '
          'Gläser und musste bis zur nächsten Ernte reichen.',
      'For our grandparents’ generation, canning was not a hobby but a way '
          'to be prepared: during the war and the years after, food was '
          'scarce and hardly anyone had a fridge. Whatever the garden '
          'produced in summer went into jars and had to last until the next '
          'harvest.',
    ),
  ],
  source: Bi(
    'Quellen: Weck (Firmengeschichte), allgemeine Lexika.',
    'Sources: Weck (company history), general encyclopedias.',
  ),
);

/// Lebensmittelsicherheit beim Einkochen. Fachlich gestützt auf die
/// Verbraucherinformationen des Bundesinstituts für Risikobewertung (BfR).
/// Vor Release redaktionell prüfen.
const kitchenSafety = GuideSection(
  id: 'safety',
  title: Bi(
    'Sicher einkochen: das Wichtigste zu Botulismus',
    'Safe canning: what to know about botulism',
  ),
  paragraphs: [
    Bi(
      'Botulismus ist selten, aber gefährlich. Auslöser ist das Gift des '
          'Bakteriums Clostridium botulinum. Seine Sporen kommen überall im '
          'Erdboden vor und überstehen Kochen bei 100 °C. Im luftdicht '
          'verschlossenen Glas können sie auskeimen und Gift bilden, wenn das '
          'Lebensmittel wenig Säure enthält.',
      'Botulism is rare but dangerous. It is caused by a toxin from the '
          'bacterium Clostridium botulinum. Its spores are found everywhere '
          'in soil and survive boiling at 100 °C (212 °F). In a sealed jar '
          'they can germinate and form toxin if the food is low in acid.',
    ),
    Bi(
      'Sauer genug fürs Wasserbad sind die meisten Obstsorten, Mus und '
          'Kompott sowie Gemüse, das in ausreichend Essig eingelegt wird. '
          'Deshalb stehen hier nur solche Rezepte.',
      'Most fruits, fruit sauces and compotes are acidic enough for a water '
          'bath, as are vegetables pickled in enough vinegar. That is why '
          'only such recipes are listed here.',
    ),
    Bi(
      'Säurearm und damit riskant sind Bohnen, Erbsen, Mais, Pilze, die '
          'meisten anderen Gemüse sowie Fleisch und Fisch. Im Haushaltstopf '
          'werden höchstens 100 °C erreicht. Das BfR empfiehlt für sie, '
          'unter Druck bei 121 °C einzukochen oder, wenn das nicht geht, '
          'zweimal im Abstand von ein bis zwei Tagen auf 100 °C zu erhitzen. '
          'Wer unsicher ist, friert solche Lebensmittel lieber ein.',
      'Beans, peas, corn, mushrooms, most other vegetables, meat and fish '
          'are low in acid and therefore risky. A household pot reaches '
          '100 °C (212 °F) at most. The US health agency CDC names pressure '
          'canning as the only recommended method for these foods. The German '
          'Federal Institute for Risk Assessment (BfR) recommends 121 °C '
          '(250 °F) under pressure too, and heating to 100 °C twice, one to '
          'two days apart, only if that is not possible. If in doubt, freeze '
          'them instead.',
    ),
    Bi(
      'Das Gift sieht, riecht und schmeckt man nicht. Gläser mit gelöstem '
          'oder gewölbtem Deckel, aufsteigenden Bläschen, Schaum oder '
          'Trübung deshalb nicht probieren, sondern entsorgen. Selbst '
          'eingekochtes säurearmes Gemüse vor dem Essen 10 Minuten '
          'sprudelnd kochen: Das zerstört das Gift.',
      'You can’t see, smell or taste the toxin. So don’t taste jars with a '
          'loose or bulging lid, rising bubbles, foam or cloudiness; throw '
          'them away. Boil home-canned low-acid foods for 10 minutes before '
          'eating (add 1 minute per 1,000 ft of altitude): this destroys the '
          'toxin.',
    ),
    Bi(
      'Kräuter, Knoblauch oder Gemüse in Öl sind keine Methode zum '
          'Haltbarmachen: Unter Öl fehlt Sauerstoff, und genau das mögen die '
          'Sporen. Solche Öle frisch zubereiten, kühl lagern und rasch '
          'verbrauchen. Honig nicht an Babys unter einem Jahr geben.',
      'Herbs, garlic or vegetables in oil are not a way of preserving food: '
          'oil keeps oxygen out, which is exactly what the spores like. Make '
          'such oils fresh, keep them cool and use them up quickly. Don’t give '
          'honey to babies under one year old.',
    ),
    Bi(
      'Doppelbilder, hängende Augenlider, Probleme beim Schlucken oder '
          'Sprechen nach dem Essen von Eingekochtem: sofort den Notruf 112 '
          'wählen (USA: 911).',
      'Double vision, drooping eyelids, or trouble swallowing or speaking '
          'after eating home-canned food: call emergency services right away '
          '(112, in the US 911).',
    ),
  ],
  source: Bi(
    'Quelle: Bundesinstitut für Risikobewertung (BfR), „Selten, aber '
        'vermeidbar: Fragen und Antworten zum Botulismus“ und „Haltbarmachen '
        '– selbstgemacht“.',
    'Source: German Federal Institute for Risk Assessment (BfR), “Rare but '
        'avoidable: questions and answers about botulism” and “DIY '
        'preservation”; CDC, “Home-Canned Foods”.',
  ),
);

/// Kurz erklärt: wie Einkochen im Wasserbad funktioniert.
const kitchenBasics = GuideSection(
  id: 'basics',
  title: Bi('So funktioniert Einkochen', 'How canning works'),
  paragraphs: [
    Bi(
      'Beim Einkochen kommt das Lebensmittel in saubere Gläser, die im '
          'Wasserbad erhitzt werden. Die Hitze tötet Hefen, Schimmel und die '
          'meisten Bakterien. Beim Abkühlen zieht sich die Luft im Glas '
          'zusammen, es entsteht ein Unterdruck, und der Deckel saugt sich '
          'fest. So kommen keine neuen Keime hinein.',
      'For canning, food goes into clean jars that are heated in a water '
          'bath. The heat kills yeasts, molds and most bacteria. As the jar '
          'cools, the air inside contracts, creating a vacuum that pulls the '
          'lid tight. That keeps new germs out.',
    ),
    Bi(
      'Dafür braucht es einen großen Topf mit Gitter oder Tuch am Boden, '
          'ein Thermometer und Gläser mit Gummiring und Klammern (oder '
          'Schraubgläser mit intakter Dichtung). Ein Einkochautomat hält die '
          'Temperatur von selbst.',
      'You need a large pot with a rack or cloth on the bottom, a '
          'thermometer and jars with rubber rings and clips (or screw-top '
          'jars with an intact seal). An automatic canner holds the '
          'temperature by itself.',
    ),
    Bi(
      'Gläser mit Inhalt und Datum beschriften, kühl und dunkel lagern und '
          'wie den übrigen Vorrat der Reihe nach aufbrauchen.',
      'Label jars with the contents and date, store them cool and dark, and '
          'use them up in order like the rest of your supplies.',
    ),
  ],
);

const kitchenFerment = GuideSection(
  id: 'ferment',
  title: Bi('Fermentieren und Dörren', 'Fermenting and drying'),
  paragraphs: [
    Bi(
      'Beim Fermentieren wandeln Milchsäurebakterien den Zucker im Gemüse in '
          'Säure um. Die Säure und das Salz (etwa 2 % vom Gemüse) halten '
          'Fäulniskeime fern, ganz ohne Hitze. Wichtig: Das Gemüse muss immer '
          'unter der Lake bleiben.',
      'In fermentation, lactic acid bacteria turn the sugar in vegetables '
          'into acid. The acid and the salt (about 2 % of the vegetables) '
          'keep spoilage germs away, with no heat at all. Important: the '
          'vegetables must always stay under the brine.',
    ),
    Bi(
      'Beim Dörren wird dem Obst oder Gemüse so viel Wasser entzogen, dass '
          'Keime nicht mehr wachsen können. Trockenobst ist leicht, braucht '
          'wenig Platz und lässt sich gut mitnehmen. Es muss vollständig '
          'trocken und luftdicht verpackt sein.',
      'Drying removes so much water from fruit or vegetables that germs can '
          'no longer grow. Dried fruit is light, takes little space and '
          'travels well. It must be completely dry and packed airtight.',
    ),
  ],
);

/// Phasin (Lektin) in rohen Bohnen: BfR „Krank durch Lektine in
/// Pflanzenkost“ (mindestens 5 Stunden einweichen, Wasser weggießen), FDA
/// (30 Minuten sprudelnd kochen). Die Kochkiste allein wird nicht heiß genug.
const driedBeansNote = Bi(
  'Getrocknete Bohnen sind roh giftig. Mindestens fünf Stunden einweichen, '
      'das Wasser weggießen und in frischem Wasser 30 Minuten sprudelnd '
      'kochen. Erst danach dürfen sie in der Kochkiste fertig garen, denn '
      'dort wird es dafür nicht heiß genug. Bohnen aus der Dose sind schon '
      'gegart.',
  'Dried beans are toxic when raw. Soak them for at least five hours, pour '
      'the water away and boil them hard in fresh water for 30 minutes. Only '
      'then may they finish in the hay box, which does not get hot enough '
      'on its own. Canned beans are already cooked.',
);

const kitchenNoPower = GuideSection(
  id: 'no_power',
  title: Bi('Energie sparen beim Kochen', 'Saving energy when cooking'),
  paragraphs: [
    Bi(
      'Bei Stromausfall ist jede Kartusche wertvoll. Immer mit Deckel '
          'kochen, nur so viel Wasser wie nötig, Hülsenfrüchte über Nacht '
          'einweichen, und schnell garende Zutaten wählen: rote Linsen, '
          'Couscous, Haferflocken, dünne Nudeln.',
      'In a power outage, every gas canister counts. Always cook with a '
          'lid, use only as much water as needed, soak pulses overnight and '
          'choose quick-cooking foods: red lentils, couscous, oats, thin '
          'pasta.',
    ),
    Bi(
      'Die Kochkiste spart am meisten: Kurz aufkochen, dann den Topf dick '
          'eingepackt in einer Kiste mit Decken fertig garen lassen. Das '
          'klappt mit Reis, Kartoffeln, Eintopf und Haferbrei.',
      'A hay box saves the most: bring to a boil briefly, then let the pot '
          'finish cooking wrapped thickly in a box with blankets. It works '
          'with rice, potatoes, stews and porridge.',
    ),
    driedBeansNote,
    Bi(
      'Campingkocher drinnen nur, wenn der Hersteller es erlaubt, mit '
          'offenem Fenster und nie unbeaufsichtigt. Grills, Holzkohle und '
          'Aggregate gehören immer nach draußen. Ein Kohlenmonoxid-Melder '
          'warnt, bevor es gefährlich wird.',
      'Use a camping stove indoors only if the maker allows it, with a '
          'window open and never unattended. Grills, charcoal and generators '
          'always belong outside. A carbon monoxide alarm warns you before it '
          'gets dangerous.',
    ),
  ],
);
