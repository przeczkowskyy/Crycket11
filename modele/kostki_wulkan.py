# -*- coding: utf-8 -*-
"""Zwierzaki i kapsuła krainy VOLCANO FORGE z małych kostek (styl MIX): salamandra, nietoperz, byk, feniksik, cerber, kapsula_wulkan.
Wzory: środkowy rząd arkusza mix11_zwierzaki i piąta kapsuła z mix12_rzeczy. Układ i zasady jak w kostki_candy.py i kostki_kapsuly.py.

python -B modele/kostki_wulkan.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:byk zwierzak:cerber:diamond kapsula:wulkan:0.6

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): liczą się cztery pierwsze litery. Noga, Reka, Ucho i Ogon mają swój ruch,
Oczy… stoi sztywno na rodzicu (tak przyczepiona jest lawa i oczy bocznych głów cerbera), a każda inna macha w bok jak skrzydło (para z nozdrzy).
UchoOgien, UchoCzub: ogień kiwa się i co jakiś czas drży. UchoGlowaL, UchoGlowaP: boczne głowy cerbera, każda kiwa się w swoim rytmie.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import ZLOTY, Zwierz, pary, zywa  # noqa: E402
from kostki_kapsuly import plaskie, wspolne, zapisz  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_zwierzaki import BLYSK, LINIA, OKO, PYSZCZEK, buzia  # noqa: E402
from woksele import C11, ton  # noqa: E402

BAZALT = zywa("8a7a90 6c5e76 54475c 41364c 32293e 241c2e")
ZARNY = zywa("ffb474 ff9c4c fa8428 e46a1c b84e1c 843820")
BURSZTYN = zywa("ffe484 ffd458 fcbc34 f09e20 c47a20 8c5424")
SADZA = zywa("b088d0 946cb8 78549c 624284 4c3268 38244e")
BLONKA = zywa("ffbc70 ffa04c fc8428 e4681c b44c1c 803420")
ZEBRO = zywa("e88894 d46c7c c0505f a04050 803040 5a2232")
UCHO = "FC86A6"
PISKLE = zywa("ff9c90 ff7e76 f45c58 d84248 a83040 782438")
PUCH = zywa("ffffff fffaf4 fdeee4 ecd4cc ccb0b0 a08c98")
RYJ = zywa("fffaf8 fff2ec fce4de ecccc8 ccacb0 a08694")
PARA = zywa("ffffff ffffff f4f0fa dcd6ea b8b0cc 9088a8")
ZELAZO = zywa("c4b8d0 a498b0 867a94 6a5e78 544a60 3e3648")
LAWA = zywa("ffc870 ffac48 fc8c1c e87014 bc5418 84381c")
PLOMYK = zywa("ff9c70 ff7c48 f85c2c dc4422 ac3422 782828")
# ogień i lawa świecą, więc mają gotowe barwy zamiast ramp
Z1, Z2, Z3, Z4 = "FFE63C", "FFB822", "FF8416", "F44E1C"


class Ognisty(Zwierz):
    """Kości z neon=True świecą: w pliku danych dostają pole neon = true (czyta je Siatka.luau, a dopóki go nie zna, części są po prostu jasne).
    Świecąca część nie ma cienia, więc kanty widać tylko dzięki odcieniom: wierzch jaśniejszy, boki i spód ciemniejsze."""
    CIEN = {0: .9, 1: -1.0, -1: 1.6}

    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self.obrot = {}

    def obroc(self, k, yaw, roll, os_):
        """obraca gotową kość: yaw w bok, roll na ramię (stopnie), wokół punktu os_ (w kostkach); kilka kości z tą samą osią obraca się razem"""
        self.obrot[k] = (math.radians(yaw), math.radians(roll), os_)
        return self

    def czworokaty(self, k):
        w = super().czworokaty(k)
        if k in self.neon:
            w = [(r, d, ton(b, .9) if d[0] else ton(b, -1.0) if d[1] > 0 else ton(b, 1.6) if d[1] < 0 else b) for r, d, b in w]
        if k in self.obrot:
            a, b, o = self.obrot[k]
            ca, sa, cb, sb = math.cos(a), math.sin(a), math.cos(b), math.sin(b)

            def kr(p):
                x, y, z = p
                x, y = x * cb - y * sb, x * sb + y * cb
                return x * ca + z * sa, y, z * ca - x * sa
            w = [([tuple(q + e for q, e in zip(kr([q - e for q, e in zip(p, o)]), o)) for p in r], kr(d), b_) for r, d, b_ in w]
        return w

    def plamka(self, k, sciana, a, v, g, sz, wys, barwa, gr=.5):
        """wypukła płytka na ściance, bez niewidocznego spodu. sciana: gora (a = x, v = z środka), lewo, prawo albo przod (a = z albo x środka, v = y środka); g: położenie ścianki"""
        s, h = sz / 2, wys / 2
        x = {"gora": (a - s, a + s, g, g + gr, v - h, v + h), "lewo": (g - gr, g, v - h, v + h, a - s, a + s), "prawo": (g, g + gr, v - h, v + h, a - s, a + s), "przod": (a - s, a + s, v - h, v + h, g - gr, g)}[sciana]
        n = len(self.nakl.setdefault(k, []))
        self.klocek(k, barwa, *x)
        tyl = tuple(-q for q in SCIANY[sciana])
        self.nakl[k][n:] = [q for q in self.nakl[k][n:] if q[1] != tyl]
        return self

    def zyla(self, k, sciana, a, v, g, wiersze, klucz={"y": Z1, "o": Z2, "r": Z3}, px=1.0):
        """szczelina lawy: obrazek z kwadratów tuż nad ścianką, jak naklejka, ale także na wierzchu (gora: a = lewy x, v = z najdalszego wiersza)"""
        if sciana != "gora":
            return self.naklejka(k, sciana, a, v, g, wiersze, klucz, px)
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn != ".":
                    x, z = a + c * px, v - r * px
                    self.nakl.setdefault(k, []).append(([(x, g + .08, z - px), (x, g + .08, z), (x + px, g + .08, z), (x + px, g + .08, z - px)], (0, 1, 0), klucz[zn]))
        return self

    def plomien(self, k, x, y, z, h, boki=(.8, .55, .6, .6), r=1):
        """język ognia: środkowy słup 2r × 2r wysoki na h i cztery niższe po bokach (lewo, prawo, przód, tył; ułamek h, 0: bez); żółty w środku, im dalej od niego i wyżej, tym czerwieńszy"""
        for i, u in enumerate((1,) + tuple(boki)):
            h_ = round(h * u)
            a = [(x - r, x + r, z - r, z + r), (x - r - 1, x - r, z - r, z + r), (x + r, x + r + 1, z - r, z + r), (x - r, x + r, z - r - 1, z - r), (x - r, x + r, z + r, z + r + 1)][i]
            for q in range(h_):
                f = (q + .5) / h + (.28 if i in (1, 2) else 0)
                self.pudlo(k, Z1 if f < .42 else Z2 if f < .58 else Z3 if f < .8 else Z4, a[0], a[1], y + q, y + q + 1, a[2], a[3])
        return self

    def z_boku(self, k, wiersze, klucz, x0, x1, y, z):
        """obrazek z kostek ustawiony bokiem (lewa strona zwierzaka): z rośnie w prawo, y: górny brzeg"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn != ".":
                    self.pudlo(k, klucz[zn], x0, x1, y - r - 1, y - r, z + c, z + c + 1)
        return self

    def zwierzak(self, id_, **k):
        tr = super().zwierzak(id_, **k)
        plik = os.path.join(C11, "zrodla", "wspolne", "Zwierzaki", "Dane", id_ + ".luau")
        t = open(plik, encoding="utf-8").read()
        for n in self.neon:
            t = t.replace('{ kosc = "%s", v =' % n, '{ kosc = "%s", neon = true, v =' % n)
        open(plik, "w", encoding="utf-8", newline="\n").write(t)
        return tr


