# -*- coding: utf-8 -*-
"""Scena banera BUTTERFLY EFFECT w Blenderze: płytki z wypustkami (plytki.npz) i kotek z gładkich brył z grubą kreską. Uruchamia ją baner.py.
blender -b --factory-startup -P scena.py -- <folder>  → plytki.png, swiatlo.png, kot.png, motylek.png, motylek_swiatlo.png i baner_motyl.blend
Miary w pikselach banera 1024 × 289 (x w prawo, y w górę, z do patrzącego), w Blenderze podzielone przez 100."""
import math, os, sys
import bmesh, bpy, numpy as np
from mathutils import Euler, Matrix, Vector

WY = sys.argv[sys.argv.index("--") + 1]; S = .01
GLOWA = (874, 170, 300)
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
lin = lambda h: tuple((c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4) for c in (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)))


def grupa(n):
    c = bpy.data.collections.new(n); sc.collection.children.link(c); return c


G = {n: grupa(n) for n in ("Plytki", "Motylek", "Kot", "SwiatloPlytek", "SwiatloKota")}


# ------------------------------------------------------------------ materiały
def nowy(n):
    m = bpy.data.materials.new(n); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); return m, t.nodes, t.links


def mat_plytki(n, samo_swiatlo=False):
    m, w, l = nowy(n); wy = w.new("ShaderNodeOutputMaterial"); a = w.new("ShaderNodeAttribute"); a.attribute_name = "barwa"
    if samo_swiatlo:
        e = w.new("ShaderNodeEmission"); l.new(a.outputs["Color"], e.inputs["Color"]); l.new(a.outputs["Alpha"], e.inputs["Strength"]); l.new(e.outputs[0], wy.inputs[0]); return m
    p = w.new("ShaderNodeBsdfPrincipled"); p.inputs["Roughness"].default_value = .40; p.inputs["Specular IOR Level"].default_value = .22
    l.new(a.outputs["Color"], p.inputs["Base Color"]); l.new(a.outputs["Color"], p.inputs["Emission Color"])
    k = w.new("ShaderNodeMath"); k.operation = "MULTIPLY"; k.inputs[1].default_value = .75; l.new(a.outputs["Alpha"], k.inputs[0]); l.new(k.outputs[0], p.inputs["Emission Strength"]); l.new(p.outputs[0], wy.inputs[0])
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
        b = miesz(stopien(.90, .93), b, (*lin(blask), 1))
    l.new(b, em.inputs["Color"]); return m


def mat_obraz(n, obraz, jasno=1.):
    m, w, l = nowy(n); wy = w.new("ShaderNodeOutputMaterial"); i = w.new("ShaderNodeTexImage"); i.image = bpy.data.images.load(os.path.join(WY, obraz)); i.extension = "CLIP"
    e = w.new("ShaderNodeEmission"); e.inputs["Strength"].default_value = jasno; t = w.new("ShaderNodeBsdfTransparent"); x = w.new("ShaderNodeMixShader")
    l.new(i.outputs["Color"], e.inputs["Color"]); l.new(i.outputs["Alpha"], x.inputs[0]); l.new(t.outputs[0], x.inputs[1]); l.new(e.outputs[0], x.inputs[2]); l.new(x.outputs[0], wy.inputs[0]); return m


def mat_kreska():
    m, w, l = nowy("kreska"); e = w.new("ShaderNodeEmission"); e.inputs["Color"].default_value = (*lin("1A0810"), 1); wy = w.new("ShaderNodeOutputMaterial"); l.new(e.outputs[0], wy.inputs[0]); m.use_backface_culling = True; return m


KRESKA = mat_kreska()
FUTRO = toon("futro", "F8982E", "D2661C"); ROZ = toon("roz", "FF9FB0", "DE6E8C")
SZM = toon("szmaragd", "17A87A", "0B6A5C", "7DF0B0"); CSZM = toon("ciemny szmaragd", "0F6655", "083F3E"); ZLOTO = toon("zloto", "FFC93A", "D8841A", "FFF3B0"); MAG = toon("magenta", "FF3D8E", "B51B7C", "FFD0E4"); LIMA = toon("lima", "B4F64E", "3FBF6A", "F6FFC8"); MIETA = toon("mieta", "F0FFEC", "8CCFB6", "FFFFFF")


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
    return Matrix.Translation(xyz) @ Euler([math.radians(a) for a in obr], "YXZ" if False else "XYZ").to_matrix().to_4x4()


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


