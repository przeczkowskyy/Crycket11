# -*- coding: utf-8 -*-
"""Pomocnicy grafiki 2D, z których mogą korzystać wszystkie odcinki od drugiego: linie skupienia i prędkości, klatka uderzenia, paski i tytuł z gry, plansze malowane pędzlem, pastele, szalik „TO BE CONTINUED”, układ napisów do kwestii.
Sam plik nie ma żadnych klatek filmu i niczego nie rejestruje. Odcinek 1 trzyma te funkcje u siebie (nakladki_*.py obok) i z tego pliku nie korzysta. Kto co rysuje: nakladki_*.py w folderze odcinka."""
import math
import cv2
import numpy as np
from PIL import Image
import litery
import nakladki_pismo as P
import nakladki_tusz as T
from nakladki_pismo import BIEL, CZERW, H, PAPIER, TUSZ, W, pam, wklej
from nakladki_os import glosno, hop, los, sprez, wali
P.FONTY.update(abril="abrilfatface/AbrilFatface-Regular.ttf", cinzel="cinzeldecorative/CinzelDecorative-Black.ttf", playfair="playfairdisplaysc/PlayfairDisplaySC-BlackItalic.ttf", rozha="rozhaone/RozhaOne-Regular.ttf", noto="notosansjp/NotoSansJP[wght].ttf")
rz = P.rzad