def salamandra():
    """szeroka pomarańczowa głowa, grzbiet z ostygłej lawy w bursztynowe plamki, ogon jak pochodnia"""
    m = Ognisty(.13)
    m.kosc("Tulow", "", (0, .6, .35)).kosc("Glowa", "Tulow", (0, .8, -.3))
    pary(m, ("Noga#1", "Tulow", (.46, .5, -.4)), ("Noga#2", "Tulow", (.46, .5, .75)))
    m.kosc("Ogon", "Tulow", (0, .8, 1.05)).kosc("UchoOgien", "Ogon", (0, 1.95, 1.43), neon=True)
    m.pudlo("Tulow", BAZALT, -5, 5, 2, 8, -2, 8).pudlo("Tulow", BAZALT, -4, 4, 8, 9, -2, 7)
    m.pudlo("Glowa", ZARNY, -6, 6, 3, 11, -8, -2).pudlo("Glowa", ZARNY, -5, 5, 11, 12, -7, -2)
    m.maluj("Glowa", BURSZTYN, lambda x, y, z: y < 6 and z < -4)
    m.obraz("Glowa", "przod", -2, 7, ["bbbb", "bbbb"], {"b": BURSZTYN})
    m.maluj("Glowa", BAZALT, lambda x, y, z: abs(x) < 2 and y > 10 or z > -4)
    buzia(m, 9, -8, (ZARNY, 4), x=3)
    for x, z in ((-3.5, -5), (3.5, -4)):
        m.plamka("Glowa", "gora", x, z, 12, 2, 3, BURSZTYN)
    for x, z, s in ((-2, .5, 2), (2, 2.5, 2), (-1.5, 5, 2)):
        m.plamka("Tulow", "gora", x, z, 9, s, 2, BURSZTYN)
    for sc, g in (("lewo", -5), ("prawo", 5)):
        for z, y, a, b in ((-.5, 6.5, 2, 2), (2.6, 4.4, 2, 2), (4, 7, 2, 1.6), (6.6, 5, 1.6, 2)):
            m.plamka("Tulow", sc, z, y, g, a, b, BURSZTYN)
    for n, z in (("NogaL1", -5), ("NogaL2", 4)):
        m.pudlo(n, BAZALT, -5, -2, 2, 4, z, z + 3).pudlo(n, ZARNY, -5, -2, 0, 2, z - 1, z + 3)
    para(m, "NogaL1", "NogaL2")
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12).przesun("NogaL2", -.12).przesun("NogaP2", .12)
    m.pudlo("Ogon", BAZALT, -2, 2, 4, 8, 8, 10).pudlo("Ogon", BAZALT, -1, 1, 6, 9, 10, 12).pudlo("Ogon", BAZALT, -1, 1, 9, 15, 10, 12)
    for sc, g in (("lewo", -1), ("prawo", 1)):
        m.plamka("Ogon", sc, 11, 12, g, 1.4, 1.6, BURSZTYN)
    m.plomien("UchoOgien", 0, 14, 11, 7)
    return m.zwierzak("salamandra")


