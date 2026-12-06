"""Ein Kombi im Stil der Szenen, für Draußen, die Auto-Szene und den Wald.

Die Karosserie entsteht aus Seitenprofilen (y = Länge, z = Höhe), die in
der Breite extrudiert und mit Fasen gerundet werden: Motorhaube, schräge
Frontscheibe, Dachlinie, Radkästen (Boolean), Türfugen, Griffe, Spiegel,
Leuchten, Felgen mit Speichen. Heck bei −y, Front bei +y.

``auto(zone, x, y, drehung, heck_offen, zonen)`` – alle Teile hängen an
einem Empty, das Position und Drehung trägt; ``zonen`` ordnet Teilen
("cockpit", "trunk", "body") eigene Klickzonen zu. Rückgabe: Funktion,
die lokale Punkte in Weltkoordinaten umrechnet.
"""

import math

import bmesh
import bpy
from mathutils import Matrix, Vector

import szene_basis
from szene_basis import M, box, cyl

# Seitenprofil der Karosserie bis zur Fensterlinie (y, z), gegen den
# Uhrzeigersinn, Heck links.
UNTEN = [(-2.18, 0.30), (-2.26, 0.42), (-2.27, 0.62), (-2.22, 0.92), (-2.05, 0.97),
         (1.18, 0.95), (1.45, 0.90), (2.05, 0.82), (2.24, 0.74), (2.30, 0.58),
         (2.28, 0.40), (2.18, 0.30)]
# Fensteraufbau (Greenhouse) über der Fensterlinie
OBEN = [(-2.08, 0.96), (1.20, 0.95), (0.42, 1.43), (0.25, 1.47), (-1.80, 1.47),
        (-1.98, 1.42), (-2.12, 1.10)]
RAD_Y = (-1.38, 1.40)
RAD_R = 0.34


