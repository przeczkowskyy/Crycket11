# -*- coding: utf-8 -*-
"""Sześć SEKRETNYCH zwierzaków z małych kostek (styl MIX), najrzadsze w grze: aksolotl, flaming, kapibara, leniwiec, zacmienie, motyl. Wypadają z kapsuły każdej krainy.
Wzory własne (propozycja agenta, bez wzorców z obrazków). Każdy ma kształt, którego nie ma nikt inny, więc widać go po samej sylwetce.

python -B modele/kostki_sekret.py [id …]            → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
python -B modele/kostki_sekret.py --render [id …]   → także narzedzia/mix/sekret/<id>.png: 640 × 640, przezroczyste tło, poza 3/4
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:aksolotl zwierzak:motyl zwierzak:zacmienie:cien [--bieg 1 --t 2.3]

RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau), zasady jak w kostki_krol.py. Oczy… stoi sztywno na rodzicu i służy temu, co świeci.
aksolotl: Ogon1–Ogon3 skrzela lewe od góry, Ogon4–Ogon6 prawe, na każdym świecąca końcówka OczySkrzela1–6; Ogon: ogon z płetwą. Styl „lot”: unosi się.
kapibara: OgonOrbita to planety krążące wokół pomarańczy-słońca, OczyOrbita (świecące kropki toru) jedzie razem z nimi. Styl „dwa”: człapie.
zacmienie: OczyTarcza czarna tarcza, OczyKorona świecąca obręcz, Ogon1–Ogon9 promienie korony, każdy drga osobno; SkrzL, SkrzP.
Trzy następne ruszają się po swojemu (wspolne/Zwierzaki/Sekrety.luau):
flaming: NogaL2 stoi, NogaP1 podkurczona; FredzleL/P (neonowe frędzle) wiszą na SkrzL/P i spóźniają się za skrzydłem; OczyOkulary to osobne okulary, pod nimi są zwykłe Oczy;
  OgonOrbita: kula z lusterek nad głową, OczyOgon: pióra ogona. Styl „skok”.
leniwiec: OczyZegar złota obręcz (staw w środku tarczy), na niej OczyTarcza, WskGodz i WskMin (w Danych stoją na 10:10), OgonOrbita paciorki, Zebatka1–3 krążą wokół zegara; RekaL/P trzymają
  obręcz, NogaL1/P1 to nóżki zegara, OgonCzapka z OczyPompon: koniec szlafmycy, OczyKlepsydra na plecach. Styl „dwa”.
motyl: SkrzL/P górne i SkrzL2/P2 dolne skrzydła, na każdym świecące szybki OczySzyb…; UchoL/P czułki z OczyKrysztalL/P, Ogon tęczowy odwłok, OczyPryzmat w łapkach. Styl „lot”.
"""
import math, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import pary, zywa  # noqa: E402
from kostki_kosmos import POCHYL, PRZECHYL, obrot  # noqa: E402
from kostki_krol import ZAR_1, ZAR_2, ZAR_3, ZLOTO_K, Krol, odbij, render  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_smocza import Smocza  # noqa: E402
from kostki_widmo import Widmo  # noqa: E402
from kostki_zwierzaki import buzia  # noqa: E402
from woksele import C11, ton  # noqa: E402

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
# flaming
FLAM = zywa("ffc8dc ffa0c4 ff70a4 f44c8c bc3a78 7c2a5c")
FLAM_C = zywa("ff9cc0 ff68a0 ff3c88 d42c78 9c2464 681e50")
FLAM_J = zywa("fff4f8 ffe4ee ffccde f4a0c0 c4749c 885078")
DZIOB_F = zywa("ffffff fffaf8 fff0f0 ecccd4 bc98ac 806880")
CZARNY_F = zywa("645870 443c54 2c2438 20192c 181222 100c18")
LUSTRO = ("FFFFFF", "DCE2FF", "B4BCF4", "8890D8", "646CB4")  # lusterka świecą, więc mają gotowe barwy
DISCO = ("3CE6FF", "FFE13A", "8CFF3C", "FF8A1E", "B46CFF", "FF4CB4")
# leniwiec
KOC = zywa("a4b8ff 8098f4 5c74dc 4454b4 303c88 222a60")
KOC_C = zywa("7088e0 5468c4 3c4c9c 2e3a7c 222b5e 181f44")
KOC_J = zywa("ffffff fafcff ecf2ff c4d0f8 8c98cc 606a98")
MECH = zywa("d0fff0 a0fce0 68ecc8 44c0a4 308880 245860")
CZAPKA = zywa("d8a8ff b880fc 9458ec 703cbc 502c8c 38205f")
PAZUR = zywa("fffcf0 fff4d8 f8e4b8 d8bc90 a88c70 786458")
ZEGAR = ("F08A14", "FFA82A", "FFC858")  # bursztynowa tarcza od brzegu do środka
GRANAT_Z = zywa("6474b8 48549c 2c3470 20265a 181c44 101430")
MIEDZ = zywa("ffd0a8 ffac78 f0844c c46038 8c4430 5c3028")
SREBRO_Z = zywa("ffffff f0f4ff ccd4f0 9ca4d0 6c74a0 484c70")
# motyl
OLOW = zywa("4c3c60 342844 20182c 1a1326 150f20 100b18")
PUCH = zywa("ffffff fffeff fefaff e8e0f8 bcb4e0 8c84b4")
PUCH_R = zywa("ffd8f0 ffb8e4 ff94d4 ec6cb8 bc4c98 80386c")
PASKI = [zywa(s) for s in ("ffc8e8 ffa8d8 ff84c4 e860a8 b44488 783464", "ffe8c0 ffd098 ffb870 e89450 b46c40 785038", "fff8c0 fff098 ffe068 e8bc48 b08c3c 786038",
                           "d8ffd0 b0f8b0 80ec94 5ccc78 44985c 346848", "c0f4ff 94e8ff 64d4fc 48acdc 3880a8 2c5874")]
