# -*- coding: utf-8 -*-
"""Baner strzału PUFFERFISH PANIC. Wszystko z kodu i brył w Blenderze, bez generatora obrazów i bez wzorów.
Pomysł: napuszona, obrażona rozdymka zatyka całą bramkę w słonecznej lagunie, a kotek nurek z nadętymi policzkami pompuje ją przez biało-czerwoną rurkę.
1. obrazki: płytki i buzia kotka; 2. blender: scena.py stawia bryły i rysuje warstwy; 3. zloz: słoneczne promienie i złożenie.
PYTHONUTF8=1 python -B swiat/rozdymka/baner.py [obrazki] [blender] [zloz]   (bez słów: wszystko; Blender tylko z zamkiem)
Bez napisów i z gładkim lewym brzegiem (barwa TLO_LEWE), bo nazwę, znaki i liczbę goli kładzie na banerze Ksiega: tak samo jak na banerze bracia.
→ robocze/strzaly3/rozdymka/grafika/baner_rozdymka.png (2048 × 578, arkusz dla narzedzia/mix/ui.py) i C11BanerMixRozdymka.png (1024 × 289); pośrednie w …/grafika/baner/
Płytki, światło i kotek te same co w swiat/midas i swiat/bracia, ryba z ikony (swiat/rozdymka/ikona.py). Miary w pikselach banera 1024 × 289: x w prawo, y w górę, z do patrzącego."""
import importlib.util, os, subprocess, sys
import cv2, numpy as np
from PIL import Image

TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); SWIAT = os.path.dirname(TU)


def modul(nazwa, *p):
    s = importlib.util.spec_from_file_location(nazwa, os.path.join(SWIAT, *p)); m = importlib.util.module_from_spec(s); s.loader.exec_module(m); return m


BR = modul("bracia_baner", "bracia", "baner.py"); MB = BR.MB; IK = modul("rozdymka_ikona", "rozdymka", "ikona.py")
GRAF = os.path.join(KOR, "robocze", "strzaly3", "rozdymka", "grafika")
WY = BR.WY = MB.WY = os.path.join(GRAF, "baner")
PLYTKI = MB.PLYTKI = {n: [] for n in ("Bramka", "Banki", "Ryba", "Woda")}
rampa, hexy, gladko, plytka, roz = MB.rampa, MB.hexy, MB.gladko, MB.plytka, MB.roz
SZ, WYS, X_, Y_, W_, H_ = MB.SZ, MB.WYS, MB.X_, MB.Y_, MB.W_, MB.H_
RX, RY, RT = 614, 150, 6.8                       # ryba: środek i bok płytki
CIEN = hexy("0A3448")
TLO_LEWE = "0A5E78"
MORZE = [hexy(b) for b in ("F4FFFF", "9DF0EC", "4AD6D8", "22B0C2", "1488A6", "0E6A8A")]
rng = np.random.default_rng(5)


def z_siatki(gr, a, z0, cx, cy, brzeg):
    """Rysunek z liter (barwy i wysokości z ikony) na płytki; cx, cy: który klocek stoi w środku ryby."""
    pelne = a != " "
    def poloz(i, j, z, b, sw, wyp=1.):
        plytka(gr, RX + (j + .5 - cx) * RT, RY - (i + .5 - cy) * RT, z, RT, 0, b, sw, wyp)
    for i, j in zip(*np.where(pelne)):
        barwa, h, sw, gl = IK.M.B[a[i, j]]
        poloz(i, j, z0 + 9 * h, hexy(barwa) * (1 + rng.uniform(-.025, .025)), .9 * sw, 0. if gl else 1.)
    if brzeg:
        p = np.pad(pelne, 1); ob = p.copy()
        for d in ((0, 1), (1, 0), (0, -1), (-1, 0)):
            ob |= np.roll(p, d, (0, 1))
        for i, j in zip(*np.where(ob & ~p)):
            poloz(i - 1, j - 1, z0 - 6, CIEN, 0)


