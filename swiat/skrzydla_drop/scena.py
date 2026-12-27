# -*- coding: utf-8 -*-
"""BUTTERFLY EFFECT w Blenderze: buduje scenę zdobywania z prawdziwych modeli gry (gra.pkl z eksport.py), liczy ruch (ruch.py), zapisuje go jako animację obiektów i rysuje film. Uruchamia to rysuj.py:
blender -b --factory-startup -P scena.py -- <folder na klatki> <szer> <wys> <próbki> <klatki 60/s po przecinku> [--zapisz plik.blend] [--zapiecz plik.npz]
--zapiecz: odczytuje ruch z gotowej animacji Blendera (z obiektów, nie z obliczeń) i oddaje go do gry (zapiecz.py)."""
import bpy, json, math, os, pickle, sys, time
import numpy as np
from mathutils import Matrix, Vector
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU)
import czasy as C  # noqa: E402
import ruch as M  # noqa: E402
A = sys.argv[sys.argv.index("--") + 1:]
WY, SZER, WYS, PROBKI, KLATKI = A[0], int(A[1]), int(A[2]), int(A[3]), [int(x) for x in A[4].split(",") if x]
DOM = os.path.join(KOR, "robocze", "motyl", "drop")
d = pickle.load(open(os.path.join(DOM, "gra.pkl"), "rb"))
Q = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)  # Roblox (Y w górę) → Blender (Z w górę)
NN = d["n"]
CZAS = [C.POCZATEK_FILMU + f / C.FPS for f in range(NN)]
lin = lambda c: np.where(c <= 0.04045, c / 12.92, ((np.maximum(c, 0) + 0.055) / 1.055) ** 2.4)
rgb = lambda h: tuple(lin(np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])))
bpy.ops.wm.read_factory_settings(use_empty=True)
S = bpy.context.scene
S.render.fps, S.frame_start, S.frame_end = C.FPS, 0, NN - 1

# ------------------------------------------------------------------ materiały: barwa z wierzchołków × barwa obiektu × obrazek (spoiny klocków z gry)
SPIS = {}
for n, a in (lambda m: m.get("assets", m))(json.load(open(os.path.join(KOR, "assets", "manifest.json"), encoding="utf-8"))).items():
    if isinstance(a, dict) and a.get("roblox_image"):
        SPIS[str(a["roblox_image"])] = os.path.join(KOR, a["processed"])
OBR, MAT = {}, {}


def obraz(n):
    if n not in OBR:
        if n in d["obrazy"]:
            b = d["obrazy"][n]; h, w = b.shape[:2]
            im = bpy.data.images.new(n, w, h); x = np.ones((h, w, 4), np.float32); x[..., :3] = b[::-1, :, :3] / 255
            im.pixels.foreach_set(x.ravel()); im.pack()
        else:
            p = SPIS.get(n) or os.path.join(KOR, "assets", "processed", "Crycket11", n + ".png")
            im = bpy.data.images.load(p) if os.path.exists(p) else None
        OBR[n] = im
    return OBR[n]


def material(tex="", swieci=0.0, dwie=True, chropo=0.6):
    k = (tex, swieci, dwie, chropo)
    if k in MAT:
        return MAT[k]
    m = bpy.data.materials.new("%s_%.1f" % (tex or "barwa", swieci)); m.use_nodes = True; m.use_backface_culling = not dwie
    Nn, L = m.node_tree.nodes, m.node_tree.links; Nn.clear()
    wy, at, ob = Nn.new("ShaderNodeOutputMaterial"), Nn.new("ShaderNodeVertexColor"), Nn.new("ShaderNodeObjectInfo"); at.layer_name = "Barwa"

    def razy(a, b):
        x = Nn.new("ShaderNodeMix"); x.data_type, x.blend_type = "RGBA", "MULTIPLY"; x.inputs[0].default_value = 1
        L.new(a, x.inputs[6]); L.new(b, x.inputs[7]); return x.outputs[2]
    kol = razy(at.outputs[0], ob.outputs["Color"])
    im = obraz(tex) if tex else None
    if im:
        t = Nn.new("ShaderNodeTexImage"); t.image, t.interpolation = im, "Linear"; kol = razy(kol, t.outputs[0])
    if swieci:
        b = Nn.new("ShaderNodeEmission"); b.inputs["Strength"].default_value = swieci; L.new(kol, b.inputs["Color"])
    else:
        b = Nn.new("ShaderNodeBsdfPrincipled"); b.inputs["Roughness"].default_value = chropo; b.inputs["Specular IOR Level"].default_value = 0.25; L.new(kol, b.inputs["Base Color"])
    L.new(b.outputs[0], wy.inputs[0]); MAT[k] = m
    return m


