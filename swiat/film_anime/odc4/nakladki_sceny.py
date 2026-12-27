# -*- coding: utf-8 -*-
"""Odcinek 4, grafika w kadrach: podpisy postaci, żółte kartki sędziego z licznikiem HANDBALL, ciche „pof” z odcinka 1, miarka „1.00”, pojedynek kart SUPERNOVA LION kontra NINE-TAIL GATE, mały wynik w rogu.
Od PODAJE do g35 (scena „podanie”) nie ma tu nic. Klatki pochodzą ze zdarzeń i głosów w scenariusz.py, miejsca na kadrze z policzonych scen (../nakladki_miejsca.py)."""
import math, os
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import nakladki_miejsca as M
import odcinek as OD
import nakladki_pismo as P
import scenariusz as SC
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_os import drganie, los, od_do, zwalnia
from nakladki_rozmowa import kwestie
from nakladki_serial import karta_strzalu, podpis, slowa, ujecie
from nakladki_tablica import _prost, wynik
Z = SC.ZD; G = {g["id"]: g for g in SC.GLOSY}


# ------------------------------------------------------------------ podpisy postaci
NINE, KACZOR = ujecie("otwarcie", 2), ujecie("otwarcie", 4); SEDZIA = ujecie("otwarcie", 5)
if SEDZIA[1] - SEDZIA[0] < 26: SEDZIA = ujecie("mecz1", 3)  # za krótko, żeby przeczytać: podpis czeka na jego pierwsze słowa
P.STYLE["p_tv"] = P.STYLE["r_komentator"]; P.STYLE["p_kartka"] = P.STYLE["r_sedziaa"]


@od_do(NINE[0] + 5, NINE[1], 5)
def dziewiatka(k): podpis(k, NINE[0] + 5, NINE[1], 78, 216, (("NINE", 104),), "abril", "p_zlo", "宿敵・ナイン", "THE RIVAL")


@od_do(KACZOR[0] + 5, KACZOR[1], 5)
def komentator(k): podpis(k, KACZOR[0] + 5, KACZOR[1], 78, 216, (("THE", 44), ("COMMENTATOR", 66)), "barlow", "p_tv", "実況", barwa=(150, 230, 30))


@od_do(SEDZIA[0] + 4, min(SEDZIA[1], SEDZIA[0] + 60), 5)
def sedzia(k): podpis(k, SEDZIA[0] + 4, min(SEDZIA[1], SEDZIA[0] + 60), 78, 216, (("THE", 44), ("REF", 78)), "anton", "p_kartka", "審判", barwa=(255, 214, 30))


# ------------------------------------------------------------------ „pof”
P_POF = dict(font="potta", uk=P.rzad(2, 1.0, 0.9, 8, 0.92), styl="maly", kat=6, wej="hop", sila=0.8, za=False)  # tak samo jak w odcinku 1


def _pof(k, od, x, y, em, dryf): k.dz(od, od + 12, x, y, "ぽふ", em=em, dryf=dryf, **P_POF)


@od_do(Z["POF"], Z["POF"] + 12, 4)
def pof(k): x, y, r = M.gdzie("mecz1", "/Pilka", Z["POF"], (560, 1150, 70)); _pof(k, Z["POF"], x + 40, y - r - 60, 66, (1, -1.6))


@od_do(Z["pof1"], Z["pof1"] + 12, 4)
def pof_z_kata(k):  # dźwięk dochodzi zza kadru, z tej strony, po której jest kąt
    w = postoje(); lewo = not w or M.na_kadr("szatnia", M.polozenie("szatnia", w[0][0], w[0][1]), k.f)[0] < 540; _pof(k, Z["pof1"], 140 if lewo else 850, 1010, 66, (1.4 if lewo else -1.4, -0.8))


# ------------------------------------------------------------------ HANDBALL ×1 … ×8
RECE = ujecie("mecz1", 3)


@pam
def reczki():  # klatki, w których licznik rośnie: ×1, ×2 i ×5 na trzy słowa sędziego, reszta między nimi, coraz gęściej; ×8 stoi do cięcia ok. pół sekundy
    a, b, c = (int(q["f"]) for w in kwestie() if w["id"] == "g08" for q in slowa(w)); t = max(8, min(15, RECE[1] - 14 - c)); return (a, b, *(round(b + (c - b) * q) for q in (0.48, 0.78)), c, *(round(c + t * q) for q in (0.44, 0.76, 1.0)))


