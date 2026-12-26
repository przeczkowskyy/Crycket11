# -*- coding: utf-8 -*-
"""Abyss Breaker z kostek: kot-wieloryb z gwiezdnego morza pod boiskiem (kocie uszy, wąsy i pyszczek, ciało, płetwy i ogon wieloryba) i kocie oko.
python -B modele/skille/otchlan.py  → zrodla/pojedynek/Ataki/otchlan/DaneWieloryba.luau i DaneOka.luau
Przód −Z, zero w środku ciała. Kości kręgosłupa (Glowa, Tulow, Ogon1, Ogon2, Pletwa) mają staw W ŚRODKU swojego odcinka: Strzal.luau układa je na krzywej,
po której wieloryb płynie, więc całe ciało wygina się w łuk. Odcinki zachodzą na siebie, żeby na zgięciu nie było szpary. Gwiazdy (złoty gwiazdozbiór) świecą, reszta to zwykłe klocki."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "otchlan")
K = 0.25
GRZ, NIEB, BOK, GLEB = "6A9CFF", "3E68F6", "2C48DC", "3A34B8"  # grzbiet od światła do cienia, nad brzuchem fiolet mgławicy (kafel i baner: mix20, mix22)
ISKRA = "BFE4FF"  # drobne gwiazdy w skórze
BRZ, FALDA = "F2F8FF", "9DBEF4"  # brzuch: biel i błękitne bruzdy
CZERN, ROZ, GARDLO, JEZYK = "15104A", "FF7FA8", "8A1E6A", "FF6FA0"
ZLOTO1, ZLOTO2 = "FFC63C", "FFE48C"

HW = [(-22, 6.4), (-20, 8.6), (-16, 10.2), (-6, 10.6), (4, 9.4), (12, 6.8), (18, 4.6), (24, 3.0), (30, 2.2)]
GORA = [(-22, 4.4), (-20, 6.6), (-16, 8.4), (-6, 8.8), (4, 7.6), (12, 5.4), (18, 3.6), (24, 2.4), (30, 1.6)]
DOL = [(-22, 4.4), (-20, 6.2), (-16, 7.8), (-6, 8.2), (4, 7.0), (12, 4.8), (18, 3.0), (24, 2.0), (30, 1.4)]


def kl(tab, z):
    if z <= tab[0][0]:
        return tab[0][1]
    for (a, p), (b, q) in zip(tab, tab[1:]):
        if z <= b:
            return p + (q - p) * (z - a) / (b - a)
    return tab[-1][1]


def przekroj(z):  # stopnie co dwie kostki: mniej ścian i czytelniejsze klocki
    z = 2 * math.floor(z / 2) + 1
    return kl(HW, z), kl(GORA, z), kl(DOL, z)


def w_srodku(x, y, z, zapas=0.0):
    hw, g, d = przekroj(z)
    hw, g, d = hw - zapas, g - zapas, d - zapas
    return hw > 0 and min(g, d) > 0 and abs(x / hw) ** 2.7 + abs(y / (g if y > 0 else d)) ** 2.7 <= 1


def pysk(z):  # linia pyska: z przodu niżej, kącik unosi się w uśmiech
    return -2 if z < -14 else -1 if z < -11 else 0


def granica(z):  # gdzie niebieski grzbiet przechodzi w jasny brzuch
    return -1 if z < 0 else -2 if z < 10 else -1


def barwa(x, y, z):
    if y > granica(z) + (1 if (math.floor(z / 4)) % 2 and z > -8 else 0):
        g = przekroj(z)[1]
        u = y / g
        if z > -9 and (math.floor(x) * 7 + math.floor(y) * 13 + math.floor(z) * 5) % 37 == 0:
            return ISKRA
        return GRZ if u > .72 else NIEB if u > .38 else BOK if u > .05 else GLEB
    if abs(x) < 9 and y < -2 and math.floor(abs(x) / 1.0) % 3 == 2 and z < 12:
        return FALDA
    return BRZ


m = Woksele(K)
for n, r, a in (("Glowa", "", (0, 0, -14)), ("Zuchwa", "Glowa", (0, -1, -8)), ("Tulow", "", (0, 0, 1)), ("Ogon1", "", (0, 0, 13)), ("Ogon2", "", (0, 0, 23)), ("Pletwa", "", (0, 0, 32)),
                ("UchoL", "Glowa", (-7, 6.5, -12)), ("UchoP", "Glowa", (7, 6.5, -12)), ("PletwaL", "Tulow", (-8.5, -3.5, -2)), ("PletwaP", "Tulow", (8.5, -3.5, -2))):
    m.kosc(n, r, tuple(q * K for q in a))
m.kosc("Znak", "Glowa", (0, 0, -14 * K), neon=True)
m.kosc("Gwiazdy", "Tulow", (0, 0, 1 * K), neon=True)

for n, a, b, za, zb in (("Glowa", -22, -6, 0, 3), ("Tulow", -6, 8, 0, 3), ("Ogon1", 8, 18, 3, 3), ("Ogon2", 18, 28, 3, 2)):
    def f(x, y, z, a=a, b=b, n=n):
        zapas = 0 if a <= z < b else 1.0  # zakładka pod sąsiednim odcinkiem jest o kostkę chudsza
        if not w_srodku(x, y, z, zapas):
            return None
        if n == "Glowa" and z < -8 and y < pysk(z):
            return None  # tu jest żuchwa
        return barwa(x, y, z)
    m.bryla(n, f, -11, 11, -9, 10, a - za, b + zb)
m.bryla("Zuchwa", lambda x, y, z: (BRZ if y > -3 or math.floor(abs(x)) % 3 != 2 else FALDA) if w_srodku(x, y, z) and y < pysk(z) else None, -11, 11, -9, 1, -22, -8)
# wnętrze pyska: ciemne podniebienie i język, widać je dopiero po otwarciu
for z in range(-20, -8):
    hw = przekroj(z + .5)[0] - 2
    for x in range(-11, 11):
        if abs(x + .5) < hw:
            p = pysk(z + .5)
            m.pola["Glowa"][x, p, z] = GARDLO
            if (x, p - 1, z) in m.pola["Zuchwa"]:
                m.pola["Zuchwa"][x, p - 1, z] = JEZYK if abs(x + .5) < 3 and z > -18 else GARDLO
# ciemna kreska pyska naokoło: ostatni rząd żuchwy tuż pod szparą
for (x, y, z) in list(m.pola["Zuchwa"]):
    if y == pysk(z + .5) - 1 and abs(x + .5) >= przekroj(z + .5)[0] - 2.2 or (z < -20 and y == pysk(z + .5) - 1):
        m.pola["Zuchwa"][x, y, z] = CZERN
# kocia mordka: jasne poduszki nad kreską, różowy nos
for s in (0, 1):
    for x0, x1, y0, y1, z0 in ((0, 5, -2, 1, -24), (1, 4, 1, 2, -23)):
        a, b = (x0, x1) if s else (-x1, -x0)
        m.pudlo("Glowa", BRZ, a, b, y0, y1, z0, -21)
m.pudlo("Glowa", ROZ, -2, 2, 1, 3, -25, -21)
m.pudlo("Glowa", "FFB6CC", -2, 0, 2, 3, -25, -24)
m.pudlo("Glowa", CZERN, -1, 1, -2, 1, -25, -23)
# policzki i wąsy
for s in (1, -1):
    for i, (y, dy) in enumerate(((0, 1), (-1, 0))):
        for j in range(8):
            x = 9 + j
            yy = y + (dy if j > 3 else 0)
            m.pola["Glowa"][x if s > 0 else -x - 1, yy, -20 + j // 3] = BRZ
# uszy: szerokie, z różowym środkiem
for n, s in (("UchoL", -1), ("UchoP", 1)):
    for y in range(9):
        w = 4.0 * (1 - y / 9) + .4
        cx = 7 + .22 * y
        for x in range(0, 14):
            if abs(x + .5 - cx) < w:
                for z in range(-13, -10):
                    c = GRZ if y > 6 else NIEB if y > 2 else BOK
                    if z == -13 and abs(x + .5 - cx) < w - 1.3 and y < 7:
                        c = ROZ
                    m.pola[n][x if s > 0 else -x - 1, 6 + y, z] = c
# płetwy: szerokie wiosła odchylone do tyłu, z jasnym brzegiem
for n, s in (("PletwaL", -1), ("PletwaP", 1)):
    for x in range(8, 24):
        u = (x - 8) / 16
        z0, ch = -5 + 9 * u ** 1.3, 8 * (1 - .62 * u ** 1.6)
        for z in range(math.floor(z0), math.ceil(z0 + ch)):
            for y in range(-5, -3):
                m.pola[n][x if s > 0 else -x - 1, y, z] = BRZ if z >= z0 + ch - 1.4 or x > 21 else (NIEB if y == -4 else BRZ)
# ogon: dwa skrzydła z wcięciem pośrodku
for x in range(0, 17):
    u = x / 17
    z0, z1 = 26 + 9.5 * u ** 1.25, 36 + 3.2 * u - 3.6 * max(0, 1 - x / 3.2)
    for z in range(math.floor(z0), math.ceil(z1)):
        for y in range(-1, 1):
            c = BRZ if z >= z1 - 1.6 or x > 15 else (NIEB if x < 6 else BOK) if y == 0 else BRZ
            m.pola["Pletwa"][x, y, z] = c
            m.pola["Pletwa"][-x - 1, y, z] = c


# złoty gwiazdozbiór na bokach i gwiazda na czole
def powierzchnia(y, z):
    x = 0
    while w_srodku(x + .5, y + .5, z + .5):
        x += 1
    return x


def gwiazdka(y, z, duza):
    for dy, dz in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)) if duza else ((0, 0),):
        x = powierzchnia(y + dy, z + dz)
        for xx in (x, -x - 1):
            m.pola["Gwiazdy"][xx, y + dy, z + dz] = ZLOTO2 if (dy, dz) == (0, 0) and duza else ZLOTO1


GW = [((3, -5), 1), ((5, -1), 0), ((2, 2), 1), ((4, 6), 1)]
for ((y, z), d) in GW:
    gwiazdka(y, z, d)
for ((a, _), (b, _)) in zip(GW, GW[1:]):
    n = max(abs(b[0] - a[0]), abs(b[1] - a[1]))
    for i in range(1, n):
        if i % 2 == 0:
            y, z = round(a[0] + (b[0] - a[0]) * i / n), round(a[1] + (b[1] - a[1]) * i / n)
            gwiazdka(y, z, 0)
for x in range(-3, 3):  # czteroramienna gwiazda na czole, między uszami i nosem
    for z in range(-21, -13):
        zz = z + 17
        if (x in (-1, 0) and -3 <= zz <= 2) or (zz in (-1, 0) and -3 <= x <= 2) or (-2 <= x <= 1 and -2 <= zz <= 1):
            y = 0
            while w_srodku(x + .5, y + .5, z + .5):
                y += 1
            m.pola["Znak"][x, y, z] = ZLOTO2 if x in (-1, 0) and zz in (-1, 0) else ZLOTO1

# ================================================================ KOCIE OKO: tarcza ze złotą tęczówką i osobna źrenica (zwęża ją Strzal.luau). Bok 1 = 16 kostek
o = Woksele(1 / 16)
o.kosc("Oko", "", (0, 0, 0), neon=True)
o.kosc("Zrenica", "", (0, 0, 0), neon=True)
for x in range(-8, 8):
    for y in range(-7, 7):
        a, b = abs(x + .5), abs(y + .5)
        r = (a / 8) ** 2.4 + (b / 6.6) ** 2.4
        if r <= 1:
            q = (a / 6.6) ** 2.4 + (b / 5.2) ** 2.4
            c = "1A1258" if q > 1 else "FF9A1C" if y > 1 else "FFBE34" if y > -3 else "FFE07A"
            o.pudlo("Oko", c, x, x + 1, y, y + 1, -1 if q > 1 else 0, 1)
for x in range(-3, 3):
    for y in range(-5, 5):
        if ((x + .5) / 3.1) ** 2 + ((y + .5) / 5.2) ** 2 <= 1:
            o.pola["Zrenica"][x, y, -1] = "FFFFFF" if x in (-2, -1) and y in (1, 2) else "120A3C"

if __name__ == "__main__":
    for x, n in ((m, "DaneWieloryba"), (o, "DaneOka")):
        pl = os.path.join(CEL, n + ".luau")
        tr = x.model(n, plik=pl)
        s = open(pl, encoding="utf-8").read().replace("przez modele/ (kostki, woksele.py)", "przez modele/skille/otchlan.py (kostki)")
        open(pl, "w", encoding="utf-8", newline="\n").write(s)
        print(n, "trójkątów", tr, "znaków", len(s), {k: 2 * len(x.czworokaty(k)) for k, _, _ in x.kosci})