def nietoperz():
    """wielkie uszy z żarem na czubkach, kły, skrzydła z błoną barwy żaru; łapki wiszą nad ziemią"""
    m = Ognisty(.125)
    m.kosc("Tulow", "", (0, .8, 0)).kosc("Glowa", "Tulow", (0, 1.1, 0))
    pary(m, ("Ucho#", "Glowa", (.45, 2, -.1)), ("Skrz#", "Tulow", (.36, 1, .15)), ("Noga#1", "Tulow", (.25, .6, 0)))
    m.pudlo("Tulow", SADZA, -3, 3, 4, 9, -2, 2).pudlo("Tulow", (SADZA, .8), -2, 2, 4, 8, -3, -2)
    m.pudlo("Glowa", SADZA, -5, 5, 9, 16, -5, 3).pudlo("Glowa", SADZA, -4, 4, 8, 9, -5, 2).pudlo("Glowa", SADZA, -4, 4, 16, 17, -4, 2)
    buzia(m, 14, -5, (SADZA, 4), usta=None)
    m.naklejka("Glowa", "przod", -2.4, 12.3, -5, ["....nnnn....", ".....nn.....", "k..........k", ".kkkkkkkkkk.", "..ww....ww..", "..ww....ww..", "..w......w.."], {"n": LINIA, "k": LINIA, "w": "FFFFFF"}, .4)
    plaskorzezba(m, "UchoL", ("...yy", "..yoo", ".ooos", ".ssss", "sssss", "sssss", "sssss", "sssss", "ssss.", "sss.."), {"s": SADZA, "o": LAWA, "y": BURSZTYN}, -8, 26, -2, 0)
    m.obraz("UchoL", "przod", 4, 22, [".rr", ".rr", "rrr", "rrr", "rr.", "r.."], {"r": UCHO})
    gora = {-4: 11, -5: 12, -6: 13, -7: 14, -8: 14, -9: 14, -10: 13, -11: 12, -12: 10}
    dol = {-4: 6, -5: 5, -6: 4, -7: 5, -8: 6, -9: 5, -10: 6, -11: 7, -12: 7}
    for x, h in gora.items():
        zebro = x in (-6, -9)
        m.pudlo("SkrzL", ZEBRO if zebro else BLONKA, x, x + 1, dol[x], h - 2, 1, 2).pudlo("SkrzL", SADZA, x, x + 1, h - 2, h, 0, 2)
    m.pudlo("SkrzL", SADZA, -13, -12, 6, 9, 0, 2)
    m.pudlo("NogaL1", SADZA, -3, -1, 2, 4, -2, 1)
    para(m, "UchoL", "SkrzL", "NogaL1")
    return m.zwierzak("nietoperz")


