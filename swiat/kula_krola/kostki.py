# -*- coding: utf-8 -*-
"""Kostki do dużej scenografii: siatka numpy, barwy z ramp (sześć tonów, cień w fiolet) i sklejanie ścianek w prostokąty także pod tym, czego nie widać.
Układ sceny jak w Roblox: X w prawo, Y w górę, przód sceny (strona widza) +Z. Miejsca w kostkach, x0 do x1 − 1.
Zapis dla gry: siedem znaków na ściankę (barwa, kierunek, x, y, z, bok a, bok b), po 90 wartości na znak; czyta to KulaKrolaSiatki.luau."""
import math
import numpy as np

KIER = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
OSIE = [(1, 2), (2, 0), (0, 1)]  # osie w płaszczyźnie ścianki; a × b = oś
CIEN = (.6, -.3, -.9, 1.6, 0, .9)  # o ile tonów ciemniejsza jest ścianka w tym kierunku: światło z lewej u góry


def rampa(s):
    return tuple(tuple(int(x[i:i + 2], 16) for i in (0, 2, 4)) for x in s.split())


def _hex(k):
    return "%02X%02X%02X" % tuple(int(max(0, min(255, round(q)))) for q in k)


def ton(r, x):
    x = max(0, min(len(r) - 1, x)); i = int(x)
    a, b = r[i], r[min(i + 1, len(r) - 1)]
    return _hex([p + (q - p) * (x - i) for p, q in zip(a, b)])


def okt(x, z, r, k=1.4):  # ośmiokąt: schodkowe koło
    return (np.maximum(abs(x), abs(z)) < r) & (abs(x) + abs(z) < k * r)


def znak(n):
    assert 0 <= n < 90, "poza zapisem: %d" % n
    c = 35 + n
    return chr(125 if c == 93 else c)


