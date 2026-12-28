# -*- coding: utf-8 -*-
"""Odcinek 5: dziesięć pojedynków w panelach z gry (rysuje je nakladki_panel.py). Klatki: scenariusz.py (ZD, głosy) i chwile.py; każda liczba rusza się razem z tym, co widać i słychać.
Zasada odcinka: aż do KULISY panel smoka pokazuje tylko czarnego olbrzyma, prawdziwy mały smok pojawia się dopiero w ostatnim pojedynku. Zamiast liczb bywają żarty: DEFENSE „ZZZ”, „∞”, „ROOM FOR 8”, „MOM+DAD”.
Krawędź z klocków jest paskiem siły; przegrany panel gaśnie albo rozpada się na klocki."""
import math
import chwile as C
import nakladki_miejsca as M
import nakladki_oczy as EO
import nakladki_tablica as TAB
import scenariusz as SC
from nakladki_ciecia import po_cieciu
from nakladki_os import drganie, gladko, los, od_do, wali, zwalnia
from nakladki_panel import DOL, E_OKNO, GORA, NK, PX, STYL, Panel, brzeg, godlo_na, kawalki, kroki, liczba, mie, nazwa, rozpad, zarys_na, znak
from nakladki_pismo import H, W, pam, wklej
Z = SC.ZD; G = {q["id"]: q for q in SC.GLOSY}; _od, _do = lambda i: G[i]["od"], lambda i: G[i]["do"]
POZA = {GORA: -96, DOL: H + 104}  # krawędź całego schowanego panelu
CZERW = ((255, 236, 226), (255, 92, 84), (222, 34, 48), (150, 16, 44), (48, 6, 26)); ROZ = ((255, 240, 250), (255, 150, 214), (236, 62, 160), (146, 26, 118), (44, 8, 54))  # barwy naszych (mały) i Lady Eight
JASNE = ((255, 255, 255), (255, 128, 108), (255, 74, 74), (190, 20, 50), (48, 6, 26))  # czerwień na ciemnej płycie
SZARE = ((214, 214, 226), (150, 150, 176), (104, 104, 134), (64, 62, 92), (24, 20, 44))


# ------------------------------------------------------------------ ruch panelu
def wjazd(e, s, E=None):  # wpada z impetem, przelatuje o włos i siada; None: jeszcze go nie ma
    E = E_OKNO[s] if E is None else E
    return None if e < 0 else POZA[s] + (E - POZA[s]) * (0.52, 0.94, 1.045, 0.985, 1.004)[int(e)] if e < 5 else E


def zjazd(e, s, E=None, dl=6): E = E_OKNO[s] if E is None else E; t = min(1, (e + 1) / dl); return E + (POZA[s] - E) * t * t


def drzyj(f, sila, z=0): q = los(f, z, 17).normal(size=2) * sila; return float(q[0]), float(q[1])


# ------------------------------------------------------------------ wspólny układ: portret, nazwa, liczba, godło
def miejsce_liczby(s, tekst, px, E, g=2, etyk=True, x=None):  # → (x, y dolnego brzegu, do którego brzegu dosunięta); u góry dosunięta do prawej nad płytą, u dołu do lewej pod płytą
    sz = kroki(tekst, px, g)[1]
    if s == GORA: x = 1008 if x is None else x; return x, brzeg(x - sz, E) - 15 * PX - 10, "prawo"
    x = 60 if x is None else x; return x, max(brzeg(x + sz, E) + 15 * PX + 8, brzeg(x + 196, E) + 15 * PX + (46 if etyk else 0)) + 8 * g * px, "lewo"


def panel(k, s, st, E, f, twarze, tekst, wartosc=None, *, px=7, g=2, e=99, moc=1.0, blysk=(-1, 0.0), etyk=None, szary=0.0, tszary=0.0, jasno=0.0, litery=None, cyfry=None, plyta=None, godl=1.0, dx=0, dy=0, slonce=None, dodaj=None, st_liczby=None, barwy=None, wys=0, px_nazwy=7, cokol=56):
    """Jeden panel w jednej klatce. twarze: [(id, x, y względem krawędzi, bok, kąt, rozciągnięcie)], e: klatki od wjazdu (portret i liczba dojeżdżają za panelem), dodaj(p, E): własny rysunek na panelu, przed krawędzią"""
    if E is None: return
    E += dy; sx, sy, sr = slonce or ((176, -262, 178) if s == GORA else (872, 262, 226)); p = Panel(s, st, E, f, (sx, E + sy, sr * min(1.0, 0.4 + 0.12 * e)), moc, plyta or (0, W), cokol)
    if not p.jest: return
    u = 1 - zwalnia((e + 1) / 7, 2.4)
    for i, (id, x, y, bok, kat, rx) in enumerate(twarze): p.twarz(id, x + (-1 if s == GORA else 1) * 300 * u + dx, E + y, bok * (1 + 0.006 * math.sin(0.09 * f + i)), kat, tszary, 1.0 - 0.25 * tszary, sx=rx)
    p.ramka(*blysk); p.nazwa(tekst, 1010 if s == GORA else 56, "prawo" if s == GORA else "lewo", px_nazwy, litery)
    if wartosc is not None:
        x, y, do = miejsce_liczby(s, wartosc, px, E, g); y += wys; q = wali(e - 3, 0.5) if e >= 3 else 0
        if etyk is not False: p.etykieta(etyk or ("ATTACK" if s == GORA else "DEFENSE"), x + (6 if s == GORA else -4), y - 8 * g * px - 12 if s == GORA else brzeg(256, E) + 15 * PX + 38, do)
        if q: p.liczba(wartosc, px, x, y, do, g, st_liczby, ruch=cyfry or (lambda i, z: (0, 0, q, q, 0, min(1, (e - 2) / 2))), barwy=barwy)
    if dodaj: dodaj(p, E)
    p.szarzeje(szary, 1 - 0.12 * szary); p.rozjasnij(jasno); p.na(k, dx, 0)
    if godl: godlo_na(k, s, st, E, (936 if s == GORA else 94) + dx, godl * (wali(e - 4, 0.6) if e >= 4 else 0), kryje=1.0)
    return p


