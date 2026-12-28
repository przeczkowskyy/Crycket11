# -*- coding: utf-8 -*-
"""Sala tronowa ROYAL ORB w Blenderze. Uruchamia to rysuj.py:
blender -b --factory-startup -P scena.py -- wyglad <folder> <szer> <wys> <próbki> <kadr:rzadkość:zwierzak albo -> …      nieruchome kadry (uklad.KADRY)
blender -b --factory-startup -P scena.py -- ruch <folder> <szer> <wys> <próbki> <klatki 60/s po przecinku> [--zapiecz plik.npz] [--zapisz plik.blend]
ruch: trzy uderzenia serca łamią obręcze (odłamki liczy fizyka Blendera), a kula otwiera się jak kwiat (krzywe płatków). --zapiecz oddaje ten ruch do gry (zapiecz.py)."""
import bpy, math, os, re, sys, time
import numpy as np
from mathutils import Matrix, Quaternion, Vector
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU)
import uklad as U  # noqa: E402
A = sys.argv[sys.argv.index("--") + 1:]
TRYB, WY, SZER, WYS, PROBKI, RESZTA = A[0], A[1], int(A[2]), int(A[3]), int(A[4]), A[5:]
G = np.load(os.path.join(WY, "geom.npz"), allow_pickle=True)
Q = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)  # Roblox (Y w górę) → Blender (Z w górę)
lin = lambda c: np.where(c <= 0.04045, c / 12.92, ((np.maximum(c, 0) + 0.055) / 1.055) ** 2.4)
rgb = lambda h: tuple(float(q) for q in lin(np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])))
bpy.ops.wm.read_factory_settings(use_empty=True)
S = bpy.context.scene
S.render.fps = 60

# ------------------------------------------------------------------ materiały i siatki
MAT, ME, OB = {}, {}, {}
CEG = bpy.data.images.load(os.path.join(KOR, "assets", "processed", "Crycket11", "C11Cegielki.png"))


def material(tex, swieci=0.0, krycie=1.0):
    k = (tex, swieci, krycie)
    if k in MAT:
        return MAT[k]
    m = bpy.data.materials.new("m%d" % len(MAT)); m.use_nodes = True
    N, L = m.node_tree.nodes, m.node_tree.links; N.clear()
    wy, at, ob = N.new("ShaderNodeOutputMaterial"), N.new("ShaderNodeVertexColor"), N.new("ShaderNodeObjectInfo"); at.layer_name = "Barwa"

    def razy(a, b):
        x = N.new("ShaderNodeMix"); x.data_type, x.blend_type = "RGBA", "MULTIPLY"; x.inputs[0].default_value = 1
        L.new(a, x.inputs[6]); L.new(b, x.inputs[7]); return x.outputs[2]
    kol = razy(at.outputs[0], ob.outputs["Color"])
    if tex:
        t = N.new("ShaderNodeTexImage"); t.image, t.interpolation = CEG, "Linear"; kol = razy(kol, t.outputs[0])
    if swieci:
        b = N.new("ShaderNodeEmission"); b.inputs["Strength"].default_value = swieci; L.new(kol, b.inputs["Color"])
    else:
        b = N.new("ShaderNodeBsdfPrincipled"); b.inputs["Roughness"].default_value = .7; b.inputs["Specular IOR Level"].default_value = .2; L.new(kol, b.inputs["Base Color"])
    if krycie < 1:
        p, mi = N.new("ShaderNodeBsdfTransparent"), N.new("ShaderNodeMixShader"); mi.inputs[0].default_value = krycie
        L.new(p.outputs[0], mi.inputs[1]); L.new(b.outputs[0], mi.inputs[2]); L.new(mi.outputs[0], wy.inputs[0]); m.surface_render_method = "BLENDED"
    else:
        L.new(b.outputs[0], wy.inputs[0])
    MAT[k] = m
    return m