class Kostki:
    """k = Kostki(krok, (x0, x1, y0, y1, z0, z1)); k.pudlo(barwa, …); k.gdzie(barwa, f, pudło); barwa: (rampa, ton) albo (rampa, ton, 0) bez cieni kierunkowych"""

    def __init__(self, krok, zakres, swieci=False, cien=CIEN, staw=(0, 0, 0)):
        self.krok, self.lo, self.swieci, self.cien, self.staw = krok, np.array(zakres[::2]), swieci, cien, staw
        self.g = np.zeros([b - a for a, b in zip(zakres[::2], zakres[1::2])], np.int16)
        self.mat, self.tylko = [None], None  # tylko: numer jedynego kierunku, który ma ścianki

    def nr(self, m):
        if m is None:
            return 0
        if m not in self.mat:
            self.mat.append(m)
        return self.mat.index(m)

    def siatka(self, p):
        x0, x1, y0, y1, z0, z1 = p
        a = np.meshgrid(*[np.arange(u, v) + .5 for u, v in ((x0, x1), (y0, y1), (z0, z1))], indexing="ij")
        s = tuple(slice(u - o, v - o) for (u, v), o in zip(((x0, x1), (y0, y1), (z0, z1)), self.lo))
        assert all(q.start >= 0 and q.stop <= n for q, n in zip(s, self.g.shape)), "poza siatką: %s" % (p,)
        return a, s

    def pudlo(self, m, x0, x1, y0, y1, z0, z1):
        _, s = self.siatka((x0, x1, y0, y1, z0, z1)); self.g[s] = self.nr(m)
        return self

    def oba(self, m, x0, x1, y0, y1, z0, z1):  # to samo po obu stronach osi X
        return self.pudlo(m, x0, x1, y0, y1, z0, z1).pudlo(m, -x1, -x0, y0, y1, z0, z1)

    def caly(self):
        return tuple(int(q) for a, n in zip(self.lo, self.g.shape) for q in (a, a + n))

    def gdzie(self, m, f, p=None):  # wstawia kostki tam, gdzie f(X, Y, Z środków) jest prawdą
        a, s = self.siatka(p or self.caly()); w = np.broadcast_to(f(*a), a[0].shape)
        self.g[s] = np.where(w, self.nr(m), self.g[s])
        return self

    def maluj(self, m, f, p=None):  # zmienia barwę istniejących kostek
        a, s = self.siatka(p or self.caly()); w = np.broadcast_to(f(*a), a[0].shape) & (self.g[s] > 0)
        self.g[s] = np.where(w, self.nr(m), self.g[s])
        return self

    def usun(self, f, p=None):
        return self.gdzie(None, f, p)

    def obraz(self, x, y, wiersze, klucz, z=None):
        """rysunek na przodzie (+Z): x lewa kolumna, y górny wiersz; bez z maluje najbardziej wysunięte kostki, z podanym z stawia tam nowe"""
        for r, w in enumerate(wiersze):
            for c, zn in enumerate(w):
                if zn in ". ":
                    continue
                i, j = x + c - self.lo[0], y - r - self.lo[1]
                if z is None:
                    k = np.nonzero(self.g[i, j])[0]
                    if len(k):
                        self.g[i, j, k[-1]] = self.nr(klucz[zn])
                else:
                    self.g[i, j, z - self.lo[2]] = self.nr(klucz[zn])
        return self

    # ------------------------------------------------------------ ścianki
    def scianki(self):
        """→ (barwy, lista (barwa, kierunek, x, y, z, a, b)); x, y, z: najniższy róg pierwszej kostki prostokąta, a, b: ile kostek wzdłuż osi OSIE"""
        if hasattr(self, "_w"):
            return self._w
        barwy, out, pelne = [], [], self.g > 0
        for d, k in enumerate(KIER):
            if self.tylko not in (None, d):
                continue
            o = d // 2; a, b = OSIE[o]; plus = d % 2 == 0
            lut = [-1]
            for m in self.mat[1:]:
                h = ton(m[0], m[1] + (0 if len(m) > 2 else self.cien[d]))
                if h not in barwy:
                    barwy.append(h)
                lut.append(barwy.index(h))
            lut = np.array(lut)
            sas = np.zeros_like(pelne)
            z, do = [slice(None)] * 3, [slice(None)] * 3
            z[o], do[o] = (slice(1, None), slice(None, -1)) if plus else (slice(None, -1), slice(1, None))
            sas[tuple(do)] = pelne[tuple(z)]
            for w in range(self.g.shape[o]):
                i = [slice(None)] * 3; i[o] = w; i = tuple(i)
                f, s, g = pelne[i], sas[i], self.g[i]
                if a > b:
                    f, s, g = f.T, s.T, g.T
                kol = np.where(f & ~s, lut[g], -1)
                if (kol < 0).all():
                    continue
                for c, i0, i1, j0, j1 in sklej(kol, f & s):
                    r = [0, 0, 0]; r[o], r[a], r[b] = w, i0, j0
                    out.append((c, d, *r, i1 - i0, j1 - j0))
        self._w = barwy, out
        return self._w

    def ile(self):
        return 2 * len(self.scianki()[1])

    def zapis(self):
        return "".join("".join(map(znak, (c, d, x, y, z, a - 1, b - 1))) for c, d, x, y, z, a, b in self.scianki()[1])

    def rogi(self):
        """→ [(cztery rogi w studach od stawu, normalna, "RRGGBB")], przeciwnie do zegara patrząc z zewnątrz (Blender i próby)"""
        barwy, l = self.scianki(); w = []
        for c, d, x, y, z, a, b in l:
            o = d // 2; u, v = OSIE[o]; p = np.array([x, y, z], float); p[o] += d % 2 == 0
            q = []
            for i, j in ((0, 0), (a, 0), (a, b), (0, b)) if d % 2 == 0 else ((0, 0), (0, b), (a, b), (a, 0)):
                r = p.copy(); r[u] += i; r[v] += j; q.append((r + self.lo) * self.krok - np.array(self.staw))
            w.append((q, KIER[d], barwy[c]))
        return w


def sklej(kol, wolne):
    """barwy pól (−1: nie trzeba) → prostokąty; pole wolne (zasłonięte) może wejść w skład każdego prostokąta"""
    zostalo, out = kol >= 0, []
    na, nb = kol.shape
    for i, j in np.argwhere(zostalo):
        if not zostalo[i, j]:
            continue
        c = kol[i, j]; ok = (kol == c) | wolne; trzeba = zostalo & (kol == c)
        naj = None
        for kolej in (0, 1):
            i0, i1, j0, j1 = i, i + 1, j, j + 1
            for krok in ((0, 1) if kolej == 0 else (1, 0)):
                if krok == 0:
                    while j1 < nb and ok[i0:i1, j1].all(): j1 += 1
                    while j0 > 0 and ok[i0:i1, j0 - 1].all(): j0 -= 1
                else:
                    while i1 < na and ok[i1, j0:j1].all(): i1 += 1
                    while i0 > 0 and ok[i0 - 1, j0:j1].all(): i0 -= 1
            t = trzeba[i0:i1, j0:j1]
            wa, wb = np.nonzero(t.any(1))[0], np.nonzero(t.any(0))[0]
            r = (int(t.sum()), int(i0 + wa[0]), int(i0 + wa[-1] + 1), int(j0 + wb[0]), int(j0 + wb[-1] + 1))
            if naj is None or r[0] > naj[0]:
                naj = r
        _, i0, i1, j0, j1 = naj
        zostalo[i0:i1, j0:j1] &= kol[i0:i1, j0:j1] != c
        out.append((int(c), i0, i1, j0, j1))
    return out
