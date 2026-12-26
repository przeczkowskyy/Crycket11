# -*- coding: utf-8 -*-
"""Tory skilli z dużego updatu (26.12.2026): kiedy co gra. Składa je gra.py do drugiego nagrania (crycket11_pojedynki2.ogg); pierwsze zostaje bez zmian.

Chwile podali autorzy scen w czasie SCENY; `g(x)` przelicza je na czas gry. Nazwy z syn_ liczy synteza.py, reszta to nagrania z dzwieki.json.
Dołożenie skilla: funkcja `nazwa(gol) → lista zdarzeń`, wpis w STRZELCY albo BRAMKARZE na dole, potem `gra.py nazwa`.
"""
from gra import G, K, KL, KR, L, LAP, NG, NO, P, PEK, SM, U, WAL, Z1, Z2, Z3, g, lapa, noga, okrzyk, plansze, radosc, ryk_lapy, siatka
from kiedy import nazwa, w

GS, GB = "glos_strzelca_nowe", "glos_bramkarza_nowe"


def rozsyp(czasy, plik, db, spadek=0.0, tempo=(1.0, 1.0), pan=0.0, **o):
    """Ten sam dźwięk wiele razy: głośność i wysokość jadą równo od pierwszego do ostatniego, strony na zmianę."""
    n = max(1, len(czasy) - 1)
    return [w(t, plik, db + spadek * i / n, tempo=tempo[0] * (tempo[1] / tempo[0]) ** (i / n), pan=pan + 0.22 * (-1) ** i, **o) for i, t in enumerate(czasy)]


def nuty(czasy, plik, db, tony, spadek=0.0, pan=0.0, **o):
    """Kolejne nuty: tony to mnożniki wysokości."""
    n = max(1, len(czasy) - 1)
    return [w(t, plik, db + spadek * i / n, tempo=m, pan=pan + 0.22 * (-1) ** i, **o) for i, (t, m) in enumerate(zip(czasy, tony))]


def co(od, do, krok):
    out = []
    while od <= do:
        out.append(od)
        od += krok
    return out


# ------------------------------------------------------------------ Frost Comet
def lod(gol):
    t = 1.44  # tupnięcie w czasie sceny; okrzyk rusza razem z nim i kończy się przed kopnięciem
    lista = [okrzyk(0.075, 1.155, plik=GS, t=g(t) - 0.04, wyjscie=0.05),
             w(0.05, "lod_wiatr", -13, od=0.8, do=1.9, tempo=1.1, wejscie=0.15, wyjscie=0.4, pan=0.1),  # mroźny powiew od pierwszej chwili
             w(g(0.55), "lod_wiatr", -9, od=0.35, do=1.1, tempo=1.5, wejscie=0.06, wyjscie=0.3, pan=-0.2),  # chucha w łapy
             w(g(t), "br_uderzenie", -3, do=0.5, tempo=1.15, cieplo=1.0, gora=0.8, wyjscie=0.25, pan=-0.2), w(g(t), "sonic_pekniecie", -7, do=0.4, tempo=1.6, wyjscie=0.2, pan=-0.2),
             w(g(t) + 0.02, "lod_zamarza", -5, od=1.2, do=2.1, tempo=1.4, wejscie=0.02, wyjscie=0.2, pan=-0.2),
             w(g(1.62), "wstawka_szklo", -4, tempo=1.25, wyjscie=0.3, pan=-0.15), w(g(1.66), "syn_dzyn", -5, tempo=0.75, pan=-0.1),
             w(U - 0.02, "lod_zamarza", -5, od=0.9, do=2.2, slizg=(1.1, 2.2), koniec=True, wejscie=0.3, wyjscie=0.02, pan=-0.15, bez_ciszy=True)]
    lista += rozsyp([g(2.00 + 0.075 * i) for i in range(9)], "syn_dzyn", -11, 5, (0.9, 1.9), pan=-0.1)  # kryształy na piłce, coraz wyżej
    lista += [noga(), w(U, "wstawka_szklo", 1, tempo=0.9, cieplo=0.5, nad=True), w(U, "lod_meteor", -3, do=0.6, tempo=1.3, cieplo=0.8, wyjscie=0.3, pan=-0.1),
              w(U + 0.10, "lod_wiatr", 3, tempo=1.35, gora=0.4, wejscie=0.05, pan=0.0), w(g(4.45), "syn_ssie", -9, tempo=1.6, koniec=True, wyjscie=0.03, pan=0.1),
              w(K, "lod_wiatr", 2, od=0.1, do=1.1, slizg=(1.3, 2.4), koniec=True, gora=0.5, wejscie=0.05, wyjscie=0.02, pan=0.12)]  # pikowanie
    lista += rozsyp([g(3.30 + 0.12 * i) for i in range(12)], "lod_meteor", -8, -4, (1.7, 1.0), od=0.62, do=0.80, cieplo=0.5, gora=0.5, wejscie=0.002, wyjscie=0.06, pan=0.05)  # kolce z murawy, coraz niżej
    lista += [w(K, "lod_meteor", 3, do=1.3, cieplo=0.9, gora=0.6, wyjscie=0.5, pan=0.05, nad=True), w(g(5.12), "lod_zamarza", -3, od=0.2, do=1.3, tempo=1.6, gora=0.4, wyjscie=0.2, pan=0.1),
              w(g(5.23), "czas_klik2", -4, do=0.3, tempo=1.2, cieplo=0.4, pan=0.0), w(g(5.30), "czas_klik2", -4, do=0.3, tempo=1.35, cieplo=0.4, pan=0.2)]
    lista += rozsyp([g(5.4 + 0.48 * i) for i in range(11)], "wstawka_szklo", -13, 0, (1.7, 1.5), do=0.25, wyjscie=0.15, pan=L)
    lista += [w(g(x), "lod_zamarza", -7 + i, od=0.5, do=1.0, tempo=1.3, wejscie=0.01, wyjscie=0.15, pan=L) for i, x in enumerate((6.10, 6.85, 7.60, 8.35, 9.10))]
    if gol:
        lista += [w(KR, "wstawka_szklo", 1, tempo=0.75, cieplo=0.6, gora=0.4, pan=0.1), w(KR, "sonic_pekniecie", -1, do=0.8, tempo=0.95, cieplo=0.8, wyjscie=0.4, pan=0.1), siatka(),
                  w(G, "lod_meteor", 4, tempo=0.85, do=2.0, cieplo=1.0, gora=0.6, wyjscie=0.8, pan=0.2)]
        lista += rozsyp([G + 0.03 + 0.028 * i for i in range(6)], "syn_dzyn", -9, 3, (1.0, 2.0), pan=0.2)  # wachlarz kryształów
        lista += [w(g(11.50) + 0.02 + 0.075 * i, "lod_zamarza", -10, od=0.3 + 0.2 * i, do=0.5 + 0.2 * i, tempo=1.5 - 0.1 * i, wyjscie=0.08, pan=0.25) for i in range(4)]  # sople na poprzeczce
        lista += rozsyp([g(11.75 + 0.33 * i) for i in range(10)], "syn_dzyn", -15, -4, (1.5, 1.3), pan=0.1)
        return lista + [w(g(14.0), "lod_wiatr", -14, od=0.6, do=1.4, tempo=0.9, wejscie=0.1, wyjscie=0.3, pan=-0.1), radosc()]
    lista += [w(SM, "wstawka_szklo", -1, tempo=1.15, gora=0.3, pan=0.15), w(SM, "lod_meteor", -4, do=0.7, tempo=1.25, cieplo=0.7, wyjscie=0.3, pan=0.15)]
    lista += rozsyp([g(x) for x in (11.10, 11.22, 11.35, 11.50, 11.80, 12.05)], "syn_dzyn", -10, -5, (1.7, 0.9), pan=0.2)
    lista += rozsyp(co(g(12.15), g(13.25), 0.062), "czas_tik", -12, 0, (1.5, 1.6), pan=-0.15)  # szczęka zębami
    return lista + [w(g(13.70) - 0.10, "miau_b", -9, od=0.55, do=0.80, tempo=1.5, dol=300, wejscie=0.02, wyjscie=0.05, pan=-0.2), w(g(13.70), "plecak", -8, do=0.22, tempo=1.5, wejscie=0.005, wyjscie=0.1, pan=-0.2)]


