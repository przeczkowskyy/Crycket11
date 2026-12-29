# -*- coding: utf-8 -*-
"""Red Thread: olbrzymi kot z czerwonej włóczki i wielka kokarda na bramce. Same kostki (woksele.py), bez Blendera.
python -B modele/skille/bracia_bestia.py [katalog strzału]   → zrodla/pojedynek/Ataki/bracia/{DaneBestii,DaneKokardy}.luau
Kot stoi na ziemi (y = 0) w zerze, przodem do −Z, bok kostki 0,48 studa. Strzal.luau stawia dwa takie koty (jeden ma oczy z bursztynu, drugi z lodu), a w siłowaniu jednego z oboma.
Wygląda jak przytulanka z grubej włóczki: wielka głowa i uszy, nitki zwinięte w okrągłe zwoje na policzkach, barkach i biodrach, jasnoróżowy pyszczek i łapki, luźne końcówki z pętelką.
Bryła jest zwykła (światło sceny daje jej wierzch i boki), świecą tylko oczy, wąsy i biały zarys (odwrócona, trochę większa bryła, taka jak u braci). Czerwienie silnik zlewa w jedną, dlatego nitka ma cztery wyraźnie różne tony.
Kości: Biodra → Klatka → Glowa → Zuchwa, Ucho L/P, OkoA L/P (bursztyn), OkoB L/P (lód), Zrenica L/P; Klatka → Ramie L/P → Lapa L/P; Biodra → Udo L/P → Stopa L/P, Ogon1 → Ogon2 → Ogon3.
Zarys kości X to kość „XZarys”. Kończyny, uszy i oczy są symetryczne, więc lewa strona nie ma własnej siatki: Bestia.luau kopiuje prawą. To samo Ogon2 (kopia Ogon1)."""
import itertools, math, os, sys
import numpy as np
from scipy.spatial import HalfspaceIntersection
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from woksele import C11, Woksele, _hex, _rgb, rampa  # noqa: E402

CEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(C11, "zrodla", "pojedynek", "Ataki", "bracia")
K = 0.48
WL = rampa("ffc9bc ff8078 ec3a50 c41c44 8c1040 540a36")  # włóczka: od światła do cienia
RO = rampa("fff2ec ffd6d0 f9b4b8 e08aa0 aa5c84 703c68")  # jasna włóczka: pyszczek, łapki, środek uszu, koniec ogona
KONTUR, BIEL, GARDLO, JEZYK, NOS, LUZNA = "1C0618", "FFFFFF", "4A0A30", "FF7C92", "FF5C86", "FF8C84"  # LUZNA: świecąca końcówka nitki
ZWOJ = (2.0, 0.9, 2.0, 3.9)  # nitka w poprzek: barwa, garb w świetle, barwa, szczelina


KONCZYNY = ("Ramie", "Lapa", "Udo", "Stopa")
WYCHODZI = {(a, b) for a in ("RamieP", "LapaP") for b in ("Klatka", "Glowa")} | {("Klatka", "Glowa")}  # podniesiona łapa albo głowa odsłania to, co w spoczynku jest w środku, więc tych ścianek nie wycina


class Wloczka(Woksele):
    """srodki: bryły (kość, głębokość), w których chowają się ścianki innych kości; dodane: gotowe czworokąty kości (zarys, wąsy)"""
    def __init__(self, krok):
        super().__init__(krok, -.7, 1, 0)
        self.srodki, self.dodane = [], {}

    def czworokaty(self, k):
        w = []
        for rogi, d, kol in super().czworokaty(k):
            sr = tuple(sum(q[i] for q in rogi) / 4 for i in range(3))
            pkt = (*rogi, sr)
            if k[:-1] in KONCZYNY:
                pkt += tuple((8 - q[0], q[1], q[2]) for q in pkt)  # lewa kończyna to ta sama siatka, więc jej wewnętrzna strona jest u niej na wierzchu
            if k == "StopaP" and d[1] < 0 and abs(sr[1]) < .1 or any(b != k and (k, b) not in WYCHODZI and all(g(*q) > 1.3 for q in pkt) for b, g in self.srodki):
                continue  # spód tylnej stopy na ziemi albo ścianka schowana głęboko w sąsiedniej bryle
            w.append((rogi, d, kol))
        w += self.dodane.get(k, [])
        if k[:-1] in KONCZYNY or k[:-7] in KONCZYNY:  # o włos w bok: ścianka kończyny nigdy nie leży w tej samej płaszczyźnie co tułów, więc nic nie miga
            w = [([(q[0] + .13, q[1], q[2]) for q in rogi], d, kol) for rogi, d, kol in w]
        return w


