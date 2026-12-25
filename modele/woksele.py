# -*- coding: utf-8 -*-
"""Modele z małych kostek (styl MIX): zwierzaki, buty, bramki, notatniki, kapsuła i większe rzeczy w skillach. Bez Blendera, sam Python.

Układ jak w Roblox: X w prawo, Y w górę, przód −Z. Miejsca podaje się w kostkach (liczby całkowite), staw kości w studach.
    from woksele import *
    m = Woksele(krok=0.15)                              # bok kostki w studach
    m.kosc("Tulow", "", (0, 0.6, 0.1))                  # nazwa, rodzic, staw (jak w dotychczasowych Dane/*.luau, te same nazwy kości)
    m.pudlo("Tulow", CZERW, -4, 4, 2, 8, -3, 5)         # kostki od a do b − 1; barwa: rampa (sześć tonów od światła do cienia), (rampa, ton) albo "RRGGBB"
    m.bryla("Glowa", lambda x, y, z: …, -5, 5, 8, 16, -6, 3)   # środek kostki → barwa albo None
    m.elipsa("Glowa", LISC, (0, 12, -1), (5, 4.5, 4.5))
    m.usun("Glowa", -1, 1, 15, 16, -6, 3)
    m.obraz("Glowa", "przod", -4, 14, ["..aa..aa", …], {"a": GRAFIT})   # malowanie na widocznej ściance: lewy górny róg (patrząc na nią) i wiersze
    m.lustro("NogaL1", "NogaP1")                        # kopia kości w lustrze (X)
    m.zwierzak("lis")                                   # wysokość i promień liczą się same → zrodla/wspolne/Zwierzaki/Dane/lis.luau (format dla Siatka.luau)
    m.model("Buty/but01", dodatki='przesun = { 0, -0.288, 0 },')       # → zrodla/wspolne/Modele/Buty/but01.luau (format dla Modele)
Cieniowanie robi się samo: wierzch o ton jaśniejszy, spód o ton ciemniejszy, brzeg pod wierzchem jaśniejszy, brzeg przy spodzie ciemniejszy.
Spoiny cegiełek i drobne piksele dokłada w grze jeden mały obrazek, który się powtarza (narzedzia/mix/cegielki.py, wspolne/Cegielki.luau).
Obejrzyj: python -B narzedzia/podglad/podglad_modeli.py <plik.jpg> zwierzak:lis but:but01 bramka:bramka01 …
"""
import math, os, sys

C11 = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(C11, "narzedzia", "mix"))
from rysuj import (ATRAMENT, BIEL, BLEKIT, CZERW, DREWNO, FIOLET, GRAFIT, IGLA, KAMIEN, KREM, LISC, MORSKI, PIASEK, POMAR, ROZ, SAD, TRAWA, ZIEL, ZLOTO, rampa)  # noqa: E402,F401

SCIANY = {"przod": (0, 0, -1), "tyl": (0, 0, 1), "prawo": (1, 0, 0), "lewo": (-1, 0, 0), "gora": (0, 1, 0), "dol": (0, -1, 0)}
KIER = list(SCIANY.values())


def _hex(k):
    return "%02X%02X%02X" % tuple(int(max(0, min(255, round(q)))) for q in k)


def _rgb(s):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def ton(barwa, d=0):
    """barwa → "RRGGBB" o d tonów ciemniej (ujemne: jaśniej)"""
    if isinstance(barwa, str):
        r, cel = _rgb(barwa), ((255, 250, 240) if d < 0 else (60, 34, 110))
        q = min(0.75, 0.13 * abs(d))
        return _hex(tuple(a + (b - a) * q for a, b in zip(r, cel)))
    if isinstance(barwa, tuple) and len(barwa) == 2 and isinstance(barwa[1], (int, float)) and not isinstance(barwa[0], (int, float)):
        r, t = barwa
    else:
        r, t = barwa, 2
    x = max(0, min(len(r) - 1, t + d))
    i = int(math.floor(x))
    if x == i:
        return _hex(r[i])
    return _hex(tuple(a + (b - a) * (x - i) for a, b in zip(r[i], r[min(i + 1, len(r) - 1)])))