SZYBY = {"a": "B65CFF", "b": "FF4CC4", "B": "FF9CDC", "c": "FF4060", "C": "FF9090", "d": "FF7A2C", "D": "FFB070", "e": "FFC42C", "E": "FFE288", "L": "B8E8FF",
         "g": "A0E83C", "G": "D4F890", "h": "2CD890", "H": "90F0C8", "i": "2CD0F4", "j": "4C78FF", "J": "9CB8FF", "k": "9A5CFF"}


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


class Sekret(Widmo, Smocza):
    """Krol z obróconymi klockami i prętami (Widmo) oraz bryłami o dowolnych rogach (Smocza)."""

    def klab_plaski(self, k, x, y, z, a, b, barwa):
        """płaski prostokąt przodem: środek x, y, połowy boków a i b, dokładnie na wysokości z"""
        self.nakl.setdefault(k, []).append(([(x + a, y - b, z), (x - a, y - b, z), (x - a, y + b, z), (x + a, y + b, z)], (0, 0, -1), barwa))
        return self


def obrot_y(p, kat):
    """punkt albo kierunek obrócony wokół pionu tak, że przód (−Z) patrzy w stronę kąta kat (stopnie, od przodu ku +X)"""
    a = math.radians(kat)
    x, y, z = p
    return x * math.cos(a) - z * math.sin(a), y, x * math.sin(a) + z * math.cos(a)


def prostokaty(pola):
    """mało prostokątów (a0, a1, b0, b1), które razem zakrywają pola i mogą na siebie zachodzić"""
    a0, b0 = min(p[0] for p in pola), min(p[1] for p in pola)
    na, nb = max(p[0] for p in pola) - a0 + 1, max(p[1] for p in pola) - b0 + 1
    pelne, out = np.zeros((na, nb), bool), []
    for a, b in pola:
        pelne[a - a0, b - b0] = True
    zost = pelne.copy()
    zle = np.zeros((na + 1, nb + 1), int)
    zle[1:, 1:] = (~pelne).cumsum(0).cumsum(1)
    while zost.any():
        s = np.zeros((na + 1, nb + 1), int)
        s[1:, 1:] = zost.cumsum(0).cumsum(1)
        naj = None
        for i0 in range(na):
            for i1 in range(i0 + 1, na + 1):
                w = zle[i1] - zle[i0]
                for j0 in range(nb):
                    j1 = int(np.searchsorted(w, w[j0], side="right")) - 1
                    ile = s[i1, j1] - s[i0, j1] - s[i1, j0] + s[i0, j0]
                    q = (ile, -(i1 - i0) * (j1 - j0))
                    if ile and (naj is None or q > naj[0]):
                        naj = q, i0, i1, j0, j1
        _, i0, i1, j0, j1 = naj
        zost[i0:i1, j0:j1] = False
        out.append((i0 + a0, i1 + a0, j0 + b0, j1 + b0))
    return out


def witraz(m, rama, szyby, od, y, z, wiersze, barwy, olow, kropki=()):
    """Skrzydło-witraż po stronie −X: ciemna płyta gruba na kostkę, a na niej z obu stron świecące szybki. Znak # to ołów, litera to szybka o barwie barwy[litera].
    od: ile kostek od osi zaczyna się pierwsza kolumna, y: górny brzeg, z: przednia ścianka, kropki: w których wierszach na zewnętrznym brzegu świeci biała kropka; drugą stronę robi odbij()"""
    pola = {}
    for r, w in enumerate(wiersze):
        for c, zn in enumerate(w):
            if zn != ".":
                m.pola[rama][-od - c - 1, y - r - 1, z] = olow
                if zn != "#":
                    pola.setdefault(zn, []).append((od + c, y - r - 1))
    q = m.nakl.setdefault(szyby, [])
    pr = [(w, barwy[zn]) for zn, p in pola.items() for w in prostokaty(p)]
    for r in kropki:
        u, v = od + len(wiersze[r].rstrip(".")) - 1, y - r - .5
        pr.append(((u - .45, u + .45, v - .45, v + .45), "FFFFFF"))
    for (a, b, c, d), barwa in pr:
        q.append(([(-a, c, z - .08), (-b, c, z - .08), (-b, d, z - .08), (-a, d, z - .08)], (0, 0, -1), barwa))
        q.append(([(-b, c, z + 1.08), (-a, c, z + 1.08), (-a, d, z + 1.08), (-b, d, z + 1.08)], (0, 0, 1), barwa))


