# -*- coding: utf-8 -*-
"""Zwierzaki i kapsuła krainy SKY OLYMPUS z małych kostek (styl MIX): golab, baran, lewek, hydra, kirin, kapsula_olimp.
Wzory: dolny rząd arkusza mix18_zwierzaki i szósta kapsuła z mix19_rzeczy. Układ i zasady jak w kostki_krol.py i kostki_kapsuly.py.

python -B modele/kostki_olimp.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:kirin zwierzak:hydra:ruby kapsula:olimp:0.6

ZNAK KRAINY: złoto i spirala z greckiego meandra (spirala()): na chmurze gołębia, w grzywie lwa, na bokach i w grzywie kirina, na kapsule.
RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): cztery pierwsze litery Noga, Ucho, Ogon, Skrz; Oczy… stoi sztywno na rodzicu.
UchoGlowaL, UchoGlowaP: boczne głowy hydry, każda razem ze swoją szyją. OgonOrbita: aureola kirina. Ogon1 … Ogon4: loki jego ogona, falują jeden po drugim.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import pary, zywa  # noqa: E402
from kostki_kapsuly import plaskie, wspolne, zapisz  # noqa: E402
from kostki_kosmos import POCHYL, PRZECHYL  # noqa: E402
from kostki_krol import Krol, odbij  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_wulkan import buzka  # noqa: E402
from kostki_zwierzaki import LINIA, PYSZCZEK, buzia  # noqa: E402
from woksele import ton  # noqa: E402

ZL = zywa("ffec94 ffd858 fcbc2c e09418 ac6818 7c4820")
SNIEZNY = zywa("ffffff fdf9ff f6eefa dcd0ea bcacd2 9486b2")
CHMURA = zywa("f0f8ff dceeff c0deff 98c0f4 749cd8 5478b0")
WELNA = zywa("fffcf4 fff4e8 fce8da e4ccbe c0a49a 948080")
KOPYTO_C = zywa("a498ac 887c90 6c6074 544a5e 40384a 302a3a")
MARMUR = zywa("ffffff fbf8ff f0ebf8 d6cde4 b2a6c8 8c82a8")
LWIA = zywa("fff0d6 ffe4c0 fcd2a4 e4b084 bc8a68 8c6652")
UCHO_L = "F09070"
MIETA_H = zywa("ccffe8 a8f8d4 80e4bc 58c8a4 3a9c8a 2c706c")
MORSKA = zywa("84e0c4 60c8b0 44ac98 348c84 2a6c6e 20505a")
BRZUCH_H = zywa("fffcf0 fff4e0 faeaD0 dcc8b0 b8a494 8c7c7c")
GRZ = zywa("b0e4ff 88d0ff 5cb4fc 4094ec 3074c8 28569c")
GRZ_J = zywa("dcf4ff bce6ff 94d2ff 6cb4f4 4c8ed4 3c6ca4")
# co świeci, ma gotowe barwy zamiast ramp
SW_1, SW_2, SW_N = "FFF0A0", "FFCC30", "D4F8FF"


class Olimp(Krol):
    def plat(self, k, sciana, a0, a1, v0, v1, g, barwa):
        """prostokąt tuż nad ścianką g. a: od lewej patrzącego (przod: −x, tyl: x, lewo: z, prawo: −z), v: wysokość; gora: a = x, v = z"""
        e = .08
        q = {"przod": [(-a0, v0, g - e), (-a1, v0, g - e), (-a1, v1, g - e), (-a0, v1, g - e)], "tyl": [(a0, v0, g + e), (a1, v0, g + e), (a1, v1, g + e), (a0, v1, g + e)],
             "lewo": [(g - e, v0, a0), (g - e, v0, a1), (g - e, v1, a1), (g - e, v1, a0)], "prawo": [(g + e, v0, -a0), (g + e, v0, -a1), (g + e, v1, -a1), (g + e, v1, -a0)],
             "gora": [(a0, g + e, v1), (a1, g + e, v1), (a1, g + e, v0), (a0, g + e, v0)]}[sciana]
        self.nakl.setdefault(k, []).append((q, SCIANY[sciana], ton(barwa)))
        return self

    def spirala(self, k, sciana, a, v, g, px, barwa, odwrot=False, ogon=True):
        """rowek meandra 5 × 5 pól po px kostek; a, v: lewy górny róg patrzącego; odwrot: w lustrze; ogon: z lewym bokiem do samego dołu"""
        for x0, x1, y0, y1 in ((0, 5, 0, 1), (0, 1, 1, 5 if ogon else 4), (4, 5, 1, 4), (2, 4, 3, 4), (2, 3, 2, 3)):
            if odwrot:
                x0, x1 = 5 - x1, 5 - x0
            self.plat(k, sciana, a + x0 * px, a + x1 * px, v - y1 * px, v - y0 * px, g, barwa)
        return self

    def lisc(self, k, s, kat, dl, r, gr, barwa, pochyl=0):
        """liść wawrzynu jak na arkuszu: sześciokątna płytka z nerwem (jaśniejsza i ciemniejsza połowa). s: nasada, kat: od pionu w stronę +x (stopnie), pochyl: czubek do tyłu, r: pół szerokości"""
        a, c, h = math.radians(pochyl), math.radians(-kat), gr / 2

        def kr(p, o=(0, 0, 0)):
            x, y, z = p
            y, z = y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a)
            x, y = x * math.cos(c) - y * math.sin(c), x * math.sin(c) + y * math.cos(c)
            return x + o[0], y + o[1], z + o[2]
        w = self.nakl.setdefault(k, [])
        for q in (-1, 1):
            pkt = [(0, 0), (q * r, dl * .3), (q * r, dl * .62), (0, dl)]
            jas = -.6 if q * math.cos(c) < 0 else .5  # lewa połowa patrzącego na przód jest po stronie +x
            for zz, d in ((-h, (0, 0, -1)), (h, (0, 0, 1))):
                rogi = [kr((x, y, zz), s) for x, y in pkt]
                w.append((rogi if q * d[2] > 0 else rogi[::-1], kr(d), ton(barwa, -jas)))
            for (x0, y0), (x1, y1) in zip(pkt, pkt[1:]):
                n = kr((q * (y1 - y0), -q * (x1 - x0), 0))
                l = math.sqrt(sum(e * e for e in n))
                n = tuple(e / l for e in n)
                rogi = [kr(p, s) for p in ((x0, y0, -h), (x1, y1, -h), (x1, y1, h), (x0, y0, h))]
                w.append((rogi if q > 0 else rogi[::-1], n, ton(barwa, -1 if n[1] > .3 else 1 if n[1] < -.3 else .4)))
        return self

    def wyzej(self, k, dy):
        self.pola[k] = {(x, y + dy, z): b for (x, y, z), b in self.pola[k].items()}
        self.sciany[k] = {((x, y + dy, z), d): b for ((x, y, z), d), b in self.sciany[k].items()}
        self.nakl[k] = [([(x, y + dy, z) for x, y, z in r], d, b) for r, d, b in self.nakl.get(k, [])]
        self.kosci = [(n, r, (s[0], s[1] + dy * self.krok, s[2]) if n == k else s) for n, r, s in self.kosci]
        return self

    def klab(self, k, barwa, x0, x1, y0, y1, z0, z1):
        """kłąb chmury: klocek bez krawędzi widzianych od przodu i z boku"""
        return self.pudlo(k, barwa, x0 + 1, x1 - 1, y0, y1, z0, z1).pudlo(k, barwa, x0, x1, y0 + 1, y1 - 1, z0, z1)

    def z_boku(self, k, wiersze, klucz, x0, x1, y, z):
        """obrazek z kostek ustawiony bokiem: z rośnie w prawo, y: górny brzeg"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn != ".":
                    self.pudlo(k, klucz[zn], x0, x1, y - r - 1, y - r, z + c, z + c + 1)
        return self