def byk():
    """rogi z lawy, żyły lawy na czole, grzbiecie i bokach, kółko w nosie, para z nozdrzy"""
    m = Ognisty(.13)
    m.kosc("Tulow", "", (0, .8, .3)).kosc("Glowa", "Tulow", (0, 1.15, -.35))
    pary(m, ("Ucho#", "Glowa", (.78, 1.45, -.55)), ("Noga#1", "Tulow", (.46, .55, -.4)), ("Noga#2", "Tulow", (.46, .55, .75)))
    m.kosc("Ogon", "Tulow", (0, 1.2, 1.05))
    m.kosc("OczyRogi", "Glowa", (0, 1.8, -.6), neon=True).kosc("OczyLawa", "Tulow", (0, .8, .3), neon=True)
    pary(m, ("Para#", "Glowa", (.2, 1, -1.35)))
    m.pudlo("Tulow", BAZALT, -5, 5, 3, 11, -2, 8).pudlo("Tulow", BAZALT, -4, 4, 11, 12, -2, 6)
    m.pudlo("Glowa", BAZALT, -6, 6, 5, 14, -9, -2).pudlo("Glowa", BAZALT, -5, 5, 14, 15, -8, -2).pudlo("Glowa", BAZALT, -2, 2, 15, 17, -7, -3)
    buzia(m, 12, -9, (BAZALT, 4), usta=None, x=3)
    plaskorzezba(m, "Glowa", (".pppp.", "pppppp", "pppppp", ".pppp."), {"p": RYJ}, -3, 9, -11, -9)
    m.naklejka("Glowa", "przod", -2, 8.4, -11, ["k......k", "k......k"], {"k": LINIA}, .5)
    m.klocek("Glowa", ZLOTY, -1.7, -1, 4.6, 6.4, -11.8, -11).klocek("Glowa", ZLOTY, 1, 1.7, 4.6, 6.4, -11.8, -11).klocek("Glowa", ZLOTY, -1.7, 1.7, 3.9, 4.6, -11.8, -11)
    plaskorzezba(m, "OczyRogi", ("yy...", "yy...", "yooo.", ".oooo", "..ooo", "..rrr", "rrrrr", "rrrr."), {"y": Z1, "o": Z2, "r": Z3}, -11, 20, -6, -3)
    for (x, y, z), b in list(m.pola["OczyRogi"].items()):
        m.pola["OczyRogi"][-x - 1, y, z] = b
    # żyły: czoło i kępka, potem boki i grzbiet
    m.zyla("OczyRogi", "przod", -1, 14, -9, ["o.", "yo", ".y", "yo", "r."]).zyla("OczyRogi", "przod", 0, 17, -7, ["o", "o"]).zyla("OczyRogi", "gora", -1, -3, 17, ["y.", "yy", ".y", ".y"])
    BOK = ("......y...", ".....yy...", ".....yyy..", "...yyy.yy.", "...y....y.", ".yyyy...yy", ".y..y....o", "oo..o.....")
    m.zyla("OczyLawa", "lewo", -2, 11, -5, BOK).zyla("OczyLawa", "prawo", -8, 11, 5, [w[::-1] for w in BOK])
    m.zyla("OczyLawa", "gora", -4, 5, 12, ["yy......", ".yyy....", "...yy.yy", "....yyy.", "....y..."])
    m.pudlo("UchoL", BAZALT, -9, -6, 9, 12, -5, -3)
    m.obraz("UchoL", "przod", 7, 10, ["oo"], {"o": LAWA})
    for n, z in (("NogaL1", -5), ("NogaL2", 4)):
        m.pudlo(n, BAZALT, -5, -2, 2, 5, z, z + 3).pudlo(n, ZARNY, -5, -2, 0, 2, z, z + 3)
    m.klocek("ParaL", PARA, -4.4, -3.5, 6.4, 7.3, -11.9, -11).klocek("ParaL", PARA, -6.3, -4.9, 7, 8.4, -12.4, -11)
    m.klocek("ParaP", PARA, 3.5, 4.4, 6.4, 7.3, -11.9, -11).klocek("ParaP", PARA, 4.9, 6.3, 7, 8.4, -12.4, -11)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12).przesun("NogaL2", -.12).przesun("NogaP2", .12)
    m.pudlo("Ogon", BAZALT, -1, 1, 8, 10, 8, 10).pudlo("Ogon", BAZALT, -1, 1, 5, 9, 9, 11).pudlo("Ogon", LAWA, -1, 1, 3, 6, 9, 12).pudlo("Ogon", BURSZTYN, -1, 1, 2, 3, 10, 12)
    return m.zwierzak("byk")