D = np.load(os.path.join(WY, "plytki.npz")); P, PRZOD = D["p"], D["przod"] > 0
MP, MS = mat_plytki("plytki"), mat_plytki("samo swiatlo", True)
plytki(P[~PRZOD], "Plytki", MP); plytki(P[PRZOD], "Motylek", MP)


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
GL = BAZA @ uklad((3, -21, 0)) @ uklad((0, 0, 3)); CI = BAZA @ uklad((0, -15, 0))
v, f, nr, uv, idx = skrzynka((75, 64, 62), 30); pokaz("Glowa", v, f, nr, [toon("buzia", obraz="buzia.png", prog=(.30, .36)), toon("bok", obraz="bok.png"), FUTRO], GL, uv, idx)
v, f, nr, uv, idx = skrzynka((78.4, 67.4, 65.4), 33.4); pokaz("Glowa kreska", v, f, nr, KRESKA, GL, odwroc=True)
for s in (-1, 1):
    a, b, c, t = (s * 65, 44, 14, 8), (s * 27, 54, 18, 8), (s * 48, 46, -24, 8), (s * 63, 106, -4, 4.5); cz("Ucho", [a, b, c, t], FUTRO, GL, 3.4)
    g = np.mean([a[:3], b[:3], t[:3]], 0); cz("Srodek ucha", [(*(g + (np.array(q[:3]) - g) * .60 + (0, -2, 6.5)), 3.4) for q in (a, b, t)], ROZ, GL, 0)
    for y0, y1, x1 in ((-13, -5, 99), (-23, -23, 100)):  # wąsy
        zx = 63 if s < 0 else 60; n = 9; u = np.linspace(0, 1, n); x = s * (55 + (x1 - 55) * u); y = y0 + (y1 - y0) * u - 3 * np.sin(u * 3.14); z = np.full(n, 69.); g_ = 1.7 * (1 - u) + .35
        v = np.concatenate([np.stack([x, y + g_, z], 1), np.stack([x, y - g_, z], 1)]); m2 = [(i, i + n, i + n + 1, i + 1) if s > 0 else (i + 1, i + n + 1, i + n, i) for i in range(n - 1)]; pokaz("Was", v, m2, np.tile((0., 0, 1), (2 * n, 1)), KRESKA, GL)
    # czułki i perły
    w = [(s * 8, 58, 44, 2.8), (s * 8, 74, 48, 2.6), (s * 10, 88, 50, 2.3), (s * 15, 98, 50, 2.0), (s * 22, 103, 50, 1.8)]
    for q, e in zip(w, w[1:]):
        cz("Czulek", [q, e], ZLOTO, GL, 2.0)
    cz("Perla", [(s * 25, 103, 51, 6.6)], MAG, GL, 2.4)
    # diadem w kształcie motyla
    cz("Diadem", [(0, 50, 62, 3.4), (s * 38, 51, 60, 3.2), (s * 62, 50, 51, 3)], ZLOTO, GL, 2.0)
    cz("Skrzydelko", [(s * 6, 52, 64, 3.2), (s * 21, 63, 60, 3.4), (s * 23, 54, 61, 3.0)], LIMA, GL, 1.8); cz("Skrzydelko", [(s * 6, 48, 64, 3), (s * 17, 42, 63, 3.2)], SZM, GL, 1.8)
cz("Klejnot", [(0, 55, 66, 4.2), (0, 46, 67, 4.2)], MAG, GL, 2.0)

cz("Tulow", [(-28, -84, 0, 22), (28, -84, 0, 22), (-27, -190, 0, 24), (27, -190, 0, 24)], CSZM, CI)
for s in (-1, 1):
    cz("Wylogi", [(s * 30, -64, 18, 7), (s * 25, -84, 23, 7), (s * 3, -112, 25, 4.5)], SZM, CI, 2.4)
    cz("Lamowka", [(s * 25, -66, 25, 2.2), (s * 1.5, -109, 30, 2.2)], ZLOTO, CI, 1.4)
    for i, (x0, y0, x1, y1, r1, m) in enumerate(((32, -88, 62, -98, 5.5, SZM), (32, -80, 70, -82, 5.5, LIMA), (30, -72, 68, -62, 5.5, MIETA))):  # naramienniki jak małe skrzydła
        cz("Naramiennik", [(s * x0, y0, 12 + 3 * i, 9), (s * x1, y1, 8 + 3 * i, r1)], m, CI, 2.4)
cz("Pas", [(-28, -152, 21, 6), (28, -152, 21, 6), (-50, -152, 0, 4), (50, -152, 0, 4)], ZLOTO, CI, 2.2); cz("Guzik", [(0, -124, 26, 3.6)], ZLOTO, CI, 1.6); cz("Guzik", [(0, -138, 26, 3.6)], ZLOTO, CI, 1.6)
cz("Oprawa", [(0, -106, 28, 11)], ZLOTO, CI, 2.2); cz("Brosza", [(0, -106, 34, 7.8)], MAG, CI, 1.6); cz("Klamra", [(-7, -152, 30, 5.8), (7, -152, 30, 5.8)], MAG, CI, 2)


def piesc(M, kr=3.0):
    h = [(x, y, z, 11) for x in (-11, 11) for y in (-9, 9) for z in (-7, 6)]; cz("Dlon", h, FUTRO, M, kr)
    for i, x in enumerate((-16.2, -5.4, 5.4, 16.2)):
        cz("Palec", [(x, 12 - .8 * abs(i - 1.5), 12, 5.6), (x, -5, 16, 5.8)], FUTRO, M, 2.7)
    cz("Kciuk", [(17, -14, 13, 6.4), (-3, -16, 20, 6.2)], FUTRO, M, 2.7)


