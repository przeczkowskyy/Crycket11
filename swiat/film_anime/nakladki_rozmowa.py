# -*- coding: utf-8 -*-
"""Napisy rozmów, wspólne dla odcinków od 3. Żadna kwestia nie jest tu wpisana ręcznie: treść, kolejność i klatki bierze z GLOSY w scenariusz.py odcinka, a chwilę każdego słowa z robocze/film_anime<numer>/dzwiek/glosy.json (głośność klatka po klatce). Póki nagrań nie ma, słowa rozkładają się równo między od i do.
en: „^” przed słowem = akcent (większe, w barwie postaci), „/” = druga plansza, gdy w głosie jest tam pauza, inaczej drugi wiersz; jp: drobniej nad angielskim. Napis zostaje ZOSTAJE klatek po zdaniu, ale nigdy nie wchodzi na następną kwestię ani o włos za cięcie.
Układ jest jeden dla wszystkich (wysokość liter, linia pisma, odstępy), postać poznaje się po piśmie i barwie. To, co należy do odcinka, dopisuje jego nakladki_zdania.py: wyjątki dla pojedynczych kwestii (WYJATKI) i zdania z własnym rysunkiem (@osobno).
ODC=4 PYTHONUTF8=1 python -B swiat/film_anime/nakladki_rozmowa.py   → tabela: kwestia, plansza, klatki słów"""
import itertools, math
import cv2
import numpy as np
import odcinek  # noqa: F401  (ustawia foldery odcinka, zanim ktoś sięgnie po scenariusz)
import nakladki_pismo as P
import nakladki_os as O
import scenariusz as SC
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_wspolne import japonski
H0, AKC, SZER, DOL, ODST, EJ = 66, 1.16, 860, 1400, 27, 40  # wysokość liter, ile razy większy akcent, najszerszy wiersz, linia pisma ostatniego wiersza, odstęp wierszy, wielkość japońskiego
ZOSTAJE, PAUZA, PRZED = 10, 6, 2  # ile klatek po zdaniu, od ilu klatek ciszy „/” robi nową planszę, o ile klatek słowo wyprzedza głos
SL, GR = (88, 16, 74), (12, 16, 62)  # śliwka Lady Eight, granat Dziewiątki
CZERW, ZIEL = ((255, 92, 88), (222, 34, 48)), ((130, 240, 140), (28, 176, 92))  # tusz pieczątek: odrzucony, przyjęty


def _st(g, d, ob, nier=0.2, skok=0.0, kat=0.0, gruba=0.0):
    return dict(g=g, d=d, ob=ob, nier=nier, skok=skok, kat=kat, spod=0.045, gruba=gruba)


P.FONTY.update(rock="rocknrollone/RocknRollOne-Regular.ttf", teg="newtegomin/NewTegomin-Regular.ttf")
P.STYLE.update({  # …a: akcent
    "r_pingwin": _st((255, 250, 236), (255, 234, 200), [(0.115, TUSZ)], 0.25, 0.012, 1.2), "r_pingwina": _st((255, 230, 112), (255, 190, 50), [(0.115, TUSZ)], 0.25, 0.012, 1.2),
    "r_kotek": _st(BIEL, (255, 236, 220), [(0.045, (255, 128, 36)), (0.130, TUSZ)], 0.12), "r_koteka": _st((255, 176, 92), (255, 120, 30), [(0.035, BIEL), (0.130, TUSZ)], 0.12),
    "r_goryl": _st(BIEL, (222, 208, 255), [(0.125, TUSZ)], 0.45, 0.015, 0.8), "r_goryla": _st((214, 164, 255), (158, 92, 246), [(0.03, BIEL), (0.135, TUSZ)], 0.45, 0.015, 0.8),
    "r_pajeczyca": _st(BIEL, (255, 186, 220), [(0.120, SL)], 0.2, gruba=0.012), "r_pajeczycaa": _st((255, 120, 190), (240, 60, 150), [(0.035, BIEL), (0.135, SL)], 0.2, gruba=0.012),
    "r_golab": _st((240, 248, 250), (196, 216, 224), [(0.115, TUSZ)], 0.1), "r_golaba": _st((120, 236, 216), (58, 190, 180), [(0.115, TUSZ)], 0.1),
    "r_mama": _st((255, 250, 250), (255, 216, 228), [(0.120, TUSZ)], 0.2), "r_mamaa": _st((255, 176, 200), (255, 130, 170), [(0.120, TUSZ)], 0.2),
    "r_dziewiatka": _st((255, 246, 208), (238, 196, 100), [(0.125, GR)], 0.0), "r_dziewiatkaa": _st((255, 224, 110), (232, 150, 28), [(0.030, (255, 250, 224)), (0.140, GR)], 0.0),
    "r_urzednik": _st((250, 250, 246), (232, 234, 240), [(0.130, TUSZ)], 1.1, 0.010, 0.4, 0.022), "r_urzednika": _st(*CZERW, [(0.035, BIEL), (0.140, TUSZ)], 1.1, 0.010, 0.4, 0.022), "r_zielony": _st(*ZIEL, [(0.035, BIEL), (0.140, TUSZ)], 1.1, 0.010, 0.4, 0.022),
    "r_komentator": _st(BIEL, (226, 244, 204), [(0.120, TUSZ)], 0.0), "r_komentatora": _st((214, 255, 92), (140, 224, 20), [(0.035, BIEL), (0.135, TUSZ)], 0.0),
    "r_sedzia": _st((222, 224, 232), (222, 224, 232), [(0.120, TUSZ)], 0.0), "r_sedziaa": _st((255, 222, 40), (255, 222, 40), [(0.130, TUSZ)], 0.0)})
