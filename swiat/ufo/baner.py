# -*- coding: utf-8 -*-
"""Baner strzału UFO INVASION (円盤襲来). Wszystko z kodu i brył w Blenderze, bez generatora obrazów i bez wzorów.
Pomysł: nad nocną łąką wisi spodek z zielonym kotkiem i limonkowym promieniem porywa piłkę razem z kępami trawy, a rudy kotek w opasce z czułkami łapie go na kciuk jak autostopowicz.
1. obrazki: płytki i buzia kotka; 2. blender: scena.py stawia bryły i rysuje warstwy; 3. zloz: granatowe tło, poświata i złożenie.
PYTHONUTF8=1 python -B swiat/ufo/baner.py [obrazki] [blender] [zloz]   (bez słów: wszystko; Blender tylko z zamkiem)
Bez napisów i z gładkim lewym brzegiem (barwa TLO_LEWE), bo nazwę, znaki i liczbę goli kładzie na banerze Ksiega: tak samo jak na banerze bracia.
→ robocze/strzaly3/ufo/grafika/baner_ufo.png (2048 × 578, arkusz dla narzedzia/mix/ui.py) i C11BanerMixUfo.png (1024 × 289); pośrednie w …/grafika/baner/
Płytki, światło i kotek te same co w swiat/midas i swiat/bracia, spodek ten sam co na ikonie. Miary w pikselach banera 1024 × 289: x w prawo, y w górę, z do patrzącego."""
import importlib.util, os, subprocess, sys
import numpy as np
from PIL import Image

TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); SWIAT = os.path.dirname(TU)


def modul(nazwa, *p):
    s = importlib.util.spec_from_file_location(nazwa, os.path.join(SWIAT, *p)); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m


BR = modul("bracia_baner", "bracia", "baner.py"); MB = BR.MB; IK = modul("ufo_ikona", "ufo", "ikona.py")
GRAF = os.path.join(KOR, "robocze", "strzaly3", "ufo", "grafika")
WY = BR.WY = MB.WY = os.path.join(GRAF, "baner")
PLYTKI = MB.PLYTKI = {n: [] for n in ("Gwiazdy", "Promien", "Laka", "Spodek", "Pilka", "Kepy")}
rampa, hexy, gladko, plytka, roz = MB.rampa, MB.hexy, MB.gladko, MB.plytka, MB.roz
SZ, WYS, X_, Y_, W_, H_ = MB.SZ, MB.WYS, MB.X_, MB.Y_, MB.W_, MB.H_
UX, UY, UT, UKAT = 566, 204, 6.5, -5              # spodek: środek rysunku, bok płytki, pochylenie
PX, PY, PR = 560, 66, 8.2                         # piłka: środek, promień w płytkach
CIEN = hexy("0E0A26")
TLO_LEWE = "10164A"
LIM = [hexy(b) for b in ("F0FFC0", "C8FF5A", "8CF050", "50C850", "2C8E52")]
TRAWA = [hexy(b) for b in ("4E8A8C", "34687E", "264E70", "1C3A60", "16294E")]  # łąka w nocy
SWIECI = [hexy(b) for b in ("DCFF8C", "A6F25A", "62D054", "35A052", "1F6E50")]  # łąka w promieniu
rng = np.random.default_rng(21)


def rysunek(gr, a, sx, sy, T, kat, z0, jasno=1.):
    """Obrazek ze znaków ikony na płytkach: wysokość i świecenie z IK.M.B, ciemna kreska dookoła."""
    h, s = a.shape; c, d = np.cos(np.radians(kat)), np.sin(np.radians(kat)); pelne = a != "."
    def poloz(i, k, z, b, sw, w=1):
        x, y = (k - (s - 1) / 2) * T, ((h - 1) / 2 - i) * T; plytka(gr, sx + c * x - d * y, sy + d * x + c * y, z, T, kat, b, sw, w)
    for i, k in zip(*np.where(pelne)):
        barwa, wys, sw, gl = IK.M.B[a[i, k]]; poloz(i, k, z0 + 9 * wys * T / 6, hexy(barwa) * jasno * (1 + rng.uniform(-.03, .03)), 1.2 * sw * jasno, 0 if gl and a[i, k] in "ewEn" else 1)
    p = np.pad(pelne, 1); ob = p.copy()
    for q in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        ob |= np.roll(p, q, (0, 1))
    for i, k in zip(*np.where(ob & ~p)):
        poloz(i - 1, k - 1, z0 - 8, CIEN, 0)


