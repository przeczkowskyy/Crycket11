# -*- coding: utf-8 -*-
"""Baner strzału MAGMA HAMMER. Wszystko z kodu i brył w Blenderze, bez generatora obrazów i bez wzorów.
Pomysł: olbrzymi młot z żarzącą się kocią łapką wbija się w murawę, spod niego tryska lawa, obok leży rozżarzona do białości piłka, a kotek kowal podnosi swój mały młotek.
1. obrazki: płytki i buzia kotka; 2. blender: scena.py stawia bryły i rysuje warstwy; 3. zloz: ogniste tło, poświata i złożenie.
PYTHONUTF8=1 python -B swiat/mlot/baner.py [obrazki] [blender] [zloz]   (bez słów: wszystko; Blender tylko z zamkiem)
Bez napisów i z gładkim lewym brzegiem (barwa TLO_LEWE), bo nazwę, znaki i liczbę goli kładzie na banerze Ksiega: tak samo jak na banerze bracia.
→ robocze/strzaly3/mlot/grafika/baner_mlot.png (2048 × 578, arkusz dla narzedzia/mix/ui.py) i C11BanerMixMlot.png (1024 × 289); pośrednie w …/grafika/baner/
Płytki, światło i kotek te same co w swiat/midas i swiat/bracia. Miary w pikselach banera 1024 × 289: x w prawo, y w górę, z do patrzącego."""
import importlib.util, os, subprocess, sys
import cv2, numpy as np
from PIL import Image

TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); SWIAT = os.path.dirname(TU)


def modul(nazwa, *p):
    s = importlib.util.spec_from_file_location(nazwa, os.path.join(SWIAT, *p)); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m


BR = modul("bracia_baner", "bracia", "baner.py"); MB = BR.MB; IK = modul("mlot_ikona", "mlot", "ikona.py")
GRAF = os.path.join(KOR, "robocze", "strzaly3", "mlot", "grafika")
WY = BR.WY = MB.WY = os.path.join(GRAF, "baner")
PLYTKI = MB.PLYTKI = {n: [] for n in ("Ziemia", "Mlot", "Pilka", "Iskry")}
rampa, hexy, gladko, plytka, roz = MB.rampa, MB.hexy, MB.gladko, MB.plytka, MB.roz
SZ, WYS, X_, Y_, W_, H_ = MB.SZ, MB.WYS, MB.X_, MB.Y_, MB.W_, MB.H_
MX, MY, MT, MKAT = 606, 178, 5.9, -9            # obuch: środek, bok płytki, pochylenie
PX, PY, PR = 470, 70, 8.6                        # piłka: środek, promień w płytkach
CIEN = hexy("14090F")
TLO_LEWE = "2B0E14"
ZAR = [hexy(b) for b in ("FFF6B8", "FFD23C", "FF8A1E", "EC4416", "A81E12")]
BAZ = [hexy(b) for b in ("8C7684", "6E5C6A", "4A3C46", "362B34", "241B24")]
rng = np.random.default_rng(12)


def mlot():
    a = np.full((37, 46), ".")
    IK.naloz(a, IK.trzonek(6, 17, 3), 18, 20, False); IK.naloz(a, IK.glowica(40, 20, 3, 4, IK.LAPKA), 3, 1, False)
    pelne = a != "."
    c, s = np.cos(np.radians(MKAT)), np.sin(np.radians(MKAT))
    def poloz(i, k, z, b, sw):
        x, y = (k - 22.5) * MT, (10.5 - i) * MT
        plytka("Mlot", MX + c * x - s * y, MY + s * x + c * y, z, MT, MKAT, b, sw)
    for i, k in zip(*np.where(pelne)):
        barwa, h, sw, _ = IK.M.B[a[i, k]]
        poloz(i, k, 30 + 9 * h, hexy(barwa) * (1 + rng.uniform(-.03, .03)), 1.25 * sw)
    p = np.pad(pelne, 1); ob = p.copy()
    for d in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        ob |= np.roll(p, d, (0, 1))
    for i, k in zip(*np.where(ob & ~p)):
        poloz(i - 1, k - 1, 20, CIEN, 0)