def feniksik():
    """puchate pisklę: ognisty czub, warstwowe skrzydła i wachlarz ogona, biały śliniaczek z puchu"""
    m = Ognisty(.125)
    m.kosc("Tulow", "", (0, .7, 0)).kosc("Glowa", "Tulow", (0, 1.2, 0))
    m.kosc("UchoCzub", "Glowa", (0, 2.2, -.2), neon=True)
    m.kosc("SkrzL", "Tulow", (-.55, 1.1, .1), neon=True).kosc("SkrzP", "Tulow", (.55, 1.1, .1), neon=True)
    pary(m, ("Noga#1", "Tulow", (.32, .42, 0)))
    m.kosc("Ogon", "Tulow", (0, .8, .5), neon=True)
    m.pudlo("Tulow", PISKLE, -4, 4, 3, 10, -4, 4).pudlo("Tulow", PISKLE, -5, 5, 5, 9, -3, 3)
    m.maluj("Tulow", BURSZTYN, lambda x, y, z: y < 5 or y < 6 and z < -3)
    plaskorzezba(m, "Tulow", ("pppppp", "pppppp", ".pppp.", "..pp.."), {"p": PUCH}, -3, 9, -5, -4)
    m.pudlo("Glowa", PISKLE, -5, 5, 10, 18, -6, 3).pudlo("Glowa", PISKLE, -4, 4, 9, 10, -5, 2).pudlo("Glowa", PISKLE, -4, 4, 18, 19, -5, 2)
    buzia(m, 16, -6, (PISKLE, 4), usta=None, polik="FFC4D2")
    m.pudlo("Glowa", BURSZTYN, -2, 2, 12, 13, -8, -6).pudlo("Glowa", BURSZTYN, -1, 1, 13, 14, -7, -6).pudlo("Glowa", (BURSZTYN, 3), -1, 1, 11, 12, -7, -6)
    # czub: schodki od żółtej grzywki na czole do czerwonych czubków z tyłu
    for x0, x1, y0, y1, z0, z1, b in ((-1, 1, 17, 21, -7, -4, Z1), (-1, 1, 19, 23, -4, -2, Z2), (-1, 1, 20, 25, -2, 0, Z3), (-1, 1, 21, 27, 0, 2, Z4),
                                      (-3, -1, 19, 21, -5, -2, Z2), (-3, -1, 19, 22, -2, 1, Z3), (-3, -1, 19, 23, 1, 3, Z4), (1, 3, 19, 21, -5, -2, Z2), (1, 3, 19, 22, -2, 1, Z3), (1, 3, 19, 23, 1, 3, Z4)):
        m.pudlo("UchoCzub", b, x0, x1, y0, y1, z0, z1)
    # skrzydło: warstwy piór skośnie w górę i do tyłu, na wierzchu żółte
    P = {"y": Z1, "o": Z2, "r": Z3, "c": Z4}
    m.z_boku("SkrzL", (".....yyy", "...yyyy.", ".yyyyooo", "yyyyooo.", "yyooorr.", "ooorrrr.", ".orrcc..", "..cc...."), P, -7, -5, 12, -3)
    m.z_boku("SkrzL", ("...yyy", ".yyyy.", "yyyoo.", "yoo..."), P, -8, -7, 11, -2)
    m.pudlo("NogaL1", BURSZTYN, -4, -1, 1, 4, -2, 1).pudlo("NogaL1", (BURSZTYN, 2.6), -4, -1, 0, 1, -4, 1)
    para(m, "SkrzL", "NogaL1")
    # ogon: wachlarz z siedmiu piór, każde z żółtym końcem
    def pioro(x, y, z):
        kat, d = math.degrees(math.atan2(x, y - 5)), math.hypot(x, y - 5)
        nr = round(kat / 25)
        if abs(nr) > 3 or d > 13.5 - .9 * abs(nr) or d > 7.5 and abs(kat - nr * 25) > 9.5:
            return None
        return Z4 if d < 6 else Z3 if d < 8.5 else Z2 if d < 10.4 else Z1
    m.bryla("Ogon", pioro, -14, 14, 4, 20, 5, 7)
    m.pudlo("Ogon", Z4, -2, 2, 5, 9, 3, 5)
    return m.zwierzak("feniksik")


