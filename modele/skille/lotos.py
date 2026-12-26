# -*- coding: utf-8 -*-
"""Silent Lotus z kostek: jeden biały płatek (cały kwiat to jego kopie w kilku wielkościach), taki sam czerwony i złoty środek kwiatu.
python -B modele/skille/lotos.py  → zrodla/pojedynek/Ataki/lotos/DaneLotosu.luau
Płatek rośnie od zera w górę (+Y), wnętrze kwiatu ma od strony +Z, jest wygięty jak łódka. Długość 22 kostki, bok 1 = długość płatka: wielkość nadaje Strzal.luau."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "lotos", "DaneLotosu.luau")
DL, PW = 22, 5.6  # długość i połowa szerokości w kostkach
# barwy od nasady do czubka: wnętrze i spód
BIALY = (["FFC24E", "FFDC92", "FFEFDC", "EEE2FA", "D6C6F6"], ["F2C98E", "D8C2E4", "C2B2EE", "B4A2E8", "C6B8F2"], "FFFFFF")
CZERW_ = (["FF9A4A", "F2502E", "E22A38", "CC1C34", "B8142F"], ["9A2028", "8E1230", "7E0E2E", "720C2C", "8E1230"], "FF6A5E")
PROGI = (.12, .25, .44, .72, 9)


def polowa(u):  # obrys: wąska nasada, brzuch w połowie, ostry czubek
    return PW * max(0, (u / .46) ** .62 if u < .46 else 1 - ((u - .46) / .54) ** 1.75)


def glebokosc(x, u):
    return -3.6 * math.sin(math.pi * u) ** 1.0 + 2.6 * (x / PW) ** 2


def platek(m, k, paleta):
    wn, sp, rant = paleta
    pole = {}
    for y in range(DL):
        u = (y + .5) / DL
        h = max(.9, polowa(u))
        for x in range(-7, 7):
            if abs(x + .5) <= h:
                pole[x, y] = round(glebokosc(x + .5, u))
    for (x, y), z in pole.items():
        u = (y + .5) / DL
        i = next(i for i, p in enumerate(PROGI) if u < p + (.05 if abs(x + .5) > 3 else 0))
        brzeg = any((x + a, y + b) not in pole for a, b in ((1, 0), (-1, 0), (0, 1))) and u > .16
        zyla = abs(x + .5) < 1 and .30 < u < .80
        z1 = z + 1
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):  # żeby na stromym stopniu nie było szpary
            z1 = max(z1, pole.get((x + a, y + b), z))
        for q in range(z, z1):
            m.pola[k][x, y, q] = rant if brzeg else wn[max(0, i - 1)] if zyla else wn[i]
            m.sciany[k][(x, y, q), (0, 0, -1)] = rant if brzeg and u > .8 else sp[i]


m = Woksele(1 / DL, wierzch=0, spod=1, brzeg=0)
m.kosc("Bialy", "", (0, 0, 0))
m.kosc("Czerwony", "", (0, 0, 0))
m.kosc("Srodek", "", (0, 0, 0))
m.kosc("Preciki", "", (0, 0, 0), neon=True)
platek(m, "Bialy", BIALY)
platek(m, "Czerwony", CZERW_)
# środek: złoty koszyczek z precikami w trzech wieńcach; świecą same główki
for x in range(-4, 4):
    for z in range(-4, 4):
        if (x + .5) ** 2 + (z + .5) ** 2 < 18:
            for y in range(0, 5):
                m.pola["Srodek"][x, y, z] = "E8941E" if y < 3 else "FFB62E"
for n, r, h, f in ((8, 5.4, 7, 0), (6, 3.6, 9, .3), (1, 0, 10, 0)):
    for i in range(n):
        a = 2 * math.pi * i / n + f
        x, z = round(r * math.cos(a)), round(r * math.sin(a))
        g = h + (i % 2)
        for p in ((x, z), (x - 1, z), (x, z - 1), (x - 1, z - 1)):
            for y in range(2, g):
                m.pola["Srodek"][p[0], y, p[1]] = "F2A426"
            for y in range(g, g + 2):
                m.pola["Preciki"][p[0], y, p[1]] = "FFE27A"

if __name__ == "__main__":
    tr = m.model("DaneLotosu", plik=CEL, spoina=1)
    s = open(CEL, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/lotos.py (kostki)")
    open(CEL, "w", encoding="utf-8", newline="\n").write(s)
    print("trójkątów", tr, "znaków", len(s), {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})
