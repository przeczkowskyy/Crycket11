# -*- coding: utf-8 -*-
"""Strzelec Frost Comet: bryły rudego kota gracza (swiat/postacie/koty_wg_rzutow.py, model bez zmian) i zimowy strój z banera:
niebieska kurtka z białym przodem, futrzany kołnierz i mankiety, kaptur na plecach, błękitny szalik.
python -B modele/skille/lod_kot.py  → zrodla/pojedynek/Ataki/lod/DaneKota.luau. Bryły i zapis tak samo jak w swiat/atak_dziewieciu_zyc/kot_dane.py (przód postaci: +Z, w grze −Z)."""
import math, os, sys
C11 = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, C11)
from swiat.postacie import koty_wg_rzutow as KW  # noqa: E402
from swiat.postacie.biblioteka.postac import macierz_obrotu  # noqa: E402

NIEB, GRANAT, SNIEG, FUTRO, CIEN, SZAL, SZAL2, LOD = "2C6CE0", "1F3F9C", "F4F8FF", "FFFFFF", "CFE2F4", "56C8F4", "2FA0E4", "A6E8FF"
PRZEMALUJ = {"Koszulka": NIEB, "Koszulka rabek": FUTRO, "Rekaw": NIEB, "Spodenki": GRANAT, "Nogawka": GRANAT}


def b(kosc, p, s, c, r=(0, 0, 0), f=0.0, n="Strój", k="blok", **x):
    return dict(k=k, n=n, kosc=kosc, p=p, r=r, s=s, c=c, m="zwykly", f=f, **x)


def stroj():
    w = []
    N = 14  # futrzany kołnierz: nierówne kępki na barkach
    for i in range(N):
        a = 2 * math.pi * (i + .5) / N
        g = (.40, .30, .36, .34, .42, .28, .38)[i % 7]
        x, z = 1.00 * math.cos(a), .80 * math.sin(a)
        w.append(b("UpperTorso", (x, 1.60 + .05 * (i % 2), z), (.44, g, .34), FUTRO if i % 3 else CIEN, r=(0, -math.degrees(math.atan2(.80 * math.cos(a), -1.00 * math.sin(a))), 0), f=.07))
    N = 14  # szalik nad kołnierzem: dwa błękity na zmianę
    for i in range(N):
        a = 2 * math.pi * i / N
        x, z = .90 * math.cos(a), .84 * math.sin(a)
        w.append(b("UpperTorso", (x, 1.87 - .05 * math.sin(a), z), (.43, .26, .22), SZAL if i % 2 else SZAL2, r=(0, -math.degrees(math.atan2(.84 * math.cos(a), -.90 * math.sin(a))), 0), f=.05))
    w.append(b("UpperTorso", (-.34, 1.80, .94), (.40, .44, .22), SZAL, r=(0, 0, 12), f=.06))  # węzeł
    # kurtka: biały przód z niebieskimi pasami i zamkiem, kaptur z futrem na plecach
    w.append(b("UpperTorso", (0, 1.30, .545), (.86, .56, .05), SNIEG))
    for x in (-.29, 0, .29):
        w.append(b("UpperTorso", (x, 1.30, .575), (.09 if x else .07, .56, .03), NIEB if x else CIEN))
    w.append(b("UpperTorso", (0, 1.50, -.72), (1.06, .62, .40), NIEB, r=(-12, 0, 0), f=.10))
    w.append(b("UpperTorso", (0, 1.24, -.74), (.70, .30, .30), GRANAT, r=(-12, 0, 0), f=.08))
    w.append(b("UpperTorso", (0, 1.80, -.86), (1.20, .20, .34), FUTRO, r=(-12, 0, 0), f=.07))
    # płatek śniegu na plecach pod kapturem byłby zasłonięty, więc siedzi na ramionach
    for s in (1, -1):
        k = "Left" if s > 0 else "Right"
        w.append(b(k + "UpperArm", (.86 * s, 1.67, 0), (.66, .16, .66), SNIEG, f=.04))
        w.append(b(k + "LowerArm", (.86 * s, 1.33, 0), (.62, .22, .62), FUTRO, f=.08))
        for sx, sy in ((.30, .07), (.07, .30)):
            w.append(b(k + "UpperArm", ((.86 + .325) * s, 1.50, 0), (.03, sy, sx), LOD))
        w.append(b(k + "UpperLeg", (.30 * s, .50, 0), (.66, .13, .68), FUTRO, f=.05))
        w.append(b("Head", (.42 * s, 3.02, .79), (.42, .085, .05), "7A3410", r=(0, 0, 17 * s)))  # zdecydowane brwi
    return w


