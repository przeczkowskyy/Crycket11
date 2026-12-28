# -*- coding: utf-8 -*-
"""Ruch monet i skorup strzału MIDAS PAW: fizyka brył z Blendera, zapieczona do gry.
PYTHONUTF8=1 python -B swiat/midas/ruch/ruch.py            bierze zamek Blendera, liczy obie symulacje i pisze zrodla/pojedynek/Ataki/midas/DaneRuchu.luau
                                           --spakuj       bez Blendera, z gotowego ruch.npz
Kształty skorup: bryly.json (modele/skille/midas.py). Gra odtwarza próbki w Strzal.luau (_monety, _skorupy).

MONETY (po golu): układ bramki (x w prawo na ekranie, y w górę, z ku kamerze), od pstryknięcia (Plan.PSTRYK). Cztery grupy:
  A pęka pieczęć w siatce, B pęka posąg bramkarza (gra dodaje jego miejsce: tu stoi w (0, 0)), C sypie się z poprzeczki, D deszcz z nieba.
SKORUPY (po obronie): środek na ziemi pod piłką, −z w stronę obrony, od rozpadu (Plan.OPADA). Łapa ma tu wielkość Strzal.U_SKORUP, a piłka jest na wysokości 3,5.
Próbki 30 na sekundę, 10 znaków: miejsce 3 × 2, kwaternion 4 × 1 (91 znaków, które w cudzysłowie nic nie znaczą)."""
import json, math, os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(os.path.dirname(TU)))
NPZ = os.path.join(TU, "ruch.npz")
CEL = os.path.join(KOR, "zrodla", "pojedynek", "Ataki", "midas", "DaneRuchu.luau")
FPS, KROK = 60, 2                 # klatki fizyki na sekundę; co ile klatek próbka
F0 = 6                            # klatka, w której bryły puszczają
PROBEK_M, PROBEK_S = 52, 46       # 1,70 s i 1,50 s
GRAWITACJA = 30.0
SKALA_S, PILKA_Y = 3.6 / 1.4, 3.5
GRUPY = {"A": 16, "B": 10, "C": 6, "D": 16}
Q = np.array([[1, 0, 0], [0, 0, -1], [0, 1, 0]], float)  # gra → Blender


def start_monet():  # → [(grupa, wielkość, miejsce, prędkość, obrót xyz, prędkość kątowa)] w układzie gry
    g = np.random.default_rng(41); w = []
    u = g.uniform
    for i in range(GRUPY["A"]):
        a = math.tau * (i + .5) / GRUPY["A"]; r = u(.8, 3.1)
        p = (.3 + r * math.cos(a), 4.1 + .82 * r * math.sin(a), u(-1.3, -.3))
        w.append(("A", u(1.15, 1.5), p, (3.2 * math.cos(a) + u(-1.5, 1.5), 7.5 + 3.0 * math.sin(a) + u(-1.5, 2.5), u(7, 15))))
    for i in range(GRUPY["B"]):
        a = math.tau * i / GRUPY["B"]; h = u(.8, 3.8)
        p = (1.15 * math.cos(a), h, 1.15 * math.sin(a))
        w.append(("B", u(1.05, 1.3), p, (4.6 * math.cos(a) + u(-1, 1), u(8, 12.5), 4.2 * math.sin(a) + 2.6)))
    for i in range(GRUPY["C"]):
        w.append(("C", u(1.1, 1.35), (-6.9 + 13.8 * i / (GRUPY["C"] - 1), 8.3, .45), (u(-1, 1), u(3, 6), u(1.5, 5))))
    miejsca = []
    for i in range(GRUPY["D"]):  # rozrzucone równo, żeby padało w całym kadrze
        best = None
        for _ in range(30):
            q = (u(-12, 13), u(-1, 17.5))
            if -7.6 < q[0] < -2.0 and q[1] > 8.5:  # tu stoi kotek
                continue
            d = min([math.dist(q, m) for m in miejsca] or [9])
            if best is None or d > best[0]: best = (d, q)
        miejsca.append(best[1]); x, z = best[1]
        w.append(("D", u(1.2, 1.6), (x, u(16, 25) - .12 * z, z), (u(-1, 1), u(-12, -6), u(-1, 1))))
    return [q + (tuple(u(-math.pi, math.pi, 3)), tuple(u(-1, 1, 3) * u(6, 13))) for q in w]


