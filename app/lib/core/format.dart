/// Ganze Zahl mit deutschem Tausenderpunkt (1750 → „1.750“), aufgerundet.
String formatInt(double v) {
  final s = v.ceil().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}