def zloz(nazwa, w, t, kol, uv, mat):  # w: punkty Roblox, t: trójki, kol i uv na róg trójki
    me = bpy.data.meshes.new(nazwa); n = len(t)
    me.vertices.add(len(w)); me.vertices.foreach_set("co", (w @ Q.T).astype(np.float32).ravel())
    me.loops.add(n * 3); me.loops.foreach_set("vertex_index", t.ravel().astype(np.int32))
    me.polygons.add(n); me.polygons.foreach_set("loop_start", np.arange(n, dtype=np.int32) * 3)
    c = np.ones((n * 3, 4), np.float32); c[:, :3] = lin(kol)
    me.color_attributes.new("Barwa", "FLOAT_COLOR", "CORNER").data.foreach_set("color", c.ravel())
    if uv is not None:
        u = uv.copy(); u[:, 1] = 1 - u[:, 1]; me.uv_layers.new(name="UV").data.foreach_set("uv", u.astype(np.float32).ravel())
    me.update(calc_edges=True); me.materials.append(mat)
    return me


def siatka(n, swieci=None, krycie=1.0):
    neon, bez = (bool(x) for x in G[n + "_s"])
    s = (1.9 if neon else 0) if swieci is None else swieci
    k = (n, s, krycie)
    if k not in ME:
        v, b = G[n + "_v"].astype(float), G[n + "_b"]; f = len(v); kr = KROKI[n]
        w = v.reshape(-1, 3); t = (np.arange(f)[:, None] * 4 + np.array([[0, 1, 2, 0, 2, 3]])).reshape(-1, 3)
        kol = np.array([[int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)] for h in b])[np.arange(f).repeat(6)]
        no = np.cross(v[:, 1] - v[:, 0], v[:, 3] - v[:, 0]); no /= np.linalg.norm(no, axis=1)[:, None]
        q = 1 / (16 * kr); uv = np.empty((f, 4, 2))  # tak samo liczy Cegielki.uv
        for i in range(f):
            x, y, z = no[i]; p = v[i]
            if abs(y) > .5: uv[i] = np.c_[p[:, 0], p[:, 2]] * q
            elif abs(x) > .5: uv[i] = np.c_[-p[:, 2] if x > 0 else p[:, 2], -p[:, 1]] * q
            else: uv[i] = np.c_[p[:, 0] if z > 0 else -p[:, 0], -p[:, 1]] * q
        ME[k] = zloz(n, w, t, kol, uv.reshape(-1, 2)[t.ravel()], material(not bez and not neon, s, krycie))
    return ME[k]


KROKI = {n[:-2]: float(G[n]) for n in G.files if n.endswith("_k")}


def obrot(o):  # stopnie wokół Y albo trzy kąty XYZ (jak CFrame.Angles) → macierz w układzie Blendera
    if np.ndim(o) == 2:
        R = np.asarray(o)
    else:
        a, b, c = np.radians((0, o, 0) if np.ndim(o) == 0 else o)
        X = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]]); Y = np.array([[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]]); Z = np.array([[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]])
        R = X @ Y @ Z
    return Matrix((Q @ R @ Q.T).tolist())


def postaw(n, p, o=0, k=1.0, barwa=None, swieci=None, krycie=1.0, nazwa=None, cien=True):
    x = bpy.data.objects.new(nazwa or n, siatka(n, swieci, krycie)); S.collection.objects.link(x)
    x.rotation_mode = "QUATERNION"; x.location = Q @ np.array(p, float); x.rotation_quaternion = obrot(o).to_quaternion()
    k = (k, k, k) if np.ndim(k) == 0 else k
    x.scale = (k[0], k[2], k[1]); x.color = (*(rgb(barwa) if barwa else (1, 1, 1)), 1); x.visible_shadow = cien
    OB.setdefault(nazwa or n, []).append(x)
    return x


# ------------------------------------------------------------------ zwierzak z danych gry
def cyfra(c): return 58 if c == 125 else c - 35


