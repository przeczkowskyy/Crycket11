# -*- coding: utf-8 -*-
"""Zwierzaki i kapsuła krainy NEON CITY z małych kostek (styl MIX): mysz, szop, kameleon, pantera, trex, kapsula_miasto.
Wzory: środkowy rząd arkusza mix18_zwierzaki i piąta rzecz w dolnym rzędzie mix19_rzeczy. Układ i zasady jak w kostki_candy.py i kostki_kapsuly.py.

python -B modele/kostki_miasto.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:trex zwierzak:pantera:diamond kapsula:miasto:0.6

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): liczą się cztery pierwsze litery. Noga, Reka, Ucho i Ogon mają swój ruch, Oczy… stoi sztywno na rodzicu.
UchoSzczeka: dolna szczęka trexa; kość „Ucho” sama lekko się kiwa, a w podskoku opada, więc trex otwiera wtedy paszczę.
ŚWIECENIE rośnie z rzadkością: mysz ścieżki obwodu, szop same oczy w goglach, kameleon łuski, pantera pasy, maskę, pazury i koniec ogona, trex oczy, słuchawki, rdzeń i szwy.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import ZLOTY, pary, zywa  # noqa: E402
from kostki_kapsuly import plaskie, wspolne, zapisz  # noqa: E402
from kostki_kosmos import Gwiezdny  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_zwierzaki import PYSZCZEK, buzia  # noqa: E402
from woksele import SCIANY  # noqa: E402

POPIEL = zywa("9c90ae 80749a 675c7a 524862 40374e 2d253a")
LAPKA = zywa("d4cae0 b8acc6 9c90ac 80748f 625872 483f58")
ROZ_U = zywa("ffa8d4 ff8cc4 ff6cb2 e85498 b84080 803060")
WAS = zywa("ffffff ffffff f8f4ff dcd4e8 b8b0c8 9088a0")
FUTRO = zywa("8c8098 71667e 584e66 443b52 342c40 241d30")
JASNE = zywa("ffffff f4eef8 e0d8e8 c0b4cc 9c90ac 786c8a")
BLUZA = zywa("fff090 ffe45c ffd22c f0b01c c4881c 8c5c20")
GOGLE = zywa("a8fbff 70f0fa 34dcec 22b4cc 1e8ca8 1c6884")
SZKLO = zywa("2c4c70 223c5c 182c48 122238 0e1a2c 0a1220")
MORSKI_K = zywa("a0fff0 6cf4e6 3cdcd2 28b8b4 209498 1c7078")
MAGENTA = zywa("ffc4f8 ff9cf0 ff66e0 e048c4 ac349c 782874")
CHABER = zywa("7c88ff 5c68f4 3c44dc 2c30b4 24268c 1c1c68")
CZERN = zywa("84789a 665b7a 4c435e 3a3249 2c2538 1e1828")
BIEL_B = zywa("ffffff fbf8ff ece6f4 cec4dc a89cbc 80749a")
POMARANCZ = zywa("ffc070 ffa440 fc861c dc6a14 ac5018 78381c")
STAL_C = zywa("8c80a4 6c6284 524866 40384f 30293c 221c2c")
GRAFIT_K = zywa("8c84a4 6e6684 524a66 403a52 302b40 221e30")
FIOLET_K = zywa("a890e8 8870cc 6852ac 503e8c 3c2e6c 2a204c")
CYJ_K = zywa("a8ffff 70fbff 24ecfc 18c0d8 1894b0 186c88")
ROZ_K = zywa("ffa4dc ff78c8 ff3cac dc2c90 a42474 701c54")
OKNO = zywa("fff4a0 ffe868 ffd43c e8ac28 b07c24 785020")
# co świeci, ma gotowe barwy zamiast ramp
CYJAN, MAGNES, ZRENICA = "2CE8FF", "FF40D0", "140C20"
CIEMNE = {"n": ZRENICA, "k": ZRENICA}


class Neonowy(Gwiezdny):
    """Gwiezdny z obracaniem gotowej kości (jak w Ognisty)."""

    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self.obrot = {}

    def obroc(self, k, yaw, os_):
        """obraca gotową kość w bok o yaw stopni wokół pionowej osi w punkcie os_ = (x, z) w kostkach"""
        self.obrot[k] = (math.radians(yaw), os_)
        return self

    def czworokaty(self, k):
        w = super().czworokaty(k)
        if k in self.obrot:
            a, (ox, oz) = self.obrot[k]
            c, s = math.cos(a), math.sin(a)
            w = [([((x - ox) * c + (z - oz) * s + ox, y, (z - oz) * c - (x - ox) * s + oz) for x, y, z in r], (d[0] * c + d[2] * s, d[1], d[2] * c - d[0] * s), b) for r, d, b in w]
        return w

    def srodkuj(self, dz):
        super().srodkuj(dz)
        self.obrot = {k: (a, (x, z + dz)) for k, (a, (x, z)) in self.obrot.items()}
        return self

    def z_boku(self, k, wiersze, klucz, x0, x1, y, z):
        """obrazek z kostek ustawiony bokiem (lewa strona zwierzaka): z rośnie w prawo, y: górny brzeg"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn != ".":
                    self.pudlo(k, klucz[zn], x0, x1, y - r - 1, y - r, z + c, z + c + 1)
        return self

    def boki(self, k, z, v, g, wiersze, klucz, px=1.0):
        """ten sam obrazek na obu bokach; z: najmniejsze z, wiersze pisane jak na lewym boku (z rośnie w prawo)"""
        n = max(map(len, wiersze))
        self.wzorek(k, "lewo", z, v, -g, wiersze, klucz, px)
        return self.wzorek(k, "prawo", -z - n * px, v, g, [w.ljust(n, ".")[::-1] for w in wiersze], klucz, px)

    def plat(self, k, sciana, a0, a1, b0, b1, g, barwa):
        """jeden prostokąt tuż nad ścianką, w kostkach świata: przod i tyl (x, y), lewo i prawo (z, y), gora (x, z); g: położenie ścianki"""
        q = {"przod": [(a1, b0, g - .08), (a0, b0, g - .08), (a0, b1, g - .08), (a1, b1, g - .08)], "tyl": [(a0, b0, g + .08), (a1, b0, g + .08), (a1, b1, g + .08), (a0, b1, g + .08)],
             "lewo": [(g - .08, b0, a0), (g - .08, b0, a1), (g - .08, b1, a1), (g - .08, b1, a0)], "prawo": [(g + .08, b0, a1), (g + .08, b0, a0), (g + .08, b1, a0), (g + .08, b1, a1)],
             "gora": [(a0, g + .08, b1), (a1, g + .08, b1), (a1, g + .08, b0), (a0, g + .08, b0)]}[sciana]
        self.nakl.setdefault(k, []).append((q, SCIANY[sciana], barwa))
        return self


