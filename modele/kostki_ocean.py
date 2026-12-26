# -*- coding: utf-8 -*-
"""Zwierzaki i kapsuła krainy CORAL COVE z małych kostek (styl MIX): krab, foka, osmiornica, rekin, wieloryb, kapsula_ocean.
Wzory: górny rząd arkusza mix11_zwierzaki i czwarta kapsuła z mix12_rzeczy. Układ i zasady jak w kostki_candy.py i kostki_kapsuly.py.

python -B modele/kostki_ocean.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:krab zwierzak:rekin:diamond kapsula:ocean:0.6

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): Noga, Reka, Ucho i Ogon mają swój ruch, a każda inna macha w bok jak skrzydło (L i P w lustrze).
Dlatego szczypce, płetwy, boczne macki i strugi fontanny nazywają się Skrz…, Macka… i Struga…: machają w biegu i z radości.
Staw tułowia i głowy leży blisko środka części, bo z niego liczy się jej pudełko (kadry kapsuły, podgląd).
Wszystkie zwierzaki z wody poruszają się po ziemi podskokami i leżą spodem na y = 0, więc nic nie wchodzi w trawę.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import LAPA, Zwierz, pary, zywa  # noqa: E402
from kostki_kapsuly import plaskie, wspolne, zapisz  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_zwierzaki import OKO, buzia  # noqa: E402
from woksele import C11  # noqa: E402

KORAL = zywa("ffc09a ffa07a fb744c e2553a c03c34 8c2a38")
MUSZLA = zywa("fffcf8 fff4ec fce8dc eccec4 ccaaac 9a7c90")
PREGA = zywa("ffd8b8 ffc49c fcac84 e88e6c c47060 905060")
FOCZY = zywa("ccd4f6 b6c0ec a0aad8 8490c4 6a76aa 505888")
PYSK = zywa("ffffff fffafa faf0f2 e6dae6 c4b8d0 988eb0")
CZERWIEN = zywa("ff8c80 fa5c54 ea3038 c82438 9c1c3c 681838")
MACKA = zywa("dcb0ff cc94f4 b878e6 9c5ccc 7c44a8 563080")
PRZYSSAWKA = zywa("ffc8dc ffb0cc fd9aba e87ca4 c46090 904870")
CZERN = zywa("6c6684 524c68 3c344c 2e263c 241e32 1a1626")
GALON = zywa("fff2a0 ffe06c ffc628 f0a01c c87820 905028")
ZLOTA = zywa("fff08c ffe05c ffcc32 ec9a14 c87418 904c24")
KORONA = zywa("fffcd0 fff4a4 ffea74 f8bc34 d08c28 98602c")
SKRZYNIA = zywa("c88a5c b06c44 945434 744028 583024 40241e")
SZAFIR = zywa("7ea2ff 5c84f0 3c64d8 2a4cb8 203c98 1c2c6c")
CYJAN = zywa("d8ffff 9cfcff 58f4ff 30d0ec 1ca4d0 207aa8")
LAZUR = zywa("b4ecff 7cd4ff 48b8ff 2c90f0 2468c8 204490")
PERLOWA = zywa("ffffff fcfcff f2f2fa dcdcec b4b4d0 8c8cb0")
PERLA = zywa("ffffff f8fcff e4f0fc c4d4f0 a0acdc 787cb4")
GALAZ = zywa("ffb8a8 ff948c fc6c70 e04c5c b0384c 782c40")
KORAL_J = zywa("ffd0c4 ffb0a8 ff8c8c ec6c78 c05064 843c50")
MORSKA = zywa("98f0e8 5cdcd4 2cc0bc 1c9ca4 187c8c 145c70")


class Morskie(Zwierz):
    """Kości z neon=True świecą: w pliku danych dostają pole neon = true (czyta je Siatka.luau, a dopóki go nie zna, części są po prostu jasne)."""

    def klocek(self, k, *a):  # świecąca część nie ma cienia, więc kanty widać tylko dzięki ciemniejszym bokom
        self.BOK = 1.2 if k in self.neon else 0
        super().klocek(k, *a)
        self.BOK = 0
        return self

    def zwierzak(self, id_, **k):
        tr = super().zwierzak(id_, **k)
        plik = os.path.join(C11, "zrodla", "wspolne", "Zwierzaki", "Dane", id_ + ".luau")
        t = open(plik, encoding="utf-8").read()
        for n in self.neon:
            t = t.replace('{ kosc = "%s", v =' % n, '{ kosc = "%s", neon = true, v =' % n)
        open(plik, "w", encoding="utf-8", newline="\n").write(t)
        return tr


def krab():
    """wielkie szczypce uniesione nad głowę, na głowie muszelka w pręgi, sześć nóg z kolanami"""
    m = Zwierz(.135)
    m.kosc("Tulow", "", (0, .5, 0)).kosc("Glowa", "Tulow", (0, 1.25, -.1))
    pary(m, ("Skrz#", "Tulow", (1, .95, -.27)), ("Noga#1", "Tulow", (.55, .5, -.5)), ("Noga#2", "Tulow", (.6, .6, .1)), ("Noga#3", "Tulow", (.6, .6, .5)))
    m.pudlo("Tulow", KORAL, -4, 4, 2, 5, -4, 4).pudlo("Tulow", MUSZLA, -3, 3, 2, 4, -5, -4)
    m.pudlo("Glowa", KORAL, -5, 5, 4, 11, -6, 3).pudlo("Glowa", KORAL, -4, 4, 11, 12, -5, 2)
    buzia(m, 9, -6, (KORAL, 4))
    # muszelka: trzy piętra, każde z pręgą u dołu, coraz dalej w bok
    for x0, x1, y, z0, z1 in ((-3, 3, 12, -4, 2), (-3, 1, 14, -3, 1), (-3, -1, 16, -2, 0)):
        m.pudlo("Glowa", MUSZLA, x0, x1, y, y + 2, z0, z1).pudlo("Glowa", PREGA, x0, x1, y, y + 1, z0, z1)
    plaskorzezba(m, "SkrzL", ("..ccc.", ".ccccc", "....cc", "cc..cc", "cc..cc", "cccccc", "cccccc", ".cccc."), {"c": KORAL}, -11, 15, -4, 0)
    m.pudlo("SkrzL", KORAL, -9, -7, 5, 7, -3, -1).pudlo("SkrzL", KORAL, -7, -4, 4, 6, -3, -1)
    for n, a, z in (("NogaL1", -6, -6), ("NogaL2", -8, -1), ("NogaL3", -7, 2)):
        m.pudlo(n, KORAL, a, -3, 3, 5, z, z + 2).pudlo(n, KORAL, a, a + 2, 1, 3, z, z + 2).pudlo(n, (KORAL, 3.5), a, a + 2, 0, 1, z, z + 2)
    para(m, "SkrzL", "NogaL1", "NogaL2", "NogaL3")
    return m.zwierzak("krab")


def pilka(m, k, s, r):
    """piłka plażowa w kliny: biały środek od każdej strony, po bokach czerwone, na rogach znowu białe"""
    def f(x, y, z):
        x, y, z = x - s[0], y - s[1], z - s[2]
        if x * x + y * y + z * z > r * r + .6:
            return None
        return CZERWIEN if abs(y) > r - 1 or 1 < min(abs(x), abs(z)) < 2 else PYSK
    m.bryla(k, f, *(int(q) for a in s for q in (a - r, a + r)))


def foka():
    """siedzi na płetwach, na czubku głowy balansuje piłką plażową (kość UchoP: piłka kiwa się i co jakiś czas drży)"""
    m = Zwierz(.125)
    m.kosc("Tulow", "", (0, .45, .1)).kosc("Glowa", "Tulow", (0, .85, -.15))
    m.kosc("UchoP", "Glowa", (0, 1.94, -.25))
    pary(m, ("Noga#1", "Tulow", (.42, .35, -.3)))
    m.kosc("Ogon", "Tulow", (0, .25, .9))
    m.pudlo("Tulow", FOCZY, -4, 4, 1, 6, -4, 2).pudlo("Tulow", FOCZY, -4, 4, 0, 4, -3, 5).pudlo("Tulow", FOCZY, -3, 3, 0, 3, 5, 8)
    m.maluj("Tulow", PYSK, lambda x, y, z: abs(x) < 3 and z < -2 and y < 6)
    m.pudlo("Glowa", FOCZY, -5, 5, 6, 13, -6, 2).pudlo("Glowa", FOCZY, -4, 4, 13, 14, -5, 1).pudlo("Glowa", FOCZY, -4, 4, 6, 12, 2, 3)
    m.pudlo("Glowa", PYSK, -6, 6, 6, 9, -6, -3)
    m.obraz("Glowa", "przod", -5, 9, ["...wwww...", "wwwwwwwwww", "wwwwwwwwww"], {"w": PYSK})
    buzia(m, 11, -6, (FOCZY, 4), nos=OKO, polik=None)
    for u in (-6, 4):
        m.naklejka("Glowa", "przod", u, 8.4, -6, ["kkkk", "....", "kkkk"], {"k": OKO}, .5)
    m.pudlo("Glowa", CZERN, -1, 1, 14, 15, -3, -1)
    pilka(m, "UchoP", (0, 19, -2), 4)
    m.pudlo("NogaL1", FOCZY, -6, -3, 1, 4, -4, -1).pudlo("NogaL1", FOCZY, -9, -4, 0, 2, -6, -2).pudlo("NogaL1", FOCZY, -8, -5, 2, 3, -5, -2)
    para(m, "NogaL1")
    m.pudlo("Ogon", FOCZY, -2, 2, 1, 4, 7, 10)
    for a, b in ((-5, -1), (1, 5)):
        m.pudlo("Ogon", FOCZY, a, b, 3, 6, 9, 11).pudlo("Ogon", FOCZY, a + (a > 0), b - (a < 0), 6, 7, 9, 11)
    return m.zwierzak("foka")


def osmiornica():
    """kapitan: trójgraniasty kapelusz z kocią łapką, klapka na oku, węzeł chustki; osiem macek, przednie dwie podnosi z radości, boczne wiosłują"""
    m = Zwierz(.125)
    m.kosc("Tulow", "", (0, .5, 0)).kosc("Glowa", "Tulow", (0, 1.4, 0))
    pary(m, ("Reka#", "Tulow", (.33, .5, -.45)), ("Macka#1", "Tulow", (.5, .5, -.3)), ("Macka#2", "Tulow", (.5, .5, .2)), ("Ogon#", "Tulow", (.33, .5, .4)))
    m.kosc("Ogon", "Glowa", (-.6, 1.5, .1))
    m.pudlo("Tulow", MACKA, -4, 4, 2, 5, -4, 4)
    m.pudlo("Glowa", MACKA, -5, 5, 5, 13, -5, 4)
    buzia(m, 10, -5, (MACKA, 4), nos=OKO)
    # opaska na oku po prawej patrzącego: znika oko, zostaje klapka i skośny pasek dookoła głowy
    m.usun("Oczy", -5, 0, 0, 20, -9, 9)
    m.nakl["Oczy"] = [q for q in m.nakl["Oczy"] if q[0][0][0] > 0]
    m.pudlo("Glowa", MACKA, -4, -2, 8, 11, -5, -4)
    for q in [q for q in m.sciany["Glowa"] if q[0][0] < 0 and 8 <= q[0][1] < 11]:
        del m.sciany["Glowa"][q]
    m.klocek("Glowa", CZERN, -4.6, -1.4, 8.2, 10.8, -5.8, -5)
    for i in range(4):
        m.klocek("Glowa", CZERN, -1.6 + i * .8, -.6 + i * .8, 10 + i * .6, 10.8 + i * .6, -5.4, -5)
    m.klocek("Glowa", CZERN, -5.4, -4.4, 7.6, 8.6, -5.4, -4.4)
    for i in range(4):
        m.klocek("Glowa", CZERN, -5.4, -5, 7 - i * .5, 7.8 - i * .5, -4.5 + i * 1.4, -3 + i * 1.4)
    # trójgraniasty kapelusz: przednia ścianka ze złotym galonem, łapka zamiast czaszki
    PRZOD = ("......yyyy......", "....yyyyyyyy....", "...yykkkkkkyy...", "...ykkkkkkkky...", "..yykkkkkkkkyy..", "yyykkkkkkkkkkyyy", "yykkkkkkkkkkkkyy", "kkkkkkkkkkkkkkkk", ".kkkkkkkkkkkkkk.")
    plaskorzezba(m, "Glowa", PRZOD, {"y": GALON, "k": CZERN}, -8, 22, -7, -5)
    m.pudlo("Glowa", CZERWIEN, -5, 5, 12, 13, -6, 5).pudlo("Glowa", CZERWIEN, -6, 6, 12, 13, -5, 4)
    m.pudlo("Glowa", CZERN, -5, 5, 13, 18, -5, 4).pudlo("Glowa", CZERN, -3, 3, 18, 20, -5, 3)
    for a, b in ((-8, -5), (5, 8)):
        m.pudlo("Glowa", CZERN, a, b, 13, 15, -5, 3).pudlo("Glowa", GALON, a, b, 15, 16, -5, 3)
    m.naklejka("Glowa", "przod", -2.5, 19, -7, [w.replace("b", "w") for w in LAPA], {"w": PYSK}, .5)
    # węzeł chustki
    m.pudlo("Ogon", CZERWIEN, -8, -5, 10, 13, 0, 2).pudlo("Ogon", CZERWIEN, -10, -7, 12, 14, 0, 2).pudlo("Ogon", (CZERWIEN, 3), -9, -7, 8, 11, 0, 2)
    # macki: u nasady wyżej, na końcu niżej, różowe czubki
    def macka(n, x0, x1, z0, z1, a0, a1, c0, c1):
        m.pudlo(n, MACKA, x0, x1, 3, 5, z0, z1).pudlo(n, MACKA, a0, a1, 2, 4, c0, c1).pudlo(n, PRZYSSAWKA, a0, a1, 0, 2, c0, c1)
    macka("RekaL", -4, -1, -6, -3, -4, -1, -9, -6)
    macka("MackaL1", -7, -4, -5, -2, -9, -6, -7, -4)
    macka("MackaL2", -8, -4, 0, 3, -11, -8, 0, 3)
    macka("OgonL", -4, -1, 3, 6, -5, -2, 6, 9)
    para(m, "RekaL", "MackaL1", "MackaL2")
    m.lustro("OgonL", "OgonP")
    return m.zwierzak("osmiornica")


def rekin():
    """złoty król lagun: korona z rubinem, a w objęciach skrzynia pełna monet i klejnotów"""
    m = Morskie(.125)
    m.kosc("Tulow", "", (0, .55, 0)).kosc("Glowa", "Tulow", (0, 1.35, 0))
    pary(m, ("Skrz#", "Tulow", (.4, .8, -.1)), ("Noga#1", "Tulow", (.3, .3, -.1)))
    m.kosc("Ogon", "Tulow", (0, .9, .85))
    m.kosc("UchoP", "Glowa", (0, 2, -.65), neon=True).kosc("UchoL", "Tulow", (0, .86, -.92), neon=True)  # rubin w koronie i klejnoty w skrzyni: staw w środku, więc tylko lekko podrygują
    m.pudlo("Tulow", ZLOTA, -3, 3, 2, 7, -4, 4).pudlo("Tulow", ZLOTA, -4, 4, 5, 13, 3, 6).pudlo("Tulow", ZLOTA, -3, 3, 6, 11, 6, 7)
    m.maluj("Tulow", PYSK, lambda x, y, z: z < -3)
    # skrzynia skarbów trzymana przed brzuchem
    m.pudlo("Tulow", SKRZYNIA, -4, 4, 2, 5, -8, -4)
    m.pudlo("Tulow", (SKRZYNIA, 3), -4, 4, 5, 6, -8, -4)
    for a in (-4, 3):
        m.pudlo("Tulow", GALON, a, a + 1, 2, 3, -8, -7).pudlo("Tulow", GALON, a, a + 1, 5, 6, -8, -7)
    m.pudlo("Tulow", KORONA, -3, 3, 6, 7, -8, -5)
    m.klocek("UchoL", CZERWIEN, .8, 2.6, 6, 7.8, -8.3, -6.4).klocek("UchoL", CYJAN, -2.8, -1, 6, 7.9, -8.4, -6.4)
    m.klocek("Tulow", KORONA, -1, 1, 3.2, 5.6, -8.5, -8)
    # głowa: złota góra, biały dół
    m.pudlo("Glowa", ZLOTA, -5, 5, 7, 15, -6, 4)
    m.maluj("Glowa", PYSK, lambda x, y, z: y < 10 and z < -1)
    buzia(m, 12, -6, (ZLOTA, 4), usta=None)
    m.naklejka("Glowa", "przod", -1.8, 9.4, -6, ["k...k...k", "k...k...k", ".kkk.kkk."], {"k": OKO}, .4)
    for s, u in (("lewo", 0), ("prawo", -3)):
        m.obraz("Glowa", s, u, 12, ["kkk", "...", "kkk"], {"k": SKRZYNIA})
    # korona niższa od płetwy, żeby było ją widać
    m.pudlo("Glowa", KORONA, -4, 4, 15, 17, -5, 1).pudlo("Glowa", CZERWIEN, -3, 3, 17, 18, -4, 0)
    for a in (-4, 3):
        m.pudlo("Glowa", KORONA, a, a + 1, 17, 19, -5, -4).pudlo("Glowa", KORONA, a, a + 1, 17, 19, 0, 1)
    m.pudlo("Glowa", KORONA, -2, 2, 17, 18, -5, -4).pudlo("Glowa", KORONA, -1, 1, 18, 20, -5, -4)
    m.klocek("UchoP", CZERWIEN, -1, 1, 15.2, 17.2, -5.7, -5)
    # płetwa grzbietowa i ogon: duże, bo po nich z daleka poznaje się rekina
    for i, (z0, z1) in enumerate(((1, 7), (2, 7), (3, 8), (4, 8), (5, 9), (6, 9))):
        m.pudlo("Glowa", ZLOTA, -1, 1, 15 + i, 16 + i, z0, z1)
    m.pudlo("SkrzL", ZLOTA, -6, -3, 4, 7, -3, 1).pudlo("SkrzL", ZLOTA, -8, -5, 3, 6, -3, 1).pudlo("SkrzL", ZLOTA, -10, -7, 2, 5, -2, 1)
    m.pudlo("NogaL1", ZLOTA, -4, -1, 0, 2, -5, 0)
    para(m, "SkrzL", "NogaL1")
    m.pudlo("Ogon", ZLOTA, -1, 1, 6, 11, 7, 9)
    for y, z0, z1 in ((2, 11, 13), (3, 10, 13), (4, 10, 13), (5, 9, 12), (6, 9, 12), (7, 9, 11), (8, 9, 11), (9, 9, 11), (10, 9, 12), (11, 9, 12), (12, 10, 13), (13, 10, 13), (14, 11, 14), (15, 11, 14), (16, 12, 14)):
        m.pudlo("Ogon", ZLOTA, -1, 1, y, y + 1, z0, z1)
    return m.zwierzak("rekin")


def krysztal(m, k, x, z, y, wys, gr, na_bok=0.0):
    """szafir ze środkiem podstawy w (x, y, z): słup, ramię i czubek, każde piętro cieńsze, jaśniejsze i o na_bok kostek dalej od osi zwierzaka"""
    s = (x > 0) - (x < 0)
    for i, (od, do, g, b) in enumerate(((0, .55, 1, (LAZUR, 1.6)), (.5, .82, .72, (LAZUR, .8)), (.8, 1, .4, (CYJAN, 1.5)))):
        r, c = gr * g / 2, x + s * i * na_bok
        m.klocek(k, b, c - r, c + r, y + wys * od, y + wys * do, z - r, z + r)


def wieloryb():
    """król oceanu: grzywa z szafirów na grzbiecie, świecące klejnoty na bokach, fontanna z kostek; płynie skokami, boczne strugi i płetwy machają"""
    m = Morskie(.13)
    m.kosc("Tulow", "", (0, 1.25, .5)).kosc("Glowa", "Tulow", (0, .8, -.4))
    pary(m, ("Skrz#", "Tulow", (.7, .55, -.1)))
    m.kosc("UchoP", "Glowa", (0, 1.6, -.39), neon=True).kosc("StrugaL", "UchoP", (-.14, 2.2, -.39), neon=True).kosc("StrugaP", "UchoP", (.14, 2.2, -.39), neon=True)
    m.kosc("Ogon", "Tulow", (0, .7, 1.1))
    m.pudlo("Glowa", SZAFIR, -6, 6, 3, 11, -8, 1).pudlo("Glowa", SZAFIR, -5, 5, 11, 12, -7, 1)
    m.bryla("Glowa", lambda x, y, z: (PYSK, 1.6 if int(x + 6) // 2 % 2 else 3), -6, 6, 1, 3, -9, 1).bryla("Glowa", lambda x, y, z: (PYSK, 2.6 if int(x + 6) // 2 % 2 else 3.8), -5, 5, 0, 1, -8, 1)
    m.obraz("Glowa", "przod", -4, 5, ["..jjjj..", "jjjjjjjj", "jjjjjjjj"], {"j": (SZAFIR, .3)})
    buzia(m, 8, -8, (SZAFIR, 4), nos=OKO, x=3)
    m.pudlo("Tulow", SZAFIR, -6, 6, 3, 11, 1, 4).pudlo("Tulow", SZAFIR, -5, 5, 2, 10, 4, 7).pudlo("Tulow", SZAFIR, -4, 4, 2, 8, 7, 9)
    m.pudlo("Tulow", PYSK, -6, 6, 1, 3, 1, 4).pudlo("Tulow", PYSK, -5, 5, 0, 1, 1, 4).pudlo("Tulow", PYSK, -5, 5, 1, 2, 4, 7).pudlo("Tulow", PYSK, -4, 4, 1, 2, 7, 9)
    # klejnoty na bokach
    for s in (-1, 1):
        for k, x, y, z in (("Glowa", 6, 9, -3), ("Glowa", 6, 6, -1), ("Tulow", 6, 8, 2), ("Tulow", 6, 5, 1.6), ("Tulow", 5, 7, 5), ("Tulow", 5, 4, 5.2)):
            m.klocek(k, (CYJAN, 1.5), *sorted((s * (x - .1), s * (x + .5))), y - .9, y + .9, z - .9, z + .9)
    # grzywa z szafirów na grzbiecie
    for x, z, y, wys, gr, na_bok in ((3.6, 2.4, 10.5, 7, 3.2, .5), (6, 3.6, 9, 6, 3, 1), (3.4, 6, 9.5, 4.5, 2.4, .5)):
        for s in (-1, 1):
            krysztal(m, "Tulow", s * x, z, y, wys, gr, na_bok)
    krysztal(m, "Tulow", 0, 3.4, 10.5, 9.5, 3.6)
    krysztal(m, "Tulow", 0, 7, 8.5, 6, 2.6)
    # fontanna
    m.klocek("UchoP", CYJAN, -1, 1, 12, 16.5, -4, -2)
    m.klocek("UchoP", CYJAN, -1.5, 1.5, 16, 18.6, -4.5, -1.5).klocek("UchoP", (CYJAN, 1.5), -1.5, 1.5, 19.4, 22.4, -4.5, -1.5)
    for s, n in ((-1, "L"), (1, "P")):
        m.klocek("Struga" + n, (CYJAN, 1.5), *sorted((s * 1.9, s * 4.9)), 17.3, 20.1, -4.5, -1.5)
        m.klocek("Struga" + n, CYJAN, *sorted((s * 5.2, s * 6.8)), 14.8, 16.4, -3.8, -2.2)
    m.pudlo("SkrzL", SZAFIR, -8, -5, 3, 6, -4, 0).pudlo("SkrzL", SZAFIR, -10, -7, 1, 4, -3, 1).pudlo("SkrzL", (SZAFIR, 1.5), -11, -9, 0, 2, -2, 1)
    para(m, "SkrzL")
    m.pudlo("Ogon", SZAFIR, -2, 2, 3, 7, 9, 11).pudlo("Ogon", SZAFIR, -1, 1, 5, 13, 10, 12)
    for a, b, c, d in ((-5, -1, -7, -4), (1, 5, 4, 7)):
        m.pudlo("Ogon", SZAFIR, a, b, 12, 14, 10, 12).pudlo("Ogon", SZAFIR, c, d, 13, 16, 10, 12)
    return m.zwierzak("wieloryb")


def muszla(m, k, y0, z, r=7):
    """wachlarz muszli stojący przodem: żebra rozchodzą się od zawiasu na dole"""
    def f(x, y, _):
        a, b = x, y - y0 + 1
        kat = math.degrees(math.atan2(a, b))
        if math.hypot(a, b) > r + (.7 if int((kat + 90) // 20) % 2 == 0 else 0) or abs(kat) > 80:
            return None
        return MUSZLA if int((kat + 90) // 20) % 2 == 0 else PREGA
    m.bryla(k, f, -8, 8, y0, y0 + r + 2, z, z + 2)


def kapsula_ocean():
    """Perłowa kula z turkusowymi klinami jak żebra muszli, koralowy pas, między uszami muszla z perłą, po bokach gałązki korala."""
    def skora(x, y, z):
        kat = math.degrees(math.atan2(2 * math.floor(x / 2) + 1, 2 * math.floor(z / 2) + 1)) % 90  # po dwie kostki: mniej ścianek
        klin = 22.5 < kat < 67.5
        return MORSKA if klin == (y > 10) else PERLOWA
    def ozdoby(m):
        muszla(m, "Uszy", 20, 0)
        m.pudlo("Uszy", PERLA, -2, 2, 21, 23, -2, 0).pudlo("Uszy", PERLA, -1, 1, 20, 24, -2, 0).pudlo("Uszy", PERLA, -1, 1, 21, 23, -3, -2)
        plaskie(m, "Uszy", ["...k...", "k..k.k.", "kk.k.kk", ".kkkkk.", "..kkk..", "...k..."], {"k": GALAZ}, 7, 19, -2, 2, lustro=True)
    m = wspolne(skora, GALAZ, KORAL_J, MORSKA, SKRZYNIA, ozdoby)
    return zapisz(m, "kapsula_ocean")


WSZYSTKIE = {"kapsula_ocean": kapsula_ocean, "krab": krab, "foka": foka, "osmiornica": osmiornica, "rekin": rekin, "wieloryb": wieloryb}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
