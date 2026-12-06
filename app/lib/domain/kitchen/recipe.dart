import '../../l10n/bi.dart';

/// Wie sauer eine Zutat ist. Entscheidet, ob ein Rezept im Wasserbad
/// (bis 100 °C) sicher eingekocht werden kann: Sporen von Clostridium
/// botulinum überleben 100 °C und keimen nur in säurearmen Lebensmitteln
/// (pH über 4,6) aus.
enum Acidity {
  /// Obst, Zitronensaft, Essig: sauer genug fürs Wasserbad.
  acidic,

  /// Gemüse wie Gurken, Zwiebeln, Bohnen: allein zu wenig Säure.
  lowAcid,

  /// Zucker, Salz, Wasser, Getreide: spielt für die Säure keine Rolle.
  neutral,
}

/// Zutat mit Brennwert. Werte je 100 g (bei Flüssigkeiten je 100 ml),
/// gerundete Durchschnittswerte aus üblichen Nährwerttabellen.
enum Ingredient {
  pears(55, Acidity.acidic),
  apples(52, Acidity.acidic),
  plums(47, Acidity.acidic),
  lemonJuice(25, Acidity.acidic),
  vinegar(20, Acidity.acidic, acidifier: true),
  cucumbers(12, Acidity.lowAcid),
  onion(40, Acidity.lowAcid),
  sugar(400, Acidity.neutral),
  brownSugar(390, Acidity.neutral),
  honey(305, Acidity.neutral),
  water(0, Acidity.neutral),
  salt(0, Acidity.neutral),
  spices(0, Acidity.neutral),
  oats(370, Acidity.neutral),
  flour(340, Acidity.neutral),
  peanutButter(610, Acidity.neutral),
  sunflowerSeeds(580, Acidity.neutral),
  nuts(640, Acidity.neutral),
  dates(280, Acidity.neutral),
  raisins(300, Acidity.neutral),
  butter(740, Acidity.neutral),
  cabbage(25, Acidity.lowAcid),
  beets(43, Acidity.lowAcid),
  carrots(36, Acidity.lowAcid),
  potatoes(77, Acidity.lowAcid),
  redLentils(340, Acidity.lowAcid),
  kidneyBeans(100, Acidity.lowAcid),
  corn(80, Acidity.lowAcid),
  cannedTomatoes(20, Acidity.acidic),
  rice(350, Acidity.neutral),
  oil(880, Acidity.neutral),
  yeast(320, Acidity.neutral),
  milkPowder(360, Acidity.neutral),
  bakingPowder(100, Acidity.neutral),
  ryeFlour(320, Acidity.neutral),
  pasta(355, Acidity.neutral),
  splitPeas(340, Acidity.lowAcid),

  /// Rindfleisch im eigenen Saft aus Glas oder Dose.
  cannedBeef(180, Acidity.lowAcid);

  const Ingredient(this.kcalPer100, this.acidity, {this.acidifier = false});

  final double kcalPer100;
  final Acidity acidity;

  /// Säuert andere Zutaten an (Essig). Zitronensaft zählt nicht dazu: Er
  /// reicht bei Obst, macht aber Gemüse in üblichen Mengen nicht sauer genug.
  final bool acidifier;
}

/// Eine Zutatenzeile: Menge in Gramm (bzw. ml) für die Kalorienrechnung und
/// der angezeigte Text.
class RecipeLine {
  const RecipeLine(this.ingredient, this.grams, this.text);

  final Ingredient ingredient;
  final double grams;
  final Bi text;

  double get kcal => ingredient.kcalPer100 * grams / 100;
}

enum RecipeKind {
  /// Einkochen und Einlegen: Gläser für den Vorratsschrank.
  preserve,

  /// Riegel und Gebäck, die lange satt machen und sich gut lagern lassen.
  bar,

  /// Kochen aus dem Vorrat, mit wenig oder ganz ohne Strom (Campingkocher,
  /// Kochkiste).
  pantry,

  /// Kochen über offenem Feuer: Stockbrot, Dutch Oven, Feuertopf.
  campfire,
}

/// Wie ein Rezept aus [RecipeKind.preserve] haltbar macht.
enum PreserveMethod {
  /// Im Wasserbad einkochen (braucht [Recipe.canning] und genug Säure).
  waterBath,

  /// Milchsauer vergären mit Salz, ohne Erhitzen.
  ferment,

  /// Trocknen bzw. Dörren: Wasser entziehen, ohne Glas.
  dry,
}

/// Womit sich ein Rezept zubereiten lässt.
enum CookingEnergy {
  /// Ohne Strom, ohne Feuer.
  none,

  /// Elektro- oder Gasherd (bzw. Einkochautomat).
  stove,

  /// Backofen.
  oven,

