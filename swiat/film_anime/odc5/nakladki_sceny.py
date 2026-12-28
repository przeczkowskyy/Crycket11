# -*- coding: utf-8 -*-
"""Odcinek 5: dźwięki napisane na obrazie. Tylko tam, gdzie mówią coś, czego sam obraz nie powie: że czas stanął, że kosmita beknął, skąd w ciemności przyszedł dźwięk.
Klatki są te same co w dźwięku (chwile.py, zdarzenia scenariusza, a w ciemności wprost sonar.json, z którego rysownik bierze kontury), nic nie jest wpisane na sztywno.
Miejsca: póki sceny nie ma, zapasowe; gdy jest, słowo samo staje przy głowie albo piłce (nakladki_miejsca.py). W pojedynkach słowa mieszczą się w oknie między panelami i stoją pod GOAL! i SAVED!.
W ciemności (szept) słowo jest białe tylko w chwili dźwięku, potem stygnie jak kontury: do bursztynu (nasi) albo błękitu (kosmiczni), i gaśnie razem z nimi; czerń zostaje czarna."""
import json, math, os, re
import cv2
import numpy as np
import chwile as C
import nakladki_miejsca as M
import nakladki_pismo as P
import odcinek as OD
import scenariusz as SC
from nakladki_ciecia import ciecia, po_cieciu
from nakladki_pismo import BIEL, pam, wklej
from nakladki_os import CIECIA, hop, los, od_do, wali
from nakladki_serial import wklej_slowo
Z = SC.ZD; od, do, U, zd, R = C.od, C.do, C.U, C.slowo, P.rzad
OKNO, OKNO_G = (60, 505, 940, 1140), (60, 505, 940, 985)  # między panelami; drugie, gdy pod spodem ktoś mówi


# ------------------------------------------------------------------ gdzie na kadrze
@pam
def glowa(scena, kto, f):  # → (x, y, promień) głowy albo None, gdy sceny nie ma lub postać jest poza kadrem
    for wz in ("/(kos_)?%s/(BC_)?Glowa$" % kto, "/%s/Kotek$" % kto):
        q = M.gdzie(scena, wz, round(f), None)
        if q and q[2] < 1100 and -80 < q[0] < 1160 and 60 < q[1] < 1700: return q


def przy(scena, kto, f, zapas, dx=0.0, dy=0.0):  # obok głowy, przesunięcie w jej promieniach (na zbliżeniu najwyżej 260 pikseli na promień)
    q = glowa(scena, kto, f); return (q[0] + dx * min(260, q[2]), q[1] + dy * min(260, q[2])) if q else zapas


def czesc(scena, wzor, f, zapas, dx=0.0, dy=0.0):  # obok pojedynczej rzeczy (megafon, iskra), przesunięcie w pikselach
    q = M.gdzie(scena, wzor, round(f), None); return (q[0] + dx, q[1] + dy) if q and q[2] < 900 and 0 < q[0] < 1080 and 100 < q[1] < 1850 else zapas


@pam
def pilka(scena, f, zapas, nad=1.0):  # nad piłką
    q = M.gdzie(scena, "/Pilka", round(f), None); return (q[0] + 0.5 * q[2], q[1] - nad * (q[2] + 58)) if q and q[2] < 220 and 0 < q[0] < 1080 and 100 < q[1] < 1750 else zapas


def nad_pilka(f, zapas, ile):  # szerokie słowo nad wielką piłką: ma jej nie zasłonić; ile: o ile jej promieni wyżej
    q = M.gdzie("final5", "/Pilka", round(f), None); return (540, q[1] - ile * q[2]) if q and q[2] < 320 and 200 < q[0] < 880 and 500 < q[1] < 1200 else zapas


def pof5():  # ostatnie „pof”: zaraz nad miejscem, w którym stopa małego dotyka lwa, żeby było widać i stopę, i dotknięcie
    from nakladki_pojedynki import kopniak; x, y = kopniak(); return x - 6, y - 118


def zza_kadru(scena, f, zapas):  # piłki jeszcze nie widać, bo kamera dopiero się cofa: słowo stoi przy brzegu od jej strony i jedzie razem z nią, gdy piłka wchodzi w kadr
    q = M.gdzie(scena, "/Pilka", f, None); return (q[0] + 0.5 * q[2], q[1] - q[2] - 58) if q else zapas


@pam
def jest(scena, kto, f):  # czy głowę widać w tej klatce; póki sceny nie ma, tak
    return M.scena(scena) is None or any(M.widac(scena, wz, f, 8) for wz in ("/(kos_)?%s/(BC_)?Glowa$" % kto, "/%s/Kotek$" % kto))


