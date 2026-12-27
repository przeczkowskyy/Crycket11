# -*- coding: utf-8 -*-
"""Nakłada na klatki przygaszenie świata z gry, uderzenia kadru, napisy i tabliczki, a potem składa film z dźwiękiem.
PYTHONUTF8=1 python -B swiat/film_promo/zloz.py <szkic|pelny> <pion|poziom|oba> [--klatki od-do]     --klatki: tylko obrazki (robocze/film_promo/gotowe2), bez mp4
szkic → robocze/film_promo/zapowiedz2_animatik_<wersja>.mp4 (dźwięk MP3);  pelny → zapowiedz2_<wersja>.mp4 (AAC, do wrzucenia), zapowiedz2_<wersja>_podglad.mp4 (ten sam obraz, MP3: gra w podglądzie VS Code) i okładki okladka2.jpg (pion), okladka2_poziom.jpg"""
import math, os, pickle, random, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import blyski, kamera, litery, plan, szybki  # noqa: E402
DOM = os.path.join(KOR, "robocze", "film_promo")
slowo, tabliczka, RZ = litery.slowo, litery.tabliczka, litery.RZ

# ------------------------------------------------------------------ CO I KIEDY
# Miejsca i wielkości: (pion, poziom), ułamki kadru; y, x: środek; wys: wysokość litery; szer: najwyżej tyle szerokości kadru.
# W pionie napisy trzymają się od 0,08 do 0,79 wysokości, a niżej niż 0,45 zostawiają prawy brzeg wolny: tam są przyciski i podpis telefonu.
NAPISY = []


def n(sc, od, do, tekst, barwy, y, wys, wejscie="wali", x=(0.5, 0.5), szer=(0.92, 0.60), kat=0, iskry=0, bije=0, znika=3, **k):
    NAPISY.append(dict(typ="slowo", sc=sc, od=od, do=do, tekst=tekst, barwy=barwy, y=y, wys=wys, wejscie=wejscie, x=x, szer=szer, kat=kat, iskry=iskry, bije=bije, znika=znika, **k))


def t(sc, od, do, rz, tekst, y, szer, wejscie="wali", x=(0.5, 0.5), iskry=16, bije=0, znika=3, kat=0, **k):  # tabliczka rzadkości
    NAPISY.append(dict(typ="tabliczka", sc=sc, od=od, do=do, tekst=tekst, rz=rz, y=y, szer=szer, wejscie=wejscie, x=x, iskry=iskry, bije=bije, znika=znika, kat=kat, **k))


GORA, NAZWA = (0.125, 0.13), dict(y=(0.135, 0.115), szer=(0.90, 0.44))
# hak
n("hak", 2, 28, "NORMAL", "bialy", (0.095, 0.13), (0.042, 0.085), "spada", x=(0.5, 0.24)); n("hak", 6, 28, "SOCCER?", "bialy", (0.151, 0.25), (0.042, 0.085), "skok", x=(0.5, 0.24))
n("hak", 30, 48, "NOPE!", "luck", (0.150, 0.20), (0.080, 0.150), x=(0.5, 0.24), szer=(0.86, 0.42), kat=-4, iskry=18)
# bieg
n("bieg", 0, 23, "CHARGE", "bialy", (0.115, 0.17), (0.044, 0.080), "spada", x=(0.5, 0.23), szer=(0.9, 0.40)); n("bieg", 3, 23, "YOUR LUCK!", "bialy", (0.172, 0.28), (0.044, 0.080), "skok", x=(0.5, 0.23), szer=(0.9, 0.40))
for _i, _w in enumerate((0.038, 0.050, 0.066)):
    n("bieg", 12 * _i, 12 * _i + 12, "LUCK X%d" % (_i + 1), "luck", ((0.245, 0.245, 0.150)[_i], (0.45, 0.47, 0.20)[_i]), (_w, _w * 1.8), x=(0.5, 0.23 if _i < 2 else 0.27), szer=(0.9, 0.44), iskry=6 + 6 * _i)
n("bieg", 36, 48, "MAX LUCK!", "zloty", (0.150, 0.885), (0.074, 0.13), x=(0.5, 0.725), szer=(0.82, 0.46), kat=-3, iskry=24)  # w poziomie na pustej trawie: u góry wchodził kotkowi na twarz
# notatniki
n("nb_neon", 0, 84, "OPEN", "zloty", (0.110, 0.79), (0.044, 0.072), x=(0.5, 0.835), szer=(0.9, 0.30), iskry=8, bije=12); n("nb_neon", 3, 84, "NOTEBOOKS!", "zloty", (0.170, 0.895), (0.050, 0.085), x=(0.5, 0.835), szer=(0.92, 0.30), iskry=8, bije=12)  # w poziomie w rogu: hologram, księgi i smok zajmują środek i górę
for _i, (_f, _r) in enumerate(((48, "divine"), (54, "primal"), (60, "astral"), (66, "ascended"), (72, "eternal"), (84, "godly"), (96, "omega"))):
    _kon = (54, 60, 66, 72, 84, 96, 122)[_i]
    t("nb_smoki", _f, _kon, _r, _r.upper(), (0.150 + 0.004 * _i, 0.905 - 0.004 * _i), (0.60 + 0.055 * _i, 0.29 + 0.032 * _i), iskry=10 + 5 * _i, wypada=_i < 6, promienie=0.5 if _i > 4 else 0)
