# -*- coding: utf-8 -*-
"""Wkłada do gry (zrodla/klient/KulaKrolaDane.luau) ruch z Blendera (blok RUCH) i układ sali z uklad.py (blok UKLAD). Kształty (blok MODELE) wkłada model.py.
1. python -B swiat/kula_krola/rysuj.py ruch <plansza.jpg> 0.5 --zapiecz      → robocze/sklep2/kula/ruch.npz (fizyka i klucze z Blendera)
2. python -B swiat/kula_krola/zapiecz.py                                      sam układ (bez ruch.npz): dodaj --uklad
Odłamki: próbka to 10 znaków (miejsce 3 × 2, kwaternion 4 × 1), 30 na sekundę, między nimi gra prowadzi prosto. Kąty płatków: 2 znaki na próbkę (−20…120 stopni)."""
import os, sys
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); C11 = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [TU, os.path.join(C11, "modele")]
import uklad as U  # noqa: E402
from kostki import znak  # noqa: E402
from model import wloz  # noqa: E402
NPZ = os.path.join(C11, "robocze", "sklep2", "kula", "ruch.npz")


def dwa(x):  # 0–1 → dwa znaki
    n = int(round(min(1, max(0, float(x))) * 8099)); return znak(n // 90) + znak(n % 90)


def jeden(x): return znak(int(round(min(1, max(0, float(x))) * 89)))


def kwat(R):
    t = np.trace(R)
    if t > 0:
        s = 2 * np.sqrt(t + 1); return np.array([(R[2, 1] - R[1, 2]) / s, (R[0, 2] - R[2, 0]) / s, (R[1, 0] - R[0, 1]) / s, s / 4])
    i = int(np.argmax(np.diag(R))); j, k = (i + 1) % 3, (i + 2) % 3
    s = 2 * np.sqrt(max(1e-9, 1 + R[i, i] - R[j, j] - R[k, k])); q = np.empty(4)
    q[i], q[j], q[k], q[3] = s / 4, (R[j, i] + R[i, j]) / s, (R[k, i] + R[i, k]) / s, (R[k, j] - R[j, k]) / s
    return q


def ruch():
    import ruch as M
    d = np.load(NPZ); o = d["odlamki"]; ile = 38  # 1,23 s: potem odłamki maleją i znikają
    o = o[:, :ile]; p = np.clip(o[..., 3], -16, 16); z = 16.0
    w = ["-- Ruch policzony w Blenderze (swiat/kula_krola/ruch.py), wpisany przez zapiecz.py. Nie poprawiaj ręcznie.", "local RUCH = {",
         "\tKROK = 1 / 30, ZAKRES = %g, PROMIEN = %g, KULA_KROK = %g," % (z, M.R_OB, .05 * 3.1),
         "\tPRZECHYLY = { %s }, OBROT = { %s }, -- obręcze przed pęknięciem: przechył (stopnie, jak CFrame.Angles) i obroty na sekundę; kąt początkowy taki, żeby w chwili pęknięcia trafić w pierwszą próbkę" % (", ".join("{ %g, %g, %g }" % x for x in M.PRZECHYLY), ", ".join("%g" % x for x in M.OBROT)),
         "\tKAT0 = { %s }, -- kąt pierwszego odcinka w chwili pęknięcia" % ", ".join("%.2f" % (om * f / M.FPS) for om, f in zip(M.OBROT, M.SERCE)), "\tODLAMKI = {"]
    for h in range(3):
        w.append("\t\t{")
        for i in range(8):
            s, q0 = "", None
            for n in range(ile):
                q = kwat(o[h, n, i, :, :3])
                if q0 is not None and q @ q0 < 0: q = -q
                q0 = q; s += "".join(dwa((c + z) / (2 * z)) for c in p[h, n, i]) + "".join(jeden((c + 1) / 2) for c in q)
            w.append("\t\t\t[[%s]]," % s)
        w.append("\t\t},")
    w.append("\t},")
    for n, k in (("PLATKI", "platki"), ("LISCIE", "liscie")):
        w.append("\t%s = [[%s]]," % (n, "".join(dwa((c + 20) / 140) for r in d[k] for c in r)))
    return "\n".join(w + ["}"]) + "\n"


def lua(x):
    if isinstance(x, str):
        return 'H("%s")' % x if len(x) == 6 else '"%s"' % x
    if x is None:
        return "nil"
    if isinstance(x, (list, tuple)):
        return "{ %s }" % ", ".join(lua(q) for q in x)
    return "%g" % x


def uklad():
    w = ["-- Układ sali i barwy: swiat/kula_krola/uklad.py (te same liczby ma scena w Blenderze). Nie poprawiaj ręcznie.", "local V3, H = Vector3.new, Color3.fromHex", "local UKLAD = {"]
    for n in ("TRON", "SIEDZI", "POSTUMENT", "KULA", "WISI", "KSIEZYC", "SZTANDAR", "STADION"):
        w.append("\t%s = V3(%s)," % (n, ", ".join("%g" % q for q in getattr(U, n))))
    w.append("\tSKALA = %g, PRZOD_Z = %g," % (U.SKALA, U.PRZOD_Z))
    for n in ("KOLUMNY", "CHMURY", "MASZTY", "PODESTY", "PRZOD"):
        w.append("\t%s = %s," % (n, lua(getattr(U, n))))
    w.append("\tBARWY = { -- księżyc, światło, sztandar")
    w += ["\t\t%s = %s," % (k, lua(v)) for k, v in U.BARWY.items()]
    w += ["\t},", "\tNIEBO = { -- pierścienie kopuły: wysokość, promień, barwa pasa powyżej", *["\t\t%s," % lua([q for q in x if q is not None]) for x in U.NIEBO], "\t},", "}"]
    return "\n".join(w) + "\n"


if __name__ == "__main__":
    print("układ:", wloz("UKLAD", uklad()), "znaków w pliku")
    if "--uklad" not in sys.argv:
        print("ruch:", wloz("RUCH", ruch()), "znaków w pliku")