def slowko(kiedy, ile, miejsce, tekst, font, em, uk, styl="jasny", pole=None, kol=4.5, kto=None, widac=None, **o):  # miejsce: (x, y) albo funkcja; pole: prostokąt, w którym ma się zmieścić; kto, widac: słowo znika, gdy cięcie zabierze z kadru tę postać albo rzecz
    a = round(kiedy); ile = min([c - a for c in CIECIA if c > a + 3] + [ile])  # słowo nie przechodzi przez cięcie: za nim rzecz, przy której stało, jest już gdzie indziej

    @od_do(a, a + ile, kol)
    def rysuj(k):
        if po_cieciu(k.scena, a + 3, k.f) or kto and not jest(k.scena, kto, k.f) or widac and M.scena(k.scena) and not M.widac(k.scena, widac, k.f, 8): return
        x, y = miejsce() if callable(miejsce) else miejsce
        if pole: k.POLE = pole
        k.dz(a, a + ile, x, y, tekst, font, em, uk, styl, **{"za": False, **o})
        if pole: del k.POLE


# ------------------------------------------------------------------ słowa w ciemności
P.DZWIEKI["noc"] = dict(g=BIEL, d=BIEL, kr=(0, 0, 0), r=0.15, zew=[], bryla=None, nier=0.8, raster=False)
P.DZWIEKI["karmazyn"] = dict(g=(255, 232, 214), d=(236, 60, 62), kr=P.TUSZ, r=0.028, zew=[(0.048, P.TUSZ), (0.078, (196, 24, 52))], bryla=(0.02, 0.07), nier=1.6, raster=True)  # ryk czerwonego smoka
P.DZWIEKI["jadeit"] = dict(P.DZWIEKI["karmazyn"], g=(226, 255, 236), d=(34, 190, 132), zew=[(0.048, P.TUSZ), (0.078, (14, 130, 100))])  # i zielonego
NASI, OBCY, SZARE, FIOLET = (255, 184, 92), (112, 176, 255), (190, 198, 224), (168, 112, 255)


@pam
def _noc(tekst, font, em, uk, z):  # białe litery i miękkie światło dookoła; gruba czarna obwódka wycina pod nimi kontury postaci, inaczej kreska miesza się z kreską
    d, ax, ay = P.dzwiek(tekst, font, em, uk, "noc", z); n = round(em * 0.5); d = cv2.copyMakeBorder(d, n, n, n, n, cv2.BORDER_CONSTANT).astype(np.float32); g = cv2.GaussianBlur(d[..., 0], (0, 0), em * 0.15) * 0.5
    return (d + np.dstack([g, g, g, 0.7 * g]) * (1 - d[..., 3:] / 255)).clip(0, 255).astype(np.uint8), ax + n, ay + n