# ------------------------------------------------------------------ Thunder Pounce
def piorun(t, db, **o):
    return w(t, "grom_piorun", db, **{"do": 0.6, "cieplo": 0.7, "gora": 0.5, "wejscie": 0.001, "wyjscie": 0.35, "pan": 0.0, **o})


def pazury(t, db, **o):
    return w(t, "syn_pazur", db, **{"wyjscie": 0.05, "pan": L, **o})


def grom(gol):
    # okrzyk rozcięty na dwa słowa, a główny piorun bije w przerwie: „SANDAA!” – trzask – „PAUNSU!”
    lista = [okrzyk(2.425, 3.04, plik=GS, t=0.29), okrzyk(3.115, 3.68, plik=GS, t=g(2.20) + 0.14, wyjscie=0.05),
             w(0.06, "grom_piorun", -7, od=0.9, do=2.4, tempo=0.75, cieplo=0.8, gora=0.6, wejscie=0.12, wyjscie=0.5, pan=-0.2),
             w(g(0.60), "grom_prad", -13, do=1.5, tempo=0.9, wejscie=0.2, wyjscie=0.3, pan=-0.2), piorun(g(1.02), -10, do=0.35, tempo=1.5, pan=-0.5), piorun(g(1.50), -9, do=0.35, tempo=1.35, pan=0.3),
             piorun(g(2.20), 2, do=1.0, pan=-0.1, nad=True), w(g(2.24), "grom_prad", -6, do=1.2, tempo=1.1, gora=0.4, wejscie=0.03, wyjscie=0.2, pan=-0.15),
             w(U - 0.01, "grom_prad", -5, do=1.2, slizg=(1.0, 2.6), koniec=True, wejscie=0.3, wyjscie=0.01, pan=-0.15, bez_ciszy=True),
             noga(), piorun(U, 1, tempo=1.15, pan=-0.1, nad=True), ryk_lapy(U + 0.03, 1, do=1.15, wyjscie=0.25)]
    lista += [w(g(3.72), "br_uderzenie", -5, do=0.4, tempo=1.25, cieplo=1.0, gora=0.8, wyjscie=0.2, pan=0.0), piorun(g(3.72), -6, do=0.45, tempo=1.3),
              w(g(4.34), "br_uderzenie", -3, do=0.45, tempo=1.1, cieplo=1.0, gora=0.8, wyjscie=0.2, pan=0.05), piorun(g(4.34), -3, do=0.5, tempo=1.15, pan=0.1),
              w(U + 0.12, "grom_prad", -2, tempo=1.15, gora=0.4, wejscie=0.05, wyjscie=0.2, pan=0.0), w(K - 0.02, "syn_orbita", -4, do=0.55, tempo=1.0, koniec=True, wyjscie=0.03, pan=0.1),
              piorun(K, 0, do=0.9, tempo=0.95, pan=0.05), pazury(K, -1, tempo=0.85, pan=0.05)]
    lista += [w(K + 0.12, "grom_prad", -9, tempo=0.95, gora=0.3, wejscie=0.1, wyjscie=0.4, pan=L)]
    lista += [z for i, x in enumerate((5.55, 6.49, 7.43, 8.37, 9.31)) for z in (pazury(g(x), -5 + 0.7 * i, tempo=0.95 + 0.05 * i), piorun(g(x) + 0.03, -11 + i, do=0.3, tempo=1.6, pan=L))]
    if gol:
        return lista + [pazury(KR, 1, tempo=0.9, pan=0.0), piorun(KR, -4, do=0.4, tempo=1.3), pazury(g(11.09), 2, tempo=1.2, pan=0.2), siatka(), piorun(G + 0.005, 5, do=2.2, wyjscie=0.9, pan=0.15),
                        w(G, "lapa_uderzenie", 1, od=0.09, do=1.0, cieplo=1.0, wyjscie=0.5, pan=0.2), piorun(g(11.48), -5, tempo=1.25, pan=-0.5), piorun(g(11.62), -4, tempo=1.15, pan=0.6),
                        ryk_lapy(g(11.86), 0, do=1.6, wyjscie=0.4, pan=0.1), w(g(12.0), "syn_iskry", -15, tempo=1.1, wyjscie=0.4, pan=0.15), w(g(13.10), "sonic_odlamki", -11, tempo=1.1, wyjscie=0.3, pan=0.1),
                        w(g(13.12), "grom_prad", -15, do=0.8, wejscie=0.02, wyjscie=0.4, pan=0.0)] + rozsyp([g(x) for x in (13.95, 14.25, 14.55, 14.85)], "grom_piorun", -17, 0, (2.2, 2.0), do=0.12, wyjscie=0.05, pan=-0.1)
    return lista + [w(SM, "sonic_odlamki", -5, tempo=1.05, wyjscie=0.4, pan=0.1), w(SM + 0.02, "syn_iskry", -8, wyjscie=0.4, pan=0.1), w(SM + 0.05, "grom_prad", -9, do=1.3, tempo=0.9, wejscie=0.02, wyjscie=0.9, pan=0.1)] + [
        piorun(SM + 0.01 + 0.06 * i, -4 - i, do=0.4, tempo=1.35 - 0.1 * i, pan=(-0.4, 0.4, 0.0)[i]) for i in range(3)]


