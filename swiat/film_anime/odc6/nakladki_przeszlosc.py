# -*- coding: utf-8 -*-
"""Odcinek 6: po czym widać, że to przeszłość. Kadr ma wtedy wąski, wydarty brzeg pożółkłej kartki z notatnika gołębia: z lewej dziurki po spirali, z boków końcówki linii, na dole kartka jest oddarta najmocniej (tak jak ta, na której zostało tylko NEEDS TWO).
Brzeg wsuwa się w pierwszych klatkach, gdy wchodzimy w przeszłość, i znika razem z cięciem do teraźniejszości. Leży nad obrazem, a pod napisami; nie sięga pola bezpiecznego TikToka.
szarosc(f): jak bardzo świat jest w tej klatce bez koloru (okna SC.SZARE); szarzeje od tego też brzeg kartki i tabliczka z wynikiem."""
import cv2
import numpy as np
import nakladki_pismo as P
import scenariusz as SC
from nakladki_pismo import H, W, pam
from nakladki_os import gladko, od_do, zwalnia
PRZESZLOSC = ("bloto6", "trener6", "koszulki6", "kartka6", "karton6", "polnoc6", "droga6", "mecz6", "podanie6", "jedno6", "szalik6", "nikt6", "sam6", "miski6", "trening6", "kaluze6", "prawda6")
BOK, GORA, DOL = 25, 24, 44  # średnia szerokość brzegu; największa jest o kilkanaście pikseli większa
SZARZEJE, WRACA = 10, 6  # ile klatek świat traci kolor i ile go odzyskuje (przy golu w burzy kolor wraca od razu)


def okna():  # [(od, do)] klatki filmu, w których jesteśmy w przeszłości: sąsiednie sceny razem, na końcu mignięcie notatnika
    w = []
    for id in PRZESZLOSC:
        s = SC.SCENY[id]
        if w and w[-1][1] == s["od"]: w[-1][1] = s["do"]
        else: w.append([s["od"], s["do"]])
    n = SC.SCENY["notes6"]; mig = SC.ZD["mig"]; kon = min([n["od"] + u for u in n["ujecia"] if n["od"] + u > mig] + [n["do"]]); return [tuple(q) for q in w] + [(mig, kon)]


def szarosc(f):
    x = 0.0
    for od, do in SC.SZARE:
        nagle = do == SC.ZD["STRZAL21"]
        if od <= f < do: x = gladko((f - od + 1) / SZARZEJE)
        elif do <= f < do + WRACA and not nagle: x = 1 - gladko((f - do + 1) / WRACA)
    return x


def szary(d, ile):  # duszek bez koloru
    if ile <= 0: return d
    g = cv2.cvtColor(d[..., :3], cv2.COLOR_RGB2GRAY)[..., None].astype(np.float32); q = d.copy(); q[..., :3] = np.clip(d[..., :3] * (1 - ile) + g * ile + 0.5, 0, 255); return q


