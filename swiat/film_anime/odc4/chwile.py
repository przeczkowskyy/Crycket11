# -*- coding: utf-8 -*-
"""Chwile odcinka 4 dla muzyki i efektów: gdzie w kwestii jest cisza, akcent i następne zdanie. Liczone z glosy.json tak samo jak w scenach (A.akcenty, A.przerwa, A.zdania, A.sbPauza), więc dźwięk trafia w te same klatki co ruch.
Tabele miejsc akcentów i liczby wpisane w sceny są czytane prosto z plików .luau.txt; gdy ktoś je tam zmieni, dźwięk pójdzie za nimi po ponownym uruchomieniu muzyka.py i dzwiek.py.
PYTHONUTF8=1 python -B swiat/film_anime/odc4/chwile.py   → wypisuje wszystkie chwile"""
import functools, json, math, os, re, sys
os.environ["ODC"] = "4"
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
Z = S.ZD
_J = os.path.join(OD.DOM, "dzwiek", "glosy.json"); USTA = json.load(open(_J, encoding="utf-8")) if os.path.exists(_J) else {}
_G = {q["id"]: q for q in S.GLOSY}


def _czytaj(plik): p = os.path.join(TU, plik); return open(p, encoding="utf-8").read() if os.path.exists(p) else ""


def U(s, n): q = S.SCENY[s]; return q["od"] + (q["ujecia"][n - 1] if n <= len(q["ujecia"]) else q["n"])  # początek n-tego ujęcia sceny w klatkach filmu


def _glos(i):  # → od, do, głośność klatka po klatce
    q = USTA.get(i); return (q["od"], q["do"], q["glosnosc"]) if q else (_G[i]["od"], _G[i]["do"], None)


_m = _czytaj("aktorzy_mecz.luau.txt"); AKCENT, PRZERWA, ZDANIA = {}, {}, {}
for tab, koniec in ((AKCENT, "do A.AKCENT"), (ZDANIA, None)):
    t = _m[_m.find("table.clear(A.AKCENT)"):_m.find(koniec)] if koniec else (re.search(r"local ZDANIA = \{(.*?)\n", _m) or [""] * 2)[1]
    for i, w in re.findall(r"(g\d\d) = \{ ([\d., ]+) \}", t): tab[i] = [float(x) for x in w.split(",")]
for i, u in re.findall(r"(g\d\d) = ([\d.]+)", _m[_m.find("table.clear(A.PRZERWA)"):_m.find("do A.PRZERWA")]): PRZERWA[i] = float(u)


def kawalki(i, najm=4):  # słyszalne kawałki kwestii [(od, do)]: muzyka wchodzi w jej przerwy; najm: ile klatek ciszy już dzieli
    a0, b0, x = _glos(i)
    if x is None: return [(a0, b0)]
    w, a, cisza = [], None, 0
    for k, v in enumerate(x + [0] * (najm + 1)):
        if v > 0.05: a = k if a is None else a; cisza = 0
        elif a is not None:
            cisza += 1
            if cisza >= najm: w.append((a0 + a, a0 + k - cisza + 1)); a = None
    return w


def akcenty(i):
    a, b, x = _glos(i); n = b - a; w = []
    for u in AKCENT.get(i, [0.4]):
        c = math.floor(a + u * n + 0.5); naj, gdzie = -1, c
        if x is not None:
            for q in range(c - math.floor(0.13 * n), c + math.floor(0.13 * n) + 1):
                s = sum((x[q + j - a] if 0 <= q + j - a < len(x) else 0) / 3 for j in (-1, 0, 1)) - 0.6 * abs(q - c) / n
                if s > naj: naj, gdzie = s, q
        w.append(gdzie)
    return w


def przerwa(i):  # najdłuższa cisza w środku: koniec pierwszego zdania, początek drugiego
    a, b, x = _glos(i); n = b - a; c = math.floor(a + PRZERWA.get(i, 0.5) * n); naj, od, w = 3, None, (c, c + 4)
    if x is not None:
        for q in range(math.floor(0.12 * n), math.floor(0.92 * n) + 1):
            if (x[q] if q < len(x) else 0) < 0.1:
                od = q if od is None else od
                if q - od + 1 > naj: naj, w = q - od + 1, (a + od, a + q + 1)
            else: od = None
    return w


def zdania(i):  # początki zdań w kwestii
    a, b, x = _glos(i); n = b - a; w = []
    for k, u in enumerate(ZDANIA.get(i, [0])):
        c = a + math.floor(u * n + 0.5)
        if x is not None and k:
            naj, gdzie = 0.2 * n, c
            for q in range(3, n + 1):
                if x[q - 1] >= 0.12 and x[q - 2] < 0.12 and x[q - 3] < 0.12 and abs(a + q - 1 - c) < naj: naj, gdzie = abs(a + q - 1 - c), a + q - 1
            c = gdzie
        w.append(c)
    return w