def pilka():
    """Zwykła piłka z klocków, rozżarzona prawie do białości; łaty zostają ciemne, dookoła pomarańczowy i czarny brzeg."""
    T = 4.9; R = PR; f = (1 + 5 ** .5) / 2
    V = np.array([(0, a, b * f) for a in (1, -1) for b in (1, -1)] + [(a, b * f, 0) for a in (1, -1) for b in (1, -1)] + [(b * f, 0, a) for a in (1, -1) for b in (1, -1)], float); V /= np.linalg.norm(V[0])
    def ob(o, a):
        c, s = np.cos(np.radians(a)), np.sin(np.radians(a))
        return np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[o])
    v0 = V[np.argmax(V[:, 2])]; V = V @ ob("x", -np.degrees(np.arctan2(v0[1], v0[2]))).T; V = V @ (ob("z", 20) @ ob("x", -14) @ ob("y", 16)).T
    L = np.array((-.45, .60, .66)); L /= np.linalg.norm(L)
    for i in range(-12, 12):
        for j in range(-12, 12):
            x, y = j + .5, i + .5; d = np.hypot(x, y); p = (PX + x * T, PY + y * T)
            if d < R:
                n = np.array((x, y, np.sqrt(max(0, R * R - d * d)))) / R; co = V @ n; a = np.argsort(-co); v, s1 = V[a[0]], V[a[1]]
                t = n / co[a[0]] - v; o = s1 / (s1 @ v) - v; k = np.arccos(np.clip(t @ o / (np.linalg.norm(t) * np.linalg.norm(o) + 1e-9), -1, 1))
                czarne = np.linalg.norm(t) < .44 * np.cos(np.radians(36)) / np.cos(np.radians(36) - k)
                q = round((np.clip(n @ L, 0, 1) * .85 + .15 * n[2]) * 6) / 6
                b = rampa(np.array(q), [(0, "2A0C10"), (.6, "4A1816"), (1, "7A2C1C")]) if czarne else rampa(np.array(q), [(0, "FF9A2E"), (.30, "FFC84A"), (.55, "FFF0A8"), (.8, "FFFFFF"), (1, "FFFFFF")])
                plytka("Pilka", *p, 110 + 22 * n[2], T, 0, b, .04 if czarne else .55)
            elif d < R + 1.0:
                plytka("Pilka", *p, 104, T, 0, ZAR[2], .7)
            elif d < R + 2.1:
                plytka("Pilka", *p, 102, T, 0, CIEN)


def ziemia():
    """Popękana murawa z bazaltu: wokół młota płyty wypchnięte wysoko, w szczelinach lawa; w lewo schodzi schodkami do zera."""
    T = 7.6
    for k in range(34, 136):
        x = (k + .5) * T; od = abs(x - MX + 18); pl = k // 3
        h = 2.6 + 4.2 * np.exp(-((od - 74) / 34) ** 2) + 1.6 * (pl * 7 % 5 in (1, 3)) + (pl * 5 % 7 == 0)
        h = int(min(h, (x - 268) / 24))
        lawa = od < 46 or (k * 11 % 17 == 3)
        if lawa:
            h = int(min(4 if od < 30 else 3 if od < 46 else h - 1, (x - 268) / 24))
        if h < 1:
            continue
        for i in range(h + 1):
            y = (i + .5) * T - 9
            if i == h:
                if not lawa:
                    plytka("Ziemia", x, y, 40, T, 0, CIEN)
                continue
            if lawa:
                q = min(3, h - 1 - i + (od > 30)); plytka("Ziemia", x, y, 48, T, 0, ZAR[q], (.85, .72, .55, .40)[q], 0)
            else:
                s = min(4, h - 1 - i + (k % 3 == 2)); plytka("Ziemia", x, y, 50 + 3 * (pl % 2), T, 0, BAZ[s] * (.55 + .45 * gladko(300, 470, x)) * (1 + rng.uniform(-.05, .05)), .03)
    for s in (-1, 1):  # rozbryzg lawy łukiem na obie strony trzonka
        for r, wys, ile in ((112, 118, 15), (64, 84, 10)):
            for i in range(ile):
                u = (i + .5) / ile; b = (9.5 - 5.0 * u) * (1.1 if i % 2 else .9)
                x = MX - 14 + s * (26 + r * u); y = 16 + wys * 4 * u * (1 - u) * (1 - .25 * u) + rng.uniform(-3, 3)
                plytka("Ziemia", x, y, 60, b, float(rng.choice([0, 0, 12, -18])), ZAR[min(3, int(u * 4.2))], (.9, .8, .6, .45)[min(3, int(u * 4.2))], 1 if b > 6 else 0)


