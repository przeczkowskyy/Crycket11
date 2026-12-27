# -*- coding: utf-8 -*-
"""buzia_kota: usta naszego kotka na filmie: krzyk (kły), zeby (zaciśnięte), miau (małe „o”), sen (usta, ślinka i bąbelek z nosa), usmiech. Układ i skala kości Head z DaneKota.
python -B swiat/film_anime/obsada/buzia_kota.py → buzia_kota.luau
Kreska pyszczka z modelu („w” pod nosem) leży na z = −0,805, od x −0,255 do 0,255, y 0,367–0,463. Nie ma tu żadnej łatki w barwie pyszczka: górna warga idzie dokładnie po tej kresce,
więc krzyk, zeby i usmiech zakrywają ją własną obwódką, a miau i sen wiszą pod jej środkiem i boki „w” zostają. Wszystko jest płaskie i równoległe do pyszczka (z = −0,813 … −0,825).
Kotwice: dwa ziarenka schowane w głowie. Rysownik cieniuje część według jej pudełka, a z nimi pudełko jest takie jak pudełko głowy, więc usta mają to samo światło co pyszczek.
Staw ust leży na wardze (y = 0,4475), więc `otwarta` z aktorzy.luau.txt zamyka je do góry, a nie do środka głowy."""
from klocki import *  # noqa: F401,F403

LINIA, USTA, GARDLO, JEZYK, JEZYK_J, BIALY, SZARY = "1B1625", "9C2143", "5A1230", "F5879F", "FFB0C2", "FFFFFF", "8D7FAB"
WODA, WODA_C, WODA_J = "BFE9FF", "4FA3E0", "FFFFFF"
W0, W1 = .4475, .065  # środek kreski „w” i głębokość jej fal
KR = .05


def warga(x):  # kreska „w” z modelu, dalej w bok lekko w górę
    x = abs(x)
    return W0 - W1 * math.sin(math.pi * x / .25) if x < .25 else W0 + (x - .25) * .3


def wsp(x0, x1, n=36):  # gęściej przy końcach, żeby były okrągłe
    return [(x0 + x1) / 2 - (x1 - x0) / 2 * math.cos(math.pi * i / n) for i in range(n + 1)]


def usta(w, dol, wyk=2.4, zwez=.1):
    """→ dolna krawędź ust jako funkcja x: półszerokość w, najniższy punkt dol; w górę dochodzi do wargi. wyk: kanciastość, zwez: węższa broda"""
    t = [math.pi / 2 * i / 60 for i in range(61)]
    X = [w * math.cos(a) ** (2 / wyk) * (1 - zwez * math.sin(a)) for a in t]
    Y = [warga(w) - (warga(w) - dol) * math.sin(a) ** (2 / wyk) for a in t]
    return lambda x: float(np.interp(abs(x), X[::-1], Y[::-1]))


