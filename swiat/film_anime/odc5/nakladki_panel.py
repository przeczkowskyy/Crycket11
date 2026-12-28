# -*- coding: utf-8 -*-
"""Odcinek 5: panel pojedynku z naszej gry, ustawiony pionowo. Strzelec u góry, obrońca u dołu, między nimi okno na akcję. Rysuje się go tak samo jak zrodla/pojedynek/Wspolne/Starcie.luau: krawędź z klocków w schodkach, pasy tła równoległe do krawędzi, kanciaste słońce za głową, godło 16 × 16, litery z klocków; barwy każdego strzału i każdej obrony czytane wprost z ich StylAtaku.luau i StylObrony.luau, więc po zmianie w grze zmienią się też tutaj.
Krawędź jest zarazem paskiem siły: dwadzieścia klocków gaśnie od prawej.
Tu jest sam silnik, bez czasu: co i kiedy pokazać, mówi nakladki_pojedynki.py. Miejsca (umowa z autorami scen w STAN_NAPISY.md): góra nad linią (0, 342)–(1080, 494), dół pod linią (0, 1148)–(1080, 1300).
Portrety: twarze/*.png (robi je twarze.py)."""
import math, os, re
import cv2
import numpy as np
from PIL import Image
import litery
import nakladki_oczy as EO
import nakladki_pismo as P
import odcinek as OD
from nakladki_pismo import H, W, pam, wklej
from nakladki_os import los
PX, KL, NK, SZER = 8, 7, 20, 135  # piksel panelu, szerokość klocka krawędzi w pikselach, ile klocków, szerokość kadru w pikselach
GORA, DOL = -1, 1; E_OKNO = {GORA: 410, DOL: 1240}  # krawędź w połowie szerokości, gdy okno jest otwarte
G_RAMA, G_PLYTA = 4, 10  # grubość krawędzi i płyty pod nazwą, w pikselach
G_COKOL = 56  # dolny panel: na tej głębokości stoi drugi mur, zza którego wystaje portret
TWARZE = os.path.join(OD.TU, "twarze"); POJ = os.path.join(OD.KOR, "zrodla", "pojedynek")

for _z, _w in {",": ".. .. .. .. .. .. ## ## .# #.", ":": ".. .. ## ## .. ## ## ..", "×": "...... ...... ##..## .####. ..##.. .####. ##..## ......", "=": "...... ...... ###### ...... ...... ###### ...... ......", "−": "...... ...... ...... ###### ###### ...... ...... ......",
               "∞": "............ ..##....##.. .####..####. ##..####..## ##...##...## ##..####..## .####..####. ..##....##.."}.items(): litery.ZNAKI.setdefault(_z, _w.split(" "))


# ------------------------------------------------------------------ barwy z gry
def _styl(folder, plik):
    t = open(os.path.join(POJ, folder, plik), encoding="utf-8").read(); b = lambda n: [tuple(map(int, q)) for q in re.findall(r"RGB\((\d+), (\d+), (\d+)\)", re.search(r"\b%s = (\{.*)" % n, t)[1])]
    return dict(nazwa=re.search(r'NAZWA = "([^"]+)"', t)[1], **{n: b(n) for n in ("pasy", "slonce", "pismo", "blysk")})


