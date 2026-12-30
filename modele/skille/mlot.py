# -*- coding: utf-8 -*-
"""Rzeźby strzału MAGMA HAMMER z kostek: olbrzymi młot z bazaltu, kowadło, popękana murawa, bruzda za piłką, krater i słupy góry.
python -B modele/skille/mlot.py  → zrodla/pojedynek/Ataki/mlot/Dane{Obucha,Kowadla,Ziemi,Gory}.luau

MŁOT (DaneObucha): zero to środek obucha, X to kierunek uderzenia (obie strony biją), trzonek idzie w dół (−Y), bok kostki 0,4 studa.
  Kości: Obuch (bazalt i żelazne obręcze), Zyly (lawa w szczelinach, świeci), Znak (kocia łapka po obu stronach, świeci), Bijak (rozgrzane czoła, świecą), Trzon.
KOWADŁO (DaneKowadla): zero na ziemi pod środkiem, wierzch na wysokości KOW_WYS, róg w stronę +X. Kości: Kowadlo, KowZyly (świeci).
ZIEMIA (DaneZiemi): Krag1–Krag3 to pęknięcia wokół środka, coraz dalej (−Z to kierunek strzału); każdy ma drugą kość z lawą (Krag1L…). Bruzda1, Bruzda2 (i …L): odcinek
  rozoranej murawy długości 2,4 studa. Krater (i KraterL): płyty wypchnięte dookoła trzonka.
GÓRA (DaneGory): Slup1–Slup3 (i …L): słupy bazaltu z lawą na wierzchu, zero na wierzchołku, sięgają w dół; KraterG: wieniec skał pod młotem."""
import math, os, random, sys
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(TU))
from woksele import C11, Woksele, rampa  # noqa: E402
CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "mlot")
# Bazalt jest cieplejszy i jaśniejszy niż prawdziwy: na nocnym, fioletowym niebie czarna bryła by zniknęła, a w Magma Maw bazalt jest zimny, fioletowy
BAZALT = rampa("b08e80 86685e 634b47 48373b 33262f 211722")
ZELAZO = rampa("fff4e4 dccfcc aa9da6 7e7484 5a5068 3c344c")
MOSIADZ = rampa("fff0b4 ffd766 f2ac3a c87a2a 965024 663222")
SKORA = rampa("d88a56 b0643e 8a4630 663026 482020 301418")
LAWA = ("FFF3A8", "FFD24A", "FFA020", "FF6A12", "D93A10")
KOW_WYS = 1.05


def los(*a):
    x = math.sin(sum((i + 1.37) * 127.1 * (q + .713) for i, q in enumerate(a))) * 43758.5453
    return x - math.floor(x)


class Kon(Woksele):
    """kostki sąsiednich kości, które ruszają się razem, zakrywają się nawzajem"""
    def __init__(self, krok, **o):
        super().__init__(krok, **o)
        self.pary = {}

    def czworokaty(self, k):
        inne = [q for q in self.pary.get(k, ()) if q in self.pola]
        if not inne:
            return super().czworokaty(k)
        wlasne = self.pola[k]
        zajete = set()
        for q in inne:
            zajete |= set(self.pola[q])
        zajete -= set(wlasne)

        class Pole(dict):
            def __contains__(s, p):
                return dict.__contains__(s, p) or p in zajete
        self.pola[k] = Pole(wlasne)
        try:
            return super().czworokaty(k)
        finally:
            self.pola[k] = wlasne


LAPKA = ["...##..##...",
         "...##..##...",
         "##.##..##.##",
         "##........##",
         "##..####..##",
         "...######...",
         "..########..",
         "..########..",
         "...##..##..."]


