# -*- coding: utf-8 -*-
"""Neon Ronin z kostek: hologram samuraja-kota (hełm z rogami i nakarczkiem, pysk, naramienniki, pancerz z łusek, wyciągnięta łapa), jego wielki miecz i mała katana bramkarza.
python -B modele/skille/ronin.py  → zrodla/pojedynek/Obrony/ronin/DaneHologramu.luau i DaneMieczy.luau (składa je Obrona.luau, katanę Bramkarz.luau)
Hologram stoi w układzie bramki: zero to środek jej linii, +Z ku strzelcowi, więc samuraj wyrasta za bramką i trzyma miecz nad nią.
Ciało jest zwykłe (niebieskie, w jaśniejszą kratkę), świecą tylko kontury, oczy i miecz. Kości „…N” to świecące kontury kości o tej samej nazwie."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "ronin")
K = 0.28
CIALO = rampa("8fe6ff 56bdf8 3a8cec 2c62d2 2542a8 1d2a78")
TWARZ = rampa("a6f0ff 6cd2fc 48a6f4 3678de 2a50b4 212f86")
FIOL = rampa("d69cff a86cf4 8048da 5e32b4 44248c 301a68")
CYJ, CYJ_J, ROZ, ROZ_J, BIEL_N, MAG = "3CE8FF", "A8F8FF", "FF4AB4", "FF9ADC", "F4FFFF", "D42C98"
CZERN, NAVY, NAVY_J, ZLOTY = "140C34", "2A2356", "4A3E86", "FFB83C"


class Holo(Woksele):
    """kostki z jaśniejszą kratką; ścianki zasłonięte inną kością tej samej grupy (one nigdy się nie rozchodzą) nie powstają"""
    def __init__(self, krok, grupy=(), kratka=4, tyl=True):
        super().__init__(krok, wierzch=0, spod=0, brzeg=0)
        self.grupy, self.kratka, self.tyl, self.rampy = grupy, kratka, tyl, {}  # tyl=False: bez ścianek od −Z, bo hologramu nikt nie ogląda od tyłu

    def pl(self, k, r, t, x0, x1, y0, y1, z0, z1):
        for x in range(x0, x1):
            for y in range(y0, y1):
                for z in range(z0, z1):
                    self.pola[k][x, y, z] = "000000"
                    self.rampy[k, (x, y, z)] = (r, t)
        return self

    def linia(self, k, barwa, x0, x1, y0, y1, z0, z1, z_kosci=()):
        """świecące kostki; `z_kosci`: wyjmuje je z tych kości"""
        self.pudlo(k, barwa, x0, x1, y0, y1, z0, z1)
        for q in z_kosci:
            self.usun(q, x0, x1, y0, y1, z0, z1)
        return self

    def skora(self):
        g = self.kratka
        for k in self.pola:
            for p in self.pola[k]:
                if (k, p) not in self.rampy:
                    continue
                r, t = self.rampy[k, p]
                for d in KIER:
                    if (p[0] + d[0], p[1] + d[1], p[2] + d[2]) in self.pola[k] or (p, d) in self.sciany[k]:
                        continue
                    w = [p[i] for i in range(3) if not d[i]]
                    x = t + (-1.2 if d[1] > 0 else 1.6 if d[1] < 0 else 1.8 if d[2] < 0 else .8 if d[0] else 0)
                    if g and d[2] >= 0 and any(q % g == 0 for q in w):
                        x -= 1
                    self.sciany[k][p, d] = (r, max(0, min(5, round(x * 2) / 2)))

    def czworokaty(self, k):
        razem = next((g for g in self.grupy if k in g), ())
        obce = set().union(*(self.pola[q] for q in razem if q != k)) if razem else set()
        wlasne = self.pola[k]

        class Pole(dict):
            def __contains__(s, p):
                return dict.__contains__(s, p) or p in obce
        self.pola[k] = Pole(wlasne)
        w = super().czworokaty(k)
        self.pola[k] = wlasne
        return [c for c in w if self.tyl or c[1] != (0, 0, -1)]


def s_(s, x0, x1):  # strona: lewa (−1) to odbicie prawej
    return (x0, x1) if s > 0 else (-x1, -x0)


# ================================================================ hologram
H, Z = 30, -7  # podbródek i przód pyska (kostki)
m = Holo(K, grupy=({"Glowa", "GlowaN", "Oczy"}, {"Tors", "TorsN"}, {"Reka", "RekaN"}), kratka=6, tyl=False)
m.kosc("Tors", "", (0, 18 * K, -20 * K))
m.kosc("TorsN", "Tors", (0, 18 * K, -20 * K), neon=True)
m.kosc("Pas1", "Tors", (0, 8 * K, -20 * K))
m.kosc("Pas2", "Tors", (0, 4 * K, -20 * K))
m.kosc("Pas3", "Tors", (0, 1 * K, -20 * K), neon=True)
m.kosc("Glowa", "Tors", (0, H * K, -17 * K))
m.kosc("GlowaN", "Glowa", (0, H * K, -17 * K), neon=True)
m.kosc("Oczy", "Glowa", (0, (H + 9) * K, Z * K), neon=True)
m.kosc("OczyZ", "Glowa", (0, (H + 9) * K, Z * K), neon=True)
m.kosc("Reka", "Tors", (-28 * K, 22 * K, -15 * K))
m.kosc("RekaN", "Reka", (-28 * K, 22 * K, -15 * K), neon=True)

# --- głowa: pysk
G, N = "Glowa", "GlowaN"
m.pl(G, TWARZ, 2.6, -12, 12, H + 1, H + 14, Z - 14, Z)
m.pl(G, TWARZ, 3.0, -10, 10, H, H + 1, Z - 13, Z - 1)
for s in (1, -1):
    m.usun(G, *s_(s, 11, 12), H + 1, H + 3, Z - 14, Z)
    m.pl(G, TWARZ, 2.2, *s_(s, 11, 14), H + 3, H + 8, Z - 12, Z - 2)  # policzki
m.pl(G, TWARZ, 1.4, -5, 5, H + 1, H + 6, Z, Z + 3)  # mordka
m.pl(G, TWARZ, 1.8, -4, 4, H, H + 1, Z, Z + 2)
m.linia(N, ROZ, -2, 2, H + 5, H + 6, Z + 1, Z + 4, (G,))  # nos
m.linia(N, ROZ_J, -1, 1, H + 4, H + 5, Z + 2, Z + 4, (G,))
for x, y in ((0, 3), (0, 2), (1, 2), (2, 1), (3, 1), (4, 2)):  # pyszczek „w”
    for q in (x, -x - 1):
        m.sciany[G][(q, H + y, Z + 2), (0, 0, 1)] = (TWARZ, 5)
for s in (1, -1):
    for y, a, b in ((6, 13, 20), (4, 13, 19), (2, 13, 18)):  # wąsy
        m.linia(N, CYJ_J, *s_(s, a, b), H + y, H + y + 1, Z, Z + 1)
    # oko: nisko przy nosie, wysoko na zewnątrz; dookoła ciemna oprawa, więc białe jest czytelne z daleka
    for y, a, b in ((7, 3, 6), (8, 3, 9), (9, 4, 10), (10, 7, 11)):
        x0, x1 = s_(s, a, b)
        for x in range(x0, x1):
            w = x if s > 0 else -x - 1
            m.pudlo("Oczy", CYJ_J if w in (a, b - 1) and y in (7, 10) or y == 10 else BIEL_N, x, x + 1, H + y, H + y + 1, Z - 1, Z + 1)
    for x, y in ((3, 9), (4, 8), (5, 7), (6, 7), (7, 7), (8, 8), (9, 9)):  # zamknięte, spokojne (ukłon)
        m.pudlo("OczyZ", CYJ_J, *s_(s, x, x + 1), H + y, H + y + 1, Z, Z + 1)
    for y, a, b in ((6, 2, 8), (7, 2, 10), (8, 2, 11), (9, 2, 12), (10, 3, 12), (11, 5, 12), (12, 8, 12)):
        for x in range(a, b):
            m.sciany[G][(x if s > 0 else -x - 1, H + y, Z - 1), (0, 0, 1)] = (TWARZ, 5)
            m.sciany[G][(x if s > 0 else -x - 1, H + y, Z - 2), (0, 0, 1)] = (TWARZ, 5)
# --- hełm: daszek, dzwon ze schodków, żebra, rogi, uszy, nakarczek
m.pl(G, FIOL, 2.4, -15, 15, H + 14, H + 15, Z - 15, Z + 2)
m.pl(G, FIOL, 1.8, -12, 12, H + 14, H + 15, Z + 2, Z + 4)
m.linia(N, ROZ, -15, -12, H + 14, H + 15, Z + 2, Z + 3)
m.linia(N, ROZ, 12, 15, H + 14, H + 15, Z + 2, Z + 3)
m.linia(N, ROZ, -12, 12, H + 14, H + 15, Z + 4, Z + 5)
DZWON = ((14, 12), (14, 12), (14, 12), (13, 11), (13, 11), (12, 10), (11, 9), (9, 8), (7, 6), (4, 4))  # (pół szerokości, pół głębokości) od dołu
for i, (a, c) in enumerate(DZWON):
    m.pl(G, CIALO, 2.4 - .1 * i, -a, a, H + 15 + i, H + 16 + i, Z - 8 - c, Z - 9 + c)
    for x in (-9, -1, 0, 8):  # żebra
        if abs(x + .5) < a:
            m.linia(N, CYJ, x, x + 1, H + 15 + i, H + 16 + i, Z - 10 + c, Z - 9 + c, (G,))
    if i in (0, 5):  # obręcze
        m.linia(N, CYJ if i else ROZ, -a, a, H + 15 + i, H + 16 + i, Z - 10 + c, Z - 9 + c, (G,))
for s in (1, -1):
    # rogi: złoty półksiężyc nad czołem
    for i, (a, b) in enumerate(((0, 4), (0, 6), (2, 7), (4, 9), (5, 10), (6, 10), (7, 11), (8, 11), (8, 12), (9, 12), (9, 12), (10, 13), (10, 13), (11, 13), (11, 13), (12, 13))):
        m.linia(N, ZLOTY, *s_(s, a, b), H + 16 + i, H + 17 + i, Z + 4, Z + 6)
        m.linia(N, "FFE79A", *s_(s, a, a + 1 + (i < 2)), H + 16 + i, H + 17 + i, Z + 4, Z + 6)
    # uszy przebijają hełm
    for i, (a, b) in enumerate(((11, 18), (11, 18), (12, 18), (13, 18), (14, 18), (14, 17), (15, 17), (16, 17))):
        m.pl(G, TWARZ, 1.6, *s_(s, a, b), H + 18 + i, H + 19 + i, Z - 10, Z - 6)
        if i < 5:
            m.linia(N, ROZ_J, *s_(s, a + 2, b - 1), H + 18 + i, H + 19 + i, Z - 6, Z - 5)
    # nakarczek: cztery płyty, każda niżej i szerzej, z jasnym rantem
    for i in range(4):
        y1, a = H + 15 - 4 * i, 14 + 2 * i
        m.pl(G, FIOL if i % 2 else CIALO, 2.0 + .2 * i, *s_(s, a, a + 4), y1 - 4, y1, Z - 14, Z - 5 + i)
        m.linia(N, CYJ if i % 2 else ROZ, *s_(s, a, a + 4), y1 - 4, y1 - 3, Z - 5 + i, Z - 4 + i)
        m.linia(N, CYJ, *s_(s, a + 4, a + 5), y1 - 4, y1, Z - 7 + i, Z - 4 + i)

# --- tułów: łuski w rzędach, kołnierz
T, F_ = "Tors", -15
m.pl(T, CIALO, 3.6, -9, 9, 26, 31, F_ - 9, F_ - 1)
for i, (y0, y1) in enumerate(((23, 27), (19, 23), (15, 19), (11, 15))):
    w = 18 - (i > 1) - 2 * (i > 2)
    m.pl(T, FIOL if i % 2 else CIALO, 2.6 + .3 * i, -w, w, y0, y1, F_ - 10, F_ - i % 2)
    m.linia("TorsN", ROZ if i % 2 else CYJ, -w, w, y0, y0 + 1, F_ - i % 2, F_ + 1 - i % 2)
for x in (-6, 5):  # sznury pancerza
    m.linia("TorsN", ROZ, x, x + 1, 16, 27, F_, F_ + 1)
for s in (1, -1):  # naramienniki: pięć płyt schodzących na bok
    for i in range(5):
        y1, a = 31 - 4 * i, 14 + 4 * i - (i > 2) * (i - 2)
        m.pl(T, CIALO if i % 2 else FIOL, 1.6 + .3 * i, *s_(s, a, a + 9), y1 - 4, y1, F_ - 9, F_ + 4 + i % 2)
        m.linia("TorsN", CYJ if i % 2 else ROZ, *s_(s, a, a + 10), y1 - 4, y1 - 3, F_ + 4 + i % 2, F_ + 5 + i % 2)
        m.linia("TorsN", CYJ, *s_(s, a + 9, a + 10), y1 - 4, y1, F_ + 1, F_ + 4 + i % 2)
# dół rozpływa się w poziome pasy, coraz cieńsze i rzadsze
m.pl("Pas1", CIALO, 3, -15, 15, 7, 9, F_ - 9, F_ - 1)
m.pl("Pas2", FIOL, 2.6, -12, 12, 4, 5, F_ - 8, F_ - 2)
m.pudlo("Pas3", CYJ, -9, 9, 1, 2, F_ - 5, F_ - 4)

# --- ręka po lewej stronie ekranu: przedramię idzie nad słupkiem do przodu, na końcu pięść z mieczem
R, RN = "Reka", "RekaN"
m.pl(R, CIALO, 2.8, -34, -26, 21, 29, -17, 4)
m.pl(R, FIOL, 1.8, -35, -25, 20, 30, 0, 12)  # karwasz
for y in (20, 29):
    m.linia(RN, ROZ, -35, -25, y, y + 1, 12, 13)
m.linia(RN, CYJ, -25, -24, 20, 30, 11, 12)
m.pl(R, TWARZ, 1.6, -34, -25, 21, 29, 13, 24)  # pięść
for x in (-32, -30, -28):  # szpary między palcami
    for y in range(21, 28):
        m.sciany[R][(x, y, 23), (0, 0, 1)] = (TWARZ, 4)
m.pl(R, TWARZ, 1.2, -25, -24, 23, 27, 15, 22)  # kciuk
m.skora()
print("hologram", m.model("", plik=os.path.join(CEL, "DaneHologramu.luau"), spoina=2), {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})

# ================================================================ miecze: wielki (wzdłuż +X, zero w chwycie) i katana bramkarza (przód −Z, zero w chwycie)
w = Holo(1, kratka=0)
w.kosc("Wielki", neon=True)
w.kosc("WielkiCh")
w.kosc("Klinga", neon=True)
w.kosc("Chwyt")
DL = 59


def luk(x):
    return int(round(4.5 * (x / DL) ** 1.8))


for x in range(6, DL):
    y0, wys = luk(x), 6 if x < DL - 7 else max(1, (DL - x) - 1)
    for y in range(wys):  # ostrze białe u dołu, grzbiet różowy
        q = y + 6 - wys
        w.pudlo("Wielki", BIEL_N if y < 2 and wys > 2 else ROZ_J if q < 4 else ROZ if q == 4 else MAG, x, x + 1, y0 + q - 3, y0 + q - 2, 0, 1)
w.pudlo("WielkiCh", ZLOTY, 5, 6, -6, 6, -4, 5)
w.pudlo("WielkiCh", "FFD98A", 5, 6, 5, 6, -4, 5)
for i, x in enumerate(range(-13, 5, 3)):
    w.pudlo("WielkiCh", NAVY if i % 2 else MAG, x, x + 3, -2, 2, -1, 2)
# katana: kostka 0,12 studa; klinga ma długość 1 stud × 28 kostek i rozciąga się w kodzie
for z in range(0, 28):
    y0 = int(round(1.6 * (z / 28) ** 1.8))
    if z < 26:
        w.pudlo("Klinga", ROZ, 0, 1, y0 + 1, y0 + 2, -z - 1, -z)
    w.pudlo("Klinga", ROZ_J if z % 7 == 3 else BIEL_N, 0, 1, y0 - (z < 24), y0 + 1, -z - 1, -z)
w.pudlo("Chwyt", ZLOTY, -2, 3, -2, 3, -4, -3)
for i, z in enumerate(range(-3, 9)):
    w.pudlo("Chwyt", "F4F0FF" if i % 3 == 1 else MAG if i < 11 else ZLOTY, 0, 1, 0, 1, z, z + 1)
    w.pudlo("Chwyt", MAG if i < 11 else ZLOTY, 0, 1, -1, 0, z, z + 1)
print("miecze", w.model("", plik=os.path.join(CEL, "DaneMieczy.luau"), dodatki="wielki = %g, katana = 0.12, -- ile studów ma kostka: mnożnik wielkości części" % K), {k: 2 * len(w.czworokaty(k)) for k, _, _ in w.kosci})