PISMO = dict(pingwin=("pop", 0.045), kotek=("kanit", 0.045), goryl=("dela", 0.040), pajeczyca=("playfair", 0.060), golab=("anton", 0.050), mama=("rock", 0.050), dziewiatka=("abril", 0.050), urzednik=("teg", 0.080), komentator=("barlow", 0.045), sedzia=("anton", 0.085))  # pismo i prześwit między literami; urzędnik pisze litera po literze, jak maszyna; komentator jak pasek w telewizji, sędzia płasko, w barwie żółtej kartki
# x, y: środek i linia pisma ostatniego wiersza; szer: najszerszy wiersz; styl: {słowo: styl}; plansze: False = zawsze razem, True = zawsze osobno; zostaje: klatek po zdaniu; do: klatka końca (tylko ze zdarzenia w ZD); po_pauzie: {numer słowa: która pauza w głosie}
WYJATKI, OSOBNE = {}, {}  # OSOBNE: id → funkcja(k, kwestia)


def osobno(id):
    def w(fun):
        OSOBNE[id] = fun; return fun
    return w


# ------------------------------------------------------------------ kiedy pada które słowo
def _glos(g):  # głośność kwestii klatka po klatce od jej początku; None, dopóki nie ma nagrania
    q = O.GLOS.get(g["id"]); q = q and q.get("glosnosc"); return np.float32(q) if q and max(q) > 0 else None


def rozloz(wagi, sily, L, n):
    """Kawałki tekstu (słowa albo znaki) na klatki głosu. wagi: ile trwa kawałek, sily: jak mocny znak przestankowy po nim stoi (0: żaden), L: głośność albo None, n: ile klatek trwa kwestia → klatka wejścia każdego kawałka i {numer kawałka po pauzie: jej długość}.
    Pauzy w głosie trafiają na znaki przestankowe, choć zdanie angielskie ma inny szyk niż japońskie: wybiera się takie pary, przy których tekst i głos są najbliżej siebie"""
    L = np.r_[0, 0, np.ones(max(3, n - 5)), 0, 0, 0] if L is None else L; V = L > max(0.05, 0.14 * float(np.percentile(L, 90))); a, b = np.flatnonzero(V)[[0, -1]]; ciche, i = [], a
    while i <= b:  # dziury krótsze niż 4 klatki to spółgłoski, dłuższe to pauzy
        if not V[i]:
            j = i
            while not V[j]: j += 1
            if j - i < 4: V[i:j] = True
            else: ciche.append((i, j))
            i = j
        i += 1
    c = np.r_[0, np.cumsum(V)] / V.sum(); T = np.r_[0, np.cumsum(wagi)] / sum(wagi); br = [i + 1 for i, s in enumerate(sily[:-1]) if s]; naj = (0.0, (), ())
    for m in range(1, min(len(br), len(ciche), 5) + 1):
        for B in itertools.combinations(br, m):
            for Q in itertools.combinations(ciche, m):
                q = sum(abs(T[i] - c[p]) - 0.14 - 0.05 * sily[i - 1] - 0.012 * min(k - p, 14) for i, (p, k) in zip(B, Q))
                if q < naj[0]: naj = (q, B, Q)
    od = [(0, a)] + [(i, k) for i, (_, k) in zip(naj[1], naj[2])]; do = [(i, p) for i, (p, _) in zip(naj[1], naj[2])] + [(len(wagi), b + 1)]; w = []
    for (i, f0), (j, f1) in zip(od, do):
        for s in range(i, j): w.append(f0 if s == i else int(np.searchsorted(c, c[f0] + (c[f1] - c[f0]) * (T[s] - T[i]) / (T[j] - T[i]) - 1e-6)))
    return [max(0, q - PRZED) for q in w], {i: k - p for i, (p, k) in zip(naj[1], naj[2])}