# ================================================================ zarys: najmniejszy wielościan o podanych kierunkach ścian, który obejmuje kostki, odwrócony na lewą stronę
PELNE = [d for d in itertools.product((-1, 0, 1), repeat=3) if any(d)]
BEZ_ROGOW = [d for d in PELNE if sum(map(abs, d)) < 3]


def slup(os_):  # ośmiokątny słup wzdłuż osi
    return [d for d in PELNE if not d[os_]] + [tuple(s if i == os_ else 0 for i in range(3)) for s in (1, -1)]


def zarys(kostki, kierunki, zapas=.4):
    P = np.array([[x + a, y + b, z + c] for x, y, z in kostki for a in (0, 1) for b in (0, 1) for c in (0, 1)], float)
    D = np.array([np.array(d) / np.linalg.norm(d) for d in kierunki], float)
    h = (P @ D.T).max(0) + zapas
    V = HalfspaceIntersection(np.hstack([D, -h[:, None]]), P.mean(0)).intersections
    V = np.unique(np.round(V, 5), axis=0)
    out = []
    for d, g in zip(D, h):
        w = V[np.abs(V @ d - g) < 1e-3]
        if len(w) < 3:
            continue
        s = w.mean(0)
        u = np.cross(d, [0, 1, 0] if abs(d[1]) < .9 else [1, 0, 0])
        u /= np.linalg.norm(u)
        v = np.cross(d, u)
        w = w[np.argsort(np.arctan2((w - s) @ v, (w - s) @ u))][::-1]  # od zewnątrz zgodnie z zegarem: widać tylko tę stronę bryły, która jest za kotem
        w = [w[i] for i in range(len(w)) if np.linalg.norm(w[i] - w[i - 1]) > 1e-3]
        n = tuple(-d)
        for i in range(1, len(w) - 1, 2):
            czw = [w[0], w[i], w[i + 1], w[i + 2]] if i + 2 < len(w) else [w[0], w[i], (w[i] + w[i + 1]) / 2, w[i + 1]]
            out.append(([tuple(float(q) for q in p) for p in czw], n, BIEL))
    return out


def pret(a, b, g, kol=BIEL):
    """cienki pręt (wąs) od a do b, bok g"""
    a, b = np.array(a, float), np.array(b, float)
    e = (b - a) / np.linalg.norm(b - a)
    u = np.cross(e, [0, 1, 0])
    u *= g / 2 / np.linalg.norm(u)
    v = np.cross(e, u)
    r = [u + v, v - u, -u - v, u - v]
    out = []
    for i in range(4):
        p, q = r[i], r[(i + 1) % 4]
        czw = [a + p, a + q, b + q, b + p]
        n = np.cross(czw[1] - czw[0], czw[2] - czw[0])
        if n @ (p + q) < 0:
            czw, n = czw[::-1], -n
        out.append(([tuple(map(float, x)) for x in czw], tuple(n / np.linalg.norm(n)), kol))
    return out


def pudelko(s, r, kol):
    """prostopadłościan o środku s i bokach r, bez tylnej ścianki"""
    out = []
    for os_ in range(3):
        for zn in (1, -1):
            if (os_, zn) == (2, 1):
                continue
            a, b = [(1, 2), (2, 0), (0, 1)][os_]
            czw = []
            for u, v in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                p = [0, 0, 0]
                p[os_], p[a], p[b] = s[os_] + zn * r[os_] / 2, s[a] + u * r[a] / 2, s[b] + v * r[b] / 2
                czw.append(tuple(p))
            out.append((czw if zn > 0 else czw[::-1], tuple(zn if i == os_ else 0 for i in range(3)), kol))
    return out