TW = dict(  # portrety w otwartym oknie: x, y względem krawędzi, wielkość
    leniwiec=(150, -98, 640), kotek=(172, -226, 420), cien=(186, -286, 620), dziewiatka=(166, -210, 420), robopies=(172, -204, 420), jednorozec=(168, -206, 430), golab=(170, -218, 440), smok=(172, -238, 440),
    goryl_ziewa=(866, 290, 540), goryl_pyta=(866, 290, 540), ufoludek=(872, 330, 560), ufoludek_pelny=(872, 330, 560), tytan=(872, 296, 520), mama=(940, 296, 450), tata=(764, 312, 470), pajeczyca=(872, 300, 520), meduza=(872, 288, 470), kotek_l=(790, 300, 480), pisklak=(968, 340, 380))


def T(id, dx=0, dy=0, sk=1.0, kat=0.0, sx=1.0): x, y, b = TW[id]; return id, x + dx, y + dy, b * sk, kat, sx


# ------------------------------------------------------------------ słowo wyniku
def slowo(k, od, do, tekst, st, px=10, y=606, x=540, barwy=None):  # GOAL!, SAVED!: litery z klocków spadają pod górny panel, a na końcu szybko maleją
    e = k.f - od
    if not 0 <= e < do - od: return
    kon = k.f - (do - 3); dx, dy = drganie(e, 12, 3); lit, sz = kroki(tekst, px, 2); x -= sz / 2
    for i, (z, u) in enumerate(lit):
        q = e - 0.7 * i
        if q < 0: continue
        s = wali(q, 0.75) * (1 + 0.015 * math.sin(0.5 * k.f + i)); d = znak(z, st, px, 2, barwy); wklej(k.ob, d, x + u + len(P_litery(z)[0]) * px + dx, y + dy, s if kon < 0 else s * (1.06, 0.72, 0.34)[min(2, kon)], kryje=min(1, (q + 1) / 2))


def P_litery(z): import litery; return litery.ZNAKI[z]  # noqa: E702


@pam
def _pekniety(klucz):  # klocki przegranego panelu; klucz: nazwa funkcji stanu
    d, y = STANY[klucz]().gotowe(); return kawalki(d, y)


STANY = {}


class Pusty:  # klatka na niby: panel rysuje się tylko do siebie, żeby dało się go pociąć
    def __init__(k): import numpy as np; k.ob = np.zeros((H, W, 3), np.uint8)  # noqa: E702


# ================================================================== 1. ZERO HOUR kontra ziewanie
STOP, GOLA = Z["STOP"], Z["GOL_A"]; K1 = C.KROKI_L


def E_leniwca(f):  # panel schodzi tak, jak chodzi leniwiec: pięć kroków, po każdym długi odpoczynek
    n = sum(f >= q for q in K1)
    if not n: return None
    t = f - K1[n - 1]; dol = E_OKNO[GORA]; a = POZA[GORA] + (dol - POZA[GORA]) * (n - 1) / 5; return a + (dol - POZA[GORA]) / 5 * (gladko((t + 1) / 9) + 0.07 * math.exp(-t / 5) * math.sin(t * 0.8) * (t > 7))


def E_zegara(f): kon = f - (_do("g09") + 4); return E_leniwca(f) if kon < 0 else zjazd(kon, GORA, dl=11)


@od_do(K1[0], _do("g09") + 16, 4)
def zegar(k):
    f = k.f; E = E_zegara(f)
    zost = 5 - sum(f >= q for q in K1[1:]) if f < STOP else 0; t = "0:0%d" % zost; e0 = f - (STOP if not zost else K1[5 - zost]); a = Z["g08"] if "g08" in Z else _od("g08"); pol = a + round(0.5 * (_do("g08") - a)); h = _od("g09")
    kiedy = [a, a + 5, pol, pol + 5, None] + [h + 3 + round(0.62 * (_do("g09") - h) * i / 5) for i in range(4)]
    def litery(i, z): q = f - kiedy[i]; return None if q < 0 else (0, -14 * (1 - zwalnia((q + 1) / 7)), 1, 1, 0, min(1, (q + 1) / 5))  # nazwa pojawia się tak, jak on ją mówi: „HOUR” dopiero po golu
    tyka = max((math.exp(-(f - q) / 2.2) for q in C.TYKA if f >= q), default=0) if STOP <= f < GOLA else 0
    def cyfry(i, z): s = (1 + (0.55 if not zost else 0.16) * math.exp(-e0 / 3) + 0.07 * tyka); return 0, 0, s, s, 0, 1 if z != ":" or not (STOP <= f < GOLA) or tyka > 0.18 else 0.25
    panel(k, GORA, "czas", E, f, [T("leniwiec")], "ZERO HOUR", t, litery=litery, cyfry=cyfry, jasno=0.7 * math.exp(-(f - STOP) / 2.5) if f >= STOP else 0, blysk=(NK - 1, 0.0))


@od_do(C.ZIEWA, _do("g10") + 7, 4)
def ziewa(k):
    f = k.f; e = f - C.ZIEWA; stoi = STOP <= f < GOLA; ff = STOP if stoi else f; budzi = f - _od("g10"); E = E_OKNO[DOL] + (POZA[DOL] - E_OKNO[DOL]) * (1 - zwalnia((e + 1) / 9, 2.2)); kon = f - (_do("g10") + 1)
    if kon >= 0: E = zjazd(kon, DOL)
    sz = gladko((f - STOP + 1) / 4) if stoi else max(0, 1 - (f - GOLA + 1) / 4) if f >= GOLA else 0

    def zzz(p, E):
        x, y, _ = miejsce_liczby(DOL, "Z", 7, E)
        p.etykieta("DEFENSE", 56, brzeg(256, E) + 15 * PX + 38)
        if budzi >= 0: s = wali(budzi, 0.8); p.liczba("?", 7, 104, y, "srodek", ruch=lambda i, z: (0, 0, s, s, 5 * math.sin(0.4 * f), 1)); return
        for i, (xx, px, od) in enumerate(((56, 5, 4), (156, 6, 9), (276, 8, 14))):
            q = (STOP if stoi else f) - C.ZIEWA - od
            if q >= 0: s = wali(min(q, 40), 0.5); p.liczba("Z", px, xx, y + 4 - 9 * i + 7 * math.sin(0.16 * ff + 1.3 * i), "lewo", ruch=lambda i_, z: (0, 0, s, s, 4 * math.sin(0.11 * ff + i), 1))
    panel(k, DOL, "ziewa", E, ff, [T("goryl_pyta" if budzi >= 0 else "goryl_ziewa", dy=-10 * wali(budzi, 0.9) + 10 if budzi >= 0 else 0)], "YAWN", e=e, moc=0, szary=sz, dodaj=zzz)


