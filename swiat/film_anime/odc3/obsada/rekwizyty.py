# -*- coding: utf-8 -*-
"""Rekwizyty odcinka 3. python -B swiat/film_anime/odc3/obsada/rekwizyty.py [id …] → pliki .luau obok. Wymiary w studach, przód −Z, spód na y = 0, chyba że napisano inaczej.
formularz: kartka 1,9 × 2,7, stoi na dolnej krawędzi. Kości: Kartka (dół), KartkaG (górna połowa, zgina się na zawiasie 1,35), Odrzucone (czerwone REJECTED), Przyjete (zielone APPROVED).
tablica_lapek: kartka 2,6 × 1,7 z siedmioma łapkami. Kości: Kartka, Lapka1 … Lapka6 (zielone), LapkaMala (szara), każda ze stawem w swoim środku.
pieczatka: staw w środku uchwytu, stempluje w dół; stopka 0,60 pod stawem. Kości: Pieczatka, StopkaC (czerwona), StopkaZ (zielona).
szalik_zlozony i koszulka_zlozona: 1,0 × 0,35 × 0,8.
koszulka_11 (biała mistrzów), koszulka_11c (czerwona 11), koszulka_2 i na stertę 1, 4, 5, 6, 8, 10: wiszą trzymane za ramiona, staw na linii ramion pośrodku; kość KoszulkaD to dolna połowa (staw 1,1 niżej), numer z przodu i z tyłu.
puchar: 9 studów. zegar_sloneczny: słupek 1,6 i tarcza o promieniu 1,0; kości Tarcza (góra–dół −40 pokazuje ją do przodu) i Cien (lewo–prawo kręci cieniem)."""
import sys
from pomoc3 import *  # noqa: F401,F403

PAPIER, PAPIER_C, PAPIER_L, TUSZ = "FFF9EA", "EFE4CC", "E3D6BC", "3A3357"
ZIEL, ZIEL_C, ZIEL_J, CZER, CZER_C, SZARY, SZARY_C = "3DB574", "237A4E", "BFEFD2", "E8304E", "B01A38", "A9A6B8", "7D7A90"
NAGL, NAGL_C = "2F7F68", "1F5B4B"
ZLOTO, ZLOTO_C, ZLOTO_J, ZLOTO_B = "FFC636", "E8981C", "FFE07A", "FFF4C4"
MSC_CZ, MSC_CZ_C, MSC_CZ_J = "E0263E", "AE1730", "FF5468"  # czerwień drużyny
MSC_B, MSC_B_C, GRANAT = "FFFDF8", "DAD6EE", "2A2F78"