def plytka(m, k, wiersze, klucz, x, y, z0, z1, px=1.0):
    """obrazek wycięty z grubej płytki, jak plaskorzezba(), ale z kwadratów px: x lewy brzeg patrzącego liczony jako −x, y górny brzeg; tył w jednej barwie (znak „t” klucza albo pierwszy znak)"""
    pola = {(c, -r - 1): zn for r, w in enumerate(wiersze) for c, zn in enumerate(w) if zn != "."}
    q = m.nakl.setdefault(k, [])
    X, Y = (lambda a: -(x + a * px)), (lambda b: y + b * px)
    tyl = klucz.get("t", next(iter(klucz.values())))
    for zn in dict.fromkeys(pola.values()):
        for a, b, c, d in prostokaty([p for p in pola if pola[p] == zn]):
            q.append(([(X(a), Y(c), z0), (X(b), Y(c), z0), (X(b), Y(d), z0), (X(a), Y(d), z0)], (0, 0, -1), ton(klucz[zn])))
    for a, b, c, d in prostokaty(list(pola)):
        q.append(([(X(b), Y(c), z1), (X(a), Y(c), z1), (X(a), Y(d), z1), (X(b), Y(d), z1)], (0, 0, 1), ton(tyl, 1)))
    for da, db in ((1, 0), (-1, 0), (0, 1), (0, -1)):  # brzegi: ciągi ścianek w jednej linii
        br = {p for p in pola if (p[0] + da, p[1] + db) not in pola}
        while br:
            a, b = min(br)
            n = 1
            while ((a, b + n) if da else (a + n, b)) in br:
                n += 1
            br -= {((a, b + i) if da else (a + i, b)) for i in range(n)}
            if da:
                g = X(a + (da > 0))
                r = [(g, Y(b), z0), (g, Y(b), z1), (g, Y(b + n), z1), (g, Y(b + n), z0)]
                q.append((r if da > 0 else r[::-1], (-da, 0, 0), ton(tyl, 1.1)))
            else:
                g = Y(b + (db > 0))
                r = [(X(a), g, z0), (X(a + n), g, z0), (X(a + n), g, z1), (X(a), g, z1)]
                q.append((r if db > 0 else r[::-1], (0, db, 0), ton(tyl, -1.2 if db > 0 else 1.8)))


def slepia(m, x, y, z, warstwy):
    """Duże oczy z płaskich prostokątów, jeden nad drugim (najpierw spód): (od, do, dół, góra, barwa) w kostkach względem punktu x (od osi) i y. Bez dziury w głowie: mrugnięcie spłaszcza je do kreski.
    Barwa z gwiazdką (błysk) leży w obu oczach po tej samej stronie, a nie w lustrze."""
    m.kosc("Oczy", "Glowa", (0, (y + (warstwy[0][2] + warstwy[0][3]) / 2) * m.krok, z * m.krok), stale=True)
    sz = warstwy[0][0] + warstwy[0][1]
    for i, (a, b, c, d, barwa) in enumerate(warstwy):
        for s in (-1, 1):
            u0, u1 = (sz - b, sz - a) if barwa[0] == "*" and s < 0 else (a, b)
            x0, x1 = sorted((s * (x + u0), s * (x + u1)))
            g = z - .08 - .05 * i
            m.nakl.setdefault("Oczy", []).append(([(x1, y + c, g), (x0, y + c, g), (x0, y + d, g), (x1, y + d, g)], (0, 0, -1), barwa.lstrip("*")))


def trojkat(a, b, c):
    """trójkąt jako cztery rogi, z których żadne trzy kolejne od początku ani od końca nie leżą w linii (render() poznaje po nich stronę)"""
    return [a, b, c, tuple((p + q) / 2 for p, q in zip(c, a))]


def klejnot(m, k, s, r, w_gore, w_dol, barwy, na_ramie=0):
    """Kryształ: dwa ostrosłupy złożone podstawami. s: środek podstawy, r: pół szerokości, barwy: (góra lewa, góra prawa, dół lewy, dół prawy) dla patrzącego z przodu; tył w lustrze"""
    c = math.radians(na_ramie)

    def kr(x, y, z):
        return s[0] + x * math.cos(c) - y * math.sin(c), s[1] + x * math.sin(c) + y * math.cos(c), s[2] + z
    P = [kr(r, 0, 0), kr(0, 0, -r), kr(-r, 0, 0), kr(0, 0, r)]
    for i in range(4):
        a, b = P[i], P[(i + 1) % 4]
        for szczyt, nr in ((kr(0, w_gore, 0), 0), (kr(0, -w_dol, 0), 2)):
            m.sc(k, trojkat(a, b, szczyt), barwy[nr + (1 if i in (1, 2) else 0)], s)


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


GWIAZDA_O = """
.....y.....
....yyy....
....yvy....
...yywyy...
yyyywwvyyyy
.yywwvvvyy.
..ywvvvmy..
..yvvmmmy..
.yymmymmyy.
.ymyy.yymy.
yyy.....yyy
""".split()
KULA_D = (0, 41.6, -4)