def mlot():
    m = Kon(.4, wierzch=-.9, spod=.9, brzeg=.6)
    m.kosc("Trzon", "", (0, 0, 0))
    m.kosc("Obuch", "", (0, 0, 0))
    m.kosc("Zyly", "", (0, 0, 0), neon=True)
    m.kosc("Znak", "", (0, 0, 0), neon=True)
    m.kosc("Bijak", "", (0, 0, 0), neon=True)
    for a in ("Obuch", "Zyly", "Znak", "Bijak"):
        m.pary[a] = [q for q in ("Obuch", "Zyly", "Znak", "Bijak") if q != a]
    # ziarna płyt bazaltu: szczeliny biegną na granicach
    rnd = random.Random(11)
    ziarna = [(rnd.uniform(-8, 8), rnd.uniform(-8, 8), rnd.uniform(-8, 8)) for _ in range(26)]

    def plyta(x, y, z):
        d = sorted((max(abs(x - a), abs(y - b), abs(z - c)) + .25 * (abs(x - a) + abs(y - b) + abs(z - c)), i) for i, (a, b, c) in enumerate(ziarna))
        return d[0][1], d[1][0] - d[0][0]
    R = 7
    for x in range(-7, 7):
        for y in range(-R, R):
            for z in range(-R, R):
                X, Y, Z = x + .5, y + .5, z + .5
                kr = sum(abs(q) > R - 1 for q in (Y, Z))
                if kr == 2:  # ścięte krawędzie
                    continue
                pow_ = abs(Y) > R - 1 or abs(Z) > R - 1
                nr, gr = plyta(X, Y, Z)
                if pow_:
                    tarcza = abs(Z) > R - 1 and abs(X) < 6.6 and abs(Y) < 5.2
                    if tarcza and abs(X) < 6.1 and abs(Y) < 4.7:  # gładka tarcza pod łapką, cofnięta o kostkę
                        continue
                    if not tarcza and gr < .95:
                        continue  # szczelina: niżej widać lawę
                    t = 1.5 + 1.6 * los(nr, 3)
                    if tarcza:
                        t = 1.0
                    m.pola["Obuch"][x, y, z] = (BAZALT, round(t * 2) / 2)
                else:
                    wn = max(abs(Y), abs(Z)) > R - 2
                    if wn:
                        m.pola["Obuch"][x, y, z] = (BAZALT, 4) if abs(Z) > R - 2 and abs(X) < 6.1 and abs(Y) < 4.7 else (BAZALT, 3)
    # lawa w szczelinach: kostka tuż pod powierzchnią
    ob, zy = m.pola["Obuch"], m.pola["Zyly"]
    for x in range(-7, 7):
        for y in range(-R, R):
            for z in range(-R, R):
                X, Y, Z = x + .5, y + .5, z + .5
                if (abs(Y) > R - 1) + (abs(Z) > R - 1) != 1 or (x, y, z) in ob or (abs(Z) > R - 1 and abs(X) < 6.1 and abs(Y) < 4.7):
                    continue
                w = (x, y - (1 if Y > 0 else -1), z) if abs(Y) > R - 1 else (x, y, z - (1 if Z > 0 else -1))
                ob.pop(w, None)
                g = plyta(X, Y, Z)[1]
                zy[w] = LAWA[1] if g < .35 else LAWA[2] if g < .7 else LAWA[3]
    # kocia łapka po obu stronach
    for r, w in enumerate(LAPKA):
        for c, zn in enumerate(w):
            if zn == "#":
                x, y = c - 6, 4 - r
                for z in (R - 1, -R):
                    m.pola["Znak"][x, y, z] = LAWA[0] if r in (0, 5) else LAWA[1]
    # żelazne obręcze z nitami
    for s in (1, -1):
        for i in (0, 1):
            x = 7 + i if s > 0 else -8 - i
            for y in range(-8, 8):
                for z in range(-8, 8):
                    if abs(y + .5) > 7 and abs(z + .5) > 7:
                        continue
                    if max(abs(y + .5), abs(z + .5)) < 6:
                        continue
                    nit = i == 0 and max(abs(y + .5), abs(z + .5)) > 7 and (y in (-5, -4, -1, 0, 3, 4) and abs(z + .5) > 7 or z in (-5, -4, -1, 0, 3, 4) and abs(y + .5) > 7) and (y + z) % 1 == 0
                    m.pola["Obuch"][x, y, z] = (MOSIADZ, 1.5) if nit else (ZELAZO, 1.5 if i == 0 else 2.2)
        # czoło: rozgrzane do żółtości, brzeg ciemniejszy
        for i in (0, 1):
            x = 9 + i if s > 0 else -10 - i
            for y in range(-6, 6):
                for z in range(-6, 6):
                    a, b = abs(y + .5), abs(z + .5)
                    if a > 5 and b > 5:
                        continue
                    if i == 0:
                        if max(a, b) > 4:
                            m.pola["Bijak"][x, y, z] = LAWA[4] if (a > 5 or b > 5) else LAWA[3]
                    else:
                        m.pola["Bijak"][x, y, z] = LAWA[3] if max(a, b) > 5 else LAWA[2] if max(a, b) > 3 else LAWA[1] if max(a, b) > 1.6 else LAWA[0]
    # czapka, którą trzonek wychodzi na wierzch
    m.pudlo("Obuch", (ZELAZO, 1.5), -3, 3, 7, 8, -3, 3)
    m.pudlo("Obuch", (MOSIADZ, 1), -2, 2, 8, 10, -2, 2)
    # trzonek: ciemne drewno, owijka ze skóry, żelazne pierścienie i gałka z żarem
    m.pudlo("Trzon", (SKORA, 2), -2, 2, -29, -7, -2, 2)
    for y in range(-29, -7):
        for x in range(-2, 2):
            for z in range(-2, 2):
                m.pola["Trzon"][x, y, z] = (SKORA, 1.5 if (y + x + (z if x in (-2, 1) else -z)) % 4 < 2 else 3) if -24 <= y < -12 else (BAZALT, 2)
    for y0 in (-9, -13, -25):
        m.pudlo("Trzon", (MOSIADZ if y0 == -13 else ZELAZO, 1.5), -3, 3, y0, y0 + 2, -3, 3)
    m.pudlo("Trzon", (ZELAZO, 2), -3, 3, -32, -28, -3, 3)
    m.pudlo("Trzon", (MOSIADZ, 1), -2, 2, -33, -32, -2, 2)
    return m


