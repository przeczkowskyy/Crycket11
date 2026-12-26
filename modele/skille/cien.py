# -*- coding: utf-8 -*-
"""Shadow Swarm z kostek: cień-ninja, klon kotka (ciemne ciało, białe skośne oczy, szal z dwoma końcami) i jego świecący obrys.
python -B modele/skille/cien.py  → zrodla/pojedynek/Ataki/cien/DaneCienia.luau
Przód −Z, zero między stopami, kostka 0,27 studa przy skali 1 (klon ma wtedy wzrost kotka gracza).
OBRYS to druga siatka o kostkę grubsza, ze ściankami odwróconymi do środka: silnik nie rysuje tyłu ścianek, więc zza ciała wystaje tylko jasny brzeg,
z każdej strony i w każdej pozie. Kości z „O” na końcu to obrys (świeci), „Oczy” są osobno, bo zapalają się dopiero po chwili. Układa to Klon.luau."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "cien")
K = 0.27
CIALO, KAPTUR, TWARZ, LAPA, SZAL, SZAL2, OBRYS, OKO = "3A2084", "4A2AA0", "1C0E48", "2A1666", "A44CF4", "7A2ED0", "BE6CFF", "F6ECFF"


class Cien(Woksele):
    """obrys[kość] = kość, którą obrysowuje; oczy[kość] = prostopadłościany (x0, x1, y0, y1, z0, z1) w ułamkach kostki"""
    def __init__(self, krok):
        super().__init__(krok)
        self.obrys, self.oczy = {}, {}

    def czworokaty(self, k):
        if k in self.obrys:
            z = self.pola[self.obrys[k]]
            self.pola[k] = {(x + a, y + b, q + c): OBRYS for (x, y, q) in z for a in (-1, 0, 1) for b in (-1, 0, 1) for c in (-1, 0, 1)}
            return [(r[::-1], tuple(-q for q in d), kol) for r, d, kol in super().czworokaty(k)]
        if k in self.oczy:
            w = []
            for x0, x1, y0, y1, z0, z1 in self.oczy[k]:
                w += [([(x1, y0, z0), (x0, y0, z0), (x0, y1, z0), (x1, y1, z0)], (0, 0, -1), OKO), ([(x0, y1, z0), (x0, y1, z1), (x1, y1, z1), (x1, y1, z0)], (0, 1, 0), OKO),
                      ([(x0, y0, z0), (x0, y0, z1), (x0, y1, z1), (x0, y1, z0)], (-1, 0, 0), OKO), ([(x1, y0, z1), (x1, y0, z0), (x1, y1, z0), (x1, y1, z1)], (1, 0, 0), OKO)]
            return w
        return super().czworokaty(k)


m = Cien(K)
KOSCI = (("Tulow", "", (0, 5, 0)), ("Glowa", "Tulow", (0, 10, 0)), ("RekaL", "Tulow", (-4.5, 9.3, -.5)), ("RekaP", "Tulow", (4.5, 9.3, -.5)),
         ("NogaL", "Tulow", (-2.3, 4.5, -.5)), ("NogaP", "Tulow", (2.3, 4.5, -.5)))
for n, r, s in KOSCI:
    m.kosc(n, r, tuple(q * K for q in s))
for n, r, s in KOSCI:
    m.kosc(n + "O", n, tuple(q * K for q in s), neon=True)
    m.obrys[n + "O"] = n
m.kosc("Oczy", "Glowa", (0, 14 * K, -5 * K), neon=True)
m.kosc("Szal1", "Tulow", (-1.5 * K, 10 * K, 3 * K))
m.kosc("Szal2", "Tulow", (1.5 * K, 10 * K, 3 * K))

m.pudlo("Tulow", CIALO, -4, 4, 4, 10, -3, 3)
m.pudlo("Tulow", SZAL2, -4, 4, 5, 6, -3, 3)  # pas
m.pudlo("Tulow", SZAL, -4, 4, 9, 11, -4, 4)  # szal na szyi
m.pudlo("Tulow", SZAL, 1, 3, 3, 5, -4, -3)  # koniec pasa
for s, r, l in ((-1, "RekaL", "NogaL"), (1, "RekaP", "NogaP")):
    a = (4, 7) if s > 0 else (-7, -4)
    m.pudlo(r, CIALO, *a, 6, 10, -2, 1)
    m.pudlo(r, SZAL2, *a, 6, 7, -2, 1)  # owijka na nadgarstku
    m.pudlo(r, LAPA, *a, 3, 6, -2, 1)
    a = (1, 4) if s > 0 else (-4, -1)
    m.pudlo(l, CIALO, *a, 1, 5, -2, 1)
    m.pudlo(l, LAPA, *a, 0, 2, -4, 1)


def glowa(x, y, z):
    a, b, c = abs(x), abs(y - 14.5), abs(z)
    if (a > 5 and (b > 4 or c > 4)) or (b > 4 and c > 4):
        return None  # ścięte krawędzie
    if z < -3.9 and 11.9 < y < 16.1:
        return TWARZ
    return KAPTUR if y > 16 else CIALO


m.bryla("Glowa", glowa, -6, 6, 10, 19, -5, 5)
for s in (1, -1):
    for y, a, b in ((19, 2, 6), (20, 3, 6), (21, 4, 6), (22, 5, 6)):
        for z in range(-1, 1):
            for x in range(a, b):
                m.pola["Glowa"][x if s > 0 else -x - 1, y, z] = TWARZ if z == -1 and 19 <= y <= 20 and x == 4 else KAPTUR
# oczy: skośne, wewnętrzny koniec niżej
O = []
for y0, a, b in ((12.6, .9, 2.4), (13.1, 1.0, 3.6), (13.6, 1.5, 4.4), (14.1, 2.4, 4.8), (14.6, 3.6, 4.9)):
    for s in (1, -1):
        O.append((min(a * s, b * s), max(a * s, b * s), y0, y0 + .5, -5.25, -4.9))
m.oczy["Oczy"] = O
# końce szala: wstążki schodkami w górę i w dół
for n, x, dl, f in (("Szal1", -3, 11, 0), ("Szal2", 1, 8, 2)):
    for i in range(dl):
        y = 9 + (0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 1, 1)[(i + f) % 12]
        for q in range(2):
            m.pola[n][x + q, y, 3 + i] = SZAL if i % 4 < 3 else SZAL2
            if i > 0:
                m.pola[n][x + q, y - 1, 3 + i] = SZAL2

if __name__ == "__main__":
    pl = os.path.join(CEL, "DaneCienia.luau")
    tr = m.model("DaneCienia", plik=pl)
    s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/cien.py (kostki)")
    open(pl, "w", encoding="utf-8", newline="\n").write(s)
    print("DaneCienia trójkątów", tr, "znaków", len(s), {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})
