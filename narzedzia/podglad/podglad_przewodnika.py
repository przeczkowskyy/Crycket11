# -*- coding: utf-8 -*-
"""Przewodnik samouczka (Two the Penguin, zrodla/klient/Przewodnik.luau) poza Studio: próby i podgląd.
python -B narzedzia/podglad/podglad_przewodnika.py --test <folder poza repo> [drogi|test]     każda droga z tabeli kroków i cały samouczek klatka po klatce, z sześcioma zagrodami i różnymi kamerami
python -B narzedzia/podglad/podglad_przewodnika.py --pozy <plansza.jpg poza repo> [--roz 300x300] [--kol 6]     plansza póz: gesty, dreptanie, skok na brzuch, ślizg
python -B narzedzia/podglad/podglad_przewodnika.py --film <plik.mp4 poza repo> [--od 0] [--do 12] [--fps 15] [--roz 667x375] [--klatki plansza.jpg] [--postoj 1.6]     prawdziwy plac, łąka i zagroda; oś czasu wypisuje się po drodze; postoj: ile sekund gracz stoi, zanim pobiegnie za Two do piłki
Potrzebny node, ffmpeg i program luau (narzedzia/bin)."""
import os, subprocess, sys, tempfile, time
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import podglad as P
import podglad_kapsuly as K
sys.stdout.reconfigure(encoding="utf-8")
MODUL = os.path.join(K.ZR, "klient", "Przewodnik.luau")
POZY = [  # nazwa, opis dla Luau; kam: skąd patrzy kamera (radiany, 0 = z przodu)
    ("stoi", "e = 0.3"),
    ("macha 0.25", 'gest = "macha", e = 0.25'), ("macha 0.7", 'gest = "macha", e = 0.70'), ("macha 0.8", 'gest = "macha", e = 0.80'),
    ("woła 0.5", 'gest = "macha", jak = "prowadz", e = 0.5'), ("woła 0.75", 'gest = "macha", jak = "prowadz", e = 0.75'),
    ("skok 0.1", 'gest = "skok", e = 0.10'), ("skok 0.34", 'gest = "skok", e = 0.34'), ("skok 0.63", 'gest = "skok", e = 0.63'),
    ("brawo 0.28", 'gest = "brawo", e = 0.28'), ("brawo 0.72", 'gest = "brawo", e = 0.72'), ("brawo 1.05", 'gest = "brawo", e = 1.05'),
    ("wskazuje w lewo 0.5", 'gest = "wskazuje", e = 0.6'), ("wskazuje 1.0", 'gest = "wskazuje", e = 1.0'),
    ("wskazuje w prawo", 'gest = "wskazuje", e = 0.6, cx = 20, cz = -4'), ("wskazuje za kamerę", 'gest = "wskazuje", e = 0.6, cx = 3, cz = 30'),
    ("przechyla głowę", "d = 1, e = 0.6"), ("otrzepuje się", "d = 4, e = 0.3"),
    ("drepcze 1", "v = 8, e = 0.45, kam = 0.9"), ("drepcze 2", "v = 8, e = 0.58, kam = 0.9"),
    ("nurek 0.08", 'stan = "nurek", v = 6, e = 0.08, kam = 1.1'), ("nurek 0.2", 'stan = "nurek", v = 12, e = 0.20, kam = 1.1'),
    ("nurek 0.3", 'stan = "nurek", v = 20, e = 0.30, kam = 1.1'), ("nurek 0.42", 'stan = "nurek", v = 24, e = 0.42, kam = 1.1'),
    ("ślizg 0.1", 'stan = "slizg", v = 24, e = 0.10, kam = 1.1'), ("ślizg 0.35", 'stan = "slizg", v = 24, e = 0.35, kam = 1.1'),
    ("ślizg z tyłu", 'stan = "slizg", v = 24, e = 0.9, kam = 2.7'), ("ślizg z przodu", 'stan = "slizg", v = 24, e = 0.9, kam = 0.2'),
    ("ślizg + skok 0.2", 'stan = "slizg", gest = "skok", v = 24, e = 0.2, kam = 1.1'), ("ślizg + brawo 0.25", 'stan = "slizg", gest = "brawo", v = 24, e = 0.25, kam = 1.1'),
    ("ślizg + macha 0.5", 'stan = "slizg", gest = "macha", v = 24, e = 0.5, kam = 0.6'),
    ("wstaje 0.1", 'stan = "wstaje", v = 6, e = 0.10, kam = 1.1'), ("wstaje 0.2", 'stan = "wstaje", v = 3, e = 0.20, kam = 1.1'), ("wstaje 0.36", 'stan = "wstaje", v = 1, e = 0.36, kam = 1.1'),
]


