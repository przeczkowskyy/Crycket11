# -*- coding: utf-8 -*-
"""Bryły do obrazków sklepu: buduje je numpy, światło i cienie liczy Blender (scena.py), a w piksele zamienia piksele.py.
Układ sceny: x w prawo patrzącego, y w górę, z do patrzącego; jednostka = jeden piksel rysunku. Kamera równoległa: kat (obrót w bok), wys (z góry).
Barwa każdej ścianki to rampa sześciu tonów od światła do cienia (RAMPY albo "RRGGBB"), a ton wybiera światło."""
import math, os, sys
import numpy as np

TU = os.path.dirname(os.path.abspath(__file__))
C11 = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, os.path.join(C11, "modele"))


def rampa(s):
    return tuple(tuple(int(k[i:i + 2], 16) for i in (0, 2, 4)) for k in s.split())


RAMPY = {
    "zloto": rampa("fffbd0 ffe684 ffc22a ee9a18 b8600c 7a3a10"),
    "zloto_c": rampa("ffe684 ffc22a ee9a18 c8740e 8e460c 5c2a10"),   # wgłębienia monety, boki
    "zloto_l": rampa("c06a10 a8560e 8e460c 74360e 5c2a10 441c10"),   # łapa na monecie: ciemna, ma być czytelna
    "fiolet": rampa("ecc8ff c88cfc 9c4ef4 6e2ac8 481a92 2c0f60"),
    "fiolet_c": rampa("a468e8 8444d4 6630b4 4a2090 341668 220c48"),
    "granat": rampa("8cacff 5c84f4 3458dc 2440b0 1a2c80 121c54"),
    "czerwien": rampa("ffc0a8 ff7a64 ee3a3a b81c34 7c1030 4c0a28"),
    "roz": rampa("ffe4ec ffb4cc ff7ca8 dc4c84 a02c64 641c48"),
    "zielen": rampa("e4ffb0 a8f060 5cd040 2c9c3c 146c3c 0c4434"),
    "blekit": rampa("e8fcff a8ecff 54c4ff 2490ec 1a60b4 143c78"),
    "biel": rampa("ffffff fffaf0 f0e8ec cfc4dc a294bc 6c5c90"),
    "kosc": rampa("ffffff fff6dc f2dcb4 d0ac88 9c7468 644858"),
    "mieso": rampa("ffc890 f49a58 d46a34 a44424 742a20 4a1a20"),
    "mieso_j": rampa("ffe0b8 ffbc84 f08c50 c4602c 8c3c20 582420"),
    "drewno": rampa("ffd098 ecaa60 cc8440 a86030 7c4024 502820"),
    "stal": rampa("f0f4ff c4cce8 949cc8 686ca4 464680 2c2858"),
    "stal_c": rampa("9ca4d0 747cb4 545c98 3c4078 2a2a58 1c1a40"),
    "noc": rampa("6c50b8 4c348c 34206c 241652 180e3c 100828"),
    "piorun": rampa("ffffff fff8a0 ffe030 ffb814 f0880c b45410"),
    "plomien": rampa("fff4b0 ffd050 ff9820 f0601c b43420 742020"),
    "energia": rampa("ffffff d0fcff 7cf0ff 34c8fc 1c90dc 1460a4"),
    "chmura": rampa("ffffff fff4f8 ffdcec f0b8dc cc90cc 9c6cb4"),
    "marmur": rampa("ffffff fff8fc f0e4f4 d4c0e4 a88cc8 78609c"),
    "czern": rampa("5c4878 443060 302048 221434 180c28 10061c"),
    "mgla": rampa("e8b4f4 cc92ea b076dc 985ecc 804aba 6a3aa6"),        # dalekie kolumny: jasne i blade
    "mgla_z": rampa("ffdcb0 f4bc9c dc9890 c07c94 a06498 804e92"),
    "chmura_d": rampa("ffd4ec eca8e4 cc84dc aa64cc 884cb8 6a3aa0"),    # obłoki w głębi
    "chmura_b": rampa("fff0f8 f8c4ec d88ce4 ae60d0 8442b4 5e2c94"),    # obłoki z przodu: fiolet, żeby biały napis był czytelny
    "dywan": rampa("ff9ca8 f45c74 d42c50 a41844 741238 480c2c"),
    "znak_z": rampa("ffe88c ffdc64 ffcc38 f8b828 e4a020 c88818"),      # znaki na tkaninie: złoto bez połysku, nie miga na fali
    "tk_granat": rampa("7898fc 5078f0 345cdc 284cc4 203ca4 182e80"),
    "tk_fiolet": rampa("c088fc a45cf4 8840e0 7030c4 5a24a4 441a80"),
    "bialy_t": rampa("ffffff fff6fc f4e6f4 e0cce8 c4aad8 a488c0"),
    "murawa": rampa("c8f070 98dc50 68c040 409c3c 287838 18542c"),
    "beton": rampa("a08cd8 8470c0 6854a4 503c88 3c2a6c 281a50"),       # trybuna wieczorem
    "sciag": rampa("fff0c0 ffd478 f4ac40 cc7c24 90501c 5c3018"),     # sznurek
}
NAZWY = list(RAMPY)


