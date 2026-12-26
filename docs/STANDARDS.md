# Behördenstandards je Land

> **Vor dem Bau prüfen.** Die Werte stammen aus dem ursprünglichen Konzept und sind noch nicht vollständig gegen die Originalquellen verifiziert. In der App werden sie als versionierte JSON-Dateien mit Quelle und Stand-Datum hinterlegt.

| Merkmal | Deutschland (BBK/BLE) | Österreich (Zivilschutzverband) | Schweiz (BWL) | USA (FEMA / Ready.gov) |
| --- | --- | --- | --- | --- |
| Standarddauer | 10 Tage (Minimum 3) | 7–14 Tage | 7 Tage | 3 Tage, erweiterbar auf 14 |
| Wasser / Person / Tag | 2,0 l | 2,0 l | 3,0 l (9 l für 3 Tage) | 1 Gallone (3,78 l) |
| Energie / Person / Tag | 2.200 kcal | 2.000–2.200 kcal | – | 2.000 kcal, Fokus ready-to-eat |
| Besondere Items | Kurbelradio (UKW/DAB+), Dokumentenmappe, FFP2-Masken | Zivilschutz-Infoblatt, Jodtabletten-Hinweis | Jodtabletten-Hinweis | NOAA Weather Radio, Rohrzange, Haushaltsbleiche, Folie & Panzertape |

## Bereits geprüft

- **DE:** Die BLE/BBK-Vorratstabelle rechnet für 1 Person und 10 Tage mit 20 l Getränken (= 2 l/Tag) sowie Lebensmittelgruppen in kg (u. a. 3,3 kg Getreide/Brot/Kartoffeln, 4 kg Gemüse, 2,5 kg Obst, 2,5 kg Milchprodukte, 1,2 kg Eier/Fleisch/Fisch, 330 g Fette). Ein Vorratskalkulator steht unter ernaehrungsvorsorge.de/vorratskalkulator. Quelle: [Flyer Ernährungsvorsorge 2025](https://www.ernaehrungsvorsorge.de/fileadmin/SITE_MASTER/content/Dokumente/Flyer_Ernaehrungsvorsorge_2025.pdf)
- **CH:** Der [BWL-Notvorratsrechner](https://www.notvorratsrechner.bwl.admin.ch/en) nutzt standardmäßig 7 Tage und fragt Erwachsene, Kinder 2–12, Baby, Haustier und Ernährungsform ab.

## Umgesetzt in der App (Phase 3a, Stand 2026-12-03)

| Land | Datei | Dauer (Standard) | Wasser/Tag | Quelle |
| --- | --- | --- | --- | --- |
| DE | `de.json` | 10 Tage | 2,0 l (geprüft) | BLE/BBK Flyer 2025 |
| AT | `at.json` | 14 Tage (Auswahl 7/10/14) | 2,5 l (geprüft) | [oesterreich.gv.at, BMI, Stand 16.02.2026](https://www.oesterreich.gv.at/de/themen/notfaelle_unfaelle_und_kriminalitaet/katastrophenfaelle/1/Seite.29500329.html): „mindestens 10 - 14 Tage“, „Referenzwert … 2,5 l Wasser pro Tag und Person“ |
| CH | `ch.json` | 7 Tage (Auswahl 3/7/14) | 3,0 l (geprüft) | [BWL über ag.ch, 19.01.2026](https://www.ag.ch/notvorrat): „9 Liter Wasser pro Person“ plus weitere Getränke, „für sieben Tage“ |
| US | `us.json` | 3 Tage (Auswahl 3/7/14) | 3,785 l = 1 Gallone (geprüft) | [Ready.gov Build A Kit, abgerufen 2026-12-03](https://www.ready.gov/kit): „one gallon per person per day for several days, for drinking and sanitation“, Essen „at least a several-day supply“ |

- CH: Das BWL nennt 9 l Wasser (= 3 Tage à 3 l) plus weitere Getränke. Die App rechnet 3 l/Tag über die ganze Dauer und zeigt dazu einen Hinweis: Schweizer Empfehlung, DE rechnet mit 2 l, AT mit 2,5 l (Entscheidung Simon, 2026-12-03).
- AT: Zivilschutz Steiermark nennt abweichend „eine Woche“ und 1,5 l Trinken + 3,5 l Hygiene pro Tag; die App folgt dem BMI.
- kcal pro Tag: Die BLE-Vorratstabelle Mischkost nennt 2.200 kcal je Person und Tag (geprüft 2026-12-26). AT und CH nennen keinen Tageswert, dort 2.200 kcal als Schätzwert der App.
- Kinder (3/4) und Babys (Wasser 1/2, Energie 0,4) sind Schätzwerte im Mittel der D-A-CH-Referenzwerte; Haustiere rund 50–60 ml je kg (Hund 10 kg, Katze 4 kg). Die App nennt sie auf „Quellen & Hinweise“.
- Katalog ist für DE/AT/CH gemeinsam (`catalog/de.json`).
- US: Ready.gov nennt keine feste Dauer („several days“) und keine 2 Wochen mehr; die App startet mit 3 Tagen. kcal 2.000 als ungeprüfte Annahme. Oberfläche vorerst deutsch und metrisch; Englisch und Gallonen folgen.

## Offen

- AT: aktuelle Empfehlung des Zivilschutzverbands
- CH: Wassermenge laut Rechner-Ergebnis
- Jodtabletten: je Land nur als Verweis auf die Behörde, keine Einnahmeempfehlung
