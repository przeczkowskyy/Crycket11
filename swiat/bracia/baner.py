# -*- coding: utf-8 -*-
"""Baner strzału RED THREAD (運命赤糸). Wszystko z kodu i brył w Blenderze, bez generatora obrazów i bez wzorów.
Pomysł: świat zszarzał, a jedynym kolorem jest czerwona nitka. Rudy kotek i jego czarny brat ciągną ją z dwóch stron, a nitka układa się wokół piłki w głowę kota, tak jak w strzale.
1. obrazki: płytki i buzie obu kotów; 2. blender: scena.py stawia bryły i rysuje warstwy; 3. zloz: szare tło, czerwona poświata i złożenie; 4. wydaj: pliki do gry.
PYTHONUTF8=1 python -B swiat/bracia/baner.py [obrazki] [blender] [zloz] [wydaj]   (bez słów: pierwsze trzy; font do znaków: zmienna C11_REGGAE albo robocze/film_anime/czcionki; Blender tylko z zamkiem)
Dwie wersje: zwykła ma wymalowane napisy (na okładki i do filmu, zostaje w robocze/bracia/baner/baner.png), a z dopiskiem „gra” jest bez napisów, z gładkim lewym brzegiem,
bo nazwę, znaki i „77 GOALS!” kładzie na nim Ksiega (zrodla/klient/Interfejs/Ksiega.luau, barwa brzegu: TLO.bracia). Wersję „gra” wydajemy do gry:
  python -B swiat/bracia/baner.py gra obrazki blender tylko=nitka,trawa zloz wydaj   (resztę warstw bierze z robocze/bracia/baner/)
→ robocze/bracia/baner_gra/, assets/raw/Crycket11/mix38_baner_bracia.png i assets/processed/Crycket11/C11BanerMixBracia.png
Płytki, napisy i światło te same co w swiat/midas/baner.py i scena.py. Miary w pikselach banera 1024 × 289: x w prawo, y w górę, z do patrzącego."""
import importlib.util, os, shutil, subprocess, sys
import cv2, numpy as np
from PIL import Image

TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
_s = importlib.util.spec_from_file_location("midas_baner", os.path.join(KOR, "swiat", "midas", "baner.py")); MB = importlib.util.module_from_spec(_s); _s.loader.exec_module(MB)
Plotno, rampa, hexy, gladko, plytka = MB.Plotno, MB.rampa, MB.hexy, MB.gladko, MB.plytka
GRA = "gra" in sys.argv[1:]  # wersja do gry: bez napisów
Z_NAPISEM = os.path.join(KOR, "robocze", "bracia", "baner")
WY = MB.WY = Z_NAPISEM + "_gra" if GRA else Z_NAPISEM
PLYTKI = MB.PLYTKI = {n: [] for n in ("Nitka", "Kolyska", "Pilka", "Trawa", "Iskry", "Napis")}
SZ, WYS, SK = MB.SZ, MB.WYS, MB.SK
W_, H_, X_, Y_, roz = MB.W_, MB.H_, MB.X_, MB.Y_, MB.roz
GX, GY, GR = 536, 150, 96                           # głowa z nitki: środek i pół szerokości
PX, PY, PR = 536, 132, 8.4                          # piłka: środek, promień w płytkach
NX = 25                                             # lewy brzeg napisów
NIT = [hexy(b) for b in ("FFB0A8", "FF5A5E", "FF2C40", "C4142E", "7C0A24")]
CIEN = MB.CIEN = hexy("150A18")
rng = np.random.default_rng(7)


