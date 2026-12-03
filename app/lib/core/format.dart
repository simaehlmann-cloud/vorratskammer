/// Ganze Zahl mit Tausendertrennzeichen (1750 → „1.750“), aufgerundet.
String formatInt(double v, {String thousands = '.'}) {
  final s = v.ceil().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(thousands);
    b.write(s[i]);
  }
  return b.toString();
}

/// Menge ohne überflüssige Nachkommastellen, standardmäßig mit Komma.
String formatQty(double v, {String decimal = ','}) => v == v.roundToDouble()
    ? v.toInt().toString()
    : v.toStringAsFixed(1).replaceAll('.', decimal);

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

/// Liest eine Zahl mit Komma oder Punkt („1,5“, „1.5“). `null` bei Unsinn.
double? parseDecimal(String input) {
  final s = input.trim().replaceAll(' ', '').replaceAll(',', '.');
  if (s.isEmpty) return null;
  final v = double.tryParse(s);
  return v == null || v.isNaN || v.isInfinite ? null : v;
}
