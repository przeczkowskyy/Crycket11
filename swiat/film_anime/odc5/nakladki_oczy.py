# -*- coding: utf-8 -*-
"""Odcinek 5: pary oczu z kratek, te same, które świecą w ciemności (kształty i barwy przepisane z OCZY5 w aktorzy_obsada5.luau.txt). Używają ich plansza tytułu, zdania „CAN'T SEE”, dymki w czerni i ciemny panel pojedynku.
Sam plik niczego nie pokazuje. Próbnik: ODC=5 PYTHONUTF8=1 python -B swiat/film_anime/odc5/nakladki_oczy.py <wynik.png>"""
import os, sys
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # na końcu: pliki odcinka mają pierwszeństwo przed wspólnymi
import cv2  # noqa: E402
import numpy as np  # noqa: E402
import odcinek  # noqa: E402, F401  (foldery odcinka)
import nakladki_pismo as P  # noqa: E402
from nakladki_pismo import pam, wklej  # noqa: E402
CZERN = (5, 3, 14)  # źrenica
# kratki lewego oka (prawe to odbicie), barwa, szerokość oka i odstęp środków (w tej samej mierze), źrenica: kratki, barwa, ile kratek ucieka w bok i w pionie, gdzie stoi, skala
OCZY = dict(
    smok=("##...... ####.... ######.. ######## ######## ######## .######. ..####..", (255, 194, 30), 0.46, 0.66, ("## ## ## ##", None, 1.5, 1, 0, -1)),
    tygrys=("##...... #####... .####### ..#####.", (194, 122, 255), 1.8, 2.7, ("# #", None, 1.5, 0, 0.5, -1)),
    robopies=("###### ###### ###### ###### ###### ######", (56, 168, 255), 0.5, 0.94, None),
    ufoludek=(".###. ##### ##### ##### ##### .###.", (164, 255, 110), 0.36, 0.76, ("# #", None, 1, 1, 0, 0)),
    jednorozec=(".#####. ####### ####### ####### ####### ####### .#####.", (255, 108, 196), 0.95, 1.66, ("..#.. .###. ##### .###. .#.#.", (255, 247, 210), 1, 0.5, 0, 0)),
    meduza=(".####. ###### ###### ###### ###### .####.", (255, 255, 255), 0.62, 1.68, None),
    leniwiec=("######## ######## .######. ..####..", (255, 176, 112), 0.74, 1.08, ("#### .##.", None, 1, 0, 0, 0)),
    pisklak=(".####. ###### ###### ###### ###### .####.", (255, 242, 168), 0.38, 0.74, ("## ## ##", None, 1, 1, 0, 0)),
    kotek=("..####.. .######. ######## ######## .######. ..####..", (255, 147, 38), 0.67, 1.376, ("## ## ## ##", None, 1.5, 0.5, 0, 0)),
    siodemka=("..####.. .######. ######## ######## .######. ..####..", (228, 246, 255), 0.67, 1.376, ("## ## ## ##", None, 1.5, 0.5, 0, 0)),
    goryl=("######## ######## .######. ..####..", (216, 240, 60), 0.62, 0.92, ("## ##", None, 1.5, 0.5, 0, 0)),
    golab=(".###. ##### ##### ##### .###.", (255, 106, 85), 0.24, 0.52, ("## ##", None, 0.4, 0.3, 0, 0)),
    mama=("......#. .####..# ######.. ######.# ######.. .####...", (255, 180, 200), 0.42, 0.66, ("## ## ##", None, 0.8, 0.6, -1, -0.5)),
    tata=("######## ........ .######. ######## ######## .######.", (168, 212, 255), 0.46, 0.78, ("## ##", None, 1.2, 0.5, 0, -1)),
    urzednik=("########## ########## .########.", (92, 240, 192), 0.56, 0.92, ("## ##", None, 2, 0, 0, -0.5)),
    dziewiatka=("##........ #####..... ########.. .######### ...######.", (156, 244, 255), 0.62, 0.8, ("## ## ##", None, 1.2, 0.3, -1, 0)),
    pajeczyca=("###..... ######.. ######## .####### ...####.", (255, 58, 70), 0.95, 1.64, ("## ##", None, 1.2, 0.5, 0, 0.5)),
    komentator=(".###. ##### ##### ##### ##### ##### .###.", (255, 228, 92), 0.30, 0.62, ("## ##", None, 1, 1.6, 0, 0.5)))
OCZY["pingwin"] = OCZY["pisklak"]  # w rozmowach mały nazywa się pingwin
_k = lambda s: np.array([[z == "#" for z in r] for r in s.split(" ")])