def twarz(m, y, z, powieka, x=2, pysk=True, **k):
    """buzia() na ciemnym futrze: oczy i pyszczek prawie czarne, bo zwykły brąz ginie na szarości"""
    buzia(m, y, z, powieka, usta=None, x=x, **k)
    m.maluj("Oczy", ZRENICA, lambda *p: True)
    if pysk:
        m.naklejka("Glowa", "przod", -1.6, y - 1.1, z, PYSZCZEK, CIEMNE, .4)


def mysz():
    """uszy większe od głowy, białe wąsy, po futrze biegną świecące ścieżki obwodu, różowy ogon zawija się z boku"""
    m = Neonowy(.125)
    m.kosc("Tulow", "", (0, .6, .15)).kosc("Glowa", "Tulow", (0, 1.0, -.1))
    pary(m, ("Ucho#", "Glowa", (.62, 1.85, -.1)), ("Noga#1", "Tulow", (.36, .5, -.35)), ("Noga#2", "Tulow", (.42, .5, .4)))
    m.kosc("Ogon", "Tulow", (0, .4, .65)).kosc("OczyObwod", "Tulow", neon=True).kosc("OczyIskra", "Glowa", neon=True)
    m.pudlo("Tulow", POPIEL, -4, 4, 2, 8, -3, 5).pudlo("Tulow", POPIEL, -5, 5, 1, 7, 0, 5)
    m.wzorek("OczyObwod", "przod", -4, 7, -3, [".c....cc", ".cc...c.", "..c.ccc.", "..ccc...", "....c..."], {"c": CYJAN})
    m.boki("OczyObwod", 0, 7, 5, ["..cc.", "..c..", "ccc..", "c...c", "c.ccc"], {"c": CYJAN})
    m.wzorek("OczyObwod", "tyl", -4, 8, 5, ["......c.", "...cccc.", "...c....", "...c...."], {"c": CYJAN})
    m.pudlo("Glowa", POPIEL, -6, 6, 8, 15, -7, 2).pudlo("Glowa", POPIEL, -5, 5, 7, 16, -6, 1).pudlo("Glowa", POPIEL, -3, 3, 16, 17, -5, 0)
    twarz(m, 12, -7, (POPIEL, 4))
    m.wzorek("OczyIskra", "przod", -1, 15, -7, ["c", "c"], {"c": CYJAN}).wzorek("OczyIskra", "gora", 0, -7, 15, ["c"], {"c": CYJAN}).wzorek("OczyIskra", "przod", -2, 16, -6, ["ccc"], {"c": CYJAN})
    m.wzorek("OczyIskra", "gora", -1, -6, 16, ["c"], {"c": CYJAN}).wzorek("OczyIskra", "przod", 0, 17, -5, ["c"], {"c": CYJAN}).wzorek("OczyIskra", "gora", -2, -5, 17, [".c", ".c", "cc", "c.", "c."], {"c": CYJAN})
    for s in (-1, 1):
        for y in (8.6, 10.2):
            m.klocek("Glowa", WAS, *sorted((5.8 * s, 8.6 * s)), y, y + .6, -6.2, -5.6)
    plaskorzezba(m, "UchoL", ("..bbbbb..", ".bbbbbbb.", "bbbbbbbbb", "bbbbbbbbb", "bbbbbbbbb", "bbbbbbbbb", "bbbbbbbbb", ".bbbbbbb.", "..bbbbb.."), {"b": POPIEL}, -11, 23, -2, 0)
    m.obraz("UchoL", "przod", 4, 21, [".rrr.", "rrrrr", "rrrrr", "rrrrr", ".rrr."], {"r": ROZ_U})
    m.pudlo("NogaL1", POPIEL, -4, -1, 2, 5, -5, -2).pudlo("NogaL1", LAPKA, -4, -1, 0, 2, -6, -2)
    m.pudlo("NogaL2", LAPKA, -5, -2, 0, 2, -1, 4)
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.pudlo("Ogon", ROZ_U, -5, 1, 2, 4, 5, 7).pudlo("Ogon", ROZ_U, -8, -5, 3, 5, 5, 7).pudlo("Ogon", ROZ_U, -10, -8, 4, 9, 5, 7).pudlo("Ogon", ROZ_U, -9, -6, 9, 11, 5, 7).przesun("Ogon", .6, 0, -.6)
    return m.zwierzak("mysz", r=1.2)  # uszy sięgają w ruchu dalej niż ogon, więc koło jest odrobinę większe od wyliczonego


