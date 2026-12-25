# -*- coding: utf-8 -*-
"""Smok Inkborn Dragon z kostek: głowa z żuchwą i oczami, człony cielska, piłka z tuszu.
python -B modele/smok.py  → zrodla/pojedynek/Ataki/smok/DaneSmoka.luau i DaneCielska.luau"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "smok")
TUSZ = rampa("8468e0 54449a 37304a 27242e 1d1b22 131217")  # czerń z fioletowym połyskiem
KOSC, PASZCZA, JEZYK = "F6EAD0", "8E1F38", "EC4458"

# ---------------------------------------------------------------- głowa: przód −Z, zero w środku czaszki
K = 0.32
m = Woksele(K)
m.kosc("Glowa", "", (0, 0, 0))
m.kosc("Oczy", "Glowa", (0, 0, 0), neon=True)
m.kosc("Zuchwa", "Glowa", (0, 0, 3 * K))
G, Z = "Glowa", "Zuchwa"
for z, hw, y0, y1 in [(-9, 3, 1, 4), (-8, 3, 0, 5), (-7, 3, 0, 5), (-6, 3, 0, 4), (-5, 4, 0, 5), (-4, 4, 0, 5), (-3, 5, 0, 6),
                      (-2, 5, 0, 7), (-1, 5, 0, 7), (0, 5, 0, 7), (1, 5, 0, 7), (2, 5, -1, 7), (3, 5, -2, 7), (4, 5, -2, 7), (5, 4, -2, 6), (6, 4, -1, 6), (7, 3, 0, 5)]:
    m.pudlo(G, (TUSZ, 3), -hw, hw, y0, y1, z, z + 1)
    if hw > 3:
        for x in (-hw, hw - 1):
            m.usun(G, x, x + 1, y1 - 1, y1, z, z + 1)
m.maluj(G, (TUSZ, 4), lambda x, y, z: y < 2 and z > -5)  # ciemny policzek
m.maluj(G, (TUSZ, 2), lambda x, y, z: abs(x) < 1 and y > 3 and z < 0)  # połysk na grzbiecie pyska
m.maluj(G, PASZCZA, lambda x, y, z: y < 1 and abs(x) < 2 and -8 < z < 3)
for s in (-1, 1):
    def p(barwa, x0, x1, *r, k=G):
        m.pudlo(k, barwa, *((x0, x1) if s > 0 else (-x1, -x0)), *r)
    p((TUSZ, 1), 1, 3, 5, 6, -9, -6)  # nozdrza
    p(PASZCZA, 1, 2, 2, 3, -9, -8)
    p((TUSZ, 1), 3, 6, 6, 7, -5, -2)  # łuk brwiowy: schodzi ku pyskowi, stąd groźna mina
    p((TUSZ, 2), 3, 6, 7, 8, -3, 2)
    p((TUSZ, 2), 5, 6, 3, 4, -2, 2)
    # oko: osobna świecąca kość w wyciętym oczodole
    for z, y, b in [(-4, 4, "FF5A26"), (-3, 4, "FFD23C"), (-3, 5, "FF3A1E"), (-2, 4, "FFF0A0"), (-2, 5, "FF5A26"), (-1, 5, "FF3A1E"), (-1, 4, "FF3A1E")]:
        x0 = 3 if z == -4 else 4
        a = (x0, x0 + 1) if s > 0 else (-x0 - 1, -x0)
        m.usun(G, *a, y, y + 1, z, z + 1)
        p(b, x0, x0 + 1, y, y + 1, z, z + 1, k="Oczy")
    # kolce za policzkiem
    p((TUSZ, 3), 5, 7, 1, 3, 3, 7)
    p((TUSZ, 2), 6, 8, 2, 3, 6, 10)
    p((TUSZ, 3), 4, 6, -2, 0, 4, 8)
    p((TUSZ, 2), 5, 7, -3, -1, 7, 10)
    # rogi: nasada czarna, dalej złote; wielki do tyłu i w górę, mniejszy w bok
    for i, (x, y, z) in enumerate([(2, 7, 2), (2, 8, 3), (3, 9, 5), (3, 10, 7), (4, 11, 9), (4, 12, 11)]):
        p((TUSZ, 2) if i < 3 else (ZLOTO, 2), x, x + 2, y, y + 2, z, z + 3)
    p((ZLOTO, 1), 5, 6, 13, 15, 13, 15)
    p((ZLOTO, 0), 5, 6, 15, 16, 14, 15)
    for i, (x, y, z) in enumerate([(5, 4, 3), (6, 5, 5), (7, 6, 7)]):
        p((TUSZ, 2) if i < 2 else (ZLOTO, 2), x, x + 2, y, y + 1, z, z + 3)
    p((ZLOTO, 1), 8, 9, 7, 8, 9, 11)
    # zęby u góry i na dole
    for z, dl in [(-8, 2), (-6, 1), (-4, 2), (-2, 1)]:
        p(KOSC, 2, 3, -dl, 0, z, z + 1)
    for z, dl in [(-7, 2), (-5, 1), (-3, 1)]:
        p(KOSC, 2, 3, -2, -2 + dl, z, z + 1, k=Z)
for z, h in [(-1, 1), (1, 2), (3, 3), (5, 3), (7, 2)]:  # grzebień
    m.pudlo(G, (TUSZ, 3), -1, 1, 5, 7 + h, z, z + 2)
    m.pudlo(G, (TUSZ, 1), -1, 1, 7 + h - 1, 7 + h, z + 1, z + 2)
for z in range(-8, 4):  # żuchwa krótka i gruba
    hw = 3 if z < -3 else 4
    m.pudlo(Z, (TUSZ, 3), -hw, hw, -5 if z > -8 else -4, -2, z, z + 1)
m.maluj(Z, PASZCZA, lambda x, y, z: abs(x) < 2 and y > -3 and z > -7)
m.pudlo(Z, JEZYK, -1, 1, -2, -1, -6, 0)
m.pudlo(Z, (TUSZ, 3), -2, 2, -7, -5, -7, -4)  # broda
m.pudlo(Z, (TUSZ, 2), -1, 1, -8, -7, -6, -4)
print("głowa", m.model("", plik=os.path.join(CEL, "DaneSmoka.luau")), "trójkątów")

# ---------------------------------------------------------------- człony cielska: ku głowie −Z, grzbiet +Y, długość 4 kostki; A z kolcem, B gładkie łączenie
K = 0.34
c = Woksele(K)
for h in (4, 3, 2, 1):
    for r in "AB":
        n = "C%d%s" % (h, r)
        c.kosc(n)

        def barwa(x, y, z, a=r == "A"):
            if h > 1 and max(abs(x), abs(y)) > h - 1 and min(abs(x), abs(y)) > h - 1:
                return None
            if y < -h + 1:
                return (TUSZ, 2)  # jaśniejszy brzuch
            if not a:
                return (TUSZ, 4)
            if h > 1 and h - 2 < y < h - 1 and -1 < z < 1:
                return (TUSZ, 1)  # połysk pod grzbietem
            return (TUSZ, 3)
        c.bryla(n, barwa, -h, h, -h, h, -2, 2)
        if r == "A":
            w = 1
            c.pudlo(n, (TUSZ, 2), -w, w, h, h + 1, -1, 2)
            if h > 1:
                c.pudlo(n, (TUSZ, 2), -w, w, h + 1, h + 2, 0, 3)
            if h > 2:
                c.pudlo(n, (ZLOTO, 2), -w, w, h + 2, h + 3, 1, 4)

# ---------------------------------------------------------------- piłka nasiąknięta tuszem: czarne łaty (Kula) i żar w szwach (Zar)
k, R = 0.22, 1.12
q = Woksele(k)
q.kosc("Kula")
q.kosc("Zar", neon=True)
f = (1 + math.sqrt(5)) / 2
IKO = [v for a in (-1, 1) for b in (-f, f) for v in ((0, a, b), (a, b, 0), (b, 0, a))]
n = math.ceil(R / k) + 1
for x in range(-n, n):
    for y in range(-n, n):
        for z in range(-n, n):
            v = [(i + .5) * k for i in (x, y, z)]
            d = math.sqrt(sum(i * i for i in v))
            if R - 1.5 * k < d <= R:
                w = sorted((sum(a * b for a, b in zip(v, o)) / d / math.sqrt(1 + f * f) for o in IKO), reverse=True)
                if w[0] - w[1] < 0.075:
                    q.pola["Zar"][x, y, z] = "FF4A22" if w[0] - w[1] > 0.035 else "FF9A3C"
                else:
                    q.pola["Kula"][x, y, z] = (TUSZ, 3 if w[0] < .97 else 2)
print({n: 2 * len(c.czworokaty(n)) for n, _, _ in c.kosci}, {n: 2 * len(q.czworokaty(n)) for n, _, _ in q.kosci})
c.model("", plik=os.path.join(CEL, "DaneCielska.luau"))
q.model("", plik=os.path.join(CEL, "DaneKuli.luau"))