def bryla(c):
    """wierzchołki i ściany (wielokąty) w układzie bryły"""
    k, (sx, sy, sz) = c["k"], c["s"]
    if k == "blok":
        f, h = min(c.get("f", 0), .45 * min(sx, sy, sz)), (sx / 2, sy / 2, sz / 2)
        if f < .004:
            v = [(x * h[0], y * h[1], z * h[2]) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
            return v, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        v, nr, s = [], {}, []
        for x in (-1, 1):
            for y in (-1, 1):
                for z in (-1, 1):
                    for o in range(3):
                        nr[x, y, z, o] = len(v)
                        v.append(tuple(q * h[i] if i == o else q * (h[i] - f) for i, q in enumerate((x, y, z))))
        for o in range(3):
            a, d = [i for i in range(3) if i != o]
            for q in (-1, 1):
                r = []
                for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                    t = [0, 0, 0]
                    t[o], t[a], t[d] = q, i, j
                    r.append(nr[(*t, o)])
                s.append(tuple(r))
            for i in (-1, 1):
                for j in (-1, 1):
                    t = [0, 0, 0]
                    t[a], t[d] = i, j
                    p, q = list(t), list(t)
                    p[o], q[o] = -1, 1
                    s.append((nr[(*p, a)], nr[(*q, a)], nr[(*q, d)], nr[(*p, d)]))
        return v, s + [tuple(nr[x, y, z, o] for o in range(3)) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    if k == "ostroslup":
        (tx, tz), (dx, dz) = c["gora"], c.get("pg", (0, 0))
        q = ((-1, -1), (1, -1), (1, 1), (-1, 1))
        v = [(x * sx / 2, -sy / 2, z * sz / 2) for x, z in q] + [(dx + x * tx / 2, sy / 2, dz + z * tz / 2) for x, z in q]
        return v, [(0, 1, 2, 3), (4, 5, 6, 7)] + [(i, (i + 1) % 4, (i + 1) % 4 + 4, i + 4) for i in range(4)]
    if k == "walec":
        n = c.get("seg", 12)
        v = [(math.cos(2 * math.pi * (i + .5) / n) * sx / 2, y * sy / 2, math.sin(2 * math.pi * (i + .5) / n) * sz / 2) for y in (-1, 1) for i in range(n)]
        return v, [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)]
    raise ValueError(k)


def main():
    d = KW.zbuduj_kota("czlowiek").json()
    staw = {k["n"]: k["staw"] for k in d["kosci"]}
    siatki, kolory = {}, {}
    for c in d["czesci"] + stroj():
        kol = kolory.setdefault(PRZEMALUJ.get(c["n"], c["c"]), len(kolory) + 1)
        R = macierz_obrotu(*c["r"])
        v, sc = bryla(c)
        g = siatki.setdefault(c["kosc"], ([], []))
        baza, o = len(g[0]), staw[c["kosc"]]
        for q in v:
            w = [c["p"][i] - o[i] + sum(R[i][j] * q[j] for j in range(3)) for i in range(3)]
            g[0].append((round(-w[0] * 1000), round(w[1] * 1000), round(-w[2] * 1000)))
        sr = [sum(q[i] for q in g[0][baza:]) / len(v) for i in range(3)]
        for s in sc:
            P = [g[0][baza + i] for i in s]
            a, e = [P[1][i] - P[0][i] for i in range(3)], [P[2][i] - P[0][i] for i in range(3)]
            n = (a[1] * e[2] - a[2] * e[1], a[2] * e[0] - a[0] * e[2], a[0] * e[1] - a[1] * e[0])
            if sum(n[i] * (sum(q[i] for q in P) / len(P) - sr[i]) for i in range(3)) < 0:
                s = tuple(reversed(s))
            g[1].extend((baza + s[0] + 1, baza + s[i] + 1, baza + s[i + 1] + 1, kol) for i in range(1, len(s) - 1))
    out = ["-- Wygenerowane przez modele/skille/lod_kot.py z rudego kota gracza (koty_wg_rzutow, rasa człowiek). Nie poprawiaj ręcznie.",
           "-- kosci: staw w spoczynku i rodzic; siatki: v = x,y,z w tysięcznych od stawu, t = trzy wierzchołki i numer barwy.", "return {", "\tkosci = {"]
    for k in d["kosci"]:
        if k["n"] not in ("Root", "HumanoidRootNode", "HatPivot", "StaffPivot"):
            out.append('\t\t{ "%s", "%s", %g, %g, %g },' % (k["n"], "" if k["rodzic"] == "HumanoidRootNode" else k["rodzic"], -k["staw"][0], k["staw"][1], -k["staw"][2]))
    out += ["\t},", "\tbarwy = { %s }," % ", ".join('"%s"' % k for k in kolory), "\tsiatki = {"]
    for kosc, (v, t) in siatki.items():
        out.append('\t\t{ kosc = "%s", neon = false, v = { %s }, t = { %s } },' % (kosc, ",".join("%d,%d,%d" % q for q in v), ",".join("%d,%d,%d,%d" % q for q in t)))
    cel = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "lod", "DaneKota.luau")
    open(cel, "w", encoding="utf-8", newline="\n").write("\n".join(out + ["\t},", "}"]) + "\n")
    print("siatek", len(siatki), "trójkątów", sum(len(t) for _, t in siatki.values()), "znaków", os.path.getsize(cel))


if __name__ == "__main__":
    main()
