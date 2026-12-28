# -*- coding: utf-8 -*-
"""Scena banera MIDAS PAW w Blenderze: płytki (plytki.npz) i kotek z gładkich brył z grubą kreską, w koronie, z płaszczem i złotą rękawicą. Uruchamia ją baner.py.
blender -b --factory-startup -P scena.py -- <folder> [tylko=kot,napis]  → lapa.png, lapa_swiatlo.png, …, kot.png, monety_osobno.png i baner_midas.blend
Miary w pikselach banera 1024 × 289 (x w prawo, y w górę, z do patrzącego), w Blenderze podzielone przez 100. Bryły kotka buduje się tak samo jak w swiat/baner_motyl/scena.py: to ten sam kotek."""
import math, os, sys
import bmesh, bpy, numpy as np
from mathutils import Euler, Matrix, Vector

ARG = sys.argv[sys.argv.index("--") + 1:]; WY = ARG[0]; S = .01
TYLKO = next((x[6:].split(",") for x in ARG if x.startswith("tylko=")), None)
GLOWA = (886, 166, 300)
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
lin = lambda h: tuple((c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4) for c in (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)))
D = np.load(os.path.join(WY, "plytki.npz")); GR = list(D.keys())


def grupa(n):
    c = bpy.data.collections.new(n); sc.collection.children.link(c); return c


G = {n: grupa(n) for n in GR + ["Kot", "SwiatloPlytek", "SwiatloKota"]}


# ------------------------------------------------------------------ materiały
def nowy(n):
    m = bpy.data.materials.new(n); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); return m, t.nodes, t.links


def mat_plytki(n, samo_swiatlo=False):
    m, w, l = nowy(n); wy = w.new("ShaderNodeOutputMaterial"); a = w.new("ShaderNodeAttribute"); a.attribute_name = "barwa"
    if samo_swiatlo:
        e = w.new("ShaderNodeEmission"); l.new(a.outputs["Color"], e.inputs["Color"]); l.new(a.outputs["Alpha"], e.inputs["Strength"]); l.new(e.outputs[0], wy.inputs[0]); return m
    p = w.new("ShaderNodeBsdfPrincipled"); p.inputs["Roughness"].default_value = .42; p.inputs["Specular IOR Level"].default_value = .20
    l.new(a.outputs["Color"], p.inputs["Base Color"]); l.new(a.outputs["Color"], p.inputs["Emission Color"])
    k = w.new("ShaderNodeMath"); k.operation = "MULTIPLY"; k.inputs[1].default_value = .50; l.new(a.outputs["Alpha"], k.inputs[0]); l.new(k.outputs[0], p.inputs["Emission Strength"]); l.new(p.outputs[0], wy.inputs[0])
    return m


def toon(n, jasna=None, ciemna=None, blask=None, obraz=None, prog=(.40, .46), swieci=1.):
    m, w, l = nowy(n); wy = w.new("ShaderNodeOutputMaterial"); em = w.new("ShaderNodeEmission"); em.inputs["Strength"].default_value = swieci; l.new(em.outputs[0], wy.inputs[0])
    d = w.new("ShaderNodeBsdfDiffuse"); d.inputs["Color"].default_value = (1, 1, 1, 1); s = w.new("ShaderNodeShaderToRGB"); l.new(d.outputs[0], s.inputs[0])

    def stopien(a, b):
        r = w.new("ShaderNodeValToRGB"); e = r.color_ramp.elements; e[0].position, e[1].position = a, b; e[0].color, e[1].color = (0, 0, 0, 1), (1, 1, 1, 1); l.new(s.outputs["Color"], r.inputs["Fac"]); return r.outputs["Color"]

    def miesz(f, a, b, tryb="MIX"):
        x = w.new("ShaderNodeMix"); x.data_type = "RGBA"; x.blend_type = tryb
        for i, v in ((0, f), (6, a), (7, b)):
            if isinstance(v, bpy.types.NodeSocket):
                l.new(v, x.inputs[i])
            else:
                x.inputs[i].default_value = v
        return x.outputs[2]
    if obraz:
        i = w.new("ShaderNodeTexImage"); i.image = bpy.data.images.load(os.path.join(WY, obraz)); i.extension = "EXTEND"; j = i.outputs["Color"]; c = miesz(1., j, (.74, .50, .52, 1), "MULTIPLY")
    else:
        j, c = (*lin(jasna), 1), (*lin(ciemna), 1)
    b = miesz(stopien(*prog), c, j)
    if blask:
        b = miesz(stopien(.88, .91), b, (*lin(blask), 1))
    l.new(b, em.inputs["Color"]); return m