STYL = {i: _styl("Ataki/" + i, "StylAtaku.luau") for i in ("czas", "lew", "ksiezyc", "zycia", "pociag", "pryzmat", "poludnie", "cien", "smoki")}
STYL.update({i: _styl("Obrony/" + i, "StylObrony.luau") for i in ("dziura", "tytan", "lawina")})
STYL.update({  # czego gra nie ma: ziewający goryl, sieć Lady Eight, piorun meduzy
    "ziewa": dict(nazwa="Yawn", pasy=[(236, 224, 255), (150, 130, 214), (74, 66, 140), (36, 32, 84), (58, 52, 116)], slonce=[(222, 212, 255), (150, 134, 220)], pismo=[(255, 255, 255), (214, 206, 255), (120, 104, 196), (66, 54, 134), (18, 14, 50)], blysk=[(255, 255, 255), (206, 196, 255)]),
    "siec": dict(nazwa="Silk Net", pasy=[(255, 232, 250), (255, 120, 206), (150, 38, 136), (66, 18, 84), (110, 28, 112)], slonce=[(255, 226, 246), (255, 134, 208)], pismo=[(255, 255, 255), (255, 206, 240), (228, 62, 160), (128, 28, 118), (38, 8, 52)], blysk=[(255, 250, 255), (255, 170, 226)]),
    "prad": dict(nazwa="Jelly Zap", pasy=[(236, 255, 255), (120, 240, 255), (236, 92, 178), (94, 26, 110), (150, 44, 140)], slonce=[(255, 250, 190), (255, 226, 84)], pismo=[(255, 255, 255), (190, 250, 255), (52, 176, 236), (62, 58, 190), (24, 12, 66)], blysk=[(255, 255, 255), (170, 246, 255)])})
mie = lambda a, b, t: tuple(float(x) * (1 - t) + float(y) * t for x, y in zip(a, b))
CZERN = (0, 0, 0)


# ------------------------------------------------------------------ siatka panelu
def _siatka(s, n):  # dla n wierszy → głębokość q od krawędzi (0: pierwszy wiersz klocków od strony okna), wiersz klocka v, kolumna w klocku u, numer klocka c
    j, i = np.mgrid[0:n, 0:SZER]; c = i // KL
    q = (n - 21 + c) - j if s == GORA else j - 2 - c  # góra: brzeg klocka c leży pod wierszem n − 21 + c; dół: na wierszu 2 + c
    return q, (G_RAMA - 1 - q if s == GORA else q), i % KL, c


def _y0(s, n, E): return round(E - 76 - (n - 20) * PX) if s == GORA else round(E - 76 - 2 * PX)  # y pierwszego wiersza siatki na kadrze


