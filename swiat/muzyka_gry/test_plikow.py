# -*- coding: utf-8 -*-
"""Czy pliki muzyki pasują do liczb w grze? Bez Studio, bez ffmpeg, ułamek sekundy.
    python -B swiat/muzyka_gry/test_plikow.py [Muzyka.luau]
Gra zaczyna następny przebieg po `petla` sekundach (UTWORY w zrodla/klient/Muzyka.luau), a w pliku za nimi leży 1,5 s początku. Gdy ktoś policzy utwór od nowa i nie przepisze długości, muzyka co obrót by przeskakiwała."""
import pathlib
import re
import struct
import sys

REPO = pathlib.Path(__file__).resolve().parents[2]
ZAKLADKA = 1.5  # miks.py
sys.stdout.reconfigure(encoding="utf-8")


def ogg(p):  # → sekundy, kanały: nagłówek Vorbis i licznik próbek z ostatniej strony
    b = p.read_bytes()
    i = b.index(b"\x01vorbis")
    kanaly, hz = struct.unpack_from("<BI", b, i + 11)
    o = b.rindex(b"OggS")
    return struct.unpack_from("<q", b, o + 6)[0] / hz, kanaly


def main():
    kod = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else REPO / "zrodla/klient/Muzyka.luau").read_text(encoding="utf-8")
    utwory = re.findall(r"(?m)^\t(\w+) = \{ petla = (\d+) / (\d+), taktow = (\d+) \}", kod)
    zle = [] if {"plac", "boisko"} <= {u[0] for u in utwory} else ["w UTWORY brakuje placu albo boiska"]
    puste = {"NAGRANIA": [], "GRUPA": []}
    for n, probki, hz, taktow in utwory:
        p, petla = REPO / "assets/audio/muzyka" / f"crycket11_{n}.ogg", int(probki) / int(hz)
        if not p.exists():
            zle.append(f"{n}: nie ma pliku {p.name}")
            continue
        dl, kanaly = ogg(p)
        if abs(dl - petla - ZAKLADKA) > 0.0005:
            zle.append(f"{n}: plik ma {dl:.4f} s, a pętla z zakładką {petla + ZAKLADKA:.4f} s")
        if int(taktow) % 4:
            zle.append(f"{n}: {taktow} taktów nie dzieli się na czwórki, więc klaskanie i powrót utworu wypadłyby z rytmu")
        if kanaly != 2 or p.stat().st_size > 2e6:
            zle.append(f"{n}: kanałów {kanaly}, {p.stat().st_size / 1e6:.2f} MB")
        for tabela in puste:
            numer = re.search(rf'(?m)^local {tabela} = \{{[^\n]*\b{n} = "([^"\n]*)"', kod)
            if not numer or not re.fullmatch(r"(rbxassetid://\d+)?", numer.group(1)):
                zle.append(f"{n}: w {tabela} ma stać pusty numer albo rbxassetid://…")
            elif not numer.group(1):
                puste[tabela].append(n)
        print(f"{n}: pętla {petla:.4f} s, {taktow} taktów po {petla / int(taktow):.4f} s ({240 * int(taktow) / petla:.1f} uderzeń na minutę), plik {dl:.4f} s, {p.stat().st_size / 1e6:.2f} MB")
    if puste["GRUPA"]:
        print("w GRUPA brakuje numeru, więc w grze cisza: " + ", ".join(puste["GRUPA"]))
    if puste["NAGRANIA"]:
        print("w NAGRANIA brakuje numeru, więc cisza tylko w pliku gry otwartym poza grupą: " + ", ".join(puste["NAGRANIA"]))
    for z in zle:
        print("ŹLE", z)
    print("WSZYSTKO DOBRZE" if not zle else "SĄ BŁĘDY")
    sys.exit(bool(zle))


if __name__ == "__main__":
    main()
