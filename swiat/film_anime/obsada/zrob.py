# -*- coding: utf-8 -*-
"""Buduje całą obsadę filmu anime albo tylko podane modele: PYTHONUTF8=1 python -B swiat/film_anime/obsada/zrob.py [pisklak mama goryl golab kapsula buzia_kota] </dev/null
Wynik: swiat/film_anime/obsada/<id>.luau. Po zmianie modelu sceny trzeba przeliczyć (gra_scen.py), bo siatki są zapisane w plikach scen."""
import os, subprocess, sys

TU = os.path.dirname(os.path.abspath(__file__))
KTO = ("pisklak", "mama", "goryl", "golab", "kapsula", "buzia_kota")

if __name__ == "__main__":
    kto = sys.argv[1:] or KTO
    zle = [k for k in kto if k not in KTO]
    if zle:
        sys.exit("nie ma takiego modelu: %s; są: %s" % (", ".join(zle), ", ".join(KTO)))
    zle = [k for k in kto if subprocess.run([sys.executable, "-B", os.path.join(TU, k + ".py")], stdin=subprocess.DEVNULL).returncode]
    sys.exit("BŁĄD: " + ", ".join(zle) if zle else 0)
