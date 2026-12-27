# -*- coding: utf-8 -*-
"""Buduje w Blenderze scenę wyeksportowaną z gry (eksport.py), ożywia ją i rysuje klatki. Uruchamia to render.py:
blender -b --factory-startup -P scena_blender.py -- <scena> <pion|poziom> <szkic|pelny> <klatki po przecinku> [--zapisz plik.blend]"""
import bpy, gc, json, math, os, pickle, sys, time
import numpy as np
from mathutils import Matrix, Vector
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import kamera, plan  # noqa: E402
KOR = os.path.dirname(os.path.dirname(TU))
DOM = os.path.join(KOR, "robocze", "film_promo")
A = sys.argv[sys.argv.index("--") + 1:]
SC, WER, JAK, KLATKI = A[0], A[1], A[2], [int(x) for x in A[3].split(",")]
PELNY = JAK == "pelny"
sc = plan.SCENY[SC]
_p = os.path.join(DOM, "sceny2", SC + "@" + WER + ".pkl")
d = pickle.load(open(_p if os.path.exists(_p) else os.path.join(DOM, "sceny2", SC + ".pkl"), "rb"))
CIEMNO = sc["swiatlo"] == plan.CIEMNO
Q = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)  # układ Roblox (Y w górę) → Blender (Z w górę)
UKL = d["uklad"]
UR, UP = UKL[3:].reshape(3, 3), UKL[:3]


def swiat(p):  # punkt w układzie boiska → Blender
    return Vector(Q @ (UR @ np.array(p, float) + UP))


lin = lambda c: np.where(c <= 0.04045, c / 12.92, ((np.maximum(c, 0) + 0.055) / 1.055) ** 2.4)
bpy.ops.wm.read_factory_settings(use_empty=True)
S = bpy.context.scene
S.render.fps = 30

# ------------------------------------------------------------------ czas: każde ujęcie dostaje własny kawałek osi, żeby rozmycie ruchu nie łączyło ujęć
def czas_b(f):
    for i, q in enumerate(sc["ujecia"]):
        if q["od"] <= f < q["do"]:
            return f + 10 * i
    return f


BRZEGI = [(q["od"], q["do"] - 1) for q in sc["ujecia"]]

# ------------------------------------------------------------------ obrazki i materiały
SPIS = {}
for n, a in (lambda m: m.get("assets", m))(json.load(open(os.path.join(KOR, "assets", "manifest.json"), encoding="utf-8"))).items():
    if isinstance(a, dict) and a.get("roblox_image"):
        SPIS[str(a["roblox_image"])] = os.path.join(KOR, a["processed"])
OBR, MAT = {}, {}


def obraz(n):
    if n not in OBR:
        if n in d["obrazy"]:
            b = d["obrazy"][n]
            h, w = b.shape[:2]
            im = bpy.data.images.new(n, w, h)
            x = np.ones((h, w, 4), np.float32)
            x[..., :3] = b[::-1, :, :3] / 255
            im.pixels.foreach_set(x.ravel())
            im.pack()
        else:
            p = SPIS.get(n) or os.path.join(KOR, "assets", "processed", "Crycket11", n + ".png")
            if not os.path.exists(p):
                print("BRAK OBRAZKA", n)
                OBR[n] = None
                return None
            im = bpy.data.images.load(p)
        OBR[n] = im
    return OBR[n]


def material(tex, neon, szklo, niebo, dwie=False):
    k = (tex, neon, szklo, niebo, dwie)
    if k in MAT:
        return MAT[k]
    m = bpy.data.materials.new("%s%s%s" % (tex or "barwa", "_neon" if neon else "", "_niebo" if niebo else ""))
    m.use_nodes = True
    m.use_backface_culling = not dwie  # jak w grze: siatki mają tylko lico, więc kopuły i ściany z kartek nie zasłaniają kamery z tyłu
    if szklo:  # bez ziarna
        m.surface_render_method = "BLENDED"
    N, L = m.node_tree.nodes, m.node_tree.links
    N.clear()
    wy = N.new("ShaderNodeOutputMaterial")
    at = N.new("ShaderNodeVertexColor"); at.layer_name = "Barwa"
    ob = N.new("ShaderNodeObjectInfo")

    def razy(a, b):
        x = N.new("ShaderNodeMix"); x.data_type = "RGBA"; x.blend_type = "MULTIPLY"; x.inputs[0].default_value = 1
        L.new(a, x.inputs[6]); L.new(b, x.inputs[7])
        return x.outputs[2]
    kol = razy(at.outputs[0], ob.outputs["Color"])
    im = obraz(tex) if tex else None
    if im:
        t = N.new("ShaderNodeTexImage"); t.image = im; t.interpolation = "Linear"
        kol = razy(kol, t.outputs[0])
    if niebo or neon:
        b = N.new("ShaderNodeEmission")
        b.inputs["Strength"].default_value = (0.9 if CIEMNO else 1.0) if niebo else 2.2
        L.new(kol, b.inputs["Color"])
    else:
        b = N.new("ShaderNodeBsdfPrincipled")
        b.inputs["Roughness"].default_value = 0.62
        b.inputs["Specular IOR Level"].default_value = 0.25
        L.new(kol, b.inputs["Base Color"])
    wyn = b.outputs[0]
    if szklo:
        tr, mx = N.new("ShaderNodeBsdfTransparent"), N.new("ShaderNodeMixShader")
        L.new(ob.outputs["Alpha"], mx.inputs[0]); L.new(tr.outputs[0], mx.inputs[1]); L.new(wyn, mx.inputs[2])
        wyn = mx.outputs[0]
    L.new(wyn, wy.inputs[0])
    MAT[k] = m
    return m