def kowadlo():
    m = Kon(.15, wierzch=-1.4, spod=1, brzeg=.7)
    m.kosc("Kowadlo", "", (0, 0, 0)); m.kosc("KowZyly", "", (0, 0, 0), neon=True)
    m.pary = {"Kowadlo": ["KowZyly"], "KowZyly": ["Kowadlo"]}
    k = "Kowadlo"
    m.pudlo(k, (BAZALT, 2.5), -7, 7, -4, 2, -6, 6)
    m.pudlo(k, (ZELAZO, 3.5), -4, 4, 2, 4, -3, 3)
    m.pudlo(k, (ZELAZO, 2), -9, 8, 4, 7, -5, 5)  # blat
    for i, (a, b, c) in enumerate(((8, 10, 4), (10, 12, 3), (12, 14, 1))):  # róg
        m.pudlo(k, (ZELAZO, 2), a, b, 4 + i, 7, -c, c)
    for x, y, z in ((-7, 4, -5), (-6, 4, -5), (-6, 5, -5), (3, 5, -5), (4, 5, -5), (4, 4, -5), (0, 4, -5), (0, 5, -5), (1, 6, -5)):  # szczeliny w blacie, z obu stron
        for q in (z, 4):
            m.pola[k].pop((x, y, q), None); m.pola["KowZyly"][x, y, q] = LAWA[2] if y > 4 else LAWA[3]
    for x, y in ((-5, 1), (-4, 0), (-4, 1), (-1, 1), (2, 0), (2, 1), (3, 0), (5, 1)):
        for q in (-6, 5):
            m.pola[k].pop((x, y, q), None); m.pola["KowZyly"][x, y, q] = LAWA[2] if y else LAWA[3]
    return m