def zwierzak(ident, p, o=180, k=1.4):
    s = open(os.path.join(KOR, "zrodla", "wspolne", "Zwierzaki", "Dane", ident + ".luau"), encoding="utf-8").read()
    zak, kr = float(re.search(r"zakres = ([\d.]+)", s)[1]), float(re.search(r"krok = ([\d.]+)", s)[1])
    st = {m[1]: np.array([float(q) for q in m[2].split(",")]) for m in re.finditer(r'\{ "(\w+)", "\w*", ([-\d., ]+) \}', s)}
    for m in re.finditer(r'\{ kosc = "(\w+)"(.*?)v = \[\[(.*?)\]\], t = \[\[(.*?)\]\]', s, re.S):
        v = np.array([[cyfra(ord(c)) for c in m[3][i:i + 12]] for i in range(0, len(m[3]), 12)], float); t = np.array([[cyfra(ord(c)) for c in m[4][i:i + 6]] for i in range(0, len(m[4]), 6)])
        w = (v[:, [0, 2, 4]] * 90 + v[:, [1, 3, 5]]) * 2 * zak / 8099 - zak + st[m[1]]; t = t[:, [0, 2, 4]] * 90 + t[:, [1, 3, 5]]
        no = v[:, 6:9] / 44.5 - 1; q = 1 / (16 * kr); uv = np.empty((len(w), 2))
        for i, (x, y, z) in enumerate(no):
            uv[i] = (w[i, 0] * q, w[i, 2] * q) if abs(y) >= max(abs(x), abs(z)) else ((-w[i, 2] if x > 0 else w[i, 2]) * q, -w[i, 1] * q) if abs(x) >= abs(z) else ((w[i, 0] if z > 0 else -w[i, 0]) * q, -w[i, 1] * q)
        me = zloz(ident + m[1], w, t, (v[:, 9:12] / 89)[t.ravel()], uv[t.ravel()], material(True, 1.6 if "neon = true" in m[2] else 0))
        x = bpy.data.objects.new(ident + m[1], me); S.collection.objects.link(x); x.rotation_mode = "QUATERNION"
        x.location, x.rotation_quaternion, x.scale = Q @ np.array(p, float), obrot(o).to_quaternion(), (k, k, k); OB.setdefault("zwierzak", []).append(x)


# ------------------------------------------------------------------ sala
def sala(rz, sztandarow):
    ks, sw, sz = U.BARWY[rz]
    postaw("podloga", (0, 0, 0)); postaw("spod", (0, 0, 0)); postaw("okna", (0, 0, 0)); postaw("schody", (0, 0, 0)); postaw("tron", U.TRON); postaw("postument", U.POSTUMENT)
    for x, z in U.KOLUMNY:
        postaw("kolumna", (x, 0, z)); postaw("ogien", (x, 11, z), 0, 1, sw, 1.3); postaw("zar", (x, 11, z + .55), 0, 1, "FFF4D8", 1.3)
        lampa("Pochodnia", "POINT", rgb(sw), (x, 12.6, z + .5), None, 900, shadow_soft_size=1.0)
    for x, z in U.KOLUMNY[6 - sztandarow:]:
        for n in ("plotno", "drzewce", "godlo"): postaw(n, (x, U.SZTANDAR[1], z + U.SZTANDAR[2]), 0, 1, sz if n == "plotno" else None)
    for n in ("ksiezycL", "ksiezycP"):
        postaw(n, U.KSIEZYC, 0, 1, ks, 1.0, cien=False)
    for i in range(12):
        x = postaw("promien", (U.KSIEZYC[0], U.KSIEZYC[1], U.KSIEZYC[2] - 1.5 - .05 * i), (0, 0, 30 * i + 15), (1, 1 if i % 2 else .8, 1), sw, 1.0, .16, cien=False)
    for m, x, y, z, k, o in U.CHMURY:
        postaw("chmura%d" % m, (x, y, z), o, k, cien=False)
    postaw("stadion", U.STADION, 0, 1, cien=False)
    for x, z in U.MASZTY:
        for n in ("maszt", "lampy"):
            postaw(n, (U.STADION[0] + x, U.STADION[1], U.STADION[2] + z), math.degrees(math.atan2(-x, -z)), 1, cien=False)
    niebo()