def buzka(m, glowa, oczy, sx, y, z, barwa, pysk, x=2):
    """twarz bocznej głowy cerbera: jak buzia(), ale z własną kością oczu i środkiem w sx (kostki od osi zwierzaka)"""
    for s in (-1, 1):
        a = sx + (x if s > 0 else -x - 2)
        m.usun(glowa, a, a + 2, y - 2, y + 1, z, z + 1)
        m.pudlo(oczy, OKO, a, a + 2, y - 2, y + 1, z, z + 1)
        m.naklejka(oczy, "przod", -a - 2 + .3, y + .7, z, ["b"], {"b": BLYSK}, .85)
        m.obraz(glowa, "przod", -a - 2, y, ["kk"] * 3, {"k": barwa})
        m.obraz(glowa, "przod", -a - 2 + (1 if s < 0 else -1), y - 3, ["pp"], {"p": "FFA2BA"})
    m.naklejka(glowa, "przod", -sx - 1.6, y - 1.1, pysk, PYSZCZEK, {"n": LINIA, "k": LINIA}, .4)


def cerber():
    """trzy głowy: środkowa się rozgląda, boczne kiwają się każda po swojemu; obroże z żarem, grzywa z ognia, ogon jak pochodnia"""
    m = Ognisty(.125, brzeg=0)
    m.kosc("Tulow", "", (0, .83, .31)).kosc("Glowa", "Tulow", (0, 1.6, -.1))
    pary(m, ("Ucho#", "Glowa", (.47, 2.8, -.25)), ("UchoGlowa#", "Tulow", (.85, 1.35, -.3)))
    m.kosc("OczyL", "UchoGlowaL", (-1.2, 1.7, -.8), stale=True).kosc("OczyP", "UchoGlowaP", (1.2, 1.7, -.8), stale=True)
    pary(m, ("Noga#1", "Tulow", (.47, .57, -.4)), ("Noga#2", "Tulow", (.47, .57, .88)))
    m.kosc("Ogon", "Tulow", (0, .95, 1.15)).kosc("UchoOgien", "Ogon", (0, 1.78, 1.62), neon=True).kosc("OczyZar", "Tulow", (0, 1.2, 0), neon=True)
    m.pudlo("Tulow", BAZALT, -5, 5, 4, 12, -3, 9).pudlo("Tulow", BAZALT, -6, 6, 6, 13, -5, 1).pudlo("Tulow", BAZALT, -4, 4, 12, 13, 1, 8)
    m.pudlo("Tulow", BAZALT, -10, 10, 9, 12, -4, 0).pudlo("Tulow", BAZALT, -3, 3, 13, 16, -5, -1)
    # głowy: środkowa większa i wyżej, boczne odwrócone na zewnątrz
    m.pudlo("Glowa", BAZALT, -5, 5, 15, 23, -8, 0).pudlo("Glowa", BAZALT, -4, 4, 23, 24, -7, -1)
    m.maluj("Glowa", RYJ, lambda x, y, z: y < 18 and z < -5)
    m.obraz("Glowa", "przod", -1, 18, ["ww"], {"w": RYJ})
    buzia(m, 20, -8, (BAZALT, 4))
    plaskorzezba(m, "UchoL", (".bbb.", "bbbbb", "bbbbb", "bbbbb", "bbbb."), {"b": BAZALT}, -7, 28, -3, -1)
    m.obraz("UchoL", "przod", 3, 26, ["oo", "oo", "oo"], {"o": LAWA})
    para(m, "UchoL")
    for s, n in ((-1, "L"), (1, "P")):
        g, o = "UchoGlowa" + n, "Oczy" + n
        m.pudlo(g, BAZALT, 9 * s - 4, 9 * s + 4, 12, 19, -9, -3).pudlo(g, BAZALT, 9 * s - 3, 9 * s + 3, 19, 20, -8, -3)
        m.maluj(g, RYJ, lambda x, y, z: y < 15 and z < -6).pudlo(g, BAZALT, 9 * s - 3, 9 * s + 3, 10, 12, -7, -2)
        m.obraz(g, "przod", -9 * s - 1, 15, ["ww"], {"w": RYJ})
        buzka(m, g, o, 9 * s, 17, -9, (BAZALT, 4), -9, x=1)
        for x in (9 * s - 5, 9 * s + 2):
            m.pudlo(g, BAZALT, x, x + 3, 18, 22, -6, -4)
            m.obraz(g, "przod", -x - 2, 20, ["o"], {"o": LAWA})
        for k in (g, o):
            m.obroc(k, -14 * s, -5 * s, (7 * s, 12, -3))
    # obroże z żarem
    m.pudlo("Tulow", ZARNY, -4, 4, 9, 11, -7, -5)
    for s in (-1, 1):
        m.pudlo("Tulow", ZARNY, *sorted((3 * s, 6 * s)), 10, 12, -7, -5).pudlo("Tulow", ZARNY, *sorted((5 * s, 11 * s)), 9, 11, -6, 1)
        m.klocek("OczyZar", Z2, *sorted((6.6 * s, 9.4 * s)), 7.8, 10.6, -7, -6)
        m.plomien("OczyZar", 7 * s, 13, 0, 13, boki=(.7, .5, .4, .8) if s < 0 else (.5, .7, .4, .8))
        m.zyla("OczyZar", "lewo" if s < 0 else "prawo", 1 if s < 0 else -9, 12, 5 * s, [w[::s * -1] for w in ("..y....y", "..yy..yy", "...y.yy.", "...yyy..", "....y...", "....oo..", ".....o..")])
    m.klocek("OczyZar", Z1, -1.6, 1.6, 7, 10.4, -8, -7)
    m.plomien("OczyZar", 0, 13, 3, 8, boki=(.5, .5, 0, .6))
    for n, z in (("NogaL1", -5), ("NogaL2", 5)):
        m.pudlo(n, BAZALT, -6, -2, 2, 6 if z < 0 else 8, z, z + 4).pudlo(n, ZARNY, -6, -2, 0, 2, z - 1, z + 4)
        m.obraz(n, "przod", 4, 1, ["k", "k"], {"k": (ZARNY, 3.6)})
    para(m, "NogaL1", "NogaL2")
    m.przesun("NogaL2", dz=.12).przesun("NogaP2", dz=.12)
    m.pudlo("Ogon", BAZALT, -2, 2, 6, 10, 9, 10).pudlo("Ogon", BAZALT, -1, 1, 7, 10, 10, 12).pudlo("Ogon", BAZALT, -1, 1, 9, 14, 12, 14)
    m.plomien("UchoOgien", 0, 14, 13, 8)
    return m.skaluj(.975).zwierzak("cerber")  # szerszy nie zmieściłby się dwadzieścia razy w pełnej zagrodzie (test zagród)


