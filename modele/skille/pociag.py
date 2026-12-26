# -*- coding: utf-8 -*-
"""Bullet Express z kostek: biało-czerwony superszybki pociąg z kocimi uszami, wąsami i złymi żółtymi oczami w przedniej szybie, a za nim wagon (w grze trzy kopie).
python -B modele/skille/pociag.py  → zrodla/pojedynek/Ataki/pociag/DanePociagu.luau
Przód −Z. Zero lokomotywy: czubek nosa na wysokości szyn, zero wagonu: jego przednia ściana. Oczy to trzy osobne kości (złe, wesołe, oszołomione): Pociag.luau pokazuje jedną naraz.
Świecą tylko oczy, reflektory i okna, reszta to zwykłe klocki. Bez znaków jakiegokolwiek przewoźnika."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "pociag", "DanePociagu.luau")
K = 0.32
BIALY, BIALY2, CZERW1, CZERW2 = "F0EAF2", "D8D0E4", "EE2C3C", "B81838"
SZYBA, SZYBA2, SPOD, KOLO, ZLOTY = "2A1C48", "44307A", "3A3354", "1E1832", "FFB62E"
OKO1, OKO2, OKNO1, OKNO2, UCHO = "FFC21E", "FF9A14", "FFCE4A", "FFA62A", "FF9A46"

DL, DW, HG = 36, 30, 18  # długość lokomotywy i wagonu, wysokość dachu (kostki)
# przód schodzi czterema wielkimi stopniami: niski nos, prawie pionowa szyba (na niej oczy), daszek; [od której kostki, jak wysoko]
STOPNIE = [(0, 8), (1, 9), (2, 10), (7, 13), (8, 16), (9, 17), (11, HG)]
BOKI = [(0, 6), (1, 7), (3, 8), (6, 9)]


def kl(tab, z):
    return [p for a, p in tab if z >= a][-1]


def gora(z):  # z: numer kostki od czubka nosa
    return kl(STOPNIE, z)


def pol(y, z, g=None):  # pół szerokości na tej wysokości: zaokrąglony dach, podcięty spód
    g = gora(z) if g is None else g
    w = kl(BOKI, z)
    if g > 10:
        w -= 3 if y >= HG - 1 else 1 if y >= HG - 2 else 0
    elif y >= g - 1:
        w -= 1
    return w - (1 if y < 2 else 0)


def przod_szyby(y):  # pierwsza kostka na wysokości y
    z = 0
    while gora(z) <= y:
        z += 1
    return z


def skora(x, y, z, lok):  # x, z: numery kostek, z od przodu
    a = abs(x + .5)
    if y < 2:
        return KOLO if (z % 14) in (3, 4, 5, 6, 7) else SPOD
    if y >= HG - 1 and a < 3 and z > 12:
        return CZERW1  # czerwona pręga przez cały dach
    if lok:
        if 6 < z < 15 - max(0, 11 - y) and 10 <= y < HG - 2:  # przednia szyba zawija się na boki i zwęża do tyłu
            return SZYBA
        if z < 14 and y < 10:  # nos: czerwony zderzak klinem wchodzi na boki
            if y < 4 or y < 4 + (z - 5) * .45:
                return CZERW1 if y > 2 else CZERW2
            return BIALY
    if y in (2, 3, 4):
        return BIALY2
    if y in (5, 6, 7):
        return CZERW1 if y > 5 else CZERW2
    if 9 <= y <= 14 and (17 <= z < DL - 1 if lok else 1 <= z < DW - 1):
        return SZYBA
    return BIALY


m = Woksele(K)
for n, r, s, ne in (("Loko", "", (0, 0, 0), 0), ("Lampy", "Loko", (0, 0, 0), 1), ("Zle", "Loko", (0, 13, 7), 1), ("Wesole", "Loko", (0, 13, 7), 1), ("Kolka", "Loko", (0, 13, 7), 1),
                    ("UchoL", "Loko", (-6, HG - 1, 13), 0), ("UchoP", "Loko", (6, HG - 1, 13), 0), ("Wagon", "", (0, 0, 0), 0), ("Okna", "Wagon", (0, 0, 0), 1)):
    m.kosc(n, r, tuple(q * K for q in s), neon=bool(ne))

for z in range(DL):
    for y in range(1, gora(z)):
        w = pol(y, z)
        for x in range(-w, w):
            m.pola["Loko"][x, y, z] = skora(x, y, z, True)
for z in range(DW):
    for y in range(1, HG):
        w = pol(y, 20)
        for x in range(-w, w):
            m.pola["Wagon"][x, y, z] = skora(x, y, z, False)
# łączniki między wagonami
for k, z in (("Loko", DL), ("Wagon", DW)):
    m.pudlo(k, KOLO, -6, 6, 2, 14, z, z + 3)
# gniazdo na piłkę: czerwona warga pod nosem i białe kły po bokach
m.pudlo("Loko", CZERW2, -5, 5, 1, 2, -4, 0)
m.pudlo("Loko", CZERW1, -5, 5, 2, 3, -3, 0)
for s in (-5, 3):
    m.pudlo("Loko", BIALY, s, s + 2, 2, 4, -4, -2)
    m.pudlo("Loko", BIALY, s + (0 if s < 0 else 1), s + (1 if s < 0 else 2), 4, 5, -4, -3)
# koci nos i pyszczek (widać, gdy piłki już nie ma), wąsy
m.pudlo("Loko", "FF7FA0", -1, 1, 7, 8, -1, 0)
m.pudlo("Loko", "FF7FA0", -2, 2, 8, 9, 0, 1)
for x, y in ((-4, 6), (-3, 5), (-2, 5), (-1, 6), (0, 6), (1, 5), (2, 5), (3, 6)):
    m.pola["Loko"][x, y, 0] = SZYBA
for s in (1, -1):
    for y, dy in ((8, 1), (6, 0)):
        for j in range(6):
            x = 7 + j
            m.pola["Loko"][x if s > 0 else -x - 1, y + (dy if j > 2 else 0), 3 + j // 2] = SZYBA
# reflektory na rogach nosa
for s in (1, -1):
    for x in range(4, 9):
        for y in (5, 6, 7):
            for z in range(-1, 4):
                xx = x if s > 0 else -x - 1
                if (xx, y, z) not in m.pola["Loko"] and ((xx, y, z + 1) in m.pola["Loko"] or (xx - s, y, z) in m.pola["Loko"]) and not (x == 4 and y == 5):
                    m.pola["Lampy"][xx, y, z] = "FFE9A0" if y == 7 else "FFC94A"
# okna lokomotywy i wagonu
for k, z0, z1 in (("Lampy", 19, DL - 2), ("Okna", 2, DW - 2)):
    for z in range(z0, z1):
        if (z - z0) % 5 < 4:
            for y in (10, 11, 12, 13):
                for x in (9, -10):
                    m.pola[k][x, y, z] = OKNO1 if y > 11 else OKNO2
# oczy na szybie: kolumny od środka twarzy (0–8 przód, dalej bok lokomotywy), wiersze od góry; o jasne, d ciemniejsze, k źrenica, w blask
OCZY = {
    "Zle": ["............oo..",
            ".........oooooo.",
            "......oooooooo..",
            "...ooookkkkoooo.",
            ".ooooookkkkood..",
            "..dddddddddd...."],
    "Wesole": ["................",
               "...ooooooo......",
               "..ooooooooooo...",
               ".oooo.....oooo..",
               ".dd.........dd..",
               "................"],
    "Kolka": ["..ooooooooooo...",
              ".oowwwwwwwwwoo..",
              ".owwwwwkkkkwwo..",
              ".owwwwwkkkkwwo..",
              ".oowwwwwwwwwoo..",
              "..ddddddddddd..."],
}
for n, w in OCZY.items():
    for i, wiersz in enumerate(w):
        y = 15 - i
        zp = przod_szyby(max(y, 13))  # cała tarcza oka w jednej płaszczyźnie
        for c, zn in enumerate(wiersz):
            if zn == ".":
                continue
            kol = {"o": OKO1, "d": OKO2, "k": KOLO, "w": "FFF0C0"}[zn]
            hw = pol(12, 9)
            for x, z in [(c, zp - 1)] + ([(c, zp - 2)] if y < 13 else []) if c < hw else [(hw, zp + c - hw - 1)]:
                m.pola[n][x, y, z] = kol
                m.pola[n][-x - 1, y, z] = kol
# uszy: szerokie trójkąty odchylone na boki
for n, s in (("UchoL", -1), ("UchoP", 1)):
    for y in range(8):
        a, b = .6 + .74 * y, 9.6 - .36 * y
        for x in range(0, 10):
            if a <= x + .5 <= b:
                for z in range(12, 15):
                    sr = z == 12 and a + 1.7 <= x + .5 <= b - 1.3 and y < 5
                    m.pola[n][x if s > 0 else -x - 1, HG - 1 + y, z] = UCHO if sr else CZERW1

if __name__ == "__main__":
    tr = m.model("DanePociagu", plik=CEL, spoina=1)
    s = open(CEL, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/pociag.py (kostki)")
    open(CEL, "w", encoding="utf-8", newline="\n").write(s)
    print("trójkątów", tr, "znaków", len(s), {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})
