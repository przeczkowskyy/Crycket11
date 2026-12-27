# -*- coding: utf-8 -*-
"""Zdobywanie BUTTERFLY EFFECT: wspólne chwile i klucze. q = sekundy od początku aktu (w grze n.os.AKT). Czyta je Blender (scena.py), eksport kotka (eksport.py) i wypiekanie do gry (zapiecz.py).
Układ jest układem kotka z gry: −Z przed nim, stopy w zerze, 1 = jeden stud.
  0,00 z kartki wychodzi złoty motylek · 0,52 cięcie na pyszczek · 0,86 siada na nosie, zez · 1,17 JEDNO machnięcie i nic · 1,50 podmuch · 2,16 rozwija się olbrzym · 2,44 oczy
  2,60 kotek zerka na nas, olbrzym na motylka · 2,78 razem unoszą skrzydła · 3,20 razem machają = WYBUCH"""
import math

WYCHODZI, CIECIE, SIADA, UNOSI, MACH, PODMUCH = 0.06, 0.52, 0.86, 0.96, 1.17, 1.50
WSTAJE, ROZWIJA, OCZY, PATRZY, ZAMACH, KLASK, AKT = 1.90, 2.16, 2.44, 2.60, 2.78, 3.16, 3.20
CIECIE2 = 3.30  # powrót kamery za kotka, zasłonięty motylami
GODLO = AKT + 0.42  # w grze liczone od wybuchu
MRUGA = 4.16  # olbrzym puszcza oko (w grze dopiero, gdy stanie liczba)
KONIEC_FILMU = 4.74
POCZATEK_FILMU = -0.36
FPS = 60  # klatek ruchu; film bierze co drugą
K = 1.6  # skala kotka (Postac.SKALA)
# próbki ruchu roju dla gry (zapiecz.py): do cięcia i po nim osobno, żeby odtwarzanie nie wygładzało przez cięcie
KROK_GRY, KONIEC_ROJU = 0.05, 4.60
PROBKI_GRY = [[min(PODMUCH + i * KROK_GRY, 3.29) for i in range(37)], [max(CIECIE2 + i * KROK_GRY, 3.3068) for i in range(27)]]


def klucze(tab, t, kol=1):  # to samo co L.klucze w grze: Hermite ze średnią harmoniczną nachyleń, bez przestrzeleń
    n = len(tab)
    if t <= tab[0][0]:
        return tab[0][kol]
    if t >= tab[-1][0]:
        return tab[-1][kol]
    i = 0
    while tab[i + 1][0] < t:
        i += 1

    def nach(j):
        if j <= 0 or j >= n - 1:
            return 0
        a = (tab[j][kol] - tab[j - 1][kol]) / (tab[j][0] - tab[j - 1][0])
        b = (tab[j + 1][kol] - tab[j][kol]) / (tab[j + 1][0] - tab[j][0])
        return 0 if a * b <= 0 else 2 * a * b / (a + b)
    h = tab[i + 1][0] - tab[i][0]
    x = (t - tab[i][0]) / h
    x2, x3 = x * x, x * x * x
    return (2 * x3 - 3 * x2 + 1) * tab[i][kol] + (x3 - 2 * x2 + x) * h * nach(i) + (-2 * x3 + 3 * x2) * tab[i + 1][kol] + (x3 - x2) * h * nach(i + 1)


def gladko(a, b, t):
    x = min(1, max(0, (t - a) / (b - a)))
    return x * x * x * (x * (x * 6 - 15) + 10)


# ------------------------------------------------------------------ kotek: dodatki do pozy (stopnie i study), w grze oddaje je pole `kotek` modułu
POZA = {
    # głowa w górę: idzie za motylkiem, potem sztywno prosto; w podmuchu odrzuca ją do tyłu
    "gora": [(0, 0), (0.10, 0), (0.40, 15), (0.52, 21), (0.70, 27), (0.82, 22), (0.90, 17), (0.98, 19), (1.46, 19), (1.53, 21), (1.64, 33), (1.86, 24), (2.20, 20), (3.10, 20), (3.24, 6), (3.5, 0)],
    # głowa w lewo: wodzi za nim nosem
    "bok": [(0, 0), (0.30, 0), (0.52, -9), (0.64, 9), (0.76, -5), (0.86, 0), (3.4, 0)],
    # odchylenie: ujemne do tyłu
    "sklon": [(0, 0), (0.45, 0), (0.80, -2), (0.88, -6), (0.98, -3), (1.48, -3), (1.62, -19), (1.92, -12), (2.16, -9), (2.30, -13), (2.60, -7), (3.05, -6), (3.24, 0)],
    "kuca": [(0, 0), (0.80, 0), (0.87, 0.12), (0.97, 0.02), (1.49, 0.02), (1.58, 0.20), (1.80, 0.10), (2.18, 0.10), (2.26, 0.22), (2.50, 0.10), (3.1, 0.10), (3.2, 0)],
    # strach kładzie uszy po sobie
    "strach": [(0, 0), (0.84, 0), (0.90, 0.35), (1.30, 0.25), (1.49, 0.25), (1.57, 1.0), (2.05, 0.75), (2.18, 0.8), (2.30, 1.0), (2.70, 0.7), (3.05, 0.9), (3.2, 0.9), (3.4, 0.2)],
    # wiatr na szaliku (studów na sekundę, w stronę −Z, więc szalik leci do tyłu) i w bok
    "wiatr": [(0, 0), (1.48, 0), (1.56, 30), (1.90, 24), (2.12, 14), (2.24, 32), (2.55, 15), (2.80, 8), (3.14, 8), (3.22, 34), (3.6, 10), (4.2, 0)],
}
DRZY = (2.40, 3.12)  # od–do: kotek trzęsie się ze strachu (głowa ±1,3° na boki)