def niebo():
    n, w, t, k = 40, [], [], []
    for (y0, r0, h), (y1, r1, _) in zip(U.NIEBO, U.NIEBO[1:]):
        c = np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]) / 255
        for j in range(n):
            f0, f1 = (2 * math.pi * q / n for q in (j, j + 1)); i = len(w)
            w += [(r0 * math.sin(f0), y0, r0 * math.cos(f0)), (r0 * math.sin(f1), y0, r0 * math.cos(f1)), (r1 * math.sin(f1), y1, r1 * math.cos(f1)), (r1 * math.sin(f0), y1, r1 * math.cos(f0))]
            t += [(i, i + 1, i + 2), (i, i + 2, i + 3)]; k += [c] * 6
    me = zloz("niebo", np.array(w), np.array(t), np.array(k), None, material(False, 1.0))
    x = bpy.data.objects.new("niebo", me); S.collection.objects.link(x); x.visible_shadow = False
    g = np.random.default_rng(7)
    for i in range(90):
        f, y = g.uniform(-1.3, 1.3), g.uniform(6, 85); b = g.choice([.5, .7, 1.0]); p = (138 * math.sin(f), y, -138 * math.cos(f))
        x = bpy.data.objects.new("gwiazda", blok()); S.collection.objects.link(x); x.location = Q @ np.array(p); x.scale = (b, b, b); x.color = (*rgb(["FFF4D8", "D8D0FF", "FFD8F0", "BCE8FF"][i % 4]), 1); x.visible_shadow = False


def blok():
    if "blok" not in ME:
        v = np.array([(x, y, z) for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]); f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        t = np.array([q for a, b, c, d in f for q in ((a, b, c), (a, c, d))]); ME["blok"] = zloz("blok", v, t, np.ones((36, 3)), None, material(False, 1.6))
    return ME["blok"]


def lampa(nazwa, typ, barwa, poz, cel, sila, **o):
    l = bpy.data.lights.new(nazwa, typ); l.color = barwa
    for a, b in o.items(): setattr(l, a, b)
    x = bpy.data.objects.new(nazwa, l); S.collection.objects.link(x); x.location = Q @ np.array(poz, float); l.energy = sila
    if cel:
        x.rotation_mode = "QUATERNION"; x.rotation_quaternion = Vector(Q @ (np.array(cel, float) - np.array(poz, float))).to_track_quat("-Z", "Y")
    return x


def swiatlo(rz):
    sw = rgb(U.BARWY[rz][1])
    wo = bpy.data.worlds.new("Swiat"); S.world = wo; wo.use_nodes = True
    t = wo.node_tree.nodes.get("Background") or wo.node_tree.nodes.new("ShaderNodeBackground")
    t.inputs[0].default_value, t.inputs[1].default_value = (*rgb("8C7CE0"), 1), .75
    lampa("Klucz", "SUN", rgb("FFE9D0"), (-9, 16, 14), (0, 3, -2), 1.9, angle=.05)
    lampa("Kontra", "AREA", sw, (0, 14, -22), (0, 5, 0), 5200, size=14)
    lampa("Kula", "POINT", sw, (0, 4.2, 6.5), None, 260, shadow_soft_size=.8)


KAM = bpy.data.objects.new("Kamera", bpy.data.cameras.new("Kamera")); S.collection.objects.link(KAM); S.camera = KAM
KAM.data.sensor_fit, KAM.data.sensor_height, KAM.data.clip_start, KAM.data.clip_end = "VERTICAL", 24, .1, 600


def kamera(p, c, fov):
    KAM.location = Q @ np.array(p, float); KAM.rotation_mode = "QUATERNION"
    KAM.rotation_quaternion = Vector(Q @ (np.array(c, float) - np.array(p, float))).to_track_quat("-Z", "Y"); KAM.data.lens = 12 / math.tan(math.radians(fov) / 2)


def os_platka(i, kat, r=4.5, y=-8.5, krok=.05 * 3.1):  # obrót płatka wokół zawiasu przy dnie kuli → macierz 4 × 4 (Roblox, względem środka kuli)
    f = math.radians(60 * i); d = np.array([math.sin(f), 0, math.cos(f)]); k = np.array([d[2], 0, -d[0]]); a = math.radians(kat)  # d: na zewnątrz, k: oś zawiasu
    K = np.array([[0, -k[2], k[1]], [k[2], 0, -k[0]], [-k[1], k[0], 0]]); R = np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * K @ K
    h = d * r * krok + np.array([0, y * krok, 0]); M = np.eye(4); M[:3, :3], M[:3, 3] = R, h - R @ h
    return M


