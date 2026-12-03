"""Baut die Küche (Nebenraum hinter der Küchentür) in Blender 5.x.

Headless: blender -b --factory-startup -P build_kueche.py -- kueche.png
(oder mit dem Python-Modul bpy: python build_kueche.py -- kueche.png).
Zonen: stove (Herd/Backofen), preserve (Einmachregal, Gärtopf),
camping (Campingkocher, Kochkiste), knowledge (Tafel, Kochbücher).
"""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from szene_basis import (M, area, box, cyl, kacheln, kamera, kugel,  # noqa: E402
                         neue_sammlung, render_einstellungen, stab, welt, wood,
                         abschluss)

neue_sammlung("Kueche")

W = wood("Holz", (0.30, 0.15, 0.06), (0.50, 0.28, 0.12))
Wd = wood("HolzDunkel", (0.16, 0.08, 0.03), (0.30, 0.16, 0.07))
Wh = wood("HolzHell", (0.55, 0.38, 0.2), (0.72, 0.52, 0.3))
boden = kacheln("Boden", (0.55, 0.25, 0.14), (0.62, 0.3, 0.17), (0.3, 0.25, 0.2), 2.2, 0.5, 0.5)
fliese = kacheln("Fliese", (0.88, 0.9, 0.86), (0.82, 0.86, 0.82), (0.6, 0.6, 0.58), 4.5, 0.5, 0.5)
wand = M("Wand", (0.88, 0.8, 0.66), 0.9)
wand2 = M("Wand2", (0.82, 0.72, 0.58), 0.9)
creme = M("Emaille", (0.92, 0.88, 0.78), 0.3)
schwarz = M("Gusseisen", (0.06, 0.06, 0.06), 0.5, 0.3)
stahl = M("Stahl", (0.75, 0.75, 0.77), 0.3, 1.0)
rot = M("EmailleRot", (0.7, 0.1, 0.06), 0.3)
ofenlicht = M("Ofenlicht", (1.0, 0.55, 0.2), 0.2, 0, 2.5)
papier = M("Papier", (0.96, 0.95, 0.9), 0.8)

# Raum: Rückwand y=1.2, linke Wand x=-2, Fliesenspiegel hinter Herd und Regal
box("room", (0, 1.25, 1.3), (6.72, 0.1, 3.12), wand, 0)
box("room", (-2.05, -1.05, 1.3), (0.1, 4.64, 3.12), wand2, 0)
box("room", (0, -0.75, -0.03), (6.72, 4.64, 0.06), boden, 0)
box("room", (-1.0, 1.195, 0.75), (2.0, 0.01, 1.5), fliese, 0)
box("room", (0, 1.19, 0.05), (6.8, 0.02, 0.1), Wd, 0.002)
# Fenster in der linken Wand mit Tageslicht
tag = M("Fensterlicht", (0.75, 0.88, 1.0), 0.1, 0, 1.4)
box("room", (-1.985, -0.55, 1.55), (0.03, 0.9, 0.8), tag, 0)
for y in (-1.0, -0.1):
    box("room", (-1.97, y, 1.55), (0.06, 0.06, 0.88), Wh, 0.004)
for z in (1.13, 1.97):
    box("room", (-1.97, -0.55, z), (0.06, 0.96, 0.06), Wh, 0.004)
box("room", (-1.97, -0.55, 1.55), (0.05, 0.03, 0.8), Wh, 0.003)
box("room", (-1.93, -0.55, 1.12), (0.14, 1.0, 0.04), Wh, 0.004)
# Kräutertopf auf dem Fensterbrett
cyl("room", (-1.92, -0.3, 1.14), 0.06, 0.1, M("Ton", (0.65, 0.3, 0.15), 0.8), 20, r2=0.045)
kugel("room", (-1.92, -0.3, 1.3), 0.09, M("Kraut", (0.2, 0.45, 0.15), 0.8), (1, 1, 0.8))

