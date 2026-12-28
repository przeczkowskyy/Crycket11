# -*- coding: utf-8 -*-
"""Obrazki i warstwy sklepu za Robux: bryły (numpy) → światło (Blender, z zamkiem) → piksele → swiat/sklep_baner/obrazki/*.png (jeden piksel pliku = jeden piksel rysunku).
PYTHONUTF8=1 python -B swiat/sklep_baner/zrob.py [ikony] [filmy] [banery] [--tylko nazwa,nazwa] [--bez-blendera]
Bryły i surowe obrazy Blendera leżą w podglad/ (poza gitem). Atlasy i tabelę AtlasSklep2.luau składa potem narzedzia/mix/ui_sklep2.py, które Blendera nie potrzebuje.
Zamek Blendera (C11_KTO, domyślnie GRAFIKI) bierze i oddaje sam."""
import hashlib, os, subprocess, sys, time
import numpy as np
from PIL import Image
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
C11 = os.path.dirname(os.path.dirname(TU))
ROB, OBR = os.path.join(TU, "podglad", "bryly"), os.path.join(TU, "obrazki")
BLENDER = r"C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"
KTO = os.environ.get("C11_KTO", "GRAFIKI")


def zamek(co):
    return subprocess.run([sys.executable, "-B", os.path.join(C11, "narzedzia", "zamek.py"), co, "blender", KTO], cwd=C11).returncode


def swiatlo(nazwy, folder=ROB):
    """liczy w Blenderze tylko te bryły, które się zmieniły"""
    def odcisk(n):
        z = np.load(os.path.join(folder, n + ".npz"))
        h = hashlib.md5(open(os.path.join(TU, "scena.py"), "rb").read())
        for q in ("v", "dl", "W", "H", "k", "skala", "x0", "y0"):
            h.update(np.ascontiguousarray(z[q]).tobytes())
        return h.hexdigest()
    do = []
    for n in nazwy:
        p, o = os.path.join(folder, n + ".md5"), odcisk(n)
        if not (os.path.exists(p) and open(p).read() == o and os.path.exists(os.path.join(folder, n + "_sw.png"))):
            do.append((n, p, o))
    if not do:
        return print("Blender: nic nowego")
    for i in range(0, len(do), 60):  # po kawałku, bo na Blendera czekają inni
        cz = do[i:i + 60]
        for proba in range(30):
            if zamek("wez") == 0:
                break
            time.sleep(15)
        else:
            sys.exit("Blender zajęty")
        try:
            r = subprocess.run([BLENDER, "-b", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", folder] + [n for n, _, _ in cz], capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=900)
        finally:
            zamek("oddaj")
        g = [l for l in r.stdout.splitlines() if "GOTOWE" in l or "procesor:" in l or "Error" in l or "Traceback" in l]
        print("\n".join(g) or r.stdout[-1500:] + r.stderr[-1500:])
        if not any("GOTOWE" in l for l in g):
            print(r.stderr[-3000:])
            sys.exit(1)
        for n, p, o in cz:
            open(p, "w").write(o)


def zapisz(nazwa, o):
    os.makedirs(OBR, exist_ok=True)
    Image.fromarray(o).save(os.path.join(OBR, nazwa + ".png"), optimize=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    tylko = a[a.index("--tylko") + 1].split(",") if "--tylko" in a else None
    for modul in ("ikony", "filmy", "banery"):
        if modul in a or not any(q in a for q in ("ikony", "filmy", "banery")):
            m = __import__(modul)
            m.zrob(tylko, "--bez-blendera" in a)
