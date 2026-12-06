"""Baut den Außenbereich (hinter der Tür nach draußen) in Blender 5.x.

Headless: blender -b --factory-startup -P build_draussen.py -- draussen.png
(oder mit dem Python-Modul bpy: python build_draussen.py -- draussen.png).
Zonen: woodpile (Holzunterstand), fire (Feuerschale mit Dreibein,
Feuertopf, Dutch Oven, Stockbrot), grill, generator, rainBarrel,
extinguisher, car (Auto in der Einfahrt, ragt rechts ins Bild).
"""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from szene_basis import (M, abschluss, area, box, cyl, kacheln, kamera,  # noqa: E402
                         kugel, neue_sammlung, rasen, render_einstellungen,
                         stab, welt, wood)

import bpy  # noqa: E402

neue_sammlung("Draussen")

W = wood("Holz", (0.30, 0.15, 0.06), (0.50, 0.28, 0.12))
Wd = wood("HolzDunkel", (0.16, 0.08, 0.03), (0.30, 0.16, 0.07))
Wg = wood("HolzGrau", (0.32, 0.27, 0.22), (0.45, 0.39, 0.32))
putz = M("Putz", (0.9, 0.84, 0.72), 0.9)
sockel = M("Sockel", (0.5, 0.47, 0.44), 0.9)
gras = rasen("Rasen")
pflaster = kacheln("Pflaster", (0.55, 0.53, 0.5), (0.62, 0.6, 0.56), (0.3, 0.28, 0.25), 3.0, 0.6, 0.3, 0.5)
schwarz = M("Gusseisen", (0.05, 0.05, 0.05), 0.55, 0.4)
stahl = M("Stahl", (0.7, 0.7, 0.72), 0.35, 1.0)
rost = M("Rost", (0.35, 0.16, 0.08), 0.8, 0.2)
glut = M("Glut", (1.0, 0.35, 0.05), 0.4, 0, 12.0)
flamme = M("Flamme", (1.0, 0.45, 0.08), 0.3, 0, 7.0)
asche = M("Asche", (0.25, 0.24, 0.23), 0.95)
rinde = M("Rinde", (0.25, 0.17, 0.1), 0.95)
stirn = M("Stirnholz", (0.78, 0.6, 0.38), 0.85)

# Boden: Wiese, gepflasterter Platz für das Feuer; Hauswand hinten, Zaun links
box("room", (0, -1.5, -0.03), (12, 9, 0.06), gras, 0)
box("room", (0.15, -0.1, 0.004), (2.3, 2.0, 0.012), pflaster, 0)
box("room", (1.5, 1.25, 1.3), (7.72, 0.1, 3.12), putz, 0)
box("room", (1.5, 1.19, 0.2), (7.72, 0.03, 0.4), sockel, 0)
zaun = Wg
for i in range(26):
    y = 1.15 - i * 0.18
    box("room", (-2.02, y, 0.65), (0.03, 0.15, 1.3), zaun, 0.004)
for z in (0.3, 1.05):
    box("room", (-1.99, -1.1, z), (0.03, 4.6, 0.08), Wd, 0.004)

# Tür zurück in die Vorratskammer, Stufe, Lampe
tuer = M("Tuer", (0.5, 0.58, 0.46), 0.5)
box("room", (0.15, 1.19, 1.0), (0.82, 0.05, 2.06), Wd, 0.005)
box("room", (0.15, 1.17, 1.0), (0.7, 0.04, 1.98), tuer, 0.006)
box("room", (0.15, 1.15, 1.45), (0.4, 0.01, 0.6), M("Glas", (1.0, 0.7, 0.35), 0.1, 0, 0.8), 0)
box("room", (0.4, 1.13, 1.02), (0.12, 0.04, 0.025), stahl, 0.006)
box("room", (0.15, 1.02, 0.04), (1.0, 0.36, 0.08), sockel, 0.01)
box("room", (0.15, 0.82, 0.006), (0.6, 0.4, 0.012), M("Matte", (0.3, 0.2, 0.12), 0.95), 0.004)
box("room", (0.68, 1.15, 2.2), (0.1, 0.08, 0.16), schwarz, 0.01)
# Fenster rechts der Tür
fenster = M("Fensterlicht", (0.45, 0.6, 0.75), 0.05, 0.0)
box("room", (1.7, 1.19, 1.5), (0.9, 0.04, 0.9), M("Rahmen", (0.95, 0.95, 0.93), 0.4), 0.005)
box("room", (1.7, 1.17, 1.5), (0.78, 0.01, 0.78), fenster, 0)
box("room", (1.7, 1.15, 1.5), (0.04, 0.02, 0.78), M("Rahmen", (0.95, 0.95, 0.93), 0.4), 0)

