# -*- coding: utf-8 -*-
"""Muzyka odcinka 4: temat małego „A D E …” to dosłownie „o krok za mało”. W całym odcinku urywa się na E, jeden stopień przed domem: na planszy, przy „pof” w pierwszej połowie, w miarce urzędnika i przy ostatnim „pof”. Dopiero GOL3 daje czwartą nutę, Fis, i to ona rozwiązuje buczek z 0:1.
Ośmioro gra na ośmiu instrumentach (goryl tuba, tata róg, gołąb fagot, kotek shamisen, urzędnik marimba, Lady Eight klawesyn, mama flet, mały pizzicato). W pierwszej połowie każdy gra te same nuty, ale swoim tempem; w stosie łap każdy kładzie jedną nutę akordu, mały ostatnią; w drugiej połowie grają razem, a w `niesiemy` dochodzą po kolei.
Dziewiątka: Des-dur i motyw F Es C As z odcinka 3; w `wolne` pierwszy raz zwyczajnie, na samym fortepianie, a po „nikogo” w tonacji drużyny.
PYTHONUTF8=1 python -B swiat/film_anime/odc4/muzyka.py               → robocze/film_anime4/dzwiek/muzyka_surowa.npy (liczy tylko zmienione części; miks robi dzwiek.py)
PYTHONUTF8=1 python -B swiat/film_anime/odc4/muzyka.py bilans        → to samo i głośność grup instrumentów w każdej części
PYTHONUTF8=1 python -B swiat/film_anime/odc4/muzyka.py czesc <nazwa> → jedna część
Zespół, instrumenty i liczenie części: ../muzyka.py, ../muzyka_instrumenty.py i ../odc3/muzyka.py (wczytane, nie skopiowane)."""
import hashlib, importlib.util, inspect, math, os, sys
os.environ.update(ODC="4", OMP_NUM_THREADS="2", OPENBLAS_NUM_THREADS="2")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: moduł z odcinka 3 bierze potem te same)
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("muzyka_odc3", os.path.join(OD.WSP, "odc3", "muzyka.py")); D = importlib.util.module_from_spec(_p); sys.modules["muzyka_odc3"] = D; _p.loader.exec_module(D); os.environ["ODC"] = "4"
M, Z, od, do, U, rowno, Odcinek, pad, marimba, tutti, C, TAL, SUS, serce, P, R = D.M, D.Z, D.od, D.do, D.U, D.rowno, D.Odcinek, D.pad, D.marimba, D.tutti, D.C, D.TAL, D.SUS, D.serce, D.P, D.R
T = [69, 74, 76, 78]  # temat: A D E | Fis
_p = importlib.util.spec_from_file_location("chwile_odc4", os.path.join(TU, "chwile.py")); CH = importlib.util.module_from_spec(_p); _p.loader.exec_module(CH); kawalki = CH.kawalki  # przerwy w kwestiach i chwile ze scen


def gra(o, kto, f, n, dl=4, db=0.0, sala=0.22, los=0.0):  # ośmioro z drużyny, każdy na swoim instrumencie
    if kto == "goryl": o.p("tuba_s" if dl < 8 else "tuba", f, n, dl, -8 + db, 1.0, -0.25, sala, los)
    elif kto == "tata": o.p("rogi_s" if dl < 8 else "rogi", f, n, dl, -9 + db, 0.8, 0.3, sala, los)
    elif kto == "golab": o.p("fagot", f, n, dl, -8 + db, 0.8, -0.1, sala, los)
    elif kto == "kotek": o.shamisen(f, n, dl, -11 + db, sala, 0.15)
    elif kto == "urzednik": marimba(o, f, n, -9 + db, dl)
    elif kto == "dama": o.g("klawesyn", f, n, dl, -11 + db, 106, 0.35, sala, los)
    elif kto == "mama": o.p("flet_s", f, n, dl, -11 + db, 0.8, -0.35, sala, los)
    else: o.p("pizz", f, [n, n + 12], dl, -6 + db, 0.8, 0.0, sala, los); o.p("glock", f, n + 12, dl + 3, -19 + db, sala=sala + 0.1, los=los)


def werble(o, a, b, k, db0, db1):  # tremolo werbla: k klatek między uderzeniami
    m = rowno(a, b, max(2, int((b - a) / k)))
    for i, f in enumerate(m): o.u("werbel", f, 0.35 + 0.3 * i / len(m), db0 + (db1 - db0) * i / len(m), 0.1, 0.15, los=0.12)


def aksamit(o, f, d, db=-20, n=(37, 56, 60, 63, 65)):  # świat Dziewiątki: bas, piano elektryczne, smyczki
    o.g("akbas", f, n[0], d * 0.8, db + 9, 92, 0, 0.25); o.g("ep", f + 0.4, list(n[1:]), d, db + 1, 74, 0.15, 0.4); pad(o, f, [n[0] + 12, *n[1:]], d + 2, db - 4, 0.3, 0.55)


# ------------------------------------------------------------------ części
def wyjscie(W):  # lis sam na wielkim boisku: aksamit; ośmiu wyskakuje na wibrafonie; goryl liczy na fagocie i brakuje mu palców; werbel i kotły pod komentatora, gwizdek ucina
    s = "otwarcie"; o = Odcinek(U(s, 2) - 2, Z.gwizdek + 0.5, 0.02, 1.8, naz="wyjście"); W.append(o); a = U(s, 2)
    aksamit(o, a, Z.kopie - a, -20); o.g("szczotki", a, 40, 10, -20, 80, -0.2, 0.2); o.g("wibrafon", a, [77, 80], 12, -13, 88, 0.2, 0.55)
    for i, n in enumerate((61, 63, 65, 68, 70, 73, 75, 77)): o.g("wibrafon", Z.kopie + 3 * i, n, 10, -10 + 0.5 * i, 100, 0.35 * (-1) ** i, 0.4); o.p("pizz", Z.kopie + 3 * i, n, 3, -11 + 0.5 * i, pan=0.35 * (-1) ** i, sala=0.3, los=0)
    b = U(s, 3); r = Z.kopie + 27  # wszyscy naraz krzyżują łapy: jeden aksamitny akord i chwila na policzenie
    if r < b - 10: o.g("wibrafon", r, [65, 73, 77, 80], 16, -11, 100, 0, 0.5); o.p("pizz", r, [49, 61, 65], 4, -8, sala=0.35, los=0)
    [gra(o, "golab", b - 6 + 2.4 * i, n, 2, -4) for i, n in enumerate((50, 52, 53, 55, 57))]; [gra(o, "dama", b + 8 + 2.4 * i, n, 2, -8) for i, n in enumerate((69, 71, 72))]; gra(o, "goryl", do("g03") + 1, 37, 5, 1)
    c = U(s, 4); werble(o, c, Z.gwizdek, 1.3, -24, -13); o.kotly(c, 38, 0.8, -8); [o.kotly(f, 38, 0.3 + 0.4 * i / 14, -20 + 0.7 * i, 0.3) for i, f in enumerate(rowno(c + 10, Z.gwizdek, 14))]
    pad(o, c, [38, 50, 57, 62], Z.gwizdek - c, -20, 0.4); o.p("trabki_s", c, [69, 74], 3, -12, sala=0.4); o.p("trabki_s", c + 4, [69, 74, 78], 4, -11, sala=0.4); o.nagranie(SUS + "cresc_1.5s.wav", Z.gwizdek, -13, koniec=True)


