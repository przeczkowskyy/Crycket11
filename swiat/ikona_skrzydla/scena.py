# -*- coding: utf-8 -*-
"""Ikona BUTTERFLY EFFECT w Blenderze: każdy piksel rysunku to klocek ze ściętymi krawędziami i wypustką. Uruchamia ją ikona.py.
blender -b --factory-startup -P scena.py -- <klocki.npz> <wynik.png> <szerokość> <wysokość> <próbki>
Klocek: x, y (środek, w pikselach arkusza, y w górę), szerokość, wysokość, grubość, r, g, b, świecenie, wypustka (0/1), połysk (0/1)."""
import math, sys
import bpy, numpy as np
from mathutils import Euler

PLIK, WYNIK, SZ, WYS, PROBKI = (lambda a: (a[0], a[1], int(a[2]), int(a[3]), int(a[4])))(sys.argv[sys.argv.index("--") + 1:])
S = .01
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
lin = lambda u: u / 12.92 if u <= .04045 else ((u + .055) / 1.055) ** 2.4


def material(n, szorstko, polysk):
    m = bpy.data.materials.new(n); m.use_nodes = True; t = m.node_tree; p = t.nodes["Principled BSDF"]
    a = t.nodes.new("ShaderNodeAttribute"); a.attribute_name = "barwa"
    p.inputs["Roughness"].default_value = szorstko; p.inputs["Specular IOR Level"].default_value = polysk
    t.links.new(a.outputs["Color"], p.inputs["Base Color"]); t.links.new(a.outputs["Color"], p.inputs["Emission Color"])
    k = t.nodes.new("ShaderNodeMath"); k.operation = "MULTIPLY"; k.inputs[1].default_value = .5
    t.links.new(a.outputs["Alpha"], k.inputs[0]); t.links.new(k.outputs[0], p.inputs["Emission Strength"]); return m


def zbuduj(kl, mat):
    v, f, b = [], [], []
    n = 14; kat = np.arange(n) / n * 2 * np.pi
    for x, y, w, h, z, r, g, bl, sw, wyp, _ in kl:
        s = min(9., .11 * min(w, h)); lu = .25  # ścięcie krawędzi i szpara między klockami
        o = len(v)
        for d, zz in ((lu, -30.), (lu, z - s), (lu + s * .35, z - s * .35), (lu + s, z)):
            v += [(x + a * (w / 2 - d), y + c * (h / 2 - d), zz) for a, c in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for i in range(3):
            f += [(o + i * 4 + j, o + i * 4 + (j + 1) % 4, o + i * 4 + 4 + (j + 1) % 4, o + i * 4 + 4 + j) for j in range(4)]
        f.append((o + 12, o + 13, o + 14, o + 15))
        if wyp:
            q, o = min(w, h), len(v)
            for rr, zz in ((.30, 0), (.30, .13), (.285, .165), (.25, .185)):
                v += [(x + math.cos(a) * rr * q, y + math.sin(a) * rr * q, z + zz * q) for a in kat]
            for i in range(3):
                f += [(o + i * n + j, o + i * n + (j + 1) % n, o + (i + 1) * n + (j + 1) % n, o + (i + 1) * n + j) for j in range(n)]
            f.append(tuple(range(o + 3 * n, o + 4 * n)))
        b += [(lin(r), lin(g), lin(bl), sw)] * (len(v) - len(b))
    me = bpy.data.meshes.new(mat.name); me.from_pydata((np.array(v) * S).tolist(), [], f)
    a = me.color_attributes.new("barwa", "FLOAT_COLOR", "POINT"); a.data.foreach_set("color", np.array(b, np.float32).ravel())
    me.materials.append(mat); o = bpy.data.objects.new(mat.name, me); sc.collection.objects.link(o)


K = np.load(PLIK)["k"]
zbuduj(K[K[:, 10] < .5], material("klocki", .42, .14)); zbuduj(K[K[:, 10] >= .5], material("polysk", .22, .18))

L = bpy.data.lights.new("slonce", "SUN"); L.energy = 2.75; L.angle = math.radians(9); L.color = (1, .97, .90)
o = bpy.data.objects.new("slonce", L); o.rotation_euler = Euler((math.radians(-34), math.radians(-30), 0)); sc.collection.objects.link(o)  # z góry i z lewej
w = bpy.data.worlds.new("niebo"); w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.86, .95, 1, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .42; sc.world = w
c = bpy.data.cameras.new("kamera"); c.type = "ORTHO"; c.ortho_scale = max(SZ, WYS) * S; c.clip_end = 100
o = bpy.data.objects.new("kamera", c); o.location = (SZ * S / 2, WYS * S / 2, 20); sc.collection.objects.link(o); sc.camera = o
sc.render.engine = "CYCLES"; sc.cycles.samples = PROBKI; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 4
try:
    p = bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type = "OPTIX"; p.get_devices()
    for d in p.devices:
        d.use = d.type == "OPTIX"
    sc.cycles.device = "GPU"
except Exception as e:  # bez karty graficznej policzy procesor
    print("procesor:", e)
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = SZ, WYS, 100
sc.render.film_transparent = True; sc.view_settings.view_transform = "Standard"; sc.view_settings.look = "None"
sc.render.image_settings.file_format = "PNG"; sc.render.image_settings.color_mode = "RGBA"; sc.render.filepath = WYNIK
bpy.ops.wm.save_as_mainfile(filepath=WYNIK[:-4] + ".blend")
bpy.ops.render.render(write_still=True)
print("GOTOWE", WYNIK)
