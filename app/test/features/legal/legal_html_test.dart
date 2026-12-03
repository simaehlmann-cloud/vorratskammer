import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vorratskammer/features/legal/legal_html.dart';
import 'package:vorratskammer/features/legal/legal_texts.dart';

void main() {
  final pages = legalPages();

  test('Webseiten in web/ entsprechen dem aktuellen Text', () {
    for (final e in pages.entries) {
      final f = File('web/${e.key}');
      expect(f.existsSync(), isTrue, reason: '${e.key} fehlt');
      expect(
        f.readAsStringSync(),
        e.value,
        reason:
            '${e.key} veraltet: dart run tool/make_legal_pages.dart ausführen',
      );
    }
  });

  test('Seiten laden nichts von fremden Servern', () {
    for (final html in pages.values) {
      expect(html, isNot(contains('<script')));
      expect(html, isNot(contains('<link')));
      expect(html, isNot(contains('src=')));
      expect(RegExp(r'''href="https?://''').hasMatch(html), isFalse);
    }
  });

  test('Text ist maskiert und Anbieter steht drin', () {
    for (final html in pages.values) {
      expect(html, contains(ProviderInfo.street));
      expect(html, isNot(contains(' & ')));
    }
    expect(pages['impressum.html'], contains('Quellen &amp; Hinweise'));
    expect(pages['datenschutz.html'], contains('<html lang="de">'));
    expect(pages['datenschutz-en.html'], contains('<html lang="en">'));
  });

  test('alle Querverweise zeigen auf vorhandene Seiten', () {
    final links = RegExp(r'href="([^"]+\.html)"');
    for (final html in pages.values) {
      for (final m in links.allMatches(html)) {
        expect(pages.keys, contains(m.group(1)));
      }
    }
  });
}
