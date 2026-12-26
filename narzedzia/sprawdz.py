# -*- coding: utf-8 -*-
"""Szybkie sprawdzenie całej gry poza Studio: kompilacja wszystkich plików .luau, a z „--testy” także testy serwera, ekranu, próby, kapsuły, skilli, budowy świata i chodzenia po wszystkich pasach (równolegle).
python -B narzedzia/sprawdz.py [--testy] [--tylko "ekran,skille"] [folder gry]
  --tylko: same testy, których nazwa zaczyna się od któregoś z tych słów; najdłuższe części (kapsuła, zagrody) można puścić osobno, obok reszty"""
import concurrent.futures as cf, glob, os, shutil, subprocess, sys, tempfile, time
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
from gdzie_luau import luau  # noqa: E402
sys.stdout.reconfigure(encoding="utf-8")
NISKI = {"creationflags": 0x4000} if os.name == "nt" else {}  # niższy priorytet: obok ktoś może grać


def kompiluj(p):
    k = os.path.join(os.path.dirname(luau()), "luau-compile.exe")
    dl = len(open(p, encoding="utf-8").read())
    if dl >= 199000 and os.sep + "zrodla" + os.sep in p:
        return p, False, "plik ma %d znaków, a skrypt w Roblox może mieć najwyżej 199 999" % dl
    r = subprocess.run([k, "--null", p], capture_output=True, text=True, encoding="utf-8", errors="replace", **NISKI)
    return p, r.returncode == 0 and not r.stderr.strip(), (r.stdout + r.stderr).strip()


def main():
    arg, tylko = sys.argv[1:], None
    if "--tylko" in arg:
        i = arg.index("--tylko")
        tylko = tuple(x.strip() for x in arg[i + 1].split(","))
        del arg[i:i + 2]
    a = [x for x in arg if not x.startswith("--")]
    gra = os.path.abspath(a[0]) if a else os.path.dirname(TU)
    pl = []
    for d in ("zrodla", "narzedzia", "swiat"):
        for k, ds, fs in os.walk(os.path.join(gra, d)):
            ds[:] = [x for x in ds if x not in ("bin", "__pycache__", "podglad_wyniki")]
            pl += [os.path.join(k, f) for f in fs if f.endswith(".luau")]
    t0 = time.time()
    with cf.ThreadPoolExecutor(8) as ex:
        zle = [(p, t) for p, ok, t in ex.map(kompiluj, pl) if not ok]
    for p, t in zle:
        print("BŁĄD", os.path.relpath(p, gra), t[:400])
    print("kompilacja: %d plików, błędów %d (%.1f s)" % (len(pl), len(zle), time.time() - t0))
    kod = 1 if zle else 0
    if "--testy" in arg or tylko:
        P = os.path.join(gra, "narzedzia")
        for d in glob.glob(os.path.join(tempfile.gettempdir(), "c11_testy_*")):  # foldery po nieudanych próbach zostają do obejrzenia przez dwie godziny
            if time.time() - os.path.getmtime(d) > 7200:
                shutil.rmtree(d, ignore_errors=True)
        tmp = tempfile.mkdtemp(prefix="c11_testy_")
        prace = {"serwer i liczby": ["balans/uruchom.py", "testy"], "zakupy": ["balans/uruchom.py", "testy_zakupow"], "ekran": ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "ekran_test.luau"), tmp + "/e"],
                 "ładowanie": ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "ekran_wczytywanie.luau"), tmp + "/w"],
                 "kapsuła, sceny 1": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k1", "sceny", "1/4"], "kapsuła, sceny 2": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k5", "sceny", "2/4"],
                 "kapsuła, sceny 3": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k10", "sceny", "3/4"], "kapsuła, sceny 4": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k11", "sceny", "4/4"],
                 "kapsuła, późne": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k6", "pozne"], "kapsuła, początek": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k2", "poczatek"],
                 "kapsuła, klasy 1": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k7", "klasy", "1/2"], "kapsuła, klasy 2": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k12", "klasy", "2/2"],
                 "kapsuła, kadry 1": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k4", "kadry", "trawa,pustynia,candy"], "kapsuła, kadry 2": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k8", "kadry", "ocean,wulkan,kosmos"], "kapsuła, kadry 3": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k9", "kadry", "lodowiec,miasto,olimp"],
                 "kapsuła, popisy 1": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k13", "popisy", "lodowiec,miasto,olimp"], "kapsuła, popisy 2": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k14", "popisy", "trawa,pustynia,candy,ocean,wulkan,kosmos"],
                 "zagrody": ["podglad/podglad_kapsuly.py", "--test", tmp + "/k3", "zagrody"],
                 "skille 1": ["podglad/skille_test.py", tmp + "/s", "--czesc", "1/2"], "skille 2": ["podglad/skille_test.py", tmp + "/s2", "--czesc", "2/2"],
                 "dźwięk pojedynków": ["../swiat/strzaly_dzwiek/test_ogona.py"],
                 "dźwięk, zgranie ze sceną": ["../swiat/strzaly_dzwiek/test_gry.py"],
                 "świat": ["podglad/podglad_strefy.py", tmp + "/swiat.jpg", "trawa", "0,12,30:0,4.2,6", "--plac", "--obok", "pustynia,candy,ocean,wulkan,kosmos,lodowiec,miasto,olimp", "--roz", "320x148"],
                 "pasy": ["podglad/pasy_test.py", tmp + "/pasy"],
                 "notatnik": ["podglad/podglad_notatnik.py", "--test"]}
        if os.path.exists(os.path.join(P, "podglad", "proba_test.luau")):
            prace["próba"] = ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "proba_test.luau"), tmp + "/p"]
        prace["sklep"] = ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "sklep_test.luau"), tmp + "/sk"]

        if tylko:
            prace = {n: c for n, c in prace.items() if n.startswith(tylko)}

        def test(q):
            n, c = q
            t = time.time()
            for f in c:
                if f.startswith(tmp) and not f.endswith(".jpg"):
                    os.makedirs(f, exist_ok=True)
            r = subprocess.run([sys.executable, "-B", os.path.join(P, c[0])] + c[1:], capture_output=True, text=True, encoding="utf-8", errors="replace", env=dict(os.environ, PYTHONUTF8="1", LUAU=luau()), **NISKI)
            return n, r.returncode, (r.stdout + r.stderr).strip(), time.time() - t
        with cf.ThreadPoolExecutor(5) as ex:
            for n, k, o, t in ex.map(test, prace.items()):
                w = [x for x in o.splitlines() if x.strip()]
                print("== %s (kod %d, %.0f s): %s" % (n, k, t, " | ".join(w[-3:])[:600]))
                if k:
                    kod = 1
                    for x in [x for x in w if x.startswith(("BLAD", "BŁĄD", "ŹLE", "Traceback"))][:8]:
                        print("   ", x[:300])
        if kod:
            print("pliki prób:", tmp)
        else:
            shutil.rmtree(tmp, ignore_errors=True)
    sys.exit(kod)


if __name__ == "__main__":
    main()