# ------------------------------------------------------------------ linie, kręgi, klatka tuszem
def skup(k, cx, cy, rx, ry, ile=120, grub=0.020, barwa=BIEL, kryje=0.9, chaos=0.35, co=2, za=True, pilka=False, z=0):  # linie skupienia, nowe co „co” klatek
    k.linie(T.skupienie(k.f // co * 7 + z, cx, cy, rx, ry, ile, grub, chaos), barwa, kryje, za, pilka)


def ped(k, kat, ile=60, dl=(500, 1500), gr=(2, 14), pas=None, barwa=BIEL, kryje=0.8, szybko=190, co=2, za=True, pilka=False, luk=0.0, z=0):  # linie prędkości: pędzą wzdłuż kąta
    k.linie(T.pedowe(k.f // co * 5 + z, kat, ile, dl, gr, pas, k.f * szybko, luk=luk), barwa, kryje, za, pilka)


def kreski(k, x, y, r0, r1, ile, gr=7, od=0.0, do=360.0, barwa=BIEL, obw=5, kryje=1.0, z=0, za=False):  # kilka krótkich kresek dookoła punktu, jak przy klaśnięciu
    A, B = np.zeros((H, W), np.uint8), None; r = los(z, k.f // 2, 5); q = []
    for i in range(ile):
        a = math.radians(od + (do - od) * (i + 0.5) / ile + r.normal() * 4); c, s = math.cos(a), -math.sin(a); u, v = r0 * r.uniform(0.92, 1.1), r1 * r.uniform(0.85, 1.12); g = gr * r.uniform(0.7, 1.2) / 2
        q.append([(x + c * u - s * g * 0.5, y + s * u + c * g * 0.5), (x + c * (u * 0.6 + v * 0.4) - s * g, y + s * (u * 0.6 + v * 0.4) + c * g), (x + c * v, y + s * v), (x + c * (u * 0.6 + v * 0.4) + s * g, y + s * (u * 0.6 + v * 0.4) - c * g), (x + c * u + s * g * 0.5, y + s * u - c * g * 0.5)])
    T._wielokaty(A, q)
    if obw:
        x0, y0, x1, y1 = (max(0, int(x - r1 * 1.3 - 20)), max(0, int(y - r1 * 1.3 - 20)), min(W, int(x + r1 * 1.3 + 20)), min(H, int(y + r1 * 1.3 + 20)))
        if x1 > x0 and y1 > y0:
            B = np.zeros((H, W), np.uint8); B[y0:y1, x0:x1] = cv2.dilate(A[y0:y1, x0:x1], cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * obw + 1, 2 * obw + 1))); k.linie(B, TUSZ, kryje, za)
    k.linie(A, barwa, kryje, za)


def fala(k, x, y, r, gr, barwa=BIEL, kryje=1.0, ry=None, za=False):  # rozchodzący się okrąg, nierówny jak odręczny
    A = np.zeros((H, W), np.uint8); a = np.linspace(0, 2 * math.pi, 90); q = los(int(x), int(y), k.f // 2); f = 1 + 0.018 * np.sin(3 * a + q.uniform(0, 6)) + 0.012 * np.sin(7 * a + q.uniform(0, 6))
    p = np.stack([x + np.cos(a) * r * f, y + np.sin(a) * (ry or r) * f], 1); cv2.polylines(A, [np.round(p * 16).astype(np.int32)], True, 255, max(1, round(gr)), cv2.LINE_AA, 4); k.linie(A, barwa, kryje, za)


def klatka_tuszem(k, wariant, cx, cy, z, akcent=CZERW, **r):
    k.ob = T.uderzenie(k.ob, k.post, k.kontur(), wariant, cx, cy, z, akcent, **r)


# ------------------------------------------------------------------ paski i serca z gry, tytuł gry
wej5 = lambda e: 1 - (1 - min(1.0, (e + 1) / 5)) ** 3


ZL3, NI3, SZ3 = ((255, 236, 120), (255, 208, 48), (236, 160, 24)), ((170, 226, 255), (84, 176, 255), (40, 110, 230)), ((170, 170, 190), (130, 130, 156), (96, 96, 124))


@pam
def pasek_ramka(szer, h):
    ram, kon = litery.wycinek("pasek"), litery.wycinek("pasekk"); k = h / 40
    r = Image.new("RGBA", (szer, h)); a = ram.resize((round(688 * k), h), Image.LANCZOS); b = kon.resize((max(1, round(16 * k)), h), Image.LANCZOS); x = 0
    while x < szer - b.width:
        r.paste(a.crop((0 if not x else round(20 * k), 0, a.width - round(20 * k), h)), (x, 0)); x += a.width - round(40 * k)
    r.paste(b, (szer - b.width, 0)); return r


@pam
def pasek(szer, h, ile, barwy, lustro=False, pekniety=False):  # ile: część paska (co pół procent); lustro: rośnie od prawej
    a = np.array(pasek_ramka(szer, h)); z = max(1, round(h * 0.175)); L = round((szer - 2 * z) * ile)
    if L > 0:
        for j in range(3):
            y0, y1 = round(z + (h - 2 * z) * (0, 0.30, 0.72)[j]), round(z + (h - 2 * z) * (0.30, 0.72, 1)[j]); s = slice(szer - z - L, szer - z) if lustro else slice(z, z + L); a[y0:y1, s] = (*barwy[j], 255)
    if pekniety:
        x = z + L; cv2.polylines(a, [np.int32([(x - 4, 0), (x + 5, h * 0.3), (x - 6, h * 0.55), (x + 4, h)])], False, (22, 17, 52, 255), 4, cv2.LINE_AA)
    return P.z_rgba(Image.fromarray(a))


@pam
def serce(r):  # serce z pikseli, takie jak z gry: czerwone, z ciemną obwódką
    w = [".##.##.", "#######", "#######", "#######", ".#####.", "..###..", "...#..."]; m = np.array([[c == "#" for c in q] for q in w]); m = np.pad(m, 1); o = cv2.dilate(m.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
    a = np.zeros((9, 9, 4), np.uint8); a[o] = (*TUSZ, 255); a[m] = (*CZERW, 255); a[2, 2] = a[2, 3] = a[3, 2] = (255, 170, 180, 255); return np.kron(a, np.ones((r, r, 1), np.uint8))


@pam
def _litera_tytulu(nr, j):
    return next(P.z_rgba(im) for im, _, _, a, b in litery.tytul(("SCORE", "ANIME GOALS", "FOR ANIMALS"), False)[0] if (a, b) == (nr, j))


@pam
def _cien_tytulu(nr, j):  # granatowy brzeg pod literą: tytuł czyta się także na tle zwierzaków
    a = P.zapas(np.ascontiguousarray(_litera_tytulu(nr, j)[..., 3]), 16); return P.zloz([(cv2.GaussianBlur(cv2.dilate(a, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (19, 19))), (0, 0), 1.2), TUSZ)])


# ------------------------------------------------------------------ plansze malowane: napisy, pieczęć, śnieg, wielkie znaki
@pam
def pingwin_tuszem(h):  # od tyłu, malutki → maska tuszu; stopy na dole
    S = 6; w = h; A = np.zeros((h * S + 40, w * S), np.uint8); q = lambda p: [np.round(np.float64([(w / 2 + x * h, (1 - y) * h) for x, y in p]) * S * 16).astype(np.int32)]
    f = lambda p, v=255: cv2.fillPoly(A, q(p), v, cv2.LINE_AA, 4)
    f([(-0.27, 0.10), (-0.30, 0.34), (-0.27, 0.56), (-0.235, 0.80), (-0.16, 0.90), (0.0, 0.93), (0.16, 0.90), (0.235, 0.80), (0.27, 0.56), (0.30, 0.34), (0.27, 0.10), (0.16, 0.05), (-0.16, 0.05)])
    f([(-0.05, 0.90), (-0.11, 1.0), (-0.01, 0.95), (0.03, 1.02), (0.05, 0.94), (0.12, 0.97), (0.06, 0.88)])  # czub
    f([(-0.25, 0.56), (-0.43, 0.30), (-0.40, 0.25), (-0.27, 0.36)]); f([(0.25, 0.56), (0.42, 0.36), (0.40, 0.29), (0.27, 0.37)])  # skrzydełka
    f([(-0.20, 0.06), (-0.22, 0.0), (-0.04, 0.0), (-0.05, 0.07)]); f([(0.05, 0.06), (0.04, 0.02), (0.20, 0.02), (0.20, 0.08)])
    return cv2.resize(P.postrzep(A, h * S * 0.010, h * S * 0.2, h * S * 0.004, 3), (w, h + 40 // S), interpolation=cv2.INTER_AREA)


@pam
def napis_pionowy(tekst, em, font, sucho, gruba, barwa, halo=0.0, odstep=1.0, ziarno=0):  # kolumna malowana pędzlem → duszek
    S = 1.5; m = P.litery_pion(tekst, font, int(em * S), odstep); m, _, _ = P.przytnij(m, int(em * S * 0.14)); m = P.pedzlem(m, em * S, sucho, ziarno, gruba)
    return P.zloz(([(P.obwodka(m, em * S * halo), PAPIER)] if halo else []) + [(m, barwa)], S)


@pam
def napis_drukowany(tekst, font, wys, barwa, halo=0.0, swiatlo=0.035, ziarno=0):  # łacińskie litery jak odbite z drewnianego klocka → duszek, dx, dy
    S = 2; em = round(wys * S / P._duza(font)); lit, sz = P.uloz(tekst, font, em, swiatlo); p = int(wys * S * 0.3); A = np.zeros((int(wys * S * 1.3) + 2 * p, int(sz) + 2 * p), np.uint8); lin = p + int(wys * S * 1.05)
    for z, x in lit:
        m, a, b, _ = P.glif(font, z, em)
        if m is not None: P._dodaj(A, m, p + x + a, lin + b)
    A = P.postrzep(A, wys * S * 0.006, wys * S * 0.4, wys * S * 0.005, ziarno); h, w = A.shape; o = P.obwodka(A, wys * S * halo) if halo else None
    dr = np.clip(1.62 + 0.55 * P.szum(h, w, 5.0, ziarno + 9) + 0.55 * P.szum(h, w, 60.0, ziarno + 8), 0, 1); A = (A * dr).astype(np.uint8)  # farba nie wszędzie dobrze przylega
    return P.zloz(([(o, PAPIER)] if halo else []) + [(A, barwa)], S), -p / S, -lin / S


@pam
def pieczec(bok, z=0):  # czerwona pieczęć z odciskiem łapki
    S = 3; b = bok * S; A = np.zeros((b, b), np.uint8); cv2.rectangle(A, (int(b * 0.05), int(b * 0.05)), (int(b * 0.95), int(b * 0.95)), 255, -1)
    for x, y, r, q in ((0.5, 0.64, 0.19, 0.16), (0.24, 0.46, 0.085, 0.11), (0.41, 0.29, 0.085, 0.115), (0.61, 0.29, 0.085, 0.115), (0.78, 0.47, 0.085, 0.11)):
        cv2.ellipse(A, (int(x * b), int(y * b)), (int(r * b), int(q * b)), 0, 0, 360, 0, -1, cv2.LINE_AA)
    A = P.postrzep(A, b * 0.014, b * 0.14, b * 0.007, z); A = (A * np.clip(1.25 + 0.6 * P.szum(b, b, 9.0, z + 3), 0, 1)).astype(np.uint8)
    return P.zloz([(A, (206, 30, 46))], S)


@pam
def _platki(n, z):
    r = np.random.default_rng(z); return np.stack([r.uniform(0, W, n), r.uniform(0, H, n), r.uniform(2.5, 9, n) ** 1.0, r.uniform(0, 6.28, n), r.uniform(0.6, 1.3, n)], 1)


def snieg(ob, f, n=130, z=5, wiatr=-3.0, spad=5.0, kryje=0.95, skala=1.0, barwa=BIEL):  # płatki namalowane jednym dotknięciem pędzla
    A = np.zeros((H, W), np.uint8)
    for x, y, r, a, v in _platki(n, z):
        r *= skala; X = (x + (wiatr * f + 16 * math.sin(a + f * 0.09)) * v * (0.5 + r / 9)) % (W + 40) - 20; Y = (y + spad * f * v * (0.5 + r / 9)) % (H + 40) - 20
        cv2.ellipse(A, (int(X * 16), int(Y * 16)), (int(r * 16), int(r * 0.78 * 16)), math.degrees(a), 0, 360, 255, -1, cv2.LINE_AA, 4)
    P.barwa(ob, A, barwa, kryje)


@pam
def _krople(z, r):
    return P.zloz([(T.chlapniecie(z, r, 80, grube=0.030), TUSZ)])


def znak(k, z, x, y, em, barwa, t, kryje=1.0, ziarno=0, s=1.0, za=True):  # wielki znak maluje się od góry; t: ile już namalowane
    m = P.znak_pedzlem(z, em, 0.50, ziarno, "boku", 0.016); h, w = m.shape
    if t < 1:
        g = np.clip(t * 1.25 * h - np.arange(h, dtype=np.float32)[:, None] - 0.18 * np.arange(w, dtype=np.float32)[None] + 0.10 * h * P.szum(h, w, 60, 3), 0, 40) / 40; m = (m * g).astype(np.uint8)
    d = np.dstack([cv2.convertScaleAbs(m, alpha=c / 255) for c in barwa] + [m]); wklej(k.ob, d, x, y, s, s, 0, kryje, k.za() if za else None)


# ------------------------------------------------------------------ pastele: tło, naklejki, wstążki, pieczątka, szalik
SLIWKA, ROZ, MALINA = (88, 52, 150), (255, 150, 196), (226, 62, 132)  # kreska pastelowego zakończenia, wstążki, serca


@pam
def _kropla(r):
    S = 4; b = 4 * r * S; A = np.zeros((b, b), np.uint8); t = np.linspace(0, 2 * math.pi, 60); x = np.sin(t) * np.sin(t / 2) ** 1.4 * 0.86; y = -np.cos(t) * 1.15
    cv2.fillPoly(A, [np.round(np.stack([b / 2 + x * r * S, b / 2 + y * r * S], 1) * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    bl = np.zeros_like(A); cv2.ellipse(bl, (int(b / 2 - r * S * 0.26), int(b / 2 + r * S * 0.42)), (int(r * S * 0.13), int(r * S * 0.24)), 20, 0, 360, 255, -1, cv2.LINE_AA)
    return P.zloz([(P.obwodka(A, r * S * 0.16), TUSZ), (A, (134, 214, 255)), (bl, BIEL)], S)


TLA = ((255, 208, 226), (198, 240, 224), (255, 236, 178), (220, 212, 255))  # pastel na każde uderzenie: podobnie jasne, żeby nic nie błyskało


@pam
def _kratka(nr):  # kratka jak na obrusie, ukośna, większa od kadru: przesuwa się przez samo przycięcie
    p = 62.0; n = int(2 * p * math.sqrt(2)) + 2; y, x = np.mgrid[0:H, 0:W + n].astype(np.float32); u, v = (x + y) / math.sqrt(2), (x - y) / math.sqrt(2)
    s = lambda q: np.clip(np.sin(q * math.pi / p) * p * 0.3 + 0.5, 0, 1); m = (s(u) + s(v)) * 0.5 * 0.42
    b = np.float32(TLA[nr]); return np.clip(b * (1 - m[..., None]) + 255 * m[..., None], 0, 255).astype(np.uint8)


@pam
def _pole(cx, cy):
    y, x = np.mgrid[0:H, 0:W].astype(np.float32); return np.arctan2(y - cy, x - cx), np.hypot(x - cx, y - cy)


def _promienie(ob, cx, cy, obrot, n=9, kryje=0.42):  # miękkie promienie zza postaci
    a, r = _pole(cx, cy); m = np.clip(np.sin(n * (a + math.radians(obrot))) * r * 0.16 + 0.5, 0, 1) * np.clip((r - 60) / 420, 0, 1); P.barwa(ob, (m * 255).astype(np.uint8), BIEL, kryje)


@pam
def _serwetka(R):  # koronkowa serwetka za postacią
    S = 2; b = int(2.3 * R * S); c = b // 2; A = np.zeros((b, b), np.uint8); q = lambda r, a: (int((c + r * R * S * math.cos(a)) * 16), int((c + r * R * S * math.sin(a)) * 16)); k = lambda A, r, a, pr, v: cv2.circle(A, q(r, a), int(pr * R * S * 16), v, -1, cv2.LINE_AA, 4)
    cv2.circle(A, (c, c), int(R * S * 0.985), 255, -1, cv2.LINE_AA); n = 28; al = [2 * math.pi * i / n for i in range(n)]; pol = math.pi / n
    for a in al: k(A, 1.0, a, 0.118, 255)
    for a in al:
        k(A, 1.015, a, 0.052, 0); k(A, 0.905, a + pol, 0.026, 0)
        x, y = q(0.795, a); cv2.ellipse(A, (x, y), (int(0.062 * R * S * 16), int(0.030 * R * S * 16)), math.degrees(a), 0, 360, 0, -1, cv2.LINE_AA, 4)
        k(A, 0.695, a + pol, 0.020, 0)
    o = cv2.subtract(P.obwodka(A, R * S * 0.007), A)
    return P.zloz([(o, (214, 170, 226)), (A, (255, 252, 254))], S)


def _obrys(A, r, kreska=0.055, biala=0.15):  # od spodu: kreska, biały brzeg naklejki, cienka kreska kształtu
    return [(P.obwodka(A, r * (kreska + biala + 0.035)), (214, 170, 226)), (P.obwodka(A, r * (kreska + biala)), BIEL), (P.obwodka(A, r * kreska), SLIWKA)]


@pam
def naklejka(co, r, barwa, cien):  # naklejka: serce, gwiazda, kokarda, łapka, kwiatek → duszek
    S = 3; b = int(3.4 * r * S); c = b / 2; A, B, L = np.zeros((b, b), np.uint8), np.zeros((b, b), np.uint8), np.zeros((b, b), np.uint8); R = r * S; pk = lambda p: [np.round((np.float64(p) * R + c) * 16).astype(np.int32)]; f = lambda M, p, v=255: cv2.fillPoly(M, pk(p), v, cv2.LINE_AA, 4)
    kolo = lambda M, x, y, a, h=None, kat=0, v=255: cv2.ellipse(M, (int((c + x * R) * 16), int((c + y * R) * 16)), (int(a * R * 16), int((h or a) * R * 16)), kat, 0, 360, v, -1, cv2.LINE_AA, 4)
    if co == "serce":
        t = np.linspace(0, 2 * math.pi, 90); f(A, np.stack([np.sin(t) ** 3 * 1.02, -(13 * np.cos(t) - 5 * np.cos(2 * t) - 2 * np.cos(3 * t) - np.cos(4 * t)) / 15.5 - 0.10], 1)); kolo(L, -0.48, -0.42, 0.20, 0.13, -38); kolo(L, -0.72, -0.10, 0.07)
    elif co == "gwiazda":
        t = np.arange(10) * math.pi / 5 - math.pi / 2; q = np.where(np.arange(10) % 2, 0.48, 0.96); f(A, np.stack([q * np.cos(t), q * np.sin(t) + 0.04], 1)); A = P.obwodka(A, R * 0.13); kolo(L, -0.20, -0.34, 0.09, 0.20, 22); kolo(L, -0.34, -0.04, 0.06)
    elif co == "kokarda":
        for z in (-1, 1):
            f(A, [(0.02 * z, 0.05), (0.18 * z, 0.05), (0.72 * z, 0.96), (0.40 * z, 0.86), (0.24 * z, 1.06)])
            f(A, T.krzywa([(0, 0, 1), (0.40 * z, -0.44, 1), (0.98 * z, -0.58, 1), (1.16 * z, -0.04, 1), (0.98 * z, 0.46, 1), (0.40 * z, 0.30, 1), (0, 0, 1)], 0.03)[:, :2]); f(L, [(0.46 * z, -0.36), (0.88 * z, -0.46), (0.90 * z, -0.36), (0.50 * z, -0.26)]); f(B, [(0.10 * z, 0.0), (0.62 * z, -0.10), (0.64 * z, -0.02), (0.10 * z, 0.08)]); f(B, [(0.10 * z, 0.06), (0.54 * z, 0.16), (0.52 * z, 0.24)])
        A = P.obwodka(A, R * 0.05)
    elif co == "lapka":
        kolo(A, 0, 0.36, 0.56, 0.46)
        for x, y, kat in ((-0.74, -0.10, -28), (-0.29, -0.56, -10), (0.29, -0.56, 10), (0.74, -0.10, 28)): kolo(A, x, y, 0.21, 0.28, kat)
        kolo(L, -0.18, 0.20, 0.14, 0.08, -20)
    else:
        for i in range(5): t = 2 * math.pi * i / 5 - math.pi / 2; kolo(A, 0.56 * math.cos(t), 0.56 * math.sin(t), 0.40)
        kolo(L, 0, 0, 0.26)
    y = np.arange(b, dtype=np.float32)[:, None] / R - c / R; lico = np.where((y > 0.22 + 0.10 * P.szum(b, b, R * 0.7, 3))[..., None], np.float32(cien), np.float32(barwa)); w = _obrys(A, R) + [(A, lico)]
    if co == "kokarda": g = np.zeros_like(A); kolo(g, 0, 0, 0.21, 0.24); w += [(cv2.min(B, A), SLIWKA), (P.obwodka(g, R * 0.05), SLIWKA), (g, barwa)]
    return P.zloz(w + [(cv2.min(L, A), (255, 236, 150) if co == "kwiatek" else BIEL)], S)


@pam
def _chmury(z, h, barwa):  # pas pierzastych chmur szerszy od kadru; h: wysokość kłębów
    S = 2; w = W + 320; g = 330; A = np.zeros((560 * S, w * S), np.uint8); r = np.random.default_rng(z); kol = []; x = -60.0
    while x < w + 60:
        q = h * r.uniform(0.62, 1.0); y = g - q * r.uniform(0.05, 0.42); kol.append((x, y, q)); x += q * r.uniform(0.95, 1.25)
    cv2.rectangle(A, (0, g * S), (w * S, 560 * S), 255, -1)
    for x, y, q in kol: cv2.circle(A, (int(x * S), int(y * S)), int(q * S), 255, -1, cv2.LINE_AA)
    c = np.zeros_like(A)
    for x, y, q in kol: cv2.ellipse(c, (int(x * S), int((y + q * 0.10) * S)), (int(q * 0.80 * S), int(q * 0.80 * S)), 0, 200, 262, 255, int(5 * S), cv2.LINE_AA)  # łuk światła na kłębie
    y = np.arange(560 * S, dtype=np.float32)[:, None] / S; t = np.clip((y - g + h * 0.25 + 14 * P.szum(560 * S, w * S, 90 * S, z)) / (h * 1.5), 0, 1)[..., None]; lico = np.float32(barwa) * (1 - t) + np.float32((255, 206, 228)) * t
    return P.zloz([(P.obwodka(A, 5 * S), (190, 160, 226)), (A, lico), (c, BIEL)], S)


@pam
def _koronka(barwa):  # koronkowy brzeg kadru ze wstążką
    S = 2; h = 130; A = np.zeros((h * S, W * S), np.uint8); cv2.rectangle(A, (0, 0), (W * S, 66 * S), 255, -1); n = 18; sz = W / n
    for i in range(n + 1): cv2.circle(A, (int(i * sz * S), 68 * S), int(sz * 0.52 * S), 255, -1, cv2.LINE_AA)
    for i in range(n + 1): cv2.circle(A, (int(i * sz * S), 74 * S), int(sz * 0.20 * S), 0, -1, cv2.LINE_AA); cv2.circle(A, (int((i + 0.5) * sz * S), 58 * S), int(sz * 0.10 * S), 0, -1, cv2.LINE_AA)
    w = np.zeros_like(A); cv2.rectangle(w, (0, 16 * S), (W * S, 42 * S), 255, -1); d = np.zeros_like(A)
    for i in range(0, W, 30): cv2.rectangle(d, (i * S, 28 * S), ((i + 16) * S, 31 * S), 255, -1)
    return P.zloz([(P.obwodka(A, 3 * S), (208, 166, 224)), (A, BIEL), (w, barwa), (d, BIEL)], S)


FARBY = {"serce": ((255, 122, 172), (244, 84, 146)), "gwiazda": ((255, 226, 104), (255, 192, 70)), "kokarda": ((255, 138, 176), (236, 86, 142)), "lapka": ((190, 160, 255), (158, 122, 244)), "kwiatek": ((255, 255, 255), (232, 226, 255))}


@pam
def _wstazka(szer, h, barwa, cien):
    S = 2; zak = h * 0.72; w = int(szer + 2 * zak + 40); A, B = np.zeros((int(h * 1.7) * S, w * S), np.uint8), np.zeros((int(h * 1.7) * S, w * S), np.uint8); y0, x0 = h * 0.22, 20 + zak
    q = lambda p: [np.round(np.float64(p) * S * 16).astype(np.int32)]; o = h * 0.24
    for x, s in ((x0, -1), (x0 + szer, 1)):  # końce wstążki z wcięciem, schowane pod spód
        cv2.fillPoly(B, q([(x - s * h * 0.30, y0 + o), (x + s * zak, y0 + o), (x + s * (zak - h * 0.34), y0 + o + h * 0.5), (x + s * zak, y0 + o + h), (x - s * h * 0.30, y0 + o + h)]), 255, cv2.LINE_AA, 4)
    n = 24; g = [(x0 + szer * i / n, y0 - h * 0.045 * math.sin(math.pi * i / n)) for i in range(n + 1)]; cv2.fillPoly(A, q(g + [(x, y + h) for x, y in g[::-1]]), 255, cv2.LINE_AA, 4)
    sc = np.zeros_like(A)
    for i in range(int(szer / 26)):  # przeszycie
        for d in (0.12, 0.88): x = x0 + 14 + 26 * i; y = y0 + h * d - h * 0.045 * math.sin(math.pi * (x - x0) / szer); cv2.line(sc, (int(x * S), int(y * S)), (int((x + 13) * S), int(y * S)), 255, int(3 * S), cv2.LINE_AA)
    U = cv2.max(A, B); return P.zloz([(P.obwodka(U, h * S * 0.115), BIEL), (P.obwodka(U, h * S * 0.045), SLIWKA), (B, cien), (cv2.subtract(P.obwodka(A, h * S * 0.045), A), SLIWKA), (A, barwa), (cv2.min(sc, A), (255, 226, 240))], S)


@pam
def _slodki(tekst, wys, barwa=BIEL, font="wisnia", ob=0.11, kreska=SLIWKA):  # pękate litery z obwódką → duszek, szerokość samych liter
    S = 2; em = round(wys * S / P._duza(font)); lit, sz = P.uloz(tekst, font, em, 0.06); p = int(wys * S * 0.4); A = np.zeros((int(wys * S * 1.5) + 2 * p, int(sz) + 2 * p), np.uint8); r = los(len(tekst), 5)
    for z, x in lit:
        m, a, b, _ = P.glif(font, z, em)
        if m is not None: P._dodaj(A, P.przeksztalc(m, 1, 1, 4 * r.normal()), p + x + a, p + wys * S * 1.1 + b)
    m = int(wys * S * ob * 1.6); A, _, _ = P.przytnij(A, m); return P.zloz([(P.obwodka(A, wys * S * ob), kreska), (A, barwa)], S), (A.shape[1] - 2 * m) / S


@pam
def _pieczatka(tekst, r, barwa):  # kwiatek, jaki nauczyciel stawia za dobrą pracę, z krótkim napisem
    S = 3; b = int(2.6 * r * S); c = b // 2; A = np.zeros((b, b), np.uint8); R = r * S
    for i in range(10): t = 2 * math.pi * i / 10; cv2.circle(A, (int(c + 0.80 * R * math.cos(t)), int(c + 0.80 * R * math.sin(t))), int(0.30 * R), 255, -1, cv2.LINE_AA)
    cv2.circle(A, (c, c), int(0.88 * R), 255, -1, cv2.LINE_AA); k = np.zeros_like(A); cv2.circle(k, (c, c), int(0.76 * R), 255, int(0.05 * R), cv2.LINE_AA); n = len(tekst); em, krok = (R * 1.02, 0.86) if n == 2 else (R * 0.57, 0.97); t = np.zeros_like(A)  # trzy znaki: ciaśniejsze litery, ale bez nachodzenia
    for i, z in enumerate(tekst):
        g, _, _, _ = P.glif("pop", z, int(em)); P._dodaj(t, g, c + (i - (n - 1) / 2) * em * krok - g.shape[1] / 2, c - g.shape[0] / 2)
    return P.zloz([(P.obwodka(A, R * 0.10), BIEL), (A, barwa), (k, BIEL), (P.obwodka(t, R * 0.09), barwa), (P.obwodka(t, R * 0.02) if n == 2 else t, BIEL)], S)


def _lista(k, od, y, kat, rola, slowa, wys, wstazka, stempel, szer=800, lewo=None):  # rola nad wstążką, słowa wskakują po kolei, na końcu pieczątka
    e = k.f - od; bit = 0.03 * math.exp(-0.5 * (k.f % 12)); wklej(k.ob, _wstazka(szer, 134, *wstazka), 500, y + 8, sprez(e, 0.5, 0.6, 1.2) + bit, kat=kat); a = math.radians(kat); q = lambda x, dy: (500 + (x - 500) * math.cos(a) + dy * math.sin(a), y + dy * math.cos(a) - (x - 500) * math.sin(a))
    r = [(_slodki(t, h, b, f), g) for t, h, b, f, g in rola]; sz = sum(d[1] for d, _ in r) + 26 * (len(r) - 1); x = 500 - sz / 2 if lewo is None else lewo
    for i, ((d, s), g) in enumerate(r):
        if e >= g: wklej(k.ob, d, *q(x + s / 2, -112), hop(e - g, 0.6), kat=kat)
        x += s + 26
    d = [_slodki(t, wys, b) for _, t, b in slowa]; odst = wys * 0.50; sz = sum(s for _, s in d) + odst * (len(d) - 1); x = 500 - sz / 2
    for (g, _, _), (o, s) in zip(slowa, d):
        if e >= g: wklej(k.ob, o, *q(x + s / 2, 0), wali(e - g, 0.42 if g == slowa[0][0] else 0.16) + bit, kat=kat)
        x += s + odst
    g, t, b, sx, sy = stempel
    if e >= g: wklej(k.ob, _pieczatka(t, 68, b), sx, sy, wali(e - g, 0.45), kat=12)


SZ, WS = 890, 172  # szalik: długość i wysokość z grotem


@pam
def _szalik():  # robiony na drutach szalik z grotem w prawo, na nim napis → duszek z zapasem na falowanie
    S = 2; Z = 60; w, h = (SZ + 2 * Z) * S, (WS + 2 * Z) * S; A = np.zeros((h, w), np.uint8); q = lambda p: [np.round((np.float64(p) + Z) * S * 16).astype(np.int32)]; g, d, t = 30, WS - 30, 118
    cv2.fillPoly(A, q([(t, g), (690, g), (680, 2), (SZ - 8, WS / 2), (680, WS - 2), (690, d), (t, d)]), 255, cv2.LINE_AA, 4); fr = np.zeros_like(A); r = np.random.default_rng(4)
    for i in range(9):  # frędzle
        y = g + 7 + (d - g - 14) * i / 8; c = T.krzywa([(t + 6, y, 1), (t - 34, y + r.normal() * 5, 1), (t - 74 - 18 * r.random(), y + (y - WS / 2) * 0.22 + r.normal() * 7, 1)], 2.0)[:, :2]; cv2.polylines(fr, q(c), False, 255, int(9 * S), cv2.LINE_AA, 4)
    A = P.postrzep(A, 2.4 * S, 40 * S, 0.9 * S, 5); y, x = np.mgrid[0:h, 0:w].astype(np.float32); X, Y = x / S - Z, y / S - Z
    ow, os_ = 23.0, 19.0; kol = np.floor(Y / ow); u = np.abs((Y / ow - kol) - 0.5) * 2; v = ((X - 9.5 * (1 - u)) / os_) % 1.0  # oczka: rzędy małych „V” leżących wzdłuż szalika
    ocz = np.clip(1.25 - np.abs(v - 0.5) * 2.5, 0, 1) * np.clip((1 - np.abs(u * 2 - 1.05)) * 2.2, 0, 1); ocz = cv2.GaussianBlur(ocz, (0, 0), 1.0 * S)
    zl = ((X > t + 14) & (X < t + 40) | (X > t + 58) & (X < t + 84) | (X > 648) & (X < 674))[..., None]; jas, cie = np.where(zl, np.float32((255, 208, 92)), np.float32((240, 54, 70))), np.where(zl, np.float32((206, 132, 34)), np.float32((158, 14, 46)))
    lico = cie + (jas - cie) * ocz[..., None]; lico = lico * (1 - 0.22 * np.clip((Y - WS * 0.62) / 40, 0, 1))[..., None]
    U = cv2.max(A, fr); o = P.obwodka(U, 7.5 * S, 3, 0.18); return P.zloz([(P.wyciagnij(o, 3 * S, 9 * S), TUSZ), (o, TUSZ), (fr, np.where((np.floor(Y / 14) % 2 > 0)[..., None], np.float32((240, 54, 70)), np.float32((255, 200, 84)))), (A, lico)], S)


@pam
def _szalik_napis():
    d = _szalik().copy(); o, l, dx, dy, sz = P.slowo("TO BE CONTINUED", "anton", 74, "bialy", 3, 0.10, 0.05); s = 500 / sz; x, y = 60 + 392, 60 + WS / 2 + 1; rgb = d[..., :3].copy()
    for q in (o, l):
        T_ = np.zeros_like(d); a = cv2.resize(q, None, fx=s, fy=s, interpolation=cv2.INTER_AREA if s < 1 else cv2.INTER_LINEAR); X, Y = int(x - sz * s / 2 + dx * s), int(y + 37 * s + dy * s); T_[Y:Y + a.shape[0], X:X + a.shape[1]] = a
        i = 255 - T_[..., 3:].astype(np.uint16); d = ((d * i + 127) // 255).astype(np.uint8) + T_
    return d


@pam
def _tsuzuku(z):  # jeden znak pędzlem: biel z granatową obwódką
    m = P.znak_pedzlem(z, 158, 0.42, 7 + ord(z) % 5, "boku", 0.030); m = P.zapas(m, 16); return P.zloz([(P.obwodka(m, 11, 5, 0.12), TUSZ), (m, BIEL)])


# ------------------------------------------------------------------ napisy do kwestii
@pam
def _wiersz(font, szer, wys, przerwa, slowa, swiatla):  # → wysokość liter i miejsca słów
    w1 = [P.szer_slowa(t, font, 100, s) for t, s in zip(slowa, swiatla)]; s1 = sum(w1) + przerwa * 100 * (len(slowa) - 1); w = min(wys or 230, 100 * szer / s1); k = w / 100; x, m = -s1 * k / 2, []
    for q in w1:
        m.append((x, q * k)); x += q * k + przerwa * w
    return round(w), m


@pam
def japonski(tekst, font, em, uklad, ile, cyfry=1.0):  # pierwsze „ile” znaków japońskiego napisu → duszek całej wielkości (miejsce nie skacze, gdy znaków przybywa); cyfry: ile miejsca zajmuje cyfra (część znaku)
    S = 2; e = em * S; calosc = tekst; tekst = tekst[:ile]
    if uklad == "pion":
        A = P.litery_pion(calosc, font, e); m = np.zeros_like(A); q = P.litery_pion(tekst, font, e); m[:q.shape[0]] = q[:m.shape[0]]
    else:
        kr = lambda z: 0.52 if z in "、。" else cyfry if z.isdigit() else 1.0
        A = np.zeros((int(e * 1.5), int(e * (sum(map(kr, calosc)) + 0.6))), np.uint8); m = A; x = e * 0.3
        for z in tekst:
            g, a, b, _ = P.glif(font, z, e)
            if g is not None: P._dodaj(m, g, x + a, e * 1.12 + b)
            x += e * kr(z)
    m = P.postrzep(m, e * 0.010, e * 0.5, e * 0.007, 5); o = P.obwodka(m, e * 0.125, 3, 0.12)
    return P.zloz([(P.wyciagnij(o, 0, e * 0.05), TUSZ), (m, BIEL)], S)


def rysuj_napis(k, n):
    f = k.f; wys, bloki = [], []; swiatlo = lambda q: q[3] if len(q) > 3 else n.get("swiatlo", 0.035)  # słowo: (klatka, tekst[, styl[, odstęp liter]])
    for w, wy in n["wiersze"]:
        h, m = _wiersz(n["font"], n["szer"], wy, n["przerwa"], tuple(q[1] for q in w), tuple(map(swiatlo, w))); wys.append(h); bloki.append(m)
    odst = n["odst"] * min(wys); y = n["y"] - (sum(wys) + odst * (len(wys) - 1)) / 2; gora = y; kr = k.wyj(n["do"]); lista = []; za = k.za() if n["za"] else None
    gl = glosno(n["id"], f) if n["drzy"] else 0
    for (w, _), h, m in zip(n["wiersze"], wys, bloki):
        for nr, (q, (x, sz)) in enumerate(zip(w, m)):
            e = f - q[0]
            if e >= 0:
                ob, li, dx, dy, _ = P.slowo(q[1], n["font"], h, (q[2] if len(q) > 2 else None) or n["styl"], (f // 3) % 3 + 11 * nr, n["pochyl"], swiatlo(q)); X, Y = n["x"] + x + sz / 2, y + h / 2
                if n["drzy"]:
                    r = los(f, nr, 31).normal(size=2) * n["drzy"] * (0.2 + gl); X += r[0]; Y += r[1]
                si = max(0.05, min(n["sila"], 2 * n["przerwa"] * h / sz if nr else 9, 2 * min(X - 16, 1064 - X) / sz - 1))  # wejście nie przykrywa poprzedniego słowa i nie wychodzi za kadr
                lista.append((ob, li, X, Y, (wali(e, si) if f else 1.0) * (1 + 0.05 * gl), ((sz / 2 - dx) / ob.shape[1], (-h / 2 - dy) / ob.shape[0])))
        y += h + odst
    for nr in (0, 1):
        for q in lista:
            wklej(k.ob, q[nr], q[2], q[3], q[4], None, n["kat"], kr, za, q[5])
    if n["jp"] and f >= n["jp"][1]:
        t, a, b, em, fo = n["jp"][:5]; ile = min(len(t), 1 + int((f - a) * len(t) / max(1, b - a))); x, y, uk = n["jp"][5:] or (n["x"], gora - 0.17 * wys[0] - 0.62 * em, "poziom")
        wklej(k.ob, japonski(t, fo, em, uk, ile), x, y, kryje=kr, trzymaj=(0.5, 0) if uk == "pion" else (0.5, 0.5))
