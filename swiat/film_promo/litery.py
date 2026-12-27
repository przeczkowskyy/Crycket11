# -*- coding: utf-8 -*-
"""Napisy filmu w wyglądzie gry: wielkie słowa z klocków (pismo i cieniowanie z zrodla/pojedynek/Wspolne/NapisyWspolne.luau), tabliczki rzadkości i pasek TAP z atlasu ekranu.
Podgląd: PYTHONUTF8=1 python -B swiat/film_promo/litery.py <wynik.png>"""
import functools, importlib.util, os, re, sys
import numpy as np
from PIL import Image
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
ZR = os.path.join(KOR, "zrodla"); OBR = os.path.join(KOR, "assets", "processed", "Crycket11")
czytaj = lambda *s: open(os.path.join(ZR, *s), encoding="utf-8").read()
ZNAKI = {z: w.split(" ") for z, w in re.findall(r'\["(.)"\] = "([#. ]+)"', czytaj("pojedynek", "Wspolne", "NapisyWspolne.luau"))}
ZNAKI.update({k: v.split(" ") for k, v in {  # czego gra nie ma, a film potrzebuje
    "?": ".####. ###### ##..## ...### ..###. ...... ..##.. ..##..",
    "%": "##..## ##..## ...##. ..##.. ..##.. .##... ##..## ##..##",
    "+": "...... ..##.. ..##.. ###### ###### ..##.. ..##.. ......",
    "/": "....## ....## ...##. ..##.. ..##.. .##... ##.... ##....",
}.items()})

ATR = (38, 26, 78)
P = dict(  # pismo: lico góra, lico dół, pośrednia, cień, obwódka
    zloty=((255, 252, 226), (255, 208, 66), (238, 132, 40), (176, 74, 34), ATR), bialy=((255, 255, 255), (190, 224, 255), (130, 170, 240), (84, 104, 190), ATR),
    luck=((255, 250, 160), (255, 120, 190), (238, 80, 170), (150, 40, 130), ATR), zielen=((236, 255, 170), (96, 224, 84), (50, 170, 90), (24, 110, 80), ATR),
    roz=((255, 236, 250), (255, 128, 214), (220, 70, 180), (140, 34, 130), ATR), blekit=((226, 255, 255), (70, 200, 255), (40, 130, 240), (30, 70, 170), ATR),
    ogien=((255, 240, 150), (255, 110, 40), (230, 50, 40), (130, 16, 40), (44, 10, 30)), fiolet=((246, 226, 255), (178, 110, 255), (120, 60, 230), (70, 30, 150), ATR),
    tajny=((255, 250, 226), (255, 200, 70), (180, 120, 30), (70, 40, 20), (16, 10, 24)), teczowy=((255, 255, 255), (255, 196, 90), (255, 90, 160), (90, 50, 200), ATR))
RZ = {k: (tuple(map(int, a.split(","))), tuple(map(int, (b or a).split(",")))) for k, a, b in  # rzadkość → jej barwy z Katalogu
      re.findall(r'(\w+) = \{ nazwa = "[A-Z]+"[^\n]*?kolor = RGB\(([\d, ]+)\)(?:[^\n]*?RGB\(([\d, ]+)\))?', czytaj("wspolne", "Katalog.luau"))}
TLA = dict(common=(104, 100, 128), uncommon=(44, 138, 48), rare=(30, 104, 200), epic=(122, 50, 200), legendary=(216, 122, 10), mythic=(196, 20, 78), divine=(10, 128, 134), primal=(206, 88, 14), astral=(206, 52, 178),
           ascended=(38, 128, 206), eternal=(66, 74, 214), godly=(204, 134, 8), omega=(178, 14, 22), secret=(24, 16, 36))  # tło tabliczki jak w grze (robocze/runda7/grafiki/plansza_tabliczki.png)
RAMY = dict(divine=("UIMix8", 0, 692), primal=("UIMix15", 500, 100), astral=("UIMix14", 324, 860), ascended=("UIMix14", 324, 760), eternal=("UIMix15", 0, 0), godly=("UIMix15", 500, 0), omega=("UIMix15", 0, 100), secret=("UIMix15", 0, 200))  # 496 × 96 w atlasie: 124 × 24 piksele po 4


def pole(tekst):  # → tablica bool 8 × szerokość, wiersz 0 na górze
    w = []
    for z in tekst:
        k = np.zeros((8, 3), bool) if z == " " else np.array([[c == "#" for c in r] for r in ZNAKI[z]])
        w += [k, np.zeros((8, 1), bool)]
    return np.concatenate(w[:-1], 1)


