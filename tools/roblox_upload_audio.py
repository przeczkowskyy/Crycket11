#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Wgranie dźwięku tej gry do Roblox przez Studio, na konto zalogowane w Studio.

    python -B tools/roblox_upload_audio.py plan                                                  # zgody, rejestr, ile zostało z limitu
    python -B tools/roblox_upload_audio.py zgoda --kto "Paweł" --plik <plik> [--plik <plik> …] [--podstawa "…"]   # wpis zgody na dokładnie ten plik (sha256)
    python -B tools/roblox_upload_audio.py wgraj <plik> --nazwa "<nazwa w Roblox>" [--studio <id okna>] [--grupa]

Paweł zgodził się 25.12.2026 na wgrywanie dźwięków tej gry bez pytania; wpis `zgoda` zostaje jako ślad, co i kiedy poszło.
Wgranie jest nieodwracalne (plik trafia na konto i do moderacji). Limit: 100 na 30 dni bez weryfikacji tożsamości, i liczy się
dla całego konta, razem z BLOCKY & CRYCKET; rejestr w tym repo zna tylko wgrania tej gry.
Formaty: mp3, ogg, wav, flac; do 7 minut i 20 MB. Studio przyjmuje pliki tylko z folderów udostępnionych przez człowieka
(Assistant → Settings → MCP Permissions → Local file access). Po odmowie: poprosić człowieka, nie kopiować pliku gdzie indziej.

Stan z 25.12.2026: okno Crycket11 nie dostaje zgód Open Cloud, bo gra nie jest opublikowana. Dźwięk wysłano wtedy przez okno
drugiej gry (`--studio`): plik idzie na konto i nic w tamtej grze się nie zmienia. Okno musi być w Edit i nikt nie może w nim grać.

Od 27.12.2026 gra jest zapisana na grupie. Gra grupy nie ma dostępu do dźwięków z konta człowieka (w Play: „Requester does not have
permission”), a jej okno nie wyśle niczego na konto (403). Dlatego `--grupa`: ten sam plik wgrany drugi raz, jako własność grupy tej gry.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import re
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "narzedzia")]
import open_cloud as OC  # noqa: E402
from studio_mcp import PLIK_GRY, StudioError, StudioMCP, okna_gry  # noqa: E402

AUDIO = ROOT / "assets" / "audio"
ZGODA = AUDIO / "zgoda_wgrania.json"
WGRANE = AUDIO / "wgrane.json"
TYPY = {".mp3": "audio/mpeg", ".ogg": "audio/ogg", ".wav": "audio/wav", ".flac": "audio/flac"}
LIMIT_S = 7 * 60
LIMIT_BAJTOW = 20 * 1024 * 1024
LIMIT_MIESIAC_BEZ_WERYFIKACJI = 100  # 30 dni; z weryfikacją 2000 (create.roblox.com/docs/audio/assets, 25.12.2026)


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def wzgledna(p: Path) -> str:
    return p.resolve().relative_to(ROOT).as_posix()


def wczytaj(p: Path, domyslne):
    return json.loads(p.read_text(encoding="utf-8")) if p.exists() else domyslne


def zapisz(p: Path, dane) -> None:
    p.write_text(json.dumps(dane, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def dlugosc_s(p: Path) -> float:
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(p)],
                       capture_output=True, text=True)
    try:
        return float(r.stdout.strip())
    except ValueError:
        return -1.0


def problem_pliku(p: Path) -> str | None:
    if not p.exists():
        return "brak pliku"
    if p.suffix.lower() not in TYPY:
        return "nieobsługiwany format (mp3, ogg, wav, flac)"
    if p.stat().st_size > LIMIT_BAJTOW:
        return "plik większy niż 20 MB"
    d = dlugosc_s(p)
    if d <= 0:
        return "nie da się odczytać długości (ffprobe)"
    if d > LIMIT_S:
        return "dłuższy niż 7 minut"
    return None


def problem_zgody(p: Path) -> str | None:
    wpisy = wczytaj(ZGODA, {"zgody": []})["zgody"]
    rel, suma = wzgledna(p), sha256(p)
    for z in wpisy:
        if z.get("plik") == rel:
            if z.get("sha256") != suma:
                return "plik zmienił się od zapisania zgody (sha256) — potrzebna nowa zgoda"
            return None
    return "brak zgody człowieka na wgranie tego pliku (polecenie `zgoda` po wyraźnym „tak”)"


def wgrane_w_tym_miesiacu() -> int:
    teraz = dt.date.today().strftime("%Y-%m")
    return sum(1 for w in wczytaj(WGRANE, {"wgrane": []})["wgrane"] if str(w.get("kiedy", "")).startswith(teraz))