def kula(p=None, otw=0, obrecze=True, kor=None):
    p = np.array(p or (U.KULA if otw else U.WISI), float)
    for i in range(6):
        M = os_platka(i, otw); postaw("platek%d" % i, p + M[:3, 3], M[:3, :3])
        if i == 0: postaw("lapka", p + M[:3, 3] + M[:3, :3] @ np.array([0, 0, 14 * .155]), M[:3, :3])
        if otw:
            M = os_platka(i + .5, otw * .6, 1.5); f = math.radians(60 * i + 30); Y = np.array([[math.cos(f), 0, math.sin(f)], [0, 1, 0], [-math.sin(f), 0, math.cos(f)]]); postaw("lisc", p + M[:3, 3], M[:3, :3] @ Y)
    postaw("korona", kor or p + (0, 1.62, 0))
    for a, o in enumerate(((14, 0, 0), (46, 34, 0), (48, -48, 0)) if obrecze else ()):
        for i in range(8):
            R = np.array(obrot(o)); R = Q.T @ R @ Q; f = math.radians(45 * i); Y = np.array([[math.cos(f), 0, math.sin(f)], [0, 1, 0], [-math.sin(f), 0, math.cos(f)]])
            M = R @ Y; postaw("obrecz", np.array(p) + M @ np.array([0, 0, 2.42]), M, nazwa="obrecz%d_%d" % (a, i))


def obraz():
    S.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items else "BLENDER_EEVEE_NEXT"
    R = S.render; R.resolution_x, R.resolution_y, R.resolution_percentage = SZER, WYS, 100
    R.image_settings.file_format, R.image_settings.color_mode = "PNG", "RGB"
    S.eevee.taa_render_samples, S.eevee.use_raytracing, S.eevee.use_shadows = PROBKI, False, True
    S.view_settings.view_transform, S.view_settings.look = "Standard", "None"
    gr = bpy.data.node_groups.new("Obraz", "CompositorNodeTree"); S.compositing_node_group = gr
    gr.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    rl, gl, ou = gr.nodes.new("CompositorNodeRLayers"), gr.nodes.new("CompositorNodeGlare"), gr.nodes.new("NodeGroupOutput")
    for n, v in (("Type", "Bloom"), ("Quality", "Medium"), ("Threshold", 1.0), ("Strength", .35), ("Size", .5), ("Saturation", 1.0)):
        if n in gl.inputs: gl.inputs[n].default_value = v
    gr.links.new(rl.outputs[0], gl.inputs[0]); gr.links.new(gl.outputs[0], ou.inputs[0])


def rysuj(nazwa):
    S.render.filepath = os.path.join(WY, nazwa + ".png"); bpy.ops.render.render(write_still=True)


if TRYB == "wyglad":
    obraz(); poprz = None
    for i, x in enumerate(RESZTA):
        kadr, rz, zw = x.split(":")
        if (rz, zw) != poprz:
            for o in list(S.collection.objects):
                if o != KAM: bpy.data.objects.remove(o)
            OB.clear(); poprz = rz, zw
            sala(rz, {"spokoj": 0, "rare": 2, "epic": 4}.get(rz, 6)); swiatlo(rz)
            if zw in ("-", "k0", "k60", "k105"):
                kula(otw=0 if zw == "-" else int(zw[1:]), obrecze=zw == "-", kor=(0, 7.2, 2.5) if zw in ("k60", "k105") else None)
            elif zw != "0":
                for w, q in enumerate(zw.split("+")):
                    if w == 0: zwierzak(q, U.SIEDZI, 180, U.SKALA)
                    else:
                        x_, z_, h = U.PODESTY[(w - 1) % 4]; postaw("podest", (x_, h, z_), 0, .8); zwierzak(q, (x_, h, z_), 180, 1.1)
        kamera(*U.KADRY[kadr]); rysuj("%02d" % i)
elif TRYB == "ruch":
    import ruch  # noqa: F401  (ustawia całą animację i rysuje)
    ruch.zrob(sys.modules["__main__"], RESZTA)
print("GOTOWE", "%.1f s" % time.process_time(), flush=True)
