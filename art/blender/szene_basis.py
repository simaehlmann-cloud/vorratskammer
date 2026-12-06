"""Gemeinsame Bausteine für die Nebenräume (Küche, Draußen) in Blender 5.x.

Gleicher Stil wie der Vorratsraum (build_vorratsraum.py): isometrische
Ortho-Kamera, Cycles, AgX. Jedes Objekt trägt die Eigenschaft ``zone``;
``klickflaechen()`` rechnet daraus die Bildausschnitte je Zone (Raster
1000 × 700), die in ``app/lib/features/scene/scene_layouts.dart`` stehen.

Wird von build_kueche.py und build_draussen.py importiert.
"""

import json
import math
import sys

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

sc = bpy.context.scene
col = None


def neue_sammlung(name):
    """Leert die Szene bis auf eine neue Sammlung ``name``."""
    global col
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    old = bpy.data.collections.get(name)
    if old:
        bpy.data.collections.remove(old)
    col = bpy.data.collections.new(name)
    sc.collection.children.link(col)
    return col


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


def glas(name, color, alpha=0.35):
    """Durchscheinendes Glas mit farbigem Inhalt dahinter."""
    m = M(name, color, 0.08)
    b = principled(m)
    b.inputs["Transmission Weight"].default_value = 0.6
    b.inputs["Coat Weight"].default_value = 1.0
    return m


def wood(name, c1, c2, scale=(1, 18, 1)):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    b = principled(m)
    nt = m.node_tree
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


