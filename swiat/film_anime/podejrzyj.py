# -*- coding: utf-8 -*-
"""Szybki podgląd scen anime bez Blendera (rysuje narzedzia/podglad/maluj.js: bez cieni, kreski i poświaty; służy do ruchu, kompozycji i sprawdzenia, czy nic nie przenika).
PYTHONUTF8=1 python -B swiat/film_anime/podejrzyj.py <wynik.jpg> <id> [klatki po przecinku albo krok] [szerokość kadru] [kolumn]
PYTHONUTF8=1 python -B swiat/film_anime/podejrzyj.py --wszystko [id …]     całe sceny do robocze/film_anime/szybkie/<id>/NNNN.png (540 × 960): bierze je zloz.py, gdy nie ma jeszcze szkicu
Na kadrach: ramka bezpiecznego pola TikToka (cienka biała linia: x 60–940, y 200–1420 z 1080 × 1920), numer klatki sceny i filmu. Potrzebny wcześniejszy gra_scen.py."""
import os, pickle, subprocess, sys, tempfile
import numpy as np
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import odcinek as OD  # noqa: E402
import scenariusz as SC  # noqa: E402
DOM = OD.DOM
WARSTWY = getattr(SC, "WARSTWY", {})
NIEBO = dict(zloty=((96, 150, 214), (255, 214, 170)), groza=((16, 18, 52), (40, 92, 110)), noc=((14, 18, 56), (54, 84, 150)), zorza=((18, 30, 84), (70, 170, 170)), trening=((20, 24, 70), (90, 90, 170)), tunel=((20, 20, 34), (250, 230, 200)),
             burza=((26, 30, 58), (92, 104, 140)), mrok=((8, 6, 24), (28, 18, 58)), fiolet=((36, 14, 84), (170, 90, 220)), swit=((130, 150, 220), (255, 196, 190)), dzien=((60, 150, 250), (200, 236, 255)), pastel=((255, 214, 236), (214, 240, 255)),
             zachod=((92, 74, 150), (255, 158, 104)), zmierzch=((26, 28, 84), (196, 112, 130)), swieto=((96, 70, 130), (255, 206, 120)), wspomnienie=((70, 78, 96), (150, 160, 178)))


def wczytaj(n):
    return pickle.load(open(os.path.join(DOM, "sceny", n + ".pkl"), "rb"))


def kadry(n, klatki, szer, d=None, tlo=True):
    d = d or wczytaj(n)
    W, H = szer, round(szer * 1920 / 1080)
    fol = tempfile.mkdtemp(prefix="anime_")
    p = os.path.join(fol, "d.txt")
    l = lambda a, z="%.4f": " ".join(z % v for v in a)
    uzyte, wiersze = set(), []
    for nr, f in enumerate(klatki):
        k = d["kamera"][f]
        wiersze.append("F|%d|%s|%.3f" % (nr, l(k[:12]), k[12]))
        for q in d["czesci"]:
            st = None
            for e in d["ruch"][q]:
                if e[0] > f:
                    break
                st = e
            if st is None or st[1] is None:
                continue
            _, sn, rz, cf, kol, neon, tex, dw = st
            uzyte.add(sn)
            wiersze.append("P|%s|%s|%s|%s|%d|%d|%s" % (sn, l(rz), l(cf), l(kol), neon, dw, tex))
        wiersze.append("E|")
    with open(p, "w", encoding="utf-8", newline="\n") as o:
        for m, b in d["obrazy"].items():
            o.write("I|%s|%d %d|%s\n" % (m, b.shape[1], b.shape[0], b.tobytes().hex()))
        for sn in uzyte:
            m = d["siatki"].get(sn)
            if m is not None and len(m["t"]):
                o.write("M|%s|%s|%s|%s|%s|%s\n" % (sn, l(m["roz"]), l(m["w"].ravel()), " ".join(map(str, m["t"].ravel())), l(m["k"].ravel(), "%.3f"), l(m["uv"].ravel(), "%.5f") if m["uv"] is not None else ""))
        o.write("\n".join(wiersze) + "\n")
    r = subprocess.run(["node", os.path.join(KOR, "narzedzia", "podglad", "maluj.js"), p, fol, str(W), str(H)], capture_output=True, text=True, encoding="utf-8", errors="replace", creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
    if r.stderr.strip():
        print(r.stderr[:600])
    sw = SC.SCENY[WARSTWY.get(n, n)]["swiatlo"] or "noc"
    im = []
    for nr, f in enumerate(klatki):
        q = os.path.join(fol, "k%04d.ppm" % (nr * 100))
        x = np.array(Image.open(q).convert("RGB")) if os.path.exists(q) else np.zeros((H, W, 3), np.uint8)
        if tlo:
            z = [v for g, v in sorted(d["swiatlo"].items()) if g <= f]
            g, b = (np.array(c, np.float32) for c in NIEBO.get((z[-1] if z else sw).split("_")[0], NIEBO["noc"]))
            t = np.linspace(0, 1, H, dtype=np.float32)[:, None, None]
            m = (x == 0).all(2)
            x[m] = np.broadcast_to((g + (b - g) * np.clip(t * 1.5, 0, 1)), x.shape)[m].astype(np.uint8)
        im.append(Image.fromarray(x))
    for q in os.listdir(fol):
        os.remove(os.path.join(fol, q))
    os.rmdir(fol)
    return im


def wszystko(ids):
    for n in ids:
        d = wczytaj(n)
        fol = os.path.join(DOM, "szybkie", n); os.makedirs(fol, exist_ok=True)
        for f in os.listdir(fol):
            os.remove(os.path.join(fol, f))
        for i in range(0, d["n"], 24):
            kl = list(range(i, min(d["n"], i + 24)))
            for f, x in zip(kl, kadry(n, kl, 540, d)):
                x.save(os.path.join(fol, "%04d.png" % f), compress_level=1)
        print(n, d["n"], flush=True)


if __name__ == "__main__" and sys.argv[1] == "--wszystko":
    wszystko(sys.argv[2:] or [n for n in [*SC.KOLEJ, *WARSTWY] if os.path.exists(os.path.join(DOM, "sceny", n + ".pkl"))])
elif __name__ == "__main__":
    wy, n = sys.argv[1:3]
    k = sys.argv[3] if len(sys.argv) > 3 else "6"
    s = SC.SCENY[WARSTWY.get(n, n)]
    k = [int(x) for x in k.split(",")] if "," in k else list(range(0, s["n"], int(k)))
    sz = int(sys.argv[4]) if len(sys.argv) > 4 else 300
    im = kadry(n, k, sz)
    kol = int(sys.argv[5]) if len(sys.argv) > 5 else max(1, 1920 // sz)
    pl = Image.new("RGB", (sz * min(kol, len(im)), im[0].height * ((len(im) + kol - 1) // kol)))
    for i, x in enumerate(im):
        o = ImageDraw.Draw(x)
        q = sz / 1080
        o.rectangle((60 * q, 200 * q, 940 * q, 1420 * q), outline=(255, 255, 255))
        o.text((4, 3), "%d (%d)" % (k[i], s["od"] + k[i]), fill="white", stroke_width=1, stroke_fill="black")
        pl.paste(x, (i % kol * sz, i // kol * x.height))
    pl.save(wy, quality=90); print(wy, pl.size, len(im))
