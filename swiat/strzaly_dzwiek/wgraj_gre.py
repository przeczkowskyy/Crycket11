# -*- coding: utf-8 -*-
"""Wgranie nagrania gry do Roblox i wpisanie numeru do zrodla/klient/Dzwiek.luau; gra przechodzi wtedy na nowe tory.

    python -B swiat/strzaly_dzwiek/wgraj_gre.py [--studio <id okna>]           # piąte: crycket11_pojedynki5.ogg → stała NAGRANIE5
    python -B swiat/strzaly_dzwiek/wgraj_gre.py czwarte [--studio <id okna>]   # czwarte: crycket11_pojedynki4.ogg → stała NAGRANIE4 (starsze tylko po zmianie Tempo.luau albo Czas.luau)
    python -B swiat/strzaly_dzwiek/wgraj_gre.py trzecie [--studio <id okna>]   # trzecie: crycket11_pojedynki3.ogg → stała NAGRANIE3
    python -B swiat/strzaly_dzwiek/wgraj_gre.py drugie [--studio <id okna>]    # drugie: crycket11_pojedynki2.ogg → stała NAGRANIE2
    python -B swiat/strzaly_dzwiek/wgraj_gre.py stare [--studio <id okna>]     # pierwsze: crycket11_pojedynki.ogg → stała NAGRANIE
    python -B swiat/strzaly_dzwiek/wgraj_gre.py … --grupa                      # to samo nagranie jako własność grupy, na której stoi gra → stała GRUPA, GRUPA2, … GRUPA5

Przedtem: python -B tools/roblox_upload_audio.py zgoda --kto "Paweł" --plik assets/audio/arkusz/crycket11_pojedynki5.ogg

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

ARKUSZ = R / "assets" / "audio" / "arkusz"
NAGRANIA = {"NAGRANIE": (ARKUSZ / "crycket11_pojedynki.ogg", "Crycket 11 pojedynki"), "NAGRANIE2": (ARKUSZ / "crycket11_pojedynki2.ogg", "Crycket 11 pojedynki 2"),
            "NAGRANIE3": (ARKUSZ / "crycket11_pojedynki3.ogg", "Crycket 11 pojedynki 3"), "NAGRANIE4": (ARKUSZ / "crycket11_pojedynki4.ogg", "Crycket 11 pojedynki 4"),
            "NAGRANIE5": (ARKUSZ / "crycket11_pojedynki5.ogg", "Crycket 11 pojedynki 5")}
DZWIEK = R / "zrodla" / "klient" / "Dzwiek.luau"


def wpisz_numer(stala, numer):
    t, ile = re.subn(rf'^local {stala} = "[^"]*"', f'local {stala} = "rbxassetid://{int(numer)}"', DZWIEK.read_text(encoding="utf-8"), flags=re.M)
    if ile != 1:
        sys.exit(f"Wgrane jako {numer}, ale w {DZWIEK.name} nie ma stałej {stala}: wpisz numer ręcznie.")
    DZWIEK.write_text(t, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    a = sys.argv[1:]
    KTORE = {"stare": "NAGRANIE", "drugie": "NAGRANIE2", "trzecie": "NAGRANIE3", "czwarte": "NAGRANIE4"}
    grupa = "--grupa" in a
    slowa = [x for i, x in enumerate(a) if x not in ("--studio", "--grupa") and (i == 0 or a[i - 1] != "--studio")]
    if len(slowa) > 1 or any(x not in KTORE for x in slowa):  # literówka albo --help nie może niczego wysłać
        sys.exit(__doc__)
    stala = KTORE[slowa[0]] if slowa else "NAGRANIE5"
    w = RA.wgraj(*NAGRANIA[stala], a[a.index("--studio") + 1] if "--studio" in a else None, grupa)
    print(json.dumps(w, ensure_ascii=False, indent=1))
    if not w.get("assetId"):
        sys.exit("Brak numeru zasobu: sprawdź stan w Creator Dashboard, zanim wyślesz plik jeszcze raz.")
    wpisz_numer(stala.replace("NAGRANIE", "GRUPA") if grupa else stala, w["assetId"])
