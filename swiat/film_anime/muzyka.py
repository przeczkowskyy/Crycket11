# -*- coding: utf-8 -*-
"""Muzyka filmu anime: własna kompozycja na temat pingwina „A D E F …”, 150 uderzeń na minutę, d-moll / F-dur. Piąta nuta tematu opowiada historię: na początku spada (C), w żarcie z „pof” jej nie ma, w treningu i w zwarciu sięga G (o krok za nisko, jak 999), w golu trafia w A, przy mamie rozwiązuje się w F-dur, a w ostatnim pytaniu znowu jej brak.
PYTHONUTF8=1 python -B swiat/film_anime/muzyka.py         → robocze/film_anime/dzwiek/muzyka_surowa.npy (miks i przyciszanie pod głosem robi dzwiek.py)
PYTHONUTF8=1 python -B swiat/film_anime/muzyka.py bilans  → to samo i głośność każdej grupy instrumentów w każdej części
Instrumenty: prawdziwe nagrania (biblioteki CC0) i zestaw GeneralUser GS, patrz muzyka_instrumenty.py."""
import ctypes, glob, hashlib, inspect, json, math, os, sys, zlib
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy.ndimage import maximum_filter1d, uniform_filter1d
from scipy.signal import butter, fftconvolve, sosfilt
TU = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, TU)
import odcinek as OD  # noqa: E402
import scenariusz as S  # noqa: E402
import muzyka_instrumenty  # noqa: E402
from muzyka_instrumenty import R, ROB, garb, iskra, kwaga, nuta, plik, poglos, polka, wzmacniacz, zapisz_analize, zbior  # noqa: E402
KL = S.KL; N = S.N * R // KL
P = lambda f: int(round(f / KL * R))  # klatka filmu → próbka
GM = dict(szkatulka=(0, 10), celesta=(0, 8), dzwonki=(0, 9), smyczki=(0, 48), wolne=(0, 49), kontrabas=(0, 43), chor=(0, 52), oo=(0, 53), blacha=(0, 61), shamisen=(0, 106), koto=(0, 107), shaku=(0, 77), kwadrat=(0, 80), pila=(0, 81), ep=(0, 4), dzwony=(0, 14), klaw=(0, 6), syntbas=(0, 38), marimba=(0, 12), ksylofon=(0, 13), pokoj=(128, 8), elektro=(128, 24), ork=(128, 48))
GRUPA = {**dict.fromkeys("skrzypce skrzypce_s altowki altowki_s wiolonczele wiolonczele_s wiolonczele_p tremolo pizz solo gm_smyczki gm_wolne gm_kontrabas".split(), "smyczki"), **dict.fromkeys("rogi rogi_s puzony puzony_s trabki trabki_s tuba tuba_s fagot gm_blacha".split(), "blacha"), **dict.fromkeys("gm_chor gm_oo".split(), "chór"), **dict.fromkeys("flet flet_s gm_shaku".split(), "flet"), **dict.fromkeys("steinway harfa glock gm_szkatulka gm_celesta gm_dzwonki gm_dzwony gm_ep gm_klaw gm_marimba gm_ksylofon".split(), "klawisze"), **dict.fromkeys("banjo dan gm_shamisen gm_koto".split(), "struny"), "bas": "bas", "gm_syntbas": "bas", "gm_kwadrat": "synt", "gm_pila": "synt"}
RND = np.random.default_rng(3)
C = "vcsl/Idiophones/Struck Idiophones/"; TAL = "vsco/VSCO 1 Percussion/varMetal/Cymbals/"
T = [69, 74, 76, 77, 72]  # temat: A D E F | C