def uruchom(przed, tmp, limit=280):
    kod = przed + open(os.path.join(TU, "przewodnik_scena.luau"), encoding="utf-8").read()
    p, d = os.path.join(tmp, "p.luau"), os.path.join(tmp, "p.txt")
    podmien = {"RS/Przewodnik": MODUL, "RS/Pojedynek/Ataki/klebek/DaneKota": K.moduly()["RS/DaneKota"]}
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej("do\n" + kod + "\nend", podmien=podmien))
    return P.luau(p, d, limit), p, d


def rysuj(d, tmp, roz):
    r = subprocess.run(["node", "--max-old-space-size=6000", os.path.join(TU, "maluj.js"), d, tmp, str(roz[0]), str(roz[1]), "laka"], capture_output=True, text=True, encoding="utf-8")
    if r.stderr:
        print(r.stderr[:800])


def plansza(im, podpisy, kol, wy):
    w, h = im[0].size
    A = Image.new("RGB", (w * kol, h * ((len(im) + kol - 1) // kol)))
    for i, x in enumerate(im):
        ImageDraw.Draw(x).text((6, 4), podpisy[i], fill="white", stroke_width=2, stroke_fill="black")
        A.paste(x, (i % kol * w, i // kol * h))
    A.save(wy, quality=90)


def main():
    a = sys.argv[1:]
    op = {"--roz": "", "--kol": "6", "--od": "0", "--do": "12", "--fps": "15", "--klatki": "", "--postoj": "1.6"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    if len(a) < 2:
        sys.exit(__doc__)
    roz = tuple(map(int, (op["--roz"] or ("300x300" if a[0] == "--pozy" else "667x375")).split("x")))
    glowa = "local SZER, WYS, FPS, FILM_OD, FILM_DO, POSTOJ = %d, %d, %s, %s, %s, %s\n" % (roz + (op["--fps"], op["--od"], op["--do"], op["--postoj"]))
    t0 = time.time()
    if a[0] == "--test":
        os.makedirs(a[1], exist_ok=True)
        zle = 0
        for tryb in a[2:] or ["drogi", "test"]:
            b, p, d = uruchom('local TRYB, POZY = "%s", {}\n%s' % (tryb, glowa), a[1])
            print(open(d, encoding="utf-8").read()[-3500:].rstrip())
            if b:
                zle = 1
                print("BLAD (numery wierszy dotyczą %s)\n%s" % (p, b[:2500]))
        print("%.1f s" % (time.time() - t0))
        return zle
    wy = os.path.abspath(a[1])
    tmp = tempfile.mkdtemp(prefix="c11_przewodnik_")
    if a[0] == "--pozy":
        b, p, d = uruchom('local TRYB, POZY = "pozy", { %s }\n%s' % (", ".join("{ %s }" % q for _, q in POZY), glowa), tmp)
        if b:
            print("BLAD (numery wierszy dotyczą %s)\n%s" % (p, b[:2500]))
        rysuj(d, tmp, roz)
        im = [Image.open(f).convert("RGB") for f in (os.path.join(tmp, "k%04d.ppm" % (i + 1)) for i in range(len(POZY))) if os.path.exists(f)]
        if im:
            plansza(im, [n for n, _ in POZY], int(op["--kol"]), wy)
    else:
        b, p, d = uruchom('local TRYB, POZY = "film", {}\n' + glowa, tmp, 900)
        if b:
            print("BLAD (numery wierszy dotyczą %s)\n%s" % (p, b[:2500]))
        kadry = [l.split() for l in open(d, encoding="utf-8") if l.startswith("KADR")]
        print("kadrów %d, luau %.0f s" % (len(kadry), time.time() - t0))
        rysuj(d, tmp, roz)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", op["--fps"], "-i", os.path.join(tmp, "k%04d.ppm"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "18", "-vf", "pad=ceil(iw/2)*2:ceil(ih/2)*2", wy], stdin=subprocess.DEVNULL)
        if op["--klatki"]:
            n = len(kadry)
            nr = [round(i * (n - 1) / 23) for i in range(24)] if n > 24 else range(n)
            im = [Image.open(os.path.join(tmp, "k%04d.ppm" % (i + 1))).convert("RGB") for i in nr]
            plansza(im, ["%s s %s" % (kadry[i][2], kadry[i][3]) for i in nr], int(op["--kol"]), os.path.abspath(op["--klatki"]))
        b = b or not kadry
    print("%.1f s → %s" % (time.time() - t0, wy))
    if not b:
        import shutil
        shutil.rmtree(tmp, ignore_errors=True)
    return 1 if b else 0


if __name__ == "__main__":
    sys.exit(main())