def cmd_plan(_: argparse.Namespace) -> int:
    zg = wczytaj(ZGODA, {"zgody": []})["zgody"]
    wg = {(w["plik"], w.get("sha256"), w.get("wlasciciel")): w for w in wczytaj(WGRANE, {"wgrane": []})["wgrane"]}
    print("Wgrane w tym miesiącu (według rejestru): %d; limit na 30 dni bez weryfikacji tożsamości: %d, z weryfikacją: 2000"
          % (wgrane_w_tym_miesiacu(), LIMIT_MIESIAC_BEZ_WERYFIKACJI))
    if not zg:
        print("Brak zapisanych zgód — nic nie zostanie wgrane.")
    for z in zg:
        w, g = (wg.get((z["plik"], z.get("sha256"), czyj)) for czyj in (None, "grupa"))  # nowa wersja pliku to osobne wgranie, stare wpisy zostają w rejestrze i w limicie
        stan = " · ".join("%s: %s (%s)" % (n, x.get("assetId"), x.get("moderacja")) for n, x in (("na koncie", w), ("na grupie", g)) if x) or "czeka na wgranie"
        print("  %-55s zgoda: %s %s · %s" % (z["plik"], z.get("kto"), z.get("kiedy"), stan))
    return 0


def cmd_zgoda(a: argparse.Namespace) -> int:
    dane = wczytaj(ZGODA, {
        "opis": "Zgody ludzi na wgranie plików audio do Roblox. Wpis dotyczy dokładnie jednego pliku (sha256). "
                "Dodaje je tools/roblox_upload_audio.py zgoda — zgoda Pawła z 25.12.2026 obejmuje dźwięki tej gry.",
        "zgody": []})
    kiedy = dt.datetime.now().strftime("%Y-%m-%d %H:%M")
    for nazwa in a.plik:
        p = Path(nazwa)
        blad = problem_pliku(p)
        if blad:
            sys.exit("%s: %s" % (nazwa, blad))
        rel = wzgledna(p)
        dane["zgody"] = [z for z in dane["zgody"] if z.get("plik") != rel]
        dane["zgody"].append({"plik": rel, "sha256": sha256(p), "kto": a.kto, "kiedy": kiedy,
                              "dlugosc_s": round(dlugosc_s(p), 2), **({"podstawa": a.podstawa} if a.podstawa else {})})
        print("Zgoda zapisana: %s (%s, %s)" % (rel, a.kto, kiedy))
    zapisz(ZGODA, dane)
    return 0


KTO_LUAU = r'''
local SS = game:GetService("StudioService")
return game:GetService("HttpService"):JSONEncode({
	placeId = game.PlaceId,
	userId = SS:GetUserId(),
	tenSamTworca = game.CreatorType == Enum.CreatorType.User and game.CreatorId == SS:GetUserId(),
	tworcaGry = tostring(game.CreatorType),
	grupa = if game.CreatorType == Enum.CreatorType.Group then tostring(game.CreatorId) else nil,
})
'''


def bez_liczb(tekst: str) -> str:
    """Odpowiedź usługi do pokazania na ekranie: bez długich liczb (identyfikatory kont i zasobów)."""
    return re.sub(r"\d{6,}", "<liczba>", str(tekst or ""))[:400]