def poza(q):
    r = {k: klucze(v, q) for k, v in POZA.items()}
    d = gladko(DRZY[0], DRZY[0] + 0.15, q) * (1 - gladko(DRZY[1], DRZY[1] + 0.08, q))
    r["bok"] += 1.3 * d * math.sin(58 * q)
    return r


# ------------------------------------------------------------------ oczy: źrenice (−1…1: do środka i w górę), powieka 0–1, wielkość źrenicy
OCZY_K = {
    "srodek": [(0, 0), (0.78, 0.1), (0.88, 1), (2.52, 1), (2.60, 0), (2.76, 0), (2.84, 1), (4, 1)],
    "bok": [(0, 0), (0.50, -0.7), (0.62, 0.8), (0.74, -0.6), (0.84, 0), (4, 0)],  # razem w tę samą stronę: + w prawo kotka
    "gora": [(0, 0), (0.50, -0.5), (0.64, 0.6), (0.76, 0.5), (0.88, -0.55), (2.52, -0.55), (2.60, 0.05), (2.76, 0.05), (2.84, -0.55), (4, -0.55)],
    "powieka": [(0, 0), (1.36, 0), (1.40, 1), (1.43, 1), (1.47, 0), (2.50, 0), (2.54, 1), (2.58, 0), (4, 0)],
    "zrenica": [(0, 1), (0.84, 1), (0.90, 0.72), (1.50, 0.72), (1.58, 0.56), (2.50, 0.56), (2.60, 0.48), (2.78, 0.48), (2.86, 0.60), (4, 0.6)],
    "brwi": [(0, 0), (0.80, 0), (0.88, 1), (0.98, 0.7), (1.50, 0.7), (1.58, 1.3), (2.50, 1.0), (2.60, 1.5), (2.80, 1.0), (4, 1)],  # uniesienie
}


def oczy(q):
    return {k: klucze(v, q) for k, v in OCZY_K.items()}


FUTRO, BIEL, CZERN, KRESKA = "F28A2E", "F8F4EA", "1B1625", "7A3410"


def plytki(q):  # oczy kotka z płytek przyklejonych do głowy → { nazwa, barwa, miejsce, rozmiar, obrót° } w układzie głowy przed skalą; przykrywają złe brwi i powieki z modelu
    o, r = oczy(q), []
    s, pw, br = o["zrenica"], min(1, max(0, o["powieka"])), o["brwi"]
    a, b = 0.205 * s, 0.27 * s
    mx, my = 0.218 - a / 2, 0.278 - b / 2  # jak daleko od środka oka dojdzie źrenica
    for z in (1, -1):
        X, Y = z * 0.43, 0.90
        dx, dy = -z * mx * o["srodek"] + 0.6 * mx * o["bok"] * (1 - o["srodek"]), my * o["gora"]
        r += [("czolo%d" % z, FUTRO, (X, 1.18, -0.864), (0.50, 0.27, 0.02), 0), ("biel%d" % z, BIEL, (X, Y, -0.880), (0.46, 0.58, 0.02), 0),
              ("zren%d" % z, CZERN, (X + dx, Y + dy, -0.898), (a, b, 0.02), 0), ("blik%d" % z, "FFFFFF", (X + dx - 0.24 * a, Y + dy + 0.24 * b, -0.912), (0.40 * a, 0.32 * b, 0.02), 0),
              ("powieka%d" % z, FUTRO, (X, Y + 0.30 - 0.30 * pw, -0.930), (0.48, 0.60 * pw, 0.02), 0), ("rzesy%d" % z, KRESKA, (X, Y + 0.30 - 0.60 * pw, -0.944), (0.44, 0.06 if pw > 0.05 else 0, 0.02), 0),
              ("brew%d" % z, KRESKA, (z * 0.44, 1.29 + 0.05 * br, -0.900), (0.36, 0.08, 0.03), -z * 11 * br)]
    return r


def lua(n, x):  # słownik kluczy → zapis Luau
    return "%s = {\n%s}" % (n, "".join("\t%s = { %s },\n" % (k, ", ".join("{ %s }" % ", ".join(("%.3f" % a).rstrip("0").rstrip(".") for a in w) for w in v)) for k, v in x.items()))
