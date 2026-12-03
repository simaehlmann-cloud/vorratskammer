"""Rendert den leeren Raum und je Bereich vier Füllstufen als freigestellte Ebenen.

Aufruf (headless, blockiert Blender nicht):
    blender -b vorratsraum.blend -P render_ebenen.py -- <ausgabeordner>

Ergebnis im Ausgabeordner:
    basis.png               Raum mit Möbeln, ohne Inhalte (2000 × 1400)
    <zone>_<stufe>.png      Inhalte eines Bereichs, Stufe 1–4, auf den Bereich
                            zugeschnitten, mit Alpha und Schatten auf den Möbeln
    ebenen.json             Ausschnitt je Bereich im 1000 × 700-Raster

Stufen: 1 = fast leer (25 %), 2 = halb voll, 3 = fast voll, 4 = voll.
Sichtbar ist ein Gegenstand, wenn sein Rang im Bereich <= Stufe × 25 % liegt.
"""

import json
import math
import os
import sys

import bpy
from bpy_extras.object_utils import world_to_camera_view

out = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "//ebenen"
out = bpy.path.abspath(out)
os.makedirs(out, exist_ok=True)

sc = bpy.context.scene
cam = sc.camera
r = sc.render
col = bpy.data.collections["Vorratsraum"]
meshes = [o for o in col.objects if o.type == "MESH"]
inhalt = [o for o in meshes if "item" in o]
moebel = [o for o in meshes if "item" not in o]
zonen = sorted({o["zone"] for o in inhalt})

# Rang je Gegenstand innerhalb seines Bereichs (Reihenfolge der Erzeugung)
stufe_von = {}
for z in zonen:
    items = sorted({o["item"] for o in inhalt if o["zone"] == z})
    n = len(items)
    for rang, item in enumerate(items, start=1):
        stufe_von[item] = max(1, math.ceil(4 * rang / n))

dg = bpy.context.evaluated_depsgraph_get()


def bbox(objs, pad=0.012):
    x0 = y0 = 1.0
    x1 = y1 = 0.0
    for o in objs:
        ev = o.evaluated_get(dg)
        me = ev.to_mesh()
        for v in me.vertices:
            p = world_to_camera_view(sc, cam, ev.matrix_world @ v.co)
            x0, x1 = min(x0, p.x), max(x1, p.x)
            y0, y1 = min(y0, p.y), max(y1, p.y)
        ev.to_mesh_clear()
    # Rand für Schatten, auf das Bild begrenzt
    return (max(0, x0 - pad), max(0, y0 - pad), min(1, x1 + pad), min(1, y1 + pad))


def zeige(objs):
    for o in inhalt:
        o.hide_render = o not in objs


sc.cycles.samples = 96
r.use_persistent_data = True

# 1) Basis: nur Möbel
zeige([])
r.film_transparent = False
r.use_border = False
r.image_settings.color_mode = "RGB"
r.filepath = os.path.join(out, "basis.png")
bpy.ops.render.render(write_still=True)

# 2) Ebenen: Möbel fangen nur Schatten, Inhalte werden freigestellt
for o in moebel:
    o.is_shadow_catcher = True
r.film_transparent = True
r.image_settings.color_mode = "RGBA"
r.use_border = True
r.use_crop_to_border = True

ebenen = {}
for z in zonen:
    alle = [o for o in inhalt if o["zone"] == z]
    x0, y0, x1, y1 = bbox(alle)
    r.border_min_x, r.border_min_y, r.border_max_x, r.border_max_y = x0, y0, x1, y1
    # Bildkoordinaten (oben links), 1000 × 700-Raster wie RoomLayout
    ebenen[z] = [round(x0 * 1000, 1), round((1 - y1) * 700, 1), round(x1 * 1000, 1), round((1 - y0) * 700, 1)]
    for stufe in range(1, 5):
        zeige([o for o in alle if stufe_von[o["item"]] <= stufe])
        r.filepath = os.path.join(out, f"{z}_{stufe}.png")
        bpy.ops.render.render(write_still=True)
        print("gerendert", z, stufe, flush=True)

for o in moebel:
    o.is_shadow_catcher = False
zeige(inhalt)
# Türen: Klickflächen im 1000 × 700-Raster (ohne Rand)
tueren = {}
for z in ("kitchenDoor", "outdoorDoor"):
    teile = [o for o in moebel if o.get("zone") == z]
    if teile:
        x0, y0, x1, y1 = bbox(teile, pad=0)
        tueren[z] = [round(x0 * 1000, 1), round((1 - y1) * 700, 1), round(x1 * 1000, 1), round((1 - y0) * 700, 1)]
with open(os.path.join(out, "tueren.json"), "w") as f:
    json.dump(tueren, f, indent=1)
print("TUEREN", tueren, flush=True)

with open(os.path.join(out, "ebenen.json"), "w") as f:
    json.dump(ebenen, f, indent=1)
print("FERTIG", ebenen, flush=True)