# EXTINGUISHER: Feuerlöscher an der Wand neben der Tür
rotl = M("Loescherrot", (0.75, 0.05, 0.03), 0.35)
box("extinguisher", (0.82, 1.18, 1.1), (0.16, 0.03, 0.06), schwarz, 0.005)
cyl("extinguisher", (0.82, 1.1, 0.62), 0.08, 0.5, rotl, 28)
kugel("extinguisher", (0.82, 1.1, 1.12), 0.08, rotl, (1, 1, 0.6))
cyl("extinguisher", (0.82, 1.1, 1.15), 0.025, 0.06, schwarz, 16)
stab("extinguisher", (0.82, 1.1, 1.2), (0.9, 1.02, 1.0), 0.012, schwarz)
box("extinguisher", (0.82, 1.015, 0.85), (0.1, 0.005, 0.12), M("Etikett", (0.95, 0.95, 0.9), 0.6), 0)

# RAINBARREL: Regentonne mit Deckel am Fallrohr
fall = M("Zink", (0.6, 0.62, 0.62), 0.35, 0.8)
stab("room", (-1.05, 1.17, 3.0), (-1.05, 1.17, 1.0), 0.05, fall, 20)
stab("room", (-1.05, 1.17, 1.0), (-1.05, 0.95, 0.85), 0.05, fall, 20)
tonne = M("Tonne", (0.18, 0.38, 0.2), 0.45)
cyl("rainBarrel", (-1.05, 0.8, 0.0), 0.3, 0.8, tonne, 36, r2=0.33)
cyl("rainBarrel", (-1.05, 0.8, 0.8), 0.345, 0.04, M("Tonne2", (0.12, 0.28, 0.14), 0.45), 36)
for z in (0.2, 0.55):
    cyl("rainBarrel", (-1.05, 0.8, z), 0.315 + z * 0.035, 0.04, M("Tonne2", (0.12, 0.28, 0.14), 0.45), 36)
cyl("rainBarrel", (-0.78, 0.8, 0.08), 0.03, 0.06, stahl, 12, rot=(0, math.radians(90), 0))

# WOODPILE: Holzunterstand am Zaun mit Paletten, Dach und Scheiten
ux, uy0, uy1 = -1.6, -1.55, 0.25
for y in (uy0, uy1):
    for x in (ux - 0.3, ux + 0.3):
        box("woodpile", (x, y, 0.8), (0.07, 0.07, 1.6 if x < ux else 1.45), W, 0.004)
box("woodpile", (ux, (uy0 + uy1) / 2, 0.08), (0.7, uy1 - uy0 + 0.1, 0.12), Wg, 0.006)
dach = M("Dachpappe", (0.22, 0.2, 0.2), 0.85)
box("woodpile", (ux, (uy0 + uy1) / 2, 1.58), (0.9, uy1 - uy0 + 0.35, 0.04), dach, 0.006,
    rot_xyz=(0, math.radians(-10), 0))
# Scheite: liegend gestapelt, Stirnseiten nach vorn (Richtung Kamera)
import random  # noqa: E402
random.seed(7)
for reihe in range(7):
    z = 0.2 + reihe * 0.17
    for k in range(10):
        y = uy0 + 0.1 + k * 0.17 + (0.085 if reihe % 2 else 0)
        if y > uy1 - 0.06:
            continue
        r = 0.07 + random.random() * 0.015
        o = cyl("woodpile", (ux - 0.27, y, z), r, 0.56, rinde, 7, rot=(0, math.radians(90), 0))
        o.location = (ux - 0.27 + 0.28, y, z)
        o.rotation_euler = (random.random() * 0.6, math.radians(90), 0)
        cyl("woodpile", (ux + 0.285, y, z - 0.0), r * 0.92, 0.012, stirn, 7,
            rot=(o.rotation_euler[0], math.radians(90), 0)).location = (ux + 0.285, y, z)
# Hackklotz mit Beil und Feuchtemessgerät
cyl("woodpile", (-1.05, -1.15, 0.0), 0.2, 0.42, rinde, 20)
cyl("woodpile", (-1.05, -1.15, 0.42), 0.19, 0.012, stirn, 20)
stab("woodpile", (-1.1, -1.1, 0.43), (-1.32, -0.95, 0.75), 0.018, W)
box("woodpile", (-1.06, -1.13, 0.46), (0.03, 0.12, 0.1), stahl, 0.004, rot=0.6)
box("woodpile", (-0.95, -1.25, 0.44), (0.07, 0.12, 0.03), M("Messgeraet", (0.95, 0.7, 0.1), 0.4), 0.006, rot=0.3)

