# -*- coding: utf-8 -*-
"""Odcinek 6: pismo nowych głosów i zdania z własnym rysunkiem. Klatki słów pochodzą z ../nakladki_rozmowa.py, więc idą za głosem tak samo jak zwykłe napisy.
Bracia mają to samo pismo (Kanit kotka), tylko w przeciwnych barwach: rudy i dorosły kotek pomarańcz, czarny i dorosły Siódemka lodowy błękit; kociaki piszą odrobinę krzywo. Po samym napisie widać, kto jest kim po skoku w przeszłość.
Młody Nine to blade złoto Dziewiątki, kaczorek pisze jak komentator, którym kiedyś zostanie. Chóry: każda litera pismem kogo innego. Okrzyk strzału jest osobno, w nakladki_okrzyk.py."""
import math
import nakladki_nitka as N
import nakladki_pismo as P
import scenariusz as SC
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_os import CIECIA, drganie, glosno, los, od_do, wali
import nakladki_rozmowa as R
from nakladki_rozmowa import EJ, PISMO, WYJATKI, _poswiata, _st, osobno
from nakladki_serial import slowa, wklej_slowo
from nakladki_wspolne import japonski
Z = SC.ZD
POM, LOD, NOC, GR = (255, 128, 36), (96, 172, 255), (14, 18, 58), (12, 16, 62)  # pomarańcz rudego, lód czarnego, granat koszulek, granat Dziewiątki

P.STYLE.update({  # …a: akcent
    "r_siodemka": _st(BIEL, (214, 230, 255), [(0.045, LOD), (0.130, NOC)], 0.10), "r_siodemkaa": _st((214, 238, 255), (112, 186, 255), [(0.035, BIEL), (0.130, NOC)], 0.10),
    "r_czarny": _st(BIEL, (214, 230, 255), [(0.045, LOD), (0.130, NOC)], 0.35, 0.014, 1.3), "r_czarnya": _st((214, 238, 255), (112, 186, 255), [(0.035, BIEL), (0.130, NOC)], 0.35, 0.014, 1.3),
    "r_rudy": _st(BIEL, (255, 236, 214), [(0.045, POM), (0.130, TUSZ)], 0.35, 0.016, 1.6), "r_rudya": _st((255, 190, 104), (255, 132, 34), [(0.035, BIEL), (0.130, TUSZ)], 0.35, 0.016, 1.6),
    "r_mlody_nine": _st((255, 250, 228), (244, 220, 164), [(0.125, GR)], 0.0), "r_mlody_ninea": _st((255, 234, 150), (240, 184, 70), [(0.030, (255, 250, 224)), (0.140, GR)], 0.0),
    "r_kaczorek": _st(BIEL, (255, 244, 204), [(0.120, TUSZ)], 0.2, 0.012, 1.0), "r_kaczoreka": _st((255, 240, 110), (255, 200, 24), [(0.035, BIEL), (0.135, TUSZ)], 0.2, 0.012, 1.0),
    "r_szop": _st((244, 240, 232), (200, 192, 186), [(0.125, TUSZ)], 0.7, 0.020, 1.4), "r_szopa": _st((226, 214, 196), (166, 146, 130), [(0.030, BIEL), (0.135, TUSZ)], 0.7, 0.020, 1.4),
    "r_mamut": _st((226, 220, 232), (170, 158, 184), [(0.125, TUSZ)], 0.4), "r_glowa": _st((255, 232, 190), (232, 184, 128), [(0.125, TUSZ)], 0.3), "r_osmiornica": _st((226, 206, 255), (176, 140, 246), [(0.125, TUSZ)], 0.2),  # THE PUDDLES
    "r_cicho": _st((255, 250, 240), (224, 216, 238), [(0.120, TUSZ)], 0.3)})
PISMO.update(siodemka=("kanit", 0.045), czarny=("kanit", 0.045), rudy=("kanit", 0.045), bracia=("kanit", 0.045), mlody_nine=("abril", 0.050), kaczorek=("barlow", 0.045), szop=("reggae", 0.045), druzyna=("dela", 0.045), puddles=("pop", 0.050), nine_golab=("abril", 0.055),
             trybuny_a=("anton", 0.050), trybuny_b=("anton", 0.050), mamut=("dela", 0.0), glowa=("wisnia", 0.0), osmiornica=("pop", 0.0))
WYJATKI.update({
    "g003": dict(skala=1.6), "g030": dict(do=Z["paczka"]), "g040": dict(skala=1.04), "g042": dict(skala=1.3), "g048": dict(skala=0.9), "g049": dict(skala=1.12), "g071": dict(skala=1.7), "g101": dict(skala=1.9), "g102": dict(skala=1.12), "g104": dict(do=Z["GWIZDEK"])})