def golab():
    """śnieżny gołąb na własnej chmurce z meandrem: złoty wieniec z liści, rozłożone skrzydła z klocków piór"""
    m = Olimp(.115)
    m.kosc("Tulow", "", (0, .95, 0)).kosc("Glowa", "Tulow", (0, 1.4, -.05))
    pary(m, ("Ucho#", "Glowa", (.7, 1.95, -.2)), ("Skrz#", "Tulow", (.5, 1.2, 0)), ("Noga#1", "Tulow", (.25, .68, -.25)))
    m.kosc("Ogon", "Tulow", (0, .95, .35)).kosc("OczyChmura", "Tulow")
    # chmurka: płaska bryła i lżejsze kłęby z rowkiem meandra
    J = (CHMURA, 1.2)
    m.klab("OczyChmura", CHMURA, -9, 9, 0, 5, -4, 4).pudlo("OczyChmura", CHMURA, -5, 5, 1, 5, -6, 6)
    m.klab("OczyChmura", J, -4, 4, 0, 5, -8, -5).klab("OczyChmura", J, 4, 10, 0, 4, -6, -3).klab("OczyChmura", J, -10, -4, 0, 5, -6, -3)
    m.klab("OczyChmura", J, -8, -2, 1, 6, 4, 7).klab("OczyChmura", J, 0, 7, 0, 5, 4, 7).klab("OczyChmura", J, 7, 11, 1, 5, -2, 3).klab("OczyChmura", J, -11, -7, 1, 4, -2, 3)
    R = (CHMURA, 3.4)
    m.spirala("OczyChmura", "przod", -2, 4.4, -8, .8, R).spirala("OczyChmura", "przod", 5.4, 4, -6, .64, R, True, False).spirala("OczyChmura", "przod", -8.4, 3.3, -6, .55, R, False, False)
    m.spirala("OczyChmura", "tyl", 1.8, 4, 7, .65, R).spirala("OczyChmura", "tyl", -6.6, 5, 7, .65, R, True, False)
    for s, g in (("lewo", -11), ("prawo", 11)):
        m.spirala("OczyChmura", s, -.8 if g < 0 else -1.8, 3.6 if g < 0 else 4.5, g, .5, R, g > 0, False)
    m.pudlo("NogaL1", ZL, -4, -1, 5, 6, -5, -1).plat("NogaL1", "przod", 2.3, 2.7, 5, 6, -5, (ZL, 4))
    m.lustro("NogaL1", "NogaP1").plat("NogaP1", "przod", -2.7, -2.3, 5, 6, -5, (ZL, 4))
    m.pudlo("Tulow", SNIEZNY, -4, 4, 6, 12, -4, 4).pudlo("Tulow", SNIEZNY, -5, 5, 7, 11, -3, 3)
    m.pudlo("Glowa", SNIEZNY, -6, 6, 12, 21, -6, 4).pudlo("Glowa", SNIEZNY, -5, 5, 21, 22, -5, 3).pudlo("Glowa", SNIEZNY, -5, 5, 11, 12, -5, 3)
    buzia(m, 17, -6, (SNIEZNY, 3.6), usta=None, x=3)
    m.klocek("Glowa", ZL, -1.5, 1.5, 14, 16.2, -8.2, -6).klocek("Glowa", (ZL, 3), -.9, .9, 12.9, 14, -7.4, -6)
    # wieniec: obręcz dookoła tyłu głowy, na niej liście
    m.klocek("Glowa", (ZL, 2.8), -6.5, 6.5, 18.2, 19.4, -4.4, 4.5)
    m.klocek("UchoL", (ZL, 3), -6.9, -6.1, 15.4, 20.6, -4.8, -3.8).klocek("UchoL", (ZL, 3), -6.6, -4.4, 20.6, 21.5, -4.8, -3.8)
    for i, (x, y, kat, dl) in enumerate(((-6.7, 15.8, -78, 4.8), (-6.7, 18, -48, 5.2), (-6.5, 20.8, -18, 5.4), (-4.9, 21.2, 14, 5.4), (-4.4, 20.9, 58, 4.6))):
        m.lisc("UchoL", (x, y, -4.3 - .12 * (i % 2)), kat, dl, 1.35, 1.5 + .3 * (i % 2), (ZL, 1.5 if i % 2 else 2.3))
    for x, y, q, kat, b in ((-6.9, 18.8, 1, 0, 1.6), (-3.6, 18.8, 4.9, -52, 1.6), (-3.6, 18.8, 4.9, 180 + 52, 2.3), (-.4, 18.8, 5.1, -52, 2.3)):
        m.lisc("UchoL", (x, y, q), kat, 3.6, 1.1, 1.0, (ZL, b))
    odbij(m, "UchoL")
    # skrzydło: klocki piór 2 × 2, co drugi wystaje
    for c, (y0, y1) in enumerate(((6, 12), (7, 13), (8, 14), (10, 16), (13, 17))):
        for i, y in enumerate(range(y1 - 2, y0 - 1, -2)):
            w = (c + i) % 2
            m.pudlo("SkrzL", (SNIEZNY, 1.6 if w else 2.7), -7 - 2 * c, -5 - 2 * c, y, y + 2, -2 if w else -1, 2 if w else 1)
    para(m, "SkrzL")
    for n, s in (("SkrzL", -1), ("SkrzP", 1)):
        m.obroc(n, 0, -s * 18, 0, (s * 5, 10, 0))
    m.pudlo("Ogon", SNIEZNY, -2, 2, 7, 10, 4, 6).pudlo("Ogon", (SNIEZNY, 2.6), -3, 3, 6, 9, 6, 9).pudlo("Ogon", SNIEZNY, -3, -1, 6, 8, 9, 11).pudlo("Ogon", SNIEZNY, 1, 3, 6, 8, 9, 11).pudlo("Ogon", SNIEZNY, -1, 1, 6, 8, 9, 12)
    return m.srodkuj(-1)