def mat_kreska():
    m, w, l = nowy("kreska"); e = w.new("ShaderNodeEmission"); e.inputs["Color"].default_value = (*lin("1A0810"), 1); wy = w.new("ShaderNodeOutputMaterial"); l.new(e.outputs[0], wy.inputs[0]); m.use_backface_culling = True; return m


KRESKA = mat_kreska()
FUTRO = toon("futro", "F8982E", "D2661C"); ROZ = toon("roz", "FF9FB0", "DE6E8C")
ZLOTO = toon("zloto", "FFC93A", "D8801A", "FFF6C0"); CZLOTO = toon("ciemne zloto", "E89A22", "A8560E", "FFE27C"); RUBIN = toon("rubin", "F23E70", "A8154A", "FFC2D2")
PLASZCZ = toon("plaszcz", "D3204F", "8C0F3E", "F4567E"); CPLASZCZ = toon("ciemny plaszcz", "8C0F3E", "56082C"); TUNIKA = toon("tunika", "5B1450", "360A36", "8A2A74"); GRONO = toon("gronostaj", "FFF9F0", "D9C3D2", "FFFFFF"); CETKA = toon("cetka", "2A0F22", "1A0818")


# ------------------------------------------------------------------ siatki
def siatka(n, v, f, nr, mat, gr, uv=None, idx=None):
    me = bpy.data.meshes.new(n); me.from_pydata([tuple(q * S for q in p) for p in v], [], [tuple(int(i) for i in q) for q in f])
    for m in mat if isinstance(mat, (list, tuple)) else [mat]:
        me.materials.append(m)
    if idx is not None:
        me.polygons.foreach_set("material_index", np.asarray(idx, np.int32))
    if uv is not None:
        u = me.uv_layers.new(name="uv"); li = np.empty(len(me.loops), np.int32); me.loops.foreach_get("vertex_index", li); u.data.foreach_set("uv", np.asarray(uv, np.float32)[li].ravel())
    me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool)); me.update()
    if nr is not None:
        me.normals_split_custom_set_from_vertices([tuple(q) for q in nr])
    o = bpy.data.objects.new(n, me); o.visible_shadow = mat is not KRESKA; G[gr].objects.link(o); return o  # kreska otacza bryłę, więc nie może rzucać na nią cienia


_b = bmesh.new(); bmesh.ops.create_icosphere(_b, subdivisions=4, radius=1); KULA = np.array([v.co[:] for v in _b.verts]); _b.free()


def otoczka(p):  # p: [(x, y, z, r)] → najmniejsza gładka bryła obejmująca wszystkie kule
    p = np.array(p, float); b = bmesh.new()
    for x, y, z, r in p:
        for q in KULA * r + (x, y, z):
            b.verts.new(q)
    r = bmesh.ops.convex_hull(b, input=b.verts, use_existing_faces=False)
    zb = {e for e in r["geom_interior"] + r["geom_unused"] if isinstance(e, bmesh.types.BMVert)}; bmesh.ops.delete(b, geom=list(zb), context="VERTS"); bmesh.ops.recalc_face_normals(b, faces=b.faces)
    b.verts.index_update(); v = np.array([q.co[:] for q in b.verts]); f = [[w.index for w in q.verts] for q in b.faces]; b.free()
    d = v[:, None] - p[None, :, :3]; j = np.argmin(np.abs(np.linalg.norm(d, axis=2) - p[:, 3]), 1); n = d[np.arange(len(v)), j]; return v, f, n / np.linalg.norm(n, axis=1, keepdims=True)


def pokaz(n, v, f, nr, mat, M, uv=None, idx=None, odwroc=False):
    A = np.array(M); v = v @ A[:3, :3].T + A[:3, 3]; nr = nr @ A[:3, :3].T
    if odwroc:
        f, nr = [q[::-1] for q in f], -nr
    siatka(n, v, f, nr, mat, "Kot", uv, idx)