def flaming():
    """król parkietu: różowy flaming na jednej cienkiej nodze (drugą podkurczył), okulary-gwiazdy większe od głowy, skrzydła z neonowymi frędzlami, a nad głową kręci się kula z lusterek"""
    m = Sekret(.092)
    K = m.krok
    m.kosc("Tulow", "", (0, 13 * K, 0)).kosc("Glowa", "Tulow", (0, 25 * K, -4 * K))
    m.kosc("NogaL2", "Tulow", (0, 11 * K, 0)).kosc("NogaP1", "Tulow", (2.6 * K, 11 * K, 2 * K))
    pary(m, ("Skrz#", "Tulow", (4.6 * K, 16 * K, 1 * K)))
    m.kosc("FredzleL", "SkrzL", (-10 * K, 16.4 * K, 1 * K), neon=True).kosc("FredzleP", "SkrzP", (10 * K, 16.4 * K, 1 * K), neon=True)
    m.kosc("Ogon", "Tulow", (0, 15 * K, 6 * K)).kosc("OczyOgon", "Ogon", neon=True).kosc("OczyOkulary", "Glowa", neon=True)
    m.kosc("OgonOrbita", "Glowa", tuple(q * K for q in KULA_D), neon=True)
    # nogi: jedna prosta z kolanem i płetwą, druga podkurczona do tyłu
    m.klocek("NogaL2", FLAM_C, -.8, .8, .8, 12, -.8, .8).klocek("NogaL2", FLAM_C, -1.4, 1.4, 5.6, 7.6, -1.4, 1.4)
    m.pudlo("NogaL2", FLAM_C, -2, 2, 0, 1, -3, 1).pudlo("NogaL2", FLAM_C, -3, -1, 0, 1, -5, -2).pudlo("NogaL2", FLAM_C, 1, 3, 0, 1, -5, -2).pudlo("NogaL2", FLAM_C, -1, 1, 0, 1, -5, -3)
    m.linia("NogaP1", FLAM_C, ((2.4, 12, 1), (2.4, 7.4, 7.4)), 1.5)
    m.kloc("NogaP1", FLAM_C, (2.4, 7.4, 7.2), (2.4, 2.4, 2.4), 35).klocek("NogaP1", FLAM_C, .9, 3.9, 3, 7, 7, 8.2)
    # tułów i szyja w literę S
    m.pudlo("Tulow", FLAM, -5, 5, 11, 17, -4, 6).pudlo("Tulow", FLAM, -4, 4, 10, 18, -3, 5).pudlo("Tulow", FLAM, -4, 4, 12, 16, -5, 8)
    m.maluj("Tulow", FLAM_J, lambda x, y, z: y < 11)
    m.pudlo("Tulow", FLAM, -2, 2, 14, 18, -8, -4).pudlo("Tulow", FLAM, -2, 2, 16, 23, -9, -6).pudlo("Tulow", FLAM, -2, 2, 21, 26, -7, -3)
    # głowa z garbatym dziobem i grzebieniem z piór
    m.pudlo("Glowa", FLAM, -5, 5, 25, 33, -9, 0).pudlo("Glowa", FLAM, -6, 6, 26, 31, -7, -1).pudlo("Glowa", FLAM, -4, 4, 33, 34, -8, -1)
    z_boku(m, "Glowa", (".....ccc", "..ccccc.", "ccccccc.", "cccccccc", ".....ccc", "......cc"), {"c": FLAM_C}, -1, 1, 36, -7)
    z_boku(m, "Glowa", ("...jjj", ".wwwwj", "wwwwww", "kkww..", "kk....", ".k...."), {"j": FLAM_J, "w": DZIOB_F, "k": CZARNY_F}, -2, 2, 29, -15)
    slepia(m, 2.3, 27.6, -9, ((0, 2.6, 0, 3.8, "241440"), (.35, 1.4, 2.2, 3.4, "*FFFFFF")))
    # okulary: dwie gwiazdy
    G = {"y": "FFDC30", "v": "4A1C8C", "m": "D42C98", "w": "C8B4FF"}
    for x in (-9.75, .95):
        plytka(m, "OczyOkulary", GWIAZDA_O, G, x, 34.6, -10.4, -9.3, .8)
    m.klocek("OczyOkulary", "FFDC30", -1.3, 1.3, 29.8, 30.8, -10.2, -9.3)
    # skrzydła i frędzle
    plaskorzezba(m, "SkrzL", ("...pppp....", ".pppppppp..", "pppppppppp.", "pppppppppp.", ".cccccccccc", "...cccccccc"), {"p": FLAM, "c": FLAM_C}, -15, 21, 0, 2)
    for i, (dl, y) in enumerate(((5.2, 17), (7.4, 16), (6.2, 16), (8.4, 15), (6.4, 15), (7.6, 15), (5.6, 15))):
        x = -14.4 + 1.32 * i
        m.klocek("FredzleL", DISCO[i % 6], x, x + 1.05, y - dl, y + .4, .4, 1.5)
    odbij(m, "SkrzL", "FredzleL")
    # ogon: różowy kuper i pięć świecących piór
    m.pudlo("Ogon", FLAM, -3, 3, 13, 18, 6, 10).pudlo("Ogon", FLAM_C, -2, 2, 15, 20, 8, 11)
    for i, (h, kat) in enumerate(((5, 50), (6.4, 25), (7.6, 0), (6.4, -25), (5, -50))):
        s, c = math.sin(math.radians(kat)), math.cos(math.radians(kat))
        m.kloc("OczyOgon", DISCO[(5, 1, 0, 2, 4)[i]], (-s * h * .6, 18.4 + c * h * .6, 10.4 + .1 * i), (1.9, h, .9), 12, 0, kat, bez="d")
    # kula z lusterek: pasy płaskich płytek w różnych odcieniach srebra, co czwarta kolorowa
    x0, y0, z0 = KULA_D
    R, N, P = 5, 12, 7
    for j in range(P):
        a, b = -math.pi / 2 + math.pi * j / P, -math.pi / 2 + math.pi * (j + 1) / P
        for i in range(N):
            c, d = 2 * math.pi * i / N, 2 * math.pi * (i + 1) / N
            pk = lambda f, g: (x0 + R * math.cos(f) * math.sin(g), y0 + R * math.sin(f), z0 - R * math.cos(f) * math.cos(g))  # noqa: E731
            rogi = [pk(a, c), pk(a, d), pk(b, d), pk(b, c)]
            rogi = [q for n_, q in enumerate(rogi) if all(math.dist(q, w) > .01 for w in rogi[:n_])]
            rogi = rogi if len(rogi) == 4 else trojkat(*rogi)
            los = szum(i + 1, j + 2, 3)
            m.sc("OgonOrbita", rogi, DISCO[int(los * 60) % 6] if (i + 2 * j) % 4 == 0 else LUSTRO[int(los * 50) % 5], KULA_D)
    m.klocek("OgonOrbita", LUSTRO[4], x0 - 1.2, x0 + 1.2, y0 + R - .3, y0 + R + 1, z0 - 1.2, z0 + 1.2)
    return m.srodkuj(1)