# ------------------------------------------------------------------ siatki
ME = {}


def siatka(nr, mat):
    k = (nr, mat.name)
    if k in ME:
        return ME[k]
    me = bpy.data.meshes.new("s%s" % nr)
    if nr == "blok":
        v = [(x, y, z) for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]
        me.from_pydata([tuple(Q @ np.array(p)) for p in v], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
        me.color_attributes.new("Barwa", "FLOAT_COLOR", "CORNER").data.foreach_set("color", np.ones(len(me.loops) * 4, np.float32))
        roz = np.ones(3)
    else:
        s = d["siatki"][nr]; w, t, kk, roz = s["w"] @ Q.T, s["t"], s["k"], s["roz"]; n = len(t)
        me.vertices.add(len(w)); me.vertices.foreach_set("co", w.astype(np.float32).ravel())
        me.loops.add(n * 3); me.loops.foreach_set("vertex_index", t[:, :3].ravel())
        me.polygons.add(n); me.polygons.foreach_set("loop_start", np.arange(n, dtype=np.int32) * 3)
        c = kk[t[:, 3:].ravel()].astype(np.float32).copy(); c[:, :3] = lin(c[:, :3]); c[:, 3] = 1
        me.color_attributes.new("Barwa", "FLOAT_COLOR", "CORNER").data.foreach_set("color", c.ravel())
        if s["uv"] is not None:
            uv = s["uv"].reshape(-1, 2).copy(); uv[:, 1] = 1 - uv[:, 1]
            me.uv_layers.new(name="UV").data.foreach_set("uv", uv.ravel())
        me.update(calc_edges=True)
    me.materials.append(mat)
    ME[k] = (me, np.where(roz < 1e-6, 1, roz))
    return ME[k]


# ------------------------------------------------------------------ obiekt i jego animacja: T miejsca, R kolumny, W rozmiar (klatki × 3), wszystko w układzie gry
AKC = bpy.data.actions.new("Ruch"); WAR = AKC.layers.new("w").strips.new(type="KEYFRAME")
OB = {}


def krzywe(o, sciezka, w, skok=None):  # skok: klatki, po których wartość przeskakuje (cięcie, pojawienie się), a nie płynie
    if not o.animation_data:
        o.animation_data_create(); sl = AKC.slots.new("OBJECT" if isinstance(o, bpy.types.Object) else "CAMERA" if isinstance(o, bpy.types.Camera) else "LIGHT", o.name)
        o.animation_data.action, o.animation_data.action_slot = AKC, sl
    fc = WAR.channelbag(o.animation_data.action_slot, ensure=True).fcurves
    n = len(w)
    for i in range(w.shape[1]):
        k = fc.new(sciezka, index=i) if w.shape[1] > 1 else fc.new(sciezka)
        k.keyframe_points.add(n); co = np.empty((n, 2), np.float32); co[:, 0], co[:, 1] = np.arange(n), w[:, i]
        k.keyframe_points.foreach_set("co", co.ravel()); k.keyframe_points.foreach_set("interpolation", np.ones(n, np.int32) if skok is None else np.where(skok, 0, 1).astype(np.int32)); k.update()


def kwat(R):
    q = [Matrix(r.tolist()).to_quaternion() for r in R]
    for i in range(1, len(q)):
        if q[i].dot(q[i - 1]) < 0:
            q[i].negate()
    return np.array([tuple(x) for x in q])


def obiekt(nazwa, nr, mat, T, R, W, kol=(1, 1, 1), cien=True):
    me, roz = siatka(nr, mat)
    o = bpy.data.objects.new(nazwa, me); S.collection.objects.link(o); OB[nazwa] = o
    o.visible_shadow = cien
    T, R, W = np.broadcast_to(np.asarray(T, float), (NN, 3)).copy(), np.broadcast_to(np.asarray(R, float), (NN, 3, 3)).copy(), np.broadcast_to(np.asarray(W, float), (NN, 3)) / roz
    nic = np.abs(W).max(1) < 1e-4  # zniknięte: rozmiar zero i miejsce głęboko pod ziemią
    T[nic] = (0, -60, 0)
    o.rotation_mode = "QUATERNION"
    kol = np.broadcast_to(np.asarray(kol, float), (NN, 3))
    for sc, w in (("location", T @ Q.T), ("rotation_quaternion", kwat(Q @ R @ Q.T)), ("scale", W[:, [0, 2, 1]]), ("color", np.c_[kol, np.ones(NN)])):
        if np.ptp(w, axis=0).max() > 1e-5:
            krzywe(o, sc, w, np.r_[nic[1:] != nic[:-1], False])
        setattr(o, sc, w[0])
    return o


# ------------------------------------------------------------------ z gry: kotek, zeszyt i godło
NEON = 2.1
GL = d["kotwice"]
HP, HR = np.array([GL["hp"][f] for f in range(NN)], float), np.stack([np.array([GL[k][f] for f in range(NN)], float) for k in ("hx", "hy", "hz")], -1)
WZ = {}  # siatki rzeźb: nazwa → (numer, rozmiar w skali 1, świeci, obrazek)
for nr, (nazwa, grupa) in d["czesci"].items():
    r = d["ruch"][nr]
    if grupa == "wzory":
        e = r[-1]; WZ[nazwa[5:]] = (e[1], np.array(e[2], float), e[5], e[6]); continue
    stany = {}
    for i, e in enumerate(r):
        if e[1] is not None:
            stany.setdefault((e[1], e[5], e[6]), []).append((e[0], min(NN, r[i + 1][0] if i + 1 < len(r) else NN), e))
    for (sn, neon, tex), l in stany.items():
        if sn not in d["siatki"] and sn != "blok":
            continue
        T, R, W, KO = np.zeros((NN, 3)), np.tile(np.eye(3), (NN, 1, 1)), np.zeros((NN, 3)), np.ones((NN, 3))
        for a, b, e in l:
            T[a:b], R[a:b], W[a:b] = e[3][:3], e[3][3:].reshape(3, 3), e[2]
            KO[a:b] = 1 if tex else lin(np.array(e[4][:3], float))
        obiekt("gra_%s_%d_%s" % (nazwa, nr, sn), sn, material(tex if sn != "blok" else "", NEON * 0.8 if neon else 0), T, R, W, KO)

# oczy: płytki przyklejone do głowy, dzięki którym kotek może robić zeza i mrugać
G_BIEL, G_CZ, G_ZWYKLY = material("", 0, True, 0.35), material("", 0, True, 0.2), material("", 0, True, 0.8)
PL = [C.plytki(q) for q in CZAS]
for i, (nazwa, barwa, *_) in enumerate(PL[0]):
    T, R, W = [], [], []
    for f, q in enumerate(CZAS):
        _, _, p, w, kat = PL[f][i]
        T.append(HP[f] + HR[f] @ (np.array(p) * C.K)); R.append(HR[f] @ M.kat_z(math.radians(kat)))
        W.append(np.array(w) * C.K * (C.CIECIE - 0.03 < q < C.CIECIE2 and min(w) > 0.004))
    obiekt("oko_" + nazwa, "blok", material("", 1.4) if nazwa.startswith("blik") else G_CZ if nazwa.startswith("zren") else G_BIEL if nazwa.startswith("biel") else G_ZWYKLY, T, R, W, rgb(barwa), False)
# kropla potu spływa po skroni
T, W = [], []
for f, q in enumerate(CZAS):
    x = min(1, max(0, (q - 2.62) / 0.55)); w = C.gladko(2.58, 2.70, q) * (1 - C.gladko(3.12, 3.22, q)) * (q < C.CIECIE2)
    T.append(HP[f] + HR[f] @ (np.array([-0.80, 1.30 - 0.42 * x * x, -0.80]) * C.K)); W.append(np.array([0.13, 0.20, 0.10]) * C.K * w)
obiekt("pot", "blok", material("", 1.0), T, HR, W, rgb("9FE8FF"), False)


def rzezba(nazwa, siat, stany, sila=None, cien=True):  # stany: na klatkę (miejsce, kolumny, skala ×3) albo None
    nr, roz, neon, tex = WZ[siat]
    T = [s[0] if s else (0, -60, 0) for s in stany]; R = [s[1] if s else np.eye(3) for s in stany]; W = [roz * np.array(s[2]) if s else (0, 0, 0) for s in stany]
    return obiekt(nazwa, nr, material("" if neon else tex, (sila or NEON) if neon else 0), T, R, W, cien=cien)


# ------------------------------------------------------------------ złoty motylek, olbrzym, rój, drobiazgi
def bzz(p, R, a, w): a = math.radians(a); return (p, R, (w * math.cos(a) * 1.42, w * math.sin(a) * 1.42, w))  # siatka ma skrzydła pod kątem 45°


rzezba("zloty", "zloty", [bzz(*M.zloty(q, (HP[f], HR[f]))) for f, q in enumerate(CZAS)], 1.9)
OLB = [M.olbrzym(q) for q in CZAS]
CZ = [M.czesci_olbrzyma(o) if o else {} for o in OLB]
for n in ("cialo", "slonce", "przod", "tyl", "skraj", "skraj2", "zam", "pol", "oko", "zrenica"):
    for i in range(1 if n in ("cialo", "slonce") else 2):
        o = rzezba("olbrzym_%s_%s" % (n, "PL"[i]), n, [c[n][i] if c else None for c in CZ], dict(oko=1.35, slonce=1.5, skraj=1.7, skraj2=1.7).get(n), n != "slonce")
        if n == "zrenica": o.active_material = material("", 1.0)
kam_gry = lambda q: (lambda f: (np.array(GL["gk"][f], float), np.array(GL["gc"][f], float), float(GL["gf"][f][0])))(min(NN - 1, max(0, round((q - C.POCZATEK_FILMU) * C.FPS))))
pkt = []
for n, y in (("przod", 1), ("skraj", 1), ("tyl", -1), ("skraj2", -1)):
    w = d["siatki"][WZ[n][0]]; u = np.unique(w["t"][:, :3]); pkt.append(w["w"][u][:, :2] + (M.STAW[0], y * M.STAW[1]))
pkt = np.concatenate(pkt); BRZEG = M.obrys(pkt[pkt[:, 0] > 0.15])
t0 = time.time()
ROJ = M.Roj(BRZEG, kam_gry)
st = [ROJ.stan(q) for q in CZAS]
print("rój %.1f s, kroków %d" % (time.time() - t0, len(ROJ.t)), flush=True)
for i in range(M.N):
    rzezba("roj_%02d" % i, M.TYPY[ROJ.typ[i]][0], [bzz(s[0][i], s[1][i], s[2][i], s[3][i]) if s and s[3][i] > 0.01 else None for s in st], 1.9, False)
ka = [M.kartki(q) for q in CZAS]
for i in range(M.KARTEK):
    w = [k[i] if i < len(k) else None for k in ka]
    obiekt("kartka_%d" % i, "blok", material("", 0, True, 0.8), [x[0] if x else (0, -60, 0) for x in w], [x[1] if x else np.eye(3) for x in w], [x[2] if x else (0, 0, 0) for x in w], rgb("FFF3DC"), False)
kr = [{x[2]: x for x in M.krag(q)} for q in CZAS]
for i in range(M.KREG):
    w = [k.get(i) for k in kr]
    obiekt("krag_%d" % i, "blok", material("", 1.2), [x[0] if x else (0, -60, 0) for x in w], np.eye(3), [x[1] if x else (0, 0, 0) for x in w], rgb("4DF0B4" if i % 3 else "FFD84A"), False)

# ------------------------------------------------------------------ otoczenie: plac w szachownicę, ciemna łąka, nocne ściany z wielkich klocków
for i in range(-6, 7):
    for j in range(-6, 7):
        obiekt("plac_%d_%d" % (i, j), "blok", material("", 0, True, 0.9), (i * 8, -0.5, j * 8), np.eye(3), (8, 1, 8), rgb("5F9E58" if (i + j) % 2 else "C99CA4"))
for i in range(-4, 5):
    for j in range(-4, 5):
        W = []
        for q in CZAS:  # płyty łąki wyskakują, gdy dobiegnie do nich krąg
            x = (M.laka(q) / 2 - 8.6 * max(abs(i), abs(j)) + 3) / 7
            W.append((8.6 * min(1, max(0, x)), 0.5, 8.6 * min(1, max(0, x))))
        T = [(i * 8.6, -0.20 + 0.55 * math.sin(math.pi * min(1, w[0] / 8.6)) * (w[0] < 8.59), j * 8.6 + 4) for w in W]
        obiekt("laka_%d_%d" % (i, j), "blok", material("", 0, True, 0.75), T, np.eye(3), W, rgb("0E4A42" if (i + j) % 2 else "0B3D3A"))
NOC = [rgb("072A2B"), rgb("0A3634")]
if M.GRA:
    for i, (t, R, w) in enumerate(M.kopula()):
        obiekt("noc_%d" % i, "blok", material("", 0.55, True, 0.9), t, R, w, NOC[(i % 5 + i // 5) % 2], False)
for i in range(0 if M.GRA else 9):
    for j in range(4):
        x = i - 4
        obiekt("noc_%d_%d" % (i, j), "blok", material("", 0.55, True, 0.9), (x * 17.4, j * 13 + 6, 29 - 0.55 * x * x), M.kat_y(math.radians(-7 * x)), (19.5, 13.2, 1.5), NOC[(i + j) % 2], False)
for i in range(9):
    for j in range(4):
        x = i - 4
        obiekt("przod_%d_%d" % (i, j), "blok", material("", 0.55, True, 0.9), (x * 14.4, j * 12 + 5, -24 + 1.6 * min(6.25, x * x) + 7 * max(0, abs(x) - 2.5)), M.kat_y(math.radians(-13 * max(-3, min(3, x)))), (17.5, 12, 1.5), NOC[(i + j) % 2], False)
g = np.random.default_rng(3)
for i in range(0 if M.GRA else 46):  # gwiazdy: małe świecące piksele
    x, y, b = g.uniform(-62, 62), g.uniform(9, 52), g.choice([0.28, 0.4, 0.55])
    obiekt("gwiazda_%d" % i, "blok", material("", 1.2), (x, y, 27.4 - 0.55 * (x / 17.4) ** 2), np.eye(3), (b, b, 0.2), rgb(["2FE09A", "B4F64E", "FFE25A", "EFFFE4"][i % 4]), False)

# ------------------------------------------------------------------ kamera
cd = bpy.data.cameras.new("Kamera"); cam = bpy.data.objects.new("Kamera", cd); S.collection.objects.link(cam); S.camera = cam
cd.sensor_fit, cd.sensor_height, cd.sensor_width, cd.clip_start, cd.clip_end = "VERTICAL", 24, 24, 0.1, 400
cam.rotation_mode = "QUATERNION"
k = [M.kamera(q, kam_gry(q)) for q in CZAS]
CIECIA = np.array([any(a < c <= b for c in (C.CIECIE, C.CIECIE2)) for a, b in zip(CZAS, CZAS[1:] + [99])])
krzywe(cam, "location", np.array([x[0] for x in k]) @ Q.T, CIECIA)
krzywe(cam, "rotation_quaternion", kwat(np.array([Q @ M.uklad_kamery(*x[:2], x[3]) for x in k])), CIECIA)
krzywe(cd, "lens", np.array([[12 / math.tan(math.radians(x[2]) / 2)] for x in k]), CIECIA)

# ------------------------------------------------------------------ światło: chłodna noc, ciepły klucz na pyszczek, miętowa kontra, gdy za kotkiem otwiera się olbrzym
wo = bpy.data.worlds.new("Swiat"); S.world = wo; wo.use_nodes = True
tlo = wo.node_tree.nodes.get("Background") or wo.node_tree.nodes.new("ShaderNodeBackground")
tlo.inputs[0].default_value, tlo.inputs[1].default_value = (0.42, 0.72, 0.70, 1), 0.55
wt = wo.node_tree  # kamera widzi w szparach noc, a nie jasne światło otoczenia
wl = wt.nodes.get("World Output") or wt.nodes.new("ShaderNodeOutputWorld")
t2, sc, mi = wt.nodes.new("ShaderNodeBackground"), wt.nodes.new("ShaderNodeLightPath"), wt.nodes.new("ShaderNodeMixShader")
t2.inputs[0].default_value, t2.inputs[1].default_value = (*rgb("072A2B"), 1), 0.55
wt.links.new(sc.outputs["Is Camera Ray"], mi.inputs[0]); wt.links.new(tlo.outputs[0], mi.inputs[1]); wt.links.new(t2.outputs[0], mi.inputs[2]); wt.links.new(mi.outputs[0], wl.inputs[0])


def lampa(nazwa, typ, barwa, poz, cel, sila, **o):
    l = bpy.data.lights.new(nazwa, typ); l.color = barwa
    for a, b in o.items(): setattr(l, a, b)
    ob = bpy.data.objects.new(nazwa, l); S.collection.objects.link(ob); ob.location = Q @ np.array(poz, float)
    ob.rotation_mode = "QUATERNION"; ob.rotation_quaternion = Vector(Q @ (np.array(cel, float) - np.array(poz, float))).to_track_quat("-Z", "Y")
    if callable(sila): krzywe(l, "energy", np.array([[sila(q)] for q in CZAS]), CIECIA)
    else: l.energy = sila
    return ob


przod = lambda q: C.CIECIE <= q < C.CIECIE2
KOL = {k: bpy.data.collections.new(k) for k in ("Olbrzym", "Reszta")}  # olbrzym ma własne światło: klucz kotka wybieliłby ciemne pola skrzydeł
for n, o in OB.items(): KOL["Olbrzym" if n.startswith("olbrzym_") else "Reszta"].objects.link(o)
otw = lambda q: C.gladko(C.ROZWIJA, C.ROZWIJA + 0.2, q)
lampa("Klucz", "SUN", (1.0, 0.94, 0.84), (9, 14, -16), (0, 3, 0), lambda q: 3.0 if przod(q) else 0, angle=0.05).light_linking.receiver_collection = KOL["Reszta"]
lampa("KluczTyl", "SUN", (1.0, 0.94, 0.84), (-7, 16, 12), (0, 4, -4), lambda q: 0 if przod(q) else 2.8, angle=0.05).light_linking.receiver_collection = KOL["Reszta"]
lampa("Kontra", "AREA", (0.35, 1.0, 0.72), (0, 13, 10), (0, 4, 0), lambda q: (300 + 5200 * otw(q)) if przod(q) else 0, size=16, use_shadow=False)
lampa("OczyP", "POINT", (1.0, 0.70, 0.22), (10, 17, 10), (0, 0, 0), lambda q: 2600 * C.gladko(C.OCZY, C.OCZY + 0.1, q) if przod(q) else 0, shadow_soft_size=2.0, use_shadow=False).light_linking.receiver_collection = KOL["Reszta"]
lampa("OczyL", "POINT", (1.0, 0.70, 0.22), (-10, 17, 10), (0, 0, 0), lambda q: 2600 * C.gladko(C.OCZY, C.OCZY + 0.1, q) if przod(q) else 0, shadow_soft_size=2.0, use_shadow=False).light_linking.receiver_collection = KOL["Reszta"]
lampa("NaSkrzydla", "SUN", (0.85, 1.0, 0.92), (0, 10, -20), (0, 13, 14), lambda q: 2.6 if przod(q) else 0, angle=0.1, use_shadow=False).light_linking.receiver_collection = KOL["Olbrzym"]
lampa("Ksiazka", "POINT", (1.0, 0.80, 0.42), (0, 6.4, -4.2), (0, 0, 0), lambda q: 260 if q < C.CIECIE else 700 * math.exp(-2.5 * (q - C.CIECIE2)) + 180 if q >= C.CIECIE2 else 0, shadow_soft_size=0.6)
lampa("Tyl", "SUN", (0.85, 1.0, 0.92), (0, 14, 14), (0, 12, -14), lambda q: 2.6 if q >= C.CIECIE2 else 0, angle=0.1, use_shadow=False).light_linking.receiver_collection = KOL["Olbrzym"]

# ------------------------------------------------------------------ obraz
S.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items else "BLENDER_EEVEE_NEXT"
R = S.render
R.resolution_x, R.resolution_y, R.resolution_percentage = SZER, WYS, 100
R.image_settings.file_format, R.image_settings.color_mode, R.image_settings.compression = "PNG", "RGB", 15
E = S.eevee
E.taa_render_samples = PROBKI
E.use_raytracing, E.use_shadows = False, True
R.use_motion_blur, R.motion_blur_shutter, R.motion_blur_position = "--smuga" in A, 0.9, "START"  # klatka filmu to dwie klatki sceny
S.view_settings.view_transform, S.view_settings.look = "Standard", "None"
try:  # poświata tylko z jasnych miejsc
    gr = bpy.data.node_groups.new("Obraz", "CompositorNodeTree"); S.compositing_node_group = gr
    gr.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
    rl, gl, ou = gr.nodes.new("CompositorNodeRLayers"), gr.nodes.new("CompositorNodeGlare"), gr.nodes.new("NodeGroupOutput")
    for n, v in (("Type", "Bloom"), ("Quality", "Medium"), ("Threshold", 1.1), ("Strength", 0.30), ("Size", 0.5), ("Saturation", 1.0)):
        if n in gl.inputs: gl.inputs[n].default_value = v
    gr.links.new(rl.outputs[0], gl.inputs[0]); gr.links.new(gl.outputs[0], ou.inputs[0]); R.compositor_device = "GPU"
except Exception as e:
    print("poświata pominięta:", e)
if "--zapisz" in A:
    bpy.ops.wm.save_as_mainfile(filepath=A[A.index("--zapisz") + 1], compress=True)
if "--zapiecz" in A:  # czyta gotową animację z obiektów, w chwilach próbek gry (też między klatkami sceny)
    dg, w = bpy.context.evaluated_depsgraph_get(), {}
    nazwy = [n for n in OB if n.startswith(("roj_", "zloty", "olbrzym_"))]
    PR = [q for t in C.PROBKI_GRY for q in t]
    for q in PR:
        x = (q - C.POCZATEK_FILMU) * C.FPS
        S.frame_set(int(x + 1e-6), subframe=max(0, min(0.999, x - int(x + 1e-6))))
        for n in nazwy:
            w.setdefault(n, []).append(np.array(OB[n].evaluated_get(dg).matrix_world))
    np.savez_compressed(A[A.index("--zapiecz") + 1], czas=np.array(PR), typ=ROJ.typ, los=ROJ.los, gora=ROJ.gora, stado=ROJ.stado, **{n: np.array(v, np.float32) for n, v in w.items()})
    print("ZAPIECZONE", len(nazwy), "obiektów,", len(PR), "próbek", flush=True)
bpy.context.preferences.edit.use_global_undo = False
print("ZBUDOWANE obiektów", len(OB), "materiałów", len(MAT), "%.1f s" % time.process_time(), flush=True)
os.makedirs(WY, exist_ok=True)
t0 = time.time()
for f in KLATKI:
    S.frame_set(f); R.filepath = os.path.join(WY, "_%04d.png" % f)
    bpy.ops.render.render(write_still=True); os.replace(R.filepath, os.path.join(WY, "%04d.png" % f))
print("KLATKI", len(KLATKI), "%.2f s na klatkę" % ((time.time() - t0) / max(1, len(KLATKI))), flush=True)