def cz(n, p, mat, M, kr=3.0):  # część: kule obciągnięte skórą i kreska dookoła
    pokaz(n, *otoczka(p), mat, M)
    if kr:
        v, f, nr = otoczka([(x, y, z, r + kr) for x, y, z, r in p]); pokaz(n + " kreska", v, f, nr, KRESKA, M, odwroc=True)


def uklad(obr, xyz=(0, 0, 0)):
    return Matrix.Translation(xyz) @ Euler([math.radians(a) for a in obr], "XYZ").to_matrix().to_4x4()


# ------------------------------------------------------------------ płytki
def plytki(p, gr, mat):
    k = 8; kat = np.arange(k) / k * 2 * np.pi + np.pi / 8; kw = np.array([(-1, -1), (1, -1), (1, 1), (-1, 1)]) / 2
    wz, f = [], []
    for sk, z in ((.998, -12 / 5.5), (.998, -.11), (.78, 0)):
        wz += [(x * sk, y * sk, z) for x, y in kw]
    for r, z in ((.27, 0), (.27, .11), (.20, .17)):
        wz += [(math.cos(a) * r, math.sin(a) * r, z) for a in kat]
    for o in (0, 4):
        f += [(o + i, o + (i + 1) % 4, o + 4 + (i + 1) % 4, o + 4 + i) for i in range(4)]
    f.append((8, 9, 10, 11))
    for o in (12, 12 + k):
        f += [(o + i, o + (i + 1) % k, o + k + (i + 1) % k, o + k + i) for i in range(k)]
    f.append(tuple(range(12 + 2 * k, 12 + 3 * k))); wz = np.array(wz); nw = len(wz); v, ff, b = [], [], []
    for n, (x, y, z, bok, obr, r, g, bl, sw, wyp) in enumerate(p):
        c, s = math.cos(math.radians(obr)), math.sin(math.radians(obr)); q = wz * bok
        if not wyp:
            q = q.copy(); q[12:, 2] = np.minimum(q[12:, 2], 0) - .3
        v.append(np.stack([x + c * q[:, 0] - s * q[:, 1], y + s * q[:, 0] + c * q[:, 1], z + q[:, 2]], 1)); ff += [tuple(i + n * nw for i in w) for w in f]
        b.append(np.tile([*(((u / 12.92) if u <= .04045 else ((u + .055) / 1.055) ** 2.4) for u in (r, g, bl)), sw], (nw, 1)))
    me = bpy.data.meshes.new(gr); me.from_pydata((np.concatenate(v) * S).tolist(), [], ff); a = me.color_attributes.new("barwa", "FLOAT_COLOR", "POINT"); a.data.foreach_set("color", np.concatenate(b).astype(np.float32).ravel())
    me.materials.append(mat); o = bpy.data.objects.new(gr, me); G[gr].objects.link(o)


MP, MS = mat_plytki("plytki"), mat_plytki("samo swiatlo", True)
for n in GR:
    if len(D[n]):
        plytki(D[n], n, MP)


# ------------------------------------------------------------------ kotek
def skrzynka(h, r, n=56):  # zaokrąglone pudło: ściany osobno, bo przód i bok mają swoje obrazki
    h = np.array(h, float); wn = h - r; v, nr, f, uv, idx = [], [], [], [], []; t = np.linspace(-1, 1, n)
    for os_, zn, m in ((2, 1, 0), (0, 1, 1), (0, -1, 2), (1, 1, 2), (1, -1, 2), (2, -1, 2)):
        a, b = [(1, 2), (2, 0), (0, 1)][os_]; A, B = np.meshgrid(t, t, indexing="ij"); p = np.zeros((n * n, 3)); p[:, os_] = zn * h[os_]; p[:, a] = A.ravel() * h[a]; p[:, b] = B.ravel() * h[b]
        c = np.clip(p, -wn, wn); d = p - c; d /= np.linalg.norm(d, axis=1, keepdims=True); q = c + r * d; o = len(v) * n * n
        i = np.arange(n * n).reshape(n, n); kw = np.stack([i[:-1, :-1], i[1:, :-1], i[1:, 1:], i[:-1, 1:]], -1).reshape(-1, 4) + o; f.append(kw if zn > 0 else kw[:, ::-1]); idx += [m] * len(kw)
        v.append(q); nr.append(d); uv.append(np.stack([q[:, 0] / (2 * h[0]) + .5 if m != 1 else (h[2] - q[:, 2]) / (2 * h[2]), q[:, 1] / (2 * h[1]) + .5], 1))
    v = np.concatenate(v); y = v[:, 1] / 64; v[:, 0] *= (1 - .05 * y) * (1 + .035 * np.exp(-((v[:, 1] + 28) / 24) ** 2)); v[:, 2] += np.where(v[:, 2] > 0, 5 * np.clip(1 - (v[:, 0] / 78) ** 2, 0, 1) * np.clip(1 - y ** 2, 0, 1), 0)
    return v, np.concatenate(f).tolist(), np.concatenate(nr), np.concatenate(uv), idx


