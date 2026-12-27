# -*- coding: utf-8 -*-
"""Składa obraz promocyjny: rysunek z Blendera (postacie, piłka, ogień) na malowanym tle z promieni i linii prędkości, poświata, obwódka, napisy; zapisuje gotowe pliki i podgląd w małych rozmiarach."""
import os, re
import cv2
import numpy as np
import napisy as NA
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); DOM = os.path.join(KOR, "robocze", "promocja")
rgb = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32)
mix = lambda a, b, x: a + (b - a) * x


def wczytaj(n):
    f = os.path.join(DOM, "pelny", n, "0000")
    a, m = (cv2.cvtColor(cv2.imread(f + k + ".png"), cv2.COLOR_BGR2RGB).astype(np.float32) for k in ("", "_m"))
    return a, m / 255


def bez_kropek(A, L, W, ile=22):  # rysownik stawia pojedyncze kropki kreski na bardzo drobnych częściach; tu znikają (L: maska kresek, W: gdzie wolno sprzątać)
    n, id, st, _ = cv2.connectedComponentsWithStats((L > .25).astype(np.uint8), connectivity=8); zle = np.isin(id, [i for i in range(1, n) if max(st[i, 2], st[i, 3]) <= ile]) & (W > .5)
    return cv2.inpaint(np.clip(A, 0, 255).astype(np.uint8), cv2.dilate(zle.astype(np.uint8), np.ones((5, 5), np.uint8)), 5, cv2.INPAINT_TELEA).astype(np.float32), int(zle.any() and len(np.unique(id[zle])))