def szop():
    """żółta bluza z kapturem na uszach, gogle ze świecącymi oczami, sznurki, puszysty ogon w paski"""
    m = Neonowy(.125)
    m.kosc("Tulow", "", (0, .7, 0)).kosc("Glowa", "Tulow", (0, 1.05, 0))
    m.kosc("Oczy", "Glowa", (0, 14.5 * .125, -8 * .125), neon=True, stale=True)
    pary(m, ("Ucho#", "Glowa", (.6, 2.3, -.1)), ("Reka#", "Tulow", (.6, .95, -.05)), ("Noga#1", "Tulow", (.32, .42, 0)))
    m.kosc("Ogon", "Tulow", (-.1, .4, .5))
    m.pudlo("Tulow", BLUZA, -4, 4, 2, 8, -3, 3)
    m.maluj("Tulow", (BLUZA, 3), lambda x, y, z: y < 3)
    for s in (-1, 1):
        a = sorted((1 * s, 2 * s))
        m.klocek("Tulow", JASNE, *a, 5, 8, -3.7, -3).klocek("Tulow", FUTRO, a[0] - .1, a[1] + .1, 3.8, 5, -3.9, -3)

    def kaptur(x, y, z):
        d = abs(y - 14)
        return BLUZA if abs(x) + d < 11.6 and (z < 2 or abs(x) < 6 and d < 5) else None

    def otwor(x, y, z=0):
        d = abs(y - 13.5)
        return abs(x) < 6 and d < 4.5 and abs(x) + d < 8.6
    m.bryla("Glowa", kaptur, -8, 8, 8, 20, -6, 3).bryla("Glowa", lambda x, y, z: None if otwor(x, y) else kaptur(x, y, z), -8, 8, 8, 20, -7, -6)
    m.pudlo("Glowa", BLUZA, -2, 2, 20, 21, -5, 1)
    m.maluj("Glowa", FUTRO, lambda x, y, z: z < -5 and otwor(x, y))
    m.pudlo("Glowa", GOGLE, -5, 5, 12, 17, -8, -6).pudlo("Glowa", JASNE, -3, 3, 9, 12, -8, -6).pudlo("Glowa", JASNE, -1, 1, 12, 13, -8, -6)
    m.obraz("Glowa", "przod", -5, 15, [".ssssssss.", ".ssssssss.", ".sss..sss."], {"s": SZKLO})
    m.obraz("Glowa", "przod", -5, 11, ["pp......pp"] * 2, {"p": "FFA2BA"})
    for u in (-3.6, 2):
        m.naklejka("Oczy", "przod", u, 15.6, -8, ["jjc", "jjc", "ccc", "ccc"], {"c": CYJAN, "j": "E4FFFF"}, .55)
    m.naklejka("Glowa", "przod", -1.6, 12.4, -8, PYSZCZEK, CIEMNE, .4)
    plaskorzezba(m, "UchoL", (".jjj.", "jjjjj", "jjjjj", "jjjjj", "jjjjj", "jjjj."), {"j": JASNE}, -7, 24, -3, -1)
    m.obraz("UchoL", "przod", 3, 22, [".ss", "sss", "sss"], {"s": FUTRO})
    m.pudlo("RekaL", BLUZA, -7, -4, 4, 8, -2, 1).pudlo("RekaL", BLUZA, -7, -4, 4, 6, -4, -2).pudlo("RekaL", FUTRO, -7, -4, 2, 4, -4, -1)
    m.pudlo("NogaL1", FUTRO, -4, -1, 0, 2, -5, 1).pudlo("NogaL1", FUTRO, -4, -1, 2, 3, -2, 1)
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12)
    para(m, "UchoL", "RekaL", "NogaL1")
    for x0, x1, y0, y1, z0, z1, b in ((-5, 0, 1, 3, 3, 6, JASNE), (-9, -2, 2, 4, 4, 8, FUTRO), (-11, -4, 4, 6, 4, 8, JASNE), (-12, -5, 6, 8, 4, 8, FUTRO), (-12, -6, 8, 10, 4, 8, JASNE), (-11, -7, 10, 11, 5, 7, FUTRO)):
        m.pudlo("Ogon", b, x0, x1, y0, y1, z0, z1)
    return m.zwierzak("szop")