def kapsula_wulkan():
    """Bazaltowa kula w płyty jak skorupa żółwia, między nimi szczeliny lawy, górne i dolne płyty okute żelazem, złoty pas; między uszami wulkan, po bokach języki ognia."""
    def skora(x, y, z):
        kat = math.degrees(math.atan2(2 * math.floor(x / 2) + 1, 2 * math.floor(z / 2) + 1)) % 90
        od, h = min(kat, 90 - kat), abs(y - 10)  # od: ile stopni od środka przodu, boku albo tyłu; h: ile kostek od pasa
        prog = 7 if od < 26 else 5
        if h < prog:
            return LAWA if od > 38 else BAZALT
        return LAWA if h < prog + 1 or od < 14 else ZELAZO

    def ozdoby(m):
        for r, y, h in ((6, 17, 3), (4, 20, 3), (3, 23, 2)):  # wulkan za uszami
            m.pudlo("Uszy", BAZALT, -r, r, y, y + h, 4 - r, 4 + r)
        m.pudlo("Uszy", LAWA, -2, 2, 25, 26, 2, 6).pudlo("Uszy", BURSZTYN, -1, 1, 26, 28, 3, 5)
        m.pudlo("Uszy", LAWA, -1, 1, 23, 25, 0, 1).pudlo("Uszy", LAWA, -2, 0, 20, 23, -1, 0)
        plaskie(m, "Uszy", ["...r..", "r..rr.", "rr.rr.", "rooor.", ".rooor", ".ooyyr", "..oyy."], {"r": PLOMYK, "o": LAWA, "y": BURSZTYN}, 8, 20, -2, 2, lustro=True)
    m = wspolne(skora, (ZLOTY, 2.6), ZLOTY, BAZALT, (ZELAZO, 2.6), ozdoby)
    return zapisz(m, "kapsula_wulkan")


WSZYSTKIE = {"kapsula_wulkan": kapsula_wulkan, "salamandra": salamandra, "nietoperz": nietoperz, "byk": byk, "feniksik": feniksik, "cerber": cerber}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