def ryba():
    a = IK.puste(42, 54)
    IK.naloz(a, IK.PLETWA, 7, 18); IK.naloz(a, IK.odb(IK.PLETWA), 43, 18); IK.naloz(a, IK.CZUB, 23, 3)
    IK.ryba(a, 27, 20.5, 16.5, 13.6, (27, 45, 63, 118, 143, 168), .9)
    IK.naloz(a, IK.OKO, 17, 11, False); IK.naloz(a, IK.odb(IK.OKO), 29, 11, False)
    IK.naloz(a, ["zzz", "zzz", ".zz"], 13, 20, False); IK.naloz(a, ["zzz", "zzz", "zz."], 38, 20, False)
    IK.naloz(a, IK.DZIOB, 24, 20, False)
    a[a == "k"] = " "  # własny ciemny brzeg robi z_siatki
    z_siatki("Ryba", a, 40, 27, 20.5, True)


def bramka():
    a = IK.puste(42, 54)
    for y in range(6, 40):
        for x in range(8, 46):
            if (x % 4 == 0 or y % 4 == 3) and y > 8:
                a[y, x] = "n"
    a[5, 5:49], a[6, 5:49] = "S", "s"
    for y in range(5, 41):
        a[y, 5], a[y, 6], a[y, 47], a[y, 48] = "S", "s", "S", "s"
    z_siatki("Bramka", a, 0, 27, 20.5, False)
    m = np.isin(a, ("S", "s")); p = np.pad(m, 1); ob = p.copy()
    for d in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        ob |= np.roll(p, d, (0, 1))
    for i, j in zip(*np.where(ob & ~p)):
        plytka("Bramka", RX + (j - .5 - 27) * RT, RY - (i - .5 - 20.5) * RT, 14, RT, 0, CIEN)


def banki():
    """Bąbelki: pierścienie z jasnych klocków, im dalej od ryby, tym mniejsze."""
    kola = {6: ["..yy..", ".y..y.", "y.y..u", "y....u", ".u..u.", "..uu.."], 4: [".yy.", "y..u", "y..u", ".uu."], 3: ["yyy", "y.u", "yuu"]}
    for x, y, d, t in ((418, 214, 6, 6.4), (452, 122, 4, 6.0), (398, 150, 3, 5.2), (440, 262, 3, 5.0), (374, 226, 3, 4.2), (412, 78, 3, 5.0), (790, 262, 4, 6.0), (776, 214, 3, 5.4), (994, 246, 4, 5.6), (1002, 150, 3, 4.6), (988, 82, 4, 5.4)):
        for i, w in enumerate(kola[d]):
            for j, z in enumerate(w):
                if z != ".":
                    barwa, h, sw, _ = IK.M.B[z]; plytka("Banki", x + (j - d / 2 + .5) * t, y - (i - d / 2 + .5) * t, 20 + 6 * h, t, 0, hexy(barwa), sw * .8, 0.)


