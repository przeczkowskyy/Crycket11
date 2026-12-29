# -*- coding: utf-8 -*-
"""Odcinek 6: dźwięki napisane na obrazie. Mało i tylko tam, gdzie coś mówią: chlup w obiektyw, plask, trzask, który mógł być patykiem, i pof, które przez jeden montaż dorasta do BUM. Japońskie słowo, pod nim małe angielskie.
W szalik6, sam6 i miski6 nie ma nic. W przeszłości słowa są białe, granatowe i błękitne, nigdy czerwone.
Klatki ze zdarzeń scenariusza. Miejsca: póki sceny nie ma, zapasowe (te z rozdziału „DLA AUTORÓW SCEN”); gdy jest, słowo samo staje przy piłce, dziobie albo głowie (../nakladki_miejsca.py). Cięcie zawsze zabiera słowo ze sobą."""
import math
import nakladki_miejsca as M
import nakladki_pismo as P
import nakladki_tusz as T
import scenariusz as SC
from nakladki_ciecia import po_cieciu
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_os import CIECIA, hop, od_do, wali
from nakladki_rozmowa import _st
from nakladki_serial import wklej_slowo
Z, R = SC.ZD, P.rzad
P.STYLE["r_ang"] = _st(BIEL, (222, 220, 240), [(0.16, TUSZ)], 0.3, 0.012, 1.0)
WODA = (150, 206, 255)
P.DZWIEKI["chlup"] = dict(g=BIEL, d=(170, 204, 246), kr=TUSZ, r=0.030, zew=[(0.050, TUSZ), (0.074, WODA)], bryla=(0.02, 0.07), nier=2.0, raster=True)  # jak „huk”, tylko zamiast czerwieni woda
P.DZWIEKI["bum"] = dict(g=BIEL, d=(196, 214, 255), kr=TUSZ, r=0.030, zew=[(0.052, TUSZ), (0.076, (112, 186, 255))], bryla=(0.03, 0.09), nier=1.5, raster=True)


# ------------------------------------------------------------------ gdzie na kadrze
@pam
def rzecz(scena, wzor, f, zapas, dx=0.0, dy=0.0, r0=0.0):  # obok części sceny: przesunięcie w pikselach i w jej promieniach (r0); pole: tylko gdy jest w kadrze
    q = M.gdzie(scena, wzor, round(f), None); return (q[0] + dx, q[1] + dy - r0 * min(q[2], 260)) if q and q[2] < 900 and 0 < q[0] < 1080 and 100 < q[1] < 1850 else zapas


def pilka(scena, f, zapas, dx=0.0): return rzecz(scena, "/Pilka", f, zapas, dx, -70, 1.0)


# ------------------------------------------------------------------ jedno słowo
def slowko(kiedy, ile, miejsce, tekst, font, em, uk, styl="maly", ang="", ah=0, adx=0.0, ady=None, kol=4.5, **o):
    """miejsce: (x, y) albo funkcja bez argumentów; ang: małe angielskie słowo pod spodem, ah: jego wysokość, adx, ady: przesunięcie od środka japońskiego; o: reszta dla Klatka.dz"""
    a = round(kiedy); ile = min([c - a for c in CIECIA if c > a + 3] + [ile]); h = ah or max(30, round(0.30 * em)); dy = 0.62 * em + 0.62 * h if ady is None else ady

    @od_do(a, a + ile, kol)
    def rysuj(k):
        if po_cieciu(k.scena, a + 3, k.f): return
        x, y = miejsce() if callable(miejsce) else miejsce; k.dz(a, a + ile, x, y, tekst, font, em, uk, styl, **{"za": False, **o}); e = k.f - a - 2
        if ang and e >= 0:
            q, l, ox, oy, sz = P.slowo(ang, "wisnia", h, "r_ang", 3, 0.0, 0.06); X, Y = min(max(x + adx, 64 + sz / 2), 936 - sz / 2), min(y + dy + 0.5 * h, 1412); d = o.get("dryf", (0, 0))
            for w in (q, l): wklej_slowo(k, w, ox, oy, sz, h, X + d[0] * (e + 2), Y + d[1] * (e + 2), hop(e, 0.4), k.wyj(a + ile, 2), -0.5 * o.get("kat", 0.0))


# ------------------------------------------------------------------ błoto
B6 = SC.SCENY["bloto6"]; slowko(Z["CHLUP"], B6["ujecia"][1], (500, 850), "バシャァッ", "dela", 212, R(5, 1.08, 0.74, 9, 0.84, 0.10, obr=-4, z=2), "chlup", "splash", 62, 190, 210, wej="bum", sila=0.45, kat=-3)
T6 = SC.SCENY["trener6"]; _KON = T6["od"] + T6["ujecia"][1]


@pam
def _kropla(f):  # po prawej od kropli, pod okiem: dziób i twarz gołębia zostają odkryte
    q = M.gdzie("trener6", r"/golab\w*/(BC_)?Dziob$", f, None); return (min(q[0] + 0.55 * q[2] + 150, 800), q[1] + 0.9 * q[2]) if q else (760, 760)