def lamana(p, T, gr, z, tony, grubo=1):
    """Nitka z klocków: płytki na siatce T wzdłuż łamanej; grubo: ile rzędów; tony: barwy od góry (blask) do dołu."""
    pola = {}
    for a, b in zip(p, p[1:]):
        a, b = np.array(a, float), np.array(b, float); n = int(np.hypot(*(b - a)) / T * 2) + 1
        for i in range(n + 1):
            q = a + (b - a) * i / n; pola[(round(q[0] / T), round(q[1] / T))] = 1
    pelne = {(x, y + d) for x, y in pola for d in range(grubo)} | {(x + d, y) for x, y in pola for d in range(grubo)}
    for x, y in pelne:
        gora, dol = (x, y + 1) not in pelne, (x, y - 1) not in pelne
        b, sw = (tony[0], .75) if gora and grubo > 1 and (x + y) % 3 == 0 else (tony[1], .62) if gora and grubo > 1 else (tony[3], .30) if dol and grubo > 1 else (tony[2], .55)
        plytka(gr, x * T, y * T, z, T, 0, b, sw, 1 if grubo > 1 else 0)
    for x, y in pelne:  # ciemna kreska dookoła
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) not in pelne and (x + dx, y + dy) not in pola:
                pola[(x + dx, y + dy)] = 0; plytka(gr, (x + dx) * T, (y + dy) * T, z - 8, T, 0, CIEN)


GLOWA = [(-.62, -.86), (-.92, -.52), (-1, .04), (-.96, .98), (-.42, .60), (.42, .60), (.96, .98), (1, .04), (.92, -.52), (.62, -.86)]  # od lewej strony brody, przez uszy, do prawej


def nitka():
    g = [(GX + x * GR, GY + y * GR) for x, y in GLOWA]
    fala = lambda x0, x1, y0, y1, a, k: [(x0 + (x1 - x0) * u, y0 + (y1 - y0) * u + a * np.sin(u * k)) for u in np.linspace(0, 1, 24)]
    skad = [(424, -8), (424, 22), (434, 42), (452, 56)] if GRA else fala(-10, g[0][0], 58, g[0][1], 7, 9.4)  # w grze nitka wychodzi z trawy, bo z lewej stoi liczba goli
    lamana(skad + g, 5.2, "Nitka", 60, NIT, 2)  # dalej, w łapach braci, nitkę rysuje scena.py
    for a, b in ((1, 7), (8, 2), (4, 8), (5, 1), (3, 9), (6, 0)):  # kołyska: cienkie nitki w środku głowy
        lamana([g[a], g[b]], 3.6, "Kolyska", 34, [NIT[3], NIT[3], hexy("B0142C"), NIT[4]], 1)


def pilka():
    """Zwykła piłka z klocków, przewiązana dwoma zwojami nitki."""
    T = 4.9; R = PR; f = (1 + 5 ** .5) / 2
    V = np.array([(0, a, b * f) for a in (1, -1) for b in (1, -1)] + [(a, b * f, 0) for a in (1, -1) for b in (1, -1)] + [(b * f, 0, a) for a in (1, -1) for b in (1, -1)], float); V /= np.linalg.norm(V[0])
    ob = lambda o, a: (lambda c, s: np.array({"x": [[1, 0, 0], [0, c, -s], [0, s, c]], "y": [[c, 0, s], [0, 1, 0], [-s, 0, c]], "z": [[c, -s, 0], [s, c, 0], [0, 0, 1]]}[o]))(np.cos(np.radians(a)), np.sin(np.radians(a)))
    v0 = V[np.argmax(V[:, 2])]; V = V @ ob("x", -np.degrees(np.arctan2(v0[1], v0[2]))).T; V = V @ (ob("z", 12) @ ob("x", -10) @ ob("y", -18)).T
    L = np.array((-.45, .60, .66)); L /= np.linalg.norm(L)
    zwoje = [np.array(q) / np.linalg.norm(q) for q in ((.80, .52, .30), (-.62, .74, .26))]  # osie zwojów
    for i in range(-11, 11):
        for j in range(-11, 11):
            x, y = j + .5, i + .5; d = np.hypot(x, y)
            if d < R:
                n = np.array((x, y, np.sqrt(max(0, R * R - d * d)))) / R; co = V @ n; a = np.argsort(-co); v, s1 = V[a[0]], V[a[1]]
                t = n / co[a[0]] - v; o = s1 / (s1 @ v) - v; k = np.arccos(np.clip(t @ o / (np.linalg.norm(t) * np.linalg.norm(o) + 1e-9), -1, 1))
                czarne = np.linalg.norm(t) < .44 * np.cos(np.radians(36)) / np.cos(np.radians(36) - k)
                q = round((np.clip(n @ L, 0, 1) * .85 + .15 * n[2]) * 6) / 6
                if min(abs(n @ z) for z in zwoje) < .085:
                    plytka("Pilka", PX + x * T, PY + y * T, 78 + 24 * n[2], T, 0, NIT[1] if q > .8 else NIT[2] if q > .4 else NIT[3], .55); continue
                b = rampa(np.array(q), [(0, "0B0A20"), (.6, "1A1B38"), (1, "3C4270")]) if czarne else rampa(np.array(q), [(0, "6F78A8"), (.35, "9FAACB"), (.62, "D5DEF0"), (.85, "FFFFFF"), (1, "FFFFFF")])
                plytka("Pilka", PX + x * T, PY + y * T, 70 + 22 * n[2], T, 0, b, .04 if czarne else .18)
            elif d < R + 1.1:
                plytka("Pilka", PX + x * T, PY + y * T, 66, T, 0, CIEN)


