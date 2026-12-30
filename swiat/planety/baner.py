# -*- coding: utf-8 -*-
"""Baner strzału SATURN SLINGSHOT. Wszystko z kodu i brył w Blenderze, bez generatora obrazów i bez wzorów.
Pomysł: kotek astronom naciąga obiema łapami pierścień olbrzymiego Saturna z kocimi uszami jak gumę procy, na gumie czeka piłka, z boku śpią Mars i Neptun, a dookoła świecą orbity.
1. obrazki: płytki i buzia kotka; 2. blender: scena.py stawia bryły i rysuje warstwy; 3. zloz: granatowe niebo z drogą mleczną, poświata i złożenie.
PYTHONUTF8=1 python -B swiat/planety/baner.py [obrazki] [blender] [zloz] [tylko=kot]   (bez słów: wszystko; Blender tylko z zamkiem)
Bez napisów i z gładkim lewym brzegiem (barwa TLO_LEWE), bo nazwę, znaki i liczbę goli kładzie na banerze Ksiega: tak samo jak na banerze bracia.
→ robocze/strzaly3/planety/grafika/baner_planety.png (2048 × 578, arkusz dla narzedzia/mix/ui.py) i C11BanerMixPlanety.png (1024 × 289); pośrednie w …/grafika/baner/
Płytki, światło i kotek te same co w swiat/midas i swiat/bracia. Miary w pikselach banera 1024 × 289: x w prawo, y w górę, z do patrzącego."""
import importlib.util, os, subprocess, sys
import cv2, numpy as np
from PIL import Image

TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); SWIAT = os.path.dirname(TU)


def modul(nazwa, *p):
    s = importlib.util.spec_from_file_location(nazwa, os.path.join(SWIAT, *p)); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m


BR = modul("bracia_baner", "bracia", "baner.py"); MB = BR.MB
GRAF = os.path.join(KOR, "robocze", "strzaly3", "planety", "grafika")
WY = BR.WY = MB.WY = os.path.join(GRAF, "baner")
PLYTKI = MB.PLYTKI = {n: [] for n in ("Niebo", "Planety", "GumaTyl", "Saturn", "Guma", "Pilka")}
rampa, hexy, gladko, plytka, roz = MB.rampa, MB.hexy, MB.gladko, MB.plytka, MB.roz
SZ, WYS, X_, Y_, W_, H_ = MB.SZ, MB.WYS, MB.X_, MB.Y_, MB.W_, MB.H_
T = 5.6                                          # bok płytki
SX, SY, SR = 566, 150, 104                       # Saturn: środek i promień
LX, LY = 806, 92                                 # koniec gumy: łapy kotka (dalej prowadzi ją scena.py)
PX, PY, PR = 700, 62, 7.6                        # piłka: środek, promień w płytkach
CIEN = hexy("0A0C30")
TLO_LEWE = "10184A"
PASY = [hexy(b) for b in ("FFF6D2", "FFD24A", "F9B23A", "F29A2C", "2A2C78", "FFE08A", "4CE6DA")]  # pierścień od zewnątrz do środka
ZLOTY = [hexy(b) for b in ("FFF6CE", "FFEAA0", "FFD762", "F3B240", "CC8A3C", "8E5C4A")]
BURSZ = [hexy(b) for b in ("FFE9A8", "FFD06A", "F9AE38", "DB8428", "AC6030", "784244")]
RUDY = [hexy(b) for b in ("FFC09A", "FA9562", "E46C3E", "BE4C2C", "8E3434", "5E2644")]
MORZE = [hexy(b) for b in ("C4FFF4", "80E8F0", "46B4E0", "2A8CCB", "2069AC", "204C88")]
rng = np.random.default_rng(21)

BUZIA = [  # 25 × 14, oczy patrzą w stronę kotka
    "..eee...............eee..",
    ".eeehh.............eeehh.",
    ".eeehh.............eeehh.",
    ".eeeee....nnnnn....eeeee.",
    ".eeeee....nnnnn....eeeee.",
    ".ehhee.....nnn.....ehhee.",
    "..eee.......e.......eee..",
    "rrr.........e.........rrr",
    "rrrr...e...eee...e...rrrr",
    ".rr....eeeee.eeeee....rr.",
    "........eee...eee........"]


