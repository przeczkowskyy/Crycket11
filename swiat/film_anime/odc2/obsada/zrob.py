# -*- coding: utf-8 -*-
"""Odtwarza modele obsady odcinka 2 (motylek i olbrzym mają swoje generatory w modele/skille). python -B swiat/film_anime/odc2/obsada/zrob.py [id …] </dev/null"""
import os, subprocess, sys
TU = os.path.dirname(os.path.abspath(__file__))
KTO = {"pajeczyca.py": ("pajeczyca", "rekawica", "rekawica_p"), "tata.py": ("tata", "korona"), "rzeczy.py": ("kokon", "koperta"), "swetry.py": ("pisklak", "mama", "goryl", "golab", "sweter_kota")}
if __name__ == "__main__":
    chce, zle = sys.argv[1:], 0
    for plik, co in KTO.items():
        w = [c for c in co if c in chce]
        if chce and not w:
            continue
        a = [sys.executable, "-B", os.path.join(TU, plik), *(w if plik in ("rzeczy.py", "swetry.py") else ())]
        zle |= subprocess.run(a, stdin=subprocess.DEVNULL, env={**os.environ, "PYTHONUTF8": "1"}).returncode
    sys.exit(zle)
