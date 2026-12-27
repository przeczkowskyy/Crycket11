# -*- coding: utf-8 -*-
"""Kamery filmu: klucze (klatka, skąd, dokąd, kąt pionowy[, przechył w stopniach]) w układzie sceny, między nimi gładko i bez przestrzeleń. Bez bibliotek, bo czyta to też Blender."""
import math


def _nach(x, y, i):  # nachylenia jak w Klocki.klucze: średnia harmoniczna
    if i <= 0 or i >= len(x) - 1:
        return 0.0
    a, b = (y[i] - y[i - 1]) / (x[i] - x[i - 1]), (y[i + 1] - y[i]) / (x[i + 1] - x[i])
    return 0.0 if a * b <= 0 else 2 * a * b / (a + b)


def klucze(x, y, t, liniowo=False):
    if t <= x[0]:
        return y[0]
    if t >= x[-1]:
        return y[-1]
    i = max(k for k in range(len(x) - 1) if x[k] <= t)
    h = x[i + 1] - x[i]
    u = (t - x[i]) / h
    if liniowo:
        return y[i] + (y[i + 1] - y[i]) * u
    return (2 * u**3 - 3 * u**2 + 1) * y[i] + (u**3 - 2 * u**2 + u) * h * _nach(x, y, i) + (3 * u**2 - 2 * u**3) * y[i + 1] + (u**3 - u**2) * h * _nach(x, y, i + 1)


def czas(tab, f):  # klatka filmu → chwila sceny, odcinkami liniowo (zatrzymanie = dwa klucze z tym samym czasem)
    return klucze([a for a, _ in tab], [b for _, b in tab], f, True)


def pole(scena, nazwa, f, inaczej):  # liczba albo klucze [(klatka, wartość)] z pola sceny
    w = scena.get(nazwa, inaczej)
    return klucze([a for a, _ in w], [b for _, b in w], f, True) if isinstance(w, list) else w


NOC, NOC_ZIEMI, ZIEMIA = (0.05, 0.05, 0.13), (0.34, 0.36, 0.50), ("ziemia", "linie", "kierunek", "rabaty", "Part")
NOC_ZIEMI_L = (0.14, 0.17, 0.30)  # Blender mnoży światło, a nie zapisaną barwę, i oświetla plac słońcem


def gasnie(scena, nazwa, grupa):  # czy barwę tej części mnoży noc()
    return nazwa == "Noc" or "noc" in scena and grupa.startswith(("tlo/Niebo", "tlo/Lobby")) or nazwa.startswith(scena.get("ciemniej", ((),))[0])


def noc(scena, f, nazwa="", liniowo=True):  # przez co mnożyć barwy nieba i placu w tej klatce (gra zasłania je ciemną ścianą „Noc”, ale szerszy kadr widzi jej brzegi)
    if nazwa == "Noc":
        return 0.05, 0.14, 0.22
    c = scena.get("ciemniej")  # (początki nazw części, ile zostaje z czerwieni, zieleni i błękitu): jasne rzeczy, które przelatują przed kamerą, żeby kadr nie migał
    if c and nazwa.startswith(c[0]):
        return [v if liniowo else v ** (1 / 2.2) for v in c[1]]
    w = pole(scena, "noc", f, 0)
    return [1 - w * (1 - c) for c in ((NOC_ZIEMI_L if liniowo else NOC_ZIEMI) if nazwa in ZIEMIA else NOC)]


def ujecie(scena, f):
    for u in scena["ujecia"]:
        if u["od"] <= f < u["do"]:
            return u
    return scena["ujecia"][-1]


def kadr(scena, f, wersja, kotwice=None):
    """→ skąd (3), dokąd (3), kąt pionowy, przechył; razem z drganiami od uderzeń: "drga": [(klatka, siła w studach)]"""
    u = ujecie(scena, f)
    k = u["pion"] if u.get(wersja) is None else u[wersja]
    if isinstance(k, dict):  # kamera z gry (kotwice gk, gc, gf): ile razy szerszy kąt, o ile dalej, o ile wyżej celuje, o ile w bok
        gk, gc, gf = ([float(v) for v in (kotwice or {})[n][f]] for n in ("gk", "gc", "gf")) if kotwice and f in kotwice.get("gk", {}) else ([0, 5, 10], [0, 5, 0], [50, 0, 0])
        d = [b - a for a, b in zip(gk, gc)]; dl = math.sqrt(sum(v * v for v in d)); d = [v / dl for v in d]
        l = lambda n, z: klucze([q[0] for q in k[n]], [q[1] for q in k[n]], f) if isinstance(k.get(n), list) else k.get(n, z)
        w = [gk[i] - d[i] * l("dalej", 0) for i in range(3)] + [gk[i] - d[i] * (l("dalej", 0) - 10) for i in range(3)] + [2 * math.degrees(math.atan(l("szerzej", 1) * math.tan(math.radians(gf[0]) / 2))), gf[1]]
        w[4] += l("wyzej", 0); w[1] += l("unies", 0)
        b = [-d[2], 0, d[0]]; bl = math.hypot(b[0], b[2]) or 1  # w prawo
        for i in (0, 2):
            w[i] += b[i] / bl * l("bok", 0); w[3 + i] += b[i] / bl * (l("bok", 0) + l("skret", 0))
    else:
        x = [q[0] for q in k]
        w = [klucze(x, [([*q[1], *q[2], q[3], q[4] if len(q) > 4 else 0.0])[i] for q in k], f, u.get("liniowo", False)) for i in range(8)]
    if u.get("za"):  # kamera jedzie za kotwicą (na przykład za kotkiem): klucze są wtedy względem niej
        p = (kotwice or {}).get(u["za"], {}).get(f)
        if p is not None:
            for i in range(3):
                w[i] += float(p[i]); w[3 + i] += float(p[i])
    for f0, sila in scena.get("drga", []):
        e = (f - f0) / 30
        if 0 <= e < 1.2:
            a, b = sila * math.exp(-6 * e) * math.sin(40 * e + 1.2), sila * math.exp(-6 * e) * math.sin(47 * e)
            w[1] += a; w[4] += a * 0.6; w[0] += b * 0.6; w[3] += b * 0.3; w[7] += b * 0.9
    return w[:3], w[3:6], w[6], w[7]