@pam
def _kartka(nr, w=236, h=324):  # kartka sędziego, na niej licznik; ostatnia jest czerwona
    S, p = 2, 10; m = np.zeros(((h + 2 * p) * S, (w + 2 * p) * S), np.uint8); m[p * S:-p * S, p * S:-p * S] = _prost(w * S, h * S, 20 * S); m = P.postrzep(m, 2.0, 120, 1.0, nr); czer = nr == 8; a, b, t = ((250, 60, 66), (212, 20, 46), BIEL) if czer else ((255, 226, 64), (250, 196, 20), TUSZ); y, x = np.mgrid[0:1:m.shape[0] * 1j, 0:1:m.shape[1] * 1j].astype(np.float32); u = np.clip(y * 0.7 + x * 0.3 + 0.04 * P.szum(*m.shape, 60, nr), 0, 1)[..., None]; L = np.zeros_like(m)
    for tekst, wys, sr, lin, f, sw in (("HANDBALL", 40, 0.5, 74, "anton", 0.05), ("×%d" % nr, 150, 0.5, 254, "anton", 0.02), ("ハンド", 32, 0.5, 306, "mincho", 0.10)):
        em = round(wys * S / P._duza(f)); lit, sz = P.uloz(tekst, f, em, sw); s = min(1, (w - 30) * S / sz)
        if s < 1: em = round(em * s); lit, sz = P.uloz(tekst, f, em, sw)
        for zn, q in lit:
            g, dx, dy, _ = P.glif(f, zn, em)
            if g is not None: P._dodaj(L, g, m.shape[1] * sr - sz / 2 + q + dx, (p + lin) * S + dy)
    return P.zloz([(P.obwodka(m, 5 * S), TUSZ), (m, np.float32(a) * (1 - u) + np.float32(b) * u), (P.postrzep(L, 1.4, 60, 0.8, 4), t)], S)


@od_do(*RECE, 4)
def kartki(k):  # każda następna ląduje na poprzednich, trochę krzywo
    for nr, od in enumerate(reczki(), 1):
        e = k.f - od
        if e < 0: break
        q = los(nr, 41); kat = (-7, 5, -11, 9, -4, 12, -9, -5)[nr - 1]; dx, dy = drganie(e, 9, nr); X, Y = 752 + 9 * q.normal(), 430 + 9 * q.normal(); u = zwalnia((e + 1) / 3, 2); s = 1 + (0.42 if nr == 8 else 0.26) * (1 - u) + (0.10 if nr == 8 else 0)
        wklej(k.ob, _kartka(nr), X + dx, Y + dy - 40 * (1 - u), s, kat=kat, kryje=min(1, (e + 1) / 2))


# ------------------------------------------------------------------ miarka: 1.00
KAT, LINIA = ujecie("szatnia", 3), ujecie("podanie", 7); ZOLTY = (255, 222, 70)


@pam
def _liczba():  # za każdym razem ten sam duszek
    S, h = 3, 42; em = round(h * S / P._duza("teg")); lit, sz = P.uloz("1.00", "teg", em, 0.08); m = np.zeros((int(h * S * 2), int(sz + h * S)), np.uint8)
    for zn, q in lit:
        g, a, b, _ = P.glif("teg", zn, em)
        if g is not None: P._dodaj(m, g, h * S / 2 + q + a, h * S * 1.5 + b)
    m = P.obwodka(m, 1.7 * S); return P.zloz([(P.obwodka(m, 6 * S), TUSZ), (m, ZOLTY)], S)


