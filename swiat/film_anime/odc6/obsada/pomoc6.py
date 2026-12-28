# -*- coding: utf-8 -*-
"""Wspólne dla obsady odcinka 6: wszystko z pomoc5.py (odcinek 5) i zapis do odc6/obsada.
Nowe modele mają przedrostek kal_ (kałuże), bo model filmu o nazwie zwierzaka z gry zastąpiłby go wszędzie.
Generatory: zrob.py [nazwa …] [--sprawdz]. Podgląd: ODC=6 PYTHONUTF8=1 python -B swiat/film_anime/obsada/obejrzyj.py <wynik.jpg> kal_szop1:szok …
W scenach z przeszłości czerwony jest tylko szalik braci, więc te modele nie mają czerwieni poza wnętrzem pyszczka."""
import os, sys
TU6 = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(TU6)), "odc5", "obsada"))
from pomoc5 import *  # noqa: E402,F401,F403
import math  # noqa: E402
import numpy as np  # noqa: E402

USTA, JEZYK, OKO, BIALY = "7A1330", "FF7F96", "1B1838", "FFFFFF"
GRANAT = dict(tlo="2F3683", bok="262B6C", lam="F4F1FF", cyfra="FFFFFF", cien="14173F")  # te same barwy co granatowe koszulki kociaków (A.koszulka6)
BLOTO = ("7A4B2A", "6B4128", "8A5833", "5E3A22")
LZA, LZA_J, LZA_C = "7FD6FF", "E8FBFF", "3E9BE8"


def zapisz6(m, id_, **k):
    """najpierw cały plik obok, potem podmiana jednym ruchem (sceny liczą się w tym samym czasie); OBSADA_PROBA=<folder>: zapis na próbę"""
    plik = os.path.join(os.environ.get("OBSADA_PROBA") or TU6, id_ + ".luau")
    m.zapisz(id_, plik=plik + ".nowy", skad="swiat/film_anime/odc6/obsada", **k)
    os.replace(plik + ".nowy", plik)
    return m


def kolec(m, k, barwa, a, b, r, gora=(0, 1, 0), srodek=.62):
    """kępka futra: od nasady a do czubka b, r = promień u nasady (albo para)"""
    a, b = np.array(a, float), np.array(b, float)
    r = r if isinstance(r, tuple) else (r, r)
    m.rura(k, barwa, [tuple(a), tuple(a + (b - a) * .45), tuple(b)], [r, (r[0] * srodek, r[1] * srodek), (.05, .05)], ksztalt=KS, gora=gora)
    return m


def lukgr(gr, n=24, dol=.35):
    """grubość wzdłuż łuku powieki: cienko na końcach"""
    return [gr * (dol + (1 - dol) * math.sin(math.pi * i / n)) for i in range(n + 1)]


def oko(p, x, y, rx, ry, barwa_t, barwa_j, dx=0, dy=0, zren=.62, obrys=.45, bialko="FFFFFF", ciemne=OKO):
    """okrągłe oko: ciemny obrys, białko, wielka tęczówka z jaśniejszym dołem, dwa bliki; dx, dy: spojrzenie"""
    w = p.el(x, y, rx, ry, 2.2)
    p.maluj(ciemne, p.el(x, y, rx + obrys, ry + obrys, 2.2)).maluj(bialko, w)
    q = w & p.el(x + dx, y + dy, rx * zren, ry * zren * 1.08, 2.1)
    p.maluj(ciemne, q)
    p.maluj(barwa_t, q & p.el(x + dx, y + dy - ry * .22, rx * zren * .8, ry * zren * .72)).maluj(barwa_j, q & p.el(x + dx, y + dy - ry * .38, rx * zren * .55, ry * zren * .36))
    p.maluj(ciemne, q & p.el(x + dx, y + dy + ry * .06, rx * zren * .42, ry * zren * .5))
    p.maluj("FFFFFF", w & (p.el(x + dx - rx * .24, y + dy + ry * .30, rx * .24, ry * .22) | p.el(x + dx + rx * .26, y + dy - ry * .24, rx * .12, ry * .11)))
    return p


