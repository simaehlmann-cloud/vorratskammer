"""Baut die Auto-Szene (Einfahrt, Heckklappe offen) in Blender 5.x.

Headless: python build_auto.py -- auto.png   (mit dem Python-Modul bpy)
Zonen: fuel (Benzin- und Dieselkanister), charger (Batterieladegerät),
jumper (Überbrückungskabel, Starthilfe-Powerbank), radio (Armaturenbrett),
phone (12-V-Ladeadapter am Sitz), safety (Warndreieck, Warnweste,
Verbandkasten), carkit (Notfallbox im Kofferraum: Decke, Wasser, Lampe),
tow (Abschleppseil), tank (Tankklappe), drive (Feldweg mit Schild „Wald“).
"""

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from szene_basis import (M, abschluss, area, box, cyl, kamera,  # noqa: E402
                         neue_sammlung, rasen, render_einstellungen, stab,
                         welt, wood)
from auto_modell import auto  # noqa: E402

import bpy  # noqa: E402

neue_sammlung("Auto")
import szene_basis  # noqa: E402

random.seed(3)
gras = rasen("Rasen")
kies = M("Kies", (0.55, 0.52, 0.47), 0.95)
erde = M("Feldweg", (0.42, 0.33, 0.22), 0.95)
hecke = M("Hecke", (0.12, 0.3, 0.1), 0.9)
hecke2 = M("Hecke2", (0.16, 0.36, 0.12), 0.9)
W = wood("Holz", (0.30, 0.15, 0.06), (0.50, 0.28, 0.12))
schwarz = M("Schwarz", (0.04, 0.04, 0.04), 0.6)
stahl = M("Stahl", (0.7, 0.7, 0.72), 0.35, 1.0)
rot = M("Rot", (0.75, 0.06, 0.04), 0.45)
gelb = M("Gelb", (0.9, 0.7, 0.05), 0.45)
gruen = M("Gruen", (0.1, 0.45, 0.2), 0.5)
orange = M("Warnorange", (1.0, 0.35, 0.02), 0.5, 0, 0.3)
weiss = M("Weiss", (0.92, 0.92, 0.9), 0.5)
blau = M("Blau", (0.15, 0.3, 0.6), 0.5)
kupfer = M("Kupfer", (0.8, 0.45, 0.2), 0.3, 1.0)
wolle = M("Wolldecke", (0.55, 0.12, 0.1), 0.95)

# Boden: Wiese, Kies-Einfahrt, Feldweg nach hinten links in den Wald
box("room", (0, 0, -0.03), (16, 12, 0.06), gras, 0)
box("room", (0.6, -0.3, 0.004), (8.0, 3.6, 0.012), kies, 0)
# Feldweg nach hinten links Richtung Wald
box("room", (-2.9, 2.1, 0.006), (1.3, 4.5, 0.012), erde, 0, rot=0.7)
# Hecke hinten
for i in range(11):
    x = -0.4 + i * 0.55
    box("room", (x, 2.1, 0.7), (0.6, 0.7, 1.4 + random.random() * 0.25), hecke if i % 2 else hecke2, 0.15)
# Waldrand am Ende des Feldwegs
tanne = M("Tanne", (0.08, 0.25, 0.1), 0.9)
for x, y, s in [(-4.2, 3.4, 1.0), (-3.3, 4.1, 1.2), (-5.0, 2.6, 0.9), (-2.4, 4.6, 1.1), (-4.6, 4.4, 1.3)]:
    stab("drive", (x, y, 0), (x, y, 0.6 * s), 0.08, W)
    cyl("drive", (x, y, 0.45 * s), 0.6 * s, 1.9 * s, tanne, 10, r2=0.0)
# Wegweiser „Wald“ am Feldweg
stab("drive", (-1.7, 1.2, 0), (-1.7, 1.2, 1.3), 0.04, W)
box("drive", (-1.95, 1.2, 1.15), (0.6, 0.04, 0.22), W, 0.01)
box("drive", (-1.95, 1.175, 1.15), (0.46, 0.01, 0.1), M("Schildschrift", (0.95, 0.92, 0.8), 0.6), 0)

# Das Auto: Heck nach rechts (zur Kamera), Klappe offen
w = auto("car", 0.0, 0.0, math.radians(90), heck_offen=True,
         zonen={"cockpit": "radio", "trunk": "carkit", "body": "car"})
# Sitze gehören zur Zone „phone“ (12-V-Adapter), eigene Markierung:
box("phone", tuple(w((-0.2, 0.55, 1.0))), (0.12, 0.08, 0.06), M("USB", (0.1, 0.8, 0.9), 0.3, 0, 2.0), 0.005, rot=math.radians(90))
box("phone", tuple(w((-0.3, 0.2, 0.93))), (0.08, 0.16, 0.012), schwarz, 0.004, rot=math.radians(90))

# TANK: Tankklappe auf der Kameraseite, Schlauch mit Füllstand
tk = w((-0.875, -1.25, 0.88))
box("tank", tuple(tk), (0.03, 0.2, 0.18), M("Tankklappe", (0.1, 0.25, 0.38), 0.3, 0.4), 0.01, rot=math.radians(90))

