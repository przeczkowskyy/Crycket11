# -*- coding: utf-8 -*-
"""Wspólne dla obsady odcinka 2 (klocki.py z ../../obsada i kilka dodatków): gładkie krążki oczu, kulki, włóczka, paski galaktyki, zapis do odc2/obsada.
Generatory: pajeczyca.py (także rekawica), tata.py (także korona), rzeczy.py (kokon, koperta), swetry.py; wszystkie naraz: python -B swiat/film_anime/odc2/obsada/zrob.py [id …]
Podgląd: ODC=2 PYTHONUTF8=1 python -B swiat/film_anime/obsada/obejrzyj.py <wynik.jpg> pajeczyca:smiech … (opis w tamtym pliku)"""
import os, sys
TU2 = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(TU2)), "obsada"))
from klocki import *  # noqa: E402,F401,F403
import math  # noqa: E402

# paski galaktyki: te same barwy co kula „galaktyka” z gry (róż, fiolet, błękit, biała nitka)
GAL_ROZ, GAL_ROZ_J, GAL_FIOLET, GAL_FIOLET_C, GAL_BLEKIT, GAL_NITKA = "FF5CCE", "FFB0EE", "B468FF", "7434D6", "588EFF", "FFF6FF"
PASKI = ((1.7, GAL_ROZ), (.45, GAL_NITKA), (1.7, GAL_FIOLET), (1.7, GAL_FIOLET_C), (.45, GAL_NITKA), (1.7, GAL_BLEKIT))  # od dołu: szerokość w kostkach, barwa


def paski(y0=0.0, skala=1.0, lista=PASKI):
    """→ funkcja(x, y, z) → barwa pasków powtarzanych w górę od y0"""
    suma = sum(s for s, _ in lista) * skala

    def f(x, y, z):
        q = (y - y0) % suma
        for s, b in lista:
            q -= s * skala
            if q < 0:
                return b
        return lista[-1][1]
    return f


def krazek(m, k, barwa, x, y, z, rx, ry, n=24, wyk=2.0, kat=0):
    """gładka elipsa przed twarzą w płaszczyźnie z = const; wyk > 2 bardziej kanciasta, kat w stopniach (patrząc od przodu)"""
    pkt, c0, s0 = [], math.cos(math.radians(kat)), math.sin(math.radians(kat))
    for i in range(n):
        c, s = math.cos(2 * math.pi * (i + .5) / n), math.sin(2 * math.pi * (i + .5) / n)
        u, v = rx * math.copysign(abs(c) ** (2 / wyk), c), ry * math.copysign(abs(s) ** (2 / wyk), s)
        pkt.append((x - u * c0 + v * s0, y + u * s0 + v * c0, z))
    m.wielokat(k, pkt, barwa, (0, 0, -1))
    return m


def sciana_w(m, na, x, y):
    """przednia ściana warstwy `na` (bryła ze sciete) w punkcie (x, y) → (funkcja z(x, y), normalna)"""
    for P, n in m.fas[na]:
        w = np.cross(P[1] - P[0], P[2] - P[0])
        if np.linalg.norm(w) < 1e-9:
            w = np.cross(P[2] - P[0], P[3] - P[0])
        w = w / (np.linalg.norm(w) * (1 if w @ np.array(n, float) > 0 else -1))
        if w[2] > -.2:
            continue
        zn, wew = 0, True
        for a, b in zip(P, np.roll(P, -1, 0)):
            q = (b[0] - a[0]) * (y - a[1]) - (b[1] - a[1]) * (x - a[0])
            if abs(q) > 1e-6:
                wew &= zn in (0, 1 if q > 0 else -1); zn = 1 if q > 0 else -1
        if wew:
            return (lambda u, v, P=P, w=w: P[0, 2] - ((u - P[0, 0]) * w[0] + (v - P[0, 1]) * w[1]) / w[2]), w
    raise ValueError("nie ma ściany w (%.1f, %.1f)" % (x, y))


