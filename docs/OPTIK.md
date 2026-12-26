# Optik des Vorratsraums

Stand: 3. Dezember 2026. Simon hat den Stil freigegeben („erstmal so umsetzen“).

## Stil

- Isometrische Ansicht (orthografische Kamera, 32° gedreht, 27° von oben) auf eine Ecke der Speisekammer.
- Warmes Holz, helle Putzwände, gedämpfte Farben. Keine Beschriftungen im Bild: Prozent-Badges, Ampelfarben, die Abdunklung außerhalb des Szenarios und das Stromausfall-Overlay legt die App darüber.
- Gerendert mit Blender (Cycles, AgX-Farbraum) als ein Bild im Seitenverhältnis 10:7.

## Dateien

| Datei | Zweck |
|---|---|
| `art/blender/build_vorratsraum.py` | Baut die Szene reproduzierbar neu auf |
| `art/blender/render_ebenen.py` / `.bat` | Rendert Basis und Füllstands-Ebenen headless (Windows: Doppelklick auf die .bat) |
| `app/assets/rooms/speisekammer/basis.webp` | Raum mit Möbeln, ohne Inhalte (2000 × 1400) |
| `app/assets/rooms/speisekammer/<kategorie>_<stufe>.webp` | Inhalte eines Bereichs je Füllstufe, freigestellt mit Schatten |
| `app/lib/features/room/room_layout.dart` | Klickflächen je Kategorie, aus der Szene berechnet |

Jedes Objekt der Szene trägt eine Eigenschaft `zone` (`water`, `food`, `energy`, `info`, `health`, `documents`, `goBag`). Die Klickflächen sind die Bildausschnitte, die diese Objekte durch die Kamera einnehmen, plus etwas Rand. Wer die Szene ändert, rechnet die Klickflächen neu (Skript unten) und überträgt sie in `room_layout.dart`.

## Füllstände

Jeder Bereich hat vier Ebenen: 1 fast leer, 2 halb voll, 3 fast voll, 4 voll. Die App wählt die Stufe aus der Abdeckung (`fillLevel` in `room_layout.dart`: unter 37,5 % Stufe 1, unter 62,5 % Stufe 2, unter 87,5 % Stufe 3, sonst 4; 0 % zeigt nichts) und blendet beim Wechsel sanft über.

In der Szene trägt jeder Inhalt die Eigenschaft `item` (Teile eines Gegenstands teilen sich eine Nummer). Die Reihenfolge der Erzeugung ist die Füllreihenfolge: Bei Stufe 1 sind die ersten 25 % der Gegenstände eines Bereichs sichtbar, bei Stufe 4 alle. Möbel tragen kein `item`; beim Rendern der Ebenen fangen sie nur Schatten, damit die Inhalte freigestellt und trotzdem richtig verdeckt werden.

Bei Stromausfall dunkelt die App den Raum ab; ist die Laterne vorhanden (Energie mindestens Stufe 1), liegt ein warmer Lichtschein um sie (`lightSource`).

## Neu rendern (Füllstände)

`render_ebenen.bat` (oder `blender -b --factory-startup -P build_vorratsraum.py -P render_ebenen.py -- <ordner>`) schreibt `basis.png`, je Bereich `<zone>_1..4.png` und `ebenen.json` mit den Ausschnitten. Danach mit `python art/blender/ebenen_zu_webp.py <ordner> app/assets/rooms/speisekammer` in WebP umwandeln (entfernt den Grundschleier des Schattenfängers und lässt die Ränder auslaufen) und die Ausschnitte als `fillLayers` in `room_layout.dart` eintragen.

## Türen und Hausapotheke