@pam
def _brzeg(strona):  # jeden pas kartki → duszek; strona: "l", "p", "g", "d". Wydarty skraj: pod farbą widać biały środek papieru, na obraz pada miękki cień
    poz = strona in "gd"; dl, gr = (W, 110) if poz else (H, 90); sr = dict(l=BOK, p=BOK - 2, g=GORA, d=DOL)[strona]; z = dict(l=1, p=2, g=3, d=4)[strona]; r = np.random.default_rng(600 + z); x = np.arange(dl, dtype=np.float32)
    def f(o, a): n = r.standard_normal(int(dl / o) + 4); return a * np.interp(x / o, np.arange(len(n)), n)
    a = 1.6 if strona == "d" else 1.0; g = sr + f(210, 5 * a) + f(60, 2.6 * a) + f(17, 1.5 * a) + f(5, 0.8); b = g + np.clip(3.5 + f(44, 2.6) + f(9, 1.2), 1.2, 12)  # skraj farby, skraj białego papieru
    lim = sr + (24 if strona == "d" else 13); g, b = np.minimum(g, lim), np.minimum(b, lim + 5); y = np.arange(gr, dtype=np.float32)[:, None]
    lico, bialy = np.clip(g[None] - y + 0.5, 0, 1), np.clip(b[None] - y + 0.5, 0, 1); n = P.szum(gr, dl, 34, 610 + z) * 7 + P.szum(gr, dl, 7, 620 + z) * 4 + r.standard_normal((gr, dl)).astype(np.float32) * 2.2
    c = np.float32((236, 219, 180)) + n[..., None] * np.float32((1, 1.02, 1.1)); c -= np.clip(1 - y / 26, 0, 1)[..., None] * np.float32((26, 34, 44)); pl = np.clip(P.szum(gr, dl, 120, 630 + z) - 0.55, 0, 1)[..., None]; c -= pl * np.float32((26, 38, 52))  # ciemniejszy na skraju, plamy po deszczu
    if not poz:  # końcówki linii zeszytu
        for y0 in range(96, dl, 58): c[:, y0:y0 + 2] = c[:, y0:y0 + 2] * 0.55 + np.float32((132, 150, 190)) * 0.45
    cien = cv2.GaussianBlur(np.pad(bialy, ((30, 30), (30, 30)), mode="edge"), (0, 0), 9)[30:-30, 30:-30]; cien = np.clip(np.roll(cien, 5, 0), 0, 1) * 0.42; cien[:5] = 0.42
    ko = np.float32((22, 17, 52)); al = cien * (1 - bialy) + bialy; q = ko * (cien * (1 - bialy))[..., None] + (np.float32((252, 246, 230)) * (1 - lico[..., None]) + c * lico[..., None]) * bialy[..., None]
    if strona == "l":  # dziurki po spirali; co kilka jedna wydarta aż do brzegu
        D = np.zeros((gr * 2, dl * 2), np.uint8)
        for i, x0 in enumerate(range(70, dl, 64)):
            cv2.circle(D, (x0 * 2, 22), 13, 255, -1, cv2.LINE_AA)
            if i % 5 == 2: cv2.fillPoly(D, [np.int32([(x0 * 2 - 9, 22), (x0 * 2 + 9, 22), (x0 * 2 + 14, -2), (x0 * 2 - 7, -2)])], 255, cv2.LINE_AA)
        D = cv2.resize(D, (dl, gr), interpolation=cv2.INTER_AREA).astype(np.float32)[..., None] / 255; q = q * (1 - D) + ko * 0.62 * D; al = al * (1 - D[..., 0]) + 0.62 * D[..., 0]
    d = np.clip(np.dstack([q, al * 255]) + 0.5, 0, 255).astype(np.uint8)
    return np.ascontiguousarray({"g": lambda: d, "d": lambda: d[::-1], "l": lambda: d.transpose(1, 0, 2), "p": lambda: d.transpose(1, 0, 2)[:, ::-1]}[strona]())


@pam
def _brzeg_szary(strona, ile): return szary(_brzeg(strona), ile / 8)


def ramka(k, u=1.0, ile=0.0):  # u: 0 schowana za krawędzią, 1 na miejscu; ile: szarość
    for s in "gdlp":
        d = _brzeg_szary(s, round(ile * 8)); h, w = d.shape[:2]; o = round((1 - u) * (dict(l=BOK, p=BOK, g=GORA, d=DOL)[s] + 24))
        q, x, y = dict(g=(d[o:], 0, 0), d=(d[:h - o], 0, H - h + o), l=(d[:, o:], 0, 0), p=(d[:, :w - o], W - w + o, 0))[s]; P.nalej(k.ob, np.ascontiguousarray(q), x, y)


for _od, _do in okna():
    od_do(_od, _do, 3.5)(lambda k, a=_od: ramka(k, zwalnia((k.f - a + 2) / 7), max(szarosc(k.f), 0.7 if k.scena == "nikt6" else 0.0)))
