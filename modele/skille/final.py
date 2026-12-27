# -*- coding: utf-8 -*-
"""Rzeźby Final Chapter z kostek: fala tuszu, olbrzymi ołówek i kawałki czerwonej wstążki-zakładki.
python -B modele/skille/final.py  → zrodla/pojedynek/Ataki/final/{DaneFali,DaneOlowka,DaneWstazki}.luau
Fala: płynie w stronę −Z, zero na ziemi pod grzebieniem. Ołówek: czubek w zerze, trzon w górę (+Y). Wstążka: człon leży w XZ, wzdłuż Z, wierzch w górę."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

FOL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "final")
TUSZ, TUSZ2, KRESKA, PIANA, PIANA2, KONTUR = "1B1822", "35313F", "F4F0F6", "FFFFFF", "CDC8D4", "0E0C12"


def los(i, k=0):
    x = math.sin(i * 127.1 + k * 311.7) * 43758.5453
    return x - math.floor(x)


# ------------------------------------------------------------ fala: przekrój (x w przód, y w górę) w kostkach, powtórzony wzdłuż szerokości z
SZ, KROK = 11, .6
Q = .55 / KROK  # kształt jest opisany w kostkach 0,55


def fala():
    m = Woksele(KROK, wierzch=0, spod=0, brzeg=0)
    m.kosc("Cialo", "", (0, 0, 0))
    m.kosc("Piana", "", (0, 0, 0))
    for z in range(-SZ, SZ):
        q = (z + .5) / SZ
        s = 1 - .30 * abs(q) ** 2.2 + .05 * math.sin(z * 1.3)  # w środku najwyższa
        prz = -5.5 * q * q + 1.2 * math.sin(z * .75)  # brzegi zostają z tyłu
        for x in range(-22, 17):
            for y in range(0, 22):
                u, v = ((x + .5) / Q - prz) / s, (y + .5) / Q / s
                tyl = v <= 20 * max(0, (u + 21) / 21) ** 1.7 if u <= 0 else ((u / 11.5) ** 2 + ((v - 10.5) / 9.5) ** 2 <= 1 and (v > 9 or u < 4))
                stopa = v < 2.4 * max(0, 1 - (u / 15) ** 2) if u > 0 else False
                rura = ((u - 5.2) / 7.0) ** 2 + ((v - 8.6) / 7.4) ** 2 <= 1
                if (tyl and not rura) or stopa:
                    m.pola["Cialo"][x, y, -z - 1] = TUSZ
    # białe kreski biegną z prądem wody (stałe z), co kilka kostek urwane
    c = m.pola["Cialo"]
    for (x, y, z) in list(c):
        wierzch = any((x + a, y + b, z) not in c for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        r = z % 3
        dl = (x + 2 * y) // 7
        if wierzch and r == 0 and los(dl, z) > .30:
            c[x, y, z] = KRESKA
        elif wierzch and r == 1 and los(dl, z + 40) > .72:
            c[x, y, z] = TUSZ2
    # piana: strzępiasty grzebień na krawędzi i „pazury” z klocków, każdy z czarnym spodem
    p = m.pola["Piana"]

    def klocek(x, y, z, a, b, d):
        x, y, z = round(x), round(y), round(z)
        for i in range(a):
            for j in range(b):
                for k in range(d):
                    p[x + i, y + j, z + k] = KONTUR if j == 0 else PIANA2 if j == 1 and b > 3 else PIANA
    for i, z in enumerate(range(-SZ, SZ - 1, 2)):
        q = (z + 1) / SZ
        s = 1 - .30 * abs(q) ** 2.2 + .05 * math.sin(z * 1.3)
        prz = -5.5 * q * q + 1.2 * math.sin(z * .75)
        for j, f in enumerate((108, 74, 44, 16, -8)):  # po łuku grzebienia, od tyłu do wargi
            if los(i * 7 + j, 2) < (.55, .42, .25, .08, .12)[j]:
                continue
            a = math.radians(f + 10 * (los(i, j) - .5))
            w = (1, 1, 2, 2, 2)[j]
            klocek(((11.2 * math.cos(a)) * s + prz) * Q - w / 2, (10.5 + 9.4 * math.sin(a)) * s * Q - 1, -z - 2, w, 2 + round(1.2 * los(i, j + 9)), 1 + (los(i, j + 30) > .4))
    for i in range(11):  # krople przed wargą
        z = round((los(i, 21) - .5) * 1.8 * SZ)
        g = 1
        klocek((11 + 5 * los(i, 23)) * Q, (4 + 12 * los(i, 24)) * Q, z, g, g + 1, g)
    # płynie w stronę −Z: x w przód → −z
    for k in m.pola:
        m.pola[k] = {(z, y, -x - 1): b for (x, y, z), b in m.pola[k].items()}
    return m


def olowek():
    m = Woksele(.55, wierzch=0, spod=1, brzeg=0)
    m.kosc("Olowek", "", (0, 0, 0))
    o = m.pola["Olowek"]
    R = 4.6
    for y in range(0, 60):
        r = .8 + y * .30 if y < 13 else R
        r = min(r, R)
        if y >= 58:
            r = R - .8
        for x in range(-5, 5):
            for z in range(-5, 5):
                a, b = x + .5, z + .5
                if max(abs(a), abs(b), (abs(a) + abs(b)) * .72) > r:
                    continue
                f = math.atan2(b, a) / math.pi * 4  # osiem ścian
                sc = int(math.floor(f + .5)) % 8
                if y < 4:
                    k = "17141D" if sc % 3 else "3C3846"
                elif y < 12 + (sc % 2) * 2 + (x + z) % 2:
                    k = "FFFFFF" if sc % 2 else "DAD5DF"
                elif y < 48:
                    k = ("1B1822", "4A4654", "1B1822", "F4F0F6", "1B1822", "4A4654", "1B1822", "8C8794")[sc]
                elif y < 53:
                    k = "F4F0F6" if y % 2 else "8C8794"
                else:
                    k = "FFFFFF" if sc % 4 else "CDC8D4"
                o[x, y, z] = k
    for (x, y, z) in list(o):  # czarna kreska na krawędzi drewna i skuwki
        if y in (13, 48, 53):
            o[x, y, z] = "0E0C12"
    return m


def wstazka():
    m = Woksele(.5, wierzch=0, spod=1, brzeg=0)
    m.kosc("Czlon", "", (0, 0, 0))
    m.kosc("Koniec", "", (0, 0, 0))
    CZ, CZ2, CZ3, ZL, ZL2 = "E8303C", "D42434", "B8182C", "FFC23C", "E8982A"
    for z in range(-2, 2):
        for x in range(-6, 6):
            brz = x in (-6, -5, 4, 5)
            m.pola["Czlon"][x, 0, z] = (ZL if x in (-6, 5) else ZL2) if brz else (CZ if (x // 2 + z // 2) % 2 else CZ2) if abs(x + .5) < 4 else CZ3
    for z in range(-8, 2):  # jaskółczy ogon: wcięcie w środku, złoty brzeg
        for x in range(-6, 6):
            gl = -8 + max(0, 6 - abs(x + .5)) * 1.0
            if z + .5 < gl:
                continue
            brz = x in (-6, -5, 4, 5) or z + .5 < gl + 2
            m.pola["Koniec"][x, 0, z] = (ZL if x in (-6, 5) or z + .5 < gl + 1 else ZL2) if brz else (CZ if (x // 2 + z // 2) % 2 else CZ2)
    return m


if __name__ == "__main__":
    for f, n, sp in ((fala, "DaneFali", 2), (olowek, "DaneOlowka", 2), (wstazka, "DaneWstazki", 1)):
        m, cel = f(), os.path.join(FOL, n + ".luau")
        tr = m.model(n, plik=cel, spoina=sp)
        s = open(cel, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/final.py (kostki)")
        open(cel, "w", encoding="utf-8", newline="\n").write(s)
        print(n, "trójkątów", tr, "znaków", len(s), {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})