ROG = ("...#######...", ".##########..", "############.", "#####ddd#####", "####ddddd####", "###dd####d###", "###d#####d###", "....##d##d###", "....##dddd###", "....###dd####", "....########.", ".....######..")


def baran():
    """wielkie zakręcone rogi ze złota, kremowe runo z klocków, złote obręcze nad kopytami"""
    m = Olimp(.112)
    m.kosc("Tulow", "", (0, .95, .3)).kosc("Glowa", "Tulow", (0, 1.5, -.35))
    pary(m, ("Ucho#", "Glowa", (.68, 1.85, -.6)), ("OczyRog#", "Glowa", (.6, 2.3, -.5)), ("Noga#1", "Tulow", (.4, .62, -.25)), ("Noga#2", "Tulow", (.4, .62, .75)))
    m.kosc("Ogon", "Tulow", (0, 1.2, 1.15))
    m.pudlo("Tulow", (WELNA, 3.1), -6, 6, 5, 14, -4, 10)
    # kłęby runa na bokach, zadzie, piersi i grzbiecie, w szachownicę
    for r, y in enumerate((5, 8, 11)):
        for j in range(4):
            z = -5 + 4 * j + (2 if r % 2 else 0)
            for a, b in ((-7, -6), (6, 7)):
                m.pudlo("Tulow", (WELNA, 1.3), a, b, y, y + 3, z, min(z + 3, 11))
        for j in range(3):
            x = -5 + 4 * j - (1 if r % 2 else 0)
            m.pudlo("Tulow", (WELNA, 1.3), max(x, -6), x + 3, y, y + 3, 10, 11)
            m.pudlo("Tulow", (WELNA, 1.3), max(x, -6), x + 3, y, y + 3, -5, -4)
    for r, z in enumerate((-1, 3, 7)):
        for x in ((-5, -1, 3) if r % 2 else (-6, -2, 2)):
            m.pudlo("Tulow", (WELNA, 1.3), x, x + 3, 14, 15, z, z + 3)
    m.pudlo("Glowa", WELNA, -6, 6, 12, 21, -10, -2).pudlo("Glowa", WELNA, -5, 5, 11, 12, -9, -3)
    buzia(m, 17, -10, (WELNA, 4), x=3)
    # czupryna z klocków
    m.pudlo("Glowa", (WELNA, 2.8), -5, 5, 20, 23, -10, -1)
    for x0, x1, y0, y1, z0, z1 in ((-2, 2, 19, 23, -12, -8), (-5, -2, 20, 23, -11, -8), (2, 5, 20, 23, -11, -8), (-2, 2, 23, 25, -10, -6), (-3, 1, 23, 24, -6, -2)):
        m.pudlo("Glowa", (WELNA, 1.4), x0, x1, y0, y1, z0, z1)
    m.pudlo("UchoL", WELNA, -10, -6, 13, 16, -8, -5)
    # róg: ślimak z klocków, w środku ciemniejsze dno
    for r, w in enumerate(ROG):
        for c, zn in enumerate(w):
            if zn != ".":
                x, y = -4 - c, 26 - r
                b = (ZL, 2 if zn == "#" else 4.6)
                m.pudlo("OczyRogL", b, x, x + 1, y, y + 1, -8 if zn == "#" else -7, -4 if zn == "#" else -5)
    para(m, "UchoL", "OczyRogL")
    for n, s in (("OczyRogL", -1), ("OczyRogP", 1)):
        m.obroc(n, 0, -s * 32, 0, (s * 5, 20, -6))
    for n, z in (("NogaL1", -4), ("NogaL2", 6)):
        m.pudlo(n, WELNA, -5, -2, 3, 6, z, z + 3).pudlo(n, KOPYTO_C, -5, -2, 0, 2, z, z + 3).klocek(n, ZL, -5.4, -1.6, 2, 3.6, z - .4, z + 3.4)
        m.plat(n, "przod", 3.3, 3.7, 0, 2, z, (KOPYTO_C, 4))
    odbij(m, "NogaL1", "NogaL2")
    m.pudlo("Ogon", (WELNA, 1.3), -2, 2, 9, 13, 11, 13).pudlo("Ogon", (WELNA, 1.3), -1, 1, 10, 12, 13, 14)
    return m.srodkuj(-1)