@od_do(GOLA, _do("g10"), 5)
def gol1(k): slowo(k, GOLA, GOLA + 16, "GOAL!", "czas")


# ================================================================== 2. SUPERNOVA LION kontra EVENT HORIZON
PB, DZ, BEK = Z["PANELB"], Z["DZIURA"], Z["beknal"]; OTW = DZ - 5  # panele zderzają się na środku kadru, a od OTW rozsuwają jak drzwi
ZAM = {GORA: H / 2 - 2, DOL: H / 2 + 2}
POLYKA = [C.ODBICIA + 2 + 10 * i for i in range(3)]; DLM = 15  # kiedy która cyfra 999 rusza do dziury i ile klatek leci


def E_lwa(f, s):
    e = f - PB
    if f < OTW: return POZA[s] + (ZAM[s] - POZA[s]) * (0.45, 0.88, 1.012, 0.996, 1.0)[min(4, e)]
    t = gladko((f - OTW + 1) / 7); return ZAM[s] + (E_OKNO[s] - ZAM[s]) * t


def otwarcie(f): return gladko((f - OTW + 1) / 7)  # 0: drzwi zamknięte i wielkie portrety, 1: zwykłe okno


def dziura_ust(E): x, y, _ = miejsce_liczby(DOL, "∞", 7, E); return x + 6 * 14 * 1.0, y - 56  # lewa pętla nieskończoności: tam znikają cyfry


def _mie2(a, b, t): return a + (b - a) * t


def lew(k):
    f = k.f; e = f - PB; t = otwarcie(f); E = E_lwa(f, GORA); ile = sum(f >= q for q in POLYKA); dx, dy = drganie(e - 2, 26, 5) if e >= 2 else (0, 0); x0, y0, b0 = TW["kotek"]
    def cyfry(i, z): return None if f >= POLYKA[2 - i] else (0, 0, 1, 1, 0, 1)
    tw = [("kotek", _mie2(320, x0, t), _mie2(-520, y0, t), _mie2(820, b0, t), 0, 1)]; slon = (_mie2(320, 176, t), _mie2(-540, -262, t), _mie2(390, 178, t))

    def dodaj(p, E):
        if t < 1:  # wielka liczba przy zamkniętych drzwiach zmniejsza się i idzie na swoje miejsce
            q = wali(e - 4, 0.7) if e >= 4 else 0; x, y, _ = miejsce_liczby(GORA, "999", 7, E); xx, yy, s = _mie2(1010, x, t), _mie2(E - 168, y, t), _mie2(1.62, 1, t)
            if q: p.liczba("999", 7, xx, yy, "prawo", s=s, ruch=lambda i, z: (0, 0, q, q, 0, min(1, (e - 3) / 2))); p.etykieta("ATTACK", xx, yy - 112 * s - 14, "prawo", 6 if t < 0.5 else 4)
        else:
            x, y, _ = miejsce_liczby(GORA, "999", 7, E); p.etykieta("ATTACK", x + 6, y - 124, "prawo"); p.liczba("999", 7, x, y, "prawo", ruch=cyfry)
            if ile == 3 and f >= POLYKA[2] + 6: p.liczba("0", 7, x, y, "prawo", barwy=SZARE)
    return panel(k, GORA, "lew", E, f, tw, "SUPERNOVA LION", e=e if e > 1 else 1, slonce=slon, dodaj=dodaj, moc=1 - ile / 3, jasno=(0.0, 0.0, 0.62, 0.36, 0.14)[e] if e < 5 else 0, dx=dx, dy=dy, tszary=0.7 if ile == 3 else 0, px_nazwy=10 if t < 0.35 else 7, godl=0 if t < 0.8 else 1)


@od_do(PB, BEK + 1, 4)
def lew_k(k): lew(k)


STANY["lew"] = lambda: (lambda k: (setattr(k, "f", BEK), lew(k))[1])(Pusty())


@od_do(BEK + 1, BEK + 18, 4)
def lew_peka(k): rozpad(k, _pekniety("lew"), k.f - BEK - 1, GORA, 300, 1000, 2, 1.5)  # beknięcie zdmuchuje panel lwa


@od_do(PB, BEK + 15, 4)
def horyzont(k):
    f = k.f; e = f - PB; t = otwarcie(f); E = E_lwa(f, DOL) if f < BEK + 8 else zjazd(f - BEK - 8, DOL); dx, dy = drganie(e - 2, 26, 5) if e >= 2 else (0, 0); x0, y0, b0 = TW["ufoludek"]
    polk = max((math.exp(-(f - q - DLM + 3) / 2.6) for q in POLYKA if f >= q + DLM - 3), default=0); bek = f - BEK; je = f >= POLYKA[0] + 6 and bek < 0
    rozc = 1 + 0.10 * sum(f >= q + DLM - 3 for q in POLYKA) * (bek < 0) + (0.24 * math.exp(-bek / 3) * math.cos(bek) if bek >= 0 else 0); tw = [("ufoludek_pelny" if je else "ufoludek", _mie2(730, x0, t), _mie2(620, y0, t), _mie2(980, b0, t), 0, rozc)]; slon = (_mie2(730, 872, t), _mie2(520, 262, t), _mie2(400, 226, t))

    def dodaj(p, E):
        q = wali(e - 8, 0.7) if e >= 8 else 0; x, y, _ = miejsce_liczby(DOL, "∞", 7, E); s = _mie2(1.62, 1, t); xx, yy = _mie2(64, x, t), _mie2(E + 420, y, t)
        if q: a = 1 + 0.30 * polk + (0.5 * math.exp(-bek / 4) * math.cos(0.9 * bek) if bek >= 0 else 0); p.etykieta("DEFENSE", xx - 4, yy - 112 * s - 12 if t < 1 else brzeg(256, E) + 15 * PX + 38, "lewo", 6 if t < 0.5 else 4); p.liczba("∞", 7, xx, yy, "lewo", s=s, ruch=lambda i, z: (0, 0, q * a, q * (2 - a) if a < 1.5 else q * 0.5, 0, 1))
    return panel(k, DOL, "dziura", E, f, tw, "EVENT HORIZON", e=e if e > 1 else 1, slonce=slon, cokol=_mie2(102, 56, t), dodaj=dodaj, jasno=(0.0, 0.0, 0.62, 0.36, 0.14)[e] if e < 5 else 0, dx=dx, dy=dy + (drzyj(f, 5)[1] if 0 <= bek < 6 else 0), px_nazwy=10 if t < 0.35 else 7, godl=0 if t < 0.8 else 1)


