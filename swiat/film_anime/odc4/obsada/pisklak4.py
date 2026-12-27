# -*- coding: utf-8 -*-
"""pisklak w odcinku 4: model z odcinka 3 (../../odc3/obsada/druzyna.py) i ukryta kość Jezyk, czubek języka w kąciku dzioba, gdy mały się skupia (szatnia): A.widac(maly, "Jezyk"), najlepiej z miną w_dol albo zaciecie.
python -B swiat/film_anime/odc4/obsada/pisklak4.py → pisklak.luau"""
from pomoc4 import *  # noqa: F401,F403
import druzyna  # noqa: E402

JEZYK, JEZYK_C = "FF7C98", "E8557A"


def pisklak():
    m = druzyna.pisklak()
    m.kosc("Jezyk", "Szczeka", (0, 1.30, -.54))
    m.rura("Jezyk", lambda i, j: JEZYK if i < 2 else JEZYK_C if j == 3 else JEZYK, [(-.7, 16.35, -8.4), (-1.5, 16.35, -9.4), (-2.0, 15.95, -10.05), (-2.2, 15.3, -10.2), (-2.2, 14.95, -10.1)], [(.3, .75), (.32, 1.0), (.36, 1.15), (.32, 1.0), (.2, .55)], ksztalt=KS, gora=(0, .5, -1))
    return m


if __name__ == "__main__":
    zapisz4(pisklak(), "pisklak", kod="pisklak4")