# STOVE: Küchenherd mit Backofen an der Rückwand links
hx, hy = -1.55, 0.88
box("stove", (hx, hy, 0.45), (0.7, 0.6, 0.9), creme, 0.02)
box("stove", (hx, hy - 0.305, 0.4), (0.56, 0.01, 0.42), schwarz, 0.01)
box("stove", (hx, hy - 0.31, 0.4), (0.38, 0.01, 0.24), ofenlicht, 0)
box("stove", (hx, hy - 0.33, 0.66), (0.42, 0.03, 0.025), stahl, 0.008)
for a in range(4):
    cyl("stove", (hx - 0.24 + a * 0.16, hy - 0.31, 0.78), 0.025, 0.03, schwarz, 16,
        rot=(math.radians(90), 0, 0))
box("stove", (hx, hy + 0.27, 1.0), (0.7, 0.06, 0.2), creme, 0.01)
for dx, dy in [(-0.17, -0.12), (0.17, -0.12), (-0.17, 0.14), (0.17, 0.14)]:
    cyl("stove", (hx + dx, hy + dy, 0.9), 0.1, 0.012, schwarz, 24)
# Backblech mit Riegeln und ein Topf
box("stove", (hx + 0.16, hy - 0.08, 0.915), (0.3, 0.24, 0.012), stahl, 0.003)
riegel = M("Riegel", (0.65, 0.42, 0.18), 0.8)
for a in range(3):
    for b in range(2):
        box("stove", (hx + 0.08 + a * 0.08, hy - 0.14 + b * 0.11, 0.93), (0.06, 0.09, 0.025), riegel, 0.006)
cyl("stove", (hx - 0.17, hy + 0.14, 0.912), 0.11, 0.14, rot, 28)
cyl("stove", (hx - 0.17, hy + 0.14, 1.05), 0.115, 0.015, rot, 28)
kugel("stove", (hx - 0.17, hy + 0.14, 1.075), 0.02, schwarz)
# Brotlaib und Zwieback daneben auf dem Brett
box("stove", (hx + 0.55, hy - 0.05, 0.47), (0.34, 0.55, 0.94), Wd, 0.01)
box("stove", (hx + 0.55, hy - 0.05, 0.955), (0.4, 0.6, 0.035), Wh, 0.006)
kugel("stove", (hx + 0.52, hy - 0.08, 1.02), 0.12, M("Brot", (0.6, 0.33, 0.12), 0.7), (1.3, 0.85, 0.55))
for a in range(4):
    box("stove", (hx + 0.55, hy + 0.15 - a * 0.012, 1.0), (0.12, 0.012, 0.07), M("Zwieback", (0.85, 0.6, 0.3), 0.8), 0.003,
        rot_xyz=(math.radians(-10), 0, 0))

# PRESERVE: offenes Einmachregal mit Gläsern, Einkochtopf oben, Gärtopf davor
sx, sy, w, d, h = -0.25, 1.0, 1.15, 0.36, 1.75
box("preserve", (sx, sy + d / 2 - 0.01, h / 2), (w, 0.02, h), Wd)
for x in (sx - w / 2, sx + w / 2):
    box("preserve", (x, sy, h / 2), (0.04, d, h), W)
ebenen = [0.05, 0.47, 0.89, 1.31, 1.73]
for z in ebenen:
    box("preserve", (sx, sy, z), (w, d, 0.03), W)
inhalt = [
    M("Birne", (0.85, 0.55, 0.12), 0.3),
    M("Pflaume", (0.25, 0.04, 0.1), 0.3),
    M("Gurke", (0.22, 0.38, 0.08), 0.3),
    M("Apfelmus", (0.8, 0.5, 0.2), 0.3),
    M("RoteBete", (0.45, 0.02, 0.1), 0.3),
    M("Kraut", (0.75, 0.68, 0.3), 0.4),
]
deckel = M("Glasdeckel", (0.85, 0.88, 0.9), 0.15)
gummi = M("Gummiring", (0.85, 0.3, 0.1), 0.6)
for e, z in enumerate(ebenen[1:4]):
    for i in range(7):
        x = sx - 0.45 + i * 0.15
        m = inhalt[(i + e * 2) % len(inhalt)]
        hoch = 0.2 if (i + e) % 3 else 0.15
        cyl("preserve", (x, sy - 0.03, z + 0.015), 0.055, hoch, m, 24)
        cyl("preserve", (x, sy - 0.03, z + 0.015 + hoch), 0.058, 0.012, gummi, 24)
        cyl("preserve", (x, sy - 0.03, z + 0.027 + hoch), 0.058, 0.015, deckel, 24)
