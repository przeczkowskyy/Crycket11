# -*- coding: utf-8 -*-
"""Wypieka scenę zdobywania RED THREAD do gry: rysunek kartki, chwile i ruch materiału z Blendera → moduł KartkaDane.luau (czyta go zrodla/klient/Kartka.luau).
  1. blender -b --factory-startup -P swiat/bracia/kartka_ruch.py -- <ruch.npz>
  2. OPENBLAS_NUM_THREADS=1 PYTHONUTF8=1 python -B swiat/bracia/kartka_zapiecz.py <ruch.npz> <KartkaDane.luau>
Kartka w grze to sztywne pasy (po 3 wiersze pikseli na górze, po 4 na oderwanym dole), więc każdemu pasowi dopasowuje się najbliższe sztywne ustawienie.
Próbka pasa: miejsce 3 × 2 znaki i kwaternion 4 × 2 znaki, NA_S próbek na sekundę; gra wygładza między próbkami."""
import os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
import kartka_czasy as C  # noqa: E402
import kartka_rysunek as R  # noqa: E402
ALF = [chr(c) for c in range(35, 127) if c != 92]  # 91 znaków, które w cudzysłowie nic nie znaczą
NA_S = 24


def dwa(x):  # 0–1 → dwa znaki (8281 stopni)
    n = int(round(min(1, max(0, float(x))) * 8280))
    return ALF[n // 91] + ALF[n % 91]


def liczba(x):
    return ("%.3f" % x).rstrip("0").rstrip(".") or "0"


def tab(w):
    return "{ %s }" % ", ".join("{ %s }" % ", ".join(liczba(x) for x in r) for r in w)


def kwat(M):  # kolumny → kwaternion (x, y, z, w)
    t = np.trace(M)
    if t > 0:
        s = 2 * np.sqrt(t + 1)
        return np.array([(M[2, 1] - M[1, 2]) / s, (M[0, 2] - M[2, 0]) / s, (M[1, 0] - M[0, 1]) / s, s / 4])
    i = int(np.argmax(np.diag(M))); j, k = (i + 1) % 3, (i + 2) % 3
    s = 2 * np.sqrt(max(1e-9, 1 + M[i, i] - M[j, j] - M[k, k]))
    q = np.empty(4); q[i], q[j], q[k], q[3] = s / 4, (M[j, i] + M[i, j]) / s, (M[k, i] + M[i, k]) / s, (M[k, j] - M[j, k]) / s
    return q


def pasy(P, nx, ny, wys):  # klatki × punkty × 3 → miejsca i kwaterniony pasów (od góry kartki), największa odchyłka
    n = len(P); K, Q = np.zeros((n, ny, 3)), np.zeros((n, ny, 4)); naj = 0
    u = (np.arange(nx + 1) / nx - 0.5) * C.SZER
    A = np.array([(x, y, 0) for y in (-wys / 2, wys / 2) for x in u])
    for f in range(n):
        X = P[f].reshape(ny + 1, nx + 1, 3)
        for k in range(ny):
            j = ny - 1 - k  # rząd 0 siatki jest na dole
            B = X[j:j + 2].reshape(-1, 3); b = B.mean(0)
            U, _, V = np.linalg.svd(A.T @ (B - b))
            M = V.T @ np.diag([1, 1, np.sign(np.linalg.det(V.T @ U.T))]) @ U.T
            K[f, k], Q[f, k] = b, kwat(M)
            if f and Q[f, k] @ Q[f - 1, k] < 0:
                Q[f, k] *= -1
            naj = max(naj, np.linalg.norm(A @ M.T + b - B, axis=1).max())
    return K, Q, naj


def probki(K, Q, fps, od, do):
    T = np.arange(int(round((do - od) * NA_S)) + 1) / NA_S
    k = np.minimum(len(K) - 1, np.round(T * fps).astype(int))
    return K[k], Q[k]


def ruch(nazwa, K, Q, od):
    lo, hi = K.min((0, 1)), K.max((0, 1))
    w = ["\t%s = { od = %s, na_s = %d, ile = %d, lo = Vector3.new(%s), kr = Vector3.new(%s), s = {" % (nazwa, liczba(od), NA_S, len(K), ", ".join("%.4f" % x for x in lo), ", ".join("%.6f" % x for x in (hi - lo) / 8280))]
    for k in range(K.shape[1]):
        w.append('\t\t"%s",' % "".join("".join(dwa(x) for x in (K[f, k] - lo) / np.maximum(hi - lo, 1e-6)) + "".join(dwa((x + 1) / 2) for x in Q[f, k]) for f in range(len(K))))
    return w + ["\t} },"]


def main(npz, wyj):
    d = np.load(npz); fps = float(d["fps"]); gx, gy, dx, dy = [int(v) for v in d["siatka"]]
    G, D = pasy(d["gora"].astype(float), gx, gy, C.GORA / gy), pasy(d["dol"].astype(float), dx, dy, C.DOL / dy)
    print("pasy: góra odbiega od materiału najwyżej o %.3f, dół o %.3f studa" % (G[2], D[2]))
    w = ["-- Wypiekł to swiat/bracia/kartka_zapiecz.py (rysunek: kartka_rysunek.py, chwile: kartka_czasy.py, ruch materiału: kartka_ruch.py w Blenderze). Nie poprawiaj ręcznie.", "return {"]
    w.append("\tPX = %s, SZER = %d, WYS = %d, GORA = 36, DOL_OD = 30, W_G = %d, W_D = %d," % (C.PX, R.SZER, R.WYS, C.WIERSZY_G, C.WIERSZY_D))
    w.append("\tq = { %s }, -- otwieranie: sekundy od pierwszej klatki" % ", ".join("%s = %s" % (k, liczba(getattr(C, k))) for k in "CZAS WLATUJE PLASK ODKLEJA CIECIE PROSTUJE LOT_OD LOT_DO".split()))
    w.append("\ta = { %s, SCIEGI = { %s } }, -- akt: sekundy od chwili, gdy kotek czyta" % (", ".join("%s = %s" % (k, liczba(getattr(C, k))) for k in "ZYJE WSTAJE LECI SZARPIE PISZE NAPISANE KOKARDA WYBUCH DOL_OD DOL_DO".split()), ", ".join(liczba(x) for x in C.SCIEGI)))
    w.append("\tkam = { Vector3.new(%s), Vector3.new(%s), %s }, twarz = Vector3.new(%s)," % (", ".join(map(liczba, C.KAM_P[0])), ", ".join(map(liczba, C.KAM_P[1])), liczba(C.KAM_P[2]), ", ".join(map(liczba, C.TWARZ))))
    w.append("\tbarwy = { %s }," % ", ".join('%s = "%s"' % kv for kv in R.PALETA.items()))
    w.append("\trozdarcie = { %s }, -- [kolumna + 1] = pierwszy wiersz oderwanego dołu" % ", ".join(str(R.rozdarcie(x)) for x in range(R.SZER)))
    w.append("\tkreska = %s," % tab(R.KRESKA_RYS))
    w.append("\tszew = %s, -- x, y, 0 góra / 1 dół" % tab(R.szew()))
    w.append("\tlitery = { %s }," % ", ".join('{ %d, %d, "%s" }' % (x, y, z) for (x, y, _), z in zip(R.scieg(), "REDTHREAD")))
    w.append("\tznaki = { %s }," % ", ".join('%s = { %s }' % (z, ", ".join('"%s"' % r for r in v)) for z, v in R.SCIEG.items()))
    for nazwa, g in (("stara", R.rysuj()), ("gotowa", R.gotowa())):
        w.append("\t%s = {" % nazwa); w += ['\t\t"%s",' % r for r in g]; w.append("\t},")
    w += ruch("gora", *probki(G[0], G[1], fps, C.LOT_OD, C.LOT_DO), C.LOT_OD)
    w += ruch("dol", *probki(D[0], D[1], fps, C.DOL_OD, C.DOL_DO), C.DOL_OD)
    w.append("}")
    t = "\n".join(w) + "\n"
    open(wyj, "w", encoding="utf-8", newline="\n").write(t)
    print("%s: %.1f KB" % (wyj, len(t.encode()) / 1024))


if __name__ == "__main__":
    main(*sys.argv[1:3])
