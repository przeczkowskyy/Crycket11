#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Nastrój „szary” (strzał Red Thread): atlas każdej strefy w barwach popiołu, żeby czerwona została tylko nitka.
Zwykła korekcja kolorów odbarwiłaby też szalik i kotki, dlatego szarzeją same obrazki świata, tak jak przy nocy i papierze.

python -B narzedzia/mix/szary.py            # rysuje C11AMix<Strefa>Szary.png i wpisuje obrazki do zrodla/wspolne/Boisko.luau (SZARE)
Potem wgrać obrazki i uruchomić jeszcze raz: numery bierze z assets/manifest.json. Obrazek bez numeru ma w kodzie swoją nazwę,
a gra używa wtedy papieru. Nowa strefa: jej skrypt woła nastroje() z rysuj.py, a ten plik dopisze ją do SZARE.
"""
import glob, hashlib, json, os, re, sys
import numpy as np
from PIL import Image

C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PNG = os.path.join(C11, "assets", "processed", "Crycket11")


def popiol(a):  # a: RGB 0–1; ten sam wzór ma NASTROJE.szary w Boisko.luau
    j = .30 + .42 * (a * (.30, .55, .15)).sum(2, keepdims=True)
    return np.minimum(1, j * (.97, .98, 1.05)) * .95 + a * .05


def rysuj(nazwa):  # C11AMixLaka → C11AMixLakaSzary.png
    a = np.asarray(Image.open(os.path.join(PNG, nazwa + ".png")).convert("RGB")).astype(float) / 255
    cel = os.path.join(PNG, nazwa + "Szary.png")
    Image.fromarray((popiol(a) * 255 + .5).astype(np.uint8)).save(cel, optimize=True)
    return cel


def main():
    cel = sys.argv[sys.argv.index("--cel") + 1] if "--cel" in sys.argv else os.path.join(C11, "zrodla", "wspolne", "Boisko.luau")
    rejestr = json.load(open(os.path.join(C11, "assets", "manifest.json"), encoding="utf-8"))["assets"]
    numery = {v.get("approved_sha256"): v["roblox_image"] for v in rejestr.values() if v.get("roblox_image")}
    lin, bez = [], []
    for p in sorted(glob.glob(os.path.join(C11, "zrodla", "wspolne", "Strefy", "*.luau"))):
        s = open(p, encoding="utf-8").read()
        m = re.search(r"\.zestaw\((.{0,400}?)\"rbxassetid://(\d+)\"", s, re.S)
        n = re.search(r"\"MieszankaAtlas(\w+)\"", s)
        if not m or not n:
            continue
        nazwa = "C11AMix" + n.group(1)
        plik = rysuj(nazwa)
        nr = numery.get(hashlib.sha256(open(plik, "rb").read()).hexdigest())
        if not nr:
            bez.append(nazwa + "Szary")
        lin.append('\t["rbxassetid://%s"] = "rbxassetid://%s", -- %s' % (m.group(2), nr or nazwa + "Szary", os.path.basename(p)[:-5]))
    b = open(cel, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in b else "\n"
    nowe, ile = re.subn(r"(local SZARE = \{[^\r\n]*\r?\n).*?(\r?\n\})", lambda m: m.group(1) + nl.join(lin) + m.group(2), b, count=1, flags=re.S)
    assert ile == 1, "brak tabeli SZARE w " + cel
    if nowe != b:
        open(cel, "w", encoding="utf-8", newline="").write(nowe)
    print("szare atlasy: %d, bez numeru z Roblox: %s" % (len(lin), ", ".join(bez) or "żaden"))


if __name__ == "__main__":
    main()