CZCIONKA = {
    "0": ".XXX. X...X X..XX X.X.X XX..X X...X .XXX.", "1": "..X.. .XX.. ..X.. ..X.. ..X.. ..X.. .XXX.", "2": ".XXX. X...X ....X ..XX. .X... X.... XXXXX", "3": "XXXX. ....X ....X .XXX. ....X ....X XXXX.",
    "4": "X..X. X..X. X..X. XXXXX ...X. ...X. ...X.", "5": "XXXXX X.... XXXX. ....X ....X X...X .XXX.", "6": ".XXX. X.... X.... XXXX. X...X X...X .XXX.", "7": "XXXXX ....X ...X. ..X.. ..X.. .X... .X...",
    "8": ".XXX. X...X X...X .XXX. X...X X...X .XXX.", "9": ".XXX. X...X X...X .XXXX ....X ....X .XXX.", ":": "..... ..X.. ..X.. ..... ..X.. ..X.. .....", " ": "..... ..... ..... ..... ..... ..... .....", ".": "..... ..... ..... ..... ..... .XX.. .XX..",
    "A": ".XXX. X...X X...X XXXXX X...X X...X X...X", "B": "XXXX. X...X X...X XXXX. X...X X...X XXXX.", "C": ".XXX. X...X X.... X.... X.... X...X .XXX.", "D": "XXXX. X...X X...X X...X X...X X...X XXXX.",
    "E": "XXXXX X.... X.... XXXX. X.... X.... XXXXX", "F": "XXXXX X.... X.... XXXX. X.... X.... X....", "G": ".XXX. X.... X.... X..XX X...X X...X .XXX.", "I": ".XXX. ..X.. ..X.. ..X.. ..X.. ..X.. .XXX.",
    "J": "..XXX ...X. ...X. ...X. ...X. X..X. .XX..", "L": "X.... X.... X.... X.... X.... X.... XXXXX", "M": "X...X XX.XX X.X.X X.X.X X...X X...X X...X", "N": "X...X XX..X XX..X X.X.X X..XX X..XX X...X",
    "O": ".XXX. X...X X...X X...X X...X X...X .XXX.", "P": "XXXX. X...X X...X XXXX. X.... X.... X....", "R": "XXXX. X...X X...X XXXX. X.X.. X..X. X...X", "S": ".XXXX X.... X.... .XXX. ....X ....X XXXX.",
    "T": "XXXXX ..X.. ..X.. ..X.. ..X.. ..X.. ..X..", "U": "X...X X...X X...X X...X X...X X...X .XXX.", "V": "X...X X...X X...X X...X X...X .X.X. ..X..", "W": "X...X X...X X...X X.X.X X.X.X XX.XX X...X",
    "X": "X...X X...X .X.X. ..X.. .X.X. X...X X...X", "Y": "X...X X...X .X.X. ..X.. ..X.. ..X.. ..X..",
}
# numery na koszulkach: grubsze, 6 × 9
NUMER = {
    "0": "XXXXXX XXXXXX XX..XX XX..XX XX..XX XX..XX XX..XX XXXXXX XXXXXX", "1": ".XXX.. XXXX.. XXXX.. ..XX.. ..XX.. ..XX.. ..XX.. XXXXXX XXXXXX", "2": "XXXXXX XXXXXX ....XX ....XX XXXXXX XX.... XX.... XXXXXX XXXXXX",
    "4": "XX..XX XX..XX XX..XX XX..XX XXXXXX XXXXXX ....XX ....XX ....XX", "5": "XXXXXX XXXXXX XX.... XXXXXX XXXXXX ....XX ....XX XXXXXX XXXXXX", "6": "XXXXXX XXXXXX XX.... XX.... XXXXXX XX..XX XX..XX XXXXXX XXXXXX",
    "8": "XXXXXX XXXXXX XX..XX XX..XX XXXXXX XX..XX XX..XX XXXXXX XXXXXX",
}


def napis(p, t, x, y, q, barwa, zbior=CZCIONKA, odst=1):
    """napis na płótnie: x lewy brzeg (patrzącego), y dół, q bok piksela; → prawy brzeg"""
    for c in t:
        w = zbior[c].split()
        for j, r in enumerate(w):
            i = 0
            while i < len(r):
                k = i
                while k < len(r) and r[k] == "X":
                    k += 1
                if k > i:
                    p.maluj(barwa, p.pas(y + (len(w) - 1 - j) * q, y + (len(w) - j) * q, x + i * q, x + k * q))
                i = max(k, i + 1)
        x += (len(w[0]) + odst) * q
    return x - odst * q


def szer(t, q, zbior=CZCIONKA, odst=1):
    return sum(len(zbior[c].split()[0]) + odst for c in t) * q - odst * q


def lapka(m, k, barwa, x, y, z, r, n=14):
    """odcisk łapy z gładkich elips: poduszka i cztery palce"""
    krazek(m, k, barwa, x, y - .32 * r, z, .74 * r, .60 * r, n=n)
    for dx, dy, a, b in ((-.80, .34, .25, .33), (-.29, .78, .26, .35), (.29, .78, .26, .35), (.80, .34, .25, .33)):
        krazek(m, k, barwa, x + dx * r, y + dy * r, z, a * r, b * r, n=max(8, n - 4))


def kartka(m, k, x0, x1, y0, y1, gr=.8, przod=PAPIER, tyl=PAPIER_C, z=0):
    m.wielokat(k, [(x0, y0, z - gr / 2), (x1, y0, z - gr / 2), (x1, y1, z - gr / 2), (x0, y1, z - gr / 2)], przod, (0, 0, -1))
    m.wielokat(k, [(x0, y0, z + gr / 2), (x1, y0, z + gr / 2), (x1, y1, z + gr / 2), (x0, y1, z + gr / 2)], tyl, (0, 0, 1))
    for a, b, n in (((x0, y0), (x1, y0), (0, -1, 0)), ((x0, y1), (x1, y1), (0, 1, 0)), ((x0, y0), (x0, y1), (-1, 0, 0)), ((x1, y0), (x1, y1), (1, 0, 0))):
        m.wielokat(k, [(a[0], a[1], z - gr / 2), (b[0], b[1], z - gr / 2), (b[0], b[1], z + gr / 2), (a[0], a[1], z + gr / 2)], PAPIER_L, n)