class Odcinek:  # część utworu: własne ścieżki, pogłos i gitary; w klatce „do” wszystko jest już cicho („gas” = jak długo gaśnie)
    def __init__(s, od, do, gas=0.03, rt=1.9, db=0.0, klej=0.0, naz="", blask=(0, 0, 0)):  # blask: o ile dB jaśniej koło 3 kHz, powyżej 5 kHz i ile dołożonych składowych
        s.p0, s.do, s.gas, s.rt, s.db, s.klej, s.naz, s.blask = max(0, P(od) - R // 8), do, gas, rt, db, klej, naz or str(od), blask; s.n = min(N, P(do)) - s.p0; s.sc, s.b, s.di = {}, np.zeros((s.n, 2)), {}

    def wlej(s, x, f, db=0.0, pan=0.0, sala=0.2, gr="inne", przed=0.0):
        x = np.repeat(x[:, None], 2, 1) if x.ndim == 1 else x; p = P(f) - int(przed * R) - s.p0; x = x[max(0, -p):]; p = max(0, p); x = x[:max(0, s.n - p)] * 10 ** (db / 20) * [min(1, 1 - pan), min(1, 1 + pan)]
        if gr not in s.sc: s.sc[gr] = np.zeros((s.n, 2))
        s.sc[gr][p:p + len(x)] += x; s.b[p:p + len(x)] += x * sala

    def p(s, kto, f, n, dl, db=-9, sila=1.0, pan=0.0, sala=0.2, los=0.12, szybko=0.05, wyl=0.14, **k):  # prawdziwe nagranie; f, dl w klatkach, n: nuta albo akord
        for m in n if isinstance(n, (list, tuple)) else [n]:
            x, przed = zbior(kto).nuta(m, dl / KL, sila, szybko=szybko, wyl=wyl, **k); s.wlej(x, f + los * RND.uniform(-1, 1), db, pan, sala, GRUPA.get(kto, "inne"), przed)

    def g(s, kto, f, n, dl, db=-9, sila=100, pan=0.0, sala=0.2, los=0.0, **k):  # brzmienie z zestawu GeneralUser GS
        for m in n if isinstance(n, (list, tuple)) else [n]: s.wlej(nuta(*GM[kto], m, dl / KL, sila, **k), f + los * RND.uniform(-1, 1), db, pan, sala, GRUPA.get("gm_" + kto, "perkusja"))

    def linia(s, kto, nuty, db=-9, **k):  # melodia wiązana: nuty zachodzą na siebie; nuty: (klatka, nuta, długość[, dB])
        for q in nuty: s.p(kto, q[0], q[1], q[2] + 0.8, db + (q[3] if len(q) > 3 else 0), **{"wyl": 0.18, "szybko": 0.06, **k})

    def u(s, kto, f, sila=1.0, db=-6, pan=0.0, sala=0.12, tempo=1.0, dl=None, los=0.06, **k):  # bęben albo talerz
        s.wlej(zbior(kto).graj(sila, tempo, dl, **k), f + los * RND.uniform(-1, 1), db, pan, sala, "perkusja")

    def nagranie(s, sc, f, db=-9, pan=0.0, sala=0.2, gr="perkusja", koniec=False, **k):  # pojedynczy plik; koniec: ma się skończyć w klatce f
        x = plik(sc, **k); s.wlej(x, f, db, pan, sala, gr, len(x) / R if koniec else 0.0)

    def git(s, f, n, dl, sila=1.0, tlum=False, los=0.10):  # gitara rytmiczna: dwa osobne wykonania, lewe i prawe; wzmacniacz dopiero na całości, dlatego kwinty „chodzą” razem
        for k in ("L", "P"):
            z = zbior(("tlumik" if tlum else "gitara") + ("2" if k == "P" else "")); q = s.di.setdefault(k, np.zeros(s.n)); o = f + los * RND.uniform(-1, 1)
            for i, m in enumerate(n):
                x, przed = z.nuta(m, dl / KL, 1.0, wyl=0.03); x = x.mean(1) * sila * (0.75 if tlum else 1.0); p = P(o + 0.05 * i) - int(przed * R) - s.p0; x = x[max(0, -p):]; p = max(0, p); x = x[:max(0, s.n - p)]; q[p:p + len(x)] += x

    def lead(s, nuty, db=-9, wzm=34, pan=0.0, wib=28, pod=0):  # gitara prowadząca: podciągnięcia i wibrato, echo
        q = np.zeros(s.n)
        for f, n, dl, *r in nuty:
            b = r[0] if r else 0; x, przed = zbior("gitara").nuta(n + pod, (dl + 0.5) / KL, 1.0, wyl=0.04, ton=lambda t: -b * 100 * math.exp(-t * 26) + wib * math.sin(2 * math.pi * 5.7 * t) * min(1, max(0, t - 0.12) * 5)); p = P(f) - int(przed * R) - s.p0; x = x.mean(1)[max(0, -p):]; p = max(0, p); x = x[:max(0, s.n - p)]; q[p:p + len(x)] += x
        y = wzmacniacz(q, wzm, 0.25); e = int(0.2 * R); y[e:] += 0.22 * y[:-e].copy(); s.wlej(y, (s.p0) * KL / R, db, pan, 0.22, "lead")

    def gotowe(s, bilans=None):
        for k, q in s.di.items(): s.wlej(wzmacniacz(q, 26.0), s.p0 * KL / R, -7.5, -0.85 if k == "L" else 0.85, 0.05, "gitary")
        if bilans is not None: bilans[s.naz] = {g: -0.691 + 10 * math.log10((kwaga(x) ** 2).sum() / max(R // 2, s.n - R // 8) + 1e-9) for g, x in s.sc.items()}
        y = sum(s.sc.values(), np.zeros((s.n, 2))) + poglos(s.b, 1.0, s.rt); n = min(len(y), int(s.gas * R)); y = iskra(polka(garb(y, 3000, s.blask[0]), 5200, s.blask[1]), s.blask[2]) if any(s.blask) else y
        if s.klej: e = uniform_filter1d(maximum_filter1d(np.abs(y).max(1), int(0.004 * R)), int(0.03 * R)); g = np.where(e > s.klej, (s.klej / np.maximum(e, 1e-9)) ** 0.5, 1.0); y *= uniform_filter1d(g, int(0.02 * R))[:, None]
        if s.do < S.N: y[-n:] *= np.linspace(1, 0, n)[:, None] ** 1.5
        return y * 10 ** (s.db / 20)

    # ---- zespoły
    def taiko(s, f, sila=1.0, db=-3, r="duzy", pan=0.0, sala=0.3, z=0):  # kilku bębniarzy: nagrany bęben wielki i skórzany, do tego liczona błona; każdy minimalnie obok
        if r == "duzy":
            s.u("wielki", f, sila, db - 1, pan, sala, 0.825, 1.8); s.u("olbrzym_m", f, sila, db - 3, pan * 0.5, sala, 0.84, 1.0); s.u("olbrzym", f + RND.uniform(0, 0.2), sila, db - 6, -pan, sala, 0.84, 0.7)
            for i in (0, 1): s.wlej(taiko((55, 73.4)[i], 1.5, sila, z * 5 + i), f + RND.uniform(0, 0.22) * i, db - 4 - 3 * i, (-0.3, 0.4)[i] + pan, sala, "perkusja")
        elif r == "sredni":
            s.u("olbrzym", f, sila, db - 2, pan, sala, 1.12, 0.6); s.u("tenor", f, sila, db - 5, pan, sala, 1.285, 0.5); s.wlej(taiko(110, 0.7, sila, z * 5), f, db - 6, pan, sala, "perkusja")
        else: s.u("tenor_w", f, sila, db - 2, pan, sala * 0.7, 1.62, 0.16); s.u("rant", f, sila, db - 9, pan, sala * 0.7, 1.3, 0.12)

    def kotly(s, f, n=38, sila=1.0, db=-5, dl=1.2, sala=0.3):
        s.u("kotly", f, sila, db, 0.1, sala, 2 ** ((n - 41.47) / 12), dl)

    def huk(s, f, db=0, n=38, gong=False):  # największe uderzenie: wszystkie bębny, kocioł, talerze
        s.taiko(f, 1.0, db - 1, z=f); s.taiko(f, 1.0, db - 5, "sredni", 0.4, z=f); s.kotly(f, n, 1.0, db - 4); s.u("crash", f, 1.0, db - 5, -0.3, 0.2, dl=1.6); s.nagranie(TAL + "clash/crash_hit_fff_loose.wav", f, db - 5, 0.3, dl=1.8, wyl=0.9)
        if gong: s.nagranie(C + "Gong 1/gong_fff.wav", f, db - 9, dl=2.2, wyl=1.2)

    def smyczki(s, f, n, dl, db=-10, sala=0.35, szybko=0.05, **k):  # akord rozpisany na wiolonczele, altówki i skrzypce, od spodu zestaw GM dla szerokości
        for i, m in enumerate(n):
            kto = "wiolonczele" if m < 55 else "altowki" if m < 64 else "skrzypce"; s.p(kto, f, m, dl, db, 1.0, (-0.35, 0.3, -0.15, 0.35, -0.4, 0.2)[i % 6], sala, szybko=szybko, wyl=0.25, **k)
        s.g("smyczki", f, n, dl, db - 5, 92, 0, sala, atak=0.03 if szybko < 0.09 else 0.2)

    def chor(s, f, n, dl, db=-10, sila=112, atak=0.03, sala=0.5, oo=False):  # trzy lekko rozstrojone chóry
        db += 4
        for c, pan in ((0, 0), (9, -0.6), (-8, 0.6)): s.g("oo" if oo else "chor", f, n, dl, db - (0 if c == 0 else 3), sila, pan, sala, atak=atak, ton=np.array([c]), los=0.1 if c else 0)

    def blacha(s, f, n, dl, db=-8, sila=1.0, krotko=False, sala=0.3):  # akord: tuba, puzony, rogi, trąbki według wysokości
        for i, m in enumerate(n):
            k = "tuba" if m < 42 else "puzony" if m < 58 else "rogi" if m < 66 else "trabki"; s.p(k + ("_s" if krotko else ""), f, m, dl, db - (2 if k == "trabki" else 0), sila, (-0.25, 0.25, 0.4, -0.4, 0.15)[i % 5], sala, szybko=0.035, wyl=0.12)

    def zestaw_perk(s, f, co, db=0.0):  # perkusja rockowa: s stopa, w werbel, h/o/p hi-hat, c crash, x china, 1–4 tomy
        for z in co:
            if z == "s": s.u("stopa", f, 0.95, db - 2.5, 0, 0.03, 1.17, poziomy=(1.0, 0.5))
            elif z == "S": s.u("stopa", f, 0.7, db - 5.5, 0, 0.03, 1.17, poziomy=(1.0, 0.5))
            elif z == "w": s.u("rimshot", f, 1.0, db - 3.5, 0.04, 0.16, poziomy=(0.8, 0.8)); s.u("werbel", f, 1.0, db - 7, 0.04, 0.1, poziomy=(1.0, 0.4))
            elif z == "d": s.u("werbel", f, 0.55, db - 12, 0.04, 0.1)
            elif z == "h": s.u("hat", f, 0.8, db - 11, 0.35, 0.04)
            elif z == "p": s.u("hat_p", f, 0.9, db - 10, 0.35, 0.04, dl=0.3)
            elif z == "o": s.u("hat_o", f, 0.9, db - 9, 0.35, 0.05, dl=0.35)
            elif z == "c": s.u("crash", f, 1.0, db - 4, -0.35, 0.12, dl=1.8)
            elif z == "x": s.u("china", f, 1.0, db - 6, 0.5, 0.12, dl=1.0)
            elif z == "r": s.u("dzwonek_ride", f, 0.9, db - 9, 0.45, 0.06, dl=0.6)
            else: k = int(z) - 1; s.u("tom%d" % (14, 15, 22, 18)[k], f, 1.0, db - 5, (-0.4, -0.15, 0.2, 0.45)[k], 0.14, (1.07, 1.2, 1.08, 1.17)[k], 0.8)

    def shamisen(s, f, n, dl=5, db=-6, sala=0.16, pan=0.0):  # banjo z nagrania + shamisen z zestawu, brzęk struny i uderzenie plektronem w skórę
        for i, m in enumerate(n if isinstance(n, (list, tuple)) else [n]):
            x, _ = zbior("banjo").nuta(m, dl / KL, wyl=0.08); y = x.mean(1); y = y + 0.30 * sosfilt(butter(2, [1800, 7000], "band", fs=R, output="sos"), np.tanh(7 * y)) * np.exp(-np.arange(len(y)) / R * 7); s.wlej(y, f + 0.25 * i, db, pan, sala, "struny"); s.g("shamisen", f + 0.25 * i, m, dl, db - 2, 118, pan, sala)
        t = np.arange(int(0.05 * R)) / R; b = RND.standard_normal(len(t)); s.wlej((sosfilt(butter(2, [500, 4200], "band", fs=R, output="sos"), b) * np.exp(-t * 130) + 0.8 * np.sin(2 * np.pi * 310 * t) * np.exp(-t * 90)) * 0.7, f, db - 6, pan, sala, "struny")

    def shaku(s, f, n, dl, db=-9, z=0, sala=0.5, gora=0):  # flet bambusowy: podjazd do dźwięku, szorstki oddech na początku, wibrato narastające
        s.g("shaku", f, n, dl, db, 108, 0, sala, ton=lambda t: -170 * math.exp(-t * 13) + 26 * math.sin(2 * math.pi * 5 * t) * min(1, t * 1.6) + gora * max(0, t - dl / KL * 0.7) * 300); s.p("flet_s", f, n, dl, db - 5, sala=sala, ton=lambda t: -170 * math.exp(-t * 13) + 22 * math.sin(2 * math.pi * 5 * t) * min(1, t * 1.6))
        t = np.arange(int(dl / KL * R)) / R; h = 440 * 2 ** ((n - 69) / 12); r = np.random.default_rng(z + n); b = sosfilt(butter(2, [h * 0.9, h * 2.4], "band", fs=R, output="sos"), r.standard_normal(len(t))) + 0.5 * sosfilt(butter(2, [2500, 6500], "band", fs=R, output="sos"), r.standard_normal(len(t))); s.wlej(b * (np.exp(-t * 11) + 0.10) * np.minimum(1, t * 90) * np.minimum(1, (t[-1] - t) * 20), f, db - 9, 0, sala, "flet")


def taiko(f0=66, dl=1.6, sila=1.0, ziarno=0):  # błona z kilkoma tonami własnymi, stuk pałki i drewniany korpus
    r = np.random.default_rng(ziarno); t = np.arange(int(dl * R)) / R; y = np.zeros(len(t))
    for k, w, g in ((1, 1, 3.2), (1.59, 0.55, 5.5), (2.14, 0.40, 7.5), (2.65, 0.28, 9), (3.16, 0.2, 12), (4.06, 0.14, 15), (5.4, 0.1, 20)):
        y += w * np.sin(2 * np.pi * np.cumsum(f0 * k * (1 + 0.28 * sila * np.exp(-t * 26))) / R + r.uniform(0, 6)) * np.exp(-t * g / dl * 1.5)
    b = r.standard_normal(len(t)); y += 0.9 * sila * sosfilt(butter(2, [900, 3800], "band", fs=R, output="sos"), b) * np.exp(-t * 110) + 0.5 * sosfilt(butter(2, [180, 900], "band", fs=R, output="sos"), b) * np.exp(-t * 34)
    y = np.tanh(1.4 * y) * np.minimum(1, (dl - t) / 0.05); return y / np.abs(y).max()


def bebenek(f0=320, dl=0.35):  # tsuzumi: ton podjeżdża w górę, gdy muzyk ściska sznury
    t = np.arange(int(dl * R)) / R; y = np.sin(2 * np.pi * np.cumsum(f0 * (1 + 0.24 * np.minimum(1, t / 0.09))) / R) * np.exp(-t * 13) + 0.35 * np.sin(2 * np.pi * np.cumsum(f0 * 2.3 * (1 + 0.2 * np.minimum(1, t / 0.09))) / R) * np.exp(-t * 24); b = np.random.default_rng(1).standard_normal(len(t)); return y + 0.4 * sosfilt(butter(2, [700, 3000], "band", fs=R, output="sos"), b) * np.exp(-t * 160)


def serce(sila=1.0):  # jedno „bum-”: dół i trochę środka, żeby było słychać z telefonu
    t = np.arange(int(0.3 * R)) / R; return sila * (np.sin(2 * np.pi * np.cumsum(48 + 60 * np.exp(-t * 40)) / R) * np.exp(-t * 16) + 0.5 * np.sin(2 * np.pi * np.cumsum(130 + 90 * np.exp(-t * 50)) / R) * np.exp(-t * 24))


def wiatr():  # jeden szum w kole: koniec filmu przechodzi w początek bez szwu
    n = N; r = np.random.default_rng(11); w = np.zeros((n, 2)); f = np.fft.rfftfreq(n, 1 / R); t = np.arange(n) / n * 2 * np.pi
    for i, (sr, sz, kr, m) in enumerate(((420, 0.35, 7, 1.0), (900, 0.25, 11, 0.55), (240, 0.4, 5, 0.9), (2400, 0.5, 9, 0.18))):
        for k in (0, 1):
            wid = np.exp(-(np.log2(np.maximum(f, 1) / sr) / sz) ** 2) * np.exp(2j * np.pi * r.random(len(f))); s = np.fft.irfft(wid, n); s /= np.std(s)
            w[:, k] += s * m * (0.55 + 0.45 * np.sin(kr * t + i + 1.1 * k)) * (0.7 + 0.3 * np.sin((2 * kr + 3) * t + 2 * i))
    return w / np.abs(w).max()


def rosnie(f, a, b, x, y):  # wartość rosnąca od x (klatka a) do y (klatka b)
    return x + (y - x) * min(1, max(0, (f - a) / (b - a)))


# ------------------------------------------------------------------ części
def pustka(W):
    o = Odcinek(0, 72, 0.05, 2.8, naz="0 pustka", db=-4, blask=(2, 4, 0)); W.append(o)
    for i, (f, n, d) in enumerate(((12, T[0], 11), (24, T[1], 11), (36, T[2], 11), (48, T[3], 12), (60, T[4], 14))): o.p("flet", f, n + 12, d, -10 - (i == 4) * 2, sala=0.7, wyl=0.3, los=0.3); o.p("steinway", f, n, 26, -13, 0.3, sala=0.6, los=0.3)
    o.p("steinway", 12, [38, 45], 36, -19, 0.2, sala=0.6); o.p("steinway", 48, [34, 41], 24, -17, 0.3, sala=0.6)
    for n, pan in ((50, -0.3), (57, 0.3)): o.p("wiolonczele", 36, n, 14, -27, pan=pan, sala=0.6, szybko=0.3, wyl=0.4)
    o.smyczki(48, [46, 53, 62], 12, -21, 0.6, 0.16); o.smyczki(60, [45, 52, 60, 67], 13, -18, 0.6, 0.16)
    for f, d in ((48, 0), (51, -5), (60, 2), (63, -3)): o.wlej(serce(), f, -6 + d, 0, 0.08, "perkusja")
    o.nagranie(C + "Suspended Cymbal 1/susCymb1_cresc_1.5s.wav", 72, -15, koniec=True)


def groza(W):
    o = Odcinek(72, 134, 0.10, 2.6, naz="72 groza", blask=(4, 7, 0.8)); W.append(o)
    o.huk(72, 0, 38, True); o.kotly(72, 26, 1, -4)
    o.blacha(72, [26, 38, 45, 50, 51], 11, -4); o.blacha(72, [57, 62, 63], 11, -9); o.chor(72, [50, 57, 62, 63], 13, -10, 122, 0.012)
    o.blacha(84, [39, 46, 51, 57], 22, -7); o.blacha(84, [27], 22, -6); o.chor(84, [51, 57, 63, 69], 24, -12, 116, 0.05); o.smyczki(84, [39, 51, 63], 24, -13)
    for f, s_, d in ((75, .6, -9), (78, .5, -11), (84, 1, -2), (90, .7, -8), (93, .6, -10), (96, 1, -3), (99, .5, -11), (102, .7, -8), (105, .5, -11), (108, 1, -4), (114, .6, -8), (117, .5, -11), (120, 1, -3), (123, .6, -9), (126, .8, -6), (129, .9, -4)): o.taiko(f, s_, d, "duzy" if s_ > 0.65 else "sredni", (-1) ** int(f) * 0.2, z=int(f))
    for i, n in enumerate((38, 38, 39, 38, 38, 41, 39)): o.p("wiolonczele_s", 96 + 6 * i - (i == 6) * 3, [n, n + 12], 4, -7, pan=-0.2, sala=0.3)
    o.p("tremolo", 108, [74, 75], 25, -19, sala=0.5, szybko=0.1, wyl=0.2)
    for f, n in ((110, 81), (114, 86), (118, 88)): o.g("szkatulka", f, n, 14, -11, 92, 0.2, 0.7); o.p("glock", f, n, 12, -21, sala=0.7)
    o.blacha(120, [26, 38, 44, 50, 56], 13, -7); o.kotly(120, 38, 1, -6); o.nagranie(TAL + "susp/susp_hit_softmall_roll2_cresc.wav", 132, -15, koniec=True)


def zart(W, smiech=()):
    o = Odcinek(132, 204, 0.05, 0.55, naz="132 zart"); W.append(o)
    o.p("wiolonczele_p", 132, [38, 50], 6, -5, sala=0.15); o.p("fagot", 132, 50, 3, -13, sala=0.15)
    for i, f in enumerate((138, 142, 146, 150)): o.p("pizz", f, T[i], 5, -4, pan=-0.2 + 0.12 * i, sala=0.22, los=0); o.g("ksylofon", f, T[i] + 12, 3, -20, 80, sala=0.2)
    for f, n, d, v in ((168, 38, 5, -2), (174, 37, 4, -4), (178, 32, 7, -1)): o.p("tuba_s" if d < 7 else "tuba", f, n, d, v, 1.0, sala=0.18, los=0); o.p("fagot", f, n + 12, min(d, 5), v - 7, sala=0.15)
    for i, f in enumerate(smiech or (191, 195, 198, 201)): n = (38, 37, 36, 34, 33, 32)[min(i, 5)]; o.p("tuba_s", f, n, 3, -3, 1.0, sala=0.18, los=0); o.p("fagot", f, n + 12, 3, -10, sala=0.15)


def lapa(W):  # śnieg, czułe pianino, a w podmuchu 288 shamisen
    o = Odcinek(228, 312, 0.03, 2.4, naz="228 kotek", blask=(2, 5, 0)); W.append(o)
    for f, n, d, v in ((240, T[0], 20, 0), (246, T[1], 20, 0), (252, T[2], 20, 1), (258, T[3], 20, 1), (264, 81, 30, 3), (276, 79, 18, 1), (282, 77, 14, 0)): o.p("steinway", f, n, d, -11 + v, 0.6, 0.1, 0.45, los=0.25, wyl=0.3)
    for f, a, d in ((240, (34, 46, 53, 57), 13), (252, (36, 48, 55, 64), 13), (264, (38, 50, 57, 60), 13), (276, (31, 43, 58, 62), 14)):
        for i, n in enumerate(a): o.p("steinway", f + 0.5 * i, n, d + 4, -18, 0.4, -0.1, 0.45, wyl=0.3)
    for f, a, d, v in ((246, [53, 62], 7, -22), (252, [48, 55, 64], 13, -20), (264, [50, 57, 65, 69], 13, -16), (276, [43, 55, 62, 70], 13, -15)): o.smyczki(f, a, d, v, 0.55, 0.12)
    o.linia("solo", [(264, 81, 12), (276, 79, 6), (282, 77, 7)], -19, sala=0.6, sila=0.3)
    o.taiko(288, 1, -3, z=2); o.taiko(288, 1, -5, "sredni"); o.nagranie(C + "Suspended Cymbal 1/susCymb1_hit_f1.wav", 288, -15, dl=0.8, wyl=0.5)
    for i, n in enumerate((62, 62, 69, 70, 69, 65, 64, 62)): o.shamisen(288 + 3 * i, n if i % 2 else [n - 12, n], 4, -5 + 0.3 * i)
    for i, f in enumerate((294, 297, 300, 303, 306, 307.5, 309, 310, 311)): o.taiko(f, 0.6 + 0.05 * i, -10 + 0.8 * i, "maly" if i % 2 else "sredni", 0.3 * (-1) ** i, z=i)
    for i, f in enumerate((300, 304, 307, 309, 310.5)): o.nagranie(C + "Claves/Claves1_Hit_v3_rr1_Mid.wav", f, -15 + 1.5 * i, 0.3, 0.4, tempo=0.8)
    for i in range(8): o.p("wiolonczele_s", 288 + 3 * i, [38, 45], 2.4, -14 + 0.7 * i, sala=0.3)
    o.nagranie(C + "Suspended Cymbal 1/susCymb1_cresc_1.5s.wav", 312, -13, koniec=True)


def tytul(W):
    o = Odcinek(312, 349, 0.06, 1.7, naz="312 tytul", db=-2, blask=(4, 6, 0.8)); W.append(o)
    o.huk(312, -1); o.shamisen(312, [38, 50, 57, 62], 10, -2, 0.25); o.nagranie(C + "Claves/Claves1_Hit_v3_rr1_Mid.wav", 312, -7, 0.2, 0.5, tempo=0.8)
    o.wlej(bebenek(), 324, -4, -0.2, 0.4, "perkusja"); o.taiko(324, 0.8, -7, z=4)
    for f, n in ((324, 69), (327, 70), (330, 69), (333, 65), (334.5, 64)): o.shamisen(f, n, 4, -4, 0.22)
    for f, r, d in ((318, "maly", -9), (330, "sredni", -7), (333, "maly", -7), (334.5, "maly", -7)): o.taiko(f, 0.8, d, r, 0.3, z=int(f))
    o.taiko(336, 1, -2, z=5); o.shamisen(336, [38, 50, 57, 62], 9, -2, 0.25); o.wlej(bebenek(300), 336, -6, -0.2, 0.4, "perkusja")
    for f in (342, 345): o.taiko(f, 0.9, -5, z=int(f)); o.taiko(f, 0.9, -6, "maly", 0.3)


def atak(W):  # w 378 urwane w pół dźwięku
    o = Odcinek(348, 378, 0.003, 1.2, klej=0.6, naz="348 atak", blask=(3, 6, 1.0)); W.append(o)
    for f, a in ((348, (38, 45, 50)), (354, (41, 48, 53)), (360, (43, 50, 55)), (366, (45, 52, 57))): o.git(f, a, 3 if f < 366 else 12); o.blacha(f, [a[0] - 12 if a[0] > 41 else a[0], a[1], a[2], a[2] + 7], 4 if f < 366 else 12, -6, krotko=f < 366); o.p("bas", f, a[0] - 12, 6, -5)
    for i in range(6): o.git(349.5 + 6 * (i // 2) + 1.5 + 1.5 * (i % 2), [(38, 41, 43)[i // 2], (45, 48, 50)[i // 2]], 1.3, tlum=True)
    for f, co in ((348, "sc"), (351, "w"), (354, "s"), (357, "w"), (360, "s"), (363, "w"), (364.5, "w"), (366, "scx"), (369, "w1"), (370.5, "1"), (372, "w2"), (373.5, "2"), (375, "w3"), (376.5, "w3")): o.zestaw_perk(f, co)
    for i in range(12): o.taiko(348 + 1.5 * i, 0.8, -10 + 0.4 * i, "sredni" if i % 2 == 0 else "maly", 0.4 * (-1) ** i, z=i)
    for i, n in enumerate((62, 64, 65, 67, 69, 70, 72, 74, 76, 77, 79, 81, 82, 84, 85, 86, 88, 89, 91, 92)): o.p("skrzypce_s", 348 + 1.5 * i, [n, n - 12], 1.7, -11 + 0.2 * i, sala=0.25, los=0)
    o.taiko(366, 1, -2, z=9); o.chor(366, [57, 64, 69, 73], 12, -13, 120, 0.02)


def dzwonek(W):
    o = Odcinek(408, 424, 0.12, 2.4, naz="408 dzwonek"); W.append(o); o.nagranie(C + "Hand Bells, Nepalese/HB_1.wav", 408, -5, 0, 0.35, "klawisze", dl=0.6, wyl=0.3); o.nagranie(C + "Finger Cymbals/Fing_Cymb.wav", 408, -13, 0, 0.35, "klawisze", dl=0.6, wyl=0.3)


HYMN = [(420, 24, 46, (58, 62, 65, 69)), (444, 24, 48, (60, 64, 67, 72)), (468, 24, 45, (57, 60, 64, 67)), (492, 24, 38, (57, 62, 65, 69)), (516, 12, 46, (58, 62, 65, 70)), (528, 12, 48, (60, 64, 67, 72))]  # klatka, długość, bas, akord: „królewska” progresja IV–V–iii–vi
MEL = [(420, 69, 6), (426, 74, 6), (432, 76, 6), (438, 77, 6), (444, 79, 12), (456, 77, 3), (459, 76, 3), (462, 77, 6), (468, 76, 12), (480, 72, 6), (486, 74, 6), (492, 69, 6), (498, 74, 6), (504, 76, 6), (510, 77, 6), (516, 79, 12), (528, 79, 4), (532, 79, 4), (536, 79, 4)]  # G zamiast A: o krok za nisko, jak 999 zamiast 1000
MEL2 = [(420, 65, 6), (426, 70, 6), (432, 72, 6), (438, 74, 6), (444, 76, 12), (456, 74, 3), (459, 72, 3), (462, 74, 6), (468, 72, 12), (480, 69, 6), (486, 72, 6), (492, 65, 6), (498, 69, 6), (504, 72, 6), (510, 74, 6), (516, 74, 12), (528, 76, 4), (532, 76, 4), (536, 76, 4)]


def hymn(W):  # 420–540: otwarcie anime; każda sceneria (łąka, pustynia, wulkan, kosmos) ma własny puls
    o = Odcinek(420, 541, 0.035, 1.4, klej=0.62, naz="420 hymn", db=3, blask=(1, 7, 0.9)); W.append(o)
    for f, d, b, a in HYMN:
        q = (b, b + 7, b + 12); o.smyczki(f, list(a), d, -14, 0.3); o.p("bas", f, 0 + (b - 12 if b > 40 else b), 5.4, -3)
        for i in range(1, d // 6): o.p("bas", f + 6 * i, (b - 12 if b > 40 else b) + (12 if i % 4 == 3 else 0), 5.4, -4)
        o.p("steinway", f, [b, b - 12, a[1] + 12, a[2] + 12, a[3] + 12], d, -13, 0.9, 0.2, 0.15)
        if f == 468:  # pustynia: ciężko, z tłumieniem
            for i in range(4): o.git(f + 6 * i, q, 4.5, 1.0); o.git(f + 6 * i + 4.5, q[:2], 1.3, tlum=True)
        elif f == 492:  # wulkan: szesnastki
            for i in range(8): o.git(f + 3 * i, q if i % 2 == 0 else q[:2], 2.6, tlum=i % 2 == 1)
        elif f >= 516: o.git(f, q, d - 0.4)
        else:
            for i in range(d // 6): o.git(f + 6 * i, q, 5.4, 1.0 if i % 2 == 0 else 0.9)
    for i in range(4): o.zestaw_perk(420 + 12 * i, "sc" if i == 0 else "s"); o.zestaw_perk(426 + 12 * i, "w"); o.zestaw_perk(429 + 12 * i, "S"); [o.zestaw_perk(420 + 12 * i + 6 * j, "o" if j else "p") for j in (0, 1)]
    for f, co in ((464, "1"), (465, "2"), (466.5, "3"), (468, "sc4"), (474, "s4"), (480, "w4"), (486, "s4"), (489, "w"), (490.5, "w"), (492, "sc"), (498, "wx"), (504, "s"), (510, "wx"), (513, "w1"), (514.5, "w2"), (516, "sc"), (522, "s"), (528, "swcx"), (534, "w1"), (535.5, "w2"), (537, "w3"), (538.5, "w4")): o.zestaw_perk(f, co)
    for i in range(16): o.zestaw_perk(492 + 1.5 * i, "S")
    for i in range(8): o.nagranie(C + "Tambourine 1/Tamb1_Hit_v2_rr1_Mid.wav", 468 + 3 * i, -13 - 5 * (i % 2), -0.4, 0.1, dl=0.2)
    for i in range(4): o.taiko(468 + 6 * i, 0.9, -7, z=i)
    for f in (498, 510, 528): o.taiko(f, 1, -4, z=f)
    o.lead([(f, n, d, (1 if d >= 12 else 0)) for f, n, d in MEL], -8)
    for f, n, d in MEL: o.p("skrzypce", f, n + 12, d, -7, pan=0.1, sala=0.3, wyl=0.16); o.g("smyczki", f, n + 12, d, -13, 112, atak=0.01); o.p("trabki", f, n, d, -14, sala=0.25)
    for f, n, d in MEL2: o.p("skrzypce", f, n + 12, d, -12, pan=-0.35, sala=0.3, wyl=0.16)
    for f, d, b, a in HYMN:  # szesnastki smyczków napędzają całość
        if f != 468:
            for i in range(d // 3): o.p("skrzypce_s", f + 3 * i, a[(0, 2, 3, 2)[i % 4]] + 12, 2.6, -13 - 2 * (i % 2), pan=-0.4, sala=0.2, los=0); o.p("altowki_s", f + 3 * i, a[(2, 1, 2, 0)[i % 4]], 2.6, -14 - 2 * (i % 2), pan=0.4, sala=0.2, los=0)
    for i, n in enumerate((72, 74, 76, 77, 79, 81, 82, 84)): o.p("skrzypce_s", 456 + 1.5 * i, n, 1.6, -11, pan=-0.2, sala=0.25, los=0)  # bieg w górę przed pustynią
    for i, n in enumerate((74, 76, 77, 79, 81, 82, 84, 86)): o.p("skrzypce_s", 504 + 1.5 * i, n, 1.6, -11, pan=-0.2, sala=0.25, los=0)
    o.chor(516, [58, 62, 65, 70], 12, -14, 116); o.chor(528, [60, 64, 67, 72], 12, -13, 120); o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 516, -17, 0.4)


def sen(W):
    o = Odcinek(540, 566, 0.10, 2.6, naz="540 pozytywka"); W.append(o)
    for i, f in enumerate((541.5, 547, 552.5, 558)): o.g("szkatulka", f, T[i] + 12, 14, -4, 88, 0.05, 0.6); o.p("glock", f, T[i] + 24, 12, -23, sala=0.7)
    o.g("szkatulka", 541.5, [58, 65], 20, -13, 70, 0, 0.6); o.g("wolne", 541, [46, 53, 62], 22, -27, 60, atak=0.4, sala=0.6)


def golab(W):  # rytm 3 + 3 + 2, kroki gołębia w 564 i 573 trafiają w bas
    o = Odcinek(564, 600, 0.03, 0.8, klej=0.7, naz="564 golab", db=2, blask=(2, 5, 0.4)); W.append(o)
    for f, n, d in ((564, 38, 7), (573, 41, 7), (582, 43, 3), (585, 44, 3), (588, 45, 5), (597, 36, 3)): o.p("bas", f, n - 12, d, -4, 1.0); o.p("tuba_s", f, n, d, -4, sala=0.08, los=0); o.p("fagot", f, n + 12, 3, -13)
    for f in (564, 573, 582, 588, 597): o.zestaw_perk(f, "s", 0)
    for f in (576, 588): o.g("elektro", f, 39, 4, -5, 122, 0, 0.12); o.u("rimshot", f, 0.9, -8, 0, 0.1); o.nagranie(C + "Slapstick/slapstick_rr1.wav", f, -14, 0, 0.1)
    for i in range(12): o.u("hat", 564 + 3 * i, 0.8, -15 - 4 * (i % 2), 0.3, 0.03); i % 4 == 3 and o.u("hat", 565.5 + 3 * i, 0.6, -19, 0.3, 0.03)
    for f, a in ((570, (62, 65, 69)), (579, (65, 69, 72)), (585, (65, 68, 72))): o.p("trabki_s", f, a, 2.5, -11, pan=0.25, sala=0.12)
    G = "vcsl/Aerophones/Edge-blown Aerophones/Ball Whistle/Main_BallWhistle_"
    for f, n, d in ((567, "Short", 2.2), (570, "Short", 2.2), (576, "Long", 8)): o.nagranie(G + n + "-001.wav", f, -12, -0.15, 0.12, "gwizdek", dl=d / KL, wyl=0.03)
    o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 588, -11, 0.2, 0.4); o.chor(588, [62, 69, 76], 12, -14, 105, 0.03)  # błysk notatnika
    for i in range(8): o.p("dan", 588 + 0.75 * i, T[i % 4] + 12 * (i // 4), 6, -11, pan=-0.5 + 0.14 * i, sala=0.4); o.g("celesta", 588 + 0.75 * i, T[i % 4] + 12 + 12 * (i // 4), 6, -15, 100, 0.5 - 0.14 * i, 0.5)


def przed_burza(W):  # 600–636: dwa bębny rozmawiają (goryl z lewej, kotek z prawej), coraz gęściej
    o = Odcinek(600, 637, 0.05, 2.2, naz="600 runda2", blask=(3, 6, 0.6)); W.append(o)
    o.taiko(600, 1, -2, z=1); o.taiko(600, 1, -5, "sredni", 0.4); o.nagranie(C + "Gong 1/gong_f.wav", 600, -15, dl=1.1, wyl=0.7)
    for i, f in enumerate((606, 609, 612, 615, 618, 620, 622, 624, 625.5, 627, 628.5, 630, 631, 632, 633, 633.75, 634.5, 635.25)): v = rosnie(f, 606, 636, 0.55, 1); o.taiko(f, v, rosnie(f, 606, 636, -10, -3), "duzy" if i % 2 == 0 else "maly", (-0.45, 0.45)[i % 2], z=i)
    o.shaku(601, 69, 9, -7, 1); o.shaku(610, 74, 8, -7, 2); o.shaku(618, 76, 6, -6, 3); o.shaku(624, 77, 12, -5, 4, gora=1)
    for n, pan in ((38, 0), (45, 0.3)): o.p("wiolonczele", 600, n, 36, -15, pan=pan, sala=0.4, szybko=0.1)
    o.chor(600, [50, 57], 36, -16, 100, 0.3, oo=True); o.p("tremolo", 618, [74, 75], 18, -17, sala=0.4, szybko=0.1); o.nagranie(TAL + "susp/susp_hit_softmall_roll2_cresc.wav", 636, -13, koniec=True)


def technika(W):  # dron, chór, zegar; czerwony kłębek: A D na koto z lewej, niebieski: E F na szkle z prawej, w 714 razem
    o = Odcinek(636, 732, 0.004, 3.0, naz="636 technika", blask=(3, 6, 0.6)); W.append(o)
    for n, v in ((38, -11), (45, -14)): o.p("wiolonczele", 636, n, 50, v, sala=0.4, szybko=0.3, wyl=0.5); o.p("wiolonczele", 684, n, 30, v, sala=0.4, szybko=0.3, wyl=0.5)
    o.g("kontrabas", 636, 26, 78, -9, 90, atak=0.4, sala=0.3); o.chor(636, [50, 57], 62, -14, 92, 0.6, 0.7, oo=True); o.chor(670, [62, 64], 30, -19, 84, 0.5, 0.7, oo=True)
    f, i = 636.0, 0
    while f < 731: o.nagranie(C + ("Claves/Claves2_Hit_v1_rr1_Mid.wav" if i % 2 else "Woodblock/wood_click_mp.wav"), f, rosnie(f, 690, 731, -17, -9), 0.1 * (-1) ** i, 0.35, tempo=1.0 if i % 2 else 1.2); i += 1; f += 6 if f < 696 else 3 if f < 714 else 1.5
    def czerwony(f, db, ile, krok=3.0, od=0): [o.p("dan", f + krok * i, (57, 62, 69, 74)[(i + od) % 4], 9, db - 2 * (i % 2), 0.6, -0.6, 0.45) for i in range(ile)]
    def niebieski(f, db, ile, krok=3.0, od=0):
        for i in range(ile): n = (88, 89, 76, 77)[(i + od) % 4]; o.p("glock", f + krok * i, n, 10, db - 2 * (i % 2), pan=0.6, sala=0.6); o.g("celesta", f + krok * i, n, 9, db + 2, 96, 0.6, 0.5); o.p("harfa", f + krok * i, n, 9, db - 3, pan=0.5, sala=0.5)
    czerwony(638.5, -6, 1, od=0); czerwony(640, -6, 3, 1.5, 1); czerwony(646, -11, 8); niebieski(668.5, -9, 1); niebieski(670, -9, 3, 1.5, 1); niebieski(676, -15, 7); czerwony(670, -15, 8)
    f, i = 696.0, 0
    while f < 731.5:  # splatanie
        v = rosnie(f, 696, 731, 0, 8); n = T[i % 4]; pan = 0.75 * math.cos(i * 1.1); o.p("dan", f, n - 12 + 12 * (i // 4 % 3), 7, -12 + v, 0.8, -pan, 0.4, los=0); o.g("celesta", f, n + 12 * (1 + i // 4 % 2), 7, -13 + v, 104, pan, 0.45); i += 1; f += rosnie(f, 696, 720, 3, 1)
    o.taiko(714, 0.7, -6, z=3, sala=0.5); o.chor(714, [50, 57, 62, 65, 69, 76], 18, -12, 118, 0.10, 0.6); o.smyczki(714, [38, 50, 57, 65, 69, 76, 77], 18, -14, 0.5, 0.1); o.p("tremolo", 702, [81, 88], 30, -16, sala=0.5, szybko=0.1)
    for i in range(18): o.p("harfa", 712.5 + 0.35 * i, 50 + (0, 3, 4, 7, 9)[i % 5] + 12 * (i // 5), 14, -14, pan=-0.6 + 0.07 * i, sala=0.5, los=0)
    o.nagranie(C + "Suspended Cymbal 1/susCymb1_cresc_2s.wav", 732, -7, koniec=True); o.nagranie(TAL + "susp/susp_hit_softmall_roll2_cresc.wav", 732, -9, 0.4, koniec=True)


def zwarcie(W):  # 744–816: chór śpiewa D E F G i znowu zatrzymuje się o krok przed A
    o = Odcinek(744, 816, 0.006, 1.9, klej=0.6, naz="744 zwarcie", db=2, blask=(5, 8, 1.1)); W.append(o)
    o.huk(744, 1, 38, True); o.kotly(744, 26, 1, -2); o.git(744, (38, 45, 50), 11); o.p("bas", 744, 26, 11, -2); o.chor(744, [50, 57, 62, 69, 74], 12, -7, 127, 0.008); o.blacha(744, [26, 38, 45, 50, 57, 62, 69], 11, -4); o.smyczki(744, [38, 50, 62, 74, 81], 12, -8); o.zestaw_perk(744, "sc"); o.taiko(750, 1, -3, z=7); o.taiko(753, 1, -5, "sredni", 0.3); o.taiko(754.5, 1, -5, "sredni", -0.3)
    for i in range(20):
        f = 756 + 3 * i; m = i % 8 in (0, 3, 6); o.taiko(f, 1 if m else 0.6, -3 if m else -10, "duzy" if m else "maly", 0.35 * (-1) ** i, z=i)
        if i % 2 == 0: o.zestaw_perk(f, "s" if i % 4 == 0 else "w")
        else: o.zestaw_perk(f, "S")
    for f in (756, 780, 792, 804): o.zestaw_perk(f, "c"); o.kotly(f, {756: 38, 780: 43, 792: 45, 804: 46}[f], 1, -5)
    for f, n, d in ((756, 38, 6), (762, 38, 3), (765, 41, 3), (768, 43, 6), (774, 44, 3), (777, 43, 3)): o.git(f, (n, n + 7, n + 12), d - 0.3); o.p("bas", f, n - 12, d, -4); o.p("wiolonczele_s", f, [n, n + 12], d, -7, pan=-0.2, sala=0.25); o.blacha(f, [n, n + 12, n + 19], d - 1, -7, krotko=True)
    for f in (756, 768): o.chor(f, [62, 65, 69, 74], 7, -9, 122, 0.01)
    for f, d, b, a in ((780, 12, 43, (62, 67, 70, 74)), (792, 12, 45, (64, 69, 73, 76)), (804, 6, 46, (65, 70, 74, 77)), (810, 6, 40, (67, 70, 73, 79))):
        for i in range(d // 3): o.git(f + 3 * i, (b, b + 7, b + 12) if i % 2 == 0 else (b, b + 7), 2.7, tlum=i % 2 == 1); o.p("bas", f + 3 * i, b - 12, 2.8, -5)
        o.chor(f, list(a), d, -7, 124, 0.02); o.blacha(f, [b - 12, b, b + 12, a[0], a[3]], d, -7); o.p("skrzypce", f, [a[3] + 12, a[3]], d, -8, pan=0.1, sala=0.3); o.g("smyczki", f, [a[3] + 12, a[2]], d, -12, 118, atak=0.01)
        for i in range(d * 2 // 3): o.p("skrzypce_s", f + 1.5 * i, a[i % 4] + 12, 1.6, -13, pan=-0.4, sala=0.2, los=0)


def brakuje(W):
    o = Odcinek(816, 840, 0.03, 1.4, naz="816 brakuje"); W.append(o)
    o.p("tremolo", 817, [67, 79], 24, -17, sala=0.4, szybko=0.1); o.p("tuba", 817, 33, 7, -4, sala=0.25)
    for f, n in ((825, 38), (828, 37), (831, 36), (834, 34), (837, 33)): o.p("tuba_s", f, n, 2.6, -7, sala=0.2, los=0); o.p("fagot", f, n + 12, 2.6, -12, sala=0.2)


def bieg(W):  # temat rośnie z pizzicato do pełnej orkiestry; zamiast piątej nuty „pof”
    o = Odcinek(840, 864, 0.003, 1.3, klej=0.65, naz="840 bieg", blask=(3, 6, 0.9)); W.append(o)
    for i in range(16): f = 840 + 1.5 * i; o.u("werbel", f, rosnie(f, 840, 863, 0.35, 0.95), rosnie(f, 840, 863, -20, -7) - 3 * (i % 2), 0.05, 0.15)
    for i, (f, n) in enumerate(((840, 69), (846, 74), (852, 76), (858, 77))):
        for j in range(4): o.p("pizz", f + 1.5 * j, n + (0, 12)[j % 2], 1.6, -4, sala=0.2, los=0)
        o.p("skrzypce", f, [n, n + 12], 6, -16 + 3.4 * i, sala=0.3); o.g("smyczki", f, [n, n + 12], 6, -19 + 3.4 * i, 112, atak=0.01)
        if i: o.p("trabki", f, n, 6, -17 + 3.4 * i, sala=0.25); o.p("rogi", f, n - 12, 6, -14 + 2.4 * i, sala=0.3)
        if i > 1: o.git(f, (48, 55, 60), 5.7, 0.8); o.taiko(f, 0.9, -5 + i, z=i); o.taiko(f + 3, 0.8, -7 + i, "sredni")
    for f, b, a in ((840, 34, [46, 53, 58, 62]), (852, 36, [48, 55, 60, 64, 67])): o.smyczki(f, a, 12, -17 if f < 850 else -10, 0.3); o.p("bas", f, b, 11, -9 if f < 850 else -4); o.kotly(f, b + 12 if b < 36 else b, 0.8, -9 if f < 850 else -5)
    o.nagranie(C + "Suspended Cymbal 1/susCymb1_cresc_1.5s.wav", 864, -7, koniec=True)


def gol(W):  # temat na całość: piąta nuta trafia w A dokładnie w gwiazdce (912)
    o = Odcinek(888, 938, 0.12, 2.4, klej=0.6, naz="888 gol", db=1.5, blask=(4, 8, 1.0)); W.append(o); o.huk(888, 1, 34, True)
    for f, d, b, a in ((888, 12, 34, (58, 62, 65, 69)), (900, 12, 36, (60, 64, 67, 72)), (912, 12, 38, (62, 65, 69, 74)), (924, 6, 34, (62, 65, 70, 74)), (930, 6, 36, (64, 67, 72, 76))):
        o.smyczki(f, [b + 12, b + 19, *a], d, -10); o.chor(f, list(a), d, -8, 124, 0.015); o.blacha(f, [b, b + 12, b + 19, a[0]], d, -7); o.p("bas", f, b, d, -2); o.kotly(f, b + 12 if b < 36 else b, 1, -5); o.p("steinway", f, [b, b + 12, a[1] + 12, a[2] + 12, a[3] + 12], d, -12, 1.0, 0.2, 0.2)
        for i in range(d // 6): o.git(f + 6 * i, (b + 12, b + 19, b + 24), 5.7)
    for f, co in ((888, "sc"), (894, "w"), (897, "S"), (900, "sc"), (906, "w"), (909, "1"), (910.5, "2"), (912, "scx"), (915, "S"), (918, "w"), (921, "S"), (924, "sc"), (927, "w"), (930, "w1"), (931.5, "w2"), (933, "w3"), (934.5, "w4")): o.zestaw_perk(f, co)
    for f in (900, 912, 924): o.taiko(f, 1, -3, z=f)
    M = [(888, 69, 6), (894, 74, 6), (900, 76, 6), (906, 77, 6), (912, 81, 18), (930, 79, 6)]; o.lead([(f, n, d, 2 if n == 81 else 0) for f, n, d in M], -7)
    for f, n, d in M: o.p("trabki", f, [n, n - 12], d, -7, sala=0.3); o.p("skrzypce", f, [n, n + 12], d, -7, pan=0.1, sala=0.35); o.g("smyczki", f, n + 12, d, -10, 120, atak=0.01); o.p("rogi", f, n - 12, d, -8, sala=0.3)
    for i in range(12): o.p("skrzypce_s", 912 + 1.5 * i, (74, 77, 81, 86, 81, 77)[i % 6] + (12 if i > 5 else 0), 1.6, -13, pan=-0.4, sala=0.3, los=0)
    o.nagranie(C + "Mark Trees/Legacy/windchimes_fastAsc1.wav", 912, -12, 0.3, 0.4)


def mama(W):  # rozwiązanie: w 984 pierwszy raz w filmie F-dur od samego dołu, a w melodii brakujące A
    o = Odcinek(934, 1033, 0.08, 2.9, naz="936 mama", db=-6, blask=(3, 7, 0.3)); W.append(o)
    AKK = [(936, 12, (34, 41, 50, 57)), (948, 12, (34, 46, 53, 62)), (960, 12, (36, 43, 52, 60)), (972, 12, (36, 43, 53, 58)), (984, 12, (29, 41, 48, 57)), (996, 6, (37, 45, 52, 55)), (1002, 6, (38, 45, 53, 57)), (1008, 6, (34, 46, 53, 57)), (1014, 6, (31, 43, 50, 58)), (1020, 6, (36, 48, 55, 62)), (1026, 7, (38, 50, 54, 60))]
    for f, d, a in AKK:
        gl = f >= 984
        for i, n in enumerate(a): o.p("steinway", f + (1.5 if d > 6 else 1.0) * i, n, d + 5, (-8 if gl else -13), 0.8 if gl else 0.3, -0.12, 0.4, wyl=0.35, los=0.2)
        if d > 6: [o.p("steinway", f + 6 + 1.5 * i, n + 12, 8, -11 if gl else -16, 0.6 if gl else 0.2, 0.1, 0.4, wyl=0.35) for i, n in enumerate((a[2], a[3], a[2] + 12 if a[2] + 12 < 72 else a[2], a[3]))]
    M = [(936, 69, 12), (948, 74, 12), (960, 76, 12), (972, 77, 11), (984, 81, 12), (996, 79, 6), (1002, 77, 6), (1008, 74, 6), (1014, 77, 6), (1020, 79, 6), (1026, 81, 7)]
    for f, n, d in M: o.p("steinway", f, [n, n + 12] if f >= 984 else n, d + 8, -2 if f >= 984 else -6, 0.9 if f >= 984 else 0.5, 0.08, 0.42, wyl=0.35)
    o.linia("solo", [(948, 65, 12, -4), (960, 67, 12, -3), (972, 70, 11, -1)], -14, sala=0.6, sila=0.3, pan=-0.2)
    o.linia("skrzypce", [(f, n, d) for f, n, d in M if f >= 972], -8, sala=0.5, pan=0.12, szybko=0.09); o.linia("skrzypce", [(f, n + 12, d) for f, n, d in M if f >= 984], -12, sala=0.5, pan=-0.2, szybko=0.09); o.linia("solo", [(f, n, d) for f, n, d in M if f >= 984], -13, sala=0.5, sila=1.0)
    o.linia("wiolonczele", [(984, 60, 6), (990, 65, 6), (996, 64, 6), (1002, 62, 6), (1008, 65, 6), (1014, 62, 6), (1020, 64, 6), (1026, 66, 7)], -10, sala=0.45, pan=-0.3, szybko=0.08); o.linia("rogi", [(984, 53, 12), (996, 57, 6), (1002, 57, 6), (1008, 58, 6), (1014, 58, 6), (1020, 60, 6), (1026, 60, 7)], -12, sala=0.5, pan=0.3)
    for f, a, d, v in ((936, [46, 57, 62], 25, -23), (960, [48, 55, 64], 13, -20), (972, [48, 53, 58, 65], 12, -17), (984, [41, 48, 57, 60, 65, 69], 13, -13), (996, [37, 49, 57, 64], 7, -14), (1002, [38, 50, 57, 65], 7, -14), (1008, [34, 46, 58, 62], 7, -13), (1014, [43, 55, 58, 65], 7, -13), (1020, [36, 48, 60, 62, 67], 7, -12), (1026, [38, 50, 60, 66, 69], 8, -11)): o.smyczki(f, a, d, v, 0.5, 0.14 if f < 984 else 0.08)
    o.g("kontrabas", 984, 29, 13, -9, 96, atak=0.05, sala=0.3); o.nagranie(C + "Suspended Cymbal 1/susCymb1_cresc_1.5s.wav", 984, -21, koniec=True); o.nagranie(C + "Suspended Cymbal 1/susCymb1_hit_mp1.wav", 984, -21, dl=1.5, wyl=1.0); o.kotly(984, 41, 0.6, -15)
    for i in range(14): o.p("harfa", 978 + 0.43 * i, (53, 55, 57, 60, 62, 65, 67, 69, 72, 74, 77, 79, 81, 84)[i], 14, -16, pan=-0.5 + 0.07 * i, sala=0.5, los=0)
    o.nagranie(C + "Suspended Cymbal 1/susCymb1_cresc_1.5s.wav", 1032, -9, koniec=True)


def triumf(W):  # o ton wyżej: G-dur; uderzenia w 1032, 1044 i 1056
    o = Odcinek(1032, 1081, 0.05, 2.0, klej=0.6, naz="1032 triumf", db=1, blask=(3, 7, 1.0)); W.append(o); o.huk(1032, 0, 36); o.huk(1044, -1, 38); o.huk(1056, 0, 31, True)
    for f, d, b, a in ((1032, 12, 36, (60, 64, 67, 71)), (1044, 12, 38, (62, 66, 69, 74)), (1056, 18, 31, (62, 67, 71, 74))):
        o.smyczki(f, [b + 12, b + 19, *a], d, -10); o.chor(f, list(a), d, -9, 124, 0.015); o.blacha(f, [b, b + 12, b + 19, a[0]], d, -7); o.p("bas", f, b, d, -2); o.p("steinway", f, [b, b + 12, a[1] + 12, a[2] + 12, a[3] + 12], d, -11, 1.0, 0.2, 0.2)
        for i in range(d // 6): o.git(f + 6 * i, (b + 12, b + 19, b + 24), 5.7)
    for f, co in ((1032, "sc"), (1038, "w"), (1041, "s"), (1044, "scx"), (1050, "w"), (1053, "1"), (1054.5, "2"), (1056, "scx"), (1062, "w"), (1065, "s"), (1068, "w"), (1071, "w1"), (1072.5, "w2"), (1074, "scx")): o.zestaw_perk(f, co)
    M = [(1032, 71, 6), (1038, 76, 6), (1044, 78, 6), (1050, 79, 6), (1056, 83, 17), (1074, 83, 4)]; o.lead([(f, n, d, 2 if d > 9 else 0) for f, n, d in M], -7)
    for f, n, d in M: o.p("trabki", f, [n, n - 12], d, -7, sala=0.3); o.p("skrzypce", f, [n, n + 12], d, -7, pan=0.1, sala=0.35); o.g("smyczki", f, n + 12, d, -10, 120, atak=0.01); o.p("rogi", f, n - 12, d, -8, sala=0.3)
    o.git(1074, (43, 50, 55), 5); o.blacha(1074, [31, 43, 50, 62, 67], 4, -6, krotko=True); o.p("bas", 1074, 31, 4, -2); o.chor(1074, [62, 67, 71, 74], 4, -9, 124, 0.01)
    for i in range(16): o.p("harfa", 1056 + 0.75 * i, 55 + (0, 4, 7)[i % 3] + 12 * (i // 3), 10, -14, pan=-0.6 + 0.08 * i, sala=0.4, los=0)


def slodko(W):  # 1080–1128: przesłodzone zakończenie, tu wolno brzmieć jak zabawka
    o = Odcinek(1080, 1128, 0.02, 0.9, klej=0.6, naz="1080 kawaii", db=2); W.append(o)
    for i, (b, a) in enumerate(((48, (64, 67, 71)), (50, (66, 69, 74)), (47, (62, 66, 71)), (52, (64, 67, 71)))):
        f = 1080 + 12 * i; o.g("syntbas", f, b - 12, 4, -21, 112); o.g("syntbas", f + 6, b, 3, -23, 108); o.g("syntbas", f + 9, b - 12, 2.4, -24, 104)
        for j in (3, 6, 9): o.g("ep", f + j, a, 2.4, -9, 112, 0.1, 0.15); o.g("kwadrat", f + j, a, 1.6, -19, 90, -0.2, 0.1)
        o.g("elektro", f, 36, 4, -2, 124, 0, 0.02); o.g("elektro", f + 6, 39, 4, -5, 122, 0, 0.12); o.g("elektro", f + 6, 38, 3, -10, 110); o.nagranie(C + "Tambourine 1/Tamb1_Hit_v2_rr1_Mid.wav", f + 6, -14, 0.3, 0.1, dl=0.2)
        for j in range(8): o.g("elektro", f + 1.5 * j, 42, 1.2, -19 - 3 * (j % 2), 90, 0.3, 0.02)
        for j in range(8): n = a[(0, 1, 2, 1)[j % 4]] + (24 if j < 4 else 36); o.p("glock", f + 1.5 * j, n if n < 103 else n - 12, 3, -15, pan=0.45 * (-1) ** j, sala=0.25, los=0)
    M = [(1080, 71, 3), (1083, 76, 3), (1086, 78, 3), (1089, 79, 3), (1092, 83, 6), (1098, 81, 3), (1101, 79, 3), (1104, 78, 3), (1107, 79, 3), (1110, 81, 3), (1113, 78, 3), (1116, 79, 6), (1122, 83, 2), (1124, 86, 2), (1126, 91, 1.8)]
    for f, n, d in M:
        w = lambda t: 22 * math.sin(2 * math.pi * 6 * t) * min(1, t * 6); o.g("kwadrat", f, n, d * 0.9, -9, 112, -0.08, 0.15, ton=w); o.g("kwadrat", f, n + 12, d * 0.9, -14, 104, 0.12, 0.15, ton=lambda t: 9 + w(t)); o.g("szkatulka", f, n + 12, d + 4, -7, 112, 0.05, 0.25); o.g("ksylofon", f, n, 2, -12, 108, 0.1, 0.1)
    for f in (1080, 1092, 1104, 1116): o.nagranie(C + "Finger Cymbals/Fing_Cymb.wav", f, -17, 0.4, 0.3, dl=0.4)


def pytanie(W):  # pytanie bez odpowiedzi; 1158 mroczny bęben; od 1182 tylko wiatr
    o = Odcinek(1127, 1196, 0.45, 2.7, naz="1128 pytanie"); W.append(o)
    for i, n in enumerate(T[:4]): o.p("steinway", 1128 + 6 * i, n, 24 if i < 3 else 22, -12, 0.4, 0.05, 0.6, wyl=0.5, los=0.2)
    for i, n in enumerate((34, 41, 50)): o.p("steinway", 1128 + i, n, 28, -21, 0.2, -0.1, 0.55, wyl=0.5)
    o.smyczki(1134, [46, 53, 62], 22, -26, 0.6, 0.2)
    o.taiko(1158, 1, -3, z=5, sala=0.6); o.kotly(1158, 26, 1, -4); o.nagranie(C + "Gong 1/gong_mf.wav", 1158, -13, dl=1.0, wyl=0.7); o.blacha(1158, [26, 38, 39, 45], 9, -9); o.chor(1158, [38, 50, 51, 57], 10, -13, 108, 0.02, 0.7); o.p("wiolonczele", 1158, [38, 39], 14, -14, sala=0.5, wyl=0.5)
    for f, d in ((1168, 0), (1171, -5)): o.wlej(serce(), f, -8 + d, 0, 0.2, "perkusja")


CZESCI = [pustka, groza, zart, lapa, tytul, atak, dzwonek, hymn, sen, golab, przed_burza, technika, zwarcie, brakuje, bieg, gol, mama, triumf, slodko, pytanie]


def obwiednia_wiatru():
    k = [(0, 1), (48, 0.9), (70, 1.3), (73, 0), (204, 0), (212, 0.35), (264, 0.3), (286, 0.3), (289, 1.0), (311, 0.7), (313, 0), (395, 0), (410, 0.22), (419, 0), (540, 0), (550, 0.22), (563, 0), (599, 0), (601, 0.5), (636, 0.3), (640, 0), (936, 0), (944, 0.12), (978, 0.08), (984, 0), (1128, 0), (1136, 0.2), (1158, 0.4), (1182, 0.8), (1200, 1)]
    return np.interp(np.arange(N), [P(a) for a, _ in k], [b for _, b in k])


KATALOG = os.path.join(OD.DOM, "dzwiek", "czesci")


def odcisk(c):  # zmienia się, gdy zmieni się zapis tej części, gracz albo instrumenty
    t = open(os.path.join(TU, "muzyka.py"), encoding="utf-8").read(); return hashlib.sha1((t[:t.index("# ------------------------------------------------------------------ części")] + inspect.getsource(muzyka_instrumenty) + inspect.getsource(c) + repr((HYMN, MEL, MEL2))).encode()).hexdigest()[:12]


def licz(nazwa):  # jedna część → plik z dźwiękiem, początkiem i bilansem grup
    global RND
    ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000) if os.name == "nt" else None
    c = globals()[nazwa]; RND = np.random.default_rng(zlib.crc32(nazwa.encode())); W, B = [], {}; c(W); y = W[0].gotowe(B); os.makedirs(KATALOG, exist_ok=True)
    for p in glob.glob(os.path.join(KATALOG, nazwa + "_*.npy")): os.remove(p)
    p = os.path.join(KATALOG, nazwa + "_" + odcisk(c)); json.dump([W[0].p0, B], open(p + ".json", "w", encoding="utf-8")); np.save(p + ".npy", y.astype(np.float32)); zapisz_analize(); return nazwa


def main(bilans=False):
    brak = [c.__name__ for c in CZESCI if not os.path.exists(os.path.join(KATALOG, c.__name__ + "_" + odcisk(c) + ".npy"))]; print("do policzenia:", " ".join(brak) or "nic")
    if len(brak) > 1:
        with ProcessPoolExecutor(2) as e: [print(n, end=" ", flush=True) for n in e.map(licz, brak)]
    elif brak: licz(brak[0])
    m = wiatr() * obwiednia_wiatru()[:, None] * 10 ** (-13 / 20); B = {}
    for c in CZESCI: p = os.path.join(KATALOG, c.__name__ + "_" + odcisk(c)); p0, b = json.load(open(p + ".json", encoding="utf-8")); B.update(b); y = np.load(p + ".npy"); m[p0:p0 + len(y)] += y
    np.save(os.path.join(OD.DOM, "dzwiek", "muzyka_surowa.npy"), m.astype(np.float32))
    e = uniform_filter1d((kwaga(m) ** 2).sum(1), R // 10); print("\nmuzyka: szczyt %.2f; głośność co pół sekundy:" % np.abs(m).max(), " ".join("%d:%.0f" % (f, -0.691 + 10 * math.log10(e[min(N - 1, P(f + 7))] + 1e-9)) for f in range(0, S.N, 15)))
    if bilans:
        for k, g in B.items(): print("%-14s" % k, "  ".join("%s %.0f" % x for x in sorted(g.items(), key=lambda x: -x[1])))


if __name__ == "__main__":
    main("bilans" in sys.argv)
