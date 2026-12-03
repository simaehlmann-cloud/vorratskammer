// Schreibt Impressum und Datenschutzerklärung als HTML nach web/.
// Aufruf aus app/: dart run tool/make_legal_pages.dart
import 'dart:io';

import 'package:vorratskammer/features/legal/legal_html.dart';

void main() {
  for (final e in legalPages().entries) {
    File('web/${e.key}').writeAsStringSync(e.value);
    stdout.writeln('web/${e.key}');
  }
}