def kameleon():
    """turkusowa głowa ze schodkowym grzebieniem, chabrowy garb w magentowe łuski i świecące kwadraty, ogon zwinięty w ślimaka"""
    m = Neonowy(.13)
    m.kosc("Tulow", "", (0, .8, .3)).kosc("Glowa", "Tulow", (0, 1.4, -.5))
    pary(m, ("Noga#1", "Tulow", (.55, .7, -.5)), ("Noga#2", "Tulow", (.55, .7, .75)))
    m.kosc("Ogon", "Tulow", (-.2, 1.3, .85)).kosc("OczyLuski", "Tulow", neon=True)
    # garb: stopnie wznoszą się za głową i opadają do ogona, na grzbiecie łuski
    for z0, z1, h in ((-5, -3, 11), (-3, 0, 13), (0, 4, 14), (4, 6, 12), (6, 8, 10)):
        m.pudlo("Tulow", CHABER, -5, 5, 4, h - 1, z0, z1).pudlo("Tulow", CHABER, -4, 4, h - 1, h, z0, z1)
    m.maluj("Tulow", MORSKI_K, lambda x, y, z: z < -3)
    m.maluj("Tulow", MAGENTA, lambda x, y, z: y < 5)
    m.obraz("Tulow", "przod", -5, 8, ["mm.mmm..mm", "...mm.mmm.", ".........."], {"m": MAGENTA})
    for z, y in ((-3, 13), (0, 14), (3, 14), (5, 12), (7, 10)):
        m.pudlo("Tulow", MAGENTA, -1, 1, y, y + 2 if z == 0 else y + 1, z, z + 2 if z != 7 else 8)
    LUSKI = ((-1.6, 1.4, 10.4, 11.6), (3, 7, 9, 10.2), (-3, 2, 6.8, 8), (3.6, 5.6, 5.4, 6.8), (4.6, 6, 11, 12), (0, 1.4, 5, 6))
    for s in (-1, 1):
        for z0, z1, y0, y1 in LUSKI:
            m.klocek("Tulow", MAGENTA, *sorted((5 * s, 5.5 * s)), y0, y1, z0, z1)
        for z, y in ((1.4, 11.6), (4.6, 7.4), (-2.4, 8.6)):
            m.klocek("OczyLuski", CYJAN, *sorted((4.8 * s, 5.4 * s)), y, y + 1.4, z, z + 1.4)
    # głowa z grzebieniem
    m.pudlo("Glowa", MORSKI_K, -6, 6, 9, 17, -12, -4).pudlo("Glowa", MORSKI_K, -5, 5, 8, 9, -11, -4)
    twarz(m, 13, -12, (MORSKI_K, 4), x=3)
    for r, y0, y1, z0, z1 in ((4, 17, 19, -9, -3), (3, 19, 21, -8, -2), (2, 21, 23, -6, -2)):
        m.pudlo("Glowa", MORSKI_K, -r, r, y0, y1, z0, z1)
    m.pudlo("Glowa", MAGENTA, -2, 2, 23, 24, -6, -1)
    for y, z in ((17, -11), (19, -10), (21, -8)):
        m.pudlo("Glowa", MAGENTA, -1, 1, y, y + 1, z, z + 2)
    m.pudlo("Glowa", MAGENTA, -1, 1, 19, 23, -2, -1).pudlo("Glowa", MAGENTA, -3, 3, 16, 19, -4, -2)
    for s in ("lewo", "prawo"):
        w = ("....mm..", ".....mmm", "......mm", "........", ".....mmm", "......mm")
        m.obraz("Glowa", s, -12 if s == "lewo" else 4, 16, [q[::1 if s == "lewo" else -1] for q in w], {"m": MAGENTA})
    for s in (-1, 1):
        m.pudlo("Glowa", MAGENTA, *sorted((6 * s, 7 * s)), 11, 13, -6, -4)
    # łapy
    m.pudlo("NogaL1", MORSKI_K, -6, -3, 0, 7, -6, -3).pudlo("NogaL1", MAGENTA, -6, -3, 3, 5, -6, -3).pudlo("NogaL1", MORSKI_K, -6, -3, 0, 2, -8, -6)
    m.pudlo("NogaL2", CHABER, -6, -3, 2, 7, 3, 7).pudlo("NogaL2", MAGENTA, -6, -3, 0, 2, 1, 7)
    para(m, "NogaL1", "NogaL2")
    for n, a in (("NogaL1", -6), ("NogaP1", 4)):
        m.pudlo(n, MAGENTA, a, a + 2, 0, 2, -8, -6)
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12).przesun("NogaL2", -.12).przesun("NogaP2", .12)
    m.z_boku("Ogon", ("tttmmmtt...", "tttmmmtttt.", ".......ttmm", "..tttt..mmm", ".ttttmm..mm", ".mm..mm..tt", ".mm.tt...tt", ".ttt....ttt", "..tttmmmtt.", "...ttmmmt.."), {"t": MORSKI_K, "m": MAGENTA}, -2, 0, 11, 6)
    m.przesun("Ogon", -1.5).obroc("Ogon", -58, (-3, 7))
    return m.srodkuj(-2).skaluj(.93).zwierzak("kameleon")