# ------------------------------------------------------------------ Prism Overdrive
BARWY = (1.0, 1.125, 1.26, 1.5, 1.68, 2.0)  # sześć barw = sześć nut, zawsze te same i w tej samej kolejności


def promien(t, db, dl=0.7, **o):
    """Strzał światła: jasny akord szkła z ostrym początkiem i krótkim świstem w dół."""
    return [w(t, "syn_szklo", db, od=1.5, do=1.5 + dl, wejscie=0.003, wyjscie=0.6 * dl, **{"pan": 0.0, **o}), w(t, "lustro", db - 1, tempo=0.8, wyjscie=0.3, **{"pan": 0.0, **o}),
            w(t, "syn_pazur", db - 7, tempo=0.7, **{"pan": 0.0, **o})]


def pryzmat(gol):
    lista = [okrzyk(4.92, 6.34, plik=GS, t=0.19)]
    lista += nuty([g(0.60 + 0.10 * i) for i in range(6)], "syn_dzyn", -9, [0.75 * m for m in BARWY], 2, pan=-0.15)
    lista += [w(g(1.86), "syn_szklo", -9, od=0.3, do=1.6, slizg=(0.7, 1.3), koniec=True, wejscie=0.2, wyjscie=0.02, pan=-0.15), w(g(1.86), "czas_klik2", -4, do=0.25, tempo=1.5, wyjscie=0.1, pan=-0.1), w(g(1.86), "lustro", -5, tempo=1.3, wyjscie=0.3, pan=-0.1)]
    lista += promien(g(2.12), -2, 0.9, pan=-0.1) + [w(g(2.96) - 0.03, "syn_orbita", -8, do=0.5, tempo=1.5, koniec=True, wyjscie=0.03, pan=-0.1), w(g(2.96), "br_uderzenie", -4, do=0.3, tempo=1.1, cieplo=1.0, gora=0.8, wyjscie=0.1, pan=-0.1)]
    lista += [noga(), w(U + 0.02, "lustro", 0, tempo=0.7, wyjscie=0.4, nad=True), w(g(3.20), "wstawka_szklo", 2, tempo=1.05, cieplo=0.4, gora=0.4, nad=True), w(g(3.20), "sonic_odlamki", -8, wyjscie=0.4, pan=0.0)]
    lista += nuty([g(3.60), g(4.06), g(4.52)], "lustro", 2, (0.84, 1.06, 1.33), 1, pan=0.0, gora=0.3) + nuty([g(3.60), g(4.06), g(4.52)], "syn_dzyn", -4, (0.75, 0.94, 1.19), 1)
    lista += [w(g(x) - 0.03, "syn_orbita", db, od=0.15, do=0.60, tempo=t, koniec=True, gora=0.4, wyjscie=0.03, pan=p) for x, db, t, p in ((3.60, -2, 1.3, -0.4), (4.06, -1, 1.45, 0.4), (4.52, 0, 1.6, -0.3), (5.00, 1, 1.8, 0.2))]
    lista += nuty([g(4.68 + 0.034 * i) for i in range(6)], "pop", -12, [0.9 * m for m in BARWY], pan=0.1)
    lista += promien(K, 1, 0.8, pan=0.05) + [w(K, "sonic_pekniecie", -5, do=0.6, tempo=1.1, cieplo=0.9, wyjscie=0.3, pan=0.05)]
    # siłowanie: światło buczy coraz wyżej, sześć luster celuje po kolei
    lista += [w(K + 0.15, "syn_szklo", -9, od=0.8, do=2.8, slizg=(0.75, 1.15), wejscie=0.2, wyjscie=0.3, pan=L), w(K + 0.10, "grom_prad", -12, do=2.2, tempo=1.25, wejscie=0.1, wyjscie=0.4, pan=L)]
    lista += nuty([g(5.4 + 0.475 * i) for i in range(10)], "syn_dzyn", -11, [BARWY[i % 6] * (1 if i < 6 else 1.5) for i in range(10)], 3, pan=L)
    lista += [w(PEK - 0.02, "syn_szklo", -8, od=0.4, do=1.4, slizg=(1.0, 1.7), koniec=True, wejscie=0.2, wyjscie=0.02, pan=L)]
    lista += nuty([g(10.36 + 0.055 * i) for i in range(6)], "syn_awans2", -7, [0.75 * m for m in BARWY], 3, pan=0.0, od=0.15, do=0.42, wejscie=0.002, wyjscie=0.15)
    if gol:
        lista += [w(KR - 0.03, "syn_szklo", -2, od=1.0, do=1.35, slizg=(1.0, 1.5), koniec=True, wejscie=0.05, wyjscie=0.02, pan=0.1), *promien(KR, 2, 0.7, pan=0.1), w(KR, "sonic_pekniecie", -3, do=0.6, tempo=1.0, cieplo=0.9, wyjscie=0.3, pan=0.1),
                  siatka(), w(G, "sonic_kopula", 4, do=2.0, cieplo=1.0, gora=0.6, wyjscie=0.8, pan=0.1), w(G + 0.03, "wstawka_szklo", 1, tempo=0.8, cieplo=0.5, gora=0.4, pan=0.2), *promien(G, -1, 1.2, pan=0.15)]
        lista += nuty([g(11.56 + 0.075 * i) for i in range(9)], "lustro", -6, (1.0, 1.125, 1.26, 1.5, 1.68, 2.0, 2.25, 2.52, 3.0), 3, pan=0.15, wyjscie=0.3)  # dziewięć kawałków tęczy
        lista += rozsyp([g(x) for x in (12.2, 12.45, 12.75, 13.05, 13.3, 13.5)], "syn_dzyn", -14, -3, (1.4, 1.9), pan=0.1)
        return lista + [w(g(14.4), "lustro", -12, tempo=1.33, wyjscie=0.3, pan=-0.1), radosc()]
    lista += [*promien(g(10.84), -3, 0.3, pan=0.1), w(SM, "syn_szklo", -3, od=1.2, do=2.4, slizg=(1.3, 0.55), wejscie=0.01, wyjscie=0.5, pan=0.1)]
    lista += rozsyp([g(11.04 + 0.04 * i) for i in range(6)], "lustro", -7, 0, (1.7, 1.1), wyjscie=0.2, pan=0.1)
    return lista + [w(g(11.10), "wstawka_szklo", 0, tempo=0.95, cieplo=0.5, gora=0.4, pan=0.15), w(g(11.30), "sonic_odlamki", -9, tempo=1.05, wyjscie=0.4, pan=0.1)] + rozsyp([g(x) for x in (11.45, 11.62, 11.85, 12.1, 12.5)], "syn_dzyn", -13, -4, (1.5, 0.9), pan=0.1)


