# -*- coding: utf-8 -*-
"""Odcinek 4: wyjątki od zwykłych napisów rozmów i trzy zdania z własnym rysunkiem. „…WHEN I WAS ALONE.”: ostatnie słowo wygląda dokładnie tak jak „…ALONE.” z odcinka 3. „SHUT. …NINE–TAIL GATE.”: rozkaz, a po nim sama nazwa obrony, złota jak na tabliczce. „TWO–ONE!!”: największe w filmie, „TWO” złote jak dwójka na tablicy.
Klatki słów pochodzą z ../nakladki_rozmowa.py, więc idą za głosem tak samo jak zwykłe napisy."""
import nakladki_pismo as P
import scenariusz as SC
from nakladki_pismo import BIEL, TUSZ, wklej
from nakladki_os import drganie, glosno, wali, zwalnia
from nakladki_rozmowa import PISMO, WYJATKI, _poswiata, _st, osobno
from nakladki_serial import samotnie, slowa, wklej_slowo
from nakladki_wspolne import japonski
P.STYLE.update({"z_dwa": _st((255, 238, 130), (255, 176, 30), [(0.030, BIEL), (0.110, TUSZ)], 0.2), "z_jeden": _st(BIEL, (226, 244, 204), [(0.100, TUSZ)], 0.2)})
WYJATKI.update({
    "g04": dict(plansze=True, x=405),  # po jednym wierszu, pod dziobem komentatora
    "g24": dict(skala=1.45),  # „ONE–ONE!!”
    "g46": dict(do=SC.ZD["STARCIE"]),  # znika z cięciem na zderzenie, które wypada w środku ujęcia
    "g45": dict(x=330, y=985, szer=520),  # w niebie pod gasnącym słońcem: w zwykłym pasie komentator ma dziób
})


def _slowo(k, t, n, h, st, sw, X, Y, s=1.0, kryje=1.0, ziarno=3):  # jedno słowo z poświatą; X: środek
    o, l, dx, dy, sz = P.slowo(t, n, h, st, ziarno, 0.0, sw); g, gx, gy = _poswiata(t, n, h, st, sw)
    for d, a, b in ((g, gx, gy), (o, dx, dy), (l, dx, dy)): wklej_slowo(k, d, a, b, sz, h, X, Y, s, kryje)


# ------------------------------------------------------------------ „…WHEN I WAS ALONE.”
@osobno("g33")
def sam(k, w):  # początek zwyczajnie, „ALONE.” samo w swoim wierszu
    s = slowa(w); n, sw = PISMO["kotek"]; h = 58; m = [P.szer_slowa(q["t"], n, h, sw) for q in s[:-1]]; x = 500 - (sum(m) + 0.36 * h * (len(m) - 1)) / 2; kr = k.wyj(w["do"], 5)
    for q, c in zip(s, m):
        e = k.f - q["f"]
        if e >= 0: _slowo(k, q["t"], n, h, "r_kotek", sw, x + c / 2, 1290 + 7 * (1 - zwalnia((e + 1) / 4, 2)), 1.0, min(1, (e + 1) / 3) * kr)
        x += c + 0.36 * h
    samotnie(k, w, s[-1], "ALONE.", 500, 1380); ile = sum(f <= k.f for f in w["jk"])
    if ile: wklej(k.ob, japonski(w["jp"], "mincho", 36, "poziom", ile, 0.62), 500, 1196, kryje=kr)


# ------------------------------------------------------------------ „SHUT. …NINE–TAIL GATE.”
@osobno("g46")
def brama(k, w):  # jedno miejsce, dwie plansze (zmiana planszy zastępuje wielokropek); dywiz tej czcionki ginie między literami, więc stoi półpauza z oddechem po bokach
    zamknij, *nazwa = slowa(w); n, sw = PISMO["dziewiatka"]; kr = k.wyj(w["do"], 3); ile = sum(f <= k.f for f in w["jk"])
    if k.f < nazwa[0]["f"]: cz, h, st = [("SHUT.", zamknij["f"], 0)], 84, "r_dziewiatka"
    else: cz, h, st = [("NINE", nazwa[0]["f"], 0.08), ("–", nazwa[0]["f"], 0.08), ("TAIL", nazwa[0]["f"], 0.32), ("GATE.", nazwa[1]["f"], 0)], 74, "r_dziewiatkaa"
    m = [P.szer_slowa(t, n, h, sw) for t, _, _ in cz]; x = 500 - (sum(m) + h * sum(o for *_, o in cz)) / 2
    for (t, f, o), c in zip(cz, m):
        if k.f >= f: u = 1 - zwalnia((k.f - f + 1) / 4, 2); _slowo(k, t, n, h, st, sw, x + c / 2, 1372, 1 + 0.13 * u, min(1, (k.f - f + 1) / 2) * kr)
        x += c + o * h
    if ile: wklej(k.ob, japonski(w["jp"], "mincho", 40, "poziom", ile, 0.62), 500, 1236, kryje=kr)


# ------------------------------------------------------------------ „TWO–ONE!!”
@osobno("g37")
def dwa_jeden(k, w):  # dwa razy to samo: za drugim razem większe i bardziej się trzęsie
    s = slowa(w); q = [r for r in s if r["f"] <= k.f]
    if q:
        nr = len(q) - 1; e = k.f - q[-1]["f"]; n, sw = PISMO["komentator"]; h = 176 + 26 * nr; a, b = P.szer_slowa("TWO", n, h, sw), P.szer_slowa("–ONE!!", n, h, sw); z = min(1, 856 / (a + b)); h = round(h * z); a *= z; b *= z; gl = glosno("g37", k.f) or 0.5; dx, dy = drganie(e, 12, 5 + nr); x = 500 - (a + b) / 2; kr = k.wyj(w["do"], 4)
        for t, c, X, st, od in (("TWO", a, x + a / 2, "z_dwa", 0), ("–ONE!!", b, x + a + b / 2, "z_jeden", 3)):
            if e >= od: _slowo(k, t, n, h, st, sw, X + dx, 1392 + dy, wali(e - od, 0.34) * (1 + 0.03 * gl), min(1, (e - od + 1) / 2) * kr, 3 + k.f // 3 % 3)
    ile = sum(f <= k.f for f in w["jk"])
    if ile: wklej(k.ob, japonski(w["jp"], "mincho", 42, "poziom", ile, 0.62), 500, 1150, kryje=k.wyj(w["do"], 3))
