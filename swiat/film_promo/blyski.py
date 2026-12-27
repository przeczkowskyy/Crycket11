# -*- coding: utf-8 -*-
"""Czy film nie miga (oglądają go dzieci): najwyżej 3 błyski na sekundę w całym kadrze i w każdej ćwiartce, gdziekolwiek ją przyłożyć.
PYTHONUTF8=1 python -B swiat/film_promo/blyski.py <pion|poziom|oba> [plik.mp4]     bez pliku: złożone klatki z robocze/film_promo/gotowe2; z plikiem: gotowy film (dla jednej wersji)
Błysk to para przeciwnych zmian: jasności o co najmniej 0,1, gdy ciemniejsza strona ma poniżej 0,8, albo nasyconej czerwieni (progi z WCAG 2.3.1). Kod 1: gdzieś jest ich więcej."""
import os, subprocess, sys
import numpy as np
from PIL import Image
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import plan  # noqa: E402
N = 96  # klatka do pomiaru: 96 × 96, pola po 12, ćwiartka = 4 × 4 pola


def klatki(wer, plik=None):
    if plik:
        b = subprocess.run(["ffmpeg", "-v", "error", "-i", plik, "-vf", "scale=%d:%d:flags=area" % (N, N), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], capture_output=True, stdin=subprocess.DEVNULL).stdout
        yield from np.frombuffer(b, np.uint8).reshape(-1, N, N, 3).astype(np.float32) / 255
        return
    for f in range(plan.RAZEM):
        yield np.asarray(Image.open(os.path.join(KOR, "robocze", "film_promo", "gotowe2", wer, "%04d.jpg" % f)).convert("RGB").resize((N, N), Image.BOX), np.float32) / 255


def miary(obrazy):  # klatki 96 × 96 → jasność i czerwień: (klatki, 8, 8)
    L, R = [], []
    for a in obrazy:
        l = np.where(a <= 0.03928, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
        L.append((l @ np.array([0.2126, 0.7152, 0.0722], np.float32)).reshape(8, 12, 8, 12).mean((1, 3)))
        r = np.where(l[..., 0] / (l.sum(-1) + 1e-6) >= 0.8, np.clip(l[..., 0] - l[..., 1] - l[..., 2], 0, None) * 320, 0)
        R.append(r.reshape(8, 12, 8, 12).mean((1, 3)))
    return np.array(L), np.array(R)


def zmiany(x, prog, ciemne):  # klatki, w których kończy się zmiana o co najmniej prog w stronę przeciwną niż poprzednia
    w, kier, eks = [], 0, x[0]
    for f in range(1, len(x)):
        if kier >= 0 and x[f] > eks and kier == 1 or kier == -1 and x[f] < eks:
            eks = x[f]
        elif abs(x[f] - eks) >= prog and min(x[f], eks) < ciemne:
            w.append(f); kier = 1 if x[f] > eks else -1; eks = x[f]
    return w


def najgorsza(w):  # najwięcej zmian w jednej sekundzie i klatka, w której to okno się kończy
    return max(((sum(1 for g in w if f - 29 <= g <= f), f) for f in w), default=(0, 0))


def lagodz(L, prog=0.088, ile=6):  # → mnożniki światła (klatki, 8, 8): gdzie zmian byłoby za dużo, przygasa ten jasny szczyt, któremu brakuje do tego najmniej
    g = np.ones_like(L); T = len(L)
    for _ in range(400):
        X, naj = L * g, None
        for y, x, n in [(0, 0, 8)] + [(y, x, 4) for y in range(5) for x in range(5)]:
            m = X[:, y:y + n, x:x + n].mean((1, 2))
            for q in (prog, 0.1):  # także próg miernika: przy niższym progu zmiana czasem zlewa się z poprzednią i wychodzi ich mniej
                w = zmiany(m, q, 0.8); k, f = najgorsza(w)
                if k > ile and (naj is None or k > naj[0]):
                    naj = (k, f, y, x, n, m, w)
        if naj is None:
            break
        k, f, y, x, n, m, w = naj
        kon, szczyty = [0, *w, T], []
        for i in range(1, len(w)):  # odcinek od zmiany i do następnej: jasny szczyt, jeśli po obu stronach jest ciemniej
            a, b = w[i - 1], w[i]
            if not f - 29 <= b <= f + 29 or m[a:b].max() < m[a - 1:a].max():
                continue
            przed, po = m[kon[i - 1]:a].min() if a > kon[i - 1] else m[a - 1], m[b:max(b + 1, kon[i + 2] if i + 2 < len(kon) else T)].min()
            cel = max(przed, po) + 0.88 * prog
            if m[a:b].max() > cel:
                szczyty.append((cel / m[a:b].max(), kon[i - 1], kon[min(i + 2, len(kon) - 1)], cel))
        if not szczyty:
            break
        _, a, b, cel = max(szczyty)
        t = np.arange(a, b); u = np.minimum(1, cel / np.maximum(m[a:b], 1e-6))
        od = np.maximum(np.maximum(y - np.arange(8), np.arange(8) - (y + n - 1)), 0)[:, None], np.maximum(np.maximum(x - np.arange(8), np.arange(8) - (x + n - 1)), 0)[None]
        maska = np.clip(1 - 0.36 * np.hypot(*np.broadcast_arrays(*od)), 0, 1)  # poza ćwiartką łagodnie zanika
        g[t] *= 1 - (1 - u)[:, None, None] * maska
    return g


def gdzie(f):
    k = [k for k in plan.KOLEJ if plan.START[k] <= f][-1]
    return "%s %d (%.1f s)" % (k, f - plan.START[k], f / 30)


def sprawdz(wer, plik=None):
    L, R = miary(klatki(wer, plik)); zle = 0
    for nazwa, X, prog, ciemne in (("jasność", L, 0.1, 0.8), ("czerwień", R, 20, 1e9)):
        w = zmiany(X.mean((1, 2)), prog, ciemne); n, f = najgorsza(w)
        print("%-7s %-9s cały kadr: najwyżej %.1f błysku na sekundę%s" % (wer, nazwa, n / 2, ", " + gdzie(f) if n else "")); zle += n > 6
        sc = {}
        for y in range(5):
            for x in range(5):
                w = zmiany(X[:, y:y + 4, x:x + 4].mean((1, 2)), prog, ciemne)
                for f in w:
                    n = sum(1 for g in w if f - 29 <= g <= f); k = [k for k in plan.KOLEJ if plan.START[k] <= f][-1]
                    if n > sc.get(k, (0,))[0]:
                        sc[k] = (n, f, x, y, [g for g in w if f - 29 <= g <= f])
        n = max((v[0] for v in sc.values()), default=0); zle += n > 6
        print("%-7s %-9s ćwiartka: najwyżej %.1f błysku na sekundę" % (wer, nazwa, n / 2))
        for k, v in sorted(sc.items(), key=lambda t: -t[1][0]):
            if v[0] > 4:
                print("      %s %.1f  %s  ćwiartka od (%.3f, %.3f), zmiany w klatkach %s" % ("ZA DUŻO" if v[0] > 6 else "       ", v[0] / 2, gdzie(v[1]), v[2] / 8, v[3] / 8, v[4]))
    return zle


if __name__ == "__main__":
    sys.exit(1 if sum(sprawdz(w, sys.argv[2] if len(sys.argv) > 2 else None) for w in (["pion", "poziom"] if sys.argv[1] == "oba" else [sys.argv[1]])) else 0)