# ------------------------------------------------------------------ Phoenix Flare
def skrzydlo(t, db, **o):
    """Jedno ciężkie machnięcie; najgłośniej jest ok. 0,1 s po początku, więc rusza wcześniej."""
    tempo = o.pop("tempo", 1.4)
    return w(t - 0.13 / tempo, "skrzydla", db, **{"od": 0.42, "do": 1.15, "tempo": tempo, "cieplo": 1.0, "gora": 1.0, "wejscie": 0.03, "wyjscie": 0.2, "pan": 0.0, **o})


def krzyk(t, db, **o):
    return w(t, "feniks_krzyk", db, **{"od": 0.12, "do": 1.0, "gora": 0.2, "wejscie": 0.004, "wyjscie": 0.35, "pan": 0.0, **o})


def ogien(t, db, **o):
    return w(t, "lapa_wybuch", db, **{"cieplo": 0.9, "gora": 1.0, "wyjscie": 0.3, "pan": 0.0, **o})


def feniks(gol):
    od_nowa = g(9.42)  # odrodzenie: najmocniejsza chwila strzału
    # „FENIKKUSU!” – pierwszy krzyk ptaka i trzask skrzydeł – „FUREA!”
    lista = [okrzyk(7.69, 8.425, plik=GS, t=0.20), okrzyk(8.45, 8.99, plik=GS, t=1.13, wyjscie=0.05),
             w(0.05, "tusz_papier", -9, dol=250, tempo=1.2, wejscie=0.05, wyjscie=0.4, pan=-0.2), w(0.10, "lapa_ogniki", -13, od=0.3, do=1.7, gora=2.0, cieplo=0.4, dol=70, wejscie=0.2, wyjscie=0.4, pan=-0.2),
             ogien(g(1.22), -6, do=0.8, tempo=1.1, pan=-0.2), w(g(2.07), "tusz_ryk_c", -9, od=0.28, do=1.2, slizg=(0.8, 1.3), koniec=True, cieplo=0.4, wejscie=0.2, wyjscie=0.03, pan=-0.1),
             skrzydlo(g(2.12), 0, tempo=1.8, pan=-0.1), krzyk(g(2.12) - 0.01, -1, do=0.6, tempo=1.1, wyjscie=0.2, pan=-0.1, nad=True),
             w(U - 0.02, "lapa_kometa", -4, slizg=(0.8, 1.9), koniec=True, cieplo=0.5, gora=0.5, wejscie=0.25, wyjscie=0.02, pan=-0.15, bez_ciszy=True)]
    lista += [noga(), ogien(U, 3, gora=1.2, pan=-0.1, nad=True), w(U + 0.10, "lapa_kometa", -4, tempo=0.95, cieplo=0.5, pan=0.0)]
    lista += [skrzydlo(g(x), -1 + i, tempo=1.45 - 0.08 * i, pan=(-0.2, 0.2, 0.0)[i]) for i, x in enumerate((3.34, 3.72, 4.10))] + [krzyk(g(4.20), 0, do=0.75, tempo=1.05, wyjscie=0.15, pan=0.1)]
    lista += [w(K - 0.02, "lapa_kometa", 0, slizg=(1.0, 2.2), koniec=True, cieplo=0.5, gora=0.6, wejscie=0.12, wyjscie=0.02, pan=0.1), w(K - 0.02, "syn_orbita", -7, do=0.6, tempo=1.2, koniec=True, wyjscie=0.02, pan=0.1),
              ogien(K, 1, tempo=0.85, pan=0.05), w(K, "lapa_uderzenie", -4, od=0.09, do=0.8, tempo=1.1, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05)]
    # siłowanie: trzy machnięcia, przygasa, sam żar… i odradza się
    lista += [skrzydlo(g(x), -5, tempo=1.8, pan=L) for x in (5.48, 6.13, 6.77)] + [
        w(g(7.20), "lapa_wybuch", -10, do=0.7, slizg=(1.0, 0.55), cieplo=0.7, wejscie=0.03, wyjscie=0.25, pan=L), w(g(7.70), "lapa_ogniki", -14, od=0.3, do=1.2, gora=2.0, cieplo=0.4, dol=70, wejscie=0.1, wyjscie=0.2, pan=L),
        krzyk(od_nowa, 3, do=1.1, tempo=1.15, wyjscie=0.5, pan=-0.2, nad=True), ogien(od_nowa, 5, pan=-0.2, nad=True), w(od_nowa, "lapa_uderzenie", 0, od=0.09, do=0.9, cieplo=1.0, gora=0.8, wyjscie=0.5, pan=-0.2),
        skrzydlo(g(10.0), -3, tempo=1.5, pan=-0.2)]
    if gol:
        return lista + [skrzydlo(KR + 0.03, 3, tempo=1.3, pan=0.1), ogien(KR, -3, do=0.6, tempo=1.2, pan=0.1), siatka(), w(G, "lapa_uderzenie", 4, od=0.09, do=2.0, cieplo=1.0, gora=1.0, wyjscie=0.8, pan=0.2),
                        ogien(G + 0.02, 0, tempo=0.8, gora=1.2, pan=0.2), skrzydlo(g(11.70), -3, tempo=1.6, pan=0.0), skrzydlo(g(12.10), -7, tempo=1.4, pan=0.1), krzyk(g(12.46), -3, do=1.5, tempo=0.95, wyjscie=0.7, pan=0.1),
                        skrzydlo(g(12.69), -9, tempo=1.5, pan=0.1), w(g(12.92), "lapa_kometa", -10, slizg=(1.3, 0.8), wejscie=0.05, wyjscie=0.5, pan=0.2),
                        w(NG + 0.22, "miau_b", -6, od=0.55, do=1.62, dol=250, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=-0.15)]
    return lista + [w(SM, "fala_gasi", -2, cieplo=0.6, gora=0.6, wyjscie=0.4, pan=0.15), ogien(SM, -7, do=0.5, slizg=(1.0, 0.5), pan=0.1), w(g(11.12), "tusz_papier", -5, dol=250, tempo=0.95, wejscie=0.03, wyjscie=0.7, pan=0.1),
                    w(g(11.20), "lod_zamarza", -11, od=0.4, do=1.6, tempo=0.8, wejscie=0.03, wyjscie=0.5, pan=0.1), w(g(11.60), "lapa_ogniki", -17, od=0.3, do=1.8, gora=2.0, cieplo=0.4, dol=70, wejscie=0.2, wyjscie=0.8, pan=0.05)]