def zdjecie(m, k, x0, y0, bok, z):
    """zdjęcie małego (zdjecie_malego.png, 30 × 30) z lewym dolnym rogiem w (x0, y0) patrzącego"""
    from PIL import Image
    a = np.array(Image.open(os.path.join(TU3, "zdjecie_malego.png")).convert("RGB"))
    barwy, nr = np.unique(a.reshape(-1, 3), axis=0, return_inverse=True)
    nr = nr.reshape(a.shape[:2]) + 1
    q = bok / a.shape[1]
    for i0, i1, j0, j1, b in prostokaty(nr):
        # i: kolumny od lewej patrzącego, j: wiersze od góry
        xa, xb, ya, yb = -(x0 + i0 * q), -(x0 + i1 * q), y0 + bok - j1 * q, y0 + bok - j0 * q
        m.wielokat(k, [(xa, ya, z), (xb, ya, z), (xb, yb, z), (xa, yb, z)], "%02X%02X%02X" % tuple(barwy[b - 1]), (0, 0, -1))


def kotwice(m, k, x0, x1, y0, y1, z=0.0):
    """dwa trójkąciki mniejsze od piksela w rogach kartki: rysownik cieniuje część według jej pudła, więc odcisk i łapki dostają to samo światło co cała kartka"""
    for x, y, s in ((x0, y0, 1), (x1, y1, -1)):
        m.wielokat(k, [(x, y, z), (x + .06 * s, y, z), (x, y + .06 * s, z)], PAPIER_C, (0, 0, -1))


def odcisk(m, k, t, barwa, sr, kat, z, qx=.62, qy=.98, gr=.15):
    """odcisk pieczątki: gruba podwójna ramka i tłuste, wysokie litery, w paru miejscach niedobite; wokół kreski jasna obwódka, żeby czytało się go na druczku"""
    w, h = szer(t, qx) / 2, 3.5 * qy
    X, Y = w + 2.6, h + 2.2
    p = Plotno(.155, -X - .6, X + .6, -Y - .6, Y + .6)

    def litery(b, d):
        x = -w
        for c in t:
            for j, r in enumerate(CZCIONKA[c].split()):
                for i, q in enumerate(r):
                    if q == "X":
                        p.maluj(b, p.pas(h - (j + 1) * qy - d, h - j * qy + d, x + i * qx - d, x + (i + 1) * qx + d))
            x += 6 * qx
    ramka = lambda d, g: p.pas(-Y + d, Y - d, -X + d, X - d) & ~p.pas(-Y + d + g, Y - d - g, -X + d + g, X - d - g)
    p.maluj(PAPIER, ramka(-.35, 1.7)).maluj(barwa, ramka(0, .95)).maluj(barwa, ramka(1.35, .32))
    litery(PAPIER, gr + .32); litery(barwa, gr)
    rng = np.random.default_rng(len(t) + ord(t[0]))
    p.usun((rng.random(p.X.shape) < .035) & ((np.abs(p.Y) > h + .4) | (rng.random(p.X.shape) < .3)))
    m.kosc(k, "Kartka", (sr[0] * m.krok, sr[1] * m.krok, z * m.krok))
    kk = len(m.wiel[k])
    m.naklej(k, p, 0, odsun=0)
    c, d = math.cos(math.radians(kat)), math.sin(math.radians(kat))  # obrót na miejscu, nie przez m.obroc: on obróciłby też kotwice
    m.wiel[k][kk:] = [([np.array([v[0] * c - v[1] * d + sr[0], v[0] * d + v[1] * c + sr[1], z]) for v in r], n, b) for r, n, b in m.wiel[k][kk:]]
    kotwice(m, k, -19, 19, 0, 27)