def lewek():
    """lew ze świątyni: grzywa z marmurowych bloków z meandrem i złotymi płytami, szarfa togi, kita jak złota gałka"""
    m = Olimp(.116)
    m.kosc("Tulow", "", (0, .8, .3)).kosc("Glowa", "Tulow", (0, 1.35, -.2))
    pary(m, ("Ucho#", "Glowa", (.6, 2.3, -.6)), ("Noga#1", "Tulow", (.42, .7, -.35)), ("Noga#2", "Tulow", (.5, .45, .85)))
    m.kosc("Ogon", "Tulow", (0, .45, 1.2))
    # siedzi: wysoka pierś, niski zad
    m.pudlo("Tulow", LWIA, -5, 5, 3, 13, -4, 3).pudlo("Tulow", LWIA, -5, 5, 1, 8, 3, 9).pudlo("Tulow", LWIA, -4, 4, 8, 10, 2, 6)
    # głowa i uszy
    m.pudlo("Glowa", LWIA, -6, 6, 10, 19, -9, -2).pudlo("Glowa", LWIA, -5, 5, 9, 10, -8, -2).pudlo("Glowa", LWIA, -5, 5, 19, 20, -8, -2)
    buzia(m, 16, -9, (LWIA, 4), x=3)
    m.pudlo("UchoL", LWIA, -7, -3, 19, 22, -7, -5).pudlo("UchoL", LWIA, -6, -4, 22, 23, -7, -5)
    m.obraz("UchoL", "przod", 4, 21, ["rr", "rr"], {"r": UCHO_L})
    # grzywa: schodki z bloków marmuru
    M1, M2 = (MARMUR, 1.4), (MARMUR, 2.2)
    m.pudlo("Glowa", M2, -9, 9, 9, 21, -4, 3).pudlo("Glowa", M1, -7, 7, 21, 24, -4, 3).pudlo("Glowa", M2, -4, 4, 24, 26, -4, 3).pudlo("Glowa", M1, -7, 7, 7, 9, -4, 2)
    for a, b in ((-11, -9), (9, 11)):
        m.pudlo("Glowa", M1, a, b, 11, 19, -3, 2)
    m.pudlo("Glowa", M1, -7, 7, 9, 22, 3, 5).pudlo("Glowa", M2, -4, 4, 11, 20, 5, 7)
    for s in (-1, 1):
        for x0, x1, y0, y1, z0, z1 in ((9, 10, 19, 21, -4, 0), (9, 10, 9, 11, -2, 3), (7, 8, 21, 23, -3, 2), (11, 12, 12, 18, -3, 2), (7, 9, 12, 16, 3, 4), (7, 8, 17, 20, 3, 5)):
            m.pudlo("Glowa", (MARMUR, 1), *sorted((s * x0, s * x1)), y0, y1, z0, z1)
    R = (MARMUR, 3.6)
    for u in (-8.6, 5.6):  # meandry z przodu, na bokach i z tyłu
        m.spirala("Glowa", "przod", u + (0 if u < 0 else .2), 10.8 + 1.8, -4, .55, R, u < 0, False)
        m.spirala("Glowa", "przod", -6.6 if u < 0 else 3.8, 23.6, -4, .55, R, u < 0, False)
    for s, g, u in (("lewo", -12, -2.6), ("prawo", 12, -1.6)):
        m.spirala("Glowa", s, u, 17.2, g, .85, R, g > 0)
    m.spirala("Glowa", "tyl", -2.5, 18, 7, 1, R)
    for u in (-6.6, 4.2):
        m.spirala("Glowa", "tyl", u, 21, 5, .5, R, u > 0, False)
    # złote płyty: wypukła rama z oczkiem w środku
    def plyta(x, y, h, z):
        m.klocek("Glowa", ZL, x - h, x + h, y - h, y + h, z - 1.6, z)
        for q, b in ((.55, (ZL, 3.8)), (.27, (ZL, .8))):
            m.plat("Glowa", "przod", -x - h * q, -x + h * q, y - h * q, y + h * q, z - 1.6 - (.55 - q) * .3, b)
    plyta(0, 22.6, 2.9, -4.6), plyta(-9, 15, 2.4, -3.6), plyta(9, 15, 2.4, -3.6)
    for k in ("Glowa", "Oczy", "UchoL"):  # głowa o dwie kostki wyżej, żeby było widać togę
        m.wyzej(k, 2)
    # toga: szarfa od prawego ramienia patrzącego w dół, dookoła boku; złote guzy na ramionach
    for i in range(10):
        y = 3.6 + .62 * i
        m.klocek("Tulow", (MARMUR, 1.4 if i % 2 else 2), 5 - i - 1, 5 - i, y, y + 3.2, -5, -4)
    m.klocek("Tulow", MARMUR, 5, 5.8, 3.2, 6, -5, 6).klocek("Tulow", MARMUR, -5.8, -5, 8.6, 11.6, -5, 3.6)
    for x in (-4.4, 4.4):
        m.klocek("Tulow", ZL, x - 1.6, x + 1.6, 7.2, 10.4, -6.2, -4).klocek("Tulow", ZL, x - 1, x + 1, 6.6, 11, -6.2, -4)
        m.plat("Tulow", "przod", -x - .9, -x + .9, 7.9, 9.7, -6.2, (ZL, 3.8)).plat("Tulow", "przod", -x - .45, -x + .45, 8.35, 9.25, -6.35, (ZL, .8))
    # łapy: przednie proste ze złotą obręczą, tylne podwinięte
    m.pudlo("NogaL1", LWIA, -5, -2, 1, 7, -5, -2).pudlo("NogaL1", (LWIA, 1.5), -6, -2, 0, 2, -7, -2).klocek("NogaL1", ZL, -5.5, -1.5, 2.2, 3.9, -5.5, -1.5)
    m.pudlo("NogaL2", LWIA, -7, -4, 0, 6, 4, 9).pudlo("NogaL2", (LWIA, 1.5), -7, -4, 0, 2, 1, 5)
    for u in (3.2, 4.5):
        m.plat("NogaL1", "przod", u, u + .3, 0, 1.4, -7, (LWIA, 4.4))
    m.plat("NogaL2", "przod", 5.4, 5.7, 0, 1.4, 1, (LWIA, 4.4))
    m.przesun("NogaL1", -.1, 0, -.1).przesun("NogaP1", .1, 0, -.1)
    para(m, "UchoL")
    odbij(m, "NogaL1", "NogaL2")
    m.pudlo("Ogon", LWIA, -1, 1, 2, 4, 9, 13).pudlo("Ogon", LWIA, -1, 1, 4, 8, 11, 13)
    m.pudlo("Ogon", ZL, -2, 2, 8, 13, 10, 14).pudlo("Ogon", ZL, -3, 3, 9, 12, 10, 14).pudlo("Ogon", ZL, -2, 2, 9, 12, 9, 15)
    for s, g in (("lewo", -3), ("prawo", 3)):
        m.spirala("Ogon", s, 10.7 if g < 0 else -13.3, 11.8, g, .52, (ZL, 4), g > 0, False)
    return m.srodkuj(-1)


