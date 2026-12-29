# -*- coding: utf-8 -*-
"""Film MP4 ze skilla na boisku w tempie gry (Tempo.luau), poza Studio: klatki z podglad_gry.py liczone w kilku kawałkach czasu naraz (--procesy, domyślnie 4). Bez dźwięku, poświaty i świateł.
python -B narzedzia/podglad/film_skilla.py <atak> <obrona> <Gol|Obrona> <folder roboczy poza repo> <x,z gracza> <film.mp4> [--roz 1920x1080] [--film 1280x720] [--kl 30] [--strefa trawa] [--nastroj noc] [--procesy 4]"""
import concurrent.futures as cf, glob, os, re, shutil, subprocess, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
sys.stdout.reconfigure(encoding="utf-8")
import podglad as P  # noqa: E402
NISKI = getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0)


def czasy(atak, obrona, kon, fol, kl):  # chwile sceny dla kolejnych klatek filmu; po golu gra przechodzi do kapsuły na SPOKOJ
    p, d = os.path.join(fol, "_t.luau"), os.path.join(fol, "_t.txt")
    s = P.sklej(atak, obrona, kon, "") + '\nlocal T = require({ _mod = "Tempo" })\nlocal kon = %s\nfor i = 0, math.floor(kon * %d) do print(("CZAS %%.4f"):format(T.scena(i / %d))) end' % (
        "T.SPOKOJ + 0.25" if kon == "Gol" else "T.KONIEC", kl, kl)
    open(p, "w", encoding="utf-8", newline="\n").write(s)
    b = P.luau(p, d)
    if b:
        sys.exit("BLAD " + b[:800])
    return re.findall(r"CZAS ([\d.]+)", open(d, encoding="utf-8").read())


def main():
    a, op = sys.argv[1:], {"--roz": "1920x1080", "--film": "1280x720", "--kl": "30", "--strefa": "trawa", "--nastroj": "noc", "--procesy": "4"}
    for k in op:
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    atak, obrona, kon, fol, xz, film = a
    fol, kl = os.path.abspath(fol), int(op["--kl"])
    os.makedirs(fol, exist_ok=True)
    t = czasy(atak, obrona, kon, fol, kl)
    n = 14
    kaw = [t[i:i + n] for i in range(0, len(t), n)]

    def licz(q):
        i, cz = q
        d = os.path.join(fol, "k%02d" % i)
        shutil.rmtree(d, ignore_errors=True)
        # podglad_gry.py nazywa klatki po setnych sekundy: osobne foldery i osobny proces na kawałek
        kod = "import sys, os; sys.path.insert(0, %r); import podglad_gry as G; os.remove = lambda f: None; sys.argv = ['x'] + %r; G.main()" % (TU, [atak, obrona, kon, d, xz, *cz, "--roz", op["--roz"], "--kol", "7", "--strefa", op["--strefa"], "--nastroj", op["--nastroj"]])
        r = subprocess.run([sys.executable, "-B", "-c", kod], capture_output=True, text=True, encoding="utf-8", errors="replace", env=dict(os.environ, PYTHONUTF8="1"), creationflags=NISKI)
        w = sorted(glob.glob(os.path.join(d, "k*.ppm")))
        zle = [x for x in (r.stdout + r.stderr).splitlines() if x.startswith(("BLAD", "UWAGA", "Traceback")) or "zabrak" in x.lower()]
        print("kawałek %d/%d" % (i + 1, len(kaw)), *zle, flush=True)
        if len(w) != len(cz):
            print("BLAD: kawałek %d ma %d klatek zamiast %d" % (i + 1, len(w), len(cz)), flush=True)
        return w
    with cf.ThreadPoolExecutor(int(op["--procesy"])) as ex:
        kl_ = [x for w in ex.map(licz, enumerate(kaw)) for x in w]
    if len(kl_) != len(t):
        sys.exit("brak klatek: jest %d, ma być %d" % (len(kl_), len(t)))
    sz, wy = op["--film"].split("x")
    f = ",fade=t=out:st=%.2f:d=0.2" % (len(kl_) / kl - 0.2) if kon == "Gol" else ""
    # klatki idą strumieniem ze stałym tempem; przez listę „concat” ffmpeg czytał obrazki jako 25 kl./s i co szósta się powtarzała
    p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "image2pipe", "-c:v", "ppm", "-framerate", str(kl), "-i", "-", "-vf", "scale=%s:%s:flags=lanczos%s,format=yuv420p" % (sz, wy, f),
                          "-c:v", "libx264", "-preset", "slow", "-crf", "16", "-movflags", "+faststart", film], stdin=subprocess.PIPE, stderr=subprocess.PIPE, creationflags=NISKI)
    for x in kl_:
        with open(x, "rb") as o:
            shutil.copyfileobj(o, p.stdin)
    p.stdin.close()
    blad = p.stderr.read().decode("utf-8", "replace")
    p.wait()
    print(blad, "klatek", len(kl_), "film", film, os.path.exists(film) and os.path.getsize(film))


if __name__ == "__main__":
    main()
