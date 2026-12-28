# -*- coding: utf-8 -*-
"""Buduje całą obsadę odcinka 6 albo tylko podane pliki: PYTHONUTF8=1 python -B swiat/film_anime/odc6/obsada/zrob.py [szopy …] [--sprawdz] </dev/null
Działa jak zrob.py odcinka 3 (../../odc3/obsada): każdy generator to osobny proces, podmiana jednym ruchem, --sprawdz tylko porównuje. Jak używać modeli w scenie: ../aktorzy_obsada6.luau.txt.
Szalik, nitka, kokarda, kociaki, koszulki i kalosze to żywe siatki: liczą się w samej bibliotece, tu ich nie ma. Uwaga: nie pisz nigdzie `import smok` (bierze plik z gry i nadpisuje jego dane)."""
import importlib.util, os, sys

TU = os.path.dirname(os.path.abspath(__file__))
s = importlib.util.spec_from_file_location("zrob3", os.path.join(os.path.dirname(os.path.dirname(TU)), "odc3", "obsada", "zrob.py"))
Z = importlib.util.module_from_spec(s); s.loader.exec_module(Z)
Z.TU, Z.KTO = TU, tuple(n for n in ("szopy", "nine6", "mlodziki", "kaluze", "kaczorek") if os.path.exists(os.path.join(TU, n + ".py")))
if __name__ == "__main__":
    sys.exit(Z.main())