def krazek_na(m, k, na, barwa, x, y, rx, ry, odsun, n=20, dx=0, dy=0, wyk=2.0, os_=None):
    """gładka elipsa leżąca na ścianie bryły `na` wokół punktu (x + dx, y + dy); płaszczyzna ze środka `os_` (domyślnie (x, y)), więc warstwy jednego oka są równoległe"""
    f, w = sciana_w(m, na, *(os_ or (x, y)))
    pkt = []
    for i in range(n):
        c, s = math.cos(2 * math.pi * (i + .5) / n), math.sin(2 * math.pi * (i + .5) / n)
        u, v = x + dx + rx * math.copysign(abs(c) ** (2 / wyk), c), y + dy + ry * math.copysign(abs(s) ** (2 / wyk), s)
        pkt.append(np.array([u, v, f(u, v)]) + w * odsun)
    m.wielokat(k, pkt, barwa, w)
    return m


def naklej_tyl(m, k, p, na, odsun=.1, dx=0.0):
    """jak m.naklej(…, na=…), tylko od tyłu (+Z); x płótna rośnie w stronę +X, dx: środek obrazka"""
    for P, n in list(m.fas[na]):
        w = np.cross(P[1] - P[0], P[2] - P[0])
        if np.linalg.norm(w) < 1e-9:
            continue
        w = w / (np.linalg.norm(w) * (1 if w @ np.array(n, float) > 0 else -1))
        if w[2] < .2:
            continue
        for x0, x1, y0, y1, b in p.prostokaty():
            q = przytnij([(x0 + dx, y0), (x1 + dx, y0), (x1 + dx, y1), (x0 + dx, y1)], P[:, :2])
            if q:
                m.wielokat(k, [(x, y, P[0, 2] - ((x - P[0, 0]) * w[0] + (y - P[0, 1]) * w[1]) / w[2] + odsun) for x, y in q], b, w)
    return m


def kulka(m, k, barwa, s, r, boki=10, pas=5, splaszcz=1.0):
    """kulka z płaskich ścianek; r w kostkach, splaszcz: wysokość względem szerokości"""
    x, y, z = s
    m.obrotowa(k, barwa, [(y - splaszcz * r * math.cos(math.pi * (i + .0) / (pas + 1)), max(.02, r * math.sin(math.pi * i / (pas + 1)))) for i in range(pas + 2)], boki=boki, x=x, z=z)
    return m


def nitka(m, k, barwa, pkt, r, boki=6, zamknij=False, gora=None):
    """gruba nitka włóczki po łamanej"""
    return m.rura(k, barwa, pkt, r, boki=boki, obrot=30, zamknij=zamknij, gora=gora)


def krzywa(pkt, ile):
    """gładka krzywa przez punkty (Catmull–Rom) → ile + 1 punktów"""
    P = [np.array(p, float) for p in pkt]
    P = [2 * P[0] - P[1]] + P + [2 * P[-1] - P[-2]]
    w = []
    for i in range(ile + 1):
        t = i / ile * (len(P) - 3)
        j = min(int(t), len(P) - 4)
        t -= j
        a, b, c, d = P[j:j + 4]
        w.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return w


def zapisz2(m, id_, **k):
    return m.zapisz(id_, plik=os.path.join(TU2, id_ + ".luau"), skad="swiat/film_anime/odc2/obsada", **k)


SERCE = (".XX.XX.", "XXXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X...")  # serduszko z oczek: znak robótek Lady Eight


PASKI_S = ((2.0, GAL_ROZ), (2.0, GAL_FIOLET), (2.0, GAL_FIOLET_C), (2.0, GAL_BLEKIT))  # paski swetra; białe zygzaki leżą na styku pierwszego z drugim i trzeciego z czwartym


def obwod(bryla, y, gr):
    """przekrój bryły ze sciete na wysokości y, powiększony o gr → osiem rogów (x, y, z)"""
    (_, rx, rz, c, x0, z0), = Aktor.na_bryle(bryla, [(y, gr)])
    return [np.array([x0 + x, y, z0 + z]) for x, z in ((-rx + c, -rz), (-rx, -rz + c), (-rx, rz - c), (-rx + c, rz), (rx - c, rz), (rx, rz - c), (rx, -rz + c), (rx - c, -rz))]