def jasniej(k, x):
    return tuple(a + (b - a) * x for a, b in zip(k, (255, 250, 240)))


def ciemniej(k, x):  # cień idzie w fiolet, a złoto w brąz: najmocniej gaśnie zieleń
    return tuple(a * (1 - x * w) for a, w in zip(k, (.74, 1.08, .62)))


def zywiej(k, x=1.2):  # barwy modeli gry są liczone pod światło gry; na obrazku mają być nasycone jak reszta sklepu
    s = .3 * k[0] + .59 * k[1] + .11 * k[2]
    return tuple(max(0, min(255, (s + (a - s) * x - 128) * 1.06 + 131)) for a in k)


def rampa_z(barwa):  # "RRGGBB" → rampa, w której ta barwa jest trzecia
    k = zywiej(tuple(int(barwa[i:i + 2], 16) for i in (0, 2, 4)))
    return tuple(tuple(int(round(v)) for v in q) for q in (jasniej(k, .5), jasniej(k, .24), k, ciemniej(k, .2), ciemniej(k, .4), ciemniej(k, .6)))


# ---------------------------------------------------------------- przekształcenia 4 × 4
def T(x=0, y=0, z=0):
    m = np.eye(4); m[:3, 3] = x, y, z
    return m


def S(x, y=None, z=None):
    return np.diag([x, x if y is None else y, x if z is None else z, 1.])


def _obr(i, j, kat):
    m = np.eye(4); c, s = math.cos(math.radians(kat)), math.sin(math.radians(kat))
    m[i, i] = m[j, j] = c; m[i, j], m[j, i] = -s, s
    return m


def Rx(k): return _obr(1, 2, k)   # dodatni: góra do patrzącego
def Ry(k): return _obr(2, 0, k)   # dodatni: przód w prawo patrzącego
def Rz(k): return _obr(0, 1, k)   # dodatni: przeciwnie do zegara


def zloz(*m):
    w = np.eye(4)
    for q in m:
        if q is not None:
            w = w @ q
    return w


# ---------------------------------------------------------------- kształty płaskie
def elipsa(x, y, rx, ry, n=10, od=0.0):
    return [(x + rx * math.cos(2 * math.pi * (i + od) / n), y + ry * math.sin(2 * math.pi * (i + od) / n)) for i in range(n)]


def lapa(r=1.0):
    """łapa w kole o promieniu r: poduszka i cztery palce"""
    pod = [(-.50, -.52), (-.22, -.62), (0, -.56), (.22, -.62), (.50, -.52), (.56, -.26), (.38, .02), (.18, .20), (-.18, .20), (-.38, .02), (-.56, -.26)]
    p = [[(x * r, y * r) for x, y in pod]]
    for x, y, a, b in ((-.64, .16, .17, .22), (-.26, .54, .18, .24), (.26, .54, .18, .24), (.64, .16, .17, .22)):
        p.append([(u * r, v * r) for u, v in elipsa(x, y, a, b, 8, .5)])
    return p


