# -*- coding: utf-8 -*-
"""Piłka strzału Sonic Fracture z kostek: jasny liliowy balon z różowymi łatami. Średnica 1 (w grze × 1,8).
python -B modele/dzwiek.py  → zrodla/pojedynek/Ataki/dzwiek/DanePilki.luau"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

N = 7  # kostek na promień
PHI = (1 + math.sqrt(5)) / 2
JASNA, LATA = rampa("ffffff f6f0ff e4d8fc c4b0f0 9a84dc 7060b8"), rampa("ffd0f6 ff9cec f868dc d040bc 9a2c98 6a2078")


def norm(p):
    d = math.sqrt(sum(q * q for q in p))
    return tuple(q / d for q in p)


pieciokaty = [norm(p) for a in (-1, 1) for b in (-PHI, PHI) for p in ((0, a, b), (a, b, 0), (b, 0, a))]
dot = lambda a, b: sum(x * y for x, y in zip(a, b))  # noqa: E731
szesciokaty = [norm([sum(q) for q in zip(*t)]) for i, a in enumerate(pieciokaty) for j, b in enumerate(pieciokaty) for k, c in enumerate(pieciokaty)
               if i < j < k and dot(a, b) > .4 and dot(a, c) > .4 and dot(b, c) > .4 for t in [(a, b, c)]]


def barwa(x, y, z):
    p = (x, y, z)
    if dot(p, p) > (N - .02) ** 2:
        return None
    w = norm(p)
    s = sorted([(dot(w, q) / 2.327, 5) for q in pieciokaty] + [(dot(w, q) / 2.267, 6) for q in szesciokaty], reverse=True)
    if s[0][1] == 5:
        return (LATA, 2)
    return (JASNA, 1)


m = Woksele(0.5 / N, wierzch=-.5, spod=1, brzeg=0)
m.kosc("")
m.bryla("", barwa, -N, N, -N, N, -N, N)
print(m.model("", plik=os.path.join(C11, "zrodla", "pojedynek", "Ataki", "dzwiek", "DanePilki.luau")), "trójkątów")
