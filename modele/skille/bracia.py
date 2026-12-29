# -*- coding: utf-8 -*-
"""Motek czerwonej nitki do strzału Red Thread (obrona: nitka zwija się w kłębek i razem z braćmi toczy się przed kamerę). Same kostki, bez Blendera.
python -B modele/skille/bracia.py [katalog strzału]   → zrodla/pojedynek/Ataki/bracia/DaneMotka.luau
Kotki, stroje i szalik robi bracia_kot.py."""
import math, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
from woksele import C11, Woksele, rampa  # noqa: E402

CEL = sys.argv[1] if len(sys.argv) > 1 else os.path.join(C11, "zrodla", "pojedynek", "Ataki", "bracia")
NITKA = rampa("ff8a84 fa4a52 e0243c b41434 860e30 560a2c")
R, KROK = 7.0, 0.24
# zwoje: normalna koła, wokół którego idą nitki, i pół szerokości pasma; pierwszy z listy leży na wierzchu
ZWOJE = [((.25, .90, .35), .34), ((-.80, .30, .52), .42), ((.62, .18, -.76), 1.1)]
ZWOJE = [(tuple(q / math.sqrt(sum(v * v for v in n)) for q in n), w) for n, w in ZWOJE]


def barwa(x, y, z):
    p = (x, y, z)
    d = math.sqrt(x * x + y * y + z * z)
    if d > R + .1:
        return None
    for i, (n, w) in enumerate(ZWOJE):
        q = sum(a * b for a, b in zip(p, n)) / max(d, .1)
        if abs(q) < w:
            s = math.floor(q * R / 1.4)  # nitki obok siebie: co druga ciemniejsza, brzeg pasma w cieniu
            t = (1.2, 2.3)[s % 2] + (1.0 if abs(q) > w - .10 and i < 2 else 0)
            return NITKA, t
    return NITKA, 3


m = Woksele(KROK, wierzch=-.6, spod=1, brzeg=.4)
m.kosc("Motek")
m.bryla("Motek", barwa, -8, 8, -8, 8, -8, 8)
if __name__ == "__main__":
    pl = os.path.join(CEL, "DaneMotka.luau")
    tr = m.model("DaneMotka", plik=pl)
    s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/bracia.py (kostki)")
    open(pl, "w", encoding="utf-8", newline="\n").write(s)
    print("DaneMotka trójkątów", tr, "znaków", len(s))