def kula(gr, cx, cy, r, ton, z0, buzia=None, by=0, pasy=(), uszy=False, zam=False):
    n = int(r / T) + 2; pelne = {}
    for i in range(-n, n + 1):
        for k in range(-n, n + 1):
            x, y = k * T, i * T; d = np.hypot(x, y) / r
            if d <= 1.0:
                z3 = np.sqrt(max(0, 1 - d * d)); j = np.clip(-.42 * x / r + .60 * y / r + .68 * z3, 0, 1)
                t = 5 - int(np.searchsorted((.12, .30, .50, .72, .92), j)); w = ton
                if pasy and int(np.floor((y / r + .10 * x / r + 1) * 7)) in pasy:
                    w = BURSZ if ton is ZLOTY else ton; t = min(5, t + (w is ton))
                pelne[k, i] = (w[t], z0 + 26 * z3)
    if uszy:
        for s in (-1, 1):
            h = 9
            for i in range(h):
                sz = (h - i) * .56
                for k in range(-6, 7):
                    if -sz - .2 <= k - s * i * .16 <= sz + .2:
                        p = (int(round(s * 11.4)) + k, int(round(.62 * r / T)) + i + 1)
                        if p not in pelne:
                            sr = abs(k - s * i * .16) < sz - 1.9 and i < h - 3
                            pelne[p] = (hexy("FF8E9C") if sr else ZLOTY[2 if s < 0 else 3] if i < h - 2 else ZLOTY[1], z0 - 6)
    if buzia:
        q = {"e": hexy("1A1440"), "h": hexy("FFFFFF"), "n": hexy("FF8E9C"), "r": hexy("FF9AA6")}
        for i, l in enumerate(buzia):
            for k, z in enumerate(l):
                if z != ".":
                    p = (k - len(l) // 2, by - i); pelne[p] = (q[z], pelne.get(p, (0, z0 + 20))[1] + 5)
    if zam:  # zamknięte oczy i uśmiech
        for s in (-1, 1):
            for k, i in ((2, 0), (3, -1), (4, 0)):
                p = (s * k, i + 1); pelne[p] = (hexy("1A1440"), z0 + 30)
        pelne[0, -1] = (hexy("FF8E9C"), z0 + 30); pelne[-1, -2] = pelne[1, -2] = pelne[0, -3] = (hexy("1A1440"), z0 + 30)
    for (k, i), (b, z) in pelne.items():
        plytka(gr, cx + k * T, cy + i * T, z, T, 0, b * (1 + rng.uniform(-.025, .025)), .10)
    for k, i in list(pelne):
        for dk, di in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (k + dk, i + di) not in pelne:
                pelne[k + dk, i + di] = 0; plytka(gr, cx + (k + dk) * T, cy + (i + di) * T, z0 - 12, T, 0, CIEN)


def guma():
    """Pierścień Saturna naciągnięty do łap: otoczka elipsy wokół planety i małej pętli przy kotku; barwne pasy liczy odległość od brzegu."""
    kat = np.linspace(0, 2 * np.pi, 160, endpoint=False); c, s = np.cos(np.radians(-5)), np.sin(np.radians(-5))
    ex, ey = 1.52 * SR * np.cos(kat), .46 * SR * np.sin(kat); cy = SY - 34
    e1 = np.stack([SX + c * ex - s * ey, cy + s * ex + c * ey], 1); e2 = np.stack([LX + 16 * np.cos(kat), LY + 17 * np.sin(kat)], 1)
    ot = cv2.convexHull(np.concatenate([e1, e2]).astype(np.float32)); szer = 36.; jest = {}
    lx, ly = LX - SX, LY - cy
    for i in range(0, 60):
        for k in range(60, 160):
            x, y = (k + .5) * T, (i + .5) * T
            if x > LX - 6:
                continue
            d = cv2.pointPolygonTest(ot, (float(x), float(y)), True)
            przod = (y - cy) - ly / lx * (x - SX) < 0
            w = szer * (1 if przod else .62) * (1 - .42 * np.clip((x - SX) / lx, 0, 1))
            if 0 <= d < w:
                jest[k, i] = (przod, PASY[min(6, int(d / w * 7))])
    for (k, i), (przod, b) in jest.items():
        swiec = b[2] < .35 or b[0] < .4
        plytka("Guma" if przod else "GumaTyl", (k + .5) * T, (i + .5) * T, 92 if przod else 6, T, 0, b * (1 if przod else .78), (.42 if swiec else .30) * (1 if przod else .5) * (0 if b[0] < .2 and b[2] < .5 else 1))
    for k, i in list(jest):
        for dk, di in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            p = (k + dk, i + di)
            if p not in jest and (p[0] + .5) * T < LX - 6:
                jest[p] = 0; plytka("Guma" if jest[k, i] and jest[k, i][0] else "GumaTyl", (p[0] + .5) * T, (p[1] + .5) * T, 84 if jest[k, i] and jest[k, i][0] else 0, T, 0, CIEN)


def pilka():
    """Zwykła piłka z klocków, siedzi na gumie."""
    t_ = 4.9; R = PR; f = (1 + 5 ** .5) / 2
    V = np.array([(0, a, b * f) for a in (1, -1) for b in (1, -1)] + [(a, b * f, 0) for a in (1, -1) for b in (1, -1)] + [(b * f, 0, a) for a in (1, -1) for b in (1, -1)], float); V /= np.linalg.norm(V[0])

    def ob(o, a):
        c, s = np.cos(np.radians(a)), np.sin(np.radians(a))
        return np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[o])
    v0 = V[np.argmax(V[:, 2])]; V = V @ ob("x", -np.degrees(np.arctan2(v0[1], v0[2]))).T; V = V @ (ob("z", 8) @ ob("x", -12) @ ob("y", -14)).T
    L = np.array((-.45, .60, .66)); L /= np.linalg.norm(L)
    for i in range(-11, 11):
        for j in range(-11, 11):
            x, y = j + .5, i + .5; d = np.hypot(x, y); p = (PX + x * t_, PY + y * t_)
            if d < R:
                n = np.array((x, y, np.sqrt(max(0, R * R - d * d)))) / R; co = V @ n; a = np.argsort(-co); v, s1 = V[a[0]], V[a[1]]
                t = n / co[a[0]] - v; o = s1 / (s1 @ v) - v; k = np.arccos(np.clip(t @ o / (np.linalg.norm(t) * np.linalg.norm(o) + 1e-9), -1, 1))
                czarne = np.linalg.norm(t) < .44 * np.cos(np.radians(36)) / np.cos(np.radians(36) - k)
                q = round((np.clip(n @ L, 0, 1) * .85 + .15 * n[2]) * 6) / 6
                b = rampa(np.array(q), [(0, "0B0A20"), (.6, "1A1B38"), (1, "3C4270")]) if czarne else rampa(np.array(q), [(0, "6F78A8"), (.35, "9FAACB"), (.62, "D5DEF0"), (.85, "FFFFFF"), (1, "FFFFFF")])
                plytka("Pilka", *p, 120 + 22 * n[2], t_, 0, b, .04 if czarne else .20)
            elif d < R + 1.1:
                plytka("Pilka", *p, 112, t_, 0, CIEN)