def tablica(W):  # plansza: jak w odcinku 3; gdy spadnie ostatnia klapka, A, D, E, a w miejscu czwartej nuty wielkie „klap”
    o = Odcinek(Z.TYTUL, U("mecz1", 1) + 6, 0.12, 2.4, naz="tablica"); W.append(o); b = Z.TYTUL
    o.taiko(b, 1, -3, z=1); o.kotly(b, 38, 1, -4, 1.5); o.p("steinway", b, [26, 38, 45], 34, -8, 0.9, 0, 0.4, wyl=0.4); o.nagranie(C + "Gong 1/gong_mf.wav", b, -17, dl=1.2, wyl=0.6); pad(o, b + 3, [38, 45, 50], 34, -21); a = CH.PUSC + 3
    for i in range(3): f = a + 4 * i; o.p("harfa", f, [T[i], T[i] + 12], 10, -8, sala=0.5, los=0); o.p("pizz", f, T[i], 5, -7, sala=0.4, los=0); o.g("celesta", f, T[i] + 12, 8, -15, 96, 0.1, 0.5)


def kazdy_sobie(W):  # marsz, który ruszył razem, a po trzecim podaniu każdy gra już sam ze sobą; równo idzie tylko marimba urzędnika
    s = "mecz1"; o = Odcinek(Z.podania, Z.reka + 0.4, 0.02, 1.3, naz="każdy sobie"); W.append(o); a, b = Z.podania, Z.lapie; k = 9.0
    for i in range(int((b - a) / k)):
        f = a + k * i; zle = max(0, i - 3); gra(o, "goryl", f + 0.9 * zle, (38, 45)[i % 2] + (zle > 3), 3, -1); o.zestaw_perk(f + 0.5 * zle, "s" if i % 2 == 0 else "d", -9)
        gra(o, "urzednik", f, (62, 57, 66, 57)[i % 4], 3, -3); gra(o, "urzednik", f + k / 2, 57, 2, -7)
    for kto, krok, nuty, start, db in (("tata", 9.0, (57, 62, 57, 62), 4.5, -3), ("golab", 6.6, (57, 50, 52, 53), 0, -3), ("kotek", 7.4, (57, 62, 64, 62), 0, -5), ("mama", 13.0, (81, 86, 88, 85), 0, -3), ("dama", 17.0, (74, 78, 76, 73), 9, -4), ("maly", 11.2, (69, 74, 76), 0, -3)):
        f, i = a + start, 0
        while f < b - 3: rowne = f < a + 3 * k; n = nuty[i % len(nuty)] + (0 if i % 7 != 6 else -1); gra(o, kto, f, n, 3, db); kto == "dama" and [gra(o, kto, f + 1.3 * j, n + (0, 2, 0)[j], 2, db - 3) for j in (1, 2)]; f += k if rowne else krok; i += 1
    o.zestaw_perk(b, "c", -6); o.p("trabki_s", b, [62, 66, 69], 4, -7, sala=0.3); o.kotly(b, 38, 0.8, -7)
    for i, n in enumerate((62, 66, 69, 74, 78, 81, 86, 90)): gra(o, "dama", b + 1.1 * i, n, 4, 1)  # osiem rękawic
    c = (do("g07") + b) / 2; [(o.g("klawesyn", f, n, 7, -17, 100, 0.3, 0.3), o.p("trabki_s", f, n[-1], 4, -19, sala=0.4)) for f, n in ((b + 14, [62, 66, 69]), (c, [62, 67, 71]), (do("g07") - 8, [61, 64, 69]))]; o.p("trabki", do("g07") - 1, [62, 66, 69, 74], 6, -8, sala=0.4)


def trzy_reki(W):  # po każdym „handball” trąbka z tłumikiem siada o pół tonu niżej
    s = "mecz1"; o = Odcinek(Z.reka + 6, U(s, 4) + 0.4, 0.03, 1.4, naz="trzy ręki"); W.append(o); q = kawalki("g08"); q = q if len(q) == 3 else [(od("g08") + 23 * i, od("g08") + 23 * i + 12) for i in range(3)]
    for i, (_, e) in enumerate(q):
        d = (q[i + 1][0] if i < 2 else U(s, 4) - 1) - e - 1.5; o.g("tlumik", e + 1, 62 - i, max(5, d), -9, 108, 0.1, 0.25, atak=0.02, ton=lambda t, i=i: -60 * min(1, t * 6) + (35 * math.sin(2 * math.pi * 5.5 * t) * min(1, t * 3) if i == 2 else 0)); gra(o, "goryl", e + 1, 43 - i, 5, -4); gra(o, "dama", e + 1, 74 - i, 4, -7)


