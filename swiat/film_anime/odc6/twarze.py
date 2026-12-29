# -*- coding: utf-8 -*-
"""Portret Siódemki na kartę zawodnika (nakladki_karta.py, scena kaluze6): ten sam kot co w filmie, na przezroczystym tle.
Rysownik jest wspólny (obsada/obejrzyj.py), ale czarnego kota nie zna, bo w filmie robi go z kotka biblioteka (A.siodemka5 w odc5/aktorzy_obsada5.luau.txt). Tu jest to samo przemalowanie: barwy CZARNY, koszulka kos_koszulka7, bez końców szalika, oczy jak lód narysowane tymi samymi liczbami.
ODC=6 PYTHONUTF8=1 python -B swiat/film_anime/odc6/twarze.py [id…]  → twarze/<id>.png obok tego pliku (ok. 10 s). Po zmianie modelu uruchomić jeszcze raz."""
import contextlib, io, math, os, sys
os.environ["ODC"] = "6"
TU = os.path.dirname(os.path.abspath(__file__)); WSP = os.path.dirname(TU)
sys.path[:0] = [os.path.join(WSP, "obsada"), WSP]
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402
import odcinek as OD  # noqa: E402, F401
WY = os.path.join(TU, "twarze"); KOSZULKA = os.path.join(WSP, "odc5", "obsada", "kos_koszulka7.luau")
CZARNY = dict(F28A2E="383345", D9601C="1F1B2A", FFD9A6="6A637E", E88A78="5B4660", F08F8F="6E5270", F29AAA="9A7F9C", F5879F="6E5270", F2B544="DCE8F4", B01C34="93A8CC", DE2A3E="E2ECFA")
CZARNY.update({"7A3410": "110E18", "4157B4": "241F33", "1B1625": "383345", "F4F1EA": "383345"})  # dwie ostatnie: oczy kotka znikają w futrze, na nich siadają nowe
# id: (kąt, wysokość kamery, od jakiej części wysokości postaci zaczyna się kadr, boki obrazu, spojrzenie w bok)
KTO = {"siodemka": (13, 3, 0.27, (720, 720), 0.35)}
hexy = lambda h: np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def scena():  # kotek z gry w koszulce z siódemką i położenie jego głowy
    import obejrzyj as O
    dopisz = ("	return kot\nend\nlocal function aktor", "	DUSZA = kot\n	return kot\nend\nlocal function aktor"), ("local function kotek(dom, x)\n", "local DUSZA\nlocal function kotek(dom, x)\n"), (
        "	local w = {}\n	for _, p in dom:GetDescendants()", '	if DUSZA then local G = DUSZA.R.Head local s = "H " .. DUSZA.k for _, v in { G.Position, G.XVector, G.YVector, G.ZVector } do s ..= " " .. v.X .. " " .. v.Y .. " " .. v.Z end print(s) end\n	local w = {}\n	for _, p in dom:GetDescendants()')
    kod = O.KOD
    for a, b in dopisz: assert a in kod, a; kod = kod.replace(a, b, 1)
    stary, O.KOD = O.KOD, kod; b = io.StringIO()
    try:
        with contextlib.redirect_stdout(b): sc = O.sceny(["koszulka_kota"], podmien={"RS/Crycket/Zwierzaki/Dane/koszulka_kota": KOSZULKA})[0]
    finally: O.KOD = stary
    H = np.array([l for l in b.getvalue().splitlines() if l.startswith("H ")][-1].split()[1:], float); return O, sc, H[0], H[1:4], H[4:].reshape(3, 3)


def kola(x, y, rx, ry, z, tnij):  # elipsa przodem w −Z, przycięta od góry powieką (wysokość na środku, nachylenie)
    p = [(x + rx * math.cos(t), y + ry * math.sin(t)) for t in (-math.tau * (i + 0.5) / 40 for i in range(40))]; nad = lambda q: q[1] - tnij[0] - tnij[1] * (q[0] - x); r = []
    for i, a in enumerate(p):
        c = p[(i + 1) % len(p)]; da, dc = nad(a), nad(c)
        if da <= 0: r.append(a)
        if (da <= 0) != (dc <= 0): u = da / (da - dc); r.append((a[0] + (c[0] - a[0]) * u, a[1] + (c[1] - a[1]) * u))
    return [((*r[0], z), (*r[i], z), (*r[i + 1], z)) for i in range(1, len(r) - 1)]