  /// Campingkocher oder Gasgrill, auch bei Stromausfall (nur gut belüftet
  /// bzw. im Freien).
  camping,

  /// Offenes Feuer oder Glut im Freien (Feuerschale, Dreibein, Dutch Oven).
  fire,
}

/// Worin über dem Feuer gekocht wird. Ordnet die Feuer-Rezepte.
enum Vessel {
  /// Pfanne, Stock oder Rost.
  pan,

  /// Gusseisentopf mit Deckel für Glut oben und unten.
  dutchOven,

  /// Kessel oder Topf am Dreibein bzw. auf dem Rost.
  kettle,
}

/// Wie die Glut am Dutch Oven verteilt wird.
enum HeatMode {
  /// Backen: zwei Drittel auf den Deckel, ein Drittel darunter.
  bake,

  /// Schmoren und Braten im Ofen: halb oben, halb unten.
  roast,

  /// Köcheln und Eintopf: ein Viertel oben, drei Viertel unten.
  stew,

  /// Anbraten und Kochen ohne Deckel: alles unten.
  fry,
}

/// Hitze und Garzeit für den Briketts-Rechner im Rezept.
class DutchOvenHeat {
  const DutchOvenHeat({
    required this.celsius,
    required this.minutes,
    required this.mode,
  });

  final int celsius;
  final int minutes;
  final HeatMode mode;
}

class Recipe {
  const Recipe({
    required this.id,
    required this.kind,
    required this.title,
    required this.summary,
    required this.energy,
    required this.portions,
    required this.portionLabel,
    required this.lines,
    required this.steps,
    required this.keeps,
    this.history,
    this.note,
    this.canning,
    this.method = PreserveMethod.waterBath,
    this.vessel,
    this.dutchOven,
  });

  final String id;
  final RecipeKind kind;
  final Bi title;
  final Bi summary;
  final Set<CookingEnergy> energy;

  /// Anzahl Portionen (Gläser, Riegel, Stücke), auf die sich
  /// [kcalPerPortion] bezieht.
  final int portions;
  final Bi portionLabel;
  final List<RecipeLine> lines;
  final List<Bi> steps;

  /// Wie lange und wie es sich lagern lässt.
  final Bi keeps;

  /// Geschichtlicher Hintergrund.
  final Bi? history;

  /// Wichtiger Hinweis, z. B. Honig und Säuglinge.
  final Bi? note;

  /// Einkochzeit im Wasserbad. Nur für [RecipeKind.preserve].
  final Canning? canning;

  /// Verfahren für [RecipeKind.preserve]; bei anderen Arten ohne Bedeutung.
  final PreserveMethod method;

  /// Kochgeschirr für Rezepte über dem Feuer.
  final Vessel? vessel;

  /// Temperatur, Garzeit und Glutverteilung im Dutch Oven: öffnet den
  /// Briketts-Rechner mit Zeitschaltuhr direkt im Rezept.
  final DutchOvenHeat? dutchOven;

  double get kcalTotal => lines.fold(0.0, (sum, l) => sum + l.kcal);
  double get kcalPerPortion => kcalTotal / portions;

  /// Salz in Prozent des Gemüses, wichtig beim Fermentieren (sicher sind
  /// etwa 1,5 bis 2,5 %).
  double get saltPercentOfVegetables {
    final veg = lines
        .where((l) => l.ingredient.acidity == Acidity.lowAcid)
        .fold(0.0, (s, l) => s + l.grams);
    if (veg == 0) return 0;
    final salt = lines
        .where((l) => l.ingredient == Ingredient.salt)
        .fold(0.0, (s, l) => s + l.grams);
    return salt / veg * 100;
  }

  bool get worksWithoutPower =>
      energy.contains(CookingEnergy.none) ||
      energy.contains(CookingEnergy.camping) ||
      energy.contains(CookingEnergy.fire);

  /// Ist das Rezept sauer genug fürs Wasserbad? Säurearme Zutaten brauchen
  /// Essig in nennenswerter Menge (hier mindestens 30 % ihres Gewichts, wie
  /// bei klassischen Essiggurken mit Essig und Wasser 1 : 1).
  bool get acidEnoughForWaterBath {
    final lowAcid = lines
        .where((l) => l.ingredient.acidity == Acidity.lowAcid)
        .fold(0.0, (s, l) => s + l.grams);
    if (lowAcid == 0) return true;
    final acid = lines
        .where((l) => l.ingredient.acidifier)
        .fold(0.0, (s, l) => s + l.grams);
    return acid >= lowAcid * 0.3;
  }
}

/// Temperatur und Dauer im Wasserbad bzw. Einkochautomaten.
class Canning {
  const Canning({required this.celsius, required this.minutes});

  final int celsius;
  final int minutes;
}
