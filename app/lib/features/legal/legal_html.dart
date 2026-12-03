/// Rechtstexte als eigenständige HTML-Seiten für die Website (GitHub
/// Pages). Die Store-Einträge brauchen eine öffentlich erreichbare
/// Datenschutzerklärung; so gibt es nur eine Quelle für App und Web.
///
/// Erzeugen: `dart run tool/make_legal_pages.dart` (schreibt nach `web/`).
/// Ein Test stellt sicher, dass die Dateien zum aktuellen Text passen.
library;

import 'legal_texts.dart';

/// Dateiname → Inhalt aller Rechtsseiten.
Map<String, String> legalPages() => {
  'datenschutz.html': _page(privacyPolicy(en: false), _Kind.privacy, en: false),
  'datenschutz-en.html': _page(
    privacyPolicy(en: true),
    _Kind.privacy,
    en: true,
  ),
  'impressum.html': _page(imprint(en: false), _Kind.imprint, en: false),
  'impressum-en.html': _page(imprint(en: true), _Kind.imprint, en: true),
};

enum _Kind { privacy, imprint }

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String _para(String p) => '<p>${_esc(p).replaceAll('\n', '<br>\n')}</p>';

String _page(LegalDocument doc, _Kind kind, {required bool en}) {
  final b = StringBuffer();
  final other = switch (kind) {
    _Kind.privacy => en ? 'impressum-en.html' : 'impressum.html',
    _Kind.imprint => en ? 'datenschutz-en.html' : 'datenschutz.html',
  };
  final otherLabel = switch (kind) {
    _Kind.privacy => en ? 'Legal notice' : 'Impressum',
    _Kind.imprint => en ? 'Privacy policy' : 'Datenschutzerklärung',
  };
  final base = kind == _Kind.privacy ? 'datenschutz' : 'impressum';
  final langLink = en ? '$base.html' : '$base-en.html';
  final langLabel = en ? 'Deutsch' : 'English';

  b.writeln('<!doctype html>');
  b.writeln('<html lang="${en ? 'en' : 'de'}">');
  b.writeln('<head>');
  b.writeln('<meta charset="utf-8">');
  b.writeln(
    '<meta name="viewport" content="width=device-width, initial-scale=1">',
  );
  b.writeln('<title>${_esc(doc.title)} – Vorratskammer</title>');
  b.writeln('<style>$_css</style>');
  b.writeln('</head>');
  b.writeln('<body>');
  b.writeln('<main>');
  b.writeln('<h1>${_esc(doc.title)}</h1>');
  b.writeln('<p class="stand">${_esc(doc.asOf)}</p>');
  for (final s in doc.sections) {
    b.writeln('<h2>${_esc(s.title)}</h2>');
    for (final p in s.paragraphs) {
      b.writeln(_para(p));
    }
    if (s.bullets.isNotEmpty) {
      b.writeln('<ul>');
      for (final x in s.bullets) {
        b.writeln('<li>${_esc(x)}</li>');
      }
      b.writeln('</ul>');
    }
    for (final p in s.trailing) {
      b.writeln(_para(p));
    }
  }
  b.writeln('<nav class="links">');
  b.writeln('<a href="./">${en ? 'Open the app' : 'Zur App'}</a>');
  b.writeln('<a href="$other">$otherLabel</a>');
  b.writeln(
    '<a href="$langLink" hreflang="${en ? 'de' : 'en'}">$langLabel</a>',
  );
  b.writeln('</nav>');
  b.writeln('</main>');
  b.writeln('</body>');
  b.writeln('</html>');
  return b.toString();
}

// Keine externen Schriften oder Skripte: Die Seite lädt nichts nach.
const _css =
    ':root{--bg:#f4f6ef;--card:#fff;--text:#1f2a1f;--accent:#3f5f3e;'
    '--muted:#5d6858}'
    '@media (prefers-color-scheme:dark){:root{--bg:#141813;--card:#1f241e;'
    '--text:#e6ebe2;--accent:#a9c9a6;--muted:#a3ad9e}}'
    '*{box-sizing:border-box}'
    'body{margin:0;padding:24px 16px 40px;background:var(--bg);'
    'color:var(--text);font-family:system-ui,-apple-system,"Segoe UI",'
    'Roboto,Arial,sans-serif;line-height:1.6}'
    'main{max-width:760px;margin:0 auto;background:var(--card);'
    'border-radius:16px;padding:24px}'
    'h1{font-size:clamp(24px,5vw,32px);margin:0 0 4px}'
    'h2{font-size:clamp(18px,4vw,21px);margin:28px 0 8px}'
    '.stand{color:var(--muted);font-size:14px;margin:0 0 16px}'
    'ul{padding-left:20px}a{color:var(--accent)}'
    '.links{margin-top:32px;display:flex;flex-wrap:wrap;gap:12px}'
    '.links a{padding:10px 18px;background:var(--accent);color:var(--card);'
    'border-radius:10px;text-decoration:none;font-weight:600}';
