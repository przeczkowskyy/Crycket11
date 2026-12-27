# -*- coding: utf-8 -*-
"""Miejsca na kadrze, do których przyczepia się grafika 2D (pięść, znak ×, głowa), liczone wprost z zapisanych scen odcinka (robocze/film_anime<numer>/sceny/<id>.pkl). Gdy scena się zmieni, grafika sama trafia tam, gdzie trzeba; niczego nie trzeba uruchamiać.
gdzie(scena, wzór, klatka filmu, domyślnie) → (x, y, promień) na kadrze 1080 × 1920; wzór to wyrażenie regularne na „folder/nazwa” części albo krotka jej kluczy. widac(…): czy część jest w kadrze; postoje(…): kiedy coś rusza i kiedy staje; polozenie(…) i na_kadr(…): punkt w świecie sceny i to, gdzie wypada na kadrze. Spis części: ODC=4 PYTHONUTF8=1 python -B swiat/film_anime/nakladki_miejsca.py <scena> [wzór]"""
import math, os, pickle, re, sys
import numpy as np
import odcinek as OD
import scenariusz as SC
from nakladki_pismo import pam


@pam
def scena(id):
    try:
        with open(os.path.join(OD.DOM, "sceny", id + ".pkl"), "rb") as p: d = pickle.load(p)
        return {n: d[n] for n in ("czesci", "ruch", "kamera", "n")}
    except (OSError, EOFError, pickle.UnpicklingError, KeyError): return None  # jeszcze jej nie ma albo właśnie się zapisuje


@pam
def _ktore(id, wzor):
    if isinstance(wzor, tuple): return wzor
    d = scena(id); return tuple(q for q, v in d["czesci"].items() if re.search(wzor, "%s/%s" % (v[1], v[0]))) if d else ()


@pam
def _rzut(id, wzor, g):  # środek i promień prostopadłościanów na kadrze
    d = scena(id); k = d["kamera"][g]; c, R, p = np.array(k[:3]), np.array(k[3:12]).reshape(3, 3), []
    for q in _ktore(id, wzor):
        st = None
        for e in d["ruch"][q]:
            if e[0] > g: break
            st = e
        if st is None or st[1] is None: continue
        rz, cf = np.array(st[2], float), np.array(st[3], float); p += [cf[:3] + cf[3:12].reshape(3, 3) @ (rz * z) for z in ((0, 0, 0), *[(a, b, g_) for a in (-.5, .5) for b in (-.5, .5) for g_ in (-.5, .5)])]
    if not p: return None
    v = (np.array(p) - c) @ R; g_ = -v[:, 2]; v, g_ = v[g_ > 0.05], g_[g_ > 0.05]
    if len(g_) < 5: return None
    s = 960 / math.tan(math.radians(k[12]) / 2); x, y = 540 + v[:, 0] / g_ * s, 960 - v[:, 1] / g_ * s; return float(x.min() + x.max()) / 2, float(y.min() + y.max()) / 2, float(max(np.ptp(x), np.ptp(y))) / 2


def gdzie(id, wzor, f, domyslnie):
    d = scena(id)
    if d is None or not _ktore(id, wzor): return domyslnie
    g = min(max(f - SC.SCENY[id]["od"], 0), d["n"] - 1)
    for i in range(24):
        for j in (g - i, g + i):
            if 0 <= j < d["n"] and (w := _rzut(id, wzor, j)): return w
    return domyslnie


def widac(id, wzor, f, ile=30):  # czy środek części jest w kadrze i ma co najmniej „ile” pikseli promienia; nie wie, czy ktoś jej nie zasłania
    d = scena(id); w = d and _rzut(id, wzor, min(max(f - SC.SCENY[id]["od"], 0), d["n"] - 1)); return bool(w and 0 < w[0] < 1080 and 0 < w[1] < 1920 and w[2] >= ile)


def polozenie(id, klucz, f):  # środek części w świecie sceny (klucz: jak z postoje); przed pierwszym zapisem: miejsce początkowe
    g = f - SC.SCENY[id]["od"]; st = None
    for e in scena(id)["ruch"][klucz[0]]:
        if e[0] > g and st is not None: break
        st = e if e[1] is not None else st
    return np.array(st[3][:3], float)


def na_kadr(id, p, f):  # punkt świata → (x, y, głębia) na kadrze; głębia ujemna: za plecami kamery, wtedy x mówi tylko, po której jest stronie
    k = scena(id)["kamera"][min(max(f - SC.SCENY[id]["od"], 0), scena(id)["n"] - 1)]; v = (np.array(p, float) - np.array(k[:3])) @ np.array(k[3:12]).reshape(3, 3); s = 960 / math.tan(math.radians(k[12]) / 2) / max(0.05, abs(v[2])); return 540 + v[0] * s, 960 - v[1] * s, -v[2]


@pam
def postoje(id, wzor):  # → ((klucz,), klatka filmu, w której część rusza, w której staje (dalej już tylko się kołysze, najwyżej o 0,08 studa), w której znowu rusza albo ktoś ją przestawia) po kolei; skok dalszy niż 1,5 studa w klatkę to przestawienie
    d, w = scena(id), []; ST = SC.SCENY[id]["od"]
    for q in _ktore(id, wzor):
        p = [(e[0], np.array(e[3][:3], float)) for e in d["ruch"][q] if e[1] is not None and max(e[2]) > 0.01]; bieg = None; r_ = []
        for (a, x), (b, y) in zip(p, p[1:]):
            r = float(np.linalg.norm(y - x))
            if r < 0.004: continue
            if bieg and (r >= 1.5 or a - bieg[1] > 4): r_.append((*bieg, b)); bieg = None
            if r < 1.5: bieg = (bieg[0] if bieg else a, b)
        if bieg: r_.append((*bieg, d["n"]))
        for a, b, c in r_:
            t = [(g, x) for g, x in p if a <= g <= b]; st = next((g for g, x in t[::-1] if np.linalg.norm(x - t[-1][1]) > 0.08), a) + 1
            if b - a > 3: w.append(((q,), ST + a, ST + st, ST + c))
    return sorted(w, key=lambda t: t[1])


if __name__ == "__main__":
    d = scena(sys.argv[1]); w = {}
    for q, v in d["czesci"].items():
        n = "%s/%s" % (v[1], v[0])
        if len(sys.argv) < 3 or re.search(sys.argv[2], n): w[n] = w.get(n, 0) + 1
    print(d["n"], "klatek;", ", ".join("%s×%d" % q for q in sorted(w.items())))
