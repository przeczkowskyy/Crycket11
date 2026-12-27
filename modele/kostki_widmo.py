# -*- coding: utf-8 -*-
"""Zwierzaki i kapsuła krainy HAUNTED HOLLOW z małych kostek (styl MIX): kruk, pajak, mumia, goryl, manta, kapsula_widmo.
Wzory: górny rząd arkusza mix26_zwierzaki i kapsuła z dyniową buzią w mix27_rzeczy. Układ i zasady jak w kostki_krol.py, kostki_olimp.py i kostki_kapsuly.py.

python -B modele/kostki_widmo.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:manta zwierzak:goryl:ruby kapsula:widmo:0.6

ZNAK KRAINY: fiolet i jadowita limonka; strasznie-śmiesznie, więc każdy ma wielkie oczy, różowe policzki i uśmiech.
RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): cztery pierwsze litery Noga, Reka, Ucho, Ogon, Skrz; Oczy… stoi sztywno na rodzicu.
kruk: UchoKapelusz (kiwa się na głowie razem z zagiętym czubkiem).
pajak: osiem nóg: Noga{L,P}{1,2,3} i Noga{L,P}T2 (ostatnia para). W chodzie „owad” o takcie decyduje ostatni znak: 2 idzie w przeciwfazie, więc na zmianę stąpają pary 1 i 3 oraz 2 i T2.
mumia: OgonBandaz i OgonWezel to luźne końce bandaża (przy boku i z tyłu głowy); Oczy świecą (źrenice zostają czarne). goryl: OczyDynia świeci w wyciętej buzi dyni, pnącza jadą razem z rękami.
manta: OczyDuchL1, L2, P1, P2: duszki na skrzydłach, każdy osobno; UchoLampa1, UchoLampa2: latarnie na łańcuchach, w nich OczySwiatlo1, OczySwiatlo2.
ŚWIECENIE rośnie z rzadkością: kruk wcale, pająk jedną pajęczynę, mumia oczy, goryl buzię dyni, manta duszki, latarnie i skrzela.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import pary, zywa  # noqa: E402
from kostki_kapsuly import wspolne, zapisz, zeby  # noqa: E402
from kostki_krol import odbij  # noqa: E402
from kostki_laka import para, plaskorzezba  # noqa: E402
from kostki_lodowiec import kep, kep2  # noqa: E402
from kostki_olimp import Olimp  # noqa: E402
from kostki_zwierzaki import buzia  # noqa: E402
from woksele import ton  # noqa: E402

ZRENICA = "140C20"
POLIK = zywa("ffc0d8 ffacc8 ff98ba ec7ca4 b85c84 80406c")
USMIECH = ("k....k", "kk..kk", ".kkkk.")
# kruk
PIORO = zywa("a48cb4 8c749c 745c86 5e4870 48365a 342644")
PIORO_J = zywa("b89ccc a084b8 866c9e 6c5484 543f6a 3c2c50")
FIOLET_W = zywa("cc84f0 b060dc 9040c0 742ca0 58207c 3c185c")
POMA = zywa("ffcc74 ffb448 ff9c1c e87c10 b45818 7c3c20")
ZOLTY = zywa("fff08c ffe054 ffcc24 ec9c14 b46c18 7c4820")
# pajak
PAJ = zywa("c088dc a468c8 884cb0 6e3a94 542c74 3a2054")
PAJ_J = zywa("d8a4f0 c084e0 a464ca 8850ac 683c88 482c64")
LIMA = zywa("ecff94 dcfc5c c4f02c 9ccc20 6c9428 446430")
SKARPETA = zywa("88749c 705c84 5a466e 48365a 382a48 281e36")
NITKA = zywa("ffffff fffaff f8ecfc dcc8e8 b8a0cc 8c78a4")
# mumia
KROK = zywa("acd884 90c068 78a84e 5e8a3c 466834 304c32")
KROK_C = zywa("8cb868 74a052 5e8840 4a7034 38582e 28422a")
BANDAZ = zywa("fffaf0 fff2e0 fce4cc e4c8b0 bca090 887470")
KIEL = zywa("ffffff ffffff fcf8fc dcd4e8 b0a4c0 807890")
# goryl
SIERSC = zywa("949c80 7c8468 666c54 505644 3e4236 2c2e2a")
SKORA_G = zywa("dcd0dc cabccc b6a6b8 9c8aa2 7c6c86 5c5068")
DYNIA = zywa("ffd878 ffbc48 ff9e20 f08012 bc581c 803820")
LODYGA = zywa("a0cc70 84b454 689a40 508034 3c642e 2a4a28")
PNACZE = zywa("c4f068 a8dc48 88c430 68a028 4c7c28 345c28")
WYCIETE = "32142A"
# manta
LAWENDA = zywa("e4d8ff d0c0ff b8a4fc 9c84e8 7864c0 544890")
MIETOWY = zywa("f4fffc e4fff8 d0faf0 a8e0dc 7cb8c0 58889c")
MORSKI = zywa("94ecdc 70d4c8 50b8b8 409ca8 30748c 28546c")  # ciemniejszy od duszków, żeby było je widać także w GOLD i RUBY
GLEBIA = zywa("a8bcfc 94a8f8 7c90e8 6878cc 5060a8 3c4880")
ZELIWO = zywa("847c94 6c647c 544c64 443c54 342e42 242030")
# co świeci, ma gotowe barwy zamiast ramp
SW_LIMA, SW_LIMA_J, SW_ZOLTY, SW_POMA = "C4FF30", "ECFF90", "FFDC38", "FF9A20"


class Widmo(Olimp):
    """Olimp z obróconymi klockami, prętami i pajęczyną."""

    def _dokladaj(self, k, rogi, normalna, barwa):
        s = [sum(p[i] for p in rogi) / 4 for i in range(3)]  # rogi przeciwnie do zegara patrząc z zewnątrz
        a, b = [rogi[1][i] - rogi[0][i] for i in range(3)], [rogi[2][i] - rogi[0][i] for i in range(3)]
        n = (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
        if sum(p * q for p, q in zip(n, normalna)) < 0:
            rogi = rogi[::-1]
        del s
        self.nakl.setdefault(k, []).append((rogi, normalna, barwa))

    def kloc(self, k, barwa, s, wym, pochyl=0, w_bok=0, na_ramie=0, bez=""):
        """klocek o środku s i wymiarach wym (szer, wys, gł) obrócony wokół środka: najpierw na ramię (dodatnie: góra na −X), potem pochyl (dodatnie: góra do tyłu), na końcu w bok; bez: ścianki f t l p g d jak w kep()"""
        a, b, c = map(math.radians, (pochyl, w_bok, na_ramie))

        def kr(p):
            x, y, z = p
            x, y = x * math.cos(c) - y * math.sin(c), x * math.sin(c) + y * math.cos(c)
            y, z = y * math.cos(a) - z * math.sin(a), y * math.sin(a) + z * math.cos(a)
            return x * math.cos(b) + z * math.sin(b), y, z * math.cos(b) - x * math.sin(b)
        h = [q / 2 for q in wym]
        for zn, os_, z in (("f", 2, -1), ("t", 2, 1), ("l", 0, -1), ("p", 0, 1), ("g", 1, 1), ("d", 1, -1)):
            if zn in bez:
                continue
            u, v = [q for q in range(3) if q != os_]
            rogi = []
            for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                r = [0, 0, 0]
                r[os_], r[u], r[v] = z * h[os_], p * h[u], q * h[v]
                rogi.append(tuple(e + f for e, f in zip(kr(r), s)))
            d = [0, 0, 0]
            d[os_] = z
            t = (0 if k in self.neon else -1) if zn == "g" else (0 if k in self.neon else 1) if zn == "d" else 0
            self._dokladaj(k, rogi, kr(d), ton(barwa, t))
        return self

    def pret(self, k, barwa, a, b, gr, spod=True):
        """pręt o przekroju gr × gr od a do b (bez końców, które siedzą w sąsiednich)"""
        w = [q - p for p, q in zip(a, b)]
        dl = math.sqrt(sum(q * q for q in w))
        w = [q / dl for q in w]
        odn = (0, 0, 1) if abs(w[2]) < .8 else (0, 1, 0)  # przekrój ustawiony wobec przodu, więc pręty łączą się bez przekrętu
        u = (w[1] * odn[2] - w[2] * odn[1], w[2] * odn[0] - w[0] * odn[2], w[0] * odn[1] - w[1] * odn[0])
        n = math.sqrt(sum(q * q for q in u))
        u = tuple(q / n for q in u)
        v = (w[1] * u[2] - w[2] * u[1], w[2] * u[0] - w[0] * u[2], w[0] * u[1] - w[1] * u[0])
        h, e = gr / 2, gr * .3  # e: zakładka w narożniku
        a, b = [p - q * e for p, q in zip(a, w)], [p + q * e for p, q in zip(b, w)]
        for d, s in ((u, v), (v, u)):
            for z in (-1, 1):
                nn = tuple(z * q for q in d)
                if not spod and nn[2] > .8:
                    continue
                rogi = [tuple(p[i] + nn[i] * h + y * s[i] * h for i in range(3)) for p, y in ((a, -1), (b, -1), (b, 1), (a, 1))]
                self._dokladaj(k, rogi, nn, ton(barwa, -1 if nn[1] > .5 else 1 if nn[1] < -.5 else 0))
        return self

    def listek(self, k, s, kat, skala, barwa):
        """liść ze schodków z ciemnym nerwem; s: nasada, kat: od pionu w stronę +X (stopnie)"""
        kat = -kat
        r, c = barwa if isinstance(barwa[1], (int, float)) else (barwa, 2)
        a = math.radians(kat)
        for od, do, w, g in ((.4, 3.4, 2.8, .9), (1.2, 2.6, 4.6, .7), (3.4, 4.8, 1.4, .8)):
            q = (od + do) / 2 * skala
            self.kloc(k, (r, c + .5 * (w > 4)), (s[0] - math.sin(a) * q, s[1] + math.cos(a) * q, s[2]), (w * skala, (do - od) * skala, g), 0, 0, kat)
        for z in (-1, 1):
            q = 2 * skala
            self.kloc(k, (r, c + 2.2), (s[0] - math.sin(a) * q, s[1] + math.cos(a) * q, s[2]), (.6 * skala, 3 * skala, 1.06), 0, 0, kat, bez="lpgd" + ("t" if z < 0 else "f"))
        return self

    def linia(self, k, barwa, punkty, gr):
        for a, b in zip(punkty, punkty[1:]):
            self.pret(k, barwa, a, b, gr)
        return self

    def siec(self, k, barwa, s, os_x, os_y, r, gr, faza=90, w_dol=0.0, pierscien=True):
        """pajęczyna: sześć promieni, wklęsły brzeg i mniejszy pierścień w środku. s środek, os_x i os_y: wersory płaszczyzny, r: promień, w_dol: o ile brzeg cofa się pod środek (przylega do kopuły); pierscien: czy jest ten mniejszy"""
        n = (os_x[1] * os_y[2] - os_x[2] * os_y[1], os_x[2] * os_y[0] - os_x[0] * os_y[2], os_x[0] * os_y[1] - os_x[1] * os_y[0])
        n = n if n[1] + abs(n[0]) - n[2] > 0 else tuple(-q for q in n)

        def p(kat, q):
            a = math.radians(kat)
            return tuple(s[i] + q * (math.cos(a) * os_x[i] + math.sin(a) * os_y[i]) - n[i] * w_dol * (q / r) ** 2 for i in range(3))

        def tasma(a, b, wyzej=0.0):  # wierzch i dwa boki
            w = [f - e for e, f in zip(a, b)]
            l = math.sqrt(sum(q * q for q in w))
            w = [q / l for q in w]
            a, b = [e - q * gr * .25 for e, q in zip(a, w)], [e + q * gr * .25 for e, q in zip(b, w)]
            u = (n[1] * w[2] - n[2] * w[1], n[2] * w[0] - n[0] * w[2], n[0] * w[1] - n[1] * w[0])
            h = gr / 2
            self._dokladaj(k, [tuple(e[i] + y * u[i] * h + n[i] * (h + wyzej) for i in range(3)) for e, y in ((a, -1), (b, -1), (b, 1), (a, 1))], n, ton(barwa, 0))
            for y in (-1, 1):
                self._dokladaj(k, [tuple(e[i] + y * u[i] * h + q * n[i] * h for i in range(3)) for e, q in ((a, -1), (b, -1), (b, 1), (a, 1))], tuple(y * q for q in u), ton(barwa, 1.4))
        for i in range(6):
            f = faza + 60 * i
            tasma(p(f, 0), p(f, r * 1.12), .05)
            sr = p(f + 30, r * .72)
            tasma(p(f, r), sr)
            tasma(sr, p(f + 60, r))
            if pierscien:
                tasma(p(f, r * .5), p(f + 60, r * .5))
        return self


def twarz(m, y, z, powieka, x=3, usta=True, usta_y=None):
    """oczy jak w całej grze, prawie czarne (ciemne futro), i szeroki uśmiech z arkusza zamiast pyszczka"""
    buzia(m, y, z, powieka, usta=None, x=x, polik=None)
    m.maluj("Oczy", ZRENICA, lambda *p: True)
    if usta:
        m.naklejka("Glowa", "przod", -1.5, usta_y or y - 1, z, USMIECH, {"k": ZRENICA}, .5)


def policzki(m, x0, x1, y0, y1, z, k="Glowa"):
    """wypukłe różowe policzki"""
    for a, b in ((x0, x1), (-x1, -x0)):
        kep(m, k, POLIK, a, b, y0, y1, z - .55, z, "t")


def kruk():
    """pękaty kruk w za dużym kapeluszu wiedźmy: przekrzywione rondo, zagięty czubek, złota klamra; skrzydła z ciemnych piór pod fioletowymi pokrywami"""
    m = Widmo(.117)
    m.kosc("Tulow", "", (0, .7, .05)).kosc("Glowa", "Tulow", (0, 1.1, 0)).kosc("UchoKapelusz", "Glowa", (0, 2.05, 0))
    pary(m, ("Skrz#", "Tulow", (.6, 1.05, -.25)), ("Noga#1", "Tulow", (.34, .42, -.05)))
    m.kosc("Ogon", "Tulow", (0, .6, .55))
    m.pudlo("Tulow", PIORO, -6, 6, 3, 9, -5, 4).pudlo("Tulow", PIORO, -5, 5, 2, 3, -4, 4)
    for x0, x1, t in ((-4, -2, 1.6), (-2, 0, 2.3), (0, 2, 1.6), (2, 4, 2.3)):
        kep(m, "Tulow", (PIORO_J, t), x0, x1, 5.2, 7.4, -5.6, -5, "t")
    m.pudlo("Glowa", PIORO, -7, 7, 8, 16, -7, 4).pudlo("Glowa", PIORO, -6, 6, 16, 17, -6, 3).pudlo("Glowa", PIORO, -8, 8, 9, 12, -6, 3)
    twarz(m, 14, -7, (PIORO, 4), usta=False)
    policzki(m, 4.4, 7.4, 9.8, 12, -7)
    # dziób: nasada, szeroki klin i haczyk w dół
    m.klocek("Glowa", POMA, -2.6, 2.6, 10, 12.7, -10.8, -7).klocek("Glowa", (POMA, 1.4), -1.6, 1.6, 12.7, 13.9, -9.4, -7).klocek("Glowa", (POMA, 2.8), -1.7, 1.7, 8.7, 10, -10.8, -8)
    # kapelusz
    k = "UchoKapelusz"
    m.pudlo(k, (FIOLET_W, 4), -6, 6, 16, 19, -6, 4)  # spód kapelusza: bez niego pod uniesionym rondem byłaby szpara
    m.pudlo(k, FIOLET_W, -10, 10, 19, 20, -6, 5).pudlo(k, FIOLET_W, -8, 8, 19, 20, -8, 7)
    m.pudlo(k, POMA, -5, 5, 20, 22, -5, 4)
    m.pudlo(k, FIOLET_W, -4, 4, 22, 24, -4, 3).pudlo(k, FIOLET_W, -4, 3, 24, 26, -3, 3)
    m.pudlo(k, FIOLET_W, -5, 1, 26, 29, -2, 2).pudlo(k, FIOLET_W, -8, -5, 27, 29, -2, 2).pudlo(k, FIOLET_W, -10, -7, 25, 28, -1, 1)
    for a, b, c, d in ((-3, 3, 22.4, 23.8), (-3, 3, 19, 20.4), (-3, -1.4, 20.4, 22.4), (1.4, 3, 20.4, 22.4)):
        m.klocek(k, ZOLTY, a, b, c, d, -6.2, -5)
    m.plat(k, "przod", -1.4, 1.4, 20.4, 22.4, -5.05, (FIOLET_W, 4))
    m.obroc(k, -5, 0, 10, (0, 19, -1)).przesun(k, 0, -.6, 0)
    # skrzydło: ciemne pióra w tył, na nich zaokrąglone pokrywy
    for i, (y, z0, z1) in enumerate(((7.2, 1, 8), (5.2, 0, 9.4), (3.2, -1, 8), (1.9, -1, 5.4))):
        m.klocek("SkrzL", (PIORO, 2.8 if i % 2 else 1.7), -7.6 - .2 * (i % 2), -6, y, y + 2, z0, z1)
    for i, (y, z0, z1) in enumerate(((7.8, -3.4, 3.4), (5.6, -4.6, 3), (3.6, -4, .4))):
        m.klocek("SkrzL", (FIOLET_W, 1.3 + .6 * i), -8.8 + .3 * i, -6, y, y + 2.2, z0, z1)
    m.klocek("NogaL1", POMA, -4, -2.4, 1, 3, -1.4, .4).klocek("NogaL1", POMA, -5.2, -1.2, 0, 1.3, -2.6, .6)
    for x in (-5.3, -3):
        m.klocek("NogaL1", (POMA, 1.6), x, x + 1.9, 0, 1.4, -5, -2.4)
    odbij(m, "SkrzL", "NogaL1")
    for n, s in (("SkrzL", -1), ("SkrzP", 1)):
        m.obroc(n, 14, s * 12, 0, (s * 6, 9, -3))
    for x, y, z in ((-3, 3, 9), (-1, 4, 11), (1, 3, 9)):
        m.klocek("Ogon", (PIORO, 1.8 if x == -1 else 2.8), x, x + 2, y, y + 2, 3.5, z)
    m.obroc("Ogon", -8, 0, 0, (0, 4, 4))
    return m


def pajak():
    """przytulny pająk: wielki pękaty odwłok z klocków, przed nim szeroka uśmiechnięta buzia, osiem grubych nóg w limonkowych skarpetach, na grzbiecie świecąca pajęczyna, na bokach białe"""
    m = Widmo(.117)
    m.kosc("Tulow", "", (0, .9, .2)).kosc("Glowa", "Tulow", (0, .95, -.45)).kosc("OczySiec", "Tulow", neon=True)
    pary(m, ("Noga#1", "Tulow", (.6, .75, -.55)), ("Noga#2", "Tulow", (.75, .75, -.1)), ("Noga#3", "Tulow", (.75, .75, .4)), ("Noga#T2", "Tulow", (.65, .75, .85)))
    for x, y0, y1, z0, z1, x2 in ((8, 3, 6, -3, 9, 6), (10, 6, 12, -3, 11, 8), (9, 12, 15, -3, 10, 7), (7, 15, 18, -1, 8, 5), (4, 18, 20, 1, 6, 2)):
        m.pudlo("Tulow", (PAJ, 2.7), -x, x, y0, y1, z0 + 2, z1 - 2).pudlo("Tulow", (PAJ, 2.7), -x2, x2, y0, y1, z0, z1)
    # wystające klocki w szachownicę, jaśniejsze
    J = (PAJ, 1.5)
    for r, (x, y, n) in enumerate(((10, 6.2, 3),)):  # wyżej jest miejsce na pajęczynę
        for i in range(n):
            z = -.6 + i * 3.3
            kep2(m, "Tulow", J, x - .5, x + .7, y, y + 2.7, z, z + 2.7, "l")
    for z, y, xs in ((11, 6.4, (-6, -1.4, 3.2)), (11, 9.2, (-3.8, .9)), (10, 12.1, (-5.8, -1.4, 3))):
        for x in xs:
            kep(m, "Tulow", J, x, x + 2.8, y, y + 2.7, z - .5, z + .7, "f")
    for x, y, z in ((7, 15, 2.4), (4.6, 15, 6), (4.6, 18, 2)):
        kep2(m, "Tulow", J, x - 1.6, x + 1.2, y - .8, y + 1.2, z, z + 2.8, "d")
    kep2(m, "Tulow", J, 5, 7.8, 13, 15.8, -3.8, -1, "d").kloc("Tulow", J, (0, 19.8, 3.6), (3.4, 1.6, 3), bez="d")
    # głowa
    m.pudlo("Glowa", PAJ_J, -7, 7, 4, 12, -9, -3).pudlo("Glowa", PAJ_J, -5, 5, 12, 13, -8, -3).pudlo("Glowa", PAJ_J, -8, 8, 7, 10, -8, -3).pudlo("Glowa", PAJ_J, -5, 5, 3, 4, -8, -3)
    twarz(m, 9, -9, (PAJ_J, 4), usta_y=7.2)
    policzki(m, 4.2, 7.2, 5, 7, -9)
    # pajęczyny leżą na zboczach kopuły
    m.siec("OczySiec", SW_LIMA, (0, 16.4, -2.9), (1, 0, 0), (0, .8, .6), 4.6, .62, w_dol=.8)
    for s in (-1, 1):
        m.siec("Tulow", NITKA, (s * 10.3, 12, 4), (0, 0, 1), (s * -.32, .947, 0), 4, .7, faza=90, w_dol=.6)
    # nogi: udo, kolano i skarpeta w pasy; stoją wachlarzem
    NOGI = (("1", -4, -42, 5.2, 0, 1.4), ("2", -2, -16, 7, 1, .2), ("3", 3, 12, 7.8, 1, 0), ("T2", 6.4, 44, 6, 0, 1.4))  # znak, miejsce wzdłuż ciała, zwrot, wysokość kolana, od której barwy pasy, o ile bliżej ciała
    for q, z, kat, h, w, do in NOGI:
        n = "NogaL" + q
        m.klocek(n, PAJ_J, -10, -6, h - 1.4, h + .9, -1.3, 1.3).klocek(n, (PAJ_J, 1.4), -12.4, -9.4, h - .9, h + 1.7, -1.5, 1.5)
        for i in range(4):
            kep(m, n, LIMA if (i + w) % 2 else SKARPETA, -12.6 - .2 * (i < 2), -9.6 - .2 * (i < 2), (h - .9) * i / 4, (h - .9) * (i + 1) / 4, -1.6, 1.6, ("g" if i < 3 else "") + ("d" if i else ""))
    odbij(m, *("NogaL" + q[0] for q in NOGI))
    for q, z, kat, h, w, do in NOGI:
        for a, s in (("L", 1), ("P", -1)):
            m.przesun("Noga" + a + q, s * do, 0, z).obroc("Noga" + a + q, 0, s * kat, 0, (-s * 5, 0, z))
    return m


def mumia():
    """krokodyl-mumia: wielki pysk z dwoma kłami, świecące limonkowe błyski w oczach, krzywo owinięte bandaże z węzłem i luźnym końcem"""
    m = Widmo(.12)
    m.kosc("Tulow", "", (0, .75, .1)).kosc("Glowa", "Tulow", (0, 1.25, 0))
    pary(m, ("Reka#", "Tulow", (.62, 1.0, -.15)), ("Noga#1", "Tulow", (.38, .42, -.05)))
    m.kosc("Ogon", "Tulow", (0, .6, .5)).kosc("OgonBandaz", "Tulow", (-.7, .7, .1)).kosc("OgonWezel", "Glowa", (-.95, 2.1, .45))
    B1, B2 = (BANDAZ, .8), (BANDAZ, 1.7)
    # tułów: zieleń w szparach między krzywymi zwojami
    m.pudlo("Tulow", KROK_C, -5, 5, 2, 11, -4, 4)
    for y, kat, b, w in ((3.6, 3, B2, 0), (5.7, -7, B1, .3), (8, 6, B2, .1)):
        m.kloc("Tulow", b, (0, y, 0), (11 + w, 2, 9 + w), 0, 0, kat)
    m.kloc("Tulow", B1, (0, 10, -.1), (13, 2.6, 10.6), 0, 0, -9).kloc("Tulow", B2, (0, 7.6, 4), (12, 2, 1.4), 0, 0, 24, bez="f")
    # głowa
    m.pudlo("Glowa", KROK, -7, 7, 11, 21, -5, 5).pudlo("Glowa", KROK, -6, 6, 21, 22, -4, 4)
    m.pudlo("Glowa", (KROK, 1.7), -5, 5, 12, 16, -12, -5).klocek("Glowa", (KROK, 1.5), -4.6, 4.6, 16, 16.6, -11.4, -5)
    m.klocek("Glowa", KROK_C, -4.6, 4.6, 10.2, 12, -11.2, -4)
    for u in (-3.4, 2):
        m.naklejka("Glowa", "przod", u, 15.2, -12, ["k"], {"k": ZRENICA}, 1.4)
    for s in (-1, 1):
        m.klocek("Glowa", KIEL, *sorted((s * 2, s * 4.4)), 10.4, 12.2, -12.5, -10.6).klocek("Glowa", (KIEL, 2.8), *sorted((s * 2.5, s * 3.9)), 9.3, 10.4, -12.3, -10.8)
    for sc, g in (("lewo", -5), ("prawo", 5)):  # kącik uśmiechu na boku pyska
        m.wzorek("Glowa", sc, -8.4 if g < 0 else 5.4, 14, g, ["..k", ".kk", "kk."] if g < 0 else ["k..", "kk.", ".kk"], {"k": (KROK, 5)}, 1)
    twarz(m, 18, -5, (KROK, 4), usta=False)
    m.neon.add("Oczy")
    m.nakl["Oczy"] = []
    for u in (-4.75, 3.25):
        m.naklejka("Oczy", "przod", u, 18.75, -5, ["b"], {"b": SW_LIMA}, 1.1)
    policzki(m, 5, 7.2, 13.6, 15.6, -5)
    # bandaże na głowie: opaska na czole, pas za policzkami, węzeł i końce
    m.kloc("Glowa", B1, (0, 20.6, 0), (15.4, 2.6, 11.4), 0, 0, -4).kloc("Glowa", B2, (0, 16, 1.6), (15, 11, 2.6), -6, 0, 0)
    m.kloc("Glowa", B2, (-1, 22.4, 1), (4, 1.6, 9.4), 0, 24, 0)
    m.pudlo("Glowa", B1, 0, 4, 22, 25, -4, 0).klocek("Glowa", B2, -5.4, -2, 22, 24, -.4, 3)
    m.kloc("OgonWezel", B1, (-8, 17.4, 3.4), (2.6, 2.8, 3), 0, 0, 12).kloc("OgonWezel", B2, (-8.7, 14.6, 5.4), (.9, 4.6, 2.4), -24, 0, -6).kloc("OgonWezel", B1, (-8.5, 16, 7), (.9, 2.2, 4.6), 20, 0, 0)
    # grzebień z tyłu głowy i na ogonie
    for y, x in ((19, 0), (15.6, 0), (12.4, 0)):
        kep(m, "Glowa", KROK_C, x - 1.7, x + 1.7, y - 1.5, y + 1.6, 5, 6.7, "f")
        kep(m, "Glowa", (KROK_C, 1.4), x - .9, x + .9, y - .8, y + 1.6, 6.7, 8.3, "f")
        kep2(m, "Glowa", (KROK_C, 2.8), 3, 5.2, y - 2.4, y - .2, 5, 6.5, "f")
    # łapy
    m.kloc("RekaL", B1, (-7, 8, -2), (3.8, 3.6, 4.6), -20, 0, 8)
    m.kloc("RekaL", B2, (-7.2, 6, -3.4), (3.4, 1.8, 4.2), -20, 0, -6)
    m.klocek("NogaL1", B2, -5.2, -1.2, 1.8, 3.6, -4.6, 2).klocek("NogaL1", (KROK, 2.4), -5.4, -1, 0, 1.9, -4.6, 1.6)
    for x in (-5.6, -3.1):
        m.klocek("NogaL1", KROK, x, x + 2.3, 0, 2.1, -6.6, -4.4)
        m.klocek("RekaL", KROK, x - 3.2, x - 1.1, 3.2, 5.6, -6.6, -3)
    odbij(m, "RekaL", "NogaL1")
    # ogon: gruby, potem w górę
    m.pudlo("Ogon", KROK, -3, 3, 2, 7, 4, 8).pudlo("Ogon", KROK, -2, 2, 2, 6, 8, 11).pudlo("Ogon", KROK, -2, 2, 3, 8, 11, 13).pudlo("Ogon", KROK, -1, 1, 7, 11, 12, 14)
    m.kloc("Ogon", B1, (0, 4.6, 7), (7, 6.2, 2.4), 14, 0, 0).kloc("Ogon", B2, (0, 5.8, 12), (4.8, 2.2, 2.9), 0, 0, 12)
    for y, z in ((7, 5), (6, 9), (8, 11)):
        kep(m, "Ogon", KROK_C, -.9, .9, y - .2, y + 1.5, z, z + 1.8, "d")
    for k in ("Ogon",):
        m.obroc(k, 0, -24, 0, (0, 4, 4))
    # luźny koniec bandaża przy biodrze
    m.kloc("OgonBandaz", B1, (-6.9, 4.9, 1.2), (1.1, 4.2, 3), 0, 14, -24).kloc("OgonBandaz", B2, (-8.3, 2.1, .9), (1.1, 3.4, 3), 0, 14, -14)
    return m


def goryl():
    """siłacz w hełmie z dyni: wycięta buzia świeci, z góry gruby ogonek z liśćmi, przez barki pnącza zwinięte w ślimaka, wielkie dłonie oparte o ziemię"""
    m = Widmo(.118)
    m.kosc("Tulow", "", (0, .9, .1)).kosc("Glowa", "Tulow", (0, 1.4, -.2))
    pary(m, ("Reka#", "Tulow", (.85, 1.25, -.2)), ("Noga#1", "Tulow", (.6, .5, .4)))
    m.kosc("OczyDynia", "Glowa", neon=True)
    # tułów i klatka
    m.pudlo("Tulow", SIERSC, -7, 7, 3, 12, -3, 6).pudlo("Tulow", SIERSC, -5, 5, 2, 12, -4, 7)
    for s in (-1, 1):
        kep(m, "Tulow", (SKORA_G, 1.8), *sorted((s * .15, s * 3.9)), 7, 11, -5.2, -4, "t")
    kep(m, "Tulow", (SKORA_G, 2.4), -3.2, 3.2, 4.4, 7, -4.9, -4, "t").klocek("Tulow", (SKORA_G, 2.8), -2, 2, 3, 4.4, -4.7, -4)
    # głowa
    m.pudlo("Glowa", SIERSC, -7, 7, 11, 21, -7, 3).pudlo("Glowa", SIERSC, -6, 6, 10, 11, -6, 2)
    m.pudlo("Glowa", SKORA_G, -6, 6, 13, 18, -8, -7).pudlo("Glowa", SKORA_G, -5, -1, 18, 19, -8, -7).pudlo("Glowa", SKORA_G, 1, 5, 18, 19, -8, -7)
    twarz(m, 17, -8, (SKORA_G, 4), usta=False)
    m.klocek("Glowa", (SKORA_G, 1.5), -4, 4, 10.4, 14, -10.4, -7).klocek("Glowa", (SKORA_G, 1.5), -2, 2, 14, 15.2, -9.6, -8)
    m.klocek("Glowa", ZRENICA, -1.3, 1.3, 13.6, 14.6, -10.6, -9.4)
    m.naklejka("Glowa", "przod", -2.25, 13, -10.4, ["k...k...k", "kk.kkk.kk", ".kkk.kkk."], {"k": ZRENICA}, .5)
    policzki(m, 4.4, 7.4, 13, 15, -8)
    # dynia: buzia wycięta w głąb, boki schodzą na uszy zębami
    D1, D2, D3 = (DYNIA, 1.2), (DYNIA, 2), (DYNIA, 2.9)
    m.pudlo("Glowa", D2, -9, 9, 20, 25, -8, 5).pudlo("Glowa", D2, -8, 8, 25, 27, -7, 4).pudlo("Glowa", D2, -6, 6, 27, 28, -5, 3)
    for i, (x0, x1) in enumerate(((2, 7), (3, 7), (4, 6))):  # oczy: trójkąty ze schodków
        for a, b in ((x0, x1), (-x1, -x0)):
            m.usun("Glowa", a, b, 22 + i, 23 + i, -8, -7)
            for x in range(a, b):
                m.pola["Glowa"][x, 22 + i, -7] = WYCIETE
    m.obraz("Glowa", "przod", -1, 22, ["kk"], {"k": WYCIETE})
    kep(m, "Glowa", D1, -1.6, 1.6, 24, 28.6, -8.8, 3, "d")  # wypukłe żebra
    kep2(m, "Glowa", D1, 7, 9.6, 19.4, 24.6, -8.7, -4, "l")
    kep2(m, "Glowa", D1, 4.6, 7, 25, 27.8, -7.8, 3, "dl")
    for s in (-1, 1):
        a, b = sorted((s * 7, s * 9))
        m.pudlo("Glowa", D2, a, b, 16, 20, -7, 5).pudlo("Glowa", D3, a, b, 14, 16, -6, -3).pudlo("Glowa", D3, a, b, 13, 16, 0, 4)
        kep(m, "Glowa", D1, *sorted((s * 9, s * 10)), 17, 24, -3, 2, "p" if s < 0 else "l")
    m.pudlo("Glowa", D2, -7, 7, 14, 25, 3, 5).pudlo("Glowa", D1, -4, 4, 13, 26, 5, 6).pudlo("Glowa", D3, -7, -4, 12, 14, 3, 5).pudlo("Glowa", D3, 4, 7, 12, 14, 3, 5)
    # światło w dyni: zęby, żar w oczach, z tyłu wycięta łapka
    k = "OczyDynia"
    kep(m, k, SW_ZOLTY, -4.2, 4.2, 19.9, 21, -8.7, -7.4, "t")
    for a, b in ((-3.6, -1.2), (1.2, 3.6)):
        kep(m, k, SW_ZOLTY, a, b, 18.7, 19.9, -8.7, -7.6, "tg")
    for a, b in ((-6, -3), (3, 6)):
        m.plat(k, "przod", a, b, 22, 22.7, -7, SW_POMA)
    for x0, x1, y0, y1 in ((-1.8, 1.8, 17, 18.6), (-1.2, 1.2, 18.6, 19.4), (-2.8, -1.7, 19.2, 20.6), (-1.2, -.2, 20.2, 21.8), (.2, 1.2, 20.2, 21.8), (1.7, 2.8, 19.2, 20.6)):
        m.plat(k, "tyl", x0, x1, y0, y1, 6, SW_ZOLTY)
    # ogonek i liście
    m.pudlo("Glowa", LODYGA, -2, 2, 28, 30, -3, 1).pudlo("Glowa", LODYGA, -4, 0, 30, 32, -2, 1).pudlo("Glowa", LODYGA, -6, -3, 31, 33, -2, 1)
    m.listek("Glowa", (-7, 26, -6), -36, 1.00, (PNACZE, 1.4)).listek("Glowa", (-7, 25.8, -6.2), 66, 0.87, (PNACZE, 2.2)).listek("Glowa", (-8.6, 24.8, -9.2), 160, 1.00, (PNACZE, 1.4))
    # ręce: bark, przedramię, dłoń z trzema palcami
    m.pudlo("RekaL", SIERSC, -12, -6, 5, 12, -7, 1).pudlo("RekaL", SIERSC, -11, -6, 12, 13, -6, 0).pudlo("RekaL", (SIERSC, 1.5), -12, -5, 3, 6, -8, 0)
    m.klocek("RekaL", (SKORA_G, 2.4), -11.8, -5.2, 0, 3, -8, -1)
    for x in (-12, -9.6, -7.2):
        m.klocek("RekaL", (SKORA_G, 1.6), x, x + 2.1, 0, 3.4, -10, -7.4)
    # pnącze: od piersi po barku w ślimaka, nad barkiem do tyłu; liście jaśniejsze od łodygi
    LO, LI = (PNACZE, 3.1), (PNACZE, 1.2)
    m.linia("RekaL", LO, [(-5.6, 13, -7.6), (-6.6, 9.8, -8), (-8.6, 7.8, -8), (-11, 8, -8), (-12.6, 10, -8), (-12.2, 12.4, -8), (-10.2, 13.2, -8), (-8.8, 12, -8), (-9.4, 10.4, -8)], 1.2)
    m.linia("RekaL", LO, [(-12.2, 12.2, -8), (-12.2, 13.6, -4), (-9.4, 13.8, 0), (-6, 12.8, 2)], 1.2)
    m.listek("RekaL", (-12.4, 12.2, -8.8), 28, 1.09, LI).listek("RekaL", (-6.4, 9.8, -8.8), 190, 1.00, LI).listek("RekaL", (-12.6, 13.6, -3.4), 60, 0.87, LI)
    m.linia("Tulow", LO, [(-6.4, 12.4, 3), (-5.6, 11.6, 7.4), (-2, 9.4, 7.7), (2, 9.6, 7.7), (5.6, 11.6, 7.4), (6.4, 12.4, 3)], 1.2)
    m.listek("Tulow", (-2, 9.6, 8.4), 200, 0.91, LI).listek("Tulow", (2.6, 9.8, 8.4), 150, 0.91, LI)
    m.pudlo("NogaL1", SIERSC, -9, -4, 1, 5, 2, 8).klocek("NogaL1", SKORA_G, -9.6, -4.4, 0, 1.8, 1, 7.6)
    odbij(m, "RekaL", "NogaL1")
    return m.skaluj(.96)


SKRZYDLO = ("...vvvvvv..", ".vvvvvvvvvv", "vvvvvvvvvvv", "vttttttttvv", "ttttttttttv", "ttttttttttv", "tttttttttt.", "ttttttttt..", "bbbbbbbbb..", "bbbbbbbb...", "bbbbbbbb...", "vvvvvvv....", "vvvvvv.....", "vvvv.......")


def duszek(m, k, x, y, przod, tyl):
    """świecący duszek 4 × 5 kostek na obu stronach skrzydła; x: środek, y: czubek głowy, przod i tyl: ścianki (None: bez tej strony)"""
    for sc, g, z in (("przod", przod, -1), ("tyl", tyl, 1)):
        if g is None:
            continue
        for x0, x1, y0, y1 in ((-1.3, 1.3, 4.2, 5), (-2, 2, .9, 4.2), (-2, -1.2, 0, .9), (-.4, .4, 0, .9), (1.2, 2, 0, .9)):
            m.plat(k, sc, z * x + x0, z * x + x1, y - 5 + y0, y - 5 + y1, g, SW_LIMA)
        for x0 in (-1.3, .4):
            m.plat(k, sc, z * x + x0, z * x + x0 + .9, y - 2.7, y - 1.3, g + .06 * z, "1C6458")
    return m


def manta():
    """płaszczka-widmo: szybuje na rozłożonych skrzydłach, w których mieszkają cztery świecące duszki, piąty siedzi na grzbiecie; pod nią zakręcony ogon i dwie latarnie na łańcuchach"""
    m = Widmo(.11)
    m.kosc("Tulow", "", (0, 1.95, .3)).kosc("Glowa", "Tulow", (0, 2.0, 0))
    pary(m, ("Ucho#", "Glowa", (.45, 2.8, -.2)), ("Skrz#", "Tulow", (.62, 2.1, .3)))
    m.kosc("Ogon", "Tulow", (0, 1.45, .2)).kosc("UchoLampa1", "Tulow", (-.35, 1.15, .2)).kosc("UchoLampa2", "Tulow", (-.95, 1.25, .2))
    m.kosc("OczySwiatlo1", "UchoLampa1", neon=True).kosc("OczySwiatlo2", "UchoLampa2", neon=True).kosc("OczySkrzela", "Tulow", neon=True)
    # głowa: miętowa buzia pod lawendowym kapturem, na nim dwa rożki
    m.pudlo("Glowa", MIETOWY, -7, 7, 16, 22, -7, 1).pudlo("Glowa", MIETOWY, -6, 6, 15, 16, -6, 1)
    m.pudlo("Glowa", LAWENDA, -7, 7, 22, 24, -7, 2).pudlo("Glowa", LAWENDA, -6, 6, 24, 25, -6, 2).pudlo("Glowa", LAWENDA, -8, 8, 20, 23, -5, 2).pudlo("Glowa", LAWENDA, -7, 7, 16, 22, 1, 3)
    m.obraz("Glowa", "przod", -7, 21, ["vvv........vvv", "vv..........vv"], {"v": LAWENDA})
    twarz(m, 20, -7, (MIETOWY, 4), usta_y=18.6)
    policzki(m, 4.2, 7.2, 16.2, 18.2, -7)
    m.pudlo("UchoL", LAWENDA, -6, -2, 24, 27, -5, -1).pudlo("UchoL", LAWENDA, -6, -3, 27, 28, -5, -2)
    odbij(m, "UchoL")
    # grzbiet i brzuch; płachta pod buzią łączy skrzydła
    m.pudlo("Tulow", LAWENDA, -6, 6, 15, 22, 2, 8).pudlo("Tulow", LAWENDA, -5, 5, 16, 23, 2, 7).pudlo("Tulow", LAWENDA, -4, 4, 16, 21, 8, 11)
    m.pudlo("Tulow", MORSKI, -6, 6, 13, 16, -1, 7).pudlo("Tulow", GLEBIA, -6, 6, 11, 13, -2, 2).pudlo("Tulow", LAWENDA, -5, 5, 9, 11, -2, 1)
    for s in (-1, 1):
        for i in range(3):
            m.klocek("OczySkrzela", SW_LIMA, *sorted((s * 4.4, s * 5.6)), 21.6, 22.4, 3 + 1.7 * i, 3.9 + 1.7 * i).klocek("OczySkrzela", SW_LIMA, *sorted((s * 5.4, s * 6.4)), 19.6, 22, 3 + 1.7 * i, 3.9 + 1.7 * i)
    # skrzydła: obraz stoi przodem i odchyla się do tyłu, więc duszki widać z przodu i z góry
    KL = {"v": LAWENDA, "t": MORSKI, "b": GLEBIA}
    DUCH = (("OczyDuch#1", 7, 20.4), ("OczyDuch#2", 3.2, 15.2))
    for q, s in (("L", -1), ("P", 1)):
        k = "Skrz" + q
        for r, w in enumerate(SKRZYDLO):
            for c, zn in enumerate(w):
                if zn != ".":
                    x = 5 + c if s > 0 else -6 - c
                    m.pudlo(k, KL[zn], x, x + 1, 23 - r - 1, 23 - r, 2 if r < 3 else 3, 6 if r < 3 else 5)
        for o, a, y in [(k, 0, 0)] + [(n.replace("#", q), a, y) for n, a, y in DUCH]:
            if o != k:
                m.kosc(o, k, neon=True)
                duszek(m, o, s * (5 + a), y, 3, 5)
            m.obroc(o, 24, s * 10, 0, (s * 5, 18, 4))
    m.kosc("OczyDuch0", "Tulow", neon=True)
    duszek(m, "OczyDuch0", 0, 20.4, None, 11)
    # ogon: spod buzi w dół, w bok i haczyk
    for x0, x1, y0, y1, z0, z1, b in ((-2, 2, 10, 15, -3, 0, MIETOWY), (-1, 3, 8, 10, -3, 0, MIETOWY), (1, 5, 6, 8, -3, 0, MIETOWY), (3, 6, 3, 7, -3, 0, LAWENDA), (2, 5, 1, 4, -2, 0, LAWENDA), (0, 3, 1, 2, -2, 0, LAWENDA)):
        m.pudlo("Ogon", b, x0, x1, y0, y1, z0, z1)
    # latarnie
    for n, x, y in (("1", -3.4, 7.4), ("2", -9, 9)):
        k, o = "UchoLampa" + n, "OczySwiatlo" + n
        for i in range(3):
            m.klocek(k, (ZELIWO, 1 + i % 2), x - .5, x + .5, y + 1.2 * i, y + 1.2 * i + .9, .5, 1.5)
        m.klocek(k, ZELIWO, x - 1, x + 1, y - .8, y, 0, 2).klocek(k, (ZELIWO, 1.5), x - 2, x + 2, y - 1.8, y - .8, -1, 3)
        m.klocek(o, SW_LIMA, x - 1.4, x + 1.4, y - 5, y - 1.8, -.4, 2.4)
        for sc, g in (("przod", -.4), ("tyl", 2.4)):
            m.plat(o, sc, (-x if g < 0 else x) - .6, (-x if g < 0 else x) + .6, y - 4.6, y - 2.6, g, SW_LIMA_J)
        m.klocek(k, ZELIWO, x - 1.8, x + 1.8, y - 5.9, y - 5, -.8, 2.8)
        for a in (-1, 1):
            for c in (-1, 1):
                kep(m, k, (ZELIWO, 1.5), x + a * 1.4 - .3, x + a * 1.4 + .3, y - 5, y - 1.8, 1 + c * 1.4 - .3, 1 + c * 1.4 + .3, "gd")
    return m.srodkuj(-2)


def kapsula_widmo():
    """Fioletowa dynia: wycięte oczy nad pasem, pod nim zębata paszcza, z której kapie limonkowy śluz; między uszami pękaty ogonek"""
    KULA = zywa("d488ff bc5cf8 9c38e4 7c28bc 5c2090 3c1864")
    CIEMNY = zywa("5c3c80 48286c 341854 281244 1c0c34 140826")
    PAS = zywa("a48cc0 88709c 6c5488 564070 423058 302240")
    SLUZ = zywa("f0ff8c dcfc4c c0f024 98cc1c 6c9828 446830")

    def skora(x, y, z):  # barwy zmieniają się co dwie kostki, tak jak schodki kuli
        a, r = 2 * math.floor(abs(x) / 2) + 1, math.floor(y)
        if r in (12, 13, 6, 7) or r == 14 and zeby(x, z, (1, 1, 0)) or r in (4, 5) and zeby(x, z, (2, 0, 1, 0)) > 5 - r and (z > 0 or a > 4):  # nad pasem i pod nim: śluz z naciekami
            return SLUZ
        if z < -4 and 14 <= r < 18 and 2 < a < (8, 8, 6, 6)[r - 14]:  # oczy
            return CIEMNY
        if z < -2 and 2 <= r < 6 and a < (4, 6, 8, 8)[r - 2]:  # paszcza
            return CIEMNY
        return KULA

    def ozdoby(m):
        m.pudlo("Uszy", PAS, -2, 2, 19, 23, -2, 2).pudlo("Uszy", PAS, -4, 1, 23, 26, -2, 2)
    m = wspolne(skora, PAS, PAS, KULA, CIEMNY, ozdoby)
    return m


PROMIEN = {"kruk": 1.25}  # czubek kapelusza sięga w ruchu dalej niż 1,45 wyliczonego promienia, więc koło w zagrodzie jest odrobinę większe
WSZYSTKIE = {"kapsula_widmo": kapsula_widmo, "kruk": kruk, "pajak": pajak, "mumia": mumia, "goryl": goryl, "manta": manta}
if __name__ == "__main__":
    for n_ in sys.argv[1:] or WSZYSTKIE:
        m_ = WSZYSTKIE[n_]()
        print(n_, zapisz(m_, n_) if n_ == "kapsula_widmo" else m_.zwierzak(n_, r=PROMIEN.get(n_)), "trójkątów", "od %.2f promień %.2f wys %.2f" % (m_.rozmiar()[0], m_.rozmiar()[2] * .8, m_.rozmiar()[1]), "części", sum(1 for k, _, _ in m_.kosci if m_.czworokaty(k)))
