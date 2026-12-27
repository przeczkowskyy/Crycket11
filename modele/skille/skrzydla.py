# -*- coding: utf-8 -*-
"""Butterfly Effect (胡蝶乱舞) z kostek: olbrzymi motyl, którego rozłożone skrzydła są pyskiem kota, i mały rój. Kształt i barwy skrzydeł bierze z banera (swiat/baner_motyl/baner.py), więc baner, gra i film to ten sam motyl.
python -B modele/skille/skrzydla.py        → zrodla/pojedynek/Ataki/skrzydla/DaneSkrzydel.luau (olbrzym) i DaneRoju.luau (małe motyle)
python -B modele/skille/skrzydla.py film   → swiat/film_anime/odc2/obsada/olbrzym.luau i motylek.luau (drobniejsza kostka, na wielkie zbliżenia)
python -B modele/skille/skrzydla.py obejrzyj <plik.png>   → obrazek z przodu bez Studio
Olbrzym: skrzydła stoją w płaszczyźnie XY, zero w środku (tam jest piłka, czyli nos), przód −Z, wzór z obu stron taki sam. Kości skrzydeł mają staw przy tułowiu i machają obrotem wokół osi Y.
  PrzodL/P, TylL/P: skrzydła (świecą); SkrajL/P (na przednim) i Skraj2L/P (na tylnym): świecący miętowy brzeg z kropkami; OkoL/P świeci, ZrenicaL/P osobno (można zwęzić albo przesunąć); PolL/P: oko przymknięte, ZamL/P: zamknięte
  (widać tylko jedno z trzech: Oko + Zrenica, Pol albo Zam); Tulow, Odwlok, Glowa, CzulekL/P, Slonce: złoty wybuch za piłką (świeci).
Rój: jedna część to cały motylek w kształcie V: punkt skrzydła leży w (x, |x|, z), leci w −Z. Rozmiar części razy (cos a, sin a, 1) daje prawdziwe machnięcie: a = 5° skrzydła płasko, a = 85° złożone do góry."""
import math, os, re, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [os.path.dirname(TU), os.path.join(KOR, "swiat", "baner_motyl")]
import baner as B  # noqa: E402
from woksele import Woksele, _hex, _rgb  # noqa: E402

CEL = os.path.join(KOR, "zrodla", "pojedynek", "Ataki", "skrzydla")
FILM = os.path.join(KOR, "swiat", "film_anime", "odc2", "obsada")
T0 = 289 / 52
ZLOTE = [(0, "FFFFF0"), (.16, "FFF6A0"), (.36, "FFDF3E"), (.60, "FFB41E"), (.82, "FF8A14"), (1, "E85A10")]
STALE = {B.BRZEG: "0A2A2C", B.KROPKA: "EFFFE4", B.OBWODKA: "FFD23F", B.ZYLA: "0A5A50", B.CZERN: "140C20", B.ZLOTO: "FFE27A", B.BLIK: "FFFFFF", B.WAS: "F4FFE0", B.LINIA: "2BEBAC"}


def pole(t, stopnie):
    return _hex(tuple(255 * B.rampa(np.array(float(t)), stopnie)))


def wzor(kol, gora, dol, bok, oko=True):
    """jedno prawe skrzydło na kratkach: kol kolumn od osi, gora i dol wierszy; bok: kratka w płytkach banera → {(x, y): (klasa, ton, czy przednie skrzydło)}"""
    stare = B.T, B.KOL, B.RZ, B.CY
    B.T, B.KOL, B.RZ = T0 * bok, kol, gora + dol
    B.CY = dol * B.T
    n = 12
    try:
        w = {}
        X, Y, r, kl, ton = B.skrzydlo(n / B.T, oko)
        k = B.kontur(B.PRZOD)
        q = np.stack([k[:, 0], gora * B.T - k[:, 1]], 1) * n / B.T
        m = np.zeros(kl.shape, np.uint8)
        B.cv2.fillPoly(m, [np.round(q * 16).astype(np.int32)], 1, 8, 4)
        for i in range(gora + dol):
            for j in range(kol):
                wy = np.s_[i * n:i * n + n, j * n:j * n + n]
                c = kl[wy]
                if (c > 0).mean() < .45:
                    continue
                ile = {a: (c == a).sum() * B.WAGI[a] for a in B.WAGI}
                a = max(ile, key=ile.get)
                t = float(ton[wy][c == a].mean()) if a in (B.POLE, B.TECZ) else 0.
                w[j, gora - 1 - i] = (a, t, m[wy][c > 0].mean() > .5)  # liczy się tylko zamalowana część kratki, inaczej górny brzeg przedniego skrzydła trafiał do tylnego
    finally:
        B.T, B.KOL, B.RZ, B.CY = stare
    return w