Zwei Türen gehören als Möbel (ohne `item`) zur Szene und stecken damit nur im Basisbild: die Küchentür an der Rückwand links hinter den Wasserkisten (Zone `kitchenDoor`, warmes Glas) und die Tür nach draußen vorn an der linken Wand mit Fußmatte (Zone `outdoorDoor`, Tageslicht-Glas). `render_ebenen.py` schreibt ihre Bildausschnitte zusätzlich in `tueren.json`; in `room_layout.dart` stehen sie als `doors`, auf den sichtbaren Teil beschnitten (die Küchentür nur oberhalb der Wasserkisten). Die App legt ein Türschild darüber (auf schmalen Bildschirmen nur das Symbol).

Weil sich nur Möbel geändert haben, reicht es, `basis.png` neu zu rendern (siehe unten); die Füllstands-Ebenen bleiben gültig. Das geht auch ohne Blender-Oberfläche mit dem Python-Modul `bpy` (`pip install bpy`, gleiche Version wie Blender), z. B. in der Cloud: Szene mit `build_vorratsraum.py` bauen, alle Objekte mit `item` ausblenden, mit 96 Samples rendern und mit `ebenen_zu_webp.py` umwandeln.

Die Hausapotheke öffnet die App als eigene, gezeichnete Ansicht: Der Schrank klappt beide Türen auf, jeder Gegenstand in den drei Fächern ist antippbar (Inhalte in `app/lib/domain/medicine/medicine_cabinet.dart`).

## Klickflächen neu berechnen

Szene in Blender mit `build_vorratsraum.py` aufbauen (Skript-Arbeitsbereich, Ausführen), dann in der Python-Konsole:

```python
import bpy
from bpy_extras.object_utils import world_to_camera_view
sc = bpy.context.scene; dg = bpy.context.evaluated_depsgraph_get(); zones = {}
for o in bpy.data.collections["Vorratsraum"].objects:
    z = o.get("zone")
    if o.type != 'MESH' or z in (None, "room"): continue
    ev = o.evaluated_get(dg); me = ev.to_mesh()
    for v in me.vertices:
        p = world_to_camera_view(sc, sc.camera, ev.matrix_world @ v.co)
        b = zones.setdefault(z, [1, 1, 0, 0])
        b[:] = [min(b[0], p.x), min(b[1], 1 - p.y), max(b[2], p.x), max(b[3], 1 - p.y)]
    ev.to_mesh_clear()
print({k: [round(v[0]*1000), round(v[1]*700), round(v[2]*1000), round(v[3]*700)] for k, v in zones.items()})
```

## Prüfen

- `flutter test` prüft, dass Basisbild und alle Ebenen existieren, WebP sind, zusammen unter 1,5 MB bleiben und das Basisbild zum Seitenverhältnis passt, und dass jede Kategorie eine Klickfläche hat.
- Für den Blick aufs Ganze: Web-Build mit Playwright als Handy-Screenshot abfotografieren, einmal normal und einmal mit Szenario „Stromausfall“.
- Flutter-Doku (z. B. Golden-Tests mit `matchesGoldenFile`) bei Bedarf über Context7 nachschlagen, damit der Code zur aktuellen Version passt.

## Küche und draußen

Hinter den beiden Türen liegen eigene, gerenderte Räume im gleichen Stil (gleiche Kamera, Cycles, AgX), je ein Bild ohne Füllstände:

