# App (Flutter)

Prototyp Phase 0 von „Vorratskammer – Notvorrat einfach planen“.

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
| `lib/data/` | Laden der Stammdaten aus `assets/` |
| `lib/state/` | Riverpod-Provider (Haushalt, Bestand, Szenario, Ergebnis) |
| `lib/features/` | Startseite, Raum, Liste, Detailkarte, Haushalt, Lückenliste |
| `assets/standards/de.json` | Behördenstandard DE mit Quelle, Stand und Prüfstatus |
| `assets/catalog/de.json` | Standardartikel mit Richtwerten pro Einheit |

## Stand

- Phase 1: lokale Speicherung, Onboarding, Chargen mit MHD/Lagerort, PDF-Export, Quellen-Seite
- Raum als gezeichneter Platzhalter; gerenderte Blender-Ebenen ersetzen ihn später über `RoomLayout`
- Nur Szenarien Standard und Stromausfall; nur Deutschland

## Web-Build lokal testen

`flutter build web --no-web-resources-cdn` bündelt CanvasKit, damit der Build ohne Google-CDN läuft.
- Werte mit `"verified": false` in `de.json` sind Annahmen und werden in der App als ungeprüft gekennzeichnet