def hydra():
    """mała hydra: trzy głowy na długich szyjach, złote obręcze i grzebyki, kremowe brzuszki; każda głowa kiwa się po swojemu"""
    m = Olimp(.107)
    m.kosc("Tulow", "", (0, .75, .3)).kosc("Glowa", "Tulow", (0, 1.25, -.1))
    pary(m, ("UchoGlowa#", "Tulow", (.6, 1.1, -.15)))
    m.kosc("OczyL", "UchoGlowaL", (-.9, 2, -.8), stale=True).kosc("OczyP", "UchoGlowaP", (.9, 2, -.8), stale=True)
    pary(m, ("Noga#1", "Tulow", (.5, .6, -.3)), ("Noga#2", "Tulow", (.5, .6, .85)))
    m.kosc("Ogon", "Tulow", (0, .6, 1.1)).kosc("OczyKlejnot", "Tulow", neon=True)
    m.pudlo("Tulow", MIETA_H, -6, 6, 3, 10, -4, 9).pudlo("Tulow", MIETA_H, -5, 5, 10, 11, -4, 7).pudlo("Tulow", MIETA_H, -8, 8, 7, 11, -4, 2)
    m.bryla("Tulow", lambda x, y, z: (BRZUCH_H, 1.6 if int(y) // 2 % 2 else 2.5), -3, 3, 3, 11, -5, -4)
    m.maluj("Tulow", MORSKA, lambda x, y, z: y > 10 and z > 2 and abs(x) < 2)

    def glowa(k, sx, y0, dl, r, z):  # szyja od y0 wysoka na dl i głowa szeroka na 2r
        m.pudlo(k, MORSKA, sx - 2, sx + 2, y0, y0 + dl, z, z + 4)
        m.bryla(k, lambda x, y, q: (BRZUCH_H, 1.6 if int(y) // 2 % 2 else 2.5), sx - 2, sx + 2, y0, y0 + dl, z - 1, z)
        y = y0 + dl
        m.pudlo(k, MIETA_H, sx - r, sx + r, y, y + 7, z - 5, z + 3).pudlo(k, MIETA_H, sx - r + 1, sx + r - 1, y - 1, y, z - 4, z + 2).pudlo(k, MIETA_H, sx - r + 1, sx + r - 1, y + 7, y + 8, z - 4, z + 2)
        m.pudlo(k, MIETA_H, sx - 2, sx + 2, y + 8, y + 9, z - 2, z + 3)
        for a in (sx - r - 1, sx + r):  # płetwy uszu
            m.pudlo(k, (MIETA_H, 3), a, a + 1, y + 2, y + 6, z, z + 4)
        m.pudlo(k, ZL, sx - 1, sx + 1, y + 8, y + 10, z - 4, z - 2).pudlo(k, ZL, sx - 1, sx + 1, y + 9, y + 11, z - 1, z + 1).pudlo(k, ZL, sx - 1, sx + 1, y + 6, y + 8, z + 3, z + 4)
        m.pudlo(k, ZL, sx - 1, sx + 1, y + 1, y + 3, z + 4, z + 5)
        return y
    m.klocek("OczyKlejnot", "5CF0FF", -1.1, 1.1, 10.8, 12.9, -6, -5.4)
    y = glowa("Glowa", 0, 11, 8, 5, -3)
    buzia(m, y + 5, -8, (MIETA_H, 4), x=2)
    m.klocek("Tulow", ZL, -3.2, 3.2, 10.6, 13, -5.4, 2)
    for s, n in ((-1, "L"), (1, "P")):
        k, o, sx = "UchoGlowa" + n, "Oczy" + n, 6 * s
        y = glowa(k, sx, 10, 6, 4, -4)
        buzka(m, k, o, sx, y + 5, -9, (MIETA_H, 4), -9, x=1)
        m.klocek(k, ZL, sx - 2.8, sx + 2.8, 10.4, 12.8, -6, 1)
        for q in (k, o):
            m.obroc(q, 0, -s * 8, -s * 20, (sx, 9, -2))
    for n, z in (("NogaL1", -5), ("NogaL2", 5)):
        m.pudlo(n, MIETA_H, -7, -3, 1, 6, z, z + 4).pudlo(n, (MIETA_H, 2.6), -7, -3, 0, 1, z, z + 4)
        for x in (-7, -5):
            m.klocek(n, BRZUCH_H, x + .1, x + 1.8, 0, 2, z - 1, z)
        m.przesun(n, -.1).przesun(n.replace("L", "P"), .1)
    odbij(m, "NogaL1", "NogaL2")
    m.pudlo("Ogon", MIETA_H, -3, 3, 3, 8, 9, 12).pudlo("Ogon", MIETA_H, -2, 2, 2, 6, 12, 15).pudlo("Ogon", MIETA_H, -1, 1, 2, 5, 15, 17).pudlo("Ogon", MIETA_H, -1, 1, 4, 8, 16, 18)
    for y, z in ((8, 9), (6, 12), (8, 16)):
        m.pudlo("Ogon", ZL, -1, 1, y, y + 2, z, z + 2)
    return m.srodkuj(-3)


AUREOLA_K = (0, 31.5, -8)
POROZE = ("...##......", "...##....##", "...##....##", "...##...###", "...##..###.", "...######..", "...####....", "..###......", ".###.......", "###........")


def kirin():
    """najlepszy z krain: niebiańska grzywa i wielki ogon z loków chmury, złote poroże ze świecącymi końcami, spirale na bokach, aureola, która krąży nad czołem, obłoki pod kopytami"""
    m = Olimp(.113)
    m.kosc("Tulow", "", (0, 1.05, .3)).kosc("Glowa", "Tulow", (0, 1.5, -.3))
    pary(m, ("Ucho#", "Glowa", (.7, 2.4, -.35)), ("Noga#1", "Tulow", (.4, .8, -.3)), ("Noga#2", "Tulow", (.4, .8, .85)))
    m.kosc("OgonGrzywa", "Glowa", (0, 2.4, .2)).kosc("OgonOrbita", "Glowa", tuple(q * m.krok for q in AUREOLA_K), neon=True).kosc("OczyPoroze", "Glowa").kosc("OczyKonce", "Glowa", neon=True)
    m.kosc("OczyZnaki", "Tulow", neon=True).kosc("OczyZnakiG", "OgonGrzywa", neon=True)
    m.pudlo("Tulow", SNIEZNY, -5, 5, 6, 13, -4, 9).pudlo("Tulow", SNIEZNY, -4, 4, 8, 16, -5, 1)
    m.pudlo("Glowa", SNIEZNY, -6, 6, 15, 25, -10, 0).pudlo("Glowa", SNIEZNY, -5, 5, 25, 26, -9, 0)
    buzia(m, 21, -10, (SNIEZNY, 3.6), usta=None, x=3)
    # pysk z uśmiechem
    m.pudlo("Glowa", (SNIEZNY, 1.5), -4, 4, 15, 19, -13, -10).pudlo("Glowa", (SNIEZNY, 1.5), -3, 3, 19, 20, -12, -10)
    for a in (-2.6, 1.9):
        m.plat("Glowa", "przod", a, a + .7, 17.6, 18.3, -13, (SNIEZNY, 4.6))
    for a0, a1, v0, v1 in ((-1.6, -1, 16.4, 17.2), (1, 1.6, 16.4, 17.2), (-1.2, 1.2, 15.8, 16.4)):
        m.plat("Glowa", "przod", a0, a1, v0, v1, -13, LINIA)
    m.pudlo("UchoL", SNIEZNY, -10, -6, 19, 22, -4, -2).pudlo("UchoL", SNIEZNY, -12, -8, 21, 24, -4, -2)
    m.obraz("UchoL", "przod", 7, 22, ["..bb", ".bb.", "bb.."], {"b": GRZ})
    # poroże ze świecącymi końcami, klejnot na czole
    for r, w in enumerate(POROZE):
        for c, zn in enumerate(w):
            if zn != ".":
                k = "OczyKonce" if r < 2 or (r == 2 and c > 7) else "OczyPoroze"
                for x in (-3 - c, 2 + c):
                    m.pudlo(k, SW_2 if k == "OczyKonce" else ZL, x, x + 1, 34 - r, 35 - r, -4, -2)
    m.pierscien("OgonOrbita", AUREOLA_K, 3.8, 5.2, 1.3, 12, (SW_2, SW_1), POCHYL, PRZECHYL)
    m.pudlo("Tulow", GRZ, -3, 3, 11, 15, -7, -5).pudlo("Tulow", GRZ_J, -2, 2, 9, 13, -8, -5).pudlo("Tulow", GRZ, -1, 1, 7, 9, -7, -5)
    # grzywa: grzywka, grzebień i loki po bokach szyi, które widać też od przodu
    m.pudlo("Glowa", GRZ_J, -2, 1, 23, 28, -11, -7).pudlo("Glowa", GRZ, 0, 3, 25, 28, -10, -5).pudlo("Glowa", GRZ, -2, 2, 26, 29, -7, 0)
    m.pudlo("OgonGrzywa", GRZ, -6, 6, 14, 27, 0, 3).pudlo("OgonGrzywa", GRZ_J, -4, 4, 13, 29, 2, 6)
    m.z_boku("OgonGrzywa", ("....##", "...###", "######", "#####."), {"#": GRZ_J}, -2, 2, 29, 6)
    for a, b in ((-9, -6), (6, 9)):
        m.z_boku("OgonGrzywa", (".####..", "######.", "######.", "######.", "######.", "######.", ".####..", ".####.#", ".######", "..#####"), {"#": GRZ}, a, b, 21, -2)
        m.spirala("OczyZnakiG", "lewo" if a < 0 else "prawo", -1.6 if a < 0 else -3.4, 20, a if a < 0 else b, 1, SW_N, a > 0, False)
    m.spirala("OczyZnakiG", "tyl", -2.5, 25, 6, 1, SW_N)
    # złote spirale na łopatkach i udach
    for z in (-5, 4):
        for s, a, b in (("lewo", -6, -5), ("prawo", 5, 6)):
            m.pudlo("Tulow", ZL, a, b, 6, 12, z + 1, z + 5).pudlo("Tulow", ZL, a, b, 7, 11, z, z + 6)
            m.spirala("OczyZnaki", s, z + .7 if a < 0 else -z - 5.3, 11.2, a if a < 0 else b, .92, SW_1, a > 0, False)
            m.pudlo("Tulow", ZL, a, b, 12, 14, z + 3, z + 6)
    for n, z in (("NogaL1", -4), ("NogaL2", 5)):
        m.pudlo(n, SNIEZNY, -5, -2, 2, 6, z, z + 3).pudlo(n, ZL, -5, -2, 0, 2, z, z + 3)
        m.przesun(n, -.12, 0, -.12).przesun(n.replace("L", "P"), .12, 0, -.12)
    para(m, "UchoL", "NogaL1", "NogaL2")
    # ogon: środkowy lok w górę, dwa boczne rozchylone (widać je też od przodu), mały w dół
    LOK = ("...######..", "..########.", ".##########", ".##########", ".##########", ".##########", "..#########", "..#######..", "..######...", ".######....", "######.....", "#####......")
    LOK_B = ("...#####..", "..#######.", ".#########", ".#########", ".#########", ".#########", "########..", "#######.##", "######..##", ".#########", "..#######.")
    for n, w, b, g, y, (a, px), kat, poch in (("Ogon1", LOK, GRZ_J, 2, 26, (3.4, 1.3), 0, -6), ("Ogon2", LOK_B, GRZ, 2, 19, (2.8, 1.1), 50, 0), ("Ogon3", LOK_B, GRZ, 2, 19, (2.8, 1.1), -50, 0)):
        o = "OczyLok" + n[-1]
        m.kosc(n, "Tulow", (0, 11 * m.krok, 9 * m.krok)).kosc(o, n, neon=True)
        m.z_boku(n, w, {"#": b}, -g, g, y, 8)
        for s, q in (("lewo", -g), ("prawo", g)):
            m.spirala(o, s, 8 + a if q < 0 else -8 - a - 5 * px, y - 1, q, px, SW_N, q > 0, False)
        for k in (n, o):
            m.obroc(k, poch, kat, 0, (0, 11, 8))
    return m.srodkuj(-3)


def kapsula_olimp():
    """Biały marmur w szare żyłki, złoty pas i zamek, nad i pod pasem złote meandry; za uszami świątynia z kolumnami i złotym frontonem"""
    def ozdoby(m):
        m.pudlo("Uszy", MARMUR, -6, 6, 17, 20, 0, 8).pudlo("Uszy", (ZL, 4.6), -4, 4, 20, 25, 2, 6)
        for x in (-5, -2, 1, 4):
            m.pudlo("Uszy", (MARMUR, 1.4), x, x + 1, 20, 25, 1, 7)
        for r, y in ((6, 25), (4, 26), (2, 27)):
            m.pudlo("Uszy", ZL, -r, r, y, y + 1, 0, 8)
        plaskie(m, "Uszy", ["ggggg...", "gdddg...", "gdggg..g", "gdddd.gg", "ggggggg."], {"g": ZL, "d": (ZL, 4.6)}, 5, 17, -10, 1, lustro=True)
    m = wspolne(lambda x, y, z: ZL if 15 < y < 16 or 4 < y < 5 else MARMUR, (ZL, 2.6), ZL, MARMUR, (ZL, 3), ozdoby)
    Z = {"k": (MARMUR, 3.7)}
    m.obraz("Gora", "przod", -1, 18, [".kk", "kk."], Z).obraz("Dol", "przod", -2, 3, ["..kk", "kkk."], Z)
    for s in ("lewo", "prawo", "tyl"):
        m.obraz("Gora", s, -3, 14, ["....kk", "..kkk.", "kkk..."], Z)
    return m


WSZYSTKIE = {"kapsula_olimp": kapsula_olimp, "golab": golab, "baran": baran, "lewek": lewek, "hydra": hydra, "kirin": kirin}
if __name__ == "__main__":
    for n_ in sys.argv[1:] or WSZYSTKIE:
        m_ = WSZYSTKIE[n_]()
        print(n_, zapisz(m_, n_) if n_ == "kapsula_olimp" else m_.zwierzak(n_), "trójkątów", "promień %.2f wys %.2f" % (m_.rozmiar()[2] * .8, m_.rozmiar()[1]), "części", sum(1 for k, _, _ in m_.kosci if m_.czworokaty(k)))
