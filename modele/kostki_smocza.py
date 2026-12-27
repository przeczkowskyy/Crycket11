# -*- coding: utf-8 -*-
"""Zwierzaki i kapsuła krainy DRAGON SHRINE z małych kostek (styl MIX): karp, zuraw, malpa, zolw, ryu, kapsula_smocza.
Wzory: dolny rząd arkusza mix26_zwierzaki i ostatnie pole mix27_rzeczy. Układ i zasady jak w kostki_krol.py, kostki_olimp.py i kostki_kapsuly.py.

python -B modele/kostki_smocza.py [id …] [--ile]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau; --ile: trójkąty każdej kości
Podgląd: narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:ryu zwierzak:zolw:ruby kapsula:smocza:0.6

ZNAK KRAINY: czerwień, złoto i kwiat wiśni (kwiat()): na skrzydłach żurawia, w grzywie smoka; łapka na medalu karpia, na bębnie małpy.
RUCH daje nazwa kości (wspolne/Zwierzaki/init.luau): cztery pierwsze litery Noga, Reka, Ucho, Ogon, Skrz; Oczy… stoi sztywno na rodzicu.
karp: NogaL1 … NogaP2 płetwy, na których stoi; Ogon1, Ogon2 dwa płaty ogona; OgonPletwa grzbiet. zolw: Ucho…: latarnie bujają się na daszku.
ryu: Ogon1 → Ogon2: koniec ciała, drugi odcinek wisi na poprzednim, więc ogon się wije; UchoWasL, UchoWasP: wąsy. Styl „lot”: płynie nad ziemią. zuraw też „lot”.
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kostki_candy import *  # noqa: E402,F403
from kostki_candy import pary, zywa  # noqa: E402
from kostki_kapsuly import kula, plaskie, wspolne, zapisz  # noqa: E402
from kostki_krol import odbij  # noqa: E402
from kostki_laka import para  # noqa: E402
from kostki_olimp import Olimp  # noqa: E402
from kostki_zwierzaki import BLYSK, LINIA, OKO, buzia  # noqa: E402
from woksele import ton  # noqa: E402

ZL = zywa("fff0a0 ffdc60 fcc030 e09820 ac6c20 7c4c28")
BIALY = zywa("ffffff fffcf8 fcf2ea e8d8d4 c0acb8 948498")
CZERW = zywa("ff8478 f4544c dc3038 b42038 841c38 581830")
POM = zywa("ffc468 ffa43c fc8420 e06418 ac4820 743420")
SZNUR = zywa("ff7c74 ec4848 cc2834 a01c30 741830 4c1428")
PAPIER = zywa("ffffff fffdfa fcf6f2 ecdfe2 ccb8c8 9c8ca4")
KARMIN = zywa("ff7c84 f04c60 d42c48 ac2040 801c3c 541830")
BRZOSKWINIA = "FFC070"
FUTRO = zywa("a88468 8c6850 70503e 5a3e34 44302c 302224")
FUTRO_J = zywa("c49c78 a8805e 8a664a 6e503e 543c34 3c2c2c")
JASNE_D = zywa("ffe4b0 fcd08c f0b86c cc9450 986844 684838")
SKORA_M = zywa("fff0d8 ffe2c0 fcd2a8 e4b08c b88870 88645c")
DREWNO_B = zywa("a07850 86603e 6e4c34 583c2c 443028 322422")
NEFRYT = zywa("ccffc8 acf4b0 8ce098 68c080 4c986c 386c58")
SKORUPA = zywa("60cc80 40b068 2c9254 227646 1c5a3c 164032")
KOSC = zywa("fffaec fff2dc fce4c4 e4c8a4 bc9c84 887068")
CZERN_L = zywa("6c6880 504c64 3a384c 2c2a3c 201e2e 161420")
WNETRZE = zywa("6c3450 542840 401e34 30182a 241222 1a0e1a")
SMOK = zywa("7ce4a0 4cc880 30aa66 248a54 1c6a48 174a3c")
ROZ_S = zywa("ffdcee ffc4e2 ffa4d2 f080b8 c86098 8c4474")
ROZ_C = zywa("ffa4d0 fc7cb8 ec5ca0 c84488 983470 682858")
RUMIEN = "FFA2BA"
# co świeci, ma gotowe barwy zamiast ramp
SW_1, SW_2, SW_3 = "FFF0A0", "FFD040", "FFB020"
LATARNIA = "FFE9A8"


def _norm(a):
    d = math.sqrt(sum(q * q for q in a)) or 1
    return tuple(q / d for q in a)


def _iks(a, b):
    return a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]


def _dot(a, b):
    return sum(p * q for p, q in zip(a, b))


def _plus(a, *wek):
    """a + suma (wektor, ile)"""
    return tuple(a[i] + sum(w[i] * k for w, k in wek) for i in range(3))


def _lista(b):  # lista barw na kolejne ścianki, a nie jedna rampa
    return isinstance(b, list) and not isinstance(b[0][0], (int, float))


def krzywa(pkt, ile):
    """gładka krzywa przez punkty (Catmull-Rom) → ile + 1 punktów w równych odstępach"""
    p, gesto = [_plus(pkt[0], (pkt[0], 1), (pkt[1], -1))] + list(pkt) + [_plus(pkt[-1], (pkt[-1], 1), (pkt[-2], -1))], []
    for i in range(1, len(p) - 2):
        for j in range(24):
            t = j / 24
            gesto.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for a, b, c, d in zip(*p[i - 1:i + 3])))
    gesto.append(tuple(pkt[-1]))
    dl = [0]
    for a, b in zip(gesto, gesto[1:]):
        dl.append(dl[-1] + math.dist(a, b))
    w, j = [], 0
    for i in range(ile + 1):
        s = dl[-1] * i / ile
        while j < len(dl) - 2 and dl[j + 1] < s:
            j += 1
        q = (s - dl[j]) / ((dl[j + 1] - dl[j]) or 1)
        w.append(tuple(a + (b - a) * q for a, b in zip(gesto[j], gesto[j + 1])))
    return w


class Smocza(Olimp):
    def sc(self, k, rogi, barwa, srodek=None, n=None, d=None):
        """ścianka z 3 albo 4 rogów; na zewnątrz patrzy tam, gdzie dalej od środka bryły (albo w stronę n); ton z kierunku światła, d: dodatkowe tony"""
        if len(rogi) == 3:  # trójkąt: połowa boku jako czwarty róg
            rogi = [rogi[0], rogi[1], tuple((a + b) / 2 for a, b in zip(rogi[1], rogi[2])), rogi[2]]
        s = tuple(sum(q[i] for q in rogi) / 4 for i in range(3))
        w = _norm(_iks(_plus(rogi[2], (rogi[0], -1)), _plus(rogi[3], (rogi[1], -1))))
        ku = n or _plus(s, (srodek, -1))
        if _dot(w, ku) < 0:
            rogi, w = rogi[::-1], tuple(-q for q in w)
        t = -1 * w[1] if w[1] > 0 else -.9 * w[1]
        self.nakl.setdefault(k, []).append((list(rogi), w, ton(barwa, (0 if k in self.neon else t + .3 * abs(w[0])) + (d or 0))))
        return self

    def bryla_w(self, k, barwa, dol, gora, bez=()):
        """bryła między dwoma wielokątami o tej samej liczbie rogów (dol i gora: listy punktów); bez: numery ścianek bocznych, „d” i „g”, których nie widać; barwa: jedna albo lista na ścianki boczne"""
        n = len(dol)
        s = tuple(sum(q[i] for q in dol + gora) / (2 * n) for i in range(3))
        for i in range(n):
            if i not in bez:
                j = (i + 1) % n
                b = barwa[i % len(barwa)] if _lista(barwa) else barwa
                r = [dol[i], dol[j], gora[j], gora[i]]
                r = [q for m_, q in enumerate(r) if all(math.dist(q, p) > .01 for p in r[:m_])]
                if len(r) > 2:
                    self.sc(k, r, b, s)
        for zn, w in (("d", dol), ("g", gora)):
            if zn not in bez:
                b = barwa[0] if _lista(barwa) else barwa
                if n == 8:
                    for q in ((0, 1, 2, 3), (0, 3, 4, 7), (4, 5, 6, 7)):
                        self.sc(k, [w[i] for i in q], b, s)
                else:
                    self.sc(k, w, b, s)
        return self

    def skrzynka(self, k, barwa, s, osie, pol, bez=()):
        """prostopadłościan ustawiony dowolnie: s środek, osie: dwa wektory (bok, góra), pol: połowy boków, bez: numery ścianek z (−u, +u, −v, +v, −w, +w)"""
        u = _norm(osie[0])
        v = _norm(_plus(osie[1], (u, -_dot(osie[1], u))))
        w = _iks(u, v)
        o = (u, v, w)
        for nr in range(6):
            if nr in bez:
                continue
            i, z = nr // 2, 1 if nr % 2 else -1
            a, b = (i + 1) % 3, (i + 2) % 3
            self.sc(k, [_plus(s, (o[i], z * pol[i]), (o[a], p * pol[a]), (o[b], q * pol[b])) for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1))], barwa, n=tuple(z * e for e in o[i]))
        return self

    def rura(self, k, pkt, r, barwy, gora=(0, 1, 0), konce=(True, True), bez=(), skret=0):
        """sznur o kwadratowym przekroju po łamanej; skret: o ile górny brzeg spoiny wyprzedza dolny; r: połowa boku (jedna albo na każdy punkt), barwy na zmianę, bez: ścianki przekroju (0: gora, 1: bok, 2: dół, 3: drugi bok)"""
        if not isinstance(r, (list, tuple)):
            r = [r] * len(pkt)
        ob, N = [], gora
        for i, p in enumerate(pkt):
            T = _norm(_plus(pkt[min(i + 1, len(pkt) - 1)], (pkt[max(i - 1, 0)], -1)))
            N = _norm(_plus(N, (T, -_dot(N, T))))
            S = _iks(T, N)
            ob.append([_plus(p, (N, a * r[i]), (S, b * r[i]), (T, a * (skret[i] if isinstance(skret, (list, tuple)) else skret))) for a, b in ((1, -1), (1, 1), (-1, 1), (-1, -1))])
        for i in range(len(pkt) - 1):
            s = tuple((a + b) / 2 for a, b in zip(pkt[i], pkt[i + 1]))
            for j in range(4):
                if j not in bez:
                    self.sc(k, [ob[i][j], ob[i][(j + 1) % 4], ob[i + 1][(j + 1) % 4], ob[i + 1][j]], barwy[i % len(barwy)], s)
        if konce[0]:
            self.sc(k, ob[0], barwy[0], n=_plus(pkt[0], (pkt[1], -1)))
        if konce[1]:
            self.sc(k, ob[-1], barwy[(len(pkt) - 2) % len(barwy)], n=_plus(pkt[-1], (pkt[-2], -1)))
        return self

    def kwiat(self, k, s, n, r, barwa=ROZ_S, srodek=ZL, obrot=0, wznios=.1, tyl=True, gdzie_srodek=None):
        """kwiat wiśni: pięć płatków z wcięciem, każdy zgięty wzdłuż (dwie połowy), w środku złota kostka. s: miejsce, n: dokąd patrzy, wznios: o ile końce płatków unoszą się ku patrzącemu"""
        n = _norm(n)
        u = _norm(_iks((0, 1, 0) if abs(n[1]) < .9 else (0, 0, -1), n))
        v = _iks(n, u)
        for i in range(5):
            a = math.radians(obrot + 72 * i)
            e, f = _plus((0, 0, 0), (u, math.sin(a)), (v, math.cos(a))), _plus((0, 0, 0), (u, math.cos(a)), (v, -math.sin(a)))

            def p(x, y, h=0):
                return _plus(s, (f, x * r), (e, y * r), (n, (wznios * y * y + h) * r))
            for z in (-1, 1):
                rogi = [p(0, .08), p(z * .42, .6, .06), p(z * .34, .95, .06), p(0, .88)]
                jas = _dot(f, (0, 0, 0)) + z * (f[0] * .5 + f[1] * .8)  # połowa zwrócona do światła jaśniejsza
                self.sc(k, rogi, barwa, n=n, d=-.3 if jas > 0 else .15)
            if tyl:
                self.sc(k, [p(0, .06, -.02), p(-.42, .64, -.02), p(0, .94, -.02), p(.42, .64, -.02)], barwa, n=tuple(-q for q in n), d=.8)
        self.skrzynka(gdzie_srodek or k, srodek, _plus(s, (n, .16 * r)), (u, v), (.2 * r, .2 * r, .16 * r), bez=(4,))
        return self

    def kolec(self, k, s, wzdluz, w_gore, dl, h, gr, barwa, cof=.45):
        """płatek grzywy: klin na podstawie dl × gr, ku górze zwężony i odchylony do tyłu (cof w kierunku wzdluz)"""
        T = _norm(wzdluz)
        N = _norm(_plus(w_gore, (T, -_dot(w_gore, T))))
        S = _iks(T, N)
        d = [_plus(s, (T, a * dl / 2), (S, b * gr / 2)) for a, b in ((-1, -1), (-1, 1), (1, 1), (1, -1))]
        g = [_plus(s, (N, h), (T, dl * cof + a * dl * .2), (S, b * gr * .22)) for a, b in ((-1, -1), (-1, 1), (1, 1), (1, -1))]
        return self.bryla_w(k, barwa, d, g, bez=("d",))

    def walec(self, k, barwy, x0, x1, r0, r1, cy, cz, bez=()):
        """ośmiokątny klocek wzdłuż osi X, od promienia r0 (przy x0) do r1"""
        def kolo8(x, r):
            return [(x, cy + r * math.cos(math.radians(22.5 + 45 * i)), cz + r * math.sin(math.radians(22.5 + 45 * i))) for i in range(8)]
        return self.bryla_w(k, barwy, kolo8(x0, r0), kolo8(x1, r1), bez)


LAPKA = ("..k..k..", "..k..k..", "k......k", "k..kk..k", "..kkkk..", ".kkkkkk.", "..kkkk..")


def karp():
    """okrągły karp koi: czerwone i pomarańczowe łaty, na sznurze złoty medal z łapką, stoi na rozłożonych płetwach"""
    m = Smocza(.122)
    m.kosc("Tulow", "", (0, 1.1, .3)).kosc("Glowa", "Tulow", (0, 1.4, 0))
    pary(m, ("Noga#1", "Tulow", (.62, .85, -.3)), ("Noga#2", "Tulow", (.5, .85, .9)))
    m.kosc("OgonPletwa", "Glowa", (0, 2.2, .1)).kosc("OgonGrzbiet", "Tulow", (0, 1.9, .9)).kosc("Ogon1", "Tulow", (-.15, 1.3, 1.45)).kosc("Ogon2", "Tulow", (.15, 1.3, 1.45))

    def luska(x, y, z):  # duże łaty w schodkach
        a, b, c = (2 * math.floor(q / 2) + 1 for q in (x, y, z))
        if y > 16 and z > -7.5 and abs(x + .5) < 5:
            return POM if z < -4 or a < -3 else CZERW
        if x > 0:  # lewy bok patrzącego
            return CZERW if b >= 10 + 1.4 * abs(c - 2) and b < 18 else POM if (c - 7) ** 2 + (b - 8) ** 2 < 9 else BIALY
        return CZERW if b >= 9.5 + 1.5 * abs(c) and b < 18 or (c, b) == (3, 13) else POM if (c - 7) ** 2 + (b - 9) ** 2 < 9 else BIALY
    m.bryla("Glowa", luska, -6, 6, 8, 16, -9, 1).bryla("Glowa", luska, -6, 6, 7, 18, -8, 1).bryla("Glowa", luska, -7, 7, 8, 17, -7, 1).bryla("Glowa", luska, -5, 5, 18, 19, -7, 1).bryla("Glowa", luska, -8, 8, 9, 12, -7, -3)
    m.maluj("Glowa", BIALY, lambda x, y, z: z < -8 and y < 17)
    m.obraz("Glowa", "przod", -3, 17, ["oooooo", "oooooo", ".oooo."], {"o": POM})
    buzia(m, 14, -9, (BIALY, 4), nos=OKO, usta=("k..kk..k", "k..kk..k", ".kk..kk."), x=3, px=.5, dol=.2)
    m.bryla("Tulow", luska, -7, 7, 7, 17, 1, 6).bryla("Tulow", luska, -6, 6, 5, 18, 1, 6).bryla("Tulow", luska, -6, 6, 6, 16, 6, 8).bryla("Tulow", luska, -5, 5, 7, 15, 8, 10).bryla("Tulow", luska, -3, 3, 8, 13, 10, 12).bryla("Tulow", luska, -5, 5, 16, 19, 1, 5)
    m.pudlo("Tulow", BIALY, -6, 6, 5, 7, -6, 2)
    # płetwa na głowie i mniejsza na grzbiecie: pomarańczowy grot, za nim biały płat
    P = {"o": POM, "j": (POM, 1), "b": BIALY, "c": (BIALY, 2.8)}
    m.z_boku("OgonPletwa", ("....jjjj..", "..jooooo..", ".jooooo...", ".joooobbb.", "jooobbbbb.", "jooobbcc..", "joobbcc..."), P, -1, 1, 26, -3)
    m.z_boku("OgonGrzbiet", ("...jj..", ".jooo..", "jooobb.", "joobbbb", "oobbcc.", "obbc..."), P, -1, 1, 22, 5)
    # ogon: dwa płaty w paski, rozchylone jak u koi welonowego
    m.z_boku("Ogon1", ("....jj.", "..jooo.", ".joooo.", "bbooob.", "bbbbbbb", "bbbbbb.", "ccbooo.", "..ooooo", "..booo.", "...bbbb", "....cc."), P, -1, 1, 17, 11)
    m.lustro("Ogon1", "Ogon2")
    for n, s in (("Ogon1", -1), ("Ogon2", 1)):
        m.obroc(n, 0, s * 32, 0, (0, 11, 11))
    # płetwy-łapy: szeroki płat zgięty w dół, z pomarańczowym pasem
    for n, x, z, sk in (("NogaL1", -4.6, -3, 1), ("NogaL2", -4, 7, .82)):
        a = [(x + 1.4, 8, z - 2.2 * sk), (x + 1.4, 8, z + 2.2 * sk)]
        b = [(x - 3 * sk, 5.4, z - 3 * sk), (x - 3 * sk, 5.4, z + 3.2 * sk)]
        c = [(x - 5.2 * sk, 0, z - 2.6 * sk), (x - 5.2 * sk, 0, z + 3.6 * sk)]
        q = lambda p, w: tuple(e + (f - e) * w for e, f in zip(*p))  # noqa: E731
        for od, do, barwa in ((0, .42, BIALY), (.42, .72, POM), (.72, 1, BIALY)):
            for g, h in ((a, b), (b, c)):
                w = [q(g, od), q(g, do), q(h, do), q(h, od)]
                gr = (.75, -.75 * .5, 0)
                m.bryla_w(n, barwa, w, [_plus(e, (gr, 1.6)) for e in w], bez=("g",) + ((3,) if od else ()) + ((1,) if do < 1 else ()) + ((2,) if g is a else (0,)))
    odbij(m, "NogaL1", "NogaL2")
    for n, s, x, zz in (("NogaL1", 1, -3.6, -3), ("NogaP1", -1, 3.6, -3), ("NogaL2", 1, -3, 7), ("NogaP2", -1, 3, 7)):  # płatem do widza
        m.obroc(n, 0, -s * 38, 0, (x, 5, zz))
    # sznur ze skręconych klocków, medal z łapką, chwost
    luk = krzywa([(0, 5.6, -9.4), (5.2, 6.2, -8.2), (7.6, 7.4, -3), (7.5, 9.2, 2.4), (6, 10.2, 7.4), (2.4, 10.8, 10.2), (0, 10.8, 10.4)], 13)
    for s in (-1, 1):
        m.rura("Tulow", [(s * x, y, z) for x, y, z in luk], .85, ((SZNUR, .8), (SZNUR, 3)), konce=(False, False), skret=.5)
    def moneta(z, r, barwa, bez):
        k8 = [(r * math.sin(math.radians(22.5 + 45 * i)), 4.6 + r * math.cos(math.radians(22.5 + 45 * i))) for i in range(8)]
        m.bryla_w("Tulow", barwa, [(x, y, z) for x, y in k8], [(x, y, z + 1.4) for x, y in k8], bez)
    moneta(-11, 3.3, ZL, ("g",))
    m.naklejka("Tulow", "przod", -2, 6.4, -11, LAPKA, {"k": (CZERW, 3.6)}, .5)
    m.klocek("Tulow", SZNUR, -.8, .8, .9, 1.8, -10.6, -9.4).klocek("Tulow", (SZNUR, 1.6), -1.2, 1.2, -.0, .9, -11, -9)
    return m.srodkuj(-3)


def zuraw():
    """żuraw z papieru: same zagięte płaszczyzny, czerwony spód kartki wychodzi na szyi i ogonie, złote brzegi, kwiaty wiśni na skrzydłach"""
    m = Smocza(.112)
    m.kosc("Tulow", "", (0, 1.0, .1)).kosc("Glowa", "Tulow", (0, 2.5, -.75))
    pary(m, ("Skrz#", "Tulow", (.28, 1.2, .1)))
    m.kosc("Ogon", "Tulow", (0, 1.05, .5)).kosc("Oczy", "Glowa", (0, 2.65, -1.05), stale=True)
    # tułów: czerwony spód kartki, z przodu biała szpica
    dno = [(0, 0, -4.5), (-1.4, 0, 0), (0, 0, 5), (1.4, 0, 0)]
    pas = [(0, 8.5, -7), (-4.2, 8.5, 0), (0, 9.5, 7.5), (4.2, 8.5, 0)]
    m.bryla_w("Tulow", [PAPIER, KARMIN, KARMIN, PAPIER], dno, pas, bez=("g",))
    for s in (-1, 1):  # czerwony grzbiet
        m.sc("Tulow", [(0, 8.5, -7), (s * 4.2, 8.5, 0), (0, 15, .5)], KARMIN, n=(s, .5, -.5)).sc("Tulow", [(0, 9.5, 7.5), (s * 4.2, 8.5, 0), (0, 15, .5)], KARMIN, n=(s, .5, .5))
        # złożony róg kartki przy skrzydle
        w = [(s * .4, 1.2, -6.2), (s * 3.2, 4.2, -4.6), (s * 5.2, 12.5, -.6), (s * 2, 12.4, -4.4)]
        m.bryla_w("Tulow", PAPIER, w, [_plus(q, ((-s * .5, 0, .8), 1)) for q in w], bez=("g",))
    # szyja: przodem czerwony pas, boki białe
    def przekroj(y, z, a, b, c):  # a: pół szerokości pasa, b: pół szerokości boków, c: głębokość
        return [(a, y, z), (-a, y, z), (-b, y, z + c), (b, y, z + c)]
    m.bryla_w("Tulow", [KARMIN, PAPIER, (PAPIER, 2.6), PAPIER], przekroj(0, -5.8, .9, 1.5, 4.4), przekroj(10, -8.4, 1.3, 2.5, 5), bez=("d", "g"))
    m.bryla_w("Tulow", [KARMIN, PAPIER, (PAPIER, 2.6), PAPIER], przekroj(10, -8.4, 1.3, 2.5, 5), przekroj(22, -8.8, 1.1, 2.1, 3.6), bez=("d", "g"))
    # głowa: ścięty wierzch, dziób jak grot
    m.bryla_w("Glowa", PAPIER, [(-2.7, 20.4, -11.4), (2.7, 20.4, -11.4), (2.7, 20.4, -4.6), (-2.7, 20.4, -4.6)], [(-2.7, 25, -12), (2.7, 25, -12), (2.7, 26, -4.6), (-2.7, 26, -4.6)], bez=("g",))
    m.bryla_w("Glowa", PAPIER, [(-2.7, 25, -12), (2.7, 25, -12), (2.7, 26, -4.6), (-2.7, 26, -4.6)], [(-1.6, 28, -9), (1.6, 28, -9), (1.6, 28, -5.6), (-1.6, 28, -5.6)], bez=("d",))
    for a, b, t in (((-1.9, 20.8, -11.5), (1.9, 20.8, -11.5), .9), ((-1.9, 24.4, -11.9), (1.9, 24.4, -11.9), -.3)):  # spód i wierzch dzioba
        m.sc("Glowa", [a, b, (0, 20.4, -20)], ZL, n=(0, -t, -.2), d=0)
    for s in (-1, 1):
        m.sc("Glowa", [(s * 1.9, 20.8, -11.5), (s * 1.9, 24.4, -11.9), (0, 20.4, -20)], ZL, n=(s, 0, -.2))
        m.klocek("Oczy", OKO, *sorted((s * 2.4, s * 3.1)), 22.2, 25.4, -11.9, -9.1)
        m.naklejka("Oczy", "lewo" if s < 0 else "prawo", -11.4 if s < 0 else 9.9, 25, s * 3.1, ["b"], {"b": BLYSK}, 1.1)
        m.naklejka("Glowa", "lewo" if s < 0 else "prawo", -9.6 if s < 0 else 6.6, 22.2, s * 2.7, ["ppp", "ppp"], {"p": RUMIEN}, 1)
    # skrzydło: kartka zgięta po przekątnej, złoty brzeg, kwiat
    A, B, C, D = (-2, 12.6, -5), (-2.2, 10.6, 6.6), (-16.4, 15, 5.4), (-11.6, 4.4, -5.4)

    def m_(p, q, w):
        return tuple(a + (b - a) * w for a, b in zip(p, q))
    gora = (-.2, 1, -.6)
    for z, n in ((0, gora), (1, tuple(-q for q in gora))):
        o = (.25, -.75, .35) if z else (0, 0, 0)
        E, F = m_(A, D, .84), m_(B, C, .84)
        P_ = lambda *w: [_plus(q, (o, 1)) for q in w]  # noqa: E731
        m.sc("SkrzL", P_(A, E, F), (PAPIER, 2.1), n=n).sc("SkrzL", P_(A, F, B), (PAPIER, 2.6 if not z else 2), n=n)
        m.sc("SkrzL", P_(E, D, C, F), ZL, n=n)
    for p, q, barwa, n in ((A, D, PAPIER, (0, -.4, -1)), (D, C, ZL, (-1, -.3, 0)), (B, C, PAPIER, (0, 0, 1))):
        o = (.25, -.75, .35)
        m.sc("SkrzL", [p, q, _plus(q, (o, 1)), _plus(p, (o, 1))], barwa, n=n)
    s_ = tuple((a + b + c) / 3 for a, b, c in zip(A, m_(A, D, .84), m_(B, C, .84)))
    nn = _norm(_iks(_plus(m_(A, D, .84), (A, -1)), _plus(m_(B, C, .84), (A, -1))))
    nn = nn if nn[1] > 0 else tuple(-q for q in nn)
    m.kwiat("SkrzL", _plus(s_, (nn, .12), ((-2, -.3, .2), 1)), nn, 3.3, KARMIN, ZL, 10, wznios=.03, tyl=False)
    m.sc("SkrzL", [_plus(q, (nn, .4)) for q in (_plus(A, ((.6, 0, 0), 1)), m_(A, D, .5), m_(A, B, .8))], (PAPIER, .6), n=nn)  # zagięty róg przy nasadzie
    odbij(m, "SkrzL")
    # ogon: wysoki czerwony trójkąt ze złotym brzegiem i dwoma kwiatami
    F0, T, BL, BP = (0, 8, 1.4), (0, 30, 15), (-2.8, 8.2, 13), (2.8, 8.2, 13)
    for s, K in ((-1, BL), (1, BP)):
        n = (s, 0, -.2)
        G = m_(F0, K, .2)
        m.sc("Ogon", [F0, G, T], ZL, n=n, d=-.3).sc("Ogon", [G, K, T], KARMIN, n=n)
        nk = _norm(_iks(_plus(K, (F0, -1)), _plus(T, (F0, -1))))
        nk = nk if nk[0] * s > 0 else tuple(-q for q in nk)
        for w, u, r in ((.27, .6, 2.9), (.55, .62, 1.9)):
            c = m_(m_(F0, K, u), T, w)
            m.kwiat("Ogon", _plus(c, (nk, .12)), nk, r, BRZOSKWINIA, ZL, 20, wznios=.03, tyl=False)
    for a, b, c in ((BL, m_(BL, BP, .22), 0), (m_(BL, BP, .22), m_(BL, BP, .78), 1), (m_(BL, BP, .78), BP, 0)):
        m.sc("Ogon", [a, b, T], (KARMIN, 2.6) if c else ZL, n=(0, 0, 1))
    m.sc("Ogon", [F0, BL, BP], (KARMIN, 3), n=(0, -1, 0))
    return m.srodkuj(1).skaluj(.94)  # szerszy nie zmieściłby się dwadzieścia razy w pełnej zagrodzie (test zagród)


def malpa():
    """małpka-bębnista: skręcona opaska z kokardą, kamizelka ze złotym brzegiem, pałki w łapach, na plecach wielki bęben z łapką na skórze"""
    m = Smocza(.118)
    m.kosc("Tulow", "", (0, .7, 0)).kosc("Glowa", "Tulow", (0, 1.3, -.05))
    pary(m, ("Ucho#", "Glowa", (.7, 1.95, -.15)), ("Reka#", "Tulow", (.6, 1.15, -.1)), ("Noga#1", "Tulow", (.35, .5, -.05)))
    m.kosc("OgonKokarda", "Glowa", (-.55, 2.6, .1)).kosc("Ogon", "Tulow", (0, .55, .5))
    m.pudlo("Tulow", FUTRO, -5, 5, 3, 11, -4, 4)
    # kamizelka: dwa płaty z przodu, plecy, złoty brzeg i zawijas
    for s in (-1, 1):
        x = sorted((s * 1.6, s * 5.4))
        m.klocek("Tulow", (KARMIN, 1.8), *x, 4, 11, -4.8, 3)
        m.klocek("Tulow", ZL, *sorted((s * 1.3, s * 2.5)), 3.6, 11, -5.2, -4).klocek("Tulow", ZL, *sorted((s * 1.3, s * 5.7)), 3.4, 4.6, -5.2, 3)
        m.naklejka("Tulow", "przod", -5.2 if s > 0 else 2.6, 8.2, -4.8, ["ggg", "g.g", "ggg"] if 0 else (["gggg.", "g..g.", "gg.g.", "...gg"] if s < 0 else [".gggg", ".g..g", ".g.gg", "gg..."]), {"g": ZL}, .52)
    m.klocek("Tulow", (KARMIN, 1.8), -5.4, 5.4, 4, 11, 3.6, 4.6)
    # głowa: jasna maska ze szpicem, uszy
    m.pudlo("Glowa", FUTRO, -6, 6, 11, 21, -7, 3).pudlo("Glowa", FUTRO, -5, 5, 21, 23, -6, 2).pudlo("Glowa", FUTRO, -3, 3, 23, 24, -4, 1)
    m.pudlo("Glowa", SKORA_M, -5, 5, 11, 16, -8, -7).pudlo("Glowa", SKORA_M, -5, -1, 16, 18, -8, -7).pudlo("Glowa", SKORA_M, 1, 5, 16, 18, -8, -7).pudlo("Glowa", SKORA_M, -4, 4, 10, 11, -8, -5)
    buzia(m, 16, -8, (SKORA_M, 4), nos=OKO, x=2, px=.45, dol=.1)
    m.pudlo("UchoL", SKORA_M, -9, -6, 13, 18, -2, 0).pudlo("UchoL", SKORA_M, -10, -7, 14, 17, -2, 0).obraz("UchoL", "przod", 7, 16, ["rr", "rr", "rr"], {"r": "F09880"})
    # opaska: skręcony sznur dookoła głowy
    for a, b, ile in (((-7.6, -7.7), (7.6, -7.7), 6), ((7.6, 3.4), (-7.6, 3.4), 6), ((-6.6, 2.4), (-6.6, -6.7), 4), ((6.6, -6.7), (6.6, 2.4), 4)):  # przód, tył, boki
        m.rura("Glowa", [(a[0] + (b[0] - a[0]) * i / ile, 19.6, a[1] + (b[1] - a[1]) * i / ile) for i in range(ile + 1)], 1.05, ((BIALY, 1.6), KARMIN), skret=[0] + [.7] * (ile - 1) + [0], konce=(ile > 5, ile > 5))
    # kokarda z boku
    s0 = (-6.6, 21.4, -.6)
    m.skrzynka("OgonKokarda", BIALY, s0, ((1, 0, 0), (0, 1, 0)), (1.4, 1.4, 1.4))
    for kat, dl, b in ((-40, 5, KARMIN), (14, 5, KARMIN), (68, 6, KARMIN), (122, 4.4, (BIALY, 1.6))):
        a = math.radians(kat)
        e, f = (-math.sin(a), math.cos(a), .12), (math.cos(a), math.sin(a), 0)
        q = lambda y, w, z: _plus(s0, (e, y), (f, w), ((0, 0, 1), z))  # noqa: E731
        for y0, y1, w0, w1, barwa in ((1, dl * .55, .6, 1.1, b), (dl * .55, dl * .75, 1.1, 1.3, ZL if b is KARMIN else KARMIN), (dl * .75, dl, 1.3, 1.6, b)):
            m.bryla_w("OgonKokarda", barwa, [q(y0, -w0, -.5), q(y0, w0, -.5), q(y0, w0, .5), q(y0, -w0, .5)], [q(y1, -w1, -.5), q(y1, w1, -.5), q(y1, w1, .5), q(y1, -w1, .5)], bez=("d",) + (() if y1 == dl else ("g",)))
    # łapy z pałkami
    m.pudlo("RekaL", FUTRO, -8, -5, 7, 11, -3, 1).pudlo("RekaL", FUTRO, -9, -6, 5, 9, -5, -1).pudlo("RekaL", SKORA_M, -9, -6, 5, 8, -8, -5)
    os_ = (-.12, 1, -.34)
    for y0, y1, r, barwa in ((-2.6, -1.4, .75, KARMIN), (1.4, 2.8, .85, KARMIN), (2.8, 7, .95, JASNE_D)):
        m.skrzynka("RekaL", barwa, _plus((-7.5, 6.5, -6.6), (_norm(os_), (y0 + y1) / 2)), (_norm(os_), (1, 0, 0)), ((y1 - y0) / 2, r, r))
    m.pudlo("NogaL1", FUTRO, -5, -1, 2, 5, -3, 3).pudlo("NogaL1", SKORA_M, -5, -1, 0, 2, -5, 2)
    for u in (2.2, 3.5):
        m.plat("NogaL1", "przod", u, u + .3, .2, 2, -5, (SKORA_M, 4))
    para(m, "UchoL")
    odbij(m, "RekaL", "NogaL1")
    # bęben: beczka w poprzek pleców, obręcze ze złotymi ćwiekami, na obu skórach łapka
    cy, cz = 13, 10
    m.walec("Tulow", DREWNO_B, -5.5, 5.5, 7.1, 7.1, cy, cz, bez=("d", "g"))
    for s in (-1, 1):
        m.walec("Tulow", (DREWNO_B, 1.2), s * 5.5, s * 9.6, 7.1, 6.3, cy, cz, bez=("d",))
        m.walec("Tulow", KOSC, s * 9.6, s * 10.4, 5.3, 5, cy, cz, bez=("d",))
        for i in range(8):
            a = math.radians(45 * i)
            m.skrzynka("Tulow", ZL, (s * 7.6, cy + 6.4 * math.cos(a), cz + 6.4 * math.sin(a)), ((1, 0, 0), (0, math.cos(a), math.sin(a))), (.75, .7, .75), bez=(2,))
        m.naklejka("Tulow", "lewo" if s < 0 else "prawo", (cz if s < 0 else -cz) - 3.2, cy + 2.9, s * 10.4, LAPKA, {"k": KARMIN}, .8)
        m.klocek("Tulow", KARMIN, *sorted((s * 3.4, s * 5)), 4, 11.4, 4, 5)
    # ogon zakręcony w ślimak
    m.rura("Ogon", krzywa([(0, 4, 3.6), (0, 1.8, 7.4), (0, 1.6, 12), (0, 4.8, 15.4), (0, 8.4, 13.8), (0, 8, 10.8), (0, 5.6, 11.4)], 11), 1.15, (FUTRO, (FUTRO, 1.7)), gora=(1, 0, 0), konce=(False, True))
    m.obroc("Ogon", 0, -62, 0, (0, 4, 3))
    return m.srodkuj(-4)


def zolw():
    """nefrytowy żółw ze świątynią na skorupie: złoty dach z wywiniętymi rogami, czerwona balustrada, latarnie świecą i bujają się pod daszkiem"""
    m = Smocza(.112)
    m.kosc("Tulow", "", (0, .9, .4)).kosc("Glowa", "Tulow", (0, 1.15, -.5))
    pary(m, ("Noga#1", "Tulow", (.75, .65, -.3)), ("Noga#2", "Tulow", (.75, .65, 1.05)))
    m.kosc("Ogon", "Tulow", (0, .8, 1.55))
    m.pudlo("Tulow", KOSC, -7, 7, 3, 7, -5, 12).pudlo("Tulow", NEFRYT, -4, 4, 5, 11, -7, -4)
    m.pudlo("Tulow", ZL, -10, 10, 7, 9, -4, 13).pudlo("Tulow", ZL, -8, 8, 7, 9, -6, 15).pudlo("Tulow", ZL, -9, 9, 7, 9, -5, 14)
    m.pudlo("Tulow", SKORUPA, -9, 9, 9, 14, -3, 12).pudlo("Tulow", SKORUPA, -7, 7, 9, 14, -5, 14).pudlo("Tulow", SKORUPA, -8, 8, 9, 14, -4, 13).pudlo("Tulow", SKORUPA, -7, 7, 14, 16, -3, 12)
    # złote obłoki na skorupie
    for s, g in (("lewo", -9), ("prawo", 9)):
        L = g < 0
        for z, v, px, od in ((-2.4, 13.7, .9, False), (5.8, 13.7, .9, True)):
            a = z if L else -z - 5 * px
            m.spirala("Tulow", s, a, v, g, px, ZL, od if L else not od, False)
        a0, a1 = (2, 5.9) if L else (-5.9, -2)
        m.plat("Tulow", s, a0, a1, 10, 10.8, g, ZL).plat("Tulow", s, *((10.2, 11.4) if L else (-11.4, -10.2)), 10, 10.8, g, ZL)
    m.spirala("Tulow", "tyl", -5.6, 13.4, 14, .84, ZL, False, False).spirala("Tulow", "tyl", 1.4, 13.4, 14, .84, ZL, True, False).plat("Tulow", "tyl", -1.4, 1.4, 10, 10.8, 14, ZL)
    # głowa
    m.pudlo("Glowa", NEFRYT, -5, 5, 6, 14, -15, -5).pudlo("Glowa", NEFRYT, -6, 6, 8, 13, -15, -5).pudlo("Glowa", NEFRYT, -6, 6, 5, 14, -14, -5).pudlo("Glowa", NEFRYT, -7, 7, 6, 13, -13, -6).pudlo("Glowa", NEFRYT, -5, 5, 14, 15, -14, -6).pudlo("Glowa", NEFRYT, -3, 3, 15, 16, -13, -7)
    buzia(m, 12, -15, (NEFRYT, 4), usta=None, x=3)
    m.naklejka("Glowa", "przod", -1.5, 9.8, -15, ["k....k", "k....k", ".kkkk."], {"k": OKO}, .5)
    # łapy z pazurkami
    for n, z in (("NogaL1", -6), ("NogaL2", 8)):
        m.pudlo(n, NEFRYT, -10, -5, 1, 7, z, z + 5).pudlo(n, NEFRYT, -9, -5, 0, 1, z, z + 5)
        for x in (-9.9, -8.2, -6.5):
            m.klocek(n, KOSC, x, x + 1.5, 0, 2.2, z - .8, z + .4)
    odbij(m, "NogaL1", "NogaL2")
    m.pudlo("Ogon", NEFRYT, -2, 2, 5, 8, 13, 16).pudlo("Ogon", NEFRYT, -1, 1, 5, 7, 16, 18)
    # świątynia: podest, balustrada, słupy, ciemne wnętrze
    z0, z1 = -2, 11
    m.pudlo("Tulow", KARMIN, -7, 7, 16, 17, z0, z1)
    for x in (-7, 6):
        for z in (z0, z1 - 1):
            m.klocek("Tulow", KARMIN, x - .2, x + 1.2, 17, 20.6, z - .2, z + 1.2).klocek("Tulow", ZL, x - .5, x + 1.5, 15, 16.8, z - .5, z + 1.5)
    for y in (18, 19.4):
        for z in (z0 + .2, z1 - .8):
            m.klocek("Tulow", KARMIN, -6.6, 6.6, y, y + .7, z, z + .6)
        for x in (-6.8, 6.2):
            m.klocek("Tulow", KARMIN, x, x + .6, y, y + .7, z0 + .6, z1 - .6)
    for x in (-2, 1):
        m.klocek("Tulow", KARMIN, x + .1, x + .9, 17, 20.4, z0, z0 + .8)
    m.pudlo("Tulow", WNETRZE, -3, 3, 17, 25, 2, 7)
    for x in (-5, 3):
        for z in (0, 7):
            m.pudlo("Tulow", (KARMIN, 1.6), x, x + 2, 17, 25, z, z + 2)
    # dach: cztery piętra, rogi wywinięte w górę, gzymsy na przekątnych, kwadratowa gałka
    zs = (z0 + z1) / 2
    m.kosc("OczyDach", "Tulow")
    for r, y in ((9, 25), (7, 26), (5, 27), (3, 29)):
        h = 2 if r in (5, 3) else 1
        m.bryla("OczyDach", lambda x, yy, z: ZL if abs(x) < r and abs(z - zs) < r else None, -r, r, y, y + h, -8, 20)
    for sx in (-1, 1):
        for sz in (-1, 1):
            for a, b, y0, y1 in ((7.6, 10.4, 25.4, 28), (5.8, 8, 25.8, 27.6), (4, 6.2, 26.8, 29.2), (2.2, 4.4, 28.4, 31)):
                m.klocek("OczyDach", (ZL, 1.4), *sorted((sx * a, sx * b)), y0, y1, *sorted((zs + sz * a, zs + sz * b)))
    m.klocek("OczyDach", (ZL, 1.6), -2, 2, 31, 34, zs - 2, zs + 2)
    # girlanda ze sznura i dwa lampiony w wejściu
    m.rura("Tulow", krzywa([(4.4, 24.4, -.6), (2.4, 22.8, -1), (0, 22.2, -1.1), (-2.4, 22.8, -1), (-4.4, 24.4, -.6)], 6), .6, (KOSC, (KOSC, 1.4)), konce=(False, False))
    m.kosc("OczyLampiony", "Tulow", neon=True)
    for x in (-2.2, 2.2):
        m.klocek("OczyLampiony", LATARNIA, x - .9, x + .9, 19.4, 21.4, -1.8, 0).klocek("Tulow", CZERN_L, x - .6, x + .6, 21.4, 22.4, -1.5, -.3).klocek("Tulow", ZL, x - .5, x + .5, 18.8, 19.4, -1.4, -.4)
    # latarnie na rogach dachu
    for n, sx, z in (("PrzodL", -1, zs - 8.6), ("PrzodP", 1, zs - 8.6), ("TylL", -1, zs + 8.6), ("TylP", 1, zs + 8.6)):
        x = sx * 8.6
        m.kosc("Ucho" + n, "Tulow", (x * m.krok, 25 * m.krok, z * m.krok)).kosc("OczySwiatlo" + n, "Ucho" + n, neon=True)
        m.klocek("Ucho" + n, CZERN_L, x - .3, x + .3, 23.6, 25.2, z - .3, z + .3).klocek("Ucho" + n, CZERN_L, x - 1.6, x + 1.6, 22.8, 23.7, z - 1.6, z + 1.6).klocek("Ucho" + n, CZERN_L, x - 1.4, x + 1.4, 18.9, 19.6, z - 1.4, z + 1.4)
        m.klocek("OczySwiatlo" + n, LATARNIA, x - 1.2, x + 1.2, 19.6, 22.8, z - 1.2, z + 1.2)
    return m.srodkuj(-1)


# ciało smoka: od karku do ogona (kostki); potem pół szerokości i pół wysokości na końcach
CIALO = [(0, 25.6, -8), (-.6, 26.8, -2.5), (-3.4, 25.2, 3.2), (-5.4, 20, 5.4), (-3.8, 14.8, 2.4), (-.4, 11.6, -2.8), (.6, 7.4, -5.6), (0, 3.7, -3), (-2.6, 3.4, 2.6), (-5.4, 6.8, 7), (-8.4, 12, 8.4), (-12, 12.8, 8), (-14.2, 9.2, 6.8), (-13.4, 5.4, 5.2), (-11.2, 3.8, 4)]
LUK_OGONA = (-10.3, 6.6, 6.4)  # od szczytu łuku grzbiet patrzy od tego punktu na zewnątrz, a brzuch do środka
ODCINKI = 22


def ryu():
    """najlepszy z krain: długi wschodni smok wijący się w S, kremowe płytki brzucha, grzywa z kwiatów wiśni, złote poroże, wąsy i świecąca perła w łapach"""
    m = Smocza(.108)
    m.kosc("Tulow", "", (0, 1.6, .1)).kosc("Glowa", "Tulow", (0, 2.75, -.75))
    m.kosc("UchoL", "Glowa", (-.6, 2.75, -.8)).kosc("UchoP", "Glowa", (.6, 2.75, -.8))
    P = krzywa(CIALO, ODCINKI)
    CIECIA = (14, 18)  # odcinek, od którego zaczyna się Ogon1, 2
    for i, c in enumerate(CIECIA):
        m.kosc("Ogon%d" % (i + 1), "Ogon%d" % i if i else "Tulow", tuple(q * m.krok for q in P[c]))
    # układ wzdłuż ciała: T do ogona, N na grzbiet, S w bok
    uk, N = [], (0, 1, 0)
    for i, p in enumerate(P):
        T = _norm(_plus(P[min(i + 1, ODCINKI)], (P[max(i - 1, 0)], -1)))
        N = _norm(_plus(N, (T, -_dot(N, T))))
        if i > 13:
            w = _plus(p, (LUK_OGONA, -1))
            w = _norm(_plus(w, (T, -_dot(w, T))))
            N = _norm(_plus((0, 0, 0), (N, .5), (w, .5)))
        uk.append((p, T, N, _iks(T, N)))

    def gruby(i):
        return 3.3 if i < 13 else 3.3 - 1.6 * (i - 13) / (ODCINKI - 13)

    def pkt(i, a, b, cof=0, sk=1):  # a: w bok, b: na grzbiet (w połówkach grubości), cof: o ile wzdłuż
        p, T, N_, S = uk[i]
        r = gruby(i) * sk
        return _plus(p, (S, a * r), (N_, b * r), (T, cof))
    for i in range(ODCINKI):
        czyje = sum(i >= c for c in CIECIA)
        for k, sk in [("Ogon%d" % czyje if czyje else "Tulow", 1)] + ([("Ogon%d" % (czyje + 1), .93)] if i + 1 in CIECIA else []):  # odcinek przed stawem jest też, trochę węższy, w następnej kości: w szparze widać ciało
            zas = 0
            for s in (-1, 1):
                m.sc(k, [pkt(i, s, .1, 0, sk), pkt(i, s, 1, 0, sk), pkt(i + 1, s, 1, 0, sk), pkt(i + 1, s, .1, 0, sk)], (SMOK, 1.7 if i % 2 else 2.2), n=tuple(s * q for q in uk[i][3]))
                m.sc(k, [pkt(i, s * 1.03, .1, 0, sk), pkt(i, s * 1.03, -1.1, 0, sk), pkt(i + 1, s * 1.03, -.92, 0, sk), pkt(i + 1, s * 1.03, .1, 0, sk)], KOSC, n=tuple(s * q for q in uk[i][3]), d=.0 if i % 2 else .45)
            m.sc(k, [pkt(i, -1, 1, 0, sk), pkt(i, 1, 1, 0, sk), pkt(i + 1, 1, 1, 0, sk), pkt(i + 1, -1, 1, 0, sk)], (SMOK, 2), n=uk[i][2])
            B = tuple(-q for q in uk[i][2])
            m.sc(k, [pkt(i, -1.03, -1.1, 0, sk), pkt(i, 1.03, -1.1, 0, sk), pkt(i + 1, 1.03, -.92, 0, sk), pkt(i + 1, -1.03, -.92, 0, sk)], KOSC, n=B)
            if sk == 1 and i:
                m.sc(k, [pkt(i, -1.03, -1.1), pkt(i, 1.03, -1.1), pkt(i, 1.03, -.92), pkt(i, -1.03, -.92)], (KOSC, 3.6), n=tuple(-q for q in uk[i][1]))
    # płatki grzywy na grzbiecie
    for i in range(3, ODCINKI - 1, 1):
        if i in (4, 6, 8, 10, 11, 12, 14, 16, 18):  # brzuch leży na ziemi, grzbiet w zakolu zostaje gładki
            continue
        czyje = sum(i >= c for c in CIECIA)
        p, T, N_, S = uk[i]
        r = gruby(i)
        h = 4.6 if i < 8 else 2.4
        m.kolec("Ogon%d" % czyje if czyje else "Tulow", _plus(p, (N_, r * .96), (T, .6)), T, N_, 4 if i < 8 else 2.6, h * r / 3.3, 4 if i < 8 else 2.2, ROZ_C if i % 2 else ROZ_S, .5)
    # głowa
    m.pudlo("Glowa", SMOK, -6, 6, 22, 31, -15, -5).pudlo("Glowa", SMOK, -5, 5, 31, 32, -14, -6)
    m.maluj("Glowa", KOSC, lambda x, y, z: y < 24)
    m.pudlo("Glowa", KOSC, -4, 4, 22, 26, -20, -15).pudlo("Glowa", SMOK, -2, 2, 26, 27, -19, -15).pudlo("Glowa", KOSC, -3, 3, 21, 22, -19, -14)
    for a in (-2.8, 1.6):
        m.plat("Glowa", "przod", a, a + 1.2, 23.8, 25.2, -20, "30202C")
    for x in (-3.4, 2.4):
        m.klocek("Glowa", (BIALY, 1), x, x + 1, 20.4, 22.2, -19.8, -18.8)
    buzia(m, 29, -15, (SMOK, 4), usta=None, x=3)
    for s in (-1, 1):
        x = lambda a, b: sorted((s * a, s * b))  # noqa: E731
        m.klocek("Glowa", ROZ_S, *x(1.8, 5.6), 31.6, 33.4, -15.6, -12.6)
        # poroże
        m.rura("Glowa", [(s * 3.2, 31.4, -9.6), (s * 3.4, 35.4, -8.8), (s * 4.2, 37, -5.6), (s * 4.6, 42.6, -4.6)], [1.35, 1.2, 1.05, .9], (ZL, (ZL, 1.4), ZL), gora=(s, 0, 0), konce=(False, True))
        m.rura("Glowa", [(s * 3.4, 34.2, -9), (s * 3.6, 35, -12), (s * 3.8, 38, -12.8)], [1, .95, .8], (ZL, (ZL, 1.4)), gora=(s, 0, 0), konce=(False, True))
    # uszy-płetwy
    for a, b, c, d in (((-5.6, 27, -10), (-10.4, 30.4, -4), 1.9, .8), ((-5.6, 24.8, -10), (-10, 26, -3.4), 1.6, .8)):
        T = _norm(_plus(b, (a, -1)))
        N_ = _norm(_plus((0, 1, 0), (T, -T[1])))
        S = _iks(T, N_)
        srod = _plus(a, (_plus(b, (a, -1)), .55))
        m.bryla_w("UchoL", KOSC, [_plus(a, (N_, e * c * .6), (S, f * d)) for e, f in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [_plus(srod, (N_, e * c), (S, f * d)) for e, f in ((-1, -1), (1, -1), (1, 1), (-1, 1))], bez=("d", "g"))
        m.bryla_w("UchoL", (KOSC, 1.6), [_plus(srod, (N_, e * c), (S, f * d)) for e, f in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [_plus(b, (N_, e * c * .3 + .4), (S, f * d * .5)) for e, f in ((-1, -1), (1, -1), (1, 1), (-1, 1))], bez=("d",))
    odbij(m, "UchoL")
    # wąsy: fala od pyska w bok i do tyłu
    for n, s in (("UchoWasL", -1), ("UchoWasP", 1)):
        m.kosc(n, "Glowa", (s * 4 * m.krok, 23.6 * m.krok, -18.4 * m.krok))
        m.rura(n, [(s * x, y, z) for x, y, z in krzywa([(3.8, 23.8, -18.6), (6.4, 21.6, -18.4), (8.8, 20.4, -16.4), (10.4, 22.6, -14), (12, 23.4, -12), (13, 20.6, -11)], 6)], [.75, .72, .66, .6, .54, .48, .36], (KOSC, (KOSC, 1.6)), konce=(False, True))
    # grzywa za głową: wielkie płatki i kwiaty
    for x, y, z, kx, ky, h, b in ((0, 30.5, -5.4, 0, 1, 5.4, ROZ_C), (-3.4, 30, -5.2, -.5, .8, 5, ROZ_S), (3.4, 30, -5.2, .5, .8, 5, ROZ_S), (-4.6, 27, -5, -1, .15, 4.4, ROZ_C), (4.6, 27, -5, 1, .15, 4.4, ROZ_C)):
        m.kolec("Glowa", (x, y, z), (0, 0, 1), (kx, ky, .5), 4.4, h, 3.6, b, .7)
    m.klocek("Glowa", ROZ_C, -1.4, 1.4, 31.6, 34.6, -12, -6)
    m.kosc("OczySrodki", "Tulow", neon=True)

    def kw(i, s, r, ob, k="Tulow", sr=None):  # kwiat na boku ciała (s: strona) przy punkcie i, bliżej grzbietu
        p, T, N_, S = uk[i]
        q = gruby(i)
        m.kwiat(k, _plus(p, (S, s * (q * 1.03 + .3)), (N_, .55 * q)), _plus((0, 0, 0), (S, s), (N_, .12)), r, ROZ_S, SW_2 if sr else ZL, ob, gdzie_srodek=sr)
    for i, s, r, ob in ((4, 1, 4, 10), (4, -1, 4, -10), (7, 1, 3.6, 30), (11, 1, 3.4, 20), (11, -1, 3.4, 40)):
        kw(i, s, r, ob, sr="OczySrodki")
    kw(16, 1, 3.4, 0, "Ogon1")
    m.kosc("OczySrodkiG", "Glowa", neon=True)
    for s in (-1, 1):  # dwa kwiaty za uszami, widoczne od przodu
        m.kwiat("Glowa", (s * 7.4, 32.6, -5.6), (s * .45, .35, -1), 4, ROZ_S, SW_2, s * 14, gdzie_srodek="OczySrodkiG")
    # kita: trzy płatki i kwiat na końcu
    p, T, N_, S = uk[ODCINKI]
    for a, b, h in ((0, .25, 5.4), (.8, -.1, 4.4), (-.8, -.1, 4.4)):
        d = _norm(_plus(T, (S, a), (N_, b)))
        m.kolec("Ogon2", _plus(p, (T, -1)), S, d, 2.6, h, 2.4, ROZ_C if a else ROZ_S, 0)
    m.kwiat("Ogon2", _plus(p, ((0, .4, -2.1), 1)), (-.15, .3, -1), 3.6, ROZ_S, ZL, 12)
    # perła w łapach
    m.kosc("OczyPerla", "Tulow", neon=True)
    x0, y0, z0 = 0, 15.4, -13
    kr = lambda y, r: [(x0 + r * math.sin(math.radians(22.5 + 45 * i)), y0 + y, z0 + r * math.cos(math.radians(22.5 + 45 * i))) for i in range(8)]  # noqa: E731
    for (y1, r1), (y2, r2), b, c, bez in (((-4, 1.8), (-1.7, 3.8), SW_3, SW_3, ("g",)), ((-1.7, 3.8), (1.7, 3.8), SW_2, "FFC838", ("d", "g")), ((1.7, 3.8), (4, 1.8), SW_1, "FFE680", ("d",))):
        m.bryla_w("OczyPerla", [b, c], kr(y1, r1), kr(y2, r2), bez)
    for s in (-1, 1):
        m.rura("Tulow", [(s * 2, 9.4, -6.4), (s * 4.6, 8.8, -9), (s * 4.4, 11, -12.2)], [1.5, 1.4, 1.2], (SMOK,), konce=(False, False))
        m.skrzynka("Tulow", KOSC, (s * 3.7, 12, -13.2), ((1, 0, 0), (0, 1, 0)), (1.5, 1, 1.9))
        for z in (-14.8, -13.2, -11.6):
            m.skrzynka("Tulow", (KOSC, 1.4), (s * 4.3, 13.6, z), ((1, 0, 0), (0, 1, 0)), (.65, 1.1, .6), bez=(2,))
    return m.srodkuj(1).skaluj(.94)


def kapsula_smocza():
    """Czerwone łuski na wieku, zielone na misce, złoty pas i zamek; przy zamku kremowe obłoki, na wierzchu złota klamra, od dołu złota chmura"""
    def na_kuli(az, el, r):  # stopnie: az 0 z przodu, rośnie w lewo patrzącego; el nad równikiem
        a, e = math.radians(az), math.radians(el)
        return r * math.cos(e) * math.sin(a), 10 + r * math.sin(e), -r * math.cos(e) * math.cos(a)

    def rzad(k, ile, el0, el1, r0, r1, barwa, od):
        """rząd łusek jak dachówek: el0 górny brzeg (r0 od środka), el1 zwężony czubek (r1, wystaje)"""
        for i in range(ile):
            a, w = 360 * (i + od) / ile, 180 / ile * .97
            em, rm = el0 + (el1 - el0) * .5, (r0 + r1) / 2 + .1
            d = .25 if i % 2 else 0
            for t, q in enumerate(([(a - w, el0, r0), (a + w, el0, r0), (a + w, em, rm), (a - w, em, rm)], [(a - w, em, rm), (a + w, em, rm), (a + w * .55, el1, r1), (a - w * .55, el1, r1)])):
                Smocza.sc(m, k, [na_kuli(*e) for e in q], (barwa, 1.3 if t else 2.6), (0, 10, 0), d=d)  # nasada w cieniu łuski wyżej
            Smocza.sc(m, k, [na_kuli(a - w * .55, el1, r1), na_kuli(a + w * .55, el1, r1), na_kuli(a + w * .55, el1, r1 - .8), na_kuli(a - w * .55, el1, r1 - .8)], (barwa, 2.6), n=(0, -1, 0), d=.6)

    def ozdoby(m):
        O = ["...jjjj..", "..jjjjjj.", "..jddddj.", "..jdjjdj.", "..jdjddjj", "..jdjjjjj", "..jjjjjjj"]  # noqa: E741
        plaskie(m, "Uszy", [w[2:] for w in O], {"j": KOSC, "d": (KOSC, 4)}, 4, 17, -11, 2, lustro=True)
        m.klocek("Uszy", ZL, -2.8, 2.8, 18, 24, -3, 3)
        for s, z in ((1, 3), (-1, -3)):
            m.klocek("Uszy", (ZL, 1), -1.7, 1.7, 19.3, 22.7, *sorted((z, z + s * .7)))
            m.naklejka("Uszy", "przod", -.9, 21.9, -3.7, ["d"], {"d": (ZL, 4)}, 1.8) if s < 0 else None
            m.klocek("Uszy", ZL, *sorted((s * 2.8, s * 4.6)), 19.6, 22.4, -1.4, 1.4)
    m = wspolne(lambda x, y, z: (KARMIN, 3.6) if y > 10 else (SMOK, 3.6), (ZL, 2.4), ZL, KARMIN, (ZL, 2.6), ozdoby)
    # łuski zakrywają całą kulę, więc zewnętrznych ścianek kostek pod nimi nie ma; między łuskami widać ciemną skorupę z kilku ścianek
    m.bez["Gora"] = m.bez["Dol"] = lambda p, d: not kula(p[0] + d[0] + .5, p[1] + d[1] + .5, p[2] + d[2] + .5)
    for k, z, b in (("Gora", 1, KARMIN), ("Dol", -1, SMOK)):
        for e0, e1 in ((4, 34), (34, 62), (62, 90)):
            for i in range(12):
                Smocza.sc(m, k, [na_kuli(30 * a, z * e, 9.75) for a, e in ((i, e0), (i + 1, e0), (i + 1, e1), (i, e1))], (b, 3.9), (0, 10, 0))
    rzad("Gora", 14, 39, 10, 9.9, 10.4, KARMIN, 0)
    rzad("Gora", 12, 62, 33, 9.9, 10.6, KARMIN, .5)
    rzad("Gora", 8, 85, 56, 9.9, 10.8, KARMIN, 0)
    rzad("Dol", 14, -8, -38, 9.9, 10.4, SMOK, .5)
    rzad("Dol", 12, -31, -61, 9.8, 10.15, SMOK, 0)
    for r, w in enumerate(["......ggg.......", "gg...gg.gg....gg", ".gggg.g.ggg.ggg.", "...gggggg.ggg..."]):  # złota chmura od spodu
        c = 0
        while c < len(w):
            n = 1
            while c + n < len(w) and w[c + n] == w[c]:
                n += 1
            if w[c] == "g":
                a0, a1, e0, e1 = 48 - 6 * c, 48 - 6 * (c + n), -38 - 6 * r, -44 - 6 * r
                Smocza.sc(m, "Dol", [na_kuli(a0, e0, 10.4), na_kuli(a1, e0, 10.4), na_kuli(a1, e1, 10.4), na_kuli(a0, e1, 10.4)], (ZL, 1.6), (0, 10, 0))
            c += n
    return m


WSZYSTKIE = {"kapsula_smocza": kapsula_smocza, "karp": karp, "zuraw": zuraw, "malpa": malpa, "zolw": zolw, "ryu": ryu}
if __name__ == "__main__":
    for n_ in [q for q in sys.argv[1:] if q[:2] != "--"] or WSZYSTKIE:
        m_ = WSZYSTKIE[n_]()
        print(n_, zapisz(m_, n_) if n_ == "kapsula_smocza" else m_.zwierzak(n_), "trójkątów", "promień %.2f wys %.2f" % (m_.rozmiar()[2] * .8, m_.rozmiar()[1]), "części", sum(1 for k, _, _ in m_.kosci if m_.czworokaty(k)))
        if "--ile" in sys.argv:
            print("   ", {k: 2 * len(m_.czworokaty(k)) for k, _, _ in m_.kosci})
