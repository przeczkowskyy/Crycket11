# -*- coding: utf-8 -*-
"""Ruch kuli w Blenderze: trzy uderzenia serca łamią złote obręcze (odłamki: fizyka Blendera), potem kula otwiera się jak kwiat (klucze płatków w Blenderze).
Wczytuje to scena.py w trybie „ruch”. Czas: klatki 60/s od początku klipu. Do gry (--zapiecz) idzie to, co naprawdę stoi w scenie, a nie obliczenia:
odlamki: [obręcz][próbka][segment] miejsce i obrót względem środka kuli, od chwili pęknięcia; platki, liscie: kąty od chwili otwarcia; próbki 30/s."""
import math, os
import numpy as np
import uklad as U
FPS = 60
SERCE = (24, 57, 87)      # klatki uderzeń: przy każdym pęka jedna obręcz
KWIAT = 126               # klatka otwarcia
KONIEC = 210
PROBKI_O, PROBKI_K = 46, 40  # ile próbek (30/s) odłamków i płatków
PRZECHYLY = ((14, 0, 0), (46, 34, 0), (48, -48, 0))  # obręcze: jak CFrame.Angles, w stopniach
OBROT = (55, -70, 62)     # stopnie na sekundę wokół własnej osi
R_OB = 2.42
WYRZUT = (7.4, 8.2, 9.4)  # studa na sekundę, z jaką odłamki ruszają na boki