def pantera():
    """smukła, czarna, z neonowymi pasami i maską wokół oczu; ogon w kształcie S ze świecącym hakiem"""
    m = Neonowy(.135, brzeg=0)
    m.kosc("Tulow", "", (0, 1, .3)).kosc("Glowa", "Tulow", (0, 1.55, -.5))
    pary(m, ("Ucho#", "Glowa", (.65, 2.75, -.8)), ("Noga#1", "Tulow", (.4, .8, -.5)), ("Noga#2", "Tulow", (.42, .8, 1.05)))
    m.kosc("Ogon", "Tulow", (-.1, 1.2, 1.25)).kosc("OczyKita", "Ogon", neon=True).kosc("OczyMaska", "Glowa", neon=True).kosc("OczyPasy", "Tulow", neon=True)
    m.pudlo("Tulow", CZERN, -4, 4, 6, 12, -5, 1).pudlo("Tulow", CZERN, -3, 3, 6, 11, 1, 10).pudlo("Tulow", CZERN, -3, 3, 12, 13, -4, 0)
    # głowa
    m.pudlo("Glowa", CZERN, -6, 6, 11, 19, -12, -3).pudlo("Glowa", CZERN, -5, 5, 10, 11, -11, -4).pudlo("Glowa", CZERN, -5, 5, 19, 20, -11, -3).pudlo("Glowa", CZERN, -3, 3, 20, 21, -10, -4)
    twarz(m, 16, -12, (CZERN, 4), pysk=False)
    m.pudlo("Glowa", (CZERN, 1.4), -2, 2, 11, 14, -13, -12)
    m.naklejka("Glowa", "przod", -1.8, 14, -13, PYSZCZEK, CIEMNE, .45)
    plaskorzezba(m, "UchoL", (".ccc.", "ccccc", "ccccc", "ccccc", ".ccc."), {"c": CZERN}, -8, 24, -8, -6)
    m.obraz("UchoL", "przod", 4, 22, ["rr.", "rrr", ".rr"], {"r": ROZ_U})
    # łapy
    m.pudlo("NogaL1", CZERN, -5, -2, 0, 8, -6, -2).pudlo("NogaL1", CZERN, -5, -2, 0, 2, -8, -6)
    m.pudlo("NogaL2", CZERN, -5, -2, 4, 10, 5, 10).pudlo("NogaL2", CZERN, -5, -2, 0, 4, 6, 10).pudlo("NogaL2", CZERN, -5, -2, 0, 2, 4, 6)
    para(m, "UchoL", "NogaL1", "NogaL2")
    # maska: kreska nad okiem, w dół przy nosie; różowa smuga od czoła przez schodki głowy
    for s in (-1, 1):
        for x0, x1, y0, y1 in ((1.2, 6, 17, 17.8), (1.2, 2, 14, 17), (.6, 2, 13.3, 14)):
            m.plat("OczyMaska", "przod", *sorted((s * x0, s * x1)), y0, y1, -12, CYJAN)
        m.plat("OczyMaska", "lewo" if s < 0 else "prawo", -12, -10, 17, 17.8, 6 * s, CYJAN)
    for sc, b0, b1, g in (("przod", 17.6, 19, -12), ("gora", -12, -11, 19), ("przod", 19, 20, -11), ("gora", -11, -10, 20), ("przod", 20, 21, -10), ("gora", -10, -4, 21)):
        m.plat("OczyMaska", sc, -.5, .5, b0, b1, g, MAGNES)
    m.boki("OczyMaska", -8, 17, 6, ["...mm", "mmmm."], {"m": MAGNES}).boki("OczyMaska", -6, 13, 6, ["mmm"], {"m": MAGNES})
    # pasy z grzbietu schodzą po bokach na łapy
    m.plat("OczyPasy", "gora", -3, 3, -1, 0, 13, MAGNES).plat("OczyPasy", "gora", -3, 3, 2, 3, 11, MAGNES).plat("OczyPasy", "gora", -3, 3, 6, 7, 11, MAGNES)
    m.boki("OczyPasy", -5, 12, 4, ["....m.", "..mmm.", "..m...", ".mm..."], {"m": MAGNES}).boki("OczyPasy", 1, 11, 3, [".m...m", ".m....", "mm....", "m....."], {"m": MAGNES})
    for s, w in ((-1, "lewo"), (1, "prawo")):
        m.plat("OczyPasy", "gora", *sorted((3 * s, 4 * s)), -1, 0, 12, MAGNES).plat("OczyPasy", w, -1, 0, 12, 13, 3 * s, MAGNES)
        q = "L" if s < 0 else "P"
        for nr, z in ((1, -8), (2, 4)):
            k = "OczyNoga%s%d" % (q, nr)
            m.kosc(k, "Noga%s%d" % (q, nr), neon=True)
            for x in (2.75, 4.25):
                m.klocek(k, MAGNES, s * x - .45, s * x + .45, 0, 1.5, z - .3, z)
        m.wzorek("OczyNoga%s1" % q, w, -6 if s < 0 else 2, 8, 5 * s, [r[::-s] for r in (".m..", ".mm.", "..m.", "..m.", "mmm.")], {"m": MAGNES})
        m.wzorek("OczyNoga%s2" % q, w, 5 if s < 0 else -10, 10, 5 * s, [r[::-s] for r in (".m...", "mm...", "m....", "m....")], {"m": MAGNES}).plat("OczyNoga%s2" % q, "gora", *sorted((3 * s, 5 * s)), 6, 7, 10, MAGNES)
    # ogon: S ustawione skosem, żeby było je widać z przodu, z boku i z kamery gry
    S = (".mmmm.", "mmmmmm", "mm..cc", "mm.ccc", "cc.cc.", "ccc...", ".ccc..", "..mmm.", "...ccc", "....cc", "....cc", "...ccc", "cccccc", "cccc..")
    m.z_boku("Ogon", [r.replace("m", ".") for r in S], {"c": CZERN}, -2, 0, 22, 9).z_boku("OczyKita", [r.replace("c", ".") for r in S], {"m": MAGNES}, -2, 0, 22, 9)
    for k in ("Ogon", "OczyKita"):
        m.obroc(k, -48, (-1, 9))
    return m.srodkuj(-1).zwierzak("pantera")


