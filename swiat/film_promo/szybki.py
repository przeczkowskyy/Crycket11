# -*- coding: utf-8 -*-
"""Szybki podgląd kamer bez Blendera (rysuje narzedzia/podglad/maluj.js: bez cieni, ostrości i poświaty). Potrzebny tylko eksport sceny.
PYTHONUTF8=1 python -B swiat/film_promo/szybki.py <wynik.jpg> <pion|poziom> <scena> [klatki po przecinku albo krok] [szerokość] [kolumn]
PYTHONUTF8=1 python -B swiat/film_promo/szybki.py --wszystko <pion|poziom|oba> [scena …]     całe sceny do robocze/film_promo/szybkie2: animatik bez Blendera (zloz.py bierze je tam, gdzie nie ma szkicu)"""
import math, os, pickle, subprocess, sys, tempfile
import numpy as np
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import kamera, plan  # noqa: E402
SC2 = os.path.join(KOR, "robocze", "film_promo", "sceny2")


def wczytaj(sc, wer):
    p = os.path.join(SC2, "%s@%s.pkl" % (sc, wer))
    return pickle.load(open(p if os.path.exists(p) else os.path.join(SC2, sc + ".pkl"), "rb"))


def przygas(x, s, w=1.0):  # ColorCorrectionEffect: jasność, kontrast, nasycenie, odcień (tak jak w podglad_notatnik.py); w: ile z niego zostaje
    if w < 0.02:
        return x
    s = [float(v) * w for v in s[:3]] + [1 + (float(v) - 1) * w for v in s[3:6]]
    a = np.asarray(x, np.float32) / 255 * np.array(s[3:6], np.float32)
    a = (a - 0.5) * (1 + s[1]) + 0.5 + s[0]
    g = (a @ np.array([0.299, 0.587, 0.114], np.float32))[..., None]
    return Image.fromarray((np.clip(g + (a - g) * (1 + s[2]), 0, 1) * 255).astype("uint8"))


