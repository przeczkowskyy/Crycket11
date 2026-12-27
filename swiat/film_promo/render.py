# -*- coding: utf-8 -*-
"""Rysuje sceny filmu w Blenderze kawałkami i pilnuje wspólnego zamka (narzedzia/zamek.py).
PYTHONUTF8=1 python -B swiat/film_promo/render.py <szkic|pelny> <pion|poziom|oba> [scena[:od-do] …] [--co 1] [--brak]     --brak: tylko klatki, których jeszcze nie ma"""
import ctypes, os, subprocess, sys, time
TU = os.path.dirname(os.path.abspath(__file__))
KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU)
import plan  # noqa: E402
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
KAWALEK = {"szkic": 400, "pelny": 60}


MIN_GB = 5.0  # tyle pamięci ma być wolne, zanim ruszy Blender (obok działają gra i inne programy)


def wolne_gb():
    class M(ctypes.Structure):
        _fields_ = [("dl", ctypes.c_ulong), ("zajete", ctypes.c_ulong)] + [(n, ctypes.c_ulonglong) for n in ("cala", "wolna", "f1", "f2", "w1", "w2", "w3")]
    m = M(); m.dl = ctypes.sizeof(M); ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return m.wolna / 2**30


def czekaj_na_pamiec():
    t = 0
    while wolne_gb() < MIN_GB:
        if t % 300 == 0:
            print("czekam na pamięć: wolne %.1f GB, potrzeba %.1f" % (wolne_gb(), MIN_GB), flush=True)
        time.sleep(10); t += 10


def zamek(co):
    return subprocess.run([sys.executable, "-B", os.path.join(KOR, "narzedzia", "zamek.py"), co, "blender", "FILM"], capture_output=True, text=True, encoding="utf-8").returncode == 0


def main():
    a = sys.argv[1:]
    brak = "--brak" in a
    a = [x for x in a if x != "--brak"]
    co = 1
    if "--co" in a:
        i = a.index("--co"); co = int(a[i + 1]); del a[i:i + 2]
    jak, wer = a[0], ["pion", "poziom"] if a[1] == "oba" else [a[1]]
    blad = 0
    for w in wer:
        for s in a[2:] or plan.KOLEJ:
            s, _, z = s.partition(":")
            fol = os.path.join(KOR, "robocze", "film_promo", "klatki2" if jak == "pelny" else "szkic2", w, s)
            od, do = map(int, z.split("-")) if z else (0, plan.SCENY[s]["n"])
            for x in range(od, do, KAWALEK[jak]):
                y = min(do, x + KAWALEK[jak])
                if brak:
                    ma = [os.path.exists(os.path.join(fol, "%04d.png" % f)) for f in range(x, y)]
                    if all(ma):
                        continue
                    x += ma.index(False)
                czekaj_na_pamiec()
                while not zamek("wez"):
                    time.sleep(3)
                p = subprocess.Popen([BL, "-b", "-t", "3", "--factory-startup", "-P", os.path.join(TU, "scena_blender.py"), "--", s, w, jak, str(x), str(y), str(co)],
                                     stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace", creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
                t, ogon = time.time(), []
                for l in p.stdout:
                    if l.startswith(("ZBUD", "KLATKI", "BRAK", "pomin", "poświ", "Traceback", "Error", "  File", "Runtime", "Type", "Attr", "Key", "Name", "Value", "Index")):
                        print(l.rstrip(), flush=True)
                    if time.time() - t > 120:  # zamek wygasa po 6 minutach
                        zamek("wez"); t = time.time()
                p.wait()
                blad |= p.returncode
                zamek("oddaj")
    sys.exit(blad)


if __name__ == "__main__":
    main()
