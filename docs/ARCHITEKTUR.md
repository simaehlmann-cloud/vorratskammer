# Architektur (Vorschlag)

> Seit Phase 0 teilweise umgesetzt in `app/`. Hinweis: Ab Flutter 3.50 kommt Material als Paket `material_ui` (`import 'package:material_ui/material_ui.dart'`).

## Stack

| Baustein | Wahl | Begründung |
| --- | --- | --- |
| Framework | Flutter (Dart) | Eigene Render-Engine, ideal für den illustrierten Raum; eine Codebasis für iOS und Android |
| Raum | 2D-Ebenen (SVG/WebP) + Klickflächen, Animationen mit Rive | Leicht, schnell, barrierefrei beschriftbar; kein Echtzeit-3D |
| Assets | Blender-Szene (isometrisch) → gerenderte Ebenen | Themes aus einer Szene ableitbar |
| Speicherung | JSON-Dokument mit Schemaversion über shared_preferences (seit Phase 1) | Für einen Haushalt (< 500 Chargen) einfacher und robuster als SQL, läuft auf iOS/Android/Web, gleiches Format später für `.vorrat`-Export. Wechsel zu drift, falls Abfragen oder Datenmengen es nötig machen |
| Zustand | Riverpod | Berechnung als reine Funktionen |
| Barcode | mobile_scanner + Open Food Facts | Ergebnis wird als eigener Artikel lokal gespeichert (das ist der Cache); ein zweiter Scan findet ihn offline. Nur die EAN geht ins Netz, generischer User-Agent ohne Nutzerdaten, 8 s Timeout, Prüfziffer wird vorher geprüft |
| PDF | pdf + printing | Komplett offline |
| Sync | gzip-JSON als Datei, qr_flutter für kleine Bestände | Kein Server |
| Benachrichtigungen | flutter_local_notifications | Rein lokal |
| Kauf | in_app_purchase (oder RevenueCat) | Kein eigenes Backend |
| i18n | gen-l10n (ARB) | DE/EN, Einheiten getrennt von Sprache |

## Geplante Projektstruktur

```
vorratskammer/
├── app/                         # Flutter-App
│   ├── lib/
│   │   ├── core/                # Theme, Routing, Einheiten, Hilfsfunktionen
│   │   ├── domain/              # UI-freies Herz der App
│   │   │   ├── household/       # Haushaltsprofil, Personen, Haustiere
│   │   │   ├── inventory/       # Artikel, Chargen, Lagerorte, MHD
│   │   │   ├── standards/       # Laden der Länderstandards (JSON)
│   │   │   ├── calculation/     # Bedarf, Tage, Engpass, Lücken
│   │   │   └── scenarios/       # Standard, Blackout, Wasser, Evakuierung
│   │   ├── data/                # drift-Datenbank, Repositories, OFF-Client
│   │   ├── features/
│   │   │   ├── onboarding/
│   │   │   ├── room/            # Vorratsraum, Klickflächen, Themes
│   │   │   ├── list/            # Listenansicht
│   │   │   ├── detail_card/
│   │   │   ├── go_bag/          # Notfallrucksack
│   │   │   ├── documents/       # Dokumentenmappe
│   │   │   ├── export_pdf/
│   │   │   ├── sync/            # Datei/QR Import/Export
│   │   │   ├── scanner/         # Pro
│   │   │   └── settings/
│   │   └── l10n/
│   ├── assets/
│   │   ├── rooms/               # gerenderte Raum-Ebenen je Theme
│   │   └── standards/           # de.json, at.json, ch.json, us.json
│   └── test/
│       ├── domain/              # Unit-Tests der Berechnung
│       └── golden/              # Golden-Tests des Raums
├── design/
│   └── blender/                 # Quelldateien der Raum-Szene
└── docs/
```

## Datenmodell (Kern)

- **Household**: country, targetDays, members[], pets[], diet, medications[]
- **Member**: type (adult/child/baby), ageBand
- **Pet**: species, count
- **Item** (Artikelvorlage): id, category, name, unit, kcalPerUnit?, needsCooking, readyToEat, standardRef?
- **Batch** (Charge): id, itemId, quantity, bestBefore?, location, updatedAt, deleted
- **Standard** (aus JSON): version, source, asOf, waterPerPersonDay, kcalPerPersonDay, foodGroups[], specialItems[]

## Berechnung (Grundsatz)

```
Tage versorgt = min(
  Wasser-Tage,
  Kalorien-Tage (je Szenario nur verzehrbare Lebensmittel),
  Tage der kritischen Items (z. B. Medikamente)
)
Engpass = die Kategorie mit dem kleinsten Wert
```

Die Berechnung lebt in `domain/calculation` ohne Flutter-Abhängigkeit und ist vollständig durch Unit-Tests abgedeckt.

## Sync-Format

`.vorrat` = UTF-8-JSON (lesbar, typisch wenige KB) mit `format: "vorratskammer"` und `version` (aktuell 1). Inhalt: Haushalt, Chargen, eigene Artikel. Gerätebezogenes (Pro-Kauf, Erinnerungen, Onboarding) bleibt draußen. Code: `lib/data/sync/vorrat_file.dart`, Plattformzugriff (Teilen-Menü bzw. Download im Browser, Dateiauswahl) in `sync_io.dart`.

- **Zusammenführen:** pro Charge über `id`; gibt es sie auf beiden Geräten, gewinnt die jüngere `updatedAt`. Ohne Zeitstempel (Daten aus älteren Versionen) gewinnt die Datei, außer die lokale Charge ist datiert. Haushalt bleibt. Löschungen werden nicht übertragen (keine Löschmarken in v1); dafür gibt es „Ersetzen“.
- **Ersetzen:** Haushalt, Chargen und eigene Artikel komplett aus der Datei.
- Chargen zu unbekannten Artikeln werden verworfen; eigene Artikel können keine Katalog-IDs überschreiben.
- Neuere Dateiversionen werden mit Hinweis abgelehnt. QR-Code für kleine Bestände folgt später.

## Sprachen

Alle Texte stehen in `lib/l10n/strings.dart` (Klasse `S`), Deutsch und Englisch nebeneinander (`_t('…', '…')`). Kein Codegenerator: fehlende Texte findet der Compiler. Widgets lesen `ref.watch(stringsProvider)`. `S` formatiert auch Zahlen, Daten und Wassermengen (Liter bzw. Gallonen, wenn das Land USA ist). Katalognamen und Quellentexte haben englische Felder in den JSON-Dateien (`"en": {…}` je Artikel, `name_en`, `hint_en`). Die Sprache folgt dem Gerät (Deutsch für `de`, sonst Englisch); die Flagge in der AppBar setzt sie fest, gespeichert in `PersistedState.language`.
