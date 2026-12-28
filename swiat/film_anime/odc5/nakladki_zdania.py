# -*- coding: utf-8 -*-
"""Odcinek 5: pismo nowych głosów i zdania z własnym rysunkiem. Klatki słów pochodzą z ../nakladki_rozmowa.py, więc idą za głosem tak samo jak zwykłe napisy.
Nowe głosy: smok przez megafon (ciemne litery w pierścieniu ognia, trzask głośnika przesuwa ich paski), prawdziwy mały smok (małe i miękkie), leniwiec (litery opadają jedna po drugiej), kosmita (galaretka i bąbelki), tygrysica, chór (każda litera pismem kogo innego).
Tytuł wraca trzy razy tym samym pismem i w tym samym układzie, a oba „E” w „SEE” mają oczy: obelga (g01, patrzą ponad głową), plan kotka (g24, zamknięte), strach (g27, latają na boki), na końcu „I SEE YOU!” (g30, otwarte, a „CAN'T” odpada).
W scenach „czern” kwestie są w ledwo widocznych dymkach barwy oczu mówiącego; oczy mówiącego wyglądają zza dymku, a ogonek pokazuje, skąd słychać głos."""
import math
import cv2
import numpy as np
import chwile as C
import nakladki_miejsca as M
import nakladki_oczy as E
import nakladki_pismo as P
import scenariusz as SC
from nakladki_ciecia import ciecia
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_os import drganie, gladko, glosno, los, wali, zwalnia
from nakladki_rozmowa import EJ, PISMO, WYJATKI, _poswiata, _st, kwestie, osobno
from nakladki_serial import slowa, wklej_slowo
from nakladki_wspolne import japonski
Z = SC.ZD; G = {g["id"]: g for g in SC.GLOSY}
OGIEN, JOGIEN, NOC, SLIWA = (255, 190, 56), (255, 238, 178), (9, 5, 22), (38, 20, 82)  # pierścień zaćmienia, jego jasny brzeg, czerń dookoła, obwódka małego smoka

P.STYLE.update({
    "r_smok_wielki": _st((56, 24, 98), (26, 10, 54), [(0.062, OGIEN), (0.150, NOC)], 0.4), "r_smok_wielkia": _st((74, 24, 84), (32, 8, 48), [(0.030, JOGIEN), (0.080, (255, 158, 44)), (0.172, NOC)], 0.4),
    "r_smok": _st((244, 236, 255), (212, 194, 255), [(0.125, SLIWA)], 0.3, 0.010, 0.8), "r_smoka": _st((255, 226, 140), (255, 168, 74), [(0.125, SLIWA)], 0.3, 0.010, 0.8),
    "r_leniwiec": _st((226, 234, 255), (156, 178, 252), [(0.125, (22, 28, 84))], 0.3), "r_leniwieca": _st((255, 226, 136), (255, 178, 56), [(0.125, (22, 28, 84))], 0.3),
    "r_ufoludek": _st((232, 255, 206), (138, 232, 112), [(0.125, (8, 58, 62))], 0.1), "r_ufoludeka": _st((190, 255, 120), (72, 208, 96), [(0.125, (8, 58, 62))], 0.1),
    "r_tygrys": _st((250, 236, 255), (206, 164, 255), [(0.125, (30, 16, 88))], 0.0), "r_tygrysa": _st((255, 214, 250), (190, 116, 255), [(0.030, (255, 246, 214)), (0.140, (30, 16, 88))], 0.0),
    "r_druzyna": _st(BIEL, (255, 226, 214), [(0.120, TUSZ)], 0.2), "r_druzynaa": _st((255, 92, 88), (222, 34, 48), [(0.035, BIEL), (0.135, TUSZ)], 0.2),
    "z_dwa": _st((255, 238, 130), (255, 176, 30), [(0.030, BIEL), (0.110, TUSZ)], 0.2), "z_jeden": _st(BIEL, (226, 244, 204), [(0.100, TUSZ)], 0.2),
    "z_widze": _st((255, 252, 236), (255, 226, 160), [(0.030, BIEL), (0.115, TUSZ)], 0.2), "z_widzea": _st((255, 236, 118), (255, 196, 52), [(0.030, BIEL), (0.115, TUSZ)], 0.2),
    "z_ty": _st((255, 246, 206), (255, 196, 92), [(0.110, (74, 30, 60))], 0.2)})