def krople(p, x, y, dl, gr=1.0, bar=(LZA_C, LZA, LZA_J)):
    """łza spływająca w dół od (x, y): dl długa"""
    a, b, c = bar
    w = p.el(x, y - dl, gr, gr * 1.1) | p.wiel([(x - gr * .95, y - dl + .2 * gr), (x + gr * .95, y - dl + .2 * gr), (x + gr * .45, y), (x - gr * .45, y)])
    p.maluj(a, w).maluj(b, w & (p.el(x, y - dl, gr * .72, gr * .8) | p.wiel([(x - gr * .65, y - dl), (x + gr * .65, y - dl), (x + gr * .2, y), (x - gr * .2, y)])))
    p.maluj(c, p.el(x - gr * .25, y - dl + gr * .1, gr * .24, gr * .4))
    return p


def cialko(m, st, stroj, pas, rekawica, but, futro, ogon=None, krawat=None):
    """małe ciało na dwóch nogach (miednica na 0,8 studa, szyja na 1,5) w układzie kości dziewiątki: Tulow, Klatka, RekaL1, RekaL2, DlonL, PalceL, NogaL1, NogaL2, StopaL i to samo z P.
    stroj: barwa koszulki i spodenek, pas: lamówki, futro: przedramiona i nogi nad getrami. Miary w kostkach 0,1. Kości trzeba mieć przed głową: Glowa wisi na Klatka w (0, 15.2, 0)."""
    m.kosc("Tulow", "", st(0, 8.0, 0)).kosc("Klatka", "Tulow", st(0, 9.6, 0)).kosc("Glowa", "Klatka", st(0, 15.2, .2))
    m.pary(("Reka#1", "Klatka", st(3.7, 14.0, 0)), ("Reka#2", "Reka#1", st(4.6, 10.8, 0)), ("Dlon#", "Reka#2", st(4.9, 7.9, 0)), ("Palce#", "Dlon#", st(4.9, 6.7, 0)))
    m.pary(("Noga#1", "Tulow", st(2.0, 7.8, .1)), ("Noga#2", "Noga#1", st(2.2, 4.4, 0)), ("Stopa#", "Noga#2", st(2.2, 1.6, .2)))
    KL = [(8.4, 3.5, 3.0, 1.3), (10.6, 3.8, 3.1, 1.4), (13.4, 3.7, 3.0, 1.3), (15.0, 2.7, 2.5, 1.1), (16.0, 2.1, 2.1, .9)]
    m.sciete("Klatka", lambda x, y, z: pas if y > 14.9 or y < 9.0 else stroj, KL)
    m.sciete("Tulow", lambda x, y, z: pas if abs(x) > 3.0 and abs(z) < .9 else stroj, [(5.8, 1.8, 2.2, .9), (7.0, 3.6, 3.1, 1.3), (9.0, 3.6, 3.1, 1.3), (9.8, 3.2, 2.8, 1.2)])
    m.sciete("RekaL1", lambda x, y, z: pas if y < 11.4 else stroj, [(10.6, 1.25, 1.35, .5, -4.7, 0), (11.4, 1.35, 1.45, .55, -4.65, 0), (13.4, 1.4, 1.5, .6, -4.3, 0), (14.8, 1.1, 1.2, .5, -3.8, 0), (15.3, .6, .7, .3, -3.4, 0)])
    m.sciete("RekaL2", futro, [(7.4, .95, 1.05, .42, -4.9, 0), (10.0, 1.05, 1.15, .45, -4.8, 0), (11.2, .9, 1.0, .4, -4.65, 0)])
    m.sciete("DlonL", lambda x, y, z: pas if y > 7.7 else rekawica, [(5.8, 1.05, 1.05, .42, -4.95, 0), (6.6, 1.35, 1.3, .5, -4.95, 0), (7.7, 1.2, 1.25, .5, -4.95, 0), (8.5, 1.25, 1.3, .5, -4.9, 0)])
    for z in (-.85, 0, .85):
        m.rura("PalceL", rekawica, [(-4.95, 6.6, z * .8), (-4.95, 5.6, z), (-4.9, 4.9, z)], [(.5, .5), (.48, .48), (.2, .2)], ksztalt=KS, gora=(0, 0, -1))
    m.rura("DlonL", rekawica, [(-4.2, 7.0, -.5), (-3.6, 6.2, -1.1), (-3.5, 5.6, -1.3)], [(.5, .5), (.48, .48), (.2, .2)], ksztalt=KS, gora=(0, 0, -1))
    m.sciete("NogaL1", lambda x, y, z: pas if y < 4.9 else stroj, [(4.2, 1.6, 1.8, .7, -2.25, 0), (6.4, 1.75, 2.0, .8, -2.1, 0), (8.2, 1.5, 1.8, .7, -1.9, .1)])
    m.sciete("NogaL2", lambda x, y, z: pas if 2.6 < y < 3.3 else stroj if y < 3.3 else futro, [(1.0, 1.05, 1.15, .45, -2.2, .2), (2.6, 1.25, 1.35, .5, -2.2, .1), (4.8, 1.2, 1.3, .5, -2.2, 0)])
    m.sciete("StopaL", lambda x, y, z: odcien(but, 1) if y < .55 else but, [(0, 1.65, 2.8, .8, -2.3, -.85), (.55, 1.75, 2.9, .85, -2.3, -.85), (1.7, 1.4, 2.0, .7, -2.25, -.3), (2.5, 1.2, 1.35, .5, -2.2, .15)])
    m.odbij("RekaL1", "RekaL2", "DlonL", "PalceL", "NogaL1", "NogaL2", "StopaL")
    if krawat:
        kokarda(m, "Klatka", (0, 13.9, -3.5), 1.8, krawat[0], krawat[1], None, wstazki=False)
    return KL