# FIRE: Feuerschale auf dem Pflaster, Dreibein mit Feuertopf, Dutch Oven
fx, fy = 0.05, -0.35
for a in range(3):
    ang = a * 2 * math.pi / 3 + 0.3
    stab("fire", (fx + 0.32 * math.cos(ang), fy + 0.32 * math.sin(ang), 0.0),
         (fx + 0.22 * math.cos(ang), fy + 0.22 * math.sin(ang), 0.2), 0.018, schwarz)
cyl("fire", (fx, fy, 0.18), 0.22, 0.12, rost, 40, r2=0.42)
cyl("fire", (fx, fy, 0.24), 0.36, 0.02, asche, 40)
for a in range(5):
    ang = a * 2 * math.pi / 5
    stab("fire", (fx + 0.25 * math.cos(ang), fy + 0.25 * math.sin(ang), 0.27),
         (fx + 0.05 * math.cos(ang), fy + 0.05 * math.sin(ang), 0.36), 0.04, rinde, 7)
for a in range(9):
    ang = a * 0.7
    kugel("fire", (fx + 0.16 * math.cos(ang), fy + 0.16 * math.sin(ang), 0.27), 0.045, glut, (1, 1, 0.5))
for ox, oy, r, h in [(0, 0, 0.08, 0.32), (0.06, -0.05, 0.05, 0.22), (-0.06, 0.03, 0.05, 0.2)]:
    cyl("fire", (fx + ox, fy + oy, 0.26), r, h, flamme, 16, r2=0.0)
# Dreibein und Kessel an der Kette
spitze = (fx, fy, 1.55)
for a in range(3):
    ang = a * 2 * math.pi / 3 + 0.9
    stab("fire", (fx + 0.7 * math.cos(ang), fy + 0.7 * math.sin(ang), 0.0), spitze, 0.02, schwarz)
stab("fire", spitze, (fx, fy, 0.95), 0.008, stahl)
cyl("fire", (fx, fy, 0.68), 0.19, 0.22, schwarz, 32, r2=0.21)
cyl("fire", (fx, fy, 0.9), 0.215, 0.025, schwarz, 32)
stab("fire", (fx - 0.2, fy, 0.9), (fx, fy, 0.96), 0.006, stahl)
stab("fire", (fx + 0.2, fy, 0.9), (fx, fy, 0.96), 0.006, stahl)
# Dutch Oven mit Glut oben und unten, auf eigener Platte
dx, dy = 0.75, -1.1
box("fire", (dx, dy, 0.02), (0.6, 0.6, 0.03), sockel, 0.004)
for a in range(6):
    ang = a * 2 * math.pi / 6
    kugel("fire", (dx + 0.12 * math.cos(ang), dy + 0.12 * math.sin(ang), 0.045), 0.035, glut, (1, 1, 0.6))
for a in range(3):
    ang = a * 2 * math.pi / 3
    stab("fire", (dx + 0.13 * math.cos(ang), dy + 0.13 * math.sin(ang), 0.03),
         (dx + 0.13 * math.cos(ang), dy + 0.13 * math.sin(ang), 0.1), 0.012, schwarz)
cyl("fire", (dx, dy, 0.1), 0.2, 0.17, schwarz, 32)
cyl("fire", (dx, dy, 0.27), 0.21, 0.03, schwarz, 32)
for a in range(8):
    ang = a * 2 * math.pi / 8 + 0.2
    kugel("fire", (dx + 0.15 * math.cos(ang), dy + 0.15 * math.sin(ang), 0.315), 0.03, glut, (1, 1, 0.6))
stab("fire", (dx - 0.2, dy, 0.24), (dx + 0.2, dy, 0.24), 0.008, stahl)
# Stockbrot: Stöcke mit Teig, im Eimer an die Bank gelehnt; Löscheimer
for a in range(3):
    x0 = -0.35 + a * 0.12
    stab("fire", (x0, -1.42, 0.45), (x0 + 0.05, -0.75, 0.62), 0.012, W)
    kugel("fire", (x0 + 0.045, -0.8, 0.61), 0.032, M("Teig", (0.95, 0.82, 0.55), 0.8), (1, 2.4, 1))
eimer = M("Eimer", (0.6, 0.62, 0.64), 0.4, 0.8)
cyl("fire", (-0.6, -0.25, 0.0), 0.13, 0.28, eimer, 28, r2=0.16)
cyl("fire", (-0.6, -0.25, 0.25), 0.145, 0.01, M("Wasser", (0.45, 0.7, 0.9), 0.1), 28)
# Bank zum Sitzen
for x in (-0.55, 0.15):
    box("fire", (x, -1.45, 0.2), (0.08, 0.3, 0.4), Wg, 0.004)
