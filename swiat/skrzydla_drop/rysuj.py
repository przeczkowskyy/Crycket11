# -*- coding: utf-8 -*-
"""Rysuje film ze sceny zdobywania (scena.py) w Blenderze, bez okna i z zamkiem.
PYTHONUTF8=1 python -B swiat/skrzydla_drop/rysuj.py plansza <plik.jpg> <sekundy q po przecinku albo od:do:co> [--szer 640] [--probki 12] [--kol 4]
PYTHONUTF8=1 python -B swiat/skrzydla_drop/rysuj.py film [<plik.mp4>] [--szer 640] [--probki 24]     → robocze/motyl/drop/drop_blender.mp4 i plansza 12 klatek
dodatkowo: --zapisz (plik .blend do obejrzenia) i --zapiecz (ruch dla gry, robocze/motyl/drop/ruch.npz)"""
import os, shutil, subprocess, sys, tempfile, threading, time
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path.insert(0, TU)
import czasy as C  # noqa: E402
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
DOM = os.path.join(KOR, "robocze", "motyl", "drop")
KTO = os.environ.get("C11_KTO", "DROP")
CICHO = getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0)


def zamek(co):
    return subprocess.run([sys.executable, "-B", os.path.join(KOR, "narzedzia", "zamek.py"), co, "blender", KTO], capture_output=True, text=True, encoding="utf-8").returncode == 0


def blender(folder, klatki, szer, wys, probki, dodatki=()):
    for _ in range(30):  # do 20 minut czekania na innych
        if zamek("wez"):
            break
        print("Blender zajęty, czekam", flush=True)
    else:
        sys.exit("Blender cały czas zajęty")
    p = subprocess.Popen([BL, "-b", "-t", "4", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", folder, str(szer), str(wys), str(probki), ",".join(map(str, klatki)), *dodatki],
                         stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace", creationflags=CICHO)

    def czytaj():
        for l in p.stdout:
            if not l.startswith(("Fra:", "Saved", "Time:", "Blender ", " Time", "00:")) and l.strip():
                print(l.rstrip()[:300], flush=True)
    w = threading.Thread(target=czytaj, daemon=True); w.start()
    t = time.time()
    try:
        while p.poll() is None:
            time.sleep(1)
            if time.time() - t > 100:
                zamek("wez"); t = time.time()
    finally:
        if p.poll() is None:
            p.kill()
        zamek("oddaj")
    w.join(10)
    return p.returncode


def nr(q):  # sekunda aktu → numer klatki sceny
    return max(0, round((q - C.POCZATEK_FILMU) * C.FPS))


def plansza(pliki, wy, kol, szer=None):
    im = []
    for f, p in pliki:
        x = Image.open(p).convert("RGB")
        if szer:
            x = x.resize((szer, round(szer * x.height / x.width)), Image.LANCZOS)
        ImageDraw.Draw(x).text((5, 4), "%.2f" % (C.POCZATEK_FILMU + f / C.FPS), fill="white", stroke_width=1, stroke_fill="black")
        im.append(x)
    A = Image.new("RGB", (im[0].width * min(kol, len(im)), im[0].height * ((len(im) + kol - 1) // kol)))
    for i, x in enumerate(im):
        A.paste(x, (i % kol * x.width, i // kol * x.height))
    A.save(wy, quality=88); print(wy, A.size)


def main():
    a, ust = sys.argv[1:], {"--szer": 640, "--probki": 0, "--kol": 4, "--wys": 0}
    for k in ust:
        if k in a:
            i = a.index(k); ust[k] = int(a[i + 1]); del a[i:i + 2]
    dod = []
    if "--zapisz" in a: a.remove("--zapisz"); dod += ["--zapisz", os.path.join(DOM, "drop.blend")]
    if "--zapiecz" in a: a.remove("--zapiecz"); dod += ["--zapiecz", os.path.join(DOM, "ruch.npz")]
    szer = ust["--szer"]; wys = ust["--wys"] or round(szer * 9 / 16 / 2) * 2
    fol = tempfile.mkdtemp(prefix="drop_")
    try:
        if a[0] == "plansza":
            q = a[2]
            if ":" in q:
                od, do, co = map(float, q.split(":")); q = [od + i * co for i in range(int((do - od) / co + 1.001))]
            else:
                q = [float(x) for x in q.split(",") if x]
            kl = [nr(x) for x in q]
            blender(fol, kl, szer, wys, ust["--probki"] or 10, dod)
            plansza([(f, os.path.join(fol, "%04d.png" % f)) for f in kl], a[1], ust["--kol"])
        else:
            wy = a[1] if len(a) > 1 else os.path.join(DOM, "drop_blender.mp4")
            kl = list(range(nr(-0.226), nr(C.KONIEC_FILMU) + 1, C.FPS // 30))  # od chwili, gdy kartka już leży
            blender(fol, kl, szer, wys, ust["--probki"] or 24, dod + ["--smuga"])
            for i, f in enumerate(kl):
                os.replace(os.path.join(fol, "%04d.png" % f), os.path.join(fol, "f%04d.png" % i))
            r = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "30", "-i", os.path.join(fol, "f%04d.png"), "-c:v", "libx264", "-crf", "16", "-preset", "slow", "-pix_fmt", "yuv420p", "-movflags", "+faststart", wy], capture_output=True, text=True)
            print(wy, os.path.getsize(wy) // 1024, "KB", r.stderr[:300])
            w = [0.31, 0.74, 1.04, 1.21, 1.61, 1.84, 2.01, 2.14, 2.34, 2.72, 3.11, 4.07]
            plansza([(kl[min(range(len(kl)), key=lambda i: abs(kl[i] - nr(x)))], os.path.join(fol, "f%04d.png" % min(range(len(kl)), key=lambda i: abs(kl[i] - nr(x))))) for x in w], wy[:-4] + "_plansza.jpg", 4, 480)
    finally:
        shutil.rmtree(fol, ignore_errors=True)


if __name__ == "__main__":
    main()