def formularz():
    m = Aktor(.05, wierzch=0, spod=0, bok=0)
    m.kosc("Kartka", "", (0, 0, 0)).kosc("KartkaG", "Kartka", (0, 27 * .05, 0))
    kartka(m, "Kartka", -19, 19, 0, 27); kartka(m, "KartkaG", -19, 19, 27, 54)
    z = -.4
    p = Plotno(.5, -19, 19, 27, 54)
    p.maluj(NAGL, p.pas(y0=46.5)).maluj(NAGL_C, p.pas(46.5, 47.5))
    napis(p, "ANIMAL CUP", -szer("ANIMAL CUP", .5) / 2 + 2.4, 48.5, .5, PAPIER)
    p.maluj(TUSZ, p.pas(27.5, 45, -17, .5)).maluj(PAPIER, p.pas(28, 44.5, -16.5, 0))  # ramka zdjęcia
    for i, (a, b) in enumerate(((3, 16.5), (3, 13), (3, 15), (3, 10))):  # linijki druczku
        p.maluj("B9AFCB", p.pas(42 - i * 3.4, 43 - i * 3.4, a, b))
    p.maluj(TUSZ, p.pas(27.5, 28, 3, 16.5))
    m.naklej("KartkaG", p, z, odsun=.05)
    lapka(m, "KartkaG", PAPIER, 15.6, 50.4, z - .1, 2.4)
    zdjecie(m, "KartkaG", -16, 28.5, 15.5, z - .12)
    p = Plotno(.5, -19, 19, 0, 27)
    for y, t, w, x, b in ((16.5, "NAME:", "TWO", -1.0, TUSZ), (5.5, "POWER:", "2", 3.0, CZER)):  # „TWO” kończy się przed brzegiem kartki: obwódka światła zjadała literę O
        napis(p, t, -16.5, y + 1.5, .5, "8A80A6")
        napis(p, w, x, y, 1.0, b)
        p.maluj("CFC4DA", p.pas(y - 1.5, y - 1.0, -16.5, 16.5))
    p.maluj("E3D6BC", p.pas(1.5, 2.5, -16.5, 4)).maluj("E3D6BC", p.pas(1.5, 2.5, 6, 12))
    m.naklej("Kartka", p, z, odsun=.05)
    odcisk(m, "Odrzucone", "REJECTED", "D8203F", (0, 18.6), 12, -.62)
    odcisk(m, "Przyjete", "APPROVED", "169A54", (0, 9.4), -8, -.86)
    return m


def tablica_lapek():
    m = Aktor(.05, wierzch=0, spod=0, bok=0)
    m.kosc("Kartka", "", (0, 0, 0))
    kartka(m, "Kartka", -26, 26, 0, 34)
    p = Plotno(.5, -26, 26, 0, 34)
    p.maluj(NAGL, p.pas(y0=28.5)).maluj(NAGL_C, p.pas(28.5, 29.3))
    napis(p, "TEAM", -szer("TEAM", .5) / 2, 30.0, .5, PAPIER)
    m.naklej("Kartka", p, -.4, odsun=.05)
    miejsca = [(-18.3, 20.6), (-6.1, 20.6), (6.1, 20.6), (18.3, 20.6), (-13, 8.2), (0, 8.2)]
    for i, (x, y) in enumerate(miejsca):  # x patrzącego
        k = "Lapka%d" % (i + 1)
        m.kosc(k, "Kartka", (-x * .05, y * .05, -.03))
        krazek(m, k, ZIEL_J, -x, y, -.6, 5.6, 5.6, n=20)
        lapka(m, k, ZIEL, -x, y + .2, -.7, 4.3)
        kotwice(m, k, -26, 26, 0, 34)
    m.kosc("LapkaMala", "Kartka", (-13 * .05, 7.4 * .05, -.03))
    krazek(m, "LapkaMala", "E6E2EC", -13, 7.4, -.6, 3.5, 3.5, n=18)
    lapka(m, "LapkaMala", SZARY, -13, 7.5, -.7, 2.6)
    kotwice(m, "LapkaMala", -26, 26, 0, 34)
    return m


def pieczatka():
    m = Aktor(.05, wierzch=-.5, spod=.8, bok=.14)
    m.kosc("Pieczatka", "", (0, 0, 0)).kosc("StopkaC", "Pieczatka", (0, -.55, 0)).kosc("StopkaZ", "Pieczatka", (0, -.55, 0))
    DR, DR_C, DR_J = "A8602F", "7A4320", "D08A50"
    m.obrotowa("Pieczatka", lambda i, j: (ZLOTO_C, ZLOTO, DR_C, DR, DR, DR, DR_J, DR_J, DR_J)[min(j, 8)], [(-6.6, 3.2), (-5.4, 3.2), (-5.0, 2.2), (-2.5, 1.9), (0, 2.1), (2.6, 2.9), (4.8, 3.9), (7.2, 3.9), (8.8, 2.6), (9.4, .8)], boki=12)
    m.sciete("Pieczatka", lambda x, y, z: DR_C if y < -9.2 else DR, [(-10.4, 9.0, 6.4, 1.4), (-9.0, 9.2, 6.6, 1.5), (-7.2, 8.0, 5.6, 1.5), (-6.4, 5.0, 4.0, 1.4)])
    for k, b, bc in (("StopkaC", CZER, CZER_C), ("StopkaZ", ZIEL, ZIEL_C)):
        m.sciete(k, b, [(-12.0, 8.4, 5.8, 1.2), (-10.3, 8.6, 6.0, 1.3)], wieka="d")
        for a, c, r1, r2 in ((0, 1.3, 2.9, 2.3), (-3.0, -1.4, 1.0, 1.3), (-1.1, -3.0, 1.0, 1.35), (1.1, -3.0, 1.0, 1.35), (3.0, -1.4, 1.0, 1.3)):  # łapka wypukła na spodzie
            m.wielokat(k, [(a + r1 * math.cos(t), -12.15, c + r2 * math.sin(t)) for t in np.arange(12) / 12 * math.tau], bc, (0, -1, 0))
    return m


