import 'household.dart';

/// Sollmenge der Artikel, die mit der Haushaltsgröße wachsen: Eine Decke
/// reicht nicht für acht Leute, und zehn Rollen Toilettenpapier sind für
/// eine Person zu viel. Alles andere (Radio, Löscher, Erste-Hilfe-Set)
/// bleibt bei der festen Zahl aus dem Katalog; dafür liefert die Funktion
/// `null`.
int? householdTarget(String itemId, Household h) {
  final all = h.people < 1 ? 1 : h.people;
  // Babys tragen Windeln und keine FFP2-Maske.
  final big = h.adults + h.children < 1 ? 1 : h.adults + h.children;
  return switch (itemId) {
    'blankets' => all,
    'masks' => big * 3,
    // Etwa eine Rolle je Person in vier Tagen, für vier Personen und zehn
    // Tage also zehn Rollen.
    'toilet_paper' => _atLeast((big * h.targetDays / 4).ceil(), 2),
    'soap' => _atLeast((all / 2).ceil(), 2),
    'wet_wipes' => _atLeast(all, 2),
    'disposable_dishes' => (big / 2).ceil(),
    _ => null,
  };
}

int _atLeast(int value, int min) => value < min ? min : value;