BAZA = Matrix.Translation(GLOWA)
GL = BAZA @ uklad((3, -20, 0)) @ uklad((0, 0, 4)); CI = BAZA @ uklad((0, -14, 0))
v, f, nr, uv, idx = skrzynka((75, 64, 62), 30); pokaz("Glowa", v, f, nr, [toon("buzia", obraz="buzia.png", prog=(.30, .36)), toon("bok", obraz="bok.png"), FUTRO], GL, uv, idx)
v, f, nr, uv, idx = skrzynka((78.4, 67.4, 65.4), 33.4); pokaz("Glowa kreska", v, f, nr, KRESKA, GL, odwroc=True)
for s in (-1, 1):
    a, b, c, t = (s * 65, 44, 14, 8), (s * 30, 54, 18, 8), (s * 48, 46, -24, 8), (s * 64, 102, -4, 4.5); cz("Ucho", [a, b, c, t], FUTRO, GL, 3.4)
    g = np.mean([a[:3], b[:3], t[:3]], 0); cz("Srodek ucha", [(*(g + (np.array(q[:3]) - g) * .60 + (0, -2, 6.5)), 3.4) for q in (a, b, t)], ROZ, GL, 0)
    for y0, y1, x1 in ((-13, -5, 99), (-23, -23, 100)):  # wąsy
        zx = 63 if s < 0 else 60; n = 9; u = np.linspace(0, 1, n); x = s * (55 + (x1 - 55) * u); y = y0 + (y1 - y0) * u - 3 * np.sin(u * 3.14); z = np.full(n, 69.); g_ = 1.7 * (1 - u) + .35
        v = np.concatenate([np.stack([x, y + g_, z], 1), np.stack([x, y - g_, z], 1)]); m2 = [(i, i + n, i + n + 1, i + 1) if s > 0 else (i + 1, i + n + 1, i + n, i) for i in range(n - 1)]; pokaz("Was", v, m2, np.tile((0., 0, 1), (2 * n, 1)), KRESKA, GL)

# korona: szeroka, trochę przekrzywiona, pięć zębów z kulkami, rubiny na obręczy
KO = GL @ uklad((8, 0, -6), (-3, 71, 26)) @ Matrix.Scale(1.24, 4)
for i, x in enumerate((-30, -15, 0, 15, 30)):
    zg = 24 * math.cos(math.radians(x * 2.2)) - 12; w = 26 if i % 2 == 0 else 20
    cz("Zab", [(x - 6.5, 6, zg, 2.6), (x + 6.5, 6, zg, 2.6), (x * 1.16, w, zg + 1, 2.2)], ZLOTO, KO, 2.6)
    cz("Kulka", [(x * 1.18, w + 4, zg + 1.5, 4.0 if i != 2 else 5.0)], RUBIN if i % 2 == 0 else ZLOTO, KO, 2.2)
for i in range(-3, 3):  # obręcz: łuk z sześciu kawałków
    k0, k1 = math.radians(i * 23), math.radians((i + 1) * 23); R = 34
    cz("Obrecz", [(R * math.sin(k0), y, 24 * math.cos(k0) - 11, 3.6) for y in (-3, 5)] + [(R * math.sin(k1), y, 24 * math.cos(k1) - 11, 3.6) for y in (-3, 5)], ZLOTO, KO, 2.6)
for x in (-18, 0, 18):
    cz("Klejnot", [(x, 1, 24 * math.cos(math.radians(x * 1.7)) - 5.5, 4.4 if x else 5.6)], RUBIN, KO, 1.6)