SZARE = [hexy(b) for b in ("C2C6D6", "A6AABD", "868AA0", "666A80", "4A4D62", "33354A")]


def trawa():
    """Murawa bez kolorów: ten sam pas klocków co na innych banerach, ale zszarzały."""
    T = 7.6
    for k in range(-1, 136):
        x = (k + .5) * T; h = 3 + (k * 7 % 5 in (1, 3)) + (k * 5 % 11 == 0)
        if GRA:  # w lewo trawa schodzi schodkami do zera
            h = min(h, int((x - 268) / 26))
            if h < 1:
                continue
        for i in range(h + 1):
            y = (i + .5) * T - 9
            if i == h:
                plytka("Trawa", x, y, 40, T, 0, CIEN); continue
            s = min(5, h - 1 - i + 1 - (k % 5 == 2 and i == h - 1))
            plytka("Trawa", x, y, 46 + 3 * (k % 2), T, 0, SZARE[s] * (.45 + .55 * gladko(60, 450, x)) * (1 + rng.uniform(-.05, .05)), .05)


def iskry():
    """Czerwone okruchy włóczki nad nitką i przy piłce."""
    for _ in range(54):
        x, y = rng.uniform(420, 1010), rng.uniform(34, 280); d = np.hypot(x - GX, y - GY)
        if d < 44 or abs(d - GR) < 12:
            continue
        b = rng.choice([2.6, 3.4, 4.4], p=[.45, .35, .2])
        plytka("Iskry", x, y, 30, b, rng.choice([0, 0, 15, -20]), NIT[rng.choice([0, 1, 2, 3], p=[.2, .35, .3, .15])], .7, 0)


# ------------------------------------------------------------------ napisy
LITERY = dict(MB.LITERY)
LITERY.update({
    "R": "########./#########/###...###/###...###/#########/########./#######../###.####./###..####/###...###/###...###",
    "E": "########/########/###...../###...../#######./#######./###...../###...../###...../########/########",
    "T": "#########/#########/" + "/".join(["...###..."] * 9),
    "H": "/".join(["###...###"] * 4 + ["#########"] * 2 + ["###...###"] * 5)})


def napisy():
    def czerwony(i, h, gora, dol):
        s = 0 if gora else 3 if dol else 1 if i < h * .40 else 2
        return NIT[s], (.62, .55, .50, .26)[s]

    def bialy(i, h, gora, dol):
        b = hexy("FFFFFF") if gora else hexy("AEB6CC") if dol else hexy("FAFBFF") if i < h * .46 else hexy("E6EAF6") if i < h * .74 else hexy("CDD4E6")
        return b, .42
    lit = lambda s: [np.array([[q == "#" for q in w] for w in LITERY[z].split("/")]) for z in s]
    MB.napis([MB.znak(z) for z in "運命赤糸"], NX, 262, 3.9, czerwony, 0, 1)
    x = MB.napis(lit("RED"), NX, 150, 4.05, czerwony, 1, 1)
    MB.napis(lit("THREAD"), NX + (x + 3) * 4.05, 150, 4.05, bialy, 1, 1)