def spodek():
    a = np.full((23, 40), ".")
    IK.naloz(a, IK.CZULKI, 12, 0, False); IK.naloz(a, IK.GLOWA, 11, 4, False); IK.naloz(a, IK.spodek(40), 0, 16, False)
    rysunek("Spodek", a, UX, UY, UT, UKAT, 60, 1.16)
    m = np.full((7, 13), "."); IK.naloz(m, ["....hhggg....", "...hewgewg...", "...ggggggg...", ".12222222223.", "iYYiRRiYYiRRi", ".33333333333.", "....lllll...."], 0, 0, False)
    rysunek("Gwiazdy", m, 742, 246, 3.5, 9, 12, .85); rysunek("Gwiazdy", m, 424, 226, 2.7, -10, 10, .62)  # dwa dalekie spodki


def promien():
    """Stożek z poziomych pierścieni, od dyszy spodka po łąkę; co trzeci rząd jaśniejszy."""
    T = UT; c = np.tan(np.radians(UKAT)); n = 21
    for i in range(n):
        y = UY - 7.4 * UT * 1.0 - 30 - (i - 3) * T; u = i / (n - 1); r = 56 + 74 * u; sr = UX - 6 - 2 * u
        for k in range(-24, 25):
            x = sr + k * T; q = abs(x - sr) / r
            if q > 1 or y > UY - 62 + (x - UX) * c + 4:
                continue
            pas = i % 3 == 0
            b, sw = (LIM[3], .34) if q > .86 else ((LIM[0], .62) if q < .30 else (LIM[1], .56)) if pas else ((LIM[1], .54) if q < .30 else (LIM[2], .46))
            plytka("Promien", x, y, 20, T, 0, b, sw, 0)
        for s in (-1, 1):
            if y <= UY - 62 + (s * r - 6) * c + 4:
                plytka("Promien", sr + s * (int(r / T) + 1) * T, y, 16, T, 0, CIEN)


def pilka():
    """Zwykła piłka z klocków, od dołu i z boków muśnięta limonkowym światłem."""
    T = 4.9; R = PR; f = (1 + 5 ** .5) / 2
    V = np.array([(0, a, b * f) for a in (1, -1) for b in (1, -1)] + [(a, b * f, 0) for a in (1, -1) for b in (1, -1)] + [(b * f, 0, a) for a in (1, -1) for b in (1, -1)], float); V /= np.linalg.norm(V[0])
    def ob(o, a):
        c, s = np.cos(np.radians(a)), np.sin(np.radians(a))
        return np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[o])
    v0 = V[np.argmax(V[:, 2])]; V = V @ ob("x", -np.degrees(np.arctan2(v0[1], v0[2]))).T; V = V @ (ob("z", -16) @ ob("x", 12) @ ob("y", -14)).T
    L = np.array((-.40, .66, .64)); L /= np.linalg.norm(L)
    for i in range(-12, 12):
        for j in range(-12, 12):
            x, y = j + .5, i + .5; d = np.hypot(x, y); p = (PX + x * T, PY + y * T)
            if d < R:
                n = np.array((x, y, np.sqrt(max(0, R * R - d * d)))) / R; co = V @ n; a = np.argsort(-co); v, s1 = V[a[0]], V[a[1]]
                t = n / co[a[0]] - v; o = s1 / (s1 @ v) - v; k = np.arccos(np.clip(t @ o / (np.linalg.norm(t) * np.linalg.norm(o) + 1e-9), -1, 1))
                czarne = np.linalg.norm(t) < .44 * np.cos(np.radians(36)) / np.cos(np.radians(36) - k)
                q = round((np.clip(n @ L, 0, 1) * .85 + .15 * n[2]) * 6) / 6
                b = rampa(np.array(q), [(0, "0C1030"), (.6, "1C1C40"), (1, "3C4270")]) if czarne else rampa(np.array(q), [(0, "7FC47C"), (.22, "B4E6A0"), (.42, "D9E6F4"), (.7, "FFFFFF"), (1, "FFFFFF")])
                plytka("Pilka", *p, 110 + 22 * n[2], T, 0, b, .04 if czarne else .20)
            elif d < R + 1.1:
                plytka("Pilka", *p, 102, T, 0, CIEN)