# tułów, tunika, gronostaj z cętkami, płaszcz
cz("Tulow", [(-28, -84, 0, 22), (28, -84, 0, 22), (-27, -190, 0, 24), (27, -190, 0, 24)], TUNIKA, CI)
for s in (-1, 1):  # poły płaszcza za tułowiem i na ramionach
    cz("Pola", [(s * 34, -74, -24, 14), (s * 74, -100, -34, 14), (s * 98, -190, -40, 20), (s * 30, -190, -40, 18)], CPLASZCZ if s < 0 else PLASZCZ, CI, 3)
cz("Pola boczna", [(48, -78, 4, 12), (70, -112, 2, 12), (84, -190, -2, 16), (52, -190, 6, 12)], PLASZCZ, CI, 3)
for i in range(7):  # kołnierz z gronostaja: puchate kule w podkowie
    k = math.radians(-78 + 26 * i); cz("Gronostaj", [(56 * math.sin(k), -72 - 15 * math.cos(k), 10 + 24 * math.cos(k), 13.5)], GRONO, CI, 3)
for i in range(7):  # ogonek na każdej kuli
    k = math.radians(-78 + 26 * i); x, y, z = 56 * math.sin(k), -72 - 15 * math.cos(k), 10 + 24 * math.cos(k); q = Vector((math.sin(k) * .55, .12, math.cos(k))).normalized() * 14.2
    cz("Cetka", [(x + q.x, y + q.y + 2.4, z + q.z, 2.7), (x + q.x, y + q.y - 5, z + q.z - .6, 1.3)], CETKA, CI, 0)
cz("Oprawa", [(0, -103, 36, 9.6)], ZLOTO, CI, 2.4); cz("Brosza", [(0, -103, 42, 6.6)], RUBIN, CI, 1.6)
for y in (-126, -140):
    cz("Guzik", [(0, y, 26, 3.8)], ZLOTO, CI, 1.6)
cz("Pas", [(-28, -154, 21, 6), (28, -154, 21, 6), (-50, -154, 0, 4), (50, -154, 0, 4)], ZLOTO, CI, 2.2); cz("Klamra", [(-6, -154, 30, 5.8), (6, -154, 30, 5.8)], RUBIN, CI, 2)


def rekawica(M, k=1.):
    """Złota łapa: ten sam gest i kształt co wielka łapa na niebie, z rubinowymi opuszkami, wierzchem dłoni do tyłu."""
    q = lambda p: [tuple(v * k for v in w) for w in p]
    cz("Dlon", q([(-10, -9, 0, 13), (10, -9, 0, 13), (0, 0, 0, 16), (-8, 6, 0, 11), (8, 6, 0, 11)]), ZLOTO, M, 3)
    for x, y, r, o in ((-21.5, 9, 7.6, 6), (-8.2, 20.5, 8.2, 2), (8.2, 20.5, 8.2, -2), (21.5, 9, 7.6, -6)):
        cz("Palec", q([(x * .82, y * .72, 1, r), (x, y, 2, r)]), ZLOTO, M, 2.6)
        cz("Opuszka", q([(x, y - .5, r + .4, 3.3), (x * .95, y - 4, r - .4, 2.8)]), RUBIN, M, 1.5)
    cz("Poduszka", q([(0, -3, 14, 5.2), (-6.6, -9.5, 13, 5), (6.6, -9.5, 13, 5), (0, -10, 13.5, 5)]), RUBIN, M, 1.7)


def piesc(M, kr=3.0):
    h = [(x, y, z, 11) for x in (-11, 11) for y in (-9, 9) for z in (-7, 6)]; cz("Dlon", h, FUTRO, M, kr)
    for i, x in enumerate((-16.2, -5.4, 5.4, 16.2)):
        cz("Palec", [(x, 12 - .8 * abs(i - 1.5), 12, 5.6), (x, -5, 16, 5.8)], FUTRO, M, 2.7)
    cz("Kciuk", [(17, -14, 13, 6.4), (-3, -16, 20, 6.2)], FUTRO, M, 2.7)


