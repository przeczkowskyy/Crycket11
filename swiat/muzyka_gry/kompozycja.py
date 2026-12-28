# -*- coding: utf-8 -*-
"""Muzyka gry „Score Anime Goals For Animals”: własna kompozycja na temat z filmów, „A D E F” i brakujące A.
Dwie formy: `plac` (sklepy i zagroda) i `boisko` (bieg z piłką). Forma mówi, co się dzieje takt po takcie; opis krainy (krainy.py) mówi, na czym i w jakiej skali. W refrenie boiska jest ta sama melodia, co w otwarciu filmu z odcinka 1 (A D E F | G F E F | E C D), ale tu wreszcie dochodzi do A."""
import zespol as Z

# ------------------------------------------------------------------ melodie i akordy (jeden bemol przy kluczu: B = b)
P_A1 = "A4:3 D5:3 E5:2 F5:6 .:2 | .:4 G5:2 F5:2 E5:3 D5:1 C5:3 .:1 | A4:3 C5:3 D5:2 E5:6 .:2 | .:4 F5:2 E5:2 D5:3 C5:1 A4:4 | B4:3 D5:3 F5:2 A5:7 .:1 | .:2 G5:2 A5:2 G5:2 E5:3 C5:4 .:1 | A4:3 C5:3 D5:2 F5:7 .:1 | .:16"
P_A2 = "A4:3 D5:3 E5:2 F5:4 E5:2 F5:2 | G5:6 F5:1 E5:1 F5:2 E5:2 C5:4 | A4:3 C5:3 D5:2 E5:6 .:2 | .:4 F5:2 G5:2 F5:3 E5:1 D5:3 .:1 | B4:3 D5:3 F5:2 A5:4 B5:4 | C6:6 B5:2 A5:3 G5:1 E5:4 | F5:3 G5:3 A5:2 A5:8 | .:16"
P_A3 = "A4:3 D5:3 E5:2 F5:6 .:2 | .:4 G5:2 F5:2 E5:3 D5:1 C5:3 .:1 | A4:3 C5:3 D5:2 E5:4 D5:2 E5:2 | F5:6 E5:1 D5:1 E5:2 D5:2 C5:2 A4:2 | B4:3 D5:3 F5:2 A5:6 .:2 | .:2 G5:2 A5:2 B5:2 C6:3 B5:1 A5:2 G5:2 | A5:3 G5:3 F5:2 F5:6 .:2 | .:16"
P_ODP = ".:16 | C5:2 E5:2 .:12 | .:16 | D5:2 A4:2 .:12 | .:16 | .:16 | .:16 | .:6 C5:2 D5:2 F5:2 D5:2 C5:2"  # koto odpowiada okarynie w jej pauzach
P_B = "A5:6 F5:2 A5:6 .:2 | G5:6 E5:2 G5:4 F5:2 E5:2 | F5:6 D5:2 E5:6 .:2 | E5b:6 C5:2 E5b:4 D5:2 C5:2 | D5:3 F5:3 A5:2 A5:6 .:2 | G5:6 E5:2 C5:3 D5:3 E5:2 | E5:6 G5:2 F5#:6 .:2 | .:2 B5:2 A5:2 G5:2 G5:3 E5:4 .:1"
P_RIFF = "D5:2! D5:1 C5:1 D5:2 A4:2 C5:2 D5:2 F5:2! D5:2 | G5:3! F5:1 D5:2 F5:2 .:8 | D5:2! D5:1 C5:1 D5:2 A4:2 C5:2 A4:2 G4:2! A4:2 | .:4 A4:1 A4:1 .:2 C5#:2 E5:2! .:4"
P_C = "A4:2 D5:2 E5:2 F5:2 A5:8 | .:4 B5:2 A5:2 F5:3 E5:1 D5:4 | B4:2 D5:2 F5:2 G5:2 A5:8 | .:4 G5:2 F5:2 E5:8 | A4:2 D5:2 E5:2 F5:2 A5:6 C6:2 | D6:6 C6:2 A5:4 F5:4 | G5:3 A5:3 G5:2 F5:4 D5:4 | .:4 E5:2 F5:2 G5:4 .:4"
P_ECHO = ".:16 | .:16 | .:16 | .:8 C5#:4, D5:2, E5:2, | .:16 | .:16 | .:16 | .:8 .:2 C5:2, E5:2, G5:2,"
AK_A1 = "B7 | Cs/C7 | A7 | D7 | G7 | Cs/C7 | F6 | F6"; AK_A2 = "B7 | C7 | A7 | D7 | G7 | C7 | F6 | F6"; AK_A3 = "B7 | Cs/C7 | A7 | D7 | G7 | C7 | F6 | F6/F7b7"
AK_P1 = "F6 | F6 | G7 | C7"; AK_B = "B7 | A7#3 | D7 | C7b3/F7b7 | B7 | C7 | A7/D7#3 | G7/C7"; AK_P2 = "D7 | G7 | D7 | A7#3"; AK_C = "D9 | B7 | G9 | As/A7#3 | D9 | B7 | G7 | Cs/C7"