# ------------------------------------------------------------------ siatki
def bryly():
    v = [(x, y, z) for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]
    c = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    d["siatki"]["blok"] = (v, c)
    n = 24
    v = [(x, math.cos(i / n * math.tau) / 2, math.sin(i / n * math.tau) / 2) for i in range(n) for x in (-.5, .5)]
    d["siatki"]["walec"] = (v, [(2 * i, 2 * i + 1, 2 * ((i + 1) % n) + 1, 2 * ((i + 1) % n)) for i in range(n)] + [tuple(2 * i for i in range(n)), tuple(2 * i + 1 for i in reversed(range(n)))])
    a, b = 20, 12
    v = [(math.cos(g) * math.cos(h) / 2, math.sin(g) / 2, math.cos(g) * math.sin(h) / 2) for j in range(b + 1) for i in range(a) for g, h in [(math.pi * (j / b - .5), i / a * math.tau)]]
    d["siatki"]["kula"] = (v, [(j * a + i, (j + 1) * a + i, (j + 1) * a + (i + 1) % a, j * a + (i + 1) % a) for j in range(b) for i in range(a)])


bryly()
ME = {}


def siatka(nr, mat):
    k = (nr, mat.name)
    if k in ME:
        return ME[k]
    s = d["siatki"][nr]
    me = bpy.data.meshes.new("s%s" % nr)
    if isinstance(s, tuple):
        me.from_pydata([tuple(Q @ np.array(p)) for p in s[0]], [], s[1])
        me.color_attributes.new("Barwa", "FLOAT_COLOR", "CORNER").data.foreach_set("color", np.ones(len(me.loops) * 4, np.float32))
        roz = np.ones(3)
    else:
        w, t, kk, roz = s["w"] @ Q.T, s["t"], s["k"], s["roz"]
        n = len(t)
        me.vertices.add(len(w)); me.vertices.foreach_set("co", w.astype(np.float32).ravel())
        me.loops.add(n * 3); me.loops.foreach_set("vertex_index", t[:, :3].ravel())
        me.polygons.add(n); me.polygons.foreach_set("loop_start", np.arange(n, dtype=np.int32) * 3)
        c = kk[t[:, 3:].ravel()].astype(np.float32).copy()
        c[:, :3] = lin(c[:, :3])
        c[:, 3] = 1
        me.color_attributes.new("Barwa", "FLOAT_COLOR", "CORNER").data.foreach_set("color", c.ravel())
        if s["uv"] is not None:
            uv = s["uv"].reshape(-1, 2).copy(); uv[:, 1] = 1 - uv[:, 1]
            me.uv_layers.new(name="UV").data.foreach_set("uv", uv.ravel())
        me.update(calc_edges=True)
    me.materials.append(mat)
    ME[k] = (me, np.where(roz < 1e-6, 1, roz))
    return ME[k]


# ------------------------------------------------------------------ części i ruch
AKT = bpy.data.actions.new("Ruch")
WAR = AKT.layers.new("w").strips.new(type="KEYFRAME")


def krzywe(o, sciezka, czasy, wart):  # wart: klatki × kanały
    if not o.animation_data:
        o.animation_data_create()
        sl = AKT.slots.new("OBJECT" if isinstance(o, bpy.types.Object) else "CAMERA", o.name)
        o.animation_data.action, o.animation_data.action_slot = AKT, sl
    fc = WAR.channelbag(o.animation_data.action_slot, ensure=True).fcurves
    n = len(czasy)
    for i in range(wart.shape[1]):
        k = fc.new(sciezka, index=i) if wart.shape[1] > 1 else fc.new(sciezka)
        k.keyframe_points.add(n)
        co = np.empty((n, 2), np.float32); co[:, 0], co[:, 1] = czasy, wart[:, i]
        k.keyframe_points.foreach_set("co", co.ravel())
        k.keyframe_points.foreach_set("interpolation", np.ones(n, np.int32))
        k.update()