def zygzak(m, k, barwa, bryla, y, gr, zab, amp, h):
    """nitka zygzakiem wokół bryły na wysokości y: zab: długość ząbka, amp: wychylenie, h: grubość"""
    o = obwod(bryla, y, gr)
    for i in range(8):
        n = 2 * max(1, round(np.linalg.norm(o[i] - o[i - 1]) / zab / 2 * (1 if i % 4 else 1)))
        pkt = []
        for q in range(n + 1):
            f, yy = q / n, y + amp * (1 if q % 2 else -1)
            for d in (-h / 2, h / 2):
                w = obwod(bryla, yy + d, gr)
                pkt.append(w[i - 1] * (1 - f) + w[i] * f)
        nor = np.cross(pkt[2 * n] - pkt[0], pkt[1] - pkt[0]); nor = nor / np.linalg.norm(nor)
        if nor @ (o[i] + o[i - 1] - 2 * np.mean(o, 0)) < 0:
            nor = -nor
        for q in range(n):
            m.wielokat(k, [v + nor * (.06 + .16 * h) for v in (pkt[2 * q], pkt[2 * q + 2], pkt[2 * q + 3], pkt[2 * q + 1])], barwa, nor)


def prazki(b1, b2, r, os_=(0, 0), gr=.8):
    """pionowe prążki ściągacza"""
    ile = max(8, 2 * round(math.pi * r / gr / 2))
    return lambda x, y, z: b1 if (math.atan2(x - os_[0], -(z - os_[1])) / (2 * math.pi) * ile) % 1 < .5 else b2


def sweter(m, k, bryla, y0, y1, gr=.6, skala=1.0, serce=None, px=.25, sciagacz=1.5, sk_serca=1.0):
    """korpus albo rękaw swetra w warstwie k, na bryle o przekrojach `bryla` (jak w sciete): od dołu ściągacz, wyżej paski, górny brzeg y1 wchodzi pod powierzchnię. serce: (x, y) serduszka na piersi"""
    B = sorted(bryla)
    s = sciagacz * skala
    os_ = tuple(np.mean([(tuple(q) + (0, 0))[i] for q in B]) for i in (4, 5))
    r = max(q[1] + q[2] for q in B) / 2 + gr
    m.sciete(k, prazki(GAL_FIOLET_C, "9050EA", r, os_, .9 * skala), m.na_bryle(B, [(y0, -.05), (y0 + gr * .8, gr + .2), (y0 + s - .15, gr + .2), (y0 + s, gr)]), px=px, wieka="")
    m.sciete(k, paski(y0 + s, skala, PASKI_S), m.na_bryle(B, [(y0 + s, gr), *[(q[0], gr) for q in B if y0 + s + .4 < q[0] < y1 - .4], (y1, gr), (y1 + gr, -.05)]), px=px, wieka="")
    y, i = y0 + s + 2 * skala, 0
    while y < y1 - .5 * skala:
        zygzak(m, k, GAL_NITKA, B, y, gr, 1.05 * skala, .38 * skala, .5 * skala)
        y += 4 * skala
    if serce:
        w = .62 * skala * sk_serca
        p = Plotno(w, -4.5 * w, 4.5 * w, 0, 8 * w)
        a = np.zeros((p.w, p.n), bool)
        for j, rz in enumerate(SERCE):
            for i, c in enumerate(rz):
                a[j + 1, i + 1] = c == "X"
        p.maluj(GAL_NITKA, a)
        p.y1 += serce[1] - 4 * w
        p.x0 -= serce[0]
        m.warstwa(k + "@serce") if k + "@serce" not in m.w else None
        m.naklej(k + "@serce", p, 0, na=k, odsun=.1)
    return m


def golf(m, k, bryla, y0, y1, gr=1.0, skala=1.0):
    """golf swetra: gruby prążkowany wałek wokół szyi"""
    r = max(q[1] + q[2] for q in bryla) / 2
    d = (y1 - y0) * .28
    return m.sciete(k, prazki(GAL_ROZ, "F23FB6", r, gr=.9 * skala), m.na_bryle(bryla, [(y0, .1), (y0 + d, gr), (y1 - d, gr), (y1, .1)]), px=.25)
