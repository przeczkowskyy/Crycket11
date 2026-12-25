# -*- coding: utf-8 -*-
"""Nine Lives z kostek: duch kota w czterech wersjach, płonąca kometa w czterech kawałkach i ognista łapa (dłoń, palec, poduszki).
python -B modele/zycia.py  → zrodla/pojedynek/Ataki/zycia/DaneZyc.luau. Przód duchów i łapy patrzy w +Z, kometa leci w −Z, a piłka jest w jej zerze."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

LICO = {(0, 1, 0): 1.0, (0, 0, 1): .95, (0, 0, -1): .88, (1, 0, 0): .82, (-1, 0, 0): .78, (0, -1, 0): .62}


def cien(k, x):  # cień ognia idzie w pomarańcz i czerwień, nie w brąz
    return _hex([k[0] * (x ** .35 if k[0] > k[2] + 50 else x), k[1] * x, k[2] * x])


class Swieci(Woksele):
    """Świecące kostki: neon nie łapie światła, więc każda ściana dostaje własny ton, tak jak kostki roju (Klocki.luau)."""
    def czworokaty(self, k):
        return [(r, d, cien(_rgb(kol), LICO[d])) for r, d, kol in super().czworokaty(k)]


def szum(*p):
    x = math.sin(sum(a * b for a, b in zip(p, (127.1, 311.7, 74.7)))) * 43758.5453
    return x - math.floor(x)


m = Swieci(0.1)  # dziesięć kostek to jednostka; wielkość na boisku ustawia Strzal.luau

# ---------------------------------------------------------------- duchy: 9–11 kostek szerokości, brzeg cieńszy od środka
DUCHY = {
    "Ognisty": ("FF9A2E FFF0A8 FFFFFF 8A1A2A FFC24A FFB08A", """
j.......j
jj.....jj
jsjjjjjsj
jpppppppj
jpcpppcpj
jpcpppcpj
jrppcpprj
jpppppppj
jj.jjj.jj
j...j...j"""),
    "Strach": ("FF9A2E FFF0A8 FFFFFF 8A1A2A FFC24A FFB08A", """
...jjjjj...
..jpppppj..
jjjpppppjjj
jswwcpcwwsj
.jwwcpcwwj.
..pppppppj.
..jppcppj..
.jpppppppj.
.jj.jjj.jj.
.j...j...j."""),
    "Zgasly": ("9C84E0 CDBCFA FFFFFF 3A2A6E D8CCF4 FF9CC4", """
.j.......j.
jrj.....jrj
jrpjjjjjprj
jpppppppppj
jpppppppppj
jcccpppcccj
jrrpprpprrj
jpppcpcpppj
jpppppppppj
.jpj.p.jpj."""),
    "Mokry": ("4AA8EE AEE4FF FFFFFF 1E3E80 7CE6F0 FF9CC4", """
.j.......j.
jrj.....jrj
jrpjjjjjprj
jpppppppppj
jpppppppppj
jcccpppcccj
jrrpprpprrj
jpppcpcpppj
jpppppppppj
.jpj.p.jpj.
..s...s...."""),
}
for n, (b, wz) in DUCHY.items():
    b = dict(zip("jpwcsr", b.split()))  # brzeg, środek, białko, kreska, kropla, róż
    w = [x.replace(" ", "") for x in wz.strip().split("\n")]
    if n != "Ognisty":  # położone uszy: obie strony takie same
        w = [(x[:5] + x[5] + x[:5][::-1]) for x in w]
    s = len(w[0])
    m.kosc(n, "", (0, 0, 0), neon=True)
    for r, x in enumerate(w):
        for c, zn in enumerate(x):
            if zn == ".":
                continue
            g = 1 if zn == "j" else 2
            for z in range(-g, g):
                m.pola[n][c - s // 2, len(w) // 2 - 1 - r, z] = b[zn] if z == g - 1 or zn in "jps" else b["p"]

# ---------------------------------------------------------------- kometa: 0 to środek piłki, ogon idzie w +Z; piłka wystaje z przodu
ILE, DL = 4, 6  # kawałków i kostek w kawałku
OGIEN = ["FFF6B8", "FFD650", "FF9A28", "F45A26", "CC2A3C"]
PR = [(0, 3.4), (1, 3.9), (4, 4.9), (8, 5.4), (13, 4.4), (18, 2.8), (22, 0.7)]


def prom(z):
    for (a, p), (b, q) in zip(PR, PR[1:]):
        if a <= z <= b:
            return p + (q - p) * (z - a) / (b - a)
    return 0


for i in range(ILE):
    k = "Kometa%d" % (i + 1)
    m.kosc(k, "", (0, 0, i * DL * m.krok), neon=True)
    for z in range(i * DL + (1 if i == 0 else 0), (i + 1) * DL - (2 if i == ILE - 1 else 0)):
        for x in range(-7, 7):
            for y in range(-7, 7):
                X, Y = x + .5, y + .5
                r, f = math.hypot(X, Y), math.atan2(Y, X)
                jez = math.sin(3 * f + .35 * z) * .55 + math.sin(5 * f - .5 * z + 1) * .35  # języki ognia: grzbiety biegnące wzdłuż lotu
                R = prom(z + .5) * (1 + .17 * jez)
                if r > R or (z < 3 and r < 2.7):
                    continue
                b = (z + 2.2) / 4.3 + .62 * jez + .30 * (szum(x, y, z) - .5) - .5 * (1 - r / R)
                m.pola[k][x, y, z] = OGIEN[max(0, min(4, int(b)))]

# ---------------------------------------------------------------- ognista łapa: 9 kostek na jednostkę dłoni (środek dłoni w zerze)
K = 9
ZAR = ["FFB03A", "FF8428", "EE4C2A", "C8283E"]


def zar(x, y, z, brzeg):  # im bliżej brzegu i dołu, tym ciemniej
    return ZAR[max(0, min(3, int(brzeg * 2.6 + .9 * (szum(x, y, 3) - .45) + max(0, -y) * .07)))]


def koc(k, s, r, wyk, fbarwa):
    def f(x, y, z):
        q = sum(abs((a - b) / c) ** wyk for a, b, c in zip((x, y, z), s, r))
        return fbarwa(x, y, z, q) if q <= 1 else None
    m.bryla(k, f, *[g for a, b in zip(s, r) for g in (math.floor(a - b), math.ceil(a + b))])


m.kosc("Dlon", "", (0, 0, 0), neon=True)
koc("Dlon", (0, 0, 0), (7.6, 7.2, 2.6), 3, zar)
koc("Dlon", (0, -8, 0), (4.6, 4.4, 2.2), 3, zar)
m.kosc("Palec", "", (0, 0, 0), neon=True)
koc("Palec", (0, 0, 0), (2.9, 3.9, 2.4), 2.6, zar)
JAS = lambda x, y, z, q: "FFF8C4" if q < .45 else "FFE060"
m.kosc("Poduszka", "", (0, 0, 0), neon=True)
koc("Poduszka", (0, 1.2, 0), (3.2, 3.0, 1.2), 2.6, JAS)
for x in (-3, 3):
    koc("Poduszka", (x, -1.2, 0), (2.4, 2.2, 1.2), 2.6, JAS)
m.kosc("Opuszek", "", (0, 0, 0), neon=True)
koc("Opuszek", (0, 0, 0), (2.0, 2.6, 1.2), 2.6, JAS)

plik = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "zycia", "DaneZyc.luau")
print(m.model("", plik=plik), "trójkątów razem;", ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci))
