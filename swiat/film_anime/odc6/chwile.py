# -*- coding: utf-8 -*-
"""Chwile odcinka 6, których nie ma wprost w tabeli: kiedy chlupie błoto, kiedy bije serce, kiedy pada która bramka, kiedy mały robi krok.
Liczone TYLKO ze scenariusza, więc po zmianie długości kwestii wszystko przesuwa się samo. Obraz może brać te same klatki (kroki, upadki bramki, podmuchy, mignięcia).
PYTHONUTF8=1 python -B swiat/film_anime/odc6/chwile.py         → wypisuje wszystkie chwile, w klatkach filmu i sceny
PYTHONUTF8=1 python -B swiat/film_anime/odc6/chwile.py slowa   → z gotowych nagrań (robocze/film_anime6/dzwiek/glosy.json) spisuje, kiedy zaczyna się które słowo: slowa.json obok; robi to samo `dzwiek.py wszystko`"""
import json, os, re, sys
os.environ["ODC"] = "6"
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402, F401
import scenariusz as S  # noqa: E402
Z = S.ZD
_G = {q["id"]: q for q in S.GLOSY}
od, do = lambda i: _G[i]["od"], lambda i: _G[i]["do"]


def U(s, n): q = S.SCENY[s]; return q["od"] + (q["ujecia"][n - 1] if n <= len(q["ujecia"]) else q["n"])  # początek n-tego ujęcia sceny w klatkach filmu
def rowno(a, b, n): return [a + (b - a) * i / n for i in range(n)]  # n równych kroków od a, ostatni kończy się w b
def co(a, b, k): return [a + k * i for i in range(max(0, int((b - a - 0.01) // k) + 1))]  # co k klatek od a, przed b


# ------------------------------------------------------------------ słowa wewnątrz kwestii
_slownik = os.path.join(OD.DOM, "dzwiek", "slowa.json"); _q = json.load(open(_slownik, encoding="utf-8")) if os.path.exists(_slownik) else {}
SLOWA = {i: {int(k): f for k, f in q["slowa"].items()} for i, q in _q.items() if i in _G and q["rom"] == _G[i]["rom"]}  # id → {które miejsce w zapisie „rom”: klatka od początku kwestii}, spisane z nagrań; czego tu nie ma, jest szacowane z zapisu
_DL = {i: q["dl"] for i, q in _q.items()}  # długość nagrania, z którego spisano słowa; przy innej długości słowa przesuwają się w tej samej proporcji
def _waga(t): m = len(re.findall(r"[aiueoāīūēō]|n(?![aiueoāīūēōy])", t.lower())) + len(re.findall(r"[āīūēō]", t.lower())); return 3.4 * m + 8.2 * t.count("…") + 1.3 * t.count(",") + 5.3 * len(re.findall(r"[.!?](?=\s)", t))  # te same liczby co plan.szacuj
def _szac(r, k): return (4 * (k > 1) + _waga(r[:k])) / (11.3 + _waga(r))  # jaka część kwestii mija, zanim zacznie się k-ta litera zapisu


def _litera(i, k):  # klatka filmu, w której zaczyna się k-ta litera zapisu „rom”
    if k in SLOWA.get(i, {}): return od(i) + round(SLOWA[i][k] * (do(i) - od(i)) / _DL[i])
    return od(i) + round((do(i) - od(i)) * _szac(_G[i]["rom"], k))


def wyraz(i, s): return _litera(i, _G[i]["rom"].index(s))  # klatka, w której zaczyna się podany fragment zapisu


def slowo(i, n):  # klatka, w której zaczyna się n-te zdanie kwestii (0 = początek); przerwa z „…” jest przed nim
    r = _G[i]["rom"]; z = [m.end() for m in re.finditer(r"[.!?]\s+…*", r)]; return _litera(i, z[min(n, len(z)) - 1]) if n and z else od(i)


def kres(i): return od(i) + (round(_q[i]["kon"] * (do(i) - od(i)) / _DL[i]) if "kon" in _q.get(i, {}) else do(i) - od(i) - 2)  # klatka, w której głos naprawdę cichnie: 2–4 klatki przed końcem kwestii w planie; tak liczą ją sceny


def po_przerwie(i): return od(i) + round(_q[i]["prz"] * (do(i) - od(i)) / _DL[i]) if _q.get(i, {}).get("prz") else slowo(i, 1)  # klatka, w której głos wraca po najdłuższej ciszy w środku kwestii; w scenach to „drugie zdanie”


def spisz(r, g):  # zapis „rom” i głośność nagrania co klatkę → {miejsce w zapisie: klatka}; przerwy w nagraniu są dopasowane do znaków przestankowych, słowa między nimi rozłożone według liczby sylab
    n = len(g); glosno = [x > 0.07 for x in g]; a0 = glosno.index(True) if True in glosno else 0; b0 = n - glosno[::-1].index(True) if True in glosno else n; dziury = []; f = a0
    while f < b0:
        if glosno[f]: f += 1; continue
        k = f
        while k < b0 and not glosno[k]: k += 1
        if k - f >= 2: dziury.append((f, k))
        f = k
    znaki = [(m.end(), 1.0 if re.search(r"[.!?…]", m.group()) else 0.35) for m in re.finditer(r"[.!?,…]+\s*…*", r) if 0 < m.start() and m.end() < len(r)]; szac = lambda k: a0 + (b0 - a0) * _szac(r, k)
    J, L = len(znaki), len(dziury); K = [[(0.0, None)] * (L + 1) for _ in range(J + 1)]  # najtańsze dopasowanie w tej samej kolejności: znak bez przerwy, przerwa bez znaku albo para
    for j in range(J + 1):
        for l in range(L + 1):
            w = []
            if j: w.append((K[j - 1][l][0] + 9 * znaki[j - 1][1], "znak"))
            if l: w.append((K[j][l - 1][0] + 0.8 * min(14, dziury[l - 1][1] - dziury[l - 1][0]), "dziura"))
            if j and l: w.append((K[j - 1][l - 1][0] + 0.45 * abs(szac(znaki[j - 1][0]) - dziury[l - 1][1]), "para"))
            if w: K[j][l] = min(w)
    pary, j, l = [], J, L
    while j or l:
        c = K[j][l][1]
        if c == "para": pary.append((znaki[j - 1][0], *dziury[l - 1]))
        j, l = j - (c != "dziura"), l - (c != "znak")
    kot = [(0, a0)] + sorted(pary); w = {}
    for q, (k0, *x) in enumerate(kot):
        k1, konc = (kot[q + 1][0], kot[q + 1][1]) if q + 1 < len(kot) else (len(r), b0); pocz = x[-1]; cale = _waga(r[k0:k1].rstrip(" .!?,…")) or 1
        for m in re.finditer(r"(?<![^\s…-])[^\s…-]", r[k0:k1]): w[k0 + m.start()] = round(pocz + (konc - pocz) * min(1, _waga(r[k0:k0 + m.start()]) / cale), 1)
    return w


def niepasujace():  # kwestie, których nagrania leżą gdzie indziej niż w planie; None, gdy nagrań jeszcze nie ma. W glosy.json są klatki, w których głos naprawdę słychać, więc parę klatek różnicy to nie błąd
    k = os.path.join(OD.DOM, "dzwiek"); p, s = os.path.join(k, "glosy.json"), os.path.join(k, "glosy_surowe.npy")
    if not os.path.exists(p) or not os.path.exists(s): return None
    import numpy as np
    g = json.load(open(p, encoding="utf-8")); n = len(np.load(s, mmap_mode="r")); w = [i for i, q in _G.items() if i not in g or not (q["od"] - 3 <= g[i]["od"] <= q["od"] + 9 and q["od"] < g[i]["do"] <= q["do"] + 4)]
    return w or ["długość całej ścieżki: %d zamiast %d klatek" % (round(n / 1600), S.N)] * (abs(n - S.N * 1600) > 1600)


def _cisza(g):  # koniec najdłuższej ciszy w środku nagrania, ta sama miara co A.przerwa w scenach
    n = len(g); naj, k, a = 3, None, None
    for q in range(int(0.12 * n), int(0.92 * n) + 1):
        if q < n and g[q] < 0.1:
            a = q if a is None else a
            if q - a + 1 > naj: naj, k = q - a + 1, q + 1
        else: a = None
    return k


def slowa():  # z glosy.json robi slowa.json
    g = json.load(open(os.path.join(OD.DOM, "dzwiek", "glosy.json"), encoding="utf-8")); w = {i: dict(rom=q["rom"], dl=q["do"] - q["od"], kon=g[i]["do"] - q["od"], prz=(_cisza(g[i]["glosnosc"]) or 0) and _cisza(g[i]["glosnosc"]) + g[i]["od"] - q["od"], slowa={k: round(f + g[i]["od"] - q["od"], 1) for k, f in spisz(q["rom"], g[i]["glosnosc"]).items()}) for i, q in _G.items() if g.get(i, {}).get("glosnosc")}
    json.dump(w, open(_slownik, "w", encoding="utf-8"), ensure_ascii=False, indent=0); print("słowa spisane z %d nagrań" % len(w))


# ------------------------------------------------------------------ część 1: lampa, dach, błoto
KULEJE = [(U("lampa6", 5) + 6, "zdrowa"), (U("lampa6", 5) + 34, "chora"), (U("lampa6", 6) - 1, "zdrowa")]  # Siódemka odchodzi: krok zdrową łapą, chora długo wisi w powietrzu i staje ostrożnie, odpoczynek, i jeszcze jeden krok tuż przed cięciem
SKRZYDLO = [od("g002") + d for d in (2, 12, 26)]; HOPLA = [od("g002") + d for d in (8, 17)]  # „HI!”: skrzydło u góry; mały ląduje po podskokach
GLOWY8 = [od("g003") + 8 * k / 7 for k in range(8)]  # osiem głów wyskakuje po kolei, goryl ostatni
PLATKI = [U("dach6", 1) + 6 + d for d in (0, 31, 55, 97, 118, 187, 204, 232) if d + 6 < S.SCENY["dach6"]["n"] - 20]  # pojedyncze płatki, które słychać


def walc(a, b, k):  # błotny takt na trzy między dwiema chwilami: chlup, chlup, plask; k: ile mniej więcej klatek ma uderzenie
    n = 3 * max(1, round((b - a) / (3 * k))); return [(f, ("chlup", "chlup", "plask")[i % 3]) for i, f in enumerate(rowno(a, b, n))]


DREPCZE = [U("dach6", 1) + 6 * k for k in range(3)]; NAJEZA = Z["ogon"] + 2; KLEPIE = Z["ogon"] + 22  # mały idzie po śniegu; ogon się najeża; łapa ląduje na ogonie
BLOTO = [walc(U("bloto6", 2), Z["kich"], 9.5), walc(Z["GOLA"], Z["padaA"], 6), walc(Z["padaA"] + 18, Z["GOLB"], 9.5), walc(Z["GOLB"], Z["GOLC"], 10), walc(Z["GOLC"], S.SCENY["bloto6"]["do"], 10)]  # pięć kawałków walca w pierwszej kałuży
WPADA = Z["CHLUP"] + 2; SZKLO = Z["CHLUP"] + 11  # w CHLUP wody dotyka sam płatek; piłka wpada dwie klatki później, wyskakuje i uderza nas w obiektyw
OTRZAS = (Z["otrzas"] - 4, Z["otrzas"] + 14)  # czarny otrząsa się, co 2 klatki w drugą stronę
JEDZIE = (Z["podanieA"] + 8, Z["GOLA"] - 6)  # rudy jedzie na brzuchu, aż do swoich kaloszy
LEZA = (Z["GOLB"] + 14, Z["GOLC"] - 8)  # po przeskokach leży w błocie coraz więcej szopów: dwa, potem piąty
BRAMKI = [(Z["padaA"] + 7, Z["padaA"] + 14), (Z["GOLB"] + 6, Z["GOLB"] + 13), (Z["GOLC"] + 6, Z["GOLC"] + 13)]  # bramka z patyków: zaczyna się chwiać, leży
STAWIAJA = [Z["padaA"] + 22, Z["padaA"] + 27, Z["GOLB"] + 24]  # jeden słupek, drugi słupek; po drugim golu już oba naraz
KAP = co(Z["kap"], U("trener6", 2), 12) + [f for a, b in ((3, 4), (5, 7)) for f in co(U("trener6", a) + 6, U("trener6", b), 24)] + [Z["notes"] + 18]  # krople z dzioba gołębia: najpierw co 12, potem rzadziej, bo mówi
KIWA = (Z["kiwa"], Z["kiwa"] + 6)  # gołąb kiwa raz: głowa w dół i, już ciszej, z powrotem
STAWIA = [od("g019") + d for d in (7, 15, 23, 31, 38)]  # wychodzi z kałuży, krok po kroku, aż za kadr
SPADAJA = (Z["koszulki"] + 16, Z["koszulki"] + 19)  # gołąb wyrzuca koszulki z pudła: jedna spada na głowę rudego, druga na głowę czarnego
KRESKI11 = (Z["notes"] + 3, Z["notes"] + 9)  # w notatniku: jeden i jeden
DWOJE = (wyraz("g020", "Omae"), wyraz("g020", "ore"))  # „ty” i „ja”: dwie kreski jedenastki na koszulce
KROPLE = [Z["krople"] + d for d in (0, 7, 12, 16, 19, 21.5, 23.5)]; DACH7 = Z["cien7"] + 3  # pierwsze krople; łapa nad głową, tu deszcz na chwilę cichnie
ODDECH = Z["plask"] + 8  # kartka na pyszczku unosi się od oddechu
KREDKA = [(Z["kreska"] + 2, Z["szalik"] - 2), (Z["szalik"], od("g025") - 1)]  # pazur jedzie po kresce na kartce i dalej, już po szaliku

# ------------------------------------------------------------------ część 1: północ, droga
KORALIK = [(Z["koralik"], Z["STRZAL6"] - 1), (Z["PODANIE"], Z["STRZAL21"] - 1)]  # piłka jedzie po nitce; druga jazda jest zupełnie bez dźwięku
KOKARDY = [(Z["KOKARDA6"], 1.0), (Z["STRZALd1"] + 9, 0.7), (Z["STRZALd2"] + 8, 0.8), (Z["STRZALd3"] + 7, 1.0), (Z["GOL11"], 1.1), (Z["GOL21"], 1.3)]  # klatka, w której piłka jest w bramce, i jak mocno; nitka dopiero wtedy zaczyna owijać
SUPLY = [f + k for (f, _), k in zip(KOKARDY, (12, 10, 8, 9, 11, 11))]  # a tu zaciska się supeł
PADAJA = [(Z["pada6"], Z["pada6"] + 9), (Z["GOL11"] + 9, Z["GOL11"] + 17), (Z["GOL21"] + 8, Z["GOL21"] + 17)]  # bramka z patyków stoi jeszcze chwilę i siada
SZOPY = [Z["pada6"] + 14 + 5 * k + 0.7 * (k % 2) for k in range(3)]  # trzy klaśnięcia szopów na płocie
MECZE = [(U("droga6", 1), Z["STRZALd1"], U("droga6", 3)), (U("droga6", 3), Z["STRZALd2"], U("droga6", 4)), (U("droga6", 4), Z["STRZALd3"], U("droga6", 6))]  # początek, kopnięcie, koniec
WZDYCHA = Z["STRZALd3"] - 12  # bramkarz w pudełku wzdycha tuż przed strzałem
PAZURY = [wyraz("g036", "zero") + 3 * k for k in range(3)]  # rudy liczy na pazurach

# ------------------------------------------------------------------ część 2: finał
SLIZG = (Z["slizg"] + 5, Z["slizg"] + 24)  # młody Nine: jeden krok, potem na brzuchu przez pół boiska
TRZY = [Z["TRZECH"] + d for d in (9, 13, 21)]  # trzy piłki: mamut łapie, ośmiorniczka łapie, szczeniak rzuca się po trzecią i ląduje na brzuchu, a ona (GOL01) wpada
KALOSZE = co(Z["MLYN"], od("g043") - 2, 3.1)  # osiem kaloszy w kontrataku
MLOT = (Z["mlot"], Z["STRZAL11"] - 2)  # rudy fruwa na szaliku; cztery okrążenia, coraz szybciej
KOLA = [Z["mlot"] + (Z["STRZAL11"] - Z["mlot"]) * (1 - (1 - q) ** 1.35) for q in (0, 0.27, 0.53, 0.77)]
_B = (od("g048") - Z["patrzy"]) / 3  # odstęp uderzeń serca: patrzy na łapę, na brata, na łapę
SERCE = [od("g048") - _B * k for k in range(int((od("g048") - Z["zwalnia"] - 3) / _B), -1, -1)] + ([od("g048") + _B] if od("g048") + _B < Z["PODANIE"] - 3 else [])
PYTANIE = (od("g048") - 3 * _B, od("g048") - 2 * _B); PUSTE = od("g048") - _B; ODPOWIEDZ = od("g048")  # dwie nuty rudego; uderzenie, na którym odpowiedź zawsze przychodziła, a teraz jest puste; odpowiedź o jedno uderzenie później
KROKI_G = co(Z["BIEGNIE"], S.SCENY["podanie6"]["do"] - 1, 4)  # gołąb biegnie: raz w całym serialu

# ------------------------------------------------------------------ część 2: karton, świt, nikt
SZARPIE = [Z["ciagnie"] + d for d in (2, 9, 17, 24)]  # czarny ciągnie brata za nogę, razem z kartonem
POCIAGA = (U("szalik6", 3) + 1, od("g062") - 5)  # rudy pociąga nosem
ROZWIJA = (Z["idzie6"], Z["NAPINA"]); PEKA = Z["GRYZIE"] + 6  # szalik rozwija się aż do końca; włókna puszczają, potem koniec jest wolny
KOPYTKA = co(Z["idzie6"] + 2, Z["NAPINA"], 9.5)  # rudy idzie pod górę obok Nine'a
ECHA = [(Z["echo1"], 0.45), (Z["echo2"], 0.18)]  # „RED!!” odbija się od pustych trybun
RZUT = Z["echo1"] + 3; NAPIETY = Z["echo1"] + 14  # rzuca szalikiem w puste miejsce; szalik napina się na całą długość
PLACZE = [Z["komin"] + 3 + 7 * k for k in range(5)]  # goryl za kominem
PIORO = od("g071") - 1; LOT = (Z["obrecz"] + 7, Z["obrecz"] + 22, Z["obrecz"] + 37)  # gołębiowi odrywa się pióro; kamera rusza dookoła dachu, jest najszybsza, staje

# ------------------------------------------------------------------ część 3
TUP = co(Z["tup"], U("druga_strona", 2) - 1, 5)  # mały idzie dookoła dachu
STYK = Z["pasuje"] + 12  # końce szalika stykają się co do nitki
MACHA = [Z["macha"] + 5 * k for k in range(1, 11)]  # czarny macha; od `gasnie` + 6 coraz słabiej
MOC = [k / 7 for k in range(8)]  # siła kopnięć w S.SERIA: 0 to „pof” małego, 1 to huk
PORY = [("deszcz6", 0), ("snieg", 3), ("slonce", 5), ("deszcz6", 6)]  # deszcz, śnieg, słońce, deszcz: od którego kopnięcia która pora
LADUJE = (3, 8, 8, 8, 7, 6, 5, 4)  # po ilu klatkach od kopnięcia ląduje piłka z S.SERIA: kałuża, kałuża, kałuża, śnieg, śnieg, i trzy razy tekturowy brat
PULS = co(Z["BUM"] + 8, Z["Gmamut"], (Z["Gmamut"] - Z["BUM"]) / round((Z["Gmamut"] - Z["BUM"]) / 8))  # kopnięcia same stały się bębnem i bije on dalej pod kałużami
GOLE = [(Z["Gmamut"], 1), (Z["Gglowy"], 3), (Z["Gosiem"], 8)]  # kto strzela i ile piłek: mamut jedną, każda głowa po jednej, ośmiornica osiem
PODAJE = [Z["Gmamut"]] + [Z["Gglowy"] + d for d in (0, 3.5, 8)] + [Z["Gosiem"] + 2.3 * i for i in range(8)]  # czarny podaje: jedna, trzy i osiem piłek
SIATKI = [Z["Gmamut"] + 9] + [Z["Gglowy"] + d for d in (7, 11.5, 16)] + [Z["Gosiem"] + 6 + 2.3 * i for i in range(8)]  # piłka w siatce
LICZY = [od("g079") + 4 + 3.1 * (k + 0.5) for k in range(10)]  # sędzia liczy łapą po głowach; dziesiąte kiwnięcie trafia w puste miejsce
PILKI = [(f + d, k) for k, (f, d) in enumerate([(Z["Gmamut"] + 4, 0)] + [(Z["Gglowy"] + 3, 4.5 * i) for i in range(3)] + [(Z["Gosiem"] + 2, 2.3 * i) for i in range(8)])]
SKACZE = ((U("razem6", 1) + 2, U("razem6", 1) + 10), (U("razem6", 1) + 38, U("razem6", 1) + 44)); WCHODZI9 = [Z["nine"] + d for d in (7, 10, 22)]  # mały zrywa się: odbija się, ląduje; Nine'a widać zza komina, krok, krok
PARASOL9 = po_przerwie("g087") + 2  # Nine przesuwa parasol nad czarnego
PIESN = (Z["spiewa"] + 6, od("g088") - 6)  # rudy poleruje kubek ogonem i śpiewa
MIG = (Z["mig"], Z["mig"] + 10)  # błysk z odcinka 1
BIEGNA = co(U("sekret6", 1) + 6, Z["lapie"] - 1, 2.5); NOZKI = co(Z["lapie"] + 2, od("g095") + 2, 2.5) + [od("g095") + d for d in (5, 8.5, 13)]  # nóżki małego biegną po śniegu, potem w powietrzu, coraz wolniej
DACH8 = Z["daszek"] + 15  # łapa Siódemki kładzie się nad głową małego i śnieg przestaje na niego padać
WEZLY = (Z["wezel"] + 17, od("g099") + int(0.8 * (kres("g099") - od("g099")))); POMPKI = [Z["balon"] + d for d in (2, 7, 12)]; NADYMA = (POMPKI[2] + 2, od("g101") + 4)  # dwa węzły, drugi z całej siły; mały pęcznieje w trzech pompnięciach, a potem wisi i skrzypi jak balon
BLYSK8 = po_przerwie("g102") + 11  # mignięcie: ci sami, mali, w błocie
MARSZ = [f for f in co(Z["ruszaja"], S.SCENY["tunel6"]["do"], 9)]  # obie drużyny idą, ta sama łapa
CISZA = [(Z["PODANIE"], Z["STRZAL21"], "piłka jedzie po nitce: nie ma nic"), (PEKA + 2, PEKA + 8, "szalik puścił"), (do("g096") + 1, do("g096") + 8, "słowo dane")]  # poza tym, co jest w S.CISZA

if sys.argv[1:] == ["slowa"] and __name__ == "__main__": slowa()
elif __name__ == "__main__":
    def _s(x): return "%s=%s+%g" % (round(x, 1), *(lambda g: (g[0], round(g[1], 1)))(S.gdzie(x)))
    for n, v in list(globals().items()):
        if n.isupper() and n not in ("TU", "S", "Z", "OD", "SLOWA", "_G", "_DL", "U", "_B", "MOC", "PORY"):
            w = list(v) if isinstance(v, (list, tuple)) else [v]; w = [y for x in w for y in (x if isinstance(x, list) else [x])]
            print("%-9s" % n, "  ".join(_s(x) if isinstance(x, (int, float)) else ":".join(_s(y) if isinstance(y, (int, float)) and y > 99 else str(round(y, 2) if isinstance(y, float) else y) for y in x) if isinstance(x, tuple) else str(x) for x in w))