def z_brzegami(w):  # w: tablica na wszystkie klatki → klucze z zapasem na końcach ujęć
    t, x = [], []
    for i, (a, b) in enumerate(BRZEGI):
        s = 10 * i
        t += [a - 1 + s, *range(a + s, b + 1 + s), b + 1 + s]
        x += [w[a], *w[a:b + 1], w[b]]
    return np.array(t, np.float32), np.array(x)


def kwat(R):
    q = [Matrix(r.tolist()).to_quaternion() for r in R]
    for i in range(1, len(q)):
        if q[i].dot(q[i - 1]) < 0:
            q[i].negate()
    return np.array([tuple(x) for x in q])


NN = d["n"]
KOL = bpy.data.collections.new("Scena"); S.collection.children.link(KOL)
UKRYJ = sc.get("ukryj", ())
ile = 0
for nr, (nazwa, grupa) in d["czesci"].items():
    if any(x in nazwa or x in grupa for x in UKRYJ):
        continue
    r = d["ruch"][nr]
    stany = {}
    for i, e in enumerate(r):  # ta sama część w innej siatce albo z innym obrazkiem to osobny obiekt
        if e[1] is None:
            continue
        kon = r[i + 1][0] if i + 1 < len(r) else NN
        stany.setdefault((e[1], e[5], e[6], e[4][3] > 0.02, e[7]), []).append((e[0], kon, e))
    for (sn, neon, tex, szklo, dwie), l in stany.items():
        s0 = d["siatki"].get(sn)
        if s0 is None or (not isinstance(s0, tuple) and not len(s0["t"])):
            continue
        niebo = nazwa.startswith(("Niebo", "Tarcza", "Noc", "Papier")) or "/Niebo" in grupa or (not isinstance(s0, tuple) and l[0][2][2][0] > 400)
        me, roz = siatka(sn, material(tex if not isinstance(s0, tuple) and s0["uv"] is not None else "", neon, szklo, niebo, dwie or isinstance(s0, tuple)))
        o = bpy.data.objects.new(nazwa, me)
        KOL.objects.link(o)
        ile += 1
        if niebo:
            o.visible_shadow = False
        ts, ro, sk, ko, wid = np.zeros((NN, 3)), np.zeros((NN, 3, 3)), np.zeros((NN, 3)), np.ones((NN, 4)), np.zeros(NN, bool)
        for a, b, e in l:
            _, _, rz, cf, kol, _, tx, _ = e
            ts[a:b] = Q @ cf[:3]
            ro[a:b] = Q @ cf[3:].reshape(3, 3) @ Q.T
            x = rz / roz
            sk[a:b] = (x[0], x[2], x[1])
            ko[a:b] = (*((1, 1, 1) if tx and s0 and not isinstance(s0, tuple) and s0["uv"] is not None else lin(kol[:3])), 1 - kol[3])
            wid[a:b] = True
        if kamera.gasnie(sc, nazwa, grupa):  # niebo i plac gasną na czas własnej sceny skilla, a jasne chmury snu są ciemniejsze
            ko[:, :3] *= np.array([kamera.noc(sc, f, nazwa) for f in range(NN)])
        if not wid.all():  # znika przez skalę 0 w miejscu, w którym była albo zaraz będzie
            j = np.flatnonzero(wid)
            for i in np.flatnonzero(~wid):
                p = j[np.argmin(np.abs(j - i))]
                ts[i], ro[i], ko[i], sk[i] = ts[p], ro[p], ko[p], 0
        o.rotation_mode = "QUATERNION"
        o.location, o.rotation_quaternion, o.scale, o.color = ts[0], Matrix(ro[0].tolist()).to_quaternion(), sk[0], ko[0]
        if nazwa == "Pilka" and "w_kamere" in sc:
            o["pilka"] = 1
        for sciezka, w in (("location", ts), ("rotation_quaternion", ro), ("scale", sk), ("color", ko)):
            if np.ptp(w, axis=0).max() > 1e-4:
                if sciezka == "rotation_quaternion":
                    w = kwat(w)
                krzywe(o, sciezka, *z_brzegami(w))

