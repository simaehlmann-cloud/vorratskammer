"""Baut die Szene des Vorratsraums in Blender (5.x) neu auf.

Aufruf in Blender: Skript-Arbeitsbereich -> Datei öffnen -> Ausführen.
Oder headless: blender -b -P build_vorratsraum.py -- <ausgabe.blend>

Jedes Objekt trägt die Eigenschaft ``zone`` (Kategorie der App), damit die
Klickflächen aus der Kamera berechnet werden können (siehe docs/OPTIK.md).
"""

import math
import sys

import bpy
from mathutils import Vector

sc = bpy.context.scene
old = bpy.data.collections.get("Vorratsraum")
if old:
    for o in list(old.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    bpy.data.collections.remove(old)
for o in sc.collection.objects:
    o.hide_render = True
    o.hide_set(True)
col = bpy.data.collections.new("Vorratsraum")
sc.collection.children.link(col)


def principled(m):
    m.use_nodes = True
    return m.node_tree.nodes["Principled BSDF"]


def M(name, color, rough=0.6, metal=0.0, emit=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    b = principled(m)
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Emission Color"].default_value = (*color, 1)
        b.inputs["Emission Strength"].default_value = emit
    return m


def wood(name, c1, c2, scale=(1, 18, 1)):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    b = principled(m)
    nt = m.node_tree
    for n in [n for n in nt.nodes if n.type in {"TEX_COORD", "MAPPING", "TEX_WAVE", "VALTORGB"}]:
        nt.nodes.remove(n)
    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = scale
    wv = nt.nodes.new("ShaderNodeTexWave")
    wv.inputs["Scale"].default_value = 3
    wv.inputs["Distortion"].default_value = 6
    cr = nt.nodes.new("ShaderNodeValToRGB")
    cr.color_ramp.elements[0].color = (*c1, 1)
    cr.color_ramp.elements[1].color = (*c2, 1)
    nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
    nt.links.new(mp.outputs["Vector"], wv.inputs["Vector"])
    nt.links.new(wv.outputs["Fac"], cr.inputs["Fac"])
    nt.links.new(cr.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.6
    return m


def link(o, zone):
    for c in o.users_collection:
        c.objects.unlink(o)
    col.objects.link(o)
    o["zone"] = zone
    return o


def box(zone, loc, size, m, bevel=0.01, rot=0.0):
    bpy.ops.mesh.primitive_cube_add(location=loc)
    o = bpy.context.active_object
    o.scale = (size[0] / 2, size[1] / 2, size[2] / 2)
    bpy.ops.object.transform_apply(scale=True)
    o.rotation_euler[2] = rot
    if bevel:
        b = o.modifiers.new("bevel", "BEVEL")
        b.width = bevel
        b.segments = 2
    o.data.materials.append(m)
    return link(o, zone)


def cyl(zone, loc, r, h, m, verts=24, rot=None):
    bpy.ops.mesh.primitive_cylinder_add(
        radius=r, depth=h, location=(loc[0], loc[1], loc[2] + h / 2), vertices=verts
    )
    o = bpy.context.active_object
    bpy.ops.object.shade_smooth()
    if rot:
        o.rotation_euler = rot
    o.data.materials.append(m)
    return link(o, zone)


def aim(o, target):
    o.rotation_euler = (Vector(target) - o.location).to_track_quat("-Z", "Y").to_euler()


# Materialien
W = wood("Holz", (0.30, 0.15, 0.06), (0.50, 0.28, 0.12))
Wd = wood("HolzDunkel", (0.16, 0.08, 0.03), (0.30, 0.16, 0.07))
dielen = wood("Dielen", (0.16, 0.08, 0.03), (0.30, 0.16, 0.07))
wall = M("Wand", (0.86, 0.78, 0.66), 0.9)
wall2 = M("Wand2", (0.80, 0.71, 0.58), 0.9)
tin = M("Blech", (0.8, 0.8, 0.82), 0.25, 1.0)
labs = [
    M("EtikettRot", (0.75, 0.12, 0.08), 0.5),
    M("EtikettGelb", (0.9, 0.62, 0.1), 0.5),
    M("EtikettGruen", (0.25, 0.5, 0.2), 0.5),
]
water = M("Wasser", (0.55, 0.82, 0.97), 0.12, 0, 0.08)
principled(water).inputs["Coat Weight"].default_value = 1.0
cap = M("Deckel", (0.1, 0.35, 0.75), 0.4)
papier = M("Papier", (0.96, 0.95, 0.9), 0.8)
karton = M("Karton", (0.62, 0.45, 0.28), 0.85)

# Raum: Rückwand y=1.2, linke Wand x=-2
box("room", (0, 1.25, 1.3), (6.72, 0.1, 3.12), wall, 0)
box("room", (-2.05, -1.05, 1.3), (0.1, 4.64, 3.12), wall2, 0)
box("room", (0, -0.75, -0.03), (6.72, 4.64, 0.06), dielen, 0)
box("room", (0, 1.19, 0.05), (6.8, 0.02, 0.1), Wd, 0.002)
box("room", (-1.99, -0.15, 0.05), (0.02, 2.7, 0.1), Wd, 0.002)

# FOOD: Hauptregal an der Rückwand
sx, sy, w, d, h = -0.35, 0.98, 1.5, 0.42, 1.9
box("food", (sx, sy + d / 2 - 0.01, h / 2), (w, 0.02, h), Wd)
for x in (sx - w / 2, sx + w / 2):
    box("food", (x, sy, h / 2), (0.04, d, h), W)
levels = [0.06, 0.52, 0.98, 1.44, 1.88]
for z in levels:
    box("food", (sx, sy, z), (w, d, 0.03), W)
for i in range(12):
    for y in (sy - 0.08, sy + 0.07):
        x, z = sx - 0.66 + i * 0.115, levels[1] + 0.015
        cyl("food", (x, y, z), 0.045, 0.11, tin, 20)
        cyl("food", (x, y, z + 0.018), 0.0465, 0.075, labs[(i // 4) % 3], 20)
sack = M("Sack", (0.85, 0.78, 0.62), 0.95)
for i in range(4):
    box("food", (sx - 0.5 + i * 0.33, sy, levels[0] + 0.17), (0.26, 0.3, 0.32), sack, 0.05)
pk = [M("PackBlau", (0.2, 0.35, 0.7)), M("PackOrange", (0.9, 0.45, 0.1))]
for i in range(7):
    box("food", (sx - 0.62 + i * 0.13, sy, levels[2] + 0.14), (0.09, 0.2, 0.25), pk[i % 2], 0.005)
glas = M("Glas", (0.9, 0.55, 0.15), 0.2)
for i in range(4):
    cyl("food", (sx + 0.35 + i * 0.1, sy, levels[2] + 0.015), 0.04, 0.13, glas)
box("food", (sx - 0.4, sy, levels[3] + 0.15), (0.5, 0.34, 0.28), karton)
box("food", (sx + 0.25, sy, levels[3] + 0.13), (0.45, 0.34, 0.24), karton)

# WATER: Getränkekisten + Kanister
kiste = M("Kiste", (0.15, 0.42, 0.3), 0.5)
for cx, cy, cz in [(-1.55, 0.35, 0.0), (-1.55, 0.35, 0.34), (-1.55, -0.15, 0.0)]:
    box("water", (cx, cy, cz + 0.15), (0.42, 0.3, 0.3), kiste, 0.015)
    for i in range(3):
        for j in range(2):
            x, y = cx - 0.13 + i * 0.13, cy - 0.07 + j * 0.14
            cyl("water", (x, y, cz + 0.06), 0.05, 0.3, water)
            cyl("water", (x, y, cz + 0.36), 0.02, 0.03, cap, 12)
kan = M("Kanister", (0.2, 0.45, 0.85), 0.45)
box("water", (-1.05, 0.6, 0.27), (0.3, 0.18, 0.54), kan, 0.04)
box("water", (-1.05, 0.6, 0.58), (0.08, 0.05, 0.08), cap, 0.01)

# ENERGY: Wandbrett links mit Laterne, Batterien, Kerzen, Powerbank
box("energy", (-1.85, 0.2, 1.55), (0.28, 0.9, 0.03), W)
for y in (-0.15, 0.55):
    box("energy", (-1.95, y, 1.48), (0.06, 0.03, 0.12), Wd, 0.003)
lat = M("Laterne", (0.12, 0.12, 0.12), 0.4, 0.6)
glow = M("Leuchten", (1.0, 0.8, 0.45), 0.3, 0, 6.0)
cyl("energy", (-1.85, -0.1, 1.565), 0.07, 0.03, lat)
cyl("energy", (-1.85, -0.1, 1.595), 0.055, 0.14, glow)
cyl("energy", (-1.85, -0.1, 1.735), 0.07, 0.04, lat)
bat = [M("BatGelb", (0.95, 0.7, 0.1), 0.4), M("BatSchwarz", (0.08, 0.08, 0.08), 0.4)]
for i in range(6):
    cyl("energy", (-1.88 + (i % 2) * 0.05, 0.1 + (i // 2) * 0.035, 1.565), 0.015, 0.06, bat[i % 2], 12)
kerze = M("Kerze", (0.95, 0.93, 0.86), 0.7)
for i in range(3):
    cyl("energy", (-1.85, 0.32 + i * 0.07, 1.565), 0.025, 0.12 - i * 0.02, kerze, 16)
box("energy", (-1.85, 0.6, 1.6), (0.12, 0.18, 0.06), M("Powerbank", (0.2, 0.22, 0.25), 0.35))

# INFO: Wandbrett rechts mit Kurbelradio
box("info", (1.2, 1.06, 1.7), (0.7, 0.26, 0.03), W)
rad = M("Radio", (0.85, 0.35, 0.12), 0.45)
grill = M("Gitter", (0.15, 0.15, 0.15), 0.6)
box("info", (1.12, 1.06, 1.83), (0.34, 0.14, 0.22), rad, 0.025)
cyl("info", (1.04, 0.99, 1.79), 0.065, 0.01, grill, 24, rot=(math.radians(90), 0, 0))
cyl("info", (1.21, 1.03, 1.95), 0.006, 0.32, grill, 8, rot=(0, math.radians(20), 0))
box("info", (1.42, 1.08, 1.79), (0.16, 0.12, 0.15), papier, 0.005)

# HEALTH: Erste-Hilfe-Schrank
weiss = M("Schrank", (0.95, 0.95, 0.93), 0.35)
rot = M("Kreuzrot", (0.8, 0.1, 0.08), 0.4)
box("health", (1.2, 1.12, 1.15), (0.5, 0.14, 0.45), weiss, 0.02)
box("health", (1.2, 1.045, 1.15), (0.22, 0.01, 0.07), rot, 0)
box("health", (1.2, 1.045, 1.15), (0.07, 0.01, 0.22), rot, 0)

# DOCUMENTS: Beistelltisch mit Ordner
box("documents", (0.85, 0.55, 0.62), (0.6, 0.4, 0.03), W)
for x, y in [(0.58, 0.38), (1.12, 0.38), (0.58, 0.72), (1.12, 0.72)]:
    box("documents", (x, y, 0.31), (0.04, 0.04, 0.6), Wd, 0.003)
box("documents", (0.78, 0.55, 0.66), (0.3, 0.24, 0.05), M("Ordner", (0.15, 0.3, 0.6), 0.5), 0.004, rot=0.2)
box("documents", (0.95, 0.5, 0.645), (0.21, 0.29, 0.01), papier, 0, rot=-0.3)
box("documents", (1.02, 0.62, 0.66), (0.12, 0.08, 0.03), M("Geld", (0.35, 0.55, 0.35), 0.6), 0.003)

# GOBAG: Rucksack
rs = M("Rucksack", (0.32, 0.38, 0.22), 0.8)
rs2 = M("Rucksack2", (0.24, 0.28, 0.16), 0.8)
box("goBag", (1.55, 0.0, 0.3), (0.38, 0.24, 0.6), rs, 0.09)
box("goBag", (1.55, -0.13, 0.22), (0.3, 0.08, 0.26), rs2, 0.04)
box("goBag", (1.55, 0.0, 0.63), (0.36, 0.26, 0.1), rs2, 0.04)

# Kamera: orthografisch, isometrische Ecke
t = Vector((-0.05, 0.25, 0.95))
az, el, dist = math.radians(32), math.radians(27), 9
bpy.ops.object.camera_add()
cam = link(bpy.context.active_object, "camera")
cam.name = "RaumKamera"
cam.data.type = "ORTHO"
cam.data.ortho_scale = 4.6
cam.location = t + Vector((
    dist * math.sin(az) * math.cos(el),
    -dist * math.cos(az) * math.cos(el),
    dist * math.sin(el),
))
aim(cam, t)
sc.camera = cam


def area(name, loc, energy, size, color, target):
    bpy.ops.object.light_add(type="AREA", location=loc)
    lamp = link(bpy.context.active_object, "light")
    lamp.name = name
    lamp.data.energy = energy
    lamp.data.size = size
    lamp.data.color = color
    aim(lamp, target)


area("Deckenlicht", (0, 0.2, 2.55), 260, 1.6, (1.0, 0.86, 0.68), (0, 0.2, 0))
area("Fill", (2.5, -3, 2.5), 140, 4, (0.8, 0.88, 1.0), (0, 0.5, 0.8))
area("Raumfill", (-0.5, -2.5, 1.5), 120, 3, (1.0, 0.95, 0.88), (-0.5, 0.8, 0.9))

world = sc.world or bpy.data.worlds.new("World")
sc.world = world
world.use_nodes = True
bg = world.node_tree.nodes["Background"]
bg.inputs["Color"].default_value = (0.9, 0.85, 0.78, 1)
bg.inputs["Strength"].default_value = 0.35

r = sc.render
r.engine = "CYCLES"
sc.cycles.samples = 128
sc.cycles.use_denoising = True
r.film_transparent = False
r.resolution_x, r.resolution_y, r.resolution_percentage = 2000, 1400, 100
r.image_settings.file_format = "PNG"
r.image_settings.color_mode = "RGB"
sc.view_settings.view_transform = "AgX"
sc.view_settings.look = "AgX - Punchy"

if "--" in sys.argv:
    bpy.ops.wm.save_as_mainfile(filepath=sys.argv[sys.argv.index("--") + 1])
print("Vorratsraum gebaut:", len(col.objects), "Objekte")
