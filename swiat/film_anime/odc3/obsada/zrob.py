# -*- coding: utf-8 -*-
"""Buduje całą obsadę odcinka 3 albo tylko podane pliki, jeden po drugim: PYTHONUTF8=1 python -B swiat/film_anime/odc3/obsada/zrob.py [urzednik druzyna …] [--sprawdz] </dev/null
Generatory: urzednik (urzednik, urzednik_kosmos, mandarynka), dziewiatka, druzyna (pisklak, mama, tata, goryl, golab, pajeczyca: modele z odcinków 1 i 2 z nowymi minami i koszulkami), koszulki (nakładki kotka),
rekwizyty (formularz, pieczątka, tablica łapek, szalik, koszulki, puchar, zegar), buzia_kota (nakładki pyszczka; powieki, spojrzenia, cień i ciche usta kotka robi ../aktorzy_obsada.luau.txt z danych modelu).
Każdy model podmienia się jednym ruchem, więc sceny mogą się w tym czasie liczyć. --sprawdz: buduje do folderu tymczasowego i tylko porównuje z gotowymi. Podgląd: ODC=3 python -B swiat/film_anime/obsada/obejrzyj.py <wynik.jpg> <kto…>"""
import filecmp, os, subprocess, sys, tempfile

TU = os.path.dirname(os.path.abspath(__file__))
KTO = ("urzednik", "dziewiatka", "druzyna", "koszulki", "rekwizyty", "buzia_kota")


def main():
    spr = "--sprawdz" in sys.argv
    lista = [a for a in sys.argv[1:] if not a.startswith("--")] or list(KTO)
    obce = [a for a in lista if a not in KTO]
    if obce:
        print("nie znam:", *obce, "| są:", *KTO); return 1
    env = dict(os.environ, PYTHONUTF8="1")
    with tempfile.TemporaryDirectory() as tmp:
        if spr:
            env["OBSADA_PROBA"] = tmp
        zle = 0
        for n in lista:
            w = subprocess.run([sys.executable, "-B", os.path.join(TU, n + ".py")], env=env, stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
            print(w.stdout.rstrip() if w.returncode == 0 else "BLAD %s\n%s" % (n, w.stderr[-1500:]), flush=True); zle += w.returncode != 0
        if spr:
            for f in sorted(os.listdir(tmp)):
                g = os.path.join(TU, f)
                ten = os.path.exists(g) and filecmp.cmp(os.path.join(tmp, f), g, shallow=False)
                zle += not ten
                print("%-28s %s" % (f, "taki sam" if ten else "INNY niż gotowy" if os.path.exists(g) else "NIE MA gotowego"))
    print("razem:", "wszystko dobrze" if not zle else "%d do poprawki" % zle)
    return 1 if zle else 0


if __name__ == "__main__":
    sys.exit(main())