@pam
def oko(typ, kr, bok=1, otw=1.0, px=0.0, py=0.0, barwa=None, jasno=1.0):  # jedno oko → duszek; kr: bok kratki, bok: 1 lewe w kadrze, -1 prawe; otw: 0–1; px, py: spojrzenie −1…1 (w prawo, w górę kadru)
    k, bar, _, _, z = OCZY[typ]; m = _k(k)[:, ::bok]; h, w = m.shape; S = 4; n = max(2, round(kr * S)); wys = max(1, round(h * n * max(0.06, otw))); M = cv2.resize(m.astype(np.uint8) * 255, (w * n, wys), interpolation=cv2.INTER_NEAREST)
    kol = np.ones((*M.shape, 3), np.float32) * np.float32(barwa or bar) * jasno; g = np.linspace(1.08, 0.88, wys, dtype=np.float32)[:, None, None]; kol *= g
    if z and otw > 0.14:
        q = _k(z[0]); zb = z[1] or CZERN; a, b = q.shape[1] * n, max(1, round(q.shape[0] * n * min(1, otw))); X, Y = w * n / 2 + (bok * z[4] + px * z[2]) * n, wys / 2 + (-z[5] - py * z[3]) * n * otw; x0, y0 = round((X - a / 2) / n * 2) * n // 2, round(Y - b / 2); Q = cv2.resize(q.astype(np.uint8), (a, b), interpolation=cv2.INTER_NEAREST) > 0
        for y in range(max(0, y0), min(wys, y0 + b)):
            for r in (Q[y - y0],): xs = np.flatnonzero(r) + x0; xs = xs[(xs >= 0) & (xs < w * n)]; kol[y, xs] = np.float32(zb) * (jasno if z[1] else 1)
    c = 3 * S; M = cv2.copyMakeBorder(M, c, c, c, c, cv2.BORDER_CONSTANT); kol = cv2.copyMakeBorder(kol, c, c, c, c, cv2.BORDER_REPLICATE); return P.zloz([(M, kol.clip(0, 255))], S)


def odstep(typ, kr): _, _, a, b, _ = OCZY[typ]; return len(OCZY[typ][0].split(" ")[0]) * kr * b / a  # odległość środków obu oczu w pikselach


@pam
def _luna(r, barwa, ile):  # miękka poświata oka
    y, x = np.mgrid[-r:r + 1, -r:r + 1].astype(np.float32) / r; a = np.clip(1 - np.hypot(x, y), 0, 1) ** 2.2 * 255 * ile; return P.zloz([(a.astype(np.uint8), barwa)])


def para(ob, typ, x, y, kr, otw=1.0, patrz=(0.0, 0.0), kryje=1.0, jasno=1.0, luna=0.0, barwa=None, rozstaw=1.0):  # para oczu ze środkiem w (x, y) wprost na obrazie; patrz: (w prawo, w górę) kadru, −1…1
    d = odstep(typ, kr) * rozstaw / 2; otw = round(max(0.0, min(1.25, otw)) * 16) / 16; p = tuple(round(max(-1, min(1, q)) * 4) / 4 for q in patrz)
    for bok in (1, -1):
        X = x - bok * d
        if luna: wklej(ob, _luna(max(8, round(kr * 9)), barwa or OCZY[typ][1], round(luna, 2)), X, y, kryje=kryje * min(1, otw * 1.6))
        if otw > 0.03: wklej(ob, oko(typ, kr, bok, otw, p[0], p[1], barwa, jasno), X, y, kryje=kryje)
    if typ == "pajeczyca":  # trzy małe pary nad dużymi
        u = kr * 8 / 0.95
        for a, b, c in ((0.37, 1.36, 0.26), (0.96, 1.17, 0.24), (1.47, 0.77, 0.22)):
            for bok in (1, -1): wklej(ob, _kropka(max(3, round(c * u)), tuple(int(q * jasno) for q in barwa or OCZY[typ][1])), x + bok * a * u, y - b * u * (0.75 + 0.25 * otw), 1, max(0.15, min(1, otw)), kryje=kryje)


@pam
def _kropka(d, b): m = np.zeros((d + 6, d + 6), np.uint8); cv2.circle(m, ((d + 6) // 2, (d + 6) // 2), d // 2, 255, -1, cv2.LINE_AA); return P.zloz([(m, b)])


def mrug(f, ziarno, okres=70):  # zwykłe mruganie: 1 otwarte, 0 zamknięte; każda para w innym czasie
    e = (f + ziarno * 23) % (okres + ziarno * 7 % 31); return (0.45, 0.0, 0.0, 0.5)[e] if e < 4 else 1.0


if __name__ == "__main__":
    from PIL import Image
    A = np.full((1500, 1500, 3), (3, 3, 10), np.uint8)
    for i, t in enumerate(OCZY):
        x, y = 150 + i % 5 * 300, 110 + i // 5 * 360
        for j, q in enumerate((dict(), dict(patrz=(-1, 0)), dict(otw=0.45), dict(jasno=0.6, luna=0.35))): para(A, t, x, y + 82 * j, 9 if t != "tygrys" else 8, **q)
    Image.fromarray(A).save(sys.argv[1])
