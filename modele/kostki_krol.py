# -*- coding: utf-8 -*-
"""Zwierzaki i kula ROYAL ORB ze sklepu z małych kostek (styl MIX): panda, pingwin, wilk, gryf, pegaz, kitsune, kapsula_krol.
Wzory własne (propozycja agenta). Znak rodziny: królewskie złoto i korona; każdy następny ma więcej złota, światła i większą sylwetkę.

python -B modele/kostki_krol.py [id …]            → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
python -B modele/kostki_krol.py --render [id …]   → także narzedzia/mix/krol/<id>.png: 640 × 640, przezroczyste tło, poza 3/4 (do banera sklepu)
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:gryf zwierzak:kitsune:ruby kapsula:krol:0.6

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): cztery pierwsze litery Noga, Reka, Ucho, Ogon; Oczy… stoi sztywno na rodzicu, Skrz macha.
Ogon1 … Ogon7: ogony kitsune, każdy z własnym stawem. OgonPlaszcz, OgonOpaska: powiewają jak ogon.
OgonOrbita: kręci się wokół osi pochylonej o POCHYL i PRZECHYL (aureola pegaza, korona kitsune), więc musi być zbudowana w tym samym pochyleniu.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import ZLOTY, pary, zywa  # noqa: E402
from kostki_kapsuly import Kapsula, wspolne, zapisz  # noqa: E402
from kostki_kosmos import POCHYL, PRZECHYL, Gwiezdny, obrot  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_zwierzaki import BLYSK, LINIA, OKO, PYSZCZEK, buzia  # noqa: E402
from woksele import C11, KIER, ton  # noqa: E402

ZLOTO_K = zywa("fff4a8 ffe468 ffcc30 f0a020 c07424 8c5030")
GRANAT_K = zywa("7c9cf4 5078e4 3458cc 2844a4 20347c 1a2458")
RUBIN = zywa("ff8c98 fc5870 e42c50 b81c48 8c1c44 60183c")
SZAFIR = zywa("a8e4ff 6cc4ff 3898fc 2870d4 2450a0 20386c")
GRONOSTAJ = zywa("ffffff fffdfa fcf6f0 e8dce0 c4b4c4 948aa4")
KROPKI = "3A3050"
# panda
FUTRO_B = zywa("ffffff fffefa fcf8f2 e8e0e4 c0b4c8 908aa4")
FUTRO_C = zywa("847ca4 645c84 4a4468 383250 2a263e 1e1a2e")
LATA = zywa("948cb4 746c98 5c547c 484064 38324e 282238")
# pingwin
PING = zywa("7c98d0 5874b4 405894 304474 263458 1c2640")
DZIOB_P = zywa("ffd48c ffb850 fc9828 e07420 b05420 7c3c24")
PLASZCZ = zywa("ff8c84 f45460 d4304c ac2044 80183c 581434")
# wilk
LOD = zywa("b4d0fc 8cb0f0 6890dc 5074bc 405c98 304474")
LOD_J = zywa("ffffff fafdff f0f8ff d4e4f4 a8bcdc 7c8cb4")
LOD_C = zywa("6c84cc 4c62ac 3a4a8c 2e3a70 262e58 1c2040")
# gryf
LEW = zywa("ffd88c f8bc60 e49c40 bc7830 8c5428 5c3828")
PIORA = zywa("e0a070 c07c4c 9c5c38 78442c 583024 3c2020")
KREMOWE = zywa("fffef8 fffaee fff2dc ecd8c0 c8b0a0 988484")
SZPON = zywa("ffec90 ffdc58 fcc030 dc9428 a86c28 744828")
# pegaz
ANIOL = zywa("ffffff fffeff fdfaff e8e4f8 c0bce0 9088b4")
NIEBO = zywa("f0faff dcf2ff bce4ff 98c8f4 78a0d4 5c74a8")
SWIT = zywa("fff4c0 ffe894 ffd868 f0b850 c08c48 8c6448")
ROZANY = zywa("ffe8ec ffd4dc ffb8c8 f094ac c0708c 8c5070")
# kitsune
NOC = zywa("645a94 443c6c 2c264c 201b3a 17132c 0f0c1e")
NOC_J = zywa("a878f0 8450dc 6434b8 4c268c 381c68 281448")
# co świeci, ma gotowe barwy zamiast ramp
ZAR_1, ZAR_2, ZAR_3 = "FFF2A0", "FFD23A", "FFAE22"
KR_1, KR_2, KR_3 = "E8FFFF", "86ECFF", "58B4FF"
KR_F = "B08CFF"


class Krol(Gwiezdny):
    """Ścianki łączą się także pod tym, co je zasłania (jak w Kapsula), więc zostaje więcej trójkątów na kształt; kość da się obrócić wokół dowolnego punktu."""

    def __init__(self, *a, **k):
        super().__init__(*a, **dict({"brzeg": 0}, **k))
        self.bez, self.obroty, self.pam = {}, {}, {}

    def obroc(self, k, pochyl, w_bok, na_ramie, os_):
        """stopnie wokół punktu os_ (kostki): najpierw na ramię (oś Z), potem pochylenie (oś X, dodatnie: góra do tyłu), na końcu w bok (oś Y)"""
        self.obroty[k] = tuple(map(math.radians, (pochyl, w_bok, na_ramie))) + (os_,)
        return self

    def czworokaty(self, k):
        if k in self.pam:
            return self.pam[k]
        swieci = k in self.neon
        q = self.c_wierzch, self.c_spod
        if swieci:
            self.c_wierzch = self.c_spod = 0
        w = Kapsula._licz(self, k)
        self.c_wierzch, self.c_spod = q
        if swieci:
            w = [(r, d, ton(b, 1.0) if abs(d[0]) > .5 else ton(b, -1.2) if d[1] > .5 else ton(b, 1.8) if d[1] < -.5 else b) for r, d, b in w]
        o = self.odsun.get(k)
        if o:
            w = [([tuple(q + e for q, e in zip(p, o)) for p in r], d, b) for r, d, b in w]
        if k in self.obroty:
            kr, s = self._macierz(k), self.obroty[k][3]
            w = [([tuple(q + e for q, e in zip(kr([q - e for q, e in zip(p, s)]), s)) for p in r], kr(d), b) for r, d, b in w]
        self.pam[k] = w
        return w

    def _macierz(self, k):
        a, b, c, _ = self.obroty[k]

        def kr(p):
            x, y, z = p
            x, y = x * math.cos(c) - y * math.sin(c), x * math.sin(c) + y * math.cos(c)
            y, z = y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a)
            return x * math.cos(b) + z * math.sin(b), y, z * math.cos(b) - x * math.sin(b)
        return kr

    def krysztal(self, k, s, r, h, pochyl, na_ramie, barwy):
        """Schodkowy kryształ: trzy coraz cieńsze klocki ustawione skośnie. s: środek podstawy, r: pół szerokości, h: wysokość, barwy: od dołu"""
        a, c = math.radians(pochyl), math.radians(na_ramie)

        def kr(p, o=(0, 0, 0)):
            x, y, z = p
            x, y = x * math.cos(c) - y * math.sin(c), x * math.sin(c) + y * math.cos(c)
            y, z = y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a)
            return x + o[0], y + o[1], z + o[2]
        y0 = 0
        for i, (f, g) in enumerate(((1, .5), (.72, .3), (.4, .2))):
            n, y1 = len(self.nakl.setdefault(k, [])), y0 + h * g
            Gwiezdny.klocek(self, k, barwy[i], -r * f, r * f, y0, y1, -r * f, r * f)
            nowe = [(q, d, ton(b, -.8) if d[0] > 0 else ton(b, .7) if d[0] < 0 else b) for q, d, b in self.nakl[k][n:] if d[1] >= 0]
            self.nakl[k][n:] = [([kr(p, s) for p in q], kr(d), b) for q, d, b in nowe]
            y0 = y1
        return self

    def srodkuj(self, dz):
        super().srodkuj(dz)
        self.obroty = {k: (a, b, c, (s[0], s[1], s[2] + dz)) for k, (a, b, c, s) in self.obroty.items()}
        self.pam = {}
        return self

    def korona(self, k, x, y, z, r, zeby=2, barwa=ZLOTO_K, kamien=RUBIN, bok=SZAFIR, poduszka=None):
        """Znak rodziny: korona o boku 2r kostek stojąca na wysokości y, środek x, z (liczby całkowite): obręcz, cztery rogi i cztery zęby w połowie boków."""
        for a, b, c, d in ((-r, r, -r, 1 - r), (-r, r, r - 1, r), (-r, 1 - r, 1 - r, r - 1), (r - 1, r, 1 - r, r - 1)):
            self.pudlo(k, barwa, x + a, x + b, y, y + 2, z + c, z + d)
        for a in (-r, r - 1):
            for c in (-r, r - 1):
                self.pudlo(k, barwa, x + a, x + a + 1, y + 2, y + 2 + zeby, z + c, z + c + 1)
        for c in (-r, r - 1):
            self.pudlo(k, barwa, x - 1, x + 1, y + 2, y + 2 + zeby, z + c, z + c + 1).pudlo(k, barwa, x + c, x + c + 1, y + 2, y + 2 + zeby, z - 1, z + 1)
        if poduszka:
            self.pudlo(k, poduszka, x + 1 - r, x + r - 1, y + 1, y + 2, z + 1 - r, z + r - 1)
        self.klocek(k, kamien, x - .9, x + .9, y + .3, y + 2.1, z - r - .5, z - r)
        for s in (-1, 1):
            self.klocek(k, bok, *sorted((x + s * r, x + s * (r + .5))), y + .3, y + 2.1, z - .9, z + .9)
        return self


def godlo(m, k, x, y, z, px=1.0, barwa=ZLOTO_K):
    """mała płaska korona, wypukła o ułamek kostki: x, y środek dolnego brzegu, z ścianka, na której leży"""
    m.klocek(k, barwa, x - 2.5 * px, x + 2.5 * px, y, y + 1.2 * px, z - .7, z)
    for a in (-2.5, -.5, 1.5):
        m.klocek(k, barwa, x + a * px, x + (a + 1) * px, y + 1.2 * px, y + (3 if a == -.5 else 2.5) * px, z - .7, z)


def odbij(m, *kosci):
    """jak para(), ale razem z klockami i naklejkami spoza siatki kostek"""
    para(m, *kosci)
    for n in kosci:
        m.nakl[n.replace("L", "P")] = [([(-x, y, z) for x, y, z in r][::-1], (-d[0], d[1], d[2]), b) for r, d, b in m.nakl.get(n, [])]


def panda():
    """bramkarz: wielkie złote rękawice gotowe do obrony, granatowa opaska ze złotą koroną, końce opaski powiewają"""
    m = Krol(.13)
    m.kosc("Tulow", "", (0, .6, 0)).kosc("Glowa", "Tulow", (0, 1.15, -.05))
    pary(m, ("Ucho#", "Glowa", (.62, 2.35, -.1)), ("Reka#", "Tulow", (.62, 1.02, -.1)), ("Noga#1", "Tulow", (.38, .5, 0)))
    m.kosc("OgonOpaska", "Glowa", (-.7, 2.1, .4)).kosc("Ogon", "Tulow", (0, .6, .45))
    m.pudlo("Tulow", FUTRO_B, -5, 5, 2, 9, -3, 4).pudlo("Tulow", FUTRO_B, -4, 4, 3, 7, -4, -3)
    m.maluj("Tulow", FUTRO_C, lambda x, y, z: y > 7)
    m.pudlo("Glowa", FUTRO_B, -6, 6, 9, 18, -6, 3).pudlo("Glowa", FUTRO_B, -7, 7, 10, 14, -5, 2).pudlo("Glowa", FUTRO_B, -5, 5, 18, 19, -5, 2)
    m.maluj("Glowa", LATA, lambda x, y, z: z < -5 and (1 < abs(x) < 5 and 12 < y < 16 or 2 < abs(x) < 6 and 11 < y < 14))
    buzia(m, 14, -6, (LATA, 4))
    # opaska z godłem, węzeł z boku
    m.klocek("Glowa", GRANAT_K, -6.5, 6.5, 15.7, 17.7, -6.5, 3.5)
    godlo(m, "Glowa", 0, 15.5, -6.5, 1.1)
    m.klocek("Glowa", GRANAT_K, -7.6, -6.4, 15.3, 18.1, 1, 3.8)
    m.pudlo("OgonOpaska", GRANAT_K, -9, -7, 14, 16, 3, 5).pudlo("OgonOpaska", GRANAT_K, -10, -8, 11, 14, 4, 6).pudlo("OgonOpaska", ZLOTO_K, -10, -8, 10, 11, 4, 6)
    m.pudlo("OgonOpaska", GRANAT_K, -7, -5, 13, 15, 4, 6).pudlo("OgonOpaska", ZLOTO_K, -7, -5, 12, 13, 4, 6)
    plaskorzezba(m, "UchoL", (".cc.", "cccc", "cccc", "ccc."), {"c": FUTRO_C}, -8, 21, -2, 1)
    # łapa i rękawica: mankiet, dłoń z białą wkładką, cztery palce i kciuk do środka
    m.pudlo("RekaL", FUTRO_C, -8, -5, 5, 8, -4, 1).pudlo("RekaL", FUTRO_C, -10, -7, 4, 8, -7, -3).pudlo("RekaL", GRANAT_K, -11, -6, 6, 8, -8, -4)
    m.pudlo("RekaL", ZLOTO_K, -12, -6, 8, 12, -8, -5)
    for i, h in enumerate((13, 15, 14)):  # palce z przerwami
        m.klocek("RekaL", ZLOTO_K, -12 + 2.1 * i, -10.2 + 2.1 * i, 12, h, -8, -5.6)
    m.klocek("RekaL", ZLOTO_K, -6, -4.6, 8.6, 11, -8.4, -5.8)
    m.obraz("RekaL", "przod", 7, 11, ["wwww", "wwww", "wwww"], {"w": GRONOSTAJ})
    m.pudlo("NogaL1", FUTRO_C, -5, -1, 0, 4, -5, 2).przesun("NogaL1", -.14, 0, -.1).przesun("NogaP1", .14, 0, -.1)
    m.naklejka("NogaL1", "przod", 1.8, 2.9, -5, [".rr.", "rrrr", "rrrr"], {"r": "C89CB4"}, .6)
    para(m, "UchoL")
    odbij(m, "RekaL")
    m.lustro("NogaL1", "NogaP1").naklejka("NogaP1", "przod", -4.2, 2.9, -5, [".rr.", "rrrr", "rrrr"], {"r": "C89CB4"}, .6)
    m.pudlo("Ogon", FUTRO_B, -1, 1, 3, 5, 4, 6)
    return m


def pingwin():
    """mały król: płaszcz z gronostajem, który powiewa, i korona na bakier"""
    m = Krol(.13)
    m.kosc("Tulow", "", (0, .6, 0)).kosc("Glowa", "Tulow", (0, 1.25, -.05)).kosc("OgonPlaszcz", "Tulow", (0, 1.2, .4)).kosc("OczyKorona", "Glowa", (0, 2.5, 0))
    pary(m, ("Reka#", "Tulow", (.65, 1.0, -.2)), ("Noga#1", "Tulow", (.35, .3, -.1)))
    m.pudlo("Tulow", PING, -5, 5, 2, 9, -4, 4)
    m.pudlo("Tulow", GRONOSTAJ, -4, 4, 2, 8, -5, -4)
    m.pudlo("Glowa", PING, -6, 6, 9, 18, -6, 3).pudlo("Glowa", PING, -5, 5, 18, 19, -5, 2)
    m.maluj("Glowa", FUTRO_B, lambda x, y, z: z < -5 and (abs(x) < 5 and 10 < y < 15 or 1 < abs(x) < 4 and y < 16 or abs(x) < 4 and y < 11))
    buzia(m, 14, -6, (FUTRO_B, 4), usta=None)
    m.pudlo("Glowa", DZIOB_P, -2, 2, 10, 12, -8, -6).klocek("Glowa", (DZIOB_P, 3.2), -1.3, 1.3, 9.4, 10, -7.4, -6)
    # kołnierz z gronostaja, spinka
    m.klocek("Tulow", GRONOSTAJ, -7.3, 7.3, 7.4, 9.6, -5.6, 5.4)
    for i, x in enumerate((-5.6, -3.2, 2.4, 4.8)):
        m.naklejka("Tulow", "przod", x, 9 - .7 * (i % 2), -5.6, ["k", "k"], {"k": KROPKI}, .7)
    for x, g in (("lewo", -7.3), ("prawo", 7.3)):
        for i, z in enumerate((-3.4, -.6, 2.2)):
            m.naklejka("Tulow", x, z, 9 - .7 * (i % 2), g, ["k", "k"], {"k": KROPKI}, .7)
    m.klocek("Tulow", ZLOTO_K, -1.7, 1.7, 6.2, 9.4, -6.6, -5.6).klocek("Tulow", RUBIN, -.9, .9, 7, 8.8, -7.1, -6.6)
    # płaszcz: im niżej, tym szerszy
    for r, y0, y1, z in ((8, 7, 9, 5), (9, 4, 7, 6), (10, 2, 4, 7), (11, 0, 2, 8)):
        m.pudlo("OgonPlaszcz", PLASZCZ if y0 else GRONOSTAJ, -r, r, y0, y1, z - 2, z)
        for s in (-1, 1):
            m.pudlo("OgonPlaszcz", PLASZCZ if y0 else GRONOSTAJ, *sorted((s * (r - 2), s * r)), y0, y1, 0 if y0 > 5 else -2, z - 2)
    for i, x in enumerate(range(-9, 10, 3)):
        m.wzorek("OgonPlaszcz", "tyl", x - .4, 1.7 - .5 * (i % 2), 8, ["k"], {"k": KROPKI}, .8)
    for s, g in (("lewo", -11), ("prawo", 11)):
        for i, z in enumerate((-1, 1.6, 4.2, 6.6)):
            m.naklejka("OgonPlaszcz", s, z if g < 0 else -z - .8, 1.7 - .5 * (i % 2), g, ["k"], {"k": KROPKI}, .8)
    m.wzorek("OgonPlaszcz", "tyl", -2.5, 6.6, 6, ["y.y.y", "yyyyy", "yyyyy"], {"y": ZLOTO_K}, 1)
    m.pudlo("RekaL", PING, -7, -5, 3, 8, -4, 0).pudlo("RekaL", PING, -8, -6, 2, 5, -5, -2)
    m.pudlo("NogaL1", DZIOB_P, -5, -1, 0, 1, -7, 0).pudlo("NogaL1", DZIOB_P, -4, -2, 1, 2, -4, -1)
    para(m, "RekaL", "NogaL1")
    m.korona("OczyKorona", 0, 19, -1, 4, 2, poduszka=PLASZCZ).obroc("OczyKorona", -4, 0, -11, (0, 19, -1))
    return m


def wilk():
    """grzbiet porośnięty kryształami, kryształowy diadem na czole, śnieżna kryza, złota obroża z koroną"""
    m = Krol(.128)
    m.kosc("Tulow", "", (0, .95, .25)).kosc("Glowa", "Tulow", (0, 1.5, -.35))
    pary(m, ("Ucho#", "Glowa", (.5, 2.55, -.35)), ("Noga#1", "Tulow", (.42, .65, -.5)), ("Noga#2", "Tulow", (.42, .65, .95)))
    m.kosc("Ogon", "Tulow", (0, 1.15, 1.2)).kosc("OczyKrysztal", "Tulow", neon=True).kosc("OczyDiadem", "Glowa", neon=True).kosc("OczyKita", "Ogon", neon=True)
    m.pudlo("Tulow", LOD, -4, 4, 4, 11, -4, 9).pudlo("Tulow", LOD_C, -3, 3, 11, 12, -3, 8)
    m.maluj("Tulow", LOD_J, lambda x, y, z: y < 6)
    # kryza: schodki śnieżnego futra
    m.pudlo("Tulow", LOD_J, -5, 5, 6, 12, -6, -1).pudlo("Tulow", LOD_J, -6, 6, 8, 12, -5, 0).pudlo("Tulow", LOD_J, -3, 3, 4, 6, -6, -4)
    m.pudlo("Glowa", LOD, -6, 6, 11, 20, -9, 0).pudlo("Glowa", LOD_C, -5, 5, 20, 21, -8, 0)
    m.pudlo("Glowa", LOD_J, -7, 7, 11, 14, -7, -2).pudlo("Glowa", LOD_J, -8, -7, 12, 13, -6, -3).pudlo("Glowa", LOD_J, 7, 8, 12, 13, -6, -3)  # bokobrody
    m.maluj("Glowa", LOD_J, lambda x, y, z: z < -8 and (y < 14 or 2 < abs(x) < 5 and y > 18))
    m.maluj("Glowa", LOD_C, lambda x, y, z: z < -8 and abs(x) < 1 and y > 15)
    buzia(m, 16, -9, (LOD, 4), usta=None)
    m.pudlo("Glowa", LOD_J, -3, 3, 11, 14, -11, -9)
    m.naklejka("Glowa", "przod", -1.8, 14, -11, PYSZCZEK, {"n": LINIA, "k": LINIA}, .45)
    plaskorzezba(m, "UchoL", ("..cc.", "..cc.", ".cccc", ".cccc", "ccccc"), {"c": LOD_C}, -7, 25, -5, -2)
    m.obraz("UchoL", "przod", 4, 22, ["b", "bb", "bb"], {"b": KR_2})
    # diadem i kryształy na grzbiecie: największy w środku, od błękitu po fiolet
    G = (KR_3, KR_2, KR_1)
    F = (KR_F, KR_2, KR_1)
    for x, h, r in ((0, 5, 1.2),):
        m.krysztal("OczyDiadem", (x, 19.4, -8.6 + abs(x) * .3), r, h, -8, -x * 6, G)
    for x, y, z, r, h, p, n, b in ((0, 11, 2, 2.2, 17, 6, 0, G), (-3, 10, 2.4, 2, 16, 8, 34, F), (3, 10, 2.4, 2, 16, 8, -34, F), (0, 11, 5.6, 1.9, 13, 26, 0, F),
                                   (-3.4, 9, 5, 1.7, 11, 16, 56, G), (3.4, 9, 5, 1.7, 11, 16, -56, G), (-1.8, 10.5, 7.4, 1.4, 8, 42, 22, G), (1.8, 10.5, 7.4, 1.4, 8, 42, -22, G)):
        m.krysztal("OczyKrysztal", (x, y, z), r, h, p, n, b)
    # obroża z koroną
    m.klocek("Tulow", ZLOTO_K, -4.4, 4.4, 9.2, 11, -6.8, -5.6)
    godlo(m, "Tulow", 0, 6.6, -6.4, .95)
    for n, z in (("NogaL1", -6), ("NogaL2", 5)):
        m.pudlo(n, LOD, -5, -2, 2, 6, z, z + 4).pudlo(n, LOD_J, -5, -2, 0, 2, z - 1, z + 4)
        m.przesun(n, -.12, 0, -.12).przesun(n.replace("L", "P"), .12, 0, -.12)
    para(m, "UchoL", "NogaL1", "NogaL2")
    m.pudlo("Ogon", LOD, -2, 2, 8, 11, 9, 12).pudlo("Ogon", LOD, -3, 3, 9, 15, 11, 15).pudlo("Ogon", LOD_J, -2, 2, 15, 17, 11, 15)
    m.krysztal("OczyKita", (0, 16.6, 13), 1.5, 5, 12, 0, G)
    return m.srodkuj(-3)


def gryf():
    """orla głowa w wielkiej koronie, rozłożone skrzydła, złote szpony, ogon lwa z kitą"""
    m = Krol(.13)
    m.kosc("Tulow", "", (0, .95, .25)).kosc("Glowa", "Tulow", (0, 1.5, -.3)).kosc("OczyKorona", "Glowa", (0, 2.6, -.4))
    pary(m, ("Skrz#", "Tulow", (.55, 1.35, .3)), ("Noga#1", "Tulow", (.42, .65, -.45)), ("Noga#2", "Tulow", (.42, .65, .9)))
    m.kosc("Ogon", "Tulow", (0, 1.0, 1.15)).kosc("OczyKlejnot", "Tulow", neon=True)
    m.pudlo("Tulow", LEW, -4, 4, 4, 11, -4, 9)
    # pierś z piór: trzy schodki
    m.pudlo("Tulow", KREMOWE, -5, 5, 8, 12, -5, 0).pudlo("Tulow", KREMOWE, -4, 4, 6, 8, -5, -1).pudlo("Tulow", KREMOWE, -2, 2, 4, 6, -5, -3)
    m.pudlo("Glowa", KREMOWE, -6, 6, 11, 20, -8, 1).pudlo("Glowa", KREMOWE, -5, 5, 20, 21, -7, 0)
    m.pudlo("Glowa", KREMOWE, -7, 7, 11, 14, -5, 0).pudlo("Glowa", KREMOWE, -5, 5, 10, 16, 1, 3)
    m.maluj("Glowa", GRANAT_K, lambda x, y, z: z < -7 and (1 < abs(x) < 4 and 17 < y < 18 or 3 < abs(x) and 17 < y < 19 or abs(x) > 5 and y > 15) or z > 1 and y < 13)
    buzia(m, 16, -8, (KREMOWE, 4), usta=None)
    # dziób: gruby grzbiet, hak na końcu, ciemniejsza dolna szczęka
    m.pudlo("Glowa", SZPON, -2, 2, 13, 15, -11, -8).pudlo("Glowa", SZPON, -1, 1, 12, 14, -12, -11).pudlo("Glowa", (SZPON, 3.6), -2, 2, 12, 13, -10, -8)
    for s in (-1, 1):  # pędzelki uszu
        m.pudlo("Glowa", GRANAT_K, *sorted((s * 6, s * 7)), 16, 20, -4, 0).pudlo("Glowa", GRANAT_K, *sorted((s * 7, s * 8)), 18, 22, -3, 0)
    m.korona("OczyKorona", 0, 21, -3, 5, 3, poduszka=PLASZCZ)
    W = {"n": GRANAT_K, "s": SZAFIR, "k": KREMOWE, "g": ZLOTO_K}
    plaskorzezba(m, "SkrzL", ("..........gg.", ".......nnngg.", ".....nnnnnkgg", "....nnnnnnkkg", "...nnnnnnkkkg", "..nnnnnnskkgg", ".nnnnnnsskkg.", "nnnnnnsskkgg.", "nnnnnssskkg..",
                              "nnnnssskkgg..", ".nnssskkkg...", "..ssskkkgg...", "...skkkgg....", "....kkgg.....", ".....gg......"), W, -16, 28, 1, 3)
    plaskorzezba(m, "SkrzL", ("......gg", "....ggnn", "..ggnnn.", ".gnnnn..", "gnnnn...", "gnnn...."), W, -11, 25, 0, 1)
    m.klocek("OczyKlejnot", KR_2, -1.2, 1.2, 8, 10.4, -6.4, -5.6)
    m.klocek("Tulow", ZLOTO_K, -5.4, 5.4, 9.6, 11, -5.5, .4).klocek("Tulow", ZLOTO_K, -2, 2, 7.2, 11.2, -5.9, -5.2)
    m.pudlo("NogaL1", LEW, -5, -2, 3, 6, -5, -2).pudlo("NogaL1", SZPON, -5, -2, 0, 3, -5, -2)
    for a in (-5, -3):
        m.pudlo("NogaL1", SZPON, a, a + 1, 0, 1, -7, -5)
    m.pudlo("NogaL2", LEW, -5, -2, 1, 7, 5, 9).pudlo("NogaL2", KREMOWE, -5, -2, 0, 1, 4, 9)
    para(m, "SkrzL", "NogaL1", "NogaL2")
    for n, s in (("SkrzL", -1), ("SkrzP", 1)):
        m.obroc(n, 0, -s * 30, 0, (s * 4, 12, 2))
    for n in ("NogaL1", "NogaL2"):
        m.przesun(n, -.12).przesun(n.replace("L", "P"), .12)
    m.pudlo("Ogon", LEW, -1, 1, 7, 9, 9, 13).pudlo("Ogon", LEW, -1, 1, 8, 14, 12, 14).pudlo("Ogon", PIORA, -2, 2, 14, 18, 11, 15).pudlo("Ogon", ZLOTO_K, -1, 1, 18, 19, 12, 14)
    return m.srodkuj(-3).skaluj(.96)


AUREOLA = (0, 28, -3)


def pegaz():
    """śnieżnobiały, trzy rzędy piór w skrzydłach, grzywa w barwach świtu, końce piór świecą, nad głową świecąca aureola z kostek, która się kręci"""
    m = Krol(.128)
    m.kosc("Tulow", "", (0, 1.05, .2)).kosc("Glowa", "Tulow", (0, 1.65, -.3))
    pary(m, ("Ucho#", "Glowa", (.5, 2.75, -.3)), ("Skrz#", "Tulow", (.55, 1.45, .3)), ("Noga#1", "Tulow", (.38, .75, -.45)), ("Noga#2", "Tulow", (.38, .75, .85)))
    m.kosc("Ogon", "Tulow", (0, 1.3, 1.05)).kosc("OgonOrbita", "Glowa", tuple(q * m.krok for q in AUREOLA), neon=True).kosc("OczyKlejnot", "Tulow", neon=True)
    m.pudlo("Tulow", ANIOL, -4, 4, 5, 12, -4, 8).pudlo("Tulow", ANIOL, -3, 3, 10, 14, -5, 0)
    m.pudlo("Glowa", ANIOL, -5, 5, 12, 21, -8, 0).pudlo("Glowa", ANIOL, -4, 4, 21, 22, -7, 0)
    buzia(m, 17, -8, (ANIOL, 4))
    plaskorzezba(m, "UchoL", (".aa.", "aaaa", "aaaa", "aaa."), {"a": ANIOL}, -7, 25, -4, -2)
    m.obraz("UchoL", "przod", 4, 23, [".r", "rr"], {"r": "FFA8C0"})
    # grzywa: grzywka, grzebień i loki, od złota po róż
    m.pudlo("Glowa", SWIT, -1, 4, 20, 23, -9, -4).pudlo("Glowa", SWIT, 2, 5, 18, 20, -9, -7)
    m.pudlo("Glowa", SWIT, -3, 3, 21, 24, -4, 3).pudlo("Glowa", SWIT, -5, 5, 15, 22, 0, 4).pudlo("Glowa", ROZANY, -4, 4, 11, 19, 3, 6)
    for a, b in ((-7, -5), (5, 7)):
        m.pudlo("Glowa", SWIT, a, b, 15, 21, -2, 4).pudlo("Glowa", ROZANY, a, b, 11, 15, -1, 4)
    m.pierscien("OgonOrbita", AUREOLA, 4.2, 6.2, 1.5, 16, (ZAR_2, ZAR_1), POCHYL, PRZECHYL)
    W = {"a": ANIOL, "n": NIEBO, "g": ZLOTO_K, "r": SWIT}
    plaskorzezba(m, "SkrzL", ("........aaaa..", "......aaaaaaa.", "....aaaaaaaaag", "...aaaaaaaaagg", "..aaaaaannaag.", ".aaaaaannnnagg", ".aaaannnnnnaag", "aaaannnnnnaagg", "aaannnnnnaaag.", "aannnnnaaaagg.",
                              ".nnnnnaaaagg..", ".nnnaaaaaag...", "..aaaaaagg....", "..aaaaggg.....", "...agg........"), W, -17, 28, 1, 3)
    plaskorzezba(m, "SkrzL", (".......aaaa", ".....aaaaaa", "...aaaaaa..", "..aaaaa....", ".aaaaa.....", ".aaaa......", "aaa........"), W, -14, 27, 0, 1)
    m.klocek("Tulow", ZLOTO_K, -4.5, 4.5, 9, 10.8, -5.8, .4)
    godlo(m, "Tulow", 0, 7.6, -5.6, 1.1)
    m.klocek("OczyKlejnot", KR_2, -.8, .8, 7.6, 9.2, -6.8, -6.2)
    for n, z in (("NogaL1", -5), ("NogaL2", 5)):
        m.pudlo(n, ANIOL, -4, -1, 2, 7, z, z + 3).pudlo(n, ZLOTO_K, -4, -1, 0, 2, z, z + 3)
        m.przesun(n, -.12, 0, -.12 if z < 0 else .12).przesun(n.replace("L", "P"), .12, 0, -.12 if z < 0 else .12)
    para(m, "UchoL", "SkrzL", "NogaL1", "NogaL2")
    for n, s in (("SkrzL", -1), ("SkrzP", 1)):
        k = "OczyPiora" + n[-1]  # złote końce piór świecą
        m.kosc(k, n, (s * 1.6, 2.4, .8), neon=True)
        m.pola[k] = {p: ZAR_2 for p, b in m.pola[n].items() if b is ZLOTO_K}
        m.pola[n] = {p: b for p, b in m.pola[n].items() if b is not ZLOTO_K}
        for a, b in ((n, k), (k, n)):
            m.bez[a] = lambda p, d, c=b: tuple(q + e for q, e in zip(p, d)) in m.pola[c]
        for q in (n, k):
            m.obroc(q, 0, -s * 30, 0, (s * 4, 12, 2))
    m.pudlo("Ogon", SWIT, -1, 2, 10, 13, 8, 11).pudlo("Ogon", SWIT, -2, 2, 7, 14, 11, 14).pudlo("Ogon", ROZANY, -2, 2, 3, 7, 12, 15).pudlo("Ogon", GRONOSTAJ, -1, 1, 1, 3, 13, 15)
    return m.srodkuj(-3).skaluj(.94)


KORONA_K = (0, 28.4, -3.5)


def kitsune():
    """najrzadszy w grze: czarne futro, siedem ogonów ze złotym żarem na końcach, każdy porusza się osobno, bursztynowe oczy i korona, która wisi nad głową i się kręci"""
    m = Krol(.125)
    m.kosc("Tulow", "", (0, .9, .2)).kosc("Glowa", "Tulow", (0, 1.45, -.3))
    pary(m, ("Ucho#", "Glowa", (.55, 2.5, -.35)), ("Noga#1", "Tulow", (.38, .65, -.45)), ("Noga#2", "Tulow", (.38, .65, .8)))
    m.kosc("OgonOrbita", "Glowa", tuple(q * m.krok for q in KORONA_K), neon=True).kosc("OczyZnaki", "Glowa", neon=True).kosc("OczyZnakiT", "Tulow", neon=True)
    m.pudlo("Tulow", NOC, -4, 4, 4, 10, -4, 8)
    m.pudlo("Tulow", ZLOTO_K, -4, 4, 6, 11, -5, -2).pudlo("Tulow", ZLOTO_K, -2, 2, 4, 6, -5, -3)
    # głowa: szeroka, z bokobrodami w schodkach, dół pyska złoty
    m.pudlo("Glowa", NOC, -6, 6, 11, 20, -8, 0).pudlo("Glowa", NOC, -5, 5, 20, 21, -7, -1).pudlo("Glowa", NOC, -7, 7, 11, 15, -6, -1)
    m.pudlo("Glowa", ZLOTO_K, -8, -7, 11, 13, -6, -2).pudlo("Glowa", ZLOTO_K, 7, 8, 11, 13, -6, -2)
    m.maluj("Glowa", ZLOTO_K, lambda x, y, z: y < 13 and z < -4)
    buzia(m, 16, -8, (NOC, 4), usta=None, polik=None)
    m.nakl["Oczy"] = []
    for s in (-1, 1):
        u = -4 if s < 0 else 2
        m.maluj("Oczy", ZAR_3, lambda x, y, z: True)
        m.naklejka("Oczy", "przod", u, 17, -8, ["kkkk", "bbkk", "bbkk", "ykky", "ykky", "oyyo"], {"y": "FFC834", "o": "F08A18", "k": "2A1030", "b": BLYSK}, .5)
    m.pudlo("Glowa", KREMOWE, -2, 2, 11, 13, -10, -8)
    m.naklejka("Glowa", "przod", -1.6, 13, -10, PYSZCZEK, {"n": LINIA, "k": LINIA}, .4)
    plaskorzezba(m, "UchoL", ("..gg.", "..gg.", ".nnnn", ".nnnn", "nnnnn", "nnnnn"), {"n": NOC, "g": ZLOTO_K}, -8, 26, -5, -2)
    m.obraz("UchoL", "przod", 4, 23, [".g", "gg", "gg"], {"g": ZLOTO_K})
    # znaki na czole i bokach
    m.wzorek("OczyZnaki", "przod", -2.4, 20.6, -8, ["y....y", "yy..yy", ".yyyy.", "..yy.."], {"y": ZAR_2}, .8)  # sierp
    for u in (-4.9, 3.5):
        m.wzorek("OczyZnaki", "przod", u, 19.4, -8, ["yy"], {"y": ZAR_2}, .7)
    for s in ("lewo", "prawo"):
        g = -4 if s == "lewo" else 4
        w = ("..yy....", ".y..yy..", ".y....y.", "..yyyy..")
        m.wzorek("OczyZnakiT", s, 0 if g < 0 else -8, 9.4, g, w if g < 0 else [q[::-1] for q in w], {"y": ZAR_2}, .9)
    for n, z in (("NogaL1", -5), ("NogaL2", 4)):
        m.pudlo(n, NOC, -4, -1, 1, 6, z, z + 3).pudlo(n, ZLOTO_K, -4, -1, 0, 1, z - 1, z + 3)
        m.klocek(n, ZLOTO_K, -4.4, -.6, 2.6, 3.8, z - .4, z + 3.4)
        m.przesun(n, -.12, 0, -.12).przesun(n.replace("L", "P"), .12, 0, -.12)
    para(m, "UchoL")
    for n, z in (("NogaP1", -5), ("NogaP2", 4)):
        m.lustro(n.replace("P", "L"), n)
        m.klocek(n, ZLOTO_K, .6, 4.4, 2.6, 3.8, z - .4, z + 3.4)
    # wachlarz ogonów: każdy zbudowany prosto w górę i obrócony wokół nasady; co drugi pół kostki dalej, więc się nie przenikają
    for i, (kat, dl, poch) in enumerate(((-77, 12, 14), (-53, 15, 12), (-28, 18, 10), (0, 16, 8), (28, 18, 10), (53, 15, 12), (77, 12, 14)), 1):
        n, k = "Ogon%d" % i, "OczyKita%d" % i
        x, y, z = 0, 7, 8 + 2 * (i % 2)
        m.kosc(n, "Tulow", (x * m.krok, y * m.krok, z * m.krok)).kosc(k, n, neon=True)
        m.pudlo(n, NOC, -1, 1, y, y + 5, z - 1, z + 1).pudlo(n, NOC, -2, 2, y + 5, y + dl - 7, z - 1, z + 1).pudlo(n, (NOC_J, 4), -3, 3, y + dl - 7, y + dl - 5, z - 1, z + 2).pudlo(n, (NOC_J, 2.6), -3, 3, y + dl - 5, y + dl - 3, z - 1, z + 2)
        m.pudlo(k, ZAR_3, -3, 3, y + dl - 3, y + dl - 1, z - 1, z + 2).pudlo(k, ZAR_2, -2, 2, y + dl - 1, y + dl + 1, z - 1, z + 2).pudlo(k, ZAR_1, -1, 1, y + dl + 1, y + dl + 2, z - 1, z + 1)
        for q in (n, k):
            m.obroc(q, poch, 0, kat, (x, y, z))
    # korona: obręcz i zęby z kostek w kole, pochylona tak samo jak oś obrotu
    m.pierscien("OgonOrbita", KORONA_K, 3.4, 4.6, 1.4, 12, (ZAR_3, ZAR_2), POCHYL, PRZECHYL)
    for i in range(6):
        a = math.radians(60 * i + 15)
        for h, r, b in ((1.6, .75, ZAR_2), (3, .45, ZAR_1)):
            n = len(m.nakl["OgonOrbita"])
            m.klocek("OgonOrbita", b, 4 * math.sin(a) - r, 4 * math.sin(a) + r, h - 1, h + .4, -4 * math.cos(a) - r, -4 * math.cos(a) + r)
            m.nakl["OgonOrbita"][n:] = [([obrot(p, POCHYL, PRZECHYL, KORONA_K) for p in q], obrot(d, POCHYL, PRZECHYL), c) for q, d, c in m.nakl["OgonOrbita"][n:]]
    return m.srodkuj(-4).skaluj(.97)


def kapsula_krol():
    """Królewski klejnot: granatowa kula ze złotymi obręczami na krzyż, pas z gronostaja, między uszami korona z rubinem"""
    def skora(x, y, z):  # jak królewskie jabłko: złota obręcz na krzyż przez wieko, złote dno
        return ZLOTO_K if y < 3 or y > 10 and (abs(x) < 2 or abs(z) < 2 and not (y > 15 and abs(x) > 3)) else GRANAT_K  # pod uszami bez złota: leżą równo z kulą

    def ozdoby(m):
        Krol.korona(m, "Uszy", 0, 19, 0, 4, 3, poduszka=RUBIN)
    m = wspolne(skora, GRONOSTAJ, ZLOTO_K, GRANAT_K, GRANAT_K, ozdoby)
    for p in m.pola["KrawD"]:  # czarne cętki gronostaja
        nr = round(math.degrees(math.atan2(p[0] + .5, p[2] + .5)) / 5)
        if nr % 5 == 0 and p[1] == 8 + nr // 5 % 2:
            for d in KIER:
                if not d[1]:
                    m.sciany["KrawD"][p, d] = KROPKI
    for k, dy, dz in (("Uszy", .06, -.12), ("KrawG", .08, 0)):  # o włos od kuli, bo ścianki leżące równo migoczą
        w = m.czworokaty(k)
        w[:] = [([(x, y + dy, z + dz) for x, y, z in r], d, b) for r, d, b in w]
    return m


WSZYSTKIE = {"kapsula_krol": kapsula_krol, "panda": panda, "pingwin": pingwin, "wilk": wilk, "gryf": gryf, "pegaz": pegaz, "kitsune": kitsune}


# ------------------------------------------------------------ rendery do banera
def render(m, plik, px=640, kat=-32, wys=14, probki=2, dal=9.0):
    """Czysty obrazek na przezroczystym tle: światło z lewej u góry, świecące części bez cienia. kat: 0 to przód, ujemny: widać prawą stronę patrzącego"""
    import numpy as np
    from PIL import Image
    n = px * probki
    a, h = math.radians(kat), math.radians(wys)
    przod = np.array([math.sin(a) * math.cos(h), math.sin(h), -math.cos(a) * math.cos(h)])  # od modelu do oka
    prawo = np.cross((0, 1, 0), przod); prawo /= np.linalg.norm(prawo)
    gora = np.cross(przod, prawo)
    R = np.array([prawo, gora, przod])
    sw = R.T @ np.array([-.45, .72, .53])
    Q = [(np.array(r) * m.krok, np.array(d), b, k in m.neon) for k, _, _ in m.kosci if k != "Zar" for r, d, b in m.czworokaty(k)]
    wsz = np.concatenate([q[0] for q in Q])
    sr = (wsz.min(0) + wsz.max(0)) / 2
    r = np.linalg.norm(wsz - sr, axis=1).max()

    def rzut(p):
        q = (p - sr) @ R.T
        f = dal * r / (dal * r - q[:, 2])
        return np.stack([q[:, 0] * f, q[:, 1] * f, 1 / (dal * r - q[:, 2])], 1)
    e = rzut(wsz)
    lo, hi = e[:, :2].min(0), e[:, :2].max(0)
    sk, sro = n * .94 / (hi - lo).max(), (lo + hi) / 2
    img, alfa, zb = np.zeros((n, n, 3)), np.zeros((n, n)), np.zeros((n, n))
    for p, d, b, neon in Q:
        nr = np.cross(p[1] - p[0], p[2] - p[0])
        if (R @ nr)[2] <= 0 and ((dal * r * przod + sr - p[0]) @ nr) <= 0:
            continue
        kol = np.array([int(b[i:i + 2], 16) for i in (0, 2, 4)]) / 255
        if not neon:
            q = d / (np.linalg.norm(d) or 1)
            kol = kol * (.74 + .34 * max(0, q @ sw))
            l = kol @ (.3, .59, .11)
            kol = l + (kol - l) * 1.12
        s = rzut(p)
        s[:, 0], s[:, 1] = n / 2 + (s[:, 0] - sro[0]) * sk, n / 2 - (s[:, 1] - sro[1]) * sk
        for t in ((0, 1, 2), (0, 2, 3)):
            A, B, C = s[list(t)]
            pole = (B[0] - A[0]) * (C[1] - A[1]) - (B[1] - A[1]) * (C[0] - A[0])
            if abs(pole) < 1e-9:
                continue
            x0, x1 = max(0, int(min(A[0], B[0], C[0]))), min(n, int(max(A[0], B[0], C[0])) + 2)
            y0, y1 = max(0, int(min(A[1], B[1], C[1]))), min(n, int(max(A[1], B[1], C[1])) + 2)
            X, Y = np.meshgrid(np.arange(x0, x1) + .5, np.arange(y0, y1) + .5)
            u = ((B[0] - X) * (C[1] - Y) - (B[1] - Y) * (C[0] - X)) / pole
            v = ((C[0] - X) * (A[1] - Y) - (C[1] - Y) * (A[0] - X)) / pole
            w = 1 - u - v
            z = u * A[2] + v * B[2] + w * C[2]
            ok = (u >= -1e-6) & (v >= -1e-6) & (w >= -1e-6) & (z > zb[y0:y1, x0:x1])
            zb[y0:y1, x0:x1][ok] = z[ok]
            img[y0:y1, x0:x1][ok] = kol
            alfa[y0:y1, x0:x1][ok] = 1
    img, alfa = img.reshape(px, probki, px, probki, 3), alfa.reshape(px, probki, px, probki)
    s = alfa.sum((1, 3))
    kol = img.sum((1, 3)) / np.maximum(s, 1)[..., None]
    w = np.concatenate([np.clip(kol, 0, 1) * 255, (s / probki ** 2 * 255)[..., None]], 2)
    os.makedirs(os.path.dirname(plik), exist_ok=True)
    Image.fromarray((w + .5).astype(np.uint8), "RGBA").save(plik, optimize=True)


if __name__ == "__main__":
    arg = sys.argv[1:]
    rend = "--render" in arg
    for n_ in [q for q in arg if q[:2] != "--"] or WSZYSTKIE:
        m_ = WSZYSTKIE[n_]()
        print(n_, zapisz(m_, n_) if n_ == "kapsula_krol" else m_.zwierzak(n_), "trójkątów", "promień %.2f wys %.2f" % (m_.rozmiar()[2] * .8, m_.rozmiar()[1]), "części", sum(1 for k, _, _ in m_.kosci if m_.czworokaty(k)))
        if rend:
            render(m_, os.path.join(C11, "narzedzia", "mix", "krol", n_ + ".png"), kat={"gryf": -24, "pegaz": -24, "kitsune": -30, "kapsula_krol": -20}.get(n_, -32))