def makaron(k, d, p, e, dl):  # cyfra rozciąga się w nitkę wzdłuż krzywej p (cztery punkty) i znika w jej końcu; e: klatki od ruszenia
    d = d[14:-22]; n = 30; h = d.shape[0]; gl, og = zwalnia((e + 1) / (0.62 * dl), 1.7), gladko((e - 0.30 * dl) / (0.70 * dl)); b = lambda u: tuple((1 - u) ** 3 * p[0][i] + 3 * (1 - u) ** 2 * u * p[1][i] + 3 * (1 - u) * u * u * p[2][i] + u ** 3 * p[3][i] for i in (0, 1))
    us = [og + (gl - og) * (1 - (j + 0.5) / n) for j in range(n)]; dlg = h / n
    for j in range(n - 1, -1, -1):  # od ogona do głowy
        u = us[j]
        if u >= 0.995: continue
        v = min(1.0, u + (gl - og) / n); (x, y), (X, Y) = b(u), b(v); s = math.hypot(X - x, Y - y); w = d[int(h * (n - 1 - j) / n):int(math.ceil(h * (n - j) / n)) + 1]; wklej(k.ob, w, (x + X) / 2, (y + Y) / 2, max(0.34, 1 - 0.66 * gladko(1.5 * (gl - og) + 0.7 * u)), max(1.0, (s + 5) / dlg), math.degrees(math.atan2(X - x, Y - y)) if s > 2 else 0)


@od_do(POLYKA[0], BEK, 5)
def spaghetti(k):
    x, y, _ = miejsce_liczby(GORA, "999", 7, E_OKNO[GORA]); ux, uy = dziura_ust(E_OKNO[DOL]); lit, sz = kroki("999", 7, 2)
    for i, q in enumerate(POLYKA):
        e = k.f - q; a = 2 - i
        if 0 <= e < DLM + 3: makaron(k, znak("9", "lew", 7), ((x - sz + lit[a][1] + 42, y - 56), (430 + 40 * i, y + 40), (120 + 70 * i, 900), (ux, uy)), e, DLM)


@od_do(BEK + 2, BEK + 17, 5)
def obrona2(k):
    if not po_cieciu("pojedynki", BEK + 8, k.f): slowo(k, BEK + 2, BEK + 16, "SAVED!", "dziura")  # na następnym ujęciu w tym miejscu jest twarz kotka


# ================================================================== 3. MOONFALL HOWL kontra CARDBOARD TITAN
KS, TY, R8, OB = Z["KSIEZYC"], Z["TYTAN"], Z["RAZY8"], Z["OBRONA"]; ROWNE = round(C.LAPIE8[-1]) + 5  # klatka, w której z 900 × 8 robi się 7.2K


def napiecie(f): return 0 if f < R8 else min(1, (f - R8) / 14) if f < OB else 0


def ksiezyc(k):
    f = k.f; e = f - KS + 1; dx, dy = drganie(e - 2, 30, 8) if e >= 2 else (0, 0); a, b = drzyj(f, 3.4 * napiecie(f), 1); rowne = f - ROWNE
    return panel(k, GORA, "ksiezyc", wjazd(e, GORA), f, [T("cien", sk=1 + 0.04 * napiecie(f))], "MOONFALL HOWL", "7.2K", e=e, jasno=0.6 * math.exp(-(e - 2) / 1.6) if e >= 2 else 0, dx=dx + a, dy=dy + b, cyfry=None if rowne < 0 else lambda i, z: (*drzyj(f, 1.5, i), 1 + 0.18 * math.exp(-rowne / 3), 1 + 0.18 * math.exp(-rowne / 3), 0, 1))


@od_do(KS - 1, OB, 4)
def ksiezyc_k(k): ksiezyc(k)


STANY["ksiezyc"] = lambda: (lambda k: (setattr(k, "f", OB - 1), ksiezyc(k))[1])(Pusty())


KON3 = C.KCIUK - 1  # tu goryl wyciąga z pudeł kciuk: ma być widać tylko jego


@od_do(OB, KON3, 4)
def ksiezyc_peka(k): rozpad(k, _pekniety("ksiezyc"), k.f - OB, GORA, 640, 500, 3, koniec=KON3 - OB)


def moc_tytana(f):  # pasek leci w dół szarpnięciami, tuż przed pomocą zostają dwa klocki; każda rękawica dokłada swoje
    if f >= R8: n = sum(f >= q for q in C.LAPIE8); return 0.10 + 0.90 * n / 8
    t = max(0, min(1, (f - TY - 6) / (_do("g14") - TY - 10))); return 1 - 0.90 * (math.floor(t * 9) + gladko((t * 9 % 1) * 3)) / 9 if t < 1 else 0.10


