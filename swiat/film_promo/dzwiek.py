# -*- coding: utf-8 -*-
"""Miks filmu: muzyka pod spodem i nasze nagrania ustawione co do klatki.  PYTHONUTF8=1 python -B swiat/film_promo/dzwiek.py  → robocze/film_promo/dzwiek/miks.wav (szczyt −2 dBFS)
Nagrania: swiat/strzaly_dzwiek/oryginaly i podglad (nazwy „gra_…”); muzyka: robocze/film_promo/dzwiek/muzyka.wav, równo 150 uderzeń na minutę."""
import os, sys
import numpy as np
from scipy.io import wavfile
from scipy.signal import resample_poly, butter, sosfilt
from scipy.ndimage import minimum_filter1d, uniform_filter1d
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path.insert(0, TU)
import plan  # noqa: E402
Z = os.path.join(KOR, "swiat", "strzaly_dzwiek")
D = os.path.join(KOR, "robocze", "film_promo", "dzwiek")
R, KL = 48000, plan.KL
GS = "glos_strzelca_runda5"


def d(sc, f, plik, db=-8, od=0.0, dl=None, pan=0.0, we=0.004, wy=0.12, tempo=1.0, dol=0, gora=0, glos=False):
    """scena, klatka sceny (może być ułamkowa), nagranie, głośność szczytu, początek i długość wycinka w s, tempo (z tonem), dol/gora: odcięcie w Hz"""
    return dict(t=(plan.START[sc] + f) / KL, plik=plik, db=db, od=od, dl=dl, pan=pan, we=we, wy=wy, tempo=tempo, dol=dol, gora=gora, glos=glos)


