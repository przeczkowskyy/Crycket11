# -*- coding: utf-8 -*-
"""Stara, wyrwana kartka z notatnika gołębia (ta sama, którą bracia znaleźli w odcinku 6), narysowana z pikseli: czarny podaje, rudy już leci, między nimi piłka, pod spodem NEEDS TWO i oderwany dół.
Z tego pliku biorą rysunek wypiekanie do gry (kartka_zapiecz.py) i podgląd:  python -B swiat/bracia/kartka_rysunek.py <plik.png> [--gotowa]
Kartka ma SZER × WYS pikseli, wiersz 0 jest u góry. Znak = barwa z PALETA, kropka = dziura. Czerwonej kreski na rysunku nie ma: w grze jest osobną nitką (KRESKA), bo schodzi z papieru."""
import math, sys

SZER, WYS = 46, 46
PALETA = {"p": "EFDFB4", "j": "FBF3DA", "c": "DCC48C", "s": "E4D09E", "z": "D3B97F", "k": "3A3450", "K": "554D70", "b": "BFE8FF", "o": "F2963C", "O": "FFD9A0", "g": "C96A1C", "t": "2B2436", "w": "FFFFFF", "q": "8C7F78", "r": "F39AA6", "N": "E02238", "n": "D6A98A"}

CZARNY = [  # podaje w prawo
    ".kk.......kk......",
    ".krk.....krk......",
    ".krkkkkkkkrk......",
    ".kkkkkkkkkkk......",
    ".kkkkkkkkkkk......",
    ".kkbbkkkbbkk......",
    ".kkbtkkkbtkk......",
    ".kkbtkrkbtkk......",
    "..kkkkkkkkk.......",
    "k...kkkkk.........",
    "k..kkKKKkkkkk.....",
    "kk.kkKKKkk.kkk....",
    ".kkkkKKKkk........",
    "...kkkkkkk........",
    "...kkkkkkkkk......",
    "...kk...kkkkkk....",
    "...kk......kkkk...",
    "...kkk.......kk...",
]
RUDY = [  # w wyskoku, łapy w górze
    "..oo.......oo.....",
    "..oro.....oro.....",
    "..oroogogooro.....",
    "..oooogogoooo..oo.",
    "o.ooooooooooo.oo..",
    "oooottooottoooo...",
    ".ooottooottooo....",
    "..oOtwoootwOo.....",
    "..oOOOOrOOOOo.....",
    "...oooooooo.......",
    "...ooOOOOoo.......",
    "o..ooOOOOoo.......",
    "oo.ooOOOOooo......",
    ".oooooooooooooo...",
    "..oooo.....oooo...",
    ".oooo........oo...",
    "ooo...............",
    "oo................",
]
LITERY = {
    "N": ["t..t", "tt.t", "t.tt", "t..t", "t..t"], "E": ["ttt", "t..", "tt.", "t..", "ttt"], "D": ["tt.", "t.t", "t.t", "t.t", "tt."], "S": ["ttt", "t..", "ttt", "..t", "ttt"],
    "T": ["ttt", ".t.", ".t.", ".t.", ".t."], "W": ["t...t", "t...t", "t.t.t", "tt.tt", "t...t"], "O": ["ttt", "t.t", "t.t", "t.t", "ttt"],
}
# litery, które wyszywa nitka (3 × 5)
SCIEG = {"R": ["##.", "#.#", "##.", "#.#", "#.#"], "E": ["###", "#..", "##.", "#..", "###"], "D": ["##.", "#.#", "#.#", "#.#", "##."], "T": ["###", ".#.", ".#.", ".#.", ".#."], "H": ["#.#", "#.#", "###", "#.#", "#.#"], "A": [".#.", "#.#", "###", "#.#", "#.#"]}
PILKA = (21, 17)  # lewy górny róg, 5 × 5
CZARNY_XY, RUDY_XY = (5, 5), (27, 1)
NAPIS_Y, SCIEG_Y = 25, 38


def los(i, k):
    x = math.sin(i * 127.1 + k * 311.7) * 43758.5453
    return x - math.floor(x)


def rozdarcie(x):  # w którym wierszu zaczyna się oderwany dół (kartka kończy się wiersz wyżej)
    return 33 + round(1.3 * math.sin(x * 0.42 + 0.4) + 0.9 * math.sin(x * 1.13 + 1.0) + 0.8 * (los(x, 3) - 0.5))


def lewy(y):  # od której kolumny jest papier: brzeg wydarty ze spirali
    return 0 if los(y, 7) > 0.62 else 1