SZ, SZ_C, SZ_J, SZ_Z = "CE263C", "A41A32", "DE2A3E", "F2B544"  # szalik małego (pisklak.py)


def szalik_zlozony():
    """trzy warstwy pulchnej włóczki, zagięcie z przodu po lewej, frędzle z prawej"""
    m = Aktor(.05, wierzch=-.45, spod=.8, bok=.14)
    m.kosc("Szalik", "", (0, 0, 0))
    osm = [(1, .45), (.62, .9), (-.62, .9), (-1, .45), (-1, -.45), (-.62, -.9), (.62, -.9), (1, -.45)]
    for w in range(3):
        y = 1.2 + 2.25 * w
        dl = 9.4 - .35 * w
        for i in range(5):  # pięć grubych rzędów splotu wszerz
            zz = -6.4 + 3.2 * i
            b = SZ_Z if i == 1 and w == 2 else (SZ, SZ_J, SZ_C)[(i + w) % 3]
            m.rura("Szalik", b, [(-dl, y, zz), (-dl * .33, y + .12, zz), (dl * .33, y - .05, zz), (dl, y, zz)], [(1.72, 1.32)] * 4, ksztalt=osm, gora=(0, 0, 1))
        if w < 2:  # zagięcie łączy warstwy: raz z lewej, raz z prawej
            s = -1 if w else 1
            for i in range(5):
                zz = -6.4 + 3.2 * i
                m.rura("Szalik", (SZ_C, SZ, SZ_J)[(i + w) % 3], [(s * (dl - .3), y, zz), (s * (dl + 1.1), y + .5, zz), (s * (dl + 1.1), y + 1.75, zz), (s * (dl - .3), y + 2.25, zz)], [(1.66, 1.1)] * 4, ksztalt=osm, gora=(0, 0, 1))
    for i in range(8):  # frędzle zwisają z wierzchniej warstwy na lewy bok patrzącego
        zz = -7.0 + 2.0 * i
        m.rura("Szalik", (SZ_J, SZ, SZ_Z)[i % 3], [(9.0, 5.7, zz), (10.6, 5.4, zz), (11.3, 4.0, zz + .2), (11.4, 2.2 + .5 * (i % 2), zz)], [.62, .7, .62, .35], boki=6)
    return m


def koszulka_zlozona():
    m = Aktor(.05, wierzch=-.2, spod=.7, bok=.1)
    m.kosc("Koszulka", "", (0, 0, 0))
    for w in range(3):  # trzy warstwy z zaokrąglonym zagięciem od przodu
        y, r = 1.15 + 2.1 * w, 1.05
        pr = [(-7.8 + .25 * w, y - r), (-8.7 + .25 * w, y - r * .5), (-8.7 + .25 * w, y + r * .5), (-7.8 + .25 * w, y + r), (7.6, y + r), (7.6, y - r)]
        X = 9.8 - .2 * w
        for a, b in zip(pr, pr[1:] + pr[:1]):
            n = np.array([0, (a[1] + b[1]) / 2 - y, (a[0] + b[0]) / 2]) if abs(a[0] - b[0]) < 5 else np.array([0, (a[1] + b[1]) / 2 - y, 0])
            m.sciana("Koszulka", [(-X, a[1], a[0]), (X, a[1], a[0]), (X, b[1], b[0]), (-X, b[1], b[0])], MSC_B if w % 2 == 0 else MSC_B_C, n=n)
        for s in (-1, 1):
            m.wielokat("Koszulka", [(s * X, b, a) for a, b in pr], MSC_B_C, (s, 0, 0))
    y = 1.15 + 4.2 + 1.05
    for x0 in (-6.6, .6):  # granatowa 11 na wierzchu, dołem do widza
        for j, r in enumerate(NUMER["1"].split()):
            for i, c in enumerate(r):
                if c == "X":
                    a, zz = -(x0 + i), 4.6 - j * 1.15
                    m.wielokat("Koszulka", [(a, y + .06, zz), (a - 1, y + .06, zz), (a - 1, y + .06, zz - 1.15), (a, y + .06, zz - 1.15)], GRANAT, (0, 1, 0))
    m.rura("Koszulka", GRANAT, [(-3.4, y + .1, 6.9), (-1.8, y + .5, 5.9), (1.8, y + .5, 5.9), (3.4, y + .1, 6.9)], [.6, .75, .75, .6], boki=6)
    return m


