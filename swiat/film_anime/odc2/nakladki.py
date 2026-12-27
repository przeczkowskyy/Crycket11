# -*- coding: utf-8 -*-
"""Odcinek 2, warstwa 2D: naloz(obraz, maska, f) → gotowa klatka. Składa ../zloz.py (ODC=2), czas co do klatki jest w scenariusz.py obok.
obraz: uint8 1920 × 1080 × 3 (RGB) albo None (scena „tytul2”), maska: ta sama wielkość (czerwony = krycie postaci, zielony = piłka i efekty, niebieski = kreska) albo None, f: klatka FILMU. Bez stanu między klatkami: każdą można policzyć osobno.
Tu są napisy do kwestii. Reszta: nakladki_sceny.py (plansza odcinka, wielkie znaki, okładka pisma), nakladki_dzwieki.py (onomatopeje, linie, klatki uderzenia), nakladki_liczby.py (liczby i napisy z gry), nakladki_karty.py (karta strzału, ANIMAL CUP), nakladki_koniec.py (od taty do końca). Wspólne: ../nakladki_wspolne.py, ../nakladki_pismo.py, ../nakladki_tusz.py, ../nakladki_os.py."""
import math
import numpy as np
import nakladki_pismo as P
from nakladki_pismo import BIEL, H, TUSZ, W, pam, wklej
from nakladki_os import OS, Klatka, glosno, od_do, wali, gladko
from nakladki_wspolne import rysuj_napis
SL = (88, 16, 74)  # śliwkowa obwódka liter pajęczycy
P.STYLE.update({
    "dama": dict(g=BIEL, d=(255, 186, 220), ob=[(0.115, SL)], nier=0.35, skok=0.0, kat=0.0, spod=0.06, gruba=0.012),
    "dama2": dict(g=(255, 120, 190), d=(240, 60, 150), ob=[(0.035, BIEL), (0.135, SL)], nier=0.35, skok=0.0, kat=0.0, spod=0.06, gruba=0.012),
    "krol": dict(g=(255, 250, 214), d=(255, 196, 60), ob=[(0.12, TUSZ)], nier=0.3, skok=0.0, kat=0.0, spod=0.06, gruba=0.012),
    "burzan": dict(g=(222, 255, 200), d=(44, 212, 146), ob=[(0.125, (4, 46, 50))], nier=0.55, skok=0.02, kat=2.0, spod=0.06),
    "nieb": dict(P.STYLE["czerw"], g=(96, 178, 255), d=(30, 98, 238)), "fiol": dict(P.STYLE["czerw"], g=(196, 140, 255), d=(132, 58, 240))})
import nakladki_dzwieki  # noqa: E402,F401  (rejestrują swoje klatki)
import nakladki_liczby  # noqa: E402,F401
import nakladki_sceny  # noqa: E402,F401
import nakladki_karty  # noqa: E402,F401
import nakladki_koniec  # noqa: E402,F401
ZATRZYMANE = {121: 120, 122: 120, 235: 234, 236: 234, 337: 336, 338: 336, 339: 336, 691: 690, 793: 792, 794: 792, 795: 792, 796: 792, 889: 888, 890: 888, 891: 888, 1152: 1151, 1153: 1151}  # klatka filmu → klatka, z której bierze się obraz: klatki uderzenia trzymają pozę
NAPISY = []
Klatka.POLE = (60, 200, 940, 1420)  # onomatopeje same trzymają się pola wolnego od przycisków TikToka


def nap(id, od, do, wiersze, x=500, y=1300, szer=860, wys=None, font="anton", styl="bialy", kat=0.0, jp=None, pochyl=0.0, przerwa=0.24, drzy=0, sila=0.34, odst=0.26, za=False, swiatlo=0.035):
    """wiersze: [[(klatka, słowo[, styl]) …][, wysokość liter] …]; bez wysokości wiersz wypełnia całą szerokość (najwyżej „wys”). y: środek całego bloku.
    jp: (tekst, klatka od, klatka do, em, font[, x, y, "pion"]): bez miejsca wiersz staje tuż nad angielskim, kolumna trzyma się górą w (x, y); drzy: drżenie liter tym mocniejsze, im głośniejszy głos"""
    w = [(q[0], q[1]) if isinstance(q, tuple) else (q, wys) for q in wiersze]
    NAPISY.append(dict(id=id, od=od, do=do, wiersze=w, x=x, y=y, szer=szer, font=font, styl=styl, kat=kat, jp=jp, pochyl=pochyl, przerwa=przerwa, drzy=drzy, sila=sila, odst=odst, za=za, swiatlo=swiatlo)); return NAPISY[-1]


def dama(id, od, do, wiersze, **r):  # jej głos: pochyłe litery z ogonkami
    return nap(id, od, do, wiersze, **{**dict(font="playfair", styl="dama", swiatlo=0.06, przerwa=0.34), **r})


