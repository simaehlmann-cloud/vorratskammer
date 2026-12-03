# Vorratskammer – Notvorrat einfach planen

**Visueller Krisenvorsorge- und Notvorratsplaner für DE / AT / CH / US**

Die App macht die staatlichen Empfehlungen zur Krisenvorsorge (BBK, Zivilschutzverband AT, BWL CH, FEMA/Ready.gov) ohne Panikmache zugänglich. Herzstück ist ein illustrierter, anklickbarer Vorratsraum: Nutzer tragen ihre Vorräte ein und sehen sofort, **wie viele Tage ihr Haushalt im Ernstfall versorgt ist** und was dabei der Engpass ist.

> Status: **Phase 2a.** Klickbarer Prototyp in [`app/`](app/README.md): Vorratsraum, Liste, Engpass-Berechnung, Chargen mit MHD, PDF-Export, alle vier Szenarien, Notfallrucksack und Dokumentenmappe, eigene Artikel per Barcode. Jede Phase kommt als eigener Pull Request.

**Web-Vorschau:** https://simaehlmann-cloud.github.io/vorratskammer/ (Stand von `main`, Pro freigeschaltet, Daten bleiben im Browser).

<p>
  <img src="docs/screenshots/03-demo.png" width="240" alt="Vorratsraum mit Beispielvorrat">
  <img src="docs/screenshots/04-stromausfall.png" width="240" alt="Szenario Stromausfall">
  <img src="docs/screenshots/05-detail-lebensmittel.png" width="240" alt="Detailkarte Lebensmittel">
</p>

## Grundprinzipien

- **Offline-First und Privacy-First:** keine Registrierung, keine Cloud-Pflicht, alle Daten bleiben auf dem Gerät.
- **Ohne Panik:** sachlicher Ton für Familien, Singles, Haushalte mit Kindern oder Haustieren.
- **Fair:** werbefrei, Pro-Version als Einmalkauf statt Abo.
- **Nachvollziehbar:** jede Empfehlung mit Quelle und Stand-Datum, klar als Richtwert gekennzeichnet.

## Kernfunktionen (Überblick)

| Bereich | Inhalt |
| --- | --- |
| Haushaltsprofil | Erwachsene, Kinder, Babys, Haustiere, Ernährungsform, Medikamente, Zielzeitraum (3 / 10 / 14+ Tage) |
| Vorratsraum | Illustrierter Raum mit Bereichen: Wasser, Lebensmittel, Energie & Licht, Information, Hausapotheke & Hygiene, Dokumente, Notfallrucksack |
| Detailkarten | Ist/Soll, Hintergrundwissen, Praxistipps |
| Lebender Vorrat | Chargen mit MHD, Ampel (30 Tage / abgelaufen), lokale Erinnerungen, Barcode-Scan (Pro) |
| Szenarien | Standard, Blackout, Trinkwasserausfall, Evakuierung |
| Analoges Backup | PDF: Bestandsliste, Lückenliste, Notfall-Infoblatt |
| Länder-Engine | Behördenstandards DE/AT/CH/US, metrisch/imperial |
| Familien-Sync | Datei-Export und QR-Code, ohne Server |

Details: [docs/KONZEPT.md](docs/KONZEPT.md)

## Dokumentation

- [docs/KONZEPT.md](docs/KONZEPT.md) – vollständiges App-Konzept inkl. Review-Anpassungen
- [docs/ROADMAP.md](docs/ROADMAP.md) – Phasen, Freigaben, MVP-Zuschnitt
- [docs/ARCHITEKTUR.md](docs/ARCHITEKTUR.md) – Stack-Empfehlung und geplante Projektstruktur
- [docs/STANDARDS.md](docs/STANDARDS.md) – Behördenwerte je Land (vor dem Bau gegen Originalquellen zu prüfen)
- [docs/RISIKEN.md](docs/RISIKEN.md) – Recht, Haftung, Datenquellen
- [docs/RELEASE.md](docs/RELEASE.md) – Android-APK, TestFlight, Signatur und Secrets

## Stack

Flutter 3.50 (Dart 3.14) · Riverpod · geplant: drift/SQLite · Rive/gerenderte Ebenen für den Raum · mobile_scanner + Open Food Facts · pdf/printing · flutter_local_notifications · in_app_purchase

## Hinweis

Die App orientiert sich an veröffentlichten Empfehlungen von Behörden, ist aber kein offizielles Angebot dieser Behörden. Alle Mengen sind Richtwerte ohne Gewähr.