def cyfra_na(m, k, bryla, znaki, x0, y0, q, barwa, tyl=False, wierzchnie=()):
    """mała cyfra z kostek na przedzie (albo plecach) bryły ze sciete: znaki z rekwizyty.NUMER; wierzchnie: bryły nałożone na tę pierwszą, cyfra idzie po tej, która wystaje najdalej"""
    W = [rekwizyty.NUMER[c].split() for c in znaki]
    szer = sum(len(w[0]) for w in W) + (len(W) - 1)
    i0 = 0
    for w in W:
        for j, r in enumerate(w):
            for i, c in enumerate(r):
                if c == "X":
                    x, y = x0 + (i0 + i + .5 - szer / 2) * q, y0 + (len(w) / 2 - j - .5) * q
                    z = min(m.przod(b, x, y) for b in (bryla, *(b for b in wierzchnie if b[0][0] <= y <= b[-1][0])))
                    zn = 1
                    if tyl:
                        z, zn = -z, -1
                    a = [(-(x - q / 2) * zn, y - q / 2, z - .10 * zn), (-(x + q / 2) * zn, y - q / 2, z - .10 * zn), (-(x + q / 2) * zn, y + q / 2, z - .10 * zn), (-(x - q / 2) * zn, y + q / 2, z - .10 * zn)]
                    m.wielokat(k, a, barwa, (0, 0, -zn))
        i0 += len(w[0]) + 1
    return m


MINY_D = ("zwykla", "usmiech", "szok", "zamkniete", "zaciecie", "smutna", "placz", "lzy", "w_gore", "w_dol", "w_lewo", "w_prawo")


