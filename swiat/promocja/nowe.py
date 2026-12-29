# -*- coding: utf-8 -*-
"""Składa miniatury z warstw (nit, sekret, smoki, zagroda). Każda warstwa to osobny rysunek z Blendera bez tła; tu dochodzi malowane tło, obwódki, blask i napisy."""
import os
import cv2
import numpy as np
import napisy as NA
from skladanie import DOM, rgb, mix, gladko, rampa, promienie, linie, rozmyj, obwodka, zapisz, plomien, ikonka, obroc, naklej, bez_kropek, podglad_miniatury
JAK = "pelny"


def warstwa(n):  # → (barwa, krycie) w 1920 × 1080
    f = os.path.join(DOM, JAK, n, "0000"); A, M = (cv2.cvtColor(cv2.imread(f + k + ".png"), cv2.COLOR_BGR2RGB).astype(np.float32) for k in ("", "_m"))
    K = np.clip(np.maximum(M[..., 0], M[..., 1]) / 255, 0, 1)
    if A.shape[1] != 1920: A, K = (cv2.resize(q, (1920, 1080), interpolation=cv2.INTER_CUBIC) for q in (A, K))
    A, _ = bez_kropek(A, M[..., 2] / 255, K, 16); return A, np.clip(K, 0, 1)


def poloz(W, A, K, obw="16042F", px=8, bialy=0, cien=0.):  # warstwa z ciemną (i opcjonalnie jasną) obwódką
    if cien: W = W * (1 - cien * gladko(.02, .8, rozmyj(K, 26)))[..., None]
    if bialy: W = mix(W, np.float32([255, 255, 255]), obwodka(K, px + bialy)[..., None])
    W = mix(W, rgb(obw), obwodka(K, px)[..., None]); return mix(W, A, K[..., None])


siatka = lambda: np.mgrid[0:1080, 0:1920].astype(np.float32)
swiec = lambda T, m, h: 255 - (255 - T) * (1 - np.clip(m, 0, 1)[..., None] * rgb(h) / 255)


def kraina(id, skala, x0, y0, szer=1920):  # gotowy obrazek krainy (zrob.py swiaty): powiększony, z lewym górnym rogiem w (x0, y0)
    O = cv2.cvtColor(cv2.imread(os.path.join(DOM, "pelny", "swiat_" + id, "0000.png")), cv2.COLOR_BGR2RGB); return cv2.warpAffine(O, np.float32([[skala, 0, x0], [0, skala, y0]]), (1920, 1080), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE).astype(np.float32)