def rysuj():  # → WYS wierszy znaków
    G = [["p"] * SZER for _ in range(WYS)]
    for y in range(WYS):
        for x in range(SZER):
            if x >= SZER - 1 or y == 0 or y == WYS - 1 or (x >= SZER - 2 and los(y, 5) > 0.45) or (y == 1 and los(x, 6) > 0.6) or (y == WYS - 2 and los(x, 8) > 0.6):
                G[y][x] = "c"  # pożółkłe brzegi
    for cx, cy, rx, ry in ((20, 4, 3.6, 2.4), (23, 3, 2.0, 1.4), (42, 25, 2.6, 3.6), (6, 41, 3.0, 2.2), (31, 43, 4.0, 1.7)):  # plamy
        for y in range(WYS):
            for x in range(SZER):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1 and G[y][x] == "p":
                    G[y][x] = "s"
    for y in range(WYS):
        if G[y][23] == "p":
            G[y][23] = "s"  # zagięcie w pionie
    for x in range(SZER):
        if G[22][x] == "p":
            G[22][x] = "s"  # i w poziomie
    for y in range(WYS):  # wydarty lewy brzeg i dziurki po spirali
        for x in range(lewy(y)):
            G[y][x] = "."
        G[y][lewy(y)] = "j"
        if y % 5 in (2, 3) and y < WYS - 1:
            for x in (2, 3):
                G[y][x] = "."
    for i, r in enumerate(("..zz", "...z", "....")):  # ośle ucho
        for j, z in enumerate(r):
            if z != ".":
                G[i][SZER - 4 + j] = z
    G[0][SZER - 1] = G[0][SZER - 2] = G[1][SZER - 1] = "."

    def wstaw(w, x0, y0):
        for y, r in enumerate(w):
            for x, z in enumerate(r):
                if z != "." and 0 <= x0 + x < SZER and 0 <= y0 + y < WYS:
                    G[y0 + y][x0 + x] = z
    wstaw(CZARNY, *CZARNY_XY)
    wstaw(RUDY, *RUDY_XY)
    wstaw([".ttt.", "twwwt", "twtwt", "twwwt", ".ttt."], *PILKA)
    for y, x0, x1 in ((20, 31, 35), (22, 33, 38)):  # pod rudym powietrze
        for x in range(x0, x1 + 1):
            G[y][x] = "q"
    x = 6
    for z in "NEEDS TWO":
        if z == " ":
            x += 3
            continue
        wstaw(LITERY[z], x, NAPIS_Y)
        x += len(LITERY[z][0]) + 1
    for x in range(SZER):  # jasne włókna po obu stronach rozdarcia
        r = rozdarcie(x)
        for y in (r - 1, r):
            if G[y][x] != ".":
                G[y][x] = "j"
    return ["".join(r) for r in G]


def scieg():  # litery RED THREAD: [(x, y, wiersze)], w pikselach kartki
    w, x = [], 6
    for z in "RED THREAD":
        if z == " ":
            x += 2
            continue
        w.append((x, SCIEG_Y, SCIEG[z]))
        x += 4
    return w


# nitka: jedna kreska od łapy czarnego przez piłkę i łapę rudego, po prawym brzegu, przez pięć ściegów, po lewym brzegu i pod napisem. Piksele kartki, środek piksela = +0,5
PIEC = [38.5, 30.5, 22.5, 14.5, 6.5]
KRESKA_RYS = [(18.4, 16.6), (20.0, 18.2), (21.4, 19.3), (23.5, 19.5), (25.6, 19.0), (27.4, 18.0), (30.0, 18.2), (33.6, 18.6), (37.4, 18.0), (41.2, 16.2), (45.6, 14.2)]  # to widać od początku
ROG = (43.6, 34.6)  # za ten róg nitka przyciąga oderwany dół


def szew():  # dalszy ciąg nitki: [(x, y, część)], część 0 = góra kartki, 1 = oderwany dół. Zaczyna się w ROG, po dwa punkty na ścieg, na końcu lewy brzeg i kreska pod napisem
    w = [(*ROG, 1)]
    for x in PIEC:
        a, b = x + 2.0, x - 2.0
        w += [(a, rozdarcie(int(a)) - 1.9, 0), (b, rozdarcie(int(b)) + 2.6, 1)]
    return w + [(3.3, 38.2, 1), (3.3, 41.6, 1), (4.6, 44.2, 1), (8.0, 44.6, 1), (17.0, 44.4, 1), (26.0, 44.7, 1), (35.0, 44.4, 1), (44.0, 44.6, 1)]


def gotowa():  # kartka po zszyciu: ten sam rysunek z nitką i napisem w pikselach (N = nitka, n = jej cień)
    G = [list(r) for r in rysuj()]
    P = [(x, y) for x, y in KRESKA_RYS] + [(45.4, 20.0), (45.0, 28.0)] + [(x, y) for x, y, _ in szew()]
    R = set()
    for (x0, y0), (x1, y1) in zip(P, P[1:]):
        n = max(1, int(math.hypot(x1 - x0, y1 - y0) * 4))
        for i in range(n + 1):
            x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
            R.add((min(SZER - 1, max(0, int(x))), min(WYS - 1, max(0, int(y)))))
    for x0, y0, w in scieg():
        for y, r in enumerate(w):
            for x, z in enumerate(r):
                if z == "#":
                    R.add((x0 + x, y0 + y))
    for x, y in R:
        if y + 1 < WYS and (x, y + 1) not in R and G[y + 1][x] in "psjcz":
            G[y + 1][x] = "n"
    for x, y in R:
        G[y][x] = "N"
    return ["".join(r) for r in G]


def podglad(plik, skala=14, z_nitka=True):
    from PIL import Image, ImageDraw
    G = rysuj() if z_nitka else gotowa()
    A = Image.new("RGB", (SZER * skala + 40, WYS * skala + 60), (70, 74, 92))
    D = ImageDraw.Draw(A)
    for y, r in enumerate(G):
        for x, z in enumerate(r):
            if z != ".":
                dy = 0 if y < rozdarcie(x) or not z_nitka else 20
                D.rectangle((20 + x * skala, 20 + y * skala + dy, 19 + (x + 1) * skala, 19 + (y + 1) * skala + dy), fill="#" + PALETA[z])
    if z_nitka:
        D.line([(20 + x * skala, 20 + y * skala) for x, y in KRESKA_RYS], fill="#E02238", width=skala)
        for x0, y0, w in scieg():
            for y, r in enumerate(w):
                for x, z in enumerate(r):
                    if z == "#":
                        D.rectangle((20 + (x0 + x) * skala, 40 + (y0 + y) * skala, 19 + (x0 + x + 1) * skala, 39 + (y0 + y + 1) * skala), fill="#E02238")
    A.save(plik)


if __name__ == "__main__":
    podglad(sys.argv[1], z_nitka="--gotowa" not in sys.argv)
    print("\n".join(rysuj()))