# ================================================================ nitka
def nitka(q, r=WL, okres=4):
    """q: miejsce w poprzek nitek w kostkach"""
    return r, ZWOJ[min(3, int(q % okres))]


def slimak(a, b, okres=4, kier=1):
    """zwoje jak w kłębku: a, b od środka zwoju"""
    return 80 - math.hypot(a, b) + kier * okres * math.atan2(b, a) / (2 * math.pi)


def splot(m, kosc, ksztalt, barwa, lo, hi):
    m.bryla(kosc, lambda x, y, z: None if ksztalt(x, y, z) < 0 else barwa(x, y, z), lo[0], hi[0], lo[1], hi[1], lo[2], hi[2])


def elipsoida(s, r, p=2.6):
    rm = min(r)

    def g(x, y, z):
        return (1 - sum(abs((a - b) / c) ** p for a, b, c in zip((x, y, z), s, r)) ** (1 / p)) * rm
    return g


def walec(a, b, ra, rb, p=3.0):  # kończyna od a do b, promień ra → rb, przekrój to zaokrąglony kwadrat
    os_ = [q - w for q, w in zip(b, a)]
    L = math.sqrt(sum(q * q for q in os_))
    e = [q / L for q in os_]

    def g(x, y, z):
        v = (x - a[0], y - a[1], z - a[2])
        t = max(0, min(L, sum(q * w for q, w in zip(v, e))))
        return ra + (rb - ra) * t / L - (sum(abs(q - w * t) ** p for q, w in zip(v, e))) ** (1 / p)
    return g


def petelka(m, kosc, pkt, barwa):
    """luźna nitka grubości jednej kostki przez podane punkty"""
    for a, b in zip(pkt, pkt[1:]):
        n = max(abs(q - w) for q, w in zip(a, b))
        for i in range(n + 1):
            m.pola[kosc][tuple(round(q + (w - q) * i / n) for q, w in zip(a, b))] = barwa


# ================================================================ kot
# oko: połowa kostki na piksel; K kontur, C barwa w cieniu powieki, J jasna barwa, D głęboka barwa. Źrenica to osobna kość, bo patrzy na piłkę
OKO = ["...KKKKKKKK...",
       ".KKKKKKKKKKKK.",
       ".KKCCCCCCCCKK.",
       "KKCCCCCCCCCCKK",
       "KCCDDDDDDDDCCK",
       "KCDDDDDDDDDDCK",
       "KDDDDDDDDDDDDK",
       "KDDDDDDDDDDDDK",
       "KDDDDDDDDDDDDK",
       "KDJDDDDDDDDJDK",
       "KJJJDDDDDDJJJK",
       ".KJJJJJJJJJJK.",
       "..KJJJJJJJJK..",
       "...KKKKKKKK..."]
BARWY_OKA = {"A": {"C": "D86A00", "D": "FFA81E", "J": "FFE27A"}, "B": {"C": "1C78D8", "D": "4CC4FF", "J": "C4F6FF"}}
ZRENICA = [".KKKK.",
           "KBBKKK",
           "KBBKKK",
           "KKKKKK",
           "KKKKKK",
           "KKKKKK",
           "KKKKKK",
           "KKKKBK",
           ".KKKK."]