# ------------------------------------------------------------------ Supernova Lion (MYTHIC)
def ryk_lwa(t, db, **o):
    """Ryk lwa: warkot tygrysa daje mu górę słyszalną na telefonie. Nagranie narasta 0,3 s, więc bierzemy je od samego otwarcia paszczy."""
    tempo, do, gora = o.pop("tempo", 1.0), o.pop("do", 1.35), o.pop("gora", 1.0)
    o = {"pan": 0.0, "wejscie": 0.02, "wyjscie": 0.3, **o}
    return [w(t, "lew_ryk", db, od=0.36, do=do, tempo=tempo, cieplo=0.7, gora=gora, **o), w(t, "lapa_ryk_c", db - 4, od=0.55, do=min(1.4, do + 0.1), tempo=0.9 * tempo, cieplo=0.5, gora=0.5 * gora, **o)]


def lew(gol):
    TONY = (0.75, 0.84, 0.95, 1.0, 1.125, 1.26, 1.335, 1.5, 1.68, 1.89, 2.0, 2.25)  # dwanaście promieni: gama w górę
    lista = [okrzyk(10.20, 11.79, plik=GS, t=0.24, zwarcie=1.07, wyjscie=0.05),  # cała nazwa bez cięcia, razem z cichym „s” na początku: rozcięta i przyspieszona przestawała być zrozumiała; ryk gra pod nią
             w(0.05, "syn_orbita", -16, od=0.1, tempo=0.8, pan=-0.2), w(g(0.42), "syn_iskry", -13, do=0.6, tempo=1.3, wyjscie=0.2, pan=-0.2), w(g(0.62), "syn_plim", -5, tempo=1.2, pan=-0.1), ogien(g(0.62), -9, do=0.5, tempo=1.4, pan=-0.1)]
    lista += nuty([g(1.10 + 0.073 * i) for i in range(12)], "syn_dzyn", -13, TONY, 5, pan=-0.1)  # grzywa rozwija się po jednej części
    lista += ryk_lwa(g(2.10), 1, do=1.1, pan=-0.1) + [w(g(2.10), "sonic_kopula", -8, do=0.6, tempo=1.2, cieplo=0.8, wyjscie=0.3, pan=-0.1),
              w(U - 0.02, "lapa_kometa", -6, slizg=(0.8, 1.9), koniec=True, cieplo=0.5, gora=0.5, wejscie=0.25, wyjscie=0.02, pan=-0.15, bez_ciszy=True)]
    lista += [noga(), ogien(U, 2, tempo=0.95, gora=1.2, pan=-0.1, nad=True), w(U + 0.08, "lapa_kometa", 5, tempo=1.0, cieplo=0.7, gora=0.7, pan=0.0), w(g(4.05), "lapa_kometa", 4, tempo=1.15, cieplo=0.7, gora=0.7, wejscie=0.1, pan=0.05),
              w(g(3.42), "skala_klap", 0, do=0.3, tempo=1.7, cieplo=0.6, gora=0.6, wyjscie=0.1, pan=0.0), w(g(3.42), "karton_pudlo", -3, do=0.2, tempo=1.6, cieplo=0.6, wyjscie=0.08, pan=0.0)]  # kłap: piłka w paszczy
    lista += rozsyp([g(x) for x in (3.72, 3.98, 4.22, 4.44, 4.64, 4.82)], "br_upadek", -5, 5, (1.25, 1.0), cieplo=1.0, gora=0.5, pan=0.05)  # galop, coraz gęściej
    lista += [w(K - 0.02, "lapa_kometa", 0, slizg=(0.9, 2.1), koniec=True, cieplo=0.5, gora=0.6, wejscie=0.2, wyjscie=0.02, pan=0.1), ogien(K, 2, tempo=0.85, pan=0.05), w(K, "lapa_uderzenie", -2, od=0.09, do=0.8, cieplo=1.0, gora=0.8, wyjscie=0.4, pan=0.05)]
    lista += ryk_lwa(K - 0.30, -3, do=0.75, tempo=1.1, wyjscie=0.1, pan=0.05)
    promienie = [g(5.72 + 0.385 * i) for i in range(12)]
    lista += nuty(promienie, "syn_dzyn", -7, TONY, 6, pan=-0.1) + nuty(promienie, "syn_plim", -12, [0.5 * m for m in TONY], 6, pan=-0.2)
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in ryk_lwa(x, -6 + i, do=0.72, tempo=1.3, wyjscie=0.1, pan=L)]
    if gol:
        # wszystko się wsysa, przebicie, prawie nic… i gwiazda wybucha
        lista += [w(KR - 0.01, "syn_ssie", 1, koniec=True, tempo=1.5, wyjscie=0.01, pan=0.0, bez_ciszy=True), w(KR - 0.01, "supernowa", -5, do=0.9, tempo=1.6, wspak=True, koniec=True, cieplo=0.6, wejscie=0.1, wyjscie=0.01, bez_ciszy=True),
                  w(KR, "sonic_pekniecie", -3, do=0.16, tempo=1.2, cieplo=0.9, wyjscie=0.08, pan=0.1), w(KR + 0.06, "syn_szklo", -22, od=0.9, do=1.3, tempo=1.0, wejscie=0.05, wyjscie=0.1, pan=0.1, bez_ciszy=True)]
        lista += [w(G, "supernowa", 9, do=2.2, tempo=0.80, cieplo=1.0, gora=0.8, wyjscie=1.2, pan=0.1, nad=True), w(G, "lapa_uderzenie", 6, od=0.09, do=1.6, tempo=0.8, cieplo=1.0, gora=1.0, wyjscie=0.8, pan=0.1, nad=True),
                  w(G, "lod_meteor", 3, do=1.2, tempo=0.75, cieplo=1.0, gora=0.8, wyjscie=0.5, pan=-0.1, nad=True), w(G, "czas_dzwon", -1, do=1.8, tempo=0.75, wyjscie=1.0, pan=-0.2, nad=True),
                  w(G + 0.02, "syn_chor", -2, od=0.05, do=1.9, sala=0.3, wyjscie=0.8, nad=True), siatka(-4)]
        lista += ryk_lwa(g(11.70), 8, do=1.75, tempo=0.82, wyjscie=0.6, gora=1.2, nad=True)
        lista += [w(g(11.84), "sonic_kopula", -6, do=0.7, cieplo=0.8, wyjscie=0.3), w(g(12.18), "sonic_kopula", -9, do=0.7, tempo=0.85, cieplo=0.8, wyjscie=0.3)]
        lista += nuty([g(13.25 + 0.06 * i) for i in range(12)], "syn_dzyn", -10, TONY[::-1], -4, pan=0.1)  # grzywa się zwija
        return lista + [w(g(13.8), "syn_iskry", -11, do=0.9, tempo=1.3, wyjscie=0.3, pan=0.2), w(8.40, "syn_orbita", -9, tempo=1.3, slizg=(1.0, 1.9), koniec=True, wyjscie=0.05, pan=0.2),
                        w(g(13.30), "miau_b", -7, od=0.55, do=1.62, tempo=1.5, dol=300, gora=0.3, wejscie=0.01, wyjscie=0.1, pan=-0.15)]  # po ryku lwa malutkie „miau”
    lista += nuty([g(10.38 + 0.055 * i) for i in range(11)], "syn_dzyn", -7, TONY[::-1], -7, pan=0.0)  # promienie gasną po kolei
    return lista + [ogien(SM, -3, do=0.6, slizg=(1.1, 0.6), pan=0.1), w(SM + 0.02, "lew_ryk", -3, od=0.36, do=1.5, slizg=(1.0, 0.5), cieplo=0.5, gora=0.8, wejscie=0.03, wyjscie=0.4, pan=0.05),
                    w(g(11.92), "syn_plim", -7, tempo=0.75, sala=0.3, pan=0.1), w(g(12.0), "lapa_ogniki", -16, od=0.3, do=1.6, gora=2.0, cieplo=0.4, dol=70, wejscie=0.2, wyjscie=0.6, pan=0.05),
                    w(g(12.1), "br_dzwonek", -9, do=0.4, tempo=1.3, wyjscie=0.2, pan=-0.15), w(g(12.12), "pop", -8, tempo=0.7, pan=-0.15),  # korona zjeżdża na oczy
                    w(g(13.3), "br_dzwonek", -12, do=0.3, tempo=1.6, wyjscie=0.15, pan=-0.15), w(g(14.1), "syn_plim", -14, tempo=0.5, sala=0.3, pan=0.05)]