def _sila(t):  # jak mocna pauza należy się po tym słowie albo znaku
    t = t.rstrip("”’」"); return 0 if not t else {"…": 4, ".": 3.5, "!": 3.5, "?": 3.5, "。": 4, "！": 3.5, "？": 3.5, ":": 3, ",": 2, "、": 2.5}.get(t[-1], 0)


def _szer(slowa, kto, styl, h):  # szerokości słów i całego wiersza
    n, sw = PISMO[kto]; w = [P.szer_slowa(t, n, h * (AKC if a else 1), sw) for t, a, *_ in slowa]; return w, sum(w) + 0.36 * h * (len(w) - 1)


def _wiersze(slowa, kto, szer):  # słowa jednej planszy → najwyżej dwa wiersze, możliwie równe; łamie chętnie po znaku przestankowym, a niechętnie w środku akcentu
    if _szer(slowa, kto, None, H0)[1] <= szer or len(slowa) < 2: return [slowa]
    def ile(i): a, b = (_szer(q, kto, None, H0)[1] for q in (slowa[:i], slowa[i:])); return max(a, b, 0.6 * szer) + 0.10 * a - 110 * bool(_sila(slowa[i - 1][0])) + 90 * (slowa[i - 1][1] and slowa[i][1])
    i = min(range(1, len(slowa)), key=ile); return [slowa[:i], slowa[i:]]


