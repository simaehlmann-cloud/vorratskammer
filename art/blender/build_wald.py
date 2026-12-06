"""Baut die Waldlichtung (Outdoor-Überleben) in Blender 5.x.

Headless: python build_wald.py -- wald.png   (mit dem Python-Modul bpy)
Zonen: tent (Zelt), sleep (Schlafsack, Isomatte, Decke), tarp (Tarp an
Paracord zwischen zwei Bäumen), fire (Feuerstelle im Steinkreis),
tools (Baumstumpf mit Feuerstahl, Messer, Säge, Paracord), water (Bach mit
Filter und Topf), traps (Stellholz-Falle, nur gezeigt, nicht scharf),
navigation (Karte und Kompass), car (Auto am Waldweg, zurück).
"""

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from szene_basis import (M, abschluss, area, box, cyl, kamera, kugel,  # noqa: E402
                         neue_sammlung, render_einstellungen, stab, welt,
                         wood)
from auto_modell import auto  # noqa: E402

import bpy  # noqa: E402
import szene_basis  # noqa: E402

neue_sammlung("Wald")
random.seed(11)


def boden(name):
    """Waldboden: Moos und Laub mit Rauschen."""
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    nt = m.node_tree
    tc = nt.nodes.new("ShaderNodeTexCoord")
    ns = nt.nodes.new("ShaderNodeTexNoise")
    ns.inputs["Scale"].default_value = 9
    ns.inputs["Detail"].default_value = 10
    cr = nt.nodes.new("ShaderNodeValToRGB")
    cr.color_ramp.elements[0].color = (0.22, 0.17, 0.08, 1)
    cr.color_ramp.elements[1].color = (0.2, 0.32, 0.1, 1)
    nt.links.new(tc.outputs["Object"], ns.inputs["Vector"])
    nt.links.new(ns.outputs["Fac"], cr.inputs["Fac"])
    nt.links.new(cr.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.95
    return m


W = wood("Holz", (0.30, 0.15, 0.06), (0.50, 0.28, 0.12))
rinde = M("Rinde", (0.22, 0.15, 0.09), 0.95)
stirn = M("Stirnholz", (0.78, 0.6, 0.38), 0.85)
tanne = M("Tanne", (0.07, 0.22, 0.09), 0.9)
laub = M("Laub", (0.18, 0.36, 0.12), 0.9)
stein = M("Stein", (0.45, 0.44, 0.42), 0.9)
glut = M("Glut", (1.0, 0.35, 0.05), 0.4, 0, 12.0)
flamme = M("Flamme", (1.0, 0.45, 0.08), 0.3, 0, 7.0)
asche = M("Asche", (0.25, 0.24, 0.23), 0.95)
stahl = M("Stahl", (0.7, 0.7, 0.72), 0.35, 1.0)
schwarz = M("Schwarz", (0.05, 0.05, 0.05), 0.6)
zeltgruen = M("Zelt", (0.25, 0.42, 0.2), 0.7)
zeltorange = M("ZeltBoden", (0.85, 0.4, 0.08), 0.7)
tarpm = M("Tarp", (0.45, 0.4, 0.25), 0.75)
schnur = M("Paracord", (0.9, 0.3, 0.05), 0.6)
schlafsack = M("Schlafsack", (0.1, 0.25, 0.5), 0.6)
matte = M("Isomatte", (0.9, 0.75, 0.1), 0.7)
decke = M("Decke", (0.55, 0.12, 0.1), 0.95)
wasser = M("Bach", (0.25, 0.45, 0.55), 0.05)
papier = M("Karte", (0.92, 0.88, 0.72), 0.8)

# Boden und Bach
box("room", (0, 0, -0.03), (18, 14, 0.06), boden("Waldboden"), 0)
box("room", (-3.4, 2.8, 0.004), (1.6, 8.0, 0.01), M("Waldweg", (0.42, 0.33, 0.22), 0.95), 0, rot=0.6)
box("water", (3.1, -0.6, 0.005), (0.75, 7.5, 0.012), wasser, 0.0, rot=-0.16)
for i in range(12):
    y = -3.6 + i * 0.6
    x = 3.1 - (y + 0.6) * math.tan(-0.16)
    for k in (-1, 1):
        kugel("water", (x + k * 0.42 + random.random() * 0.06, y, 0.03),
              0.09 + random.random() * 0.06, stein, (1.3, 1, 0.5))


def baum(x, y, s=1.0, nadel=True, zone="room"):
    stab(zone, (x, y, 0), (x, y, 1.0 * s), 0.11 * s, rinde)
    if nadel:
        for k in range(3):
            cyl(zone, (x, y, 0.6 * s + k * 0.55 * s), (0.9 - k * 0.22) * s, 1.0 * s, tanne, 12, r2=0.0)
    else:
        stab(zone, (x, y, 1.0 * s), (x, y, 2.0 * s), 0.08 * s, rinde)
        kugel(zone, (x, y, 2.4 * s), 0.9 * s, laub, (1, 1, 0.85))


# Waldrand hinten und links
for x, y, s, n in [(-1.2, 3.6, 1.1, False), (0.4, 3.2, 1.25, True),
                   (2.0, 3.6, 1.1, True), (3.6, 2.8, 1.0, False), (-3.4, -0.6, 1.0, False),
                   (-3.0, -2.2, 1.15, True), (4.6, 1.4, 1.2, True), (1.2, 4.6, 1.3, True),
                   (-4.6, 4.2, 1.3, True)]:
    baum(x, y, s, n)

# TARP: zwei Bäume, Firstleine aus Paracord, Tarp als Dach schräg abgespannt
t1, t2 = (-1.6, 1.6), (0.6, 1.9)
for x, y in (t1, t2):
    stab("tarp", (x, y, 0), (x, y, 2.2), 0.1, rinde)
    kugel("tarp", (x, y, 2.6), 0.6, laub, (1, 1, 0.8))
stab("tarp", (t1[0], t1[1], 1.5), (t2[0], t2[1], 1.5), 0.01, schnur)
mx, my = (t1[0] + t2[0]) / 2, (t1[1] + t2[1]) / 2
a = math.atan2(t2[1] - t1[1], t2[0] - t1[0])
nx_, ny_ = -math.sin(a), math.cos(a)
# A-Dach: zwei Bahnen hängen 40° schräg von der Firstleine (z = 1,5)
for seite, kipp in ((1, -40), (-1, 40)):
    off, tief = 0.65 * math.cos(math.radians(40)), 0.65 * math.sin(math.radians(40))
    bahn = box("tarp", (mx + seite * nx_ * off, my + seite * ny_ * off, 1.5 - tief),
               (2.3, 1.3, 0.015), tarpm, 0.0)
    bahn.rotation_euler = (math.radians(kipp), 0, a)
    # Abspannleinen an den Ecken mit Heringen
    for k in (-1.05, 1.05):
        ex = mx + k * math.cos(a) + seite * nx_ * 1.0
        ey = my + k * math.sin(a) + seite * ny_ * 1.0
        stab("tarp", (ex, ey, 1.5 - 2 * tief), (ex + seite * nx_ * 0.5, ey + seite * ny_ * 0.5, 0.0), 0.007, schnur)
        stab("tarp", (ex + seite * nx_ * 0.5, ey + seite * ny_ * 0.5, 0.0),
             (ex + seite * nx_ * 0.5, ey + seite * ny_ * 0.5, 0.14), 0.015, W)

# SLEEP: unter dem Tarp Isomatte, Schlafsack, Wolldecke
box("sleep", (mx - 0.1, my - 0.05, 0.02), (1.8, 0.55, 0.03), matte, 0.01, rot=a)
box("sleep", (mx, my - 0.05, 0.1), (1.6, 0.5, 0.14), schlafsack, 0.06, rot=a)
kugel("sleep", (mx - 0.8, my - 0.15, 0.14), 0.18, schlafsack, (1, 1.4, 0.7))
box("sleep", (mx + 0.75, my - 1.25, 0.06), (0.5, 0.45, 0.1), decke, 0.04, rot=0.3)

# TENT: Kuppel-/Firstzelt rechts hinten
zx, zy = 2.2, 1.3
for s in (-1, 1):
    seite = box("tent", (zx + s * 0.38, zy, 0.48), (0.05, 1.7, 1.1), zeltgruen, 0.01)
    seite.rotation_euler = (0, math.radians(-s * 34), 0)
box("tent", (zx, zy, 0.015), (1.4, 1.9, 0.02), zeltorange, 0.01)
box("tent", (zx, zy - 0.86, 0.4), (0.5, 0.02, 0.7), M("Zelteingang", (0.1, 0.15, 0.08), 0.9), 0.0)
for s in (-1, 1):
    stab("tent", (zx + s * 0.75, zy - 0.95, 0.0), (zx + s * 0.95, zy - 1.2, 0.1), 0.01, stahl)

# FIRE: Steinkreis mit Tipi-Feuer, sicher auf freier Fläche
fx, fy = 0.4, -0.7
for a in range(12):
    ang = a * 2 * math.pi / 12
    kugel("fire", (fx + 0.42 * math.cos(ang), fy + 0.42 * math.sin(ang), 0.06), 0.11, stein, (1.2, 1, 0.8))
cyl("fire", (fx, fy, 0.0), 0.36, 0.02, asche, 32)
for a in range(7):
    ang = a * 2 * math.pi / 7
    stab("fire", (fx + 0.26 * math.cos(ang), fy + 0.26 * math.sin(ang), 0.02), (fx, fy, 0.55), 0.03, rinde, 7)
for a in range(6):
    ang = a * 1.1
    kugel("fire", (fx + 0.12 * math.cos(ang), fy + 0.12 * math.sin(ang), 0.05), 0.05, glut, (1, 1, 0.5))
for ox, oy, r, h in [(0, 0, 0.1, 0.45), (0.07, -0.05, 0.06, 0.3), (-0.07, 0.04, 0.06, 0.28)]:
    cyl("fire", (fx + ox, fy + oy, 0.04), r, h, flamme, 16, r2=0.0)
# Feuerholz-Vorrat daneben
for k in range(4):
    o = cyl("fire", (fx - 0.95, fy - 0.2 + k * 0.1, 0.06 + (k % 2) * 0.1), 0.05, 0.6, rinde, 8,
            rot=(0, math.radians(90), 0.2))
    o.location = (fx - 0.95, fy - 0.2 + k * 0.1, 0.06 + (k % 2) * 0.1)

# TOOLS: Baumstumpf mit Feuerstahl, Messer, Klappsäge, Paracord-Bündel
sx, sy = -0.9, -1.5
cyl("tools", (sx, sy, 0), 0.32, 0.45, rinde, 20)
cyl("tools", (sx, sy, 0.45), 0.3, 0.01, stirn, 20)
stab("tools", (sx - 0.15, sy - 0.05, 0.48), (sx + 0.05, sy - 0.1, 0.48), 0.012, M("Ferro", (0.25, 0.25, 0.27), 0.4, 0.8))
box("tools", (sx - 0.2, sy - 0.05, 0.48), (0.08, 0.035, 0.035), M("Griff", (0.9, 0.3, 0.05), 0.6), 0.01)
box("tools", (sx + 0.05, sy + 0.12, 0.475), (0.22, 0.03, 0.012), stahl, 0.003, rot=0.4)
box("tools", (sx - 0.08, sy + 0.18, 0.48), (0.12, 0.035, 0.025), schwarz, 0.005, rot=0.4)
bpy.ops.mesh.primitive_torus_add(major_radius=0.09, minor_radius=0.025, location=(sx + 0.15, sy - 0.12, 0.48))
o = bpy.context.active_object
o.data.materials.append(schnur)
szene_basis.link(o, "tools")
box("tools", (sx + 0.55, sy - 0.1, 0.03), (0.5, 0.06, 0.04), M("Saege", (0.9, 0.55, 0.05), 0.5), 0.01, rot=0.5)

# NAVIGATION: Karte und Kompass auf einem Stein
nx, ny = -1.95, -0.55
kugel("navigation", (nx, ny, 0.1), 0.28, stein, (1.3, 1.0, 0.55))
box("navigation", (nx, ny, 0.25), (0.36, 0.26, 0.005), papier, 0.0, rot=0.3)
cyl("navigation", (nx + 0.1, ny - 0.05, 0.25), 0.05, 0.02, M("Kompass", (0.2, 0.4, 0.8), 0.3), 20)

# WATER: Topf mit Filter am Bach
wx, wy = 2.3, -1.4
cyl("water", (wx, wy, 0.0), 0.15, 0.18, stahl, 24)
cyl("water", (wx + 0.3, wy + 0.1, 0.0), 0.05, 0.25, M("Filter", (0.2, 0.55, 0.85), 0.4), 16)

# TRAPS: Stellholz-Falle (Prinzip, nicht scharf) zwischen Wurzeln
px, py = -2.1, -2.0
box("traps", (px, py, 0.22), (0.5, 0.35, 0.07), stein, 0.04, rot_xyz=(0, math.radians(-25), 0.3))
stab("traps", (px - 0.15, py, 0.0), (px - 0.15, py, 0.26), 0.012, W)
stab("traps", (px - 0.3, py - 0.05, 0.02), (px + 0.05, py + 0.02, 0.15), 0.01, W)

# CAR: Auto am Waldweg, zurück
auto("car", -3.6, 3.7, math.radians(150), zonen={})

kamera(t=(0.0, 0.5, 1.1), ortho=8.6)
bpy.ops.object.light_add(type="SUN", location=(2, -2, 5))
sonne = bpy.context.active_object
szene_basis.link(sonne, "light")
sonne.data.energy = 2.6
sonne.data.angle = math.radians(10)
sonne.data.color = (1.0, 0.92, 0.78)
sonne.rotation_euler = (math.radians(55), 0, math.radians(30))
area("Fill", (2.5, -3, 2.5), 140, 5, (0.8, 0.9, 1.0), (0, 0.5, 0.8))
welt((0.55, 0.7, 0.85), 0.6)
render_einstellungen()
abschluss("Wald")