def koszulka(nr, tlo, tlo_c, cyfra, lam):
    """wisi od ramion: staw na linii ramion; dwie płaty z lekkim wybrzuszeniem i rękawkami"""
    m = Aktor(.05, wierzch=-.2, spod=.7, bok=.1)
    m.kosc("Koszulka", "", (0, 0, 0)).kosc("KoszulkaD", "Koszulka", (0, -22 * .05, 0))
    G = lambda x, y: 1.5 + 1.2 * max(0, 1 - (x / 18) ** 2)  # pół grubości
    X = [-17, -9, 0, 9, 17]
    for k, Y in (("Koszulka", [0, -4, -12, -22]), ("KoszulkaD", [-22, -34, -43.5, -45])):
        for y1, y0 in zip(Y, Y[1:]):
            for a, b in zip(X, X[1:]):
                for s in (-1, 1):
                    g1 = .3 if y1 == 0 else 1
                    q = [np.array([x, y, s * G(x, y) * (g if y == 0 else 1)]) for x, y, g in ((a, y0, 1), (b, y0, 1), (b, y1, g1), (a, y1, g1))]
                    if y1 == 0:  # wycięcie na szyję i spadek ramion
                        for v in (q[2], q[3]):
                            v[1] = -2.6 if v[0] == 0 else -.4 if abs(v[0]) == 9 else -2.2
                    barwa = lam if y0 == -45 else tlo
                    m.sciana(k, [q[0], q[1], q[2]], barwa, n=(0, 0, s)).sciana(k, [q[0], q[2], q[3]], barwa, n=(0, 0, s))
        for s in (-1, 1):  # boki
            for y1, y0 in zip(Y, Y[1:]):
                yy = -2.2 if y1 == 0 else y1
                m.sciana(k, [(s * 17, y0, -G(17, 0)), (s * 17, y0, G(17, 0)), (s * 17, yy, G(17, 0)), (s * 17, yy, -G(17, 0))], tlo_c, n=(s, 0, 0))
    for a, b in zip(X, X[1:]):  # zakładka pod szwem, żeby nic nie prześwitywało
        for s in (-1, 1):
            m.sciana("KoszulkaD", [(a, -23, s * G(a, 0) * .94), (b, -23, s * G(b, 0) * .94), (b, -20.6, s * G(b, 0) * .94), (a, -20.6, s * G(a, 0) * .94)], tlo, n=(0, 0, s))
    m.wielokat("KoszulkaD", [(x, -45, s * G(x, 0)) for s, xs in ((-1, X), (1, X[::-1])) for x in xs], tlo_c, (0, -1, 0))
    for s in (-1, 1):  # rękawki
        m.rura("Koszulka", tlo, [(s * 14.5, -5.0, 0), (s * 18, -6.6, 0), (s * 25, -11.4, 0)], [(5.0, 1.9), (5.6, 2.2), (5.2, 2.3)], ksztalt=KS, gora=(0, 1, 0))
        m.rura("Koszulka", lam, [(s * 24.6, -11.1, 0), (s * 26.2, -12.2, 0)], [(5.35, 2.45), (5.3, 2.4)], ksztalt=KS, gora=(0, 1, 0))
    m.rura("Koszulka", lam, [(-8.6, .2, 0), (-5.0, -1.6, -1.6), (0, -3.0, -2.3), (5.0, -1.6, -1.6), (8.6, .2, 0), (5, .4, 1.6), (0, .2, 2.0), (-5, .4, 1.6)], .85, boki=6, zamknij=True)
    q = 2.5 if len(nr) == 1 else 2.05
    w = szer(nr, q, NUMER)
    for s in (-1, 1):  # przód i tył
        x = -w / 2
        for c in nr:
            for j, r in enumerate(NUMER[c].split()):
                for i, zn in enumerate(r):
                    if zn == "X":
                        ya, yb = -10.0 - (j + 1) * q, -10.0 - j * q
                        for y0, y1, k in ((ya, min(yb, -22), "KoszulkaD"), (max(ya, -22), yb, "Koszulka")):
                            if y1 - y0 > .01:
                                a, b = -s * -(x + i * q), -s * -(x + (i + 1) * q)
                                m.wielokat(k, [(a, y0, s * (G(a, 0) + .14)), (b, y0, s * (G(b, 0) + .14)), (b, y1, s * (G(b, 0) + .14)), (a, y1, s * (G(a, 0) + .14))], cyfra, (0, 0, s))
            x += (len(NUMER[c].split()[0]) + 1) * q
    return m