def gladko(a, b, x):
    x = np.clip((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x)


def rampa(x, kl):  # kl: [(0–1, barwa hex), …] → barwa w punkcie x
    p = [q[0] for q in kl]; B = np.stack([rgb(q[1]) for q in kl])
    return np.stack([np.interp(x, p, B[:, i]) for i in range(3)], -1).astype(np.float32)


def promienie(h, w, sr, n, ziarno, ostre=.5, faza=0.):  # słońce z n promieni o nierównych szerokościach: 0–1
    y, x = np.mgrid[0:h, 0:w].astype(np.float32); fi = (np.arctan2(y - sr[1], x - sr[0]) / (2 * np.pi) + faza) % 1
    r = np.random.default_rng(ziarno); g = np.sort((np.arange(2 * n) + r.uniform(-.30, .30, 2 * n)) / (2 * n) % 1); k = np.searchsorted(g, fi.ravel()).reshape(h, w)
    return (k % 2 == 0).astype(np.float32)


def linie(h, w, sr, n, ziarno, r0, r1, szer):  # manga: ostre kliny od brzegu ku środkowi; r0, r1: gdzie się kończą (w połowach przekątnej)
    r = np.random.default_rng(ziarno); W = np.zeros((h * 2, w * 2), np.uint8); d = np.hypot(h, w)
    for i in range(n):
        a = r.uniform(0, 2 * np.pi); k = np.array([np.cos(a), np.sin(a)]); b = np.array([-k[1], k[0]]); p = np.array(sr) + k * d * .5 * r.uniform(r0, r1); q = np.array(sr) + k * d * 1.1; s = szer * r.uniform(.35, 1.6) * d / 1000
        cv2.fillPoly(W, [np.round(np.array([p, q + b * s, q - b * s]) * 2 * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    return cv2.resize(W, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


def rozmyj(x, s):
    return cv2.GaussianBlur(x, (0, 0), s)


def obwodka(m, ile):  # maska pogrubiona o ile px, z gładkim brzegiem
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * int(np.ceil(ile)) + 1,) * 2); return np.clip(rozmyj(cv2.dilate(m, k), .8), 0, 1)


def zapisz(p, A):
    cv2.imwrite(p, cv2.cvtColor(np.clip(A + .5, 0, 255).astype(np.uint8), cv2.COLOR_RGB2BGR)); return p


OGIEN = [(.0, "C2124E"), (.16, "FF3B2E"), (.34, "FF7A14"), (.52, "FFB41E"), (.70, "FFE34A"), (.86, "FFF8C4")]  # od brzegu do środka


def plomien(h, w, p, r, kier, dl, kratka, ziarno, ile=9, luk=0., barwy=OGIEN, skos=0.):
    """Ogień z kwadratów za lecącą piłką: p środek, r promień, kier kąt na ekranie (0 w prawo, 90 w górę), dl długość, luk skręt w prawo (+) na końcu. → (barwa, krycie, iskry osobno w kryciu)"""
    g = np.random.default_rng(ziarno); H, W = int(np.ceil(h / kratka)), int(np.ceil(w / kratka)); y, x = np.mgrid[0:H, 0:W].astype(np.float32); X, Y = (x + .5) * kratka, (y + .5) * kratka; cieplo = np.full((H, W), -1., np.float32)
    k0 = np.radians(kier); d0 = np.array([np.cos(k0), -np.sin(k0)]); b0 = np.array([-d0[1], d0[0]])
    for i in range(ile):
        o = (i + .5) / ile * 2 - 1; L = dl * (1 - .42 * abs(o) ** 1.4) * g.uniform(.72, 1.12); szer = r * (.50 - .16 * abs(o)) * g.uniform(.85, 1.2); fa, fz = g.uniform(.04, .11), g.uniform(0, 6.28); s = np.linspace(0, 1, 46)
        kat = k0 - luk * s - o * .22 * (1 - s); P = np.array(p, float) + b0 * o * r * .74 + np.stack([np.cumsum(np.cos(kat)), -np.cumsum(np.sin(kat))], 1) * L / 46 + b0 * (fa * L * np.sin(fz + s * 7.5) * s)[:, None]
        w_ = szer * (1 - s) ** .72 * (1 + .16 * np.sin(fz * 2 + s * 15))
        D = np.sqrt((X[..., None] - P[:, 0]) ** 2 + (Y[..., None] - P[:, 1]) ** 2) / np.maximum(w_, 1e-3); j = D.argmin(-1); q = 1 - np.take_along_axis(D, j[..., None], -1)[..., 0]
        cieplo = np.maximum(cieplo, np.where(q > 0, (.18 + .82 * np.clip(q, 0, 1) ** .8) * (1 - .62 * s[j] ** 1.1), -1))
    D = np.hypot(X - p[0], Y - p[1]) / r; cieplo = np.maximum(cieplo, np.where(D < 1.16, 1.05 - .5 * np.clip((D - .9) / .26, 0, 1), -1)); sz = rozmyj(g.normal(0, 1, cieplo.shape).astype(np.float32), 1.5); cieplo += np.where(cieplo > 0, .075 * sz / sz.std(), 0)  # łagodne falowanie pasm, bez „piasku”
    for _ in range(46):  # iskry
        s = g.uniform(.15, 1.15); kat = k0 - luk * s * .6 + g.normal(0, .26); q = np.array(p) + np.array([np.cos(kat), -np.sin(kat)]) * dl * s; n = 1 if g.random() < .72 else 2; i, j = int(q[1] / kratka), int(q[0] / kratka)
        if 0 <= i < H - 2 and 0 <= j < W - 2: cieplo[i:i + n, j:j + n] = np.maximum(cieplo[i:i + n, j:j + n], g.uniform(.2, .72))
    pr = np.array([q[0] for q in barwy]); B = np.stack([rgb(q[1]) for q in barwy]); k = np.clip(np.searchsorted(pr, cieplo, "right") - 1, 0, len(pr) - 1); ob = lambda a: np.kron(a, np.ones((int(kratka),) * 2 + (1,) * (a.ndim - 2), np.float32))[:h, :w]
    return ob(B[k]), ob((cieplo > .02).astype(np.float32))


def ikona(wariant="blekit"):
    A, M = wczytaj("ikona"); h, w = A.shape[:2]; kto, pil = np.clip(M[:, :, 0], 0, 1), np.clip(M[:, :, 1], 0, 1); wsz = np.clip(np.maximum(M.max(2), pil), 0, 1); sr = (450, 520); y, x = np.mgrid[0:h, 0:w].astype(np.float32); r = np.hypot(x - sr[0], y - sr[1]) / (h * .80); PP, RR = (800, 812), 180
    PAL = dict(fiolet=[(0, "FFF3B8"), (.30, "FF9BE0"), (.55, "C246F0"), (.85, "5A18C8"), (1.15, "2A0A78")], blekit=[(0, "FFFFFF"), (.30, "9BF0FF"), (.55, "22B8FF"), (.85, "1A5CF0"), (1.15, "2A1CB4")], zorza=[(0, "FFFBD0"), (.30, "8CF5E0"), (.55, "2BB6F0"), (.85, "5A35E0"), (1.15, "2A0E8C")])[wariant]
    T = rampa(r, PAL); T = T * (1 + .16 * (promienie(h, w, sr, 11, 4) - .5) * gladko(.15, .5, r))[..., None]
    L = linie(h, w, sr, 90, 7, .62, .98, 9.0) * gladko(.40, .80, r); T = mix(T, np.float32([255, 255, 255]), (.62 * L)[..., None])
    C = linie(h, w, sr, 46, 12, .84, 1.15, 12.0); T = mix(T, rgb("180452"), (.50 * C)[..., None])
    T = np.clip(T + 150 * (rozmyj(kto, 26) ** 1.3)[..., None] * np.float32([1, .95, .85]), 0, 255)
    OB, OM = plomien(h, w, PP, RR, 60, 760, 12, 11, ile=9, luk=-.18); poz = OB * OM[..., None]
    T = 255 - (255 - T) * (1 - .80 * np.clip(rozmyj(poz, 34) / 255 * 1.2, 0, 1))
    T = mix(T, rgb("4A0630"), obwodka(OM, 7)[..., None]); T = mix(T, OB, OM[..., None])
    T = mix(T, rgb("16042F"), obwodka(kto, 11)[..., None]); A = np.clip((A - 128) * 1.04 + 130, 0, 255); W = mix(T, A, np.clip(M[:, :, 0] + M[:, :, 2] * (1 - obwodka(pil, 2)), 0, 1)[..., None])
    OB2, OM2 = plomien(h, w, PP, RR * .93, 60, 230, 12, 23, ile=7, luk=.0); OM2 = OM2 * (1 - gladko(-.10, .28, (PP[0] - x) / RR * .8 + (y - PP[1]) / RR * .35 - .52))  # jęzory przed kotkiem: tylko góra i prawa strona piłki
    W = mix(W, rgb("4A0630"), (obwodka(OM2, 5) * (1 - OM))[..., None]); W = mix(W, OB2, OM2[..., None])
    W = mix(W, rgb("16042F"), obwodka(pil, 8)[..., None]); W = mix(W, A, np.clip(pil * 1.0, 0, 1)[..., None])
    return np.clip(W, 0, 255)


def miniatura(tekst=True):
    A, M = wczytaj("miniatura"); h, w = A.shape[:2]; kto, lew, ef = (np.clip(M[:, :, i], 0, 1) for i in range(3)); y, x = np.mgrid[0:h, 0:w].astype(np.float32); sr = (1062, 520); r = np.hypot(x - sr[0], (y - sr[1]) * 1.15) / h; wsz = np.clip(kto + lew, 0, 1)
    A, ile = bez_kropek(A, M[:, :, 2], lew); print("kropki usunięte:", ile)
    T = A.copy(); niebo = gladko(720, 600, y)  # za postaciami: promienie i żar bijące od lwa, na murawie tylko poświata
    P = promienie(h, w, sr, 15, 5) * gladko(.30, .55, r) * (1 - .55 * gladko(.8, 1.5, r)) * niebo; T = 255 - (255 - T) * (1 - (P * .42)[..., None] * rgb("FF6AB0") / 255)
    L = linie(h, w, sr, 120, 7, .55, .95, 7.0) * gladko(.45, .8, r); T = mix(T, rgb("FFE9A8"), (.55 * L * (.35 + .65 * niebo))[..., None])
    T = 255 - (255 - T) * (1 - np.clip(.95 * np.exp(-(r / .52) ** 2), 0, 1)[..., None] * rgb("FF9A3C") / 255)
    OB, OM = plomien(h, w, (930, 560), 340, 172, 640, 14, 5, ile=11, luk=-.10); OM = OM * (y < 840 - 14 * np.floor(np.clip(x - 300, 0, 400) / 28) * 0) * (x < 900); poz = OB * OM[..., None]  # ogon ognia ciągnie się za lwem w stronę kotka
    T = 255 - (255 - T) * (1 - .75 * np.clip(rozmyj(poz, 30) / 255 * 1.2, 0, 1)); T = mix(T, rgb("5A0A3C"), obwodka(OM, 6)[..., None]); T = mix(T, OB, OM[..., None])
    S = np.clip((A - 128) * 1.05 + 128, 0, 255); sam = np.clip(lew * (1 - kto), 0, 1); LW = np.clip(255 * (A / 255) ** 1.22 * np.float32([1.03, .97, .92]), 0, 255)  # lew ciemniejszy i cieplejszy, żeby było widać pysk
    LW *= (1 - .42 * gladko(.02, .75, rozmyj(kto, 24)))[..., None]  # cień za postaciami oddziela je od lwa
    T = mix(T, rgb("16042F"), obwodka(sam, 5)[..., None]); W = mix(T, LW, sam[..., None])
    OK = gladko(205, 238, A.min(2)) * sam * (y < 700) * (y > 400) * (x > 880) * (x < 1330); W = mix(W, np.float32([255, 255, 250]), OK[..., None]); W = 255 - (255 - W) * (1 - np.clip(rozmyj(OK, 20) * 1.9 + rozmyj(OK, 7) * .8, 0, 1)[..., None] * rgb("FFC65A") / 255)  # świecące oczy
    PL = np.clip(86 - np.hypot(x - 1142, y - 784), 0, 1) * sam; sz_ = S.mean(2, keepdims=True); W = mix(W, np.clip(mix(S, sz_, .55) * 1.06, 0, 255), PL[..., None])  # piłka biała, bez żółtego odblasku
    if tekst:
        NA.wklej(W, NA.napis("1 IN 30M", 146, "FFF58A", "FF8412", brzeg="FFFFFF", obrot=4), 1444, 150)
    W = mix(W, rgb("16042F"), obwodka(kto, 7)[..., None]); W = mix(W, S, kto[..., None])
    return np.clip(W, 0, 255)


# wachlarz krain: (id, który punkt obrazka krainy ma być w środku promienia: 0–1, powiększenie, jak daleko od środka wachlarza w px); od lewej strony kadru do prawej
WACHLARZ = [(186, "trawa", (.10, .48), .62, 900), (167, "smocza", (.52, .44), .74, 930), (150, "lodowiec", (.07, .47), .80, 800), (135, "candy", (.20, .34), .66, 640), (121, "ocean", (.11, .46), .74, 520), (107, "wulkan", (.17, .50), .78, 430),
            (76, "kosmos", (.49, .43), .70, 500), (60, "miasto", (.90, .45), .74, 640), (44, "widmo", (.88, .52), .72, 700), (28, "pustynia", (.12, .58), .72, 720), (13, "olimp", (.90, .56), .72, 640), (-9, None, None, None, None)]  # pierwsza liczba: kąt lewego brzegu


def wachlarz(h, w, sr):  # jedenaście krain w promieniach bijących od środka sr (kąty w stopniach, 0 w prawo, 90 w górę)
    T = np.zeros((h, w, 3), np.float32); D = 3000; n = 2; LI = np.zeros((h * n, w * n), np.uint8); P = lambda a, r: np.array([sr[0] + r * np.cos(np.radians(a)), sr[1] - r * np.sin(np.radians(a))])
    for (a0, id, uv, sk, r), (a1, *_) in zip(WACHLARZ, WACHLARZ[1:]):
        O = cv2.cvtColor(cv2.imread(os.path.join(DOM, "pelny", "swiat_" + id, "0000.png")), cv2.COLOR_BGR2RGB); H, W = O.shape[:2]; c = P((a0 + a1) / 2, r)
        X = cv2.warpAffine(cv2.resize(O, None, fx=sk, fy=sk, interpolation=cv2.INTER_AREA), np.float32([[1, 0, c[0] - uv[0] * W * sk], [0, 1, c[1] - uv[1] * H * sk]]), (w, h), borderMode=cv2.BORDER_REFLECT_101).astype(np.float32)
        b0, b1 = a0 + (30 if a0 == WACHLARZ[0][0] else 0), a1 - (30 if a1 == WACHLARZ[-1][0] else 0); m = np.zeros((h * n, w * n), np.uint8); cv2.fillPoly(m, [np.round(np.array([sr, P(b0, D), P((b0 + b1) / 2, D), P(b1, D)]) * n * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
        m = cv2.resize(m, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32) / 255; T = T * (1 - m[..., None]) + X * m[..., None]
        if a0 != WACHLARZ[0][0]: cv2.fillPoly(LI, [np.round(np.array([sr, P(a0 - .5, D), P(a0 + .5, D)]) * n * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)  # biały klin między krainami, szerszy ku brzegom
    return mix(T, np.float32([255, 250, 225]), cv2.resize(LI, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32)[..., None] / 255)


def ikonka(n, skala):  # znak z atlasu gry powiększony co do piksela → (barwa, krycie)
    if not hasattr(ikonka, "t"): ikonka.t = open(os.path.join(KOR, "zrodla", "wspolne", "Atlas.luau"), encoding="utf-8").read()
    m = re.search(r"\n\t%s = \{ \"(\w+)\", (\d+), (\d+), (\d+), (\d+)," % n, ikonka.t); x, y, sz, wy = map(int, m.groups()[1:5]); a = cv2.imread(os.path.join(KOR, "assets", "processed", "Crycket11", "C11%s.png" % m[1]), -1)[y:y + wy, x:x + sz]
    a = np.kron(a[2::4, 2::4], np.ones((4 * skala, 4 * skala, 1), np.uint8)) if float(skala).is_integer() else cv2.resize(a[2::4, 2::4], None, fx=4 * skala, fy=4 * skala, interpolation=cv2.INTER_NEAREST)
    return a[..., 2::-1].astype(np.float32), a[..., 3].astype(np.float32) / 255


def karta(baner, wys, ramka=("FFF3A0", "FF9A1E"), u=.5, szer=.74):  # karta skilla jak z talii: pionowy wycinek prawdziwego banera z gry (u: środek 0–1) w złotej ramce
    B = cv2.cvtColor(cv2.imread(os.path.join(KOR, "assets", "processed", "Crycket11", "C11BanerMix%s.png" % baner)), cv2.COLOR_BGR2RGB)[7:-7]; H = B.shape[0]; s = int(H * szer); x = int(np.clip(u * B.shape[1] - s / 2, 8, B.shape[1] - s - 8))
    f = wys / H; B = cv2.resize(B[:, x:x + s], None, fx=f, fy=f, interpolation=cv2.INTER_AREA).astype(np.float32)
    g, c = max(6, int(wys * .05)), 5; h, w = B.shape[0] + 2 * (g + c), B.shape[1] + 2 * (g + c); W = np.zeros((h, w, 3), np.float32) + rgb("16042F"); a, b = rgb(ramka[0]), rgb(ramka[1])
    W[c:-c, c:-c] = a + (b - a) * np.linspace(0, 1, h - 2 * c)[:, None, None]; W[c + g:-c - g, c + g:-c - g] = B; return W, np.ones((h, w), np.float32)


def obroc(N, kat, skala=1.):
    W, K = N; h, w = K.shape; M = cv2.getRotationMatrix2D((w / 2, h / 2), kat, skala); c, s = abs(M[0, 0]), abs(M[0, 1]); nw, nh = int(w * c + h * s) + 4, int(h * c + w * s) + 4; M[0, 2] += nw / 2 - w / 2; M[1, 2] += nh / 2 - h / 2
    a, k = cv2.warpAffine(W * K[..., None], M, (nw, nh), flags=cv2.INTER_AREA), cv2.warpAffine(K, M, (nw, nh), flags=cv2.INTER_AREA); return a / np.maximum(k, 1e-3)[..., None], k


def naklej(W, N, x, y, obw=5, cien=14):  # naklejka z ciemną obwódką i cieniem
    B, K = N; z = obw + cien * 2 + 4; B, K = np.pad(B, ((z, z), (z, z), (0, 0))), np.pad(K, z); C = np.clip(rozmyj(np.roll(K, cien // 2, 0), cien / 2) * .55, 0, 1)
    NA.wklej(W, (np.zeros_like(B) + rgb("12032A"), C), x, y)
    if obw: NA.wklej(W, (np.zeros_like(B) + rgb("16042F"), obwodka(K, obw)), x, y)
    return NA.wklej(W, (B, K), x, y)


def miniatura3():
    A, M = wczytaj("miniatura3"); h, w = A.shape[:2]; kto, sw = (np.clip(M[:, :, i], 0, 1) for i in range(2)); y, x = np.mgrid[0:h, 0:w].astype(np.float32); sr = (1168, 470); r = np.hypot(x - sr[0], y - sr[1]) / h; cale = np.clip(kto + sw, 0, 1)
    A, ile = bez_kropek(A, M[:, :, 2], cale, 13); print("kropki usunięte:", ile)
    T = wachlarz(h, w, (1080, 600)); T = np.clip((T - T.mean((0, 1))) * .96 + T.mean((0, 1)) + 4, 0, 255)
    T = 255 - (255 - T) * (1 - np.clip(1.05 * np.exp(-(r / .30) ** 2) + .28 * np.exp(-(r / .75) ** 2), 0, 1)[..., None] * rgb("FFE27A") / 255)  # blask zza lwa
    S = np.clip((A - 128) * 1.05 + 130, 0, 255); W = mix(T, S, cale[..., None])
    ziel = gladko(0, 26, A[:, :, 1] - np.maximum(A[:, :, 0], A[:, :, 2])); lew = sw * (1 - kto) * (1 - ziel) * np.clip(1.6 - np.hypot((x - 1150) / 470, (y - 440) / 460), 0, 1)  # lew: cieplejszy i ciemniejszy, żeby było widać pysk
    LW = np.clip(255 * (A / 255) ** 1.26 * np.float32([1.03, .97, .90]), 0, 255) * (1 - .40 * gladko(.02, .75, rozmyj(kto, 24)))[..., None]; PL = np.clip(74 - np.hypot(x - 1232, y - 578), 0, 1); W = mix(W, LW, (lew * (1 - PL))[..., None])
    OK = gladko(205, 238, A.min(2)) * sw * (1 - kto) * (y < 430) * (y > 325) * (x > 1050) * (x < 1345); W = mix(W, np.float32([255, 255, 250]), OK[..., None]); W = 255 - (255 - W) * (1 - np.clip(rozmyj(OK, 20) * 1.9 + rozmyj(OK, 7) * .8, 0, 1)[..., None] * rgb("FFC65A") / 255)  # świecące oczy
    N = lambda n, sk, kat=0.: obroc(ikonka(n, sk), kat) if kat else ikonka(n, sk)
    for b, u, kat, px, py in (("Kraken", .50, 15, 1602, 144), ("Skrzydla", .55, -15, 1836, 144), ("Smok", .46, 0, 1719, 120)): naklej(W, obroc(karta(b, 205, u=u), kat), px, py)
    naklej(W, N("notes6", 1.5, 0), 1719, 262)
    W = mix(W, rgb("16042F"), (obwodka(kto, 7) * 1)[..., None]); W = mix(W, S, kto[..., None])
    for px, py, sk, kat in ((70, 590, 1, 14), (300, 640, 1, -10), (505, 700, 1, 20), (1650, 742, 1, -16), (1690, 905, 1, 12), (1886, 770, 1, 10)): naklej(W, N("moneta", sk, kat), px, py, 4, 10)
    gl = np.clip(1 - np.abs(x - 1800) / (70 + np.clip(880 - y, 0, 400) * .42), 0, 1) * gladko(500, 860, y) * gladko(905, 872, y); W = 255 - (255 - W) * (1 - (.75 * rozmyj(gl.astype(np.float32), 8))[..., None] * rgb("FFE68A") / 255)  # blask z otwartej kapsuły
    NA.wklej(W, NA.napis("1 IN 30M", 122, "FFF58A", "FF8412", brzeg="FFFFFF", obrot=3), 1238, 948)
    return W, S, kto, sw


def podglad_miniatury(A, wynik):  # cała i w wielkościach z listy gier
    W = np.full((1010, 1320, 3), 245, np.uint8); W[:, 660:] = (28, 30, 36); B = lambda s: cv2.resize(np.clip(A, 0, 255).astype(np.uint8), (s, s * 9 // 16), interpolation=cv2.INTER_AREA); W[12:12 + 720, 20:1300] = B(1280)
    for s, px in {384: 20, 256: 420, 320: 690, 192: 1030}.items(): W[748:748 + s * 9 // 16, px:px + s] = B(s)
    cv2.imwrite(wynik, cv2.cvtColor(W, cv2.COLOR_RGB2BGR), [cv2.IMWRITE_JPEG_QUALITY, 92]); return wynik


def podglad(A, wynik):  # tak widzi to gracz: 512, 256, 150, 90 i 64 px na jasnym i ciemnym tle
    W = np.full((560, 1180, 3), 245, np.uint8); W[:, 590 + 0:] = (28, 30, 36); x = 20
    B = lambda s: cv2.resize(np.clip(A, 0, 255).astype(np.uint8), (s, s), interpolation=cv2.INTER_AREA)
    W[24:536, 20:532] = B(512); x = 610
    for s, (px, py) in {256: (610, 24), 150: (890, 24), 90: (1060, 24), 64: (890, 200), 48: (970, 200)}.items(): W[py:py + s, px:px + s] = B(s)
    cv2.imwrite(wynik, cv2.cvtColor(W, cv2.COLOR_RGB2BGR), [cv2.IMWRITE_JPEG_QUALITY, 92]); return wynik


def zloz(n):
    if n == "ikona":
        for v in ("blekit", "fiolet"):
            A = ikona(v); zapisz(os.path.join(DOM, "ikona_%s_1024.png" % v), A); podglad(A, os.path.join(DOM, "ikona_%s_podglad.jpg" % v))
            zapisz(os.path.join(DOM, "ikona_%s_512.png" % v), cv2.resize(np.clip(A, 0, 255).astype(np.uint8), (512, 512), interpolation=cv2.INTER_AREA).astype(np.float32))
        return True
    if n == "miniatura":
        A = miniatura(); zapisz(os.path.join(DOM, "miniatura_lew.png"), A); podglad_miniatury(A, os.path.join(DOM, "miniatura_lew_podglad.jpg")); return True
    if n == "miniatura3":
        A = miniatura3()[0]; zapisz(os.path.join(DOM, "miniatura_gra.png"), A); podglad_miniatury(A, os.path.join(DOM, "miniatura_gra_podglad.jpg")); return True