def laka():
    """Nocna łąka schodkami; pod spodkiem świeci na limonkowo i ma wydeptany krąg, w lewo schodzi do zera."""
    T = 7.6
    for k in range(34, 136):
        x = (k + .5) * T; od = abs(x - PX); w = float(gladko(210, 60, np.array(od)))
        h = 3 + (k * 7 % 5 in (1, 3)) + (k * 5 % 7 == 0) - (od < 96) - (od < 62)
        h = int(min(h, (x - 268) / 26))
        if h < 1:
            continue
        for i in range(h + 1):
            y = (i + .5) * T - 9
            if i == h:
                plytka("Laka", x, y, 40, T, 0, CIEN); continue
            s = min(4, h - 1 - i + (k % 4 == 2 and i == h - 1)); b = TRAWA[s] * (1 - w) + SWIECI[s] * w
            plytka("Laka", x, y, 48 + 3 * (k % 2), T, 0, b * (.55 + .45 * gladko(300, 470, np.array(x))) * (1 + rng.uniform(-.05, .05)), .03 + .34 * w)


def kepy():
    """Kępki trawy, ziemi i klocki światła, które promień unosi razem z piłką."""
    for x, y, kat, m in ((498, 62, 18, 0), (628, 88, -22, 1), (606, 34, 12, 1), (512, 112, -14, 1), (640, 40, 30, 0)):
        T = 4.6; w = [".g.g.", "ggggg", "brbbr", ".bbr."] if m == 0 else ["g.g", "ggg", ".b."]
        c, s = np.cos(np.radians(kat)), np.sin(np.radians(kat)); a = np.array([list(q) for q in w]); p = np.pad(a != ".", 1); ob = p.copy()
        for q in ((0, 1), (1, 0), (0, -1), (-1, 0)):
            ob |= np.roll(p, q, (0, 1))
        for i, k in zip(*np.where(ob)):
            u, v = (k - 1 - (a.shape[1] - 1) / 2) * T, ((a.shape[0] - 1) / 2 - i + 1) * T; zn = a[i - 1, k - 1] if p[i, k] else ""
            plytka("Kepy", x + c * u - s * v, y + s * u + c * v, 90 if zn else 82, T, kat, {"g": hexy("7CE05A") if i == 1 else hexy("3EA850"), "b": hexy("6A4A5C"), "r": hexy("8A6470"), "": CIEN}[zn], .10 if zn == "g" else 0)
    for _ in range(46):
        u = rng.uniform(0, 1); x, y = PX + rng.uniform(-1, 1) * (118 - 60 * u), 16 + 116 * u
        if np.hypot(x - PX, y - PY) > 52:
            plytka("Kepy", x, y, 60, rng.choice([2.8, 3.8, 5.0]), float(rng.choice([0, 0, 15, -20])), LIM[rng.choice([0, 1])], .8, 0)


def gwiazdy():
    for _ in range(120):
        x, y = rng.uniform(300, 1016), rng.uniform(52, 284)
        if rng.uniform() > (x - 270) / 260:
            continue
        b = rng.choice([2.0, 2.8, 4.0], p=[.5, .35, .15]); plytka("Gwiazdy", x, y, 2, b, 0, hexy(rng.choice(["FFFFFF", "BFD4FF", "FFE79A", "FFB4DC"], p=[.5, .3, .1, .1])), .85, 0)
    for x, y in ((476, 262), (694, 168), (1000, 226), (782, 262)):  # cztery większe, na krzyż
        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1), (2, 0), (-2, 0), (0, 2), (0, -2)):
            plytka("Gwiazdy", x + dx * 3.2, y + dy * 3.2, 4, 3.2, 0, hexy("FFFFFF" if abs(dx) + abs(dy) < 2 else "A8C4FF"), .95 if abs(dx) + abs(dy) < 2 else .6, 0)


def obrazki():
    sys.modules["baner"].WY = WY  # malarz z banera motyla zapisuje do mojego folderu
    gwiazdy(); promien(); laka(); spodek(); pilka(); kepy(); BR.buzia("rudy", BR.RUDY, "szeroki")
    np.savez(os.path.join(WY, "plytki.npz"), **{n: np.array(p, np.float32) for n, p in PLYTKI.items()})
    print("płytek", {n: len(p) for n, p in PLYTKI.items()})


