# App (Flutter)

Prototyp von „Vorratskammer – Notvorrat einfach planen“.

## Starten

```bash
cd app
flutter pub get
flutter run            # Gerät/Emulator
flutter run -d chrome  # im Browser
flutter test           # Unit- und Widget-Tests
```

Getestet mit Flutter 3.50.1 (Dart 3.14).

## Aufbau

| Ordner | Inhalt |
| --- | --- |
| `lib/domain/` | UI-freies Herz: Haushalt, Katalog, Chargen, Szenarien, Berechnung |
| `lib/data/` | Stammdaten aus `assets/`, lokale Speicherung, Open-Food-Facts-Client |
| `lib/state/` | Riverpod-Provider (Haushalt, Bestand, Szenario, Ergebnis) |
| `lib/features/` | Startseite, Raum, Liste, Detailkarte, Chargen, Haushalt, Lückenliste, PDF, eigene Artikel/Scanner, Pro-Hinweis |
| `assets/standards/de.json` | Behördenstandard DE mit Quelle, Stand und Prüfstatus |
| `assets/catalog/de.json` | Standardartikel mit Richtwerten pro Einheit |

## Stand

- Phase 1: lokale Speicherung, Onboarding, Chargen mit MHD/Lagerort, PDF-Export, Quellen-Seite
- Raum als gezeichneter Platzhalter; gerenderte Blender-Ebenen ersetzen ihn später über `RoomLayout`
- Phase 2a: Szenarien Trinkwasserausfall und Evakuierung, Abhak-Listen Notfallrucksack und Dokumentenmappe, eigene Artikel mit Barcode-Suche (Open Food Facts)
- Pro ist bis zur Store-Anbindung per Build-Flag freigeschaltet: `--dart-define=PRO_UNLOCKED=false` zeigt die Free-Version
- Kamera-Scan nur auf Android/iOS; im Browser wird die Nummer eingetippt
- Pro-Einmalkauf über `in_app_purchase`, Produkt-ID `pro`; Einrichtung in [docs/STORE.md](../docs/STORE.md)
- Phase 2b: lokale MHD-Erinnerungen (Menü → Erinnerungen), nur Android/iOS; Planung in `lib/domain/reminders/` ist reine Dart-Logik mit Tests
- Nur Deutschland

## Web-Build lokal testen

`flutter build web --no-web-resources-cdn` bündelt CanvasKit, damit der Build ohne Google-CDN läuft.
- Werte mit `"verified": false` in `de.json` sind Annahmen und werden in der App als ungeprüft gekennzeichnet
