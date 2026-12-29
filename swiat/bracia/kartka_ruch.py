# -*- coding: utf-8 -*-
"""Lot starej kartki (scena zdobywania RED THREAD): Blender liczy ją jako kawałek materiału na wietrze, a kartka_zapiecz.py wkłada ruch do gry.
  blender -b --factory-startup -P swiat/bracia/kartka_ruch.py -- <ruch.npz>
Dwie symulacje:
  gora: wydarta kartka wpada z wiatrem zza kamery, robi pętlę i przykleja się kotkowi do pyszczka, a dół trzepocze. Układ kotka z gry (−Z przed nim, stopy w zerze), sekundy q od początku sceny.
  dol:  oderwany dół, który nitka przyciąga za róg. Układ kartki (u w prawo czytającego, v w górę, w do czytającego), sekundy a od początku aktu.
Blender ma Z w górze: (x, y, z) z gry → (x, −z, y). Tory, obroty i chwile są w kartka_czasy.py."""
import math, os, sys
import bpy
import numpy as np
from mathutils import Matrix, Vector
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import kartka_czasy as C  # noqa: E402

FPS = 48
NA_B = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))  # wektor z gry → Blender


def czysto():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.fps, s.frame_start = FPS, 1
    s.use_gravity = True
    return s


def gladko(a, b, t):
    x = min(1, max(0, (t - a) / (b - a)))
    return x * x * (3 - 2 * x)


def krzywa(K, t):  # Catmull-Rom przez klucze (czas, liczby…): gładki tor
    if t <= K[0][0]:
        return np.array(K[0][1:], float)
    if t >= K[-1][0]:
        return np.array(K[-1][1:], float)
    i = 0
    while K[i + 1][0] < t:
        i += 1
    P = [np.array(K[max(0, min(len(K) - 1, j))][1:], float) for j in (i - 1, i, i + 1, i + 2)]
    T = [K[max(0, min(len(K) - 1, j))][0] for j in (i - 1, i, i + 1, i + 2)]
    h = T[2] - T[1]
    x = (t - T[1]) / h
    m1 = (P[2] - P[0]) / max(1e-6, T[2] - T[0]) * h
    m2 = (P[3] - P[1]) / max(1e-6, T[3] - T[1]) * h
    return (2 * x ** 3 - 3 * x ** 2 + 1) * P[1] + (x ** 3 - 2 * x ** 2 + x) * m1 + (-2 * x ** 3 + 3 * x ** 2) * P[2] + (x ** 3 - x ** 2) * m2


def arkusz(nazwa, szer, wys, nx, ny, trzyma, sztywny=22):  # siatka w płaszczyźnie (u, v), środek w zerze; trzyma(u, v) → waga szpilki 0–1
    v = [((i / nx - 0.5) * szer, 0.0, (j / ny - 0.5) * wys) for j in range(ny + 1) for i in range(nx + 1)]
    f = [(j * (nx + 1) + i, j * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i) for j in range(ny) for i in range(nx)]
    me = bpy.data.meshes.new(nazwa)
    me.from_pydata(v, [], f)
    o = bpy.data.objects.new(nazwa, me)
    bpy.context.collection.objects.link(o)
    g = o.vertex_groups.new(name="trzyma")
    for i, p in enumerate(v):
        w = trzyma(p[0], p[2])
        if w > 0:
            g.add([i], w, "REPLACE")
    m = o.modifiers.new("material", "CLOTH")
    c = m.settings
    c.quality, c.mass, c.air_damping = 16, 0.08, 1.2
    c.tension_stiffness = c.compression_stiffness = 160
    c.shear_stiffness, c.bending_stiffness = 120, sztywny  # papier: nie rozciąga się, a zgina sprężyście
    c.tension_damping = c.compression_damping = 12
    c.shear_damping, c.bending_damping = 12, 1.4
    c.vertex_group_mass, c.pin_stiffness = "trzyma", 1.6
    m.collision_settings.use_collision = True
    m.collision_settings.distance_min, m.collision_settings.collision_quality = 0.03, 4
    return o, m


def pole(typ, sila, kier=None, **k):
    o = bpy.data.objects.new(typ, None)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.forcefield_toggle()
    f = o.field
    f.type, f.strength = typ, sila
    for a, b in k.items():
        setattr(f, a, b)
    if kier is not None:
        o.rotation_mode = "QUATERNION"
        o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(Vector(kier).normalized())
    o.select_set(False)
    return o


def klucz(o, w, t, kl):  # ta sama wartość pola w czasie
    setattr(o, w, t)
    o.keyframe_insert(w, frame=kl)