def naklejka(wiersze, klucz, sr, z):
    """płaski rysunek przodem do −Z z pikseli po pół kostki, środek w sr (x, y), w głębokości z"""
    out, W, H = [], len(wiersze[0]), len(wiersze)
    zaj = {(c, r): w[c] for r, w in enumerate(wiersze) for c in range(W) if w[c] != "."}
    for r in range(H):
        for c in range(W):
            if (c, r) not in zaj:
                continue
            zn, c1, r1 = zaj[c, r], c + 1, r + 1
            while zaj.get((c1, r)) == zn:
                c1 += 1
            while all(zaj.get((x, r1)) == zn for x in range(c, c1)):
                r1 += 1
            for x in range(c, c1):
                for y in range(r, r1):
                    del zaj[x, y]
            x0, x1, y0, y1 = sr[0] + (W / 2 - c) / 2, sr[0] + (W / 2 - c1) / 2, sr[1] + (H / 2 - r) / 2, sr[1] + (H / 2 - r1) / 2  # patrzący widzi +X po lewej
            out.append(([(x0, y0, z), (x0, y1, z), (x1, y1, z), (x1, y0, z)], (0, 0, -1), klucz[zn]))
    for rogi, _, _ in out:
        a, b, c = (np.array(q) for q in rogi[:3])
        if np.cross(b - a, c - a)[2] > 0:
            rogi.reverse()
    return out


