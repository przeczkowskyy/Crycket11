# -*- coding: utf-8 -*-
"""Zwierzaki z małych kostek (styl MIX), wzór: arkusz mix5_zwierzaki. Każdy ma te same kości co dotąd, więc chodzi i skacze tym samym kodem.

python -B modele/kostki_zwierzaki.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: python -B narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:lis zwierzak:lis:gold …
Układ: kostka 0,15 studa, przód −Z, zwierzak stoi na y = 0, ok. 16 kostek wysokości. Twarz: oczy 2 × 3 kostki z jasnym pikselem, policzki, pyszczek.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

K = 0.15
OKO, BLYSK, POLIK, LINIA = "2A1A30", "FFFFFF", "FF8FA8", "4A2630"
LISEK = rampa("ffc070 ff9e42 f57a22 d85c1c a8421e 74301e")
BRAZ = rampa("a87450 8a5636 6c3e28 54301f 402420 301c20")
KREMOWY = rampa("fffaf0 fff2e0 f6e2ca e0c4ac bc9c90 94787a")


def twarz(m, y, usta=("k.k.k", ".k.k."), nos=None, x=2):
    """oczy i policzki malowane na przodzie głowy; y: górny wiersz oczu; x: wewnętrzny brzeg oka (kolumna od osi)"""
    for s in (-1, 1):
        u = -x - 2 if s < 0 else x
        m.obraz("Glowa", "przod", u, y, ["bo", "oo", "oo"], {"o": OKO, "b": BLYSK})
        m.obraz("Glowa", "przod", u - (1 if s < 0 else 0), y - 3, ["ppp"], {"p": POLIK})


def lis():
    m = Woksele(K)
    m.kosc("Tulow", "", (0, .60, .15))
    m.kosc("Glowa", "Tulow", (0, 1.05, -.05))
    for s, n in ((-1, "L"), (1, "P")):
        m.kosc("Ucho" + n, "Glowa", (s * .45, 1.95, -.15))
    for s, n in ((-1, "L"), (1, "P")):
        m.kosc("Noga%s1" % n, "Tulow", (s * .3, .38, -.3)); m.kosc("Noga%s2" % n, "Tulow", (s * .3, .38, .53))
    m.kosc("Ogon", "Tulow", (0, .60, .75))
    # tułów z jasną piersią i szalikiem
    m.pudlo("Tulow", LISEK, -3, 3, 2, 7, -3, 5)
    m.maluj("Tulow", KREMOWY, lambda x, y, z: z < -2 and abs(x) < 2 and y < 6)
    m.pudlo("Tulow", ZIEL, -4, 4, 6, 8, -4, 2)
    m.pudlo("Tulow", (ZIEL, 3), 0, 3, 3, 6, -4, -3)
    # głowa: zaokrąglona kostka, jasny dół pyska
    m.pudlo("Glowa", LISEK, -5, 5, 8, 14, -5, 3)
    m.pudlo("Glowa", LISEK, -4, 4, 7, 15, -4, 2)
    m.maluj("Glowa", KREMOWY, lambda x, y, z: z < -2 and y < 10)
    m.pudlo("Glowa", KREMOWY, -2, 2, 8, 10, -6, -5)
    twarz(m, 12)
    m.obraz("Glowa", "przod", -1, 9, ["kk"], {"k": OKO})
    m.obraz("Glowa", "przod", -2, 8, ["k..k", ".kk."], {"k": LINIA})
    # uszy
    m.pudlo("UchoL", BRAZ, -5, -1, 13, 16, -2, 0); m.pudlo("UchoL", BRAZ, -5, -2, 16, 18, -2, 0)
    m.obraz("UchoL", "przod", 2, 16, ["cc", "cc", "cc"], {"c": KREMOWY})  # UchoL leży przy x < 0, a patrzący na przód ma je po prawej, więc u > 0
    m.lustro("UchoL", "UchoP")
    # łapy z ciemnymi skarpetkami
    for n in ("NogaL1", "NogaL2"):
        z = -3 if n.endswith("1") else 3
        m.pudlo(n, LISEK, -3, 0, 2, 4, z, z + 2 + (z > 0)); m.pudlo(n, BRAZ, -3, 0, 0, 2, z - (z < 0), z + 2 + (z > 0))
        m.lustro(n, n.replace("L", "P"))
    # ogon: gruby, do góry, z jasnym końcem
    m.pudlo("Ogon", LISEK, -1, 1, 3, 5, 4, 7); m.pudlo("Ogon", LISEK, -2, 2, 4, 8, 6, 9); m.pudlo("Ogon", KREMOWY, -2, 2, 8, 11, 7, 10); m.pudlo("Ogon", KREMOWY, -1, 1, 11, 12, 8, 10)
    return m.zwierzak("lis")


WSZYSTKIE = {"lis": lis}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
