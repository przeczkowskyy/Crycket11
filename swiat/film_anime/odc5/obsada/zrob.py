# -*- coding: utf-8 -*-
"""Buduje całą obsadę odcinka 5 albo tylko podane pliki: PYTHONUTF8=1 python -B swiat/film_anime/odc5/obsada/zrob.py [smok tygrys …] [--sprawdz] </dev/null
Generatory: smok (mały Eclipse Dragon i oczy jego cienia), ufoludek, leniwiec, tygrys, jednorozec, meduza, robopies, rzeczy5 (megafon, pokrywa, pudełko, słońce, latarka, czerwona 3 w locie i na głowie smoka, 7 dla czarnego kota, Cardboard Titan cały i w pudłach).
Działa jak zrob.py odcinka 3 (../../odc3/obsada): każdy generator to osobny proces, podmiana jednym ruchem, --sprawdz tylko porównuje. Jak używać modeli w scenie: ../aktorzy_obsada5.luau.txt.
Uwaga: nie pisz nigdzie `import smok`. Modele/smok.py z gry ma tę samą nazwę i przy imporcie zapisuje swoje pliki do zrodla/; mojego smoka wczytuj po ścieżce, tak jak rzeczy5.py."""
import importlib.util, os, sys

TU = os.path.dirname(os.path.abspath(__file__))
s = importlib.util.spec_from_file_location("zrob3", os.path.join(os.path.dirname(os.path.dirname(TU)), "odc3", "obsada", "zrob.py"))
Z = importlib.util.module_from_spec(s); s.loader.exec_module(Z)
Z.TU, Z.KTO = TU, ("smok", "ufoludek", "leniwiec", "tygrys", "jednorozec", "meduza", "robopies", "rzeczy5")
if __name__ == "__main__":
    sys.exit(Z.main())
