#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Mierzy poza Studio, jak często obrońcy odbierają piłkę (prawdziwa logika z zrodla/klient/Obroncy.luau, droga i buty z Katalog.luau).

python -B narzedzia/obroncy_test/uruchom.py [ile_prób] [kraina] [--ruletka]
  kraina: tylko jedna (trawa, pustynia, candy, ocean, wulkan, kosmos, lodowiec, miasto, olimp, widmo, smocza), żeby puścić kilka naraz; --ruletka: ten sam gracz bez ruletki, z ruletką na wyczucie i wciskający ją w kółko
"""
import os, subprocess, sys, tempfile
sys.stdout.reconfigure(encoding="utf-8")
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(TU))
from gdzie_luau import luau  # noqa: E402
ZR = os.path.join(os.path.dirname(os.path.dirname(TU)), "zrodla")


def main():
    cz = ["local Color3 = { fromRGB = function() return 0 end, fromHex = function() return 0 end, new = function() return 0 end }"]  # Katalog trzyma barwy, tu niepotrzebne
    for nazwa, plik in (("O", ("klient", "Obroncy.luau")), ("K", ("wspolne", "Katalog.luau")), ("R", ("klient", "Ruletka.luau"))):
        with open(os.path.join(ZR, *plik), encoding="utf-8") as f:
            cz.append("local %s = (function()\n%s\nend)()" % (nazwa, "\n".join(l for l in f.read().split("\n") if not l.startswith("--!"))))
    a = [x for x in sys.argv[1:] if x != "--ruletka"]
    cz.append("local ILE, STREFA, RULETKA = %d, %s, %s" % (int(a[0]) if a else 200, '"%s"' % a[1] if len(a) > 1 else "nil", "true" if "--ruletka" in sys.argv else "false"))
    cz.append("local BUTY = { trawa = { 0, 15 }, pustynia = { 15, 33 }, candy = { 33, 54 }, ocean = { 54, 80 }, wulkan = { 54, 80 }, kosmos = { 80, 110 }, lodowiec = { 105, 112 }, miasto = { 112, 114 }, olimp = { 114, 116 }, widmo = { 116, 116 }, smocza = { 116, 116 } }")  # w czym się tam wchodzi i w czym zwykle kończy
    with open(os.path.join(TU, "gracz.luau"), encoding="utf-8") as f:
        cz.append(f.read())
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "calosc.luau")
        with open(p, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(cz))
        r = subprocess.run([luau(), "-O2", p], capture_output=True, text=True, encoding="utf-8", timeout=600)
    print(r.stdout + r.stderr)
    sys.exit(r.returncode)


if __name__ == "__main__":
    main()