KLEPSYDRA = """
yyyyyyy
.wwwww.
.wyyyw.
..wyw..
..wyw..
.wwyww.
.wyyyw.
yyyyyyy
""".split()
SRODEK_Z = (0, 12, -3)  # środek zegara


def zebatka(m, k, r, gr, barwa, otwor):
    """zębatka o ośmiu zębach przodem do patrzącego, środek w zerze: dwa skrzyżowane kwadraty i cztery pręty, w środku ciemny otwór"""
    for kat in (0, 45):
        m.kloc(k, barwa, (0, 0, 0), (r * 1.3, r * 1.3, gr), 0, 0, kat)
        for q in (0, 90):
            m.kloc(k, barwa, (0, 0, 0), (r * .44, r * 2, gr * .7), 0, 0, kat + q)
    for s in (-1, 1):
        n = m.nakl[k]
        m.klab_plaski(k, 0, 0, -gr / 2 - .08, r * .3, r * .3, otwor)
        if s > 0:
            n[-1] = ([(-x, y, -z) for x, y, z in n[-1][0]], (0, 0, 1), otwor)


def kolo_z(r):
    """schodkowe koło: połowy szerokości wierszy od środka na zewnątrz"""
    return [round(math.sqrt(r * r - (i + .5) ** 2)) for i in range(r)]


