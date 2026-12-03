# Roadmap

Grundsatz: erst Deutschland, ein Raum und eine belastbare Berechnung. Weitere Länder, Themes und Sync folgen, wenn echte Haushalte mit dem MVP zurechtkommen. Dauer pro Phase ist bewusst nicht geschätzt (Team und Zeitbudget offen).

## Phase 0 – Fundament  *(abgeschlossen)*

- [x] Repository, README, Konzept, Roadmap
- [x] Stack-Entscheidung: Flutter + Riverpod
- [x] Behördenwerte DE als versioniertes JSON mit Quelle und Prüfstatus (`app/assets/standards/de.json`)
- [ ] Offene Werte DE prüfen (kcal, Faktoren Kinder/Babys, Haustiere)
- [x] Stil des Raums festlegen (Blender, isometrisch, als Bild gerendert, siehe `docs/OPTIK.md`)
- [x] Klick-Prototyp des Raums in Flutter (gezeichneter Platzhalter), Listenansicht, Detailkarten
- [x] Engpass-Berechnung inkl. Szenario Stromausfall, mit Unit- und Widget-Tests
- [x] CI: Format, Analyse, Tests bei jedem Pull Request

**Freigabe → Phase 1:** ausdrückliches „Go“ von Simon.

## Phase 1 – MVP Deutschland  *(Pull Request offen)*

Umgesetzt:

- [x] Lokale Speicherung (Haushalt, Chargen, Onboarding-Status), robust gegen beschädigte Daten
- [x] Onboarding: Haushalt festlegen, sofort loslegen
- [x] Chargen mit Menge, MHD und Lagerort bearbeiten
- [x] PDF: Einkaufsliste zum Abhaken und Bestandsliste mit MHD/Lagerort
- [x] Seite „Quellen & Hinweise“ mit Haftungshinweis und ungeprüften Werten
- [x] Lückenliste je Artikel, Einheiten im Plural

Ursprünglicher Plan:

- Onboarding unter 60 Sekunden, Haushaltsprofil
- Ein Raum (Speisekammer) mit allen Kategorien als Klickflächen
- Listenansicht als gleichwertige Alternative (Barrierefreiheit)
- Chargen mit Menge, MHD, Lagerort; Ampel gelb/rot
- Engpass-Berechnung: „X von 10 Tagen – Engpass: Wasser“
- PDF: Lückenliste und Bestandsliste
- Haftungshinweis, Quellen mit Stand-Datum, Datenschutzerklärung
- Unit-Tests für die gesamte Berechnung

**Freigabe → Phase 2:** Test mit einigen echten Haushalten (TestFlight / interner Test), Berechnung und Bedienung verstanden.

## Phase 2 – Pro und Szenarien

Phase 2a (umgesetzt, PR „Phase 2a“):

- [x] Szenarien Trinkwasserausfall und Evakuierung (Pro); Raum blendet nicht betroffene Bereiche ab, Liste und Lückenliste filtern
- [x] Notfallrucksack (14 Punkte) und Dokumentenmappe (8 Punkte) als Abhak-Listen
- [x] Szenario-Artikel (Feuchttücher, Einweggeschirr nur bei Trinkwasserausfall)
- [x] Pro als austauschbare Schnittstelle (`proProvider`, Build-Flag `PRO_UNLOCKED`); Pro-Hinweis statt Kauf, bis der Store angebunden ist
- [x] Eigene Artikel und Abhak-Punkte (Pro), auch per Barcode: Kamera-Scan (Android/iOS) oder Nummer eintippen, Daten von Open Food Facts (ODbL), nur die Nummer verlässt das Gerät
Phase 2b:

- [x] Lokale MHD-Erinnerungen: 30 Tage vorher und am MHD-Tag um 9 Uhr, pro Tag gebündelt, dazu halbjährlicher Vorrats-Check (1. März / 1. September); standardmäßig aus, Erlaubnis erst beim Einschalten; höchstens 40 geplant (iOS-Grenze 64)
- [x] Einmalkauf Pro (Produkt-ID `pro`): Kaufen, Wiederherstellen, ausstehende Zahlungen, offline gültig. Einrichtung der Produkte: [STORE.md](STORE.md)

Ursprünglicher Plan:

- Szenario Blackout (kostenlos), Trinkwasserausfall und Evakuierung (Pro)
- Notfallrucksack und Dokumentenmappe
- Barcode-Scan über Open Food Facts mit lokalem Cache (Pro)
- Lokale Erinnerungen (MHD, Batterietest)
- Einmalkauf Pro, Testphase
- Launch im deutschen App Store und Play Store

**Freigabe → Phase 3:** Launch DE erfolgt, erste Bewertungen ausgewertet.

## Phase 3 – International und Komfort

- [x] Länder AT und CH (Behördenwerte mit Quelle, Auswahl im Haushalt/Onboarding)
- [x] USA: Ready.gov-Werte (1 Gallone/Tag, 3 Tage); Englisch und imperiale Einheiten folgen

- [x] Ausrüstung erweitert: Kochstelle als Set (Campingkocher, Spirituskocher, Gasgrill), Ergänzungen ohne Zielwirkung (Aggregat, Powerstation, Kraftstoff, CO-Melder, Funk, Wasserfilter), Hinweise mit Herkunft behördlich/Community
- [x] Englische Oberfläche (Flagge oben rechts, Gerätesprache als Standard), Katalog und Quellen übersetzt
- [x] Gallonen für die USA (Wassermengen; Artikelnamen wie „Wasser 1,5 l“ bleiben metrisch)
- [x] Familien-Sync per Datei (`.vorrat`): Teilen, Zusammenführen oder Ersetzen
- QR-Code für kleine Bestände
- Weitere Raum-Themes (Keller, Küche, Wohnmobil)
- Home-Screen-Widget, Familien-Notfallplan, Notfall-Infoblatt

## Ideen-Backlog

Einkaufsmodus, Rezepte ohne Strom, Lagerort-Fotos, Pakete für Haustiere/Baby/Pflege, saisonale Erinnerungen, weitere Länder (NL, Nordics).