for _i in ("g017", "g022", "g023", "g052", "g054", "g074", "g087", "g096"): WYJATKI[_i] = dict(plansze=False)  # po nagraniu: osobna plansza stałaby krócej niż sekundę, więc drugie zdanie dopisuje się pod pierwszym i oba zostają do końca


_ULOZ, STOI, WLASNE = R._uloz, 18, ("g003", "g041", "g042", "g071", "g101", "g104")  # ile klatek ma stać ostatnie słowo; WLASNE: kwestie z własnym rytmem


@pam
def _uloz():  # dwie poprawki do wspólnego układu napisów
    w = _ULOZ()
    for q in w:
        q["gora"] = min(s["y"] - s["h"] for p in q["plansze"] for s in p["wiersze"][0])  # japońska linijka stoi nad najwyższym wierszem ze wszystkich plansz: zaczepiała o akcent, gdy ten był dopiero na drugiej
        for p in q["plansze"]:  # w szybkich zdaniach słowa wyprzedzają głos o ułamek sekundy, żeby ostatnie dało się przeczytać
            sl = [s for r in p["wiersze"] for s in r]; ost = max(s["f"] for s in sl); kon = p["do"]
            if q["id"] in WLASNE or kon - ost >= STOI or ost <= p["od"]: continue
            m = max(0.0, (kon - STOI - p["od"]) / (ost - p["od"]))
            for s in sl: s["f"] = p["od"] + round((s["f"] - p["od"]) * m)
    return w


R._uloz = _uloz


# ------------------------------------------------------------------ pomocnicy (jak w odcinku 5)
def _slowo(k, t, n, h, st, sw, X, Y, s=1.0, kryje=1.0, ziarno=3, kat=0.0, swieci=True, sy=None):  # jedno słowo z ciemną poświatą; X: środek, Y: linia pisma
    h = round(h); o, l, dx, dy, sz = P.slowo(t, n, h, st, ziarno, 0.0, sw)
    if swieci: g, gx, gy = _poswiata(t, n, h, st, sw); wklej_slowo(k, g, gx, gy, sz, h, X, Y, s, kryje, kat, sy)
    for d in (o, l): wklej_slowo(k, d, dx, dy, sz, h, X, Y, s, kryje, kat, sy)


def _jp(k, w, y, em=EJ, x=500, kryje=1.0, wyj=3):  # japońska linijka nad angielską
    ile = sum(f <= k.f for f in w["jk"])
    if w["jp"] and ile: wklej(k.ob, japonski(w["jp"], "mincho", em, "poziom", ile, 0.62), x, y, kryje=kryje * k.wyj(w["do"], wyj))


# ------------------------------------------------------------------ chóry: każda litera innym głosem
NASI, KALUZE = ("goryl", "pingwin", "pajeczyca", "golab", "mama", "dziewiatka", "goryl", "komentator"), ("mamut", "glowa", "osmiornica", "glowa", "glowa", "mamut")
_KRZYK = dict(mamut="r_mamut", glowa="r_glowa", osmiornica="r_osmiornica")


def chor(k, w, y, h, glosy, dl=1.1, sr=500, szer=868, smutny=False):  # słowa z głosu, litery po kolei od głosów z listy; wszyscy skaczą nie całkiem równo, smutni zwisają
    kr = k.wyj(w["do"], 4); gl = glosno(w["id"], k.f) or 0.4; s = slowa(w); m = []; nr = 0
    for q in s:
        for j, z in enumerate(q["t"]): g = glosy[nr % len(glosy)]; n = PISMO[g][0]; m.append((z, n, _KRZYK.get(g, "r_%sa" % g), q["f"] + dl * j, P.szer_slowa(z, n, h, 0.0), q is not s[0] and not j)); nr += 1
    odst = 0.085 * h; c = sum(q[4] for q in m) + odst * (len(m) - 1) + 0.30 * h * sum(q[5] for q in m); z0 = min(1, szer / c); x = sr - c * z0 / 2
    for i, (z, n, st, f, sz, nowe) in enumerate(m):
        x += 0.30 * h * z0 * nowe; e = k.f - f
        if e >= 0:
            if smutny: dy, ka, sk = 7 * math.sin(0.17 * k.f + 1.3 * i) + (0, 9, 3, 12, 5, 8)[i % 6] * min(1, e / 8), (-5, 4, -3, 7, -6, 3)[i % 6] * min(1, e / 6), 1 - 0.25 * math.exp(-0.5 * e)
            else: dy, ka, sk = -16 * gl * abs(math.sin(0.42 * k.f + 1.7 * i)) + (5, -4, 3, -6, 2, 4, -3)[i % 7], (3, -4, 2, 5, -3, 4, -2)[i % 7], wali(e, 0.45) * (1 + 0.03 * gl)
            _slowo(k, z, n, h * z0, st, 0.0, x + sz * z0 / 2, y + dy, sk, min(1, (e + 1) / (5 if smutny else 2)) * kr, 3 + i, ka)
        x += (sz + odst) * z0