def _barwy(b, tlo=None):
    a = [np.array(x, float) for x in b]
    lico = a[0] * 0.75 + a[1] * 0.25
    return dict(jasny=a[0] * 0.4 + 255 * 0.6, lico=lico, dol=a[1], ciemny=a[1] * 0.55 + a[3] * 0.45, tlo=np.array(tlo or b[4], float))


@functools.lru_cache(None)
def slowo(tekst, barwy, px, wypustki=True, g=2):
    """Słowo jak N.slowo z gry. barwy: nazwa z P albo piątka barw; px: ile punktów obrazu ma piksel litery (litera ma 8 × g pikseli); → obraz RGBA z obwódką"""
    b = _barwy(P[barwy] if isinstance(barwy, str) else barwy)
    f = pole(tekst); h, w = f.shape
    z = 4 * g  # zapas dookoła
    m = np.zeros((h * g + 2 * z, w * g + 2 * z), bool)
    m[z:z + h * g, z:z + w * g] = np.kron(f, np.ones((g, g), bool))
    lit = m.copy()
    if wypustki and g > 1:  # wypustki: dwa środkowe piksele na dwóch sąsiednich polach, jeden piksel nad literą
        for y in range(h):
            for x in range(0, w - 1, 2):
                if f[y, x] and f[y, x + 1] and (y == 0 or not (f[y - 1, x] or f[y - 1, x + 1])):
                    m[z + y * g - 1, z + x * g + 1:z + x * g + 2 * g - 1] = True
    nad = np.zeros_like(m); nad[1:] = m[:-1]; pod = np.zeros_like(m); pod[:-1] = m[1:]
    ob = m.copy(); OB = 1 if g == 1 else g
    for a in range(-OB, OB + 1):
        for c in range(-OB, OB + 2):  # pod literą o piksel grubsza (cień)
            ob |= np.roll(np.roll(m, a, 1), c, 0)
    im = np.zeros((*m.shape, 4), np.uint8)
    im[ob] = (*b["tlo"].astype(int), 255)
    wys = np.arange(m.shape[0])[:, None] * np.ones((1, m.shape[1]))
    gora = wys < z + h * g / 2
    for maska, k in ((m & gora, "lico"), (m & ~gora, "dol"), (m & ~pod, "ciemny"), (m & (~nad | (wys < z)), "jasny")):
        im[maska] = (*b[k].astype(int), 255)
    y, x = np.nonzero(im[..., 3]); im = im[y.min():y.max() + 1, x.min():x.max() + 1]
    return Image.fromarray(im).resize((im.shape[1] * px, im.shape[0] * px), Image.NEAREST)


