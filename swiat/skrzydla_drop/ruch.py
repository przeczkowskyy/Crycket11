# -*- coding: utf-8 -*-
"""Ruch sceny zdobywania BUTTERFLY EFFECT, liczony w Blenderze (scena.py): kamera, złoty motylek, olbrzym na sprężynach i rój.
Rój to prawdziwa symulacja: każdy motylek ma własny pęd i goni swój punkt w prądzie. Prąd najpierw zrywa go z ziemi i kręci dookoła kotka, potem płynie po brzegu skrzydeł olbrzyma, aż sto skrzydełek układa się w ich obrys.
Wszystko w układzie kotka z gry (−Z przed nim, stopy w zerze, study)."""
import math, os
import numpy as np
import czasy as C
from czasy import gladko, klucze

V = lambda *a: np.array(a, float)
los = np.random.default_rng(11)
KR = 1 / 240  # krok symulacji
# układ dla gry (C11_GRA=1): notatnik można otworzyć wszędzie na placu, więc olbrzym i noc stoją bliżej kotka i są o tyle mniejsze, że z kamery wyglądają tak samo
GRA = os.environ.get("C11_GRA") == "1"
ZW, OKO_KAM = 0.62 if GRA else 1.0, V(0.9, 3.1, -9.0)


def jedn(v):
    return v / np.maximum(1e-9, np.linalg.norm(v, axis=-1, keepdims=True))


def ramka(przod, gora):  # → kolumny X, Y, Z (przód = −Z), działa też na tablicach
    z = -jedn(przod)
    x = jedn(np.cross(gora, z))
    return np.stack([x, np.cross(z, x), z], -1)