def liczy(s, o, m, od, do, ustaw):  # ustaw(t) → macierz obiektu; → tablica klatka × punkt × 3 w układzie Blendera
    n = int(round((do - od) * FPS)) + 1
    s.frame_end = n
    o.rotation_mode = "QUATERNION"
    pop = None
    for k in range(n):
        M = ustaw(od + k / FPS)
        q = M.to_quaternion()
        if pop is not None and q.dot(pop) < 0:
            q.negate()
        pop = q
        o.location, o.rotation_quaternion = M.to_translation(), q
        o.keyframe_insert("location", frame=k + 1)
        o.keyframe_insert("rotation_quaternion", frame=k + 1)
    m.point_cache.frame_start, m.point_cache.frame_end = 1, n
    W = []
    for k in range(1, n + 1):
        s.frame_set(k)
        e = o.evaluated_get(bpy.context.evaluated_depsgraph_get())
        me = e.to_mesh()
        a = np.empty(len(me.vertices) * 3)
        me.vertices.foreach_get("co", a)
        a = a.reshape(-1, 3)
        M = np.array(e.matrix_world)
        W.append(a @ M[:3, :3].T + M[:3, 3])
        e.to_mesh_clear()
    return np.array(W)


def gora():
    s = czysto()
    s.gravity = (0, 0, -7)
    NX, NY = 14, 12
    o, m = arkusz("gora", C.SZER, C.GORA, NX, NY, lambda u, v: 1.0 if abs(v - 0.1) < 0.20 else 0.0)  # trzyma cały poprzeczny rząd, więc kartka zgina się tylko wzdłuż (w grze to sztywne pasy)
    # głowa: kartka ma się o co oprzeć
    x, y0, y1, z = C.GLOWA
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, (y0 + y1) / 2))
    g = bpy.context.object
    g.scale = (2 * x, 2 * z, y1 - y0)
    b = g.modifiers.new("rogi", "BEVEL")
    b.width, b.segments = 0.12, 2
    g.modifiers.new("zderzenie", "COLLISION")
    g.collision.thickness_outer, g.collision.cloth_friction, g.collision.damping = 0.03, 40, 0.8
    # wiatr dmucha kotkowi w pyszczek (w grze +Z, w Blenderze −Y), z boku kręci
    w = pole("WIND", 0, (0.12, -1, 0.04))
    for t, v in ((C.WLATUJE, 10), (C.PLASK - 0.1, 16), (C.PLASK + 0.15, 34), (C.ODKLEJA - 0.1, 22), (C.ODKLEJA + 0.1, 8)):
        klucz(w.field, "strength", v, 1 + (t - C.LOT_OD) * FPS)
    pole("TURBULENCE", 30, size=1.7, noise=1.0, flow=0.4, seed=77)

    def ustaw(t):
        p = krzywa(C.TOR, t)
        a = [math.radians(v) for v in krzywa(C.OBROTY, t)]
        # układ kartki w grze: X w lewo kotka, Y w górę, przód w −Z układu; na pyszczku przód patrzy na kotka
        B = Matrix(((-1, 0, 0), (0, 1, 0), (0, 0, -1)))
        R = B @ Matrix.Rotation(a[1], 3, "Y") @ Matrix.Rotation(a[0], 3, "X") @ Matrix.Rotation(a[2], 3, "Z")
        # siatka leży w (x = u, z = v) Blendera; u to prawo czytającego, czyli −X układu kartki
        S = Matrix(((-1, 0, 0), (0, 0, 1), (0, 1, 0)))
        M = (NA_B @ R @ S).to_4x4()
        M.translation = NA_B @ Vector(p)
        return M
    P = liczy(s, o, m, C.LOT_OD, C.LOT_DO, ustaw)
    return P @ np.array(NA_B), NX, NY  # z powrotem do układu gry


def dol():
    s = czysto()
    s.gravity = (0, 0.809 * 7, -0.588 * 7)  # „w dół” w układzie pochylonej kartki
    NX, NY = 14, 4
    o, m = arkusz("dol", C.SZER, C.DOL, NX, NY, lambda u, v: 1.0 if u > C.SZER / 2 - 0.55 and v > -0.1 else 0.0, 14)
    pole("WIND", 10, (-0.3, 0.2, 0.5))
    pole("TURBULENCE", 22, size=1.5, noise=1.0, seed=11)

    def ustaw(t):
        p = krzywa(C.TOR_DOLU, t)
        a = math.radians(krzywa(C.OBROT_DOLU, t)[0])
        M = Matrix.Rotation(-a, 4, "Y")
        # obrót dookoła rogu, za który ciągnie nitka
        r = Vector((C.SZER / 2 - 0.2, 0, C.DOL / 2 - 0.1))
        M.translation = Vector((p[0], -p[2], p[1])) + r - M.to_3x3() @ r
        return M
    P = liczy(s, o, m, C.DOL_OD, C.DOL_DO, ustaw)
    return np.stack([P[..., 0], P[..., 2], -P[..., 1]], -1), NX, NY  # (u, v, w)


if __name__ == "__main__":
    plik = sys.argv[sys.argv.index("--") + 1]
    g, gx, gy = gora()
    d, dx, dy = dol()
    np.savez_compressed(plik, gora=g.astype("f4"), dol=d.astype("f4"), siatka=np.array([gx, gy, dx, dy]), fps=FPS)
    print("RUCH", plik, g.shape, d.shape)