for s, bark, lok, nadg, reka, ob in ((-1, (-40, -84, 6), (-76, -118, 26), (-104, -100, 46), (-122, -85, 58), (-6, -26, 14)), (1, (42, -86, 0), (74, -122, 2), (70, -146, 22), (62, -164, 34), (10, 22, -10))):
    cz("Rekaw", [(*bark, 14), (*lok, 14)], SZM, CI); cz("Rekaw", [(*lok, 13.5), (*nadg, 13)], SZM, CI)
    k = np.array(reka, float) - nadg; k /= np.linalg.norm(k); n = np.array(nadg, float); cz("Mankiet", [(*(n - k * 3), 16.5), (*(n + k * 3), 16.5)], ZLOTO, CI, 2.6); cz("Pasek", [(*(n - k * 8), 15.4), (*(n - k * 6), 15.4)], MAG, CI, 0)
    piesc(CI @ uklad(ob, reka))


def skrzydlo(s, sk, obr, xyz, jasno):  # peleryna: płaskie skrzydło z obrazka
    w, d, g = 45 * 289 / 52, -21 * 289 / 52, 31 * 289 / 52; v = np.array([(0, d, 0), (w, d, 0), (w, g, 0), (0, g, 0)], float) * sk; v[:, 0] *= s
    pokaz("Peleryna", v, [(0, 1, 2, 3)] if s > 0 else [(3, 2, 1, 0)], np.tile((0., 0, 1), (4, 1)), mat_obraz("peleryna%d" % s, "peleryna.png", jasno), BAZA @ uklad((0, 0, s * obr), xyz), uv=np.array([(0, 0), (1, 0), (1, 1), (0, 1)], float))


skrzydlo(1, .66, -4, (12, -86, -60), .92); skrzydlo(-1, .47, -40, (-14, -92, -64), .85)

# ------------------------------------------------------------------ światła, kamera, warstwy
def slonce(n, gr, kier, moc, barwa=(1, 1, 1), kat=0.):
    d = bpy.data.lights.new(n, "SUN"); d.energy = moc; d.color = barwa; d.angle = math.radians(kat); o = bpy.data.objects.new(n, d); o.rotation_euler = Vector(kier).to_track_quat("-Z", "Y").to_euler(); G[gr].objects.link(o)


slonce("Klucz", "SwiatloPlytek", (.50, -.62, -.72), 3.3, (1, .98, .92), 4); slonce("Kontra", "SwiatloPlytek", (-.7, .5, -.5), .7, (.55, .8, 1), 8)
slonce("Klucz kota", "SwiatloKota", (.46, -.50, -.74), math.pi)
k = bpy.data.cameras.new("Kamera"); k.type = "ORTHO"; k.ortho_scale = 10.24; k.sensor_fit = "HORIZONTAL"; k.clip_end = 100; ko = bpy.data.objects.new("Kamera", k); ko.location = (5.12, 1.445, 20); sc.collection.objects.link(ko); sc.camera = ko
W = bpy.data.worlds.new("Swiat"); W.use_nodes = True; sc.world = W; TLO = next(n for n in W.node_tree.nodes if n.type == "BACKGROUND")
r = sc.render; r.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items else "BLENDER_EEVEE_NEXT"
r.resolution_x, r.resolution_y, r.resolution_percentage = 2048, 578, 100; r.film_transparent = True; r.image_settings.file_format = "PNG"; r.image_settings.color_mode = "RGBA"; r.image_settings.color_depth = "16"; r.filter_size = 1.1
sc.eevee.taa_render_samples = 48; sc.view_settings.view_transform = "Standard"; sc.view_settings.look = "None"


def warstwa(n, grupy, swiat, mat=None):
    for g, c in G.items():
        c.hide_render = g not in grupy
    TLO.inputs["Color"].default_value = (*swiat, 1); TLO.inputs["Strength"].default_value = 1; bpy.context.view_layer.material_override = mat; r.filepath = os.path.join(WY, n + ".png"); bpy.ops.render.render(write_still=True)


warstwa("plytki", ("Plytki", "SwiatloPlytek"), (.26, .30, .34)); warstwa("swiatlo", ("Plytki",), (0, 0, 0), MS)
warstwa("motylek", ("Motylek", "SwiatloPlytek"), (.3, .3, .3)); warstwa("motylek_swiatlo", ("Motylek",), (0, 0, 0), MS)
warstwa("kot", ("Kot", "SwiatloKota"), (0, 0, 0))
bpy.context.view_layer.material_override = None
for c in G.values():
    c.hide_render = False
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(WY, "baner_motyl.blend")); print("SCENA GOTOWA, obiektów", len(bpy.data.objects))