@od_do(TY - 1, OB + 16, 4)
def tytan(k):
    f = k.f; e = f - TY + 1; E = wjazd(e, DOL) if f < OB + 9 else zjazd(f - OB - 9, DOL); m = moc_tytana(f); ug = (1 - m) if f < R8 else 1 - m; nac = napiecie(f); a, b = drzyj(f, 3.4 * nac + 2.2 * (0 < m < 0.6) * (f < R8), 2); n = sum(f >= q for q in C.LAPIE8) if f >= R8 else 0; ost = round(m * NK)
    klepie = max((math.exp(-(f - q) / 2.0) for q in C.LAPIE8 if f >= q), default=0) if f < ROWNE else 0; r = f - ROWNE

    def dodaj(p, E):
        x, y, _ = miejsce_liczby(DOL, "900", 7, E); p.etykieta("DEFENSE", x - 4, brzeg(256, E) + 15 * PX + 38)
        if r < 0:
            q = wali(e - 3, 0.5) if e >= 3 else 0; s = q * (1 - 0.05 * (1 - m)); p.liczba("900", 7, x, y, ruch=lambda i, z: (*drzyj(f, 2.2 * (m < 0.6) * (f < R8), i), s, s, 0, 1), barwy=CZERW if m <= 0.35 and f < R8 and f // 4 % 2 else None)
            if n: s = 1 + 0.45 * klepie; p.liczba("×%d" % n, 7, x + 304, y, ruch=lambda i, z: (0, 0, s if i else 1, s if i else 1, 0, 1), barwy=ROZ)
        else: s = 1 + 0.6 * math.exp(-r / 2.4) * math.cos(1.1 * r); p.liczba("7.2K", 7, x, y, ruch=lambda i, z: (*drzyj(f, 1.5 * (f < OB), i + 9), s, s, 0, 1))
    panel(k, DOL, "tytan", E, f, [T("tytan", dy=54 * ug, sx=1 + 0.05 * ug)], "CARDBOARD TITAN", e=e, moc=m, blysk=(ost, 0.9 if f < R8 and 0 < m < 1 and f // 2 % 2 else 0), dodaj=dodaj, jasno=max(0.5 * math.exp(-(e - 2) / 1.6) if e >= 2 else 0, 0.10 * klepie, 0.6 * math.exp(-r / 2.0) if r >= 0 else 0), dx=a, dy=b + (22 * ug if f < OB else 0) - 10 * klepie)


@od_do(OB, KON3, 5)
def obrona3(k): slowo(k, OB + 1, KON3, "SAVED!", "tytan")


# ================================================================== 4. NINE LIVES kontra ROOM FOR 8
ZY, GB = Z["ZYCIA"], Z["GOL_B"]; KON4 = Z["uscisk"] - 3
MINUS, OSIEM = (lambda s: (s[1], s[2]) if len(s) > 2 else (_od("g16") + 11, _od("g16") + 22))([_od("g16") + round((_do("g16") - _od("g16")) * q) for q in (0, 0.30, 0.55)])


@od_do(ZY - 1, KON4, 4)
def dziewiec(k):
    f = k.f; e = f - ZY + 1; E = wjazd(e, GORA) if f < KON4 - 6 else zjazd(f - KON4 + 6, GORA); n = max(1, sum(f >= q for q in C.KOPIE9)); r = f - GB; t = "9" if f < MINUS else "9−" if f < OSIEM else "9−8" if r < 0 else "1"; e1 = f - (GB if r >= 0 else OSIEM if f >= OSIEM else MINUS if f >= MINUS else ZY + 1.4 * (n - 1))
    if t == "9": t = str(n)
    s = 1 + 0.5 * math.exp(-e1 / 2.4) * math.cos(1.1 * e1)
    def cyfry(i, z): return (0, 0, s, s, 0, 1) if i == len(t) - 1 else (0, 0, 1, 1, 0, 1)
    panel(k, GORA, "zycia", E, f, [T("dziewiatka")], "NINE LIVES", t, e=max(3, e) if e >= 2 else e, cyfry=cyfry, px=7 if r < 0 else 9, jasno=max(0.5 * math.exp(-(e - 2) / 1.6) if e >= 2 else 0, 0.8 * math.exp(-r / 2.4) if r >= 0 else 0), dx=drganie(e - 2, 18, 4)[0] if e >= 2 else 0)


@pam
def gniazdo(pelne):  # miejsce na jedną piłkę: pusty dołek albo piłka z klocków, 7 × 7 pikseli
    import cv2
    import numpy as np
    r = (".kkkkk.", "kkkkkkk", "kkkkkkk", "kkkkkkk", "kkkkkkk", "kkkkkkk", ".kkkkk.") if not pelne else (".bbbbb.", "bWWWWWb", "bWWnWWb", "bWnnnWb", "bWWnWWb", "bsWWWsb", ".bbbbb."); b = dict(k=(12, 8, 34, 255), b=(30, 18, 60, 255), W=(255, 255, 255, 255), n=(40, 26, 80, 255), s=(190, 190, 226, 255)); b["."] = (0, 0, 0, 0); return cv2.resize(np.array([[b[z] for z in q] for q in r], np.uint8), None, fx=PX, fy=PX, interpolation=cv2.INTER_NEAREST)


def horyzont8(k):
    f = k.f; e = f - ZY + 1; n = sum(f >= q for q in C.LYKA); lyk = max((math.exp(-(f - q) / 1.8) for q in C.LYKA if f >= q), default=0); pelny = f - C.LYKA[-1]; a, b = drzyj(f, 2.6 * (pelny > 3) + 1.4 * (pelny > 3) * (f >= OSIEM), 3)

    def dodaj(p, E):
        q = wali(e - 4, 0.5) if e >= 4 else 0; y0 = brzeg(256, E) + 15 * PX; p.etykieta("DEFENSE", 56, y0 + 38)
        if not q: return
        if pelny < 4: y = y0 + 112; p.liczba("ROOM FOR", 7, 60, y, g=1, ruch=lambda i, z: (0, 0, q, q, 0, 1)); s = q * (1 + 0.35 * lyk); p.liczba(str(8 - n), 8, 60 + 7 * 58, y + 12, g=2, ruch=lambda i, z: (0, 0, s, s, 0, 1)) if False else p.liczba(str(8 - n), 10, 60 + 7 * 58, y + 10, g=1, ruch=lambda i, z: (0, 0, s, s, 0, 1), barwy=CZERW if n >= 6 else None)
        else: s = 1 + 0.4 * math.exp(-(pelny - 4) / 3) + 0.03 * math.sin(1.3 * f); p.liczba("FULL!", 10, 60, y0 + 122, g=1, ruch=lambda i, z: (0, 0, s, s, 0, 1), barwy=CZERW if f // 5 % 2 else None)
        for i in range(8):
            t = f - C.LYKA[i]; d = gniazdo(t >= 0); s = wali(t, 0.6) if t >= 0 else 1; wys = 0 if t >= 0 else 0; p.wklej(d, 60 + 28 + 64 * i, y0 + 168 + wys, q * s)
    return panel(k, DOL, "dziura", wjazd(e, DOL), f, [T("ufoludek_pelny" if n else "ufoludek", dx=-7 * n, sx=1 + 0.035 * n + 0.10 * lyk, dy=-8 * lyk)], "EVENT HORIZON", e=e, moc=1 - n / 8 * 0.95, dodaj=dodaj, jasno=max(0.5 * math.exp(-(e - 2) / 1.6) if e >= 2 else 0, 0.16 * lyk), dx=a + (drganie(e - 2, 18, 4)[0] if e >= 2 else 0), dy=b)


@od_do(ZY - 1, GB + 1, 4)
def horyzont8_k(k): horyzont8(k)


STANY["osiem"] = lambda: (lambda k: (setattr(k, "f", GB), horyzont8(k))[1])(Pusty())


@od_do(GB + 1, GB + 18, 4)
def horyzont8_peka(k): rozpad(k, _pekniety("osiem"), k.f - GB - 1, DOL, 540, 1500, 4, 1.4)


# ================================================================== 5–7. wymiana: trzy pojedynki po półtorej sekundy
WYM = {1: ("pociag", "robopies", "BULLET EXPRESS", "300KM/H", "lawina", ("tata", "mama"), "AVALANCHE", "MOM+DAD"),
       2: ("pryzmat", "jednorozec", "PRISM OVERDRIVE", "7 COLORS", "siec", ("pajeczyca",), "SILK NET", "8 HANDS"),
       3: ("poludnie", "golab", "HIGH NOON", "12:00", "prad", ("meduza",), "JELLY ZAP", "220V")}
KON7 = C.WYMIANA[3]["koniec"] + 4


def cios(k, n):
    st, tw, nz, wa, so, two, nzo, wao = WYM[n]; f = k.f; od = Z["W%d" % n]; e = f - od + 1; ob = C.WYMIANA[n]["obrona"]; r = f - ob; kon = f - (KON7 - 6) if n == 3 else -1; w = lambda t: 11 if kroki(t, 7, 2)[1] > 460 else 7; pg, pd = (w(wa), 1 if w(wa) == 11 else 2), (w(wao), 1 if w(wao) == 11 else 2)
    m = 1 if r < 0 else max(0, 1 - (r + 1) / 6); s = 0 if r < 0 else min(1, (r + 1) / 5); a, b = drganie(r, 16, n) if r >= 0 else (0, 0); d = drganie(e - 2, 16, n)[0] if e >= 2 else 0
    E = lambda q: wjazd(e, q) if kon < 0 else zjazd(kon, q); hop_ = lambda z: wali(z, 0.55) if z >= 0 else 0
    panel(k, GORA, st, E(GORA), f, [T(tw, kat=-6 * s)], nz, wa, px=pg[0], g=pg[1], e=e + 1, moc=m, blysk=(round(m * NK), 1.0 if 0 < m < 1 else 0), tszary=0.8 * s, szary=0.55 * s, jasno=0.55 * math.exp(-(e - 2) / 1.4) if e >= 2 else 0, dx=d + a, dy=b, cyfry=lambda i, z: (0, 0, hop_(e - 3), hop_(e - 3), 0, 1))
    panel(k, DOL, so, E(DOL), f, [T(q) for q in two], nzo, wao, px=pd[0], g=pd[1], e=e, moc=1, jasno=max(0.55 * math.exp(-(e - 2) / 1.4) if e >= 2 else 0, 0.28 * math.exp(-r / 2.2) if r >= 0 else 0), dx=-d, cyfry=lambda i, z: (0, 0, hop_(e - 5), hop_(e - 5), 0, 1))


for _n in (1, 2, 3): od_do(Z["W%d" % _n] - 1, Z["W%d" % (_n + 1)] + 2 if _n < 3 else KON7, 4)(lambda k, n=_n: cios(k, n)); od_do(C.WYMIANA[_n]["obrona"], C.WYMIANA[_n]["obrona"] + 13, 5)(lambda k, n=_n: slowo(k, C.WYMIANA[n]["obrona"], C.WYMIANA[n]["obrona"] + 13, "SAVED!", WYM[n][4]))


# ================================================================== 8. SHADOW SWARM w zupełnej ciemności: z paneli zostały kreski i oczy
RO, GC = Z["ROJ"], Z["GOL_C"]; KON8 = min(GC + 3, _od("g19") + 1); NOCNE = lambda b, ile: tuple(tuple(q * ile for q in w) for w in (b, b, b, mie(b, (0, 0, 0), 0.45), (3, 2, 9)))  # litery w ciemności: jedna barwa, przygaszona


@pam
def _cien8():  # rój świeci mocniej od przygaszonych liter, więc tuż pod nimi jest ciemniej → krycie i wiersz, od którego się zaczyna, osobno dla góry i dołu
    import cv2
    import numpy as np
    w = []
    for s, st, t, x, do, l, dx in ((GORA, "cien", "SHADOW SWARM", 1010, "prawo", "???", 0), (DOL, "ziewa", "CAN'T SEE", 56, "lewo", "?", 10)):
        b = np.zeros((1920, 1080, 3), np.uint8); nazwa(b, s, st, t, E_OKNO[s], x, 0, do); X, Y, D_ = miejsce_liczby(s, l, 7, E_OKNO[s]); liczba(b, l, st, 7, X + dx, Y, D_)
        m = cv2.GaussianBlur(cv2.dilate((b.max(2) > 8).astype(np.float32), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (45, 45))), (0, 0), 12); y = np.flatnonzero(m.max(1) > 0.004); w.append((m[y[0]:y[-1] + 1, :, None], int(y[0])))
    return w


@od_do(RO - 4, KON8, 4)
def roj(k):  # skrzydła zasłaniają po kilka klocków krawędzi naraz; nikt nic nie widzi, więc DEFENSE to znak zapytania
    f = k.f; e = f - RO + 4; kr = min(1, (e + 1) / 5) * min(1, (KON8 - f) / 4); leci = RO <= f < GC; widac = sum((e * 4 > c and not (leci and los(f // 2, c, 88).uniform() < 0.34)) << c for c in range(NK)); wid2 = sum((e * 4 > NK - 1 - c and not (leci and los(f // 2 + 7, c, 89).uniform() < 0.34)) << c for c in range(NK))
    for m, y in _cien8(): c = k.ob[y:y + len(m)]; c[:] = (c * (1 - 0.88 * min(kr, max(0, e - 1) / 5) * m)).astype(c.dtype)
    zarys_na(k, GORA, "cien", E_OKNO[GORA], 0.30, widac, kr); zarys_na(k, DOL, "ziewa", E_OKNO[DOL], 0.26, wid2, kr)
    def pojaw(od): return lambda i, z: None if e < od + i // 2 else (0, 0, 1, 1, 0, min(1, (e - od - i // 2 + 1) / 3))
    nazwa(k.ob, GORA, "cien", "SHADOW SWARM", E_OKNO[GORA], 1010, 0, "prawo", ruch=pojaw(1), kryje=0.62 * kr); nazwa(k.ob, DOL, "ziewa", "CAN'T SEE", E_OKNO[DOL], 56, 0, ruch=pojaw(6), kryje=0.62 * kr)
    x, y, do = miejsce_liczby(GORA, "???", 7, E_OKNO[GORA]); liczba(k.ob, "???", "cien", 7, x, y, do, ruch=lambda i, z: None if e < 6 + 3 * i else (0, 5 * math.sin(0.35 * f + 1.4 * i), *(wali(e - 6 - 3 * i, 0.5),) * 2, 5 * math.sin(0.3 * f + i), 1), barwy=NOCNE((196, 132, 255), 0.62), kryje=kr)
    x, y, do = miejsce_liczby(DOL, "?", 7, E_OKNO[DOL]); liczba(k.ob, "?", "ziewa", 7, x + 10, y, do, ruch=lambda i, z: None if e < 12 else (0, 0, *(wali(e - 12, 0.6),) * 2, 7 * math.sin(0.5 * f), 1), barwy=NOCNE((190, 176, 250), 0.62), kryje=kr)
    EO.para(k.ob, "smok", 186, E_OKNO[GORA] - 235, 9.4, min(1, e / 4) * (1.0 if f < GC else 0.55), (0.5, -0.5), kryje=kr, jasno=0.92, luna=0.22)
    p = ((-1, 0.5), (1, 0.0), (-1, -0.5), (0.5, 1.0), (1, -0.5))[(e // 7) % 5]; EO.para(k.ob, "goryl", 866, E_OKNO[DOL] + 232, 8.0, min(1, max(0, e - 5) / 4) * EO.mrug(f, 5), p, kryje=kr, jasno=0.62, luna=0.12)


# ================================================================== 9. „pof”: najcichszy gol świata, więc i panel mówi szeptem
PC, GOL9 = Z["pofC"], C.PUF; KON9 = _od("g26"); RAMKA9 = (190, 1090, 890, 1400)


@pam
def _ramka9():  # malutki panel: ramka z kresek i ukośna krawędź w schodkach pośrodku, wszystko ledwo widoczne → duszek 700 × 310
    import cv2
    import numpy as np
    A = np.zeros((62, 140, 4), np.uint8); b = STYL["cien"]["pasy"][1]; c = tuple(int(q * 0.30) for q in b); A[1:-1, 1:-1] = (4, 3, 11, 215)
    for y in (0, 61): A[y, 1:-1] = (*c, 255)
    for x in (0, 139): A[1:-1, x] = (*c, 255)
    for i in range(20):
        y = 21 + i; A[y, 7 * i:7 * i + 6] = (*(int(q * 0.42) for q in b), 255); A[y + 1, 7 * i:7 * i + 7] = (*(int(q * 0.16) for q in b), 255)
    A[..., :3] = (A[..., :3].astype(np.uint16) * A[..., 3:] // 255).astype(np.uint8); return cv2.resize(A, None, fx=5, fy=5, interpolation=cv2.INTER_NEAREST)


@od_do(PC + 4, KON9, 4)
def pof9(k):
    f = k.f; e = f - PC - 4; g = f - GOL9; kr = min(1, (e + 1) / 5) * min(1, (KON9 - f) / 4); tr = kr * (1.0 if g < 0 else max(0.30, 1 - 0.2 * (g + 1))); x0, y0, x1, y1 = RAMKA9; wklej(k.ob, _ramka9(), x0, y0, kryje=kr, trzymaj=(0, 0)); M, U = EO.OCZY["pisklak"][1], EO.OCZY["ufoludek"][1]
    def pisz(t, px, x, y, b, ile, od, do="lewo"):
        if e >= od: liczba(k.ob, t, "cien", px, x, y, do, 1, barwy=NOCNE(b, ile), kryje=tr * min(1, (e - od + 1) / 4))
    EO.para(k.ob, "pisklak", x0 + 92, y0 + 74, 7.0, min(1, (e + 1) / 4) * EO.mrug(f, 3), (0.0, 0.0), kryje=tr, jasno=0.70, luna=0.12); pisz("POF", 6, x0 + 410, y0 + 82, M, 0.58, 2); pisz("ATTACK", 3, x1 - 24, y0 + 42, M, 0.38, 2, "prawo"); pisz("2", 9, x1 - 24, y0 + 126, M, 0.78, 3, "prawo")
    EO.para(k.ob, "ufoludek", x1 - 96, y1 - 66, 8.0, min(1, max(0, e - 3) / 4), (0.0, 1.0), kryje=tr, jasno=0.62, luna=0.12); pisz("LOOKING UP", 6, x0 + 128, y1 - 46, U, 0.46, 6); pisz("DEFENSE", 3, x0 + 26, y1 - 118, U, 0.30, 6); pisz("0", 9, x0 + 40, y1 - 32, U, 0.62, 7)
    if g >= 0: liczba(k.ob, "GOAL.", "cien", 8, 540, (y0 + y1) / 2 + 32, "srodek", 1, ruch=lambda i, z: None if g < i else (0, 0, 1, 1, 0, min(1, (g - i + 1) / 3)), barwy=NOCNE((226, 222, 240), 0.72), kryje=kr)


# ================================================================== 10. TWIN DRAGONS kontra SUPERNOVA LION ×2
SM, LW, ZD_, PF, PL, PK = Z["SMOKI"], Z["LWY"], Z["ZDERZENIE"], Z["pofD"], C.PLUS2, Z["PEKNIE"]; DRUGI = round(C.KOPIA2[1]); SUMA = C.PCHA[0]; DOLOZ = PL + 8  # „+2” doleciało: 16,000,002
KON10 = PK + 14


def pcha(f):  # jak mocno wszystko drży: rośnie z każdym pchnięciem w plecy, a w ciszy przed „pof” stoi
    if f < ZD_ or f >= PF - 3: return 0.0
    return 0.35 + 0.65 * sum(f >= q for q in C.PCHA) / len(C.PCHA)


def pchniecie(f): return max((math.exp(-(f - q) / 2.4) for q in C.PCHA if f >= q), default=0) if f < PF - 3 else 0


def rolka(f, od, dl, n):  # cyfry kręcą się i stają po kolei od lewej
    t = "{:,}".format(n); w = ""; nr = 0
    for z in t: w += z if not z.isdigit() or f - od >= dl * (0.35 + 0.65 * nr / 8) else str(int(los(f, nr, 3).integers(0, 10))); nr += z.isdigit()
    return w


def smoki(k):
    f = k.f; e = f - SM + 1; a, b = drzyj(f, 4.2 * pcha(f), 5); q = pchniecie(f); t = rolka(f, SM + 3, 14, 16000000)
    return panel(k, GORA, "smoki", wjazd(e, GORA), f, [T("smok", sk=1 + 0.03 * q)], "TWIN DRAGONS", t, px=11, g=1, e=e, jasno=max(0.6 * math.exp(-(e - 2) / 1.6) if e >= 2 else 0, 0.10 * q), dx=(drganie(e - 2, 26, 6)[0] if e >= 2 else 0) + a, dy=b + 10 * q)


@od_do(SM - 1, PK, 4)
def smoki_k(k): smoki(k)


STANY["smoki"] = lambda: (lambda k: (setattr(k, "f", PK - 1), smoki(k))[1])(Pusty())


@od_do(PK, PK + 18, 4)
def smoki_pekaja(k): rozpad(k, _pekniety("smoki"), k.f - PK, GORA, 700, 480, 6)


@od_do(LW - 1, KON10, 4)
def lwy(k):
    f = k.f; e = f - LW + 1; E = wjazd(e, DOL) if f < KON10 - 6 else zjazd(f - KON10 + 6, DOL); a, b = drzyj(f, 4.2 * pcha(f), 7); q = pchniecie(f); d = f - DRUGI; r = f - SUMA; w = f - DOLOZ; t = "8,000,000" if r < 0 else "16,000,000" if w < 0 else "16,000,002"; px = 11
    s = 1 + (0.35 * math.exp(-r / 2.6) * math.cos(r) if 0 <= r < 30 else 0)
    def cyfry(i, z):
        if w >= 0 and i == len(t) - 1: u = wali(w, 0.9); return 0, -26 * math.exp(-w / 3), u, u, 0, 1
        return (0, 0, s, s, 0, 1) if e >= 3 else None

    def dodaj(p, E):
        if d >= 0 and r < 0: u = wali(d, 1.1); p.liczba("×2", 11, 56 + kroki("SUPERNOVA LION", 7, 1)[1] + 28, brzeg(760, E) + 112, g=1, ruch=lambda i, z: (0, 0, u, u, -4, 1), barwy=JASNE)
        elif 0 <= r < 6: u = r / 6; p.liczba("×2", 11, _mie2(735, 420, u), _mie2(brzeg(760, E) + 112, E + 220, u), g=1, ruch=lambda i, z: (0, 0, 1 - 0.5 * u, 1 - 0.5 * u, 0, 1 - u), barwy=JASNE)  # „×2” wskakuje do liczby
    tw = [T("kotek_l", sk=1 + 0.03 * q)] + ([T("pisklak", dy=-50 * abs(math.sin(min(1, d / 7) * math.pi)), dx=120 * (1 - zwalnia((d + 1) / 5)))] if d >= 0 else [])
    panel(k, DOL, "lew", E, f, tw, "SUPERNOVA LION", t, px=px, g=1, e=e, cyfry=cyfry, jasno=max(0.6 * math.exp(-(e - 2) / 1.6) if e >= 2 else 0, 0.10 * q, 0.75 * math.exp(-w / 2.6) if w >= 0 else 0), dx=(drganie(e - 2, 26, 6)[0] if e >= 2 else 0) + a, dy=b - 10 * q, dodaj=dodaj)


def kopniak():  # gdzie stopa małego dotyka kupra lwa: tam jest „pof” i stamtąd wylatuje „+2”
    q = M.gdzie("final5", "/pisklak/NogaP$", PF, None); x, y = (q[0] + 0.45 * q[2], q[1]) if q else (440, 900); return (x, y) if 100 < x < 980 and 520 < y < 1120 else (440, 900)


@od_do(PL - 1, DOLOZ + 1, 5)
def plus2(k):  # „+2” z miejsca kopnięcia skacze łukiem na ostatnią cyfrę dolnego panelu
    e = k.f - PL
    if e < 0: return
    u = min(1, e / 8); sz = kroki("16,000,000", 11, 1)[1]; x, y, _ = miejsce_liczby(DOL, "16,000,000", 11, E_OKNO[DOL], 1); X, Y = x + sz - 33, y - 44; v = gladko(u); a, b = kopniak(); liczba(k.ob, "+2", "lew", 8, _mie2(a, X, v), _mie2(b, Y, v) - 190 * math.sin(math.pi * u) + 64, "srodek", 2, s=wali(e, 0.6) * (1 - 0.35 * u), barwy=CZERW)


# ================================================================== wynik na dwóch sznurkach pod górnym panelem
def _wynik(od, do, E, pada=None):  # E(f): krawędź panelu w połowie szerokości; tabliczka wysuwa się zza niego dopiero, gdy stoi; pada: klatka, w której panel pęka
    def rysuj(k): e = k.f - od; TAB.wisi(k, brzeg(TAB.XW, E(k.f)) - 150 * (1 - wali(e, 0.35) if e < 6 else 0))
    od_do(od, do, 3)(rysuj)
    if pada is not None: od_do(pada, pada + 14, 3)(lambda k: TAB.wisi(k, brzeg(TAB.XW, E_OKNO[GORA]), spada=k.f - pada + 1))


_wynik(K1[1] + 8, _do("g09") + 16, E_zegara)
_wynik(DZ + 3, BEK + 1, lambda f: E_OKNO[GORA], BEK + 1)
_wynik(KS + 5, OB, lambda f: E_OKNO[GORA], OB)
_wynik(ZY + 5, KON4, lambda f: E_OKNO[GORA] if f < KON4 - 6 else zjazd(f - KON4 + 6, GORA))
_wynik(Z["W1"] + 5, KON7, lambda f: E_OKNO[GORA] if f < KON7 - 6 else zjazd(f - KON7 + 6, GORA))
_wynik(SM + 5, PK, lambda f: E_OKNO[GORA], PK)