def brzeg(x, E): return E + (min(NK - 1, max(0, int(x // (KL * PX)))) - 9.5) * PX  # na jakiej wysokości jest krawędź okna nad (pod) punktem x


@pam
def _tlo(s, st, n):  # pasy równoległe do krawędzi
    p = STYL[st]["pasy"]; q, _, _, _ = _siatka(s, n); a, b = np.float32(p[2]), np.float32(mie(p[2], p[3], 0.55)); g = G_RAMA + G_PLYTA + 4
    return np.where((q < g + 5)[..., None], np.float32(p[1]), np.where(((q - g - 5) // 9 % 2 == 0)[..., None], a, b)).astype(np.uint8)


SMUGI = [(G_RAMA + G_PLYTA + 11 + (k * 5) % 7 * 7 + k % 3, (k * 47) % 170, 14 + 7 * (k % 3), 1 + k % 2, k % 2) for k in range(1, 11)]  # głębokość, początek, długość, grubość, która barwa


def _smugi(A, s, st, f):  # kilka jaśniejszych schodków sunie wzdłuż pasów
    p = STYL[st]["pasy"]; b = mie(p[1], p[2], 0.35), mie(p[2], p[1], 0.35); n = A.shape[0]
    for g, x0, dl, gr, ktora in SMUGI:
        x = int((x0 + 0.8 * f * (1 if s == GORA else -1)) % 190) - 40
        for c in range(max(0, x) // KL, min(SZER - 1, x + dl) // KL + 1):
            a, e = max(0, x, c * KL), min(SZER, x + dl, (c + 1) * KL); y = (n - 21 + c) - g - gr + 1 if s == GORA else 2 + c + g
            if e > a and y + gr > 0 and y < n: A[max(0, y):y + gr, a:e] = b[ktora]


def _slonce(A, st, x, y, r):  # kanciaste słońce za głową; wszystko w pikselach panelu
    q = STYL[st]["slonce"]; r = max(2, r); a, b, c, d = max(0, int(x - r)), min(SZER, int(x + r) + 2), max(0, int(y - r)), min(A.shape[0], int(y + r) + 2)
    if a >= b or c >= d: return
    v, u = np.mgrid[c:d, a:b]; o = np.hypot(u - x, v - y) / r; w = A[c:d, a:b]
    for prog, ile in ((1.0, 1.0), (0.86, 0.5), (0.62, 0.18)): w[o < prog] = mie(q[0], q[1], ile)


@pam
def _krawedz(s, st, zywa):  # klocki krawędzi na siatce o stałej wysokości: barwa i maska; zywa: czy klocki świecą, czy zgasły
    n = 20 + G_RAMA + 4; q, v, u, c = _siatka(s, n); w = STYL[st]; lico, jasny, ciemny, obw = w["pismo"][2], w["pasy"][0], w["pismo"][3], w["pismo"][4]
    if not zywa: lico, jasny, ciemny = mie(w["pasy"][3], CZERN, 0.35), mie(w["pasy"][3], w["pasy"][2], 0.25), mie(w["pasy"][3], CZERN, 0.62)
    A = np.zeros((n, SZER, 3), np.float32); r = (q >= 0) & (q < G_RAMA); wyp = (q == (G_RAMA if s == GORA else -1)) & (u >= 2) & (u <= 4); A[r] = lico; A[r & (u == KL - 1)] = mie(lico, ciemny, 0.5); A[r & ((v == 0) | (u == 0))] = jasny; A[r & (v == G_RAMA - 1)] = ciemny; A[wyp] = jasny
    m = (r | wyp).astype(np.uint8); ob = cv2.dilate(cv2.copyMakeBorder(m, 0, 0, 1, 1, cv2.BORDER_REPLICATE), np.ones((3, 3), np.uint8))[:, 1:-1]; A[(ob > 0) & (m == 0)] = obw; return A.astype(np.uint8), ob * 255


@pam
def zarys(s, st, jasno, widac=(1 << NK) - 1):  # panel w ciemności: sama oświetlona kreska klocków krawędzi → duszek na całą szerokość; widac: bity klocków, które widać
    n = 20 + G_RAMA + 4; q, v, u, c = _siatka(s, n); m = ((q >= 0) & (q < G_RAMA) & ((v == 0) | (u == 0))) | ((q == (G_RAMA if s == GORA else -1)) & (u >= 2) & (u <= 4)); m &= (widac >> np.minimum(c, NK - 1)) & 1 == 1
    A = np.zeros((n, SZER, 4), np.uint8); A[m] = (*(int(min(255, b * jasno)) for b in STYL[st]["pasy"][1]), 255); return cv2.resize(A, None, fx=PX, fy=PX, interpolation=cv2.INTER_NEAREST)


def zarys_na(k, s, st, E, jasno, widac=(1 << NK) - 1, kryje=1.0): wklej(k.ob, zarys(s, st, round(jasno, 2), widac), 0, _y0(s, 20 + G_RAMA + 4, E), kryje=kryje, trzymaj=(0, 0))


@pam
def _plyta(s, st):  # ciemna płyta pod nazwą, z jasną listwą od strony portretu
    n = 20 + G_RAMA + G_PLYTA + 6; q, _, u, _ = _siatka(s, n); w = STYL[st]; A = np.zeros((n, SZER, 3), np.float32); g = G_RAMA + G_PLYTA; m = (q >= 0) & (q <= g + 1); A[:] = mie(w["pismo"][4], w["pasy"][3], 0.35); A[q == g] = w["pismo"][2]; A[(q == g) & (u == KL - 1)] = w["pismo"][3]; A[q == g + 1] = w["pismo"][4]; return A.astype(np.uint8), m.astype(np.uint8) * 255


@pam
def _cokol(st, n, glab=G_COKOL):  # mur pod portretem obrońcy: rząd klocków z wypustkami, niżej ciemna ściana z ledwo widocznych klocków
    q, _, u, c = _siatka(DOL, n); q = q - glab; w = STYL[st]; lico, jasny, ciemny, obw = w["pismo"][2], w["pasy"][0], w["pismo"][3], w["pismo"][4]; pl = np.float32(mie(obw, w["pasy"][3], 0.35)); A = np.zeros((n, SZER, 3), np.float32) + pl
    r = (q >= 0) & (q < 4); A[r] = lico; A[r & (u == KL - 1)] = mie(lico, ciemny, 0.5); A[r & ((q == 0) | (u == 0))] = jasny; A[r & (q == 3)] = ciemny; A[q == 4] = obw
    k = q - 5; rz = k // 7; uu = (np.arange(SZER)[None, :] + 7 * (rz % 2)) % 14; f = k >= 0; A[f & ((k % 7 == 6) | (uu == 13))] = mie(pl, obw, 0.55); A[f & (k % 7 == 0) & (uu != 13)] = mie(pl, w["pasy"][3], 0.35)
    wyp = (q == -1) & (u >= 2) & (u <= 4); A[wyp] = jasny; m = ((q >= 0) | wyp).astype(np.uint8); ob = cv2.dilate(cv2.copyMakeBorder(m, 0, 0, 1, 1, cv2.BORDER_REPLICATE), np.ones((3, 3), np.uint8))[:, 1:-1]; A[(ob > 0) & (m == 0)] = obw; return A.astype(np.uint8), ob * 255


def _naloz(ob, A, m, y0, x0=0):  # warstwa w pikselach panelu na obraz: powiększona ośmiokrotnie bez wygładzania; y0: wiersz obrazu
    n = A.shape[0]; a, b = max(0, -y0 // PX), min(n, (ob.shape[0] - y0) // PX + 1)
    if b <= a: return
    q = cv2.resize(np.dstack([A[a:b], m[a:b]]), None, fx=PX, fy=PX, interpolation=cv2.INTER_NEAREST); y = y0 + a * PX; c, d = max(0, -y), min(q.shape[0], ob.shape[0] - y); q = q[c:d]; r = ob[y + c:y + d, x0:x0 + q.shape[1]]; q = q[:, :r.shape[1]]; k = q[..., 3] > 0; r[k] = q[..., :3][k]


# ------------------------------------------------------------------ litery, godła, portrety
@pam
def klocki(tekst, st, px, g=2, wyp=True, barwy=None): return P.z_rgba(litery.slowo(tekst, tuple(barwy or STYL[st]["pismo"]), px, wyp, g))


def srodek_znaku(z):  # o ile wierszy środek rysunku leży niżej niż środek litery (kropka, przecinek, minus)
    w = [i for i, r in enumerate(litery.ZNAKI[z]) if "#" in r]; return (w[0] + w[-1] + 1) / 2 - 4


def kroki(tekst, px, g=2):  # początek każdego znaku i cała szerokość, bez obwódek
    x, w = 0, []
    for z in tekst: s = 3 if z == " " else len(litery.ZNAKI[z][0]); w.append((z, x * g * px)); x += s + 1
    return w, (x - 1) * g * px


@pam
def znak(z, st, px, g=2, barwy=None): return klocki(z, st, px, g, True, barwy)


def liczba(ob, tekst, st, px, x, y, do="lewo", g=2, s=1.0, kryje=1.0, barwy=None, ruch=None, y0=0):
    """Liczba z klocków, znak po znaku. (x, y): lewy (prawy, środek) dolny róg liter bez obwódki; ruch(i, z) → (dx, dy, sx, sy, kąt, krycie) jednego znaku albo None, gdy go jeszcze nie ma"""
    lit, sz = kroki(tekst, px, g); x -= {"lewo": 0, "prawo": sz, "srodek": sz / 2}[do] * s; wys = 8 * g * px
    for i, (z, u) in enumerate(lit):
        if z == " ": continue
        dx, dy, sx, sy, kat, kr = (ruch(i, z) or (0, 0, 0, 0, 0, 0)) if ruch else (0, 0, 1, 1, 0, 1)
        if sx <= 0 or sy <= 0 or kr <= 0: continue
        d = znak(z, st, px, g, barwy); szz = len(litery.ZNAKI[z][0]) * g * px; wklej(ob, d, x + (u + szz / 2) * s + dx, y - y0 - (wys / 2 - srodek_znaku(z) * g * px) * s + dy, s * sx, s * sy, kat, kryje * kr)
    return x, sz * s


@pam
def _litera(z, st, px): return klocki(z, st, px, 1, False)


def nazwa(ob, s, st, tekst, E, x, y0, do="lewo", px=7, ruch=None, kryje=1.0, glab=0.0):  # nazwa na płycie: każda litera stoi o schodek niżej, razem z klockami krawędzi
    lit, sz = kroki(tekst, px, 1); x -= {"lewo": 0, "prawo": sz, "srodek": sz / 2}[do]; pas = (G_RAMA + G_PLYTA / 2 + 0.25) * PX + glab
    for i, (z, u) in enumerate(lit):
        if z == " ": continue
        dx, dy, sx, sy, kat, kr = (ruch(i, z) or (0, 0, 0, 0, 0, 0)) if ruch else (0, 0, 1, 1, 0, 1)
        if sx <= 0 or kr <= 0: continue
        xx = x + u + len(litery.ZNAKI[z][0]) * px / 2; wklej(ob, _litera(z, st, px), xx + dx, brzeg(xx, E) + s * pas - y0 + srodek_znaku(z) * px + dy, sx, sy, kat, kryje * kr)


def _wlasne():  # godła, których nie ma w grze: sieć, piorun, ziewanie
    y, x = np.mgrid[0:16, 0:16] - 7.5; a, b = np.abs(x), np.abs(y); d = np.maximum(np.maximum(a, b), (a + b) / 1.38); w = np.full((16, 16, 3), (92, 22, 104), np.uint8)
    w[(np.abs(d - 3.2) < 0.55) | (np.abs(d - 6.6) < 0.55)] = (255, 170, 230); w[(a < 0.6) | (b < 0.6) | (np.abs(a - b) < 0.6)] = (255, 240, 252); w[(a < 1.6) & (b < 1.6)] = (255, 70, 160)
    rys = lambda r, tlo, b: np.array([[b.get(z, tlo) for z in q] for q in r], np.uint8)
    return {"Silk Net": w, "Jelly Zap": rys(("................", ".........yyyy...", "........yyyy....", ".......yyyy.....", "......yyyy......", ".....yyyyyyyy...", "....yyyyyyyy....", "...yyyyyyyy.....", ".......yyyy.....", "......yyyy......", ".....yyyy.......", "....yyyy........", "...yyy..........", "...yy...........", "................", "................"), (120, 30, 120), {"y": (255, 236, 84)}),
            "Yawn": rys(("................", "........wwwwwww.", "........wwwwwww.", "............ww..", "...........ww...", "..........ww....", ".........ww.....", "........wwwwwww.", "..wwwww.wwwwwww.", "..wwwww.........", ".....ww.........", "....ww..........", "...ww...........", "..wwwww.........", "..wwwww.........", "................"), (52, 44, 112), {"w": (236, 228, 255)})}


@pam
def _godla():  # rysunki 16 × 16 z Godla.luau: nazwa → obraz
    t = open(os.path.join(POJ, "Wspolne", "Godla.luau"), encoding="utf-8").read(); st = {n: h for n, h in re.findall(r'\b(BIEL|CZERN|SZARY)\b[^\n"]*"([0-9A-Fa-f]{6})"', t)}
    m = re.search(r'local BIEL, CZERN, SZARY = "(\w+)", "(\w+)", "(\w+)"', t)
    if m: st = dict(zip(("BIEL", "CZERN", "SZARY"), m.groups()))
    hexa = lambda h: tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)); w = _wlasne()
    for n, tlo, b, r in re.findall(r'\["([^"]+)"\] = \{ tlo = "(\w+)", b = \{([^}]*)\}, r = \{([^}]*)\}', t):
        bar = {z: hexa(h or st.get(c, "FFFFFF")) for z, h, c in re.findall(r'(\w) = (?:"(\w{6})"|(\w+))', b)}; bar["."] = hexa(tlo); w[n] = np.array([[bar[z] for z in q] for q in re.findall(r'"([^"]{16})"', r)], np.uint8)
    return w


@pam
def godlo(st, px=6):  # rysunek w ramce 20 × 20 z klocków, z wypustkami na górze → duszek
    w = STYL[st]; g = _godla().get(w["nazwa"]); A = np.zeros((24, 24, 4), np.uint8); r = A[2:22, 2:22]; r[..., 3] = 255; r[..., :3] = w["pismo"][2]; r[0, :, :3] = r[:, 0, :3] = w["pasy"][0]; r[-1, :, :3] = r[:, -1, :3] = w["pismo"][3]
    r[2:18, 2:18, :3] = g if g is not None else w["pasy"][2]
    for y, x in ((0, 0), (0, 19), (19, 0), (19, 19)): r[y, x] = 0
    for i in range(20):
        if 2 <= i % 7 <= 4: A[1, 2 + i] = (*w["pasy"][0], 255)
    m = A[..., 3] > 0; o = cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0; A[o & ~m] = (*w["pismo"][4], 255); return cv2.resize(A, None, fx=px, fy=px, interpolation=cv2.INTER_NEAREST)


@pam
def twarz(id, szary=0.0, jasno=1.0):  # portret → duszek; szary: ile barwy ubyło
    if id == "cien": return _cien()
    a = np.asarray(Image.open(os.path.join(TWARZE, id + ".png")).convert("RGBA")).astype(np.float32); b = a[..., :3]
    if szary: g = (b @ np.float32((0.30, 0.55, 0.15)))[..., None]; b = b * (1 - szary) + (g * 0.92 + 8) * szary
    return np.dstack([(b * jasno).clip(0, 255) * a[..., 3:] / 255, a[..., 3:]]).astype(np.uint8)


OCZY_CIENIA = (0.5, 0.583, 1.24, 0.0138)  # środek pary oczu i bok kratki jako części boku portretu; w środku: o ile szerzej stoją niż w ciemności


@pam
def _cien():  # olbrzym, jakiego wszyscy widzą aż do zwrotu akcji: płaska czerń w pierścieniu ognia i złote oczy
    m = np.asarray(Image.open(os.path.join(TWARZE, "cien.png")).convert("RGBA"))[..., 3]; b = m.shape[0]; f = b / 640; blask = cv2.GaussianBlur(cv2.dilate(m, np.ones((5, 5), np.uint8)), (0, 0), 16 * f); ob = P.obwodka(m, 6 * f); d = P.zloz([((blask * 0.75).astype(np.uint8), (255, 120, 36)), (P.obwodka(m, 9 * f), (255, 150, 44)), (ob, (255, 226, 150)), (m, (7, 4, 16))])
    x, y, r, k = OCZY_CIENIA; A = np.zeros((b, b, 3), np.uint8); EO.para(A, "smok", x * b, y * b, k * b, 1.0, (0.0, 0.5), luna=0.0, rozstaw=r); q = A.max(-1); d = d.copy(); d[..., :3][q > 0] = A[q > 0]; return d


# ------------------------------------------------------------------ cały panel
class Panel:
    """Płótno jednego panelu: rysuje się na nim w układzie kadru, a gotowe() przycina wszystko do kształtu panelu. s: GORA albo DOL, E: wysokość krawędzi w połowie szerokości"""
    def __init__(p, s, st, E, f, slonce=None, moc=1.0, plyta=(0, W), cokol=G_COKOL):
        p.s, p.st, p.E, p.moc, p.cokol = s, st, E, moc, round(cokol); p.jest = (E + 90 > 0) if s == GORA else (E - 100 < H); p.plyta = plyta
        if not p.jest: return
        p.n = (int(E + 76) // PX + 3 if s == GORA else int(H - E + 76) // PX + 4); p.n = max(24, p.n); y = _y0(s, p.n, E); A = _tlo(s, st, p.n).copy(); _smugi(A, s, st, f)
        if slonce: _slonce(A, st, slonce[0] / PX, (slonce[1] - y) / PX, slonce[2] / PX)
        p.y0 = y; a = 0 if s == GORA else max(0, y); b = min(H, y + p.n * PX) if s == GORA else H; p.a, p.b = a, b; p.ob = np.zeros((b - a, W, 3), np.uint8); _naloz(p.ob, A, np.full(A.shape[:2], 255, np.uint8), y - a)
        q, _, _, _ = _siatka(s, 26); m = np.zeros((b - a, W), np.uint8); r = np.dstack([(q >= 0).astype(np.uint8) * 255] * 3); M = np.zeros((b - a, W, 3), np.uint8); p.yk = _y0(s, 26, E)
        if s == GORA: M[:max(0, p.yk - a)] = 255
        else: M[max(0, p.yk - a + 25 * PX):] = 255
        _naloz(M, r, np.full(r.shape[:2], 255, np.uint8), p.yk - a); p.m = M[..., 0]
        if plyta: A, z = _plyta(s, st); z = z.copy(); z[:, :max(0, int(plyta[0] // PX))] = 0; z[:, int(plyta[1] // PX):] = 0; _naloz(p.ob, A, z, _y0(s, A.shape[0], E) - a)

    def wklej(p, d, x, y, sx=1.0, sy=None, kat=0.0, kryje=1.0, trzymaj=(0.5, 0.5)):
        if p.jest: wklej(p.ob, d, x, y - p.a, sx, sy, kat, kryje, trzymaj=trzymaj)

    def twarz(p, id, x, y, bok, kat=0.0, szary=0.0, jasno=1.0, odbij=False, sx=1.0):  # (x, y): środek portretu, bok: wielkość na kadrze
        if not p.jest: return
        d = twarz(id, round(szary, 1), round(jasno, 1)); d = d[:, ::-1] if odbij else d; z = bok / d.shape[0]; wklej(p.ob, np.ascontiguousarray(d), x, y - p.a, z * sx, z, kat)

    def ramka(p, blysk=-1, sila=0.0):  # klocki krawędzi; blysk: numer klocka, który właśnie gaśnie, sila 0–1
        if not p.jest: return
        if p.s == DOL: A, z = _cokol(p.st, p.n + 8, p.cokol); _naloz(p.ob, A, z, _y0(DOL, 0, p.E) - p.a)
        A, z = _krawedz(p.s, p.st, True); B, _ = _krawedz(p.s, p.st, False); c = np.arange(SZER) // KL; zywe = c < round(p.moc * NK); A = np.where(zywe[None, :, None], A, B)
        if 0 <= blysk < NK and sila > 0: k = c == blysk; A = A.copy(); A[:, k] = (A[:, k] * (1 - sila) + np.float32(STYL[p.st]["blysk"][0]) * sila).astype(np.uint8)
        p.rama = A, z; _naloz(p.ob, A, z, _y0(p.s, A.shape[0], p.E) - p.a); M = np.dstack([p.m] * 3); _naloz(M, np.dstack([z] * 3), z, _y0(p.s, A.shape[0], p.E) - p.a); p.m = M[..., 0]

    def nazwa(p, tekst, x, do="lewo", px=7, ruch=None, kryje=1.0, st=None):
        if p.jest: nazwa(p.ob, p.s, st or p.st, tekst, p.E, x, p.a, do, px, ruch, kryje)

    def liczba(p, tekst, px, x, y, do="lewo", g=2, st=None, **r):
        if p.jest: return liczba(p.ob, tekst, st or p.st, px, x, y, do, g, y0=p.a, **r)

    def etykieta(p, tekst, x, y, do="lewo", px=4, kryje=1.0):  # małe ATTACK albo DEFENSE nad liczbą
        if p.jest: q = STYL[p.st]; d = klocki(tekst, p.st, px, 1, False, (q["pasy"][0], q["pasy"][0], q["pismo"][2], mie(q["pasy"][0], q["pismo"][2], 0.4), q["pismo"][4])); p.wklej(d, x, y, kryje=kryje, trzymaj=({"lewo": 0, "prawo": 1, "srodek": 0.5}[do], 1))

    def szarzeje(p, ile, jasno=1.0):  # czas stanął: panel traci barwy
        if p.jest and ile > 0: b = p.ob.astype(np.float32); g = (b @ np.float32((0.30, 0.55, 0.15)))[..., None]; p.ob = ((b * (1 - ile) + g * ile) * jasno).clip(0, 255).astype(np.uint8)

    def rozjasnij(p, ile, barwa=None):  # błysk całego panelu
        if p.jest and ile > 0: p.ob = (p.ob * (1 - ile) + np.float32(barwa or STYL[p.st]["blysk"][0]) * ile).astype(np.uint8)

    def gotowe(p):  # → duszek w wielkości pasa, y jego góry
        a = p.m[..., None].astype(np.uint16); return np.dstack([(p.ob.astype(np.uint16) * a // 255).astype(np.uint8), p.m]), p.a

    def na(p, k, dx=0, dy=0, kryje=1.0):
        if not p.jest: return
        d, y = p.gotowe(); z = math.ceil(abs(dx)) + 1 if dx else 0; wklej(k.ob, cv2.copyMakeBorder(d, 0, 0, z, z, cv2.BORDER_REPLICATE) if z else d, dx - z, y + dy, kryje=kryje, trzymaj=(0, 0))  # przy drganiu na boki brzeg panelu się przedłuża


def godlo_na(k, s, st, E, x, sk=1.0, kryje=1.0, dy=0):  # godło na krawędzi: u góry wisi pod nią, u dołu na niej stoi; (x): środek
    d = godlo(st); y = brzeg(x, E); wklej(k.ob, d, x, y + s * -46 + dy, sk, sk, kryje=kryje)


# ------------------------------------------------------------------ rozpad na klocki
KX, KY = KL * PX, 6 * PX


@pam
def _klocek():  # światło i cień jednego klocka: do domnożenia i dodania na kawałek panelu
    j = np.zeros((KY, KX), np.float32); j[:PX] = 0.45; j[:, :PX] = np.maximum(j[:, :PX], 0.30); c = np.ones((KY, KX), np.float32); c[-PX:] = 0.55; c[:, -PX:] = np.minimum(c[:, -PX:], 0.72); return j[..., None], c[..., None]


def kawalki(d, y0):  # panel pocięty na klocki → [(duszek, x, y)] środków
    w = []; j, c = _klocek(); h = d.shape[0]
    for y in range(-(y0 % KY), h, KY):
        for x in range(0, W - KX + 1, KX):
            a, b = max(0, y), min(h, y + KY); q = d[a:b, x:x + KX]
            if b - a < 12 or (q[..., 3] > 0).mean() < 0.35: continue
            q = q.astype(np.float32); t = slice(a - y, b - y); al = q[..., 3:] / 255; q[..., :3] = (q[..., :3] * c[t] * (1 - j[t]) + 255 * j[t] * al * 0.9 + q[..., :3] * j[t] * 0.1).clip(0, 255); w.append((q.astype(np.uint8), x + KX / 2, y0 + (a + b) / 2))
    return w


def rozpad(k, klocki_, e, s, cx=540, cy=None, ziarno=0, sila=1.0, gr=2.7, koniec=None):  # e: klatki od pęknięcia; klocki lecą od punktu (cx, cy) i spadają; koniec: w tej klatce nie ma już żadnego, przez pięć przed nią maleją
    m = 1 if koniec is None else min(1, (koniec - e) / 5)
    if e < 0 or m <= 0: return
    cy = (420 if s == GORA else 1300) if cy is None else cy
    for i, (d, x, y) in enumerate(klocki_):
        q = los(i, ziarno, 91); a, b, c, g = q.uniform(size=4); o = math.hypot(x - cx, y - cy) / 700; op = 2.2 * o  # dalsze ruszają o chwilę później
        t = e - op
        if t <= 0: wklej(k.ob, d, x, y); continue
        vx = (x - cx) / 540 * (9 + 16 * a) * sila + (b - 0.5) * 9; vy = ((y - cy) / 420 * 10 - 13 * c) * sila; X, Y = x + vx * t, y + vy * t + gr * t * t / 2
        if -80 < X < W + 80 and Y < H + 80: wklej(k.ob, d, X, Y, (1 - 0.012 * t) * m, None, (g - 0.5) * 34 * t)


if __name__ == "__main__":  # próbnik: wszystkie strzały i obrony, każdy w swoich barwach
    import sys
    sys.path.append(OD.WSP)
    print({i: STYL[i]["nazwa"] for i in STYL}, len(_godla()))