# CARKIT: Notfallbox im Kofferraum (sichtbar in der Öffnung)
r0 = w((0, -2.0, 0.66))
box("carkit", (r0.x, r0.y - 0.3, 0.8), (0.3, 0.45, 0.28), M("Box", (0.2, 0.22, 0.2), 0.7), 0.02)
box("carkit", (r0.x, r0.y + 0.3, 0.76), (0.3, 0.45, 0.2), wolle, 0.05)
cyl("carkit", (r0.x + 0.05, r0.y, 0.62), 0.07, 0.3, M("Wasserflasche", (0.5, 0.75, 0.95), 0.1), 16)

# FUEL: Benzinkanister rot, Dieselkanister gelb, Trichter
fx, fy = 3.0, -1.1
box("fuel", (fx, fy, 0.24), (0.42, 0.16, 0.48), rot, 0.03)
box("fuel", (fx - 0.12, fy, 0.52), (0.06, 0.06, 0.08), schwarz, 0.01)
stab("fuel", (fx + 0.05, fy, 0.48), (fx + 0.16, fy, 0.48), 0.02, rot)
box("fuel", (fx + 0.5, fy + 0.05, 0.24), (0.42, 0.16, 0.48), gelb, 0.03)
box("fuel", (fx + 0.38, fy + 0.05, 0.52), (0.06, 0.06, 0.08), schwarz, 0.01)
cyl("fuel", (fx + 0.95, fy - 0.1, 0.0), 0.1, 0.16, gruen, 20, r2=0.02)

# CHARGER: Batterieladegerät mit Klemmen, neben dem Heck
cx, cy = 3.1, 0.55
box("charger", (cx, cy, 0.09), (0.3, 0.22, 0.18), blau, 0.02)
box("charger", (cx, cy - 0.112, 0.12), (0.14, 0.01, 0.06), M("Display", (0.2, 0.9, 0.4), 0.3, 0, 2.0), 0)
for dy, m in ((-0.05, rot), (0.05, schwarz)):
    stab("charger", (cx + 0.15, cy + dy, 0.1), (cx + 0.5, cy + dy * 3, 0.02), 0.012, m)
    box("charger", (cx + 0.55, cy + dy * 3, 0.03), (0.1, 0.04, 0.04), m, 0.005)

# JUMPER: Überbrückungskabel aufgerollt (rot/schwarz) und Starthilfe-Powerbank
jx, jy = 2.55, 1.15
for k, m in enumerate((rot, schwarz)):
    t = bpy.ops.mesh.primitive_torus_add(major_radius=0.22 - k * 0.03, minor_radius=0.025,
                                         location=(jx, jy, 0.03 + k * 0.05))
    o = bpy.context.active_object
    o.data.materials.append(m)
    szene_basis.link(o, "jumper")
for dx, m in ((-0.25, rot), (0.25, schwarz)):
    box("jumper", (jx + dx, jy - 0.25, 0.03), (0.12, 0.05, 0.05), kupfer, 0.005)
box("jumper", (jx + 0.6, jy + 0.1, 0.06), (0.25, 0.15, 0.12), M("Powerbank", (0.95, 0.55, 0.05), 0.4), 0.02)

# SAFETY: Warndreieck aufgestellt, Warnweste, Verbandkasten
sx, sy = 4.4, -0.5
for a in range(3):
    ang = a * 2 * math.pi / 3
    p0 = (sx + 0.25 * math.sin(ang), sy, 0.12 + 0.25 * math.cos(ang) + 0.14)
    ang2 = (a + 1) * 2 * math.pi / 3
    p1 = (sx + 0.25 * math.sin(ang2), sy, 0.12 + 0.25 * math.cos(ang2) + 0.14)
    stab("safety", p0, p1, 0.03, M("Reflektor", (0.95, 0.08, 0.05), 0.3, 0, 0.6))
stab("safety", (sx - 0.15, sy - 0.15, 0), (sx, sy, 0.05), 0.01, schwarz)
box("safety", (sx - 0.4, sy - 0.7, 0.02), (0.4, 0.5, 0.04), orange, 0.03, rot=0.4)
box("safety", (sx + 0.3, sy - 0.8, 0.08), (0.36, 0.14, 0.16), weiss, 0.02, rot=-0.2)
box("safety", (sx + 0.3, sy - 0.875, 0.09), (0.1, 0.005, 0.03), rot, 0, rot=-0.2)
box("safety", (sx + 0.3, sy - 0.875, 0.09), (0.03, 0.005, 0.1), rot, 0, rot=-0.2)

# TOW: Abschleppseil als Rolle mit Haken
tx, ty = 3.9, 0.9
cyl("tow", (tx, ty, 0.0), 0.2, 0.1, M("Seil", (0.95, 0.8, 0.1), 0.8), 24)
cyl("tow", (tx, ty, 0.1), 0.08, 0.01, schwarz, 16)
box("tow", (tx + 0.25, ty - 0.1, 0.03), (0.08, 0.04, 0.05), stahl, 0.01)

kamera(t=(0.6, 0.3, 0.9), ortho=7.6)
bpy.ops.object.light_add(type="SUN", location=(2, -2, 5))
sonne = bpy.context.active_object
szene_basis.link(sonne, "light")
sonne.data.energy = 3.2
sonne.data.angle = math.radians(8)
sonne.data.color = (1.0, 0.93, 0.8)
sonne.rotation_euler = (math.radians(50), 0, math.radians(35))
area("Fill", (2.5, -3, 2.5), 120, 4, (0.8, 0.88, 1.0), (0, 0.5, 0.8))
welt((0.62, 0.75, 0.95), 0.7)
render_einstellungen()
abschluss("Auto")
