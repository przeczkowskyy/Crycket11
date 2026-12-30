# -*- coding: utf-8 -*-
"""UFO Invasion z kostek: statek-matka (latający talerz widziany od spodu, który jest wielką zieloną kocią buzią), spodek z kocim pilotem w odkrytej kabinie,
mały kosmita-kotek z kluczem francuskim, graty wciągane promieniem, pierścień promienia, plama światła, krąg w zbożu w kształcie łapki i mandat.
python -B modele/skille/ufo.py  → zrodla/pojedynek/Ataki/ufo/Dane{Statku,Miny,Talerza,Spodka,Kosmity,Gratow,Promienia,Zboza,Mandatu}.luau

STATEK leży w płaszczyźnie XY, buzią do −Z (to jego spód), uszy w górę (+Y): w grze Strzal.luau pochyla go nad bramkę. Miny to osobne kości, z których naraz widać tylko niektóre:
  oczy: OczyO otwarte, OczyW wesołe ^^, OczyS zaciśnięte > <, OczyX zgasły prąd; usta: Wylot (właz, z którego idzie promień), Usmiech, Kreska, Jezyk (wystawiony).
SPODEK leży płasko (Y w górę, przód −Z). Lampy to pierścień, który się kręci. KOSMITA stoi na ziemi (y = 0), staw łap w barkach."""
import math, os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from woksele import *  # noqa: E402,F403

CEL = os.path.join(C11, "zrodla", "pojedynek", "Ataki", "ufo")
SREBRO = rampa("ffffff e6ecfa c2cce8 98a4ce 6e78aa 4a4f80")
INDYGO = rampa("9aa8ff 6878f4 4a57d2 373fa6 2a2c7e 1e1c5a")
ZIEL_K = rampa("e2ffa0 b6fa6c 84e254 56be50 389654 266c50")  # skóra kosmitów
ZIEL_T = rampa("ecffb8 b8ff74 90fa5c 56cc4c 2f8c4a 266c50")  # buzia statku: jaśniejsza, bo patrzy w dół i świeci na nią mało światła
ROZ_K = rampa("ffd0e6 ff9ccc ff6cb0 e04896 b0347c 7c2664")
OKO, OKO2 = "160C34", "3A2A78"
BIALY, ZOLTY, LIMA = "FFFFFF", "FFE45A", "C8FF5A"


def plik(n):
    return os.path.join(CEL, n + ".luau")


def trojkat(p, a, b, c):  # punkt w trójkącie
    s = [(q[0] - r[0]) * (p[1] - r[1]) - (q[1] - r[1]) * (p[0] - r[0]) for r, q in ((a, b), (b, c), (c, a))]
    return all(x >= -1e-6 for x in s) or all(x <= 1e-6 for x in s)


def rys(m, n, wiersze, x0, y0, klucz, z0=-6, z1=-4):  # rysunek z liter: lewy górny róg patrzącego na buzię (patrzący ma +X po lewej, więc kolumny idą w lewo)
    for r, w in enumerate(wiersze):
        for c, zn in enumerate(w):
            if zn != ".":
                x, y = -(x0 + c) - 1, y0 - r - 1
                m.pudlo(n, klucz[zn], x, x + 1, y, y + 1, z0, z1)


KL = {"K": OKO, "F": OKO2, "W": BIALY, "R": (ROZ_K, 2), "r": (ROZ_K, 3), "M": "7A1F4E", "Y": ZOLTY, "S": (SREBRO, 1), "C": (ZIEL_K, 4), "T": "5A1440"}