B_A1 = "A4:3 D5:3 E5:2 F5:3 E5:1 D5:4 | .:2 F5:2 F5:2 E5:2 D5:3 C5:1 D5:2 B4:2 | A4:3 C5:3 D5:2 F5:3 D5:1 C5:4 | .:2 E5:2 E5:2 D5:2 C5:3 D5:1 E5:4 | A4:3 D5:3 E5:2 F5:3 G5:1 A5:4 | .:2 A5:2 B5:2 A5:2 G5:3 F5:1 D5:4 | E5:3 G5:3 F5:2 E5:3 C5:1 D5:4 | D5:6 .:10"
B_A2 = "A4:3 D5:3 E5:2 F5:3 E5:1 D5:4 | .:2 F5:2 F5:2 E5:2 D5:3 C5:1 D5:2 B4:2 | A4:3 C5:3 D5:2 F5:3 D5:1 C5:4 | .:2 E5:2 E5:2 D5:2 C5:3 D5:1 E5:4 | A4:3 D5:3 E5:2 F5:3 G5:1 A5:4 | .:2 A5:2 B5:2 A5:2 G5:3 F5:1 D5:4 | E5:3 G5:3 C6:2 B5:3 A5:1 G5:4 | A5:12 .:4"
B_R1 = "A4:4 D5:4 E5:4 F5:4 | G5:8 F5:2 E5:2 F5:4 | E5:8 C5:4 D5:4 | A4:4 D5:4 E5:4 F5:4 | G5:8 .:2 F5:2 G5:4 | G5:4 E5:4 F5:4 G5:4 | A5:12 .:4 | .:16"
B_R2 = "A4:4 D5:4 E5:4 F5:4 | G5:8 F5:2 E5:2 F5:4 | E5:8 C5:4 D5:4 | A4:4 D5:4 E5:4 F5:4 | G5:6 A5:2 B5:4 A5:4 | G5:4 E5:4 F5:4 G5:4 | A5:14 .:2 | .:16"
B_C = "A5:10 G5:2 F5:4 | D5:12 .:4 | C5:6 D5:2 F5:4 G5:4 | E5:12 .:4 | A5:10 C6:2 A5:4 | F5:12 .:4 | B5:6 A5:2 G5:4 F5:4 | E5:8 .:8"
AK_W = "D5 | D5 | B7 | C7"; AK_Z = "D7 | B5 | F6 | C7 | D7 | B5 | C7 | D7"; AK_Z2 = "D7 | B5 | F6 | C7 | D7 | B5 | C7 | As/A7#3"; AK_K = "D5 | D5 | B7 | C7"; AK_R = "B7 | C7/Cs | A7 | D7 | G7 | C7/Cs | F6 | F6"; AK_CB = "D9 | B7 | F6 | C7 | D9 | B7 | G7 | As/A7#3"; AK_K2 = "D7 | G7 | D7 | A7#3"; AK_KON = "D7 | B7 | C7 | C7"