def buzia_kota():
    m = Aktor(KR, wierzch=0, spod=0, bok=0)
    MINY = ("krzyk", "zeby", "miau", "sen", "usmiech")
    for n in MINY:
        m.kosc(n, "", (0, W0, -.8))
        for x, y, z in ((-.78, .06, .66), (.78, 1.44, .66)):
            m.wielokat(n, [((x + a) / KR, (y + b) / KR, z / KR) for a, b in ((0, 0), (.01, 0), (0, .01))], LINIA, (0, 0, -1))
    m.kosc("babelek", "sen", (-.1, .62, -.82))

    def plat(k, barwa, X, dol, gora, z):  # płaski kształt między dwiema krzywymi
        for a, b in zip(X, X[1:]):
            p = [(a, dol(a)), (b, dol(b)), (b, gora(b)), (a, gora(a))]
            p = bez_powtorek([(x / KR, max(y, dol(x)) / KR, z / KR) for x, y in p])
            if len(p) > 2 and (gora(a) - dol(a) > 1e-5 or gora(b) - dol(b) > 1e-5):
                m.wielokat(k, p, barwa, (0, 0, -1))

    def el(k, barwa, x, y, rx, ry, z, tnij=None, n=20):  # elipsa; tnij(x): nie niżej niż ta krzywa
        h = lambda q: ry * math.sqrt(max(0, 1 - ((q - x) / rx) ** 2))
        d = (lambda q: y - h(q)) if tnij is None else (lambda q: min(y + h(q), max(y - h(q), tnij(q))))
        plat(k, barwa, wsp(x - rx, x + rx, n), d, lambda q: y + h(q), z)

    def otwor(k, w, dol, gr, **o):  # obwódka i wnętrze ust; → dolna krawędź
        zew, wew = usta(w + gr, dol - gr, **o), usta(w, dol, **o)
        plat(k, LINIA, wsp(-w - gr, w + gr), lambda x: min(zew(x), warga(x) + gr), lambda x: warga(x) + gr, -.813)
        plat(k, USTA, wsp(-w, w), lambda x: min(wew(x), warga(x)), warga, -.817)
        return wew

    # krzyk: szeroko, cztery kły, gardło i język
    k = "krzyk"
    d = otwor(k, .37, .075, .03, wyk=2.7)
    plat(k, GARDLO, wsp(-.25, .25), lambda x: warga(x) - .02 - .17 * math.sqrt(max(0, 1 - (x / .25) ** 2)), warga, -.819)
    el(k, JEZYK, 0, .12, .22, .11, -.821, lambda x: d(x) + .012)
    plat(k, "E0607F", [-.012, .012], lambda x: .12, lambda x: .212, -.823)
    for s in (-1, 1):
        for x0, r, h, gora in ((.225, .062, .17, True), (.215, .046, .1, False)):
            x0 *= s
            f = lambda x: max(0, 1 - abs(x - x0) / r) ** .8 * h
            if gora:
                plat(k, BIALY, wsp(x0 - r, x0 + r, 12), lambda x: warga(x) - f(x), warga, -.823)
            else:
                plat(k, BIALY, wsp(x0 - r, x0 + r, 12), d, lambda x: d(x) + f(x), -.825)

    # zeby: zaciśnięte, z kreską zwarcia i dwoma kłami
    k = "zeby"
    d = otwor(k, .335, .275, .028, wyk=3.4, zwez=.04)
    plat(k, BIALY, wsp(-.32, .32), lambda x: min(d(x) + .008, warga(x) - .008), lambda x: warga(x) - .008, -.819)
    zwarcie = lambda x: .36 + .012 * math.cos(math.pi * x / .16)
    for i in range(-3, 4):
        x = i * .092
        plat(k, SZARY, [x - .006, x + .006], lambda q: d(q) + .008, lambda q: warga(q) - .008, -.821)
    plat(k, LINIA, wsp(-.31, .31), lambda x: zwarcie(x) - .009, lambda x: zwarcie(x) + .009, -.823)
    for s in (-1, 1):
        for gr, b, z in ((.0, LINIA, -.8235), (.013, BIALY, -.825)):  # kieł nachodzi na dolny rząd
            r, h = .058 - gr, .135 - gr * 1.7
            f = lambda x: max(0, 1 - abs(x - s * .215) / r) ** .75 * h
            plat(k, b, wsp(s * .215 - r, s * .215 + r, 12), lambda x: warga(x) - .004 - f(x), lambda x: warga(x) - .004, z)
        m.wielokat(k, [(x / KR, y / KR, -.813 / KR) for x, y in ((s * .355, .468), (s * .425, .512), (s * .35, .496))], LINIA, (0, 0, -1))  # napięty kącik

    # miau: małe „o” pod środkiem „w”
    k = "miau"
    def male(k, w, dol, gr):
        dz = lambda w, dol: (lambda x: min(warga(x), W0 - .055 - (W0 - .055 - dol) * math.sqrt(max(0, 1 - (x / w) ** 2)) ** .9))
        plat(k, LINIA, wsp(-w - gr, w + gr), dz(w + gr, dol - gr), lambda x: warga(x) + .012, -.813)
        plat(k, USTA, wsp(-w, w), dz(w, dol), lambda x: warga(x) - .012, -.817)
        return dz(w, dol)
    d = male(k, .1, .232, .024)
    el(k, JEZYK, 0, .275, .088, .07, -.821, lambda x: d(x) + .004)
    el(k, JEZYK_J, -.026, .305, .026, .016, -.823)

    # sen: rozchylone usta, ślinka w kąciku, bąbelek z nosa
    k = "sen"
    d = male(k, .062, .318, .02)
    el(k, JEZYK, 0, .335, .05, .03, -.821, lambda x: d(x) + .004)
    for gr, b, z in ((0, WODA_C, -.813), (.012, WODA, -.817)):
        r = .042 - gr
        el(k, b, .2, .285, r, r, z)
        plat(k, b, wsp(.2 - r, .2 + r, 10), lambda x: .285, lambda x: .285 + (.125 - gr * 1.5) * max(0, 1 - abs(x - .2) / r) ** .7, z)
    el(k, WODA_J, .19, .292, .009, .014, -.821)
    r, (x, y, z) = .2 / KR, (-.27 / KR, .53 / KR, -1.0 / KR)
    kat = [math.radians(-90 + 180 * i / 9) for i in range(10)]
    m.obrotowa("babelek", WODA, [(y + r * math.sin(a), max(.02, r * math.cos(a))) for a in kat], boki=18, x=x, z=z)
    m.rura("babelek", WODA, [(-.095 / KR, .625 / KR, -.8 / KR), (x + .5 * r, y + .4 * r, z + .45 * r)], [.5, 1.2], boki=8)
    for a, h, r1, r2 in ((-28, 34, .30, .22), (-52, 12, .13, .13)):  # odblaski na bąbelku
        a, h = math.radians(a), math.radians(h)
        n = np.array([math.sin(a) * math.cos(h), math.sin(h), -math.cos(a) * math.cos(h)])
        u = np.cross([0, 1, 0], n); u /= np.linalg.norm(u)
        v = np.cross(n, u)
        s = np.array([x, y, z]) + n * r * 1.015
        m.wielokat("babelek", [tuple(s + r * (u * r1 * math.cos(t) + v * r2 * math.sin(t))) for t in np.arange(10) / 10 * math.tau], WODA_J, tuple(n))

    # usmiech: otwarte, szczęśliwe usta
    k = "usmiech"
    d = otwor(k, .245, .2, .026, wyk=2.1, zwez=.06)
    el(k, JEZYK, 0, .235, .15, .085, -.821, lambda x: d(x) + .008)
    return m


if __name__ == "__main__":
    buzia_kota().zapisz("buzia_kota", wys=1.5)
