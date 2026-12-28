# -*- coding: utf-8 -*-
"""Światło obrazków sklepu w Blenderze: dla każdej bryły (<nazwa>.npz z bryly.py) dwa obrazy z tej samej kamery:
<nazwa>_nr.png: numer ścianki w barwie (bez wygładzania), <nazwa>_sw.png: szara glina ze słońcem, cieniami i mrokiem w zakamarkach (0–1 w barwie).
blender -b --factory-startup -P scena.py -- <folder> [nazwa …]   (bez nazw: wszystkie .npz, które nie mają jeszcze obrazów). Uruchamia go zrob.py."""
import glob, math, os, sys, time
import bpy, numpy as np
from mathutils import Vector

arg = sys.argv[sys.argv.index("--") + 1:]
FOLDER, NAZWY = arg[0], arg[1:]
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)

# ---------------------------------------------------------------- materiały
nr = bpy.data.materials.new("nr"); nr.use_nodes = True; t = nr.node_tree; t.nodes.clear()
a, e, w = t.nodes.new("ShaderNodeAttribute"), t.nodes.new("ShaderNodeEmission"), t.nodes.new("ShaderNodeOutputMaterial")
a.attribute_name = "nr"; t.links.new(a.outputs["Color"], e.inputs["Color"]); t.links.new(e.outputs[0], w.inputs["Surface"])
gl = bpy.data.materials.new("glina"); gl.use_nodes = True; t = gl.node_tree; t.nodes.clear()
d, w = t.nodes.new("ShaderNodeBsdfDiffuse"), t.nodes.new("ShaderNodeOutputMaterial")
d.inputs["Color"].default_value = (.62, .62, .62, 1); t.links.new(d.outputs[0], w.inputs["Surface"])

# ---------------------------------------------------------------- słońce z lewej u góry, od strony patrzącego (tak jak w render() z modele/kostki_krol.py)
L = bpy.data.lights.new("slonce", "SUN"); L.energy = 3.1; L.angle = math.radians(5)
s = bpy.data.objects.new("slonce", L); s.rotation_euler = Vector((-.45, .72, .53)).to_track_quat("Z", "Y").to_euler(); sc.collection.objects.link(s)
W = bpy.data.worlds.new("niebo"); W.use_nodes = True; tlo = W.node_tree.nodes["Background"]; tlo.inputs[0].default_value = (1, 1, 1, 1); sc.world = W
c = bpy.data.cameras.new("kamera"); c.type = "ORTHO"; kam = bpy.data.objects.new("kamera", c); sc.collection.objects.link(kam); sc.camera = kam

r = sc.render; r.engine = "CYCLES"; sc.cycles.max_bounces = 3; sc.cycles.use_adaptive_sampling = False
try:
    p = bpy.context.preferences.addons["cycles"].preferences; p.compute_device_type = "OPTIX"; p.get_devices()
    for q in p.devices:
        q.use = q.type == "OPTIX"
    sc.cycles.device = "GPU"
except Exception as x:  # bez karty graficznej policzy procesor
    print("procesor:", x)
r.film_transparent = True; r.dither_intensity = 0; r.resolution_percentage = 100
sc.view_settings.view_transform = "Raw"; sc.view_settings.look = "None"
r.image_settings.file_format = "PNG"; r.image_settings.color_mode = "RGBA"; r.image_settings.compression = 15
r.use_persistent_data = False


def siatka(z):
    v, dl = z["v"], z["dl"]
    me = bpy.data.meshes.new("b"); me.vertices.add(len(v)); me.vertices.foreach_set("co", v.ravel())
    me.loops.add(len(v)); me.loops.foreach_set("vertex_index", np.arange(len(v), dtype=np.int32))
    me.polygons.add(len(dl)); me.polygons.foreach_set("loop_start", (np.cumsum(dl) - dl).astype(np.int32))
    me.update(calc_edges=True)
    i = np.arange(1, len(dl) + 1); k = np.stack([i & 255, i >> 8 & 255, i >> 16 & 255, np.full(len(i), 255)], 1) / 255
    at = me.color_attributes.new("nr", "FLOAT_COLOR", "POINT"); at.data.foreach_set("color", np.repeat(k, dl, 0).astype(np.float32).ravel())
    return me


def licz(plik):
    z = np.load(plik); n = plik[:-4]; me = siatka(z); o = bpy.data.objects.new("b", me); sc.collection.objects.link(o)
    Wp, Hp, k, sk = int(z["W"]), int(z["H"]), int(z["k"]), float(z["skala"])
    r.resolution_x, r.resolution_y = Wp * k, Hp * k
    c.ortho_scale = max(Wp, Hp) * sk; g = float(z["v"][:, 2].max()) + 10; c.clip_start, c.clip_end = 1, g - float(z["v"][:, 2].min()) + 50
    kam.location = (float(z["x0"]) + Wp * sk / 2, float(z["y0"]) - Hp * sk / 2, g)
    for mat, kon, pr, od, si, filtr in ((nr, "_nr", 1, False, 0, .01), (gl, "_sw", 32, True, .52, 1.2)):
        me.materials.clear(); me.materials.append(mat)
        sc.cycles.samples, sc.cycles.use_denoising, sc.cycles.filter_width = pr, od, filtr
        tlo.inputs[1].default_value = si; s.hide_render = mat is nr
        r.filepath = n + kon + ".png"; bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(o); bpy.data.meshes.remove(me)


pliki = [os.path.join(FOLDER, q + ".npz") for q in NAZWY] or sorted(glob.glob(os.path.join(FOLDER, "*.npz")))
t0 = time.time()
for q in pliki:
    if NAZWY or not os.path.exists(q[:-4] + "_sw.png") or os.path.getmtime(q[:-4] + "_sw.png") < os.path.getmtime(q):
        licz(q)
print("GOTOWE %d brył, %.1f s" % (len(pliki), time.time() - t0))
