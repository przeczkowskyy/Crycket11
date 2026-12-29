#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Uruchamia poza Studio prawdziwe moduły gry (Katalog, Wzory, serwer) razem ze skryptem próby.

python -B narzedzia/balans/uruchom.py testy              # cztery niezależne części naraz (losowania, krainy1, krainy2, reszta); nazwa części jako drugi argument puszcza tylko ją
python -B narzedzia/balans/uruchom.py testy_zakupow      # sklep za Robux: paragony, przepustki, kraje, kule; na prawdziwym Siec.luau z udawanym Robloxem
python -B narzedzia/balans/uruchom.py symulacja [tempo] [ile_gier] [godziny] [ruletka]   # kiedy co wypada u rozsądnego gracza, od startu po ostatnią krainę; ruletka: w trzech ostatnich krainach omija nią obrońców
python -B narzedzia/balans/uruchom.py symulacja style    # porównanie stylów gry (trening, bez butów, bez zagrody…)
python -B narzedzia/balans/uruchom.py symulacja proby    # ile daje trafianie w próby przy bramce
python -B narzedzia/balans/uruchom.py symulacja sekretne # dokąd niesie strzał SECRET z pierwszego notatnika 7–11
python -B narzedzia/balans/uruchom.py symulacja bohaterowie [ile_gier] [godziny] [dama=3]   # o ile szybciej idzie gra z bohaterami filmu niż bez nich, przy różnym `razy` Lady Eight; „bez” w każdym innym trybie: gra bez nich
python -B narzedzia/balans/uruchom.py symulacja nagrody [ile_gier] [godziny]   # po jakim czasie przychodzi każda nagroda za gole (K.NAGRODY) i czy strzał za gole zmienia tempo gry
python -B narzedzia/balans/uruchom.py symulacja paczki [ile_gier] [minuty=60,480,1440] [po=1000]   # co daje paczka siły albo łapek za Robux kupiona zaraz po wejściu do każdej krainy i ile krain otwiera od razu (granica: jedną); minuty: inne wielkości niż w ofercie; po: inne gry niż zwykle
Każdy tryb sam bierze tyle gier i godzin, żeby skończyć w około minutę; całość ma limit 110 s.
"""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(TU))
from gdzie_luau import luau  # noqa: E402
ZR = os.path.join(os.path.dirname(os.path.dirname(TU)), "zrodla")
MODULY = [("Crycket", "wspolne", ("Katalog", "Liczby", "Wzory", "Oferta")), ("Serwer", "serwer", ("Stan", "Akcje", "Zapis", "Publiczne", "Zakupy", "Pomiar", "Siec"))]


CZESCI = {"testy": ("losowania", "krainy1", "krainy2", "reszta")}


def pusc(skrypt, arg):
    cz = [open(os.path.join(TU, "atrapy.luau"), encoding="utf-8").read()]
    for drzewo, folder, nazwy in MODULY:
        for n in nazwy:
            kod = open(os.path.join(ZR, folder, n + ".luau"), encoding="utf-8").read()
            cz.append('MODUL("%s", "%s", function(script)\n%s\nend)' % (drzewo, n, kod))
    cz.append("local ARG = { %s }" % ", ".join('"%s"' % a for a in arg))
    cz.append(open(os.path.join(TU, skrypt + ".luau"), encoding="utf-8").read())
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "calosc.luau")
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(cz))
        r = subprocess.run([luau(), "-O2", p], capture_output=True, text=True, encoding="utf-8", timeout=110)
    return r.stdout + r.stderr, r.returncode


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    skrypt, arg = sys.argv[1], sys.argv[2:]
    if skrypt not in CZESCI or arg:
        tekst, kod = pusc(skrypt, arg)
        print(tekst)
        sys.exit(kod)
    with ThreadPoolExecutor(len(CZESCI[skrypt])) as ex:
        wyniki = list(ex.map(lambda c: pusc(skrypt, [c]), CZESCI[skrypt]))
    dobrze = zle = 0
    for (tekst, kod), c in zip(wyniki, CZESCI[skrypt]):
        print(tekst.rstrip())
        m = re.search(r"testy: (\d+) dobrze, (\d+) źle", tekst)
        if not m:
            print("ŹLE: część %s nie doszła do końca (kod %d)" % (c, kod))
        dobrze, zle = dobrze + int(m[1] if m else 0), zle + int(m[2] if m else 1)
    print("\nrazem testy: %d dobrze, %d źle" % (dobrze, zle))
    sys.exit(max(k for _, k in wyniki) or (1 if zle else 0))


if __name__ == "__main__":
    main()
