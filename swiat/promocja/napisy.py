# -*- coding: utf-8 -*-
"""Napisy na obrazach promocyjnych: grube litery z gradientem, schodkowym połyskiem, dwiema obwódkami i cieniem, lekko pochylone. Kroje: Google Fonts z robocze/film_anime/czcionki (SIL OFL 1.1)."""
import os
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
KOR = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); CZC = os.path.join(KOR, "robocze", "film_anime", "czcionki")
KROJE = dict(kanit="kanit/Kanit-BlackItalic.ttf", bangers="bangers/Bangers-Regular.ttf", anton="anton/Anton-Regular.ttf")
rgb = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32)


def litery(tekst, wys, kroj="kanit", swiatlo=.0, pochyl=0.):  # maska 0–1 z wielkimi literami o wysokości wys px i zapasem dookoła
    F = ImageFont.truetype(os.path.join(CZC, KROJE[kroj]), 400); b = F.getbbox("H", anchor="ls"); em = int(400 * wys * 2 / -b[1]); F = ImageFont.truetype(os.path.join(CZC, KROJE[kroj]), em); z = int(wys * 1.2); x, P = float(z), []
    for q in tekst: P.append((x, q)); x += F.getlength(q) + swiatlo * em
    m = Image.new("L", (int(x + z), int(wys * 2 + 2 * z))); d = ImageDraw.Draw(m)
    for x, q in P: d.text((x, z + wys * 2), q, font=F, fill=255, anchor="ls")
    m = np.asarray(m)
    if pochyl: h, w = m.shape; m = cv2.warpAffine(m, np.float32([[1, -pochyl, pochyl * h / 2], [0, 1, 0]]), (w, h))
    return cv2.resize(m, (m.shape[1] // 2, m.shape[0] // 2), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


def gruba(m, r):
    n = 2 * int(np.ceil(r)) + 1; return np.clip(cv2.GaussianBlur(cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (n, n))), (0, 0), .7), 0, 1)


def napis(tekst, wys, gora, dol, obw="16042F", brzeg=None, gr=.10, gr2=.05, glebia=.10, kroj="kanit", swiatlo=.0, obrot=0., polysk=True):
    """→ (barwa h×w×3, krycie h×w), środek liter w środku obrazka. gora/dol: gradient liter; obw: ciemna obwódka; brzeg: jasna obwódka na zewnątrz; glebia: jak daleko w dół schodzi bok liter"""
    m = litery(tekst, wys, kroj, swiatlo); h, w = m.shape; y = np.mgrid[0:h, 0:w][0].astype(np.float32); t = np.clip((y - (h - wys) / 2) / wys, 0, 1)[..., None]
    C = rgb(gora) + (rgb(dol) - rgb(gora)) * np.where(t < .5, t * .55, .45 + t * .55)
    if polysk: C = np.where((t > .07) & (t < .13), 255, C)
    o1 = gruba(m, wys * gr); bok = o1.copy(); n = int(wys * glebia)
    for i in range(1, n + 1): bok = np.maximum(bok, np.roll(o1, i, 0))
    W, K = np.zeros((h, w, 3), np.float32), np.zeros((h, w), np.float32)
    def na(c, a):
        nonlocal W, K
        a3 = a[..., None]; W = W * (1 - a3) + np.asarray(c, np.float32) * a3; K = K * (1 - a) + a
    if brzeg: na(rgb(brzeg), gruba(bok, wys * gr2))
    na(rgb(obw), bok); cien = np.clip(np.roll(m, int(wys * .035), 0) - m, 0, 1); na(rgb(dol) * .55, np.maximum(m, cien)); na(C, m)
    if obrot:
        M = cv2.getRotationMatrix2D((w / 2, h / 2), obrot, 1); c = abs(np.cos(np.radians(obrot))), abs(np.sin(np.radians(obrot))); nw, nh = int(w * c[0] + h * c[1]), int(h * c[0] + w * c[1]); M[0, 2] += nw / 2 - w / 2; M[1, 2] += nh / 2 - h / 2
        W, K = (cv2.warpAffine(q, M, (nw, nh), flags=cv2.INTER_CUBIC) for q in (W, K)); K = np.clip(K, 0, 1); W = np.clip(W, 0, 255)
    return W / np.maximum(K, 1e-3)[..., None], K


def wklej(A, N, x, y, kryje=1.):  # środek napisu w punkcie (x, y)
    B, K = N; h, w = K.shape; x0, y0 = int(round(x - w / 2)), int(round(y - h / 2)); a, b, c, d = max(0, y0), min(A.shape[0], y0 + h), max(0, x0), min(A.shape[1], x0 + w)
    k = (K[a - y0:b - y0, c - x0:d - x0] * kryje)[..., None]; A[a:b, c:d] = A[a:b, c:d] * (1 - k) + np.clip(B[a - y0:b - y0, c - x0:d - x0], 0, 255) * k
    return A
