# Store-Bilder und Vorschauvideos erzeugen

Alles läuft mit dem Web-Build, Playwright (Chromium) und ffmpeg. Texte: [docs/STORE-EINTRAG.md](../../../docs/STORE-EINTRAG.md).

## 1. Web-Builds

```bash
cd app
# Vollversion für Screenshots und Videos
flutter build web --release --no-web-resources-cdn --dart-define=PRO_UNLOCKED=true
cp -r build/web /tmp/builds/full
# Kaufblatt mit Preis wie im App Store (nur für den Prüfungs-Screenshot)
flutter build web --release --no-web-resources-cdn --dart-define-from-file=tool/store_preview_de.json
cp -r build/web /tmp/builds/kauf-de      # en analog mit store_preview_en.json
```

`STORE_PREVIEW_PRICE` (nur über `--dart-define-from-file`, weil `--dart-define` am Komma in „5,99 €“ trennt) ersetzt den echten Store durch `PreviewProStore`: Das Kaufblatt zeigt Preis, Kaufen und Wiederherstellen, kauft aber nichts. Nie für Store-Builds verwenden.

Server starten: `full` auf Port 8101, `kauf-de` auf 8102, `kauf-en` auf 8103 (`python3 -m http.server <port>` im jeweiligen Ordner).

## 2. Rohaufnahmen und Store-Bilder

```bash
cd app/tool/store
node shoot.js iphone de    # → raw/iphone-de/*.png (402×874 @3x = 1206×2622)
node shoot.js ipad de      # → raw/ipad-de/*.png (688×918 @3x; compose.js setzt sie in 2064×2752)
node compose.js iphone de out/iphone-de    # Überschrift + Rahmen, Texte in captions.json
```

- `state.js` legt den Beispielhaushalt fest (2 Erwachsene, 2 Kinder, 7 bzw. 8 von 10 Tagen).
- Das iPad nutzt bewusst die schmale Darstellung (688 pt breit): Die breite iPad-Ansicht lässt in den Szenen viel leere Fläche.
- Kaufblatt: `node kaufblatt.js http://localhost:8102/ de out/kaufblatt-de.png` (en: Port 8103).

## 3. Vorschauvideos

```bash
node video.js iphone de out/vorschau-iphone-de.mp4   # 886×1920
node video.js ipad de out/vorschau-ipad-de.mp4       # 1200×1600
```

Das Skript lädt einmal alle Szenen vor (sonst fehlen beim ersten Öffnen die Bilder), nimmt per CDP-Screencast auf, zeigt Tipps als Kreis und schneidet auf 29,5 s. Videos nacheinander erzeugen, nicht parallel, sonst wird der Ablauf langsamer und das Ende abgeschnitten. Für Apples Bitraten-Vorgabe danach mit `-b:v 10M -maxrate 12M` und Stereo-AAC 256 kbit/s, 48 kHz kodieren.
