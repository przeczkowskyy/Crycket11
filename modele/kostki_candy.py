# -*- coding: utf-8 -*-
"""Zwierzaki z małych kostek, druga część (sfinks i cała kraina cukierków) oraz trzy rzeczy ze sceny losowania: kapsuła, orb, znak zapytania.
Wzory: arkusze mix5_zwierzaki i mix2_ikony. Układ i zasady jak w kostki_zwierzaki.py, kości te same co w gładkich modelach.

python -B modele/kostki_candy.py [id …]   → zrodla/wspolne/Zwierzaki/Dane/<id>.luau
Podgląd: narzedzia/podglad/podglad_modeli.py (zwierzaki), narzedzia/podglad/podglad_kapsuly.py (kapsuła, orb i znak w scenie)
"""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from woksele import *  # noqa: E402,F403
from kostki_zwierzaki import OKO, PYSZCZEK, Kostki, buzia  # noqa: E402


def zywa(s):
    """Rampa z arkusza → rampa, która w świetle gry wygląda jak na arkuszu (ścianka z przodu ma ok. 0,7 światła, a gra dodaje nasycenia)."""
    w = []
    for c in rampa(s):
        l = 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]
        d = [l + (q - l) / 1.05 for q in c]
        k = min(1.4, 255 / max(d))
        w.append(tuple(q * k for q in d))
    return w


PIACH = zywa("fff0c4 ffe6b0 ffd998 ecb878 c48c5c 946450")
ZLOTY = zywa("fff09c ffe064 ffcc34 f4a428 c87828 945634")
GRANAT = zywa("7cb0fa 4c86ee 2c62d8 224cb4 203c90 202c68")
CZEKO = zywa("b87450 98553a 7a3e2c 5e2e28 482428 341c28")
ZELKA = zywa("ffb0b0 ff8490 fc586c e03c58 b4284e 802048")
ZELKA_J = zywa("ffc0bc ffa09c ff8088 e85c70 c04060 8c3054")
KARMEL = zywa("ffcc7c fcb052 f09434 d87828 b05c2c 804434")
SMIET = zywa("fffcf4 fff6e8 fcecd8 e8d4c4 c4acac 948090")
WISNIA = zywa("ff8c80 f8505c e02840 b81c3c 901c3c 641838")
SKORA = zywa("fff0e4 ffe2d2 fcd4c2 eab8ac c89498 987080")
WATA_R = zywa("ffd4ec ffbce0 ff9ed0 f080bc cc64a4 984c88")
WATA_B = zywa("c4ecff a4dcff 84c8fc 68acec 508cd0 4068a0")
# pastelowa tęcza smoczka, w kolejności pasów
TECZA = [zywa(s) for s in ("ffd4ec ffbce0 ffa0d0 f084b8 c8649c 945084", "ffe8d0 ffd4b0 ffc094 f4a078 cc8068 98605c", "fff8c4 fff0a0 ffe67c f4cc64 c89c50 947050",
                           "e0ffd4 c4ffbc a4f8a8 80dc94 5cb080 448070", "c8f8ff acf0ff 8ce4ff 6cc8ec 549ccc 40709c", "d4e0ff bcd0ff a4b8ff 889cf4 6c7ccc 545898")]
LILA = zywa("ead8ff d8c0ff c4a4fc a884e8 8866c4 64488e")
BLONA = zywa("ffc0dc ffa4c8 fc84b0 e06498 b84c84 843c70")
BRZUCH = zywa("fff8dc fff0c4 fce4ac e8c890 c4a07c 947468")


class Zwierz(Kostki):
    BOK = 0  # rampy z zywa() są już dobrane bez przyciemniania boków


def szum(*p):  # stała „losowa” liczba 0–1 dla miejsca
    return math.sin(sum(a * b for a, b in zip(p, (12.9898, 78.233, 37.719)))) * 43758.5453 % 1