KRAINY = [k for k in plan.KOLEJ if k.startswith("kraina_")]
LISTA = [
    # hak: oko w głębinie, kopnięcie, piłka w obiektyw
    d("hak", 0, "syn_dziura", -7, dl=1.5, we=0.02, wy=0.3), d("hak", 0, "syn_mrok", -6), d("hak", 1, "zwierzeta_cztery", -9, od=4.8, dl=1.5, wy=0.5, tempo=0.8, gora=1800),
    d("hak", 14, "syn_serce", -5), d("hak", 21, "syn_serce", -4), d("hak", 27.5, "miau", -9, tempo=0.9),
    d("hak", 30, "kopniecie", -2), d("hak", 30, "sonic_ladowanie", -7, dl=0.6, wy=0.3), d("hak", 32, "sonic_przelot", -5, dl=0.55, wy=0.05), d("hak", 45, "siatka", -9, dl=0.3),
    # bieg
    d("bieg", 0, "pociag_przelot", -9, od=0.58, dl=0.42, tempo=2.2, wy=0.1), d("bieg", 0, "tlum_szum", -15, dl=3.2, we=0.05, wy=0.3), d("bieg", 4, "syn_koty_hej", -12, pan=0.3),
    *[d("bieg", 1 + 3.65 * i, "krok", -11, tempo=1.0 + 0.06 * (i % 2), pan=0.12 * (-1) ** i) for i in range(10)], *[d("bieg", 3 + 7.3 * i, "pop", -14, tempo=0.8) for i in range(5)],
    d("bieg", 31, "syn_bonk", -10, tempo=1.7), d("bieg", 43, "wstawka_wjazd", -7, dl=0.6), d("bieg", 45, "nitka_lot", -7, od=0.2, dl=0.8, tempo=1.2), d("bieg", 58, "sonic_przelot", -9, dl=0.4),
    d("bieg", 66, "br_upadek", -8), d("bieg", 70, "syn_bonk", -8), d("bieg", 71, "syn_koty_jek", -14, dl=0.7), d("bieg", 74, "miau", -5), *[d("bieg", 76 + 3.65 * i, "krok", -11) for i in range(5)],
    *[d("bieg", 14 + 12 * i, n, -10) for i, n in enumerate(("syn_plim", "syn_awans2", "syn_awans3"))],
    d("bieg", 86, "sonic_wyciszenie", -10, od=0.6, dl=0.36, we=0.2, wy=0.02),
    # Mecha Meow
    d("mecha", 0, "robot_sklada", -7, dl=1.6), d("mecha", 0, "skala_klap", -8, dl=0.4), d("mecha", 6, "czas_zatrzask", -6), d("mecha", 12, "karton_uderzenie", -4, tempo=0.8), d("mecha", 12, "czas_zatrzask", -4, tempo=0.8),
    d("mecha", 1, GS, -1.5, od=13.33, dl=1.08, wy=0.05, glos=True), d("mecha", 14, "miau_b", -8, od=0.55, dl=0.7, tempo=0.62), d("mecha", 36, "kopniecie", -2), d("mecha", 36, "br_uderzenie", -5, dl=0.6, tempo=0.9), d("mecha", 37, "sonic_przelot", -7, dl=0.5),
    d("mecha", 48, "syn_serwo", -8), d("mecha", 50, "lod_wiatr", -10, od=0.3, dl=0.35, we=0.1), d("mecha", 60, "lapa_uderzenie", -1.5, dl=1.4, wy=0.6), d("mecha", 60, "katana", -10, dl=0.5), d("mecha", 60, "br_zderzenie", -5),
    d("mecha", 72, "supernowa", -5, dl=1.0, wy=0.5), d("mecha", 72, "siatka", -8), d("mecha", 72, "tlum_ryk", -10, dl=1.0, wy=0.25), d("mecha", 84, "lapa_wybuch", -4, dl=0.6), d("mecha", 88, "lapa_ryk", -9, tempo=0.75, dl=0.35),
    # Moonfall Howl
    d("ksiezyc", 0, GS, -1.5, od=15.46, dl=1.46, wy=0.05, glos=True), d("ksiezyc", 0, "syn_dziura", -9, dl=1.6, wy=0.4), d("ksiezyc", 12, "zwierzeta_cztery", -4, od=0.085, dl=1.6, wy=0.4), d("ksiezyc", 30, "skala_rozpad", -7, dl=0.7, wy=0.3),
    d("ksiezyc", 36, "kopniecie", -2), d("ksiezyc", 36, "lod_meteor", -8, dl=0.5), d("ksiezyc", 48, "sonic_wyciszenie", -12, dl=0.38, we=0.1, wy=0.04), d("ksiezyc", 60, "fala_uderzenie", -2, dl=1.4, tempo=0.8, wy=0.7),
    d("ksiezyc", 60, "gra_lomot3", -1.5, dl=1.4, wy=0.6), d("ksiezyc", 61, "skala_rozpad", -4, dl=1.2, wy=0.5), d("ksiezyc", 72, "tlum_ryk", -11, dl=0.9, wy=0.2),
    # Abyss Breaker
    d("otchlan", 0, GS, -1.5, od=20.975, dl=1.415, wy=0.05, glos=True), d("otchlan", 0, "fala_napor", -13, dl=0.6, we=0.1), d("otchlan", 8, "tusz_chlust", -5, dl=1.0, wy=0.4), d("otchlan", 30, "fala_uderzenie", -3, dl=0.5), d("otchlan", 36, "lapa_uderzenie", -3, dl=0.8, wy=0.4),
    d("otchlan", 36, "fala_peka", -7, dl=1.1, wy=0.5), d("otchlan", 47, "zwierzeta_cztery", -3, od=4.8, dl=1.5, wy=0.4), d("otchlan", 48, "tlum_ryk", -11, dl=0.9, wy=0.2), d("otchlan", 48, "syn_harfa", -12, dl=0.9, wy=0.3),
    # Genesis Paw
    d("geneza", 0, "syn_chor", -11, dl=1.7, we=0.2, wy=0.4), d("geneza", 3, GS, -1.5, od=26.91, dl=1.29, wy=0.05, glos=True), d("geneza", 13, "syn_plim", -12), d("geneza", 36, "lapa_wpada", -4), d("geneza", 36, "karton_uderzenie", -9, tempo=0.6),
    d("geneza", 48, "skala_tarcie", -14, dl=0.2), d("geneza", 52, "wrota_trzask", -2, dl=1.0, wy=0.5), d("geneza", 52, "lapa_uderzenie", -5, dl=0.8, wy=0.4), d("geneza", 60, "syn_chor_jasny", -4, dl=1.6, wy=0.35), d("geneza", 60, "supernowa", -7, dl=1.4, wy=0.4),
    d("geneza", 60, "gra_trybuny_gol", -7, dl=1.5, wy=0.3), d("geneza", 74, "miau_b", -8, dl=0.8, wy=0.2, tempo=0.7),
    # kapsuła
    d("kapsula", 0, "gra_laduje", -7), d("kapsula", 2, "karton_uderzenie", -7), d("kapsula", 6, "gra_macha", -9), d("kapsula", 15, "gra_otwarcie", -3), d("kapsula", 15, "karton_rozpad", -7, dl=0.5, wy=0.2), d("kapsula", 25, "pop", -5),
    d("kapsula", 25, "zwierzeta_cztery", -12, od=10.0, dl=0.35, tempo=1.8), d("kapsula", 30, "syn_plim", -7), d("kapsula", 29, "br_dzwonek", -11),
    *[d("kapsula", f - 6, "gra_rosnie", -9, tempo=t) for f, t in ((36, 1.3), (54, 1.15), (72, 1.0), (96, 0.85))],
    d("kapsula", 36, "gra_awans2", -5), d("kapsula", 36, "gra_lomot1", -4, dl=0.7), d("kapsula", 54, "gra_awans3", -5), d("kapsula", 54, "gra_lomot1", -3, dl=0.7, tempo=0.9), d("kapsula", 72, "gra_awans4", -4), d("kapsula", 72, "gra_lomot2", -2, dl=0.9, wy=0.4),
    d("kapsula", 96, "gra_awans5", -4), d("kapsula", 96, "gra_lomot3", -1.5, dl=1.2, wy=0.5), d("kapsula", 96, "gra_trybuny_gol", -9, dl=1.0, wy=0.3), d("kapsula", 102, "gra_wariant", -7, dl=0.8),
    # krainy: świst na każde cięcie, trybuny pod spodem
    d(KRAINY[0], 0, "tlum_szum", -9, dl=3.7, we=0.05, wy=0.2), d(KRAINY[0], 6, "syn_koty_doping", -12, dl=3.2, we=0.1, wy=0.3), *[d(k, -1, "wstawka_wjazd", -7, dl=0.4, wy=0.15, tempo=1.0 + 0.05 * i, pan=0.35 * (-1) ** i) for i, k in enumerate(KRAINY)],
    # zagroda
    d("zagroda", 0, "ptaszki", -13), d("zagroda", 2, "br_monety", -5, dl=1.6, wy=0.4), d("zagroda", 0, "miau", -7), d("zagroda", 12, "syn_dzyn", -9), d("zagroda", 24, "syn_dzyn", -9, tempo=1.12), d("zagroda", 36, "syn_dzyn", -9, tempo=1.26), d("zagroda", 18, "mruk", -10),
    # finał
    d("final", 1, "syn_upadek", -13, od=0.6, dl=0.35, we=0.1), *[d("final", 9 + 1.3 * i, "pop", -9 - (i % 3), tempo=1.3 - 0.07 * i, pan=0.3 * (-1) ** i) for i in range(6)], d("final", 12, "gra_lomot2", -3, dl=1.0, wy=0.4), d("final", 12, "syn_koty_hej", -8),
    *[d("final", f, "br_uderzenie", -5, dl=0.45, tempo=1.1, wy=0.2) for f in (24, 36, 48)], *[d("final", f, n, -8) for f, n in ((24, "syn_awans2"), (36, "syn_awans3"), (48, "syn_awans4"))], d("final", 60, "syn_harfa", -8, dl=1.2, wy=0.4), d("final", 60, "syn_dzyn", -9),
    d("final", 48, "tlum_szum", -15, dl=2.2, we=0.5, wy=0.5), d("final", 84, "gra_trybuny_gol", -7, dl=1.2, wy=0.75), d("final", 84, "gra_lomot2", -3, dl=0.9, wy=0.4), d("final", 85, "miau", -3), d("final", 97, "syn_plim", -14),
]