# te same miejsca co w odcinku 1: zdanie nad górą i pod pingwinem, duże od pierwszej klatki
nap("g01", 0, 48, [[(0, "EVERYONE"), (0, "THOUGHT")]], y=304, szer=880, jp=("誰もが、ひとりだと思っていた。", 3, 42, 50, "mincho"))
nap("g01", 6, 48, [[(6, "HE"), (8, "WAS"), (12, "ALONE.")]], y=1352, szer=800, sila=0.4)
nap("g02", 52, 72, [[(53, "HE"), (57, "WASN'T.", "czerw")]], y=1354, wys=130, jp=("違う。", 52, 58, 48, "mincho"))  # niżej i mniejsze: w dole kroku nie wchodzi na dziób
nap("g03", 73, 96, [[(73, "HE"), (75, "CAME"), (78, "TO"), (81, "GET")]], y=1354, jp=("パパを、", 73, 82, 54, "mincho"))
nap("g03", 96, 116, [[(96, "HIS"), (99, "DAD.", "czerw")]], y=1320, szer=600, jp=("迎えに来た。", 96, 103, 62, "mincho"))
dama("g05", 150, 180, [[(150, "THE"), (153, "CROWN")], [(163, "IS"), (167, "MINE!")]], y=1272, szer=800, wys=118, jp=("王冠は、いただくわ！", 150, 172, 50, "mincho"))
dama("g08", 249, 264, [[(249, "MY,"), (257, "MY.")]], x=420, y=340, wys=136, jp=("あらあら。", 249, 260, 56, "mincho"))
UZYJ = nap("g09", 276, 300, [[(278, "USE"), (281, "I —")]], y=1330, wys=130, styl="suchy", jp=("使え", 279, 283, 56, "mincho")); UZYJ["koniec"] = 284  # w 284 przecina to biała nitka
nap("g10", 302, 324, [[(302, "RED.", "czerw"), (314, "BLUE.", "nieb")]], y=1314, pochyl=0.12, wys=150, przerwa=0.40)
nap("g11", 327, 336, [[(327, "…meow.")]], y=1326, wys=44, styl="maly", font="daruma", sila=0.0)
dama("g12", 386, 408, [[(386, "HOW"), (396, "LOVELY!")]], y=1345, wys=122, styl="dama2", jp=("まあ、素敵！", 386, 403, 54, "mincho"))
nap("g13", 468, 484, [[(468, "I'LL")], [(471, "TAKE"), (475, "IT")]], x=300, y=430, szer=440, wys=132, pochyl=0.12, jp=("あとは、", 468, 476, 54, "mincho"))
nap("g13", 484, 504, [[(484, "FROM"), (490, "HERE.", "czerw")]], y=1310, szer=800, pochyl=0.12, jp=("ぼくに任せて。", 484, 501, 58, "mincho"))
dama("g14", 504, 528, [[(504, "POWER…"), (512, "2?", "dama2", 0.15)]], x=478, y=1350, szer=800, wys=112, jp=("パワー、ツー？", 504, 516, 50, "reggae", 850, 940, "pion"))  # nisko: u góry zjeżdża jej twarz
nap("g16", 594, 624, [([(595, "ONE"), (598, "TINY")], 62), ([(608, "FLAP…")], 118)], y=1296, odst=0.40, jp=("小さな羽ばたきが…", 594, 618, 50, "mincho"))
nap("g17", 721, 744, [([(721, "…BECOMES")], 84), ([(729, "A"), (731, "STORM.", "burzan")], 150)], y=1272, odst=0.30, jp=("…嵐になる。", 720, 736, 54, "mincho"))
dama("g18", 758, 768, [[(758, "…eh?")]], x=822, y=1300, wys=58, sila=0.0, swiatlo=0.13)
dama("g21", 865, 877, [[(865, "W-WAIT —")]], y=1290, wys=140, drzy=9, jp=("ちょ、待っ—", 865, 874, 56, "mincho"))
nap("g24", 1019, 1044, [[(1019, "YOU'RE"), (1026, "THE"), (1033, "KING.")]], y=1346, wys=100, font="cinzel", styl="krol", swiatlo=0.06, przerwa=0.38, sila=0.16, jp=("お前が、王だ。", 1019, 1038, 58, "mincho"))
dama("g25", 1092, 1128, [([(1092, "IT'S"), (1096, "NOT", "dama2"), (1099, "LIKE"), (1102, "I"), (1104, "MADE")], 92), ([(1109, "THESE"), (1113, "FOR"), (1117, "YOU!", "dama2")], 104)], y=1312, szer=870, przerwa=0.32, odst=0.34, swiatlo=0.075)
dama("g26", 1128, 1140, [[(1128, "HMPH!")]], y=1238, wys=160, styl="dama2", kat=4, sila=0.5)
nap("g26", 1134, 1144, [[(1134, "(she did.)")]], x=740, y=1378, wys=61, styl="maly", font="daruma", sila=0.45)  # pół taktu później, osobne uderzenie; zostaje jeszcze chwilę po cięciu, żeby dało się je przeczytać
nap("g27", 1156, 1182, [([(1156, "WE"), (1158, "NEED"), (1161, "4", "czerw"), (1164, "MORE.")], 86), ([(1170, "WHO?", "czerw")], 112)], y=1302, odst=0.20, sila=0.3, jp=("あと、四匹。", 1156, 1170, 44, "mincho", 196, 1356, "poziom"))