def leniwiec():
    """najwolniejsze zwierzę świata, które rządzi czasem: śpioch w szlafmycy przytulony od tyłu do wielkiego złotego zegara; wskazówki chodzą, a dookoła krążą trzy zębatki"""
    m = Sekret(.108)
    K = m.krok
    x0, y0, z0 = SRODEK_Z
    m.kosc("Tulow", "", (0, 10 * K, 2 * K)).kosc("Glowa", "Tulow", (0, 22 * K, 0))
    m.kosc("OczyZegar", "Tulow").kosc("OczyTarcza", "OczyZegar", neon=True)
    m.kosc("WskGodz", "OczyZegar", (0, y0 * K, -5 * K)).kosc("WskMin", "OczyZegar", (0, y0 * K, -5.6 * K))
    m.kosc("OgonOrbita", "Tulow", (0, 14 * K, 0), neon=True)
    pary(m, ("Reka#", "Tulow", (10 * K, 18.5 * K, 2 * K)), ("Noga#1", "Tulow", (4.5 * K, 3 * K, -2 * K)))
    m.kosc("OgonCzapka", "Glowa", (-2 * K, 34 * K, 0)).kosc("OczyPompon", "OgonCzapka", neon=True).kosc("OczyKlepsydra", "Tulow", neon=True)
    # tułów za zegarem: wielkie futrzane plecy z pasmami mchu i klepsydrą
    m.pudlo("Tulow", KOC, -8, 8, 4, 21, -1, 7).pudlo("Tulow", KOC, -10, 10, 15, 21, -1, 5).pudlo("Tulow", KOC, -7, 7, 3, 22, 0, 6).pudlo("Tulow", KOC, -6, 6, 6, 19, 7, 9)
    m.maluj("Tulow", MECH, lambda x, y, z: z > 6 and (abs(x) > 7 and 9 < y < 15 or abs(x) > 5 and y > 16))
    m.wzorek("OczyKlepsydra", "tyl", -3.5, 17, 9, KLEPSYDRA, {"y": "FFC43C", "w": "FFE8A8"}, 1)
    # zegar: złota obręcz ze schodków, świecąca tarcza, kreski godzin
    R, W = kolo_z(10), kolo_z(8) + [0, 0]
    for i in range(10):
        for y in (y0 + i, y0 - 1 - i):
            m.pudlo("OczyZegar", ZLOTO_K, -R[i], -W[i], y, y + 1, z0 - 2, z0 + 2).pudlo("OczyZegar", ZLOTO_K, W[i], R[i], y, y + 1, z0 - 2, z0 + 2)
    g = z0 - 1
    for i, r in enumerate((8, 6, 3)):
        w = kolo_z(r)
        pola = [(x, y) for j in range(r) for y in (j, -1 - j) for x in range(-w[j], w[j])]
        for a, b, c, d in prostokaty(pola):
            m.nakl.setdefault("OczyTarcza", []).append(([(b, y0 + c, g - .06 * i), (a, y0 + c, g - .06 * i), (a, y0 + d, g - .06 * i), (b, y0 + d, g - .06 * i)], (0, 0, -1), ZEGAR[i]))
    for i in range(12):
        s, c = math.sin(math.radians(30 * i)), math.cos(math.radians(30 * i))
        r = (.8, .8) if i % 3 else (1.1, 1.7) if i % 6 == 0 else (1.7, 1.1)
        q, h = (6.7, .55) if i % 3 else (6.4, 1)
        m.klab_plaski("OczyTarcza", x0 - q * s, y0 + q * c, g - .2, r[0] / 2 * (1.25 if i % 3 else 1), r[1] / 2 * (1.25 if i % 3 else 1), "7A2C10")
    for n, dl, sz, z, kat in (("WskGodz", 5, 1.7, -5.1, -58), ("WskMin", 7, 1.2, -5.7, 60)):  # w spoczynku dziesięć po dziesiątej; w grze kręcą się wokół środka tarczy
        m.klocek(n, GRANAT_Z, -sz / 2, sz / 2, y0 - 1.6, y0 + dl - 1, z, z + .5).kloc(n, GRANAT_Z, (0, y0 + dl - 1.4, z + .2), (sz * 1.5, sz * 1.5, .5), 0, 0, 45).obroc(n, 0, 0, kat, (0, y0, z))
    m.klocek("WskMin", ZLOTO_K, -1.1, 1.1, y0 - 1.1, y0 + 1.1, -6.3, -5.5)
    # głowa: jasna twarz z ciemnymi pasami przy oczach, senne oczy, szeroki uśmiech
    m.pudlo("Glowa", KOC, -7, 7, 22, 31, -5, 4).pudlo("Glowa", KOC, -6, 6, 31, 32, -5, 4).pudlo("Glowa", KOC, -8, 8, 23, 28, -3, 2)
    m.pudlo("Glowa", KOC_J, -6, 6, 23, 30, -6, -5).pudlo("Glowa", KOC_J, -5, 5, 22, 31, -6, -5)
    for s in (-1, 1):
        for a, b, c, d in ((1.4, 4.6, 26, 29), (3, 5.6, 25, 28.4), (4.4, 6, 23.6, 27)):  # ciemny pas od nosa przez oko w dół
            m.klab_plaski("Glowa", s * (a + b) / 2, (c + d) / 2, -6.08, (b - a) / 2, (d - c) / 2, ton(KOC_C, .4))
    slepia(m, 1.8, 26, -6.1, ((0, 3.1, 0, 2.7, "FFD468"), (.8, 2.5, 0, 2.3, "24123C"), (0, 3.1, 1.7, 2.7, "5468C4"), (.9, 1.7, .8, 1.6, "*FFFFFF")))
    m.klocek("Glowa", (KOC_C, 4), -1.4, 1.4, 25, 26.4, -7, -6)
    m.naklejka("Glowa", "przod", -3.5, 25, -6, ["k............k", "kk..........kk", ".kkk......kkk.", "...kkkkkkkk..."], {"k": "2A2050"}, .5)
    for s in (-1, 1):
        m.klab_plaski("Glowa", s * 4.6, 24, -6.12, .9, .6, "FF9CC4")
    # szlafmyca opada na bok, na końcu świecący pompon
    m.klocek("Glowa", KOC_J, -7.5, 7.5, 30.4, 32.6, -6.5, 4.5)
    m.pudlo("Glowa", CZAPKA, -6, 6, 32, 34, -5, 3).pudlo("Glowa", CZAPKA, -6, 4, 34, 36, -4, 2)
    m.pudlo("OgonCzapka", CZAPKA, -9, -1, 35, 37, -3, 1).pudlo("OgonCzapka", CZAPKA, -10, -6, 31, 36, -3, 1)
    m.klocek("OczyPompon", "FFC43C", -10.2, -6.8, 27.6, 31, -2.7, .7)
    # łapy obejmują obręcz: przednie na dziesiątej i drugiej, tylne na ósmej i czwartej
    m.pudlo("RekaL", KOC, -13, -10, 15, 20, -5, 4).pudlo("RekaL", KOC, -12, -8, 15, 19, -7, -5)
    m.pudlo("Tulow", KOC, -12, -9, 3, 8, -5, 3).pudlo("Tulow", KOC, -11, -8, 4, 7, -7, -5).pudlo("Tulow", KOC, 9, 12, 3, 8, -5, 3).pudlo("Tulow", KOC, 8, 11, 4, 7, -7, -5)
    for i in range(3):
        m.klocek("RekaL", PAZUR, -8, -5, 15.2 + 1.35 * i, 16.15 + 1.35 * i, -6.8, -5.6)
        for s in (-1, 1):
            m.klocek("Tulow", PAZUR, *sorted((s * 8, s * 5.6)), 4.1 + 1.05 * i, 4.85 + 1.05 * i, -6.8, -5.6)
    odbij(m, "RekaL")
    # nóżki zegara
    m.pudlo("NogaL1", ZLOTO_K, -7, -3, 0, 2, -6, 0).pudlo("NogaL1", ZLOTO_K, -6, -4, 2, 4, -4, -1)
    para(m, "NogaL1")
    # zębatki i iskry na orbicie, w tym samym pochyleniu co oś obrotu
    s0 = (0, 14, 0)
    for i in range(3):
        n, kat = "Zebatka%d" % (i + 1), 120 * i + 30
        s = obrot((16 * math.sin(math.radians(kat)), 0, -16 * math.cos(math.radians(kat))), POCHYL, PRZECHYL, s0)
        m.kosc(n, "OgonOrbita", tuple(q * K for q in s))
        m.nakl[n] = []
        zebatka(m, n, (3.5, 3, 2.6)[i], 1.7, (ZLOTO_K, MIEDZ, SREBRO_Z)[i], "2A2050")
        m.nakl[n] = [([obrot(obrot_y(q, kat), POCHYL, PRZECHYL, s) for q in r], obrot(obrot_y(d, kat), POCHYL, PRZECHYL), b) for r, d, b in m.nakl[n]]
        for j in (-1, 0, 1):
            x, y, z = obrot((16 * math.sin(math.radians(kat + 60 + 18 * j)), 0, -16 * math.cos(math.radians(kat + 60 + 18 * j))), POCHYL, PRZECHYL, s0)
            r = .4 if j else .6
            m.klocek("OgonOrbita", "FFC43C", x - r, x + r, y - r, y + r, z - r, z + r)
    return m.srodkuj(0)