@osobno("g003")
def brat(k, w): chor(k, w, 1394, 150, NASI); _jp(k, w, 1194)  # „BROTHER?!” cała drużyna


@osobno("g042")
def jeden(k, w): chor(k, w, 1388, 104, KALUZE, 1.6, smutny=True); _jp(k, w, 1240)  # „…IS ONE.” bardzo smutno


@osobno("g071")
def nic(k, w): chor(k, w, 1392, 132, ("dziewiatka", "golab"), 0.0); _jp(k, w, 1212)  # „NOTHING.”: jedna litera Dziewiątki, jedna gołębia, obaj w tej samej chwili


# ------------------------------------------------------------------ pojedyncze zdania
@osobno("g104")
def urwane(k, w):  # „IT WAS HIS SP—”: nie gaśnie, stoi w pełni aż do gwizdka, który przecina je w pół słowa
    if k.f < Z["GWIZDEK"]: R.kwestia(k, {**w, "do": w["do"] + 9, "plansze": [*w["plansze"][:-1], {**w["plansze"][-1], "do": w["plansze"][-1]["do"] + 9}]})


@osobno("g048")
def przez_zeby(k, w):  # „…THREAD.” w burzy: mały, drży z bólu; nitka cienka jak włos, a jednak trzyma
    q = slowa(w)[0]; e = k.f - w["od"]; kr = min(1, (e + 1) / 5) * k.wyj(w["do"], 4); h = 58; t = q["t"].replace("…", "..."); d = los(k.f // 2, 48).normal(size=2) * (0.7 + 1.6 * glosno("g048", k.f)); sz = P.szer_slowa(t, "anton", h, 0.09); x, y = 500 + d[0], 1392 + d[1]
    u = min(1, (e + 1) / 8); lin = [dict(pkt=[(500 - 400 * u, 1366), (500 - 180 * u, 1364 + d[1]), (500, y - h * 0.46), (500 + 180 * u, 1364 - d[1]), (500 + 400 * u, 1366)], gr=5)]; N.rysuj_nitki(k, lin, kr, ob=2.5)
    _slowo(k, t, "anton", h, "r_cicho", 0.09, x, y, 1.0, kr); _jp(k, w, 1300, 36)


@osobno("g101")
def balon(k, w):  # „MMMMMH!!” z zatkanym dziobem: litery puchną jak on
    q = slowa(w)[0]; e = k.f - q["f"]
    if e < 0: return
    n, sw = PISMO["pingwin"]; t = q["t"]; u = min(1.0, (e + 1) / max(6, w["koniec"] - q["f"])); gl = glosno("g101", k.f) or 0.5; m = [(z, P.szer_slowa(z, n, 100, 0.0)) for z in t]; c = sum(s for _, s in m) + 10 * (len(m) - 1); h = min(118, 100 * 860 / c); x = 500 - c * h / 200
    for i, (z, sz) in enumerate(m):
        X = x + sz * h / 200; d = los(k.f // 2, i, 101).normal(size=2) * 2.2 * u; s = 0.80 + 0.34 * u * math.sin(math.pi * (i + 0.5) / len(m)) + 0.03 * gl; _slowo(k, z, n, h, "r_pingwina", 0.0, X + d[0], 1392 + d[1], s, min(1, (e + 1) / 3) * k.wyj(w["do"], 3), 3 + i, 0.0, True, s * (1 + 0.10 * u)); x += (sz + 10) * h / 100
    _jp(k, w, 1216)


MIG = min(c for c in CIECIA if c > Z["mig"] + 3)


@od_do(Z["mig"] + 3, MIG, 4.9)
def uzyj(k):  # notes6, mignięcie z odcinka 1: gołąb rzuca notatnik, a na dole stoi ten sam napis co wtedy (kwestia g09, bez nowego głosu)
    e = k.f - Z["mig"] - 3; n, sw = PISMO["golab"]; h = 1.12 * R.H0; sl = [(t, P.szer_slowa(t, n, h, sw)) for t in ("USE", "IT.")]; x = 500 - (sum(s for _, s in sl) + 0.36 * h) / 2
    for i, (t, sz) in enumerate(sl):
        q = e - 4 * i
        if q >= 0: _slowo(k, t, n, h, "r_golab", sw, x + sz / 2, 1400, 1 - 0.05 * max(0, 3 - q) / 3, min(1, (q + 1) / 3))
        x += sz + 0.36 * h
    wklej(k.ob, japonski("使え。", "mincho", EJ, "poziom", min(3, 1 + e // 2), 0.62), 500, 1400 - h - 16 - EJ * 0.5)
