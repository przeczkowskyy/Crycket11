# -*- coding: utf-8 -*-
"""Rysuje salę tronową ROYAL ORB w Blenderze (scena.py), bez okna i z zamkiem.
python -B swiat/kula_krola/rysuj.py wyglad <plansza.jpg> <kadr:rzadkość:zwierzak> … [--szer 960] [--probki 16] [--kol 2]     zwierzak: "-" kula na postumencie, "0" pusta sala, "panda", "panda+pingwin+wilk"
python -B swiat/kula_krola/rysuj.py ruch <plansza.jpg> <sekundy po przecinku albo od:do:co> [--film plik.mp4] [--zapiecz]     łamanie obręczy i kwiat; --zapiecz: robocze/sklep2/kula/ruch.npz"""
import os, shutil, subprocess, sys, tempfile, threading, time
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
BL = os.environ.get("BLENDER", "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe")
DOM = os.path.join(KOR, "robocze", "sklep2", "kula")
KTO = os.environ.get("C11_KTO", "KULA")


def zamek(co):
    return subprocess.run([sys.executable, "-B", os.path.join(KOR, "narzedzia", "zamek.py"), co, "blender", KTO], capture_output=True).returncode == 0


def blender(arg):
    for _ in range(30):  # do 20 minut czekania na innych
        if zamek("wez"):
            break
        print("Blender zajęty, czekam", flush=True)
    else:
        sys.exit("Blender cały czas zajęty")
    p = subprocess.Popen([BL, "-b", "-t", "4", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", *map(str, arg)], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace", creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))

    def czytaj():
        for l in p.stdout:
            if l.strip() and not l.startswith(("Fra:", "Saved", "Time:", "Blender ", " Time", "00:")):
                print(l.rstrip()[:300], flush=True)
    w = threading.Thread(target=czytaj, daemon=True); w.start(); t = time.time()
    try:
        while p.poll() is None:
            time.sleep(.5)
            if time.time() - t > 100:
                zamek("wez"); t = time.time()
    finally:
        if p.poll() is None:
            p.kill()
        zamek("oddaj")
    w.join(10)
    return p.returncode


def plansza(pliki, wy, kol):
    im = []
    for n, p in pliki:
        x = Image.open(p).convert("RGB"); ImageDraw.Draw(x).text((6, 4), n, fill="white", stroke_width=1, stroke_fill="black"); im.append(x)
    A = Image.new("RGB", (im[0].width * min(kol, len(im)), im[0].height * ((len(im) + kol - 1) // kol)))
    for i, x in enumerate(im):
        A.paste(x, (i % kol * x.width, i // kol * x.height))
    A.save(wy, quality=90); print(wy, A.size)


def main():
    a, ust = sys.argv[1:], {"--szer": 960, "--probki": 16, "--kol": 2, "--film": ""}
    for k in ust:
        if k in a:
            i = a.index(k); ust[k] = type(ust[k])(a[i + 1]); del a[i:i + 2]
    szer = ust["--szer"]; wys = round(szer * 9 / 16 / 2) * 2
    fol = tempfile.mkdtemp(prefix="kula_")
    try:
        subprocess.run([sys.executable, "-B", os.path.join(TU, "model.py"), "--geom", os.path.join(fol, "geom.npz")], check=True, stdout=subprocess.DEVNULL)
        if a[0] == "wyglad":
            blender(["wyglad", fol, szer, wys, ust["--probki"], *a[2:]])
            plansza([(x, os.path.join(fol, "%02d.png" % i)) for i, x in enumerate(a[2:])], a[1], ust["--kol"])
        else:
            zap = "--zapiecz" in a
            if zap: a.remove("--zapiecz")
            q = a[2]
            if ":" in q:
                od, do, co = map(float, q.split(":")); q = [od + i * co for i in range(int((do - od) / co + 1.001))]
            else:
                q = [float(x) for x in q.split(",") if x]
            kl = [round(x * 60) for x in q]
            blender(["ruch", fol, szer, wys, ust["--probki"], ",".join(map(str, kl)), *(["--zapiecz", os.path.join(DOM, "ruch.npz")] if zap else [])])
            if ust["--film"]:
                for i, f in enumerate(kl):
                    shutil.copy(os.path.join(fol, "%04d.png" % f), os.path.join(fol, "f%04d.png" % i))
                r = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", str(round(60 / (kl[1] - kl[0]))), "-i", os.path.join(fol, "f%04d.png"), "-c:v", "libx264", "-crf", "17", "-pix_fmt", "yuv420p", "-movflags", "+faststart", ust["--film"]], capture_output=True, text=True); print(ust["--film"], r.stderr[:300])
                kl = kl[::max(1, len(kl) // 12)]
            if kl:
                plansza([("%.2f" % (f / 60), os.path.join(fol, "%04d.png" % f)) for f in kl], a[1], ust["--kol"])
    finally:
        shutil.rmtree(fol, ignore_errors=True)


if __name__ == "__main__":
    main()