def puchar():
    m = Aktor(.1071, wierzch=-.55, spod=.9, bok=.14)
    m.kosc("Puchar", "", (0, 0, 0))
    m.sciete("Puchar", lambda x, y, z: "4A3468" if y < 11 else "5D4480", [(0, 15, 15, 5), (9.5, 14.4, 14.4, 4.8), (11.5, 12.6, 12.6, 4.2), (13, 9.6, 9.6, 3.2)])
    pr = [(12.6, 8.4), (14.4, 8.4), (16, 6.0), (20, 3.6), (24, 3.0), (25.4, 4.4), (27, 4.4), (28.6, 3.2), (32, 5.2), (37, 11.0), (44, 16.0), (54, 19.0), (66, 20.4), (78, 21.0), (80.5, 22.4), (83, 22.4), (84, 21.2)]
    pas = lambda i, j: (ZLOTO_C, ZLOTO_J, ZLOTO, ZLOTO_C, ZLOTO_J, ZLOTO, ZLOTO_C, ZLOTO, ZLOTO_C, ZLOTO, ZLOTO, ZLOTO, ZLOTO, ZLOTO_J, ZLOTO, ZLOTO_J)[min(j, 15)] if (i + 1) % 8 else ZLOTO_J
    m.obrotowa("Puchar", pas, pr, boki=24, wieka="d")
    N = 24
    R = lambda r, y: [np.array([r * math.sin(math.tau * (i + .5) / N), y, -r * math.cos(math.tau * (i + .5) / N)]) for i in range(N + 1)]
    for (r0, y0), (r1, y1), b in (((21.2, 84), (19.6, 82.5), ZLOTO_J), ((19.6, 82.5), (18.6, 66), ZLOTO_C), ((18.6, 66), (15, 48), "C47A12"), ((15, 48), (.05, 40), "A8620C")):  # wnętrze
        A, B = R(r0, y0), R(r1, y1)
        for i in range(N):
            c = (A[i] + A[i + 1]) / 2
            m.sciana("Puchar", [A[i], A[i + 1], B[i + 1]], b, n=(-c[0], 6, -c[2])).sciana("Puchar", [A[i], B[i + 1], B[i]], b, n=(-c[0], 6, -c[2]))
    for s in (-1, 1):  # ucha
        m.rura("Puchar", ZLOTO, krzywa([(s * 19.4, 74, 0), (s * 29, 77, 0), (s * 35, 68, 0), (s * 32, 54, 0), (s * 22, 45, 0), (s * 15.5, 44, 0)], 12), [2.6, 2.7, 2.8, 2.8, 2.7, 2.6, 2.6, 2.5, 2.4, 2.3, 2.3, 2.4, 2.6], boki=8)
    # tarcza z jedynką
    z = -20.9
    krazek(m, "Puchar", ZLOTO_B, 0, 63, z - .3, 11.4, 11.4, n=24); krazek(m, "Puchar", ZLOTO_C, 0, 63, z - .5, 10.0, 10.0, n=24)
    for j, r in enumerate(NUMER["1"].split()):
        for i, c in enumerate(r):
            if c == "X":
                a, b, q = -(-4.6 + i * 1.55), 70 - j * 1.55, 1.55
                m.wielokat("Puchar", [(a, b - q, z - .8), (a - q, b - q, z - .8), (a - q, b, z - .8), (a, b, z - .8)], ZLOTO_B, (0, 0, -1))
    return m


