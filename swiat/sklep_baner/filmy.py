# -*- coding: utf-8 -*-
"""Kręcące się ikony: ROYAL ORB, moneta z łapą i piorun mocy jako klatki z Blendera; do tego machający Captain Corgi.
Klatki jednego filmu mają to samo płótno, tę samą skalę i oś obrotu w tym samym miejscu, a ostatnia łączy się z pierwszą."""
import os, sys
import numpy as np
from bryly import *  # noqa: F401,F403
import piksele, zrob as Z
import ikony

# nazwa: (szerokość i wysokość klatki w pikselach rysunku, ile klatek, klatek na sekundę)
FILMY = {"kula": (64, 58, 24, 12), "moneta": (16, 16, 16, 14), "piorun": (16, 16, 24, 16), "kapitan": (72, 82, 12, 9)}


GRUBY = [(.16, 1.0), (-.68, -.14), (-.12, -.14), (-.42, -1.0), (.72, .24), (.16, .24), (.60, 1.0)]  # mały piorun jest grubszy, żeby miał środek


def klatka(n, i, ile):
    b, a = Bryly(), i / ile
    if n == "kula":  # pełny obrót, zaczyna się tą samą pozą co nieruchomy obrazek kuli
        from kostki_krol import kapsula_krol
        global KULA_
        try:
            KULA_
        except NameError:
            KULA_ = kapsula_krol()
        b.model(KULA_, zloz(S(20), Ry(-20 + 360 * a)))
        return b, dict(wys=13)
    if n == "moneta":  # przy słowie PAWS i w deszczu monet; obie strony są takie same, więc pół obrotu wystarcza na pętlę
        b.moneta(6.6, 2.8, Ry(180 * a), n=8, obie=True)
        return b, dict(wys=8)
    if n == "piorun":
        b.plyta("piorun", [(x * 22, y * 22) for x, y in GRUBY], -5, 5, Ry(360 * a), bok="plomien")
        return b, dict(wys=5)
    return ikony.kapitan(a)


def zrob(tylko=None, bez=False):
    n = [q for q in FILMY if not tylko or q in tylko]
    for q in n:
        w, h, ile, _ = FILMY[q]
        bryly = [klatka(q, i, ile) for i in range(ile)]
        # wspólna skala i środek ze wszystkich klatek, żeby nic nie skakało
        lo, hi = np.full(3, 1e9), np.full(3, -1e9)
        for b, k in bryly:
            r = math.radians(k["wys"])
            v = np.concatenate([s[0] for s in b.sc])
            e = np.stack([v[:, 0], v[:, 1] * math.cos(r) - v[:, 2] * math.sin(r), v[:, 2] * math.cos(r) + v[:, 1] * math.sin(r)], 1)
            lo, hi = np.minimum(lo, e.min(0)), np.maximum(hi, e.max(0))
        skala = max((hi[0] - lo[0]) / (w - 3), (hi[1] - lo[1]) / (h - 3))
        r = math.radians(bryly[0][1]["wys"])
        cy = (lo[1] + hi[1]) / 2
        cx = 0 if q != "kapitan" else (lo[0] + hi[0]) / 2
        sr = (cx, cy * math.cos(r), -cy * math.sin(r))
        for i, (b, k) in enumerate(bryly):
            k = dict(k)
            if k.get("dal"):
                k["dal"] = max(100, 9 * float(np.linalg.norm((hi - lo) / 2)))
            b.zapisz(os.path.join(Z.ROB, "f_%s_%02d.npz" % (q, i)), w, h, k=8, skala=skala, srodek=sr, **k)
    if n and not bez:
        Z.swiatlo(["f_%s_%02d" % (q, i) for q in n for i in range(FILMY[q][2])])
    for q in n:
        w, h, ile, _ = FILMY[q]
        kl = [piksele.rysunek(os.path.join(Z.ROB, "f_%s_%02d.npz" % (q, i)), kulisto=(32, 34, 24, 1.0) if q == "kula" else None) for i in range(ile)]
        rz = min(ile, 8)  # arkusz: osiem klatek w rzędzie
        o = np.zeros((h * -(-ile // rz), w * rz, 4), np.uint8)
        for i, a in enumerate(kl):
            o[i // rz * h:i // rz * h + h, i % rz * w:i % rz * w + w] = a
            brz = np.r_[a[0, :, 3], a[-1, :, 3], a[:, 0, 3], a[:, -1, 3]].max()
            if brz and not (a[1:-1, 1:-1, 3] > 0).all():
                print("uwaga:", q, i, "dotyka brzegu klatki")
        Z.zapisz("film_" + q, o)