# ================================================================ statek-matka
def statek():
    K = .3
    m = Woksele(K)
    m.kosc("Kadlub")
    R = 22

    def kadlub(x, y, z):
        r = math.hypot(x, y)
        if r <= R and -2 < z < 2:  # srebrny pierścień z granatowym rowkiem na lampki
            if r > 21:
                return SREBRO, 0
            return (INDYGO, 4) if r > 18.2 else (SREBRO, 3)
        for z0, z1, rr, b in ((2, 4, 17.5, (INDYGO, 2)),):  # tył: stopień
            if z0 < z < z1 and r <= rr:
                return b
        return None
    m.bryla("Kadlub", kadlub, -R - 1, R + 1, -R - 1, R + 1, -2, 13)
    for s in (1, -1):  # uszy w płaszczyźnie talerza: z przodu widać okrągłą kocią głowę
        A, B, C = (6.5 * s, 18), (22 * s, 7), (18.5 * s, 28.5)
        m.bryla("Kadlub", lambda x, y, z: (SREBRO, 1) if trojkat((x, y), A, B, C) and math.hypot(x, y) > 20.5 else None, -23, 23, 5, 31, -2, 2)
        m.bryla("Kadlub", lambda x, y, z: (ROZ_K, 2) if trojkat((x, y), (10.5 * s, 18), (19.6 * s, 11.5), (17.4 * s, 25)) and math.hypot(x, y) > 22 else None, -23, 23, 5, 31, -3, -2)
    for i, n in enumerate(("LampyA", "LampyB")):  # szesnaście lampek w rowku, na przemian dwie barwy
        m.kosc(n, "Kadlub", (0, 0, 0), neon=True)
        for j in range(8):
            a = 2 * math.pi * (2 * j + i + .5) / 16
            x, y = round(19.7 * math.cos(a) - 1), round(19.7 * math.sin(a) - 1)
            m.pudlo(n, BIALY, x, x + 2, y, y + 2, -4, -2)
    # zielona buzia
    m.kosc("Twarz", "Kadlub", (0, 0, 0))

    def twarz(x, y, z):
        r = math.hypot(x, y)
        if r > (18.2 if z > -3 else 16.6):
            return None
        if z < -3:
            for u, h in ((0, 9.5), (4.6, 11), (-4.6, 11)):  # trzy pręgi na czole
                if abs(x - u) < 1.1 and y > h:
                    return ZIEL_T, 4
            if y < 12 and abs(x) > 12.2 and any(abs(y - q) < .9 for q in (-1.2, 2.8)) and r > 13:
                return ZIEL_T, 4
        return ZIEL_T, (1 if y > 6 else 1.3)
    m.bryla("Twarz", twarz, -19, 19, -19, 19, -4, -2)
    m.kosc("Obrys", "Twarz", (0, 0, 0), neon=True)  # świecący brzeg buzi: czytelny kształt na tle nocy
    m.bryla("Obrys", lambda x, y, z: BIALY if 16.7 < math.hypot(x, y) <= 18.1 else None, -19, 19, -19, 19, -4, -3)
    for s, n in ((1, "PolP"), (-1, "PolL")):  # policzki, które się nadymają
        m.kosc(n, "Twarz", (11.5 * s * K, -5 * K, -3 * K))
        m.bryla(n, lambda x, y, z: (ROZ_K, 1) if math.hypot((x - 11.5 * s) / 3.6, (y + 5) / 2.6) <= 1 else None, -16, 16, -9, 0, -5, -3)

    OCZY_O = ["...KKK...", "..KKKKK..", ".KWWWKKK.", ".KWWWKKK.", "KKWWWKKKK", "KKKKKKKKK", "KKKKKKKKK", "KKKKKKWKK", ".KKKKKKK.", ".KFFFFFK.", "..FFFFF..", "...FFF..."]
    OCZY_W = ["...KKK...", "..KKKKK..", ".KKKKKKK.", "KKKK.KKKK", "KKK...KKK", "KK.....KK"]
    OCZY_X = ["KK.....KK", "KKK...KKK", ".KKK.KKK.", "..KKKKK..", "...KKK...", "..KKKKK..", ".KKK.KKK.", "KKK...KKK", "KK.....KK"]
    OCZY_S = ["KKK......", "KKKKK....", "..KKKKK..", "....KKKKK", "....KKKKK", "..KKKKK..", "KKKKK....", "KKK......"]
    for n, w, g in (("OczyO", OCZY_O, 9), ("OczyW", OCZY_W, 6), ("OczyX", OCZY_X, 8), ("OczyS", OCZY_S, 8)):
        m.kosc(n, "Twarz", (0, 3 * K, -4 * K))
        rys(m, n, w, -13, g, KL)
        rys(m, n, [q[::-1] for q in w] if n == "OczyS" else w, 4, g, KL)
    m.kosc("Nos", "Twarz", (0, -3 * K, -4 * K))
    rys(m, "Nos", ["RRRR", ".rr."], -2, -1, KL)
    m.kosc("Wylot", "Twarz", (0, -9 * K, -4 * K), neon=True)  # właz: świecący pierścień, w środku ciemno
    m.kosc("Gardlo", "Twarz", (0, -9 * K, -4 * K))
    m.bryla("Wylot", lambda x, y, z: LIMA if 3.4 < math.hypot(x, y + 9) <= 5.3 else None, -7, 7, -16, -2, -6, -4)
    m.bryla("Gardlo", lambda x, y, z: OKO if math.hypot(x, y + 9) <= 3.6 else None, -5, 5, -14, -4, -5, -4)
    m.kosc("Usmiech", "Twarz", (0, -8 * K, -4 * K))
    rys(m, "Usmiech", ["KK............KK", "KKKKKKKKKKKKKKKK", ".KWWMMMMMMMMWWK.", ".KKWMMMMMMMMWKK.", "..KMMMRRRRMMMK..", "..KKMRRRRRRMKK..", "...KKKRRRRKKK...", ".....KKKKKK....."], -8, -4, KL)
    m.kosc("Kreska", "Twarz", (0, -7 * K, -4 * K))
    rys(m, "Kreska", ["...KKKKKK...", ".KKKKKKKKKK.", "KKK......KKK", "KK........KK"], -6, -6, KL)
    m.kosc("Jezyk", "Twarz", (0, -6 * K, -4 * K))
    rys(m, "Jezyk", ["RRRrrRRR", "RRRrrRRR", "RRRrrRRR", "RRRrrRRR", ".RRRRRR.", "..RRRR.."], -4, -6, KL, -7, -5)
    m.model("", plik=plik("DaneStatku"), spoina=2)
    print("statek", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ================================================================ nadęta mina statku (ten sam układ co statek): brwi w górze, mały dzióbek, pękate policzki i wybrzuszenie, pod którym widać łaty piłki
def mina():
    K = .3
    m = Woksele(K)
    m.kosc("Brwi", "", (0, 13 * K, -4 * K))
    rys(m, "Brwi", ["..KKKK.", "KKKKKKK", "KK....."], -12, 15, {"K": "1E5A3C"})
    rys(m, "Brwi", [".KKKK..", "KKKKKKK", ".....KK"], 5, 15, {"K": "1E5A3C"})
    m.kosc("Dziobek", "", (0, -8 * K, -4 * K))
    rys(m, "Dziobek", [".KKKK.", "KRRRRK", "KRKKRK", "KRKKRK", "KRRRRK", ".KKKK."], -3, -5, KL, -8, -4)
    for s, n in ((1, "PufP"), (-1, "PufL")):
        m.kosc(n, "", (10.5 * s * K, -8 * K, -4 * K))
        m.bryla(n, lambda x, y, z: ((ROZ_K, 1) if z < -7 and math.hypot(x - 10.5 * s, y + 8) < 3 else (ZIEL_T, 1.4 if y > -7 else 2)) if math.hypot((x - 10.5 * s) / 6, (y + 8) / 5.6, (z + 4) / 5) <= 1 else None, -18, 18, -15, 0, -10, -3)
    m.kosc("Gula", "", (0, -8 * K, -6 * K))

    def gula(x, y, z):
        r = math.hypot(x, y + 8, z + 6)
        if r > 5.2:
            return None
        lat = min(math.hypot(x - a, y + 8 - b) for a, b in ((0, 0), (4.4, 2.4), (-4.4, 2.4), (3, -4.4), (-3, -4.4), (0, 5.4)))
        return (ZIEL_T, 3) if z < -5 and lat < 1.6 else (ZIEL_T, 1.4)
    m.bryla("Gula", gula, -7, 7, -15, -1, -12, -3)
    m.model("", plik=plik("DaneMiny"), spoina=2)
    print("mina", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ================================================================ olbrzymi talerz statku-matki, widziany od spodu (Y w górę, środek w zerze, promień 31 studów)
def talerz():
    K = 1.9
    m = Woksele(K, brzeg=0)
    m.kosc("Talerz")
    for r0, r1, y0, y1, b in ((0, 5.2, 1, 2, (INDYGO, 2)), (5.2, 8.4, -1, 1, (SREBRO, 1)), (8.4, 12.9, 0, 1, (INDYGO, 1)), (12.9, 16.4, 1, 2, (SREBRO, 1))):
        m.bryla("Talerz", lambda x, y, z: b if r0 < math.hypot(x, z) <= r1 else None, -17, 17, y0, y1, -17, 17)
    for n, r, ile, y, k in (("Pas1", 6.8, 9, -2, "FFE45A"), ("Pas2", 10.6, 12, -1, "FF6CB4"), ("Pas3", 14.6, 15, 0, "FFE45A")):  # trzy pierścienie lampek: zapalają się od środka
        m.kosc(n, "Talerz", (0, 0, 0), neon=True)
        for j in range(ile):
            a = 2 * math.pi * (j + .5) / ile
            x, z = round(r * math.cos(a) - 1), round(r * math.sin(a) - 1)
            m.pudlo(n, BIALY, x, x + 1, y, y + 1, z, z + 1)
    m.model("", plik=plik("DaneTalerza"), gladkie=("Talerz",))
    print("talerz", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ================================================================ spodek z pilotem
def glowa_kosmity(m, k, y0, szer=5, wys=7, gl=4):  # głowa zielonego kotka: x od −szer do szer, y od y0; przód −Z
    m.bryla(k, lambda x, y, z: (ZIEL_K, 1 if y > y0 + wys - 2 else 2) if (abs(x) / szer) ** 4 + (abs(y - y0 - wys / 2) / (wys / 2)) ** 4 + (abs(z) / gl) ** 4 <= 1.25 else None, -szer - 1, szer + 1, y0, y0 + wys, -gl - 1, gl + 1)
    for s in (1, -1):  # uszy
        for i in range(3):
            a, b = sorted((s * szer, s * (szer - 4 + i)))
            m.pudlo(k, (ZIEL_K, 2), a, b, y0 + wys + i - 1, y0 + wys + i, -1, 1)
        a = szer - 3 if s > 0 else -szer + 1
        m.pudlo(k, (ROZ_K, 2), a, a + 2, y0 + wys, y0 + wys + 1, -2, -1)
    # wielkie czarne oczy, różowe policzki, uśmiech
    ok = ["KKK", "KWK", "KKK", "FFF"]
    for x0 in (-szer + 1, 2):
        m.obraz(k, "przod", x0 if x0 < 0 else szer - 4, y0 + wys - 3, ok, {"K": OKO, "W": BIALY, "F": OKO2})
    m.obraz(k, "przod", -1, y0 + 1, ["KK"], {"K": OKO})
    m.obraz(k, "przod", -szer + 1, y0 + 1, ["R"], {"R": (ROZ_K, 1)})
    m.obraz(k, "przod", szer - 2, y0 + 1, ["R"], {"R": (ROZ_K, 1)})


def czulki(m, k, y0):  # dwa czułki między uszami, z różowymi kulkami
    for s in (1, -1):
        for i in range(5):
            x = s * (1 + i // 3)
            m.pudlo(k, (ZIEL_K, 4), x - 1, x if s > 0 else x + 1, y0 - 1 + i, y0 + i, 0, 1)
        a = 1 if s > 0 else -4
        m.pudlo(k, (ROZ_K, 1), a, a + 3, y0 + 4, y0 + 6, -1, 2)


def spodek():
    K = .25
    m = Woksele(K)
    m.kosc("Kadlub")
    for y0, y1, r, b in ((-3, -2, 5.5, (INDYGO, 3)), (-2, -1, 8.2, (SREBRO, 3)), (-1, 1, 10.4, (SREBRO, 1)), (1, 2, 8.4, (SREBRO, 1)), (2, 3, 6.4, (INDYGO, 2))):
        m.bryla("Kadlub", lambda x, y, z: b if math.hypot(x, z) <= r else None, -11, 11, y0, y1, -11, 11)
    m.usun("Kadlub", -4, 4, 1, 3, -4, 4)
    m.bryla("Kadlub", lambda x, y, z: "BFF6FF" if 5.4 < math.hypot(x, z) <= 6.4 and z < -3.4 else None, -7, 7, 3, 5, -7, 0)  # mała szybka z przodu
    m.kosc("Lampy", "Kadlub", (0, 0, 0), neon=True)
    for j in range(10):
        a = 2 * math.pi * j / 10
        x, z = round(10.6 * math.cos(a) - 1), round(10.6 * math.sin(a) - 1)
        m.pudlo("Lampy", (ZOLTY, "FF5AA8")[j % 2], x, x + 2, -1, 1, z, z + 2)
    m.kosc("Dysza", "Kadlub", (0, -3 * K, 0), neon=True)
    m.bryla("Dysza", lambda x, y, z: LIMA if math.hypot(x, z) <= 4 else None, -5, 5, -4, -3, -5, 5)
    m.kosc("Pilot", "Kadlub", (0, 2 * K, 0))
    m.pudlo("Pilot", (INDYGO, 1), -3, 3, 1, 4, -2, 2)
    glowa_kosmity(m, "Pilot", 4)
    m.kosc("Czulki", "Pilot", (0, 11 * K, 0))
    czulki(m, "Czulki", 11)
    m.kosc("Lapa", "Pilot", (4 * K, 4 * K, 0))
    m.pudlo("Lapa", (ZIEL_K, 2), 4, 6, 3, 8, -1, 1)
    m.pudlo("Lapa", (ZIEL_K, 1), 3, 7, 8, 11, -1, 1)
    m.obraz("Lapa", "przod", -6, 9, ["RR"], {"R": (ROZ_K, 2)})
    m.kosc("Zez", "Pilot", (0, 8 * K, -4 * K))  # po zderzeniu: krzyżyki zamiast oczu
    for x0 in (-4, 1):
        for r, w in enumerate(["K.K", ".K.", "K.K"]):
            for c, zn in enumerate(w):
                x = -(x0 + c) - 1
                m.pudlo("Zez", OKO if zn == "K" else (ZIEL_K, 1), x, x + 1, 8 - r, 9 - r, -6, -4)
    m.model("", plik=plik("DaneSpodka"))
    print("spodek", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ================================================================ mały kosmita (stoi na ziemi)
def kosmita():
    K = .16
    m = Woksele(K)
    m.kosc("Tulow", "", (0, 0, 0))
    for s in (1, -1):
        a, b = sorted((s, s * 3))
        m.pudlo("Tulow", (INDYGO, 3), a, b, 0, 2, -2, 1)
    m.pudlo("Tulow", (INDYGO, 1), -3, 3, 2, 7, -2, 2)
    m.pudlo("Tulow", (SREBRO, 1), -3, 3, 3, 4, -2, 2)
    m.obraz("Tulow", "przod", -1, 5, ["YY"], {"Y": ZOLTY})
    for i in range(4):  # ogon
        m.pudlo("Tulow", (ZIEL_K, 2), -1, 0, 3 + i, 4 + i, 2 + min(i, 2), 3 + min(i, 2))
    m.kosc("Glowa", "Tulow", (0, 7 * K, 0))
    glowa_kosmity(m, "Glowa", 7, 6, 8, 5)
    m.kosc("Czulki", "Glowa", (0, 15 * K, 0))
    czulki(m, "Czulki", 15)
    for s, n in ((1, "LapaP"), (-1, "LapaL")):  # wiszą prosto w dół od barku
        m.kosc(n, "Tulow", (3.5 * s * K, 6 * K, 0))
        a, b = sorted((s * 3, s * 5))
        m.pudlo(n, (INDYGO, 1), a, b, 4, 7, -1, 1)
        a, b = (2, 6) if s > 0 else (-6, -2)
        m.pudlo(n, (ZIEL_K, 1), a, b, 1, 4, -1, 1)
    m.kosc("Klucz", "LapaP", (4 * K, 2 * K, 0))  # klucz francuski, większy od niego
    m.pudlo("Klucz", (SREBRO, 2), 3, 5, 1, 3, -11, 3)
    m.pudlo("Klucz", (SREBRO, 1), 1, 7, 0, 4, -14, -11)
    m.pudlo("Klucz", (SREBRO, 1), 1, 3, 0, 4, -17, -14)
    m.pudlo("Klucz", (SREBRO, 1), 5, 7, 0, 4, -17, -14)
    m.model("", plik=plik("DaneKosmity"))
    print("kosmita", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ================================================================ graty wciągane promieniem
def graty():
    K = .17
    m = Woksele(K)
    m.kosc("Pacholek", "", (0, 0, 0))
    m.pudlo("Pacholek", (POMAR, 3), -4, 4, -5, -4, -4, 4)
    for i, (r, b) in enumerate(((3, (POMAR, 2)), (3, (POMAR, 2)), (3, BIEL), (2, BIEL), (2, (POMAR, 2)), (2, (POMAR, 2)), (1, BIEL), (1, (POMAR, 2)))):
        m.pudlo("Pacholek", b if isinstance(b, tuple) else (b, 1), -r, r, -4 + i, -3 + i, -r, r)
    m.kosc("Kaczka", "", (0, 0, 0))  # gumowa kaczka
    m.elipsa("Kaczka", (ZLOTO, 1), (0, -2, 1), (3.4, 2.6, 4.6), 3)
    m.elipsa("Kaczka", (ZLOTO, 1), (0, 2.5, -2), (2.7, 2.7, 2.7), 3)
    m.pudlo("Kaczka", (POMAR, 2), -2, 2, 1, 2, -6, -4)
    m.pudlo("Kaczka", (ZLOTO, 1), -1, 1, 0, 2, 5, 7)
    m.obraz("Kaczka", "prawo", 1, 3, ["K"], {"K": OKO})
    m.obraz("Kaczka", "lewo", -3, 3, ["K"], {"K": OKO})
    m.obraz("Kaczka", "przod", -2, 3, ["K..K"], {"K": OKO})
    m.kosc("Ryba", "", (0, 0, 0))
    m.elipsa("Ryba", (BLEKIT, 1), (-1, 0, 0), (5, 2.8, 1.6), 2.4)
    for i in range(3):
        m.pudlo("Ryba", (BLEKIT, 2), 3 + i, 4 + i, -1 - i, 1 + i, -1, 1)
    m.obraz("Ryba", "przod", 2, 1, ["K"], {"K": OKO})
    m.obraz("Ryba", "tyl", -4, 1, ["K"], {"K": OKO})
    m.kosc("Mleko", "", (0, 0, 0))
    m.pudlo("Mleko", (BIEL, 0), -3, 3, -5, 3, -3, 3)
    m.pudlo("Mleko", (BLEKIT, 2), -3, 3, -5, -3, -3, 3)
    for i in range(2):
        m.pudlo("Mleko", (BLEKIT, 1), -3, 3, 3 + i, 4 + i, -2 + i, 2 - i)
    for s in ("przod", "tyl"):
        m.obraz(("Mleko"), s, -2, 1, ["R.R.", "....", ".RR.", ".RR."], {"R": (ROZ_K, 2)})
    m.model("", plik=plik("DaneGratow"))
    print("graty", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ================================================================ promień: jeden pierścień (promień 1) i plama światła na ziemi (promień 1)
def promien():
    m = Woksele(1 / 9, brzeg=0)
    m.kosc("Krag", "", (0, 0, 0), neon=True)
    m.bryla("Krag", lambda x, y, z: "FFFFFF" if 7.4 < math.hypot(x, z) <= 9 else None, -10, 10, 0, 1, -10, 10)
    m.kosc("Plama", "", (0, 0, 0), neon=True)
    m.bryla("Plama", lambda x, y, z: ("FFFFFF" if math.hypot(x, z) > 7 else "D8D8D8") if math.hypot(x, z) <= 9 else None, -10, 10, 0, 1, -10, 10)
    m.model("", plik=plik("DanePromienia"), gladkie=("Krag", "Plama"))
    print("promień", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ================================================================ krąg w zbożu: łapka w dwóch obręczach, każda część wyskakuje osobno (środek w zerze)
def zboze():
    K = .28
    m = Woksele(K)
    JAS, SR, CI = "F2FF9A", "B4F04E", "4C9A3E"
    czesci = [("Obrecz", lambda x, z: 20.5 < math.hypot(x, z) <= 23.5 or (24.6 < math.hypot(x, z) <= 26 and int((math.atan2(z, x) + math.pi) / (2 * math.pi) * 24) % 2 == 0), (0, 0)),
              ("Poduszka", lambda x, z: abs(x / 8.6) ** 2.3 + abs((z - 6) / 6.6) ** 2.3 <= 1 or math.hypot((abs(x) - 4.6) / 4.6, (z - 9.4) / 4.2) <= 1, (0, 6))]
    for i, (x0, z0, rx, rz) in enumerate(((-13, -2.5, 3.6, 4.6), (-5, -9.5, 3.8, 5), (5, -9.5, 3.8, 5), (13, -2.5, 3.6, 4.6))):
        czesci.append(("Palec%d" % (i + 1), lambda x, z, x0=x0, z0=z0, rx=rx, rz=rz: abs((x - x0) / rx) ** 2.3 + abs((z - z0) / rz) ** 2.3 <= 1, (x0, z0)))
    for n, f, s in czesci:
        m.kosc(n, "", (s[0] * K, 0, s[1] * K))

        def pole(x, y, z):
            if not f(x, z):
                return None
            brzeg = not all(f(x + a, z + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            return CI if brzeg else JAS if int((x + 60 + 2 * (z // 2)) // 3) % 3 == 0 else SR  # położone źdźbła: skośne jaśniejsze pasemka
        m.bryla(n, pole, -27, 27, 0, 1, -27, 27)
    m.model("", plik=plik("DaneZboza"), gladkie=tuple(n for n, _, _ in czesci))
    print("zboże", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


# ================================================================ mandat: kartka z czerwoną łapką (góra kartki w zerze, zwisa w −Y, przód −Z)
LIT = {"T": ["#####", "#####", "..#..", "..#..", "..#..", "..#..", "..#.."], "I": ["##"] * 7, "C": [".####", "#####", "##...", "##...", "##...", "#####", ".####"], "K": ["##..#", "##.##", "####.", "###..", "####.", "##.##", "##..#"], "E": ["#####", "#####", "##...", "####.", "##...", "#####", "#####"]}


def mandat():  # mandat za parkowanie spodka: „TICKET” ma się dać przeczytać na telefonie
    K = .085
    m = Woksele(K, brzeg=0)
    m.kosc("Kartka", "", (0, 0, 0))
    S, H = 36, 31
    ob = [["."] * S for _ in range(H)]

    def daj(x, y, w, zn):
        for r, q in enumerate(w):
            for c, z in enumerate(q):
                if z != ".":
                    ob[y + r][x + c] = zn
    daj(0, 0, ["#" * S] * 11, "P")  # czerwony nagłówek z białym napisem
    x = 2
    for l in "TICKET":
        daj(x, 2, LIT[l], "W"); x += len(LIT[l][0]) + 1
    for y, d in ((14, 13), (17, 10), (20, 13), (23, 8)):
        daj(3, y, ["#" * d], "L")
    daj(20, 14, ["...##.##...", ".#.##.##.#.", "##.......##", "##..###..##", "...#####...", "..#######..", "..#######..", "...##.##..."], "R")
    daj(20, 24, ["#" * 11], "L")
    m.pudlo("Kartka", "FFF8E4", -S // 2, S // 2, -H, 0, 0, 1)
    m.obraz("Kartka", "przod", -S // 2, -1, ["".join(q) for q in ob], {"P": "F0325A", "W": "FFFFFF", "L": "B9B2C8", "R": "F0325A"})
    m.model("", plik=plik("DaneMandatu"), gladkie=("Kartka",))
    print("mandat", {k: 2 * len(m.czworokaty(k)) for k, _, _ in m.kosci})


if __name__ == "__main__":
    statek(); mina(); talerz(); spodek(); kosmita(); graty(); promien(); zboze(); mandat()
