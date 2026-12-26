# -*- coding: utf-8 -*-
"""Mecha Meow z kostek: wielki pomarańczowo-stalowy robot z głową kota. W piersi ma otwartą kabinę z błękitną ramą, w której stoi kotek gracza (widać go od pasa w górę).
python -B modele/skille/mech.py  → zrodla/pojedynek/Ataki/mech/DaneMecha.luau
Przód −Z, P to jego prawa strona (+X). Każda część ma zero w swoim stawie i osobno zlatuje z góry, a pozę liczy Mech.luau. Świecą tylko: rama kabiny, rdzeń, oczy i lampki.
Kształt własny (kot, kabina na piersi, łapy z poduszkami), bez podobieństwa do robotów z filmów."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "mech", "DaneMecha.luau")
K = 0.34
POM, POM2, CZER = "FF9A2C", "EE7418", "DC4A22"
STAL, STAL2, STAL3, CIEM, CIEM2 = "F1F1FA", "CFD0E4", "9C9CC0", "4C4670", "2E2850"
CYJ, CYJ2, ZLOT, ZLOT2, ROZ_ = "8CF0FF", "46CDF6", "FFE08A", "FFBE34", "FF86A4"

m = Woksele(K)
SK = K  # stawy w studach
for n, r, s, ne in (("Tulow", "", (0, 0, 0), 0), ("Swiatla", "Tulow", (0, 0, 0), 1), ("Glowa", "", (0, 0, 0), 0), ("Oczy", "Glowa", (0, 0, 0), 1), ("Zgaszone", "Glowa", (0, 0, 0), 0), ("Szczeka", "Glowa", (0, 2 * K, 0), 0),
                    ("RamieP", "", (0, 0, 0), 0), ("RamieL", "", (0, 0, 0), 0), ("PrzedP", "", (0, 0, 0), 0), ("PrzedL", "", (0, 0, 0), 0),
                    ("Udo", "", (0, 0, 0), 0), ("Golen", "", (0, 0, 0), 0), ("Stopa", "", (0, 0, 0), 0)):
    m.kosc(n, r, s, neon=bool(ne))


def pud(k, barwa, x0, x1, y0, y1, z0, z1, f=1):
    """pudło ze ściętymi krawędziami (f kostek)"""
    for x in range(x0, x1):
        for y in range(y0, y1):
            for z in range(z0, z1):
                d = sorted((min(x - x0, x1 - 1 - x), min(y - y0, y1 - 1 - y), min(z - z0, z1 - 1 - z)))
                if d[0] + d[1] >= f:
                    m.pola[k][x, y, z] = barwa


# ------------------------------------------------------------ tułów: miednica, wanna kabiny, plecy, rama
T = "Tulow"
pud(T, CIEM, -5, 5, -4, 1, -4, 5)  # miednica
pud(T, POM, -3, 3, -5, 0, -6, -3)
pud(T, STAL, -8, 8, 0, 8, -7, 8)  # wanna
m.maluj(T, POM2, lambda x, y, z: y < 2 and y > 0)
m.maluj(T, POM, lambda x, y, z: abs(x) > 5 and 2 < y < 8 and z < 4)
m.usun(T, -6, 6, 4, 8, -5, 6)
m.pudlo(T, CIEM2, -6, 6, 3, 4, -5, 6)
pud(T, STAL, -5, 5, 0, 8, -9, -6)  # napierśnik z rdzeniem
pud(T, CIEM, -4, 4, 1, 7, -10, -8)
m.pudlo(T, POM, -7, 7, 7, 8, -7, -5)  # krawędź kabiny
pud(T, CIEM2, -7, 7, 7, 21, 6, 8, 0)  # plecy (wnętrze ciemne)
pud(T, POM, -7, 7, 2, 21, 8, 10)
m.pudlo(T, STAL2, -1, 1, 3, 20, 10, 11)
for s in (1, -1):
    a = lambda x0, x1: (x0, x1) if s > 0 else (-x1, -x0)  # noqa: E731
    pud(T, STAL2, *a(7, 10), 11, 18, 0, 9)  # mocowanie ramienia
    m.pudlo(T, CIEM, *a(6, 8), 8, 11, 4, 8)
    pud(T, STAL, *a(2, 7), 5, 15, 10, 14)  # dysze na plecach
    pud(T, CIEM, *a(2, 7), 2, 5, 10, 14)
    m.pudlo("Swiatla", ZLOT2, *a(3, 6), 1, 2, 11, 13)
    m.pudlo(T, POM2, *a(2, 7), 11, 12, 13, 15)
    # błękitna rama kabiny: słupek z przodu, belka u góry i ukośna z boku
    for y in range(8, 20):
        z = -7 + max(0, (y - 14) // 2)
        m.pudlo("Swiatla", CYJ if y % 6 else "FFFFFF", *a(6, 7), y, y + 1, z, z + 1)
    for z in range(-4, 6):
        m.pudlo("Swiatla", CYJ2, *a(6, 7), 19, 20, z, z + 1)
    m.pudlo("Swiatla", CYJ2, *a(8, 9), 4, 6, -6, 2)  # listwa na boku wanny
    m.pudlo("Swiatla", CYJ2, *a(4, 5), 9, 18, 5, 6)  # listwy na plecach kabiny
m.pudlo("Swiatla", CYJ2, -6, 6, 19, 20, -5, -4)
# pulpit z guzikami przed kotkiem
m.pudlo(T, CIEM, -5, 5, 8, 9, -7, -5)
for x, c in ((-4, CZER), (-2, ZLOT2), (1, "7CE07A"), (3, CYJ2)):
    m.pudlo("Swiatla", c, x, x + 1, 9, 10, -6, -5)
# rdzeń: złoty pierścień i jasny środek
for x in range(-3, 3):
    for y in range(1, 7):
        kr = max(abs(x + .5), abs(y - 3.5))
        if abs(x + .5) + abs(y - 3.5) < 4.6:
            m.pola["Swiatla"][x, y, -11] = "FFFDF0" if kr < 1 else ZLOT if kr < 2 else ZLOT2

# ------------------------------------------------------------ głowa kota (zero: szyja, środek)
G = "Glowa"
pud(G, POM, -8, 8, 1, 14, -7, 7, 2)
m.maluj(G, STAL, lambda x, y, z: y < 6 and (z < -1 or abs(x) > 6))  # białe policzki
m.maluj(G, POM2, lambda x, y, z: abs(x) > 3 and abs(x) < 5 and y > 10 and z < 6)  # pręgi
m.maluj(G, STAL3, lambda x, y, z: z > 3 and y < 9)
pud(G, POM2, -2, 2, 11, 16, -8, 6)  # grzebień przez środek
m.maluj(G, CZER, lambda x, y, z: abs(x) < 1 and y > 14)
m.pudlo(G, CIEM2, -7, 7, 6, 10, -7, -6)  # ciemne oczodoły
pud(G, POM, -8, 8, 10, 12, -9, -5)  # brwi: opadają do środka
for s in (1, -1):
    a = lambda x0, x1: (x0, x1) if s > 0 else (-x1, -x0)  # noqa: E731
    m.pudlo(G, POM, *a(0, 5), 9, 10, -9, -6)
    m.pudlo(G, POM, *a(0, 3), 8, 9, -9, -6)
    m.pudlo(G, POM, *a(0, 1), 7, 8, -9, -6)
    pud(G, STAL2, *a(7, 10), 4, 11, -2, 5)  # nauszniki z błękitnym kołem
    pud("Oczy", CYJ2, *a(10, 11), 5, 10, -1, 4)
    for y, x0 in ((5, 7), (3, 7)):  # wąsy: sztywne blaszki
        m.pudlo(G, "FFFFFF", *a(x0, x0 + 5), y, y + 1, -8 + (0 if y > 4 else 1), -7 + (0 if y > 4 else 1))
    # uszy: trójkąt, w środku czerwień
    for y in range(9):
        x0, x1 = 1.8 + .92 * y, 10 - .12 * y
        for x in range(0, 11):
            if x0 <= x + .5 <= x1:
                for z in range(-1, 3):
                    sr = z == -1 and x0 + 1.4 <= x + .5 <= x1 - 1.4 and y < 6
                    m.pola[G][x if s > 0 else -x - 1, 13 + y, z] = CZER if sr else STAL
pud(G, STAL, -5, 5, 3, 7, -10, -6)  # pysk
m.pudlo(G, ROZ_, -2, 2, 6, 7, -11, -9)
m.pudlo(G, ROZ_, -1, 1, 5, 6, -11, -9)
m.pudlo(G, CIEM2, -1, 1, 3, 5, -11, -10)
pud("Szczeka", STAL2, -4, 4, 0, 3, -9, -3)
m.pudlo("Szczeka", CIEM2, -3, 3, 2, 3, -8, -4)
for x in (-3, 2):
    m.pudlo(G, "FFFFFF", x, x + 1, 2, 3, -10, -9)  # kły
# oczy: skośne, na zewnątrz wyżej
OCZY = [".....oo", "...oooo", ".woooo.", "..dd..."]
for i, w in enumerate(OCZY):
    for c, zn in enumerate(w):
        if zn != ".":
            for x in (c + 0, -c - 1):
                m.pola["Oczy"][x, 9 - i, -8] = {"o": CYJ, "w": "FFFFFF", "d": CYJ2}[zn]
# zgaszone po porażce: krzyżyki
for i, w in enumerate(["..x...x", "...x.x.", "....x..", "...x.x."]):
    for c, zn in enumerate(w):
        if zn == "x":
            for x in (c, -c - 1):
                m.pola["Zgaszone"][x, 9 - i, -8] = STAL2

# ------------------------------------------------------------ ramię: wielki naramiennik; łokieć 9 kostek niżej
R = "RamieP"
pud(R, STAL2, 0, 6, -10, 0, -3, 3)
m.maluj(R, CIEM, lambda x, y, z: y < -7)
pud(R, POM, -1, 9, -4, 6, -6, 6, 2)
m.maluj(R, POM2, lambda x, y, z: y < -2 and z > -7 and (abs(z) > 4 or x > 7))
pud(R, STAL, 2, 10, 2, 7, -4, 4)
m.pudlo(R, CIEM, 9, 10, -2, 2, -2, 2)
m.pudlo(R, ZLOT2, 1, 4, 0, 3, -7, -6)
# przedramię i pięść: zero w łokciu
P = "PrzedP"
pud(P, CIEM, -2, 3, -3, 2, -3, 3)
pud(P, STAL, -4, 5, -9, -1, -4, 5)
pud(P, POM, -5, 6, -6, -2, -5, 6)
m.maluj(P, POM2, lambda x, y, z: -6 < y < -5)
m.pudlo(P, CYJ2, 6, 7, -5, -3, -1, 2)
pud(P, STAL3, -5, 6, -16, -9, -5, 6)  # pięść
for i in range(4):  # palce: pomarańczowe kostki na wierzchu i z przodu
    x0 = -5 + i * 3 - (1 if i == 3 else 0)
    x1 = min(6, x0 + 2 + (1 if i in (1,) else 0))
    m.pudlo(P, STAL, x0, x1, -17, -11, -6, 2)
    m.pudlo(P, POM, x0, x1, -17, -14, 2, 5)
pud(P, STAL2, -7, -4, -14, -9, -4, 2)  # kciuk

# ------------------------------------------------------------ noga: udo 8, goleń 6, kostka stopy 3 nad ziemią
U = "Udo"  # nogi są symetryczne: jedna siatka na obie strony
pud(U, STAL2, -3, 3, -9, 1, -3, 3)
pud(U, POM, -4, 4, -6, 1, -4, 2)
m.maluj(U, STAL, lambda x, y, z: abs(x) < 1 and z < -3)
Q = "Golen"
pud(Q, STAL, -4, 4, -7, 1, -4, 5, 2)
pud(Q, POM, -3, 3, -2, 3, -6, -2)
m.maluj(Q, CIEM, lambda x, y, z: y < -6)
m.maluj(Q, STAL3, lambda x, y, z: z > 3)
for x in (-5, 4):
    m.pudlo(Q, CYJ2, x, x + 1, -4, -1, 0, 2)
S = "Stopa"
pud(S, STAL, -5, 5, -3, 2, -5, 5, 2)
pud(S, POM, -5, 5, -3, 1, -9, -3)
m.maluj(S, STAL, lambda x, y, z: z < -7 and y < 0)
for x in (-2, 1):
    m.pudlo(S, CIEM, x, x + 1, -3, 0, -9, -8)
m.pudlo(S, CIEM, -4, 4, -3, -2, -4, 5)
for z in ("Ramie", "Przed"):
    m.lustro(z + "P", z + "L")

if __name__ == "__main__":
    tr = m.model("DaneMecha", plik=CEL, spoina=1)
    s = open(CEL, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/mech.py (kostki)")
    open(CEL, "w", encoding="utf-8", newline="\n").write(s)
    print("trójkątów", tr, "znaków", len(s), {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})