def miarka(k, id, A, B, ile, od, strony=(1, -1)):  # kreska wymiarowa od A do B (punkty świata: środek piłki na początku i na końcu), narysowana w części „ile”; od klatki „od” stoi nad nią 1.00; idzie po tej stronie piłki, która jest niżej na kadrze (strony: 1 na prawo od drogi, -1 na lewo)
    A, B = np.array(A), np.array(B); d = (B - A) / np.linalg.norm(B - A); w = [np.array([M.na_kadr(id, p + np.array([-d[2], 0, d[0]]) * z * 1.35 - (0, 0.8, 0), k.f)[:2] for p in (A, B)]) for z in strony]; a, b = max(w, key=lambda q: q[:, 1].sum())
    a, b = (np.clip(q, (40, 0), (1040, 1920)) + (0, min(0, 1112 - max(a[1], b[1]))) for q in (a, b)); c = a + (b - a) * ile; n = (b - a) / max(1, np.linalg.norm(b - a)); n = np.array((-n[1], n[0])) * 13; m = np.zeros((1920, 1080), np.uint8); q = lambda p: tuple(int(round(v * 16)) for v in p)
    for u, v in ((a, c), (a - n, a + n), *(((c - n, c + n),) if ile > 0.9 else ())): cv2.line(m, q(u), q(v), 255, 5, cv2.LINE_AA, 4)
    P.barwa(k.ob, cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (13, 13))), TUSZ, 0.92); P.barwa(k.ob, m, ZOLTY); e = k.f - od
    if e >= 0: x, y = (a + b) / 2; wklej(k.ob, _liczba(), x, y - 46, 1 + 0.30 * (e < 1) + 0.10 * (e == 1))


@pam
def postoje():  # kopnięcia w kącie: (część, klatka „pof”, klatka postoju, do kiedy stoi) wprost z ruchu piłki w scenie
    return [q for q in M.postoje("szatnia", "/Pilka") if KAT[0] <= q[2] < KAT[1] - 3] if M.scena("szatnia") else []


@od_do(*KAT, 5)
def miarki(k):  # za pierwszym razem kreska rośnie razem z drogą piłki, potem już czeka, a piłka znowu staje równo na jej końcu
    pocz = KAT[0]
    for nr, (i, od, st, do) in enumerate(postoje()):
        if pocz <= k.f < do and (nr or k.f > od):
            A, B, C = (M.polozenie("szatnia", i, f) for f in (od, min(do, KAT[1]) - 1, k.f)); miarka(k, "szatnia", A, B, 1 if nr else float(np.clip(np.linalg.norm(C - A) / np.linalg.norm(B - A), 0.02, 1)), st - 3)
        pocz = do


@od_do(*LINIA, 5)
def miarka_na_linii(k):  # ta sama kreska i ta sama liczba, gdy urzędnik mówi „EXACTLY”
    od = max(LINIA[0] + 4, G["g35"]["od"] + 2); w = [q for q in M.postoje("podanie", "/Pilka") if abs(q[1] - Z["POF2"]) < 9] if M.scena("podanie") else []
    if w and k.f >= od: i, a, st, _ = w[0]; miarka(k, "podanie", M.polozenie("podanie", i, a), M.polozenie("podanie", i, st + 6), min(1.0, (k.f - od + 1) / 4), od + 4, (-1,))  # po prawej leży miarka urzędnika


# ------------------------------------------------------------------ pojedynek: karta strzału kontra tabliczka obrony
LEW, BRAMA, STARCIE, PEKA, GOL2 = (Z[q] for q in ("LEW", "BRAMA", "STARCIE", "PEKA", "GOL2")); MALA, YM = 368 / 1388, 315  # w zderzeniu obie są małe i stoją u góry, wtedy nie zasłaniają pyska ani tarczy
OBRONA = "karta_obrony.png"  # rysuje ją karta_obrony.py


