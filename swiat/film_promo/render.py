# -*- coding: utf-8 -*-
"""Rysuje sceny filmu w Blenderze kawałkami i pilnuje wspólnego zamka (narzedzia/zamek.py), pamięci i dysku.
PYTHONUTF8=1 python -B swiat/film_promo/render.py <szkic|pelny> <pion|poziom|oba> [scena[:od-do | :8,18,30] …] [--co 1] [--brak] [--ile 1]
--brak: tylko klatki, których jeszcze nie ma (tak wznawia się przerwane rysowanie);  --ile: ile Blenderów naraz, o ile starczy pamięci
Gdy wolnej pamięci jest mniej niż 2 GB albo dysku mniej niż 15 GB, Blender kończy bieżącą klatkę, a program wychodzi z kodem 7."""
import ctypes, os, shutil, subprocess, sys, threading, time
TU = os.path.dirname(os.path.abspath(__file__))
KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU)
import plan  # noqa: E402
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
DOM = os.path.join(KOR, "robocze", "film_promo")
STOJ = os.path.join(DOM, "STOJ")  # ten plik zatrzymuje Blendera po bieżącej klatce
KAWALEK = {"szkic": 400, "pelny": 60}
MIN_GB, MIN_DYSK = 2.0, 15.0  # poniżej tego rysowanie staje
BLENDER_GB = float(os.environ.get("BLENDER_GB", "1.2"))  # tyle bierze jeden Blender (zmierzone; pokazuje to też każdy kawałek na końcu)


def wolne_gb():
    class M(ctypes.Structure):
        _fields_ = [("dl", ctypes.c_ulong), ("zajete", ctypes.c_ulong)] + [(n, ctypes.c_ulonglong) for n in ("cala", "wolna", "f1", "f2", "w1", "w2", "w3")]
    m = M(); m.dl = ctypes.sizeof(M); ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return m.wolna / 2**30


def pamiec_gb(p):  # ile pamięci zajmuje teraz ten proces: (w pamięci, wszystkiego)
    class C(ctypes.Structure):
        _fields_ = [("cb", ctypes.c_ulong), ("bledy", ctypes.c_ulong)] + [(n, ctypes.c_size_t) for n in ("szczyt", "teraz", "a", "b", "c", "d", "strony", "szczyt_stron", "prywatne")]
    c = C(); c.cb = ctypes.sizeof(C)
    f = ctypes.windll.kernel32.K32GetProcessMemoryInfo; f.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_ulong]
    return (c.teraz / 2**30, c.prywatne / 2**30) if f(int(p._handle), ctypes.byref(c), c.cb) else (0, 0)


def zamek(co):
    return subprocess.run([sys.executable, "-B", os.path.join(KOR, "narzedzia", "zamek.py"), co, "blender", "FILM"], capture_output=True, text=True, encoding="utf-8").returncode == 0


def kawalki(jak, wer, sceny, co, brak):  # → (scena, wersja, klatki)
    for w in wer:
        for s in sceny:
            s, _, z = s.partition(":")
            fol = os.path.join(DOM, "klatki2" if jak == "pelny" else "szkic2", w, s)
            if "-" in z or not z:
                od, do = map(int, z.split("-")) if z else (0, plan.SCENY[s]["n"])
                kl = list(range(od, do, co))
            else:
                kl = [int(x) for x in z.split(",")]
            if brak:
                kl = [f for f in kl if not os.path.exists(os.path.join(fol, "%04d.png" % f))]
            for i in range(0, len(kl), KAWALEK[jak]):
                yield s, w, kl[i:i + KAWALEK[jak]]


class Praca:  # jeden Blender z jednym kawałkiem
    def __init__(self, jak, s, w, kl):
        self.opis, self.kl, self.szczyt, self.t = "%s %s %d–%d" % (w, s, kl[0], kl[-1]), kl, (0, 0), time.time()
        self.p = subprocess.Popen([BL, "-b", "-t", "3", "--factory-startup", "-P", os.path.join(TU, "scena_blender.py"), "--", s, w, jak, ",".join(map(str, kl))],
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace", creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
        self.w = threading.Thread(target=self.czytaj, daemon=True); self.w.start()

    def czytaj(self):
        for l in self.p.stdout:
            if l.startswith(("ZBUD", "KLATKI", "STOP", "BRAK", "pomin", "poświ", "Traceback", "Error", "  File", "Runtime", "Type", "Attr", "Key", "Name", "Value", "Index")):
                print(l.rstrip(), flush=True)

    def mierz(self):
        a = pamiec_gb(self.p); self.szczyt = (max(self.szczyt[0], a[0]), max(self.szczyt[1], a[1]))


def main():
    a = sys.argv[1:]
    brak = "--brak" in a
    a = [x for x in a if x != "--brak"]
    ust = {"--co": 1, "--ile": 1}
    for k in ust:
        if k in a:
            i = a.index(k); ust[k] = int(a[i + 1]); del a[i:i + 2]
    jak, wer = a[0], ["pion", "poziom"] if a[1] == "oba" else [a[1]]
    if os.path.exists(STOJ):
        os.remove(STOJ)
    reszta = list(kawalki(jak, wer, a[2:] or plan.KOLEJ, ust["--co"], brak))
    ile, zrobione, t0 = sum(len(k) for *_, k in reszta), 0, time.time()
    print("do narysowania: %d klatek w %d kawałkach" % (ile, len(reszta)), flush=True)
    praca, blad, stop, zam, czeka = [], 0, "", 0, 0
    while reszta or praca:
        for q in praca[:]:
            q.mierz()
            if q.p.poll() is not None:
                q.w.join(10); praca.remove(q); blad |= q.p.returncode; zrobione += len(q.kl)
                print("%s gotowe, %.1f min, pamięć %.1f GB (razem z odłożoną %.1f); zrobione %d z %d, zostało ok. %.0f min" % (q.opis, (time.time() - q.t) / 60, *q.szczyt, zrobione, ile, (time.time() - t0) / 60 / zrobione * (ile - zrobione)), flush=True)
        if praca and time.time() - zam > 100:  # zamek wygasa po 6 minutach
            zamek("wez"); zam = time.time()
        g, dysk = wolne_gb(), shutil.disk_usage(DOM).free / 2**30
        if not stop and (praca and g < MIN_GB or dysk < MIN_DYSK):
            stop = "wolna pamięć %.1f GB, dysk %.0f GB" % (g, dysk); open(STOJ, "w").close(); print("STOP po bieżącej klatce:", stop, flush=True)
        if stop:
            if not praca:
                break
        elif reszta and len(praca) < ust["--ile"]:
            if g < MIN_GB + BLENDER_GB:
                if not praca and czeka % 300 == 0:
                    print("czekam na pamięć: wolne %.1f GB, potrzeba %.1f" % (g, MIN_GB + BLENDER_GB), flush=True)
                czeka += 1
            elif praca or zamek("wez"):
                if not praca:
                    zam = time.time()
                praca.append(Praca(jak, *reszta.pop(0))); time.sleep(20 if ust["--ile"] > 1 else 0)  # następny dopiero, gdy widać, ile wziął ten
        time.sleep(1)
    zamek("oddaj")
    if os.path.exists(STOJ):
        os.remove(STOJ)
    print("KONIEC: %d z %d klatek w %.0f min%s" % (zrobione, ile, (time.time() - t0) / 60, "; przerwane: " + stop if stop else ""), flush=True)
    sys.exit(7 if stop else blad)


if __name__ == "__main__":
    main()