def buzka(m, k, n, na, ox, oy, rx, ry, tecz, brew, powieka, x0=0, px=.16, pol=None, dol=None, pysk=None, usta=None, rumien=None, kreska=OKO, odsun=.16, gr=.5, wys=3.2):
    """jedna mina dziecka na głowie `na` (bryła ze sciete): oczy w (±ox, oy) od środka x0 (x modelu), promienie rx, ry; tecz = (ciemna, jasna).
    pysk = warstwa, na której leżą usta = (y, pół szerokości); dol = dokąd lecą łzy (y); rumien = (x, y, rx, ry, barwa)"""
    c = -x0  # środek w układzie patrzącego
    pol = pol or ox + rx + 3
    p = Plotno(px, c - pol, c + pol, (dol if dol is not None else oy - ry - 3) - .5, oy + ry + wys + 1.5)
    if rumien:
        for s in (-1, 1):
            p.maluj(rumien[4], p.el(c + s * rumien[0], rumien[1], rumien[2], rumien[3]))
    for s in (-1, 1):
        x, y = c + s * ox, oy
        wn = lambda d: x - s * d  # d w stronę nosa
        if n in ("usmiech", "zamkniete", "placz"):
            if n == "placz":  # dwa wodospady od oka po brodę
                d = dol if dol is not None else oy - ry - 3
                w = p.wiel([(wn(rx * .55), y - .2), (wn(-rx * .75), y - .2), (wn(-rx * 1.15), d), (wn(rx * .45), d)])
                p.maluj(LZA_C, w).maluj(LZA, w & p.wiel([(wn(rx * .4), y), (wn(-rx * .6), y), (wn(-rx * .95), d), (wn(rx * .25), d)])).maluj(LZA_J, w & p.wiel([(wn(rx * .1), y), (wn(-rx * .15), y), (wn(-rx * .5), d), (wn(-rx * .1), d)]))
            if n == "usmiech":
                p.maluj(kreska, p.lin(p.luk(x, y - ry * .55, rx * 1.05, ry * .95, 14, 166), lukgr(gr * 1.7)))
            elif n == "placz":
                p.maluj(kreska, p.lin([(wn(-rx * 1.1), y - ry * .3), (wn(-rx * .2), y + ry * .1), (wn(rx * .95), y + ry * .45)], [gr * 1.1, gr * 1.7, gr * .7]))
            else:
                p.maluj(kreska, p.lin(p.luk(x, y + ry * .35, rx * 1.05, ry * .75, 194, 346), lukgr(gr * 1.6)))
        elif n == "szok":
            oko(p, x, y, rx * 1.12, ry * 1.12, kreska, kreska, zren=.26, obrys=gr * .8)
        else:
            dx, dy = dict(w_lewo=(rx * .32, 0), w_prawo=(-rx * .32, 0), w_gore=(0, ry * .30), w_dol=(0, -ry * .34)).get(n, (0, 0))
            oko(p, x, y, rx, ry, tecz[0], tecz[1], dx=dx, dy=dy, zren=.80 if n not in ("lzy",) else .88, obrys=gr * .8)
            obr = p.el(x, y, rx + gr * .8, ry + gr * .8, 2.2)
            if n == "zaciecie":
                p.maluj(powieka, obr & p.wiel([(wn(-rx * 1.6), y + ry * 2), (wn(-rx * 1.6), y + ry * .95), (wn(rx * 1.6), y + ry * .15), (wn(rx * 1.6), y + ry * 2)]))
                p.maluj(kreska, p.lin([(wn(-rx * 1.1), y + ry * .82), (wn(rx * 1.0), y + ry * .30)], gr))
            elif n == "smutna":
                p.maluj(powieka, obr & p.wiel([(wn(-rx * 1.6), y + ry * 2), (wn(-rx * 1.6), y - ry * .05), (wn(rx * 1.6), y + ry * .85), (wn(rx * 1.6), y + ry * 2)]))
                p.maluj(kreska, p.lin([(wn(-rx * 1.1), y + ry * .10), (wn(rx * 1.0), y + ry * .70)], gr))
            elif n == "lzy":
                w = p.el(x, y, rx, ry, 2.2)
                p.maluj("BFEAFF", w & (p.Y < y - ry * .62 + .12 * np.sin(p.X * 4))).maluj("FFFFFF", w & (p.el(x + rx * .3, y - ry * .35, rx * .18, ry * .16) | p.el(x - rx * .35, y + ry * .4, rx * .28, ry * .24)))
                krople(p, wn(-rx * .95), y - ry * .75, ry * .7, rx * .36)
        by, ba = dict(szok=(1.9, 0), usmiech=(1.5, 0), zaciecie=(1.05, 30), smutna=(1.45, -24), placz=(1.45, -30), lzy=(1.65, -26), w_gore=(1.75, -6), zamkniete=(1.2, -6)).get(n, (1.45, 0))
        a = math.radians(ba)  # brwi: + opada do nosa
        L = rx * .95
        p.maluj(brew, p.lin([(wn(-L * math.cos(a)), y + ry * by + L * math.sin(a)), (wn(0), y + ry * by + .18 * ry), (wn(L * math.cos(a)), y + ry * by - L * math.sin(a))], [gr * .8, gr * 1.5, gr * 1.1]))
    m.naklej(k, p, 0, na=na, odsun=odsun)
    if usta:
        y, w = usta
        q = Plotno(px, c - w * 1.6, c + w * 1.6, y - w * 1.1, y + w * 1.1)
        f = lambda pk, g=gr * 1.15: q.maluj(kreska, q.lin([(c + a * w, y + b * w) for a, b in pk], g))
        if n == "szok":
            q.maluj(kreska, q.el(c, y - .1 * w, w * .34, w * .42)).maluj("7A1330", q.el(c, y - .2 * w, w * .2, w * .24))
        elif n in ("placz", "lzy"):
            f([(-.8, -.25), (-.45, .15), (-.15, -.12), (.15, .15), (.45, -.12), (.8, -.3)])
        elif n == "smutna":
            f([(-.7, -.32), (-.3, .05), (.3, .05), (.7, -.32)])
        elif n == "zaciecie":
            f([(-.65, -.02), (.65, .02)])
        elif n == "usmiech":
            f([(-1.0, .42), (-.6, -.12), (0, -.32), (.6, -.12), (1.0, .42)])
        else:
            f([(-.8, .12), (-.42, -.18), (0, .10), (.42, -.18), (.8, .12)])
        m.naklej(k, q, 0, na=pysk or na, odsun=odsun)
    return m


