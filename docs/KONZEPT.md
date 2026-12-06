# App-Konzept & Spezifikation: „Vorratskammer – Notvorrat einfach planen“

*Visueller Krisenvorsorge- & Notvorratsplaner (DE / AT / CH / US)*

> Ursprüngliches Konzept von Simon. Anmerkungen aus dem Review sind als **Review:** markiert.

## 1. Leitidee & Zielgruppe

Die App macht staatlich empfohlene Krisenvorsorge (BBK in Deutschland, FEMA/Ready.gov in den USA, Zivilschutzverband in Österreich, BWL in der Schweiz) ohne Panikmache und trockene Tabellen zugänglich. Herzstück ist ein interaktiver, grafischer Vorratsraum, in dem Nutzer ihre Vorräte visuell anklicken, Mengen eintragen und sofort sehen, wie viele Tage ihr Haushalt im Ernstfall autark versorgt ist.

**Zielgruppe:** Familien, Singles, Haushalte mit Haustieren oder Babys, die pragmatisch und alltagstauglich vorsorgen wollen, ohne sich als klassische „Prepper“ zu sehen.

**Architektur-Prinzip:** Offline-First & 100 % Datenschutz. Keine Registrierung, keine Cloud-Pflicht, alle Daten bleiben lokal auf dem Gerät.

## 2. Kernfunktionen

### A. Haushaltsprofil & dynamische Bedarfsberechnung

- **Personen:** Erwachsene, Kinder (altersabhängige Kalorien-/Wasserschlüssel), Babys/Kleinkinder (aktiviert Fach für Säuglingsnahrung & Windeln)
- **Haustiere:** Hunde, Katzen, Kleintiere (Futter- und zusätzlicher Wasserbedarf)
- **Ernährungsform:** Standard, vegetarisch, vegan, glutenfrei/Allergien, Dauermedikamente
- **Zielzeitraum:** 3 Tage (Minimum), 10 Tage (BBK-Standard) oder 14+ Tage

**Review:** „Tage versorgt“ als Engpass (Minimum aus Wasser, Kalorien, Kochmöglichkeit, kritischen Items) berechnen und den Engpass anzeigen.

### B. Der interaktive Vorratsraum (Hauptansicht)

Illustrierter Raum (Themes: Kellerregal, Speisekammer, Küche, Wohnmobil) mit anklickbaren Objekten:

- **Wasserkisten & Kanister:** Liter/Gallonen; Live-Anzeige „Reicht für X von 10 Tagen (inkl. Kochen & Basishygiene)“
- **Lebensmittelregal:** Getreide/Nudeln/Reis, Konserven (Gemüse, Obst, Fleisch/Fisch/Hülsenfrüchte), Fette/Öle, Zucker/Salz/Gewürze, kalorienreiche Snacks
- **Energie & Licht:** Kerzen, Sturmstreichhölzer/Feuerzeuge, Taschenlampen, Batterien nach Typ, Powerbanks, Campingkocher + Gaskartuschen
- **Information & Kommunikation:** UKW-/Kurbelradio, lokale Notfallfrequenzen, Erinnerung zum Batterietest
- **Hausapotheke & Hygiene:** Erste-Hilfe-Set, Medikamente, Fieberthermometer, Desinfektion, Seife, Toilettenpapier, Müllbeutel
- **Dokumentenmappe:** Checkliste für Originale/Kopien (Ausweise, Urkunden, Versicherungen, Impfpass, Bargeldreserve)
- **Notfallrucksack (Grab-and-Go):** eigene Ansicht für das Fluchtgepäck

**Review:** Listenansicht als gleichwertige Alternative (Barrierefreiheit, schnelle Pflege).

### C. Detailkarten & Wissensdatenbank

Ist/Soll-Fortschrittsbalken, Hintergrundwissen (warum, Lagerung), Praxistipps (Wasserentkeimung, Campingkocher in Innenräumen, Batterielagerung).

**Review:** Sicherheitskritische Tipps eng an Behördentexte anlehnen und verlinken.

### D. „Lebender Vorrat“ & MHD-Management

- Farbcodierung: gelb (30 Tage vor MHD), rot (abgelaufen)
- Rotations-Erinnerung per lokaler Benachrichtigung
- Barcode-Scanner (Pro): Name, Kalorien, Menge automatisch

**Review:** MHD pro Charge statt pro Artikel; Open-Food-Facts-Lizenz (ODbL) beachten.

### E. Szenario-Filter („Was passiert bei …?“)

- **Standard:** vollständige Berechnung nach Behördenvorgabe
- **Stromausfall (Blackout):** Kochpflichtige Lebensmittel gelb/rot ohne Gaskocher + Brennstoff; Verzehrfertiges bleibt grün
- **Trinkwasserausfall:** Getränke, Wasservorräte, Einweggeschirr/Feuchttücher im Fokus
- **Evakuierung:** nur Notfallrucksack und Dokumentenmappe

**Review:** Blackout kostenlos anbieten (stärkster Einstiegsgrund in DACH).

### F. Analoges Backup: PDF-Export & Druck

- Bestandsliste inkl. Lagerort und MHD
- Einkaufs- & Lückenliste bis zum Zielzeitraum
- Notfall-Infoblatt: Kontakte, Radiofrequenzen, Verhaltensregeln

## 3. Internationalisierung (Länder-Engine)

Automatische Erkennung von Sprache/Region, manuelles Umschalten der Behördenstandards, Einheiten metrisch/imperial. Werte siehe [STANDARDS.md](STANDARDS.md). Infobox erklärt Unterschiede zwischen den Ländern.

**Review:** Standards als versionierte Daten (JSON) mit Quelle und Stand-Datum, nicht im Code.

## 4. Familien-Sync ohne Server

Export als komprimierter QR-Code oder kleine Datei (AirDrop / Messenger / E-Mail), Import auf dem anderen Gerät.

**Review:** QR-Code fasst nur ca. 2–3 KB → Datei-Export als Standard, QR für kleine Bestände; Zusammenführen pro Charge über ID + Zeitstempel.

## 5. Monetarisierung

**Kostenlos:** vollständiger Vorratsraum mit Standardartikeln, Haushalt bis 4 Personen, PDF-Export der Einkaufs- und Checkliste, werbefrei.

**Vollversion (Einmalkauf 5,99 €, Produkt-ID `pro`):** Küche, Draußen, Auto und Wald, Hausapotheke, alle Szenarien außer dem Normalfall, eigene Artikel und Barcode-Scanner. Gratis: Vorratsraum im Normalfall, Vorrat eintragen, Liste, „Was noch fehlt“, Erinnerungen, PDF-Export, Datei-Sync.

**Review:** Personenlimit durch Limit auf eigene Artikel/Lagerorte ersetzen; Blackout gratis; Preis 7,99–9,99 € mit Launch-Rabatt testen; Testphase und Familienfreigabe.
