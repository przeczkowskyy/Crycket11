# -*- coding: utf-8 -*-
"""Lucky Fortress z kostek: kot szczęścia, złota łapa-ściana, moneta, odłamek i mury.
python -B modele/twierdza.py  → Obrony/twierdza/DanePosagu.luau, DaneMuru.luau. Przód modeli patrzy w +Z, dlatego malowanie idzie po ścianie „tyl”."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "twierdza")
BIEL = rampa("fffbea fbf0d6 f0dfbe dcc2a4 b4989a 846c86")  # ciepła biel porcelany i zimny cień
ZLOTO = rampa("fff29a ffe24e ffcb1e f7aa12 cc7a18 8a4826")
B, R, Z, D = (BIEL, 1.2), (CZERW, 2.4), (ZLOTO, 2), "4A2A2C"


def zapisz(m, n, dodatki=""):  # spoiny dwa razy rzadsze: drobne robiły z kota i łapy mur z cegieł
    print(n, m.model("", dodatki, os.path.join(CEL, n + ".luau"), spoina=2), "trójkątów:", ", ".join("%s %d" % (k, 2 * len(m.czworokaty(k))) for k, _, _ in m.kosci))


# ---------------------------------------------------------------- posąg: siedzi, prawa łapa w górze, wysokość ok. 4,3 jednostki (skalę na boisku ma Obrona.luau)
k = 0.12
m = Woksele(k)
for n, r, s in (("Korpus", "", (0, 0, 0)), ("Ramie", "Korpus", (-1.08, 1.32, 0.12)), ("Lapka", "Ramie", (-1.68, 2.40, 0.24)), ("Glowa", "Korpus", (0, 1.92, 0)), ("Szok", "Korpus", (0, 1.92, 0))):
    m.kosc(n, r, s)
q = "Korpus"
m.elipsa(q, B, (0, 7, 0), (10.4, 9.4, 8), 2.8)
m.usun(q, -20, 20, -5, 0, -20, 20)
m.maluj(q, (POMAR, 1.6), lambda x, y, z: abs(x) > 8.2 and (int(y) in (6, 7, 10, 11)))  # pręgi na bokach
for x in (-1, 1):  # stopy z palcami
    m.elipsa(q, B, (5.5 * x, 1.5, 8), (3.6, 2.2, 3.6), 3)
    for i in (-1, 1):
        m.pudlo(q, "8E7F9C", int(5.5 * x + i - .5), int(5.5 * x + i + .5), 0, 2, 11, 12)
m.elipsa(q, B, (8, 5.5, 5.5), (2.4, 4.6, 2.4), 3)  # druga łapa na brzuchu
m.elipsa(q, B, (7.4, 3.6, 8), (2.4, 2, 2.4), 3)
m.bryla(q, lambda x, y, z: R if math.hypot(x / 8.2, z / 6.9) < 1 else None, -9, 9, 13, 15, -8, 8)  # czerwona obroża i śliniak
m.bryla(q, lambda x, y, z: R if abs(x) < 6.2 - (13 - y) * 1.1 else None, -7, 7, 9, 13, 6, 9)
m.elipsa(q, Z, (0, 13, 9.5), (2.5, 2.5, 2), 2.6)  # dzwonek
m.pudlo(q, D, -1, 1, 11, 12, 11, 12)
m.bryla(q, lambda x, y, z: Z if max(abs(x), abs(y - 6)) > 1.1 and abs(x / 4.6) ** 2.4 + abs((y - 6) / 4.9) ** 2.4 < 1 else None, -6, 6, 0, 12, 8, 10)  # moneta z kwadratowym otworem
m.maluj(q, (ZLOTO, .6), lambda x, y, z: z > 9 and y < 11 and .62 < abs(x / 4.6) ** 2.4 + abs((y - 6) / 4.9) ** 2.4 < 1 and abs(x) < 5)
m.maluj(q, (ZLOTO, 3.2), lambda x, y, z: 8 < z < 10 and max(abs(x), abs(y - 6)) < 2.1 and y < 11)

for n in ("Glowa", "Szok"):
    m.elipsa(n, B, (0, 23, 0), (11, 8, 8.4), 3.4)
    for x in (-1, 1):  # uszy schodkami, w środku czerwone
        for i in range(6):
            w = 6 - i
            a = 10 * x - (w if x > 0 else 0)
            m.pudlo(n, B, a, a + w, 29 + i, 30 + i, -2, 2)
            if 1 <= i <= 3:
                a2 = (10 * x - w + 1) if x > 0 else (-10 + 1)
                m.pudlo(n, R, a2, a2 + w - 2, 29 + i, 30 + i, 2, 3)
    m.maluj(n, (POMAR, 1.2), lambda x, y, z: y > 27.9 and abs(x) < 6 and int(abs(x)) in (0, 3, 4) and z > -4)  # trzy pasy na czole
    m.obraz(n, "tyl", -11, 22, ["cc..................cc", ".....................", "cc..................cc"], {"c": (POMAR, 2.2)})  # wąsy
    m.obraz(n, "tyl", -10, 20, ["rr................rr", "rr................rr"], {"r": (ROZ, 1)})  # rumieńce
    m.obraz(n, "tyl", -1, 22, ["nn"], {"n": R})
OKO = [".ddd.", "ddddd", "d...d"]
for x in (-8, 3):
    m.obraz("Glowa", "tyl", x, 25, OKO, {"d": D})
m.obraz("Glowa", "tyl", -4, 20, ["d..dd..d", ".dd..dd."], {"d": D})
for x in (-8, 3):
    m.obraz("Szok", "tyl", x, 27, [".ddd.", "dwwwd", "dwdwd", "dwwwd", ".ddd."], {"d": D, "w": "FFFFFF"})
m.obraz("Szok", "tyl", -2, 20, [".dd.", "drrd", "drrd", ".dd."], {"d": D, "r": R})

q = "Ramie"
for i in range(11):  # ręka: krótki bark w bok, dalej prosto w górę obok głowy
    m.elipsa(q, B, (max(-14, -9.5 - 1.8 * i), 9.5 + i, 2), (2.8, 1.8, 2.8), 4)
m.maluj(q, (POMAR, 1.6), lambda x, y, z: int(y) in (13, 14, 17) and x < -13)
q = "Lapka"  # łapa, którą macha: cztery palce i jedna różowa poduszka
m.elipsa(q, B, (-14, 22.5, 2), (4.9, 4, 3.4), 3)
m.maluj(q, (BIEL, 3.4), lambda x, y, z: y > 24)
for x in (-18, -15.4, -12.6, -10):
    m.elipsa(q, B, (x, 26 if abs(x + 14) < 2 else 25.2, 2.4), (1.2, 2.6, 3.2), 3)
m.bryla(q, lambda x, y, z: R if math.hypot((x + 14) / 3.4, (z - 2) / 3.2) < 1.1 else None, -19, -9, 18, 20, -3, 7)
m.obraz(q, "tyl", -16, 23, [".rr.", "rrrr", "rrrr"], {"r": (ROZ, 1.6)})
zapisz(m, "DanePosagu")

# ---------------------------------------------------------------- łapa-ściana: palcami do góry, wysokość 2 jednostki, na boisku kostka ma 0,37 studa. Lico poduszki leży na z = 0,35, bo tam staje piłka.
k = 0.0875
m = Woksele(k)
for n in ("Lapa", "Moneta", "Odlamek", "Mur", "Wieza"):
    m.kosc(n, "", (0, 0, 0))
q = "Lapa"
ZC = lambda x, y, z: (ZLOTO, 2.6 if y > 6 else 3)  # ciemniejsze od monet i od złota strzału: jasna jest tylko poduszka
m.elipsa(q, Z, (0, 8.5, 0), (8.7, 8.5, 3.2), 3.4)
m.maluj(q, ZC, lambda x, y, z: True)
PAL = [(-9.5, 13.6), (-3.5, 18), (3.5, 18), (9.5, 13.6)]  # to samo co PALCE w SiatkiObrony.luau (× 0,0875)
CIEN = (ZLOTO, 4.3)
m.maluj(q, CIEN, lambda x, y, z: y > 12.5)  # między palcami jest ciemno
for x, y in PAL:
    m.elipsa(q, (ZLOTO, 2.4), (x, y, .3), (2.5, 4.6, 3.6), 3)
    m.maluj(q, (ZLOTO, 1.2), lambda a, b, c: abs(a - x) < 2.6 and b > y + 3)  # jasny czubek
JAS = (ZLOTO, .9)
m.maluj(q, CIEN, lambda x, y, z: z > 1.5 and y < 14 and (abs(x) / 7.4) ** 2.8 + abs((y - 8.8) / 5.6) ** 2.8 < 1)  # ciemny pas wokół poduszki
m.elipsa(q, JAS, (0, 9.6, 2.5), (4.4, 3, 1.6), 3)
for x in (-1, 1):
    m.elipsa(q, JAS, (3 * x, 7, 2.5), (2.8, 2.6, 1.6), 3)
for x, y in PAL:
    m.elipsa(q, JAS, (x, y - .2, 2.7), (1.3, 2.6, 1.6), 3)
m.usun(q, -20, 20, -5, 0, -20, 20)
for y0, y1, b, r in ((0, 1, (ZLOTO, 1), 8), (1, 3, (ZIEL, 2), 7.6), (3, 4, (ZLOTO, 1), 8)):  # jadeitowy mankiet
    m.bryla(q, lambda x, y, z: b if abs(x / r) ** 4 + abs(z / (r / 2 - .2)) ** 4 < 1 else None, -9, 9, y0, y1, -5, 5)
lico = {(x, y): max(z for a, b, z in m.pola[q] if a == x and b == y) + 1 for x, y, _ in m.pola[q]}

q = "Moneta"  # 8 × 8 kostek
WZ = ["..jjjj..", ".jzzzzj.", "jzzzzzzj", "jzz..zzj", "jzz..zzj", "jzzzzzzj", ".jzzzzj.", "..jjjj.."]
for r, w in enumerate(WZ):
    for c, zn in enumerate(w):
        if zn != ".":
            for z in (-1, 0):
                m.pola[q][c - 4, 3 - r, z] = (ZLOTO, 1.3) if zn == "j" else (ZLOTO, 2.8)
random.seed(4)
q = "Odlamek"  # kawałek łapy: trzy na trzy kostki z wyszczerbionym brzegiem
for x in range(-2, 2):
    for y in range(-2, 2):
        for z in range(-1, 1):
            if not (x in (-2, 1) and y in (-2, 1)) and random.random() > .12:
                m.pola[q][x, y, z] = JAS if z == 0 and x > -2 and y < 1 else (ZLOTO, 1.9)

# mur i wieża: cegły na zakładkę, czerwony pas, złote blanki; kostka na boisku ma 0,49 studa (skala 5,6)
def cegly(x, y, z):
    r = int(y) // 2
    return (BIEL, (1.2, 2.2, 1.7)[(int(x + 40 + 2 * (r % 2)) // 4 * 7 + r * 5) % 3])


def blanki(q, x0, x1, y, z0, z1):
    for x in range(x0, x1):
        for z in range(z0, z1):
            if (z in (z0, z1 - 1) or x in (x0, x1 - 1)) and (x - x0) % 4 < 2:
                m.pudlo(q, (ZLOTO, 1.3), x, x + 1, y, y + 2, z, z + 1)


q = "Mur"
m.bryla(q, cegly, -8, 8, 0, 7, -2, 2)
m.pudlo(q, R, -8, 8, 5, 6, -2, 2)
m.pudlo(q, (ZLOTO, 2), -8, 8, 7, 8, -3, 3)
blanki(q, -8, 8, 8, -3, 3)
q = "Wieza"
m.bryla(q, cegly, -4, 4, 0, 16, -4, 4)
m.pudlo(q, (ZIEL, 2.2), -5, 5, 0, 1, -5, 5)
m.pudlo(q, R, -4, 4, 12, 15, -4, 4)
m.pudlo(q, (ZLOTO, 2), -5, 5, 16, 17, -5, 5)
blanki(q, -5, 5, 17, -5, 5)
m.obraz(q, "tyl", -2, 14, [".zz.", ".zz."], {"z": (ZLOTO, 1)})
m.obraz(q, "tyl", -1, 8, ["dd", "dd", "dd"], {"d": D})  # okienko
zapisz(m, "DaneMuru", "kostka = 0.0875, lico = { %s }, -- [x + 100 y]: na której kostce kończy się przód łapy (po nim biegną pęknięcia)" % ", ".join("[%d] = %d" % (x + 100 * y, z) for (x, y), z in sorted(lico.items(), key=lambda q: q[0][::-1])))