# ------------------------------------------------------------------ buzie: rudy to ten sam kotek co na innych banerach, czarny brat ma jego rysy w swoich barwach i lodowe oczy
CIEMNY = "150A18"
RUDY = dict(futro=[(0, "F18A22"), (.45, "F8982E"), (1, "FDB04C")], pas="D2601A", pysk=[(0, "FFEBC8"), (.6, "FFE0B2"), (1, "F4BE86")], bialko=[(0, "C9B6D6"), (.35, "FFFAF4"), (1, "FFFFFF")],
            oko=[(0, "17060F"), (.45, "3A141C"), (.75, "8E3222"), (1, "FF7A4A")], zren=(8.6, 11.8), luk="FF9A86", nos="F77E98", blysk="FFD0DA", bok=[(0, "F18A22"), (.45, "F8982E"), (1, "F9A33E")])
CZARNY = dict(futro=[(0, "2C2740"), (.45, "3C3652"), (1, "544C6E")], pas="1D182A", pysk=[(0, "9088A6"), (.6, "7D7494"), (1, "5E5676")], bialko=[(0, "9FC4E6"), (.35, "E8F6FF"), (1, "FFFFFF")],
              oko=[(0, "0C2C58"), (.45, "2E86CC"), (.75, "86D6FA"), (1, "E4F6FF")], zren=(5.0, 12.6), luk="E4F6FF", nos="B98CB4", blysk="E2C4E0", bok=[(0, "2C2740"), (.45, "3C3652"), (1, "4A4262")])