def kadry(sc, wer, klatki, szer, nakladaj=True):  # nakladaj: od razu z przygaszeniem świata z gry
    d = wczytaj(sc, wer); s = plan.SCENY[sc]; U = d["uklad"]; UR, UP = U[3:].reshape(3, 3), U[:3]
    W, H = plan.ROZMIAR[wer]; W, H = szer, round(szer * H / W)
    fol = tempfile.mkdtemp(prefix="film_")
    p = os.path.join(fol, "d.txt")
    uzyte, wiersze, tarcza = set(), [], {}
    l = lambda a, z="%.4f": " ".join(z % v for v in a)
    for nr, f in enumerate(klatki):
        a, b, fov, prz = kamera.kadr(s, f, wer, d["kotwice"])
        a, b = UR @ np.array(a) + UP, UR @ np.array(b) + UP
        z = -(b - a) / np.linalg.norm(b - a); x = np.cross((0, 1, 0), z); x /= np.linalg.norm(x); y = np.cross(z, x)
        r = math.radians(prz); x, y = x * math.cos(r) + y * math.sin(r), y * math.cos(r) - x * math.sin(r)
        wiersze.append("F|%d|%s %s|%.3f" % (nr, l(a), l(np.stack([x, y, z], 1).ravel()), fov))
        for q, (nazwa, grupa) in d["czesci"].items():
            if any(t in nazwa or t in grupa for t in s.get("ukryj", ())):
                continue
            st = None
            for e in d["ruch"][q]:
                if e[0] > f: break
                st = e
            if st is None or st[1] is None:
                continue
            _, sn, rz, cf, kol, neon, tex, dw = st
            if kamera.gasnie(s, nazwa, grupa):
                m = kamera.noc(s, f, nazwa, False); kol = np.array([*(kol[:3] * m), *kol[3:]])
                if nazwa == "Tarcza" and cf[1] > UP[1] + 300 and kamera.pole(s, "noc", f, 0) > 0.9: tarcza[nr] = np.clip(kol[:3] * 255, 0, 255).astype("uint8")
                if tex:  # barwa części nie działa tam, gdzie jest obrazek: w nocy rysuje się kopia siatki z ciemniejszymi wierzchołkami
                    sn = (sn, *(round(v * 10) / 10 for v in m))
            neon = neon or nazwa == "Papier"  # biała kartka za kotkiem ma zostać biała, chociaż stoi tyłem do słońca
            uzyte.add(sn)
            wiersze.append("P|%s|%s|%s|%s|%d|%d|%s" % ("~".join(map(str, sn)) if isinstance(sn, tuple) else sn, l(rz), l(cf), l(kol), neon, dw, tex))
        wiersze.append("E|")
    with open(p, "w", encoding="utf-8", newline="\n") as o:
        for n, b in d["obrazy"].items():
            o.write("I|%s|%d %d|%s\n" % (n, b.shape[1], b.shape[0], b.tobytes().hex()))
        for sn in uzyte:
            m = d["siatki"].get(sn[0] if isinstance(sn, tuple) else sn)
            if m is None or not len(m["t"]):
                continue
            k = m["k"] * (*sn[1:], 1) if isinstance(sn, tuple) else m["k"]
            o.write("M|%s|%s|%s|%s|%s|%s\n" % ("~".join(map(str, sn)) if isinstance(sn, tuple) else sn, l(m["roz"]), l(m["w"].ravel()), " ".join(map(str, m["t"].ravel())), l(k.ravel(), "%.3f"), l(m["uv"].ravel(), "%.5f") if m["uv"] is not None else ""))
        o.write("\n".join(wiersze) + "\n")
    subprocess.run(["node", os.path.join(KOR, "narzedzia", "podglad", "maluj.js"), p, fol, str(W), str(H)], capture_output=True, creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))
    im = []
    for nr, f in enumerate(klatki):
        q = os.path.join(fol, "k%04d.ppm" % (nr * 100))
        x = Image.open(q).convert("RGB") if os.path.exists(q) else Image.new("RGB", (W, H))
        if nr in tarcza:  # szczelina u szczytu kopuły nieba: w nocy barwa nieba zamiast czerni (tak samo robi scena_blender.py)
            q = np.array(x); q[(q == 0).all(2)] = tarcza[nr]; x = Image.fromarray(q)
        if f in d["barwa"] and nakladaj:
            x = przygas(x, d["barwa"][f], kamera.pole(s, "barwa", f, 1.0))
        im.append(x)
    for q in os.listdir(fol): os.remove(os.path.join(fol, q))
    os.rmdir(fol)
    return im


def wszystko(wersje, sceny):
    for wer in wersje:
        for sc in sceny:
            fol = os.path.join(KOR, "robocze", "film_promo", "szybkie2", wer, sc); os.makedirs(fol, exist_ok=True)
            kl = [f for f in range(plan.SCENY[sc]["n"]) if not os.path.exists(os.path.join(fol, "%04d.png" % f))]
            for i in range(0, len(kl), 24):
                for f, x in zip(kl[i:i + 24], kadry(sc, wer, kl[i:i + 24], plan.ROZMIAR[wer][0] // 2, False)):
                    x.save(os.path.join(fol, "%04d.png" % f), compress_level=1)
            print(wer, sc, len(kl), flush=True)


if __name__ == "__main__" and sys.argv[1] == "--wszystko":
    wszystko(["pion", "poziom"] if sys.argv[2] == "oba" else [sys.argv[2]], sys.argv[3:] or plan.KOLEJ)
elif __name__ == "__main__":
    wy, wer, sc = sys.argv[1:4]
    k = sys.argv[4] if len(sys.argv) > 4 else "6"
    k = [int(x) for x in k.split(",")] if "," in k else list(range(0, plan.SCENY[sc]["n"], int(k)))
    sz = int(sys.argv[5]) if len(sys.argv) > 5 else (240 if wer == "pion" else 480)
    im = kadry(sc, wer, k, sz)
    kol = int(sys.argv[6]) if len(sys.argv) > 6 else max(1, 1920 // sz)
    A = Image.new("RGB", (sz * min(kol, len(im)), im[0].height * ((len(im) + kol - 1) // kol)))
    for i, x in enumerate(im):
        ImageDraw.Draw(x).text((4, 3), str(k[i]), fill="white", stroke_width=1, stroke_fill="black")
        A.paste(x, (i % kol * sz, i // kol * x.height))
    A.save(wy, quality=90); print(wy, A.size, len(im))
