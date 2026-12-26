import '../core/format.dart';
import 'strings.dart';

/// Ein Text in Deutsch und Englisch, für längere Inhalte (Rezepte,
/// Ratgeber), die nicht in `S` stehen sollen. Beide Sprachen sind Pflicht,
/// damit der Compiler keine fehlende Übersetzung durchlässt.
class Bi {
  const Bi(this.de, this.en);

  final String de;
  final String en;

  /// Text in der gewählten Sprache. Zahl und Einheit bleiben beim
  /// Zeilenumbruch zusammen.
  String of(S s) => keepUnits(s.isEn ? en : de);
}
