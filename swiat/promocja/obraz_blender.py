# -*- coding: utf-8 -*-
"""Rysownik filmu anime (swiat/film_anime/obraz_blender.py) z zestawami świateł do obrazów promocyjnych. Uruchamia go zrob.py w Blenderze bez okna."""
import os, sys
TU = os.path.dirname(os.path.abspath(__file__)); ANI = os.path.join(os.path.dirname(TU), "film_anime")
sys.path.insert(0, ANI)
import obrobka as O  # noqa: E402
exec(open(os.path.join(TU, "swiatla.py"), encoding="utf-8").read())
O.ZESTAWY.update(ZESTAWY)  # noqa: F821
_p = os.path.join(ANI, "obraz_blender.py")
exec(compile(open(_p, encoding="utf-8").read(), _p, "exec"), {"__name__": "__main__", "__file__": _p})