def start_skorup(bryly):
    g = np.random.default_rng(7); w = []; u = g.uniform
    for i, b in enumerate(bryly):
        s = np.array(b["staw"]) * SKALA_S
        v = (.75 * s[0] + u(-.9, .9), 1.6 + .85 * s[1] + u(-1, 1.6), 3.4 + (1.3 if s[2] > 0 else 0) + u(-1.2, 2.6))
        w.append((s + (0, PILKA_Y, 0), v, tuple(u(-1, 1, 3) * u(2.5, 6.5))))
    return w


# ------------------------------------------------------------------ BLENDER
def blender():
    import bmesh, bpy
    from mathutils import Matrix, Vector

    def scena(klatek):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        S = bpy.context.scene; S.render.fps, S.frame_start, S.frame_end = FPS, 0, klatek; S.gravity = (0, 0, -GRAWITACJA)
        bpy.ops.rigidbody.world_add(); W = S.rigidbody_world; W.substeps_per_frame, W.solver_iterations = 14, 24
        W.collection = bpy.data.collections.new("Bryly"); W.point_cache.frame_start, W.point_cache.frame_end = 0, klatek
        return S, W

    def bierna(W, p, pol, kx=0., odb=.45, tar=.6):  # klocek: środek i połowy boków w układzie gry, obrót wokół x
        bpy.ops.mesh.primitive_cube_add(size=2, location=Q @ np.array(p, float)); o = bpy.context.object
        o.scale = (pol[0], pol[2], pol[1]); o.rotation_euler = (kx, 0, 0); W.collection.objects.link(o)
        b = o.rigid_body; b.type, b.collision_shape, b.restitution, b.friction = "PASSIVE", "BOX", odb, tar
        b.use_margin, b.collision_margin = True, 0.0
        b.collision_collections = [True] * 20

    def czynna(S, W, nazwa, pkt, p, v, R0, om, masa=1., odb=.45, tar=.5, warstwa=0):  # pkt: chmura punktów w układzie gry → otoczka wypukła
        bm = bmesh.new()
        for q in pkt: bm.verts.new(Q @ np.array(q, float))
        bmesh.ops.convex_hull(bm, input=bm.verts)
        for x in [x for x in bm.verts if not x.link_faces]: bm.verts.remove(x)
        me = bpy.data.meshes.new(nazwa); bm.to_mesh(me); bm.free()
        o = bpy.data.objects.new(nazwa, me); S.collection.objects.link(o); W.collection.objects.link(o)
        o.rotation_mode = "QUATERNION"
        b = o.rigid_body; b.type, b.collision_shape, b.mass, b.restitution, b.friction = "ACTIVE", "CONVEX_HULL", masa, odb, tar
        b.use_margin, b.collision_margin, b.angular_damping, b.linear_damping = True, 0.0, .12, .03
        b.collision_collections = [q == warstwa for q in range(20)]
        w = Vector(om)
        for f in range(F0 + 1):  # rozpęd: prowadzona dokładnie tak, żeby po puszczeniu miała żądaną prędkość
            t = (f - F0) / FPS
            R = (Matrix.Rotation(w.length * t, 3, w.normalized()) if w.length > 0 else Matrix.Identity(3)) @ Matrix(R0.tolist())
            o.location = Q @ (np.array(p) + np.array(v) * t + (0, -.5 * GRAWITACJA * t * t, 0))
            o.rotation_quaternion = Matrix((Q @ np.array(R) @ Q.T).tolist()).to_quaternion()
            o.keyframe_insert("location", frame=f); o.keyframe_insert("rotation_quaternion", frame=f)
        b.kinematic = True; b.keyframe_insert("kinematic", frame=0); b.keyframe_insert("kinematic", frame=F0 - 1)
        b.kinematic = False; b.keyframe_insert("kinematic", frame=F0)
        return o

    def przebieg(S, ob, probek):
        P, K = np.zeros((probek, len(ob), 3)), np.zeros((probek, len(ob), 3, 3))
        for f in range(S.frame_end + 1):
            S.frame_set(f); dg = bpy.context.evaluated_depsgraph_get()
            n = (f - F0) / KROK
            if n < 0 or n != int(n) or n >= probek: continue
            for i, o in enumerate(ob):
                M = np.array(o.evaluated_get(dg).matrix_world)
                P[int(n), i] = Q.T @ M[:3, 3]; K[int(n), i] = Q.T @ M[:3, :3] @ Q
        return P, K
    wy = {}
    # ---- monety
    S, W = scena(F0 + KROK * PROBEK_M + 2)
    bierna(W, (0, -6, 0), (80, 6, 80))
    for x in (-8, 8): bierna(W, (x, 3.7, 0), (.24, 3.7, .24))
    bierna(W, (0, 7.4, 0), (8.2, .24, .24))
    bierna(W, (0, 3.6, -3.0), (8, 4.2, .2), kx=math.atan2(2.1, 7.4) * -1)
    bierna(W, (-4.7, 2.6, 12), (2.0, 2.6, 1.1))  # kotek
    ob, st = [], start_monet()
    for i, (gr, wlk, p, v, kat, om) in enumerate(st):
        n = 14; pkt = [(.55 * wlk * math.cos(math.tau * k / n), .55 * wlk * math.sin(math.tau * k / n), z * .1 * wlk) for k in range(n) for z in (-1, 1)]
        from mathutils import Euler
        R0 = np.array(Euler(kat).to_matrix())
        if gr == "B": p = (p[0] + 40, p[1], p[2])  # posąg liczy się osobno, z dala od bramki: gra dodaje jego prawdziwe miejsce
        ob.append(czynna(S, W, "m%d" % i, pkt, p, v, R0, om, tar=.45, odb=.5))
    P, K = przebieg(S, ob, PROBEK_M)
    for i, q in enumerate(st):
        if q[0] == "B": P[:, i, 0] -= 40
    wy.update(mp=P, mk=K)
    print("MONETY najniżej %.2f, najdalej %.1f, spoczynek (prędkość na końcu) %.2f" % (P[..., 1].min(), np.abs(P).max(), np.linalg.norm(P[-1] - P[-2], axis=1).max()), flush=True)
    # ---- skorupy
    bryly = json.load(open(os.path.join(TU, "bryly.json")))["skorupy"]
    S, W = scena(F0 + KROK * PROBEK_S + 2)
    bierna(W, (0, -6, 0), (60, 6, 60), odb=.32, tar=.75)
    bierna(W, (0, 8, -6.6), (30, 9, 5))      # obrona: skorupy nie wpadają w nią
    bierna(W, (-7.0, 2.6, 4.0), (1.9, 2.6, 1.4))  # kotek
    ob = []  # sąsiednie skorupy zachodzą na siebie otoczkami i fizyka rozrzucała je po całym boisku, dlatego zderzają się tylko z ziemią, obroną i kotkiem
    for nr, (b, (p, v, om)) in enumerate(zip(bryly, start_skorup(bryly))):
        c = np.array(b["pola"], float) + .5
        rogi = (c[:, None, :] + np.array([(x, y, z) for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)])).reshape(-1, 3) * .1
        rogi = np.unique(np.round(rogi, 3), axis=0) - b["staw"]
        ob.append(czynna(S, W, b["n"], rogi * SKALA_S * .94, p, v, np.eye(3), om, masa=len(c) / 60, odb=.32, tar=.7, warstwa=nr % 19 + 1))
    P, K = przebieg(S, ob, PROBEK_S)
    print("SKORUPY (każda: najniżej, najdalej)", [(b["n"], round(float(P[:, i, 1].min()), 2), round(float(np.abs(P[:, i]).max()), 1)) for i, b in enumerate(bryly) if P[:, i, 1].min() < 0 or np.abs(P[:, i]).max() > 14])
    wy.update(sp=P, sk=K)
    print("SKORUPY najniżej %.2f, najdalej %.1f, prędkość na końcu %.2f" % (P[..., 1].min(), np.abs(P).max(), np.linalg.norm(P[-1] - P[-2], axis=1).max()), flush=True)
    np.savez_compressed(NPZ, **wy)