SKRZYDLO_G = """
...........######....
........###bbbbb###..
.......###bbbbbb#c##.
......##a#bbbbb#ccc##
.....##aa#bbbb#cccc##
....##aa#bbbb#ccccc##
....##aa#bbb#cccccc##
....##aa#bb#ccccccc##
...##aa#bb#ccccccc##.
...##aa#BB#ccccc####.
...##aa#B#CCCc##dd##.
...#LL###CCC##dddd##.
..##LLLLL###DDdddd##.
..##LLLLL#DDDddddd#..
..#LLLLLL#DDDd#####..
.##LLLLL#####eeee##..
.#LLLLLL##EEEeeee#...
.#LLLLL##EEEeeee##...
.#LLLL##EEEeeee##....
.#LL###EEEeee##......
.#############.......
""".split()
SKRZYDLO_D = """
.############......
#LLLLL##GGgggg##...
#LLLLLL#GGggggggg#.
##LLLLL###########.
.##LLL##HHhhhhhhh##
..#####HHHhhhhhhh##
...#JJ##HHhhhhhh##.
...##JJ##hhhhhh##..
....##jj########...
.....#jjj#iiii##...
.....##jjj#iiii#...
......##jj#iii##...
.......#jjj#ii#....
.......##jj#i##....
........#kkk##.....
........##kk#......
.........#kk#......
.........####......
""".split()


