# -*- coding: utf-8 -*-
"""Zwierzaki z małych kostek (styl MIX), wzór: arkusz mix5_zwierzaki. Każdy ma te same kości co dotąd, więc chodzi i skacze tym samym kodem.

python -B modele/kostki_zwierzaki.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: python -B narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:lis zwierzak:lis:gold …
Układ: kostka 0,14 studa, przód −Z, zwierzak stoi na y = 0, ok. 16 kostek wysokości. Twarz robi buzia(): oczy 2 × 3 kostki z błyskiem, policzki, pyszczek; ta sama w całej dwunastce.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

OKO, BLYSK, LINIA = "2A1A30", "FFFFFF", "4A2630"
# w świetle dnia ścianka patrząca do kamery ma ok. 0,65 jasności, więc barwy są jaśniejsze niż na arkuszu
RUDY = rampa("ffc474 ffa64c ff8626 ea6618 c4481c 8c3420")
KASZTAN = rampa("cc8e60 ba764a a4603a 86492a 66351f 4a2820")
MLEKO = rampa("fffdf6 fff8ec fff2e2 f0dac8 d0b6a6 a48c86")
SZALIK = rampa("9ce45c 78d040 50b428 3a9626 287426 1e562a")


class Kostki(Woksele):
    """Woksele z dodatkami dla zwierzaków: boki o ułamek tonu ciemniejsze (widać kant głowy z każdej strony), naklejki drobniejsze niż kostka (pyszczek)
    i przesunięcie kości o ułamek kostki, żeby łapa i tułów nie miały dwóch ścianek w tym samym miejscu."""
    BOK = 0.45

    def __init__(self, krok=0.14, **k):
        super().__init__(krok, **k)
        self.odsun, self.nakl = {}, {}

    def przesun(self, k, dx=0, dy=0, dz=0):
        self.odsun[k] = (dx, dy, dz)
        return self

    def naklejka(self, k, sciana, a, v, z, wiersze, klucz, px=0.5):
        """obrazek z kwadratów px (w kostkach) tuż nad ścianką; a: lewy brzeg patrzącego, v: górny brzeg, z: położenie ścianki (w kostkach); sciana: przod, lewo albo prawo"""
        s = -1 if sciana in ("przod", "lewo") else 1
        for r, w in enumerate(wiersze):
            c = 0
            while c < len(w):
                n = 1
                while c + n < len(w) and w[c + n] == w[c]:
                    n += 1
                if w[c] not in ". ":
                    a0, a1, y1 = a + c * px, a + (c + n) * px, v - r * px
                    q = [(a0, y1 - px), (a1, y1 - px), (a1, y1), (a0, y1)]
                    if sciana == "przod":
                        rogi = [(-x, y, z - .08) for x, y in q]
                    elif sciana == "lewo":
                        rogi = [(z - .08, y, x) for x, y in q]
                    else:
                        rogi = [(z + .08, y, -x) for x, y in q]
                    self.nakl.setdefault(k, []).append((rogi, (0, 0, -1) if sciana == "przod" else (s, 0, 0), ton(klucz[w[c]])))
                c += n
        return self

    def klocek(self, k, barwa, x0, x1, y0, y1, z0, z1):
        """pudełko o dowolnych wymiarach (ułamki kostki), gdy pełna kostka jest za gruba"""
        a, b = (x0, y0, z0), (x1, y1, z1)
        for d in KIER:
            i = next(q for q in range(3) if d[q])
            u, v = [(1, 2), (2, 0), (0, 1)][i]
            rogi = []
            for p, q in ((a[u], a[v]), (b[u], a[v]), (b[u], b[v]), (a[u], b[v])):
                r = [0, 0, 0]
                r[i], r[u], r[v] = (b if d[i] > 0 else a)[i], p, q
                rogi.append(tuple(r))
            self.nakl.setdefault(k, []).append((rogi if d[i] > 0 else rogi[::-1], d, ton(barwa, self.c_wierzch if d[1] > 0 else self.c_spod if d[1] < 0 else self.BOK if d[0] else 0)))
        return self

    def czworokaty(self, k):
        w = super().czworokaty(k)
        if k not in self.stale and k not in self.neon:
            w = [(r, d, ton(b, self.BOK) if d[0] else b) for r, d, b in w]
        w += self.nakl.get(k, [])
        o = self.odsun.get(k)
        return [([tuple(q + e for q, e in zip(p, o)) for p in r], d, b) for r, d, b in w] if o else w


PYSZCZEK = ("..nnnn..", "..nnnn..", "...kk...", "k..kk..k", "kkk..kkk")


def buzia(m, y, z, powieka, nos=LINIA, usta=PYSZCZEK, x=2, px=0.4, polik="FFA2BA", dol=0.0):
    """Twarz jak na arkuszu: ruchome oczy (kość Oczy, mrugają), policzki, nos i pyszczek. y: górny wiersz oczu, z: pierwsza warstwa głowy z przodu,
    powieka: barwa w oczodole przy mrugnięciu, x: ile kostek od osi zaczyna się oko, dol: o ile kostek niżej pyszczek."""
    m.kosc("Oczy", "Glowa", (0, (y - .5) * m.krok, (z + .5) * m.krok), stale=True)  # błysk ma dookoła ciemne oko, bo na białej twarzy w samym rogu wygląda jak dziura
    for s in (-1, 1):
        a, u = (x, x + 2) if s > 0 else (-x - 2, -x), (-x - 2 if s > 0 else x)
        m.usun("Glowa", a[0], a[1], y - 2, y + 1, z, z + 1)
        m.pudlo("Oczy", OKO, a[0], a[1], y - 2, y + 1, z, z + 1)
        m.naklejka("Oczy", "przod", u + .3, y + .7, z, ["b"], {"b": BLYSK}, .85)
        m.obraz("Glowa", "przod", u, y, ["kk"] * 3, {"k": powieka})
        if polik:
            m.obraz("Glowa", "przod", u - (1 if u < 0 else -1), y - 3, ["pp"], {"p": polik})
    if usta:
        n = max(map(len, usta))
        m.naklejka("Glowa", "przod", -n * px / 2, y - 1.1 - dol, z, usta, {"n": nos, "k": LINIA}, px)


def lis():
    m = Kostki()
    m.kosc("Tulow", "", (0, .60, .15)).kosc("Glowa", "Tulow", (0, .90, -.05))
    for s, n in ((-1, "L"), (1, "P")):
        m.kosc("Ucho" + n, "Glowa", (s * .42, 1.82, -.28))
    for s, n in ((-1, "L"), (1, "P")):
        m.kosc("Noga%s1" % n, "Tulow", (s * .28, .38, -.42)); m.kosc("Noga%s2" % n, "Tulow", (s * .3, .38, .45))
    m.kosc("Ogon", "Tulow", (0, .56, .6))
    # tułów z jasną piersią i szalikiem
    m.pudlo("Tulow", RUDY, -3, 3, 2, 7, -4, 4)
    m.maluj("Tulow", MLEKO, lambda x, y, z: z < -3 and -1 < x < 1 and y < 5)
    m.pudlo("Tulow", SZALIK, -4, 4, 4, 6, -5, 2).pudlo("Tulow", (SZALIK, 1.6), -3, -1, 3, 5, -6, -5)
    # głowa: jasne policzki szersze od reszty, jasny grzbiet nosa
    m.pudlo("Glowa", RUDY, -5, 5, 7, 14, -6, 2).pudlo("Glowa", RUDY, -1, 1, 14, 15, -4, -1)
    m.pudlo("Glowa", MLEKO, -4, 4, 6, 7, -6, 1).pudlo("Glowa", MLEKO, -6, 6, 7, 9, -6, -4).pudlo("Glowa", MLEKO, -5, 5, 7, 9, -4, -2)
    m.obraz("Glowa", "przod", -5, 9, ["m..mmmm..m"], {"m": MLEKO}); m.obraz("Glowa", "przod", -1, 10, ["mm"], {"m": MLEKO})
    buzia(m, 11, -6, (RUDY, 4))
    # uszy: brązowe schodki z jasnym środkiem
    m.pudlo("UchoL", KASZTAN, -5, -3, 13, 18, -3, -1).pudlo("UchoL", KASZTAN, -3, -2, 13, 17, -3, -1).pudlo("UchoL", KASZTAN, -2, -1, 13, 16, -3, -1)
    m.obraz("UchoL", "przod", 1, 16, ["..m.", ".mm.", "mmm."], {"m": MLEKO})
    # łapy z brązowymi skarpetkami; przednie wystają przed tułów
    m.pudlo("NogaL1", RUDY, -3, -1, 1, 4, -5, -2).pudlo("NogaL1", KASZTAN, -3, -1, 0, 1, -5, -2)
    m.pudlo("NogaL2", RUDY, -4, -1, 2, 5, 0, 4).pudlo("NogaL2", KASZTAN, -4, -1, 0, 2, 0, 4)
    m.przesun("NogaL1", -.12).przesun("NogaP1", .12)
    for n in ("UchoL", "NogaL1", "NogaL2"):
        m.lustro(n, n.replace("aL", "aP").replace("oL", "oP"))
    # ogon: gruby, do góry, z jasnym końcem; zawinięty na bok, żeby było go widać zza tułowia
    m.pudlo("Ogon", RUDY, -2, 1, 3, 5, 4, 6).pudlo("Ogon", RUDY, -5, -1, 3, 8, 5, 9).pudlo("Ogon", MLEKO, -6, -2, 8, 11, 6, 10).pudlo("Ogon", MLEKO, -5, -3, 11, 12, 7, 9)
    return m.zwierzak("lis")


WSZYSTKIE = {"lis": lis}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
