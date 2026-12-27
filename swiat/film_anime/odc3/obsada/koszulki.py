# -*- coding: utf-8 -*-
"""Koszulki drużyny na postaciach (czerwone, białe numery z przodu i z tyłu) i na kotku. Krój jest wspólny: koszulka_na(…) kładzie ją na bryle ciała jak sweter z odcinka 2.
Kotek jest bez zmian, dostaje nakładki o kościach nazwanych jak u niego (UpperTorso, LeftUpperArm, RightUpperArm): koszulka_kota (czerwona 11 drużyny), koszulka_kota_biala (biała z granatową 11, stare mistrzostwa).
python -B swiat/film_anime/odc3/obsada/koszulki.py → koszulka_kota.luau, koszulka_kota_biala.luau"""
from pomoc3 import *  # noqa: F401,F403
from rekwizyty import GRANAT, MSC_B, MSC_B_C, MSC_CZ, MSC_CZ_C, NUMER, ZLOTO, napis, szer  # noqa: E402

CZERWONA = dict(tlo=MSC_CZ, bok=MSC_CZ_C, lam="FFFFFF", cyfra="FFFFFF", cien="8E1028")
BIALA = dict(tlo=MSC_B, bok=MSC_B_C, lam=GRANAT, cyfra=GRANAT, cien="C9C6E4")


def koszulka_na(m, k, bryla, y0, y1, gr=.5, nr=None, y=0.0, q=1.0, barwy=CZERWONA, kolnierz=0.0, lamowka=.7, px=.5, tyl=None, dx=0.0):
    """tułów albo rękawek w warstwie k. nr: numer, y: środek cyfr, q: bok piksela cyfry; dx: przesunięcie numeru z przodu (w prawo patrzącego); tyl: (y, q) numeru na plecach, domyślnie jak z przodu; kolnierz: grubość wałka przy szyi (0: brak); lamowka: biały pasek u dołu"""
    B = sorted(bryla)
    sr = [np.mean([(tuple(b) + (0, 0))[i] for b in B]) for i in (4, 5)]
    tlo = lambda X, Y, Z: barwy["lam"] if Y < y0 + gr + lamowka else barwy["tlo"]
    m.sciete(k, tlo, m.na_bryle(B, [(y0, -.05), (y0 + gr, gr), (y0 + gr + lamowka, gr), *[(b[0], gr) for b in B if y0 + gr + lamowka + .3 < b[0] < y1 - .3], (y1, gr), (y1 + gr, -.05)]), px=px, wieka="")
    if kolnierz:
        m.sciete(k, barwy["lam"], m.na_bryle(B, [(y1 - kolnierz, gr), (y1 - kolnierz * .7, gr + kolnierz * .45), (y1 + kolnierz * .3, gr + kolnierz * .45), (y1 + kolnierz * .8, -.05)]), px=px, wieka="")
    if nr:
        w = k + "@nr"
        if w not in m.w:
            m.warstwa(w)
        for strona, (yy, qq) in (("przod", (y, q)), ("tyl", tyl or (y, q))):
            s, h = szer(nr, qq, NUMER), 9 * qq
            p = Plotno(qq / 4, -s / 2 - qq, s / 2 + qq, yy - h / 2 - qq, yy + h / 2 + qq)
            napis(p, nr, -s / 2 + .45 * qq, yy - h / 2 - .45 * qq, qq, barwy["cien"], NUMER)  # cień cyfry
            napis(p, nr, -s / 2, yy - h / 2, qq, barwy["cyfra"], NUMER)
            if strona == "przod":
                p.x0 += sr[0] * -1 + dx
                m.naklej(w, p, 0, na=k, odsun=.1)
            else:
                naklej_tyl(m, w, p, na=k, odsun=.1, dx=sr[0])
    return m


def kota(barwy):
    m = Aktor(.05, wierzch=-.55, spod=.9, bok=.12)  # miara kotka przed skalą 1,6 (Postac.SKALA), jak sweter_kota
    m.kosc("UpperTorso", "", (0, 1.0, 0)).kosc("LeftUpperArm", "UpperTorso", (-.86, 1.71, 0)).kosc("RightUpperArm", "UpperTorso", (.86, 1.71, 0))
    koszulka_na(m, "UpperTorso", [(16.4, 15.9, 13.7, 3.6), (22, 16.2, 13.9, 3.8), (33, 15.6, 13.4, 3.6)], 16.4, 32.4, .5, "11", 22.9, 1.2, barwy, lamowka=.9, tyl=(24.2, 1.5))
    X = -18.2
    koszulka_na(m, "LeftUpperArm", [(27.0, 7.6, 7.4, 2.6, X, 0), (31.0, 8.0, 7.8, 2.8, X, 0), (35.6, 7.6, 7.4, 2.8, X, 0), (37.8, 5.0, 5.0, 2.0, X + .6, 0)], 27.4, 37.0, .85, barwy=barwy, lamowka=1.3)
    for z in [z for z in list(m.w) if z.split("@")[0] == "LeftUpperArm"]:
        m.wiel[z.replace("Left", "Right")] = [([(-x, y, q) for x, y, q in p][::-1], (-n[0], n[1], n[2]), b) for p, n, b in m.wiel[z]]
    return m


if __name__ == "__main__":
    zapisz3(kota(CZERWONA), "koszulka_kota", kod="koszulki")
    zapisz3(kota(BIALA), "koszulka_kota_biala", kod="koszulki")
