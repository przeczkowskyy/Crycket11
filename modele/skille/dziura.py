# -*- coding: utf-8 -*-
"""Event Horizon z kostek: czarna kula z fioletową obręczą, pierścień akrecyjny z czterech pasm, dwa księżyce z odciskiem łapki, trzy planety, asteroidy i wir na murawie.
python -B modele/skille/dziura.py  → zrodla/pojedynek/Obrony/dziura/DaneDziury.luau (świecące), DaneKsiezycow.luau i DanePlanet.luau (z pikselową skórą); składa je Obrona.luau
Wszystko stoi w zerze: kula i obręcz przodem do +Z (Obrona.luau obraca je do kamery), pierścień leży w XZ i kręci się wokół Y.
Każde pasmo pierścienia to cztery łuki: przy obronie jadą razem, a po golu odlatuje każdy osobno."""
import math, os, random, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403
from woksele import _rgb, _hex  # noqa: E402

CEL = os.path.join(C11, "zrodla", "pojedynek", "Obrony", "dziura")
LUKI = 4  # na ile łuków dzieli się pasmo

# ================================================================ świecące: kula, obręcz, pierścień, wir
kosci, siatki, barwy = [], {}, []  # siatki: kość → [(cztery punkty w studach, barwa)]


def nowa(n):
    kosci.append(n)
    siatki[n] = []
    return siatki[n]


def ciemniej(h, k):
    return _hex(tuple(q * k for q in _rgb(h)))


def klocek(s, sr, os_, r, h, tony=(1, .56, .84, .74, .70, .64)):
    """skrzynka: środek, trzy osie (prawo, góra, przód), wymiary, barwa; tony: góra, dół, +Z, −Z, +X, −X"""
    def p(a, b, c):
        return tuple(sr[i] + os_[0][i] * a * r[0] / 2 + os_[1][i] * b * r[1] / 2 + os_[2][i] * c * r[2] / 2 for i in range(3))
    for rogi, t in ((((-1, 1, 1), (1, 1, 1), (1, 1, -1), (-1, 1, -1)), 0), (((-1, -1, -1), (1, -1, -1), (1, -1, 1), (-1, -1, 1)), 1), (((-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1)), 2),
                    (((1, -1, -1), (-1, -1, -1), (-1, 1, -1), (1, 1, -1)), 3), (((1, -1, 1), (1, -1, -1), (1, 1, -1), (1, 1, 1)), 4), (((-1, -1, -1), (-1, -1, 1), (-1, 1, 1), (-1, 1, -1)), 5)):
        s.append(([p(*q) for q in rogi], ciemniej(h, tony[t])))