def oczy(bok):  # A.siodemka5, stan „otwarte”: powieka opada do środka, spojrzenie spod czoła
    w = []
    for zn in (-1, 1):
        x, y = zn * 0.43, 0.87; t = (y + 0.135, zn * 0.2); w += [("0B0912", kola(x, y, 0.198, 0.236, -0.846, (t[0] + 0.03, t[1]))), ("E4F6FF", kola(x, y, 0.174, 0.213, -0.852, t)), ("A6DCF6", kola(x, y - 0.085, 0.128, 0.105, -0.858, t)),
              ("140F22", kola(x + bok * 0.07, y - 0.012, 0.05, 0.158, -0.864, t)), ("FFFFFF", kola(x + bok * 0.07 + 0.062, y + 0.062, 0.04, 0.045, -0.870, t))]
        a, b = (x - 0.215, t[0] - 0.215 * t[1]), (x + 0.215, t[0] + 0.215 * t[1]); q = [(*a, -0.876), (*b, -0.876)]; w.append(("0B0912", [((a[0], a[1] - 0.025, -0.876), (b[0], b[1] - 0.025, -0.876), (b[0], b[1] + 0.025, -0.876)), ((a[0], a[1] - 0.025, -0.876), (b[0], b[1] + 0.025, -0.876), (a[0], a[1] + 0.025, -0.876))])); del q
    return w


def portret(id):
    kat, wys, od, bok, wzrok = KTO[id]; O, sc, k, p0, R = scena(); naz = list(sc["naz"]); kot = [i for i, n in enumerate(naz) if n == "Kotek"]
    szalik = [i for i in kot if (sc["cz"] == i).sum() == 12]; zost = ~np.isin(sc["cz"], szalik); K = sc["K"].copy(); nr = (K * 255 + 0.5).astype(int)
    for h, n in CZARNY.items(): K[np.isin(sc["cz"], kot) & (nr == (hexy(h) * 255 + 0.5).astype(int)).all(1)] = hexy(n)
    S = {q: sc[q][zost] for q in ("T", "N", "G", "cz", "neon", "kr")}; S["K"] = K[zost]
    for h, tr in oczy(wzrok):
        T = np.array(tr); T = np.concatenate([T, T[:, ::-1]]); n = np.tile(np.array([0.0, 0, -1]) @ R, (len(T), 3, 1)); naz.append("Oko"); T = T * k @ R + p0  # wiersze R to osie głowy
        for q, v in (("T", T), ("N", n), ("G", n), ("cz", np.full(len(T), len(naz) - 1)), ("neon", np.zeros(len(T), bool)), ("kr", np.ones(len(T))), ("K", np.tile(hexy(h), (len(T), 1)))): S[q] = np.concatenate([S[q], v])
    S["naz"] = naz; g = S["T"].reshape(-1, 3); y = g[:, 1]; g = g[(y > y.min() + od * np.ptp(y)) & (np.abs(g[:, 0]) < 2.0) & (np.abs(g[:, 2]) < 1.7)]
    a, b = (np.asarray(O.rysuj(S, kat, wys, "", bok, tlo=t, granice=g, slonce=(-0.5, 0.8, -0.6)), np.float32)[..., :3] for t in ("000000", "FFFFFF")); al = np.clip(1 - (b - a).mean(-1) / 255, 0, 1); a = np.clip(a / np.maximum(al[..., None], 0.02), 0, 255)
    return Image.fromarray(np.dstack([a, al * 255]).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    os.makedirs(WY, exist_ok=True)
    for id in sys.argv[1:] or KTO:
        im = portret(id); n = os.path.join(WY, id + ".png"); im.quantize(200, Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE).save(n, optimize=True); print(id, im.size, os.path.getsize(n) // 1024, "KB", flush=True)
