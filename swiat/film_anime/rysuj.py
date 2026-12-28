# -*- coding: utf-8 -*-
"""Rysuje sceny filmu anime (obraz_blender.py w Blenderze bez okna) i pilnuje wspólnego zamka, pamięci i liczby Blenderów.
PYTHONUTF8=1 python -B swiat/film_anime/rysuj.py <szkic|pelny> <id …|wszystko> [--klatki 0,24,60 | --co 6] [--od-nowa] [--wy folder] [--swiatlo zestaw]
→ robocze/film_anime/<szkic|pelny>/<id>/NNNN.png (gotowy obraz bez napisów: szkic 540 × 960, pełny 1080 × 1920) i NNNN_m.png (czerwony = postacie, zielony = piłka i efekty, niebieski = kreska)
Pomija klatki nowsze niż <id>.pkl; po zmianie wyglądu (obrobka.py, obraz_blender.py) trzeba dodać --od-nowa. --wy: próby do innego folderu, żeby nie ruszać gotowych; --swiatlo: próba innego zestawu świateł (z --wy)."""
import ctypes, json, os, subprocess, sys, tempfile, threading, time
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import odcinek as OD  # noqa: E402
import scenariusz as SC  # noqa: E402
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
DOM = OD.DOM
ROZ = {"szkic": (540, 960), "pelny": (1080, 1920)}
WARSTWY = getattr(SC, "WARSTWY", {})  # druga warstwa kadru: czas i światło sceny, do której należy
MIN_GB = 3.0  # tyle wolnej pamięci musi być, zanim ruszy Blender (sam bierze ok. 1,3)
KTO = "FILM-%d" % os.getpid()  # każdy proces osobno: przy jednej wspólnej nazwie autorzy scen nie czekali na siebie i ruszało po sześć Blenderów naraz
BEZ_OKNA = getattr(subprocess, "CREATE_NO_WINDOW", 0)


def wolne_gb():
    class M(ctypes.Structure):
        _fields_ = [("dl", ctypes.c_ulong), ("zajete", ctypes.c_ulong)] + [(n, ctypes.c_ulonglong) for n in ("cala", "wolna", "f1", "f2", "w1", "w2", "w3")]
    m = M(); m.dl = ctypes.sizeof(M); ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return min(m.wolna, m.f2) / 2**30  # RAM i pamięć razem z plikiem wymiany: gdy skończy się ta druga, padają programy obok


def ile_blenderow():
    r = subprocess.run(["tasklist", "/FI", "IMAGENAME eq blender.exe", "/FO", "CSV", "/NH"], capture_output=True, text=True, errors="replace", creationflags=BEZ_OKNA)
    return r.stdout.lower().count('"blender.exe"')


def zamek(co):
    return subprocess.run([sys.executable, "-B", os.path.join(KOR, "narzedzia", "zamek.py"), co, "blender", KTO], capture_output=True, text=True, encoding="utf-8", errors="replace").returncode == 0


def czekaj():  # aż będzie zamek, pamięć i najwyżej jeden cudzy Blender
    t = 0
    while True:
        g = wolne_gb()
        powod = "wolnej pamięci jest %.1f GB, potrzeba %.0f" % (g, MIN_GB) if g < MIN_GB else "działają już dwa Blendery" if ile_blenderow() >= 2 else "" if zamek("wez") else "Blendera używa ktoś inny"
        if not powod:
            return
        if t % 60 == 0:
            print("czekam:", powod, flush=True)
        time.sleep(5); t += 5


def zlecenie(jak, ids, klatki, co, od_nowa, wy, swiatlo=None):
    sceny = []
    for n in ids:
        s = SC.SCENY[WARSTWY.get(n, n)]; p = os.path.join(DOM, "sceny", n + ".pkl")
        if s["swiatlo"] is None:
            print(n, "to sama grafika, nie ma czego rysować"); continue
        if not os.path.exists(p):
            print("BRAK", p); continue
        fol = os.path.join(wy or os.path.join(DOM, jak), n); t = os.path.getmtime(p)
        kl = [f for f in (klatki if klatki is not None else range(0, s["n"], co)) if 0 <= f < s["n"]]
        gotowa = lambda f: all(os.path.exists(q) and os.path.getmtime(q) > t for q in (os.path.join(fol, "%04d%s.png" % (f, k)) for k in ("", "_m")))
        kl = kl if od_nowa else [f for f in kl if not gotowa(f)]
        if kl:
            sceny.append(dict(id=n, pkl=p, wy=fol, klatki=kl, od=s["od"], swiatlo=s["swiatlo"], ujecia=s["ujecia"], proba_swiatla=swiatlo))
    return dict(szer=ROZ[jak][0], wys=ROZ[jak][1], sceny=sceny)


def main():
    a = sys.argv[1:]
    od_nowa = "--od-nowa" in a; a = [x for x in a if x != "--od-nowa"]; ust = {"--klatki": None, "--co": "1", "--wy": None, "--swiatlo": None}
    for k in ust:
        if k in a:
            i = a.index(k); ust[k] = a[i + 1]; del a[i:i + 2]
    jak, ids = a[0], a[1:]
    if ids == ["wszystko"]:
        ids = [n for n in [*SC.KOLEJ, *WARSTWY] if os.path.exists(os.path.join(DOM, "sceny", n + ".pkl"))]
    z = zlecenie(jak, ids, [int(x) for x in ust["--klatki"].split(",")] if ust["--klatki"] else None, int(ust["--co"]), od_nowa, ust["--wy"], ust["--swiatlo"]); ile = sum(len(s["klatki"]) for s in z["sceny"])
    if not ile:
        print("wszystko już narysowane"); return 0
    czekaj(); t0 = time.time()
    with tempfile.NamedTemporaryFile("w", suffix=".json", prefix="anime_", delete=False, encoding="utf-8") as o:
        json.dump(z, o)
    p = subprocess.Popen([BL, "-b", "--factory-startup", "--gpu-backend", "vulkan", "-P", os.path.join(TU, "obraz_blender.py"), "--", o.name], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace",
                         creationflags=BEZ_OKNA | getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))

    def pilnuj():  # zamek wygasa po 6 minutach
        t = time.time()
        while p.poll() is None:
            time.sleep(1)
            if time.time() - t > 100:
                zamek("wez"); t = time.time()
    threading.Thread(target=pilnuj, daemon=True).start()
    try:
        for l in p.stdout:
            if l.strip() and not l.startswith(("Read prefs", "Blender 5", "Blender quit")):
                print(l.rstrip(), flush=True)
        kod = p.wait()
    finally:
        if p.poll() is None:
            p.terminate()
        os.remove(o.name); zamek("oddaj")
    print("%s: %d klatek, %.0f s" % ("GOTOWE" if kod == 0 else "BLAD (kod %d)" % kod, ile, time.time() - t0), flush=True)
    return kod


if __name__ == "__main__":
    sys.exit(main())