def iskry():
    for _ in range(86):
        x, y = rng.uniform(410, 1010), rng.uniform(40, 284)
        if np.hypot(x - PX, y - PY) < 52 or (abs(x - MX) < 135 and abs(y - MY) < 72):
            continue
        b = rng.choice([2.6, 3.6, 5.0], p=[.45, .35, .2])
        plytka("Iskry", x, y, 30, b, float(rng.choice([0, 0, 15, -20])), ZAR[rng.choice([0, 1, 2, 3], p=[.2, .3, .3, .2])], .8, 0)


def obrazki():
    sys.modules["baner"].WY = WY  # malarz z banera motyla zapisuje do mojego folderu
    ziemia(); mlot(); pilka(); iskry(); BR.buzia("rudy", BR.RUDY, "szeroki")
    np.savez(os.path.join(WY, "plytki.npz"), **{n: np.array(p, np.float32) for n, p in PLYTKI.items()})
    print("płytek", {n: len(p) for n, p in PLYTKI.items()})


def tlo():
    """Schodkowe promienie od młota: pomarańcz, czerwień i wino; w lewo gładko do jednej barwy, bo tam Ksiega kładzie napisy."""
    k = 8.3; x, y = np.floor(X_ / k) * k + k / 2, np.floor(Y_ / k) * k + k / 2; gx, gy = MX, MY - 20
    d = np.hypot((x - gx) / 1.25, y - gy); kat = np.degrees(np.arctan2(y - gy, x - gx)) % 360
    a = rampa(np.clip(d / 420, 0, 1), [(0, "F07A20"), (.20, "C24418"), (.42, "8A2418"), (.66, "571518"), (1, TLO_LEWE)])
    b = rampa(np.clip(d / 420, 0, 1), [(0, "FFC24E"), (.20, "F07A24"), (.42, "BE401C"), (.66, "7C201A"), (1, "4A1418")])
    w = np.where(((kat + 7.5) // 15 % 2)[..., None] > 0, b, a)
    w = w * (1 - .50 * gladko(150, 20, y))[..., None]  # przy ziemi ciemniej: tam świeci lawa i piłka
    m = gladko(430, 130, x)[..., None]; w = w * (1 - m) + hexy(TLO_LEWE) * m
    return w * (1 - .25 * gladko(900, 1024, X_))[..., None]


def zloz():
    N = ("mlot", "ziemia", "iskry", "pilka", "kot")
    C = {n: MB.czytaj(n) for n in N}; S = {n: MB.czytaj(n + "_swiatlo") for n in N if n != "kot"}
    zar = np.array((1., .62, .26), np.float32); a = tlo()
    for n in N:
        c, al = C[n]; po = np.zeros_like(a)
        if n != "kot":
            s = S[n][0] * S[n][1]; sila = {"mlot": .8, "ziemia": .85, "iskry": .9, "pilka": 1.1}[n]
            po = (roz(s, 5) * .35 + roz(s, 16) * .45 * zar + roz(s, 42) * .50 * zar * zar) * sila
        else:
            z = sum(S[q][0] * S[q][1] for q in ("mlot", "ziemia", "pilka")); c = c + (roz(z, 40) * .40 + roz(z, 14) * .18) * (.18 + c) * zar  # światło żaru na kotku
        cien = {"kot": .60, "mlot": .60, "pilka": .6, "ziemia": .3}.get(n, 0) * roz(al, 5)[..., None]
        a = a * (1 - cien * (1 - al)) + po * (1 - al)
        a = a * (1 - al) + MB.lagodnie(c + (roz(S[n][0] * S[n][1], 1.6) * .10 if n != "kot" else 0)) * al
    a = MB.lagodnie(a); a = a + np.random.default_rng(1).normal(0, .005, (H_, W_, 1))
    MB.zapisz(os.path.join(WY, "baner.png"), a)
    q = Image.open(os.path.join(WY, "baner.png")).convert("RGB")
    q.save(os.path.join(GRAF, "baner_mlot.png")); q.resize((SZ, WYS), Image.LANCZOS).save(os.path.join(GRAF, "C11BanerMixMlot.png")); print("złożone", q.size)


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True); co = sys.argv[1:] or ["obrazki", "blender", "zloz"]
    if "obrazki" in co:
        obrazki()
    if "blender" in co:
        r = subprocess.run([MB.BL, "-b", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", WY] + [x for x in co if x.startswith("tylko=")], stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace")
        print("\n".join(l for l in (r.stdout + r.stderr).splitlines() if l.strip() and not l.startswith(("Blender ", "Read prefs", "Saved", "Time:", "Fra:")))[-3000:])
        if r.returncode:
            sys.exit(r.returncode)
    if "zloz" in co:
        zloz()