@functools.lru_cache(None)
def tabliczka(rz, tekst, px=8):  # tabliczka rzadkości z gry z dowolnym napisem; px: ile punktów ma jej piksel
    p, x, y = RAMY[rz]
    r = Image.open(os.path.join(OBR, "C11%s.png" % p)).convert("RGBA").crop((x, y, x + 496, y + 96)).resize((124, 24), Image.NEAREST)
    a = np.array(r); puste = a[..., 3] < 128
    wn = np.zeros_like(puste); stos = [(14, 62)]  # środek ramy
    while stos:
        v, u = stos.pop()
        if 0 <= v < 24 and 0 <= u < 124 and puste[v, u] and not wn[v, u]:
            wn[v, u] = True; stos += [(v + 1, u), (v - 1, u), (v, u + 1), (v, u - 1)]
    k = np.array(TLA[rz], float)
    for v in range(24):  # góra pola jaśniejsza, dół ciemniejszy
        a[v][wn[v]] = (*np.clip(k * (1.16 if v < 9 else 1.0 if v < 16 else 0.84), 0, 255).astype(int), 255)
    r = Image.fromarray(a)
    f = pole(tekst)
    tajna = rz == "secret"
    t = np.array(slowo(tekst, ((255, 255, 255), (255, 214, 110) if tajna else (232, 240, 255), (0, 0, 0), (150, 110, 60) if tajna else (120, 120, 170), (18, 10, 30)), 1, False, 1))
    t = Image.fromarray(t)
    r.alpha_composite(t, (max(0, 62 - t.width // 2), max(0, 14 - t.height // 2)))
    return r.resize((124 * px, 24 * px), Image.NEAREST)


@functools.lru_cache(None)
def wycinek(nazwa, k=1.0):  # kawałek atlasu ekranu po nazwie z Atlas.luau, powiększony k razy
    m = re.search(r'\b%s = \{ "(\w+)", (\d+), (\d+), (\d+), (\d+)' % nazwa, czytaj("wspolne", "Atlas.luau"))
    x, y, w, h = map(int, m.groups()[1:])
    im = Image.open(os.path.join(OBR, "C11%s.png" % m[1])).convert("RGBA").crop((x, y, x + w, y + h))
    return im if k == 1 else im.resize((max(1, round(w * k)), max(1, round(h * k))), Image.NEAREST if k == int(k) else Image.LANCZOS)


@functools.lru_cache(None)
def moneta(bok):
    m = wycinek("moneta_m")
    return m.resize((17, 17), Image.NEAREST).resize((bok, bok), Image.NEAREST if bok % 17 == 0 else Image.LANCZOS)


@functools.lru_cache(None)
def tytul(wiersze, obok):
    """Tytuł w wyglądzie logo gry (pismo, barwy i piłkę rysuje narzedzia/mix/logo.py): pierwszy wiersz dwa razy większy, jego „O” to piłka. obok=False: wiersze jeden pod drugim, obok=True: pierwszy z lewej, reszta po prawej.
    → [(obraz litery, x, y, numer wiersza, która w wierszu)], szerokość, wysokość całości"""
    s = importlib.util.spec_from_file_location("logo_gry", os.path.join(KOR, "narzedzia", "mix", "logo.py")); L = importlib.util.module_from_spec(s); s.loader.exec_module(L)
    rzedy = []
    for nr, t in enumerate(wiersze):
        ile, zn = 2 if nr == 0 else 1, [z for z in t if z != " "]
        lit, _ = L.piksele(t)
        r, dosun = [], 0
        for j, (x, a) in enumerate(lit):
            pil = nr == 0 and len(zn) == len(lit) and zn[j] == "O"
            im = Image.fromarray(L.pilka(5 * ile) if pil else L.litera(a, ile, L.WIERSZE[nr % len(L.WIERSZE)][2]))
            X = x * ile * L.K + dosun
            if nr == 0:  # wielkie słowo: równe przerwy, tak jak na ekranie ładowania
                X = r[-1][1] + r[-1][0].width + L.PRZERWA if r else 0
            elif r and X < r[-1][1] + r[-1][0].width - 8:
                brak = r[-1][1] + r[-1][0].width - 8 - X; dosun += brak; X += brak
            r.append((im, X))
        rzedy.append(r)
    szer = [r[-1][1] + r[-1][0].width for r in rzedy]; wys = [max(im.height for im, _ in r) for r in rzedy]
    w = []
    if obok and len(rzedy) > 1:
        x1, h1 = szer[0] + 34, sum(wys[1:]); H = max(wys[0], h1); W = x1 + max(szer[1:])
        w += [(im, x, (H - wys[0]) // 2, 0, j) for j, (im, x) in enumerate(rzedy[0])]
        y = (H - h1) // 2
        for nr in range(1, len(rzedy)):
            w += [(im, x1 + (W - x1 - szer[nr]) // 2 + x, y, nr, j) for j, (im, x) in enumerate(rzedy[nr])]; y += wys[nr]
    else:
        W, y = max(szer), 0
        for nr, r in enumerate(rzedy):
            p = min(1.45, W / szer[nr]) if nr == 0 else 1  # wielkie słowo rośnie do całej szerokości
            if p > 1.02:
                r = [(im.resize((round(im.width * p), round(im.height * p)), Image.LANCZOS), x * p) for im, x in r]; szer[nr] *= p; wys[nr] = round(wys[nr] * p)
            w += [(im, round(x + (W - szer[nr]) / 2), y, nr, j) for j, (im, x) in enumerate(r)]; y += wys[nr] + 2
        H = y - 2
    return w, W, H


if __name__ == "__main__":
    A = Image.new("RGB", (1900, 1500), (96, 150, 210))
    y = 10
    for i, (t, b) in enumerate((("NORMAL SOCCER?", "bialy"), ("NOPE!", "luck"), ("TAP TAP TAP!!!", "zloty"), ("GOAL!", "zielen"), ("0.0005% CHANCE", "tajny"), ("+72M/S", "zielen"), ("INFINITE!", "teczowy"), ("UNLOCK", "blekit"), ("ANIME SHOTS!", "ogien"))):
        im = slowo(t, b, 6); A.paste(im, (10, y), im); y += im.height + 8
    y = 10
    for r, t in (("divine", "DIVINE"), ("primal", "PRIMAL"), ("astral", "ASTRAL"), ("ascended", "ASCENDED"), ("eternal", "ETERNAL"), ("godly", "GODLY"), ("omega", "TWIN DRAGONS"), ("secret", "PRISM BUTTERFLY")):
        im = tabliczka(r, t, 6); A.paste(im, (1100, y), im); y += im.height + 8
    for k, n in enumerate(("pasek", "pasekk", "lapka_m")):
        im = wycinek(n); A.paste(im, (1100, y), im); y += im.height + 8
    A.save(sys.argv[1]); print(RZ)