def splaszcz(m):
    """zamienia wszystkie warstwy na gotowe wielokąty w studach (obroty i kostki już policzone), żeby dało się je dalej przesuwać"""
    m.pam = {}
    for k in list(m.w):
        kr = m.w[k][1]
        m.wiel[k] = [([tuple(np.asarray(q) / kr) for q in r], tuple(d), b) for r, d, b in m.scianki(k)]
        m.pola[k], m.sciany[k] = {}, {}
        m.obr.pop(k, None)
    m.pam = {}
    return m


def przeksztalc(m, f):
    """f(kość, punkt w studach) → nowy punkt; dotyczy ścian i stawów"""
    splaszcz(m)
    for k in list(m.w):
        ko, kr = m.w[k]
        nowe = []
        for r, d, b in m.wiel[k]:
            R = [np.asarray(f(ko, np.asarray(q) * kr)) for q in r]
            n = np.zeros(3)
            for i in range(1, len(R) - 1):
                n = n + np.cross(R[i] - R[0], R[i + 1] - R[0])
            if np.linalg.norm(n) < 1e-12:
                continue
            nowe.append(([tuple(q / kr) for q in R], tuple(n / np.linalg.norm(n)), b))
        m.wiel[k] = nowe
    m.kosci = [(n, r, tuple(float(v) for v in f(n, np.asarray(s, float)))) for n, r, s in m.kosci]
    return m


def dorosly(m, nogi, y0, dl, glowy, h):
    """z dziecka dorosły: nogi (nazwy kości) dłuższe o dl studów poniżej biodra y0, reszta wyżej; glowy = {kość głowy: skala albo nic} maleją do h wokół swojego stawu"""
    ro = {n: r for n, r, _ in m.kosci}
    st = {n: np.asarray(s, float) for n, _, s in m.kosci}

    def przodek(n, zbior):
        while n:
            if n in zbior:
                return n
            n = ro.get(n, "")
        return None

    def f(n, p):
        p = np.array(p, float)
        g = przodek(n, glowy)
        if g:
            p = st[g] + (p - st[g]) * h
        if przodek(n, nogi):
            p[1] = p[1] * (y0 + dl) / y0 if p[1] < y0 else p[1] + dl
        else:
            p[1] += dl
        return p
    return przeksztalc(m, f)