# ------------------------------------------------------------------ Magma Maw
def kly(t, db, **o):
    """Kamień o kamień, pod spodem ciężkie uderzenie."""
    pan, tempo, nad, spod = o.pop("pan", P), o.pop("tempo", 1.0), o.pop("nad", False), o.pop("spod", -5)
    return [w(t, "skala_klap", db, cieplo=0.9, gora=0.9, pan=pan, tempo=tempo, nad=nad, **o), w(t, "br_uderzenie", db + spod, do=0.7, tempo=0.8 * tempo, cieplo=1.0, gora=0.4, wyjscie=0.35, pan=pan, nad=nad)]


def paszcza(gol):
    lista = plansze(gol) + [
        w(KL, "br_uderzenie", -6, do=0.5, tempo=0.95, cieplo=1.0, gora=0.6, wyjscie=0.25, pan=P), w(KL, "skala_klap", -11, do=0.3, tempo=1.4, cieplo=0.6, wyjscie=0.15, pan=P),
        w(g(2.94), "br_uderzenie", -1, do=0.6, tempo=0.85, cieplo=1.0, gora=0.8, wyjscie=0.3, pan=P), w(g(2.94), "sonic_pekniecie", -6, do=0.6, tempo=0.9, cieplo=0.7, wyjscie=0.3, pan=P),
        w(U + 0.06, "skala_tarcie", 0, do=1.0, tempo=1.35, cieplo=0.8, gora=0.8, wejscie=0.08, wyjscie=0.15, pan=0.25), w(U + 0.10, "fala_gasi", -12, do=0.8, wejscie=0.1, wyjscie=0.3, pan=P),
        nazwa(U + 0.17, 0.42, 1.115, db=2.5, plik=GB, pan=0.15, bez_ciszy=True),
        w(g(3.98), "lapa_wpada", -2, tempo=0.65, cieplo=0.8, gora=0.8, pan=0.25), w(g(4.30), "lew_ryk", 2, od=0.30, do=1.0, tempo=0.80, cieplo=0.4, gora=0.7, wejscie=0.04, wyjscie=0.08, pan=0.2),
        w(g(4.30), "tusz_ryk_c", -6, od=0.28, do=0.95, tempo=0.72, cieplo=0.5, gora=0.4, wejscie=0.05, wyjscie=0.1, pan=0.2)]
    lista += [w(g(x), "skala_klap", -8, do=0.18, tempo=t, cieplo=0.7, gora=0.6, wyjscie=0.08, pan=0.2) for x, t in ((4.42, 1.6), (4.47, 1.75), (4.55, 1.5), (4.59, 1.9))] + [
        w(g(4.60), "br_uderzenie", -5, do=0.3, tempo=1.1, cieplo=1.0, gora=0.5, wyjscie=0.12, pan=0.2)]
    lista += kly(K, 6, pan=0.1, nad=True) + [w(K + 0.01, "br_dzwonek", -6, tempo=0.8, wyjscie=0.3, pan=0.15)]
    lista += [w(K + 0.35, "lawa", -10, od=0.45, tempo=0.95, cieplo=0.8, gora=1.0, wejscie=0.05, wyjscie=0.3, pan=0.25), w(Z1, "lawa", -10, od=0.45, do=1.6, tempo=0.85, cieplo=0.8, gora=1.0, wejscie=0.05, wyjscie=0.3, pan=0.25)]
    lista += kly(WAL, -6, do=0.4, tempo=1.25, wyjscie=0.15) + [w(x, "skala_tarcie", -7, od=1.0, do=1.5, tempo=1.5, cieplo=0.8, gora=0.9, wejscie=0.02, wyjscie=0.15, pan=P) for x in (Z1, Z2, Z3)]
    lista += [w(x + 0.02, "lew_ryk", -9 + i, od=2.25, do=2.75, tempo=1.1 - 0.08 * i, cieplo=0.5, gora=0.8, wejscie=0.03, wyjscie=0.2, pan=P) for i, x in enumerate((Z1, Z2, Z3))]
    if gol:
        lista += rozsyp([g(x) for x in (10.30, 10.42, 10.52, 10.61, 10.68, 10.74, 10.79)], "skala_klap", -11, 6, (1.7, 1.1), do=0.2, cieplo=0.8, gora=0.8, wyjscie=0.08, pan=0.15)
        lista += [w(KR, "skala_rozpad", 5, cieplo=0.9, gora=0.8, wyjscie=0.8, pan=0.2, nad=True), w(KR, "br_uderzenie", -1, do=0.9, tempo=0.75, cieplo=1.0, gora=0.4, wyjscie=0.4, pan=0.15)]
        lista += rozsyp([g(x) for x in (11.45, 11.62, 11.90, 12.15, 12.45)], "skala_klap", -9, -4, (1.3, 1.6), do=0.3, cieplo=0.8, gora=0.6, wyjscie=0.12, pan=P)
        return lista + [w(g(12.25), "skala_rozpad", -11, od=1.0, do=2.4, tempo=1.1, cieplo=0.7, gora=0.8, wejscie=0.05, wyjscie=0.4, pan=P), w(g(12.40), "fala_gasi", -13, wejscie=0.1, wyjscie=0.4, pan=0.2),
                        w(g(12.85), "syn_bonk", 2, pan=P, nad=True), w(g(12.85), "karton_glowa", -5, cieplo=0.8, pan=P), w(g(13.80), "fala_otrzasa_b", -11, do=0.6, tempo=1.3, wejscie=0.02, wyjscie=0.2, pan=P)]
    lista += kly(SM, 5, tempo=0.85, pan=0.15, spod=-3, nad=True) + [w(SM + 0.01, "lapa_wybuch", -2, cieplo=0.9, gora=1.0, pan=0.15)] + kly(g(11.27), 0, do=0.4, tempo=1.2, wyjscie=0.15, pan=0.15)
    return lista + [w(g(11.30), "paszcza_bek", -4, od=0.12, do=0.55, tempo=1.7, cieplo=0.5, wyjscie=0.08, pan=0.2), w(g(11.36) + 0.10, "paszcza_bek", 3, od=0.84, do=1.18, tempo=1.05, cieplo=0.6, gora=0.6, wejscie=0.005, wyjscie=0.06, pan=0.2, nad=True),
                    w(LAP, "br_zlapana", 5, cieplo=1.0, gora=0.8, pan=0.2, nad=True), w(LAP + 0.10, "lawa", -5, od=0.45, do=1.1, tempo=1.2, cieplo=0.8, gora=1.2, wejscie=0.04, wyjscie=0.25, pan=0.2, bez_ciszy=True), w(NO + 0.10, "lew_ryk", -7, od=2.2, do=3.0, tempo=0.85, cieplo=0.6, gora=0.6, wejscie=0.08, wyjscie=0.3, pan=0.2),
                    w(NO + 0.42, "miau_b", -2, od=0.55, do=1.62, tempo=0.84, dol=200, gora=0.3, wejscie=0.01, wyjscie=0.15, pan=0.15, nad=True), w(g(13.32), "skala_tarcie", -7, od=0.6, do=2.3, tempo=1.9, cieplo=0.8, gora=0.6, wejscie=0.08, wyjscie=0.25, pan=0.2),
                    w(g(14.35), "wstawka_nazwa", -9, do=0.4, tempo=0.9, wyjscie=0.1, pan=0.1)]