def woda():
    """Płytka laguna: fale z klocków z grzbietem piany, przy bramce i przy kotku wyższe; w lewo schodzi schodkami do zera."""
    T = 7.6
    for k in range(30, 136):
        x = (k + .5) * T
        h = 4.2 + 1.2 * np.sin(k * .62) + .7 * np.sin(k * .27 + 1.2) + 1.6 * np.exp(-((abs(x - RX) - 146) / 26) ** 2)
        h = int(round(min(h, (x - 236) / 26)))
        for i in range(max(0, h)):
            g = h - 1 - i; b = MORZE[min(5, g if (k // 2) % 5 else max(0, g - 1))]
            plytka("Woda", x, (i + .5) * T - 7, 150 + 2 * (g == 0), T, 0, (b * gladko(230, 420, x) + hexy(TLO_LEWE) * (1 - gladko(230, 420, x))) * (1 + rng.uniform(-.03, .03)), (.42, .26, .16, .10, .06, .04)[min(5, g)], 1.)
    for s in (-1, 1):  # chlapnięcie spod słupków
        for i in range(9):
            u = (i + .5) / 9; b = 7.4 - 4 * u
            plytka("Woda", RX + s * (138 + 52 * u), 20 + 150 * u * (1 - u) + rng.uniform(-3, 3), 156, b, float(rng.choice([0, 0, 15, -20])), MORZE[int(u * 2.9)], .3, 1. if b > 5 else 0.)


class Buzia(BR.Plotno):
    """Ta sama buzia co na innych banerach, tylko pyszczek inny: okrągłe, czerwone policzki i wargi zaciśnięte na rurce."""
    def zapisz(self, n):
        if n == "buzia_rudy":
            p = self
            p.kladz(p.maska([(-36, -19), (-22, -21.5), (22, -21.5), (36, -19), (42, -40), (24, -56), (-24, -56), (-42, -40)]), rampa(np.clip((0 - p.Y) / 64, 0, 1), BR.RUDY["pysk"]))
            for s in (-1, 1):
                p.kladz(p.elipsa(s * 36, -34, 24, 20), "D9502E"); p.kladz(p.elipsa(s * 36, -33, 21.6, 17.6), rampa(np.clip((-16 - p.Y) / 36, 0, 1), [(0, "FF9C78"), (.5, "FF7052"), (1, "EE4E3C")]))
                p.kladz(p.elipsa(s * 36 - 7, -25, 6.4, 4.0), "FFD9C8")
            p.kladz(p.linia([(0, -17), (0, -25)], [2.6, 2.8]), BR.CIEMNY); p.kladz(p.elipsa(0, -34, 11, 9.6), BR.CIEMNY); p.kladz(p.elipsa(0, -34, 7.6, 6.4), "B02440")
        super().zapisz(n)


def obrazki():
    sys.modules["baner"].WY = WY  # malarz z banera motyla zapisuje do mojego folderu
    bramka(); banki(); ryba(); woda(); BR.Plotno = Buzia; BR.buzia("rudy", BR.RUDY, "spokojny")
    np.savez(os.path.join(WY, "plytki.npz"), **{n: np.array(p, np.float32) for n, p in PLYTKI.items()})
    print("płytek", {n: len(p) for n, p in PLYTKI.items()})


def tlo():
    """Schodkowe promienie słońca zza ryby: krem, złoto i turkus; w lewo gładko do jednej barwy, bo tam Ksiega kładzie napisy."""
    k = 8.3; x, y = np.floor(X_ / k) * k + k / 2, np.floor(Y_ / k) * k + k / 2; gx, gy = RX, RY + 8
    d = np.hypot((x - gx) / 1.25, y - gy); kat = np.degrees(np.arctan2(y - gy, x - gx)) % 360
    a = rampa(np.clip(d / 420, 0, 1), [(0, "FFE48A"), (.22, "7FDCC8"), (.42, "2BB4C4"), (.66, "1688A4"), (1, "0F6A88")])
    b = rampa(np.clip(d / 420, 0, 1), [(0, "FFFBE0"), (.22, "FFF0A8"), (.42, "9CEBDC"), (.66, "46C6D0"), (1, "1E96AE")])
    w = np.where(((kat + 7.5) // 15 % 2)[..., None] > 0, b, a)
    m = gladko(440, 130, x)[..., None]; w = w * (1 - m) + hexy(TLO_LEWE) * m
    return w


def zloz():
    N = ("bramka", "banki", "kot", "ryba", "woda")  # ryba przed kotkiem, bo rurka wchodzi za jej bok; woda przed wszystkim, więc oboje w niej stoją
    C = {n: MB.czytaj(n) for n in N}; S = {n: MB.czytaj(n + "_swiatlo") for n in N if n != "kot"}
    a = tlo()
    for n in N:
        c, al = C[n]; po = np.zeros_like(a)
        if n != "kot":
            s = S[n][0] * S[n][1]; po = (roz(s, 5) * .20 + roz(s, 18) * .16) * {"bramka": .3, "banki": .7, "ryba": .5, "woda": .6}[n]
        cien = {"kot": .42, "ryba": .46, "bramka": .22, "woda": .16}.get(n, 0) * roz(al, 5)[..., None] * (1 - np.array((.06, .30, .42)))
        a = a * (1 - cien * (1 - al)) + po * (1 - al)
        s0 = c.mean(-1, keepdims=True); c = s0 + (c - s0) * (1.16 if n in ("ryba", "woda") else 1)  # słoneczne barwy
        a = a * (1 - al) + MB.lagodnie(np.clip(c, 0, None) * (1.05 if n in ("ryba", "woda", "banki") else 1)) * al
    a = MB.lagodnie(a); a = a + np.random.default_rng(1).normal(0, .004, (H_, W_, 1))
    MB.zapisz(os.path.join(WY, "baner.png"), a)
    q = Image.open(os.path.join(WY, "baner.png")).convert("RGB")
    q.save(os.path.join(GRAF, "baner_rozdymka.png")); m = q.resize((SZ, WYS), Image.LANCZOS); m.save(os.path.join(GRAF, "C11BanerMixRozdymka.png"))
    print("złożone", q.size, "| lewy brzeg", np.asarray(m)[:, :12].reshape(-1, 3).mean(0).round(1))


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
