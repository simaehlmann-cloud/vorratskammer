/// Kleinster Unterschied, der zählt. Kommazahlen wie 0,6 + 0,2 sind im
/// Rechner nie ganz exakt; ohne Toleranz fehlt sonst ein ganzer Tag.
const epsilon = 1e-6;

/// Ganze Tage, abgerundet. 13,9999999999 Tage sind 14 und nicht 13.
int wholeDays(double days) => (days + epsilon).floor();

/// Kalendertage von [from] bis [to], unabhängig von Uhrzeit und
/// Zeitumstellung (ein Tag im März hat nur 23 Stunden).
int calendarDaysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// [day] plus [days] Kalendertage um 0 Uhr Ortszeit.
DateTime addCalendarDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// Ganze Zahl mit Tausendertrennzeichen (1750 → „1.750“), aufgerundet.
String formatInt(double v, {String thousands = '.'}) {
  final s = (v - epsilon).ceil().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(thousands);
    b.write(s[i]);
  }
  return b.toString();
}

/// Menge mit höchstens zwei Nachkommastellen (ab 100 nur einer), ohne
/// überflüssige Nullen, standardmäßig mit Komma. Sehr kleine Reste stehen als „<0,01“ da, damit
/// ein vorhandener Vorrat nie wie „0“ aussieht.
String formatQty(double v, {String decimal = ','}) {
  if (v > epsilon && v < 0.005) return '<0${decimal}01';
  return _trimZeros(v.toStringAsFixed(v < 100 ? 2 : 1))
      .replaceAll('.', decimal);
}

/// Zahl in voller Genauigkeit für Eingabefelder: Was dort steht, wird beim
/// Speichern wieder gelesen und darf deshalb nicht gerundet sein.
String formatExact(double v, {String decimal = ','}) =>
    _trimZeros(v.toStringAsFixed(6)).replaceAll('.', decimal);

String _trimZeros(String s) =>
    s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;

/// Datum als TT.MM.JJJJ.
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.'
    '${d.month.toString().padLeft(2, '0')}.'
    '${d.year}';

/// Datum wie in den USA: MM/TT/JJJJ.
String formatDateUs(DateTime d) =>
    '${d.month.toString().padLeft(2, '0')}/'
    '${d.day.toString().padLeft(2, '0')}/'
    '${d.year}';

/// Datum als JJJJ-MM-TT, z. B. für sortierbare Dateinamen.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Liest eine Zahl mit Komma oder Punkt („1,5“, „1.5“, „1.234,5“). `null`
/// bei Unsinn. Mit [grouped] gilt „1.750“ als 1750 (für Kalorien, die die
/// App selbst mit Tausenderpunkt anzeigt).
double? parseDecimal(String input, {bool grouped = false}) {
  var s = input.trim().replaceAll(' ', '');
  final comma = s.lastIndexOf(','), dot = s.lastIndexOf('.');
  if (comma >= 0 && dot >= 0) {
    // Beide Zeichen: Das letzte trennt die Nachkommastellen.
    s = s.replaceAll(comma > dot ? '.' : ',', '');
  } else if (grouped && RegExp(r'^[1-9]\d{0,2}([.,]\d{3})+$').hasMatch(s)) {
    s = s.replaceAll(RegExp('[.,]'), '');
  }
  s = s.replaceAll(',', '.');
  if (s.isEmpty) return null;
  final v = double.tryParse(s);
  return v == null || v.isNaN || v.isInfinite ? null : v;
}

/// Zahl, Leerzeichen, Einheit: „500 g“, „20 × 20 cm“, „121 °C“.
final _numberUnit = RegExp(
  r'(?<=[\d½¼¾]) (?=(?:×|°C|°F|%|kcal|kWh|Wh|kg|mg|g|ml|l|cm|mm|km|m|Std\.|TL|EL|'
  r'tsp|tbsp|lb|oz|ft|in|gal|cups?|Liter|Litern|Minuten|Tage|Tagen|Meter|'
  r'minutes|days|liters?|gallons?|feet)(?![\wäöüß]))|(?<=×) (?=\d)',
);

/// Setzt zwischen Zahl und Einheit ein geschütztes Leerzeichen, damit die
/// Zeile dort nicht umbricht. Ergebnisse werden gemerkt, weil dieselben
/// Texte bei jedem Aufbau der Seite gebraucht werden.
String keepUnits(String text) =>
    _kept[text] ??= text.replaceAll(_numberUnit, '\u00A0');
final _kept = <String, String>{};
