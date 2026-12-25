# -*- coding: utf-8 -*-
"""Obrazki czekające na numer: kod woła je po nazwie („rbxassetid://C11Nazwa”), a to polecenie wgrywa pliki i wpisuje numery.

python -B narzedzia/wgraj_obrazki.py            # tylko lista: co czeka, czy plik jest, co się zmieniło po wgraniu
python -B narzedzia/wgraj_obrazki.py --wgraj    # wgranie przez okno Crycket11 (Edit) i podmiana nazw na numery w zrodla/

Plik: assets/processed/Crycket11/<nazwa>.png, najwyżej 1024 × 1024. Zgoda Pawła na grafiki tej gry: CLAUDE.md.
Zmieniony plik, który ma już numer: usuń numer w kodzie (wpisz znów nazwę), wtedy pójdzie jako nowe wgranie; stary numer zostaje w historii wpisu.
Przed użyciem zamek: python -B narzedzia/zamek.py wez studio <KTO>."""
import datetime, hashlib, json, os, re, subprocess, sys
from PIL import Image
TU = os.path.dirname(os.path.abspath(__file__))
C11 = os.path.dirname(TU)
MAN = os.path.join(C11, "assets", "manifest.json")
KAT = os.path.join(C11, "assets", "processed", "Crycket11")
WZ = re.compile(r"rbxassetid://(C11\w+)")
sys.stdout.reconfigure(encoding="utf-8")


def pliki():
    for k, ds, fs in os.walk(os.path.join(C11, "zrodla")):
        for f in fs:
            if f.endswith(".luau"):
                yield os.path.join(k, f)


def main():
    gdzie = {}
    for p in pliki():
        for n in WZ.findall(open(p, encoding="utf-8").read()):
            gdzie.setdefault(n, set()).add(p)
    if not gdzie:
        print("Nic nie czeka na wgranie.")
        return
    m = json.load(open(MAN, encoding="utf-8"))
    a, teraz, zle, nowe = m["assets"], datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"), 0, []
    for n in sorted(gdzie):
        f = os.path.join(KAT, n + ".png")
        if not os.path.exists(f):
            print("BRAK PLIKU", n, "→", ", ".join(os.path.relpath(x, C11) for x in gdzie[n])); zle += 1
            continue
        w, h = Image.open(f).size
        s = hashlib.sha256(open(f, "rb").read()).hexdigest()
        wpis = a.get(n)
        jest = bool(wpis and wpis.get("roblox_image") and wpis.get("approved_sha256") == s)
        print("%-24s %4d × %-4d %s%s" % (n, w, h, "już wgrany: %s" % wpis["roblox_image"] if jest else "do wgrania", "  ZA DUŻY" if max(w, h) > 1024 else ""))
        zle += max(w, h) > 1024
        if not jest:
            if wpis and wpis.get("roblox_image"):
                wpis.setdefault("history", []).append({"roblox_image": wpis.pop("roblox_image"), "approved_sha256": wpis.get("approved_sha256"), "do": teraz})
            a[n] = dict(wpis or {"created_at": teraz, "history": [], "category": "texture"}, status="processed", processed="assets/processed/Crycket11/%s.png" % n,
                        usage="Crycket 11, styl MIX: %s; zgoda Pawła z 25.12.2026 na grafiki tej gry" % ", ".join(sorted(os.path.basename(x) for x in gdzie[n])), updated_at=teraz)
            nowe.append(n)
    if zle or "--wgraj" not in sys.argv:
        sys.exit(1 if zle else 0)
    if nowe:
        json.dump(m, open(MAN, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=2)
        subprocess.run([sys.executable, os.path.join(C11, "tools", "asset_wgraj_serie.py")] + nowe, cwd=C11)
    a = json.load(open(MAN, encoding="utf-8"))["assets"]
    brak = [n for n in gdzie if not a[n].get("roblox_image")]
    for p in sorted(set().union(*gdzie.values())):
        t = open(p, encoding="utf-8", newline="").read()
        u = WZ.sub(lambda q: "rbxassetid://" + (a[q[1]].get("roblox_image") or q[1]), t)
        if u != t:
            open(p, "w", encoding="utf-8", newline="").write(u)
            print("numery wpisane:", os.path.relpath(p, C11))
    if brak:
        sys.exit("NIE WGRANO: " + ", ".join(brak))


if __name__ == "__main__":
    main()