# pasma: promień, szerokość, wysokość, ile klocków, barwy, rozrzut, ile z nich brakuje
PASMA = [
    (5.20, 0.52, 0.42, 40, ("4FE3FF", "8AF3FF", "35BFF6", "6FEBFF"), .05, 0),
    (6.05, 0.92, 0.58, 40, ("FFFFFF", "F1FBFF", "FFFFFF", "D6EEFF"), .06, 0),
    (6.95, 0.72, 0.48, 44, ("FF72E8", "E455F6", "FF9BF0", "C446F4"), .10, 0),
    (7.72, 0.50, 0.40, 44, ("9A46F6", "B565FF", "7A34E4", "D07CFF"), .18, .34),
]
r_ = random.Random(6)
for nr, (R, w, h, n, tony, luz, brak) in enumerate(PASMA, 1):
    jest = [True] * n
    while brak and sum(jest) > n * (1 - brak):  # w zewnętrznym pasmie są przerwy, po dwa, trzy klocki
        a = r_.randrange(n)
        for i in range(r_.randint(1, 3)):
            jest[(a + i) % n] = False
    k = r_.randrange(4)
    for i in range(n):
        if i % (n // LUKI) == 0:
            s = nowa("Pas%d_%d" % (nr, i // (n // LUKI) + 1))
        if r_.random() < .55:
            k = (k + r_.choice((1, 2, 3))) % 4
        if not jest[i]:
            continue
        f = 2 * math.pi * (i + .5) / n
        q = R + r_.uniform(-luz, luz)
        a, b = math.sin(f), math.cos(f)  # zero kąta to przód (+Z), rośnie w prawo (+X)
        wy = h * r_.uniform(.88, 1.14)
        dl = 2 * math.pi * R / n * r_.uniform(.97, 1.05)
        klocek(s, (a * q, r_.uniform(-.05, .05), b * q), ((b, 0, -a), (0, 1, 0), (a, 0, b)), (dl, wy, w * r_.uniform(.94, 1.06)), tony[k])


class Swieci(Woksele):
    """kostki z cieniem ścianek wpisanym w barwę, bo Neon sam nie cieniuje"""
    TON = {(0, 0, 1): 1, (0, 1, 0): 1.12, (1, 0, 0): .74, (-1, 0, 0): .80, (0, -1, 0): .58, (0, 0, -1): .5}

    def czworokaty(self, k):
        for p, b in self.pola[k].items():
            for d in KIER:
                self.sciany[k][p, d] = b
        wy = []
        for rogi, d, kol in super().czworokaty(k):
            if d != (0, 0, -1):  # tyłu nigdy nie widać
                wy.append((rogi, d, _hex(tuple(q * self.TON[d] for q in _rgb(kol)))))
        return wy


S = 0.4
g = Swieci(S, wierzch=0, spod=0, brzeg=0)
g.kosc("Kula", neon=True)
g.kosc("Obrecz", neon=True)
g.kosc("Ramiona", neon=True)
RK = 10.0  # promień kuli w kostkach (4 study)


def wys_kuli(q):
    """jak daleko ku kamerze sięga kula w odległości q kostek od osi"""
    return math.sqrt(max(0, (RK * RK - q * q) / 1.25))


def kula(x, y, z):
    q = math.hypot(x, y)
    if q > RK or z < 0 or z > wys_kuli(q) + .5:
        return None
    return "2E1478" if q > 9.3 else "1B0C50" if q > 8.2 else "0E0730" if q > 6 else "060318"


g.bryla("Kula", kula, -11, 11, -11, 11, 0, 11)
for x in range(-13, 13):
    for y in range(-13, 13):
        q = math.hypot(x + .5, y + .5)
        if 9.3 <= q < 12.3:
            lewo = math.cos(math.atan2(y + .5, x + .5) - 2.3)  # światło z lewej u góry
            if q < 10.2:
                b = "FFD0FF" if lewo > .35 else "F58CFF" if lewo > -.5 else "C25CF6"
            elif q < 11.3:
                b = "E75CFF" if lewo > .1 else "B540F4" if lewo > -.6 else "9434E6"
            else:
                b = "8F3CF2" if lewo > -.2 else "6A2AD2"
            for z in (0, 1) if q < 11.3 else (0,):
                g.pola["Obrecz"][x, y, z] = b
        # dwa ramiona wiru na kuli: ledwo widoczne, ale to po nich widać, że w środku coś się kręci
        if 1.2 < q < 8.6 and math.cos(2 * math.atan2(y + .5, x + .5) + 6.4 * math.log(q)) > .62 + .02 * q:
            g.pola["Ramiona"][x, y, math.ceil(wys_kuli(max(0, q - .7)) + .5)] = "3A1C92" if q > 6 else "28126C" if q > 3.4 else "1C0E54"

# wir na murawie: trzy ramiona, które gasną ku brzegowi; same wierzchy
o = Swieci(0.5, wierzch=0, spod=0, brzeg=0)
o.kosc("Wir", neon=True)
for x in range(-15, 15):
    for z in range(-15, 15):
        q = math.hypot(x + .5, z + .5)
        if 2.2 < q < 14.6:
            f = math.atan2(z + .5, x + .5)
            w = math.cos(3 * f + 7.2 * math.log(q))
            if w > .30 + .035 * q:
                o.pola["Wir"][x, 0, z] = ("BFF6FF" if q < 5 else "5CD8FF" if q < 8.5 else "8C5CFF" if q < 11.5 else "5A2CC8") if w > .80 else ("5CD8FF" if q < 5 else "9A5CFF" if q < 8.5 else "5A2CC8")
        elif q <= 2.2:
            o.pola["Wir"][x, 0, z] = "0A0524"
# blask: trzy jasne łuki, które obiegają obręcz
s = nowa("Blask")
for i in range(39):
    if i % 13 < 7:
        f = 2 * math.pi * i / 39
        c, d = math.cos(f), math.sin(f)
        klocek(s, (4.32 * c, 4.32 * d, 0), ((-d, c, 0), (0, 0, 1), (c, d, 0)), (.72, .34, (.20, .28, .36, .42, .42, .36, .24)[i % 13]), ("FF9CF4", "FFC4FA", "FFFFFF", "FFFFFF", "FFFFFF", "D8FAFF", "A8F6FF")[i % 13])
wierzchy = lambda k, d: d[1] > 0 if k == "Wir" else True

for m in (g, o):
    for k, _, _ in m.kosci:
        s = nowa(k)
        for rogi, d, kol in m.czworokaty(k):
            if wierzchy(k, d):
                s.append(([tuple(q * m.krok for q in p) for p in rogi], kol))


def zapisz(plik):
    w, tr = [], 0
    for k in kosci:
        v, q = [], []
        for rogi, kol in siatki[k]:
            if kol not in barwy:
                barwy.append(kol)
            v += [str(int(round(x * 1000))) for p in rogi for x in p]
            q.append(str(barwy.index(kol) + 1))
        tr += 2 * len(q)
        w.append('\t\t{ kosc = "%s", neon = true, gladka = true, v = { %s }, q = { %s } },' % (k, ",".join(v), ",".join(q)))
    out = ["-- Wygenerowane przez modele/skille/dziura.py. Trójkątów: %d. Nie poprawiaj ręcznie." % tr, "return {", "\tkrok = 0.4,", "\tbarwy = { %s }," % ", ".join('"%s"' % b for b in barwy),
           "\tkosci = {"] + ['\t\t{ "%s", "", 0, 0, 0 },' % k for k in kosci] + ["\t},", "\tsiatki = {"] + w + ["\t},", "}", ""]
    open(plik, "w", encoding="utf-8", newline="\n").write("\n".join(out))
    print(os.path.basename(plik), tr, "trójkątów,", os.path.getsize(plik), "znaków:", ", ".join("%s %d" % (k, 2 * len(siatki[k])) for k in kosci))


# ================================================================ księżyce, planety, asteroidy (z pikselową skórą)
LODOWY = rampa("f4ffff c4f4ff 86dcf6 4fb0e4 3a78c0 2f4f96")
ROZOWY = rampa("fff0fa ffc6ea ff94d6 ea62bc b43f9e 742e80")
ZLOTY = rampa("fff6c8 ffdc7e ffb244 f0842c b8542e 7a3440")
MORSKA = rampa("e0fff6 a4f6e4 5cdcd0 34aebc 2c7a9c 2a4c7c")
SKALA = rampa("e6e0f6 c2b9dc 9a90bc 746a9a 524a78 383258")
p = Woksele(0.2)


def ksiezyc(n, r, barwa, ciemna):
    """kula z odciskiem łapki od przodu (+Z) i od tyłu, żeby było go widać przy każdym obrocie"""
    p.kosc(n)
    p.elipsa(n, barwa, (0, 0, 0), (r, r, r), 2.3)
    for s in ("przod", "tyl"):
        p.obraz(n, s, -3, 2, [".b..b.", "b....b", "..bb..", ".bbbb.", ".bbbb."], {"b": (ciemna, 3.4)})
    for s, u, v in (("prawo", -3, 2), ("lewo", 1, 1), ("gora", -2, 1), ("prawo", 1, -2), ("lewo", -3, -2)):
        p.obraz(n, s, u, v, ["bb", "bb"], {"b": (ciemna, 3)})


ksiezyc("Ksiezyc1", 4.75, LODOWY, LODOWY)
ksiezyc("Ksiezyc2", 4.75, ROZOWY, ROZOWY)


pl = Woksele(0.36)


def planeta(n, r, f):
    pl.kosc(n)
    pl.bryla(n, lambda x, y, z: f(x, y, z) if (abs(x) / r) ** 2.3 + (abs(y) / r) ** 2.3 + (abs(z) / r) ** 2.3 <= 1 else None, -6, 6, -6, 6, -6, 6)


planeta("Planeta1", 4.6, lambda x, y, z: (ZLOTY, (2, 1, 2.6, 1.6, 3.2, 1.2, 2.6)[int(y + 8 + .8 * math.sin(x * .7 + z * .5)) % 7]))
planeta("Planeta2", 3.6, lambda x, y, z: (ROZOWY, 3.2 if math.sin(x * 1.1 + 2) + math.sin(y * 1.3) + math.sin(z * 1.2 + 1) > 1.1 else 2))
planeta("Planeta3", 3.2, lambda x, y, z: (MORSKA, 1 if y > 2 or y < -2 else 3 if math.sin(x * 1.2) * math.cos(z * 1.1 + 1) + .5 * math.sin(y * 2) > .35 else 2))
# obrączka drugiej planety
for x in range(-7, 7):
    for z in range(-7, 7):
        if 4.7 <= math.hypot(x + .5, z + .5) < 6.4:
            pl.pola["Planeta2"][x, 0, z] = (LODOWY, 1 if (x + z) % 4 else 2)
for n, pudla in (("Asteroida1", ((-3, 2, -2, 2, -1, 2), (-1, 3, -1, 2, -3, 1), (-2, 0, 0, 3, -1, 2))), ("Asteroida2", ((-2, 2, -1, 2, -2, 2), (-1, 3, -2, 1, -1, 2), (0, 2, 0, 3, -2, 0)))):
    p.kosc(n)
    for i, q in enumerate(pudla):
        p.pudlo(n, (SKALA, (2, 1.4, 2.8)[i]), *q)

if __name__ == "__main__":
    zapisz(os.path.join(CEL, "DaneDziury.luau"))
    for x, plik in ((p, "DaneKsiezycow"), (pl, "DanePlanet")):
        cel = os.path.join(CEL, plik + ".luau")
        ile = x.model("", plik=cel)
        print(plik, ile, "trójkątów,", os.path.getsize(cel), "znaków:", ", ".join("%s %d" % (k, 2 * len(x.czworokaty(k))) for k, _, _ in x.kosci))