# Unten: Säcke Mehl und Zucker, Dörrobst in einer Schale
sack = M("Sack", (0.88, 0.82, 0.68), 0.95)
for i in range(3):
    box("preserve", (sx - 0.38 + i * 0.36, sy, ebenen[0] + 0.15), (0.28, 0.26, 0.28), sack, 0.06)
# Einkochtopf oben
cyl("preserve", (sx + 0.15, sy, ebenen[4] + 0.015), 0.2, 0.3, M("Einkochtopf", (0.15, 0.3, 0.55), 0.35), 32)
cyl("preserve", (sx + 0.15, sy, ebenen[4] + 0.31), 0.205, 0.02, M("Einkochtopf", (0.15, 0.3, 0.55), 0.35), 32)
kugel("preserve", (sx + 0.15, sy, ebenen[4] + 0.34), 0.03, schwarz)
cyl("preserve", (sx - 0.3, sy, ebenen[4] + 0.015), 0.05, 0.25, stahl, 16)
# Gärtopf (Steingut) vor dem Regal
topf = M("Steingut", (0.55, 0.4, 0.25), 0.5)
cyl("preserve", (0.55, 0.75, 0.0), 0.16, 0.36, topf, 32, r2=0.14)
cyl("preserve", (0.55, 0.75, 0.36), 0.145, 0.03, M("Steingut2", (0.38, 0.27, 0.16), 0.5), 32)
cyl("preserve", (0.55, 0.75, 0.39), 0.07, 0.03, M("Steingut2", (0.38, 0.27, 0.16), 0.5), 24)
# Getrocknete Apfelringe an der Schnur vor dem Regal
schnur = M("Schnur", (0.85, 0.8, 0.7), 0.9)
apfel = M("Apfelring", (0.75, 0.45, 0.15), 0.8)
stab("preserve", (sx - 0.5, sy - 0.22, 1.98), (sx + 0.5, sy - 0.22, 1.98), 0.004, schnur)
for i in range(9):
    cyl("preserve", (sx - 0.44 + i * 0.11, sy - 0.22, 1.92), 0.04, 0.01, apfel, 20,
                   rot=(math.radians(90), 0, 0))

# KNOWLEDGE: Tafel mit Kreide-Rezept und Brett mit Kochbüchern
tx = 1.15
box("knowledge", (tx, 1.18, 1.45), (0.8, 0.03, 0.6), Wh, 0.008)
box("knowledge", (tx, 1.163, 1.45), (0.72, 0.01, 0.52), M("Tafel", (0.12, 0.2, 0.15), 0.85), 0)
kreide = M("Kreide", (0.92, 0.92, 0.88), 0.9)
for a, l in enumerate([0.42, 0.3, 0.5, 0.36, 0.46, 0.25]):
    box("knowledge", (tx - 0.28 + l / 2, 1.155, 1.64 - a * 0.075), (l, 0.004, 0.018), kreide, 0)
box("knowledge", (tx, 1.08, 0.95), (0.8, 0.24, 0.03), W)
buch = [M("Buch1", (0.6, 0.15, 0.1), 0.6), M("Buch2", (0.15, 0.3, 0.45), 0.6),
        M("Buch3", (0.3, 0.45, 0.2), 0.6), M("Buch4", (0.8, 0.6, 0.2), 0.6)]
for a in range(6):
    box("knowledge", (tx - 0.32 + a * 0.06, 1.08, 1.08), (0.045, 0.18, 0.24 - (a % 3) * 0.02), buch[a % 4], 0.004)