def _prisma(name, profil, breite, m, bevel=0.05, segmente=3):
    """Extrudiert ein (y, z)-Profil symmetrisch auf ``breite`` in x."""
    me = bpy.data.meshes.new(name)
    bm = bmesh.new()
    h = breite / 2
    links = [bm.verts.new((-h, y, z)) for y, z in profil]
    rechts = [bm.verts.new((h, y, z)) for y, z in profil]
    bm.faces.new(list(reversed(links)))
    bm.faces.new(rechts)
    n = len(profil)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((links[i], links[j], rechts[j], rechts[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    o.data.materials.append(m)
    if bevel:
        b = o.modifiers.new("bevel", "BEVEL")
        b.width = bevel
        b.segments = segmente
        b.limit_method = "ANGLE"
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def _flaeche(name, punkte, m):
    """Ebene Fläche aus 3D-Punkten (Scheiben, Fugen)."""
    me = bpy.data.meshes.new(name)
    me.from_pydata([Vector(p) for p in punkte], [], [list(range(len(punkte)))])
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    o.data.materials.append(m)
    return o


def _schrumpfen(profil, d):
    """Profil zur Mitte hin verkleinern (für Fensterflächen)."""
    cy = sum(p[0] for p in profil) / len(profil)
    cz = sum(p[1] for p in profil) / len(profil)
    out = []
    for y, z in profil:
        v = Vector((y - cy, z - cz))
        f = max(0.0, (v.length - d)) / v.length if v.length else 0
        out.append((cy + v.x * f, cz + v.y * f))
    return out


def auto(zone, x, y, drehung=0.0, heck_offen=False, zonen=None, farbe=(0.10, 0.27, 0.42)):
    zonen = zonen or {}
    traeger = bpy.data.objects.new("Auto", None)
    szene_basis.col.objects.link(traeger)
    traeger.location = (x, y, 0)
    traeger.rotation_euler = (0, 0, drehung)
    traeger["zone"] = "room"

    def haeng(o, teil="body"):
        if o.name in bpy.context.scene.collection.objects:
            bpy.context.scene.collection.objects.unlink(o)
        for c in list(o.users_collection):
            c.objects.unlink(o)
        szene_basis.col.objects.link(o)
        o["zone"] = zonen.get(teil, zone)
        o.parent = traeger
        return o

    lack = M("Autolack", farbe, 0.18, 0.5)
    scheibe = M("Autoscheibe", (0.05, 0.08, 0.11), 0.04, 0.7)
    gummi = M("Reifen", (0.035, 0.035, 0.04), 0.85)
    felge = M("Felge", (0.72, 0.74, 0.76), 0.25, 1.0)
    kunststoff = M("Kunststoff", (0.07, 0.07, 0.08), 0.65)
    fuge = M("Fuge", (0.02, 0.03, 0.04), 0.6)
    rueck = M("Ruecklicht", (0.75, 0.04, 0.03), 0.25, 0, 1.2)
    front = M("Scheinwerfer", (0.95, 0.95, 0.9), 0.05, 0, 1.5)
    chrom = M("Chrom", (0.8, 0.8, 0.82), 0.2, 1.0)
    innen = M("Innenraum", (0.12, 0.12, 0.13), 0.85)
    teppich = M("Kofferraumboden", (0.16, 0.16, 0.18), 0.95)
    schild = M("Kennzeichen", (0.95, 0.95, 0.92), 0.5)

    karosserie = haeng(_prisma("Karosserie", UNTEN, 1.80, lack, 0.07, 4))
    aufbau = haeng(_prisma("Aufbau", OBEN, 1.62, lack, 0.05, 3))
    # Radkästen ausschneiden
    for ry in RAD_Y:
        c = bpy.data.objects.new("Radkasten", bpy.data.meshes.new("rk"))
        bpy.context.scene.collection.objects.link(c)
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=40, radius1=RAD_R + 0.08,
                              radius2=RAD_R + 0.08, depth=2.4)
        bm.to_mesh(c.data)
        bm.free()
        c.location = (0, ry, RAD_R)
        c.rotation_euler = (0, math.radians(90), 0)
        c.hide_render = True
        c.hide_viewport = True
        mod = karosserie.modifiers.new("rad", "BOOLEAN")
        mod.operation = "DIFFERENCE"
        mod.object = c
        mod.solver = "EXACT"
        karosserie.modifiers.move(len(karosserie.modifiers) - 1, 0)
        haeng(c, "body")["zone"] = "room"

    # Kofferraum offen: Öffnung aus Karosserie und Aufbau schneiden
    if heck_offen:
        cut = bpy.data.objects.new("Ladeoeffnung", bpy.data.meshes.new("lo"))
        bpy.context.scene.collection.objects.link(cut)
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1.0)
        bm.to_mesh(cut.data)
        bm.free()
        cut.location = (0, -2.05, 1.06)
        cut.scale = (1.42, 0.9, 0.82)
        cut.hide_render = True
        cut.hide_viewport = True
        for o in (karosserie, aufbau):
            mod = o.modifiers.new("lade", "BOOLEAN")
            mod.operation = "DIFFERENCE"
            mod.object = cut
            mod.solver = "EXACT"
            o.modifiers.move(len(o.modifiers) - 1, 0)
        haeng(cut, "body")["zone"] = "room"
        haeng(box("x", (0, -1.75, 0.66), (1.40, 0.62, 0.04), teppich, 0.0), "trunk")
        haeng(box("x", (0, -1.5, 1.05), (1.40, 0.04, 0.8), innen, 0.0), "trunk")
        for sx in (-0.7, 0.7):
            haeng(box("x", (sx, -1.75, 1.05), (0.02, 0.62, 0.8), innen, 0.0), "trunk")
        # Heckklappe: Scheibe und Blech, an der Dachkante nach oben geschwenkt
        klappe = haeng(_prisma("Heckklappe", [(-0.06, -0.86), (0.0, 0.0), (0.12, 0.0), (0.06, -0.86)],
                               1.50, lack, 0.02, 2))
        heckscheibe = haeng(_flaeche("Heckscheibe", [(-0.62, -0.03, -0.12), (0.62, -0.03, -0.12),
                                                     (0.62, -0.06, -0.5), (-0.62, -0.06, -0.5)], scheibe))
        for teil in (klappe, heckscheibe):
            teil.location = (0, -1.95, 1.46)
            teil.rotation_euler = (math.radians(-100), 0, 0)
        for sx in (-0.55, 0.55):
            haeng(_flaeche("Rueckl", [(sx - 0.1, -0.07, -0.55), (sx + 0.1, -0.07, -0.55),
                                     (sx + 0.1, -0.07, -0.7), (sx - 0.1, -0.07, -0.7)], rueck)).location = (0, -1.95, 1.46)
    else:
        haeng(_flaeche("Heckscheibe", [(-0.66, -2.13, 1.14), (0.66, -2.13, 1.14),
                                       (0.62, -2.01, 1.40), (-0.62, -2.01, 1.40)], scheibe))
        for sx in (-0.62, 0.62):
            haeng(box("x", (sx, -2.215, 0.86), (0.3, 0.03, 0.1), rueck, 0.01))

    # Scheiben: Front schräg, Seiten in zwei Teilen (B-Säule dazwischen)
    haeng(_flaeche("Frontscheibe", [(-0.72, 1.12, 1.0), (0.72, 1.12, 1.0),
                                    (0.66, 0.46, 1.415), (-0.66, 0.46, 1.415)], scheibe))
    fenster_vorn = _schrumpfen([(1.08, 1.0), (0.42, 1.40), (-0.12, 1.40), (-0.12, 1.0)], 0.03)
    fenster_hinten = _schrumpfen([(-0.26, 1.0), (-0.26, 1.40), (-1.78, 1.40), (-2.0, 1.08), (-2.0, 1.0)], 0.03)
    for sx in (-0.815, 0.815):
        for f in (fenster_vorn, fenster_hinten):
            haeng(_flaeche("Seitenscheibe", [(sx, yy, zz) for yy, zz in f], scheibe))
        # Türfugen und Griffe
        for fy in (1.12, -0.19, -1.55):
            haeng(box("x", (sx * 1.105, fy, 0.66), (0.004, 0.012, 0.58), fuge, 0.0))
        for gy in (0.25, -0.95):
            haeng(box("x", (sx * 1.11, gy, 0.86), (0.02, 0.16, 0.03), chrom, 0.006))
        # Schweller und Spiegel
        haeng(box("x", (sx * 1.1, 0.0, 0.34), (0.03, 2.1, 0.08), kunststoff, 0.01))
        haeng(box("x", (sx * 1.13, 1.06, 1.02), (0.16, 0.12, 0.1), lack, 0.03))
    # Dachreling
    for sx in (-0.62, 0.62):
        haeng(box("x", (sx, -0.7, 1.5), (0.04, 2.0, 0.03), kunststoff, 0.008))
    # Front: Kühlergrill, Scheinwerfer, Kennzeichen; Heck: Leuchten
    haeng(box("x", (0, 2.285, 0.52), (0.9, 0.04, 0.12), kunststoff, 0.02))
    haeng(box("x", (0, 2.29, 0.4), (0.52, 0.02, 0.11), schild, 0.005))
    for sx in (-0.62, 0.62):
        haeng(box("x", (sx, 2.255, 0.66), (0.4, 0.06, 0.1), front, 0.02, rot_xyz=(math.radians(-20), 0, 0)))
    haeng(box("x", (0, -2.28, 0.4), (0.52, 0.02, 0.11), schild, 0.005))
    haeng(box("x", (0, -2.24, 0.34), (1.7, 0.06, 0.12), kunststoff, 0.03))

    # Cockpit (durch die Scheiben sichtbar)
    haeng(box("x", (0, 0.98, 0.98), (1.5, 0.35, 0.12), innen, 0.03), "cockpit")
    haeng(box("x", (0, 0.86, 1.0), (0.24, 0.04, 0.1), M("Radio", (0.1, 0.55, 0.9), 0.3, 0, 1.4), 0.005), "cockpit")
    for sx in (-0.38, 0.38):
        haeng(box("x", (sx, 0.15, 0.62), (0.5, 0.5, 0.12), innen, 0.04), "cockpit")
        haeng(box("x", (sx, -0.08, 0.95), (0.5, 0.1, 0.6), innen, 0.04), "cockpit")
    haeng(cyl("x", (-0.38, 0.75, 1.0), 0.17, 0.03, kunststoff, 24, rot=(math.radians(70), 0, 0)), "cockpit")

    # Räder: Reifen mit Fase, Felge mit fünf Speichen
    for sx in (-0.8, 0.8):
        for ry in RAD_Y:
            r = cyl("x", (0, 0, 0), RAD_R, 0.24, gummi, 40, rot=(0, math.radians(90), 0))
            r.location = (sx, ry, RAD_R)
            b = r.modifiers.new("bevel", "BEVEL")
            b.width = 0.06
            b.segments = 4
            haeng(r)
            aussen = 1 if sx > 0 else -1
            f = cyl("x", (0, 0, 0), 0.22, 0.03, felge, 32, rot=(0, math.radians(90), 0))
            f.location = (sx + aussen * 0.11, ry, RAD_R)
            haeng(f)
            n = cyl("x", (0, 0, 0), 0.06, 0.04, chrom, 16, rot=(0, math.radians(90), 0))
            n.location = (sx + aussen * 0.13, ry, RAD_R)
            haeng(n)
            for k in range(5):
                a = k * 2 * math.pi / 5
                sp = box("x", (sx + aussen * 0.125, ry + 0.11 * math.cos(a), RAD_R + 0.11 * math.sin(a)),
                         (0.02, 0.05, 0.2), M("Speiche", (0.08, 0.08, 0.09), 0.4, 0.6), 0.005,
                         rot_xyz=(a + math.pi / 2, 0, 0))
                haeng(sp)

    welt = traeger.matrix_world.copy()

    def w(p):
        return welt @ Vector(p)

    return w