# te nagrania uderzają w chwili podanej na liście: rozbieg jest skracany do 0,1 s i gra przed nią; reszta (szumy, chóry, okrzyki) po prostu się wtedy zaczyna
BIJE = ("kopniecie", "siatka", "miau", "sonic_ladowanie", "czas_zatrzask", "karton_", "lapa_u", "lapa_w", "gra_awans", "gra_lomot", "gra_otwarcie", "gra_trybuny", "syn_awans", "syn_bonk", "syn_koty_hej", "br_", "tlum_ryk", "fala_uderzenie", "wrota_trzask", "katana", "supernova", "skala_klap", "skala_rozpad", "kot", "mruk")
MNIEJ_MUZYKI = [("hak", 0, 28, 0.7), ("ksiezyc", 49, 60, 0.18), ("kapsula", 7, 15, 0.25), ("bieg", 90, 96, 0.5)]  # cisza przed uderzeniem: scena, od, do, ile zostaje


def wez(n):
    r, a = wavfile.read(os.path.join(Z, "podglad" if n.startswith("gra_") else "oryginaly", n + ".wav"))
    a = a.astype(np.float64) / (np.iinfo(a.dtype).max if a.dtype.kind == "i" else 1)
    a = a[:, None] if a.ndim == 1 else a
    a = np.repeat(a, 2, 1) if a.shape[1] == 1 else a[:, :2]
    if r != R:
        g = np.gcd(r, R); a = resample_poly(a, R // g, r // g)
    return a


def main():
    N = round(plan.RAZEM / KL * R)
    ef, gl = np.zeros((N, 2)), np.zeros((N, 2))
    mam = {}
    for x in LISTA:
        a = mam.setdefault(x["plik"], None) if x["plik"] in mam else mam.setdefault(x["plik"], wez(x["plik"]))
        a = a[int(x["od"] * R):]
        przed = 0
        if x["plik"].startswith(BIJE):
            e = abs(a[:int((x["dl"] or 9) * R)]).max(1)
            k = int(np.argmax(e > 0.4 * e.max())); przed = min(k, int(0.1 * R * x["tempo"])); a = a[k - przed:]
        if x["tempo"] != 1:
            i = np.arange(0, len(a) - 1, x["tempo"]); a = np.stack([np.interp(i, np.arange(len(a)), a[:, k]) for k in (0, 1)], 1)
        if x["dl"]:
            a = a[:int(x["dl"] * R + przed / x["tempo"])]
        a = a.copy()
        if x["gora"]:
            a = sosfilt(butter(4, x["gora"], "low", fs=R, output="sos"), a, axis=0)
        n1, n2 = min(len(a), max(1, int(x["we"] * R))), min(len(a), max(1, int(x["wy"] * R)))
        a[:n1] *= np.linspace(0, 1, n1)[:, None]; a[-n2:] *= np.linspace(1, 0, n2)[:, None] ** 1.5
        a *= 10 ** (x["db"] / 20) / max(1e-6, abs(a).max())
        a *= [min(1, 1 - x["pan"]), min(1, 1 + x["pan"])]
        p = int(x["t"] * R - przed / x["tempo"])
        if p < 0:
            a = a[-p:]; p = 0
        a = a[:max(0, N - p)]
        (gl if x["glos"] else ef)[p:p + len(a)] += a
    m = wez_muzyke(N)
    ob = lambda s, ms: uniform_filter1d(abs(s).max(1), int(ms * R / 1000))
    pod = 1 - 0.55 * np.clip(uniform_filter1d(ob(gl, 60), int(0.12 * R)) / 0.10, 0, 1)  # pod okrzykiem muzyka schodzi o ok. 7 dB
    pod2 = 1 - 0.38 * np.clip(uniform_filter1d(ob(ef, 40), int(0.10 * R)) / 0.30, 0, 1)  # pod mocnym uderzeniem o ok. 4 dB
    ef *= (1 - 0.35 * np.clip(uniform_filter1d(ob(gl, 60), int(0.12 * R)) / 0.10, 0, 1))[:, None]
    for sc, od, do, ile in MNIEJ_MUZYKI:
        a, b = (int((plan.START[sc] + f) / KL * R) for f in (od, do))
        k = int(0.05 * R); w = np.ones(N); w[a:b] = ile; m *= uniform_filter1d(w, k)[:, None]
    s = m * (0.56 * np.minimum(pod, pod2))[:, None] + 0.62 * ef + 0.80 * gl
    s *= 1.12
    # ogranicznik: wzmocnienie liczone 4 ms naprzód, szczyt −2 dBFS
    prog = 10 ** (-2 / 20)
    w = np.minimum(1, prog / np.maximum(abs(s).max(1), 1e-9))
    k = int(0.004 * R)
    w = uniform_filter1d(minimum_filter1d(w, 2 * k + 1), k)
    s = np.clip(s * w[:, None], -prog, prog)
    wavfile.write(os.path.join(D, "miks.wav"), R, (s * 32767).astype(np.int16))
    print("miks: %.2f s, szczyt %.2f dBFS, średnio %.1f dB, ogranicznik najwyżej %.1f dB" % (N / R, 20 * np.log10(abs(s).max()), 20 * np.log10(np.sqrt((s**2).mean())), 20 * np.log10(w.min())))


def wez_muzyke(N):
    r, a = wavfile.read(os.path.join(D, "muzyka.wav"))
    a = a.astype(np.float64) / 32768
    a = a[int(0.013 * r):][:N]  # pierwsze uderzenie w klatce 0
    a = np.pad(a, ((0, N - len(a)), (0, 0)))
    n = int(0.25 * R); a[-n:] *= np.linspace(1, 0, n)[:, None]
    return a


if __name__ == "__main__":
    main()