PIORUN = [(.10, 1.0), (-.58, -.10), (-.10, -.10), (-.34, -1.0), (.60, .22), (.10, .22), (.46, 1.0)]  # środek w (0, 0), wysokość 2


def serce(r=1.0, n=7):  # listek koniczyny: ostrze w (0, 0), do góry
    p = [(0, 0), (.62, .52)]
    p += [(.38 + .42 * math.cos(a), .86 + .40 * math.sin(a)) for a in np.linspace(-.55, 2.55, n)]
    return [(x * r, y * r) for x, y in p + [(0, 1.02)] + [(-x, y) for x, y in p[:0:-1]]]


class Bryly:
    def __init__(self):
        self.sc, self.nr = [], 0

    def nowa(self):
        self.nr += 1
        return self.nr

    def sciana(self, mat, pts, M=None, cz=None, swieci=False, uv=None, n=None):
        p = np.asarray(pts, float)
        if M is not None:
            p = p @ M[:3, :3].T + M[:3, 3]
        if n is None:
            q = np.roll(p, -1, 0)
            n = np.cross(p, q).sum(0)
        elif M is not None:
            n = M[:3, :3] @ np.asarray(n, float)
        d = np.linalg.norm(n)
        if d < 1e-12:
            return self
        self.sc.append((p, np.asarray(n) / d, mat, cz if cz is not None else self.nowa(), swieci, None if uv is None else np.asarray(uv, float)))
        return self

    def pudlo(self, mat, x0, x1, y0, y1, z0, z1, M=None, cz=None, bez="", wyp=0, **k):
        """bez: litery pomijanych ścian (g góra, d dół, l, p, f przód, t tył); mat: rampa albo słownik; wyp: odstęp wypustek na wierzchu"""
        cz = cz or self.nowa()
        m = mat if isinstance(mat, dict) else {}
        for zn, pts, wy, sz in (
                ("f", [(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], (x0, y0), (1, 0, 1)),
                ("t", [(x1, y0, z0), (x0, y0, z0), (x0, y1, z0), (x1, y1, z0)], (x0, y0), (1, 0, 1)),
                ("l", [(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)], (z0, y0), (0, 1, 1)),
                ("p", [(x1, y0, z1), (x1, y0, z0), (x1, y1, z0), (x1, y1, z1)], (z0, y0), (0, 1, 1)),
                ("g", [(x0, y1, z1), (x1, y1, z1), (x1, y1, z0), (x0, y1, z0)], (x0, z0), (1, 1, 0)),
                ("d", [(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], (x0, z0), (1, 1, 0))):
            if zn in bez:
                continue
            if zn in "ft":
                uv = [(p[0], p[1]) for p in pts]
            elif zn in "lp":
                uv = [(p[2], p[1]) for p in pts]
            else:
                uv = [(p[0], p[2]) for p in pts]
            self.sciana(m.get(zn, m.get("*")) if m else mat, pts, M, cz, uv=uv, **k)
        if wyp:
            nx, nz = max(1, int((x1 - x0) // wyp)), max(1, int((z1 - z0) // wyp))
            for i in range(nx):
                for j in range(nz):
                    q = zloz(T(x0 + (x1 - x0) * (i + .5) / nx, y1, z0 + (z1 - z0) * (j + .5) / nz))
                    self.walec(m.get("g", m.get("*")) if m else mat, wyp * .3, wyp * .22, 8, q if M is None else M @ q, bez_dna=True, **k)
        return self

    def walec(self, mat, r, h, n=16, M=None, cz=None, wierzch=None, spod=None, bez_dna=False, r2=None, od=.5, **k):
        """oś w górę od 0 do h; r2: promień u góry"""
        cz, r2 = cz or self.nowa(), r if r2 is None else r2
        k0, k1 = elipsa(0, 0, r, r, n, od), elipsa(0, 0, r2, r2, n, od)
        d0, d1 = [(x, 0, -z) for x, z in k0], [(x, h, -z) for x, z in k1]
        for i in range(n):
            j = (i + 1) % n
            self.sciana(mat, [d0[i], d0[j], d1[j], d1[i]], M, cz, uv=[(i, 0), (i + 1, 0), (i + 1, h), (i, h)], **k)
        if r2 > 1e-6:
            self.sciana(wierzch or mat, d1, M, cz, **k)
        if not bez_dna and r > 1e-6:
            self.sciana(spod or mat, d0[::-1], M, cz, **k)
        return self

    def obrotowa(self, mat, profil, n=16, M=None, cz=None, od=.5, **k):
        """profil: [(promień, y)] od dołu; mat może być listą (po jednym na pierścień)"""
        cz = cz or self.nowa()
        for a, ((r0, y0), (r1, y1)) in enumerate(zip(profil, profil[1:])):
            b = mat[a % len(mat)] if isinstance(mat, list) else mat
            k0, k1 = elipsa(0, 0, r0, r0, n, od), elipsa(0, 0, r1, r1, n, od)
            for i in range(n):
                j = (i + 1) % n
                p = [(k0[i][0], y0, -k0[i][1]), (k0[j][0], y0, -k0[j][1]), (k1[j][0], y1, -k1[j][1]), (k1[i][0], y1, -k1[i][1])]
                if r0 < 1e-6:
                    p = p[1:]
                elif r1 < 1e-6:
                    p = p[:3]
                self.sciana(b, p, M, cz, **k)
        return self

    def kula(self, mat, r, n=14, m=8, M=None, cz=None, **k):
        return self.obrotowa(mat, [(r * math.cos(a), r * math.sin(a)) for a in np.linspace(-math.pi / 2, math.pi / 2, m + 1)], n, M, cz, **k)

    def plyta(self, mat, wielokat, z0, z1, M=None, cz=None, bok=None, tyl=True, przod=None, **k):
        """wielokąt (przeciwnie do zegara patrząc z przodu) wyciągnięty od z0 do z1"""
        cz = cz or self.nowa()
        w = list(wielokat)
        if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(w, w[1:] + w[:1])) < 0:
            w = w[::-1]
        self.sciana(przod or mat, [(x, y, z1) for x, y in w], M, cz, uv=w, **k)
        if tyl:
            self.sciana(mat, [(x, y, z0) for x, y in w[::-1]], M, cz, uv=w[::-1], **k)
        for (x0, y0), (x1, y1) in zip(w, w[1:] + w[:1]):
            self.sciana(bok or mat, [(x0, y0, z0), (x1, y1, z0), (x1, y1, z1), (x0, y0, z1)], M, cz, **k)
        return self

    def moneta(self, r, gr, M=None, n=16, rant=.14, znak=True, obie=False, cz=None):
        """moneta z łapą: czoło w stronę patrzącego (+z), środek w (0, 0, 0)"""
        cz = cz or self.nowa()
        k0, k1 = elipsa(0, 0, r, r, n, .5), elipsa(0, 0, r * (1 - rant), r * (1 - rant), n, .5)
        w = gr * .16
        for i in range(n):
            j = (i + 1) % n
            a, b, c, d = k0[i], k0[j], k1[j], k1[i]
            self.sciana("zloto_c", [(*a, -gr / 2), (*b, -gr / 2), (*b, gr / 2), (*a, gr / 2)], M, cz, uv=[(i, 0), (i + 1, 0), (i + 1, 1), (i, 1)])
            for z, s in ((gr / 2, 1), (-gr / 2, -1)):
                self.sciana("zloto", [(*a, z), (*b, z), (*c, z), (*d, z)][::s], M, cz)
                self.sciana("zloto_c", [(*d, z), (*c, z), (*c, z - s * w), (*d, z - s * w)][::s], M, cz)
        for z, s in ((gr / 2 - w, 1), (-gr / 2 + w, -1)):
            self.sciana("zloto", [(*p, z) for p in k1][::s], M, cz)
            if znak and (s > 0 or obie):
                for p in lapa(r * .74):
                    self.plyta("zloto_l", [(x * s, y) for x, y in p], min(z, z + s * w * .8), max(z, z + s * w * .8), M, cz, bok="zloto_l")
        return self

    def kostki(self, pola, bok, M=None, mat="chmura", wypustki=0.0, cz=None):
        """pola: zbiór (x, y, z) albo słownik → rampa; każda warstwa w głąb to osobna część, więc jej brzeg dostaje światło"""
        baza = cz or self.nowa()
        self.nr = max(self.nr, baza + 200)
        for (x, y, z) in pola:
            m = pola[x, y, z] if isinstance(pola, dict) else mat
            for d, zn in (((0, 0, 1), "f"), ((0, 1, 0), "g"), ((0, -1, 0), "d"), ((-1, 0, 0), "l"), ((1, 0, 0), "p")):
                if (x + d[0], y + d[1], z + d[2]) not in pola:
                    q = {"f": [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)], "g": [(0, 1, 1), (1, 1, 1), (1, 1, 0), (0, 1, 0)], "d": [(0, 0, 0), (1, 0, 0), (1, 0, 1), (0, 0, 1)],
                         "l": [(0, 0, 0), (0, 0, 1), (0, 1, 1), (0, 1, 0)], "p": [(1, 0, 1), (1, 0, 0), (1, 1, 0), (1, 1, 1)]}[zn]
                    self.sciana(m, [((x + a) * bok, (y + b) * bok, (z + c) * bok) for a, b, c in q], M, baza + 100 + z)
        return self

    # ------------------------------------------------------------ modele gry z kostek
    def model(self, m, M=None, poza=None, pomin=("Zar",), przesun=None, bez=None):
        """model z modele/kostki_*.py; poza: {kość: (pochyl, w_bok, na_ramie)} stopnie wokół stawu, z dziedziczeniem po rodzicu (pochyl dodatni: góra do tyłu, przód do góry); przesun: {kość: (x, y, z)} w studach.
        Przód modelu (−Z) patrzy do patrzącego (+z), jego strona L jest po prawej. bez(kość, barwa): których ścianek nie rysować"""
        poza, przesun = poza or {}, przesun or {}
        obr = np.diag([-1., 1., -1., 1.])
        mac, staw = {}, {n: np.array(s) for n, _, s in m.kosci}
        for n, r, s in m.kosci:
            L = np.eye(4)
            if n in poza or n in przesun:
                a, b, c = poza.get(n, (0, 0, 0))
                L = zloz(T(*(np.array(s) + przesun.get(n, (0, 0, 0)))), Ry(b), Rx(a), Rz(c), T(*(-np.array(s))))
            mac[n] = mac.get(r, np.eye(4)) @ L
        cz = {}
        for n, r, s in m.kosci:
            if n in pomin:
                continue
            c = cz.setdefault(n if n != "Oczy" else "Glowa", self.nowa())
            Q = zloz(np.eye(4) if M is None else M, obr, mac[n], S(m.krok))
            for i, (q, d, b) in enumerate(m.czworokaty(n)):  # ścianki jednej barwy zachodzą na siebie w jednej płaszczyźnie; o włos od siebie nie rzucają na siebie cienia
                if bez and bez(n, b):
                    continue
                self.sciana(b, np.asarray(q, float) + np.asarray(d, float) * .004 * (i % 13), Q, c, swieci=n in m.neon, n=d)
        return self

    def rama(self, mat, x0, x1, y0, y1, z, cx, cy, r, gr, M=None, cz=None, n=20, wnetrze=None):
        """płaska płyta z okrągłym otworem (przód na z, ścianka otworu w głąb o gr)"""
        cz = cz or self.nowa()
        kat = sorted({2 * math.pi * i / n for i in range(n)} | {math.atan2(y - cy, x - cx) % (2 * math.pi) for x in (x0, x1) for y in (y0, y1)})

        def brzeg(a):
            c, s_ = math.cos(a), math.sin(a)
            t = min([(x - cx) / c for x in (x0, x1) if (x - cx) * c > 1e-9] + [(y - cy) / s_ for y in (y0, y1) if (y - cy) * s_ > 1e-9])
            return cx + c * t, cy + s_ * t
        for a, b in zip(kat, kat[1:] + [kat[0] + 2 * math.pi]):
            p, q = (cx + r * math.cos(a), cy + r * math.sin(a)), (cx + r * math.cos(b), cy + r * math.sin(b))
            u, v = brzeg(a), brzeg(b)
            self.sciana(mat, [(*p, z), (*u, z), (*v, z), (*q, z)], M, cz, n=(0, 0, 1))
            self.sciana(wnetrze or mat, [(*p, z - gr), (*p, z), (*q, z), (*q, z - gr)], M, cz)
        return self

    # ------------------------------------------------------------ zapis dla Blendera
    def zapisz(self, plik, W, H, kat=0, wys=0, k=8, skala=1.0, srodek=None, dal=None, na_dole=None, zapas=2.0, dopasuj=False):
        """W × H: płótno w pikselach rysunku, k: próbki na piksel, skala: jednostek sceny na piksel; dopasuj: sama dobiera skalę, żeby rzecz zmieściła się z zapasem.
        srodek: punkt sceny (przed kamerą) w środku płótna, domyślnie środek rzeczy. dal: lekka perspektywa (odległość oka w promieniach)."""
        a, h = math.radians(kat), math.radians(wys)
        przod = np.array([math.sin(a) * math.cos(h), math.sin(h), math.cos(a) * math.cos(h)])
        prawo = np.cross((0, 1, 0), przod); prawo /= np.linalg.norm(prawo)
        R = np.stack([prawo, np.cross(przod, prawo), przod])
        dl = np.array([len(s[0]) for s in self.sc])
        v = np.concatenate([s[0] for s in self.sc]) @ R.T
        n = np.array([s[1] for s in self.sc]) @ R.T
        if dal:
            c = np.asarray(srodek if srodek is not None else (0, 0, 0), float) @ R.T if srodek is not None else (v.min(0) + v.max(0)) / 2
            d = dal * np.linalg.norm(v - c, axis=1).max() if dal < 100 else dal
            v = c + (v - c) * (d / (d - (v - c)[:, 2]))[:, None]
        lo, hi = v.min(0), v.max(0)
        if dopasuj:
            skala = max((hi[0] - lo[0]) / (W - 2 * zapas), (hi[1] - lo[1]) / (H - 2 * zapas))
        s = np.asarray(srodek, float) @ R.T if srodek is not None else (lo + hi) / 2
        x0, y0 = s[0] - W * skala / 2, s[1] + H * skala / 2
        if na_dole is not None:  # najniższy punkt rzeczy na tylu pikselach od dołu płótna
            y0 = lo[1] + (H - na_dole) * skala
        mats = sorted({q[2] for q in self.sc})
        uvA = np.zeros((len(self.sc), 2, 3))
        pocz = np.cumsum(dl) - dl
        for i, q in enumerate(self.sc):
            if q[5] is not None:
                p = v[pocz[i]:pocz[i] + dl[i], :2]
                try:
                    uvA[i] = np.linalg.lstsq(np.c_[p, np.ones(len(p))], q[5], rcond=None)[0].T
                except np.linalg.LinAlgError:
                    pass
        wid = np.einsum("ij,ij->i", n, np.tile([0, 0, 1.], (len(n), 1)))
        pl = np.array([v[a:a + b].mean(0) for a, b in zip(pocz, dl)])
        os.makedirs(os.path.dirname(plik), exist_ok=True)
        np.savez(plik, v=v.astype(np.float32), dl=dl.astype(np.int32), n=n.astype(np.float32), srodki=pl.astype(np.float32), mat=np.array([mats.index(q[2]) for q in self.sc], np.int32),
                 cz=np.array([q[3] for q in self.sc], np.int32), swieci=np.array([q[4] for q in self.sc]), mats=np.array(mats), uvA=uvA.astype(np.float32), wid=wid.astype(np.float32),
                 W=W, H=H, k=k, skala=skala, x0=x0, y0=y0)
        return skala