box("knowledge", (tx + 0.22, 1.08, 0.985), (0.22, 0.17, 0.04), buch[1], 0.004, rot=0.15)
box("knowledge", (tx + 0.22, 1.08, 1.02), (0.2, 0.16, 0.03), buch[3], 0.004, rot=0.05)
# Küchenuhr
cyl("knowledge", (tx + 0.25, 1.17, 1.92), 0.1, 0.03, creme, 32, rot=(math.radians(90), 0, 0))

# CAMPING: Holztisch vorn mit Campingkocher, Kochkiste auf dem Boden
cx, cy = -0.95, -0.35
box("camping", (cx, cy, 0.76), (0.9, 0.6, 0.04), Wh, 0.008)
for dx in (-0.4, 0.4):
    for dy in (-0.25, 0.25):
        box("camping", (cx + dx, cy + dy, 0.37), (0.05, 0.05, 0.74), W, 0.004)
# Kocher: Kartusche, Brenner, Topf
cyl("camping", (cx - 0.15, cy, 0.78), 0.1, 0.07, M("Kartusche", (0.1, 0.35, 0.7), 0.35, 0.3), 28)
cyl("camping", (cx - 0.15, cy, 0.85), 0.03, 0.04, stahl, 16)
for a in range(3):
    ang = a * 2 * math.pi / 3
    stab("camping", (cx - 0.15, cy, 0.89), (cx - 0.15 + 0.1 * math.cos(ang), cy + 0.1 * math.sin(ang), 0.92), 0.006, stahl)
kugel("camping", (cx - 0.15, cy, 0.905), 0.035, M("Flamme", (0.3, 0.5, 1.0), 0.2, 0, 4.0), (1, 1, 0.5))
cyl("camping", (cx - 0.15, cy, 0.92), 0.11, 0.13, stahl, 28)
cyl("camping", (cx - 0.15, cy, 1.05), 0.112, 0.012, schwarz, 28)
# Vorräte daneben: Linsen, Reis, Dose
cyl("camping", (cx + 0.12, cy + 0.1, 0.78), 0.05, 0.11, M("Dose", (0.8, 0.8, 0.82), 0.25, 1.0), 20)
cyl("camping", (cx + 0.12, cy + 0.1, 0.80), 0.051, 0.07, M("EtikettGelb", (0.9, 0.62, 0.1), 0.5), 20)
box("camping", (cx + 0.28, cy - 0.05, 0.86), (0.1, 0.16, 0.18), M("PackOrange", (0.9, 0.45, 0.1)), 0.005)
box("camping", (cx + 0.15, cy - 0.15, 0.82), (0.12, 0.08, 0.1), M("PackRot", (0.75, 0.2, 0.15)), 0.005)
# Kochkiste: Holzkiste mit Wolldecke und Topf darin
kx, ky = -1.6, -0.75
box("camping", (kx, ky, 0.2), (0.48, 0.48, 0.4), W, 0.012)
box("camping", (kx, ky, 0.41), (0.42, 0.42, 0.04), M("Decke", (0.55, 0.15, 0.12), 0.95), 0.03)
cyl("camping", (kx, ky, 0.38), 0.13, 0.14, rot, 28)
cyl("camping", (kx, ky, 0.52), 0.135, 0.015, rot, 28)
# Deckel der Kiste lehnt daneben an der Wand
box("camping", (-1.955, ky + 0.45, 0.24), (0.03, 0.48, 0.46), Wd, 0.01,
    rot_xyz=(0, math.radians(-8), 0))

kamera(t=(-0.3, 0.3, 0.9), ortho=4.2)
area("Deckenlicht", (0, 0.2, 2.55), 240, 1.6, (1.0, 0.86, 0.68), (0, 0.2, 0))
area("Fenster", (-1.6, -0.55, 1.6), 90, 1.0, (0.8, 0.9, 1.0), (0.5, 0.2, 0.6))
area("Fill", (2.5, -3, 2.5), 140, 4, (0.8, 0.88, 1.0), (0, 0.5, 0.8))
area("Raumfill", (-0.5, -2.5, 1.5), 110, 3, (1.0, 0.95, 0.88), (-0.5, 0.8, 0.9))
welt((0.9, 0.85, 0.78), 0.35)
render_einstellungen()
abschluss("Küche")
