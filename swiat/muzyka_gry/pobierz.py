# -*- coding: utf-8 -*-
"""Pobiera brakujące nagrania instrumentów do muzyki gry: biblioteka VCSL (Versilian Community Sample Library), licencja CC0 1.0, więc wolno ich użyć w grze zarobkowej bez opłat i podpisu.
    PYTHONUTF8=1 python -B swiat/muzyka_gry/pobierz.py            → robocze/muzyka_gry/brzmienia/vcsl (poza repo, tylko brakujące pliki)
Reszta nagrań (VSCO 2 CE, banjo, bębny i bas Karoryfer, też CC0) leży już w robocze/film_anime/brzmienia. Zestawu GeneralUser GS muzyka gry NIE używa: jego autor pisze w licencji, że nie zna pochodzenia wszystkich próbek."""
import json, os, sys, urllib.parse, urllib.request
from concurrent.futures import ThreadPoolExecutor
KOR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); CEL = os.path.join(KOR, "robocze", "muzyka_gry", "brzmienia", "vcsl")
WERSJA = "7f9e4b50cf48d03092cbcb8091c77bc67cd81409"  # stały stan biblioteki, żeby próbki się nie zmieniły
ZRODLO = "https://raw.githubusercontent.com/sgossner/VCSL/" + WERSJA + "/"
SPIS = "https://api.github.com/repos/sgossner/VCSL/git/trees/" + WERSJA + "?recursive=1"
S, D, M, Z = "Idiophones/Struck Idiophones/", "Aerophones/Edge-blown Aerophones/", "Membranophones/Struck Membranophones/", "Chordophones/Zithers/"
FOLDERY = [S + "Marimba", S + "Claps", S + "Shaker, Small", S + "Cabasa", S + "Slit Drum", S + "Woodblock", S + "Claves", S + "Cajon", S + "Vibraphone/Soft Mallets", S + "Xylophone/Medium Mallets", M + "Bongos", M + "Conga", D + "Ocarina, Typical/Sustains/SusVib", D + "Ocarina, Small/Staccato", D + "Baroque Alto Recorder/SusVib", D + "Baroque Alto Recorder/Staccato", Z + "Dan Tranh/Vibrato"]


def wez(adres):
    with urllib.request.urlopen(urllib.request.Request(adres, headers={"User-Agent": "curl"}), timeout=60) as o: return o.read()


def jeden(q):
    sc, roz = q; p = os.path.join(CEL, *sc.split("/"))
    if os.path.exists(p) and os.path.getsize(p) == roz: return 0
    for proba in range(4):
        try:
            d = wez(ZRODLO + urllib.parse.quote(sc)); assert len(d) == roz and (d[:4] == b"RIFF" or not sc.endswith(".wav")); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "wb").write(d); return roz
        except Exception as e: blad = e
    print("BŁĄD", sc, blad); return -1


def main():
    d = json.loads(wez(SPIS)); L = [(t["path"], t["size"]) for t in d["tree"] if t["type"] == "blob" and (t["path"].rsplit("/", 1)[0] in FOLDERY or t["path"] == "LICENSE")]
    with ThreadPoolExecutor(6) as e: w = list(e.map(jeden, L))
    print("plików %d, pobrano %.1f MB, błędów %d" % (len(L), sum(x for x in w if x > 0) / 1e6, w.count(-1))); return 1 if -1 in w else 0


if __name__ == "__main__":
    sys.exit(main())