def ziemia():
    m = Kon(.4, wierzch=-1.1, spod=.5, brzeg=.4)
    # pęknięcia: łamane promienie z odnogami; [kąt od −Z w prawo, zygzak]
    rnd = random.Random(5)
    lawa = {}

    def linia(x0, z0, kat, dl, szer, ziarno):
        x, z, k = x0, z0, kat
        n = int(dl / .4)
        for i in range(n):
            if i % 4 == 0:
                k = kat + (los(ziarno, i) - .5) * 1.5
            x += math.sin(k); z -= math.cos(k)
            s = szer * (1 - .75 * i / n)
            for a in range(-2, 3):
                for b in range(-2, 3):
                    if math.hypot(a, b) <= s:
                        p = (round(x + a), round(z + b)); r = math.hypot(*p) * .4
                        lawa[p] = max(lawa.get(p, 0), s)
        return x, z, k
    KATY = [0, .78, 1.45, 2.2, 2.95, 3.75, 4.55, 5.42]
    for i, a in enumerate(KATY):
        x, z, k = linia(1.5 * math.sin(a), -1.5 * math.cos(a), a, 3.4, 2.1, i)
        x2, z2, _ = linia(x, z, a + .25 * (los(i, 1) - .5), 2.6 + 1.2 * los(i, 2), 1.6, i + 20)
        linia(x, z, a + (.8 if i % 2 else -.8), 1.8, 1.1, i + 40)
        linia(x2, z2, a + .3 * (los(i, 3) - .5), 2.0 + 1.6 * los(i, 4), 1.2, i + 60)
        if i % 2:
            linia(x2, z2, a - .7, 1.6, 1.0, i + 80)
    for a in range(-4, 4):
        for b in range(-4, 4):
            if math.hypot(a + .5, b + .5) < 3.8:
                lawa[a, b] = 1.5
    GR = (0, 2.7, 5.1, 99)
    for nr in (1, 2, 3):
        k, kl = "Krag%d" % nr, "Krag%dL" % nr
        m.kosc(k, "", (0, 0, 0)); m.kosc(kl, "", (0, 0, 0), neon=True)
    def pas(p):
        r = math.hypot(p[0] + .5, p[1] + .5) * .4
        return next(i for i in (1, 2, 3) if r < GR[i])
    for (x, z), s in lawa.items():
        g = pas((x, z))
        m.pola["Krag%dL" % g][x, 0, z] = LAWA[1] if s > 1.2 else LAWA[2] if s > .6 else LAWA[3]
    # wypchnięte płyty murawy po obu stronach szczelin
    brzeg = {}
    for (x, z) in lawa:
        for a in range(-2, 3):
            for b in range(-2, 3):
                p = (x + a, z + b)
                if p not in lawa:
                    d = max(abs(a), abs(b)); brzeg[p] = min(brzeg.get(p, 9), d)
    for (x, z), d in brzeg.items():
        nr = (x // 4) * 31 + (z // 4) * 17  # płyty 1,6 studa
        h = 1 + (los(nr, 7) > .55) + (los(nr, 7) > .88) if d == 1 else int(los(nr, 7) > .55)
        if h <= 0:
            continue
        g = pas((x, z))
        for y in range(h):
            m.pola["Krag%d" % g][x, y, z] = (BAZALT, 2 + round(2 * los(nr, 9)) / 2)
    # bruzda za piłką
    for v in (1, 2):
        k, kl = "Bruzda%d" % v, "Bruzda%dL" % v
        m.kosc(k, "", (0, 0, 0)); m.kosc(kl, "", (0, 0, 0), neon=True)
        for z in range(-3, 3):
            sr = [0, 1, 1, 0, -1, -1][(z + 3 + 3 * v) % 6] * .5
            sz = 1.6 + .5 * ((z + v) % 2)
            for x in range(-5, 5):
                q = abs(x + .5 - sr)
                if q < sz:
                    m.pola[kl][x, 0, z] = LAWA[1] if q < .8 else LAWA[2]
                else:
                    pl = (x // 2) * 13 + ((z + v) // 3) * 7 + v * 101 + (50 if x > 0 else 0)
                    h = (3 if q < sz + 1.1 else 2 if q < sz + 2.2 else 1) + (1 if los(pl, 5) > .6 else 0) - (1 if los(pl, 6) > .75 else 0)
                    if q > sz + 2.4 and los(pl, 8) > .55:
                        continue
                    for y in range(max(0, h)):
                        m.pola[k][x, y, z] = (BAZALT, 1 + round(2 * los(pl, 9)))
    # krater, z którego wychodzi trzonek: skośne płyty dookoła jeziorka lawy
    m.kosc("Krater", "", (0, 0, 0)); m.kosc("KraterL", "", (0, 0, 0), neon=True)
    for x in range(-9, 9):
        for z in range(-9, 9):
            r = math.hypot(x + .5, z + .5); a = math.atan2(z + .5, x + .5)
            kl_ = int((a / math.pi + 1) * 5.5); rr = 1.2 * (los(kl_, 2) - .5)
            if r < 4.6:
                m.pola["KraterL"][x, 0, z] = LAWA[0] if r < 2.6 else LAWA[1] if r < 3.8 else LAWA[2]
            elif r < 8.2 + rr:
                h = round((4.6 + 2 * los(kl_, 4)) * (1 - (r - 4.6) / 4.6))
                for y in range(max(1, h)):
                    m.pola["Krater"][x, y, z] = (BAZALT, 1 + round(2 * los(kl_, 3)))
    return m


def gora():
    m = Kon(.5, wierzch=-1.3, spod=.5, brzeg=.7)
    for v in (1, 2, 3):
        k, kl = "Slup%d" % v, "Slup%dL" % v
        m.kosc(k, "", (0, 0, 0)); m.kosc(kl, "", (0, 0, 0), neon=True)
        m.pary[k], m.pary[kl] = [kl], [k]
        for x in range(-2, 2):
            for z in range(-2, 2):
                if v != 2 and x in (-2, 1) and z in (-2, 1):
                    continue
                for y in range(-28, 0):
                    q = (y + 28) // (5 + v)  # słup z kilku bębnów, każdy w innym tonie
                    m.pola[k][x, y, z] = (BAZALT, 1 + round(2 * los(q, v)))
                if -1 <= x < 1 and -1 <= z < 1:
                    m.pola[k].pop((x, -1, z), None)
                    m.pola[kl][x, -1, z] = LAWA[0]
        for i, (x, z) in enumerate(((-1, -2), (0, 1), (1, 0))[:v]):  # lawa ścieka po ściankach
            for y in range(-1, -5 - int(12 * los(i, v)), -1):
                m.pola[k].pop((x, y, z), None); m.pola[kl][x, y, z] = LAWA[1] if y > -4 else LAWA[2] if y > -9 else LAWA[3]
    return m


def zapisz(m, nazwa, **o):
    n = m.model(nazwa, plik=os.path.join(CEL, "Dane%s.luau" % nazwa), **o)
    print(nazwa, "trójkątów", n, "|", ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci), "| znaków", os.path.getsize(os.path.join(CEL, "Dane%s.luau" % nazwa)))


def main():
    zapisz(mlot(), "Obucha", gladkie=("Zyly", "Znak", "Bijak"))
    zapisz(kowadlo(), "Kowadla", gladkie=("KowZyly",))
    z = ziemia()
    zapisz(z, "Ziemi", gladkie=tuple(k for k, _, _ in z.kosci if k.endswith("L")))
    g = gora()
    zapisz(g, "Gory", gladkie=tuple(k for k, _, _ in g.kosci if k.endswith("L")))


if __name__ == "__main__":
    main()