def _uloz():  # GLOSY → KWESTIE: plansze z gotowymi miejscami i klatkami słów
    w = []; G = SC.GLOSY
    for nr, g in enumerate(G):
        if not g["en"]: continue
        wy = WYJATKI.get(g["id"], {}); n = g["do"] - g["od"]; L = _glos(g); od = g["od"]; nast = min((q["od"] for q in G[nr + 1:]), default=SC.N)
        sl = [(t.replace("^", ""), "^" in t, cz) for cz, q in enumerate(g["en"].split("/")) for t in q.split()]; si = [5 if i + 1 < len(sl) and sl[i + 1][2] != q[2] else _sila(q[0]) for i, q in enumerate(sl)]
        kl, pary = rozloz([sum(z.isalnum() for z in t) + 1.4 for t, _, _ in sl], si, L, n)
        for i, p in wy.get("po_pauzie", {}).items(): kl[i] = max(kl[i - 1] + 1, _pauzy(L)[p] - PRZED) if L is not None and len(_pauzy(L)) >= (p + 1 if p >= 0 else -p) else kl[i]
        kl = [od + min(q, max(0, n - 8)) for q in kl]; kon = min(wy.get("do") or g["do"] + wy.get("zostaje", ZOSTAJE), nast, SC.N); c = min((q for q in O.CIECIA if q >= g["do"] - 1), default=SC.N)
        if c <= kon + 5 and not wy.get("do"): kon = min(c, nast)  # najbliższe cięcie zmiata napis
        jz = list(g["jp"]); jk, _ = rozloz([0.25 if _sila(z) or z in "「」" else 1.7 if "一" <= z <= "鿿" else 1.0 for z in jz], [_sila(z) for z in jz], L, n); jk = [od + q for q in jk]
        if g["kto"] in ("pingwin", "goryl", "mama", "urzednik"): sl = [(t.replace("…", "..."), a, cz) for t, a, cz in sl]  # w japońskich czcionkach wielokropek wisi w połowie wysokości
        gr = [i for i in range(1, len(sl)) if sl[i][2] != sl[i - 1][2]]; razem = wy.get("plansze")
        if razem is None: osob = [i for i in gr if pary.get(i, 0) >= PAUZA or (L is None and _sila(sl[i - 1][0]) >= 3.5) or max(_szer([s for s in sl if s[2] == cz], g["kto"], None, H0)[1] for cz in range(len(gr) + 1)) > SZER * 1.12]
        else: osob = gr if razem else []
        pl = []; br = [0, *osob, len(sl)]
        for a, b in zip(br, br[1:]):
            czesci = [[(*sl[i], kl[i]) for i in range(a, b) if sl[i][2] == cz] for cz in sorted({sl[i][2] for i in range(a, b)})]; sz = wy.get("szer", SZER); wi = czesci if len(czesci) > 1 else _wiersze(czesci[0], g["kto"], sz); s = min(1, sz / max(_szer(q, g["kto"], None, H0)[1] for q in wi)); y0 = kl[a] if a else od
            y1 = kl[b] if b < len(sl) else kon; h = H0 * s * wy.get("skala", 1); X, Y = wy.get("x", 500), wy.get("y", DOL); wie = []
            for q in wi[::-1]:
                m, c_ = _szer(q, g["kto"], None, h); x = X - c_ / 2; r = []
                for (t, ak, _, f), z in zip(q, m): r.append(dict(t=t, ak=ak, f=f, x=x, y=Y, h=h * (AKC if ak else 1), sz=z, st=wy.get("styl", {}).get(t, "r_" + g["kto"] + ("a" if ak else "")))); x += z + 0.36 * h
                wie.insert(0, r); Y -= h + ODST * s
            pl.append(dict(od=y0, do=y1, wiersze=wie, gora=Y + ODST * s - max(0, (AKC - 1) * h * any(q["ak"] for q in wie[0])), x=X))
        gora = min(p["gora"] for p in pl)
        for p in pl:  # plansze jednej kwestii zaczynają się na tej samej wysokości: czyta się wciąż w tym samym miejscu, a japońska linijka stoi
            dy = min(q[0]["y"] for q in p["wiersze"]) - min(q[0]["y"] for r in pl for q in r["wiersze"])
            for q in (q for r in p["wiersze"] for q in r): q["y"] -= dy
        w.append(dict(id=g["id"], kto=g["kto"], od=od, do=kon, koniec=g["do"], plansze=pl, jp=g["jp"], jk=jk, x=pl[0]["x"], gora=gora))
    return w


def _pauzy(L):  # klatki, w których głos rusza po każdej pauzie
    V = L > max(0.05, 0.14 * float(np.percentile(L, 90))); q = np.flatnonzero(V); return [int(b) for a, b in zip(q, q[1:]) if b - a > 4]


# ------------------------------------------------------------------ rysowanie
@pam
def _poswiata(t, n, h, st, sw):  # ciemna mgiełka pod słowem: na śniegu i na jasnych twarzach litery odcinają się same, bez ramki
    o, _, dx, dy, _ = P.slowo(t, n, h, st, 3, 0.0, sw); k = 34; m = cv2.GaussianBlur(cv2.copyMakeBorder(o[..., 3], k, k, k, k, cv2.BORDER_CONSTANT), (0, 0), 13); return P.zloz([((m * 0.42).astype(np.uint8), TUSZ)]), dx - k, dy - k


def slowo(k, q, kto, kryje=1.0, lista=None, t=None):  # jedno słowo na swoim miejscu; t: tylko początek słowa (urzędnik)
    e = k.f - q["f"]; n, sw = PISMO[kto]; h = round(q["h"]); u = min(1.0, (e + 1) / 4); u = 1 - (1 - u) ** 2; s = 1 + (0.13 if q["ak"] else -0.05) * (1 - u); a = min(1.0, (e + 1) / (2 if q["ak"] else 3)) * kryje; X, Y = q["x"] + q["sz"] / 2, q["y"] + (0 if q["ak"] else 9 * (1 - u)); tx = t or q["t"]
    if t: s, a, Y = 1.0, kryje, q["y"]
    g, gx, gy = _poswiata(tx, n, h, q["st"], sw); o, l, dx, dy, _ = P.slowo(tx, n, h, q["st"], 3, 0.0, sw)
    for i, (d, x, y) in enumerate(((g, gx, gy), (o, dx, dy), (l, dx, dy))): lista[i].append((d, X, Y, s, a, ((q["sz"] / 2 - x) / d.shape[1], (-h / 2 - y) / d.shape[0]), h))