def zrob(m, a):
    bpy, S = m.bpy, m.S
    from mathutils import Matrix
    klatki = [int(x) for x in a[0].split(",") if x]
    S.frame_start, S.frame_end = 0, KONIEC
    m.sala("spokoj", 0); m.swiatlo("spokoj"); m.obraz(); m.kamera(*U.KADRY["kula"])
    p, p0 = np.array(U.WISI, float), np.array(U.KULA, float); Q = m.Q  # p: obręcze pękają, gdy kula wisi; p0: kwiat otwiera się na postumencie
    # ---- świat zderzeń: posadzka, podium, postument, kula
    bpy.ops.rigidbody.world_add(); W = S.rigidbody_world; W.substeps_per_frame, W.solver_iterations = 12, 20
    W.collection = bpy.data.collections.new("Bryly"); W.point_cache.frame_start, W.point_cache.frame_end = 0, KONIEC
    S.gravity = (0, 0, -34)

    def bierne(ks, poz, wym):
        if ks == "SPHERE":
            bpy.ops.mesh.primitive_uv_sphere_add(radius=wym, location=Q @ np.array(poz, float), segments=16, ring_count=10)
        else:
            bpy.ops.mesh.primitive_cube_add(size=1, location=Q @ np.array(poz, float)); bpy.context.object.scale = (wym[0], wym[2], wym[1])
        o = bpy.context.object; o.hide_render = True; W.collection.objects.link(o); o.rigid_body.type = "PASSIVE"; o.rigid_body.collision_shape = ks
        o.rigid_body.restitution, o.rigid_body.friction = .55, .5
        return o
    bierne("BOX", (0, -1, 0), (60, 2, 60))
    for i in range(4):
        s, f = 9 - i, -2 - i; bierne("BOX", (0, .25 + .5 * i, (f - 14) / 2), (2 * s, .5, f + 14))
    bierne("BOX", (0, 1, 2.5), (3.6, 2, 3.6)); bierne("SPHERE", p, 1.62)
    # ---- obręcze: do pęknięcia prowadzone, potem wolne; tuż przed ściskają się i ruszają na boki, a fizyka przejmuje tę prędkość
    los = np.random.default_rng(11); OBR = []
    for h, (prz, om, fk, v) in enumerate(zip(PRZECHYLY, OBROT, SERCE, WYRZUT)):
        P = Q.T @ np.array(m.obrot(prz)) @ Q; rz = []
        for i in range(8):
            o = m.postaw("obrecz", p, nazwa="ob%d_%d" % (h, i)); W.collection.objects.link(o)
            b = o.rigid_body; b.type, b.collision_shape, b.mass, b.restitution, b.friction, b.angular_damping, b.linear_damping = "ACTIVE", "BOX", 1, .5, .4, .1, .02
            dv, kr = v * los.uniform(.8, 1.2), los.uniform(-1, 1, 3)
            for f in range(0, fk + 5):
                t = (f - fk) / FPS; kat = math.radians(45 * i + om * f / FPS)
                sc = -.10 * max(0, 1 - abs(f - fk + 3) / 3) if f < fk else 0
                r = R_OB + sc + max(0, t) * dv
                Y = np.array([[math.cos(kat), 0, math.sin(kat)], [0, 1, 0], [-math.sin(kat), 0, math.cos(kat)]]); M = P @ Y
                x = p + M @ np.array([0, 0, r]) + np.array([0, max(0, t) * (3.0 + 2.2 * los.random() * 0), 0])
                w = max(0, t) * 9 * kr; cx, cy, cz = w
                D = np.array([[1, -cz, cy], [cz, 1, -cx], [-cy, cx, 1]]); u, _, vt = np.linalg.svd(D); M = M @ (u @ vt)
                o.location = Q @ x; o.rotation_quaternion = Matrix((Q @ M @ Q.T).tolist()).to_quaternion()
                o.keyframe_insert("location", frame=f); o.keyframe_insert("rotation_quaternion", frame=f)
            b.kinematic = True; b.keyframe_insert("kinematic", frame=0); b.keyframe_insert("kinematic", frame=fk + 3)
            b.kinematic = False; b.keyframe_insert("kinematic", frame=fk + 4)
            rz.append(o)
        OBR.append(rz)
    # ---- kwiat: jeden kąt na płatek; klucze Blendera, ściśnięcie, strzał, odbicie od podłoża i cisza
    kosci = {}
    for i in range(6):
        spoz = (0, 2, 4, 5, 3, 1)[i]  # przedni płatek ze skoblem pierwszy, tylny ostatni
        for rodz, kl in (("platek", ((0, 0), (5, -3), (17, 106), (24, 90), (30, 101), (36, 96), (44, 98), (74, 98))), ("lisc", ((0, 0), (8, -2), (24, 74), (33, 56), (42, 64), (52, 61), (74, 62)))):
            e = bpy.data.objects.new("%s_kat%d" % (rodz, i), None); S.collection.objects.link(e); kosci[rodz, i] = e
            for f, k in kl:
                e.location.x = k; e.keyframe_insert("location", index=0, frame=KWIAT + f + (spoz if f else 0))
    CZ = {}
    for i in range(6):
        CZ["platek", i] = m.postaw("platek%d" % i, p); CZ["lisc", i] = m.postaw("lisc", p, nazwa="lisc%d" % i)
    lap, kor = m.postaw("lapka", p), m.postaw("korona", p + (0, 1.62, 0))

    def uloz(f):
        q = min(1, max(0, (f - KWIAT + 18) / 15)); p = np.array(U.WISI) + (p0 - U.WISI) * q * q  # w ciszy opada w złote łapy
        for i in range(6):
            k = kosci["platek", i].location.x; M = m.os_platka(i, k); s = 1 - .05 * max(0, 1 - abs(f - KWIAT - 4) / 6)
            o = CZ["platek", i]; o.location = Q @ (p + M[:3, 3] * s); o.rotation_quaternion = m.obrot(M[:3, :3]).to_quaternion(); o.scale = (s, s, s)
            if i == 0: lap.location = Q @ (p + s * (M[:3, 3] + M[:3, :3] @ np.array([0, 0, 14 * .155]))); lap.rotation_quaternion = o.rotation_quaternion; lap.scale = o.scale
            M = m.os_platka(i + .5, kosci["lisc", i].location.x, 1.5); g = math.radians(60 * i + 30); Y = np.array([[math.cos(g), 0, math.sin(g)], [0, 1, 0], [-math.sin(g), 0, math.cos(g)]])
            o = CZ["lisc", i]; o.location = Q @ (p + M[:3, 3]); o.rotation_quaternion = m.obrot(M[:3, :3] @ Y).to_quaternion(); w = .92 * s; o.scale = (w, w, w)
        x = max(0, f - 100) / FPS; kor.location = Q @ (np.array(U.WISI) + (0, 1.62 + .75 * (1 - math.exp(-5 * x)), 0)); kor.rotation_quaternion = m.obrot((0, 0 if f < 100 else 200 * x, 0)).to_quaternion()
    # ---- odtwarzanie klatka po klatce (fizyka liczy się po kolei) i zapis
    stan = np.zeros((KONIEC + 1, 3, 8, 4, 4)); katy = np.zeros((KONIEC + 1, 2, 6))
    for f in range(KONIEC + 1):
        S.frame_set(f); uloz(f); dg = bpy.context.evaluated_depsgraph_get()
        for h in range(3):
            for i in range(8): stan[f, h, i] = np.array(OBR[h][i].evaluated_get(dg).matrix_world)
        katy[f] = [[kosci[r, i].evaluated_get(dg).location.x for i in range(6)] for r in ("platek", "lisc")]
        if f in klatki:
            bpy.context.view_layer.update(); S.render.filepath = os.path.join(m.WY, "%04d.png" % f); bpy.ops.render.render(write_still=True)
    if "--zapiecz" in a:
        QT = Q.T; M = np.zeros((3, PROBKI_O, 8, 3, 4))
        for h, fk in enumerate(SERCE):
            for n in range(PROBKI_O):
                f = min(KONIEC, fk + 2 * n)
                for i in range(8):
                    x = stan[f, h, i]; M[h, n, i, :, :3] = QT @ x[:3, :3] @ Q; M[h, n, i, :, 3] = QT @ x[:3, 3] - p
        K = np.array([katy[min(KONIEC, KWIAT + 2 * n)] for n in range(PROBKI_K)])
        np.savez_compressed(a[a.index("--zapiecz") + 1], odlamki=M, platki=K[:, 0], liscie=K[:, 1])
        print("skrajne", [[round(float(np.abs(M[h, :, i, [0, 2], 3]).max()), 1) for i in range(8)] for h in range(3)])
        print("ZAPIECZONE", M.shape, K.shape, "odłamki najdalej %.1f, najniżej %.2f" % (np.abs(M[..., 3]).max(), M[..., 1, 3].min()), flush=True)
