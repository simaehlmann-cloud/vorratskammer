# Optik des Vorratsraums

Stand: 3. Dezember 2026. Simon hat den Stil freigegeben („erstmal so umsetzen“).

## Stil

- Isometrische Ansicht (orthografische Kamera, 32° gedreht, 27° von oben) auf eine Ecke der Speisekammer.
- Warmes Holz, helle Putzwände, gedämpfte Farben. Keine Beschriftungen im Bild: Prozent-Badges, Ampelfarben, die Abdunklung außerhalb des Szenarios und das Stromausfall-Overlay legt die App darüber.
- Gerendert mit Blender (Cycles, AgX-Farbraum) als ein Bild im Seitenverhältnis 10:7.

## Dateien

| Datei | Zweck |
|---|---|
| `art/blender/vorratsraum.blend` | Blender-Szene, Quelle des Bildes |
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

`render_ebenen.bat` (oder `blender -b --factory-startup -P build_vorratsraum.py -P render_ebenen.py -- <ordner>`) schreibt `basis.png`, je Bereich `<zone>_1..4.png` und `ebenen.json` mit den Ausschnitten. Danach PNGs in WebP umwandeln und die Ausschnitte als `fillLayers` in `room_layout.dart` eintragen.

## Neu rendern (Einzelbild, alt)

1. `art/blender/vorratsraum.blend` in Blender (5.x) öffnen. Kamera `RaumKamera`, 2000 × 1400.
2. Rendern und als PNG speichern, dann in WebP umwandeln:
   `cwebp -q 82 vorratsraum.png -o app/assets/rooms/speisekammer.webp` (Ziel: unter 400 KB, der Test prüft das).
3. Klickflächen berechnen (Blender, Skript-Konsole):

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

- `flutter test` prüft, dass das Bild existiert, WebP ist, unter 400 KB bleibt und zum Seitenverhältnis passt, und dass jede Kategorie eine Klickfläche hat.
- Für den Blick aufs Ganze: Web-Build mit Playwright als Handy-Screenshot abfotografieren, einmal normal und einmal mit Szenario „Stromausfall“.
- Flutter-Doku (z. B. Golden-Tests mit `matchesGoldenFile`) bei Bedarf über Context7 nachschlagen, damit der Code zur aktuellen Version passt.

## Nächste Schritte

- Optional Ebenen je Bereich (z. B. halb leeres und volles Regal), die die App nach Abdeckung wechselt.
- Eigene Nacht-Variante statt nur Overlay für den Stromausfall.