def kot():
    m = Wloczka(K)
    st = lambda *p: tuple(round(q * K, 4) for q in p)
    KL, BI = elipsoida((0, 11, -3.4), (6.2, 6.2, 6.8), 3.6), elipsoida((0, 11, 6.4), (5.4, 5.4, 7.0), 3.6)
    GL = elipsoida((0, 19, -11.9), (9.6, 7.2, 6.5), 4.4)
    PYS = elipsoida((0, 14.4, -18.0), (4.8, 2.7, 2.8), 2.8)
    m.srodki = [("Klatka", KL), ("Biodra", BI), ("Glowa", GL)]

    def kosc(n, rodzic, staw, zarys_=True):
        m.kosc(n, rodzic, staw)
        if zarys_:
            m.kosc(n + "Zarys", n, staw, neon=True)
    kosc("Biodra", "", st(0, 11.5, 6))
    kosc("Klatka", "Biodra", st(0, 11.5, 1))
    kosc("Glowa", "Klatka", st(0, 15.5, -7))
    kosc("Zuchwa", "Glowa", st(0, 13, -11), False)
    for s, w in ((1, "P"), (-1, "L")):
        kosc("Ucho" + w, "Glowa", st(6 * s, 24, -11))
        for b in "AB":
            m.kosc("Oko" + b + w, "Glowa", st(4.5 * s, 18.5, -18), neon=True)
        m.kosc("Zrenica" + w, "Glowa", st(4.5 * s, 18.5, -18), neon=True)
        m.kosc("Brew" + w, "Glowa", st(4.6 * s, 22.6, -18))
        kosc("Ramie" + w, "Klatka", st(4 * s, 11, -4))
        kosc("Lapa" + w, "Ramie" + w, st(4 * s, 5.5, -4))
        kosc("Udo" + w, "Biodra", st(4 * s, 11, 7.5))
        kosc("Stopa" + w, "Udo" + w, st(4 * s, 5.2, 9))
    kosc("Ogon1", "Biodra", st(0, 14, 12))
    kosc("Ogon2", "Ogon1", st(0, 18, 15))
    kosc("Ogon3", "Ogon2", st(0, 22, 18))

    # tułów: obręcze jak na kłębku
    obrecze = lambda x, y, z: nitka(z + 60.5) if z > -9 else nitka(y + .5)
    splot(m, "Klatka", KL, obrecze, (-7, 4, -11), (7, 18, 4))
    splot(m, "Biodra", BI, obrecze, (-6, 5, -1), (6, 17, 14))

    # głowa: łuki na czole, zwój na każdym policzku, na środku czoła trzy ciemne pręgi
    def glowa(x, y, z):
        a = abs(x)
        if z < -13 and y < 16.5:  # dół buzi z jasnej włóczki, na policzku zwój
            r = math.hypot(a - 8.4, y - 14.2)
            return RO, 3.6 if r < .8 else 1.5 if r < 1.8 else 2.9 if r < 2.8 else 1.6
        if z < -14:  # czoło: nitki idą łukiem, a w środku dwie ciemniejsze schodzą się w V
            return nitka(y + .045 * a * a + .5)
        return nitka(y + 1.5)
    splot(m, "Glowa", GL, glowa, (-10, 11, -19), (10, 27, -5))
    splot(m, "Glowa", PYS, lambda x, y, z: (RO, 1.0 if y > 14 else 1.5), (-5, 12, -21), (5, 18, -15))
    m.pudlo("Glowa", NOS, -1, 1, 16, 17, -22, -20)
    m.pudlo("Glowa", NOS, -2, 2, 17, 18, -21, -19)
    m.usun("Glowa", -4, 4, 11, 13, -22, -10)  # miejsce na żuchwę
    m.pudlo("Glowa", GARDLO, -3, 3, 13, 14, -18, -10)
    m.obraz("Glowa", "przod", -4, 15, ["K......K", ".K.KK.K.", "..K..K.."], {"K": KONTUR})  # uśmiech
    for x in (-3, 2):
        m.pudlo("Glowa", BIEL, x, x + 1, 12, 13, -20, -19)  # dwa małe kły
    petelka(m, "GlowaZarys", [(-1, 25, -12), (-1, 29, -12), (0, 31, -12), (2, 32, -12), (4, 31, -12), (4, 29, -12), (3, 28, -12), (1, 28, -12)], LUZNA)  # pętelka na czubku
    # żuchwa: broda z jasnej włóczki, w środku język
    splot(m, "Zuchwa", elipsoida((0, 11.9, -14.2), (3.2, 1.4, 4.6), 3.2), lambda x, y, z: (RO, 2), (-4, 10, -21), (4, 13, -9))
    m.pudlo("Zuchwa", JEZYK, -2, 2, 13, 14, -17, -11)
    for s, w in ((1, "P"), (-1, "L")):
        for b in "AB":
            m.dodane["Oko" + b + w] = naklejka(OKO, dict(BARWY_OKA[b], K=KONTUR), (4.5 * s, 18.5), -18.25) if s > 0 else []
        m.dodane["Zrenica" + w] = naklejka(ZRENICA, {"K": KONTUR, "B": BIEL}, (4.5 * s, 18.5), -18.45) if s > 0 else []
        if s < 0:
            continue

        def ucho(x, y, z):  # równoramienne, żeby lewe mogło być kopią; na boki odchyla je poza
            u = (y - 23) / 9.5
            h = 4.4 * (1 - u) + .4
            if not 0 <= u <= 1 or abs(x - 6) > h or abs(z + 11) > 1.5:
                return None
            if z < -12 and abs(x - 6) < h - 1.2 and u < .74:
                return RO, 2.4 if u < .2 else 1.8
            return nitka(y + 2)
        m.bryla("Ucho" + w, ucho, 1, 11, 23, 33, -13, -9)
        m.dodane["BrewP"] = pudelko((4.6, 22.6, -18.4), (7.4, 1.3, 1.6), KONTUR)
        kolo = lambda x, y, z: nitka(y)

        def zwoj(y0, z0, r):  # bark i biodro: okrągły zwój, niżej obręcze
            return lambda x, y, z: nitka(slimak(z - z0, y - y0)) if abs(x - 4) > 1.4 and math.hypot(y - y0, z - z0) < r else nitka(y + 2)
        splot(m, "Ramie" + w, walec((4, 11, -4), (4, 6, -4), 3.8, 2.8, 3.0), zwoj(11, -4, 4.4), (0, 5, -8), (8, 16, 0))
        splot(m, "Udo" + w, walec((4, 11, 7), (4, 5.6, 8.8), 5.2, 2.8, 2.7), zwoj(11, 7, 5.8), (0, 4, 1), (8, 17, 13))
        for kk, z0 in (("Lapa", -4), ("Stopa", 9)):
            splot(m, kk + w, walec((4, 5, z0), (4, 2.4, z0), 1.9, 1.9), kolo, (1, 1, z0 - 4), (7, 8, z0 + 4))
            LA = elipsoida((4, 1.8, z0 - 2), (3.3, 2.3, 3.9), 3.0)

            def lapa(x, y, z, z0=z0):
                if z < z0 - 4 and abs(abs(x - 4) - 1.5) < .6:
                    return RO, 3.4  # przerwy między palcami
                return RO, 1.2
            splot(m, kk + w, LA, lapa, (0, 0, z0 - 6), (8, 5, z0 + 2))
            if kk == "Lapa":  # przednia łapa leci prosto na kamerę: pod spodem ma poduszki (warstwa pod ziemią, gdy kot stoi)
                for x in range(1, 7):
                    for z in range(z0 - 5, z0 + 1):
                        u, r = x - 1, z - (z0 - 5)
                        if (r, u) in {(0, 1), (0, 4), (1, 1), (1, 4), (0, 2), (0, 3), (3, 1), (3, 2), (3, 3), (3, 4), (4, 1), (4, 2), (4, 3), (4, 4), (2, 2), (2, 3)} and (r, u) not in {(0, 2), (0, 3)}:
                            m.pola[kk + w][x, -1, z] = NOS
    obrecz = lambda x, y, z: nitka((y + z) * .72 + 60)
    splot(m, "Ogon1", walec((0, 14, 12), (0, 18, 15), 2.3, 2.3), obrecz, (-3, 10, 8), (3, 21, 19))
    splot(m, "Ogon3", walec((0, 22, 18), (0, 26, 18), 2.2, 2.0), lambda x, y, z: (RO, ZWOJ[int(y % 4)] * .8), (-3, 18, 14), (3, 30, 22))
    petelka(m, "Ogon3Zarys", [(0, 28, 18), (0, 30, 18), (0, 32, 17), (0, 32, 15), (0, 30, 14), (0, 29, 15)], LUZNA)
    # zarysy i wąsy
    for k in ("Biodra", "Klatka"):
        m.dodane[k + "Zarys"] = zarys(m.pola[k], PELNE)
    G = [p for p in m.pola["Glowa"] if GL(p[0] + .5, p[1] + .5, p[2] + .5) >= 0]
    m.dodane["GlowaZarys"] = zarys(G, PELNE) + zarys([p for p in m.pola["Zuchwa"] if p[1] < 12], BEZ_ROGOW)
    for s in (1, -1):
        m.dodane["GlowaZarys"] += pret((8 * s, 15.4, -17.6), (15.4 * s, 16.8, -18.4), .34) + pret((8 * s, 13.8, -17.6), (14.8 * s, 12.8, -18.4), .34)
    al = math.atan2(4.4, 9.5)
    m.dodane["UchoPZarys"] = zarys([p for p in m.pola["UchoP"] if p[1] >= 25], [(0, -1, 0), (0, 1, 0), (0, 0, 1), (0, 0, -1), (math.cos(al), math.sin(al), 0), (-math.cos(al), math.sin(al), 0)])
    for k in ("Ramie", "Udo"):
        m.dodane[k + "PZarys"] = zarys(m.pola[k + "P"], slup(1))
    for k in ("Lapa", "Stopa"):
        m.dodane[k + "PZarys"] = zarys([p for p in m.pola[k + "P"] if p[1] >= 5], slup(1), .3) + zarys([p for p in m.pola[k + "P"] if p[1] < 5 and p[1] >= 0], BEZ_ROGOW)
    m.dodane["Ogon1Zarys"] = zarys(m.pola["Ogon1"], BEZ_ROGOW)
    m.dodane["Ogon3Zarys"] = zarys([p for p in m.pola["Ogon3"] if p[1] < 29 and abs(p[2] - 18) < 3], BEZ_ROGOW)
    return m


