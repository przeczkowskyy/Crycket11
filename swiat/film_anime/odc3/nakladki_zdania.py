# -*- coding: utf-8 -*-
"""Odcinek 3: trzy zdania, które niosą film, mają własny rysunek. „…ALONE.”: małe, rzadko rozstawione litery i nic więcej. „TWO… IS A TEAM.”: jeden wiersz, który dopełnia się po pauzie, a pod nim dwa pociągnięcia pędzla, pomarańczowe i złote, schodzą się w jedną kreskę. „IT'S TIMES TWO!”: największe w filmie, pismo urzędnika zrywa się z maszyny i robi się złote.
Klatki słów pochodzą z ../nakladki_rozmowa.py, więc idą za głosem tak samo jak zwykłe napisy. Tu są też wyjątki od zwykłych napisów."""
import numpy as np
import nakladki_pismo as P
import nakladki_tusz as T
import scenariusz as SC
from nakladki_pismo import BIEL, TUSZ, pam, wklej
from nakladki_os import drganie, gladko, glosno, wali, zwalnia
from nakladki_rozmowa import OSOBNE, PISMO, WYJATKI, _poswiata, _st, osobno
from nakladki_serial import samotnie, slowa, wklej_slowo
from nakladki_wspolne import japonski, skup
POM, ZLO = (255, 134, 40), (255, 200, 62)  # barwa kotka, barwa małego
P.STYLE.update({"z_bialy": _st(BIEL, (255, 240, 226), [(0.130, TUSZ)], 0.12),
                "z_pom": _st((255, 176, 92), (255, 120, 30), [(0.035, BIEL), (0.135, TUSZ)], 0.12), "z_zlo": _st((255, 232, 120), (255, 186, 44), [(0.035, BIEL), (0.135, TUSZ)], 0.12),
                "z_druk": _st((250, 250, 246), (232, 234, 240), [(0.130, TUSZ)], 1.1, 0.010, 0.4, 0.030), "z_razy": dict(_st((255, 240, 140), (255, 178, 36), [(0.022, BIEL), (0.085, TUSZ)], 0.9, 0.012, 1.0, 0.046), spod=0.085)})
WYJATKI.update({
    "g09": dict(styl={"IN.": "r_zielony"}, plansze=False),  # sześć zielonych łapek
    "g28": dict(zostaje=99), "g31": dict(zostaje=20, plansze=False),
    "g44": dict(do=SC.ZD["pytanie"]),  # dalej mówi już pytanie do widza (nakladki_koniec.py)
    "g39": dict(do=SC.ZD["mnozy"]),  # stoi do samego cięcia
})
OSOBNE["g40"] = lambda k, w: None  # „APPROVED” mówi sama pieczątka


# ------------------------------------------------------------------ „…ALONE.”
@osobno("g28")
def sam(k, w):  # litery zostają do końca sceny
    q = slowa(w)[0]; samotnie(k, w, q, "...ALONE."); e = k.f - q["f"]
    if e >= 0: wklej(k.ob, japonski(w["jp"], "mincho", 32, "poziom", 99), 500, 1288, kryje=gladko((e - 2) / 12) * k.wyj(w["do"], 5))


# ------------------------------------------------------------------ „TWO… IS A TEAM.”
@pam
def _przejscie(tekst, n, h, a, b, sw):  # to samo słowo w dwóch barwach: z lewej barwa a, z prawej b
    q, r = (P.slowo(tekst, n, h, s, 3, 0.0, sw) for s in (a, b)); t = np.linspace(-0.25, 1.25, q[1].shape[1], dtype=np.float32).clip(0, 1)[None, :, None]; return q[0], (q[1] * (1 - t) + r[1] * t).astype(np.uint8), *q[2:]


@pam
def _kreska(lewa):  # pociągnięcie pod zdaniem, od brzegu do środka: razem układają się w lekki uśmiech
    x = [84, 200, 350, 470, 528] if lewa else [916, 800, 650, 530, 472]; return T.pociagniecie(tuple(zip(x, [1380, 1391, 1400, 1404, 1404], [9, 19, 23, 21, 12])), 5 if lewa else 11, 0.42, 0.5, 0.5)