def kat_y(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def kat_z(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def smooth(a, b, x):  # gladko na tablicach
    x = np.clip((x - a) / (b - a), 0, 1)
    return x * x * x * (x * (x * 6 - 15) + 10)


# ------------------------------------------------------------------ kamera: { q, skąd ×3, na co ×3, kąt, przechył° }
KAM = [
    (C.CIECIE, 2.5, 5.7, -6.7, 0.1, 4.85, -1.5, 41, 0), (0.86, 1.75, 4.95, -6.9, 0.1, 4.62, -1.3, 37, 0), (1.17, 1.4, 4.75, -6.5, 0.12, 4.55, -1.3, 34, 0), (1.49, 1.3, 4.7, -6.2, 0.14, 4.55, -1.3, 32, 0),
    (1.61, 1.8, 4.0, -8.4, 0, 5.5, 0.5, 60, -5), (1.88, 1.5, 3.2, -10.2, 0, 7.6, 3, 63, 2), (2.14, 1.1, 3.1, -9.6, 0, 9.0, 5, 65, 0), (2.28, 1.0, 3.0, -10.2, 0, 9.6, 6, 72, 0),
    (2.62, 0.9, 3.2, -8.0, 0, 8.6, 4.5, 70, 0), (3.10, 0.8, 3.1, -7.1, 0, 7.9, 4.5, 68, 0), (3.17, 0.8, 3.1, -7.0, 0, 7.9, 4.5, 67, 0), (3.24, 0.8, 3.1, -9.2, 0, 8.4, 5, 76, 0), (3.40, 0.8, 3.1, -9.4, 0, 8.4, 5, 76, 0),
]
WSTRZAS = [(C.PODMUCH, 0.42), (C.ROZWIJA + 0.10, 0.34), (C.KLASK + 0.02, 0.5)]


def trzesie(q, skad=WSTRZAS):
    r = 0
    for od, sila in skad:
        x = q - od
        if x > 0:
            r += sila * math.exp(-6.5 * x) * min(1, 22 * x)
    return r


def kamera(q, gra=None):  # → skąd, na co, kąt, przechył (rad); gra: kamera z gry (przed cięciem i po powrocie)
    if q < C.CIECIE or q >= C.CIECIE2:
        a, b, f = gra
        if q >= C.CIECIE2:
            t = trzesie(q, [(C.CIECIE2 - 0.06, 0.30), (C.GODLO + 0.12, 0.24)])
            b = b + V(t * math.sin(57 * q), t * math.cos(49 * q), 0)
        return a, b, f, 0.0
    w = [klucze(KAM, q, i) for i in range(1, 9)]
    t = trzesie(q)
    d = 0.35 + 0.65 * min(1, np.linalg.norm(V(*w[3:6]) - V(*w[:3])) / 14)
    return V(*w[:3]) + V(0.4 * t * math.sin(43 * q), 0.4 * t * math.sin(37 * q), 0), V(*w[3:6]) + d * V(t * math.sin(57 * q), t * math.cos(49 * q), 0), w[6], math.radians(w[7] + 7 * t * math.sin(31 * q))


def uklad_kamery(a, b, prz=0.0):
    return ramka(b - a, V(0, 1, 0)) @ kat_z(prz)


# ------------------------------------------------------------------ złoty motylek
LOT_A = [(C.WYCHODZI, 0.0, 4.95, -3.62), (0.18, 0.22, 5.6, -3.5), (0.32, -0.42, 6.2, -3.3), (0.44, 0.30, 6.7, -3.1), (C.CIECIE + 0.05, 1.2, 6.9, -3.0)]
LOT_B = [(C.CIECIE - 0.04, 1.75, 5.2, -3.5), (0.60, 0.7, 5.95, -3.3), (0.68, -0.95, 5.25, -3.1), (0.76, -0.45, 5.9, -2.9), (0.81, 0.25, 5.55, -2.5), (0.90, 0.2, 4.6, -1.7)]
SKRZ_Z = [(C.SIADA - 0.02, 40), (0.91, 10), (0.98, 42), (C.UNOSI + 0.04, 44), (1.12, 82), (C.MACH - 0.01, 84), (C.MACH + 0.035, 2), (1.25, 4), (1.36, 40), (1.49, 44), (1.54, 78), (1.62, 60), (1.90, 34), (2.20, 40), (2.26, 70), (2.40, 30), (C.ZAMACH, 26), (3.10, 82), (C.KLASK, 85), (C.KLASK + 0.04, 2), (C.CIECIE2, 4)]
ZL = 0.58  # wielkość na nosie


def nos(H):  # H: (miejsce, kolumny) głowy → punkt na czubku nosa, w którym siada
    return H[0] + H[1] @ V(0, 0.60 * C.K, -0.90 * C.K)


def zloty(q, H):  # → miejsce, kolumny, kąt skrzydeł (stopnie), wielkość
    if q < C.WYCHODZI:
        return V(0, 4.9, -3.6), np.eye(3), 80, 0
    macha = 42 + 38 * math.sin(2 * math.pi * 8.5 * q)
    if q < C.CIECIE:
        f = lambda t: V(*(klucze(LOT_A, t, i) for i in (1, 2, 3))) + V(0.10 * math.sin(31 * t), 0.09 * math.sin(43 * t), 0)
        p, v = f(q), f(q + 0.01) - f(q - 0.01)
        return p, ramka(jedn(v) + V(0, 0.3, 0), V(0, 0.75, 0.65)), macha, 0.70 * gladko(C.WYCHODZI, 0.20, q)
    w = gladko(C.SIADA - 0.10, C.SIADA, q)
    siedzi = ramka(H[1] @ V(0, 0.95, 0.30), H[1] @ V(0, 0.30, -0.95))
    if w >= 1:
        return nos(H) + H[1] @ V(0, 0, -0.03), siedzi, klucze(SKRZ_Z, q), ZL
    f = lambda t: V(*(klucze(LOT_B, t, i) for i in (1, 2, 3))) + V(0.10 * math.sin(33 * t), 0.09 * math.sin(41 * t), 0)
    p, v = f(q), f(q + 0.01) - f(q - 0.01)
    R = ramka(jedn(v) + V(0, 0.8, 0), V(0, 0.45, -0.9))
    X = ramka(-((1 - w) * R[:, 2] + w * siedzi[:, 2]), (1 - w) * R[:, 1] + w * siedzi[:, 1])
    return p * (1 - w) + w * nos(H), X, macha * (1 - w) + w * klucze(SKRZ_Z, q), 0.72 * (1 - w) + ZL * w


# ------------------------------------------------------------------ olbrzym: skrzydła ciągnie sprężyna z tłumieniem, tylne są cięższe i spóźnione; tułów cofa się, gdy skrzydła idą do przodu
GP, GS = OKO_KAM + ZW * (V(0, 13.6, 14.0) - OKO_KAM) if GRA else V(0, 13.6, 14.0), 7.3 * ZW  # środek (nos pyska) i skala, gdy stoi za kotkiem
GP2, GS2 = V(0, 13.1, -15.2), 6.9  # po wybuchu: za wielkim godłem
# cel kąta w stopniach: dodatni to skrzydła do przodu, ku kamerze
CEL = [(1.60, -84), (C.ROZWIJA, -84), (C.ROZWIJA + 0.03, 6), (2.50, 3), (2.64, 7), (C.ZAMACH, 4), (3.06, 58), (C.KLASK - 0.02, 63), (C.KLASK + 0.02, -20), (3.6, -10)]
CEL2 = [(3.30, -80), (C.GODLO + 0.02, -80), (C.GODLO + 0.05, 5), (4.6, 5)]


def sprezyna(cel, om, ze, od, do, start, dod=None):
    t = np.arange(od, do + KR, KR)
    a, v, w = start, 0.0, np.empty(len(t))
    for i, q in enumerate(t):
        c = klucze(cel, q) + (dod(q) if dod else 0)
        o = om(q) if callable(om) else om
        v += KR * (o * o * (c - a) - 2 * ze * o * v)
        a += KR * v
        w[i] = a
    return lambda q: float(np.interp(q, t, w))


oddech = lambda q: 5.0 * math.sin(5.2 * (q - 2.3)) * gladko(2.4, 2.7, q)
_szybko = lambda q: 26 if C.KLASK < q < C.CIECIE2 + 0.2 else 21 if q < 2.5 else 14
PRZOD = sprezyna(CEL, _szybko, 0.40, 1.6, 3.6, -84, oddech)
TYL = sprezyna([(q + (0.055 if q > C.ROZWIJA else 0.03), a * (1 if a < 40 else 0.86)) for q, a in CEL], lambda q: 0.86 * _szybko(q), 0.36, 1.6, 3.7, -84, lambda q: oddech(q - 0.12))
oddech2 = lambda q: 5.0 * math.sin(4.4 * (q - 3.9)) * gladko(3.9, 4.3, q)
PRZOD2 = sprezyna(CEL2, 17, 0.38, 3.25, 5.0, -80, oddech2)
TYL2 = sprezyna([(q + 0.06, a) for q, a in CEL2], 14, 0.34, 3.25, 5.2, -80, lambda q: oddech2(q - 0.14))


def olbrzym(q):  # → None albo dict: miejsce, kolumny, skala, kąty skrzydeł (stopnie), oko (0 zamknięte, 1 przymknięte, 2 otwarte), źrenica (dx, dy, szerokość), słońce
    if q < C.WSTAJE:
        return None
    if q < C.CIECIE2:
        w = 1 - (1 - min(1, (q - C.WSTAJE) / 0.30)) ** 3
        rozw = gladko(C.ROZWIJA - 0.05, C.ROZWIJA + 0.12, q)
        a, b = PRZOD(q), TYL(q)
        p = GP + ZW * V(0, -17 * (1 - w) + 0.35 * math.sin(3.1 * q), 0.035 * a * rozw)
        S = GS * (0.46 + 0.10 * w + 0.44 * rozw)
        oko = (0 if q < C.OCZY else 1 if q < C.OCZY + 0.07 else 2,) * 2
        wd = gladko(C.PATRZY, C.PATRZY + 0.09, q) * (1 - 0.4 * gladko(C.KLASK, C.KLASK + 0.06, q))
        szer = 1.5 - 0.45 * gladko(C.OCZY + 0.10, C.OCZY + 0.2, q) + 0.45 * gladko(C.ZAMACH, 3.1, q)
        return dict(p=p, R=np.eye(3), S=S, a=a, b=b, oko=oko, zr=(-0.10 * wd, -0.17 * wd, szer), slonce=min(1.05, 1.3 * gladko(C.ROZWIJA, C.ROZWIJA + 0.12, q)) - 0.17 * gladko(C.ROZWIJA + 0.12, C.ROZWIJA + 0.24, q), obrot=0.25 * (q - C.ROZWIJA))
    if q < C.GODLO - 0.05:
        return None
    rozw = gladko(C.GODLO - 0.03, C.GODLO + 0.15, q)
    oko = 0 if q < C.GODLO + 0.20 else 1 if q < C.GODLO + 0.26 else 2
    m = q - C.MRUGA
    mruga = 2 if m < 0 or m > 0.30 else 1 if m < 0.05 or m > 0.24 else 0
    return dict(p=GP2 + V(0, 0.3 * math.sin(2.6 * q), -0.03 * PRZOD2(q)), R=kat_y(math.pi), S=GS2 * (0.40 + 0.60 * rozw), a=PRZOD2(q), b=TYL2(q), oko=(min(oko, mruga), oko), zr=(-0.05, -0.04, 1.05),
                slonce=1.15 * gladko(C.GODLO, C.GODLO + 0.14, q), obrot=0.4 * (q - C.GODLO))


STAW = 0.0853, 0.1422  # staw skrzydła od osi i od środka (połowa piksela banera)
OKO = 1.4222 - STAW[0], 0.6187 - STAW[1]


def czesci_olbrzyma(o):  # → {nazwa siatki: [(miejsce, kolumny, skala ×3) prawa, lewa]}
    w, S = {}, o["S"]
    w["cialo"] = [(o["p"], o["R"], (S, S, S))]
    w["slonce"] = [(o["p"], o["R"] @ kat_z(o["obrot"]), (S * o["slonce"],) * 3)]
    for z in (1, -1):
        for n, a, zn in (("przod", o["a"], 1), ("tyl", o["b"], -1)):
            M = o["R"] @ kat_y(math.radians(z * a)) @ (np.eye(3) if z > 0 else kat_y(math.pi))
            p = o["p"] + o["R"] @ V(z * STAW[0] * S, zn * STAW[1] * S, 0)
            w.setdefault(n, []).append((p, M, (S, S, S)))
            w.setdefault("skraj" if zn > 0 else "skraj2", []).append((p, M, (S, S, S)))
            if zn > 0:
                e = p + M @ V(OKO[0] * S, OKO[1] * S, 0)
                for nazwa, kiedy in (("zam", 0), ("pol", 1), ("oko", 2), ("zrenica", 2)):
                    s = S if o["oko"][0 if z > 0 else 1] == kiedy else 0
                    if nazwa == "zrenica":
                        dx, dy, sz = o["zr"]
                        w.setdefault(nazwa, []).append((e + M @ V(dx * S, dy * S, 0), M, (s * sz, s, s * 1.02)))
                    else:
                        w.setdefault(nazwa, []).append((e, M, (s, s, s)))
    return w


# ------------------------------------------------------------------ rój
TYPY = [("stado1", 14, 1.75), ("stado2", 14, 1.75), ("zielony1", 8, 2.0), ("zielony2", 6, 2.3), ("rozowy1", 6, 2.0)]  # stadko to cztery motylki w jednej siatce
N = sum(t[1] for t in TYPY)
STAD = 28
ZASLONA = 36  # tyle leci w obiektyw


def obrys(punkty):  # punkty (x, y) prawego skrzydła w skali 1 → funkcja u 0–1 → (x, y): od karku, przez czubek, do dołu tułowia
    k = np.radians(np.linspace(74, -74, 75))
    kt, r = np.arctan2(punkty[:, 1], punkty[:, 0]), np.hypot(punkty[:, 0], punkty[:, 1])
    R = np.array([r[np.abs(kt - a) <= max(math.radians(4), np.abs(kt - a).min())].max() for a in k])
    for _ in range(3):
        R[1:-1] = (R[:-2] + 2 * R[1:-1] + R[2:]) / 4
    xy = np.stack([R * np.cos(k), R * np.sin(k)], 1) * 1.02
    dl = np.r_[0, np.cumsum(np.hypot(*np.diff(xy, axis=0).T))]
    return lambda u: np.stack([np.interp(u * dl[-1], dl, xy[:, i]) for i in (0, 1)], -1)


class Roj:
    def __init__(self, brzeg, kam_gry):
        self.brzeg, self.kam_gry = brzeg, kam_gry
        self.typ = np.concatenate([[i] * t[1] for i, t in enumerate(TYPY)])
        self.wiel = np.array([TYPY[i][2] for i in self.typ]) * los.uniform(0.86, 1.14, N)
        # miejsca na obrysie: stadka co równy kawałek, pojedyncze osobno i też równo
        kol = np.r_[los.permutation(STAD), los.permutation(N - STAD)]
        self.s = np.where(kol % 2 == 0, 1.0, -1.0)
        self.u = (kol // 2 + 0.5) / np.where(np.arange(N) < STAD, STAD / 2, (N - STAD) / 2)
        a, b = self.brzeg(np.clip(self.u - 0.012, 0, 1)), self.brzeg(np.clip(self.u + 0.012, 0, 1))
        self.stycz = jedn(np.stack([self.s * (b - a)[:, 0], (b - a)[:, 1], np.zeros(N)], 1))
        self.stado = (np.arange(N) < STAD).astype(float)
        self.r0 = 2.6 + 8.0 * np.sqrt(los.random(N))
        self.fi = np.where(self.s > 0, 0, math.pi) + los.uniform(-1.45, 1.45, N)  # po swojej stronie kotka, ani wprost przed nim, ani za nim
        self.los = los.random((N, 8))
        self.ur = C.PODMUCH + 0.01 + 0.016 * self.r0 + 0.05 * self.los[:, 0]
        self.gora = np.argsort(np.argsort(self.los[:, 6] - 5 * self.stado))  # kolejność do zasłonięcia obiektywu
        self.t, self.P, self.V = [], [], []
        self.licz()

    # gdzie prąd niesie motylka w chwili q
    def prad(self, q):
        z, u, s = self.los, self.u, self.s
        ta = np.maximum(0, q - self.ur)
        # 1. zrywa się z ziemi i wiruje: po każdej stronie kotka jeden wir, oba kręcą się od przodu na zewnątrz i do tyłu
        fi = self.fi + s * (6.0 * ta + 1.2 * ta * ta)
        r = self.r0 + (5.0 + 3.6 * z[:, 1] - self.r0) * smooth(0, 0.34, ta)
        A = np.stack([r * np.cos(fi), 0.15 + (1.6 + 14.5 * z[:, 2]) * (1 - np.exp(-11 * ta)), 2.2 + r * np.sin(fi) * 0.9], 1)
        # 2. płynie po brzegu skrzydeł: rusza od karku olbrzyma i zatrzymuje się na swoim miejscu obrysu
        w2 = smooth(0, 0.22, q - 1.78 - 0.08 * (1 - u))
        uu = u * smooth(0, 0.34, q - 1.83)
        roz = 1 + (0.09 + 0.20 * z[:, 3]) * (1 - np.exp(-7 * max(0, q - C.ROZWIJA - 0.10)))  # podmuch rozwijanych skrzydeł odpycha je na zewnątrz
        xy = self.brzeg(uu) * GS * roz[:, None]
        B = np.stack([GP[0] + s * xy[:, 0], GP[1] + xy[:, 1], GP[2] - ZW * (1.2 + 12 * z[:, 4] * (roz - 1))], 1)
        B += ZW * np.stack([0.9 * np.sin(2.3 * q + 6 * z[:, 5]), 0.8 * np.sin(2.9 * q + 6 * z[:, 3]), 0.7 * np.sin(2.1 * q + 6 * z[:, 2])], 1) * gladko(C.ROZWIJA, C.ROZWIJA + 0.3, q)
        G = A + (B - A) * w2[:, None]
        # 3. olbrzym bierze zamach: wiatr zasysa je z powrotem w krąg dookoła kotka
        w3 = smooth(0, 0.26, q - C.ZAMACH - 0.02 - 0.06 * z[:, 6])
        fi = np.arctan2(xy[:, 1], s * xy[:, 0]) + s * 3.4 * max(0, q - C.ZAMACH)
        r = (12.0 - 2.6 * gladko(C.ZAMACH, C.KLASK, q)) * (0.86 + 0.28 * z[:, 1])
        D = np.stack([r * np.cos(fi), 6.8 + 0.72 * r * np.sin(fi), 3.0 - 2.0 * z[:, 2]], 1)
        return G + (D - G) * w3[:, None]

    def obiektyw(self, q, od, do, ile=ZASLONA):  # w stronę obiektywu: miejsca na kratce kadru, coraz bliżej
        a, b, f, prz = kamera(q, self.kam_gry(q))
        R = uklad_kamery(a, b, prz)
        g = self.gora
        kol, rz = g % 9, g // 9
        th = math.tan(math.radians(f) / 2)
        d = od + (do - od) * 1.0 + (g % 5) * 0.55
        x, y = ((kol + 0.5 + 0.5 * (rz % 2)) / 9.5 * 2 - 1) * 1.9, (rz + 0.5) / (ile / 9) * 2 - 1
        return a + np.stack([x * th * d, y * th * d, -d], 1) @ R.T, g < ile

    def licz(self):
        q = C.PODMUCH
        p = np.stack([self.r0 * np.cos(self.fi), np.full(N, 0.12), 2.2 + 0.9 * self.r0 * np.sin(self.fi)], 1)
        v = np.zeros((N, 3))
        while q < C.CIECIE2 - KR / 2:
            G = self.prad(q)
            om = 15.0 + 3.0 * gladko(1.80, 2.05, q) - 9.0 * gladko(C.ROZWIJA + 0.06, C.ROZWIJA + 0.2, q) + 7 * gladko(C.ZAMACH, C.ZAMACH + 0.2, q)
            a = om * om * (G - p) - 2 * 0.72 * om * v
            sz = 55 * (1 - 0.8 * gladko(1.9, 2.1, q))
            a += sz * np.stack([np.sin(9 * q + 13 * self.los[:, 1]), np.sin(11 * q + 17 * self.los[:, 2]), np.sin(8 * q + 19 * self.los[:, 3])], 1)
            ruszyl = (q > self.ur)[:, None]
            # pyszczek kotka ma być widać: odpycha od linii kamera–nos
            ka, kb, _, _ = kamera(q, self.kam_gry(q))
            if q > 1.56:
                n = V(0.1, 4.7, -1.4)
                e = jedn(n - ka)
                dl = (p - ka) @ e
                b = p - ka - dl[:, None] * e
                od = np.linalg.norm(b, axis=1)
                bl = (dl > 0) & (dl < np.linalg.norm(n - ka) + 1) & (od < 2.6 * np.clip(dl / 9, 0.35, 1.1))
                a += np.where(bl[:, None], b / np.maximum(od, 0.2)[:, None] * 420, 0)
            pierwszy = (q > self.ur) & (q - KR <= self.ur)  # podmuch wyrywa go z trawy: od razu w górę
            v = (v + KR * a + pierwszy[:, None] * np.stack([5 * np.cos(self.fi), 26 + 30 * self.los[:, 2], 5 * np.sin(self.fi)], 1)) * ruszyl
            p = p + KR * v
            if q > C.KLASK:  # machnięcie wyrzuca je prosto w obiektyw
                w = gladko(C.KLASK, C.CIECIE2 - 0.03, q)
                cel, m = self.obiektyw(q, 9.0, 9.0 - 5.9 * w)
                kp = p + (cel - p) * (smooth(0, 1, np.full(N, w)) ** 0.7)[:, None] * 0.24
                uciek = p + jedn(p - V(0, 6, 4)) * 130 * KR
                pn = np.where(m[:, None], kp, uciek)
                v = np.clip((pn - p) / KR + v * 0.0, -160, 160)
                p = pn
            p[:, 1] = np.maximum(p[:, 1], 0.1)
            self.t.append(q); self.P.append(p.copy()); self.V.append(v.copy())
            q += KR
        self.nc = len(self.t)
        # po cięciu: te same motyle odlatują od obiektywu i zataczają krąg dookoła godła
        q = C.CIECIE2
        p, _ = self.obiektyw(q, 3.1, 3.1, N)
        a0, b0, *_ = kamera(q, self.kam_gry(q))
        v = jedn(p - a0) * 26 + jedn(b0 - a0) * 16
        while q < C.KONIEC_FILMU + 0.3:
            z = self.los
            fi = self.fi * 1.0 + 6.28 * z[:, 0] - 1.7 * (q - C.CIECIE2)
            za = gladko(C.GODLO - 0.10, C.GODLO + 0.20, q)  # olbrzym rozwija się i rój zostaje za nim: pysk jest czysty, a motyle wyglądają zza skrzydeł
            r = 9.0 + 4.5 * z[:, 1] + 1.5 * np.sin(2 * q + 6 * z[:, 5]) + 5.5 * za
            G = np.stack([1.25 * r * np.cos(fi), 12.9 + 0.78 * r * np.sin(fi), -12.4 + 2.4 * z[:, 2] - 7.5 * za], 1)
            om = 5.2 + 3.5 * za
            a = om * om * (G - p) - 2 * 0.62 * om * v + 40 * np.stack([np.sin(7 * q + 13 * z[:, 1]), np.sin(8 * q + 17 * z[:, 2]), np.sin(6 * q + 19 * z[:, 3])], 1)
            v += KR * a
            p = p + KR * v
            p[:, 1] = np.maximum(p[:, 1], 0.4)
            self.t.append(q); self.P.append(p.copy()); self.V.append(v.copy())
            q += KR
        self.t, self.P, self.V = np.array(self.t), np.array(self.P), np.array(self.V)

    def stan(self, q):  # → miejsca, kolumny, kąt skrzydeł (stopnie), wielkość
        if q < C.PODMUCH:
            return None
        i = int(np.searchsorted(self.t, q - 1e-6))
        i = min(i, self.nc - 1) if q < C.CIECIE2 else min(max(i, self.nc), len(self.t) - 1)
        p, v = self.P[i], self.V[i]
        z = self.los
        szyb = np.linalg.norm(v, axis=1)
        w2 = gladko(1.84, 2.02, q) * (1 - gladko(C.ZAMACH, C.ZAMACH + 0.2, q)) if q < C.CIECIE2 else 0
        # przód: tam, dokąd leci (gdy prawie stoi, lekko w górę i na zewnątrz); na obrysie pokazuje kamerze całe skrzydła
        na_zew = jedn(p - GP) * V(1, 1, 0)
        pr = jedn(v + na_zew * 3 + V(0, 2.5, 0))
        if w2 > 0:  # na obrysie stadka lecą gęsiego wzdłuż brzegu, pojedyncze na zewnątrz
            pr = jedn(pr * (1 - 0.92 * w2 * self.stado[:, None]) + self.stycz * 0.92 * w2 * self.stado[:, None])
        gora = V(0, 1, 0) * (1 - 0.86 * w2) + V(0, 0.10, -1) * w2 + 0.25 * np.stack([np.sin(5 * q + 9 * z[:, 4]), 0 * z[:, 0], np.cos(4 * q + 9 * z[:, 5])], 1) * (1 - w2)
        if q > C.KLASK:
            ka, kb, *_ = kamera(q, self.kam_gry(q))
            gora = gora * 0.4 + jedn(ka - p) * 0.9
        R = ramka(pr, gora)
        f = 6.2 + 1.8 * z[:, 6]
        fa = 2 * math.pi * (z[:, 7] + f * (min(q, 2.05) - C.PODMUCH) + 0.52 * f * max(0, q - 2.05))
        A = 41 + 37 * np.sin(fa) - 14 * w2 * (1 + np.sin(fa))
        if q > C.KLASK:
            A = A * 0.45
        x = np.clip((q - self.ur) / 0.10, 0, 1)
        wiel = self.wiel * x * (1 - (1 - ZW) * 0.55 * w2)
        if q < C.CIECIE2:
            znika = self.gora >= ZASLONA  # co trzeci zostaje na skrzydle olbrzyma: wtapia się w nie
            wiel = np.where(znika, wiel * (1 - smooth(0, 0.16, q - C.ROZWIJA - 0.06 - 0.14 * self.u)), wiel)
            if q > C.ZAMACH:
                wiel = np.where(znika, 0.8 * self.wiel * gladko(C.ZAMACH, C.ZAMACH + 0.2, q), wiel)
        else:
            wiel = self.wiel * np.where(self.gora < 26, 0.9, np.clip(1 - (q - C.CIECIE2 - 0.25 - 0.3 * z[:, 0]) / 0.2, 0, 1))
        return p, R, A, wiel


# ------------------------------------------------------------------ drobiazgi: kartki, krąg z kostek, kropla potu
KARTEK, KREG = 8, 16


def kartki(q):  # wyrwane w podmuchu, lecą obok kamery → [(miejsce, kolumny, rozmiar)]
    r, g = [], np.random.default_rng(5)
    for i in range(KARTEK):
        a = g.random(8)
        t = q - C.PODMUCH - 0.02 - 0.10 * a[0]
        if t <= 0 or t > 0.95:
            continue
        bok = 1 if i % 2 else -1
        p = V(1.4 * bok, 2.7, -3.2) + V(bok * (6 + 9 * a[1]) * (1 - math.exp(-2.6 * t)) / 1.1, (9 + 10 * a[2]) * t - 9 * t * t, (-11 * a[3] + 5) * t)
        w = min(1, 10 * t) * (1 - gladko(0.65, 0.95, t))
        R = kat_z(5 * t * bok + 6 * a[4]) @ kat_y(7 * t + 6 * a[5]) @ ramka(V(a[6] - 0.5, 0.4, -1), V(0, 1, a[7]))
        r.append((p, R, (1.0 * w, 1.3 * w, 0.07)))
    return r


def krag(q):  # kwadratowa fala z klocków biegnie po ziemi: w podmuchu, przy rozwinięciu i w machnięciu → [(miejsce, rozmiar, numer)]
    r = []
    for od, dl, R in ((C.PODMUCH, 0.50, 24), (C.ROZWIJA + 0.10, 0.50, 30), (C.KLASK + 0.02, 0.40, 26)):
        x = (q - od) / dl
        if 0 < x < 1:
            for i in range(KREG):
                a = (i + 0.5) / KREG * 4
                b, m = int(a), a % 1 * 2 - 1
                X, Z = ((m, 1), (1, -m), (-m, -1), (-1, m))[b]
                d = 1.6 + R * (1 - (1 - x) ** 2.4)
                w = (1 - x) ** 0.7 * min(1, 10 * x)
                dlu, wy = 0.86 * 2 * d / (KREG / 4), 1.5 * w * (1 if i % 2 else 0.72)
                r.append((V(X * d, wy / 2, Z * d + 0.8), (dlu, wy, 1.1 * w) if b % 2 == 0 else (1.1 * w, wy, dlu), i))
    return r


def kopula():  # tylko w grze: noc za plecami kotka to piętnaście klocków, które w ujęciach z tyłu stoją za godłem → [(miejsce, kolumny, rozmiar)]
    r = []
    for i in range(15):
        k, w = i % 5 - 2, i // 5
        R, y, wys, szer, poch = ((22.0, 7.5, 20.0, 15.5, 0), (17.5, 23.5, 19.0, 15.0, 42), (6.0, 31.5, 19.0, 13.0, 78))[w]
        Y = kat_y(math.radians(33 * k))
        a = math.radians(-poch)
        X = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
        r.append((V(0, 0, -7) + Y @ V(0, y, R), Y @ X, (szer, wys, 1.5)))
    return r


def laka(q):  # ciemna łąka rozjeżdża się po ziemi razem z kręgiem → bok płyty
    return 3 + 78 * (1 - (1 - min(1, max(0, (q - C.PODMUCH) / 0.55))) ** 2.4) if q > C.PODMUCH else 0
