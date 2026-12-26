"""Kleine Bilder der fertigen Gerichte für die Rezepte, Blender 5.x.

python build_rezepte.py -- <zielordner> [rezept-id …]
(mit dem Python-Modul bpy; ohne ids werden alle Rezepte gerendert). Danach
macht rezepte_zu_webp.py daraus app/assets/recipes/<id>.webp.

Gleiches Licht und gleiche Kamerarichtung wie in den Räumen; Maße hier in
Dezimetern statt Metern, damit Glas und Topf den Bildausschnitt füllen.
"""

import math
import os
import random
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from szene_basis import (M, area, box, cyl, glas, kamera, kugel, link,  # noqa: E402
                         neue_sammlung, principled, render_einstellungen, sc,
                         stab, welt, wood)

Z = "gericht"
rnd = random.Random(1)


# --- Werkstoffe -----------------------------------------------------------

def stoff(name, c1, c2, scale=6.0, rough=0.6, bump=0.0, coat=0.0):
    """Zweifarbiges Rauschen mit Relief: Teig, Mus, Eintopf, Erde."""
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    b = principled(m)
    nt = m.node_tree
    tc = nt.nodes.new("ShaderNodeTexCoord")
    ns = nt.nodes.new("ShaderNodeTexNoise")
    ns.inputs["Scale"].default_value = scale
    ns.inputs["Detail"].default_value = 6
    cr = nt.nodes.new("ShaderNodeValToRGB")
    cr.color_ramp.elements[0].position = 0.35
    cr.color_ramp.elements[1].position = 0.65
    cr.color_ramp.elements[0].color = (*c1, 1)
    cr.color_ramp.elements[1].color = (*c2, 1)
    nt.links.new(tc.outputs["Object"], ns.inputs["Vector"])
    nt.links.new(ns.outputs["Fac"], cr.inputs["Fac"])
    nt.links.new(cr.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough
    b.inputs["Coat Weight"].default_value = coat
    if bump:
        bp = nt.nodes.new("ShaderNodeBump")
        bp.inputs["Strength"].default_value = bump
        bp.inputs["Distance"].default_value = 0.05
        nt.links.new(ns.outputs["Fac"], bp.inputs["Height"])
        nt.links.new(bp.outputs["Normal"], b.inputs["Normal"])
    return m


def dielen(name, c1, c2):
    """Tischplatte: Maserung entlang der Bretter."""
    m = stoff(name, c1, c2, 3.0, 0.55)
    nt = m.node_tree
    if not any(n.type == "MAPPING" for n in nt.nodes):
        tc = next(n for n in nt.nodes if n.type == "TEX_COORD")
        ns = next(n for n in nt.nodes if n.type == "TEX_NOISE")
        mp = nt.nodes.new("ShaderNodeMapping")
        mp.inputs["Scale"].default_value = (0.35, 5.0, 1.0)
        nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
        nt.links.new(mp.outputs["Vector"], ns.inputs["Vector"])
    return m


def werkstoffe():
    g = globals()
    g["W"] = wood("Holz", (0.30, 0.15, 0.06), (0.50, 0.28, 0.12))
    g["Wd"] = dielen("TischHolz", (0.13, 0.055, 0.02), (0.27, 0.13, 0.05))
    g["Wh"] = wood("HolzHell", (0.55, 0.36, 0.18), (0.72, 0.50, 0.28), (6, 0.6, 1))
    g["eisen"] = M("Gusseisen", (0.035, 0.035, 0.038), 0.45, 0.4)
    g["stahl"] = M("Stahl", (0.75, 0.75, 0.77), 0.3, 1.0)
    g["creme"] = M("Steingut", (0.90, 0.86, 0.76), 0.35)
    g["blau"] = M("EmailleBlau", (0.10, 0.22, 0.38), 0.3)
    g["gummi"] = M("Gummiring", (0.85, 0.28, 0.08), 0.6)
    g["klar"] = glas("Glas", (0.93, 0.97, 0.97))
    principled(g["klar"]).inputs["Transmission Weight"].default_value = 1.0
    principled(g["klar"]).inputs["IOR"].default_value = 1.12
    g["tuch"] = stoff("Leinen", (0.62, 0.66, 0.60), (0.74, 0.77, 0.70), 40, 0.95, 0.3)
    g["gruen"] = M("Kraut", (0.13, 0.33, 0.07), 0.7)
    g["kruste"] = stoff("Kruste", (0.42, 0.18, 0.05), (0.75, 0.45, 0.17), 4, 0.7, 0.5)
    g["mehl"] = M("Mehl", (0.94, 0.90, 0.82), 0.95)
    g["glut"] = M("Glut", (1.0, 0.20, 0.01), 0.4, 0, 2.6)
    g["flamme"] = M("Flamme", (1.0, 0.40, 0.02), 0.3, 0, 2.6)
    g["erde"] = stoff("Erde", (0.10, 0.07, 0.04), (0.22, 0.16, 0.09), 3, 0.95, 0.8)
    g["stein"] = stoff("Stein", (0.28, 0.27, 0.25), (0.45, 0.43, 0.40), 3, 0.9, 0.6)
    g["asche"] = stoff("Asche", (0.09, 0.08, 0.08), (0.30, 0.28, 0.26), 5, 0.95, 0.8)


# --- Bausteine ------------------------------------------------------------

def dreh(loc, profil, m, seg=48):
    """Drehkörper aus (Radius, Höhe)-Punkten: Töpfe, Schalen, Gläser."""
    v, f = [], []
    for r, h in profil:
        for i in range(seg):
            a = 2 * math.pi * i / seg
            v.append((r * math.cos(a), r * math.sin(a), h))
    for k in range(len(profil) - 1):
        for i in range(seg):
            j = (i + 1) % seg
            f.append((k * seg + i, k * seg + j, (k + 1) * seg + j, (k + 1) * seg + i))
    me = bpy.data.meshes.new("dreh")
    me.from_pydata(v, [], f)
    me.shade_smooth()
    o = bpy.data.objects.new("dreh", me)
    sc.collection.objects.link(o)
    o.location = loc
    o.data.materials.append(m)
    return link(o, Z)


def tisch(tuchlage=True):
    box("room", (0, 0, -0.1), (14, 14, 0.2), Wd, 0)
    for i in range(-6, 7):
        box("room", (0, i * 1.1, 0.0), (14, 0.02, 0.012), M("Fuge", (0.04, 0.02, 0.01), 0.9), 0)
    if tuchlage:
        box("room", (-0.35, -0.15, 0.015), (3.1, 2.5, 0.03), tuch, 0.012, rot=0.35)


def lager(steine=True):
    """Feuerstelle: Erde, Steinkreis, Glut und kleine Flammen."""
    box("room", (0, 0, -0.1), (14, 14, 0.2), erde, 0)
    if steine:
        for i in range(13):
            a = i * 2 * math.pi / 13
            kugel("room", (1.62 * math.cos(a), 1.62 * math.sin(a), 0.1),
                  rnd.uniform(0.27, 0.34), stein, (1, rnd.uniform(0.75, 1), 0.75)).rotation_euler[2] = a
    cyl("room", (0, 0, 0), 1.45, 0.03, asche, 40)
    for _ in range(38):
        a, r = rnd.uniform(0, 6.28), rnd.uniform(0, 1.25)
        o = box("room", (r * math.cos(a), r * math.sin(a), 0.07), (0.2, 0.15, 0.12),
                glut if rnd.random() < 0.45 else asche, 0.03)
        o.rotation_euler = (rnd.random(), rnd.random(), rnd.random() * 3)


def flammen(n=9, r=0.85, h=0.55):
    for i in range(n):
        a = i * 2 * math.pi / n + 0.2
        k = h * rnd.uniform(0.6, 1.1)
        for d, kk in ((0.0, k), (0.13, k * 0.6), (-0.13, k * 0.7)):
            o = dreh((r * math.cos(a) + d, r * math.sin(a) + abs(d) * 0.5, 0.05),
                     [(0.05, 0), (0.12, 0.13 * kk), (0.135, 0.28 * kk), (0.10, 0.5 * kk), (0.05, 0.75 * kk), (0, kk)], flamme, 16)
            o.rotation_euler = (rnd.uniform(-0.12, 0.12), rnd.uniform(-0.15, 0.15), 0)


def brett(loc=(0, 0, 0.03), size=(2.6, 1.8, 0.1), rot=0.25):
    return box(Z, (loc[0], loc[1], loc[2] + size[2] / 2), size, Wh, 0.04, rot=rot)


def glasdose(x, y, inhalt, h=1.35, r=0.46, fuell=0.86, stuecke=None, n=0, gr=0.13, form=(1, 1, 1)):
    """Einmachglas: Inhalt sichtbar, Gummiring, Glasdeckel mit Klammern."""
    b = 0.03
    dreh((x, y, b), [(0, 0.0), (r - 0.04, 0.0), (r, 0.06), (r, h * 0.8), (r * 0.86, h * 0.93), (r * 0.86, h)], klar)
    cyl(Z, (x, y, b + 0.02), r - 0.035, h * fuell - 0.1, inhalt, 48)
    # Stücke schauen nur knapp aus dem Sud, nie durch das Glas.
    tief = r - 0.01 - gr * form[0]
    for _ in range(n):
        a = rnd.uniform(-2.7, 0.9)
        z = b + rnd.uniform(gr, h * fuell - 0.1 - gr)
        o = kugel(Z, (x + tief * math.cos(a), y + tief * math.sin(a), z), gr, stuecke, form)
        o.rotation_euler = (rnd.uniform(-0.5, 0.5), rnd.uniform(-0.5, 0.5), a)
    cyl(Z, (x, y, b + h), r * 0.93, 0.05, gummi, 48)
    dreh((x, y, b + h + 0.05), [(r * 0.93, 0), (r * 0.93, 0.07), (r * 0.8, 0.12), (0, 0.12)], klar)
    cyl(Z, (x, y, b + h + 0.05), r * 0.6, 0.05, creme, 32)
    for a in (-0.4, math.pi - 0.4):
        ca, sa = math.cos(a), math.sin(a)
        box(Z, (x + r * 0.9 * ca, y + r * 0.9 * sa, b + h + 0.06), (0.09, 0.16, 0.2), stahl, 0.02, rot=a)


def schale(x, y, inhalt, m=None, r=0.95, h=0.62, z=0.03, stand=0.8):
    m = m or creme
    dreh((x, y, z), [(0, 0), (r * 0.5, 0), (r * 0.52, 0.05), (r * 0.85, h * 0.45), (r, h),
                     (r * 0.95, h + 0.01), (r * 0.8, h * 0.5), (0, h * 0.3)], m)
    f = z + h * stand
    rr = r * (0.8 + 0.15 * (stand - 0.5) / 0.5)
    dreh((x, y, f), [(0, 0.05), (rr * 0.6, 0.035), (rr, 0)], inhalt)
    return f, rr * 0.85


def topf(x, y, inhalt, r=1.05, h=0.95, z=0.03, stand=0.8, griffe=True, buegel=False):
    """Offener Gusseisentopf, gefüllt."""
    dreh((x, y, z), [(0, 0), (r * 0.86, 0), (r, 0.12), (r, h), (r * 1.04, h), (r * 1.04, h + 0.05),
                     (r * 0.93, h + 0.05), (r * 0.93, 0.15), (0, 0.1)], eisen)
    if griffe:
        for a in (0.15, math.pi + 0.15):
            box(Z, (x + r * 1.1 * math.cos(a), y + r * 1.1 * math.sin(a), z + h * 0.8), (0.24, 0.5, 0.08), eisen, 0.03, rot=a)
    if buegel:
        p = [(x + r * 1.05 * math.cos(t), y, z + h + r * 0.95 * math.sin(t)) for t in
             [math.pi * i / 16 for i in range(17)]]
        for a, b in zip(p, p[1:]):
            stab(Z, a, b, 0.025, eisen)
    f = z + h * stand
    dreh((x, y, f), [(0, 0.05), (r * 0.6, 0.035), (r * 0.94, 0)], inhalt)
    return f, r * 0.82


def pfanne(x, y, z=0.03, r=1.2, stiel=0.55):
    dreh((x, y, z), [(0, 0), (r * 0.88, 0), (r, 0.24), (r * 0.96, 0.25), (r * 0.85, 0.05), (0, 0.05)], eisen)
    a = stiel
    box(Z, (x + (r + 0.5) * math.cos(a), y + (r + 0.5) * math.sin(a), z + 0.2), (1.1, 0.2, 0.07), eisen, 0.03, rot=a)
    return z + 0.05


def streu(f, r, m, n, gr, form=(1, 1, 1), kante=False, x=0, y=0, tief=0.3):
    """Stücke auf der Oberfläche: Bohnen, Kräuter, Kartoffelwürfel."""
    for _ in range(n):
        a, q = rnd.uniform(0, 6.28), r * math.sqrt(rnd.random())
        p = (x + q * math.cos(a), y + q * math.sin(a), f + gr * form[2] * (1 - tief))
        g = gr * rnd.uniform(0.8, 1.15)
        o = box(Z, p, (2 * g * form[0], 2 * g * form[1], 2 * g * form[2]), m, g * 0.35) if kante \
            else kugel(Z, p, g, m, form)
        o.rotation_euler = (rnd.uniform(-0.35, 0.35), rnd.uniform(-0.35, 0.35), rnd.uniform(0, 6.28))


def loeffel(x, y, rot=0.6, z=0.07):
    o = kugel(Z, (x, y, z + 0.03), 0.17, Wh, (1.35, 0.95, 0.35))
    o.rotation_euler[2] = rot
    stab(Z, (x + 0.15 * math.cos(rot), y + 0.15 * math.sin(rot), z + 0.03),
         (x + 1.35 * math.cos(rot), y + 1.35 * math.sin(rot), z + 0.05), 0.045, Wh)


def dreibein():
    spitze = (0, 0, 3.9)
    for a in (0.2, 2.3, 4.4):
        stab(Z, (1.95 * math.cos(a), 1.95 * math.sin(a), 0), (spitze[0], spitze[1], spitze[2] + 0.1), 0.05, W)
    stab(Z, (0, 0, 2.62), spitze, 0.02, stahl)


def kohlen_auf_deckel(z, r):
    for _ in range(16):
        a, q = rnd.uniform(0, 6.28), r * math.sqrt(rnd.random())
        o = box(Z, (q * math.cos(a), q * math.sin(a), z), (0.2, 0.16, 0.12), glut if rnd.random() < 0.4 else asche, 0.04)
        o.rotation_euler = (rnd.random() * 0.4, rnd.random() * 0.4, rnd.random() * 3)


def apfel(x, y, r=0.36, m=None, z=0.03):
    m = m or stoff("Apfel", (0.62, 0.05, 0.03), (0.75, 0.38, 0.07), 1.6, 0.3, coat=0.5)
    kugel(Z, (x, y, z + r * 0.9), r, m, (1, 1, 0.9))
    stab(Z, (x, y, z + r * 1.65), (x + 0.04, y, z + r * 2.1), 0.02, Wd)


def riegel(m, belag, n, farben):
    brett()
    for i in range(3):
        for j in range(2):
            x, y = -0.75 + i * 0.72, -0.35 + j * 0.78
            o = box(Z, (x, y, 0.24), (0.55, 0.68, 0.22), m, 0.05, rot=0.25 + rnd.uniform(-0.05, 0.05))
            for _ in range(n):
                k = kugel(Z, (x + rnd.uniform(-0.22, 0.22), y + rnd.uniform(-0.28, 0.28), 0.355),
                          rnd.uniform(0.035, 0.06), rnd.choice(farben), (1.3, 0.8, 0.5))
                k.rotation_euler[2] = rnd.uniform(0, 3)
    o = box(Z, (0.05, 0.02, 0.46), (0.55, 0.68, 0.22), m, 0.05, rot=0.7)
    for _ in range(n):
        k = kugel(Z, (0.05 + rnd.uniform(-0.2, 0.2), 0.02 + rnd.uniform(-0.24, 0.24), 0.575),
                  rnd.uniform(0.035, 0.06), rnd.choice(farben), (1.3, 0.8, 0.5))
        k.rotation_euler[2] = rnd.uniform(0, 3)


# --- Gerichte -------------------------------------------------------------

def pears():
    tisch()
    sirup = M("Birnensirup", (0.78, 0.50, 0.12), 0.25)
    birne = M("Birnenhaelfte", (0.90, 0.72, 0.30), 0.4)
    for x, y in ((-0.62, 0.45), (0.45, 0.2)):
        glasdose(x, y, sirup, stuecke=birne, n=11, gr=0.2, form=(0.6, 0.8, 1.15))
    haut = stoff("Birne", (0.42, 0.50, 0.08), (0.72, 0.62, 0.14), 2, 0.4)
    for x, y in ((-0.55, -0.75), (1.35, -0.35)):
        dreh((x, y, 0.03), [(0, 0.02), (0.14, 0), (0.28, 0.1), (0.345, 0.27), (0.32, 0.43), (0.23, 0.6),
                            (0.17, 0.74), (0.14, 0.86), (0.08, 0.94), (0, 0.95)], haut)
        stab(Z, (x, y, 0.95), (x + 0.06, y, 1.14), 0.022, Wd)


def applesauce():
    tisch()
    mus = stoff("Apfelmus", (0.78, 0.55, 0.20), (0.88, 0.70, 0.33), 7, 0.5, 0.2)
    glasdose(-0.6, 0.45, mus)
    glasdose(0.42, 0.65, mus)
    f, r = schale(0.35, -0.65, mus, r=0.62, h=0.4)
    kugel(Z, (0.35, -0.65, f + 0.02), 0.2, mus, (1.2, 1, 0.5))
    apfel(-0.75, -0.7)
    apfel(1.4, -0.05, 0.33)


def plum_butter():
    tisch()
    mus = stoff("Pflaumenmus", (0.09, 0.012, 0.03), (0.19, 0.03, 0.05), 6, 0.25, 0.3, 0.6)
    glasdose(-0.45, 0.5, mus, h=1.1)
    glasdose(0.6, 0.45, mus, h=1.1)
    pfl = stoff("Pflaume", (0.09, 0.03, 0.16), (0.20, 0.07, 0.25), 3, 0.45)
    for x, y, a in ((-1.05, -0.5, 0.3), (-0.55, -0.85, 1.2), (1.45, -0.1, 2.0)):
        kugel(Z, (x, y, 0.27), 0.25, pfl, (1.25, 0.95, 0.95)).rotation_euler[2] = a
    o = box(Z, (0.45, -0.75, 0.1), (0.85, 0.75, 0.14), kruste, 0.06, rot=0.3)
    kugel(Z, (0.45, -0.75, 0.17), 0.33, mus, (1.05, 0.9, 0.22))


def pickles():
    tisch()
    lake = M("Gurkenlake", (0.42, 0.44, 0.14), 0.25)
    gurke = stoff("Gurke", (0.10, 0.20, 0.03), (0.26, 0.36, 0.08), 5, 0.4, 0.4)
    for x, y in ((-0.6, 0.4), (0.5, 0.35)):
        glasdose(x, y, lake, stuecke=gurke, n=11, gr=0.17, form=(0.7, 0.8, 1.9))
    for x, y, a in ((-0.55, -0.7, 0.4), (0.3, -0.8, 0.9)):
        kugel(Z, (x, y, 0.18), 0.17, gurke, (2.2, 0.9, 0.9)).rotation_euler[2] = a
    for i in range(7):
        a = i * 0.5
        stab(Z, (1.15, -0.55, 0.05), (1.15 + 0.6 * math.cos(a), -0.55 + 0.6 * math.sin(a), 0.1), 0.012, gruen)
        streu(0.09, 0.09, gruen, 5, 0.035, x=1.15 + 0.6 * math.cos(a), y=-0.55 + 0.6 * math.sin(a))


hafer = lambda: stoff("Hafer", (0.55, 0.36, 0.15), (0.82, 0.64, 0.36), 14, 0.85, 0.9)  # noqa: E731
kern = lambda: [M("Nuss", (0.55, 0.33, 0.13), 0.6), M("Kern", (0.80, 0.74, 0.58), 0.6),  # noqa: E731
                M("Rosine", (0.10, 0.03, 0.03), 0.5)]


def no_bake_bars():
    tisch()
    riegel(hafer(), None, 9, kern())


def pan_bars():
    tisch()
    b = pfanne(0, 0.05)
    kn = stoff("KnusperHafer", (0.42, 0.22, 0.06), (0.74, 0.48, 0.18), 13, 0.7, 0.9)
    for i in range(3):
        for j in range(3):
            x, y = -0.5 + i * 0.5, -0.5 + j * 0.5
            if (i, j) in ((0, 0), (2, 2)):
                continue
            box(Z, (x, y + 0.05, b + 0.1), (0.44, 0.44, 0.2), kn, 0.05)
            for _ in range(6):
                kugel(Z, (x + rnd.uniform(-0.17, 0.17), y + 0.05 + rnd.uniform(-0.17, 0.17), b + 0.2), 0.045, rnd.choice(kern()), (1.3, 0.8, 0.5))


def baked_bars():
    tisch(False)
    box(Z, (0, 0, 0.05), (3.0, 2.2, 0.06), stahl, 0.03, rot=0.2)
    box(Z, (0, 0, 0.09), (2.8, 2.0, 0.02), M("Backpapier", (0.88, 0.84, 0.74), 0.9), 0.005, rot=0.2)
    g = stoff("GebackenHafer", (0.34, 0.16, 0.05), (0.66, 0.42, 0.17), 13, 0.75, 0.9)
    f = [M("Dattel", (0.18, 0.07, 0.03), 0.5)] + kern()
    c, s_ = math.cos(0.2), math.sin(0.2)
    for i in range(4):
        for j in range(2):
            u, v = -1.0 + i * 0.66, -0.47 + j * 0.92
            x, y = u * c - v * s_, u * s_ + v * c
            box(Z, (x, y, 0.21), (0.56, 0.82, 0.22), g, 0.05, rot=0.2 + rnd.uniform(-0.03, 0.03))
            for _ in range(10):
                kugel(Z, (x + rnd.uniform(-0.2, 0.2), y + rnd.uniform(-0.3, 0.3), 0.325), rnd.uniform(0.035, 0.06), rnd.choice(f), (1.3, 0.8, 0.5))


def hardtack():
    tisch()
    brett()
    zw = stoff("Zwieback", (0.70, 0.50, 0.26), (0.86, 0.70, 0.44), 3, 0.85, 0.25)
    loch = M("Loch", (0.30, 0.17, 0.07), 0.9)

    def keks(x, y, z, rot):
        box(Z, (x, y, z), (0.8, 0.8, 0.14), zw, 0.03, rot=rot)
        for i in range(4):
            for j in range(4):
                u, v = -0.27 + i * 0.18, -0.27 + j * 0.18
                cyl(Z, (x + u * math.cos(rot) - v * math.sin(rot), y + u * math.sin(rot) + v * math.cos(rot), z + 0.066), 0.024, 0.008, loch, 12)
    for k in range(4):
        keks(-0.55, 0.2, 0.21 + k * 0.15, 0.2 + k * 0.12)
    keks(0.55, 0.35, 0.21, 0.1)
    keks(0.62, 0.28, 0.36, 0.45)
    keks(0.25, -0.62, 0.21, 0.3)


def stick_bread():
    lager()
    flammen(7, 0.5, 0.9)
    teig = stoff("Stockbrot", (0.55, 0.28, 0.08), (0.88, 0.66, 0.34), 3, 0.75, 0.4)
    for k, (a, ende) in enumerate((((-2.1, -1.3, 0.55), (0.35, -0.25, 1.75)), ((2.2, -1.0, 0.5), (0.3, 0.35, 1.9)))):
        stab(Z, a, ende, 0.05, W)
        for i in range(34):
            t = 0.52 + i * 0.0132
            p = [a[j] + (ende[j] - a[j]) * t for j in range(3)]
            w = i * 0.75
            kugel(Z, (p[0], p[1] + 0.09 * math.cos(w), p[2] + 0.09 * math.sin(w)), 0.115, teig)


def laib(x, y, z, r=0.85, h=0.6):
    kugel(Z, (x, y, z), r, kruste, (1, 1, h))
    for i in range(-1, 2):
        kerbe(x, y, z, r, h, 0.35, i * 0.34, 0.5, mehl, 0.05)


def kerbe(x, y, z, r, h, richtung, versatz, laenge, m, dicke):
    """Einschnitt, der der Wölbung eines Laibs folgt (Kugelkette)."""
    for i in range(41):
        u, v = laenge * (i / 20 - 1), versatz
        ca, sa = math.cos(richtung), math.sin(richtung)
        k = math.sqrt(max(0, 1 - u * u - v * v))
        d = dicke * math.sqrt(max(0.05, 1 - (i / 20 - 1) ** 2))
        kugel(Z, (x + r * (v * ca - u * sa), y + r * (v * sa + u * ca), z + r * h * k), d, m, (1, 1, 0.3))


def dutch_oven_bread():
    tisch()
    topf(0, 0.1, eisen, stand=0.2)
    laib(0, 0.1, 0.62, 0.88, 0.62)


def dutch_oven_chili():
    tisch()
    e = stoff("Chili", (0.30, 0.04, 0.015), (0.50, 0.10, 0.03), 5, 0.35, 0.6, 0.4)
    f, r = topf(0, 0.1, e)
    streu(f, r, M("Kidneybohne", (0.22, 0.02, 0.02), 0.25), 46, 0.085, (1.35, 0.85, 0.8), y=0.1)
    streu(f, r, M("Mais", (0.95, 0.68, 0.10), 0.35), 34, 0.055, y=0.1)
    streu(f + 0.05, r, gruen, 14, 0.045, (1.3, 1, 0.3), y=0.1)
    loeffel(-0.55, -1.3, 0.25)


def kettle(inhalt):
    lager()
    flammen()
    dreibein()
    return topf(0, 0, inhalt, r=0.95, h=0.9, z=0.75, griffe=False, buegel=True)


def kettle_soup():
    e = stoff("Kartoffelsuppe", (0.72, 0.54, 0.22), (0.84, 0.68, 0.36), 4, 0.35, 0.3, 0.3)
    f, r = kettle(e)
    streu(f, r, M("Kartoffel", (0.90, 0.76, 0.38), 0.5), 24, 0.09, kante=True)
    streu(f, r, M("Moehre", (0.88, 0.32, 0.05), 0.4), 16, 0.075, (1, 1, 0.5))
    streu(f + 0.03, r, gruen, 16, 0.04, (1.3, 1, 0.3))


def dutch_oven_potatoes():
    tisch()
    e = stoff("Auflauf", (0.70, 0.45, 0.14), (0.88, 0.70, 0.36), 4, 0.4, 0.4, 0.2)
    f, r = topf(0, 0.1, e)
    k = stoff("KartoffelScheibe", (0.80, 0.52, 0.16), (0.93, 0.78, 0.42), 5, 0.45, 0.2, 0.2)
    for ring, n in ((0.8, 15), (0.5, 10), (0.2, 5)):
        for i in range(n):
            a = i * 2 * math.pi / n
            o = cyl(Z, (ring * math.cos(a), 0.1 + ring * math.sin(a), f + 0.02), 0.22, 0.04, k, 24)
            o.rotation_euler = (-0.35 * math.cos(a), -0.35 * math.sin(a), 0)
    streu(f + 0.13, r, gruen, 22, 0.035, (1.3, 1, 0.3), y=0.1)


def dutch_oven_crumble():
    tisch()
    e = stoff("Streusel", (0.55, 0.30, 0.10), (0.84, 0.58, 0.26), 7, 0.8, 0.9)
    f, r = topf(0, 0.1, e)
    streu(f, r, e, 90, 0.09, tief=0.15, kante=True, y=0.1)
    streu(f + 0.04, r, M("Apfelstueck", (0.92, 0.74, 0.32), 0.35), 14, 0.11, (1.2, 0.7, 0.6), kante=True, y=0.1)
    apfel(-1.35, -0.75, 0.33)


def dutch_oven_rice():
    tisch()
    e = stoff("Reistopf", (0.72, 0.34, 0.12), (0.88, 0.58, 0.28), 14, 0.55, 0.6)
    f, r = topf(0, 0.1, e)
    streu(f, r, M("Reiskorn", (0.92, 0.74, 0.48), 0.5), 150, 0.045, (2.0, 0.7, 0.7), y=0.1)
    streu(f, r, M("Kidneybohne", (0.22, 0.02, 0.02), 0.25), 34, 0.085, (1.35, 0.85, 0.8), y=0.1)
    streu(f, r, M("Mais", (0.95, 0.68, 0.10), 0.35), 36, 0.058, y=0.1)


def kettle_goulash():
    e = stoff("Gulasch", (0.26, 0.05, 0.02), (0.44, 0.12, 0.04), 5, 0.3, 0.4, 0.5)
    f, r = kettle(e)
    streu(f, r, stoff("Fleisch", (0.17, 0.05, 0.025), (0.30, 0.12, 0.06), 5, 0.5, 0.5), 24, 0.115, kante=True)
    streu(f, r, M("Kartoffel", (0.90, 0.76, 0.38), 0.5), 12, 0.1, kante=True)
    streu(f, r, M("Paprika", (0.75, 0.06, 0.03), 0.3), 12, 0.09, (1.6, 0.5, 0.4), kante=True)


def kettle_pea_soup():
    e = stoff("Erbsensuppe", (0.34, 0.36, 0.08), (0.50, 0.50, 0.16), 5, 0.45, 0.4, 0.2)
    f, r = kettle(e)
    streu(f, r, M("Erbse", (0.52, 0.56, 0.16), 0.4), 60, 0.055)
    streu(f, r, M("Moehre", (0.88, 0.32, 0.05), 0.4), 18, 0.075, kante=True)


def kettle_pasta():
    e = stoff("Tomatensosse", (0.58, 0.07, 0.02), (0.74, 0.17, 0.05), 5, 0.35, 0.4, 0.4)
    f, r = kettle(e)
    nudel = M("Nudel", (0.93, 0.70, 0.30), 0.45)
    for _ in range(46):
        a, q = rnd.uniform(0, 6.28), r * math.sqrt(rnd.random())
        w = rnd.uniform(0, 3.14)
        x, y = q * math.cos(a), q * math.sin(a)
        stab(Z, (x - 0.13 * math.cos(w), y - 0.13 * math.sin(w), f + 0.05), (x + 0.13 * math.cos(w), y + 0.13 * math.sin(w), f + rnd.uniform(0.05, 0.12)), 0.055, nudel, 14)
    streu(f + 0.09, r, gruen, 14, 0.05, (1.4, 1, 0.3))


def bannock():
    tisch()
    b = pfanne(0, 0.05)
    kugel(Z, (0, 0.05, b + 0.1), 0.9, kruste, (1, 1, 0.24))
    fuge = M("Kerbe", (0.24, 0.10, 0.03), 0.9)
    for a in (0.5, 0.5 + math.pi / 2):
        kerbe(0, 0.05, b + 0.1, 0.9, 0.24, a, 0, 0.8, fuge, 0.06)


def pan_fried_potatoes():
    tisch()
    b = pfanne(0, 0.05)
    k = stoff("Bratkartoffel", (0.60, 0.30, 0.07), (0.90, 0.66, 0.24), 5, 0.4, 0.3, 0.3)
    for i in range(62):
        a, q = rnd.uniform(0, 6.28), 0.86 * math.sqrt(rnd.random())
        o = cyl(Z, (q * math.cos(a), 0.05 + q * math.sin(a), b + rnd.uniform(0.0, 0.17) * (1.2 - q)), rnd.uniform(0.17, 0.23), 0.055, k, 24)
        o.rotation_euler = (rnd.uniform(-0.45, 0.45), rnd.uniform(-0.45, 0.45), 0)
    zw = M("Zwiebel", (0.78, 0.50, 0.24), 0.4)
    streu(b + 0.2, 0.75, zw, 22, 0.07, (1.7, 0.35, 0.3), y=0.05)
    streu(b + 0.24, 0.8, gruen, 24, 0.035, (1.3, 1, 0.3), y=0.05)


def lentil_stew():
    tisch()
    e = stoff("RoteLinsen", (0.70, 0.24, 0.04), (0.88, 0.44, 0.10), 9, 0.4, 0.5, 0.3)
    f, r = schale(-0.1, 0.1, e, blau, r=1.15, h=0.72)
    streu(f, r, M("Linse", (0.92, 0.42, 0.10), 0.45), 90, 0.05, (1, 1, 0.5), x=-0.1, y=0.1)
    streu(f, r, M("Moehre", (0.88, 0.32, 0.05), 0.4), 16, 0.075, kante=True, x=-0.1, y=0.1)
    streu(f + 0.05, r * 0.7, gruen, 14, 0.05, (1.4, 1, 0.3), x=-0.1, y=0.1)
    loeffel(-0.6, -1.25, 0.25)


def haybox_rice():
    # Holzkiste mit Heu, darin der Topf mit Reis
    tisch(False)
    for x, y, sx, sy in ((-1.3, 0, 0.1, 2.4), (1.3, 0, 0.1, 2.4), (0, -1.15, 2.7, 0.1), (0, 1.15, 2.7, 0.1)):
        box(Z, (x, y, 0.45), (sx, sy, 0.9), Wh, 0.02)
    heu = [M("Heu1", (0.68, 0.52, 0.20), 0.95), M("Heu2", (0.52, 0.42, 0.13), 0.95), M("Heu3", (0.80, 0.66, 0.32), 0.95)]
    box(Z, (0, 0, 0.35), (2.5, 2.2, 0.7), heu[1], 0)
    for _ in range(520):
        x, y = rnd.uniform(-1.2, 1.2), rnd.uniform(-1.05, 1.05)
        if math.hypot(x, y) < 0.82:
            continue
        w = rnd.uniform(0, 3.14)
        d = rnd.uniform(0.12, 0.26)
        z = 0.72 + rnd.uniform(0, 0.12)
        stab(Z, (x - d * math.cos(w), y - d * math.sin(w), z), (x + d * math.cos(w), y + d * math.sin(w), z + rnd.uniform(-0.04, 0.12)), 0.012, rnd.choice(heu), 6)
    reis = stoff("Reis", (0.86, 0.82, 0.70), (0.96, 0.93, 0.85), 16, 0.6, 0.6)
    rot = M("EmailleRot", (0.60, 0.07, 0.04), 0.3)
    dreh((0, 0, 0.35), [(0, 0), (0.78, 0), (0.8, 0.75), (0.84, 0.78), (0.74, 0.79), (0.73, 0.1), (0, 0.1)], rot)
    dreh((0, 0, 0.95), [(0, 0.08), (0.45, 0.06), (0.74, 0)], reis)
    streu(0.98, 0.66, M("Reiskorn2", (0.97, 0.94, 0.86), 0.5), 190, 0.04, (2.1, 0.7, 0.7))


def soaked_oats():
    tisch()
    e = stoff("Haferbrei", (0.72, 0.62, 0.46), (0.88, 0.80, 0.66), 10, 0.6, 0.6)
    f, r = schale(0, 0.1, e, creme, r=1.1, h=0.7)
    streu(f, r, M("Flocke", (0.86, 0.72, 0.48), 0.8), 80, 0.07, (1.2, 0.9, 0.25), y=0.1)
    streu(f + 0.03, r * 0.75, M("Rosine", (0.10, 0.03, 0.03), 0.5), 20, 0.06, (1.2, 0.9, 0.7), y=0.1)
    streu(f + 0.03, r * 0.75, M("Nuss", (0.55, 0.33, 0.13), 0.6), 14, 0.08, (1.2, 0.8, 0.6), y=0.1)
    loeffel(-0.6, -1.25, 0.25)


def skillet_flatbread():
    tisch()
    b = pfanne(0.15, 0.35, r=1.1)
    fl = stoff("Fladen", (0.50, 0.26, 0.09), (0.90, 0.74, 0.50), 2.6, 0.85, 0.3)
    kugel(Z, (0.15, 0.35, b + 0.04), 0.88, fl, (1, 1, 0.07))
    for i in range(4):
        kugel(Z, (-0.75 + i * 0.03, -0.95 + i * 0.02, 0.1 + i * 0.1), 0.68, fl, (1, 0.95 + i * 0.015, 0.085)).rotation_euler[2] = i


def sauerkraut():
    tisch()
    kr = stoff("Sauerkraut", (0.66, 0.62, 0.30), (0.86, 0.83, 0.56), 9, 0.5, 0.6)
    glasdose(-0.55, 0.45, kr)
    glasdose(0.5, 0.45, kr)
    faden = M("Krautfaden", (0.86, 0.83, 0.58), 0.45)
    f, r = schale(0.1, -0.75, kr, blau, r=0.65, h=0.38)
    for _ in range(150):
        a, q = rnd.uniform(0, 6.28), r * math.sqrt(rnd.random())
        w, d = rnd.uniform(0, 3.14), 0.13
        x, y, z = 0.1 + q * math.cos(a), -0.75 + q * math.sin(a), f + rnd.uniform(0.02, 0.2) * (1 - q)
        stab(Z, (x - d * math.cos(w), y - d * math.sin(w), z), (x + d * math.cos(w), y + d * math.sin(w), z + rnd.uniform(0, 0.06)), 0.016, faden, 6)
    kohl = stoff("Kohl", (0.34, 0.50, 0.18), (0.62, 0.74, 0.40), 3, 0.6, 0.5)
    kugel(Z, (1.4, -0.2, 0.42), 0.4, kohl)
    aussen = stoff("Kohlblatt", (0.12, 0.27, 0.05), (0.30, 0.46, 0.14), 4, 0.6, 0.6)
    for i in range(6):
        w = i * math.pi / 3 + 0.3
        o = kugel(Z, (1.4 + 0.13 * math.cos(w), -0.2 + 0.13 * math.sin(w), 0.34), 0.4, aussen, (0.95, 0.75, 0.85))
        o.rotation_euler = (0, 0.35, w)


def ring(x, y, z, r, d, m, rot):
    bpy.ops.mesh.primitive_torus_add(location=(x, y, z), major_radius=r, minor_radius=d, major_segments=32, minor_segments=10)
    o = bpy.context.active_object
    o.scale = (1, 1, 0.45)
    bpy.ops.object.shade_smooth()
    o.rotation_euler = rot
    o.data.materials.append(m)
    return link(o, Z)


def dried_apples():
    tisch()
    a1 = stoff("Apfelring", (0.72, 0.45, 0.16), (0.92, 0.75, 0.44), 3, 0.75, 0.4)
    f, r = schale(-0.15, 0.1, a1, Wh, r=1.1, h=0.45, stand=0.45)
    for i in range(34):
        a, q = rnd.uniform(0, 6.28), 0.72 * math.sqrt(rnd.random())
        ring(-0.15 + q * math.cos(a), 0.1 + q * math.sin(a), f + 0.1 + rnd.uniform(0, 0.4) * (1 - q), 0.21, 0.1, a1,
             (rnd.uniform(-0.6, 0.6), rnd.uniform(-0.6, 0.6), 0))
    ring(0.5, -1.15, 0.09, 0.21, 0.1, a1, (0, 0, 0))
    ring(0.95, -0.85, 0.09, 0.21, 0.1, a1, (0, 0, 0))
    apfel(1.4, -0.1, 0.34)


def pickled_beets():
    tisch()
    sud = M("RoteBeteSud", (0.24, 0.005, 0.05), 0.2)
    rb = M("RoteBete", (0.42, 0.015, 0.09), 0.3)
    for x, y in ((-0.6, 0.45), (0.48, 0.4)):
        glasdose(x, y, sud, stuecke=rb, n=11, gr=0.19, form=(0.45, 0.95, 0.95))
    for i, (x, y) in enumerate(((-0.45, -0.8), (-0.2, -0.72), (0.05, -0.8))):
        o = cyl(Z, (x, y, 0.05 + i * 0.05), 0.27, 0.06, rb, 32)
        o.rotation_euler = (0.0, 0.12, 0)
    kn = stoff("Bete", (0.16, 0.02, 0.05), (0.30, 0.05, 0.08), 4, 0.7, 0.5)
    kugel(Z, (1.3, -0.35, 0.34), 0.34, kn)
    for i in range(4):
        a = 0.6 + i * 0.35
        stab(Z, (1.3, -0.35, 0.65), (1.3 + 0.4 * math.cos(a), -0.35 + 0.4 * math.sin(a), 1.15), 0.03, M("Stiel", (0.45, 0.04, 0.12), 0.5))
        kugel(Z, (1.3 + 0.5 * math.cos(a), -0.35 + 0.5 * math.sin(a), 1.25), 0.2, gruen, (0.6, 0.6, 1.1))


def crispbread():
    tisch()
    brett()
    kb = stoff("Knaecke", (0.45, 0.24, 0.09), (0.72, 0.48, 0.22), 9, 0.85, 0.7)
    saat = [M("Leinsaat", (0.22, 0.10, 0.04), 0.5), M("Kern", (0.80, 0.74, 0.58), 0.6), M("Kuerbis", (0.25, 0.32, 0.12), 0.6)]

    def scheibe(x, y, z, rot):
        box(Z, (x, y, z), (0.62, 1.15, 0.07), kb, 0.02, rot=rot)
        for _ in range(34):
            u, v = rnd.uniform(-0.27, 0.27), rnd.uniform(-0.53, 0.53)
            k = kugel(Z, (x + u * math.cos(rot) - v * math.sin(rot), y + u * math.sin(rot) + v * math.cos(rot), z + 0.04), 0.036, rnd.choice(saat), (1.5, 0.8, 0.5))
            k.rotation_euler[2] = rnd.uniform(0, 3)
    for i in range(5):
        scheibe(-0.5 + rnd.uniform(-0.03, 0.03), 0.1, 0.17 + i * 0.08, 0.25 + rnd.uniform(-0.1, 0.1))
    scheibe(0.42, 0.25, 0.17, 0.2)
    scheibe(0.6, 0.0, 0.25, 0.75)


def fruit_leather():
    tisch()
    brett()
    fl = stoff("Fruchtleder", (0.50, 0.05, 0.03), (0.66, 0.14, 0.05), 3, 0.3, 0.2, 0.5)
    pap = M("Backpapier", (0.88, 0.84, 0.74), 0.9)

    def rolle(x, y, rot, l=0.95):
        # Spirale aus dünnen Quadern, liegend
        dx, dy = math.cos(rot), math.sin(rot)
        vor = None
        for i in range(110):
            w = i * 0.176
            r = 0.05 + i * 0.0018
            u, z = r * math.cos(w), 0.38 + r * math.sin(w)
            p = (x - dy * u, y + dx * u, z)
            if vor:
                m_ = [(p[k] + vor[k]) / 2 for k in range(3)]
                lang = math.dist(p, vor) + 0.01
                o = box(Z, m_, (l, lang, 0.04), fl, 0)
                nei = math.atan2(p[2] - vor[2], (p[0] - vor[0]) * -dy + (p[1] - vor[1]) * dx)
                o.rotation_mode = "XYZ"
                o.rotation_euler = (nei, 0, rot)
            vor = p
    rolle(-0.55, 0.35, 0.25)
    rolle(0.4, 0.45, 0.35)
    rolle(-0.1, -0.35, 0.15)
    box(Z, (0.85, -0.45, 0.15), (0.7, 0.8, 0.012), pap, 0, rot=0.3)
    box(Z, (0.85, -0.45, 0.17), (0.6, 0.7, 0.03), fl, 0.01, rot=0.3)


def soup_in_jar():
    tisch()
    x, y, r, h, b = -0.15, 0.2, 0.62, 1.75, 0.03
    dreh((x, y, b), [(0, 0.0), (r - 0.04, 0.0), (r, 0.06), (r, h * 0.8), (r * 0.86, h * 0.93), (r * 0.86, h)], klar)
    schicht = [(M("RoteLinse", (0.86, 0.30, 0.06), 0.6), 0.42), (M("ReisSchicht", (0.93, 0.90, 0.80), 0.6), 0.32),
               (M("Gemuese", (0.20, 0.36, 0.08), 0.8), 0.18), (M("GelbeErbse", (0.86, 0.66, 0.20), 0.6), 0.3),
               (M("Gewuerz", (0.60, 0.22, 0.05), 0.85), 0.14)]
    z = b + 0.03
    for m, d in schicht:
        cyl(Z, (x, y, z), r - 0.045, d, m, 48)
        for _ in range(170):
            a = rnd.uniform(-2.9, 1.2)
            kugel(Z, (x + (r - 0.06) * math.cos(a), y + (r - 0.06) * math.sin(a), z + rnd.uniform(0.04, d - 0.03)), 0.035, m)
        z += d
    cyl(Z, (x, y, b + h), r * 0.95, 0.13, M("Deckel", (0.60, 0.07, 0.04), 0.35), 48)
    # Kärtchen am Band
    pap = M("Papier", (0.95, 0.92, 0.84), 0.85)
    box(Z, (0.95, -0.65, 0.06), (0.75, 0.5, 0.02), pap, 0.005, rot=0.35)
    for i in range(3):
        box(Z, (0.95 - 0.03 * i, -0.55 - i * 0.1, 0.073), (0.5 - i * 0.08, 0.02, 0.004), M("Tinte", (0.15, 0.17, 0.2), 0.8), 0, rot=0.35)
    streu(0.03, 0.4, M("RoteLinse", (0.86, 0.30, 0.06), 0.6), 34, 0.05, (1, 1, 0.45), x=-0.9, y=-0.85)


FEUER = {"stick_bread", "kettle_soup", "kettle_goulash", "kettle_pea_soup", "kettle_pasta"}
HOCH = {"pears", "applesauce", "pickles", "sauerkraut", "pickled_beets",
        "plum_butter", "soup_in_jar"}
GERICHTE = [
    pears, applesauce, plum_butter, pickles, sauerkraut, dried_apples,
    pickled_beets, no_bake_bars, pan_bars, baked_bars, hardtack, crispbread,
    fruit_leather, soup_in_jar, lentil_stew, haybox_rice, soaked_oats,
    skillet_flatbread, stick_bread, dutch_oven_bread, dutch_oven_chili,
    kettle_soup, dutch_oven_potatoes, dutch_oven_crumble, dutch_oven_rice,
    kettle_goulash, kettle_pea_soup, kettle_pasta, bannock,
    pan_fried_potatoes,
]


def rendern(gericht, ordner):
    name = gericht.__name__
    neue_sammlung(name)
    # Gleiche Bilder bei jedem Lauf, unabhängig von der Reihenfolge.
    rnd.seed(name)
    werkstoffe()
    gericht()
    feuer = name in FEUER
    kessel = name.startswith("kettle")
    hoch = name in HOCH
    kamera(t=(0, 0, 1.0 if kessel else 0.7 if hoch or feuer else 0.4),
           ortho=5.0 if feuer else 4.3 if hoch else 3.8)
    sc.camera.data.clip_end = 60
    area("Haupt", (-3.5, -2.5, 5.5), 420 if feuer else 700, 2.6, (1.0, 0.88, 0.72), (0, 0, 0.3))
    area("Fenster", (4, 2.5, 3.5), 130 if feuer else 260, 2.5, (0.78, 0.88, 1.0), (0, 0, 0.4))
    area("Fill", (1.5, -6, 3), 110 if feuer else 190, 5, (1.0, 0.95, 0.9), (0, 0, 0.5))
    welt((0.9, 0.85, 0.78), 0.18 if feuer else 0.35)
    render_einstellungen(64)
    r = sc.render
    r.resolution_x, r.resolution_y = 800, 600
    r.filepath = os.path.join(ordner, f"{name}.png")
    bpy.ops.render.render(write_still=True)
    print("gerendert:", r.filepath, flush=True)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:]
    ziel, nur = os.path.abspath(args[0]), set(args[1:])
    os.makedirs(ziel, exist_ok=True)
    for g in GERICHTE:
        if not nur or g.__name__ in nur:
            rendern(g, ziel)
