# -*- coding: utf-8 -*-
"""Chwile odcinka 5, których nie ma wprost w tabeli: kiedy gaśnie która lampa, kiedy kosmita łyka którą piłkę, kto podaje w ciemności i z której strony.
Liczone TYLKO ze scenariusza (bez glosy.json), więc nowe nagranie tej samej długości niczego tu nie przesuwa i muzyka zostaje. Obraz może brać te same klatki: w ciemności najwygodniej z sonar.json (robi go dzwiek.py).
x: strona, od −1 (lewa) do 1 (prawa); g: głębia, 0 tuż przed kamerą, 1 daleko.
PYTHONUTF8=1 python -B swiat/film_anime/odc5/chwile.py   → wypisuje wszystkie chwile, w klatkach filmu i sceny"""
import os, sys
os.environ["ODC"] = "5"
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402, F401
import scenariusz as S  # noqa: E402
Z = S.ZD
_G = {q["id"]: q for q in S.GLOSY}
od, do = lambda i: _G[i]["od"], lambda i: _G[i]["do"]


def U(s, n): q = S.SCENY[s]; return q["od"] + (q["ujecia"][n - 1] if n <= len(q["ujecia"]) else q["n"])  # początek n-tego ujęcia sceny w klatkach filmu


# początki zdań i słów wewnątrz kwestii (klatki od początku kwestii), spisane z przyjętych nagrań 28.12.2026
SLOWA = dict(g01=(0, 28), g02=(0, 16), g03=(0, 29), g04=(0, 16), g12=(8, 30), g13=(0, 35), g14=(0, 45), g15=(0, 28), g18=(1, 20), g19=(0, 14, 35, 59), g22=(0, 31), g23=(0, 19), g24=(0, 47), g26=(0, 24), g27=(0, 28), g29=(0, 25), g31=(0, 33), g33=(0, 37, 58), g34=(0, 28), g35=(0, 38), g36=(0, 26), g37=(0, 19), g38=(0, 17, 44, 69), g39=(0, 20), g40=(0, 32), g42=(0, 18), g44=(0, 11), g45=(0, 36), g46=(0, 20, 31), g47=(0, 11), g48=(0, 36, 67), g50=(0, 31), g51=(0, 15, 48), g53=(0, 21, 42))
_DL = dict(g01=66, g02=39, g03=50, g04=42, g12=52, g13=55, g14=60, g15=34, g18=41, g19=74, g22=50, g23=28, g24=59, g26=33, g27=70, g29=50, g31=71, g33=79, g34=54, g35=58, g36=47, g37=39, g38=89, g39=46, g40=47, g42=31, g44=36, g45=54, g46=52, g47=30, g48=80, g50=42, g51=72, g53=73)


def slowo(i, n):  # klatka, w której zaczyna się n-te zdanie kwestii (0 = początek); przy innej długości kwestii przesuwa się w tej samej proporcji
    w = SLOWA.get(i, (0,)); return od(i) + round(w[n] * (do(i) - od(i)) / _DL.get(i, do(i) - od(i)))


# ------------------------------------------------------------------ po kolei
KOSMICI = ("tygrys", "robopies", "ufoludek", "jednorozec", "meduza")  # w tej kolejności zapalają się kontury; te same pięć dźwięków co na końcu odcinka 4
SWIECA = [Z["swieca"] + 5 * k for k in range(5)]; LENIWIEC = SWIECA[-1] + 30  # leniwiec otwiera oczy sekundę po wszystkich
LITERY = [Z["TYTUL"] + 1 + 0.45 * k for k in range(11)]; MRUGA = (do("g07") + 3, do("g07") + 6)  # jedenaście liter otwiera oczy; potem dwa mrugnięcia
KROKI_L = [Z["idzie"] + 5 + 17 * k for k in range(5)]  # leniwiec idzie: jeden krok na 17 klatek
ZIEWA = Z["STOP"] - 20  # goryl zaczyna ziewać; STOP zamraża go w połowie, kończy tuż przed swoją kwestią
TYKA = [Z["STOP"] + 6 + 8 * k for k in range(6)]  # zegar na boisku
ODBICIA = Z["DZIURA"] + 4  # lew zaczyna się wydłużać
LAPIE8 = [Z["RAZY8"] + 1 + 1.6 * k for k in range(8)]  # osiem rękawic na plecach robota
KCIUK = Z["OBRONA"] + 18
KOPIE9 = [Z["ZYCIA"] + 1.4 * k for k in range(9)]  # dziewięciu Nine'ów kopie po kolei
LYKA = [Z["ZYCIA"] + 13 + 5 * k for k in range(8)]  # kosmita łyka osiem piłek; policzki rosną w ośmiu krokach
TURLA = Z["GOL_B"] - 13  # dziewiąta zaczyna toczyć się pod nim
WYMIANA = {k: dict(kop=Z["W%d" % k] + (1, 1, 11)[k - 1], obrona=Z["W%d" % k] + (20, 20, 22)[k - 1], koniec=Z["W%d" % k] + (33, 31, 33)[k - 1]) for k in (1, 2, 3)}  # cztery uderzenia po 11 klatek; gołąb strzela dopiero na drugie: najpierw samo południe
LAMPY = [Z["CIEMNO"] + k for k in (5, 10, 14, 17.5, 20.5, 23, 25)]; CZERN = LAMPY[-1] + 1  # pierścień gaśnie w CIEMNO, potem siedem reflektorów, coraz szybciej