def trex():
    """mecha-tyranozaur: biały pancerz, pomarańczowy grzebień, wizjer, słuchawki, rdzeń w piersi; szczęka rusza się osobno"""
    m = Neonowy(.13, brzeg=0)
    m.kosc("Tulow", "", (0, 1, .1)).kosc("Glowa", "Tulow", (0, 1.8, -.1))
    m.kosc("Oczy", "Glowa", (0, 19.5 * .13, -8 * .13), neon=True, stale=True).kosc("OczyRdzen", "Tulow", neon=True).kosc("OczySluch", "Glowa", neon=True)
    m.kosc("UchoSzczeka", "Glowa", (0, 1.8, -.5))
    pary(m, ("Reka#", "Tulow", (.65, 1.4, -.1)), ("Noga#1", "Tulow", (.65, .85, .15)))
    m.kosc("Ogon", "Tulow", (0, 1.05, .8))
    # tułów
    m.pudlo("Tulow", STAL_C, -4, 4, 5, 13, -3, 6).pudlo("Tulow", STAL_C, -3, 3, 13, 15, -3, 2)
    m.pudlo("Tulow", BIEL_B, -3, 3, 4, 8, -4, 5).pudlo("Tulow", POMARANCZ, -2, 2, 9, 12, -5, -3)
    m.klocek("OczyRdzen", CYJAN, -1.6, 1.6, 6.4, 8.8, -4.6, -3)
    m.pudlo("Tulow", POMARANCZ, -2, 2, 12, 15, 2, 5).pudlo("Tulow", POMARANCZ, -2, 2, 10, 13, 5, 7)
    # głowa: czaszka, brew nad wizjerem, pysk
    m.pudlo("Glowa", BIEL_B, -6, 6, 15, 23, -8, 1).pudlo("Glowa", BIEL_B, -5, 5, 23, 24, -8, 0).pudlo("Glowa", BIEL_B, -6, 6, 21, 23, -10, -8)
    m.maluj("Glowa", SZKLO, lambda x, y, z: 18 < y < 21 and (z < -7 or abs(x) > 5 and z < -4))
    m.pudlo("Glowa", BIEL_B, -5, 5, 14, 18, -13, -8)
    m.obraz("Glowa", "przod", -3, 16, ["k....k"], {"k": ZRENICA})
    for u in (-4, 2):
        m.naklejka("Oczy", "przod", u, 20.8, -8, ["jjcc", "jjcc", "cccc", "cccc", "cccc"], {"c": CYJAN, "j": "E4FFFF"}, .5)
    for x in (-5, -2.7, -.6, 1.5, 3.8):  # zęby
        m.klocek("Glowa", WAS, x, x + 1.2, 12.9, 14, -13.2, -12)
    for s in (-1, 1):
        for z in (-10.8, -8.6):
            m.klocek("Glowa", WAS, *sorted((4 * s, 5.2 * s)), 12.9, 14, z, z + 1.2)
    m.klocek("UchoSzczeka", SZKLO, -4.8, 4.8, 12.4, 14, -12.8, -7).klocek("UchoSzczeka", BIEL_B, -5, 5, 10.6, 12.4, -12.9, -4).klocek("UchoSzczeka", BIEL_B, -4.9, 4.9, 12.4, 14.6, -7.2, -4)
    # słuchawki
    for s, n in ((-1, "lewo"), (1, "prawo")):
        a = sorted((6 * s, 8 * s))
        m.bryla("Glowa", lambda x, y, z: POMARANCZ if abs(y - 18) + abs(z + 1) < 5 else None, *a, 15, 21, -4, 2)
        m.klocek("Glowa", SZKLO, *sorted((8 * s, 8.2 * s)), 16.4, 19.6, -2.6, .6)
        m.klocek("OczySluch", CYJAN, *sorted((8 * s, 8.6 * s)), 17, 19, -2, 0)
    # grzebień
    m.pudlo("Glowa", POMARANCZ, -1, 1, 23, 25, -9, -5).pudlo("Glowa", POMARANCZ, -1, 1, 24, 27, -5, 0).pudlo("Glowa", POMARANCZ, -1, 1, 21, 25, 0, 3).pudlo("Glowa", POMARANCZ, -1, 1, 17, 21, 1, 4)
    for s, w in ((-1, "lewo"), (1, "prawo")):  # neonowe szwy na grzebieniu
        for z0, z1, y0, y1 in ((-4, -1, 25, 25.8), (.6, 1.4, 21.6, 24)):
            m.plat("OczySluch", w, z0, z1, y0, y1, s, CYJAN)
    # ręce
    m.pudlo("RekaL", BIEL_B, -7, -4, 9, 12, -3, 1).pudlo("RekaL", STAL_C, -6, -4, 9, 11, -5, -3).pudlo("RekaL", BIEL_B, -7, -4, 9, 11, -8, -5)
    m.klocek("RekaL", BIEL_B, -6.9, -5.8, 7.4, 9, -8, -6.8).klocek("RekaL", BIEL_B, -5.2, -4.1, 7.4, 9, -8, -6.8)
    m.klocek("RekaP", BIEL_B, 5.8, 6.9, 7.4, 9, -8, -6.8).klocek("RekaP", BIEL_B, 4.1, 5.2, 7.4, 9, -8, -6.8)
    # nogi
    m.pudlo("NogaL1", BIEL_B, -8, -4, 4, 8, -2, 4).pudlo("NogaL1", BIEL_B, -8, -4, 3, 9, -1, 3).pudlo("NogaL1", STAL_C, -7, -4, 2, 3, -1, 3).pudlo("NogaL1", BIEL_B, -8, -4, 0, 2, -5, 1)
    m.obraz("NogaL1", "przod", 5, 1, ["k", "k"], {"k": (STAL_C, 3)}).obraz("NogaL1", "gora", -6, 4, ["k", "k"], {"k": (STAL_C, 3)})
    m.bryla("NogaL1", lambda x, y, z: POMARANCZ if abs(y - 5.5) + abs(z - 1) < 3.2 else None, -9, -8, 3, 8, -1, 3)
    para(m, "RekaL", "NogaL1")
    # ogon
    m.pudlo("Ogon", POMARANCZ, -3, 3, 6, 10, 6, 9).pudlo("Ogon", BIEL_B, -2, 2, 7, 10, 9, 12).pudlo("Ogon", POMARANCZ, -1, 1, 8, 12, 12, 14).pudlo("Ogon", POMARANCZ, -1, 1, 10, 14, 14, 15)
    m.kosc("OczySzew", "Ogon", neon=True).klocek("OczySzew", CYJAN, -2.2, 2.2, 6.8, 10.2, 10, 10.8)
    for k in ("Ogon", "OczySzew"):
        m.obroc(k, -32, (0, 6))
    return m.srodkuj(1).skaluj(.97).zwierzak("trex")