# ------------------------------------------------------------------ napisy, które coś spotyka
@pam
def _duszek(nr, f):  # napis z klatki f jako osobny obrazek: rysowany na czarnym i na białym, stąd krycie
    w = []
    for t in (0, 255): k = Klatka(np.full((H, W, 3), t, np.uint8), None, f); rysuj_napis(k, NAPISY[nr]); w.append(k.ob.astype(np.int16))
    return np.dstack([w[0], 255 - np.clip(w[1] - w[0], 0, 255).max(2)]).astype(np.uint8)


@od_do(284, 291, 5)
def przeciete(k):  # „USE I—”: biała nitka przecina napis na skos, połówki się rozjeżdżają
    e = k.f - 284; d = _duszek(NAPISY.index(UZYJ), 283); y, x = np.mgrid[0:H, 0:W].astype(np.float32); s = (x - 560) * 0.94 + (y - 1330) * 0.34
    for z in (-1, 1):
        m = np.clip(z * s + 0.5, 0, 1)[..., None]; q = (d * m).astype(np.uint8); wklej(k.ob, q, W / 2 + z * (6 + 15 * e), H / 2 + z * 6 * e + 2.4 * e * e, kat=-z * 1.5 * e, kryje=1.0 if e < 4 else 1 - 0.28 * (e - 3))
    if e < 4:
        g = (26, 15, 8, 3)[e]; m = np.clip(g - np.abs(s) + 0.5, 0, 1) * np.clip((760 - np.abs(y - 1230) * 1.0) / 200, 0, 1); o = np.clip(g + 9 - np.abs(s) + 0.5, 0, 1) * (m > 0); P.barwa(k.ob, (o * 255).astype(np.uint8), TUSZ); P.barwa(k.ob, (m * 255).astype(np.uint8), BIEL)


def tancza(k, id, slowa, y, szer, wys, font, styl, do, fala, kiwa, x=500, swiatlo=0.06, przerwa=0.34, od_fali=0, rosnie=8):
    """Każda litera rusza się osobno. slowa: [(klatka wejścia, słowo) …], fala: ile pikseli w górę i w dół, kiwa: stopnie; oba rosną przez „rosnie” klatek od klatki od_fali"""
    f = k.f; w1 = [[P.szer_slowa(z, font, 100, 0.0) for z in t] for _, t in slowa]; od_ = 100 * swiatlo * 1.6; s1 = sum(sum(q) + od_ * (len(q) - 1) for q in w1) + przerwa * 100 * (len(slowa) - 1); h = min(wys, 100 * szer / s1); q = h / 100; X = x - s1 * q / 2; lista = []; gl = glosno(id, f); a = gladko((f - od_fali) / rosnie); nr = 0
    for (kl, t), w in zip(slowa, w1):
        for i, (z, s) in enumerate(zip(t, w)):
            e = f - kl - 0.5 * i
            if e >= 0:
                o, l, dx, dy, z_ = P.slowo(z, font, round(h), styl, 7 * nr + f // 3 % 3, 0.0, 0.0); lista.append((o, l, X + s * q / 2, y + a * fala * math.sin(0.62 * f - 0.9 * nr), wali(e, 0.4) * (1 + 0.08 * gl), a * kiwa * math.sin(0.5 * f + 1.3 * nr), ((z_ / 2 - dx) / o.shape[1], (-h / 2 - dy) / o.shape[0])))
            X += (s + od_) * q; nr += 1
        X += (przerwa * 100 - od_) * q
    for nr in (0, 1):
        for p in lista: wklej(k.ob, p[nr], p[2], p[3], p[4], None, p[5], k.wyj(do), None, p[6])
    return h


@od_do(984, 1008, 5)
def synku(k):  # „MY SOOON!”: królewskie litery tracą godność
    from nakladki_wspolne import japonski
    h = tancza(k, "g23", ((984, "MY"), (988, "SOOON!")), 1322, 830, 150, "cinzel", "krol", 1008, 20, 11, od_fali=990); t = "息子よーっ！"; wklej(k.ob, japonski(t, "mincho", 60, "poziom", min(len(t), 1 + (k.f - 984) // 3)), 500, 1322 - h / 2 - 66)


def naloz(obraz, maska, f):
    k = Klatka(obraz, maska, f)
    for od, do, _, fun in KOLEJKA:
        if od <= f < do:
            fun(k)
    for n in NAPISY:
        if n["od"] <= f < n.get("koniec", n["do"]):
            rysuj_napis(k, n)
    return k.ob


KOLEJKA = sorted(OS, key=lambda q: q[2])