def buzia(n, B, usmiech):
    p = Plotno(-75, 75, -64, 64)
    p.a[:] = rampa(np.clip((64 - p.Y) / 128, 0, 1), B["futro"])
    for w in ([(-5, 70), (5, 70), (3.6, 48), (0, 33), (-3.6, 48)], [(-28, 70), (-17, 70), (-14.5, 52), (-15, 40), (-20, 50)], [(28, 70), (17, 70), (14.5, 52), (15, 40), (20, 50)],
              [(-80, 12), (-80, 4), (-66, 4), (-58, 7), (-66, 11)], [(80, 12), (80, 4), (66, 4), (58, 7), (66, 11)]):
        p.kladz(p.maska(w), B["pas"])
    pysk = [(-64, -28), (-52, -17), (-36, -16), (-20, -14), (-10, -4), (0, 1), (10, -4), (20, -14), (36, -16), (52, -17), (64, -28), (66, -50), (58, -74), (0, -80), (-58, -74), (-66, -50)]
    p.kladz(p.maska(pysk), rampa(np.clip((0 - p.Y) / 64, 0, 1), B["pysk"]))
    for s in (-1, 1):
        X = lambda x: s * x
        p.kladz(p.elipsa(X(34), 3, 20.5, 21.5), CIEMNY)
        bi = p.elipsa(X(34), 2.6, 17.8, 18.8); p.kladz(bi, rampa(np.clip((22 - p.Y) / 40, 0, 1), B["bialko"]))
        te = p.elipsa(X(31.5), 2.5, 14.6, 17.6) * bi; p.kladz(te, rampa(np.clip((18 - p.Y) / 34, 0, 1), B["oko"]))
        p.kladz(p.elipsa(X(31.5), 3.5, *B["zren"]) * bi, "0B0308")
        p.kladz(p.elipsa(X(31.5) - 5.2, 9.5, 5.2, 5.8) * bi, "FFFFFF"); p.kladz(p.elipsa(X(31.5) + 5.6, -6.0, 2.9, 3.0) * bi, "FFFFFF")
        luk = p.elipsa(X(31.5), 2.5, 12.6, 15.4) * (1 - p.elipsa(X(31.5), 5.2, 12.4, 15.6)); p.kladz(luk * bi * .95, B["luk"])
        p.kladz(p.maska([(X(9), 11), (X(9.5), 18), (X(22), 25.5), (X(44), 36), (X(62), 42), (X(66), 39), (X(58), 31), (X(42), 23.5), (X(28), 17.5), (X(15), 11.5)]), CIEMNY)
    p.kladz(p.maska([(-9.6, -7.2), (0, -5.8), (9.6, -7.2), (5, -15.5), (0, -18.4), (-5, -15.5)]), CIEMNY)
    p.kladz(p.maska([(-7, -8.8), (0, -7.6), (7, -8.8), (3.4, -14), (0, -16), (-3.4, -14)]), B["nos"]); p.kladz(p.elipsa(-2.6, -9.8, 2.2, 1.1), B["blysk"])
    p.kladz(p.linia([(0, -17), (0, -26)], [2.6, 2.8]), CIEMNY)
    if usmiech == "szeroki":  # rudy: otwarty uśmiech z jednym kłem
        p.kladz(p.maska([(-31, -24), (-22, -27.5), (-10, -30), (0, -27.5), (9, -31), (19, -31.5), (17, -35.5), (6, -42.5), (-9, -45.5), (-22, -40), (-29, -31)]), CIEMNY)
        we = p.maska([(-26.5, -27.4), (-19, -30.4), (-9.6, -32.8), (0, -30.4), (8.6, -33.8), (14.5, -34), (5, -40), (-8.6, -42.6), (-19.4, -37.8)])
        p.kladz(we, rampa(np.clip((-26 - p.Y) / 18, 0, 1), [(0, "5A0A18"), (1, "B02440")])); p.kladz(p.elipsa(-6, -43, 10, 5) * we, "FF7F92")
        p.kladz(p.maska([(-23.5, -28), (-13.5, -31.8), (-19.5, -38.6)], False), "FFFFFF")
        p.kladz(p.linia([(-31, -24), (-35.5, -18.5)], [2.8, 1.2]), CIEMNY); p.kladz(p.linia([(18, -32.5), (24, -30)], [2.8, 1.2]), CIEMNY)
    else:  # czarny: spokojny półuśmiech, też z kłem
        p.kladz(p.linia([(-24, -25), (-16, -31), (-7, -31.5), (0, -26), (7, -31.5), (17, -31), (27, -22), (31, -17)], [1.2, 2.8, 3, 2.8, 3, 3, 2.6, 1.2]), CIEMNY)
        p.kladz(p.maska([(9, -31.5), (17, -31), (14.5, -38.5)], False), "FFFFFF")
    p.zapisz("buzia_" + n)
    b = Plotno(0, 124, -64, 64)
    b.a[:] = rampa(np.clip((64 - b.Y) / 128, 0, 1), B["bok"])
    for y in (30, 6, -18):
        b.kladz(b.maska([(130, y + 7), (130, y - 7), (90, y - 5), (56, y), (90, y + 5)]), B["pas"])
    b.zapisz("bok_" + n)


def obrazki():
    sys.modules["baner"].WY = WY  # malarz z banera motyla zapisuje do mojego folderu
    nitka(); pilka(); trawa(); iskry(); napisy(); buzia("rudy", RUDY, "szeroki"); buzia("czarny", CZARNY, "spokojny")
    np.savez(os.path.join(WY, "plytki.npz"), **{n: np.array(p, np.float32) for n, p in PLYTKI.items()})
    print("płytek", {n: len(p) for n, p in PLYTKI.items()})


