# -*- coding: utf-8 -*-
"""Trzy SEKRETNE zwierzaki z małych kostek (styl MIX), najrzadsze w grze: aksolotl, kapibara, zacmienie. Wypadają z kapsuły każdej krainy.
Wzory własne (propozycja agenta). Barwa rodziny: czerń i złoto; każdy ma kształt, którego nie ma nikt inny, więc widać go po samej sylwetce.

python -B modele/kostki_sekret.py [id …]            → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
python -B modele/kostki_sekret.py --render [id …]   → także narzedzia/mix/sekret/<id>.png: 640 × 640, przezroczyste tło, poza 3/4
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:aksolotl zwierzak:kapibara zwierzak:zacmienie zwierzak:zacmienie:cien

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau), zasady jak w kostki_krol.py. Oczy… stoi sztywno na rodzicu i służy temu, co świeci.
aksolotl: Ogon1–Ogon3 skrzela lewe od góry, Ogon4–Ogon6 prawe, na każdym świecąca końcówka OczySkrzela1–6; Ogon: ogon z płetwą. Styl „lot”: unosi się.
kapibara: OgonOrbita to planety krążące wokół pomarańczy-słońca, OczyOrbita (świecące kropki toru) jedzie razem z nimi. Styl „dwa”: człapie.
zacmienie: OczyTarcza czarna tarcza, OczyKorona świecąca obręcz, Ogon1–Ogon9 promienie korony, każdy drga osobno; SkrzL, SkrzP.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import pary, zywa  # noqa: E402
from kostki_kosmos import POCHYL, PRZECHYL, obrot  # noqa: E402
from kostki_krol import ZAR_1, ZAR_2, ZAR_3, ZLOTO_K, Krol, odbij, render  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_zwierzaki import buzia  # noqa: E402
from woksele import C11  # noqa: E402

BIEL_G = "FFFFFF"
# aksolotl
OTCHLAN = zywa("7c58b8 58388c 382060 281648 1c0f34 130a24")
OTCHLAN_J = zywa("a880e8 8458cc 6038a4 48287c 341c5c 24123f")
BRZUSZEK = zywa("d8b8ff bc94f4 9c70dc 7850b0 583884 3c265c")
SK_C = zywa("ff70d0 f040b4 c82098 981880 701868 4c1450")  # nasada skrzeli, nie świeci
SK_2, SK_3 = "FF46B4", "FF98DC"  # świecące pióra i ich końce
# kapibara
NOCNE = zywa("5464bc 344090 1c2460 151a48 0f1236 0a0c24")
NOCNE_C = zywa("44509c 2c3678 1a2056 131840 0d1130 080a20")
MGLA_F = zywa("a880f0 8458d8 6038b0 482a88 341e64 241446")
MGLA_R = zywa("ff9ce0 f070c8 cc48a8 9c3484 702660 4c1a44")
P_POMAR = zywa("ffe0b0 ffc488 f49c68 c87454 945048 643838")
PYSK = zywa("c0b4f8 9c8ce4 7a6ac4 5e509c 443a78 302858")
POM_1, POM_2, POM_3 = "FFC04A", "FF9A22", "F87A14"
LISTEK = zywa("b4f468 84dc44 54b830 3c9030 2c6c2c 204c28")
P_TURKUS = zywa("a8fff0 70f4dc 38d4bc 2ca49c 247a7c 1c5458")
P_ROZ = zywa("ffd0ec ffa4d8 f870bc c85098 943c78 642c58")
P_KREM = zywa("fff4d8 ffe4b0 f8c880 d09c60 9c7048 6c4c38")
# zaćmienie
LUSKA = zywa("6c6070 463c4a 261f2a 1b161f 130f16 0c0a0e")
LUSKA_J = zywa("8c7c8c 645664 3e323e 2c2430 1f1822 15111a")
CZERN = zywa("3c3040 2a2030 18121e 120d17 0d0911 08060b")
ZAR_B = zywa("ffb060 fc8030 dc5418 a83c18 742c1c 4c2020")
KOSC_S = zywa("fffcf0 fff4d8 f8e4b8 d8bc90 a88c70 786458")


def z_boku(m, k, wiersze, klucz, x0, x1, y, z):
    """obrazek z kostek ustawiony bokiem: y górny brzeg, z najmniejsze z (kolumny idą do tyłu)"""
    for r, w in enumerate(wiersze):
        for c, zn in enumerate(w):
            if zn != ".":
                m.pudlo(k, klucz[zn], x0, x1, y - r - 1, y - r, z + c, z + c + 1)


def oczy(m, x, y, z, wiersze, klucz, px=.5):
    """własne oczy zamiast ciemnych z buzia(): ten sam obrazek po obu stronach, w lustrze; z: ścianka głowy"""
    m.nakl["Oczy"] = []
    n = len(wiersze[0]) * px
    m.naklejka("Oczy", "przod", -x - n, y, z, wiersze, klucz, px)
    m.naklejka("Oczy", "przod", x, y, z, [w[::-1] for w in wiersze], klucz, px)


def obrecz(m, k, s, r0, r1, gr, ile, barwy, pochyl, przechyl, bez_srodka=False):
    """pierscien() ze ściankami zwróconymi na zewnątrz (tam rogi idą w odwrotnej kolejności, więc obręcz widać na lewą stronę); bez_srodka: bez wewnętrznej ścianki, gdy zasłania ją tarcza"""
    n = len(m.nakl.setdefault(k, []))
    m.pierscien(k, s, r0, r1, gr, ile, barwy, pochyl, przechyl)
    m.nakl[k][n:] = [(r[::-1], d, b) for i, (r, d, b) in enumerate(m.nakl[k][n:]) if not (bez_srodka and i % 4 == 3)]


def aksolotl():
    """kawałek próżni z gwiazdami: szeroka głowa z błogim uśmiechem, sześć świecących skrzeli-pióropuszy, ogon z płetwą; unosi się"""
    m = Krol(.117)
    m.kosc("Tulow", "", (0, .95, .3)).kosc("Glowa", "Tulow", (0, 1.4, -.1))
    pary(m, ("Noga#1", "Tulow", (.45, .75, -.05)), ("Noga#2", "Tulow", (.42, .75, .8)))
    m.kosc("Ogon", "Tulow", (0, .95, .95)).kosc("OczyPletwa", "Ogon", neon=True).kosc("OczyGwiazdy", "Glowa", neon=True).kosc("OczyGwiazdyT", "Tulow", neon=True)

    def skora(x, y, z):  # w czerni fioletowe obłoki
        a, b, c = (2 * math.floor(q / 2) + 1 for q in (x, y, z))
        return OTCHLAN_J if math.sin(.5 * a + .4 * c + 1) + math.sin(.45 * b - .5 * c + .3 * a) > 1.25 else OTCHLAN
    m.bryla("Tulow", skora, -4, 4, 5, 11, -2, 8).pudlo("Tulow", BRZUSZEK, -3, 3, 4, 5, -1, 7)
    m.bryla("Glowa", skora, -7, 7, 8, 18, -9, 1).bryla("Glowa", skora, -8, 8, 9, 16, -8, 0).bryla("Glowa", skora, -6, 6, 18, 19, -8, 0)
    m.maluj("Glowa", OTCHLAN, lambda x, y, z: z < -8)
    m.maluj("Glowa", BRZUSZEK, lambda x, y, z: y < 11 and z < -5)
    buzia(m, 15, -9, (OTCHLAN, 4), usta=None, x=4, polik="FF6CC0")
    m.neon.add("Oczy")
    oczy(m, 4, 16, -9, ["mmmm", "wwkm", "wwkm", "mkkm", "mkkm", "llll"], {"w": BIEL_G, "m": "FF7CDC", "l": "FFC4F4", "k": "2A0A38"})
    m.naklejka("OczyGwiazdy", "przod", -4, 12.4, -9, ["k..............k", "kk............kk", ".kkkkkkkkkkkkkk."], {"k": "FF9CE4"}, .5)
    # skrzela: pióra zbudowane prosto w górę i obrócone wokół nasady
    PIORO = {10: ("..3..", ".333.", "33233", ".222.", "22222", ".222.", "11111", ".111.", "11011", ".101."),
             8: ("..3..", ".333.", "33233", ".222.", "22222", ".111.", "11011", ".101.")}
    for s, i0 in ((1, 1), (-1, 4)):  # lewa strona zwierzaka to −X, a obrót na_ramie dodatni kładzie górę na −X
        for j, (kat, dl, poch, x, y, z) in enumerate(((30, 10, 6, 9, 16, -3), (64, 10, 14, 7, 13, -2), (102, 8, 20, 7, 10, -3))):
            n = "Ogon%d" % (i0 + j)
            m.kosc(n, "Glowa", (-s * x * m.krok, y * m.krok, z * m.krok), neon=True)
            o = "OczySkrzela%d" % (i0 + j)
            m.kosc(o, n, neon=True)
            for k, zn in ((n, "01"), (o, "23")):
                w = ["".join(q if q in zn else "." for q in r) for r in PIORO[dl]]
                plaskorzezba(m, k, w, {"0": (SK_C, 3.4), "1": SK_C, "2": SK_2, "3": SK_3}, -s * x - 2 - (s < 0), y + dl, z - 1, z + 1)
                m.obroc(k, poch, 0, s * kat, (-s * x, y, z))
    # złote: gwiazda na czole, naszyjnik, obrączki
    m.gwiazdka("OczyGwiazdy", "przod", -1.5, 18, -9, 1, ZAR_2)
    m.klocek("Tulow", ZLOTO_K, -4.5, 4.5, 6, 8, -2.6, .6)
    for sc, a, v, g, b, px in (("gora", -4.4, -5, 19, BIEL_G, .8), ("gora", 2.8, -2.6, 19, "E4B0FF", 1), ("gora", -.6, -3, 19, ZAR_2, .8), ("przod", 5.4, 17.4, -9, "E4B0FF", .8), ("przod", -5.2, 17.6, -9, BIEL_G, .6),
                               ("lewo", -5, 14.6, -8, BIEL_G, .8), ("prawo", 3, 14.2, 8, BIEL_G, .8), ("tyl", -4, 16, 1, BIEL_G, .8), ("tyl", 2, 13, 1, ZAR_2, .8), ("tyl", 4.4, 16.4, 1, "E4B0FF", .8)):
        m.wzorek("OczyGwiazdy", sc, a, v, g, ["b"], {"b": b}, px)
    for sc, a, v, g, b, px in (("lewo", 2, 9.6, -4, BIEL_G, .8), ("lewo", 5.4, 7.4, -4, ZAR_2, .8), ("prawo", -3.4, 9.4, 4, BIEL_G, .8), ("prawo", -6.6, 7.6, 4, ZAR_2, .8), ("gora", -2.4, 3, 11, "E4B0FF", 1), ("gora", 1.2, 5.6, 11, BIEL_G, .8)):
        m.wzorek("OczyGwiazdyT", sc, a, v, g, ["b"], {"b": b}, px)
    for n, z in (("NogaL1", -1), ("NogaL2", 5)):
        m.pudlo(n, OTCHLAN, -6, -3, 3, 7, z, z + 3).pudlo(n, BRZUSZEK, -7, -3, 2, 3, z - 1, z + 3)
        m.klocek(n, ZLOTO_K, -6.3, -2.7, 4, 5, z - .3, z + 3.3)
    odbij(m, "NogaL1", "NogaL2")
    # ogon: środek ciemny, płetwa świeci po brzegu
    z_boku(m, "Ogon", ("........oo.", "......ooooo", "....ooooooo", "ooooooooooo", "ooooooooooo", "oooooooooo.", ".ooooooo...", "...ooo....."), {"o": OTCHLAN}, -1, 1, 13, 7)
    z_boku(m, "OczyPletwa", ("........ppp.", "......pp..pp", "....pp.....p", "..pp.......p", "...........p", "..........pp", "........pp..", "......pp....", "...ppp......"), {"p": SK_2}, -1, 1, 14, 7)
    return m.srodkuj(-2)


SLONCE = (0, 23.5, -4)


def kapibara():
    """niewzruszona: na głowie pomarańcza, która jest słońcem, a dookoła niej krąży mały układ planet; futro jak nocne niebo z pasem mgławicy"""
    m = Krol(.122)
    m.kosc("Tulow", "", (0, .95, .4)).kosc("Glowa", "Tulow", (0, 1.4, -.4))
    pary(m, ("Ucho#", "Glowa", (.6, 2.4, -.2)), ("Noga#1", "Tulow", (.45, .5, -.2)), ("Noga#2", "Tulow", (.45, .5, 1.0)))
    m.kosc("OczySlonce", "Glowa", neon=True).kosc("OczyGwiazdy", "Glowa", neon=True).kosc("OczyGwiazdyT", "Tulow", neon=True)
    m.kosc("OgonOrbita", "Glowa", tuple(q * m.krok for q in SLONCE)).kosc("OczyOrbita", "OgonOrbita", neon=True)

    def futro(x, y, z):  # skośny pas mgławicy przez cały bok, od granatu przez fiolet do różu w środku
        a, c = (2 * math.floor(q / 2) + 1 for q in (x, z))
        q = abs(y - 8.6 - .5 * c + .7 * math.sin(.8 * c) + .2 * abs(a))
        return MGLA_R if q < 1.1 else MGLA_F if q < 3 else NOCNE
    m.bryla("Tulow", futro, -6, 6, 3, 13, -3, 10).bryla("Tulow", futro, -5, 5, 13, 14, -2, 9).usun("Tulow", -6, -5, 3, 13, -3, 0).usun("Tulow", 5, 6, 3, 13, -3, 0).bryla("Tulow", futro, -5, 5, 4, 12, 10, 11)
    m.pudlo("Glowa", NOCNE, -6, 6, 10, 20, -10, 0).pudlo("Glowa", NOCNE, -5, 5, 20, 21, -9, -1)
    m.maluj("Glowa", lambda x, y, z: futro(x, y - 8, z), lambda x, y, z: z > -8 and y < 20)
    # pysk: wielki, tępy, nozdrza i prosta kreska zamiast uśmiechu
    m.pudlo("Glowa", PYSK, -4, 4, 10, 15, -13, -10).pudlo("Glowa", PYSK, -3, 3, 15, 16, -12, -10).pudlo("Glowa", PYSK, -5, 5, 10, 14, -11, -9)
    m.naklejka("Glowa", "przod", -2.5, 14.6, -13, ["nnn....nnn", ".nn....nn.", "..........", "....nn....", "....nn....", ".nnnnnnnn."], {"n": "20123C"}, .5)
    buzia(m, 18, -10, (NOCNE, 4), usta=None, x=3, polik=None)
    m.neon.add("Oczy")
    oczy(m, 2.5, 19, -10, ["pppppp", "pppppp", "kkkkkk", "wwkkww", "wwkkww", "ppwwpp"], {"p": "4A3A9C", "k": "140C28", "w": "FFE9B0"})  # powieki zawsze w połowie
    m.pudlo("UchoL", NOCNE, -7, -4, 19, 22, -3, -1).pudlo("UchoL", NOCNE, -6, -4, 22, 23, -3, -1).obraz("UchoL", "przod", 4, 21, ["yy", "yy"], {"y": ZLOTO_K})
    para(m, "UchoL")
    # pomarańcza-słońce z listkiem
    m.klocek("OczySlonce", POM_3, -2.4, 2.4, 21, 22, -6.4, -1.6).klocek("OczySlonce", POM_2, -3.2, 3.2, 22, 25.4, -7.2, -.8).klocek("OczySlonce", POM_1, -2.4, 2.4, 25.4, 26.4, -6.4, -1.6)
    m.klocek("Glowa", (LISTEK, 3), -.5, .5, 26.4, 27.6, -4.5, -3.5).klocek("Glowa", LISTEK, .4, 2.4, 26.8, 28, -5.2, -2.8).klocek("Glowa", LISTEK, 2.4, 4, 27.4, 28.6, -4.8, -3.2)
    for a, v in ((1.4, 24.8),):
        m.wzorek("OczySlonce", "przod", -a - 1, v, -7.2, ["bb", "b."], {"b": "FFE8A0"}, .8)
    # planety: turkusowa, różowa z obręczą, kremowa; między nimi złote kropki
    def na_torze(kat, r=10.6):
        return obrot((r * math.sin(math.radians(kat)), 0, -r * math.cos(math.radians(kat))), POCHYL, PRZECHYL, SLONCE)
    for kat, r, b, pas in ((-55, 1.8, P_ROZ, None), (45, 2.3, P_TURKUS, LISTEK), (125, 1.3, P_ROZ, P_KREM), (200, 2.1, P_KREM, P_POMAR)):
        x, y, z = na_torze(kat)
        m.klocek("OgonOrbita", b, x - r * .65, x + r * .65, y - r, y + r, z - r * .65, z + r * .65).klocek("OgonOrbita", b, x - r, x + r, y - r * .6, y + r * .6, z - r, z + r)
        if pas:  # jaśniejszy pas na równiku
            m.klocek("OgonOrbita", pas, x - r - .12, x + r + .12, y - r * .3, y + r * .2, z - r - .12, z + r + .12)
        else:
            obrecz(m, "OgonOrbita", (x, y, z), 2.4, 3.4, .7, 8, (ZLOTO_K,), 20, -20)
    for kat in (-25, -5, 15, 78, 100, 150, 170, 235, 255, 275):
        x, y, z = na_torze(kat)
        m.klocek("OczyOrbita", ZAR_2, x - .45, x + .45, y - .45, y + .45, z - .45, z + .45)
    # gwiazdozbiór w złocie na bokach, gwiazdy
    for s, g in (("lewo", -6), ("prawo", 6)):
        for z, y, px in ((1, 12, 1.1), (7.4, 12, 1.1), (7, 8, .9), (3, 6.6, .9)):
            m.wzorek("OczyGwiazdyT", s, z if g < 0 else -z - px, y, g, ["y"], {"y": ZAR_2}, px)
        m.gwiazdka("OczyGwiazdyT", s, 3 if g < 0 else -5.4, 10.8, g, .8, ZAR_1)
    for sc, a, v, g, b, px in (("gora", -3, 2, 14, BIEL_G, .8), ("gora", 2, 5, 14, ZAR_2, .9), ("tyl", -3, 10, 11, BIEL_G, .8), ("tyl", 2, 7, 11, ZAR_2, .9)):
        m.wzorek("OczyGwiazdyT", sc, a, v, g, ["b"], {"b": b}, px)
    for sc, a, v, g, b, px in (("lewo", -7, 18, -6, BIEL_G, .8), ("lewo", -4, 15, -6, ZAR_2, .9), ("prawo", 5.6, 17.6, 6, BIEL_G, .8), ("prawo", 3, 15, 6, ZAR_2, .9), ("przod", -.5, 19.4, -10, ZAR_2, 1), ("przod", -5.6, 13.4, -10, BIEL_G, .6)):
        m.wzorek("OczyGwiazdy", sc, a, v, g, ["b"], {"b": b}, px)
    for n, z in (("NogaL1", -3), ("NogaL2", 6)):
        m.pudlo(n, NOCNE_C, -6, -2, 1, 5, z, z + 4).pudlo(n, ZLOTO_K, -6, -2, 0, 1, z - 1, z + 4)
        m.przesun(n, -.12, 0, -.12).przesun(n.replace("L", "P"), .12, 0, -.12)
    para(m, "NogaL1", "NogaL2")
    return m.srodkuj(2)


TARCZA = (0, 21, 9)


def zacmienie():
    """najrzadszy z całej gry: czarny smok ze złotymi krawędziami łusek, a za nim całe zaćmienie słońca: czarna tarcza, żarząca się obręcz i promienie, które drgają"""
    m = Krol(.112)
    m.kosc("Tulow", "", (0, .85, .25)).kosc("Glowa", "Tulow", (0, 1.4, -.35))
    pary(m, ("Noga#1", "Tulow", (.4, .65, -.35)), ("Noga#2", "Tulow", (.4, .65, .75)), ("Skrz#", "Tulow", (.5, 1.25, .2)))
    m.kosc("Ogon", "Tulow", (0, .7, .85)).kosc("OczyKita", "Ogon", neon=True).kosc("OczyTarcza", "Tulow").kosc("OczyKorona", "Tulow", neon=True).kosc("OczyZnaki", "Glowa", neon=True).kosc("OczyLuski", "Tulow", neon=True)
    m.pudlo("Tulow", LUSKA, -4, 4, 4, 11, -4, 8).pudlo("Tulow", LUSKA, -5, 5, 7, 12, -5, 0).pudlo("Tulow", LUSKA, -3, 3, 11, 14, -4, 1)
    m.bryla("Tulow", lambda x, y, z: (ZLOTO_K, 1.6 if int(y) % 2 else 3.2), -3, 3, 4, 12, -6, -4)
    for z in (1, 4):
        m.pudlo("Tulow", ZLOTO_K, -1, 1, 11, 13, z, z + 2)
    # głowa: krótki pysk z kiełkami, kolce policzków zagięte do tyłu, wielkie rogi rozchylone na tle obręczy
    m.pudlo("Glowa", LUSKA, -6, 6, 12, 21, -9, 0).pudlo("Glowa", LUSKA, -5, 5, 21, 22, -8, 0)
    m.pudlo("Glowa", LUSKA_J, -3, 3, 12, 15, -12, -9).pudlo("Glowa", LUSKA_J, -2, 2, 15, 16, -11, -9).pudlo("Glowa", ZLOTO_K, -1, 1, 15, 17, -12, -10)
    m.naklejka("OczyZnaki", "przod", -2.5, 13.9, -12, ["k........k", "kk......kk", ".kkkkkkkk."], {"k": ZAR_3}, .5)
    for x in (-2, 1.2):
        m.klocek("Glowa", KOSC_S, x, x + .8, 11.4, 12.4, -12.3, -11.4)
    buzia(m, 18, -9, (LUSKA, 4), usta=None, x=2, polik=None)
    m.neon.add("Oczy")
    oczy(m, 2.5, 19, -9, ["yyyyy.", "wwkyyy", "wwkkyy", "ykkkyy", "yykkyo", ".ooooo"], {"w": BIEL_G, "y": "FFE680", "o": "FFB030", "k": "2A1010"})
    for s in (-1, 1):
        a = lambda x0, x1: sorted((s * x0, s * x1))  # noqa: E731
        m.klocek("OczyZnaki", ZAR_2, *a(2, 5.4), 19.6, 20.4, -9.5, -9).klocek("OczyZnaki", ZAR_2, *a(5.4, 6.4), 20, 21.3, -9.5, -6)
        m.pudlo("Glowa", LUSKA_J, *a(6, 7), 12, 17, -6, 0).pudlo("Glowa", ZLOTO_K, *a(7, 8), 14, 18, -3, 1).pudlo("Glowa", ZLOTO_K, *a(7, 8), 12, 14, -5, -1)
        m.pudlo("Glowa", LUSKA_J, *a(3, 6), 22, 24, -6, -3).pudlo("Glowa", LUSKA_J, *a(5, 8), 23, 27, -5, -2).pudlo("Glowa", ZLOTO_K, *a(6, 8), 27, 30, -4, -2)
        m.pudlo("OczyZnaki", ZAR_1, *a(6, 7), 30, 32, -4, -2)
    m.wzorek("OczyZnaki", "przod", -1.6, 21.9, -9, [".yy.", "y..y", "y..y", ".yy."], {"y": ZAR_2}, .8)  # małe zaćmienie na czole
    # skrzydła: ramię idzie skosem w górę, więc obręcz zostaje odsłonięta; złote kości, czarna błona, ku dołowi rozżarzona
    W = {"g": ZLOTO_K, "n": CZERN, "e": ZAR_B, "o": (ZLOTO_K, 1)}
    plaskorzezba(m, "SkrzL", (".........gg...", "........gggg..", ".......gggggg.", "......ggnnggng", ".....ggnnnggng", "....ggnnnnggng", "...ggnnnnnggng", "..ggggnnnnggng", ".ggnnggnnnggng", "ggnnnggnnnggng", "gnnnnggnnnggeg",
                              "nnnnnggeeeggeg", ".nneeggeee.g.g", "..eeegge...g.g", "...e.gg....g..", ".....g........"), W, -18, 27, 1, 2)
    para(m, "SkrzL")
    for n, s in (("SkrzL", -1), ("SkrzP", 1)):
        m.obroc(n, 0, -s * 20, 0, (s * 4, 12, 1))
    # zaćmienie
    x0, y0, z0 = TARCZA
    m.nakl["OczyTarcza"] = []
    for y1, y2, r in ((-8.6, -6.8, 4), (-6.8, -4.6, 6.4), (-4.6, -2.4, 7.8), (-2.4, 2.4, 8.6), (2.4, 4.6, 7.8), (4.6, 6.8, 6.4), (6.8, 8.6, 4)):  # schodkowe koło, brzeg chowa się w obręczy
        for s, zz in ((-1, z0 - 1.2), (1, z0 + .2)):
            q = [(-r, y0 + y1, zz), (r, y0 + y1, zz), (r, y0 + y2, zz), (-r, y0 + y2, zz)]
            m.nakl["OczyTarcza"].append((q if s > 0 else q[::-1], (0, 0, s), "120D17"))
    obrecz(m, "OczyKorona", (0, y0, z0 - .5), 7.6, 10, 2.2, 16, (ZAR_3, ZAR_2), 90, 0, bez_srodka=True)
    for i in range(1, 10):
        kat, dl = (i - 5) * 27, 5.4 if i % 2 else 3.4
        n, a = "Ogon%d" % i, math.radians((i - 5) * 27)
        m.kosc(n, "Tulow", (-9.6 * math.sin(a) * m.krok, (y0 + 9.6 * math.cos(a)) * m.krok, (z0 - .5) * m.krok), neon=True)
        m.klocek(n, ZAR_3, -2.2, 2.2, y0 + 9.6, y0 + 9.6 + dl * .4, z0 - 1.2, z0 + .2).klocek(n, ZAR_1, -1, 1, y0 + 9.6 + dl * .4, y0 + 9.6 + dl, z0 - 1.1, z0 + .1)
        m.obroc(n, 0, 0, kat, (0, y0, z0 - .5))
    # łapy ze złotymi pazurami, ogon z żarzącym się grotem
    for n, z in (("NogaL1", -5), ("NogaL2", 4)):
        m.pudlo(n, LUSKA, -5, -2, 1, 6, z, z + 3).pudlo(n, ZLOTO_K, -5, -2, 0, 1, z - 1, z + 3)
        m.przesun(n, -.12, 0, -.12).przesun(n.replace("L", "P"), .12, 0, -.12)
    para(m, "NogaL1", "NogaL2")
    m.pudlo("Ogon", LUSKA, -2, 2, 4, 8, 7, 10).pudlo("Ogon", LUSKA, -1, 1, 3, 6, 10, 15).pudlo("Ogon", LUSKA, -1, 1, 5, 9, 14, 16)
    m.pudlo("OczyKita", ZAR_2, -2, 2, 9, 11, 13, 17).pudlo("OczyKita", ZAR_1, -1, 1, 11, 13, 14, 16)
    for s, g in (("lewo", -4), ("prawo", 4)):  # złote krawędzie łusek na bokach: dwa rzędy łuków
        for r in range(2):
            w = ("y...y...y...", ".yyy.yyy.yyy") if r == 0 else ("..y...y...y.", "yy.yyy.yyy.y")
            m.wzorek("OczyLuski", s, -2 if g < 0 else -7.6, 9.8 - 2.6 * r, g, w if g < 0 else [q[::-1] for q in w], {"y": ZAR_3}, .8)
    return m.srodkuj(-3)


WSZYSTKIE = {"aksolotl": aksolotl, "kapibara": kapibara, "zacmienie": zacmienie}
if __name__ == "__main__":
    arg = sys.argv[1:]
    for n_ in [q for q in arg if q[:2] != "--"] or WSZYSTKIE:
        m_ = WSZYSTKIE[n_]()
        print(n_, m_.zwierzak(n_), "trójkątów", "promień %.2f wys %.2f" % (m_.rozmiar()[2] * .8, m_.rozmiar()[1]), "części", sum(1 for k, _, _ in m_.kosci if m_.czworokaty(k)))
        if "--render" in arg:
            render(m_, os.path.join(C11, "narzedzia", "mix", "sekret", n_ + ".png"), kat={"aksolotl": -26, "kapibara": -32, "zacmienie": -24}[n_])
        if "--ile" in arg:
            print("   ", {k: 2 * len(m_.czworokaty(k)) for k, _, _ in m_.kosci})