@osobno("g31")
def razem(k, w):
    s = slowa(w); n, sw = PISMO["kotek"]; hh = [94, 78, 78, 94]; m = [P.szer_slowa(q["t"], n, h, sw) for q, h in zip(s, hh)]; odst = 24; z = min(1, 862 / (sum(m) + odst * 3)); x = 500 - (sum(m) + odst * 3) * z / 2; kr = k.wyj(w["do"], 4); wa = ([], [], [])
    zejscie = s[3]["f"] + 3  # klatka, w której kreski się spotykają
    for lewa, od in ((True, s[0]["f"]), (False, s[1]["f"])):
        t = 0.55 * zwalnia((k.f - od + 1) / 12) + 0.45 * gladko((k.f - zejscie + 7) / 9) if k.f >= od else 0
        if t <= 0: continue
        a, tt, x0, y0 = _kreska(lewa); a = T.odslon(a, tt, t); b = P.zapas(a, 9); wklej(k.ob, P.zloz([(P.obwodka(b, 6), TUSZ), (b, POM if lewa else ZLO)]), x0 - 9, y0 - 9, kryje=kr, trzymaj=(0, 0))
    for i, (q, h, c) in enumerate(zip(s, hh, m)):
        h = round(h * z); c *= z; e = k.f - q["f"]; st = ("z_pom", "z_bialy", "z_bialy", "z_zlo")[i]
        if e >= 0:
            u = zwalnia((e + 1) / 6, 2); o, l, dx, dy, sz = _przejscie(q["t"], n, h, "z_pom", "z_zlo", sw) if i == 3 else P.slowo(q["t"], n, h, st, 3, 0.0, sw); g, gx, gy = _poswiata(q["t"], n, h, st, sw)
            for j, (d, a, b) in enumerate(((g, gx, gy), (o, dx, dy), (l, dx, dy))): wa[j].append((d, a, b, sz, h, x + c / 2, 1352 + 10 * (1 - u), 1 + (0.10 * (1 - u) if i in (0, 3) else 0), min(1.0, (e + 1) / 4) * kr))
        x += c + odst * z
    for r in wa:
        for q in r: wklej_slowo(k, *q)
    wklej(k.ob, japonski(w["jp"], "mincho", 42, "poziom", sum(f <= k.f for f in w["jk"]), 0.62), 500, 1226, kryje=kr)


# ------------------------------------------------------------------ „IT'S TIMES TWO!”
@osobno("g39")
def razy_dwa(k, w):  # „IT'S” jeszcze pisze maszyna, „TIMES” wyrywa się z wiersza, „TWO!” uderza razem z łapami o ladę
    s = slowa(w); n, sw = PISMO["urzednik"]; e = k.f - s[2]["f"]; kon = w["do"]; kr = k.wyj(kon, 4); r = max(0, 5 - (kon - k.f)) * 0.05 if kon not in SC.ZD.values() else 0; gl = glosno("g39", k.f) or 0.5
    if 0 <= e and k.scena == "waga2": skup(k, 500, 760, 420, 560, 90, 0.016, BIEL, 0.55 * max(0.0, 1 - e / 16), za=True)
    wa = []; dr = drganie(e, 9, 3) if e >= 0 else (0, 0); a = P.szer_slowa("IT'S", n, 86, sw); b = P.szer_slowa("TIMES", n, 108, sw); c = P.szer_slowa("TWO!", n, 204, sw); x = 500 - (a + b + 34) / 2
    for i, (t, h, X, Y, sz, st) in enumerate((("IT'S", 86, x + a / 2, 1146, a, "z_druk"), ("TIMES", 108, x + a + 34 + b / 2, 1146, b, "z_razy"), ("TWO!", 204, 490, 1404, c, "z_razy"))):
        q = k.f - s[i]["f"]
        if q < 0: continue
        if i == 0: t = t[:1 + q]
        o, l, dx, dy, _ = P.slowo(t, n, h, st, 3 + (k.f // 3 % 3 if i == 2 else 0), 0.0, sw); g, gx, gy = _poswiata(t, n, h, st, sw); z = (1.0, wali(q, 0.30), wali(q, 0.42) * (1 + 0.035 * gl))[i] * (1 + r)
        wa.append([(d, u, v, sz, h, X + dr[0] * (i == 2), Y + dr[1] * (i == 2), z, kr * (1 if i == 0 else min(1.0, (q + 1) / 2))) for d, u, v in ((g, gx, gy), (o, dx, dy), (l, dx, dy))])
    for j in range(3):
        for q in wa: wklej_slowo(k, *q[j])
    wklej(k.ob, japonski(w["jp"], "mincho", 46, "poziom", sum(f <= k.f for f in w["jk"]), 0.62), 500, 1000, kryje=kr)
