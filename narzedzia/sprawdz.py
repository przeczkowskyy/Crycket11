# -*- coding: utf-8 -*-
"""Szybkie sprawdzenie całej gry poza Studio: kompilacja wszystkich plików .luau, a z „--testy” także testy serwera, ekranu, próby, kapsuły, skilli, budowy świata i chodzenia po wszystkich pasach (równolegle).
python -B narzedzia/sprawdz.py [--testy] [--tylko "ekran,skille"] [--bez-kompilacji] [folder gry]
  --tylko: same testy, których nazwa zaczyna się od któregoś z tych słów (gdy w nazwie jest przecinek, rozdziel je średnikiem: "kapsuła, późne;ekran"); najdłuższe części (kapsuła, zagrody) można puścić osobno, obok reszty
  --bez-kompilacji: gdy kompilacja idzie osobno, w tym samym czasie (same testy, bez 40 sekund czekania)
  --od-nowa: kompiluj wszystko; zwykle pliki o tej samej treści co przy ostatnim dobrym wyniku są pomijane (sumy w narzedzia/bin/kompilacja.json)
  --procesy 5: ile części naraz; na wolnym komputerze 7, obok grającego człowieka albo innych agentów 3"""
import concurrent.futures as cf, glob, hashlib, json, os, shutil, subprocess, sys, tempfile, time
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
        tylko = tuple(x.strip() for x in arg[i + 1].split(";" if ";" in arg[i + 1] else ","))
        del arg[i:i + 2]
    procesy = 5
    if "--procesy" in arg:
        i = arg.index("--procesy")
        procesy = int(arg[i + 1])
        del arg[i:i + 2]
    a = [x for x in arg if not x.startswith("--")]
    gra = os.path.abspath(a[0]) if a else os.path.dirname(TU)
    pl = []
    for d in () if "--bez-kompilacji" in arg else ("zrodla", "narzedzia", "swiat"):
        for k, ds, fs in os.walk(os.path.join(gra, d)):
            ds[:] = [x for x in ds if x not in ("bin", "__pycache__", "podglad_wyniki")]
            pl += [os.path.join(k, f) for f in fs if f.endswith(".luau")]
    t0 = time.time()
    PAM = os.path.join(TU, "bin", "kompilacja.json")
    prog = os.path.join(os.path.dirname(luau()), "luau-compile.exe")
    suma = lambda p, d: hashlib.sha1((d + "|%d|" % os.path.getsize(prog)).encode() + open(p, "rb").read()).hexdigest()  # d: czy to skrypt gry (tylko on ma granicę długości)
    sumy = {p: suma(p, str(os.sep + "zrodla" + os.sep in p)) for p in pl}
    try:
        dobre = set() if "--od-nowa" in arg else set(json.load(open(PAM, encoding="utf-8")))
    except (OSError, ValueError):
        dobre = set()
    with cf.ThreadPoolExecutor(8) as ex:
        nowe = [p for p in pl if sumy[p] not in dobre]
        zle = [(p, t) for p, ok, t in ex.map(kompiluj, nowe) if not ok]
    if pl:
        try:
            nowe_dobre = set(sumy.values()) - {sumy[p] for p, _ in zle}
            json.dump(sorted(nowe_dobre | (dobre if len(dobre) < 20000 else set())), open(PAM, "w", encoding="utf-8"))
        except OSError:
            pass
    for p, t in zle:
        print("BŁĄD", os.path.relpath(p, gra), t[:400])
    print("kompilacja: %d plików (nowych albo zmienionych %d), błędów %d (%.1f s)" % (len(pl), len(nowe), len(zle), time.time() - t0) if pl else "kompilacja: pominięta (--bez-kompilacji)")
    kod = 1 if zle else 0
    if "--testy" in arg or tylko:
        P = os.path.join(gra, "narzedzia")
        for d in glob.glob(os.path.join(tempfile.gettempdir(), "c11_testy_*")):  # foldery po nieudanych próbach zostają do obejrzenia przez dwie godziny
            if time.time() - os.path.getmtime(d) > 7200:
                shutil.rmtree(d, ignore_errors=True)
        tmp = tempfile.mkdtemp(prefix="c11_testy_")
        K_ = lambda f, *c: ["podglad/podglad_kapsuly.py", "--test", tmp + "/" + f] + list(c)
        prace = {"serwer i liczby": ["balans/uruchom.py", "testy"], "zakupy": ["balans/uruchom.py", "testy_zakupow"], "obrońcy": ["obroncy_test/stoi.py"], "ekran": ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "ekran_test.luau"), tmp + "/e"],
                 "ładowanie": ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "ekran_wczytywanie.luau"), tmp + "/w"],
                 **{"kapsuła, sceny %d" % i: K_("ks%d" % i, "sceny", "%d/9" % i) for i in range(1, 10)},
                 **{"kapsuła, klasy %d" % i: K_("kk%d" % i, "klasy", "%d/3" % i) for i in range(1, 4)},
                 **{"kapsuła, początek %d" % i: K_("kp%d" % i, "poczatek", "%d/2" % i) for i in (1, 2)},
                 "kapsuła, późne": K_("kz", "pozne"),
                 **{"kapsuła, popisy %d" % i: K_("ko%d" % i, "popisy", x) for i, x in enumerate(("trawa,pustynia,candy,ocean", "wulkan,kosmos,lodowiec,miasto", "olimp,widmo,smocza"), 1)},
                 **{"kapsuła, kadry " + x: K_("kd_" + x, "kadry", x) for x in ("trawa", "pustynia", "candy", "ocean", "wulkan", "kosmos", "lodowiec", "miasto", "olimp", "widmo", "smocza")},
                 **{"zagrody %d" % i: K_("kg%d" % i, "zagrody", "%d/3" % i) for i in (1, 2, 3)},
                 **{"zagrody, sekretne %d" % i: ["podglad/podglad_sekretow.py", "--test", tmp + "/kq%d" % i, str(i)] for i in (1, 2, 3)},
                 **{"skille %d" % i: ["podglad/skille_test.py", tmp + "/s%d" % i, "--czesc", "%d/4" % i] for i in range(1, 5)},
                 "tory piłki": ["podglad/tor_test.py"],
                 **{"tap %d" % i: ["podglad/test_tap.py", "--procesy", "1", "--czesc", "%d/4" % i] for i in range(1, 5)},
                 "dźwięk pojedynków": ["../swiat/strzaly_dzwiek/test_ogona.py"],
                 "dźwięk, zgranie ze sceną": ["../swiat/strzaly_dzwiek/test_gry.py"],
                 "dźwięk, klaskanie w takt": ["../swiat/muzyka_gry/test_klaskania.py"],
                 "świat": ["podglad/podglad_strefy.py", tmp + "/swiat.jpg", "trawa", "0,12,30:0,4.2,6", "--plac", "--obok", "pustynia,candy,ocean,wulkan,kosmos,lodowiec,miasto,olimp,widmo,smocza", "--roz", "320x148"],
                 "pasy": ["podglad/pasy_test.py", tmp + "/pasy"],
                 **{"notatnik %d" % i: ["podglad/podglad_notatnik.py", "--test", "--czesc", "%d/3" % i] for i in range(1, 4)}}
        if os.path.exists(os.path.join(P, "podglad", "proba_test.luau")):
            prace["próba"] = ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "proba_test.luau"), tmp + "/p"]
        prace["sklep"] = ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "sklep_test.luau"), tmp + "/sk"]
        prace["muzyka"] = ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "muzyka_test.luau"), tmp + "/mu"]
        prace["muzyka, pliki"] = ["../swiat/muzyka_gry/test_plikow.py"]
        prace["kula"] = ["podglad/podglad_kuli.py", "--test", tmp + "/ku"]
        prace["samouczek"] = ["podglad/podglad_ekranu.py", os.path.join(P, "podglad", "samouczek_test.luau"), tmp + "/sa"]
        prace["przewodnik"] = ["podglad/podglad_przewodnika.py", "--test", tmp + "/pr"]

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
        with cf.ThreadPoolExecutor(procesy) as ex:
            for n, k, o, t in ex.map(test, prace.items()):
                w = [x for x in o.splitlines() if x.strip()]
                print("== %s (kod %d, %.0f s): %s" % (n, k, t, " | ".join(w[-3:])[:600]), flush=True)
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