def zegar_sloneczny():
    m = Aktor(.1, wierzch=-.4, spod=.8, bok=.14)
    KAM, KAM_C, KAM_J, SNIEG = "8F8FB0", "6E6C92", "B4B4D0", "FFFFFF"
    m.kosc("Slupek", "", (0, 0, 0)).kosc("Tarcza", "Slupek", (0, 1.72, 0)).kosc("Cien", "Tarcza", (0, 1.86, 0))
    m.sciete("Slupek", KAM_C, [(0, 6.4, 6.4, 1.6), (1.6, 6.4, 6.4, 1.6), (2.4, 5.4, 5.4, 1.4)])
    for i in range(4):
        y = 2.4 + 3.1 * i
        m.sciete("Slupek", (KAM, KAM_J)[i % 2], [(y, 3.9 - .12 * i, 3.9 - .12 * i, 1.1), (y + .3, 4.2 - .12 * i, 4.2 - .12 * i, 1.1), (y + 2.8, 4.2 - .12 * i, 4.2 - .12 * i, 1.1), (y + 3.1, 3.9 - .12 * i, 3.9 - .12 * i, 1.1)])
    m.sciete("Slupek", KAM_C, [(14.6, 3.8, 3.8, 1.0), (15.8, 6.0, 6.0, 1.6), (16.6, 6.0, 6.0, 1.6)])
    m.obrotowa("Tarcza", lambda i, j: (KAM_C, ZLOTO_C, ZLOTO, KAM_J)[min(j, 3)], [(16.6, 9.2), (17.2, 10.2), (18.2, 10.2), (18.5, 9.4)], boki=24)
    kr = lambda b, r, y: m.wielokat("Tarcza", [(r * math.cos(t), y, r * math.sin(t)) for t in np.arange(24) / 24 * math.tau], b, (0, 1, 0))
    kr("FFF3D8", 8.9, 18.56)
    for h in range(12):  # podziałka: co trzecia kreska gruba
        t = math.radians(h * 30)
        d, w = (2.4, .55) if h % 3 == 0 else (1.5, .32)
        a, b = np.array([math.sin(t), 0, -math.cos(t)]), np.array([math.cos(t), 0, math.sin(t)])
        m.wielokat("Tarcza", [tuple(a * r + b * u + np.array([0, 18.62, 0])) for r, u in ((8.3, -w), (8.3, w), (8.3 - d, w), (8.3 - d, -w))], TUSZ if h % 3 == 0 else "8A80A6", (0, 1, 0))
    for s in (-.45, .45):  # wskazówka: złoty trójkąt ze szczytem nad środkiem
        m.wielokat("Tarcza", [(s, 18.6, -4.6), (s, 18.6, 2.2), (s, 25.6, 2.2)], ZLOTO, (1 if s > 0 else -1, 0, 0))
    for a, b, n in (((18.6, -4.6), (25.6, 2.2), (0, 1, -1)), ((18.6, 2.2), (25.6, 2.2), (0, 0, 1))):
        m.wielokat("Tarcza", [(-.45, *a), (.45, *a), (.45, *b), (-.45, *b)], ZLOTO_J if n[1] else ZLOTO_C, n)
    m.wielokat("Cien", [(-.7, 18.7, .5), (.7, 18.7, .5), (.22, 18.7, -7.6), (-.22, 18.7, -7.6)], "4A3F78", (0, 1, 0))
    m.sciete("Slupek", SNIEG, [(2.3, 5.2, 5.2, 1.4), (3.0, 4.6, 4.6, 1.3)], wieka="g")  # śnieg na stopniu
    return m


WSZYSTKIE = {"formularz": formularz, "tablica_lapek": tablica_lapek, "pieczatka": pieczatka, "szalik_zlozony": szalik_zlozony, "koszulka_zlozona": koszulka_zlozona, "puchar": puchar, "zegar_sloneczny": zegar_sloneczny,
             "koszulka_11": lambda: koszulka("11", MSC_B, MSC_B_C, GRANAT, ZLOTO), "koszulka_11c": lambda: koszulka("11", MSC_CZ, MSC_CZ_C, "FFFFFF", MSC_CZ_C)}
for n_ in ("1", "2", "4", "5", "6", "8", "10"):
    WSZYSTKIE["koszulka_" + n_] = lambda n_=n_: koszulka(n_, MSC_CZ, MSC_CZ_C, "FFFFFF", MSC_CZ_C)

if __name__ == "__main__":
    for i_ in sys.argv[1:] or WSZYSTKIE:
        zapisz3(WSZYSTKIE[i_](), i_, kod="rekwizyty")