def niebo():
    """Orbity z jasnych klocków dookoła Saturna i gwiazdy; w lewo gasną, bo tam stoją napisy."""
    for r, b, faza in ((166, "FFD24A", 0), (232, "4CE6DA", 3), (306, "FF9A52", 1), (392, "FFD24A", 2)):
        n = int(2 * np.pi * r / 9.5)
        for i in range(n):
            if (i + faza) % 6 > 3:
                continue
            a = 2 * np.pi * i / n; x, y = SX + 1.22 * r * np.cos(a), SY - 10 + .80 * r * np.sin(a); zn = gladko(372, 470, x)
            if zn > .05 and -6 < y < 296:
                plytka("Niebo", x, y, 0, 6.0, np.degrees(np.arctan2(.80 * np.cos(a), -1.22 * np.sin(a))), hexy(b) * (.35 + .65 * zn), .55 * zn, 0)
    for _ in range(120):
        x, y = rng.uniform(400, 1020), rng.uniform(8, 284); b = rng.choice([2.6, 3.6, 5.0], p=[.5, .32, .18]); zn = gladko(380, 480, x)
        k = hexy(("FFF4D6", "FFD068", "78ECE4", "FFFFFF")[rng.integers(4)])
        if b == 5.0:  # krzyżyk
            for dx, dy in ((0, 0), (4, 0), (-4, 0), (0, 4), (0, -4)):
                plytka("Niebo", x + dx, y + dy, 2, 4, 0, k, .9 * zn, 0)
        elif zn > .1:
            plytka("Niebo", x, y, 2, b, 0, k * (.4 + .6 * zn), .8 * zn, 0)


def obrazki():
    sys.modules["baner"].WY = WY  # malarz z banera motyla zapisuje do mojego folderu
    niebo(); guma(); pilka()
    kula("Saturn", SX, SY, SR, ZLOTY, 30, BUZIA, 9, (1, 2, 5, 9, 12), True)
    kula("Planety", 446, 76, 34, RUDY, 10, zam=True); kula("Planety", 716, 236, 38, MORZE, 10, pasy=(4, 9), zam=True)
    BR.buzia("rudy", BR.RUDY, "szeroki")
    np.savez(os.path.join(WY, "plytki.npz"), **{n: np.array(p, np.float32) for n, p in PLYTKI.items()})
    print("płytek", {n: len(p) for n, p in PLYTKI.items()})