def wgraj(plik: Path, nazwa: str, studio: str | None = None, grupa: bool = False) -> dict:
    """Wysyła jeden plik i zwraca wpis z rejestru (assetId, gdy zasób powstał). Kończy program, gdy nic nie wysłano. grupa: właścicielem zostaje grupa, na której stoi gra."""
    blad = problem_pliku(plik) or problem_zgody(plik)
    if blad:
        sys.exit("NIE WGRANO: " + blad)
    rel, suma = wzgledna(plik), sha256(plik)
    rejestr = wczytaj(WGRANE, {"opis": "Pliki audio wgrane do Roblox (tools/roblox_upload_audio.py).", "wgrane": []})
    czyj = "grupa" if grupa else None  # ten sam plik może być wgrany dwa razy: na konto i na grupę

    def ten_sam(x):
        return (x.get("plik"), x.get("sha256"), x.get("wlasciciel")) == (rel, suma, czyj)

    stary = [w for w in rejestr["wgrane"] if ten_sam(w)
             and not (w.get("etap") == "odrzucone_zadanie" and w.get("kod_http") in (401, 403))]  # odmowa z braku zgody: zasób nie powstał
    if stary:  # ten sam plik drugi raz: nie wysyłamy, nawet gdy poprzednia próba skończyła się w nieznanym stanie
        return stary[0]
    if wgrane_w_tym_miesiacu() >= LIMIT_MIESIAC_BEZ_WERYFIKACJI:
        sys.exit("NIE WGRANO: miesięczny limit wgrań dźwięku wyczerpany")

    def bez_tego():
        return [x for x in rejestr["wgrane"] if not ten_sam(x)]

    def wpis(**pola):
        w = {"plik": rel, "sha256": suma, "nazwa": nazwa[:50], "droga": "studio", **({"wlasciciel": czyj} if czyj else {}), "kiedy": dt.datetime.now().strftime("%Y-%m-%d %H:%M"), **pola}
        rejestr["wgrane"] = bez_tego() + [w]
        zapisz(WGRANE, rejestr)
        return w

    with StudioMCP(timeout=300) as s:
        okna = [o for o in s.studios() if o.get("id") == studio] if studio else okna_gry(s.studios())
        if len(okna) != 1:
            sys.exit("NIE WGRANO: nie ma jednego okna Studio %s (znalezione: %d)." % (studio or PLIK_GRY, len(okna)))
        if okna[0].get("mode") != "Edit":
            sys.exit("NIE WGRANO: okno jest w Play albo nie odpowiada; wgrywanie tylko w Edit.")
        numer = okna[0]["id"]
        r = s.call("execute_luau", {"code": KTO_LUAU, "datamodel_type": "Edit", "studio_id": numer}, timeout=120)
        if r["is_error"]:
            sys.exit("NIE WGRANO: Studio nie odpowiedziało na pytanie o konto: " + bez_liczb(r["text"]))
        kto = json.loads(r["text"])
        if grupa and not kto.get("grupa"):
            sys.exit("NIE WGRANO: gra w tym oknie nie jest zapisana na grupie.")
        tworca = {"groupId": kto["grupa"]} if grupa else {"userId": str(kto["userId"])}

        def chmura(metoda, adres, body=None, files=None, scopes=("asset:read",)):
            arg = {"method": metoda, "endpoint": adres, "scopes": list(scopes), "studio_id": numer}
            if body is not None:
                arg["body"] = json.dumps(body)
            if files:
                arg["files"] = files
            o = s.call("open_cloud_invoke", arg, timeout=300)
            kod, dane = OC.rozbierz_odpowiedz(o["text"] or "")
            return kod, dane, o["text"] or "", bool(o["is_error"])

        wpis(etap="wysylanie")  # bez tego zapisu nie wysyłamy
        kod, dane, tekst, zle, wyjatek = 0, None, "", False, None
        try:
            kod, dane, tekst, zle = chmura("POST", "/assets/v1/assets", {"request": {
                "assetType": "Audio", "displayName": nazwa[:50], "description": "Sound effects for the game.",
                "creationContext": {"creator": tworca}}},
                files=[{"name": "fileContent", "path": str(plik.resolve())}], scopes=("asset:read", "asset:write"))
        except StudioError as e:
            wyjatek = e
        etap, op, opis = OC.ocen_wyslanie(kod, dane, tekst, wyjatek, zle)
        bez_zgody = "Could not acquire an Open Cloud access token" in (tekst or str(wyjatek or ""))  # odmowa, zanim cokolwiek wyszło
        if etap == "nie_wyslano" or bez_zgody:
            rejestr["wgrane"] = bez_tego()
            zapisz(WGRANE, rejestr)
            sys.exit(("NIE WGRANO: to okno nie ma zgód Open Cloud. " if bez_zgody else "NIE WGRANO: Studio nie ma dostępu do folderu z plikiem. ")
                     + bez_liczb(tekst or wyjatek))
        if etap != "operacja":
            wpis(etap=etap if etap == "odrzucone_zadanie" else "nieznane", kod_http=kod)
            sys.exit(f"{etap}: {opis} {bez_liczb(tekst or wyjatek)}")
        wpis(etap="operacja", operacja=op)
        koniec, stan = time.time() + 90, {"gotowe": False, "asset": "", "moderacja": "", "blad": None}
        while time.time() < koniec and not stan["gotowe"] and not stan["blad"]:
            time.sleep(4)
            stan = OC.wynik_operacji(chmura("GET", f"/assets/v1/operations/{op}")[1])
        return wpis(etap="gotowe" if stan["asset"] else "blad" if stan["blad"] else "operacja", operacja=op, gotowe=bool(stan["gotowe"]),
                    assetId=stan["asset"] or None, moderacja=stan["moderacja"] or None,
                    blad=bez_liczb(json.dumps(stan["blad"], ensure_ascii=False)) if stan["blad"] else None)


def cmd_wgraj(a: argparse.Namespace) -> int:
    w = wgraj(Path(a.plik), a.nazwa, a.studio, a.grupa)
    print(json.dumps(w, ensure_ascii=False, indent=2))
    return 0 if w.get("assetId") else 1


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("plan").set_defaults(fn=cmd_plan)
    z = sub.add_parser("zgoda")
    z.add_argument("--kto", required=True, help="imię osoby, która się zgodziła")
    z.add_argument("--plik", action="append", required=True)
    z.add_argument("--podstawa", help="na jakiej zgodzie opiera się wpis, gdy robi go agent (na przykład stała zgoda z CLAUDE.md)")
    z.set_defaults(fn=cmd_zgoda)
    w = sub.add_parser("wgraj")
    w.add_argument("plik")
    w.add_argument("--nazwa", required=True)
    w.add_argument("--studio", help="numer innego okna tego samego konta (domyślnie okno Crycket11.rbxl)")
    w.add_argument("--grupa", action="store_true", help="właścicielem zostaje grupa, na której jest zapisana gra (gra grupy nie ma dostępu do dźwięków z konta)")
    w.set_defaults(fn=cmd_wgraj)
    a = ap.parse_args()
    return a.fn(a)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    raise SystemExit(main())