# ------------------------------------------------------------------ kamera
cd = bpy.data.cameras.new("Kamera"); cam = bpy.data.objects.new("Kamera", cd)
S.collection.objects.link(cam); S.camera = cam
cd.sensor_fit, cd.sensor_height, cd.sensor_width = "VERTICAL", 24, 24
cd.clip_start, cd.clip_end = 0.1, 4000
cam.rotation_mode = "QUATERNION"
W, H = plan.ROZMIAR[WER]
poz, obr, ogn, ost = np.zeros((NN, 3)), np.zeros((NN, 3, 3)), np.zeros(NN), np.zeros(NN)
for f in range(NN):
    a, b, fov, prz = kamera.kadr(sc, f, WER, d['kotwice'])
    a, b = swiat(a), swiat(b)
    m = (b - a).to_track_quat("-Z", "Y").to_matrix() @ Matrix.Rotation(math.radians(prz), 3, "Z")
    poz[f], obr[f] = a, np.array(m)
    ogn[f] = 12 / math.tan(math.radians(fov) / 2)
    q = sc.get("ostro", {}).get(WER) or sc.get("ostro", {}).get("pion")
    ost[f] = kamera.klucze([x for x, _ in q], [y for _, y in q], f) if q else (b - a).length
krzywe(cam, "location", *z_brzegami(poz)); krzywe(cam, "rotation_quaternion", *z_brzegami(kwat(obr)))
krzywe(cd, "lens", *z_brzegami(ogn[:, None]))
cd.dof.use_dof = sc.get("fstop", 0.5) > 0
cd.dof.aperture_fstop = sc.get("fstop", 0.5)
krzywe(cd, "dof.focus_distance", *z_brzegami(ost[:, None]))
if "w_kamere" in sc:  # piłka leci prosto w obiektyw, aż zasłoni kadr
    f0, f1 = sc["w_kamere"]
    for o in KOL.objects:
        if o.get("pilka"):
            fc = {(c.data_path, c.array_index): c for c in WAR.channelbag(o.animation_data.action_slot).fcurves}
            p0 = Vector([fc["location", i].evaluate(czas_b(f0)) if ("location", i) in fc else o.location[i] for i in range(3)])
            q0 = o.rotation_quaternion.copy()
            for i in range(3):
                for sciezka in ("location",):
                    if (sciezka, i) in fc:
                        WAR.channelbag(o.animation_data.action_slot).fcurves.remove(fc[sciezka, i])
            w = np.zeros((NN, 3))
            for f in range(NN):
                x = min(1, max(0, (f - f0) / (f1 - f0)))
                przed = Vector(poz[f]) + Matrix(obr[f].tolist()) @ Vector((0, 0, -1.9))
                g = p0.lerp(przed, x ** 1.7)
                w[f] = g if f >= f0 else [fc["location", i].evaluate(czas_b(f)) if False else p0[i] for i in range(3)]
            krzywe(o, "location", *z_brzegami(w))

# ------------------------------------------------------------------ światło
def slonce(nazwa, sila, barwa, kat, bok, wys, cien=True):  # bok, wys: skąd świeci względem kamery (stopnie)
    l = bpy.data.lights.new(nazwa, "SUN"); l.energy, l.color, l.angle, l.use_shadow = sila, barwa, math.radians(kat), cien
    o = bpy.data.objects.new(nazwa, l); S.collection.objects.link(o)
    o.rotation_mode = "QUATERNION"
    w = np.zeros((NN, 3, 3))
    for i, (a, b) in enumerate(BRZEGI):
        v = Vector(obr[a] @ np.array([0, 0, -1])); yaw = math.atan2(-v.x, v.y)
        r = Matrix.Rotation(yaw + math.radians(bok), 3, "Z") @ Matrix.Rotation(math.radians(90 - wys), 3, "X")
        w[a:b + 1] = np.array(r)
    krzywe(o, "rotation_quaternion", *z_brzegami(kwat(w)))


wo = bpy.data.worlds.new("Swiat"); S.world = wo; wo.use_nodes = True
tlo = wo.node_tree.nodes.get("Background") or wo.node_tree.nodes.new("ShaderNodeBackground")
SW = sc.get("lampy", {})
if CIEMNO:
    tlo.inputs[0].default_value, tlo.inputs[1].default_value = (0.36, 0.30, 0.62, 1), SW.get("otoczenie", 0.85)
    slonce("Klucz", SW.get("klucz", 3.2), (1.0, 0.93, 0.86), 2, -38, 42)
    slonce("Kontra", SW.get("kontra", 3.0), (0.62, 0.50, 1.0), 2, 150, 30)
