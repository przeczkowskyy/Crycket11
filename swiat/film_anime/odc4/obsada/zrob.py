# -*- coding: utf-8 -*-
"""Buduje całą obsadę odcinka 4 albo tylko podane pliki: PYTHONUTF8=1 python -B swiat/film_anime/odc4/obsada/zrob.py [komentator sedzia …] [--sprawdz] </dev/null
Generatory: dziewiatka4 (dziewiatka z czerwoną 9 i nowymi minami, dziewiatka_kopia), pisklak4 (mały z czubkiem języka), komentator (kaczor, pióro), sedzia (koszulka, gwizdki, kartka), rzeczy4 (miarka, luźna koszulka 9, tablica, kreda).
Działa jak zrob.py odcinka 3 (../../odc3/obsada): podmiana jednym ruchem, --sprawdz tylko porównuje. Jak używać modeli w scenie: ../aktorzy_obsada4.luau.txt."""
import importlib.util, os, sys

TU = os.path.dirname(os.path.abspath(__file__))
s = importlib.util.spec_from_file_location("zrob3", os.path.join(os.path.dirname(os.path.dirname(TU)), "odc3", "obsada", "zrob.py"))
Z = importlib.util.module_from_spec(s); s.loader.exec_module(Z)
Z.TU, Z.KTO = TU, ("dziewiatka4", "pisklak4", "komentator", "sedzia", "rzeczy4")
if __name__ == "__main__":
    sys.exit(Z.main())