def szept(k, a, ile, x, y, tekst, em, barwa=NASI, font="potta", uk=None, kat=0.0, jasno=0.85, dryf=(0.0, -0.8), wej="hop", sila=0.7, zimne=1.0):
    e = k.f - a
    if not 0 <= e < ile: return
    j = jasno * min(1, (e + 1) / 2) * math.exp(-max(0, e - 3) / (0.6 * ile)) * min(1, (ile - e) / 4); t = min(1, max(0, (e - 1) / 5)) * zimne; c = np.float32(BIEL) * (1 - t) + np.float32(barwa) * t
    d, ax, ay = _noc(tekst, font, em, uk or R(len(tekst), 1.0, 0.9, 8, 0.92), sum(map(ord, tekst)) % 97 * 10 + (k.f // 3) % 3); s = {"hop": hop, "bum": wali}[wej](e, sila) if wej else 1.0
    q = los(k.f // 2, a, 5).normal(size=2) * (0.02 * em if wej == "bum" else 0); wklej(k.ob, (d * (np.float32((*c, 255)) / 255)).astype(np.uint8), x + dryf[0] * e + q[0], y + dryf[1] * e + q[1], s, s, kat, j, trzymaj=(ax / d.shape[1], ay / d.shape[0]))


def _kadr(z): return 540 + 430 * z["x"], 1000 - 560 * z["g"]  # strona i głębia z dźwięku → zapasowe miejsce na kadrze


def _w_czerni(x, y, f, ile):  # pod cyframi tablicy i nad tym, co zasłania aplikacja, a gdy stoi tam dymek, to nad dymkiem
    import nakladki_zdania
    x, y = min(880, max(120, x)), min(1385, max(420, y))
    for a, b, c, d in nakladki_zdania.zajete(f, f + ile):
        if a - 85 < x < c + 85 and b - 40 < y < d + 40: y = b - 40
    return x, y


def obok(scena, f, zapas):  # z boku piłki, od środka kadru
    q = M.gdzie(scena, "/Pilka", round(f), None); return (q[0] + (1 if q[0] < 540 else -1) * (q[2] + 88), q[1]) if q and q[2] < 220 and 0 < q[0] < 1080 and 100 < q[1] < 1750 else zapas


def krag(f, g):  # „pof” w kręgu, kopnięte w klatce f, oglądane w g: stoi tam, skąd piłka właśnie odleciała; gdy piłka zostaje przy małym, to nad jego głową (nad samą piłką stoi trener Gołąb)
    P0, P1 = (M.gdzie("sonar", "/Pilka", q, None) for q in (f, f + 4)); G0, G1 = (M.gdzie("sonar", "/pisklak/(BC_)?Glowa$", q, None) for q in (f, f + 4))
    if P0 and P1 and G0 and G1 and math.dist([(P0[i] - G0[i]) / G0[2] for i in (0, 1)], [(P1[i] - G1[i]) / G1[2] for i in (0, 1)]) > 1: return P0[0] + 14, P0[1] - 8
    q = M.gdzie("sonar", "/pisklak/(BC_)?Glowa$", g, None); return (q[0] + 0.3 * q[2], q[1] - q[2] - 52) if q else (850, 1070)


with open(os.path.join(OD.TU, "sonar.json"), encoding="utf-8") as _p: DZW = json.load(_p)["zdarzenia"]
UK_POF = R(2, 1.0, 0.9, 8, 0.92)  # „pof” wygląda tak samo od pierwszego odcinka
CZYJE = lambda kto: OBCY if kto in ("smok", "tygrys", "robopies", "ufoludek", "jednorozec", "meduza", "leniwiec") else SZARE if kto in ("bramka", "pilka", "tablica", "stadion") else NASI


@pam
def _lampy(scena):  # głowice reflektorów w kolejności gaśnięcia, wprost z ustawień światła
    try:
        with open(os.path.join(OD.TU, "aktorzy_swiatlo5.luau.txt"), encoding="utf-8") as p: t = p.read()
        w = re.search(r"\n\t\t%s = \{ r = [\d.]+, (.*)" % scena, t[t.index("A.LAMPY5"):]).group(1); return tuple(tuple(map(float, q)) for q in re.findall(r"\{ V3\(([-\d.]+), ([-\d.]+), ([-\d.]+)\)", w))
    except (OSError, ValueError, AttributeError): return ()


def lampa(scena, i, f, zapas):  # gdzie na kadrze jest i-ta lampa; gdy wisi poza kadrem, słowo stoi przy najbliższym brzegu
    w = _lampy(scena)
    if M.scena(scena) is None or i >= len(w): return zapas
    x, y, g = M.na_kadr(scena, w[i], round(f)); return (min(900, max(150, x)), min(980, max(250, y))) if g > 0 else zapas


def _dzwiek(z, i):  # jedno zdarzenie z sonar.json → słowo dokładnie w jego klatce
    f, co, kto, g, sc = z["klatka"], z["co"], z["kto"], z["g"], z["scena"]; x, y = _kadr(z); b = CZYJE(kto); m = 1 - 0.45 * g
    if co == "pof":
        ile = max(12, min(22, z["gasnie"] + 6)); return ile, lambda k: szept(k, f, ile, *_w_czerni(*((850, 1070) if sc == "zgaslo" else krag(f, k.f) if sc == "sonar" and M.scena(sc) else pilka(sc, f, None) or zza_kadru(sc, k.f, (x + 34, y - 74))), f, ile), "ぽふ", 66, b, uk=UK_POF, kat=6, jasno=0.92, dryf=(0.9, -1.4), sila=0.8)
    if co == "tok": return 13, lambda k: szept(k, f, 13, *_w_czerni(*obok(sc, f, (x, y - 74)), f, 13), "トン", round(88 * m), b, "reggae", R(2, 1.0, 0.86, 10, 0.9), 5 if z["x"] < 0 else -6, 0.92, (0.5 if z["x"] < 0 else -0.5, -0.9))
    if co == "stawia": return 12, lambda k: szept(k, f, 12, *_w_czerni(*(lambda x, y: (x + 110, y))(*pilka(sc, f, (x - 50, y - 60))), f, 12), "ことっ", 52, b, uk=R(3, 1.0, 0.8, 4, 0.9), kat=3, jasno=0.7, dryf=(0, -0.5))
    if co == "tup":  # stópki małego: „to, te, to, te”
        def tup(k): q = glowa(sc, "pisklak", f); X, Y = (q[0] - 0.85 * q[2], q[1] + 0.68 * q[2]) if q else (x - 26, y + 40); szept(k, f, 7, *_w_czerni(X, Y, f, 7), "とて"[i % 2], 40, b, kat=(9, -7)[i % 2], jasno=0.62, dryf=(-1.0, -1.2))
        return 7, tup
    if co == "lapa": return 15, lambda k: szept(k, f, 15, *_w_czerni(x + 100, max(1205, y + 60), f, 15), "ズン", 138, b, "dela", R(2, 1.0, 1.1, -4, 0.94), 0, 0.62, (0, 0.6), "bum", 0.5)
    if co == "kopyto": return 12, lambda k: szept(k, f, 12, *_w_czerni(x, max(1130, y + 60), f, 12), "カカッ", 92, b, "reggae", R(3, 1.0, 0.84, 6, 0.86), 0, 0.62, (0, 0.4), "bum", 0.4)
    if co == "macka": return 16, lambda k: szept(k, f, 16, *_w_czerni(x, y + 60, f, 16), "ぬるっ", 84, b, uk=R(3, 0.9, 1.0, -6, 0.86, fala=0.16), jasno=0.6, dryf=(1.2, 0.3))
    if co == "puf": return 18, lambda k: szept(k, f, 18, *_w_czerni(*pilka(sc, f, (x + 20, y - 40), 0.8), f, 18), "ぱふ", 44, NASI, uk=R(2, 1.0, 0.9, 6, 0.94), kat=4, jasno=0.80, dryf=(0.3, -0.6), wej="hop", sila=0.4)
    if co == "klapka": return 16, lambda k: szept(k, f, 16, 446, 312, "カタ", 46, b, "reggae", R(2, 1.0, 0.9, 4, 0.92), -4, 0.6, (0.2, -0.3))
    if co == "roj": m = 1.25 - 0.8 * g; return 7, lambda k: szept(k, f, 7, x, y + 40 + 26 * (-1) ** i, ("バサ", "バサッ")[i % 2], round(118 * m), FIOLET, "reggae", R(2 + i % 2, 1.0, 0.86, 14, 0.86), 6, 0.60, (-9, 2))
    if co == "lampa": m = 1.35 - 0.6 * g; return 9, lambda k: szept(k, f, 9, *lampa(sc, i, f, (x, 700 - 380 * g)), "バチッ", round(96 * m), (255, 150, 60), "reggae", R(3, 1.04, 0.8, 6, 0.86), (7, -8)[i % 2], 0.95, (0, 0), "bum", 0.5)


_ile = {}
for _z in DZW:
    _i = _ile[_z["co"]] = _ile.get(_z["co"], -1) + 1; _w = _dzwiek(_z, _i)
    if _w: od_do(_z["klatka"], _z["klatka"] + _w[0], 4.5)(lambda k, a=_z["klatka"], rys=_w[1]: None if po_cieciu(k.scena, a + 3, k.f) else rys(k))


# ================================================================== ciemno
L5, SK = C.LENIWIEC, (U("ciemno", 2) + 2, zd("g03", 1) - 9)


ILE5 = min([c - L5 for c in CIECIA if c > L5 + 3] + [30])


@od_do(L5, L5 + ILE5, 4.5)
def powieki(k):  # leniwiec otwiera oczy sekundę po wszystkich i nawet „pachi” mówi po literze
    x, y = przy("ciemno", "leniwiec", L5 + 4, (250, 560), 1.2, -0.7); x = min(760, x)
    for i, (z, q) in enumerate((("ぱ", 0), ("…", 6), ("ち", 13))): szept(k, L5 + q, ILE5 - q, x + (0, 62, 122)[i], y - (0, 12, 10)[i], z, (66, 48, 60)[i], OBCY, uk=((0, 0, 1, (-6, 0, 8)[i]),), jasno=0.85, dryf=(0, -0.3), sila=0.3)


for _f in SK: od_do(round(_f), round(_f) + 11, 4.5)(lambda k, f=round(_f): szept(k, f, 11, *przy("ciemno", "pisklak", f, (590, 1010), 2.2, -1.2), "ぴょん", 40, NASI, uk=R(3, 1.0, 0.86, 14, 0.80), jasno=0.80, dryf=(0.5, -1.6), sila=0.8))  # jedna kropka na samym dole; olbrzym jej nie widzi, widz tak


# ================================================================== pojedynki
P7 = "pojedynki"
for _i, _f in enumerate(C.KROKI_L): slowko(_f, 13, lambda f=_f, i=_i: przy(P7, "leniwiec", f, (400 + 52 * i, 900), -1.2, 1.3), "のそ", "potta", 64, R(2, 1.0, 0.9, -4, 0.94), "maly", OKNO, kto="leniwiec", kat=(5, -5)[_i % 2], wej="hop", sila=0.3, dryf=(0, 0.5))  # świat pędzi, a on idzie: jeden krok na 17 klatek
slowko(Z["STOP"], 16, (236, 640), "ピタッ", "dela", 138, R(3, 1.08, 0.84, 7, 0.95), "jasny", OKNO, kat=2, sila=0.5)
for _i, _f in enumerate(C.TYKA): slowko(_f, 7, ((176, 830), (904, 830))[_i % 2], ("チッ", "タッ")[_i % 2], "reggae", 74, R(2, 1.0, 0.72, 6, 0.86), "zloty", OKNO, kat=(-6, 6)[_i % 2], wej="hop", sila=0.5)

slowko(Z["strzalB"], 7, (540, 400), "ドンッ！", "dela", 236, ((0, 0, 1.0, 6), (0.90, -0.05, 1.14, -2), (1.62, 0.16, 0.66, -5), (2.10, -0.02, 0.96, -9)), "huk", za=True, sila=0.7, drzy=4)
slowko(Z["LEWB"] + 2, Z["PANELB"] - Z["LEWB"] - 1, (520, 420), "ガオォォ！", "reggae", 214, ((0, 0, 1.06, 6), (0.90, -0.05, 1.16, -2), (1.62, 0.16, 0.74, -4), (2.12, 0.08, 0.86, -7), (2.66, -0.08, 1.1, -10)), "zloty", za=True, sila=0.7, drzy=4)
slowko(Z["LEWB"] + 7, 10, (930, 792), "ぺらっ", "potta", 62, R(3, 1.0, 0.82, 10, 0.9), "maly", kat=8, wej="hop", dryf=(1.2, -0.6))  # trop: olbrzym szeleści jak plakat; z boku, między okiem a poprzeczką
for _i in range(3): slowko(C.ODBICIA + 5 + 13 * _i, 11, lambda i=_i: przy(P7, "ufoludek", C.ODBICIA + 5 + 13 * i, (520 + 26 * i, 1010 - 34 * i), -1.25, 0.5 - 0.3 * i), "ズルッ", "dela", 74 + 10 * _i, R(3, 1.0, 0.76, -14, 0.92), "jasny", OKNO, kat=0, wej="hop", sila=0.4, dryf=(3, 1), z=40 + _i)


@od_do(Z["beknal"], Z["beknal"] + 24, 4.5)
def burp(k):  # najmniejszy dźwięk po największym strzale
    if po_cieciu(P7, Z["beknal"] + 3, k.f) or not jest(P7, "ufoludek", k.f): return
    a = Z["beknal"]; e = k.f - a; x, y = przy(P7, "ufoludek", a, (470, 860), -1.3, -0.1); x, y = min(700, max(210, x)), min(930, max(770, y)); k.POLE = OKNO_G if a + 24 > od("g11") else OKNO
    k.dz(a, a + 24, x, y, "げふっ", "potta", 128, R(3, 1.0, 0.78, 8, 0.90, luk=0.06), "maly", 6, "hop", 0.8, za=False, dryf=(-0.5, -0.9)); del k.POLE
    if e >= 3: o, l, dx, dy, sz = P.slowo("burp.", "wisnia", 44, "r_ufoludek", 3, 0.0, 0.06); [wklej_slowo(k, d, dx, dy, sz, 44, x + 40 - 0.5 * e, y + 104 - 0.9 * e, hop(e - 3, 0.4), k.wyj(a + 24, 3)) for d in (o, l)]


for _i in range(3): slowko(Z["KSIEZYC"] + 6 + 5 * _i, Z["TYTAN"] - Z["KSIEZYC"] - 6 - 5 * _i, (236 + 262 * _i, 1290 + 22 * _i), "ゴ", "dela", (150, 176, 204)[_i], ((0, 0, 1, (-5, 4, -3)[_i]),), "groza", (60, 1160, 940, 1420), wej="hop", sila=0.7, drzy=4, z=300 + 10 * _i)  # księżyc spada i dudni ziemia: litery leżą na niej, coraz większe
slowko(Z["TYTAN"], 14, (250, 930), "ガシィッ！", "dela", 122, ((0, 0, 1.0, 5), (0.88, -0.03, 1.12, -2), (1.52, 0.14, 0.70, -4), (1.94, 0.10, 0.62, -6), (2.34, -0.04, 1.0, -8)), "huk", OKNO, sila=0.6, drzy=4)


SYP = (Z["OBRONA"] + 5, min([c for c in CIECIA if c > Z["OBRONA"] + 5] + [Z["OBRONA"] + 30]))  # do końca ujęć z robotem


@od_do(*SYP, 4.5)
def pudla(k):  # robot z pudeł się sypie, litery razem z nim
    a = SYP[0]
    for i, z in enumerate("ガラガラ"):
        e = k.f - a - 3 * i
        if e < 0: continue
        w = float(los(i, 61).normal()); d, ax, ay = P.dzwiek(z, "dela", (118, 96, 112, 90)[i], ((0, 0, 1, 0),), "jasny", 20 + i); y = min(1064 - 10 * (i % 2), 912 + 1.5 * e * e); wklej(k.ob, d, (250, 432, 640, 812)[i] + 5 * w, y, hop(e, 0.3), None, (8 - 11 * i % 27) + 5 * w * min(e, 13), k.wyj(a + 25, 5), trzymaj=(ax / d.shape[1], ay / d.shape[0]))


slowko(C.KCIUK, 14, (700, 470), "グッ！", "dela", 104, R(3, 1.0, 0.8, 8, 0.86), "zloty", (60, 330, 940, 1140), kat=4, wej="hop", sila=0.6)  # nad kciukiem, z dala od oczu narysowanych na pudle

for _i in range(4): slowko(C.KOPIE9[2 * _i], min(12 - _i, C.LYKA[0] - 1 - round(C.KOPIE9[2 * _i])), (170 + 216 * _i, 1066 - 12 * _i), "ド", "dela", 124 + 12 * _i, ((0, 0, 1, (-6, 5, -4, 7)[_i]),), "jasny", OKNO, sila=0.5, drzy=3, z=500 + 10 * _i)  # razem z kopnięciami i tylko w tym ujęciu
for _i, _f in enumerate(C.LYKA): slowko(_f, 6, ((170, 800 - 10 * _i), (890, 790 - 10 * _i))[_i % 2], "ぱくっ", "potta", 58 + 4 * _i, R(3, 1.0, 0.76, 8, 0.86), "maly", OKNO_G if od("g16") - 2 <= _f + 6 else OKNO, kat=(-6, 6)[_i % 2], wej="hop", sila=0.6, z=560 + 10 * _i)


@od_do(C.TURLA, Z["GOL_B"], 4.5)
def dziewiata(k):  # dziewiąta piłka turla się pod nim: litery toczą się za nią
    e = k.f - C.TURLA
    if po_cieciu(k.scena, C.TURLA + 3, k.f): return
    for i, z in enumerate("ころころ"):
        q = e - 2.5 * i
        if q >= 0: d, ax, ay = P.dzwiek(z, "potta", 62, ((0, 0, 1, 0),), "maly", 80 + i); wklej(k.ob, d, 300 + 104 * i + 9 * min(q, 6), 934, hop(q, 0.3), None, -38 * q, trzymaj=(ax / d.shape[1], ay / d.shape[0]))


slowko(Z["uscisk"] + 2, 18, (270, 470), "ぎゅっ", "potta", 150, ((0, 0, 1, -8), (0.80, 0.26, 0.78, 6), (1.44, 0.04, 0.78, 12)), "slodki", kat=6, wej="hop", sila=0.7, dryf=(0, -0.7))
W1, W2, W3 = (C.WYMIANA[q] for q in (1, 2, 3))
slowko(W1["obrona"] + 1, 11, (760, 1030), "どさっ", "potta", 118, R(3, 1.05, 0.8, -8, 0.86), "jasny", OKNO, kat=-3, sila=0.5, dryf=(0, 1))
slowko(W2["koniec"], 9, (350, 1070), "きゅっ", "potta", 104, ((0, 0, 1, -6), (0.80, 0.22, 0.72, 6), (1.38, 0.04, 0.72, 10)), "slodki", OKNO, kat=4, wej="hop", sila=0.7)
slowko(W3["obrona"], 11, (300, 960), "ビリビリッ", "reggae", 100, R(5, 1.0, 0.86, 5, 0.80, fala=0.22), "zloty", OKNO, kat=0, sila=0.4, drzy=5)
slowko(W3["koniec"], 13, lambda: przy(P7, "golab", W3["koniec"], (420, 900), 1.4, -0.6), "ぽこん", "potta", 92, R(3, 1.0, 0.84, 10, 0.88), "maly", OKNO, kat=5, wej="hop", sila=0.8, dryf=(0.8, -1.4))


# ================================================================== lampa: prawie nic, tu się rozmawia
_a = do("g27") + 1
slowko(_a, 9, lambda: czesc("lampa", "kos_smok/Megafon$", _a, (800, 900), -90, 20), "カチッ", "reggae", 66, R(3, 1.0, 0.76, 6, 0.86), "maly", kat=4, wej="hop", sila=0.6)  # pstryk: wielki głos był z megafonu
slowko(Z["widzi"] + 3, 9, lambda: przy("lampa", "pisklak", Z["widzi"] + 3, (300, 520), -0.2, -1.6), "ぱち", "potta", 58, R(2, 1.0, 0.9, 6, 0.94), "maly", kto="pisklak", kat=-6, wej="hop", dryf=(-0.4, -0.6))
slowko(Z["widzi"] + 9, 9, lambda: przy("lampa", "smok", Z["widzi"] + 9, (760, 520), 0.2, -1.6), "ぱち", "potta", 58, R(2, 1.0, 0.9, 6, 0.94), "maly", kto="smok", kat=6, wej="hop", dryf=(0.4, -0.6), z=77)
slowko(do("g35") + 6, min(14, Z["iskra"] - round(do("g35")) - 6), lambda: czesc("lampa", "kos_smok/DiodaIskra$", Z["iskra"], (700, 960), -200, -60), "とくん", "potta", 70, R(3, 1.0, 0.86, 4, 0.90), "maly", kto="smok", kat=0, wej="hop", sila=0.3, dryf=(0, -0.4), kryje=0.9)
slowko(Z["iskra"], 12, lambda: czesc("lampa", "kos_smok/DiodaIskra$", Z["iskra"] + 4, (300, 1240), -300, -50), "ぽっ", "potta", 84, R(2, 1.0, 0.8, 8, 0.90), "zloty", kat=4, wej="hop", sila=0.7, dryf=(0, -1.0))

# ================================================================== swiatlo
slowko(C.WAHA, 9, lambda: przy("swiatlo", "smok", C.WAHA, (770, 640), 1.3, -0.9), "カタカタ", "reggae", 52, R(4, 1.0, 0.9, 4, 0.86, fala=0.20), "maly", wej="hop", sila=0.2, drzy=3)  # pokrywa drży mu w łapkach: jeszcze się waha
slowko(Z["SLONCE"] + 2, 16, (530, 470), "パァァッ！", "reggae", 226, ((0, 0, 1.0, 6), (0.80, 0.12, 0.74, 0), (1.32, 0.04, 0.86, -3), (1.84, 0.06, 0.66, -6), (2.30, -0.08, 1.0, -9)), "zloty", za=True, sila=0.6)
for _i in range(3): slowko(Z["SLONCE"] + 19 + 9 * _i, 12, lambda i=_i: czesc("swiatlo", "kos_pokrywa/Pokrywa$", Z["SLONCE"] + 19 + 9 * i, (690 + 66 * i, 1040 + 34 * i), -240 + 150 * i, -360 - 60 * i), "カラ…"[:3 if _i == 2 else 2], "reggae", (80, 66, 54)[_i], R(3 if _i == 2 else 2, 1.0, 0.9, 0, 0.90), "maly", widac="kos_pokrywa/Pokrywa$", kat=(8, -10, 4)[_i], wej="hop", sila=0.3, dryf=(1.6, 0), z=700 + 10 * _i)  # pokrywa kręci się po ziemi, a wszyscy czekają, aż ktoś się zaśmieje
for _i, _x, _y, _e in ((0, 206, 494, 150), (3, 752, 300, 122), (4, 880, 424, 92)): slowko(C.KLEKA[_i], 13 - _i, (_x, _y), "ザッ", "reggae", _e, R(2, 1.0, 0.70, -6, 0.84), "jasny", sila=0.4, z=740 + 10 * _i)  # klękają: tygrys (na ciemnym tyle głowy), jednorożec, meduza (na tle widowni); przy pozostałych nie ma miejsca, które nie jest twarzą
slowko(do("g38") + 1, 16, (190, 1000), "…ザッ", "potta", 92, ((0, 0, 0.7, 0), (0.86, 0.02, 1.0, 4), (1.50, 0.12, 0.70, -4)), "maly", wej="hop", sila=0.2)  # leniwiec klęka ostatni

# ================================================================== final5
RYK = Z["SMOKI"] + 9  # gdy napis TWIN DRAGONS!! zgaśnie, robi się pod smokami pusto
slowko(RYK, 18, (330, 1262), "グオォォッ！", "dela", 138, ((0, 0, 1.04, 6), (0.88, -0.05, 1.16, -2), (1.52, 0.14, 0.68, -4), (1.92, 0.08, 0.78, -6), (2.40, 0.06, 0.62, -8), (2.76, -0.08, 1.0, -10)), "karmazyn", (60, 1160, 940, 1420), sila=0.6, drzy=5)
slowko(RYK + 3, 15, (735, 1360), "グオッ！", "dela", 118, R(4, 1.0, 1.0, 8, 0.86), "jadeit", (60, 1160, 940, 1420), sila=0.5, drzy=4, z=820)
slowko(C.KOPIA2[1] + 3, 15, (850, 1088), "がおっ！", "potta", 84, R(4, 1.0, 0.92, 8, 0.82), "zloty", (60, 505, 985, 1140), sila=0.5, drzy=3, z=850)  # drugi lew jest małego: ryczy tak samo wielki, a pisze się po małemu
slowko(Z["ZDERZENIE"], 15, (540, 1046), "ドォォォン！！", "dela", 150, ((0, 0, 1.0, 7), (0.80, 0.12, 0.72, 3), (1.30, 0.06, 0.82, 0), (1.82, 0.0, 0.92, -3), (2.46, -0.06, 1.14, -6), (3.04, -0.12, 1.1, -9), (3.40, -0.16, 1.1, -11)), "huk", OKNO, sila=0.6, drzy=6)  # pod piłką: oba pyski i piłka między nimi zostają odsłonięte
slowko(Z["pofD"], 12, pof5, "ぽふ", "potta", 66, UK_POF, "maly", kat=6, wej="hop", sila=0.8, dryf=(1, -1.6))  # po największym huku w filmie
slowko(Z["PEKNIE"], 13, lambda: nad_pilka(Z["PEKNIE"], (540, 520), 1.4), "パリーン", "reggae", 176, ((0, 0, 1.0, 6), (0.80, 0.02, 0.84, 0), (1.52, -0.06, 0.92, -6), (2.28, -0.10, 1.0, -9)), "jasny", (60, 340, 940, 1140), za=True, sila=0.6)  # razem z panelem smoków, nad pyskami lwów
slowko(C.ODSUWA, 12, lambda: przy("final5", "ufoludek", C.ODSUWA, (700, 1070), 0.75, 0.75), "すすす…", "potta", 62, R(4, 1.0, 0.8, 0, 0.88), "maly", wej="hop", sila=0.2, dryf=(5, 0))
slowko(Z["GOL_D"], 14, (540, 548), "バサァッ！！", "reggae", 200, ((0, 0, 1.08, 6), (0.84, 0.02, 0.92, 0), (1.44, 0.14, 0.72, -4), (1.86, 0.10, 0.62, -6), (2.28, -0.06, 1.0, -8), (2.62, -0.10, 1.0, -10)), "huk", sila=0.7, drzy=4)

# ================================================================== trzy
slowko(Z["koszulka3"] + 6, 14, lambda: przy("trzy", "smok", Z["koszulka3"] + 6, (770, 640), 1.2, 0.8), "すぽっ", "potta", 104, R(3, 1.0, 0.78, 10, 0.86), "maly", kat=5, wej="hop", sila=0.7, dryf=(0.6, -1.0))
for _i in (0, 1): slowko(Z["koszulka3"] + 12 + 3 * _i, 12, lambda i=_i: przy("trzy", "smok", Z["koszulka3"] + 12, ((430, 470), (650, 450))[i], (-0.7, 0.0)[i], (-2.5, -2.15)[i]), "ぴょこ", "potta", 54, R(3, 1.0, 0.8, 10, 0.80), "maly", kat=(8, -8)[_i], wej="hop", sila=0.9, dryf=(0, -0.8), z=860 + 10 * _i)

# ================================================================== cien5
slowko(Z["zdjecie5"], 9, (270, 560), "パシャッ", "reggae", 132, R(4, 1.0, 0.72, 6, 0.84), "jasny", kat=2, sila=0.5)
@pam
def zblizenie5():  # ujęcie, w którym kotek mówi „…BROTHER.”: → (pierwsza klatka, klatka za ostatnią); lamp na nim nie ma, słychać tylko trzask
    s = od("g52") + 2; w = ciecia("cien5"); a = max((c for c in w if c <= s), default=None); return (a, min((c for c in w if c > s), default=SC.N)) if a is not None and M.widac("cien5", "/kotek/Kotek$", s, 300) else (SC.N, SC.N)


def gasnie(k, i, f):  # lampy strzelają po kolei, każde „バチッ” przy swojej
    a, b = zblizenie5()
    if po_cieciu("cien5", f, k.f) or a <= f + 4 < b: return
    szept(k, f, 9, *lampa("cien5", i, f, (540 + 300 * (-1) ** (i + 1), 420 + 60 * i)), "バチッ", 104 - 9 * i, (255, 150, 60), "reggae", R(3, 1.04, 0.8, 6, 0.86), (7, -8)[i % 2], 0.95, (0, 0), "bum", 0.5)


for _i, _f in enumerate(C.LAMPY5[:-1]): od_do(_f, _f + 9, 4.5)(lambda k, i=_i, f=_f: gasnie(k, i, f))