def tlo():
    """Schodkowe promienie nocy od spodka: indygo i granat; w lewo gładko do jednej barwy, bo tam Ksiega kładzie napisy."""
    k = 8.3; x, y = np.floor(X_ / k) * k + k / 2, np.floor(Y_ / k) * k + k / 2; gx, gy = UX, UY - 20
    d = np.hypot((x - gx) / 1.25, y - gy); kat = np.degrees(np.arctan2(y - gy, x - gx)) % 360
    a = rampa(np.clip(d / 420, 0, 1), [(0, "4A68E4"), (.20, "3448BE"), (.42, "26308E"), (.66, "1A2068"), (1, TLO_LEWE)])
    b = rampa(np.clip(d / 420, 0, 1), [(0, "7E9CFF"), (.20, "5068E0"), (.42, "3844B0"), (.66, "262C82"), (1, "1A1F62")])
    w = np.where(((kat + 7.5) // 15 % 2)[..., None] > 0, b, a)
    m = gladko(430, 130, x)[..., None]; w = w * (1 - m) + hexy(TLO_LEWE) * m
    return w * (1 - .25 * gladko(900, 1024, X_))[..., None]


def zloz():
    N = ("gwiazdy", "promien", "laka", "spodek", "kepy", "pilka", "kot")
    C = {n: MB.czytaj(n) for n in N}; S = {n: MB.czytaj(n + "_swiatlo") for n in N if n != "kot"}
    zar = np.array((.62, 1., .42), np.float32); a = tlo()
    for n in N:
        c, al = C[n]; po = np.zeros_like(a)
        if n != "kot":
            s = S[n][0] * S[n][1]; sila = {"gwiazdy": .8, "promien": .75, "laka": .5, "spodek": .8, "pilka": .4, "kepy": .7}[n]; w = 1. if n in ("gwiazdy", "spodek") else zar
            po = (roz(s, 5) * .35 + roz(s, 16) * .45 * w + roz(s, 42) * .50 * w * w) * sila
        else:
            z = sum(S[q][0] * S[q][1] for q in ("promien", "laka", "spodek")); c = c + (roz(z, 40) * .26 + roz(z, 14) * .14) * (.18 + c) * zar  # światło promienia na kotku
        cien = {"kot": .60, "spodek": .60, "pilka": .45, "kepy": .3, "laka": .3}.get(n, 0) * roz(al, 5)[..., None]
        a = a * (1 - cien * (1 - al)) + po * (1 - al)
        a = a * (1 - al) + MB.lagodnie(c + (roz(S[n][0] * S[n][1], 1.6) * .10 if n != "kot" else 0)) * al
    a = MB.lagodnie(a); a = a + np.random.default_rng(1).normal(0, .005, (H_, W_, 1))
    MB.zapisz(os.path.join(WY, "baner.png"), a)
    q = Image.open(os.path.join(WY, "baner.png")).convert("RGB")
    q.save(os.path.join(GRAF, "baner_ufo.png")); q.resize((SZ, WYS), Image.LANCZOS).save(os.path.join(GRAF, "C11BanerMixUfo.png")); print("złożone", q.size, "lewy brzeg", q.resize((SZ, WYS)).getpixel((3, 144)))


def plasko():
    """Szybki podgląd bez Blendera i bez kotka: same płytki na tle."""
    import cv2
    a = (np.clip(tlo(), 0, 1) * 255).astype(np.uint8).copy()
    for n, p in PLYTKI.items():
        for x, y, z, bok, kat, r, g, b, sw, _ in sorted(p, key=lambda q: q[2]):
            c, s = np.cos(np.radians(kat)) * bok / 2, np.sin(np.radians(kat)) * bok / 2
            w = np.array([(x + c * i - s * j, WYS - (y + s * i + c * j)) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))]) * 2; cv2.fillPoly(a, [np.round(w).astype(int)], tuple(int(255 * min(1, q * (.8 + .4 * sw))) for q in (r, g, b)))
    Image.fromarray(a).resize((SZ, WYS), Image.LANCZOS).save(os.path.join(WY, "plasko.png")); print(os.path.join(WY, "plasko.png"))


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True); co = sys.argv[1:] or ["obrazki", "blender", "zloz"]
    if "obrazki" in co or "plasko" in co:
        obrazki()
    if "plasko" in co:
        plasko()
    if "blender" in co:
        r = subprocess.run([MB.BL, "-b", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", WY] + [x for x in co if x.startswith("tylko=")], stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace")
        print("\n".join(l for l in (r.stdout + r.stderr).splitlines() if l.strip() and not l.startswith(("Blender ", "Read prefs", "Saved", "Time:", "Fra:")))[-3000:])
        if r.returncode:
            sys.exit(r.returncode)
    if "zloz" in co:
        zloz()