def kacheln(name, c1, c2, mortar, scale=6, width=0.5, height=0.5, offset=0.0):
    """Fliesen, Pflaster oder Mauerwerk über die Brick-Textur."""
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    b = principled(m)
    nt = m.node_tree
    tc = nt.nodes.new("ShaderNodeTexCoord")
    br = nt.nodes.new("ShaderNodeTexBrick")
    br.offset = offset
    br.inputs["Scale"].default_value = scale
    br.inputs["Mortar Size"].default_value = 0.015
    br.inputs["Brick Width"].default_value = width
    br.inputs["Row Height"].default_value = height
    br.inputs["Color1"].default_value = (*c1, 1)
    br.inputs["Color2"].default_value = (*c2, 1)
    br.inputs["Mortar"].default_value = (*mortar, 1)
    nt.links.new(tc.outputs["Object"], br.inputs["Vector"])
    nt.links.new(br.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.7
    return m


def rasen(name):
    """Wiese: Grün mit Rauschen in zwei Tönen."""
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    b = principled(m)
    nt = m.node_tree
    tc = nt.nodes.new("ShaderNodeTexCoord")
    ns = nt.nodes.new("ShaderNodeTexNoise")
    ns.inputs["Scale"].default_value = 14
    ns.inputs["Detail"].default_value = 8
    cr = nt.nodes.new("ShaderNodeValToRGB")
    cr.color_ramp.elements[0].color = (0.16, 0.30, 0.08, 1)
    cr.color_ramp.elements[1].color = (0.34, 0.50, 0.16, 1)
    nt.links.new(tc.outputs["Object"], ns.inputs["Vector"])
    nt.links.new(ns.outputs["Fac"], cr.inputs["Fac"])
    nt.links.new(cr.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.95
    return m


def link(o, zone):
    for c in o.users_collection:
        c.objects.unlink(o)
    col.objects.link(o)
    o["zone"] = zone
    return o


def box(zone, loc, size, m, bevel=0.01, rot=0.0, rot_xyz=None):
    bpy.ops.mesh.primitive_cube_add(location=loc)
    o = bpy.context.active_object
    o.scale = (size[0] / 2, size[1] / 2, size[2] / 2)
    # Nur die Skalierung einbacken: Ursprung bleibt in der Quadermitte,
    # damit sich gedrehte Quader um sich selbst drehen.
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    o.rotation_euler = rot_xyz or (0, 0, rot)
    if bevel:
        b = o.modifiers.new("bevel", "BEVEL")
        b.width = bevel
        b.segments = 2
    o.data.materials.append(m)
    return link(o, zone)


def cyl(zone, loc, r, h, m, verts=24, rot=None, r2=None):
    """Zylinder (oder mit ``r2`` Kegelstumpf), ``loc`` ist die Bodenmitte."""
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(
            radius=r, depth=h, location=(loc[0], loc[1], loc[2] + h / 2), vertices=verts
        )
    else:
        bpy.ops.mesh.primitive_cone_add(
            radius1=r, radius2=r2, depth=h,
            location=(loc[0], loc[1], loc[2] + h / 2), vertices=verts,
        )
    o = bpy.context.active_object
    bpy.ops.object.shade_smooth()
    if rot:
        o.rotation_euler = rot
    o.data.materials.append(m)
    return link(o, zone)


def stab(zone, a, b, r, m, verts=12):
    """Rundstab von Punkt ``a`` nach ``b``."""
    a, b = Vector(a), Vector(b)
    d = b - a
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=d.length, location=(a + b) / 2, vertices=verts)
    o = bpy.context.active_object
    o.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
    bpy.ops.object.shade_smooth()
    o.data.materials.append(m)
    return link(o, zone)


def kugel(zone, loc, r, m, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=loc, segments=24, ring_count=12)
    o = bpy.context.active_object
    o.scale = scale
    bpy.ops.object.shade_smooth()
    o.data.materials.append(m)
    return link(o, zone)


def aim(o, target):
    o.rotation_euler = (Vector(target) - o.location).to_track_quat("-Z", "Y").to_euler()


def kamera(t=(-0.05, 0.25, 0.95), ortho=4.6):
    """Gleiche Kamera wie im Vorratsraum (32° gedreht, 27° von oben)."""
    t = Vector(t)
    az, el, dist = math.radians(32), math.radians(27), 9
    bpy.ops.object.camera_add()
    cam = link(bpy.context.active_object, "camera")
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = ortho
    cam.location = t + Vector((
        dist * math.sin(az) * math.cos(el),
        -dist * math.cos(az) * math.cos(el),
        dist * math.sin(el),
    ))
    aim(cam, t)
    sc.camera = cam
    return cam


def area(name, loc, energy, size, color, target):
    bpy.ops.object.light_add(type="AREA", location=loc)
    lamp = link(bpy.context.active_object, "light")
    lamp.name = name
    lamp.data.energy = energy
    lamp.data.size = size
    lamp.data.color = color
    aim(lamp, target)
    return lamp


def welt(color, strength):
    world = sc.world or bpy.data.worlds.new("World")
    sc.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (*color, 1)
    bg.inputs["Strength"].default_value = strength


def render_einstellungen(samples=96):
    r = sc.render
    r.engine = "CYCLES"
    sc.cycles.samples = samples
    sc.cycles.use_denoising = True
    r.film_transparent = False
    # VORSCHAU=25 rendert schnell in 25 % Größe mit wenig Samples.
    import os
    vorschau = int(os.environ.get("VORSCHAU", "100"))
    if vorschau < 100:
        sc.cycles.samples = 16
    r.resolution_x, r.resolution_y, r.resolution_percentage = 2000, 1400, vorschau
    r.image_settings.file_format = "PNG"
    r.image_settings.color_mode = "RGB"
    sc.view_settings.view_transform = "AgX"
    sc.view_settings.look = "AgX - Punchy"


def klickflaechen(ignorieren=("room", "camera", "light")):
    """Bildausschnitt je Zone im Raster 1000 × 700 (links, oben, rechts, unten)."""
    dg = bpy.context.evaluated_depsgraph_get()
    zones = {}
    for o in col.objects:
        z = o.get("zone")
        if o.type != "MESH" or z in ignorieren:
            continue
        ev = o.evaluated_get(dg)
        me = ev.to_mesh()
        for v in me.vertices:
            p = world_to_camera_view(sc, sc.camera, ev.matrix_world @ v.co)
            b = zones.setdefault(z, [1, 1, 0, 0])
            b[:] = [min(b[0], p.x), min(b[1], 1 - p.y), max(b[2], p.x), max(b[3], 1 - p.y)]
        ev.to_mesh_clear()
    return {k: [round(v[0] * 1000), round(v[1] * 700), round(v[2] * 1000), round(v[3] * 700)]
            for k, v in zones.items()}


def abschluss(name):
    """Argumente nach ``--``: ``<bild.png>`` rendert, ``<datei.blend>``
    speichert; die Klickflächen landen immer als JSON neben dem Bild."""
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    flaechen = klickflaechen()
    print(name, "Klickflächen:", json.dumps(flaechen))
    for ziel in args:
        if ziel.endswith(".blend"):
            bpy.ops.wm.save_as_mainfile(filepath=ziel)
        elif ziel.endswith(".png"):
            with open(ziel[:-4] + ".json", "w") as f:
                json.dump(flaechen, f, indent=1)
            sc.render.filepath = ziel
            bpy.ops.render.render(write_still=True)
            print("gerendert:", ziel)
