#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Uruchamia poza Studio prawdziwe moduły gry (Katalog, Wzory, serwer) razem ze skryptem próby.

python -B narzedzia/balans/uruchom.py testy
python -B narzedzia/balans/uruchom.py testy_zakupow      # sklep za Robux: paragony, przepustki, kraje, kule; na prawdziwym Siec.luau z udawanym Robloxem
python -B narzedzia/balans/uruchom.py symulacja [tempo] [ile_gier] [godziny] [ruletka]   # kiedy co wypada u rozsądnego gracza, od startu po ostatnią krainę; ruletka: w trzech ostatnich krainach omija nią obrońców
python -B narzedzia/balans/uruchom.py symulacja style    # porównanie stylów gry (trening, bez butów, bez zagrody…)
python -B narzedzia/balans/uruchom.py symulacja proby    # ile daje trafianie w próby przy bramce
Każdy tryb sam bierze tyle gier i godzin, żeby skończyć w około minutę; całość ma limit 110 s.
"""
import os, subprocess, sys, tempfile
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(TU))
from gdzie_luau import luau  # noqa: E402
ZR = os.path.join(os.path.dirname(os.path.dirname(TU)), "zrodla")
MODULY = [("Crycket", "wspolne", ("Katalog", "Liczby", "Wzory", "Oferta")), ("Serwer", "serwer", ("Stan", "Akcje", "Zapis", "Publiczne", "Zakupy", "Siec"))]


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    cz = [open(os.path.join(TU, "atrapy.luau"), encoding="utf-8").read()]
    for drzewo, folder, nazwy in MODULY:
        for n in nazwy:
            kod = open(os.path.join(ZR, folder, n + ".luau"), encoding="utf-8").read()
            cz.append('MODUL("%s", "%s", function(script)\n%s\nend)' % (drzewo, n, kod))
    cz.append("local ARG = { %s }" % ", ".join('"%s"' % a for a in sys.argv[2:]))
    cz.append(open(os.path.join(TU, sys.argv[1] + ".luau"), encoding="utf-8").read())
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "calosc.luau")
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(cz))
        r = subprocess.run([luau(), "-O2", p], capture_output=True, text=True, encoding="utf-8", timeout=110)
    print(r.stdout + r.stderr)
    sys.exit(r.returncode)


if __name__ == "__main__":
    main()