class Gra:  # utwór razem z opisem krainy: role zamiast nazw instrumentów
    def __init__(s, K, takty, ziarno): s.K, s.u = K, Z.Utwor(K["bpm"], takty, K.get("hust", 0.5), ziarno); s.gl = {}

    def ak(s, zapis, takt): return [(16 * takt + k, d, kl, q) for k, d, kl, q in Z.takty(zapis, s.K["skala"])]

    def mel(s, rola, zapis, takt, db=0.0, oktawa=0, gr="melodia", **k):  # rola z opisu krainy: (instrument, dB, panorama, pogłos)
        kto, d, pan, sala = s.K["role"][rola]; s.u.linia(kto, Z.nuty(zapis, s.K["skala"], takt), db + d, oktawa, gr=gr, **{"pan": pan, "sala": sala, **k})

    def bas(s, AK, wzor, db=0.0, dlugo=0.85):  # R podstawa, 5 kwinta, 8 oktawa, 3 tercja, 7 septyma; nuta trwa do następnej
        w = wzor.replace(" ", "")
        for k, d, kl, _ in AK:
            t0 = int(k // 16) * 16; M = [(j, w[(int(k // 16) * 16 + j) % len(w)]) for j in range(int(k - t0), int(k - t0 + d))]; M = [(j, z) for j, z in M if z != "."]; pod = Z.basu(kl[0], *s.K.get("bas_zakres", (33, 45)))
            if M and M[0][0] > k - t0 and d < 16: M[0] = (int(k - t0), "R")  # nowy akord w pół taktu zawsze zaczyna się od podstawy
            for i, (j, z) in enumerate(M):
                do = M[i + 1][0] if i + 1 < len(M) else k - t0 + d; kw = min((n for n in range(pod - 5, pod + 12) if n % 12 == kl[2 if len(kl) > 2 else 0]), key=lambda n: abs(n - pod - 4)); n = {"R": pod, "8": pod + 12, "5": kw, "3": pod + (kl[1] - kl[0]) % 12, "7": pod + (kl[-1] - kl[0]) % 12 - 12}[z]
                for kto, g in s.K["bas"]: s.u.n(kto, t0 + j, n, (do - j) * dlugo, db + g + (0 if z == "R" else -1), 0.75, "bas", 0, 0.02, 1.5)

    def glosy(s, rola, AK, ile=3, lo=57, hi=74):  # prowadzenie głosów osobne dla każdej roli
        wyn = []
        for k, d, kl, q in AK: s.gl[rola] = Z.uklad(kl, s.gl.get(rola), ile, lo, hi); wyn.append((k, d, s.gl[rola]))
        return wyn

    def akomp(s, rola, AK, wzor, db=0.0, dl=1.6, ile=3, lo=57, hi=74, gr="akompaniament", rozp=6.0, **m):  # akordy w rytmie wzoru
        kto, dd, pan, sala = s.K["role"][rola]; w = wzor.replace(" ", "")
        for k, d, g in s.glosy(rola, AK, ile, lo, hi):
            for j in range(int(d)):
                z = w[int(k + j) % len(w)]
                if z != ".": s.u.n(kto, k + j, g, min(dl, d - j), db + dd, int(z) / 9, gr, **{"pan": pan, "sala": sala, "los": 3.0, "rozp": rozp, **m})

    def arp(s, rola, AK, wzor, db=0.0, dl=1.0, ile=3, lo=57, hi=74, gr="ozdoby", **m):  # rozłożony akord: cyfra to numer głosu od dołu, powyżej liczby głosów o oktawę wyżej
        kto, dd, pan, sala = s.K["role"][rola]; w = wzor.replace(" ", "")
        for k, d, g in s.glosy(rola, AK, ile, lo, hi):
            for j in range(int(d)):
                z = w[int(k + j) % len(w)]
                if z != ".": i = int(z); s.u.n(kto, k + j, g[i % ile] + 12 * (i // ile), dl, db + dd, 0.75 if j % 4 == 0 else 0.6, gr, **{"pan": pan, "sala": sala, "los": 2.0, **m})

    def tlo(s, AK, db=0.0, ile=4, lo=50, hi=72, gr="tlo"):  # długie, ciche smyczki
        for k, d, g in s.glosy("tlo", AK, ile, lo, hi):
            for i, n in enumerate(g): s.u.n("wiolonczele" if n < 55 else "altowki" if n < 64 else "skrzypce", k, n, d * 1.02, db + s.K["tlo"], 0.3, gr, (-0.35, 0.3, -0.15, 0.2)[i % 4], 0.35, 6.0)

    def perk(s, nazwa, takt, ile, db=0.0, bez=()):  # zestaw rytmów z opisu krainy
        for kto, wzor, d, pan, sala in s.K["perkusja"][nazwa]: s.u.rytm(kto, wzor, takt, ile, db + d, pan, sala, bez=bez)


# ------------------------------------------------------------------ plac: 48 taktów
def plac(K):
    g = Gra(K, 48, 11)
    A = g.ak(AK_A1, 0)  # 0–7 temat na koto
    g.mel("prowadzi", P_A1, 0); g.mel("cien", P_A1, 0, oktawa=-1); g.akomp("akordy", A, "..6...6...5...6."); g.bas(A, "R.....5.R...8.5."); g.perk("lekko", 0, 8); g.perk("wypelnij", 7, 1)
    g.arp("krople", A[-1:], "....0.2.3.5.4.3.", lo=60, hi=77)
    A = g.ak(AK_A2, 8)  # 8–15 temat na okarynie, koto odpowiada
    g.mel("odpowiada", P_A2, 8); g.mel("prowadzi", P_ODP, 8, -5); g.akomp("akordy", A, "..6...6...5...6."); g.arp("krople", A, "0..1..2.1..2..1.", -2, lo=57, hi=72); g.bas(A, "R..R..5.R..R8.5."); g.tlo(A, -2); g.perk("lekko", 8, 8); g.perk("skoczniej", 8, 8); g.perk("wypelnij", 15, 1)
    A = g.ak(AK_P1, 16)  # 16–19 melodia odpoczywa
    g.arp("krople", A, "0.2.1.3.0.2.4.3.", 3, lo=57, hi=72, gr="akompaniament"); g.bas(A, "R..R..5.8..5..R."); g.perk("rece", 16, 4); g.mel("osiem", ".:8 F5:1 .:1 A5:1 .:1 C6:3 .:1 | .:16 | .:8 G5:1 .:1 B5:1 .:1 D6:3 .:1 | .:16", 16, gr="ozdoby"); g.mel("skubie", ".:16 | .:8 C6:1 .:1 A5:1 .:1 F5:3 .:1 | .:16 | .:4 E5:1 .:1 G5:1 .:1 C6:3 .:5", 16, gr="ozdoby"); g.perk("wypelnij", 19, 1)
    A = g.ak(AK_B, 20)  # 20–27 druga melodia: flet, ciepłe akordy
    g.mel("spiewa", P_B, 20); g.akomp("miekko", A, "7.....5...4.....", dl=7, ile=4, lo=55, hi=74, rozp=12); g.tlo(A); g.arp("iskry", A, "0.1.2.1.3.2.1.2.", lo=69, hi=82); g.bas(A, "R.....R.5...8..." * 1, dlugo=0.95); g.perk("cicho", 20, 8); g.perk("wypelnij", 27, 1)
    A = g.ak(AK_P2, 28)  # 28–31 zadziorny shamisen
    g.mel("zadziera", P_RIFF, 28); g.bas(A, "R.R.....R...5.R.", dlugo=0.7); g.perk("zadziornie", 28, 4); g.akomp("akordy", A[1:2] + A[3:], "........7..7..7.", 2)
    A = g.ak(AK_C, 32)  # 32–39 ogród: mało nut, dużo miejsca
    g.mel("prowadzi", P_C, 32, sala=0.3); g.mel("spiewa", P_ECHO, 32, -5); g.tlo(A, 2); g.arp("harfa", A, "0.1.2.3.4.3.2.1.", lo=53, hi=69, gr="akompaniament"); g.bas(A, "R...........5...", dlugo=1.0); g.perk("ogrod", 32, 8); g.perk("wypelnij", 39, 1)
    A = g.ak(AK_A3, 40)  # 40–47 temat razem: koto, okaryna, dzwonki
    g.mel("prowadzi", P_A3, 40); g.mel("odpowiada", P_A3, 40, -3); g.mel("dzwoni", P_A3, 40, oktawa=1, gr="ozdoby"); g.akomp("akordy", A, "..6...6...5...6."); g.arp("krople", A, "0..1..2.1..2..1.", -1, lo=57, hi=72); g.bas(A, "R..R..5.R..R8.5."); g.tlo(A, -1); g.perk("lekko", 40, 8); g.perk("skoczniej", 40, 8); g.perk("wypelnij", 47, 1); g.arp("krople", A[-2:], "....0.2.3.5.4.3.", 1, lo=60, hi=77)
    return g.u


# ------------------------------------------------------------------ boisko: 56 taktów
def boisko(K):
    g = Gra(K, 56, 23)
    A = g.ak(AK_W, 0)  # 0–3 sam napęd
    g.bas(A, K["bieg"]); g.perk("bieg", 0, 4); g.akomp("uderza", A, "7.....7.........", dl=1.5); g.mel("prowadzi", "F5:6! .:10", 0, -1)  # koniec pętli zostawia temat na „A D E”, a tu wpada brakujące F
    A = g.ak(AK_Z, 4)  # 4–11 zwrotka: shamisen
    g.mel("prowadzi", B_A1, 4); g.mel("cien", B_A1, 4, oktawa=-1); g.bas(A, K["bieg"]); g.perk("bieg", 4, 8); g.akomp("akordy", A, "....7.....7.....", dl=1.2); g.perk("werbel", 11, 1)
    A = g.ak(AK_Z2, 12)  # 12–19 zwrotka z koto i odpowiedziami fletu
    g.mel("prowadzi", B_A2, 12); g.mel("drugi", B_A2, 12, -4); g.arp("krople", A, "0.1.2.1.3.1.2.1.", lo=57, hi=72); g.bas(A, K["bieg"]); g.perk("bieg", 12, 8); g.perk("mocniej", 12, 8); g.akomp("akordy", A, "....7.....7.....", dl=1.2); g.tlo(A, -2); g.perk("werbel", 19, 1)
    A = g.ak(AK_K, 20)  # 20–23 trybuny klaszczą
    g.bas(A, "R.....R...R.R...", dlugo=0.7); g.perk("trybuny", 20, 4); g.mel("osiem", ".:16 | .:8 D5:1 F5:1 A5:2 .:4 | .:16 | .:8 E5:1 G5:1 C6:2 .:4", 20, gr="ozdoby"); g.perk("werbel", 23, 1)
    A = g.ak(AK_R, 24)  # 24–31 refren: hymn z filmu, tu dochodzi do A
    g.mel("spiewa", B_R1, 24); g.mel("drugi", B_R1, 24, -2); g.tlo(A, 3); g.mel("rogi", "F4:16, | G4:16, | E4:16, | F4:16, | F4:16, | G4:16, | A4:16, | A4:12, .:4", 24, gr="tlo"); g.arp("iskry", A, "0121312101213121", lo=65, hi=79); g.bas(A, K["bieg"]); g.perk("bieg", 24, 8); g.perk("mocniej", 24, 8); g.perk("refren", 24, 8); g.perk("werbel", 31, 1)
    A = g.ak(AK_CB, 32)  # 32–39 oddech: pół tempa, pusto nad trawą
    g.mel("spiewa", B_C, 32, -1, sala=0.35); g.arp("krople", A, "0.2.1.3.2.4.3.1.", 1, lo=57, hi=74, gr="akompaniament"); g.tlo(A, 1); g.bas(A, "R...........5...", dlugo=1.0); g.perk("oddech", 32, 8); g.perk("rosnie", 38, 2)
    A = g.ak(AK_K2, 40)  # 40–43 taiko, klaskanie i riff z placu
    g.mel("prowadzi", P_RIFF, 40, 1); g.bas(A, "R.R.....R...5.R.", dlugo=0.7); g.perk("trybuny", 40, 4); g.perk("matsuri", 40, 4); g.perk("werbel", 43, 1)
    A = g.ak(AK_R, 44)  # 44–51 refren drugi raz, z drugą melodią koto
    g.mel("spiewa", B_R2, 44); g.mel("prowadzi", B_R2, 44, -3); g.mel("dzwoni", B_R2, 44, oktawa=1, gr="ozdoby"); g.tlo(A, 3); g.mel("rogi", "F4:16, | G4:16, | E4:16, | F4:16, | F4:16, | G4:16, | A4:16, | A4:12, .:4", 44, gr="tlo"); g.arp("krople", A, "3.4.5.4.3.2.1.2.", 0, lo=57, hi=74); g.arp("iskry", A, "0121312101213121", lo=65, hi=79); g.bas(A, K["bieg"]); g.perk("bieg", 44, 8); g.perk("mocniej", 44, 8); g.perk("refren", 44, 8)
    A = g.ak(AK_KON, 52)  # 52–55 zejście do początku pętli
    g.bas(A, K["bieg"]); g.perk("bieg", 52, 4); g.akomp("uderza", A, "7.....7.........", dl=1.5); g.mel("prowadzi", ".:16 | .:16 | .:16 | .:8 A4:2 D5:3 E5:3", 52, -2); g.perk("werbel", 55, 1)
    return g.u


FORMY = dict(plac=plac, boisko=boisko)
