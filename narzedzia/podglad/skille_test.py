# -*- coding: utf-8 -*-
"""Próba skilli poza Studio: każdy strzał i każda obrona zagra całą scenę na boisku, z golem i z obroną, w każdej strefie.
python -B narzedzia/podglad/skille_test.py <folder poza repo> [--wszystkie] [--strzal lod,smok] [--obrona paszcza] [--czesc 1/2]
--strzal albo --obrona: tylko wymienione skille, z obydwoma wynikami; strona niepodana to wszystkie foldery z zrodla/pojedynek.
Błąd to wyjątek w kodzie, za mało kostek w puli albo barwa ustawiona na części z obrazkiem (w grze by jej nie było). Bez --wszystkie idzie tyle par, ile jest strzałów (każdy strzał i każda obrona co najmniej raz), zamiast wszystkich 660."""
import concurrent.futures as cf, itertools, os, subprocess, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.stdout.reconfigure(encoding="utf-8")
ATAKI, OBRONY = ("klebek", "smok", "zycia", "dzwiek", "czas", "zwykly", "lod", "grom", "pryzmat", "feniks", "skrzydla", "rozdymka", "mlot", "ufo", "planety", "midas", "lew", "otchlan", "kraken", "wir", "cien", "pixel", "pociag", "mech", "ksiezyc", "rydwan", "lotos", "geneza", "karty", "lustro", "szachy", "poludnie", "duchy", "smoki", "sen", "final", "bracia"), ("zwykla", "tytan", "twierdza", "fala", "paszcza", "dziura", "lawina", "ronin", "wrota", "dynia", "dzwon")
MIEJSCA, STREFY = ("0,28", "16,4", "-7,13", "20,-6"), ("trawa", "pustynia", "candy", "ocean", "wulkan", "kosmos", "lodowiec", "miasto", "olimp", "widmo", "smocza")
CZASY = "1.6 2.6 3.4 4.6 5.4 7 9 10.3 10.9 11.4 12.2 13.6 15".split()


def scena(q):
    i, (a, o, k), fol = q
    d = os.path.join(fol, "%s_%s_%s" % (a, o, k))
    r = subprocess.run([sys.executable, "-B", os.path.join(TU, "podglad_gry.py"), a, o, k, d, MIEJSCA[i % 4], *CZASY, "--roz", "320x148", "--kol", "7",
                        "--strefa", STREFY[i % len(STREFY)], "--nastroj", {"smok": "papier", "bracia": "szary"}.get(a, "noc")], capture_output=True, text=True, encoding="utf-8", errors="replace",
                       env=dict(os.environ, PYTHONUTF8="1"))
    w = r.stdout + r.stderr
    zle = sorted({x.strip()[:200] for x in w.splitlines() if x.startswith(("BLAD", "UWAGA", "Traceback")) or "zabrak" in x.lower()})
    if r.returncode and not zle:
        zle = ["kod %d: %s" % (r.returncode, w.strip()[-200:])]
    if not zle and not os.path.exists(os.path.join(d, "arkusz.jpg")):
        zle = ["nie ma arkusza"]
    return a, o, k, zle


def main():
    a, wybor = sys.argv[1:], {}
    for k, f in ("--strzal", "Ataki"), ("--obrona", "Obrony"):
        if k in a:
            i = a.index(k); wybor[f] = a[i + 1].split(","); del a[i:i + 2]
    a = [x for x in a if not x.startswith("--")]
    if not a:
        sys.exit(__doc__)
    if wybor:
        skille = lambda f: wybor.get(f) or sorted(os.listdir(os.path.join(TU, "..", "..", "zrodla", "pojedynek", f)))
        pary = list(itertools.product(skille("Ataki"), skille("Obrony"), ("Gol", "Obrona")))
    elif "--wszystkie" in sys.argv:
        pary = list(itertools.product(ATAKI, OBRONY, ("Gol", "Obrona")))
    else:
        pary = [(ATAKI[i % len(ATAKI)], OBRONY[i % len(OBRONY)], "Obrona" if (i + (i // len(OBRONY) if len(OBRONY) % 2 == 0 else 0)) % 2 else "Gol") for i in range(max(len(ATAKI), len(OBRONY)))]
        if "--czesc" in sys.argv:  # 1/2: co druga para, od pierwszej
            k, n = map(int, sys.argv[sys.argv.index("--czesc") + 1].split("/"))
            pary = pary[k - 1::n]
    zle = 0
    moduly = {f: {x: {n for n in os.listdir(os.path.join(TU, "..", "..", "zrodla", "pojedynek", f, x)) if n.endswith(".luau")} for x in os.listdir(os.path.join(TU, "..", "..", "zrodla", "pojedynek", f))} for f in ("Ataki", "Obrony")}
    for (at, x), (ob, y) in itertools.product(moduly["Ataki"].items(), moduly["Obrony"].items()):
        if x & y:  # Skladanka kładzie strzał i obronę w jednym folderze: przy tej samej nazwie jeden z nich dostaje cudzy moduł
            zle += 1
            print("ŹLE %s + %s: moduł o tej samej nazwie: %s" % (at, ob, ", ".join(sorted(x & y))))
    with cf.ThreadPoolExecutor(4) as ex:
        for at, ob, k, w in ex.map(scena, [(i, p, os.path.abspath(a[0])) for i, p in enumerate(pary)]):
            zle += bool(w)
            for x in w:
                print("ŹLE %s + %s (%s): %s" % (at, ob, k, x))
    print("skille: %d scen, złych %d | %s" % (len(pary), zle, "BŁĘDY" if zle else "WSZYSTKO DOBRZE"))
    sys.exit(1 if zle else 0)


if __name__ == "__main__":
    main()