def motyl():
    """najrzadszy zwierzak w grze: puchaty jasny motylek ze skrzydłami jak witraż, szybki idą przez całą tęczę od fioletu przy głowie do fioletu na ogonkach; w łapkach pryzmat, na czułkach kryształy"""
    m = Sekret(.087)
    K = m.krok
    m.kosc("Tulow", "", (0, 17 * K, 0)).kosc("Glowa", "Tulow", (0, 21 * K, -1 * K))
    pary(m, ("Ucho#", "Glowa", (2.4 * K, 32 * K, -4 * K)), ("Skrz#", "Tulow", (2 * K, 23 * K, 3 * K)), ("Skrz#2", "Tulow", (2 * K, 18 * K, 4 * K)), ("Reka#", "Tulow", (4 * K, 17.5 * K, -4 * K)), ("Noga#1", "Tulow", (1.8 * K, 13.5 * K, -1 * K)))
    m.kosc("Ogon", "Tulow", (0, 14 * K, 1 * K))
    # tułów: puchaty kołnierz z kosmykami, odwłok w pastelowych paskach
    m.pudlo("Tulow", PUCH, -3, 3, 13, 18, -3, 3).pudlo("Tulow", PUCH, -5, 5, 17, 22, -5, 3)
    m.bryla("Tulow", lambda x, y, z: PUCH_R if y > 19 or int(x + 20) // 2 % 2 == 0 else None, -6, 6, 18, 21, -7, -5)
    for a, b in ((-7, -5), (5, 7)):
        m.pudlo("Tulow", PUCH_R, a, b, 18, 21, -5, 2)
    for i, (y0, y1, r) in enumerate(((12, 14, 2), (10, 12, 2), (8, 10, 2), (6, 8, 1), (4, 6, 1))):
        m.pudlo("Ogon", PASKI[i], -r, r, y0, y1, -2 if r > 1 else -1, 2 if r > 1 else 1)
    # głowa: szeroka, z puchem na policzkach i różową grzywką
    m.pudlo("Glowa", PUCH, -6, 6, 21, 32, -8, 1).pudlo("Glowa", PUCH, -7, 7, 22, 30, -7, 0).pudlo("Glowa", PUCH, -8, 8, 22, 25, -5, -1)
    m.pudlo("Glowa", PUCH_R, -4, 4, 32, 33, -7, -1).pudlo("Glowa", PUCH_R, -2, 2, 33, 35, -7, -3)
    m.obraz("Glowa", "przod", -6, 31, ["pppppppppppp", "pp.pppppp.pp", "p....pp....p"], {"p": PUCH_R})
    for s, u in (("lewo", -8), ("prawo", -1)):
        m.obraz("Glowa", s, u, 31, ["ppppppppp", "ppppppppp"], {"p": PUCH_R}).obraz("Glowa", s, u + 1, 29, ["pp..pp."] if s == "lewo" else [".pp..pp"], {"p": PUCH_R})
    m.obraz("Glowa", "tyl", -6, 31, ["pppppppppppp", "pppppppppppp", "pp..pppp..pp", "pp...pp...pp"], {"p": PUCH_R})
    slepia(m, 1.7, 23.6, -8, ((0, 3.4, 0, 4.8, "241440"), (.45, 2.95, .45, 1.4, "FF78D0"), (.45, 2.95, 1.4, 2.2, "7C4CE0"), (.35, 1.75, 2.8, 4.4, "*FFFFFF"), (2.1, 2.9, 2.3, 3.1, "*FFFFFF")))
    m.naklejka("Glowa", "przod", -1.6, 23.6, -8, ["k..kk..k", ".kk..kk."], {"k": "5C3060"}, .4)
    for a in (-6, 4):
        m.naklejka("Glowa", "przod", a, 23.4, -8, ["p"], {"p": "FF9CC4"}, 2)
    # czułki z kryształami
    for n, s in (("UchoL", -1), ("UchoP", 1)):
        m.linia(n, OLOW, ((s * 2.4, 32, -4), (s * 3.6, 36, -4.6), (s * 5.6, 39.6, -5)), .8)
        k = "OczyKrysztal" + n[-1]
        m.kosc(k, n, neon=True)
        klejnot(m, k, (s * 6.4, 41.4, -5), 1.7, 3, 2.6, ("FFE4FA", "FFB4EC", "FF8CE0", "E860C8"), -s * 20)
    # łapki trzymają pryzmat
    m.pudlo("RekaL", PUCH, -5, -2, 14, 17, -8, -5).pudlo("NogaL1", PUCH_R, -3, -1, 10, 13, -4, -1)
    odbij(m, "RekaL", "NogaL1")
    m.kosc("OczyPryzmat", "Tulow", neon=True)
    klejnot(m, "OczyPryzmat", (0, 15.8, -7.4), 1.9, 3, 2.6, ("F0FCFF", "B4F0FF", "78DCFF", "48B4F4"))
    # skrzydła
    for n, w, y, od, z, kat in (("SkrzL", SKRZYDLO_G, 42, 2, 3, 12), ("SkrzL2", SKRZYDLO_D, 20, 2, 4, 16)):  # kropki co kilka wierszy, żeby brzeg był usiany światłem
        o = n.replace("Skrz", "OczySzyb")
        for q in (n, n.replace("L", "P")):
            m.kosc(q.replace("Skrz", "OczySzyb"), q, neon=True)
        witraz(m, n, o, od, y, z, w, SZYBY, OLOW, (2, 5, 8, 11, 15, 18) if w is SKRZYDLO_G else (4, 7, 11))
        odbij(m, n, o)
        for q in (n, o):
            m.obroc(q, 0, kat, 0, (-2, y, z)).obroc(q.replace("L", "P"), 0, -kat, 0, (2, y, z))
    return m.srodkuj(0)


WSZYSTKIE = {"aksolotl": aksolotl, "kapibara": kapibara, "zacmienie": zacmienie, "flaming": flaming, "leniwiec": leniwiec, "motyl": motyl}
if __name__ == "__main__":
    arg = sys.argv[1:]
    for n_ in [q for q in arg if q[:2] != "--"] or WSZYSTKIE:
        m_ = WSZYSTKIE[n_]()
        print(n_, m_.zwierzak(n_), "trójkątów", "promień %.2f wys %.2f" % (m_.rozmiar()[2] * .8, m_.rozmiar()[1]), "części", sum(1 for k, _, _ in m_.kosci if m_.czworokaty(k)))
        if "--render" in arg:
            render(m_, os.path.join(C11, "narzedzia", "mix", "sekret", n_ + ".png"), kat={"aksolotl": -26, "zacmienie": -24, "motyl": -20}.get(n_, -32))
        if "--ile" in arg:
            print("   ", {k: 2 * len(m_.czworokaty(k)) for k, _, _ in m_.kosci})