# ------------------------------------------------------------------ Event Horizon
def ksiezyc(t, db, **o):
    return w(t, "syn_orbita", db, **{"cieplo": 0.3, "gora": 0.3, "wyjscie": 0.1, **o})


def dziura(gol):
    ot = g(3.62)  # dziura się otwiera; okrzyk rusza tuż po uderzeniu i kończy się przed klaśnięciem księżyców
    lista = plansze(gol) + [
        w(g(1.30), "krok", -9, tempo=1.7, cieplo=0.6, pan=P), w(g(1.58), "krok", -9, tempo=1.8, cieplo=0.6, pan=P),
        w(KL, "syn_bzum", -3, tempo=1.15, cieplo=0.3, gora=0.4, wyjscie=0.08, pan=P), w(U + 0.12, "plecak", -9, do=0.4, tempo=1.1, wyjscie=0.1, pan=P),
        w(ot, "syn_ssie", -2, koniec=True, wyjscie=0.01, gora=0.4, pan=0.2, tempo=1.7), w(ot, "supernowa", 1, do=0.7, tempo=0.75, cieplo=1.0, gora=0.4, wyjscie=0.4, pan=0.2),
        nazwa(ot + 0.09, 6.13, 7.25, db=2.5, plik=GB, pan=0.15, bez_ciszy=True),
        w(ot + 0.05, "syn_dziura", -8, do=1.5, cieplo=0.4, gora=0.8, wejscie=0.2, wyjscie=0.15, pan=0.2)]
    lista += [w(g(x), "pop", -11, tempo=t, pan=0.25) for x, t in ((3.90, 1.0), (3.98, 1.25), (4.05, 0.85))]
    lista += [ksiezyc(g(4.35), -7, od=0.1, tempo=1.35, pan=-0.45), ksiezyc(g(4.80), -4, od=0.1, tempo=1.7, pan=0.6)]
    lista += [w(K, "skala_klap", 5, do=0.9, cieplo=1.0, gora=0.8, wyjscie=0.3, pan=0.1, nad=True), w(K, "br_uderzenie", 0, do=0.8, tempo=0.9, cieplo=1.0, gora=0.6, wyjscie=0.4, pan=0.1, nad=True),
              w(K + 0.01, "br_dzwonek", -4, tempo=0.65, wyjscie=0.4, pan=0.15), w(K + 0.02, "sonic_kopula", -6, do=1.0, cieplo=0.9, wyjscie=0.5, pan=0.1),
              w(K + 0.20, "syn_dziura", -9, do=2.6, tempo=1.0, cieplo=0.4, gora=0.8, wejscie=0.3, wyjscie=0.6, pan=0.25)]
    lista += [z for i, x in enumerate((Z1, Z2, Z3)) for z in (ksiezyc(x + 0.02, -5 + i, od=0.25, do=0.8, tempo=1.8, pan=P), w(x, "grom_prad", -11 + i, do=0.35, tempo=1.4, wejscie=0.01, wyjscie=0.15, pan=P))] + [lapa(WAL, -6)]
    if gol:
        return lista + [
            w(KR - 0.09, "grom_prad", -4, do=1.1, slizg=(0.9, 2.8), koniec=True, gora=0.5, wejscie=0.2, wyjscie=0.02, pan=0.2, bez_ciszy=True), w(KR - 0.09, "syn_bzum", -8, slizg=(0.8, 1.9), koniec=True, wejscie=0.1, wyjscie=0.02, pan=0.2, bez_ciszy=True),
            w(KR, "supernowa", 6, cieplo=1.0, gora=0.6, wyjscie=0.9, pan=0.15, nad=True), w(KR, "lapa_uderzenie", 1, od=0.09, do=1.2, tempo=0.8, cieplo=1.0, wyjscie=0.5, pan=0.15),
            ksiezyc(g(11.62), -9, tempo=1.3, pan=-0.5), ksiezyc(g(12.05), -10, tempo=1.15, pan=0.6),
            w(NG + 0.10, "kot_karuzela", 0, od=0.12, do=1.45, tempo=2.1, dol=250, gora=0.3, wejscie=0.03, wyjscie=0.1, pan=P, nad=True), w(g(12.38), "pop", 0, tempo=1.1, pan=P),
            w(g(12.56), "br_upadek", -3, tempo=1.1, cieplo=0.8, pan=P), w(g(12.80), "ptaszki", -8, od=0.3, do=1.0, tempo=1.1, wyjscie=0.1, pan=P), w(g(14.66), "plecak", -14, do=0.3, tempo=1.1, wyjscie=0.1, pan=P)]
    return lista + [
        w(SM, "supernowa", 3, do=0.9, tempo=0.7, cieplo=1.0, gora=0.5, wyjscie=0.5, pan=0.15, nad=True), w(SM, "br_zgniecenie", -1, do=0.6, tempo=0.85, cieplo=0.9, gora=0.5, wyjscie=0.3, pan=0.15),
        w(g(11.62) - 0.03, "odplyw", 2, od=0.60, do=1.20, slizg=(0.8, 1.9), koniec=True, cieplo=0.5, gora=0.6, wejscie=0.03, wyjscie=0.03, pan=0.15, bez_ciszy=True),
        w(g(11.62) - 0.03, "syn_ssie", -4, koniec=True, tempo=1.35, wyjscie=0.02, pan=0.15, bez_ciszy=True), w(g(11.62), "syn_plim", 4, sala=0.3, wyjscie=0.5, pan=0.15, nad=True, bez_ciszy=True),
        w(NO, "syn_dzyn", -2, tempo=1.0, pan=0.1), w(NO + 0.06, "syn_dzyn", -3, tempo=1.5, pan=0.3), w(NO + 0.1, "syn_szklo", -14, od=0.9, do=2.4, wejscie=0.15, wyjscie=0.6, pan=0.15),
        w(NO + 0.40, "br_mruk", -6, do=1.0, wejscie=0.05, wyjscie=0.3, pan=0.2), w(g(14.35), "wstawka_nazwa", -9, do=0.4, tempo=0.9, wyjscie=0.1, pan=0.1), w(g(14.72), "plecak", -14, do=0.3, tempo=1.1, wyjscie=0.1, pan=P)]


STRZELCY = {"lod": lod, "grom": grom, "pryzmat": pryzmat, "feniks": feniks, "lew": lew}
BRAMKARZE = {"paszcza": paszcza, "dziura": dziura}
KONIEC_OBRONY = {"lod": 8.45, "grom": 7.70, "pryzmat": 7.90, "feniks": 8.10, "lew": 8.45}  # strzelec po obronie gra dłużej niż dawniej (6,10): lód spada, kotek kicha, tęcza się sypie
WYNIK = {"dziura": SM}  # tu nikt nie łapie piłki w rękawice: uderzeniem wyniku jest połknięcie strzału
PRZED_STRZALEM = {"grom": 5}
WIELKIE = {"feniks": [(g(9.42), 0.12)]}  # własne wielkie uderzenia: tuż przed nimi reszta toru cichnie
