import '../../l10n/strings.dart';
import '../inventory/catalog.dart';
import 'gaps.dart';

/// Schlüssel einer Lücke, damit das Abhaken über Neuberechnungen hinweg
/// am selben Eintrag bleibt.
String gapKey(Gap g) => g.itemId ?? '${g.category.name}:${g.title}';

/// Lücken nach Bereich gruppiert, in der Reihenfolge der Kategorien.
Map<Category, List<Gap>> gapsByCategory(List<Gap> gaps) => {
  for (final c in Category.values)
    if (gaps.any((g) => g.category == c))
      c: [
        for (final g in gaps)
          if (g.category == c) g,
      ],
};

/// Einkaufsliste als Klartext zum Teilen (Messenger, Notizen). Abgehakte
/// Einträge ([checked], Schlüssel aus [gapKey]) stehen als erledigt drin.
String shoppingListText({
  required List<Gap> gaps,
  required S s,
  required int targetDays,
  Set<String> checked = const {},
}) {
  final b = StringBuffer()..writeln(s.shoppingTextHeader(targetDays));
  for (final MapEntry(key: c, value: list) in gapsByCategory(gaps).entries) {
    b
      ..writeln()
      ..writeln(s.category(c));
    for (final g in list) {
      final box = checked.contains(gapKey(g)) ? '☑' : '☐';
      b.writeln('$box ${g.title} – ${g.hint}');
    }
  }
  b
    ..writeln()
    ..write(s.shoppingTextFooter);
  return b.toString();
}
