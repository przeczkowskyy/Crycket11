# -*- coding: utf-8 -*-
"""Midas Paw: wspólne barwy i kształt złotej łapy dla banera, ikony i modelu w grze (modele/skille/midas.py). Wszystko z kodu.
Łapa jest opisana odległościami (SDF) w swoich jednostkach: szerokość ok. 2, środek w (0, 0), palce do góry, opuszki do patrzącego."""
import numpy as np

# złoto w sześciu tonach: krem, jasne, złoto, bursztyn, brąz, brąz w cieniu; rubinowe opuszki; winna noc
ZLOTO = ["FFF8CE", "FFE27C", "FFC22E", "F0951A", "BE5F10", "7A330E"]
RUBIN = ["FFD3DC", "FF86A4", "F23E70", "C81C54", "8E0F44", "560A34"]
NOC = ["7A1244", "560C38", "3C0A30", "290724", "190516"]
KRESKA = "2A0A12"
hexy = lambda s: np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
gladko = lambda a, b, x: (lambda u: u * u * (3 - 2 * u))(np.clip((x - a) / (b - a), 0, 1))

PALCE = [(-.735, .215, .245, .335, 24), (-.275, .610, .265, .365, 7), (.275, .610, .265, .365, -7), (.735, .215, .245, .335, -24)]  # x, y, promienie, obrót
DLON = [(0, -.30, .70, .56), (-.36, -.42, .44, .44), (.36, -.42, .44, .44)]
OPUSZKI = [(x * 1.0, y - .035, .128, .195, k) for x, y, _, _, k in PALCE]
PODUSZKA = [(0, -.185, .245), (-.215, -.385, .205), (.215, -.385, .205), (0, -.43, .215)]


def elipsa(x, y, cx, cy, rx, ry, kat=0.):  # przybliżona odległość od elipsy: ujemna w środku
    c, s = np.cos(np.radians(kat)), np.sin(np.radians(kat)); a, b = x - cx, y - cy
    u, v = c * a + s * b, -s * a + c * b
    k = np.sqrt((u / rx) ** 2 + (v / ry) ** 2) + 1e-9
    g = np.sqrt((u / rx ** 2) ** 2 + (v / ry ** 2) ** 2) + 1e-9
    return k * (k - 1) / g


def suma(a, b, k):  # gładka suma dwóch kształtów
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def lapa(x, y):
    """→ słownik odległości: obrys całej łapy, każdy palec, dłoń, opuszki (najbliższa) i numer opuszki (0–3 palce, 4 poduszka)."""
    d = elipsa(x, y, *DLON[0])
    for q in DLON[1:]:
        d = suma(d, elipsa(x, y, *q), .10)
    palce = [elipsa(x, y, *q) for q in PALCE]
    calosc = d
    for p in palce:
        calosc = suma(calosc, p, .07)
    op = [elipsa(x, y, *q) for q in OPUSZKI]
    po = np.hypot(x - PODUSZKA[0][0], y - PODUSZKA[0][1]) - PODUSZKA[0][2]
    for cx, cy, r in PODUSZKA[1:]:
        po = suma(po, np.hypot(x - cx, y - cy) - r, .09)
    wszystkie = np.stack(op + [po])
    return {"calosc": calosc, "palce": np.stack(palce), "dlon": d, "opuszki": wszystkie.min(0), "ktora": wszystkie.argmin(0)}


def wysokosc(x, y):
    """Wypukłość łapy (0–1): palce i dłoń jak poduszki z rowkami między nimi, opuszki wystają ponad złoto."""
    q = lapa(x, y)
    kopula = lambda d, w: np.sqrt(np.clip(1 - (1 - np.clip(-d / w, 0, 1)) ** 2, 0, 1))
    z = np.maximum(kopula(q["dlon"], .42), (kopula(q["palce"], .24) * .92).max(0))
    z = np.maximum(z, .35 * kopula(q["calosc"], .12))
    op = q["opuszki"]
    z = z - .26 * gladko(.060, 0, op) * (op > -.03)                                # rowek dookoła opuszki
    z = np.where(op < 0, .74 + .34 * kopula(op, .15), z)
    return np.where(q["calosc"] < 0, np.maximum(z, .05), 0), q


def ton(z, x, y, krok, swiatlo=(-.46, .62, .64), wys=.42):
    """Oświetlenie wysokości z(x, y) na siatce o oczku `krok` → jasność 0–1 (1 = najjaśniej)."""
    gy, gx = np.gradient(z * wys, krok)
    if y[0, 0] > y[-1, 0]:  # wiersze od góry
        gy = -gy
    n = np.stack([-gx, -gy, np.ones_like(z)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
    l = np.array(swiatlo); l = l / np.linalg.norm(l)
    return np.clip(n @ l, 0, 1)


def stopien(j, progi=(.93, .80, .62, .44, .27)):  # jasność → numer tonu 0–5
    w = np.zeros(np.shape(j), int)
    for p in progi:
        w += j < p
    return w


# moneta 13 × 13 z odciskiem łapy: 1 rant, 2 pole, 3 łapa (dwa palce wyżej, dwa niżej po bokach, poduszka)
MONETA = ["....11111....",
          "..112222211..",
          ".12233233221.",
          ".12233233221.",
          "1233222223321",
          "1233233323321",
          "1222333332221",
          "1223333333221",
          "1223333333221",
          ".12233233221.",
          ".12222222221.",
          "..112222211..",
          "....11111...."]