for (_em, _a), _f in zip(((92, "drip"), (92, ""), (60, "")), range(Z["kap"], _KON - 3, 12)):  # kap, kap, kap: tylko pod pierwszą kroplą jest angielskie, trzecia jest już daleko
    slowko(_f, 11, lambda f=_f: _kropla(f), "ぽた", "potta", _em, R(2, 1.0, 0.86, -40, 0.92), "maly", _a, 46, 44, 1.1 * _em, wej="hop", sila=0.7, dryf=(0.0, 1.6), kat=4)
K6 = SC.SCENY["kartka6"]; slowko(Z["plask"], K6["ujecia"][1], (716, 350), "ぺちっ", "dela", 128, R(3, 1.06, 0.74, 10, 0.90, 0.06, z=4), "maly", "splat", 42, 40, wej="bum", sila=0.6, kat=6)
slowko(Z["plaskA"], 30, (290, 748), "べちゃっ", "dela", 156, R(4, 1.10, 0.70, -8, 0.86, 0.10, z=5), "maly", "splat", 50, 60, wej="bum", sila=0.6, kat=-4)
slowko(Z["TRZASK"], 30, (300, 830), "パキッ", "reka", 72, R(3, 1.0, 0.8, 14, 0.86, 0.05, z=6), "cichy", "snap", 30, 34, wej="bum", sila=0.25)  # malutkie i cienkie: może to patyk


# ------------------------------------------------------------------ trening: od „pof” do BUM
slowko(Z["pofT"], 14, lambda: pilka("trening6", Z["pofT"], (520, 760), 40), "ぽふ", "potta", 62, R(2, 1.0, 0.9, 8, 0.92), "maly", "pof", 32, 40, kat=6, wej="hop", sila=0.8)
_ROSNIE = (("ぽふ", "potta", 70, "pof"), ("ぽふ", "potta", 82, ""), ("ぱふっ", "potta", 94, "paf"), ("ぱふっ", "potta", 108, ""), ("バフッ", "dela", 118, "PAF"), ("バフッ", "dela", 134, ""), ("バンッ", "dela", 154, "BAM"), ("バンッ", "dela", 176, ""))
for _i, (_f, (_t, _fo, _em, _a)) in enumerate(zip(SC.SERIA, _ROSNIE)):
    _nast = SC.SERIA[_i + 1] if _i + 1 < len(SC.SERIA) else Z["BUM"]; _x, _y = (330, 670) if _i % 2 else (610, 740 - 18 * _i)
    slowko(_f, min(14, _nast - _f), lambda f=_f, x=_x, y=_y: pilka("trening6", f, (x, y), 60), _t, _fo, _em, R(len(_t), 1.04, 0.78, 8, 0.90, 0.04, z=_i), "maly", _a, round(0.34 * _em), 0.4 * _em, wej="hop" if _i < 4 else "bum", sila=0.6, kat=(-6, 7)[_i % 2])
slowko(Z["BUM"], SC.SCENY["trening6"]["do"] - Z["BUM"], (500, 500), "ドォォン", "dela", 250, R(4, 1.10, 0.86, 7, 0.86, 0.08, obr=-3, z=8), "bum", "BOOM", 110, 210, 238, wej="bum", sila=0.42, drzy=2.5)


# ------------------------------------------------------------------ dach: malutkie kroki po okręgu
D6 = SC.SCENY["druga_strona"]; _KON2 = D6["od"] + D6["ujecia"][1]; _KROKI = range(Z["tup"], _KON2 - 3, 5)
for _i, _f in enumerate(_KROKI):
    _a = math.radians(-28 + 236 * _i / max(1, len(_KROKI) - 1)); slowko(_f, 10, lambda f=_f, a=_a, i=_i: rzecz("druga_strona", r"/pisklak\w*/(BC_)?Glowa$", f, (500 + 300 * math.cos(a), 720 - 260 * math.sin(a)), 34 - 68 * (i % 2), -30), "とて", "potta", 34, R(2, 1.0, 0.9, 6, 0.9), "maly", "tap" if _i in (0, 3) else "", 26, 0, 40, wej="hop", sila=0.6, dryf=(0.0, -0.8), kat=(8, -8)[_i % 2])


# ------------------------------------------------------------------ gwizdek przecina zdanie w pół słowa
@pam
def _swist(cale):  # jedno poziome cięcie granatowym pędzlem, z którego wychodzi białe słowo; w pierwszej klatce dopiero wpada
    pkt = ((-60, 20, 40), (300, 0, 150), (760, -14, 196), (1140, -40, 120)) if cale else ((-60, 20, 40), (240, 2, 120), (620, -12, 60)); a, _, x, y = T.pociagniecie(pkt, 6, 0.55, 0.3, 0.5, S=1); return P.zloz([(P.obwodka(P.zapas(a, 12), 7), WODA), (P.zapas(a, 12), TUSZ)]), x - 12, y - 12


@od_do(Z["GWIZDEK"], SC.SCENY["gwizdek6"]["do"], 5)
def gwizdek(k):
    e = k.f - Z["GWIZDEK"]; d, x, y = _swist(e >= 1); wklej(k.ob, d, x, 1300 + y, trzymaj=(0, 0))
    if e >= 1: b, ax, ay = P.dzwiek("ピーーッ", "dela", 176, R(4, 1.06, 0.80, 2, 0.92, z=9), "bum", 5); wklej(k.ob, b, 500, 1290, wali(e - 1, 0.3), kat=2, trzymaj=(ax / b.shape[1], ay / b.shape[0]))