# prawa łapa (na obrazku po lewej) wyciągnięta otwartą dłonią do piłki, w złotej rękawicy z mankietem; druga na biodrze
bark, lok, nadg = (-42, -86, 8), (-84, -108, 34), (-114, -84, 62)
cz("Rekaw", [(*bark, 14), (*lok, 13.5)], TUNIKA, CI); cz("Rekaw", [(*lok, 13), (*nadg, 12)], TUNIKA, CI)
k = np.array((-132, -58, 78), float) - nadg; k /= np.linalg.norm(k); n = np.array(nadg, float)
cz("Mankiet", [(*(n + k * 1), 18), (*(n + k * 8), 19.5)], CZLOTO, CI, 3); cz("Pasek", [(*(n + k * 4.5), 20.4)], RUBIN, CI, 1.6)
rekawica(CI @ uklad((-4, 16, 10), (-137, -50, 84)), 1.22)
bark, lok, nadg = (44, -88, 0), (82, -122, 6), (56, -150, 26)
cz("Rekaw", [(*bark, 14), (*lok, 13.5)], TUNIKA, CI); cz("Rekaw", [(*lok, 13), (*nadg, 12)], TUNIKA, CI)
k = np.array((44, -156, 34), float) - nadg; k /= np.linalg.norm(k); n = np.array(nadg, float); cz("Mankiet", [(*(n - k * 2), 15.5), (*(n + k * 3), 15.5)], ZLOTO, CI, 2.6)
piesc(CI @ uklad((10, 24, 66), (42, -157, 36)))


# ------------------------------------------------------------------ światła, kamera, warstwy
def slonce(n, gr, kier, moc, barwa=(1, 1, 1), kat=0.):
    d = bpy.data.lights.new(n, "SUN"); d.energy = moc; d.color = barwa; d.angle = math.radians(kat); o = bpy.data.objects.new(n, d); o.rotation_euler = Vector(kier).to_track_quat("-Z", "Y").to_euler(); G[gr].objects.link(o)


slonce("Klucz", "SwiatloPlytek", (.50, -.62, -.72), 3.0, (1, .98, .94), 4); slonce("Kontra", "SwiatloPlytek", (-.7, .5, -.5), .7, (1, .55, .62), 8)
slonce("Klucz kota", "SwiatloKota", (.46, -.50, -.74), math.pi)
k = bpy.data.cameras.new("Kamera"); k.type = "ORTHO"; k.ortho_scale = 10.24; k.sensor_fit = "HORIZONTAL"; k.clip_end = 100; ko = bpy.data.objects.new("Kamera", k); ko.location = (5.12, 1.445, 20); sc.collection.objects.link(ko); sc.camera = ko
W = bpy.data.worlds.new("Swiat"); W.use_nodes = True; sc.world = W; TLO = next(n for n in W.node_tree.nodes if n.type == "BACKGROUND")
r = sc.render; r.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items else "BLENDER_EEVEE_NEXT"
r.resolution_x, r.resolution_y, r.resolution_percentage = 2048, 578, 100; r.film_transparent = True; r.image_settings.file_format = "PNG"; r.image_settings.color_mode = "RGBA"; r.image_settings.color_depth = "16"; r.filter_size = 1.1
sc.eevee.taa_render_samples = 32; sc.view_settings.view_transform = "Standard"; sc.view_settings.look = "None"


def warstwa(n, grupy, swiat, mat=None):
    for g, c in G.items():
        c.hide_render = g not in grupy
    TLO.inputs["Color"].default_value = (*swiat, 1); TLO.inputs["Strength"].default_value = 1; bpy.context.view_layer.material_override = mat; r.filepath = os.path.join(WY, n + ".png"); bpy.ops.render.render(write_still=True)


for n in GR:
    m = "monety_osobno" if n == "Osobno" else n.lower()
    if not TYLKO or m in TYLKO:
        warstwa(m, (n, "SwiatloPlytek"), (.27, .26, .29))
        if n != "Osobno":
            warstwa(m + "_swiatlo", (n,), (0, 0, 0), MS)
if not TYLKO or "kot" in TYLKO:
    warstwa("kot", ("Kot", "SwiatloKota"), (0, 0, 0))
bpy.context.view_layer.material_override = None
for c in G.values():
    c.hide_render = False
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WY, "baner_midas.blend")); print("SCENA GOTOWA, obiektów", len(bpy.data.objects))