def kwadraty(m, k):  # maska schodkowa z kratek k px, jak wszystko w stylu MIX
    h, w = m.shape; return cv2.resize(cv2.resize(m, (w // k, h // k), interpolation=cv2.INTER_AREA).round(), (w, h), interpolation=cv2.INTER_NEAREST)


def drobne(n, ziarno, barwy, sr, r0, r1, bok, W, unikaj=None):  # lecące kostki: kwadraty z ciemną obwódką
    g = np.random.default_rng(ziarno)
    for _ in range(n):
        a, r, b = g.uniform(0, 2 * np.pi), g.uniform(r0, r1), g.uniform(*bok); p = (sr[0] + np.cos(a) * r * 1.5, sr[1] + np.sin(a) * r); o = g.uniform(0, np.pi / 2)
        if unikaj is not None and 0 <= int(p[1]) < 1080 and 0 <= int(p[0]) < 1920 and unikaj[int(p[1]), int(p[0])] > .3: continue
        Q = np.array([[np.cos(o + i * np.pi / 2), np.sin(o + i * np.pi / 2)] for i in range(4)]) * b
        for s, c in ((1 + 5 / b, "16042F"), (1, barwy[int(g.integers(len(barwy)))])): cv2.fillPoly(W, [np.round((np.array(p) + Q * s) * 16).astype(np.int32)], rgb(c).tolist(), cv2.LINE_AA, 4)
    return W


def nit():
    y, x = siatka(); sr = (960, 420); r = np.hypot(x - sr[0], y - sr[1])
    S = kraina("smocza", 1.55, -30, -430).mean(2) / 255; T = np.repeat((255 * np.clip((S - .28) * .62, 0, 1) ** 1.25)[..., None], 3, 2) * np.float32([.92, .95, 1.1])  # czarno-biała kraina w nocy
    T = T * (1 - .55 * gladko(300, 60, y))[..., None]
    L = linie(1080, 1920, sr, 90, 7, .62, .98, 8.0) * gladko(560, 900, r); T = mix(T, np.float32([240, 242, 255]), (.75 * L)[..., None])
    T = swiec(T, .55 * np.exp(-(r / 720) ** 2), "8FA0FF")
    K = kwadraty((r < 505).astype(np.float32), 20); T = mix(T, np.float32([250, 251, 255]), K[..., None]); g = np.random.default_rng(5)  # wielki biały księżyc z kratek
    for cx, cy, cr in ((610, 250, 60), (1330, 190, 46), (1370, 330, 28), (560, 420, 34), (1290, 640, 50)): T = mix(T, np.float32([214, 219, 238]), kwadraty((np.hypot(x - cx, y - cy) < cr).astype(np.float32), 20)[..., None])
    A, M = warstwa("nit__a"); oko = np.hypot((x - 960) / 290, (y - 360) / 150) < 1  # rysownik rozjaśnia czerń neonu do różu: źrenice i obwódki oczu z powrotem ciemne, bez białych odprysków w źrenicy
    roz = oko * (A[..., 1] < 78) * (A[..., 0] > 150) * (A[..., 2] > .62 * A[..., 0]); odp = (y > 350) * (y < 425) * (((x > 795) & (x < 850)) | ((x > 1075) & (x < 1130))) * (A.min(2) > 90)
    A = mix(A, rgb("1C0618"), np.clip(rozmyj(cv2.dilate(np.maximum(roz, odp).astype(np.float32), np.ones((3, 3))), .8), 0, 1)[..., None])
    T = poloz(T, A, M, px=9)
    A, M = warstwa("nit__b"); T = poloz(T, A, M, px=8, bialy=8, cien=.35)
    T = swiec(T, .55 * np.exp(-(np.hypot(x - 960, y - 742) / 190) ** 2), "FF2038")
    A, M = warstwa("nit__c"); T = poloz(T, A, M, px=7, bialy=5)
    return NA.wklej(T, NA.napis("77 GOALS!", 132, "FFFFFF", "FF3048", brzeg="FFFFFF", swiatlo=.012, obrot=2), 960, 948)


def sekret():
    y, x = siatka(); sr = (1330, 470); r = np.hypot(x - sr[0], y - sr[1]) / 1080
    T = rampa(r, [(0, "FFFFFF"), (.28, "FFF6A0"), (.50, "FFC828"), (.80, "FF8A1E"), (1.2, "F0501E")]); T = mix(T, T * .84, (promienie(1080, 1920, sr, 13, 4) * gladko(.2, .5, r))[..., None])
    Z = (x + (y - 540) * .22 < 800).astype(np.float32); B = rampa(np.hypot(x - 330, y - 560) / 1080, [(0, "8FD0F4"), (.5, "3E86D8"), (.9, "2452A8")]); T = mix(T, B, Z[..., None])  # lewa strona chłodna i zwykła, prawa płonie
    T = mix(T, np.float32([255, 255, 255]), np.clip(8 - np.abs(x + (y - 540) * .22 - 800), 0, 1)[..., None])
    for k in "abc":
        A, M = warstwa("sekret__" + k)
        if k == "b": bl = (A.min(2) > 205) * ((x < 1040) | (x > 1810) | ((x > 1640) & (y < 170))); A = mix(A, rgb("FFB4F0"), np.clip(rozmyj(bl.astype(np.float32), .8), 0, 1)[..., None])  # skrzela: bez białych odprysków światła
        T = poloz(T, A, M, px=9, bialy=7 if k == "b" else 0)
        if k == "b": T = swiec(T, .45 * np.exp(-(np.hypot((x - 1400) / 420, (y - 690) / 90)) ** 2), "FFE88A")
    for k in "de": T = poloz(T, *warstwa("sekret__" + k), px=8, bialy=6, cien=.25)
    NA.wklej(T, NA.napis("COMMON", 60, "FFFFFF", "B4BCD0", brzeg="FFFFFF", swiatlo=.012), 752, 985)
    return NA.wklej(T, NA.napis("SECRET!", 138, "FFF58A", "FF8412", brzeg="FFFFFF", swiatlo=.012, obrot=3), 1440, 940)


def smoki():
    y, x = siatka(); T = kraina("smocza", 1.55, -30, -380); sr = (960, 335); r = np.hypot(x - sr[0], y - sr[1]) / 1080
    T = np.clip(T.mean(2, keepdims=True) * .35 + T * .65, 0, 255) * np.float32([.40, .34, .80]); T = swiec(T, .5 * np.exp(-(r / .8) ** 2), "7A3CFF")  # granatowa noc: odcina się od niej i zieleń, i czerwień
    L = linie(1080, 1920, sr, 110, 9, .5, .95, 7.0) * gladko(.35, .7, r); T = mix(T, rgb("FFF0B0"), (.7 * L)[..., None]); T = swiec(T, 1.0 * np.exp(-(r / .34) ** 2), "FFE27A")
    for k in "ab": T = poloz(T, *warstwa("smoki__" + k), px=9)
    for z, ba in ((180, ("0C7C62", "14A878", "2ED394", "6CF0B4", "C6FFE2", "FFFFFF")), (0, ("8C113D", "CC1E3A", "F43C40", "FF7A5A", "FFC2A0", "FFFFFF"))):  # każdy smok zieje swoją barwą w piłkę
        pr = [0, .16, .34, .52, .70, .86]; OB, OM = plomien(1080, 1920, (960, 335), 128, z, 420, 12, 11 + z, ile=8, barwy=list(zip(pr, ba))); OM = OM * (np.where(z == 0, (x >= 960) & (x < 1330), (x < 960) & (x > 590))); T = mix(T, rgb("16042F"), obwodka(OM, 6)[..., None] * (np.abs(x - 960) > 6)[..., None]); T = mix(T, OB, OM[..., None])
    T = swiec(T, .6 * np.exp(-(np.hypot(x - 960, y - 335) / 230) ** 2), "FFF0A0")
    T = poloz(T, *warstwa("smoki__d"), px=8)
    T = poloz(T, *warstwa("smoki__c"), px=8, bialy=7, cien=.3)
    return NA.wklej(T, NA.napis("SAVE THIS!", 130, "FFF58A", "FF8412", brzeg="FFFFFF", swiatlo=.012, obrot=2), 960, 960)


def zagroda():
    y, x = siatka(); T = kraina("trawa", 1.5, 0, -420); sr = (960, 520); r = np.hypot(x - sr[0], y - sr[1]) / 1080
    T = swiec(T, .45 * promienie(1080, 1920, sr, 14, 6) * gladko(.2, .6, r), "FFFFFF"); T = swiec(T, np.exp(-(r / .55) ** 2), "FFF3A0")
    for k in "abc": T = poloz(T, *warstwa("zagroda__" + k), px=7, cien=.22)
    T = swiec(T, .7 * np.exp(-(np.hypot((x - 960) / 420, (y - 560) / 430)) ** 4), "FFE676")
    T = poloz(T, *warstwa("zagroda__d"), px=10, bialy=9, cien=.2)
    for px, py, sk, kat in ((610, 640, 1.5, 14), (1320, 640, 1.5, -12), (80, 950, 1.5, 20), (1850, 940, 1.5, -16), (560, 60, 1, 10), (1390, 70, 1, -10)): naklej(T, obroc(ikonka("moneta", sk), kat), px, py, 5, 10)
    return NA.wklej(T, NA.napis("60+ PETS!", 150, "FFF58A", "FF8412", brzeg="FFFFFF", swiatlo=.012, obrot=3), 960, 930)


def zloz(n, jak="pelny"):
    global JAK
    JAK = jak; A = globals()[n](); p = os.path.join(DOM, "miniatura_%s.png" % n) if jak == "pelny" else os.path.join(DOM, "szkic", n + ".png")
    zapisz(p, A); podglad_miniatury(A, p.replace(".png", "_podglad.jpg")); print(p, os.path.getsize(p)); return True


def plansza(ids=("nit", "smoki", "sekret", "zagroda")):  # wszystkie naraz, duże i obok wersje 300 px
    W = np.full((4 * 640 + 20, 1138 + 360, 3), (36, 30, 28), np.uint8)
    for i, n in enumerate(ids):
        A = cv2.imread(os.path.join(DOM, "miniatura_%s.png" % n)); y = 20 + i * 640; W[y:y + 620, 18:18 + 1102] = cv2.resize(A, (1102, 620), interpolation=cv2.INTER_AREA); W[y:y + 169, 1160:1460] = cv2.resize(A, (300, 169), interpolation=cv2.INTER_AREA)
    p = os.path.join(DOM, "nowe_plansza.jpg"); cv2.imwrite(p, W, [cv2.IMWRITE_JPEG_QUALITY, 90]); return p