box("fire", (-0.2, -1.45, 0.42), (0.95, 0.32, 0.05), W, 0.006)

# GRILL: Gasgrill an der Hauswand rechts, Gasflasche daneben
gx, gy = 1.35, 0.6
grillm = M("Grill", (0.12, 0.13, 0.14), 0.4, 0.5)
box("grill", (gx, gy, 0.45), (0.9, 0.5, 0.06), grillm, 0.01)
for dx_ in (-0.4, 0.4):
    for dy_ in (-0.2, 0.2):
        box("grill", (gx + dx_, gy + dy_, 0.22), (0.04, 0.04, 0.44), stahl, 0.004)
box("grill", (gx, gy, 0.12), (0.84, 0.44, 0.02), stahl, 0.003)
box("grill", (gx - 0.1, gy, 0.6), (0.6, 0.46, 0.26), grillm, 0.03)
cyl("grill", (gx - 0.1, gy, 0.72), 0.23, 0.6, grillm, 32, rot=(0, math.radians(90), 0)).location = (gx - 0.4, gy, 0.73)
box("grill", (gx + 0.33, gy, 0.5), (0.22, 0.44, 0.02), stahl, 0.003)
for a in range(3):
    cyl("grill", (gx - 0.25 + a * 0.12, gy - 0.24, 0.55), 0.022, 0.02, stahl, 16, rot=(math.radians(90), 0, 0))
gasfl = M("Gasflasche", (0.2, 0.35, 0.6), 0.35)
cyl("grill", (gx + 0.62, gy + 0.05, 0.0), 0.15, 0.5, gasfl, 28)
kugel("grill", (gx + 0.62, gy + 0.05, 0.5), 0.15, gasfl, (1, 1, 0.5))
cyl("grill", (gx + 0.62, gy + 0.05, 0.55), 0.06, 0.08, stahl, 16)

# GENERATOR: Aggregat vorn rechts mit Rahmen und Benzinkanister
ax, ay = 1.75, -0.45
gen = M("Aggregat", (0.85, 0.6, 0.08), 0.4)
box("generator", (ax, ay, 0.28), (0.55, 0.4, 0.36), gen, 0.03)
box("generator", (ax - 0.1, ay - 0.205, 0.3), (0.2, 0.01, 0.16), schwarz, 0.004)
for x in (ax - 0.32, ax + 0.32):
    stab("generator", (x, ay - 0.22, 0.05), (x, ay - 0.22, 0.55), 0.018, schwarz)
    stab("generator", (x, ay + 0.22, 0.05), (x, ay + 0.22, 0.55), 0.018, schwarz)
    stab("generator", (x, ay - 0.22, 0.55), (x, ay + 0.22, 0.55), 0.018, schwarz)
for y in (ay - 0.22, ay + 0.22):
    stab("generator", (ax - 0.32, y, 0.55), (ax + 0.32, y, 0.55), 0.018, schwarz)
    stab("generator", (ax - 0.32, y, 0.05), (ax + 0.32, y, 0.05), 0.018, schwarz)
kan = M("Kanister", (0.75, 0.08, 0.05), 0.45)
box("generator", (ax + 0.55, ay + 0.2, 0.22), (0.16, 0.32, 0.44), kan, 0.03)
box("generator", (ax + 0.55, ay + 0.3, 0.47), (0.05, 0.05, 0.06), schwarz, 0.01)

# CAR: Auto in der Einfahrt rechts vorn, Heck zur Kamera
from auto_modell import auto  # noqa: E402
AX, AY = 4.2, -0.5
box("room", (AX, AY, 0.003), (2.6, 5.5, 0.006), pflaster, 0)
auto("car", AX, AY)

# Etwas weiter weg als früher, damit das Auto rechts ins Bild ragt
kamera(t=(1.0, -0.4, 0.8), ortho=7.4)
bpy.ops.object.light_add(type="SUN", location=(2, -2, 5))
sonne = bpy.context.active_object
for c in sonne.users_collection:
    c.objects.unlink(sonne)
from szene_basis import col  # noqa: E402
col.objects.link(sonne)
sonne["zone"] = "light"
sonne.data.energy = 3.2
sonne.data.angle = math.radians(8)
sonne.data.color = (1.0, 0.93, 0.8)
sonne.rotation_euler = (math.radians(50), 0, math.radians(35))
area("Fill", (2.5, -3, 2.5), 120, 4, (0.8, 0.88, 1.0), (0, 0.5, 0.8))
welt((0.62, 0.75, 0.95), 0.7)
render_einstellungen()
abschluss("Draußen")