# ================================================================ kokarda: zostaje taka, jaka była (świeci, w finale leży na tle dnia)
NIC = ["FF4A44", "EC1A2E", "BC102A", "800A26"]  # nitka: blask, barwa, cień, głęboki cień
TON = {(0, 1, 0): 1.0, (0, 0, -1): .92, (1, 0, 0): .84, (-1, 0, 0): .84, (0, 0, 1): .80, (0, -1, 0): .48}  # światło z góry i z przodu, wypalone w barwach


class Swiecace(Woksele):
    """świecąca rzeźba: barwa ścianki razy ton jej kierunku, bo Neon nie ma własnych cieni"""
    def czworokaty(self, k):
        self.c_wierzch = self.c_spod = self.c_brzeg = 0
        return [(rogi, d, _hex(tuple(q * TON[d] for q in _rgb(kol)))) for rogi, d, kol in super().czworokaty(k)]


def kokarda():
    """wielka kokarda: węzeł w zerze, przodem do −Z, rozpiętość ok. 15 studów. Pętle i końce to osobne kości, więc wiążą się po kolei"""
    m = Swiecace(K)
    wstazka = lambda q: [NIC[1], NIC[1], NIC[0], NIC[1], NIC[3]][math.floor(q) % 5]  # gładka, nitki leżą równo obok siebie: na tle dnia czarne rowki wyglądałyby jak osa
    m.kosc("Wezel", "", (0, 0, 0), neon=True)
    for s, w in ((1, "P"), (-1, "L")):
        m.kosc("Petla" + w, "Wezel", (1.5 * s * K, .5 * K, 0), neon=True)
        m.kosc("Koniec" + w, "Wezel", (1 * s * K, -2 * K, 0), neon=True)

        def petla(x, y, z, s=s):
            """nadęta pętla: od węzła szybko się rozszerza, na końcu jest zaokrąglona; nitki rozchodzą się wachlarzem"""
            u = (abs(x) - 1) / 14.5
            if not 0 < u < 1:
                return None
            wys = 7.4 * min(1, (u * 2.1 + .16)) ** .8 * (1 - max(0, u - .62) ** 2 * 5.2) ** .5 if u < 1.05 else 0
            sr = 1.2 + 2.4 * u
            gr = 3.3 * (min(1, u * 3 + .35)) * (1 - max(0, u - .7) ** 2 * 7) ** .5
            a, b = (y - sr) / max(.1, wys), z / max(.1, gr)
            d = (abs(a) ** 2.6 + abs(b) ** 2.6) ** (1 / 2.6)
            if d > 1:
                return None
            if z < -.5 and ((u - .47) / .24) ** 2 + ((y - sr - .2) / 2.9) ** 2 < 1:  # otwór pętli: ciemny środek
                return None if z < -1.5 else "4A0618"
            return wstazka(a * 7.5 + 60.5)
        m.bryla("Petla" + w, petla, *((0, 16) if s > 0 else (-16, 0)), -8, 13, -4, 4)

        def koniec(x, y, z, s=s):
            """koniec wstążki: schodzi na skos w bok, na dole ma wycięty ząbek"""
            u = (-y - 1) / 12.5
            if u < 0:
                return None
            sr, h = (1.5 + 6.6 * u ** .9) * s, 1.9 + 2.0 * u
            if abs(x - sr) > h or abs(z) > 1.1 or -y > 12.5 - 2.6 * (1 - abs(x - sr) / h):
                return None
            return wstazka((x - sr) / h * 3 + 60.5)
        m.bryla("Koniec" + w, koniec, *((0, 12) if s > 0 else (-12, 0)), -14, 0, -2, 2)
    wz = elipsoida((0, .5, 0), (3, 3.4, 4.2), 3.2)
    m.bryla("Wezel", lambda x, y, z: None if wz(x, y, z) < 0 else NIC[0] if abs(x) < 1 else NIC[1] if abs(x) < 2 else NIC[2], -3, 3, -3, 4, -5, 5)
    return m


def zapisz(m, nazwa, gladkie=()):
    pl = os.path.join(CEL, nazwa + ".luau")
    tr = m.model(nazwa, plik=pl, gladkie=gladkie)
    s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/bracia_bestia.py (kostki)")
    open(pl, "w", encoding="utf-8", newline="\n").write(s)
    print(nazwa, "trójkątów", tr, "kości", len(m.kosci), "znaków", len(s), ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci if m.czworokaty(k)))


if __name__ == "__main__":
    m = kot()
    zapisz(m, "DaneBestii", [k for k, _, _ in m.kosci])
    zapisz(kokarda(), "DaneKokardy")