PISMO.update(smok_wielki=("anton", 0.055), smok=("daruma", 0.055), leniwiec=("potta", 0.070), ufoludek=("wisnia", 0.065), tygrys=("rozha", 0.055), druzyna=("dela", 0.045))
WYJATKI.update({
    "g01": dict(do=(C.do("g01") + C.od("g02")) // 4 * 2),  # scena tnie w połowie ciszy między g01 i g02
    "g03": dict(skala=1.75), "g12": dict(skala=1.70, plansze=False), "g18": dict(skala=1.70, do=Z["CIEMNO"] + 3),  # olbrzym mówi największymi literami w filmie
    "g04": dict(skala=1.19), "g13": dict(skala=1.15, do=Z["TYTAN"] - 1), "g15": dict(do=Z["ZYCIA"] + 1), "g36": dict(skala=1.25), "g40": dict(skala=1.55), "g41": dict(skala=1.50), "g43": dict(skala=1.33, do=Z["LWY"] - 1), "g44": dict(skala=1.10), "g37": dict(skala=1.20),
    "g28": dict(skala=0.95), "g29": dict(skala=0.95), "g31": dict(skala=0.92), "g33": dict(skala=0.95), "g46": dict(skala=1.05),
    "g51": dict(plansze=False), "g52": dict(skala=0.90)})
Y_POJ = 1146  # linia pisma, gdy na dole stoi panel obrońcy: napis mieści się nad jego krawędzią i na prawo od godła
for _i, _s in (("g08", 1.0), ("g09", 1.0), ("g10", 0.80), ("g14", 0.92), ("g16", 0.90), ("g17", 1.0)): WYJATKI.setdefault(_i, {}).update(x=540, y=Y_POJ, szer=720, skala=_s)


# ------------------------------------------------------------------ pomocnicy
def _slowo(k, t, n, h, st, sw, X, Y, s=1.0, kryje=1.0, ziarno=3, kat=0.0, swieci=True):  # jedno słowo z ciemną poświatą; X: środek, Y: linia pisma
    h = round(h); o, l, dx, dy, sz = P.slowo(t, n, h, st, ziarno, 0.0, sw)
    if swieci: g, gx, gy = _poswiata(t, n, h, st, sw); wklej_slowo(k, g, gx, gy, sz, h, X, Y, s, kryje, kat)
    for d in (o, l): wklej_slowo(k, d, dx, dy, sz, h, X, Y, s, kryje, kat)


def _jp(k, w, y, em=EJ, x=500, kryje=1.0, barwa=None, wyj=3):  # japońska linijka nad angielską
    ile = sum(f <= k.f for f in w["jk"])
    if w["jp"] and ile: wklej(k.ob, japonski(w["jp"], "mincho", em, "poziom", ile, 0.62) if barwa is None else _japonski(w["jp"], em, ile, barwa), x, y, kryje=kryje * k.wyj(w["do"], wyj))


class Bufor:  # przezroczysty pas kadru, na który pisze się jak na klatkę: potem można go pociąć na paski albo zgasić w całości
    def __init__(b, y0, y1): b.y0 = y0; b.ob = np.zeros((y1 - y0, 1080, 3), np.uint8); b.a = np.zeros_like(b.ob)

    def wklej(b, d, x, y, sx=1.0, sy=None, kat=0.0, kryje=1.0, trzymaj=(0.5, 0.5)):
        wklej(b.ob, d, x, y - b.y0, sx, sy, kat, kryje, trzymaj=trzymaj); wklej(b.a, np.repeat(d[..., 3:], 4, 2), x, y - b.y0, sx, sy, kat, kryje, trzymaj=trzymaj)

    def slowo(b, t, n, h, st, sw, X, Y, s=1.0, kryje=1.0, ziarno=3, kat=0.0):
        h = round(h); o, l, dx, dy, sz = P.slowo(t, n, h, st, ziarno, 0.0, sw)
        for d in (o, l): b.wklej(d, X, Y - h / 2, s, None, kat, kryje, ((sz / 2 - dx) / d.shape[1], (-h / 2 - dy) / d.shape[0]))

    def gotowe(b): return np.dstack([b.ob, b.a[..., 0]])


def trzask(d, f, sila):  # trzask głośnika: paski liter uskakują na boki, przy najgłośniejszych sylabach mocniej; co dwie klatki inaczej
    if sila < 0.12: return d
    d = d.copy(); q = los(f // 2, 505); h = d.shape[0]; y, x = np.flatnonzero(d[..., 3].any(1)), None
    if not len(y): return d
    for _ in range(int(1 + 5 * sila)):
        a = int(q.integers(y[0], y[-1] + 1)); g = int(q.integers(5, 26)); x = int(round(q.normal() * 15 * sila)); d[a:min(h, a + g)] = np.roll(d[a:min(h, a + g)], x, 1)
    return d


def korona(k, d, y0, sila, barwa=(255, 132, 40)):  # poświata korony słonecznej dookoła ciemnych liter
    m = cv2.resize(d[..., 3], None, fx=0.25, fy=0.25, interpolation=cv2.INTER_AREA); m = cv2.GaussianBlur(cv2.copyMakeBorder(m, 14, 14, 0, 0, cv2.BORDER_CONSTANT), (0, 0), 7); m = cv2.resize(m, (1080, m.shape[0] * 4), interpolation=cv2.INTER_LINEAR)
    a = y0 - 56; c = max(0, -a); m = m[c:]; a += c; m = m[:max(0, 1920 - a)]; wklej(k.ob, P.zloz([((m * 0.62 * sila).astype(np.uint8), barwa)]), 0, a, trzymaj=(0, 0))


# ------------------------------------------------------------------ smok przez megafon
def _glosnik(k, w, B, kr, sila=1.0):  # gotowe litery olbrzyma na klatkę: korona, trzask, zniknięcie
    gl = glosno(w["id"], k.f) * sila; d = trzask(B.gotowe(), k.f, gl); korona(k, d, B.y0, (0.55 + 0.45 * gl) * kr)
    dx, dy = (los(k.f, 9).normal(size=2) * 3.2 * gl) if gl > 0.3 else (0, 0); wklej(k.ob, d, dx, B.y0 + dy, kryje=kr, trzymaj=(0, 0)); _szum(k, d, B.y0, gl * kr)


def _szum(k, d, y0, sila):  # iskry głośnika: krótkie kreski przy brzegach liter
    if sila < 0.25: return
    x = np.flatnonzero(d[..., 3].any(0)); y = np.flatnonzero(d[..., 3].any(1)); q = los(k.f // 2, 77)
    if not len(x): return
    for _ in range(int(9 * sila)):
        a, b = int(q.uniform(x[0] - 26, x[-1] + 26)), int(y0 + q.uniform(y[0] - 10, y[-1] + 10)); c, g = int(q.uniform(8, 34)), int(q.choice((3, 4, 6))); a, b = max(0, min(1080 - c, a)), max(0, min(1920 - g, b)); k.ob[b:b + g, a:a + c] = (np.float32(k.ob[b:b + g, a:a + c]) * 0.35 + np.float32(OGIEN) * 0.65).astype(np.uint8)


def wielki(k, w):  # zwykłe zdania olbrzyma: słowa spadają z góry i osiadają z hukiem
    n, sw = PISMO["smok_wielki"]; kr = k.wyj(w["do"], 3); gora = w["gora"]
    for p in w["plansze"]:
        if not p["od"] <= k.f < p["do"]: continue
        B = Bufor(int(gora) - 90, 1520)
        for q in (q for r in p["wiersze"] for q in r):
            e = k.f - q["f"]
            if e >= 0: B.slowo(q["t"], n, q["h"], q["st"], sw, q["x"] + q["sz"] / 2, q["y"], wali(e, 0.42), min(1, (e + 1) / 2))
        _glosnik(k, w, B, kr if p["do"] == w["do"] else 1.0)
    _jp(k, w, gora - 20 - EJ * 0.5, x=w["x"])


def _gasna(k, w):  # „…LIGHTS OUT.”: razem z pierścieniem na niebie gasną litery, jedna po drugiej, i zostaje po nich czerń
    e = k.f - (Z["CIEMNO"] - 6)
    if e < 0: return wielki(k, w)
    n, sw = PISMO["smok_wielki"]; B = Bufor(int(w["gora"]) - 90, 1520); lit = [(q, i, z) for r in w["plansze"][-1]["wiersze"] for q in r for i, z in enumerate(q["t"])]
    for nr, (q, i, z) in enumerate(lit):
        u, _ = P.uloz(q["t"], n, 400, sw); x = u[i][1] * q["h"] / 400 / P._duza(n); g, a, _, _ = P.glif(n, z, 400); c = P.szer_slowa(z, n, q["h"], sw); x += a * q["h"] / 400 / P._duza(n)
        if e < 9 * nr / len(lit): B.slowo(z, n, q["h"], q["st"], 0.0, q["x"] + x + c / 2, q["y"])
    if B.a.any(): _glosnik(k, w, B, 1.0, 0.0)


for _i in ("g03", "g12"): osobno(_i)(wielki)
osobno("g18")(_gasna)


# ------------------------------------------------------------------ tytuł, który wraca: dwa wiersze Antonem, oczy w „SEE”
def wiersz_tytulu(slowa_, h, sw=0.055, odst=0.30):  # [(tekst, …)] → [(tekst, …, x środka od środka wiersza, szerokość)], szerokość wiersza
    m = [P.szer_slowa(q[0], "anton", h, sw) for q in slowa_]; c = sum(m) + odst * h * (len(m) - 1); x = -c / 2; w = []
    for q, a in zip(slowa_, m): w.append((*q, x + a / 2, a)); x += a + odst * h
    return w, c


@pam
def _miejsca_e(t, h, sw):  # środki liter E w słowie: [x od lewego końca słowa]
    u, _ = P.uloz(t, "anton", 400, sw); s = h / 400 / P._duza("anton"); g, a, _, _ = P.glif("anton", "E", 400); return [(x + a + g.shape[1] * 0.54) * s for z, x in u if z == "E"]


def oczy_see(B, t, h, X, Y, sz, typ, kr, otw, patrz, s=1.0, kryje=1.0, sw=0.055, tlo=NOC, jasno=1.0):  # para oczu na dwóch pierwszych „E” słowa; tlo: barwa plamy pod okiem, która zakrywa środkową kreskę litery
    for x, bok in zip(_miejsca_e(t, h, sw)[:2], (1, -1)):
        xx, yy = X + (x - sz / 2) * s, Y - h / 2 - 0 * s
        if tlo is not None: d = _plama(round(kr * 5.4), round(kr * 4.8), tlo); B.wklej(d, xx, yy, s, kryje=kryje)
        B.wklej(E.oko(typ, kr, bok, round(max(0.06, otw) * 16) / 16, *(round(q * 4) / 4 for q in patrz), jasno=jasno), xx, yy, s, kryje=kryje)


@pam
def _plama(rx, ry, b): m = np.zeros((2 * ry + 7, 2 * rx + 7), np.uint8); cv2.ellipse(m, (rx + 3, ry + 3), (rx, ry), 0, 0, 360, 255, -1, cv2.LINE_AA); return P.zloz([(m, b)])


class Kadr:  # klatka filmu z tym samym interfejsem co Bufor
    def __init__(b, k): b.k = k

    def wklej(b, d, x, y, sx=1.0, sy=None, kat=0.0, kryje=1.0, trzymaj=(0.5, 0.5)): wklej(b.k.ob, d, x, y, sx, sy, kat, kryje, trzymaj=trzymaj)

    def slowo(b, t, n, h, st, sw, X, Y, s=1.0, kryje=1.0, ziarno=3, kat=0.0): _slowo(b.k, t, n, h, st, sw, X, Y, s, kryje, ziarno, kat)


Y1, Y2, HT = 1222, 1400, 152  # linie pisma obu wierszy i wysokość liter powtarzanego tytułu


def tytulem(k, w, B, wiersze, od, oczy, zrodlo=None, h=HT, X=500, Y=(Y1, Y2), sila=0.36, kryje=1.0):
    """wiersze: dwa razy [(tekst, klatka wejścia, styl)]; oczy: (typ, kratka, otwarcie, (patrz x, y), jasność, barwa plamy); zrodlo: (x, y), z którego wylatują słowa"""
    for r, y in zip(wiersze, Y):
        for t, f, st, x, sz in wiersz_tytulu(r, h)[0]:
            e = k.f - f
            if e < 0: continue
            XX, YY, s = X + x, y, wali(e, sila)
            if zrodlo and e < 5: u = zwalnia((e + 1) / 5, 2.2); XX, YY, s = zrodlo[0] + (XX - zrodlo[0]) * u, zrodlo[1] + (y - zrodlo[1]) * u, 0.12 + 0.95 * u
            B.slowo(t, "anton", h, st, 0.055, XX, YY, s, kryje * min(1, (e + 1) / 2))
            if t.startswith("SEE") and (e >= 5 or not zrodlo): oczy_see(B, t, h, XX, YY, sz, *oczy[:4], s, kryje * min(1, (e + 1) / 3), tlo=oczy[5], jasno=oczy[4])


def _f(w, tekst):  # klatka wejścia słowa z głosu
    return next(q["f"] for q in slowa(w) if q["t"].strip("….,!?") == tekst)


@osobno("g01")
def obelga(k, w):  # „WHO'S THERE?”, a potem pierwszy raz tytuł; złote oczy w „SEE” patrzą wysoko nad naszymi głowami
    p1, p2 = w["plansze"][0], w["plansze"][-1]; kr = k.wyj(w["do"], 3); n, sw = PISMO["smok_wielki"]
    if k.f < p2["od"]:
        B = Bufor(1150, 1520); t = [(q["t"], q["f"], q["st"]) for q in slowa(w) if q["f"] < p2["od"]]
        for t_, f, st, x, sz in wiersz_tytulu(t, 118)[0]:
            if k.f >= f: B.slowo(t_, n, 118, st, sw, 500 + x, 1392, wali(k.f - f, 0.42), min(1, (k.f - f + 1) / 2))
        _glosnik(k, w, B, 1.0); return _jp(k, w, 1218)
    a, b = _f(w, "CAN'T"), _f(w, "SEE"); B = Bufor(960, 1540); e = k.f - b
    tytulem(k, w, B, ([("I", p2["od"], "r_smok_wielki"), ("CAN'T", a, "r_smok_wielkia")], [("SEE", b, "r_smok_wielkia"), ("YOU.", _f(w, "YOU"), "r_smok_wielki")]), p2["od"], ("smok", 7.0, 0.62 if e < 14 else 0.50, (0.0, 1.0), 1.0, NOC), kryje=1.0)
    _glosnik(k, w, B, kr); _jp(k, w, 1022)


@osobno("g27")
def strach(k, w):  # to samo zdanie, ale litery wylatują z megafonu, a oczy w „SEE” latają na boki
    a, b, c = _f(w, "CAN'T"), _f(w, "SEE"), _f(w, "ANYONE"); B = Bufor(760, 1540); kr = k.wyj(w["do"], 3); x, y, _ = M.gdzie("lampa", "Megafon", k.f, (540, 860, 60)); q = k.f - b
    patrz = ((-1.0, 0.5), (1.0, 0.25), (-1.0, -0.5), (1.0, 0.5), (0.0, 1.0), (1.0, -0.25))[q // 5 % 6] if q >= 5 else (0.0, 0.0)
    tytulem(k, w, B, ([("I", slowa(w)[0]["f"], "r_smok_wielki"), ("CAN'T", a, "r_smok_wielkia")], [("SEE", b, "r_smok_wielkia"), ("ANYONE!", c, "r_smok_wielki")]), w["od"], ("smok", 6.6, 1.0, patrz, 1.0, NOC), (x, y), h=140, Y=(1234, 1400))
    _glosnik(k, w, B, kr, 0.8); _jp(k, w, 1046)


@osobno("g30")
def widze(k, w):  # ten sam tytuł, z którego odpada „CAN'T”: „I” zeskakuje do dolnego wiersza i zdanie staje w jednej linii
    s = slowa(w); f0, f1, f2 = (q["f"] for q in s[:3]); kr = k.wyj(w["do"], 3); e = k.f - f0; h = HT; K = Kadr(k); r1, _ = wiersz_tytulu([("I",), ("CAN'T",)], h); XI, XC = 500 + r1[0][1], 500 + r1[1][1]; dol = max(0, k.f - f1 + 1)
    r2 = wiersz_tytulu([("I", f0, "z_widze"), ("SEE", f1, "z_widzea"), ("YOU!", f2, "z_widzea")], h)[0]; u = min(1, max(0, dol - 1) / 7); lad = max(0, dol - 8)
    if e >= 0:
        if dol < 13: t = dol; K.slowo("CAN'T", "anton", h, "r_smok_wielki", 0.055, XC + 9 * t, Y1 + 1.6 * t * t, 1.0, min(1, (e + 1) / 2) * min(1, (13 - t) / 5), 3, -5.5 * t)
        yy = Y1 + (Y2 - Y1) * u * u - 34 * math.sin(math.pi * u) - (20 * math.exp(-lad / 2.4) * abs(math.sin(lad * 0.9)) if u >= 1 else 0); K.slowo("I", "anton", h, "z_widze", 0.055, XI + (500 + r2[0][3] - XI) * gladko(u), yy, wali(e, 0.36), min(1, (e + 1) / 2) * kr)
    for t, f, st, x, sz in r2[1:]:
        q = k.f - f
        if q < 0: continue
        gl = glosno("g30", k.f); z = wali(q, 0.40) * (1 + 0.03 * gl); K.slowo(t, "anton", h, st, 0.055, 500 + x, Y2, z, min(1, (q + 1) / 2) * kr)
        if t == "SEE":
            oczy_see(K, t, h, 500 + x, Y2, sz, "pisklak", 9.4, 1.0, (0.0, 0.0), z, kr, tlo=TUSZ)
            for i, xx in enumerate(_miejsca_e(t, h, 0.055)[:2]): k.blysk(500 + x + (xx - sz / 2) + 13, Y2 - h / 2 - 15, 13 + 4 * math.sin(0.5 * q + i), barwa=BIEL, kryje=kr)
    _jp(k, w, 1022 + (1204 - 1022) * gladko(u))


# ------------------------------------------------------------------ leniwiec: jedna litera po drugiej, z opóźnieniem
def _opada(k, z, n, h, st, X, Y, e, i, kr, dl=16, swit=9):  # litera spływa z góry i jeszcze chwilę się kołysze; swit: przez ile klatek się rozjaśnia (na białym śniegu krótko, bo półprzezroczysta ciemna obwódka wygląda jak szara smuga)
    if e < 0: return
    u = zwalnia((e + 1) / dl, 2.0); _slowo(k, z, n, h, st, 0.0, X, Y - 46 * (1 - u) + 4.5 * math.sin(0.085 * k.f + 0.9 * i), 1.0, min(1, (e + 1) / swit) * kr, 3 + i, 7 * (1 - u) * (-1) ** i)


def _litery(t, n, h, sw):  # → [(znak, x środka od lewego końca, szerokość)], szerokość słowa
    u, _ = P.uloz(t, n, 400, sw); s = h / 400 / P._duza(n); w = []
    for z, x in u: g, a, _, _ = P.glif(n, z, 400); w.append((z, (x + a + g.shape[1] / 2) * s))
    return w, P.szer_slowa(t, n, h, sw)


@osobno("g08")
def zero(k, w):  # „ZE……RO……”: sześć kropek po każdej sylabie, jedna co pół sekundy głosu
    n, sw = PISMO["leniwiec"]; h = 92; kr = k.wyj(w["do"], 6); dl = w["koniec"] - w["od"]; pol = w["od"] + round(0.50 * dl); y = w["plansze"][0]["wiersze"][-1][0]["y"]
    a, sa = _litery("ZE", n, h, sw); b, sb = _litery("RO", n, h, sw); kro = 27; x = w["x"] - (sa + sb + 12 * kro + 60) / 2
    for i, (z, xx) in enumerate(a): _opada(k, z, n, h, "r_leniwieca", x + xx, y, k.f - w["od"] - 5 * i, i, kr)
    for i in range(6): _opada(k, ".", n, h, "r_leniwiec", x + sa + 26 + i * kro, y, k.f - w["od"] - 9 - round((pol - w["od"] - 9) * i / 6), i + 2, kr, 9)
    x += sa + 6 * kro + 34
    for i, (z, xx) in enumerate(b): _opada(k, z, n, h, "r_leniwieca", x + xx, y, k.f - pol - 5 * i, i + 8, kr)
    for i in range(6): _opada(k, ".", n, h, "r_leniwiec", x + sb + 26 + i * kro, y, k.f - pol - 9 - round((w["koniec"] - pol - 12) * i / 6), i + 10, kr, 9)
    _jp(k, w, y - h - 40, x=w["x"], wyj=6)


@osobno("g09")
def godzina(k, w):  # „…HOUR.”: dokańcza słowo, gdy jest już po wszystkim
    n, sw = PISMO["leniwiec"]; h = 92; kr = k.wyj(w["do"], 4); y = w["plansze"][0]["wiersze"][-1][0]["y"]; b, sb = _litery("HOUR.", n, h, sw); x = w["x"] - (sb + 96) / 2
    for i in range(3): _opada(k, ".", n, h, "r_leniwiec", x + 14 + i * 31, y, k.f - w["od"] - 2 * i, i, kr, 7)
    for i, (z, xx) in enumerate(b): _opada(k, z, n, h, "r_leniwieca", x + 100 + xx, y, k.f - w["od"] - 3 - round(0.62 * (w["koniec"] - w["od"]) * i / 5), i + 3, kr, 11)
    _jp(k, w, y - h - 40, x=w["x"])


@osobno("g51")
def maly_kapitan(k, w):  # „…THE CAPTAIN IS… SMALL?”: słowo po słowie, a „SMALL?” samo robi się małe
    n, sw = PISMO["leniwiec"]; kr = k.wyj(w["do"], 4); s = slowa(w); r1 = s[:-1]; h = 62; m = [P.szer_slowa(q["t"], n, h, sw) for q in r1]; x = 500 - (sum(m) + 0.36 * h * (len(m) - 1)) / 2
    for i, (q, c) in enumerate(zip(r1, m)): _opada(k, q["t"], n, h, "r_leniwiec", x + c / 2, 1296, k.f - q["f"], i, kr, 14, 2); x += c + 0.36 * h
    q = s[-1]; e = k.f - q["f"]; b, sb = _litery("SMALL?", n, 92, sw); z = 1 - 0.42 * gladko((e - 14) / 16)
    for i, (t, xx) in enumerate(b):
        g = e - 2 * i
        if g >= 0: u = zwalnia((g + 1) / 11, 2); _slowo(k, t, n, 92, "r_leniwieca", 0.0, 500 + (xx - sb / 2) * z, 1400 - 40 * (1 - u) + 3 * math.sin(0.085 * k.f + i), z, min(1, (g + 1) / 2) * kr, 3 + i)
    _jp(k, w, 1296 - h - 40)


# ------------------------------------------------------------------ kosmita: galaretka i bąbelki
@pam
def _babel(r): m = np.zeros((2 * r + 10, 2 * r + 10), np.uint8); cv2.circle(m, (r + 5, r + 5), r, 255, max(2, r // 5), cv2.LINE_AA); b = np.zeros_like(m); cv2.circle(b, (r + 5 - r // 3, r + 5 - r // 3), max(1, r // 5), 255, -1, cv2.LINE_AA); return P.zloz([(P.obwodka(m, 2.4), (8, 58, 62)), (m, (196, 255, 160)), (b, BIEL)])


@osobno("g44")
def dziekuje(k, w):  # „…NO, THANK YOU.”: litery drżą jak galaretka, w ukłonie; bąbelki idą w górę tam, gdzie bulgocze głos
    n, sw = PISMO["ufoludek"]; kr = k.wyj(w["do"], 3); gl = glosno("g44", k.f)
    for i in range(9):
        q = los(i, 44); t = (k.f - w["od"] - 3 - 3.4 * i) / 26
        if 0 <= t < 1: x = 170 + 660 * q.uniform() + 16 * math.sin(5 * t + i); wklej(k.ob, _babel(int(q.integers(8, 21))), x, w["gora"] + 34 - 150 * t, 0.5 + 0.5 * min(1, 4 * t), kryje=kr * min(1, 4 * (1 - t)))
    for q in slowa(w):
        lit, sz = _litery(q["t"], n, q["h"], sw)
        for i, (z, xx) in enumerate(lit):
            e = k.f - q["f"] - 0.7 * i
            if e >= 0: a = 0.09 * math.sin(0.62 * k.f + 1.1 * i + q["x"] * 0.02) * (0.45 + 0.55 * gl); _slowo(k, z, n, q["h"], q["st"], 0.0, q["x"] + xx, q["y"] - 5 * math.sin(0.5 * k.f + 0.8 * i), wali(e, 0.3) * (1 + a), min(1, (e + 1) / 2) * kr, 3 + i)
    _jp(k, w, w["gora"] - 16 - EJ * 0.5)


# ------------------------------------------------------------------ chór: każda litera innym głosem
NASI, OBIE = ("pingwin", "goryl", "kotek", "pajeczyca", "urzednik", "golab", "mama", "dziewiatka"), ("smok", "kotek", "tygrys", "pingwin", "ufoludek", "goryl", "leniwiec", "pajeczyca")
_KRZYK = dict(urzednik="r_zielony")


def chor(k, w, y, h, glosy, dl=1.1, sr=500, szer=868):  # słowa z głosu, litery po kolei od głosów z listy; wszyscy skaczą nie całkiem równo
    kr = k.wyj(w["do"], 4); gl = glosno(w["id"], k.f) or 0.4; s = slowa(w); m = []; nr = 0
    for q in s:
        for j, z in enumerate(q["t"]): g = glosy[nr % len(glosy)]; n = PISMO[g][0]; m.append((z, n, _KRZYK.get(g, "r_%sa" % g), q["f"] + dl * j, P.szer_slowa(z, n, h, 0.0), q is not s[0] and not j)); nr += 1
    odst = 0.085 * h; c = sum(q[4] for q in m) + odst * (len(m) - 1) + 0.30 * h * sum(q[5] for q in m); z0 = min(1, szer / c); x = sr - c * z0 / 2
    for i, (z, n, st, f, sz, nowe) in enumerate(m):
        x += 0.30 * h * z0 * nowe; e = k.f - f
        if e >= 0: skok = 16 * gl * abs(math.sin(0.42 * k.f + 1.7 * i)); _slowo(k, z, n, h * z0, st, 0.0, x + sz * z0 / 2, y - skok + (5, -4, 3, -6, 2, 4, -3)[i % 7], wali(e, 0.45) * (1 + 0.03 * gl), min(1, (e + 1) / 2) * kr, 3 + i, (3, -4, 2, 5, -3, 4, -2)[i % 7])
        x += (sz + odst) * z0


@osobno("g17")
def jeden(k, w): y = w["plansze"][0]["wiersze"][-1][0]["y"]; chor(k, w, y, 150, NASI, sr=w["x"], szer=720); _jp(k, w, y - 190, x=w["x"])


@osobno("g49")
def trzy(k, w): chor(k, w, 1392, 196, OBIE); _jp(k, w, 1150)


# ------------------------------------------------------------------ komentator: trzy razy „SAVED!” i wynik
@osobno("g53")
def obronione(k, w):  # za każdym razem wyżej i większe, za trzecim bez powietrza
    s = [q for q in slowa(w) if q["f"] <= k.f]
    if s: nr = len(s) - 1; e = k.f - s[-1]["f"]; n, sw = PISMO["komentator"]; h = (112, 140, 184)[nr]; gl = glosno("g53", k.f) or 0.4; dx, dy = drganie(e, 7 + 4 * nr, 5 + nr); _slowo(k, s[-1]["t"].strip("…"), n, h, "r_komentator" if nr < 2 else "r_komentatora", sw, 500 + dx, 1396 + dy, wali(e, 0.34) * (1 + 0.03 * gl), min(1, (e + 1) / 2) * k.wyj(w["do"], 4), 3 + k.f // 3 % 3 * (nr == 2))
    _jp(k, w, 1172)


@pam
def _pod_tablica():  # ujęcie po ostatnim golu: z lewej klockowa tablica 3:2, a dziób komentatora stoi w pasie napisów; okrzyk staje wtedy pod tablicą. → pierwsza klatka tego ujęcia
    c = next((q for q in ciecia("final5") if q > Z["GOL_D"]), None); q = c and M.gdzie("final5", "/komentator/(BC_)?Dziob$", c + 8, None); return c if q and q[0] > 560 and q[1] + q[2] > 1180 else SC.N


@osobno("g45")
def trzy_dwa(k, w):  # „THREE–TWO!!”: tak samo jak „TWO–ONE!!” z odcinka 4, za drugim krzykiem jeszcze większe
    drugi = C.slowo("g45", 1); nr = int(k.f >= drugi); e = k.f - (drugi if nr else slowa(w)[0]["f"]); pod = k.f >= _pod_tablica()
    if e >= 0:
        n, sw = PISMO["komentator"]; h = 146 + 8 * nr if pod else 158 + 20 * nr; a, b = P.szer_slowa("THREE", n, h, sw), P.szer_slowa("–TWO!!", n, h, sw); z = 1 if pod else min(1, 862 / (a + b)); h = round(h * z); a *= z; b *= z; gl = glosno("g45", k.f) or 0.5; dx, dy = drganie(e, 12, 5 + nr); x = 500 - (a + b) / 2; kr = k.wyj(w["do"], 4)
        for t, X, Y, st, od in (("THREE", 64 + a / 2 if pod else x + a / 2, 774 + h if pod else 1392, "z_dwa", 0), ("–TWO!!", 64 + b / 2 if pod else x + a + b / 2, 792 + 2 * h if pod else 1392, "z_jeden", 3)):
            if e >= od: _slowo(k, t, n, h, st, sw, X + dx, Y + dy, wali(e - od, 0.34) * (1 + 0.03 * gl), min(1, (e - od + 1) / 2) * kr, 3 + k.f // 3 % 3)
    _jp(k, w, *((738, 42, 326) if pod else (1166, 42)))


# ------------------------------------------------------------------ „THAT WAS… YOU.”
@pam
def _iskra(r): y, x = np.mgrid[-r:r + 1, -r:r + 1].astype(np.float32) / r; a = np.clip(1 - np.hypot(x, y), 0, 1) ** 1.8 * 150; return P.zloz([(a.astype(np.uint8), (255, 172, 70))])


@osobno("g35")
def to_ty(k, w):  # początek zwyczajnie; „YOU.” samo, w swoim wierszu, ciepłe jak iskra, która zaraz zapali się w smoku
    s = slowa(w); n, sw = PISMO["pingwin"]; kr = k.wyj(w["do"], 6); h = 60; r1 = s[:-1]; m = [P.szer_slowa(q["t"], n, h, sw) for q in r1]; x = 500 - (sum(m) + 0.36 * h * (len(m) - 1)) / 2
    for q, c in zip(r1, m):
        e = k.f - q["f"]
        if e >= 0: _slowo(k, q["t"], n, h, "r_pingwin", sw, x + c / 2, 1268 + 8 * (1 - zwalnia((e + 1) / 5, 2)), 1.0, min(1, (e + 1) / 4) * kr)
        x += c + 0.36 * h
    e = k.f - s[-1]["f"]
    if e >= 0: u = zwalnia((e + 1) / 14, 2); wklej(k.ob, _iskra(230), 500, 1342, 0.5 + 0.6 * u, 0.34 + 0.26 * u, kryje=u * kr); _slowo(k, "YOU.", n, 118, "z_ty", sw, 500, 1400, 0.90 + 0.10 * u + 0.012 * math.sin(0.20 * e), min(1, (e + 1) / 7) * kr)
    _jp(k, w, 1168)


# ------------------------------------------------------------------ w zupełnej ciemności: dymki barwy oczu
KOLOR = {t: E.OCZY[t][1] for t in ("kotek", "goryl", "golab", "mama", "pajeczyca", "komentator", "pingwin")}
for _t, _b in KOLOR.items():
    _b = np.float32(_b); P.STYLE["c_" + _t] = _st(tuple(_b * 0.74 + 8), tuple(_b * 0.56 + 6), [(0.10, (4, 3, 12))], 0.3); P.STYLE["c_%sa" % _t] = _st(tuple(np.minimum(255, _b * 0.92 + 14)), tuple(_b * 0.74 + 8), [(0.10, (4, 3, 12))], 0.3)
CIEMNE = [g["id"] for g in SC.GLOSY if g["en"] and SC.SCENY[SC.gdzie(g["od"])[0]]["swiatlo"] == "czern" and g["id"] != "g18"]  # wszystko, co pada w czerni, oprócz „LIGHTS OUT”
SZEPT = ("g25", "g26")
DYMEK = {i: dict(x=round(500 + 120 * C.PYTA.get(i, 0)), y=1352, szer=640, skala=0.94, zostaje=12) for i in CIEMNE}
DYMEK["g54"].update(skala=1.05); DYMEK["g24"].update(x=500); DYMEK["g19"].update(szer=700)
for _i in SZEPT: DYMEK[_i].update(skala=0.80)
for _i, _q in DYMEK.items(): WYJATKI.setdefault(_i, {}).update(_q)
P.STYLE.update({"c_tytul": _st((150, 88, 30), (118, 62, 20), [(0.10, (4, 3, 12))], 0.2), "c_tytula": _st((214, 128, 44), (170, 92, 28), [(0.10, (4, 3, 12))], 0.2)})


@pam
def _japonski(t, em, ile, barwa):  # sama linijka w podanej barwie, bez obwódki, zawsze tej samej szerokości
    d = japonski(t, "mincho", em, "poziom", ile, 0.62); a = d[..., 3].astype(np.float32); lum = d[..., :3].mean(-1) / np.maximum(a, 1); m = np.clip((lum - 0.45) * 3.2, 0, 1) * a; return P.zloz([(m.astype(np.uint8), barwa)])


@pam
def _dymek(sz, wy, ogon, dl, szept, z):  # obrys dymku: owal z zaokrągleń, ogonek u góry skierowany w stronę mówiącego; → maska wnętrza, maska kreski, przesunięcie
    k = 150; H_, W_ = wy + 2 * k, sz + 2 * k; m = np.zeros((H_, W_), np.uint8); r = min(wy // 2, 62); cv2.rectangle(m, (k + r, k), (k + sz - r, k + wy), 255, -1); cv2.rectangle(m, (k, k + r), (k + sz, k + wy - r), 255, -1)
    for x in (k + r, k + sz - r):
        for y in (k + r, k + wy - r): cv2.circle(m, (x, y), r, 255, -1, cv2.LINE_AA)
    if ogon is not None: x = k + sz * ogon[0]; cv2.fillPoly(m, [np.int32([(x - 24, k + 6), (x + ogon[1] * dl, k - dl), (x + 24, k + 6)])], 255, cv2.LINE_AA)
    m = P.postrzep(cv2.GaussianBlur(m, (0, 0), 3), 3.0, 80, 0.7, z); m = np.clip((m.astype(np.float32) - 96) * 4, 0, 255).astype(np.uint8); kr = cv2.subtract(m, cv2.erode(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))))
    if szept:  # szept: kreska przerywana
        c = max(cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], key=len)[:, 0]; d = np.zeros_like(m); s = np.r_[0, np.cumsum(np.hypot(*np.diff(c.astype(np.float32), axis=0).T))]
        for i in range(int(s[-1] / 30)): a, b = np.searchsorted(s, (30 * i, 30 * i + 17)); cv2.polylines(d, [c[a:max(a + 2, b)].reshape(-1, 1, 2)], False, 255, 12, cv2.LINE_AA)
        kr = cv2.min(kr, d)
    return m, kr, k


def _skad(k, w, typ):  # gdzie na kadrze jest mówiący: ze sceny (własny folder oczu „oczy_<typ>”, głowa lalki, kotek), a póki jej nie ma, ze strony, z której słychać głos
    sc = SC.gdzie(k.f)[0]
    for wz in ("oczy_%s(/|$)" % typ, "/(kos_)?%s/(BC_)?Glowa$" % typ, "/%s/Kotek$" % typ):
        q = M.gdzie(sc, wz, k.f, None)
        if q: return q[:2]
    return 540 + 430 * C.PYTA.get(w["id"], 0), 760


POLA = {"g24": (170, 1078, 830, 1392)}  # dymek, w którym stoi coś innego niż zwykłe słowa


def _pole(w): sl = [q for r in w["plansze"] for v in r["wiersze"] for q in v]; return POLA.get(w["id"]) or (min(q["x"] for q in sl), w["gora"] - 62, max(q["x"] + q["sz"] for q in sl), max(q["y"] for q in sl) + 14)  # miejsce na słowa


def _ramka(x0, y0, x1, y1): sz, wy = max(260, int(x1 + 44) - int(x0 - 44)), int(y1 - y0 + 44); return max(34, min(966 - sz, int((x0 + x1) / 2 - sz / 2))), int(y0 - 22), sz, wy  # → lewy brzeg, góra, szerokość, wysokość dymku bez ogonka


@pam
def zajete(a, b):  # prostokąty dymków, które widać w klatkach a…b (x0, y0, x1, y1, razem z ogonkiem): omijają je dźwięki pisane w ciemności
    r = [_ramka(*_pole(w)) for w in kwestie() if w["id"] in CIEMNE and w["od"] < b and a < w["do"]]; return [(x, y - 66, x + sz, y + wy) for x, y, sz, wy in r]


def czern(k, w, oczy=True, tresc=None):  # tresc: funkcja(k, w, krycie), gdy w dymku stoi coś innego niż zwykłe słowa
    typ = w["kto"]; n, sw = PISMO[typ]; b = np.float32(KOLOR[typ]); kr = k.wyj(w["do"], 5); p = next((p for p in w["plansze"] if p["od"] <= k.f < p["do"]), w["plansze"][-1]); od = slowa(w)[0]["f"]; e = k.f - od
    if e < 0: return
    x0, y0, x1, y1 = _pole(w); a, _, sz, wy = _ramka(x0, y0, x1, y1); xe, ye = _skad(k, w, "pisklak" if typ == "pingwin" else typ); t = min(1, max(0.14, (xe - a) / sz)); t = min(0.86, t); lx = max(-0.9, min(0.9, (xe - a - sz * t) / 220))
    m, kreska, z = _dymek(sz, wy, (round(t, 1), round(lx, 1)), 66, w["id"] in SZEPT, k.f // 4 % 3); u = zwalnia((e + 1) / 5, 2) * kr; g = 0.42 + 0.20 * glosno(w["id"], k.f)
    wklej(k.ob, P.zloz([((m * 0.80).astype(np.uint8), (4, 3, 11)), (kreska, tuple(b * g + 5))]), a - z, int(y0 - 22) - z, kryje=u, trzymaj=(0, 0))
    if oczy: E.para(k.ob, typ, a + (62 if t > 0.5 else sz - 62) + 0 * z, y0 - 22 - 4.6 * 4.2, 4.6 if typ not in ("goryl", "urzednik") else 4.2, min(1, (e + 1) / 4) * E.mrug(k.f, len(typ)), ((0.6, -0.4) if t > 0.5 else (-0.6, -0.4)), kryje=u, jasno=0.72 + 0.2 * glosno(w["id"], k.f), luna=0.14)
    if tresc: return tresc(k, w, u)
    for q in (q for r in p["wiersze"] for q in r):
        e = k.f - q["f"]
        if e >= 0: s = 1 + 0.10 * (1 - min(1, (e + 1) / 3)) * (1 if q["ak"] else 0); _slowo(k, q["t"], n, q["h"], "c_%s%s" % (typ, "a" if q["ak"] else ""), sw, q["x"] + q["sz"] / 2, q["y"], s, min(1, (e + 1) / 3) * kr, swieci=False)
    ile = sum(f <= k.f for f in w["jk"]); wklej(k.ob, _japonski(w["jp"], 32, ile, tuple(b * 0.50 + 8)), (x0 + x1) / 2, y0 + 16, kryje=kr)


for _i in CIEMNE: osobno(_i)(czern)


@osobno("g24")
def plan(k, w):  # tytuł drugi raz: obelga z pierwszej sceny jako najlepszy plan. Złote oczy w „SEE” są zamknięte
    p1, p2 = w["plansze"][0], w["plansze"][-1]; s = slowa(w); idz = s[-1]["f"]; h = 112; Y = (1246, 1378)

    def tresc(k, w, kr):
        ile = sum(f <= k.f for f in w["jk"]); wklej(k.ob, _japonski(w["jp"], 32, ile, tuple(np.float32(KOLOR["kotek"]) * 0.50 + 8)), 500, 1100, kryje=kr)
        if k.f < idz:
            K = Kadr(k); K.slowo = lambda t, n, h, st, sw, X, Y, s=1.0, kryje=1.0, ziarno=3, kat=0.0: _slowo(k, t, n, h, st, sw, X, Y, s, kryje, ziarno, kat, False)
            tytulem(k, w, K, ([("THEY", s[0]["f"], "c_tytul"), ("CAN'T", s[1]["f"], "c_tytula")], [("SEE", s[2]["f"], "c_tytula"), ("YOU.", s[3]["f"], "c_tytul")]), w["od"], ("smok", 5.2, 0.10, (0.0, 0.0), 0.75, (5, 3, 12)), h=h, Y=Y, kryje=kr, sila=0.10)
        else: e = k.f - idz; _slowo(k, "GO.", "anton", 190, "c_tytula", 0.055, 500, 1356, wali(e, 0.18), min(1, (e + 1) / 3) * kr, swieci=False)
    czern(k, w, True, tresc)


@osobno("g19")
def po_ciemku(k, w):  # komentator nic nie widzi: pyta cicho, potem krzyczy, a wynik czyta z tablicy
    czern(k, w)
