# -*- coding: utf-8 -*-
"""Film z gry poza Studio: otwieranie Molten Notebook, z którego wypada BUTTERFLY EFFECT. Obraz to klatki podglądu (narzedzia/podglad/podglad_notatnik.py), dźwięk gra prawdziwy klient/Dzwiek.luau na nagraniach z assets/audio/arkusz.
PYTHONUTF8=1 python -B swiat/skrzydla_drop/film_gra.py [<plik.mp4>] [--od 6.2] [--do 15.8] [--roz 1280x720] [--bez-obrazu]     → robocze/motyl/drop/drop_gra.mp4 i plansza 12 klatek
Jeden proces naraz, ok. 5 minut. --bez-obrazu: podmienia tylko dźwięk w gotowym filmie."""
import io, os, re, shutil, subprocess, sys, tempfile, time
from contextlib import redirect_stdout
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, os.path.join(KOR, "narzedzia", "podglad"))
import numpy as np  # noqa: E402
import podglad_notatnik as N  # noqa: E402
import dzwiek_notatnik as D  # noqa: E402
NOTES, SKILL, FPS, PORCJA = "notes5", "skrzydla", 30, 36
ARK = os.path.join(KOR, "assets", "audio", "arkusz")


def nagrania():  # numer nagrania w Roblox → próbki tego samego pliku z dysku; do tego dźwięki wbudowane
    w = D.pliki()
    for nr, plik in re.findall(r'^local \w+ = "(rbxassetid://\d+)" -- (.*)$', open(os.path.join(KOR, "zrodla", "klient", "Dzwiek.luau"), encoding="utf-8").read(), re.M):
        m = re.search(r"\w+\.ogg", plik)
        p = os.path.join(ARK, m[0] if m else "kotki_komplet.ogg")
        r = subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-ac", "1", "-ar", str(D.HZ), "-f", "f32le", "-"], capture_output=True)
        w[nr] = np.frombuffer(r.stdout, "<f4")
    return {k: x * 0.55 for k, x in w.items()}  # zapas, żeby suma nie przekraczała skali; głośność wraca w ostatnim kroku


def dzwiek(fol, od, do):  # → plik wav od pierwszej do ostatniej klatki filmu
    b = io.StringIO()
    with redirect_stdout(b):
        N.rob(os.path.join(fol, "d"), NOTES, "zwykly", SKILL, [do], szer=64, wys=36, bez_ui=True, wszystko=True)
    z = [l.split("|")[1:] for l in b.getvalue().splitlines() if l.startswith("DZWIEK|")]
    D.miks(fol, "calosc", [(float(t), "notatnik", co, k, i) for t, co, k, i in z], nagrania())
    wy = os.path.join(fol, "dzwiek.wav")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", "%.3f" % od, "-i", os.path.join(fol, "calosc.wav"), "-t", "%.3f" % (do - od), "-af", "afade=t=in:d=0.15,afade=t=out:st=%.2f:d=0.5,volume=1.6,alimiter=limit=0.89" % (do - od - 0.5), wy], check=True)
    return wy


def main():
    a, ust = sys.argv[1:], {"--od": "6.2", "--do": "15.8", "--roz": "1280x720"}
    for k in ust:
        if k in a:
            i = a.index(k); ust[k] = a[i + 1]; del a[i:i + 2]
    bez = "--bez-obrazu" in a
    a = [x for x in a if x != "--bez-obrazu"]
    wy = a[0] if a else os.path.join(KOR, "robocze", "motyl", "drop", "drop_gra.mp4")
    od, do = float(ust["--od"]), float(ust["--do"]); sz, wys = map(int, ust["--roz"].split("x"))
    fol = tempfile.mkdtemp(prefix="drop_gra_"); t0 = time.time()
    try:
        obraz = os.path.join(fol, "obraz.mp4")
        if bez:
            shutil.copyfile(wy, obraz)
        else:
            czasy = [od + i / FPS for i in range(int(round((do - od) * FPS)))]
            p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (sz, wys), "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-crf", "17", "-preset", "medium", "-pix_fmt", "yuv420p", obraz], stdin=subprocess.PIPE)
            wzor = [7.05, 7.30, 7.62, 7.86, 8.10, 8.45, 8.80, 9.02, 9.40, 9.80, 10.98, 14.72]; kadry = {}
            for i in range(0, len(czasy), PORCJA):
                for c, x in N.rob(os.path.join(fol, "k"), NOTES, "zwykly", SKILL, czasy[i:i + PORCJA], szer=sz, wys=wys, cicho=True):
                    p.stdin.write(x.tobytes())
                    for w in wzor:
                        if abs(c - w) < 0.5 / FPS + 1e-6 and w not in kadry:
                            kadry[w] = (c, x.copy())
                print("%d z %d klatek, %.0f s" % (min(len(czasy), i + PORCJA), len(czasy), time.time() - t0), flush=True)
            p.stdin.close(); p.wait()
            N.plansza([kadry[w] for w in wzor if w in kadry], 4, wy[:-4] + "_plansza.jpg", 480 / sz)
        w = dzwiek(fol, od, do)
        r = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", obraz, "-i", w, "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", wy], capture_output=True, text=True)
        print(wy, os.path.getsize(wy) // 1024, "KB, %.0f s" % (time.time() - t0), r.stderr[:300])
    finally:
        shutil.rmtree(fol, ignore_errors=True)


if __name__ == "__main__":
    main()