t("nb_smoki", 156, 192, "omega", "TWIN DRAGONS", (0.690, 0.815), (0.86, 0.46), iskry=30, sunie=(None, [(0, 0.815), (14, 0.815), (16, 0.115), (36, 0.115)])); n("nb_smoki", 168, 192, "UNLOCKED!", "zielen", (0.775, 0.935), (0.040, 0.075), iskry=14, sunie=(None, [(0, 0.935), (2, 0.935), (4, 0.245), (24, 0.245)]))  # w poziomie: pod godłem, a gdy kamera odjeżdża i godło schodzi na dół, przeskakują na puste niebo
# strzały
n("smoki", 1, 35, "UNLOCK", "blekit", (0.115, 0.80), (0.048, 0.085), iskry=8, x=(0.5, 0.5)); n("smoki", 4, 35, "ANIME SHOTS!", "ogien", (0.178, 0.91), (0.056, 0.095), szer=(0.86, 0.60), iskry=12, x=(0.5, 0.5))
n("smoki", 48, 72, "GOAL!", "zielen", (0.170, 0.17), (0.090, 0.16), x=(0.5, 0.235), kat=-4, iskry=34, bije=12)
t("lew", 0, 24, "primal", "SUPERNOVA LION", y=(0.135, 0.89), szer=(0.90, 0.40), x=(0.5, 0.23))
t("duchy", 0, 36, "godly", "PHANTOM PARADE", **NAZWA)
t("sen", 0, 36, "secret", "INFINITE DREAM", **NAZWA)
t("nb_final", 0, 24, "secret", "SECRET", (0.245, 0.165), (0.80, 0.46), "cicho", iskry=0); n("nb_final", 11, 24, "0.01%", "tajny", (0.355, 0.375), (0.052, 0.095), "cicho"); n("nb_final", 11, 24, "CHANCE", "tajny", (0.425, 0.49), (0.040, 0.072), "cicho")
t("kartka", 3, 42, "secret", "FINAL CHAPTER", y=(0.135, 0.10), szer=(0.90, 0.40), x=(0.5, 0.77))
n("kartka", 48, 72, "GOAL!", "ogien", (0.170, 0.17), (0.090, 0.17), kat=4, iskry=40, bije=12)
# TAP
n("tap", 0, 38, "TAP", "zloty", (0.125, 0.115), (0.060, 0.110), x=(0.30, 0.232), kat=5, iskry=10, bije=6); n("tap", 12, 38, "TAP", "zloty", (0.118, 0.105), (0.060, 0.110), x=(0.70, 0.448), kat=-5, iskry=12, bije=6)
n("tap", 24, 38, "TAP!!!", "zloty", (0.212, 0.115), (0.076, 0.125), x=(0.5, 0.717), szer=(0.92, 0.32), kat=3, iskry=22, bije=6)
n("tap", 38, 48, "POWER", "ogien", (0.125, 0.115), (0.066, 0.125), x=(0.5, 0.38), kat=-3, iskry=16); n("tap", 40, 48, "UP!", "ogien", (0.212, 0.115), (0.076, 0.125), x=(0.5, 0.66), kat=3, iskry=16)
n("tap", 48, 60, "GOAL!", "zielen", (0.170, 0.17), (0.090, 0.16), x=(0.5, 0.765), kat=-4, iskry=34)
NAPISY.append(dict(typ="pasek", sc="tap", od=0, do=48))
# zwierzaki
t("motyl", 36, 72, "secret", "PRISM BUTTERFLY", (0.125, 0.13), (0.92, 0.44), x=(0.5, 0.75), iskry=34, promienie=0.6); n("motyl", 48, 72, "0.0005%", "teczowy", (0.205, 0.275), (0.050, 0.105), x=(0.5, 0.79), szer=(0.92, 0.38), iskry=16); n("motyl", 50, 72, "CHANCE", "teczowy", (0.265, 0.395), (0.034, 0.070), x=(0.5, 0.79), szer=(0.92, 0.38), iskry=6)
for _f, _kon, _s, _b, _w, _h in ((0, 12, "BIG!", "bialy", 0.046, 0.085), (12, 24, "HUGE!", "zielen", 0.056, 0.10), (24, 30, "COLOSSAL!", "blekit", 0.062, 0.115), (30, 36, "TITANIC!", "fiolet", 0.068, 0.125), (36, 47, "GALACTIC!", "luck", 0.074, 0.13), (48, 72, "INFINITE!", "zloty", 0.090, 0.16)):
    n("rosnie", _f, _kon, _s, _b, (0.125 if _f < 48 else 0.135, 0.34), (_w, _h), x=(0.5, 0.735), szer=(0.88, 0.48), iskry=8 + _f // 2 + (20 if _f == 48 else 0), kat=0 if _f < 24 else (-3, 3, -3, 0)[(_f - 24) // 6 if _f < 48 else 3], znika=1 if _f < 48 else 3)
# krainy: licznik rośnie z każdym cięciem
for _i, ((_k, _s, _n), _od) in enumerate(zip(plan.KRAINY, plan._od)):
    n("kraina_trawa", _od, _od + _n, str(_i + 1), "zloty", (0.135, 0.17), (0.092, 0.17), "skok", x=(0.5, 0.20), iskry=4 if _n > 6 else 0, znika=0)
n("kraina_trawa", 0, 12, "WORLD", "bialy", (0.235, 0.36), (0.046, 0.085), x=(0.5, 0.20)); n("kraina_trawa", 12, 84, "WORLDS!", "bialy", (0.235, 0.36), (0.046, 0.085), "stoi", x=(0.5, 0.20))
# zagroda
n("zagroda", 0, 48, "PETS EARN", "zloty", (0.110, 0.105), (0.048, 0.090), x=(0.5, 0.36), szer=(0.92, 0.48), iskry=10); n("zagroda", 3, 48, "COINS!", "zloty", (0.178, 0.105), (0.060, 0.090), x=(0.5, 0.71), szer=(0.92, 0.4), iskry=22, bije=12)

# finał: tytuł rysuje tytul(), tu tylko podpis
for _i, _t in enumerate(plan.PODPIS):
    n("final", plan.PODPIS_WPADA + 3 * _i, 120, _t, ("bialy", "luck")[_i % 2], (plan.POLE_PODPISU["pion"][_i], plan.POLE_PODPISU["poziom"][0]), (0.036, 0.062), x=(0.5, plan.POLE_PODPISU["poziom"][1 + _i]), szer=(0.86, 0.44), iskry=14, bije=12, znika=0)

# ------------------------------------------------------------------ kadr „uderza”: chwilowe przybliżenie obrazu na cięciach i mocnych chwilach (scena, klatka, siła)
UDERZA = [(k, 0, 0.045) for k in plan.KOLEJ if k not in ("hak", "nb_final", "final") and not k.startswith("kraina_")] + [(k, 0, 0.03) for k in plan.KOLEJ if k.startswith("kraina_")] + [
    ("hak", 30, 0.05), ("bieg", 24, 0.04), ("bieg", 36, 0.05), *[("nb_smoki", f, 0.02 + 0.008 * i) for i, f in enumerate((48, 54, 60, 66, 72, 84, 96))], ("nb_smoki", 132, 0.05), ("nb_smoki", 144, 0.11), ("nb_smoki", 156, 0.04),
    ("smoki", 12, 0.04), ("smoki", 36, 0.05), ("smoki", 48, 0.09), ("lew", 10, 0.05), ("duchy", 12, 0.05), ("sen", 14, 0.04), ("kartka", 41, 0.05), ("kartka", 48, 0.10),
    ("tap", 12, 0.03), ("tap", 24, 0.04), ("tap", 38, 0.05), ("tap", 48, 0.10), ("motyl", 12, 0.04), ("motyl", 36, 0.07), ("rosnie", 12, 0.05), ("rosnie", 24, 0.06), ("rosnie", 30, 0.06), ("rosnie", 36, 0.07), ("rosnie", 48, 0.13), ("final", 12, 0.05), ("final", 72, 0.05)]
UDERZA = {plan.START[s] + f: x for s, f, x in UDERZA}
STUKI = (0, 6, 12, 18, 21, 24, 27, 30, 33, 36)  # klatki stuknięć w scenie TAP (te same ma dzwiek.py)


# ------------------------------------------------------------------ rysowanie
def wklej(kl, im, x, y, sx=1.0, sy=1.0, kat=0.0, kryje=1.0):  # środek w (x, y)
    if sx != 1 or sy != 1:
        im = im.resize((max(1, round(im.width * sx)), max(1, round(im.height * sy))), Image.BILINEAR)
    if kat:
        im = im.rotate(kat, Image.BICUBIC, expand=True)
    if kryje < 1:
        im = im.copy(); im.putalpha(im.getchannel("A").point(lambda a: int(a * kryje)))
    x, y = round(x - im.width / 2), round(y - im.height / 2)
    ob = (max(0, x), max(0, y), min(kl.width, x + im.width), min(kl.height, y + im.height))
    if ob[0] < ob[2] and ob[1] < ob[3]:
        q = im.crop((ob[0] - x, ob[1] - y, ob[2] - x, ob[3] - y)); kl.paste(q, ob[:2], q)


def iskry(kl, x, y, sz, wy, ile, barwy, e, ziarno):  # klocki wylatujące spod napisu przy uderzeniu
    if not 0 <= e < 16 or not ile:
        return
    r, d, H = random.Random(ziarno), ImageDraw.Draw(kl), kl.height
    for i in range(ile):
        a = r.random() * math.tau
        p = (x + math.cos(a) * sz * 0.48, y + math.sin(a) * wy * 0.45)
        v = H * (0.010 + 0.014 * r.random()); g = 0.0011 * H
        tt = e * (1 - 0.018 * e)
        px, py = p[0] + math.cos(a) * v * tt * 1.15, p[1] + (math.sin(a) * v - 0.004 * H) * tt + g * e * e / 2
        b = H * (0.0045 + 0.0060 * r.random()) * min(1, (16 - e) / 7)
        k = barwy[i % len(barwy)]
        d.rectangle((px - b - 2, py - b - 2, px + b + 2, py + b + 3), fill=litery.ATR); d.rectangle((px - b, py - b, px + b, py + b), fill=k)
        d.rectangle((px - b, py - b, px + b, py - b * 0.55), fill=tuple(min(255, c + 60) for c in k))


def promienie(kl, x, y, r, barwy, kat, moc):  # obracające się promienie za napisem
    W, H = kl.width // 2, kl.height // 2
    m = Image.new("L", (W, H), 0); d = ImageDraw.Draw(m)
    for i in range(12):
        a = kat + i * math.tau / 12
        d.polygon([(x / 2, y / 2), *[(x / 2 + math.cos(a + q) * r / 2, y / 2 + math.sin(a + q) * r / 2) for q in (-0.13, 0.13)]], fill=int(255 * moc))
    g = np.hypot(np.arange(W)[None] - x / 2, np.arange(H)[:, None] - y / 2) / (r / 2)
    m = Image.fromarray((np.array(m) * np.clip(1.15 - g, 0, 1)).astype(np.uint8)).resize(kl.size, Image.BILINEAR)
    kl.paste(Image.new("RGB", kl.size, barwy[0]), (0, 0), m)


def ruch(wejscie, e, H):  # → skala x, y, przesunięcie w dół, krycie; e: klatki od wejścia
    if wejscie == "wali":
        z = math.exp(-0.34 * e) * math.cos(1.05 * e)
        return 1 + 0.75 * z, 1 + 0.75 * z, 0, 1
    if wejscie == "skok":
        z = math.exp(-0.45 * e) * math.cos(0.9 * e)
        return 1 + 0.35 * z, 1 + 0.35 * z, 0, 1
    if wejscie == "spada":
        if e < 4:
            return 0.92, 1.12, -0.10 * H * (1 - (e + 1) / 5) ** 2, 1
        z = math.exp(-0.32 * (e - 4)) * math.cos(0.9 * (e - 4))
        return 1 + 0.12 * z, 1 - 0.18 * z, 0, 1
    if wejscie == "cicho":  # wyłania się bez uderzenia
        return 0.94 + 0.06 * min(1, e / 8), 0.94 + 0.06 * min(1, e / 8), 0, min(1, (e + 1) / 5)
    return 1, 1, 0, 1


def gotowy(q, i, W, H):  # obraz napisu w docelowej wielkości
    if q["typ"] == "tabliczka":
        cel = q["szer"][i] * W
        im = tabliczka(q["rz"], q["tekst"], max(1, math.ceil(cel / 124)))
        k = cel / im.width
        return im, k
    szer = litery.pole(q["tekst"]).shape[1] * 2 + 4
    px = min(q["wys"][i] * H / 16, q["szer"][i] * W / szer)
    p = max(1, math.ceil(px - 0.15))
    return slowo(q["tekst"], q["barwy"], p), px / p


def pasek(kl, f, i):  # TAP: złoty pasek z łapką i liczby ATTACK, DEFENSE, jak w grze
    W, H = kl.size
    x0, x1, y = (0.29 * W, 0.71 * W, 0.885 * H) if i else (0.10 * W, 0.86 * W, 0.725 * H)
    we = min(1, (f + 1) / 4)
    ile = sum(1 for s in STUKI if f >= s) / len(STUKI)
    ost = max(s for s in STUKI if f >= s); od = f - ost
    sila = 0.12 + 0.88 * (ile - (1 / len(STUKI)) * math.exp(-0.9 * od))
    wys = (x1 - x0) * 40 / 700; h = round(wys)
    if h < 4:
        return
    y += (1 - we) * 0.12 * H
    ram = litery.wycinek("pasek"); kon = litery.wycinek("pasekk")
    k = h / 40
    rama = Image.new("RGBA", (round(x1 - x0), h))
    a = ram.resize((round(688 * k), h), Image.LANCZOS); b = kon.resize((max(1, round(16 * k)), h), Image.LANCZOS)
    rama.paste(a.crop((0, 0, rama.width - b.width, h)), (0, 0)); rama.paste(b, (rama.width - b.width, 0))
    d = ImageDraw.Draw(rama)
    z = max(1, round(7 * k)); L = round((rama.width - 2 * z) * min(1, sila))
    for j in range(3):  # złote klocki
        g0, g1 = z + (h - 2 * z) * j / 3, z + (h - 2 * z) * (j + 1) / 3
        d.rectangle((z, g0, z + L, g1), fill=((255, 236, 120), (255, 208, 48), (236, 160, 24))[j])
    bl = (rama.width - 2 * z) / 10
    for j in range(1, 10):
        if j * bl < L:
            d.line((z + j * bl, z, z + j * bl, h - z), fill=(196, 124, 20), width=max(1, round(2 * k)))
    skok = 1 + 0.10 * math.exp(-0.7 * od)
    wklej(kl, rama, (x0 + x1) / 2, y, skok, skok)
    lap = litery.wycinek("lapka_m"); s = h * 1.9 / lap.height * (1 + 0.45 * math.exp(-0.6 * od))
    wklej(kl, lap, (x0 + x1) / 2 + ((z + L) - rama.width / 2) * skok, y, s, s)
    atak = round(908 + (1060 - 908) * (ile if f < 38 else 1))
    for tekst, x, b, w in (("%d" % atak, x0 + 0.115 * W * (1 if not i else 0.6), "zloty" if atak > 1000 else "roz", skok), ("1000", x1 - 0.115 * W * (1 if not i else 0.6), "blekit", 1.0)):
        px = (0.034 if not i else 0.058) * H / 16
        im = slowo(tekst, b, max(1, math.ceil(px))); s = px / max(1, math.ceil(px)) * w
        wklej(kl, im, x, y - h * 1.75, s, s)
        im = slowo("ATTACK" if x < W / 2 else "DEFENSE", "bialy", max(1, math.ceil(px * 0.42)), False); s = px * 0.42 / max(1, math.ceil(px * 0.42))
        wklej(kl, im, x, y - h * 1.75 - px * 13.5, s, s)


def rzut(sc, f, wer, p, W, H):  # punkt sceny → piksel kadru i odległość
    a, b, fov, prz = kamera.kadr(sc, f, wer, ZAG)
    a, b = np.array(a), np.array(b)
    z = (b - a) / np.linalg.norm(b - a); x = np.cross(z, (0, 1, 0)); x /= np.linalg.norm(x); y = np.cross(x, z)
    q = np.array(p) - a
    g = q @ z
    if g < 1:
        return None
    s = H / 2 / math.tan(math.radians(fov) / 2) / g
    return W / 2 + (q @ x) * s, H / 2 - (q @ y) * s, g


ZAG = pickle.load(open(os.path.join(DOM, "sceny2", "zagroda.pkl"), "rb"))["kotwice"]


def zarobki(kl, f, wer, i):  # „(moneta) +1.2K/s” nad zwierzakami; kwoty policzył kod gry
    W, H = kl.size; sc = plan.SCENY["zagroda"]
    lista = []
    for k, v in ZAG.items():
        if k.startswith("zarobek") and f in v:
            olbrzym = v[f][1] > 12.4  # w grze olbrzym nie mieści się w kadrze i kwota wisi mu przed pyskiem; tu widać go całego, więc kwota schodzi na brzuch
            r = rzut(sc, f, wer, np.array(v[f]) - np.array([0, 4.2 if olbrzym else 0, 0]), W, H)
            if r:
                lista.append((r[2], r[0], r[1], k.split("=")[1], olbrzym))
    r = rzut(sc, f, wer, ZAG["kot"][f] + np.array([0, 5.0, 0]), W, H)  # głowy kotka nic nie zasłania
    zajete = [(r[0] - 0.12 * H, r[1] - 0.10 * H, r[0] + 0.12 * H, r[1] + 0.12 * H)] if i else [(r[0] - 0.055 * H, r[1] - 0.05 * H, r[0] + 0.055 * H, r[1] + 0.06 * H)]
    px = (0.0205, 0.030)[i] * H / 16
    for nr, (g, x, y, tk, olbrzym) in enumerate(sorted(lista)):  # zachodzące chowa dalszy, tak jak w grze
        if not -0.04 * W < x < 1.04 * W:
            continue
        p = max(1, math.ceil(px)); im = slowo(tk.upper(), "zielen", p, False); s0 = px / p; bok = round(im.height * s0 * 1.05); mo = litery.moneta(bok)
        sz, wy = im.width * s0 + bok * 1.1, im.height * s0
        if not i:
            x = min(max(x, sz / 2 + 0.02 * W), W * 0.98 - sz / 2)  # w pionie napisy z brzegu wsuwają się w kadr
        q = (x - sz / 2, y - wy, x + sz / 2, y)
        if q[0] < 0 or q[2] > W or q[1] < H * (0.225, 0.17)[i] or any(q[0] < b[2] and b[0] < q[2] and q[1] < b[3] and b[1] < q[3] for b in zajete):
            continue
        zajete.append((q[0], q[1] - 0.12 * H, q[2], q[3] + 0.06 * H) if olbrzym else q)  # na jednym olbrzymie jeden napis: kwota kogoś, kto stoi za nim, nie wchodzi mu na pysk
        e = f - 3 - 2 * nr
        if e >= 0:
            z = 1 + 0.6 * math.exp(-0.5 * e) * math.cos(0.9 * e) + 0.12 * math.exp(-0.5 * ((f + 3 * nr) % 12))
            wklej(kl, im, x + bok * 0.55 * z, y - wy / 2, s0 * z, s0 * z); wklej(kl, mo, x - (sz / 2 - bok / 2) * z, y - wy / 2, z, z)


def tytul(kl, f, i):  # logo z klocków: litery kolejnych wierszy spadają równo z uderzeniami muzyki, na końcu podskakują i przelatuje po nich błysk
    W, H = kl.size
    g, d, sz = plan.POLE_TYTULU["poziom" if i else "pion"]
    lit, LW, LH = litery.tytul(tuple(plan.TYTUL), bool(i))
    s = min(W * sz / LW, H * (d - g) / LH); x0, y0 = (W - LW * s) / 2, H * g
    sila = max(0, min(1, (f - plan.TYTUL_WPADA[-1]) / 8))
    if sila:
        promienie(kl, W / 2, y0 + LH * s / 2, (0.62 if not i else 0.5) * W, [(255, 250, 214)], f * 0.018, 0.30 * sila)
    for nr, kiedy in enumerate(plan.TYTUL_WPADA[:len(plan.TYTUL)]):
        r = [q for q in lit if q[3] == nr]
        y1, y2, x1, x2 = min(q[2] for q in r), max(q[2] + q[0].height for q in r), min(q[1] for q in r), max(q[1] + q[0].width for q in r)
        iskry(kl, x0 + (x1 + x2) / 2 * s, y0 + (y1 + y2) / 2 * s, (x2 - x1) * s, (y2 - y1) * s, 26, [(255, 255, 255), (255, 208, 66), (96, 224, 84), (70, 200, 255), (255, 128, 214)], f - kiedy, 900 + nr)
    for im, x, y, nr, j in lit:
        e = f - plan.TYTUL_WPADA[min(nr, len(plan.TYTUL_WPADA) - 1)] + 5 - 0.35 * j  # pierwsza litera siada dokładnie na uderzeniu
        if e < 0:
            continue
        dy, sx, sy = 0.0, 1.0, 1.0
        if e < 5:
            q = e / 5; dy, sx, sy = -(1 - q ** 1.7) * 0.24 * H, 0.80 + 0.16 * q, 1.15 + 0.10 * q
        else:
            z = math.exp(-0.30 * (e - 5)) * math.cos(0.87 * (e - 5)); sx, sy = 1 + 0.22 * z, 1 - 0.34 * z
        a = f - plan.SKOK - 0.22 * j - nr  # ostatnie mocne uderzenie: litery podskakują po kolei
        if 0 < a < 11:
            dy -= 4 * (a / 11) * (1 - a / 11) * 0.022 * H
        elif a >= 11:
            z = math.exp(-0.36 * (a - 11)) * math.cos(0.87 * (a - 11)); sx, sy = sx + 0.10 * z, sy - 0.15 * z
        w, h = max(1, round(im.width * s * sx)), max(1, round(im.height * s * sy))
        k = im.resize((w, h), Image.LANCZOS)
        b = (f - plan.SKOK - 14) / 16  # błysk
        if 0 < b < 1:
            A = np.asarray(k, np.float32).copy()
            u = (np.arange(w)[None] + (x * s) + 0.5 * (np.arange(h)[:, None] + y * s)) / (LW * s + 0.5 * LH * s)
            A[..., :3] += (255 - A[..., :3]) * (0.85 * np.exp(-((u - b * 1.3 + 0.15) / 0.045) ** 2))[..., None]
            k = Image.fromarray(np.clip(A, 0, 255).astype(np.uint8))
        X, Y = round(x0 + (x + im.width / 2) * s - w / 2), round(y0 + (y + im.height) * s + dy - h)  # stoi na dolnej krawędzi
        kl.paste(k, (X, Y), k)


def napisy(kl, fg, wer):
    W, H = kl.size
    i = 0 if wer == "pion" else 1
    if fg >= plan.START["final"]:
        tytul(kl, fg - plan.START["final"], i)
    f = fg - plan.START["zagroda"]
    if 0 <= f < plan.SCENY["zagroda"]["n"]:
        zarobki(kl, f, wer, i)
    for nr, q in enumerate(NAPISY):
        f = fg - plan.START[q["sc"]] - q["od"]; dl = q["do"] - q["od"]
        wypada = q.get("wypada")
        if not 0 <= f < dl + (5 if wypada else 0):
            continue
        if q["typ"] == "pasek":
            pasek(kl, f, i)
            continue
        im, s0 = gotowy(q, i, W, H)
        x, y = q["x"][i] * W, q["y"][i] * H
        if q.get("sunie") and q["sunie"][i]:  # napis przesuwa się w górę albo w dół: klucze (klatka napisu, środek)
            y = kamera.klucze([a for a, _ in q["sunie"][i]], [b for _, b in q["sunie"][i]], f) * H
        barwy = [(255, 255, 255), *RZ[q["rz"]]] if q["typ"] == "tabliczka" else [litery.P[q["barwy"]][k] for k in (0, 1, 2)]
        if q.get("promienie"):
            promienie(kl, x, y, (0.75 if not i else 0.62) * W * min(1, (f + 1) / 5), barwy[1:], fg * 0.022, q["promienie"] * (1 if f < dl - 4 else max(0, (dl - f) / 5)))
        sx, sy, dy, kr = ruch(q["wejscie"], f, H)
        if q["bije"] and f >= 6:
            z = 0.10 * math.exp(-0.42 * ((f + q["od"]) % q["bije"])); sx += z; sy += z
        kat = q["kat"]
        if f >= dl:  # następna tabliczka strąca tę w dół
            e = f - dl
            dy, sx, sy, kr, kat = 0.085 * H * ((e + 1) / 5) ** 0.7, 1 - 0.10 * (e + 1), 1 - 0.10 * (e + 1), 1 - (e + 1) / 6, (-1) ** nr * 3 * (e + 1)
        elif q["znika"] and dl - f <= q["znika"] and not wypada:  # znika w parę klatek
            k = dl - f; sx *= 1 + 0.10 * (q["znika"] - k + 1); sy *= k / (q["znika"] + 0.5)
        if f < 16:
            iskry(kl, x, y, im.width * s0, im.height * s0, q["iskry"], barwy, f, 1000 * nr + 7)
        lim = (1.98 if f or abs(x - W / 2) > 0.1 * W else 2.3) * min(x, W - x) / im.width / s0  # szeroki napis przy uderzeniu nie wychodzi poza kadr
        if sx > lim:
            sx, sy = lim, sy * lim / sx
        wklej(kl, im, x, y + dy, s0 * sx, s0 * sy, kat, kr)
    return kl


# ------------------------------------------------------------------ obraz: przygaszenie świata z gry i uderzenia kadru
BARWY = {}


def barwa(kl, sc, f):  # ColorCorrectionEffect z tej klatki gry; pole „barwa” w planie: ile z niego zostaje
    if sc not in BARWY:
        p = os.path.join(DOM, "sceny2", sc + ".pkl"); p = p if os.path.exists(p) else os.path.join(DOM, "sceny2", sc + "@pion.pkl")
        BARWY[sc] = pickle.load(open(p, "rb"))["barwa"] if os.path.exists(p) else {}
    s = BARWY[sc].get(f)
    if s is None:
        return kl
    return szybki.przygas(kl, s, kamera.pole(plan.SCENY[sc], "barwa", f, 1.0))


def lagodna_czerwien(kl, ile):  # nasycona czerwień, która miga po całym kadrze, męczy oczy najbardziej: jej udział w barwie schodzi do „ile” (pole „czerwien” w planie)
    a = np.asarray(kl, np.float32) / 255; l = np.where(a <= 0.03928, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    d = np.clip(l[..., 0] / ile - l.sum(-1), 0, None)[..., None] * np.array([0, 0.62, 0.38], np.float32)
    l = np.clip(l + d, 0, 1)
    return Image.fromarray((np.where(l <= 0.0031308, l * 12.92, 1.055 * l ** (1 / 2.4) - 0.055) * 255 + 0.5).astype(np.uint8))


def uderz(kl, fg):
    z = 0
    for e in range(7):
        s = UDERZA.get(fg - e)
        if s and (e == 0 or gdzie(fg - e)[0] == gdzie(fg)[0]):
            z += s * math.exp(-0.42 * e)
    if z < 0.004:
        return kl
    W, H = kl.size; w, h = W / (1 + z), H / (1 + z)
    return kl.resize((W, H), Image.BILINEAR, ((W - w) / 2, (H - h) / 2, (W + w) / 2, (H + h) / 2))


def gdzie(fg):  # klatka filmu → scena i jej klatka
    for k in plan.KOLEJ:
        if plan.START[k] <= fg < plan.START[k] + plan.SCENY[k]["n"]:
            return k, fg - plan.START[k]


def main():
    a = sys.argv[1:]
    tylko = None
    if "--klatki" in a:
        k = a.index("--klatki"); tylko = tuple(map(int, a[k + 1].split("-"))); del a[k:k + 2]
    pel = a[0] == "pelny"
    dzw = os.path.join(DOM, "dzwiek", "miks2.wav")
    for wer in (["pion", "poziom"] if a[1] == "oba" else [a[1]]):
        zr = [os.path.join(DOM, k, wer) for k in (("klatki2",) if pel else ("szybkie2", "szkic2"))]  # animatik: najpierw klatki bez Blendera (szybki.py --wszystko), a gdzie ich nie ma, szkic z Blendera
        W, H = plan.ROZMIAR[wer] if pel else [x // 2 for x in plan.ROZMIAR[wer]]
        wy = os.path.join(DOM, ("zapowiedz2_%s.mp4" if pel else "zapowiedz2_animatik_%s.mp4") % wer)
        kat = os.path.join(DOM, "gotowe2", wer); os.makedirs(kat, exist_ok=True)
        p = None
        if not tylko:
            p = subprocess.Popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H), "-r", "30", "-i", "-", "-i", dzw,
                                  "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p", "-c:v", "libx264", "-threads", "4", "-preset", "slow" if pel else "veryfast", "-crf", "17" if pel else "22", "-pix_fmt", "yuv420p",
                                  "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-color_range", "tv", *(["-c:a", "aac", "-b:a", "256k"] if pel else ["-c:a", "libmp3lame", "-b:a", "224k"]), "-ar", "48000",
                                  "-movflags", "+faststart", "-t", str(plan.RAZEM / 30), wy], stdin=subprocess.PIPE)
        zakres = range(*(tylko or (0, plan.RAZEM)))

        def zrodlo(sc, g):
            return next((x for x in (os.path.join(z, sc, "%04d.png" % y) for z in zr for y in range(g, g - 1 if pel else max(-1, g - 13), -1)) if os.path.exists(x)), None)  # szkic wolno rysować co kilka klatek

        def obraz(f, W, H):  # klatka z napisami, przed łagodzeniem błysków
            sc, g = gdzie(f); q = zrodlo(sc, g)
            im = Image.open(q).convert("RGB") if q else Image.new("RGB", (W, H))
            im = im if im.size == (W, H) else im.resize((W, H), Image.BOX if im.width > 1.5 * W else Image.BILINEAR)
            kl = barwa(im, sc, g)
            if plan.SCENY[sc].get("czerwien"):
                kl = lagodna_czerwien(kl, plan.SCENY[sc]["czerwien"])
            return napisy(uderz(kl, f), f, wer), not q
        # najpierw cały film w miniaturze: gdzie kadr migałby częściej niż 3 razy na sekundę i o ile to przygasić
        od, do = max(0, zakres.start - 60), min(plan.RAZEM, zakres.stop + 60)
        L, _ = blyski.miary(np.asarray(obraz(f, W * 270 // 1080, H * 270 // 1080)[0].resize((blyski.N, blyski.N), Image.BOX), np.float32) / 255 for f in range(od, do))
        mnoz = blyski.lagodz(L)
        ciem = [od + int(k) for k in np.flatnonzero(mnoz.min((1, 2)) < 0.995)]
        for sc in plan.KOLEJ:
            k = [f for f in ciem if gdzie(f)[0] == sc]
            if k:
                print(wer, "przygaszone przez błyski:", sc, "klatki %d–%d (%d), najmocniej do %.2f światła" % (k[0] - plan.START[sc], k[-1] - plan.START[sc], len(k), mnoz[k[0] - od:k[-1] - od + 1].min()), flush=True)
        brak = 0
        for f in zakres:
            kl, pusta = obraz(f, W, H); brak += pusta
            m = mnoz[f - od]
            if m.min() < 0.995:
                m = np.asarray(Image.fromarray(m.astype(np.float32)).resize((W, H), Image.BICUBIC)) ** (1 / 2.2)
                kl = Image.fromarray(np.clip(np.asarray(kl, np.float32) * m[..., None] + 0.5, 0, 255).astype(np.uint8))
            if p:
                p.stdin.write(kl.tobytes())
            kl.save(os.path.join(kat, "%04d.jpg" % f), quality=88)
        if p:
            p.stdin.close(); p.wait()
            print(wy, "kod", p.returncode, "brakujących klatek", brak)
            if pel:  # ten sam obraz z dźwiękiem MP3: podgląd VS Code nie odtwarza AAC
                pod = wy.replace(".mp4", "_podglad.mp4")
                r = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wy, "-i", dzw, "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-c:a", "libmp3lame", "-b:a", "224k", "-movflags", "+faststart", "-t", str(plan.RAZEM / 30), pod], stdin=subprocess.DEVNULL)
                print(pod, "kod", r.returncode)
        if pel and not tylko:  # okładka prosto z obrazu, bez drugiego ściskania jpg
            obraz(plan.START[plan.OKLADKA[0]] + plan.OKLADKA[1], W, H)[0].save(os.path.join(DOM, {"pion": "okladka2.jpg", "poziom": "okladka2_poziom.jpg"}[wer]), quality=95, subsampling=0)


if __name__ == "__main__":
    main()