@od_do(LEW + 3, BRAMA, 5)
def karta(k):  # wpada pod lwa, drży od ryku i odlatuje przed cięciem na bramkę
    e = k.f - LEW - 3; u = zwalnia((e + 1) / 5, 2.4); w = max(0, k.f - BRAMA + 4) / 4; s = 0.61 * (1 + 0.16 * math.exp(-0.55 * max(0, e - 4)) * math.cos(1.3 * max(0, e - 4)) * (e >= 4)); dx, dy = (q * 0.5 for q in los(k.f // 2, 9).normal(size=2) * 7 * min(1, e / 6))
    wklej(k.ob, karta_strzalu(), 500 - 900 * (1 - u) + dx + 1000 * w * w, 1272 + dy - 260 * w * w, s, kat=9 * (1 - u) - 1.5 - 14 * w)


def _pchanie(f):  # raz lew spycha tarczę, raz tarcza lwa, coraz mocniej; z pęknięciem wszystko staje na trzy klatki
    e = min(f, PEKA) - STARCIE - 6; return 0 if e < 0 else (8 + 0.5 * e) * math.sin(0.50 * e)


@od_do(BRAMA + 6, PEKA, 5)
def obrona(k):  # wbija się z prawej jak zatrzaśnięta brama; po cięciu na zderzenie maleje i staje naprzeciw lwa
    e = k.f - BRAMA - 6; u = zwalnia((e + 1) / 5, 2.4); w = zwalnia((k.f - STARCIE + 1) / 6, 2) if k.f >= STARCIE else 0; g = max(0, e - 4); dx, dy = drganie(g, 12, 3) if g else (0, 0); s = 0.55 * (1 + 0.12 * math.exp(-0.5 * g) * math.cos(1.4 * g) * (e >= 4))
    wklej(k.ob, karta_strzalu(OBRONA), (550 + 900 * (1 - u) + dx) * (1 - w) + (750 + _pchanie(k.f)) * w, (330 + dy) * (1 - w) + YM * w, s * (1 - w) + MALA * w, kat=(1.5 - 9 * (1 - u)) * (1 - w) + 2 * w)


@pam
def _vs():  # piksele tego samego pisma co na kartach
    im = Image.new("1", (60, 20)); d = ImageDraw.Draw(im); d.fontmode = "1"; d.text((4, 4), "VS", fill=1, font=ImageFont.truetype(os.path.join(OD.KOR, "narzedzia", "podglad", "czcionki", "Silkscreen-Bold.ttf"), 8)); m = np.asarray(im); y, x = np.where(m); m = np.pad(np.kron(m[y.min():y.max() + 1, x.min():x.max() + 1], np.ones((15, 13))).astype(np.uint8) * 255, 26)
    u = np.linspace(0, 1, m.shape[0], dtype=np.float32)[:, None, None]; kol = np.where(u < 0.5, np.float32((255, 250, 236)), np.float32((255, 208, 92))) * np.ones((1, m.shape[1], 1), np.float32); return P.zloz([(P.obwodka(m, 16), (24, 8, 52)), (P.obwodka(m, 6), (222, 34, 60)), (m, kol)], 1)


@od_do(STARCIE + 1, GOL2, 5)
def kontra(k):  # lew z lewej, „VS” pośrodku, iskry z klocków; po pęknięciu lew przelatuje przez miejsce, w którym stała tarcza
    e = k.f - STARCIE - 1; u = zwalnia((e + 1) / 5, 2.4); w = max(0, k.f - PEKA - 2) / max(1, GOL2 - PEKA - 3); x = 250 - 640 * (1 - u) + _pchanie(k.f)
    wklej(k.ob, karta_strzalu(), x + 560 * w * w, YM, MALA * (1 + 0.35 * w), kat=-2 - 3 * w, kryje=1 - 0.8 * w)
    if e < 5 or k.f >= PEKA: return
    X = 500 + _pchanie(k.f)
    for i in range(12):
        t = (k.f + 5 * i) % 10; q = los((k.f + 5 * i) // 10, i + 50); a, r = q.uniform(0, 2 * math.pi), (46 + 13 * t) * q.uniform(0.7, 1.2); b = int(round(17 - 1.5 * t)); a, c = int(X + r * math.cos(a)), int(YM + 0.75 * r * math.sin(a)); k.ob[max(0, c - b // 2):c + (b + 1) // 2, a - b // 2:a + (b + 1) // 2] = ((255, 206, 84), (150, 84, 250), (255, 248, 232))[i % 3]
    wklej(k.ob, _vs(), X, YM, 1 + 0.9 * max(0, 1 - (e - 4) / 4), kat=-5, kryje=min(1, (e - 4) / 2))


@pam
def _kawalki():  # pięć kawałków tabliczki: pęknięcia biegną z miejsca, w które bije lew; brzeg pęknięcia świeci → [(duszek, dx, dy środka od środka tabliczki)]
    d = karta_strzalu(OBRONA); h, w = d.shape[:2]; o = np.array((0.27 * w, 0.52 * h)); q = los(3, 7); rogi = [np.array(p, float) for p in ((0, 0), (w, 0), (w, h), (0, h))]; konce = [np.array(p) * (w, h) for p in ((0.0, 0.30), (0.40, 0.0), (0.78, 0.0), (1.0, 0.74), (0.46, 1.0))]; luki = []
    for p in konce:  # łamana od uderzenia do brzegu
        n = np.array((-(p - o)[1], (p - o)[0])) / np.linalg.norm(p - o); luki.append([o, *(o + (p - o) * t + n * q.uniform(-1, 1) * 30 for t in (0.28, 0.52, 0.76)), p])
    obwod = lambda p: p[0] if p[1] < 1 else w + p[1] if p[0] > w - 1 else w + h + w - p[0] if p[1] > h - 1 else 2 * w + h + h - p[1]; wyn = []; ruch = sorted(range(5), key=lambda i: obwod(konce[i]))
    for a, b in zip(ruch, ruch[1:] + ruch[:1]):
        A, B = obwod(konce[a]), obwod(konce[b]); B += 2 * (w + h) * (B <= A); srod = [r for t, r in sorted((obwod(r) + 2 * (w + h) * z, tuple(r)) for r in rogi for z in (0, 1)) if A < t < B]; wiel = np.int32([*luki[a], *map(np.array, srod), *luki[b][::-1]])
        m = np.zeros((h, w), np.uint8); cv2.fillPoly(m, [wiel], 255, cv2.LINE_AA); c = (d.astype(np.uint16) * m[..., None] // 255).astype(np.uint8); kr = np.zeros((h, w), np.uint8); cv2.polylines(kr, [np.int32(luki[a]), np.int32(luki[b])], False, 255, 13, cv2.LINE_AA); kr = cv2.min(cv2.min(kr, m), d[..., 3])
        c = np.where(kr[..., None] > 127, np.uint8((255, 244, 200, 255)), c); x, y, sz, wy = cv2.boundingRect(m); wyn.append((c[y:y + wy, x:x + sz].copy(), x + sz / 2 - w / 2, y + wy / 2 - h / 2))
    return wyn


@od_do(PEKA, GOL2, 5)
def pekniecie(k):  # trzy klatki stoi rozpęknięta, razem z ciszą, potem kawałki lecą; do gola nie ma po nich śladu
    e = k.f - PEKA; t = max(0, e - 2); X = 750 + _pchanie(k.f); s = MALA * (1.10 + 0.05 * t)
    for i, (d, x, y) in enumerate(_kawalki()):
        n = math.hypot(x, y) or 1; r = 1 + (0.07 if e else 0.03); wklej(k.ob, d, X + x * s * r + (x / n * 46 + 34) * t, YM + y * s * r + y / n * 30 * t + 7 * t * t, s, kat=2 + (-1) ** i * (1.5 + 13 * t), kryje=max(0, 1 - t / 6.5))


# ------------------------------------------------------------------ mały wynik w rogu
@pam
def _cyfry(sc):  # kreski cyfr na tablicy z klocków: diody stadionu bez lamp (lampy to kwadraty 2,5 na 2,6)
    d = M.scena(sc); roz = {q: next((e[2] for e in d["ruch"][q] if e[1] is not None), None) for q in M._ktore(sc, "swiatelka/BC_Dioda")} if d else {}
    return tuple(q for q, w in roz.items() if w is not None and abs(w[0] - 2.5) + abs(w[1] - 2.6) > 0.1)


def _w_rogu(gol, stary, nowy):  # tylko gdy tablicy z klocków nie widać w kadrze ani przy golu, ani tuż po nim
    sc, g = SC.gdzie(Z[gol]); c = min(q for q in M_CIECIA if q > Z[gol]); od, do = max(Z[gol] - 8, max(q for q in M_CIECIA if q <= Z[gol])), min(c, Z[gol] + 48)
    if do - Z[gol] < 14 or _cyfry(sc) and any(M.widac(sc, _cyfry(sc), min(f, c - 1), 90) for f in (Z[gol], Z[gol] + 8, Z[gol] + 20)): return
    od_do(od, do, 5)(lambda k: wynik(k, Z[gol], do, stary, nowy))


M_CIECIA = sorted({s["od"] + u for s in SC.SCENY.values() for u in s["ujecia"]} | {SC.N})
for _g, _a, _b in (("GOL1", "00", "01"), ("GOL2", "01", "11"), ("GOL3", "11", "21")): _w_rogu(_g, _a, _b)