# ------------------------------------------------------------------ złożenie
def tlo():
    """Szary świat: schodkowe promienie od piłki, z lewej ciemniej i spokojnie, bo stoją tam napisy; przy nitce lekka czerwona łuna."""
    k = 8.3; x, y = np.floor(X_ / k) * k + k / 2, np.floor(Y_ / k) * k + k / 2
    d = np.hypot((x - GX) / 1.25, y - GY); kat = np.degrees(np.arctan2(y - GY, x - GX)) % 360
    a = rampa(np.clip(d / 420, 0, 1), [(0, "9A9EB4"), (.16, "7F839A"), (.38, "5E6178"), (.62, "42455A"), (1, "2A2C3E")])
    b = rampa(np.clip(d / 420, 0, 1), [(0, "D0D3E0"), (.16, "A9ADC0"), (.38, "7F839A"), (.62, "575A70"), (1, "34364A")])
    w = np.where(((kat + 7.5) // 15 % 2)[..., None] > 0, b, a)
    w = w * (1 - .42 * gladko(480, 260, X_))[..., None]
    if GRA:  # lewy brzeg gładki i jednobarwny: dalej w lewo ciągnie go tło okna
        m = gladko(400, 120, x)[..., None]; w = w * (1 - m) + hexy("20202F") * m
    return w * (1 - .25 * gladko(900, 1024, X_))[..., None]


def zloz():
    N = ("trawa", "kolyska", "nitka", "pilka", "iskry", "kot") if GRA else ("trawa", "kolyska", "nitka", "pilka", "iskry", "napis", "kot")
    C = {n: MB.czytaj(n) for n in N}; S = {n: MB.czytaj(n + "_swiatlo") for n in N if n != "kot"}
    zar = np.array((1., .30, .34), np.float32)  # poświata nitki
    a = tlo()
    for n in N:
        c, al = C[n]
        po = np.zeros_like(a)
        if n != "kot":
            s = S[n][0] * S[n][1]; sila = {"nitka": 1.15, "kolyska": .5, "pilka": .45, "trawa": .1, "iskry": .9, "napis": .40}[n]
            po = (roz(s, 5) * .35 + roz(s, 16) * .45 * zar + roz(s, 42) * .55 * zar * zar) * sila
        else:
            z = sum(S[q][0] * S[q][1] for q in ("nitka", "pilka")); c = c + (roz(z, 40) * .50 + roz(z, 14) * .22) * (.18 + c) * zar  # czerwone światło na kotach od strony nitki
        cien = {"kot": .55, "napis": .55, "pilka": .5, "nitka": .35}.get(n, 0) * roz(al, 5 if n != "napis" else 4)[..., None]
        a = a * (1 - cien * (1 - al)) + po * (1 - al)
        a = a * (1 - al) + MB.lagodnie(c + (roz(S[n][0] * S[n][1], 1.6) * .10 if n != "kot" else 0)) * al
    a = MB.lagodnie(a); a = a + np.random.default_rng(1).normal(0, .005, (H_, W_, 1))
    MB.zapisz(os.path.join(WY, "baner.png"), a)
    cv2.imwrite(os.path.join(WY, "baner_1024.png"), cv2.resize((np.clip(a, 0, 1)[..., ::-1] * 255 + .5).astype(np.uint8), (SZ, WYS), interpolation=cv2.INTER_AREA))
    print("złożone", a.shape)


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True); co = [x for x in sys.argv[1:] if x != "gra"] or ["obrazki", "blender", "zloz"]
    if GRA:  # koty, piłka, kołyska i iskry są te same
        for f in os.listdir(Z_NAPISEM):
            if f.endswith(".png") and f.split(".")[0].split("_")[0] in ("kot", "pilka", "kolyska", "iskry", "buzia", "bok") and not os.path.exists(os.path.join(WY, f)):
                shutil.copy(os.path.join(Z_NAPISEM, f), WY)
    if "obrazki" in co:
        obrazki()
    if "blender" in co:
        r = subprocess.run([MB.BL, "-b", "--factory-startup", "-P", os.path.join(TU, "scena.py"), "--", WY] + [x for x in co if x.startswith("tylko=")], stdin=subprocess.DEVNULL, capture_output=True, text=True, encoding="utf-8", errors="replace")
        print("\n".join(l for l in (r.stdout + r.stderr).splitlines() if l.strip() and not l.startswith(("Blender ", "Read prefs", "Saved", "Time:", "Fra:")))[-3000:])
        if r.returncode:
            sys.exit(r.returncode)
    if "zloz" in co:
        zloz()
    if "wydaj" in co and GRA:  # do gry: arkusz dla ui.py i gotowy baner 1024 × 289
        a = Image.open(os.path.join(WY, "baner.png")).convert("RGB")
        a.save(os.path.join(KOR, "assets", "raw", "Crycket11", "mix38_baner_bracia.png"))
        a.resize((SZ, WYS), Image.LANCZOS).save(os.path.join(KOR, "assets", "processed", "Crycket11", "C11BanerMixBracia.png")); print("wydane")