def pedzi(W):  # goryl w galopie: tuba, kotły, rogi; piłka tocząca się do pustej bramki ucina wszystko
    s = "mecz1"; o = Odcinek(U(s, 4) - 1, Z.strzal1 + 0.3, 0.015, 1.2, naz="pędzi"); W.append(o); a, b = U(s, 4), Z.strzal1; k = (b - a) / 12
    for i, f in enumerate(rowno(a, b, 12)):
        o.kotly(f, 38 if i % 3 else 45, 0.7, -11 + 0.3 * i, 0.3); gra(o, "goryl", f, (38, 38, 45)[i % 3], 2, -3 + 0.25 * i); i % 3 != 1 and o.p("wiolonczele_s", f, (50, 50, 57)[i % 3], 2, -12, sala=0.2)
        if i % 3 == 0: o.blacha(f, [n + (0, 0, 3, 5)[i // 3] for n in (50, 57, 62)], 3 * k * 0.8, -13 + i * 0.4, 0.9)


def toczy_sie(W):  # pusta bramka: wiolonczela idzie na palcach za piłką, marimba uprzejmie się odsuwa
    s = "mecz1"; o = Odcinek(Z.strzal1 + 1, Z.GOL1 + 0.3, 0.02, 1.2, naz="toczy się"); W.append(o); a, b = Z.strzal1 + 3, Z.GOL1
    for i, f in enumerate(rowno(a, b, 7)): o.p("wiolonczele_p", f, (38, 45, 41, 45, 38, 45, 37)[i], 5, -12, 0.6, sala=0.3, los=0)
    f = do("g10") - 2; gra(o, "urzednik", f, 57, 3, -4); gra(o, "urzednik", f + 3, 62, 3, -4)


def po_buczku(W):  # 0:1: tryton buczka zostaje w smyczkach i zjeżdża na tubę
    s = "mecz1"; o = Odcinek(Z.GOL1 + 6, U(s, 6) + 3, 0.12, 1.8, naz="po buczku"); W.append(o); a, b = Z.GOL1 + 8, U(s, 6)
    o.p("tremolo", a, [61, 67], b - a, -21, 0.5, 0, 0.4, szybko=0.3); pad(o, a, [37, 49, 55], b - a, -23, 0.4); gra(o, "goryl", do("g11") + 0.5, 43, 3, -2); gra(o, "goryl", do("g11") + 4, 37, 6, 0)


def szansa(W):  # pusta bramka i mały: smyczki wstrzymują oddech; rozbieg: A, D, E, a zamiast czwartej nuty „pof”; jęk: smyczki zjeżdżają
    s = "mecz1"; o = Odcinek(U(s, 6), U(s, 7) + 2, 0.10, 2.0, naz="szansa"); W.append(o); a = U(s, 6)
    o.p("skrzypce", a, [81, 88], Z.POF - a - 1, -21, 0.4, 0.1, 0.5, szybko=0.3, wyl=0.05)
    for i, f in enumerate(rowno(Z.bieg, Z.POF, 3)): gra(o, "maly", f, T[i], 4, 1 + i); o.p("wiolonczele_p", f, (38, 45, 49)[i], 4, -9 + i, sala=0.25, los=0)
    f = od("g12") - 2; d = U(s, 7) - f; zj = lambda t: -520 * min(1.0, t / 1.3) ** 1.4
    o.p("wiolonczele", f, [45, 52], d, -15, 0.7, -0.2, 0.4, ton=zj); o.p("altowki", f, 61, d, -15, 0.7, 0.2, 0.4, ton=zj); o.p("skrzypce", f, [67, 73], d, -16, 0.7, 0.1, 0.4, ton=zj); o.g("oo", f, [57, 64], d, -18, 96, 0, 0.5, ton=zj)


def o_krok(W):  # jego uprzejmość: aksamit; po „o krok” motyw F Es C As; na końcu mały zostaje z samym E
    s = "mecz1"; o = Odcinek(U(s, 7), U("szatnia", 1) + 2, 0.12, 2.8, naz="o krok"); W.append(o); a = U(s, 7); e = do("g13")
    aksamit(o, a + 1, (e - a) * 0.55, -20); aksamit(o, a + 1 + (e - a) * 0.55, (e - a) * 0.45 + 8, -20, (42, 58, 61, 65, 68)); f = e - 1
    for n, d in ((77, 3), (75, 2), (72, 2), (68, 8)): o.g("wibrafon", f, n, d + 8, -11, 88, 0.2, 0.55); f += d
    f = Z.koniec1 + 12; o.p("harfa", f, 76, 16, -12, sala=0.6, los=0); o.g("szkatulka", f, 88, 14, -16, 90, 0, 0.6); pad(o, f - 6, [38, 45], U("szatnia", 1) - f + 8, -25, 0.5, gm=False)


def klotnia(W):  # tuba kontra klawesyn; po „no we” fagot zostaje sam i milknie
    s = "szatnia"; o = Odcinek(U(s, 1), Z.pof1 - 4, 0.25, 1.6, naz="kłótnia"); W.append(o); a = U(s, 1); [gra(o, "goryl", a + 7 + 5 * i, n, 3, -4) for i, n in enumerate((38, 45))]
    f = do("g15") - 1; [gra(o, "dama", f + 1.2 * i, n, 3, -3) for i, n in enumerate((81, 80, 81))]; q = kawalki("g16"); f = q[0][1] + 1; gra(o, "golab", f, 45, 3, -4); gra(o, "golab", f + 4, 44, 5, -4)
    pad(o, do("g16") - 6, [38, 45], Z.pof1 - do("g16") - 2, -26, 0.4, gm=False)


def miarka(W):  # po każdym „ippo” jedna nuta pozytywki: A, D, E; przy „never missed” smyczki otwierają się, ale F jeszcze nie ma
    s = "szatnia"; o = Odcinek(U(s, 3), U(s, 5) + 4, 0.3, 3.0, naz="miarka", blask=(0, 3, 0)); W.append(o); q = kawalki("g17", 8); q = q if len(q) == 3 else [(od("g17") + 22 * i, od("g17") + 22 * i + 12) for i in range(3)]
    for i, (_, e) in enumerate(q): o.g("szkatulka", e + 2, [T[i], T[i] + 12], 22, -8, 96, 0.1, 0.45); o.g("celesta", e + 2, T[i] + 12, 14, -17, 84, 0.1, 0.5)
    a = U(s, 4) - 2; b = U(s, 5) + 2; pad(o, a, [34, 46, 53, 57], b - a, -21, 0.7); o.p("skrzypce", od("g18") + 6, 74, b - od("g18") - 6, -19, 0.35, 0.1, 0.6, szybko=0.6, wyl=0.5); o.p("altowki", od("g18") + 20, 64, b - od("g18") - 20, -20, 0.35, -0.2, 0.6, szybko=0.6, wyl=0.5)


def pomysl(W):  # myśl rodzi się na pizzicato; kotek wstaje: róg; stos łap: każda łapa to instrument i nuta F-dur, najmniejsza ostatnia i najwyższa
    s = "szatnia"; o = Odcinek(U(s, 5) + 1, Z.drzwi + 0.5, 0.05, 2.4, naz="pomysł"); W.append(o); a = U(s, 5); q = kawalki("g19"); m = q[1][0] if len(q) > 1 else od("g19") + 20
    pad(o, a + 2, [41, 48, 57, 62], od("g19") + 14 - a, -23, 0.5); pad(o, m, [46, 53, 57, 62], do("g19") - m + 2, -21, 0.25)
    for i, f in enumerate(rowno(m, do("g19"), 4)): gra(o, "maly", f, (69, 72, 74, 76)[i], 4, -7 + i)
    e = do("g19") + 1; o.linia("rogi", [(e, 57, 6), (e + 6, 60, 6), (e + 12, 65, max(10, Z.dlonie4 - e - 14))], -13, sala=0.5, pan=0.25, sila=0.6); pad(o, e, [41, 53, 57, 60], Z.dlonie4 - e, -20, 0.25); o.p("wiolonczele_p", U(s, 6), 41, 6, -10, sala=0.3)
    b = Z.dlonie4; konc = Z.drzwi - b
    for kto, x, n in (("kotek", 0, 53), ("goryl", 2, 29), ("dama", 4, 57), ("dama", 6, 60), ("tata", 7, 65), ("urzednik", 8, 69), ("mama", 9, 72), ("golab", 10.5, 41)): dlugo = kto in ("goryl", "tata", "mama", "golab"); gra(o, kto, b + x, n, konc - x if dlugo else 6, -1.5, 0.35); o.p("wiolonczele" if n < 55 else "altowki" if n < 63 else "skrzypce", b + x, max(n, 41), konc - x, -17, 0.6, sala=0.4, wyl=0.3)
    f = b + CH.LAPY["maly"]; gra(o, "maly", f, 77, 8, -1, 0.4); o.p("harfa", f, [77, 89], 12, -14, sala=0.5, los=0)


def pierwszy_platek(W):  # drzwi: harfa i smyczki w bieli; po „snow” rodzice kładą się na brzuchach: róg i flet zjeżdżają
    s = "szatnia"; o = Odcinek(Z.drzwi, Z.polowa2 + 0.4, 0.03, 2.8, naz="płatek", blask=(1, 4, 0.2)); W.append(o); b = Z.drzwi
    for i, n in enumerate((53, 57, 60, 65, 67, 69, 72, 77, 79, 81, 84, 89)): o.p("harfa", b + 0.8 * i, n, 14, -11, pan=-0.4 + 0.07 * i, sala=0.5, los=0)
    pad(o, b, [41, 53, 60, 64, 67], Z.doslizgu - b + 4, -17, 0.2); o.p("skrzypce", b, [77, 84], Z.doslizgu - b, -18, 0.5, 0.1, 0.6, szybko=0.3, wyl=0.4); [o.g("celesta", f, n, 8, -15, 88, 0.3 * (-1) ** i, 0.55) for i, (f, n) in enumerate(zip(rowno(b + 9, Z.doslizgu, 6), (88, 84, 91, 86, 89, 96)))]
    f = Z.doslizgu; sl = lambda t: -700 * min(1.0, t / 0.35) ** 1.3; o.p("rogi", f + 1, 60, 9, -9, 0.8, 0.25, 0.25, ton=sl); o.p("flet_s", f + 8, 79, 9, -10, 0.8, -0.25, 0.25, ton=sl); [o.kotly(f + 10 + 6 * i, (41, 48)[i], 0.6, -9, 0.4) for i in (0, 1)]


def razem(W):  # druga połowa: te same osiem instrumentów, jeden krok
    s = "snieg"; o = Odcinek(Z.polowa2, U(s, 2) + 1, 0.02, 1.6, naz="razem"); W.append(o); a, b = Z.polowa2 + 2, U(s, 2); k = (b - a) / 8; BAS, AK = (38, 45, 43, 45, 38, 45, 43, 45), ((62, 66), (61, 64), (62, 67), (61, 64))
    for i in range(8):
        f = a + k * i; gra(o, "goryl", f, BAS[i], 3, 0); gra(o, "golab", f, BAS[i] + 12, 3, -3); [gra(o, "tata", f + k / 2, n, 3, -3) for n in AK[i // 2 % 4]]; o.zestaw_perk(f, "s", -7); werble(o, f + k / 2, f + k, k / 4, -15, -13); o.zestaw_perk(f + k / 2, "d", -5)
        [gra(o, "urzednik", f + k / 4 * j, (62, 66, 69, 66)[j], 2, -6) for j in range(4)]
    for i, (n, d) in enumerate(((69, 2), (74, 2), (76, 1), (74, 1), (76, 2))): f = a + k * sum((2, 2, 1, 1, 2)[:i]); [gra(o, kto, f, n + g, k * d * 0.8, db) for kto, g, db in (("mama", 12, 0), ("dama", 0, -2), ("maly", 0, -1), ("kotek", -12, -3))]
    o.zestaw_perk(a, "c", -7)


def krag(W):  # dziewięciu dookoła: serce i ciemny dół; jego zaproszenie jest ciepłe, skrzypce solo tęsknią w przerwie
    s = "snieg"; o = Odcinek(U(s, 2), Z.strzalK - 3, 0.02, 2.4, naz="krąg"); W.append(o); a = U(s, 2); q = kawalki("g23"); p = q[0][1]
    o.p("tremolo", a, [57, 61], p - a, -22, 0.5, 0, 0.4, szybko=0.3); pad(o, a, [37, 49], p - a, -20, 0.2); [o.wlej(serce(0.8), a + k, -9, gr="perkusja") for k in (0, 6)]
    aksamit(o, p, Z.strzalK - 3.5 - p, -19, (42, 58, 61, 65, 68)); o.p("solo", p + 1, 77, 9, -13, 0.5, 0.1, 0.6, szybko=0.1, wyl=0.3); o.p("solo", p + 10, 75, max(12, do("g23") - p), -16, 0.4, 0.1, 0.6, szybko=0.1, wyl=0.4); o.nagranie(SUS + "cresc_1.5s.wav", Z.strzalK - 3.5, -11, koniec=True)


def lew(W):  # SUPERNOVA LION: huk kopnięcia zostaje sam, pod nim tylko bębny; od ryku dwa stopnie w górę, chór i trąbki; cięcie na bramkę urywa wszystko
    s = "snieg"; o = Odcinek(Z.strzalK, Z.BRAMA + 0.4, 0.04, 1.6, klej=0.8, naz="lew", blask=(2, 6, 0.3)); W.append(o); a, b = Z.LEW, Z.BRAMA; k = (b - a) / 2; o.huk(Z.strzalK, -5, gong=True)
    for i, (n, ak, tr) in enumerate(((38, (57, 62, 65), (74, 77)), (34, (58, 62, 65), (77, 82)))):
        f = a + k * i; tutti(o, f, k + 0.3, n, [*ak, ak[0] + 12], -1 + 0.5 * i); o.taiko(f, 1, -5, z=40 + i); o.taiko(f + k / 2, 0.8, -8, "sredni", 0.3, z=i); o.shamisen(f, [ak[0], ak[1]], 5, -11); [o.p("trabki", f + k / 2 * q, x, k / 2, -5, sala=0.35) for q, x in enumerate(tr)]
    werble(o, a + k, b, 1.2, -20, -9)


def brama(W):  # NINE-TAIL GATE: aksamit; dziewięć ogonów to te same nuty, które w pierwszej scenie wyprowadziły kopie; kotły niosą lwa z daleka; tarcza zamyka się na najniższym Des
    s = "snieg"; o = Odcinek(Z.BRAMA, Z.STARCIE + 0.3, 0.03, 2.2, naz="brama"); W.append(o); a, c, b = Z.BRAMA, CH.ZATRZASK, Z.STARCIE
    aksamit(o, a, b - a, -17); o.chor(a, [49, 56], c - a, -20, 90, 0.3, 0.6, oo=True); o.p("tremolo", a, [56, 61], b - a, -20, 0.6, 0, 0.35, szybko=0.5)
    for i, (f, n) in enumerate(zip(CH.FSZ, (61, 63, 65, 68, 70, 73, 75, 77, 80))): o.g("wibrafon", f, n, 8, -11 + 0.4 * i, 100, 0.35 * (-1) ** i, 0.45); o.p("pizz", f, [n, n + 12], 3, -11 + 0.4 * i, pan=0.35 * (-1) ** i, sala=0.3, los=0)
    [o.kotly(f, 37, 0.2 + 0.6 * i / 22, -24 + 14 * i / 22, 0.3) for i, f in enumerate(rowno(a + 8, b, 22))]
    o.nagranie(C + "Gong 1/gong_mf.wav", c, -10, dl=1.0, wyl=0.5); o.blacha(c, [37, 49, 56, 61], b - c + 1, -8); o.taiko(c, 1, -5, z=9); o.p("wiolonczele", c, [37, 49], b - c, -8)


def starcie(W):  # lew kontra tarcza: jeden drżący dźwięk we wszystkich smyczkach, coraz głośniej i o włos wyżej; bębny się zagęszczają; pęknięcie ucina wszystko w pół ruchu
    s = "snieg"; o = Odcinek(Z.STARCIE, CH.CP + 0.4, 0.008, 1.2, klej=0.6, naz="starcie", blask=(1, 5, 0.3)); W.append(o); a, b = Z.STARCIE, CH.CP; d = (b - a) / S.KL; up = lambda t: 130 * min(1.0, t / d) ** 2
    o.huk(a, -1); [o.p("tremolo", a, n, b - a + 2, -8, 0.95, q, 0.3, szybko=0.1, ton=up) for n, q in ((57, -0.3), (69, 0.3), (81, 0.0))]; o.g("smyczki", a, [69, 81], b - a + 2, -17, 100, atak=0.3)
    f, k, i = a + 6.0, 5.0, 0
    while f < b - 0.8: o.taiko(f, 0.6 + 0.4 * (f - a) / (b - a), -9 + 5 * (f - a) / (b - a), "sredni", 0.35 * (-1) ** i, z=60 + i); f += k; k = max(1.25, 0.8 * k); i += 1


def wyrownanie(W):  # siatka: D-dur, ale bez końca zdania; jest 1:1 i nic się nie zmieniło
    s = "snieg"; b, e = Z.GOL2, U(s, 4); o = Odcinek(b, e + 4, 0.15, 2.6, klej=0.8, naz="wyrównanie", blask=(2, 6, 0.3)); W.append(o)
    c = CH.CK + 4; o.huk(b, 1); tutti(o, b, c - b, 38, [57, 62, 66, 69], -2); o.p("trabki", b, 74, c - b, -7, sala=0.4); o.p("skrzypce", b, [74, 86], c - b, -8, sala=0.4)
    pad(o, c - 3, [45, 57, 61, 64], e - c + 5, -15, 0.2); o.p("solo", c, 73, e - c + 2, -12, 0.5, 0.1, 0.6, szybko=0.15, wyl=0.3)  # kotek stoi sam: orkiestra odchodzi, zostaje cis, które nie wraca do domu


def jeden_na_jeden(W):  # on szczęśliwy: Des-dur na wiolonczeli; dwie takie same nuty (1:1) z odcinka 3; daleko z boku A, D, E małego
    s = "snieg"; o = Odcinek(U(s, 4) + 2, Z.strzal2 + 0.3, 0.05, 2.8, naz="jeden na jeden"); W.append(o); a, b = U(s, 4) + 3, U(s, 5)
    aksamit(o, a, b - a, -20); f = do("g25") - 3; [o.p("solo", f + g, n, d, -16, 0.4, 0.1, 0.6, szybko=0.1, wyl=0.3) for g, n, d in ((0, 77, 5), (5, 80, 8))]
    [o.p("harfa", b + 1 + 6 * i, [69, 81], 14, -9, pan=(-0.6, 0.6)[i], sala=0.6, los=0) for i in (0, 1)]; pad(o, b + 2, [45, 52], do("g26") - b, -24, 0.5, gm=False)
    for i, f in enumerate(rowno(Z.macha + 1, Z.strzal2, 3)): gra(o, "maly", f, T[i], 5, -6, 0.6); o.p("harfa", f, T[i] + 12, 10, -16, sala=0.6, los=0)


def trzyma(W):  # goryl stoi: tuba i puzony pchają pod prąd; wyrzut: wszystkie smyczki do góry
    s = "niesiemy"; o = Odcinek(Z.strzal2, U(s, 2) + 0.5, 0.02, 1.8, naz="trzyma"); W.append(o); a, b, c = Z.strzal2, Z.trzyma4, Z.rzut
    o.kotly(a, 38, 0.9, -6); o.blacha(b, [26 + 12, 45, 50], 5, -5, 1.0, True); o.taiko(b, 1, -4, z=7); gra(o, "goryl", b, 38, c - b, 1); o.p("puzony", b + 2, [45, 50, 51], c - b - 2, -14, 0.8, 0.2, 0.3, szybko=0.3); o.p("tremolo", b, [57, 62, 63], c - b, -18, 0.7, 0, 0.35, szybko=0.4)
    [o.kotly(f, 38, 0.3 + 0.5 * i / 16, -20 + 0.6 * i, 0.3) for i, f in enumerate(rowno(b + 6, c, 16))]; e = U(s, 2)
    for i, n in enumerate((50, 54, 57, 62, 66, 69, 74, 78)): o.p("skrzypce_s" if n > 60 else "wiolonczele_s", c + (e - c) / 8 * i, n, 2, -9, sala=0.3)
    o.taiko(c, 0.9, -5, "sredni", z=8)


def sekundy(W):  # dziesięć sekund: klocek tyka, smyczki drżą
    s = "niesiemy"; o = Odcinek(U(s, 2), Z.slizg + 0.4, 0.02, 1.2, naz="sekundy"); W.append(o); a, b = U(s, 2), Z.slizg
    for i, f in enumerate(rowno(a, b, 8)): o.nagranie(C + "Woodblock/wood_click_%s.wav" % ("mp", "pp_rr1")[i % 2], f, -9, 0.3 * (-1) ** i, 0.2); gra(o, "goryl", f, (38, 45)[i % 2], 2, -5 + 0.3 * i)
    o.p("tremolo", a, [69, 74], b - a, -18, 0.7, 0, 0.35, szybko=0.3); werble(o, a, b, 1.6, -26, -15)


GALOP = ((74, 78), (76, 79), (78, 81), (79, 83), (81, 86), (79, 83), (78, 81), (76, 79))  # flet mamy i róg taty w tercjach


def galop(o, a, b, k, kto, od_=0, db=0.0):  # wspólny bieg: każdy, kto niesie, dokłada swój instrument
    for i, f in enumerate(rowno(a, b, max(1, round((b - a) / k)))):
        j = i + od_; "goryl" in kto and gra(o, "goryl", f, (38, 45, 43, 45)[j // 2 % 4], 2, -2 + db) if j % 2 == 0 else None
        if "mama" in kto: gra(o, "mama", f, GALOP[j % 8][1] + 0, 3, -1 + db)
        if "tata" in kto and j % 2 == 0: gra(o, "tata", f, GALOP[j % 8][0] - 12, 4, 0 + db)
        if "maly" in kto: gra(o, "maly", f, (62, 69, 66, 69)[j % 4], 2, -5 + db)
        if "urzednik" in kto: gra(o, "urzednik", f, (50, 57, 54, 57)[j % 4], 2, -3 + db); gra(o, "urzednik", f + k / 2, 57, 1.5, -8 + db)
        if "dama" in kto and j % 2 == 0: gra(o, "dama", f, [GALOP[j % 8][0] - 12, GALOP[j % 8][1] - 12], 3, -3 + db)
        if "golab" in kto: gra(o, "golab", f, (50, 57, 55, 57)[j % 4], 2, -4 + db)
        o.zestaw_perk(f, "s" if j % 4 == 0 else "w" if j % 4 == 2 else "h", -9 + db)


def slizg(W):  # rodzina jedzie: róg, flet, pizzicato; z „excuse me” dochodzi marimba, a po każdym lis pęka na talerzu
    s = "niesiemy"; o = Odcinek(Z.slizg, Z.osiem + 0.3, 0.015, 1.5, naz="ślizg", blask=(1, 3, 0)); W.append(o); a, b = Z.slizg, Z.osiem; k = 4.4; m = od("g29") - 1; j = round((m - a) / k)
    o.zestaw_perk(a, "c", -7); galop(o, a, m, k, ("goryl", "tata", "mama", "maly")); galop(o, m, b, k, ("goryl", "tata", "mama", "maly", "urzednik"), j, 0.5)
    for _, e in kawalki("g29"): o.zestaw_perk(e + 1, "x", -10); gra(o, "urzednik", e + 1, 74, 3, 1)


def osiem(W):  # ośmiu skacze: osiem nut klawesynu biegnie w górę; rękawice zaciskają się i wszystko staje na siedem klatek
    s = "niesiemy"; o = Odcinek(Z.osiem, Z.rachunek + 0.4, 0.03, 1.6, naz="osiem"); W.append(o); a, b = Z.osiem, CH.STOP8
    for i, n in enumerate((62, 66, 69, 74, 78, 81, 86, 90)): f = a + 1 + (b - a - 1) / 8 * i; gra(o, "dama", f, n, 2, 0); o.p("skrzypce_s" if n > 60 else "altowki", f, n, 1.5, -13 + 0.7 * i, sala=0.15)
    gra(o, "dama", b, [62, 74, 90], 1.5, 3, 0.05); o.blacha(b, [38, 50, 57, 62], 1.5, -6, 1.0, True); o.taiko(b, 1, -5, z=9); f = do("g30"); [gra(o, "dama", f - 1 + 1.4 * i, n, 3, -2) for i, n in enumerate((81, 85, 86))]


def dziewiec_minus_osiem(W):  # gołąb liczy: przed „one” osiem nut w dół, na „one” jedna; potem w śniegu stoi już tylko jedna
    s = "niesiemy"; o = Odcinek(Z.rachunek, U("podanie", 1) + 6, 0.20, 2.8, naz="dziewięć minus osiem"); W.append(o); q = kawalki("g31"); p, r = (q[0][1], q[-1][0]) if len(q) > 1 else (do("g31") - 16, do("g31") - 8)
    for i, f in enumerate(rowno(Z.rachunek, p, 6)): gra(o, "golab", f, (50, 57, 55, 57, 50, 57)[i], 2, -7)
    for i, f in enumerate(rowno(p, r, 8)): o.p("pizz", f, (86, 83, 81, 79, 78, 76, 74, 73)[i], 2, -8, pan=0.3 * (-1) ** i, sala=0.25, los=0)
    [gra(o, k, r, n, 6, -1) for k, n in (("golab", 50), ("goryl", 38))]; o.p("wiolonczele_p", r, [38, 50], 8, -8, sala=0.4, los=0)
    b = Z.jeden; o.wlej(serce(1.0), b, -5, gr="perkusja"); o.p("pizz", b, [57, 69], 3, -9, sala=0.15, los=0); pad(o, b, [38, 50], 4, -18, 0.05)  # „jeden”: jedno uderzenie, jedna nuta i cisza (resztę wygasza dzwiek.py, ciszej())


def zanim_strzeli(W):  # prawie nic: serce i jedna niska nuta; zamach próbuje wrócić do ryku lwa; „when I was alone” i ogień gaśnie w ciepły akord; piłka idzie w bok na harfie
    s = "podanie"; o = Odcinek(U(s, 1) + 3, Z.staje4 + 1, 0.25, 3.0, naz="zanim strzeli"); W.append(o); a, z, g, p = U(s, 1), Z.zamach, od("g33") - 1, Z.PODAJE
    o.g("kontrabas", a + 4, 38, z - a, -20, 80, atak=0.4, sala=0.3); f = a + 5
    while f < z - 6: [o.wlej(serce((1.0, 0.7)[i]), f + 6 * i, -6, gr="perkusja") for i in (0, 1)]; f += 21
    ile = max(4, round((g - z) / 1.5)); [o.taiko(f, 0.5 + 0.4 * i / ile, -14 + 8 * i / ile, "sredni", 0.3 * (-1) ** i, z=i) for i, f in enumerate(rowno(z, g, ile))]; o.shamisen(z, [50, 57], 4, -9); o.shamisen(z + (g - z) / 2, [53, 60], 4, -8); o.p("puzony", z, [38, 45, 53], g - z, -13, 0.8, 0, 0.4, szybko=0.25, wyl=0.1); o.chor(z, [57, 62, 65], g - z, -17, 96, 0.2)
    pad(o, g, [34, 46, 53, 57, 60], p - g + 4, -19, 0.35); o.p("solo", g + 6, 74, p - g - 4, -19, 0.4, 0.1, 0.6, szybko=0.3, wyl=0.4)
    for i, n in enumerate((53, 57, 60, 65, 69, 72, 77, 81)): o.p("harfa", p + 1.3 * i, n, 14, -11 + 0.3 * i, pan=-0.4 + 0.1 * i, sala=0.55, los=0)
    o.p("skrzypce", Z.widzi - 2, [84, 88], Z.staje4 - Z.widzi + 2, -21, 0.3, 0.1, 0.6, szybko=0.3, wyl=0.4)


def ostatni_krok(W):  # „one step” pierwszy raz ciepło: róg; przed „pof” muzyka znika; za piłką A, D, E coraz rzadziej i cisza przed ostatnią nutą
    s = "podanie"; o = Odcinek(Z.staje4, Z.cisza4 + 2, 0.35, 2.4, naz="ostatni krok", blask=(0, 3, 0)); W.append(o); a, b = Z.staje4, Z.POF2; d = Z.cisza4 - b; g = do("g34")
    pad(o, a + 4, [41, 53, 57, 60, 64], g - a - 6, -19, 0.5); o.p("rogi", od("g34") + 9, 57, g - od("g34") - 13, -15, 0.45, 0.2, 0.6, szybko=0.3, wyl=0.4)
    for i, x in enumerate((0.20, 0.44, 0.74)): f = b + d * x; o.g("szkatulka", f, [T[i], T[i] + 12], 9, -8 - i, 96, 0, 0.35); o.g("celesta", f, T[i] + 12, 7, -19 - i, 80, 0.1, 0.4)


def czwarta_nuta(W):  # GOL3: Fis, na które czekał cały odcinek, i buczek rozwiązany w D-dur; potem temat cały, w ośmioro i z orkiestrą
    s = "podanie"; o = Odcinek(Z.GOL3, U("wolne", 1) + 3, 0.12, 1.6, klej=0.8, naz="czwarta nuta", blask=(2, 6, 0.3)); W.append(o); a = Z.GOL3; e = U("wolne", 1); k = (e - a) / 11
    o.huk(a, 1, gong=True); tutti(o, a, 3 * k + 0.4, 38, [57, 62, 66, 69], 0); o.p("trabki", a, [66, 78 - 12], 3 * k, -5, sala=0.4); o.p("skrzypce", a, [78, 90], 3 * k + 0.4, -3, sala=0.45); o.g("smyczki", a, [78, 90], 3 * k, -9, 118, atak=0.01); gra(o, "maly", a, 78, 10, 3, 0.4); o.p("harfa", a, [66, 78, 90], 16, -8, sala=0.5, los=0)
    for i, (n, b, ak) in enumerate(((69, 47, (59, 62, 66)), (74, 43, (59, 62, 67)), (76, 45, (57, 61, 64)))):  # A, D, E…
        f = a + k * (3 + 1.5 * i); d = 1.5 * k + 0.3; tutti(o, f, d, b, [*ak, ak[0] + 12], -2 + 0.5 * i); o.p("trabki", f, n, d, -4, sala=0.35); o.p("skrzypce", f, [n, n + 12], d, -4, sala=0.4); o.p("rogi", f, n - 12, d, -5, sala=0.35); gra(o, "maly", f, n, 4, 0); gra(o, "dama", f, n, 4, 0); o.taiko(f, 1, -5, z=50 + i)
    f = round(a + 7.5 * k); o.huk(f, 1); tutti(o, f, e - f + 8, 38, [57, 62, 66, 69], 0); o.p("trabki", f, 78, e - f + 6, -4, sala=0.4); o.p("skrzypce", f, [78, 90], e - f + 8, -3, sala=0.45); o.p("rogi", f, 66, e - f + 6, -5, sala=0.4)
    for i, g in enumerate(rowno(a, e, 11)): o.zestaw_perk(g, "sc" if i in (0, 3) else "sw"[i % 2], -3); gra(o, "goryl", g, (38, 45)[i % 2], 3, -3); [gra(o, "urzednik", g + k / 2 * j, (62, 66, 69, 74)[(2 * i + j) % 4], 2, -5) for j in (0, 1)]


def sam_fortepian(W):  # motyw Dziewiątki bez aksamitu: jedna ręka, potem dwie nuty razem przy „with two”
    s = "wolne"; o = Odcinek(U(s, 1) + 3, Z.koszulka9 + 1, 0.3, 3.4, naz="sam fortepian", blask=(0, 2, 0)); W.append(o); a = U(s, 1) + 14; b = od("g38"); k = (b - a) / 4.2
    for i, (n, x) in enumerate(((77, 0), (75, 1.1), (72, 1.9), (68, 2.9))): o.p("steinway", a + k * x, n, 40, -8, 0.35, 0.05, 0.6, los=0, wyl=0.6)
    o.p("steinway", a, [37, 49, 56], 46, -16, 0.25, -0.1, 0.6, los=0, wyl=0.6); o.p("steinway", do("g38") - 1, [42, 54, 61], 40, -17, 0.25, -0.1, 0.6, los=0, wyl=0.6); q = kawalki("g39"); f = q[0][1] if len(q) > 1 else (od("g39") + do("g39")) / 2
    o.p("steinway", f, 72, 30, -13, 0.3, 0.05, 0.6, los=0, wyl=0.6); o.p("steinway", do("g39") - 1, [65, 69], 26, -10, 0.35, 0.05, 0.6, los=0, wyl=0.6); o.p("steinway", do("g39") - 1, [41, 53], 26, -17, 0.25, -0.1, 0.6, los=0, wyl=0.6)


def wolne_miejsce(W):  # koszulka z 9: dumne pizzicato i róg; po zdaniu małego temat cały, już bez brakującej nuty
    s = "wolne"; o = Odcinek(Z.koszulka9, U(s, 3) + 5, 0.15, 2.0, naz="wolne miejsce"); W.append(o); a, b, e = Z.koszulka9, do("g40"), U(s, 3)
    o.p("wiolonczele_p", a, [41, 53], 6, -6, sala=0.3); gra(o, "maly", a, 72, 4, 0); gra(o, "maly", a + 5, 77, 5, 0); o.p("rogi", a + 5, 65, od("g40") - a, -13, 0.6, 0.25, 0.4, wyl=0.3); pad(o, a, [41, 53, 57, 60], b - a, -22, 0.2)
    for i, f in enumerate(rowno(b, e, 4)): gra(o, "maly", f, (69, 74, 76, 77)[i], 5, -1); o.p("harfa", f, (69, 74, 76, 77)[i], 10, -12, sala=0.4, los=0)


def nikogo(W):  # najmniejszy głos: jedna wysoka nuta; „we don't leave anyone”: F-dur, a w nim jego własny motyw, pierwszy raz w tonacji drużyny
    s = "wolne"; o = Odcinek(U(s, 3) + 2, Z.ogon9 + 0.5, 0.05, 3.2, naz="nikogo", blask=(0, 3, 0)); W.append(o); a, g, b = U(s, 3) + 3, od("g42"), do("g42")
    o.p("solo", a, 80, g - a - 3, -21, 0.3, 0.1, 0.7, szybko=0.5, wyl=0.5); pad(o, a + 4, [37, 44], g - a - 6, -25, 0.6, gm=False); pad(o, g - 2, [41, 53, 57, 60, 65], Z.ogon9 - g + 2, -16, 0.35); o.p("rogi", g, 57, b - g, -18, 0.45, 0.2, 0.5, szybko=0.3)
    f = b - 5; [o.p("steinway", f + x, n, 24, -8, 0.35, 0.05, 0.6, los=0, wyl=0.5) for x, n in ((0, 81), (4, 79), (7, 76), (11, 72))]


def ogon(W):  # ogon podkrada koszulkę: fagot na palcach i wibrafon w tonacji drużyny; Lady Eight na klawesynie, gołąb patrzy
    s = "wolne"; o = Odcinek(Z.ogon9, Z.zdjecie4 + 0.4, 0.03, 1.6, naz="ogon"); W.append(o); a = Z.ogon9
    for i, n in enumerate((65, 69, 72, 77)): o.g("wibrafon", a + 2.6 * i, n, 9, -10, 92, 0.2, 0.4); i % 2 == 0 and gra(o, "golab", a + 2.6 * i, (53, 48)[i // 2], 2, -3)
    o.p("wiolonczele_p", do("g43") + 1, 41, 5, -9, sala=0.3); gra(o, "maly", do("g43") + 3, 77, 3, -4); f = do("g44"); [gra(o, "dama", f - 1 + 1.3 * i, n, 3, -2) for i, n in enumerate((84, 82, 81))]; gra(o, "golab", f + 5, 48, 3, -2)


def zdjecie(W):  # błysk: cała orkiestra na raz; dwa puste miejsca: dwie nuty z pytajnikiem
    s = "cien4"; o = Odcinek(Z.zdjecie4, Z.gasnie + 1, 0.06, 2.0, naz="zdjęcie"); W.append(o); a, b = Z.zdjecie4, Z.gasnie
    tutti(o, a, 6, 41, [57, 60, 65, 69], -2); o.taiko(a, 1, -5, z=12); o.zestaw_perk(a, "c", -6); gra(o, "maly", a, 77, 6, 2)
    for i, (n, x) in enumerate(((69, 6), (72, 9), (74, 12), (77, 15))): [gra(o, k, a + x, n + g, 3, -2) for k, g in (("dama", 0), ("mama", 12), ("urzednik", 0), ("golab", -24))]
    pad(o, a + 18, [41, 53, 60], b - a - 17, -20, 0.2); m = a + 18 + (b - a - 18) * 0.3; k = (b - a - 18) * 0.32
    for i, n in enumerate((69, 76)): o.p("pizz", m + k * i, [n, n + 12], 5, -6, pan=(-0.4, 0.4)[i], sala=0.4, los=0); o.g("celesta", m + k * i, n + 12, 10, -13, 92, (-0.4, 0.4)[i], 0.5)


def zacmienie(W):  # światło gaśnie i orkiestra razem z nim zjeżdża; ciemny chór; oczy: gong i najniższe nuty; ucięte przed „E… hitori?”
    s = "cien4"; o = Odcinek(Z.gasnie, S.N - 1.0, 0.05, 3.0, naz="zaćmienie"); W.append(o); a, b, e = Z.gasnie, Z.oko, S.N; zj = lambda t: -1400 * min(1.0, t / 2.0) ** 1.2
    o.p("skrzypce", a, [65, 69, 72], 40, -15, 0.7, 0, 0.45, ton=zj, wyl=0.4); o.p("wiolonczele", a, [41, 53], 40, -14, 0.7, 0, 0.45, ton=zj, wyl=0.4)
    o.g("kontrabas", a + 20, [25, 37], e - a - 20, -14, 92, atak=0.8, sala=0.4); o.chor(a + 24, [49, 56], b - a - 24, -20, 84, 0.8, 0.7, oo=True); o.p("tremolo", (a + b) / 2, [73, 74], b - (a + b) / 2, -23, 0.5, 0, 0.5, szybko=0.6)
    o.nagranie(C + "Gong 1/gong_fff.wav", b, -8, dl=2.5, wyl=1.2); o.taiko(b, 1, -2, z=13); o.kotly(b, 37, 1, -4, 1.4); o.chor(b, [37, 49, 52, 56], e - b, -11, 116, 0.05, 0.8); o.blacha(b, [25 + 12, 37 + 7, 49, 52], e - b, -8); o.p("wiolonczele", b, [37, 44, 49], e - b, -9, sala=0.4); o.nagranie(SUS + "cresc_1.5s.wav", e - 1, -9, koniec=True)


CZESCI = [wyjscie, tablica, kazdy_sobie, trzy_reki, pedzi, toczy_sie, po_buczku, szansa, o_krok, klotnia, miarka, pomysl, pierwszy_platek, razem, krag, lew, brama, starcie, wyrownanie, jeden_na_jeden, trzyma, sekundy, slizg, osiem, dziewiec_minus_osiem, zanim_strzeli, ostatni_krok, czwarta_nuta, sam_fortepian, wolne_miejsce, nikogo, ogon, zdjecie, zacmienie]
SCENY = dict(wyjscie="otwarcie", tablica="tytul4 mecz1", **dict.fromkeys("kazdy_sobie trzy_reki pedzi toczy_sie po_buczku szansa".split(), "mecz1"), o_krok="mecz1 szatnia", **dict.fromkeys("klotnia miarka pomysl".split(), "szatnia"), pierwszy_platek="szatnia snieg", **dict.fromkeys("razem krag lew brama starcie wyrownanie".split(), "snieg"), jeden_na_jeden="snieg niesiemy", **dict.fromkeys("trzyma sekundy slizg osiem".split(), "niesiemy"), dziewiec_minus_osiem="niesiemy podanie",
             **dict.fromkeys("zanim_strzeli ostatni_krok".split(), "podanie"), czwarta_nuta="podanie wolne", **dict.fromkeys("sam_fortepian wolne_miejsce nikogo".split(), "wolne"), ogon="wolne cien4", zdjecie="cien4", zacmienie="cien4")  # z czego część bierze czas
FALA = dict(starcie=lambda: [(Z.STARCIE, -3), (Z.STARCIE + 3, -7), (CH.CP, 2)])  # głośność części w czasie: nazwa → funkcja zwracająca [(klatka, dB)]
POZIOM = dict(dict.fromkeys(SCENY, 2), sam_fortepian=-4, ostatni_krok=-3, zanim_strzeli=-2, szansa=-1, miarka=5, lew=-1, starcie=0, brama=3)  # o ile dB głośniej cała część (bez liczenia jej od nowa)


def odcisk(c):  # zmienia się, gdy zmieni się zapis tej części, zespół, instrumenty albo czas w jej scenach (sam przesuw całej sceny niczego nie zmienia)
    g = lambda p: open(p, encoding="utf-8").read().split(D.ZNAK)[0].split('"""', 2)[-1]; n = SCENY[c.__name__].split(); a = S.SCENY[n[0]]["od"]; b = S.SCENY[n[-1]]["do"]
    czas = [(k, S.SCENY[k]["od"] - a, S.SCENY[k]["ujecia"], S.SCENY[k]["n"]) for k in n] + [(k, v - a) for k, v in S.ZD.items() if a <= v < b] + [(q["id"], [(x - a, y - a) for x, y in kawalki(q["id"])]) for q in S.GLOSY if a <= q["od"] < b]
    return hashlib.sha1((g(os.path.join(TU, "muzyka.py")) + g(os.path.join(OD.WSP, "odc3", "muzyka.py")) + g(os.path.join(OD.WSP, "muzyka.py")) + inspect.getsource(M.muzyka_instrumenty) + inspect.getsource(c) + (inspect.getsource(galop) + repr(GALOP) if c is slizg else "") + repr(czas) + (inspect.getsource(FALA[c.__name__]) if c.__name__ in FALA else "")).encode()).hexdigest()[:12]


D.__dict__.update({c.__name__: c for c in CZESCI}, CZESCI=CZESCI, SCENY=SCENY, FALA=FALA, POZIOM=POZIOM, odcisk=odcisk)  # liczy, składa i pamięta części wspólny kod z odcinka 3
if __name__ == "__main__":
    D.licz(sys.argv[2]) if sys.argv[1:2] == ["czesc"] else D.main("bilans" in sys.argv)