def tlo():
    """Granatowe niebo w polach jak w kopule ze strzału: jaśniej przy Saturnie, na skos droga mleczna; w lewo gładko do jednej barwy, bo tam Ksiega kładzie napisy."""
    k = 12.4; x, y = np.floor(X_ / k) * k + k / 2, np.floor(Y_ / k) * k + k / 2
    los = np.sin(np.floor(X_ / k) * 12.9898 + np.floor(Y_ / k) * 78.233) * 43758.5453; los = los - np.floor(los)
    d = np.hypot((x - SX) / 1.35, y - SY + 6)
    a = rampa(np.clip(np.floor(d / 34 + .5 * los) * 34 / 330, 0, 1), [(0, "3E9ADC"), (.25, "2872C0"), (.5, "1C4C98"), (.75, "163274"), (1, "10205A")])
    m = np.abs((y - 40) - .62 * (x - 600) + 16 * np.sin(x * .021) + 22 * (los - .5))  # droga mleczna biegnie w prawo do góry, za kotkiem
    for prog, b, ile in ((104, "2660A8", .55), (68, "3E8CCB", .7), (34, "86D0EC", .75)):
        q = (m < prog)[..., None] * ile * gladko(520, 640, x)[..., None]; a = a * (1 - q) + hexy(b) * q
    m = gladko(440, 130, x)[..., None]; a = a * (1 - m) + hexy(TLO_LEWE) * m
    return a * (1 - .25 * gladko(900, 1024, X_))[..., None]


def zloz():
    N = ("niebo", "planety", "gumatyl", "saturn", "guma", "pilka", "kot")
    C = {n: MB.czytaj(n) for n in N}; S = {n: MB.czytaj(n + "_swiatlo") for n in N if n != "kot"}
    zar = np.array((1., .84, .50), np.float32); a = tlo()
    for n in N:
        c, al = C[n]; po = np.zeros_like(a)
        if n != "kot":
            s = S[n][0] * S[n][1]; sila = {"niebo": .9, "planety": .5, "gumatyl": .3, "saturn": .9, "guma": .75, "pilka": .6}[n]; bar = 1. if n == "niebo" else zar
            po = (roz(s, 5) * .35 + roz(s, 16) * .45 * bar + roz(s, 42) * .55 * bar * bar) * sila
        else:
            z = sum(S[q][0] * S[q][1] for q in ("saturn", "guma")); c = c + (roz(z, 40) * .40 + roz(z, 14) * .15) * (.18 + c) * zar  # złote światło pierścienia na kotku
        cien = {"kot": .60, "saturn": .55, "pilka": .6, "guma": .45, "planety": .4}.get(n, 0) * roz(al, 5)[..., None]
        a = a * (1 - cien * (1 - al)) + po * (1 - al)
        a = a * (1 - al) + MB.lagodnie(c + (roz(S[n][0] * S[n][1], 1.6) * .10 if n != "kot" else 0)) * al
    a = MB.lagodnie(a); a = a + np.random.default_rng(1).normal(0, .005, (H_, W_, 1))
    MB.zapisz(os.path.join(WY, "baner.png"), a)
    q = Image.open(os.path.join(WY, "baner.png")).convert("RGB")
    q.save(os.path.join(GRAF, "baner_planety.png")); q.resize((SZ, WYS), Image.LANCZOS).save(os.path.join(GRAF, "C11BanerMixPlanety.png")); print("złożone", q.size, "lewy brzeg", np.asarray(q)[:, :40].reshape(-1, 3).mean(0).round())


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True); co = [x for x in sys.argv[1:] if not x.startswith("tylko=")] or ["obrazki", "blender", "zloz"]
    if "obrazki" in co:
        obrazki()
    if "blender" in co:
        r = subprocess.run([MB.BL, "-b", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", WY] + [x for x in sys.argv[1:] if x.startswith("tylko=")], stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace")
        print("\n".join(l for l in (r.stdout + r.stderr).splitlines() if l.strip() and not l.startswith(("Blender ", "Read prefs", "Saved", "Time:", "Fra:")))[-3000:])
        if r.returncode:
            sys.exit(r.returncode)
    if "zloz" in co:
        zloz()