def migdal(x, y, bok):  # miejsce kratki w oku: (wzdłuż −1…1, w poprzek w płytkach), oś oka jak w banerze
    A_, B_ = np.array((44., 15.)), np.array((178., 82.))
    C, L = (A_ + B_) / 2, np.hypot(*(B_ - A_)) / 2
    e = (B_ - A_) / (2 * L)
    p = np.array(((x + .5) * T0 * bok, (y + .5) * T0 * bok)) - C
    return float(p @ e / L), float((-p[0] * e[1] + p[1] * e[0]) / T0)


# ================================================================ OLBRZYM
def olbrzym(m, kosc, kol, gora, dol, bok, tony, gr=1, swieci=True, stopnie=B.ZIELONE):
    """m: Woksele albo Aktor; kosc(nazwa, rodzic, (x, y, z) w kostkach, neon); gr: połowa grubości skrzydła w kostkach"""
    z_okiem, bez = wzor(kol, gora, dol, bok), wzor(kol, gora, dol, bok, False)
    k = 1 / bok  # płytka banera w kostkach
    kosc("Tulow", "", (0, 0, 0))
    for s, w in ((1, "P"), (-1, "L")):
        kosc("Przod" + w, "Tulow", (s * 1.2 * k, 2 * k, 0), swieci)  # całe skrzydła świecą: w nocnej scenie bez tego były brudnozielone, a mają być jak na banerze
        kosc("Tyl" + w, "Tulow", (s * 1.2 * k, -2 * k, 0), swieci)
        kosc("Skraj" + w, "Przod" + w, (s * 1.2 * k, 2 * k, 0), swieci)
        kosc("Skraj2" + w, "Tyl" + w, (s * 1.2 * k, -2 * k, 0), swieci)
        kosc("Oko" + w, "Przod" + w, (s * 20 * k, 8.7 * k, 0), swieci)
        kosc("Zrenica" + w, "Oko" + w, (s * 20 * k, 8.7 * k, 0))
        kosc("Pol" + w, "Przod" + w, (s * 20 * k, 8.7 * k, 0), swieci)
        kosc("Zam" + w, "Przod" + w, (s * 20 * k, 8.7 * k, 0), swieci)

    def na(kosc_, x, y, b, z0, z1):  # ta sama kratka na obu skrzydłach i po obu stronach skrzydła
        for z in range(z0, z1):
            for q in {z, -z - 1}:
                m.pola[kosc_ + "P"][x, y, q] = b
                m.pola[kosc_ + "L"][-x - 1, y, q] = b
    kw = lambda t: round(t * tony) / tony
    for (x, y), (c, t, przod) in z_okiem.items():
        a, u, prz = bez.get((x, y), (B.CZERN, 0, przod))
        w_oku = przod and (c != a or (c == B.CZERN and a != B.CZERN)) and c in (B.CZERN, B.ZLOTO, B.TECZ, B.BLIK)
        s, v = migdal(x, y, bok)
        if w_oku or (c in (B.CZERN, B.ZLOTO, B.TECZ, B.BLIK) and przod):
            na("Przod", x, y, STALE[B.CZERN], 0, gr)
            if c == B.CZERN and abs(s) < .45 and -4.2 < v < 2.8:  # źrenica: tęczówka pod spodem, czarna szczelina na wierzchu
                na("Oko", x, y, pole(.22, B.OKO), gr, gr + 1)
                na("Zrenica", x, y, STALE[B.CZERN], gr + 1, gr + 2)
            elif c == B.BLIK:
                na("Oko", x, y, pole(.22, B.OKO), gr, gr + 1)
                na("Zrenica", x, y, "FFFFFF", gr + 1, gr + 2)
            elif c in (B.ZLOTO, B.TECZ):
                na("Oko", x, y, STALE[c] if c == B.ZLOTO else pole(round(t * 7) / 7, B.OKO), gr, gr + 1)
            # powieki: przymknięte zostawia dolną połowę oka; zamknięte zakrywa też czarną obwódkę, więc zostaje sam gruby, wesoły łuk ⌒ (mrugnięcie widać z drugiego końca boiska)
            wys, nis = 20 / T0 * max(0, 1 - s * s) ** .45, 29 / T0 * max(0, 1 - s * s) ** .75  # brzegi złotego migdała w płytkach
            pow_ = pole(.27 + .17 * abs(s), stopnie)
            na("Zam", x, y, STALE[B.CZERN] if abs(v - (2.8 - 1.5 * s - 6.6 * s * s)) < 1.25 + .4 * s * s and abs(s) < .90 else pow_, gr, gr + 1)
            if -nis - .8 < v < wys + .8:
                gr_ = -.05 * nis
                if v > gr_ + .5 * bok + .3:
                    na("Pol", x, y, pow_, gr, gr + 1)
                elif v > gr_ - .5 * bok - .3:
                    na("Pol", x, y, STALE[B.CZERN], gr, gr + 1)
                else:
                    na("Pol", x, y, STALE[B.CZERN] if abs(s) < .16 else STALE[c] if c == B.ZLOTO else pole(round(t * 7) / 7, B.OKO) if c == B.TECZ else pole(.3, B.OKO), gr, gr + 1)
            continue
        n = "Przod" if przod else "Tyl"
        if c == B.LINIA and not przod and any((x, y + q) in z_okiem and z_okiem[x, y + q][2] for q in (1, 2, 3)):
            c = B.BRZEG  # pod przednim skrzydłem jasna linia przecinałaby pysk w poprzek
        if c in (B.LINIA, B.KROPKA):
            na("Skraj" if przod else "Skraj2", x, y, STALE[c], 0, gr)
        elif c == B.POLE:
            na(n, x, y, pole(kw(t), stopnie), 0, gr)
        elif c == B.TECZ:
            na(n, x, y, "FF5A3C", 0, gr)
        else:
            na(n, x, y, STALE[c], 0, gr)

    # ---------------------------------------------------------------- tułów: głowa nad piłką, odwłok pod nią, czułki; wszystko w kostkach tej samej wielkości
    r = lambda x: max(1, round(x * k))
    kosc("Odwlok", "Tulow", (0, -r(8), 0))
    kosc("Glowa", "Tulow", (0, r(9), 0))
    kosc("Slonce", "Tulow", (0, 0, 0), swieci)
    h = r(3)
    m.bryla("Tulow", lambda x, y, z: ("FFB52E" if (y // max(1, r(2))) % 2 else "D9811A") if abs(x) < r(3) + .2 and abs(z) < r(2.6) and abs(x) + abs(z) < r(3) + r(2.6) - .8 else None, -h - 1, h + 1, -r(9), r(9), -h - 1, h + 1)
    d0, d1 = -r(24), -r(8)
    m.bryla("Odwlok", lambda x, y, z: None if math.hypot(x, z) > (r(2.6) + .4) * math.sin(math.pi * (.12 + .60 * (y - d0) / (d1 - d0))) ** .7 else "4A2306" if (y // max(1, r(1.6))) % 3 == 0 else "FFC23A", -h, h, d0, d1, -h, h)
    g0, g1 = r(8.6), r(14)
    m.elipsa("Glowa", "FFC23A", (0, (g0 + g1) / 2, 0), (r(3.4) + .2, (g1 - g0) / 2 + .1, r(2.8) + .2), 3)
    for s in (-1, 1):  # dwoje świecących różowych oczek z przodu i z tyłu
        for z in (-1, 1):
            m.maluj("Glowa", "FF2F86", lambda x, y, q, s=s, z=z: s * x > r(1) and abs(y - (g0 + g1) / 2) < r(1.2) + .2 and z * q > r(1.2))
    for s, w in ((1, "P"), (-1, "L")):
        kosc("Czulek" + w, "Glowa", (s * r(1.5), g1 - 1, 0))
        for i in range(80):
            u = i / 79
            x, y = round((1.2 + 9.2 * u ** 1.5) * k), round((13.4 + 13.8 * u ** .8) * k)
            m.pola["Czulek" + w][(x if s > 0 else -x - 1), y, 0] = "FFD863"
            m.pola["Czulek" + w][(x if s > 0 else -x - 1), y, -1] = "FFD863"
        q = max(2, r(2.6))
        for a in range(q):
            for b in range(q):
                if (a in (0, q - 1)) and (b in (0, q - 1)) and q > 2:
                    continue
                for z in range(-(q + 1) // 2, (q + 1) // 2):
                    x = round(9.4 * k) + a
                    m.pola["Czulek" + w][(x if s > 0 else -x - 1), round(26.4 * k) + b, z] = "FFF0D8" if a and b == q - 1 else "FF3D8E"
    los = np.random.default_rng(7)
    kolce = [(a + los.uniform(-5, 5), los.uniform(14.5, 21)) for a in range(0, 360, 24)]
    n = r(22)
    for i in range(-n, n):
        for j in range(-n, n):
            x, y = (j + .5) / k, (i + .5) / k
            d, kt = math.hypot(x, y), math.degrees(math.atan2(y, x)) % 360
            g = max(9.8 + (dl - 9.8) * max(0, 1 - abs((kt - a + 180) % 360 - 180) / 9.5) for a, dl in kolce)
            g = min(g, 11.2 if kt < 62 or 118 < kt < 180 else 13.6 if kt > 180 and abs(kt - 270) > 38 else 30)  # w stronę oczu promienie są krótkie
            if 5.5 < d < g and not (abs(x) < 3.6 and y > 8.4):  # na głowę słońce nie zachodzi
                u = min(1, max(0, (d - 9) / 9))
                for z in range(-gr - 1, gr + 1):
                    m.pola["Slonce"][j, i, z] = pole(round(u * 4) / 4, [(0, "FFF7B0"), (.35, "FFE45C"), (.7, "FFC02E"), (1, "FF9A1F")])


# ================================================================ RÓJ: cały motylek w jednej części, w kształcie V
WZORY = B.WZORY
BARWY = {"Zielony": {"a": "1CD494", "b": "86F86A", "c": "F8FFB0", "t": "FFC23A"}, "Rozowy": {"a": "E0187C", "b": "FF7A4E", "c": "FFF0A8", "t": "FFFDE0"}, "Zloty": {"a": "FF9A12", "b": "FFD52E", "c": "FFFFD8", "t": "FF3D8E"}}


class Roj(Woksele):
    """dokłada do kostek skośne czworokąty (rogi w kostkach, już przeciwnie do zegara), bez cieniowania"""
    def __init__(self, krok):
        super().__init__(krok)
        self.skosne = {}

    def czworokaty(self, k):
        return super().czworokaty(k) + self.skosne.get(k, [])


def motylek_v(m, n, w, b):
    m.kosc(n, "", (0, 0, 0), neon=True)
    kol = max(len(q) for q in w) - 1
    pola, out = {}, []
    for i, q in enumerate(w):
        for j, zn in enumerate(q):
            if zn not in ".t":
                pola[kol - 1 - j, i] = zn  # odległość od tułowia, wiersz
    reszta, z0 = dict(pola), len(w) / 2
    for (x, i) in sorted(pola, key=lambda p: (p[1], p[0])):
        if (x, i) not in reszta:
            continue
        zn, x1, i1 = reszta[x, i], x + 1, i + 1
        while reszta.get((x1, i)) == zn:
            x1 += 1
        while all(reszta.get((a, i1)) == zn for a in range(x, x1)):
            i1 += 1
        for a in range(x, x1):
            for c in range(i, i1):
                del reszta[a, c]
        a, c = x + .5, x1 + .5  # skrzydło zaczyna się pół kostki od osi, resztę zakrywa tułów
        p = [(a, a, i - z0), (c, c, i - z0), (c, c, i1 - z0), (a, a, i1 - z0)]
        for s in (1, -1):
            r = [(s * u, v, z) for u, v, z in p]
            g = (-s * .7071, .7071, 0)
            for strona in (r, r[::-1]):
                e = np.cross(np.subtract(strona[1], strona[0]), np.subtract(strona[2], strona[0]))
                d = tuple(e / np.linalg.norm(e))
                out.append((strona, d, _hex(tuple(min(255, v * (1.0 if np.dot(d, g) > 0 else .84)) for v in _rgb(b[zn])))))
    m.skosne[n] = out
    t = [i for i, q in enumerate(w) if "t" in q]
    m.pudlo(n, b["t"], -1 if kol > 3 else 0, 1, 0, 1, math.floor(t[0] - z0), math.ceil(t[-1] + 1 - z0))


def roj():
    m = Roj(.1)
    for b in ("Zielony", "Rozowy"):
        for i, w in enumerate(WZORY):
            motylek_v(m, "%s%d" % (b, i + 1), w, BARWY[b])
    motylek_v(m, "Zloty", WZORY[0], BARWY["Zloty"])
    return m


# ================================================================ film: motylek z bliska
def motylek_filmu():
    from klocki import Aktor
    K = .0165
    m = Aktor(K, wierzch=-.3, spod=.5, bok=.1)
    w = wzor(36, 25, 22, 1.25, False)
    m.kosc("Cialo", "", (0, 0, 0)).kosc("Czulki", "Cialo", (0, 13 * K, -2 * K))
    barwy = {**STALE, B.BRZEG: "6A2A06", B.KROPKA: "FFFFF4", B.OBWODKA: "FFF3A8", B.ZYLA: "D9730E", B.WAS: "FFFFFF", B.LINIA: "FFE86A", B.CZERN: "6A2A06", B.ZLOTO: "FFFFFF", B.TECZ: "FF5C9E"}
    for s, n in ((1, "SkrzP"), (-1, "SkrzL")):
        m.kosc(n, "Cialo", (s * 1.4 * K, 1 * K, 0))
        for (x, y), (c, t, _) in w.items():
            for z in (-1, 0):
                m.pola[n][(x if s > 0 else -x - 1), y, z] = pole(round(t * 12) / 12, ZLOTE) if c == B.POLE else barwy[c]
    # puchaty tułów: kremowy kołnierz, pasiasty odwłok, okrągła głowa z wielkimi oczami
    m.elipsa("Cialo", "FFE08A", (0, 1, 0), (3.6, 6.5, 3.4))
    m.maluj("Cialo", "FFF6DC", lambda x, y, z: y > 3.4)
    m.bryla("Cialo", lambda x, y, z: None if math.hypot(x, z) > 3.1 * math.sin(math.pi * (.10 + .58 * (y + 20) / 17)) ** .8 else "8A3E0C" if int(y + 20) % 4 == 0 else "FFC23A", -4, 4, -20, -3, -4, 4)
    m.elipsa("Cialo", "FFD868", (0, 10.5, -.6), (4.6, 4.2, 4.2), 2.4)
    for s in (-1, 1):
        m.maluj("Cialo", "2A1030", lambda x, y, z, s=s: y > 7.6 and z < -2.6 and math.hypot(s * x - 2.4, y - 10.6) < 1.75)
        m.maluj("Cialo", "FFFFFF", lambda x, y, z, s=s: z < -2.6 and 0 < s * (x + .5) - 1.4 < 1.2 and 10.6 < y < 12)
        for i in range(60):
            u = i / 59
            x, y, z = round(1.2 + 6.5 * u ** 1.4), round(14 + 10 * u ** .8), round(-2 - 3 * u)
            m.pola["Czulki"][(x if s > 0 else -x - 1), y, z] = "B5651A"
        for x in range(7, 10):
            for y in range(23, 26):
                for z in range(-6, -3):
                    m.pola["Czulki"][(x if s > 0 else -x - 1), y, z] = "FF4F98" if y < 25 else "FFB0D0"
    m.zapisz("motylek", plik=os.path.join(FILM, "motylek.luau"))


def olbrzym_filmu():
    from klocki import Aktor
    K = .1
    m = Aktor(K, wierzch=-.3, spod=.5, bok=.1)
    olbrzym(m, lambda n, r, s, neon=False: m.kosc(n, r, tuple(q * K for q in s), neon=neon), 45, 31, 27, 1, 26, gr=1, swieci=False)
    m.zapisz("olbrzym", plik=os.path.join(FILM, "olbrzym.luau"))


# ================================================================ podgląd z przodu
def obejrzyj(m, plik, px=9, bez=("Pol", "Zam"), tlo=(16, 26, 44)):
    q = [(r, d, c, k) for k, _, _ in m.kosci if not k.startswith(bez) for r, d, c in m.czworokaty(k) if d[2] < -.5]
    x0, x1 = min(p[0] for r, *_ in q for p in r), max(p[0] for r, *_ in q for p in r)
    y0, y1 = min(p[1] for r, *_ in q for p in r), max(p[1] for r, *_ in q for p in r)
    im = np.zeros((int((y1 - y0 + 2) * px), int((x1 - x0 + 2) * px), 3), np.uint8) + np.uint8(tlo)
    for r, _, c, _ in sorted(q, key=lambda t: -t[0][0][2]):  # od najdalszych; patrzymy w +Z, więc +X jest po lewej
        xs, ys = [(x1 - p[0] + 1) * px for p in r], [(y1 - p[1] + 1) * px for p in r]
        im[int(min(ys)):int(max(ys)), int(min(xs)):int(max(xs))] = _rgb(c)
    B.cv2.imwrite(plik, im[..., ::-1])
    print(plik, im.shape)


def dla_gry():
    K = .1
    m = Woksele(K, wierzch=-.4, spod=.4, brzeg=0)
    olbrzym(m, lambda n, r, s, neon=False: m.kosc(n, r, tuple(q * K for q in s), neon=neon), 32, 22, 20, 45 / 32, 7)
    return m


def skroc(plik, k=100):  # skrypt w Roblox może mieć najwyżej 199 999 znaków
    def jedna(m):
        v = [int(x) for x in m[1].split(",")]
        o = [v[j] % k for j in range(3)]
        n = [(x - o[i % 3]) // k for i, x in enumerate(v)]
        assert all(a * k + o[i % 3] == x for i, (a, x) in enumerate(zip(n, v))), "kość nie leży na siatce kostek"
        return "o = { %d,%d,%d }, v = { %s }" % (*o, ",".join(map(str, n)))
    s = re.sub(r"v = \{ ([-\d,]+) \}", jedna, open(plik, encoding="utf-8").read())
    s = s.replace("\nreturn {", "\nlocal D = {", 1) + "for _, s in D.siatki do for i, x in s.v do s.v[i] = x * %d + s.o[(i - 1) %% 3 + 1] end end -- współrzędne zapisane w kostkach, żeby plik był krótszy\nreturn D\n" % k
    open(plik, "w", encoding="utf-8", newline="\n").write(s)
    return len(s)


if __name__ == "__main__":
    co = sys.argv[1:] or ["gra"]
    if co[0] == "film":
        sys.path.insert(0, os.path.join(KOR, "swiat", "film_anime", "obsada"))
        os.makedirs(FILM, exist_ok=True)
        motylek_filmu()
        olbrzym_filmu()
    elif co[0] == "obejrzyj":
        g = dla_gry()
        obejrzyj(g, co[1])
        obejrzyj(g, co[1][:-4] + "_zam.png", bez=("Oko", "Zrenica", "Pol"))
        obejrzyj(g, co[1][:-4] + "_pol.png", bez=("Oko", "Zrenica", "Zam"))
    else:
        os.makedirs(CEL, exist_ok=True)
        for x, n in ((dla_gry(), "DaneSkrzydel"), (roj(), "DaneRoju")):
            plik = os.path.join(CEL, n + ".luau")
            tr = x.model("", plik=plik)
            if n == "DaneSkrzydel":  # sam olbrzym nie mieści się w limicie skryptu
                skroc(plik)
            print(n, tr, "trójkątów razem;", ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci), "| znaków", os.path.getsize(plik))