def kapsula_miasto():
    """Grafitowa kula ze schodkową cyjanową linią, różowy pas i różowe obręcze przy biegunach; za uszami wieżowce z zapalonymi oknami, po bokach błyskawice."""
    def skora(x, y, z):
        kat = math.degrees(math.atan2(2 * math.floor(x / 2) + 1, 2 * math.floor(z / 2) + 1)) % 90
        od, h = min(kat, 90 - kat), abs(y - 10)  # od: ile stopni od środka przodu, boku albo tyłu; h: ile kostek od pasa
        if 4 < h < 6 and od < 30 or 2 < h < 4 and od > 22:
            return CYJ_K
        return ROZ_K if 8 < h < 9 else GRAFIT_K

    def ozdoby(m):
        for x0, x1, y, z0, z1, b, d, o in ((-2, 2, 28, 1, 5, GRAFIT_K, ROZ_K, OKNO), (2, 5, 24, 2, 6, FIOLET_K, CYJ_K, CYJ_K), (-5, -2, 22, 2, 6, FIOLET_K, ROZ_K, OKNO)):
            m.pudlo("Uszy", b, x0, x1, 17, y, z0, z1).pudlo("Uszy", d, x0, x1, y, y + 1, z0, z1)  # wieżowiec z neonem na dachu
            for v in range(y - 2, 19, -2):
                w = ["o.oo", "oo.o"][v // 2 % 2][:x1 - x0]
                m.obraz("Uszy", "przod", -x1, v, [w], {"o": o}).obraz("Uszy", "tyl", x0, v, [w], {"o": o})
        m.pudlo("Uszy", CYJ_K, -1, 1, 29, 32, 2, 4)
        plaskie(m, "Uszy", ["...cc", "..cc.", ".cccc", "cccc.", "..cc.", ".cc.."], {"c": CYJ_K}, 8, 21, -2, 2, lustro=True)
    m = wspolne(skora, (ROZ_K, 2.6), ROZ_K, GRAFIT_K, (GRAFIT_K, 3), ozdoby)
    return zapisz(m, "kapsula_miasto")


WSZYSTKIE = {"kapsula_miasto": kapsula_miasto, "mysz": mysz, "szop": szop, "kameleon": kameleon, "pantera": pantera, "trex": trex}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