def nogi(m, barwa, stopa, x0, x1, y1, z1, z2, dl=3):
    """cztery łapy: x0–x1 (lewa), wysokość y1, przednie od z1, tylne od z2; stopa: barwa dolnej kostki"""
    for n, z in (("NogaL1", z1), ("NogaL2", z2)):
        m.pudlo(n, barwa, x0, x1, 0, y1, z, z + dl)
        if stopa:
            m.pudlo(n, stopa, x0, x1, 0, 1, z, z + dl)
        m.lustro(n, n.replace("L", "P"))


def pary(m, *lista):
    for n, r, s in lista:
        for z, q in ((-1, "L"), (1, "P")):
            m.kosc(n.replace("#", q), r, (z * s[0], s[1], s[2]))


def sfinks():
    K = 0.145
    m = Zwierz(K)
    m.kosc("Tulow", "", (0, .636, .227)).kosc("Glowa", "Tulow", (0, 1.045, -.114))
    pary(m, ("Noga#1", "Tulow", (.36, .42, -.32)), ("Noga#2", "Tulow", (.36, .42, .66)))
    m.kosc("Ogon", "Tulow", (0, .72, .9))
    nogi(m, PIACH, None, -4, -1, 4, -4, 3)
    m.pudlo("Tulow", PIACH, -4, 4, 3, 7, -3, 6)
    # krawat w paski
    m.bryla("Tulow", lambda x, y, z: ZLOTY if int(y) % 2 else GRANAT, -1, 1, 3, 7, -5, -3)
    # chusta: wielka rama dookoła twarzy; na bokach paski poziome, na wierzchu podłużne
    def chusta(x, y, z):
        return (ZLOTY if 3 < abs(x) < 5 or abs(x) > 7 else GRANAT) if y > 15 or (y > 14 and abs(x) < 7) else (ZLOTY if int(y) // 2 % 2 else GRANAT)
    m.bryla("Glowa", chusta, -8, 8, 6, 15, -4, 2).bryla("Glowa", chusta, -9, 9, 5, 13, -3, 1)
    m.bryla("Glowa", chusta, -7, 7, 15, 17, -4, 2).bryla("Glowa", chusta, -5, 5, 17, 18, -3, 1)
    m.bryla("Glowa", chusta, -6, 6, 7, 15, 2, 4)
    for a, b in ((-8, -4), (4, 8)):
        m.bryla("Glowa", chusta, a, b, 3, 7, -5, -2)
    # twarz, przepaska z wężem, uszy na brzegu chusty
    m.pudlo("Glowa", PIACH, -5, 5, 6, 13, -6, -1)
    m.pudlo("Glowa", ZLOTY, -4, 4, 13, 14, -6, -3)
    m.pudlo("Glowa", ZLOTY, -1, 1, 14, 17, -5, -4).pudlo("Glowa", ZLOTY, -2, 2, 15, 17, -5, -4)
    m.obraz("Glowa", "przod", -1, 15, ["oo"], {"o": (ZLOTY, 4)})
    for s in (-1, 1):
        a, b = (5, 7) if s > 0 else (-7, -5)
        m.pudlo("Glowa", PIACH, a, b, 12, 14, -6, -4)
        m.naklejka("Glowa", "przod", -b + .5, 13.5, -6, ["r"], {"r": "FF7CAC"}, 1)
    buzia(m, 11, -6, (PIACH, 4))
    # ogon z kitą
    m.pudlo("Ogon", PIACH, -1, 1, 4, 6, 6, 9).pudlo("Ogon", PIACH, -1, 1, 6, 9, 8, 10)
    m.pudlo("Ogon", CZEKO, -2, 2, 9, 12, 7, 11).pudlo("Ogon", CZEKO, -1, 1, 12, 13, 8, 10)
    return m.skaluj(.95).zwierzak("sfinks")


def mis():
    K = 0.14
    m = Zwierz(K)
    m.kosc("Tulow", "", (0, .5535, 0)).kosc("Glowa", "Tulow", (0, 1.0947, 0))
    pary(m, ("Reka#", "Tulow", (.52, .95, -.10)), ("Noga#1", "Tulow", (.35, .40, 0)))
    m.pudlo("Tulow", ZELKA, -4, 4, 2, 8, -2, 3).pudlo("Tulow", ZELKA, -5, 5, 3, 6, -1, 2)
    m.pudlo("Tulow", ZELKA_J, -2, 2, 3, 6, -3, -2)
    m.pudlo("NogaL1", ZELKA, -5, -1, 0, 3, -4, 2)
    m.obraz("NogaL1", "przod", 2, 1, ["jj"], {"j": ZELKA_J})
    m.lustro("NogaL1", "NogaP1")
    m.pudlo("RekaL", ZELKA, -7, -4, 5, 8, -2, 1).pudlo("RekaL", ZELKA, -7, -4, 4, 7, -5, -1)
    m.lustro("RekaL", "RekaP")
    m.pudlo("Glowa", ZELKA, -5, 5, 8, 14, -4, 3).pudlo("Glowa", ZELKA, -4, 4, 7, 15, -3, 2)
    m.pudlo("Glowa", ZELKA, -1, 1, 15, 16, -2, 0)
    m.pudlo("Glowa", ZELKA_J, -2, 2, 8, 11, -5, -4)
    for q in (-7, 3):
        m.pudlo("Glowa", ZELKA, q, q + 4, 13, 16, -1, 1).pudlo("Glowa", ZELKA, q + 1, q + 3, 16, 17, -1, 1)
        m.obraz("Glowa", "przod", -q - 3, 15, ["dd", "dd"], {"d": (ZELKA, 3.5)})
    m.pudlo("Tulow", ZELKA_J, -1, 1, 3, 5, 3, 4)
    buzia(m, 12, -4, (ZELKA, 4), usta=None, polik=None)
    m.naklejka("Glowa", "przod", -1.6, 10.7, -5, PYSZCZEK, {"n": OKO, "k": OKO}, .4)
    return m.zwierzak("mis")


def chomik():
    K = 0.115
    m = Zwierz(K)
    m.kosc("Tulow", "", (0, .2654, 0)).kosc("Glowa", "Tulow", (0, .8138, -.0531))
    pary(m, ("Ucho#", "Glowa", (.60, 1.58, -.06)), ("Reka#", "Tulow", (.52, .96, -.62)))
    # papierek: równe pionowe paski po dwie kostki, u dołu węższy. Barwa idzie z kolumny na danej ściance, więc paski nie łamią się między piętrami
    PASKI = [zywa(s) for s in ("a4dcff 78c0fc 54a4f4 408ad8 3870b4 34508c", "ecb0ff d88cf4 c06ce4 a054c4 7c4098 582e70", "c4f49c a0e470 80cc50 64ac48 4c8848 3c6448",
                               "ff9ca0 fa7078 ee5064 cc3c5c a03058 742850", "fff0a0 ffe068 fccc40 e8a834 c08038 885840")]
    def kolo(x, z, r):  # zaokrąglony kwadrat
        return abs(x / r) ** 3 + abs(z / r) ** 3 <= 1
    m.bryla("Tulow", lambda x, y, z: PASKI[0] if kolo(x, z, 5.4 if y < 2 else 6.1 if y < 4 else 6.7) else None, -7, 7, 0, 7, -7, 7)
    for x, y, z in m.pola["Tulow"]:
        for nr, (d, a) in enumerate((((0, 0, -1), -x - 1), ((-1, 0, 0), z), ((0, 0, 1), x), ((1, 0, 0), -z - 1))):  # dookoła, od lewej patrzącego
            m.sciany["Tulow"][(x, y, z), d] = PASKI[(nr * 7 + (a + 7) // 2) % 5], 3 if y == 0 else 2
    # polewa z falbaną i posypką z kostek
    m.bryla("Tulow", lambda x, y, z: KARMEL if kolo(x, z, 7.6) else None, -8, 8, 7, 9, -8, 8)
    m.bryla("Tulow", lambda x, y, z: KARMEL if kolo(x, z, 7.6) and not kolo(x, z, 6.6) and int((x if abs(z) > abs(x) else z) + 9) // 2 % 2 else None, -8, 8, 6, 7, -8, 8)
    for x, z, b in ((-1, -8, 1), (-7, -3, 2), (6, -4, 0), (6, 1, 3), (-7, 3, 4), (3, 6, 1), (-4, 5, 0)):
        m.pudlo("Tulow", (PASKI[b], 1), x, x + 1, 9, 10, z, z + 1)
    # głowa
    m.pudlo("Glowa", KARMEL, -5, 5, 9, 15, -5, 4).pudlo("Glowa", KARMEL, -4, 4, 15, 16, -4, 3)
    m.maluj("Glowa", SMIET, lambda x, y, z: y < 12 and z < 0)
    m.maluj("Glowa", SMIET, lambda x, y, z: abs(x) < 1 and y < 14 and z < -4)
    buzia(m, 13, -5, (KARMEL, 4), dol=-.3)
    # bita śmietana i wisienka
    m.pudlo("Glowa", SMIET, -3, 3, 16, 17, -3, 2).pudlo("Glowa", SMIET, -2, 2, 17, 18, -2, 1)
    m.pudlo("Glowa", WISNIA, -1, 1, 18, 20, -1, 1).pudlo("Glowa", (WISNIA, 3.5), 0, 1, 20, 21, 0, 1)
    m.pudlo("UchoL", KARMEL, -7, -4, 14, 17, -2, 0)
    m.obraz("UchoL", "przod", 5, 15, ["r"], {"r": "FF7CAC"})
    m.lustro("UchoL", "UchoP")
    m.pudlo("RekaL", SMIET, -6, -3, 8, 10, -8, -5)  # leżą na polewie
    m.lustro("RekaL", "RekaP")
    return m.zwierzak("chomik")


def owca():
    K = 0.125
    m = Zwierz(K)
    m.kosc("Tulow", "", (0, .8477, .1916)).kosc("Glowa", "Tulow", (0, 1.167, -.3193))
    pary(m, ("Ucho#", "Glowa", (.60, 1.32, -.80)), ("Noga#1", "Tulow", (.42, .38, -.2554)), ("Noga#2", "Tulow", (.42, .38, .5534)))
    nogi(m, SKORA, None, -5, -2, 4, -4, 4)
    def kepka(x, y, z):  # wata z klocków 2 × 2 × 2, plamy różu i błękitu
        a, b, c = math.floor(x / 2), math.floor(y / 2), math.floor(z / 2)
        return WATA_R if szum(a, b, c) * .7 + .35 * math.sin(a * 1.1 + c * .8 + b * 1.4) > .34 else WATA_B
    def welna(s, r, moc):
        def f(x, y, z):
            a, b, c = (math.floor(q / 2) * 2 + 1 for q in (x, y, z))
            d = math.sqrt(sum(((p - q) / w) ** 2 for p, q, w in zip((a, b, c), s, r)))
            return kepka(x, y, z) if d + moc * szum(a, b * 3, c) < 1 else None
        return f
    m.bryla("Tulow", welna((0, 9, 2), (10, 8.4, 9.6), .20), -10, 10, 2, 18, -6, 12)
    # głowa: jasna buzia, a nad nią i po bokach grzywka z waty
    m.pudlo("Glowa", SKORA, -5, 5, 6, 13, -9, -4).pudlo("Glowa", SKORA, -4, 4, 5, 6, -8, -4)
    m.bryla("Glowa", kepka, -6, 6, 12, 16, -8, -1)
    for a, b, c in ((-5, 13, 2), (-2, 13, 3), (3, 13, 2), (0, 16, 2), (-4, 16, 2)):  # kędziory wystają schodkami
        m.bryla("Glowa", (lambda r: lambda x, y, z: r)(WATA_R if a in (-2, 2, -4) else WATA_B), a, a + c, b, b + 2, -10 if b < 16 else -8, -4)
    buzia(m, 11, -9, (SKORA, 4))
    m.pudlo("UchoL", SKORA, -9, -5, 10, 12, -8, -6).pudlo("UchoL", SKORA, -8, -5, 9, 10, -8, -6)
    m.obraz("UchoL", "przod", 6, 10, ["rr"], {"r": "FF90B8"})
    m.lustro("UchoL", "UchoP")
    return m.zwierzak("owca")


def smoczek():
    K = 0.122
    m = Zwierz(K)
    m.kosc("Tulow", "", (0, .5512, .0498)).kosc("Glowa", "Tulow", (0, 1.0894, 0))
    pary(m, ("Ucho#", "Glowa", (.70, 1.60, .08)), ("Reka#", "Tulow", (.42, .90, -.14)), ("Noga#1", "Tulow", (.33, .38, .02)), ("Skrz#", "Tulow", (.28, 1.05, .42)))
    m.kosc("Ogon", "Tulow", (0, .4516, .3986))
    def tecza(x, y, z):  # skośne pasy od lewej u góry patrzącego; środkowy jest szeroki i jasny, bo leży na nim cały pyszczek
        s = -x + 14 - y
        return TECZA[sum(s > q for q in (-1.5, 1, 6, 8.5, 12))], 1
    # tułów z jasnym brzuszkiem w poprzeczne płytki
    m.bryla("Tulow", tecza, -4, 4, 2, 8, -2, 4)
    m.bryla("Tulow", lambda x, y, z: (BRZUCH, 3 if int(y) in (4, 6) else 2), -2, 2, 2, 8, -3, -2)
    m.pudlo("NogaL1", LILA, -5, -1, 0, 3, -4, 2)
    m.lustro("NogaL1", "NogaP1")
    m.pudlo("RekaL", LILA, -6, -3, 4, 7, -4, 0)
    m.lustro("RekaL", "RekaP")
    # głowa w tęczowe pasy, róg w paski, grzebień
    m.bryla("Glowa", tecza, -5, 5, 8, 14, -5, 3).bryla("Glowa", tecza, -4, 4, 7, 15, -4, 2)
    for i, r in enumerate((1.5, 1.25, 1, .75, .5)):
        m.klocek("Glowa", SMIET if i % 2 else ZELKA, -r, r, 15 + 1.2 * i, 16.2 + 1.2 * i, -2.5 - r, -2.5 + r)
    for y0, z0, b in ((14, 1, TECZA[4]), (12, 3, TECZA[0]), (9, 3, TECZA[5])):
        m.pudlo("Glowa", b, -1, 1, y0, y0 + 2, z0, z0 + 2)
    buzia(m, 12, -5, (TECZA[1], 3.5), nos=OKO)
    # płetwy po bokach głowy
    m.pudlo("UchoL", TECZA[0], -7, -4, 13, 16, 0, 2).pudlo("UchoL", TECZA[5], -7, -5, 11, 13, 1, 3).pudlo("UchoL", TECZA[4], -6, -5, 9, 11, 1, 3)
    m.lustro("UchoL", "UchoP")
    # skrzydła: kość u góry, błona schodkami
    gora = {-3: 9, -4: 11, -5: 12, -6: 14, -7: 15, -8: 16, -9: 16, -10: 16, -11: 15, -12: 13}
    dol = {-3: 6, -4: 6, -5: 7, -6: 6, -7: 7, -8: 8, -9: 7, -10: 8, -11: 9, -12: 8}  # brzeg błony w ząbki, żebra kończą się razem z nią
    for x, h in gora.items():
        zebro = x % 3 == 0 and x < -3
        m.pudlo("SkrzL", LILA if zebro else BLONA, x, x + 1, dol[x], h - 2, 3, 4)
        m.pudlo("SkrzL", LILA, x, x + 1, h - 2, h, 3, 5)
    m.lustro("SkrzL", "SkrzP")
    # ogon zawinięty w górę
    m.pudlo("Ogon", TECZA[3], -2, 2, 2, 5, 4, 6).pudlo("Ogon", TECZA[4], -2, 2, 1, 4, 6, 8).pudlo("Ogon", TECZA[5], -1, 1, 1, 4, 8, 10)
    m.pudlo("Ogon", LILA, -1, 1, 2, 6, 10, 12).pudlo("Ogon", BLONA, -2, 2, 6, 8, 10, 12)
    return m.zwierzak("smoczek")


# ---------------------------------------------------------------- scena losowania: średnica i wysokość 1, skalę daje Otwieranie.luau
CZERN = zywa("6c6a80 524f66 3c3a50 2c2a40 201e34 181628")
BIALY = zywa("ffffff fcfaff f0ecf6 d4cee4 b0a8c8 8c84a8")
LAPA = ["..bb..bb..", "..bb..bb..", "bb......bb", "bb..bb..bb", "...bbbb...", "..bbbbbb..", "..bbbbbb..", "...bbbb..."]
FI = (1 + math.sqrt(5)) / 2
IKO = [tuple(q / math.sqrt(1 + FI * FI) for q in w) for a in (-1, 1) for b in (-FI, FI) for w in ((0, a, b), (a, b, 0), (b, 0, a))]
SZESC = []  # środki białych łat: tam, gdzie spotykają się trzy ciemne
for i in range(12):
    for j in range(i + 1, 12):
        for k in range(j + 1, 12):
            if min(sum(a * b for a, b in zip(IKO[p], IKO[q])) for p, q in ((i, j), (i, k), (j, k))) > .4:
                w = [sum(q) for q in zip(IKO[i], IKO[j], IKO[k])]
                SZESC.append(tuple(q / math.sqrt(sum(e * e for e in w)) for q in w))


def lata(x, y, z):  # układ łat jak w Siatki.pilka: piłkę można podmienić na kapsułę bez skoku
    l = math.sqrt(x * x + y * y + z * z)
    return max((x * a + y * b + z * c) / l for a, b, c in IKO) / 2.327 > max((x * a + y * b + z * c) / l for a, b, c in SZESC) / 2.267


def kapsula():
    """Piłka z dwóch połówek. Dol: miska, KrawD i KrawG: złoty pas (każda połowa ma swój), Gora: wieko na zawiasie z tyłu, Uszy: wyskakują skalą od środka
    kuli, Skobel: klamra z łapką (staw to jej górna oś), Zar: krążek światła, scena zmienia jego barwę, krycie i grubość."""
    m = Zwierz(.05, brzeg=0)
    m.kosc("Dol", "", (0, .5, 0)).kosc("KrawD", "Dol", (0, .5, 0)).kosc("Gora", "Dol", (0, .5, .59)).kosc("KrawG", "Gora", (0, .5, 0))
    m.kosc("Uszy", "Gora", (0, .5, 0)).kosc("Skobel", "Gora", (0, .74, -.60)).kosc("Zar", "Dol", (0, .475, 0), neon=True)
    def kula(x, y, z, r=10):
        return x * x + (y - 10) ** 2 + z * z < r * r
    def skorupa(x, y, z):
        if not kula(x, y, z) or (kula(x, y, z, 8) and 7 < y < 17):
            return None
        if kula(x, y, z, 9) and 6 < y < 18:
            return ZLOTY if y < 7 else CZEKO
        return CZERN if lata(x, y - 10, z) else BIALY
    m.bryla("Dol", skorupa, -10, 10, 0, 10, -10, 10).bryla("Gora", skorupa, -10, 10, 10, 20, -10, 10)
    for k, y, d in (("Dol", 9, 1), ("Gora", 10, -1)):  # brzegi połówek od środka są złote, a nie w łaty
        for p in m.pola[k]:
            if p[1] == y:
                m.sciany[k][p, (0, d, 0)] = ZLOTY
    def pas(x, y, z):
        return ZLOTY if x * x + z * z < 128 and not kula(x, 9.5, z) else None
    m.bryla("KrawD", pas, -12, 12, 8, 10, -12, 12).pudlo("KrawD", (ZLOTY, 3), -2, 2, 8, 10, 11, 13)
    m.bryla("KrawG", pas, -12, 12, 10, 12, -12, 12).pudlo("KrawG", (ZLOTY, 3), -2, 2, 10, 12, 11, 13)
    for a, b, c, d in ((3, 8, 16, 19), (4, 8, 19, 21), (5, 7, 21, 22)):
        for q in ((a, b), (-b, -a)):
            m.bryla("Uszy", lambda x, y, z: None if kula(x, y, z, 9) else CZERN, q[0], q[1], c, d, -2, 1)
    for u in (-7, 4):
        m.obraz("Uszy", "przod", u, 20, [".r.", "rrr", "rrr"], {"r": "FF7CAC"})
    def osmiokat(r, b):  # kwadrat bez narożnych kostek
        return lambda x, y, z: b if max(abs(x), abs(y - 10)) < r and abs(x) + abs(y - 10) < 2 * r - 1 else None
    m.bryla("Skobel", osmiokat(4, CZEKO), -5, 5, 5, 15, -13, -11).bryla("Skobel", osmiokat(3, ZLOTY), -5, 5, 5, 15, -14, -13)
    m.naklejka("Skobel", "przod", -2.66, 11.7, -14, ["....kk..kk....", "....kk..kk....", "kk..kk..kk..kk", "kk..........kk", "kk...kkkk...kk", "....kkkkkk....", "...kkkkkkkk...", "..kkkkkkkkkk..", "...kkkkkkkk..."], {"k": (CZEKO, 3)}, .38)
    m.bryla("Zar", lambda x, y, z: "FFFFFF" if x * x + z * z < 64 else None, -8, 8, 9, 10, -8, 8)
    return m.zwierzak("kapsula", wys=1.1, r=.6, zakres=1.3)


def orb():
    """Kula, Blik (jasne kostki u góry z lewej patrzącego) i Lapka. Scena daje im Neon i barwę klasy, więc tu są tylko odcienie bieli."""
    m = Woksele(1 / 14, wierzch=-.5, spod=.5, brzeg=0)
    for k in ("Kula", "Blik", "Lapka"):
        m.kosc(k, "", (0, .5, 0), stale=True)
    B = rampa("ffffff f0f0f0 dcdcdc c2c2c2 a6a6a6 8c8c8c")
    r = 7
    m.bryla("Kula", lambda x, y, z: (B, 1 + round(1.6 - (.45 * x + .75 * (y - 7) - .4 * z) / r * 1.6)) if x * x + (y - 7) ** 2 + z * z < r * r else None, -7, 7, 0, 14, -7, 7)
    def przod(x, y):
        return min(q[2] for q in m.pola["Kula"] if q[0] == x and q[1] == y)
    for x, y in ((3, 11), (2, 11), (4, 10), (3, 10), (4, 9)):
        m.pudlo("Blik", "FFFFFF", x, x + 1, y, y + 1, przod(x, y) - 1, przod(x, y))
    for i, w in enumerate(LAPA):
        for j, c in enumerate(w):
            if c == "b":
                m.pudlo("Lapka", "FFFFFF", j - 5, j - 4, 10 - i, 11 - i, -8, przod(j - 5, 10 - i))
    return m.zwierzak("orb", wys=1, r=.51, zakres=1.3)


def znak():
    m = Woksele(.1, wierzch=-1, spod=1.5, brzeg=0)
    m.kosc("Znak", "", (0, .5, 0)).kosc("Glowa", "Znak", (0, .5, 0)).kosc("Tulow", "Znak", (0, .5, 0))
    for i, w in enumerate((".####.", "##..##", "##..##", "....##", "...###", "..###.", "..##..", "......", "..##..", "..##..")):
        for j, c in enumerate(w):
            if c == "#":  # patrzący na przód ma −X po prawej
                m.pudlo("Znak", (rampa("ffffff fafafe eeeef6 d4d4e4 b8b8d0 9c9cb8"), 1), 2 - j, 3 - j, 9 - i, 10 - i, -1, 1)
    return m.zwierzak("znak", wys=1, r=.3)


WSZYSTKIE = {"sfinks": sfinks, "mis": mis, "chomik": chomik, "owca": owca, "smoczek": smoczek, "kapsula": kapsula, "orb": orb, "znak": znak}
if __name__ == "__main__":
    for n in sys.argv[1:] or WSZYSTKIE:
        print(n, WSZYSTKIE[n](), "trójkątów")