| Datei | Zweck |
|---|---|
| `art/blender/szene_basis.py` | Gemeinsame Bausteine (Materialien, Formen, Kamera, Licht, Klickflächen) |
| `art/blender/build_kueche.py` | Küche: Einmachregal (`preserve`), Herd mit Backofen (`stove`), Tisch mit Campingkocher und Kochkiste (`camping`), Tafel mit Kochbüchern (`knowledge`) |
| `art/blender/build_draussen.py` | Draußen: Holzunterstand (`woodpile`), Feuerschale mit Dreibein, Kessel, Dutch Oven und Stockbrot (`fire`), Gasgrill (`grill`), Aggregat (`generator`), Regentonne (`rainBarrel`), Feuerlöscher (`extinguisher`) |
| `art/blender/build_draussen.py` (Fortsetzung) | Auto in der Einfahrt rechts (`car`), Kamera etwas weiter weg (ortho 7,4) |
| `art/blender/auto_modell.py` | Kombi aus Seitenprofilen: Radkästen per Boolean, Türfugen, Felgen, Heckklappe offen oder zu |
| `art/blender/build_auto.py` | Auto-Szene: Tank (`tank`), Kanister (`fuel`), Ladegerät (`charger`), Überbrückungskabel (`jumper`), Cockpit mit Radio (`radio`) und 12-V-Adapter (`phone`), Warndreieck/Weste/Verbandkasten (`safety`), Notfallbox im Kofferraum (`carkit`), Abschleppseil (`tow`), Feldweg in den Wald (`drive`) |
| `art/blender/build_wald.py` | Waldlichtung: Zelt (`tent`), Schlafplatz (`sleep`), Tarp an Paracord (`tarp`), Feuerstelle (`fire`), Baumstumpf mit Werkzeug (`tools`), Bach mit Filter (`water`), Karte/Kompass (`navigation`), Falle nur als Prinzip (`traps`), Auto zurück (`car`) |
| `app/assets/rooms/kueche.webp`, `draussen.webp`, `auto.webp`, `wald.webp` | Gerenderte Räume (2000 × 1400) |
| `app/lib/features/scene/scene_layouts.dart` | Klickflächen der Plätze |

Rendern (Blender oder Python-Modul `bpy` 5.3, z. B. in der Cloud):

```
python art/blender/build_kueche.py -- kueche.png
python art/blender/build_draussen.py -- draussen.png
python art/blender/build_auto.py -- auto.png
python art/blender/build_wald.py -- wald.png
```

Schnelle Vorschau: `VORSCHAU=25 python art/blender/build_auto.py -- vorschau.png` rendert in 25 % Größe mit 16 Samples (unter einer Minute).

Hinweis: `box(…, rot=…)` dreht Quader seit Dezember 2026 um ihre eigene Mitte (vorher um den Weltursprung, weil `transform_apply` auch die Position eingebacken hat). Wer die Küche neu rendert, sollte gedrehte Teile (Bücher, Dach der Tafel) einmal prüfen.

Das Skript schreibt neben das Bild eine JSON-Datei mit den Klickflächen je Zone (Raster 1000 × 700). Die Werte stehen, von Hand so beschnitten, dass sich Plätze kaum überlappen, in `scene_layouts.dart`; spätere Einträge liegen im Vordergrund. Umwandeln in WebP mit Pillow (`quality=80`), jedes Bild unter 400 KB.

## Rezeptbilder

Jedes Rezept hat ein Bild des fertigen Gerichts: `app/assets/recipes/<rezept-id>.webp`
(800 × 600, 20 bis 30 KB). Sie entstehen aus einem Skript mit kleinen
Bausteinen (Glas, Schale, Topf, Pfanne, Kessel am Dreibein, Stücke streuen):

```
python art/blender/build_rezepte.py -- /tmp/rezepte            # alle, etwa 15 Minuten auf 4 Kernen
python art/blender/build_rezepte.py -- /tmp/rezepte pears      # nur eines
VORSCHAU=50 python art/blender/build_rezepte.py -- /tmp/rezepte  # schnelle Vorschau
python art/blender/rezepte_zu_webp.py /tmp/rezepte
```

Neues Rezept: in `build_rezepte.py` eine Funktion mit der Rezept-ID als Namen
schreiben und in `GERICHTE` eintragen. `test/features/pictures_test.dart`
schlägt fehl, solange ein Rezept kein Bild hat.

Die Detailseiten (Küche, Draußen, Auto, Wald) brauchen keine eigenen Bilder:
Sie zeigen den passenden Ausschnitt aus dem Raumbild, berechnet aus den
Klickflächen in `scene_layouts.dart` (`PictureCrop`).

## Nächste Schritte

- Eigene Nacht-Variante statt Overlay und Lichtschein für den Stromausfall.