else:
    tlo.inputs[0].default_value, tlo.inputs[1].default_value = (0.62, 0.76, 1.0, 1), SW.get("otoczenie", 0.75)
    slonce("Klucz", SW.get("klucz", 3.6), (1.0, 0.93, 0.80), 2, -40, 46)
    slonce("Kontra", SW.get("kontra", 1.2), (1.0, 0.86, 0.70), 2, 140, 28, False)

# szczelina u szczytu kopuły nieba: kamera ma tam widzieć barwę nieba, a nie jasne otoczenie
_g = [e[4][:3] for q, (nz, gr) in d["czesci"].items() if nz == "Tarcza" for e in d["ruch"][q][:1] if e[1] is not None and e[3][1] > UP[1] + 300]
if _g:
    WN = wo.node_tree; lp, tk, mx = WN.nodes.new("ShaderNodeLightPath"), WN.nodes.new("ShaderNodeBackground"), WN.nodes.new("ShaderNodeMixShader")
    tk.inputs[0].default_value = (*(lin(np.array(_g[0], float)) * np.array(kamera.noc(sc, NN - 1))), 1)
    WN.links.new(lp.outputs["Is Camera Ray"], mx.inputs[0]); WN.links.new(tlo.outputs[0], mx.inputs[1]); WN.links.new(tk.outputs[0], mx.inputs[2])
    WN.links.new(mx.outputs[0], (WN.nodes.get("World Output") or WN.nodes.new("ShaderNodeOutputWorld")).inputs[0])

# ------------------------------------------------------------------ obraz
S.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items else "BLENDER_EEVEE_NEXT"
R = S.render
R.resolution_x, R.resolution_y, R.resolution_percentage = W, H, 100 if PELNY else 25
R.image_settings.file_format, R.image_settings.color_mode, R.image_settings.compression = "PNG", "RGB", 15
E = S.eevee
E.taa_render_samples = 24 if PELNY else 4
E.use_raytracing = True
E.use_shadows = True
for k, v in (("fast_gi_method", "GLOBAL_ILLUMINATION"), ("ray_tracing_method", "SCREEN"), ("shadow_resolution_scale", 1.0 if PELNY else 0.5), ("use_overscan", True), ("overscan_size", 3)):
    try:
        setattr(E, k, v)
    except Exception as e:
        print("pominięte", k, e)
R.use_motion_blur = True
R.motion_blur_shutter = sc.get("migawka", 0.45)
R.motion_blur_position = "START"
E.motion_blur_steps = 1
S.view_settings.view_transform = "Standard"
S.view_settings.look = "None"
S.view_settings.exposure = sc.get("jasnosc", 0.0)
if PELNY or "--blask" in A:
    try:  # poświata tylko z jasnych miejsc
        g = bpy.data.node_groups.new("Obraz", "CompositorNodeTree"); S.compositing_node_group = g
        g.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
        rl, gl, ou = g.nodes.new("CompositorNodeRLayers"), g.nodes.new("CompositorNodeGlare"), g.nodes.new("NodeGroupOutput")
        for n, v in (("Type", "Bloom"), ("Quality", "Medium"), ("Threshold", 1.15), ("Strength", 0.32), ("Size", 0.45), ("Saturation", 1.0)):
            if n in gl.inputs:
                gl.inputs[n].default_value = v
        g.links.new(rl.outputs[0], gl.inputs[0]); g.links.new(gl.outputs[0], ou.inputs[0])
        R.compositor_device = "GPU"
    except Exception as e:
        print("poświata pominięta:", e)
if "--zapisz" in A:
    bpy.ops.wm.save_as_mainfile(filepath=A[A.index("--zapisz") + 1], compress=True)
wy = os.path.join(DOM, "klatki2" if PELNY else "szkic2", WER, SC)
os.makedirs(wy, exist_ok=True)
d.clear(); ME.clear(); gc.collect()  # dane eksportu są już w scenie: Blender bierze mniej pamięci
bpy.context.preferences.edit.use_global_undo = False
print("ZBUDOWANE", SC, "obiektów", ile, "materiałów", len(MAT), "%.1f s" % time.process_time(), flush=True)
t0 = time.time()
n = 0
for f in KLATKI:
    if os.path.exists(os.path.join(DOM, "STOJ")):  # render.py prosi o przerwę
        print("STOP", SC, WER, "przed klatką", f, flush=True)
        break
    S.frame_set(int(czas_b(f)))
    R.filepath = os.path.join(wy, "_%04d.png" % f)
    bpy.ops.render.render(write_still=True)
    os.replace(R.filepath, os.path.join(wy, "%04d.png" % f))  # niedokończona klatka nie udaje gotowej
    n += 1
print("KLATKI", SC, WER, n, "%.2f s na klatkę" % ((time.time() - t0) / max(1, n)), flush=True)
