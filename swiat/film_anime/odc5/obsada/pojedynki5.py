# -*- coding: utf-8 -*-
"""Modele strzałów z naszej gry jako dane filmu (odcinek 5, scena pojedynki): księżyc z Moonfall Howl i zegar z Zero Hour.
python -B swiat/film_anime/odc5/obsada/pojedynki5.py     kopiuje dane z zrodla/pojedynek do gra_*.luau obok (gra_scen.py widzi tylko ten folder). Po zmianie modelu w grze uruchomić jeszcze raz.
Wczytuje je A.ksiezyc5 i A.zegar5 w aktorzy_pojedynki5.luau.txt."""
import os

TU = os.path.dirname(os.path.abspath(__file__))
GRA = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(TU)))), "zrodla", "pojedynek")
for skad, dokad in ((("Ataki", "ksiezyc", "DaneKsiezyca.luau"), "gra_ksiezyc.luau"), (("Ataki", "czas", "DaneZegara.luau"), "gra_zegar.luau")):
    t = open(os.path.join(GRA, *skad), encoding="utf-8").read()
    t = "-- Kopia zrodla/pojedynek/%s dla filmu (zrobiła ją obsada/pojedynki5.py). Nie poprawiaj ręcznie.\n" % "/".join(skad) + t[t.index("return {"):]
    open(os.path.join(TU, dokad), "w", encoding="utf-8", newline="\n").write(t)
    print(dokad, len(t))