# ------------------------------------------------------------------ ZAPIS DO GRY
ALF = [chr(c) for c in range(35, 127) if c != 92]


def dwa(x):
    n = int(round(min(1, max(0, float(x))) * 8280)); return ALF[n // 91] + ALF[n % 91]


def jeden(x): return ALF[int(round(min(1, max(0, float(x))) * 90))]


def kwat(R):  # → (x, y, z, w)
    t = np.trace(R)
    if t > 0:
        s = 2 * math.sqrt(t + 1); return np.array([(R[2, 1] - R[1, 2]) / s, (R[0, 2] - R[2, 0]) / s, (R[1, 0] - R[0, 1]) / s, s / 4])
    i = int(np.argmax(np.diag(R))); j, k = (i + 1) % 3, (i + 2) % 3
    s = 2 * math.sqrt(max(1e-9, 1 + R[i, i] - R[j, j] - R[k, k])); q = np.empty(4)
    q[i], q[j], q[k], q[3] = s / 4, (R[j, i] + R[i, j]) / s, (R[k, i] + R[i, k]) / s, (R[k, j] - R[j, k]) / s
    return q


def tory(P, K, lo, zak):  # [próbka][bryła] → po jednym napisie na bryłę
    w = []
    for i in range(P.shape[1]):
        s, q0 = "", None
        for n in range(P.shape[0]):
            q = kwat(K[n, i])
            if q0 is not None and q @ q0 < 0: q = -q
            q0 = q; s += "".join(dwa(c) for c in (P[n, i] - lo) / zak) + "".join(jeden((c + 1) / 2) for c in q)
        w.append(s)
    return w


def spakuj():
    d = np.load(NPZ); st = start_monet()
    w = ["-- Ruch policzony w Blenderze (fizyka brył), wpisany przez swiat/midas/ruch/ruch.py. Nie poprawiaj ręcznie.",
         "-- tory: próbka to 10 znaków (miejsce 3 × 2 w zakresie LO … LO + ZAK, kwaternion x y z w 4 × 1), co KROK sekundy. Układy i grupy: opis w generatorze.", "local V = Vector3.new", "return {", "\tKROK = %d / %d," % (KROK, FPS)]
    for n, p, k in (("MONETY", "mp", "mk"), ("SKORUPY", "sp", "sk")):
        P = np.clip(d[p], -40, 60); lo, hi = P.min((0, 1)), P.max((0, 1))
        w.append("\t%s = {" % n)
        w.append("\t\tLO = V(%s), ZAK = V(%s), PROBEK = %d," % (", ".join("%.3f" % x for x in lo), ", ".join("%.3f" % x for x in hi - lo), len(P)))
        if n == "MONETY":
            w.append('\t\tgrupy = "%s",' % "".join(q[0] for q in st)); w.append("\t\twielkosc = { %s }," % ", ".join("%.2f" % q[1] for q in st))
        w.append("\t\ttory = {"); w += ['\t\t\t"%s",' % s for s in tory(P, d[k], lo, hi - lo)]; w += ["\t\t},", "\t},"]
    tx = "\n".join(w + ["}"]) + "\n"
    open(CEL, "w", encoding="utf-8", newline="\n").write(tx); print("DaneRuchu.luau: %d znaków" % len(tx))


def main():
    import subprocess, time
    if "--spakuj" not in sys.argv:
        BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"); KTO = os.environ.get("C11_KTO", "MIDAS")
        zamek = lambda co: subprocess.run([sys.executable, "-B", os.path.join(KOR, "narzedzia", "zamek.py"), co, "blender", KTO], capture_output=True).returncode == 0
        for _ in range(20):
            if zamek("wez"): break
            print("Blender zajęty, czekam", flush=True)
        else: sys.exit("Blender cały czas zajęty")
        try:
            r = subprocess.run([BL, "-b", "-t", "4", "--factory-startup", "-P", os.path.abspath(__file__)], stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=300, creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
        finally: zamek("oddaj")
        print("\n".join(l for l in (r.stdout + r.stderr).splitlines() if l.startswith(("MONETY", "SKORUPY")) or "Error" in l or "File" in l))
    spakuj()


if __name__ == "__main__":
    try:
        import bpy  # noqa: F401
    except ImportError:
        main()
    else:
        blender()