# ------------------------------------------------------------------ ciemność: kto, skąd
MIEJSCA = dict(maly=(0.12, 0.45), kotek=(-0.18, 0.12), golab=(0.55, 0.30), goryl=(-0.78, 0.45), pajeczyca=(0.82, 0.50), tata=(-0.50, 0.72), mama=(-0.25, 0.80), dziewiatka=(0.45, 0.78), urzednik=(0.70, 0.88))  # nasza dziewiątka w czerni
PYTA = dict(g19=0.35, g20=-0.55, g21=0.55, g54=-0.25, g22=0.0, g23=0.40, g24=-0.12, g25=0.10, g26=0.25)  # z której strony słychać kwestie w ciemności; pary oczu warto postawić tak samo
KRAG = [(Z["pofB"] + 3 + 2 * i, k) for i, (_, k) in enumerate(sorted(((MIEJSCA[k][0] - MIEJSCA["maly"][0]) ** 2 + (MIEJSCA[k][1] - MIEJSCA["maly"][1]) ** 2, k) for k in MIEJSCA if k != "maly"))]  # krąg światła mija ich po kolei, od najbliższego, co 2 klatki
PODANIA = [(Z["SONAR"] + 14 * k, w, kto) for k, (w, kto) in enumerate((("pof", "maly"), ("tok", "goryl"), ("pof", "maly"), ("tok", "pajeczyca"), ("pof", "maly"), ("tok", "kotek")))]  # sześć podań: mały do każdego i z powrotem; na końcu piłkę ma kotek
KLADZIE = U("sonar", 2) + 3  # kotek stawia piłkę przed małym
TUP = [Z["tuptup"] + 6 * k for k in range(int((Z["pofC"] - 3 - Z["tuptup"]) / 6) + 1)]
def tup_gdzie(k): q = k / max(1, len(TUP) - 1); return (-0.55 + 0.85 * q, 0.15 + 0.50 * q)  # mały idzie od lewej w prawo i w głąb
NOGI = [(Z["tuptup"] + 9, "lapa", "tygrys", (-0.65, 0.25)), (Z["tuptup"] + 19, "kopyto", "jednorozec", (0.60, 0.40)), (do("g25") + 4, "macka", "meduza", (-0.35, 0.55))]  # olbrzymy przestępują z nogi na nogę między krokami małego
PILKA_C = (0.28, 0.65); PUF = Z["pofC"] + 26; SIATKA_C = (0.35, 0.90); DWA2 = Z["pofC"] + 38  # pof, piłka turla się jeden krok, najcichszy gol świata, klapka 2:2
BIEG_OCZU = Z["pofA"] + 9  # wszystkie oczy obracają się w jedną stronę

# ------------------------------------------------------------------ światło, finał, koniec
WAHA = Z["pokrywa"] + 8; ZDEJMUJE = Z["pokrywa"] + 16  # smok trzyma pokrywę; zdejmuje
KLEKA = [U("swiatlo", 4) + 1 + 3 * k for k in range(5)]  # tygrys, robopies, kosmita, jednorożec, meduza; leniwiec dopiero po zdaniu
KOPIA2 = (Z["LWY"], Z["LWY"] + 4)  # kotek i mały kopią razem: dwa lwy, drugi o włos później
PCHA = [Z["ZDERZENIE"] + 14 + 9 * k for k in range(6)]  # obie drużyny pchają swoich w plecy, coraz mocniej
PLUS2 = Z["pofD"] + 9
ODSUWA = do("g44") - 4  # kosmita odsuwa się od bramki
LAMPY5 = [Z["lampy5"] + 6 * k for k in range(6)] + [Z["oczy5"]]  # ostatnia gaśnie w oczy5
OCZY = Z["oczy5"] + 8  # otwierają się złote oczy, a potem film zaczyna się od nowa
CISZA = [(Z["beknal"] - 5, Z["beknal"], "lew zjedzony, nic"), (Z["pofA"] - 12, Z["pofA"], "ciemność przed pof"), (Z["pofD"] - 5, Z["pofD"], "remis: wszystko cichnie")]  # tego nie ma jeszcze w scenariuszu (S.CISZA)

if __name__ == "__main__":
    for n, v in list(globals().items()):
        if n.isupper() and n not in ("TU", "S", "Z", "OD", "SLOWA", "KOSMICI", "_G", "_DL", "U"):
            w = v if isinstance(v, (list, tuple)) else [v] if isinstance(v, (int, float)) else None; print("%-9s" % n, "  ".join("%s=%s" % (":".join(str(round(y) if isinstance(y, float) else y) for y in x) if isinstance(x, tuple) else round(x, 1), "%s+%g" % (lambda g: (g[0], g[1]))(S.gdzie(x[0] if isinstance(x, tuple) else x))) if not isinstance(x, tuple) or x[0] > 9 else str(x) for x in w) if w and not isinstance(w[0], str) else v)
