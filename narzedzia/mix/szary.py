#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Nastrój „szary” (strzał Red Thread): atlas każdej strefy narysowany atramentem. Prawie czarny świat z białymi krawędziami, żeby jedyną barwą została czerwona nitka.
Zwykła korekcja kolorów odbarwiłaby też szalik i kotki, dlatego zmieniają się same obrazki świata, tak jak przy nocy i papierze.

python -B narzedzia/mix/szary.py            # rysuje C11AMix<Strefa>Szary.png i wpisuje obrazki do zrodla/wspolne/Boisko.luau (SZARE)
python -B narzedzia/mix/szary.py --podglad <plik.png>   # tylko arkusz wszystkich atlasów, niczego nie zapisuje w repo
Potem wgrać obrazki i uruchomić jeszcze raz: numery bierze z assets/manifest.json. Obrazek bez numeru ma w kodzie swoją nazwę,
a gra używa wtedy nocy. Linie boiska zostają białe (Boisko.luau nie podmienia im obrazka). Nowa strefa: jej skrypt woła nastroje() z rysuj.py, a ten plik dopisze ją do SZARE.
"""
import glob, hashlib, json, os, re, sys
import numpy as np
from PIL import Image

C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PNG = os.path.join(C11, "assets", "processed", "Crycket11")
WSP = os.path.join(C11, "zrodla", "wspolne")
ZIEMIA = re.compile(r"^(pas[AB]|droga|[gwr]\dx\d|mm|mp|wt|wb)$")  # te pola i wszystkie wzory ziemi 16 × 16 mają słabszą kreskę, żeby murawa była spokojna


def pola(nazwa):  # układ atlasu: { nazwa: (x, y, szer, wys) } w pikselach i bok atlasu w pikselach
    s = open(os.path.join(WSP, "MieszankaAtlas%s.luau" % nazwa), encoding="utf-8").read()
    return {m[0]: tuple(int(x) for x in m[1:]) for m in re.findall(r"^\t(\w+) = \{ (\d+), (\d+), (\d+), (\d+)", s, re.M)}, int(re.search(r"BOK = (\d+)", s).group(1))


def atrament(a, o, bok):  # a: RGB 0–1. Czarna baza, biała kreska po jaśniejszej stronie każdej krawędzi rysunku; ziemia (wzory 16 × 16) ma kreskę słabą
    px = a.shape[0] // bok
    L = (a * (.30, .55, .15)).sum(2)
    dol, pra = np.roll(L, -px, 0), np.roll(L, -px, 1)
    dol[-px:], pra[:, -px:] = L[-px:], L[:, -px:]
    kr = np.clip(np.maximum(L - dol, .8 * (L - pra)) / .10, 0, 1)
    sila = np.ones_like(L)
    for n, (x, y, w, h) in o.items():
        if ZIEMIA.match(n) or (w == h == 16 and not n.startswith(("s_", "k_"))):
            m = 2  # pola ziemi mają wokół zapas z powtórzonych pikseli
            sila[max(0, y - m) * px:(y + h + m) * px, max(0, x - m) * px:(x + w + m) * px] = .30
    j = np.clip(.040 + .20 * L ** 1.9 + sila * kr * (.13 + .52 * L), 0, .92)[..., None]
    return np.clip(j * (.95, .98, 1.10), 0, 1)


def strefy():  # → (strefa, nazwa obrazka, układ, bok, numer zwykłego atlasu)
    for p in sorted(glob.glob(os.path.join(WSP, "Strefy", "*.luau"))):
        s = open(p, encoding="utf-8").read()
        m = re.search(r"\.zestaw\((.{0,400}?)\"rbxassetid://(\d+)\"", s, re.S)
        n = re.search(r"\"MieszankaAtlas(\w+)\"", s)
        if m and n:
            yield (os.path.basename(p)[:-5], "C11AMix" + n.group(1), *pola(n.group(1)), m.group(2))


def policz(nazwa, o, bok):
    a = np.asarray(Image.open(os.path.join(PNG, nazwa + ".png")).convert("RGB")).astype(float) / 255
    return Image.fromarray((atrament(a, o, bok) * 255 + .5).astype(np.uint8))


def main():
    if "--podglad" in sys.argv:
        im = [policz(n, o, b).resize((512, 512), Image.NEAREST) for _, n, o, b, _ in strefy()]
        w = Image.new("RGB", (512 * 4, 512 * ((len(im) + 3) // 4)))
        for i, x in enumerate(im):
            w.paste(x, (i % 4 * 512, i // 4 * 512))
        return w.save(sys.argv[sys.argv.index("--podglad") + 1])
    cel = sys.argv[sys.argv.index("--cel") + 1] if "--cel" in sys.argv else os.path.join(WSP, "Boisko.luau")
    rejestr = json.load(open(os.path.join(C11, "assets", "manifest.json"), encoding="utf-8"))["assets"]
    numery = {v.get("approved_sha256"): v["roblox_image"] for v in rejestr.values() if v.get("roblox_image")}
    lin, bez = [], []
    for strefa, nazwa, o, bok, id_ in strefy():
        plik = os.path.join(PNG, nazwa + "Szary.png")
        policz(nazwa, o, bok).save(plik, optimize=True)
        nr = numery.get(hashlib.sha256(open(plik, "rb").read()).hexdigest())
        if not nr:
            bez.append(nazwa + "Szary")
        lin.append('\t["rbxassetid://%s"] = "rbxassetid://%s", -- %s' % (id_, nr or nazwa + "Szary", strefa))
    b = open(cel, encoding="utf-8", newline="").read()
    nl = "\r\n" if "\r\n" in b else "\n"
    nowe, ile = re.subn(r"(local SZARE = \{[^\r\n]*\r?\n).*?(\r?\n\})", lambda m: m.group(1) + nl.join(lin) + m.group(2), b, count=1, flags=re.S)
    assert ile == 1, "brak tabeli SZARE w " + cel
    if nowe != b:
        open(cel, "w", encoding="utf-8", newline="").write(nowe)
    print("szare atlasy: %d, bez numeru z Roblox: %s" % (len(lin), ", ".join(bez) or "żaden"))


if __name__ == "__main__":
    main()