def przeciagle(k, q, kto, do, kryje, lista):  # „WAAAIT!”: litery dochodzą po kolei, jak długo trwa krzyk, i lekko falują z głosem
    n, sw = PISMO[kto]; h = round(q["h"]); lit, _ = P.uloz(q["t"], n, 400, sw); m = h / 400 / P._duza(n); gl = O.glosno(q["id"], k.f) or 0.6; krok = max(0.6, 0.62 * (do - q["f"]) / len(lit))
    for i, (z, x) in enumerate(lit):
        e = k.f - q["f"] - krok * i
        if e < 0: continue
        o, l, dx, dy, sz = P.slowo(z, n, h, q["st"], 3 + i, 0.0, 0.0); a, b, _, _ = P.glif(n, z, 400); u = 1 - (1 - min(1.0, (e + 1) / 4)) ** 2; Y = q["y"] - 7 * gl * math.sin(0.55 * k.f - 0.9 * i)
        for j, d in ((1, o), (2, l)): lista[j].append((d, q["x"] + x * m + b * m + sz / 2, Y, 1 + 0.25 * (1 - u) + 0.05 * gl, kryje * min(1.0, e + 0.6), ((sz / 2 - dx) / d.shape[1], (-h / 2 - dy) / d.shape[0]), h))


def kwestia(k, w):
    for p in w["plansze"]:
        if not p["od"] <= k.f < p["do"]: continue
        kr = k.wyj(p["do"], 3 if p["do"] == w["do"] else 1); lista = ([], [], [])
        slowa = [q for r in p["wiersze"] for q in r]
        for i, q in enumerate(slowa):
            if k.f < q["f"]: continue
            nast = slowa[i + 1]["f"] if i + 1 < len(slowa) else w["koniec"]; q["id"] = w["id"]
            if any(z * 3 in q["t"] for z in "AEIOU"): przeciagle(k, q, w["kto"], w["koniec"], kr, lista)
            elif w["kto"] == "urzednik": il = 1 + int((k.f - q["f"]) / min(1.4, max(0.5, (nast - q["f"]) / (len(q["t"]) + 1)))); slowo(k, q, w["kto"], kr, lista, q["t"][:il] if il < len(q["t"]) else None if k.f - q["f"] > 3 + len(q["t"]) * 1.4 else q["t"])
            else: slowo(k, q, w["kto"], kr, lista)
        for r in lista:
            for d, x, y, s, a, t, h in r: wklej(k.ob, d, x, y - h / 2, s, None, 0.0, a, trzymaj=t)
    ile = sum(f <= k.f for f in w["jk"])
    if w["jp"] and ile: wklej(k.ob, japonski(w["jp"], "mincho", EJ, "poziom", ile, 0.62), w["x"], w["gora"] - 16 - EJ * 0.5, kryje=k.wyj(w["do"], 3))


@pam
def kwestie(): return _uloz()  # dopiero przy pierwszej klatce: przedtem odcinek dopisuje wyjątki


def rysuj(k):
    for w in kwestie():
        if w["od"] <= k.f < w["do"]: OSOBNE.get(w["id"], kwestia)(k, w)


def tabela():
    print("głosy z nagrań:", len(O.GLOS) or "jeszcze ich nie ma, słowa rozłożone równo")
    for w in kwestie():
        for i, p in enumerate(w["plansze"]): print("%-4s %-10s plansza %d  %d–%d  %s | %s" % (w["id"], w["kto"], i + 1, p["od"], p["do"], " // ".join(" ".join("%s%s@%d" % ("^" * q["ak"], q["t"], q["f"]) for q in r) for r in p["wiersze"]), w["jp"] if not i else ""))


if __name__ == "__main__":
    import nakladki, nakladki_rozmowa  # noqa: F401,E401  (z wyjątkami odcinka)
    nakladki_rozmowa.tabela()