def pauza(i, u):  # cisza najbliżej miejsca u (0–1)
    a, b, x = _glos(i); n = b - a; c = a + u * n
    if x is None: return math.floor(c - 0.05 * n), math.floor(c + 0.05 * n)
    naj, w, od = -1e9, (math.floor(c - 2), math.floor(c + 2)), None
    for q in range(math.floor(0.05 * n), math.floor(0.97 * n) + 1):
        if (x[q] if q < len(x) else 0) < 0.12: od = q if od is None else od
        elif od is not None:
            s = (q - od) - 0.5 * abs(a + (q + od) / 2 - c)
            if q - od >= 2 and s > naj: naj, w = s, (a + od, a + q)
            od = None
    return w


def _liczby(plik, wzor, zapas):  # liczby wpisane w scenie; gdy ich tam już nie ma, zostają ostatnie znane
    w = re.search(wzor, _czytaj("sceny/%s.luau.txt" % plik)); return [int(x) for x in re.findall(r"\+ (\d+)", w[1])] if w else list(zapas)


@functools.lru_cache(None)
def reczki():  # klatki kartek „HANDBALL” ×1 … ×8: wprost z grafiki, a gdy jej nie da się wczytać, z tej samej reguły
    try: sys.path[:0] = [TU]; import nakladki; from nakladki_sceny import reczki as r; return r()  # noqa: E401, F401
    except Exception as x: print("chwile: kartki liczę sam, bez nakladki_sceny.py (%s)" % type(x).__name__)
    a, b, c = zdania("g08") if len(ZDANIA.get("g08", ())) == 3 else [q[0] for q in kawalki("g08")][:3]; t = max(8, min(15, U("mecz1", 4) - 14 - c))
    return (a, b, *(round(b + (c - b) * q) for q in (0.48, 0.78)), c, *(round(c + t * q) for q in (0.44, 0.76, 1.0)))


PUSC = S.SCENY["tytul4"]["do"] - 13  # spada ostatnia klapka tytułu (nakladki_tablica.PUSC)
POFY = [Z["pof2"], pauza("g17", 0.28)[0] + 1, pauza("g17", 0.62)[0] + 1]  # trzy kopnięcia w kącie szatni
KAPIE = [S.SCENY["szatnia"]["od"] + 2 + 11, U("szatnia", 2) - 6 + 11, _glos("g16")[1] - 4 + 11]  # kropla spada 11 klatek i pluska w wiaderku
FSZ = [Z["BRAMA"] + k for k in _liczby("snieg", r"local FSZ = \{(.*?)\}", range(4, 45, 5))]  # tarcza: kiedy strzela w górę każdy z dziewięciu ogonów
ZATRZASK = Z["STARCIE"] - 5; CISZA3 = (Z["PEKA"] + 2, Z["PEKA"] + 5)  # tarcza się zamyka; trzy klatki ciszy po pęknięciu
LECA = [Z["PEKA"] + k for k in _liczby("snieg", r"local LECA = \{(.*?)\}", (5, 5, 6, 6, 7, 7, 8, 8))]; PEKAJA = [Z["GOL2"] + k for k in _liczby("snieg", r"local PEKAJA = \{(.*?)\}", range(5, 13))]  # lisy jak kręgle: kiedy który odlatuje i kiedy pęka
CP, CK = (U("snieg", 3) + 2 * ((k - U("snieg", 3)) // 2) for k in (Z["PEKA"], Z["GOL2"] + 24)); GRZMOT = Z["BRAMA"] - 8  # cięcia w środku pojedynku: pękająca tarcza na wprost, kotek sam; lew rusza na bramkę
LAPY = dict(kotek=0, goryl=2, dama=4, dama2=6, tata=7, urzednik=8, mama=9, maly=14)  # stos łap: ile klatek po dlonie4 ląduje która (szatnia.luau.txt, laduje)
DOTYK = [Z["slizg"] + k for k in _liczby("niesiemy", r"local DOTYK = \{(.*)\} --", (5, 17, 30, 44, 58, 72, 86))]; KTO = re.findall(r"L \+ \d+, \"(\w+)\"", _czytaj("sceny/niesiemy.luau.txt")) or ["tata", "pisklak", "mama", "pisklak", "tata", "mama", "pisklak"]
LISY = tuple(f + 9 for f in akcenty("g29"))  # lis odbija się od urzędnika: raz jak od trampoliny, raz jak od słupka
STOP8 = Z["osiem"] + 9  # osiem rękawic zaciska się na karkach; potem 7 klatek stoi wszystko, nawet śnieg
OTRZEP = [Z["staje4"] + k for k in _liczby("podanie", r"local PAC = \{(.*?)\}", (27, 33, 39))]  # trzy klepnięcia, gdy mały się otrzepuje
SKOK = U("mecz1", 5) - 13  # goryl przeskakuje kamerę

if __name__ == "__main__":
    for n in ("PUSC", "POFY", "DOTYK", "KTO", "LISY", "STOP8", "OTRZEP", "SKOK", "FSZ", "ZATRZASK", "CISZA3", "LECA", "PEKAJA", "CP", "CK", "GRZMOT"): print(n, globals()[n])
    print("reczki", reczki()); [print(i, _glos(i)[:2], "kawałki", kawalki(i, 8), "akcenty", akcenty(i), "przerwa", przerwa(i), "zdania", zdania(i)) for i in _G]