class Woksele:
    def __init__(self, krok=0.15, wierzch=-1, spod=1, brzeg=0.5):
        self.krok, self.c_wierzch, self.c_spod, self.c_brzeg = krok, wierzch, spod, brzeg
        self.kosci, self.pola, self.sciany, self.neon, self.stale, self.gladkie = [], {}, {}, set(), set(), set()  # gladkie: barwy "RRGGBB" bez spoin (tylko model())

    # ------------------------------------------------------------ budowanie
    def kosc(self, n, rodzic="", staw=(0, 0, 0), neon=False, stale=False):
        """neon: świeci; stale: nie bierze barw wariantu (oczy)"""
        self.kosci.append((n, rodzic, tuple(staw)))
        self.pola[n], self.sciany[n] = {}, {}
        if neon:
            self.neon.add(n)
        if stale:
            self.stale.add(n)
        return self

    def pudlo(self, k, barwa, x0, x1, y0, y1, z0, z1):
        for x in range(x0, x1):
            for y in range(y0, y1):
                for z in range(z0, z1):
                    self.pola[k][x, y, z] = barwa
        return self

    def bryla(self, k, f, x0, x1, y0, y1, z0, z1):
        for x in range(x0, x1):
            for y in range(y0, y1):
                for z in range(z0, z1):
                    b = f(x + .5, y + .5, z + .5)
                    if b is not None:
                        self.pola[k][x, y, z] = b
        return self

    def elipsa(self, k, barwa, s, r, wykladnik=2.0):
        """środek i promienie w kostkach; wykładnik 2 kula, 4 zaokrąglona kostka"""
        lo, hi = [math.floor(a - b) for a, b in zip(s, r)], [math.ceil(a + b) for a, b in zip(s, r)]
        return self.bryla(k, lambda *p: barwa if sum(abs((a - b) / c) ** wykladnik for a, b, c in zip(p, s, r)) <= 1 else None, lo[0], hi[0], lo[1], hi[1], lo[2], hi[2])

    def usun(self, k, x0, x1, y0, y1, z0, z1):
        for p in [p for p in self.pola[k] if x0 <= p[0] < x1 and y0 <= p[1] < y1 and z0 <= p[2] < z1]:
            del self.pola[k][p]
        return self

    def maluj(self, k, barwa, gdzie):
        """gdzie: funkcja(x, y, z środka kostki) → prawda; barwa: jedna albo funkcja(x, y, z)"""
        for p in self.pola[k]:
            s = tuple(q + .5 for q in p)
            if gdzie(*s):
                self.pola[k][p] = barwa(*s) if callable(barwa) else barwa
        return self

    def obraz(self, k, sciana, u, v, wiersze, klucz):
        """Maluje tylko widoczne ścianki od podanej strony. u: lewa kolumna patrzącego, v: górny wiersz (kostka o tym y, a dla góry i dołu: z).
        przod: u rośnie w lewo świata (patrzący widzi +X po lewej ręce modelu), więc u podaje się jako liczbę kolumn od osi: −4 to cztery w lewo patrzącego."""
        d = SCIANY[sciana]
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn in ". ":
                    continue
                a, b = u + c, v - r
                if sciana == "przod":
                    linia = [p for p in self.pola[k] if p[0] == -a - 1 and p[1] == b]
                elif sciana == "tyl":
                    linia = [p for p in self.pola[k] if p[0] == a and p[1] == b]
                elif sciana == "prawo":
                    linia = [p for p in self.pola[k] if p[2] == -a - 1 and p[1] == b]
                elif sciana == "lewo":
                    linia = [p for p in self.pola[k] if p[2] == a and p[1] == b]
                else:
                    linia = [p for p in self.pola[k] if p[0] == a and p[2] == (-b - 1 if sciana == "gora" else b)]
                if linia:
                    p = max(linia, key=lambda p: sum(q * e for q, e in zip(p, d)))
                    self.sciany[k][p, d] = klucz[zn]
        return self

    def lustro(self, z, do):
        """kopiuje kształt kości z w lustrze X do (już założonej) kości do"""
        for (x, y, q), b in self.pola[z].items():
            self.pola[do][-x - 1, y, q] = b
        for ((x, y, q), d), b in self.sciany[z].items():
            self.sciany[do][(-x - 1, y, q), (-d[0], d[1], d[2])] = b
        return self

    # ------------------------------------------------------------ siatka: sąsiednie ścianki jednej barwy łączą się w prostokąty
    def czworokaty(self, k):
        """→ lista (rogi [4 × (x, y, z) w kostkach, przeciwnie do zegara patrząc z zewnątrz], normalna, "RRGGBB")"""
        pola, malow, out = self.pola[k], self.sciany[k], []
        for d in KIER:
            os_ = next(i for i in range(3) if d[i])
            a, b = [(1, 2), (2, 0), (0, 1)][os_]  # osie w płaszczyźnie; a × b = oś
            warstwy = {}
            for p, barwa in pola.items():
                q = (p[0] + d[0], p[1] + d[1], p[2] + d[2])
                if q in pola:
                    continue
                if (p, d) in malow:
                    kol = ton(malow[p, d], self.c_wierzch if d[1] > 0 else self.c_spod if d[1] < 0 else 0)
                elif k in self.neon:
                    kol = ton(barwa, 0)
                elif d[1] > 0:
                    kol = ton(barwa, self.c_wierzch)
                elif d[1] < 0:
                    kol = ton(barwa, self.c_spod)
                else:
                    e = 0
                    if self.c_brzeg:
                        if (p[0], p[1] + 1, p[2]) not in pola:
                            e = -self.c_brzeg
                        elif (p[0], p[1] - 1, p[2]) not in pola:
                            e = self.c_brzeg
                    kol = ton(barwa, e)
                warstwy.setdefault(p[os_], {})[p[a], p[b]] = kol
            for w, pl in warstwy.items():
                reszta = set(pl)
                for s in sorted(pl, key=lambda q: (q[1], q[0])):
                    if s not in reszta:
                        continue
                    kol, x1 = pl[s], s[0] + 1
                    while (x1, s[1]) in reszta and pl[x1, s[1]] == kol:
                        x1 += 1
                    y1 = s[1] + 1
                    while all((x, y1) in reszta and pl[x, y1] == kol for x in range(s[0], x1)):
                        y1 += 1
                    for x in range(s[0], x1):
                        for y in range(s[1], y1):
                            reszta.discard((x, y))
                    g = w + (1 if d[os_] > 0 else 0)
                    rogi = []
                    for u, v in ((s[0], s[1]), (x1, s[1]), (x1, y1), (s[0], y1)):
                        r = [0, 0, 0]
                        r[os_], r[a], r[b] = g, u, v
                        rogi.append(tuple(r))
                    out.append((rogi if d[os_] > 0 else rogi[::-1], d, kol))
        return out

    def skaluj(self, k):
        """cały model k razy większy, razem ze stawami"""
        self.krok *= k
        self.kosci = [(n, r, tuple(q * k for q in s)) for n, r, s in self.kosci]
        return self

    def trojkaty(self):
        return sum(2 * len(self.czworokaty(k)) for k, _, _ in self.kosci)

    def rozmiar(self):
        """→ (najniżej, najwyżej, promień do najdalszego rogu) w studach; liczy też naklejki i klocki spoza siatki"""
        p = [q for k, _, _ in self.kosci for r, _, _ in self.czworokaty(k) for q in r]
        return min(q[1] for q in p) * self.krok, max(q[1] for q in p) * self.krok, max(math.hypot(q[0], q[2]) for q in p) * self.krok

    # ------------------------------------------------------------ zapis
    def zwierzak(self, id_, wys=None, r=None, zakres=2.5, plik=None):
        lo, hi, pr = self.rozmiar()
        wys, r = wys or hi, r or round(pr * .8, 3)
        zn = _znak
        siatki = []
        for k, _, staw in self.kosci:
            v, t, nr = [], [], 0
            for rogi, d, kol in self.czworokaty(k):
                for q in rogi:
                    p = [q[i] * self.krok - staw[i] for i in range(3)]
                    assert max(map(abs, p)) <= zakres, "%s/%s: punkt poza zakresem %.2f" % (id_, k, zakres)
                    for x in p:
                        c = int(round((x + zakres) / (2 * zakres) * 8099))
                        v.append(zn(c // 90) + zn(c % 90))
                    v.append("".join(zn(int(round((x + 1) * 44.5))) for x in d))
                    v.append("".join(zn(int(round(x / 255 * 89))) for x in _rgb(kol)))
                for a, b, c in ((0, 1, 2), (0, 2, 3)):
                    t.append("".join(zn((nr + i) // 90) + zn((nr + i) % 90) for i in (a, b, c)))
                nr += 4
            if nr:
                siatki.append("\t\t{ kosc = \"%s\", %sv = [[%s]], t = [[%s]] }," % (k, "stale = true, " if k in self.stale else "", "".join(v), "".join(t)))
        tr = self.trojkaty()
        w = ["-- Wygenerowane przez modele/ (kostki, woksele.py). Trójkątów: %d. Nie poprawiaj ręcznie." % tr,
             "-- v: 12 znaków na wierzchołek (położenie od stawu 3×2, normalna 3, barwa 3), t: 6 znaków na trójkąt. Czyta to Siatka.luau. krok: bok kostki, z niego liczą się spoiny cegiełek.",
             "return {", "\tid = \"%s\", wys = %.3f, r = %.3f, zakres = %.4g, trojkaty = %d, krok = %.4g," % (id_, wys, r, zakres, tr, self.krok), "\tkosci = {"]
        w += ["\t\t{ \"%s\", \"%s\", %.4f, %.4f, %.4f }," % ((k, ro) + s) for k, ro, s in self.kosci]
        w += ["\t},", "\tsiatki = {"] + siatki + ["\t},", "}", ""]
        plik = plik or os.path.join(C11, "zrodla", "wspolne", "Zwierzaki", "Dane", id_ + ".luau")
        open(plik, "w", encoding="utf-8", newline="\n").write("\n".join(w))
        return tr

    def model(self, nazwa, dodatki="", plik=None, gladkie=(), spoina=1):
        """gladkie: kości bez spoin (para, piana, ogień), self.gladkie: barwy bez spoin (kartki); spoina: ile razy większa cegiełka niż zwykle (4 × 2 kostki)"""
        barwy, siatki = [], []
        for k, _, staw in self.kosci:
            v, t, nr, ma = [], [], 0, {}
            for rogi, d, kol in self.czworokaty(k):
                if kol not in barwy:
                    barwy.append(kol)
                i = []
                for q in rogi:  # każda ścianka ma własne rogi, więc kanty są ostre
                    v += [int(round((q[j] * self.krok - staw[j]) * 1000)) for j in range(3)]
                    nr += 1
                    i.append(nr)
                c = barwy.index(kol) + 1
                t += [i[0], i[1], i[2], c, i[0], i[2], i[3], c]
            if nr:
                n = "" if len(self.kosci) == 1 and not k else "kosc = \"%s\", " % k
                siatki.append("\t\t{ %sneon = %s, %sv = { %s }, t = { %s } }," % (n, "true" if k in self.neon else "false", "gladka = true, " if k in gladkie else "", ",".join(map(str, v)), ",".join(map(str, t))))
        w = ["-- Wygenerowane przez modele/ (kostki, woksele.py). Trójkątów: %d. Nie poprawiaj ręcznie." % self.trojkaty(), "return {",
             "\tkrok = %.4g, -- %s" % (self.krok * spoina, "bok kostki: z niego liczą się spoiny cegiełek" if spoina == 1 else "z niego liczą się spoiny cegiełek: %g razy większe niż zwykle (kostka ma %.4g)" % (spoina, self.krok)), "\tbarwy = { %s }," % ", ".join("\"%s\"" % b for b in barwy)]
        gl = [str(i + 1) for i, b in enumerate(barwy) if b in self.gladkie]
        if gl:
            w.append("\tgladkie = { %s }," % ", ".join(gl))
        if dodatki:
            w.append("\t" + dodatki)
        if len(self.kosci) > 1 or self.kosci[0][1] or any(self.kosci[0][2]):
            w += ["\tkosci = {"] + ["\t\t{ \"%s\", \"%s\", %.4f, %.4f, %.4f }," % ((k, ro) + s) for k, ro, s in self.kosci] + ["\t},"]
        w += ["\tsiatki = {"] + siatki + ["\t},", "}", ""]
        plik = plik or os.path.join(C11, "zrodla", "wspolne", "Modele", *(nazwa + ".luau").split("/"))
        open(plik, "w", encoding="utf-8", newline="\n").write("\n".join(w))
        return self.trojkaty()


def _znak(x):
    """znak o numerze 0–89 w zapisie Siatka.luau: kod 35 + x, tylko ] (93) zastępuje } (125), żeby zapis nie urwał się na ]]"""
    c = 35 + x
    return chr(125 if c == 93 else c)
