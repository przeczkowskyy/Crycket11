# -*- coding: utf-8 -*-
"""Wgranie `crycket11_pojedynki.ogg` do Roblox i wpisanie numeru do zrodla/klient/Dzwiek.luau (stała NAGRANIE); gra przechodzi wtedy na nowe tory.

    python -B swiat/strzaly_dzwiek/wgraj_gre.py [--studio <id okna>]

Blokady (zgoda na dokładnie ten plik, rejestr, limit, okno w Edit) i stan zgód Open Cloud opisuje tools/roblox_upload_audio.py.
Ten sam plik drugi raz nie jest wysyłany: skrypt tylko wpisuje jego numer.
"""
import json
import pathlib
import re
import sys

sys.stdout.reconfigure(encoding="utf-8")
R = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(R / "tools"))
import roblox_upload_audio as RA  # noqa: E402

PLIK, NAZWA = R / "assets" / "audio" / "arkusz" / "crycket11_pojedynki.ogg", "Crycket 11 pojedynki"
DZWIEK = R / "zrodla" / "klient" / "Dzwiek.luau"


def wpisz_numer(numer):
    t, ile = re.subn(r'^local NAGRANIE = "[^"]*"', f'local NAGRANIE = "rbxassetid://{int(numer)}"', DZWIEK.read_text(encoding="utf-8"), flags=re.M)
    if ile != 1:
        sys.exit(f"Wgrane jako {numer}, ale w {DZWIEK.name} nie ma stałej NAGRANIE: wpisz numer ręcznie.")
    DZWIEK.write_text(t, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    a = sys.argv[1:]
    w = RA.wgraj(PLIK, NAZWA, a[a.index("--studio") + 1] if "--studio" in a else None)
    print(json.dumps(w, ensure_ascii=False, indent=1))
    if not w.get("assetId"):
        sys.exit("Brak numeru zasobu: sprawdź stan w Creator Dashboard, zanim wyślesz plik jeszcze raz.")
    wpisz_numer(w["assetId"])
