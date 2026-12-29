# -*- coding: utf-8 -*-
"""Muzyka odcinka 6: pytanie i odpowiedź. „RED!” rudego to dwie nuty w górę, A i D (banjo i cymbałki, a u dorosłego kotka shamisen); „THREAD!” czarnego to dwie nuty w dół, C i A (klarnet, a u dorosłego Siódemki wiolonczele i klarnet o oktawę niżej). Pytanie zaczyna się tak samo jak temat małego (A D E F).
Dopóki bracia są razem, odpowiedź przychodzi zawsze i zaraz. W `podanie6` spóźnia się o jedno uderzenie serca, a jej drugą nutę oddaje dopiero kopnięcie. W `nikt6` nie ma jej wcale. Gdy schodzą się końce szalika, odzywa się jedna jej nuta. W `tunel6` oba instrumenty grają naraz, każdy w swoim tempie. Razem zagrają dopiero w odcinku 7.
Ostatnia plansza gra samo pytanie, a pierwsze nuty filmu, pod „YOU PASSED”, to odpowiedź: film się zapętla.
Przeszłość: orkiestra z błota i patyków (tuba, fagot, banjo, cymbałki, klarnet, wiadro), trochę obok rytmu i tonu; jej melodia (MEL) to te same dwa zawołania na zmianę: walc w pierwszej kałuży, marsz THE PUDDLES później. W `kaluze6` marsz ma dziurę tam, gdzie wołał rudy.
PYTHONUTF8=1 python -B swiat/film_anime/odc6/muzyka.py               → robocze/film_anime6/dzwiek/muzyka_surowa.npy (liczy tylko zmienione części; miks robi dzwiek.py)
PYTHONUTF8=1 python -B swiat/film_anime/odc6/muzyka.py bilans        → to samo i głośność grup instrumentów w każdej części
PYTHONUTF8=1 python -B swiat/film_anime/odc6/muzyka.py czesc <nazwa> → jedna część
Czas bierze się tylko ze scenariusza i chwile.py, nie z nagrań. Zespół i liczenie części: ../muzyka.py, ../muzyka_instrumenty.py i ../odc3/muzyka.py (wczytane, nie skopiowane)."""
import hashlib, importlib.util, inspect, math, os, sys
os.environ.update(ODC="6", OMP_NUM_THREADS="2", OPENBLAS_NUM_THREADS="2")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: moduł z odcinka 3 bierze potem te same)
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("muzyka_odc3", os.path.join(OD.WSP, "odc3", "muzyka.py")); D = importlib.util.module_from_spec(_p); sys.modules["muzyka_odc3"] = D; _p.loader.exec_module(D); os.environ["ODC"] = "6"
M, Z, od, do, U, rowno, Odcinek, pad, marimba, tutti, C, SUS, serce = D.M, D.Z, D.od, D.do, D.U, D.rowno, D.Odcinek, D.pad, D.marimba, D.tutti, D.C, D.SUS, D.serce
_p = importlib.util.spec_from_file_location("chwile_odc6", os.path.join(TU, "chwile.py")); CH = importlib.util.module_from_spec(_p); _p.loader.exec_module(CH); slowo, wyraz = CH.slowo, CH.wyraz
T, RED, NIT = [69, 74, 76, 77], (69, 74), (72, 69)  # temat małego: A D E F; pytanie rudego: A D; odpowiedź czarnego: C A
MEL = [(RED, 46, (58, 62, 65)), (NIT, 41, (57, 60, 65)), ((67, 72), 48, (55, 60, 64)), ((70, 67), 43, (55, 58, 62)), (RED, 46, (58, 62, 65)), (NIT, 41, (57, 60, 65)), ((67, 69, 70), 48, (55, 58, 64)), ((72, 76, 77), 41, (57, 60, 65))]  # melodia kałuż, osiem półtaktów: rudy, czarny, rudy, czarny, rudy, czarny, obaj, obaj; bas; akord
M.GM.update(gwizd=(0, 78), nylon=(0, 24), harmonijka=(0, 22)); M.GRUPA.update(gm_gwizd="flet", gm_nylon="struny", gm_harmonijka="flet")
d = lambda a, b, m=2.0: max(m, b - a)  # długość od a do b, nigdy zerowa


def gra(o, kto, f, n, dl=4, db=0.0, sala=0.22, los=0.0):  # nasi, każdy na swoim instrumencie z odcinków 4 i 5
    if kto == "goryl": o.p("tuba_s" if dl < 8 else "tuba", f, n, dl, -8 + db, 1.0, -0.25, sala, los)
    elif kto == "golab": o.p("fagot", f, n, dl, -8 + db, 0.8, -0.1, sala, los)
    elif kto == "kotek": o.shamisen(f, n, dl, -10 + db, sala, 0.15)
    elif kto == "urzednik": marimba(o, f, n, -9 + db, dl)
    elif kto == "dziewiatka": o.g("wibrafon", f, n, dl + 6, -11 + db, 94, 0.2, sala + 0.15)
    else: o.p("pizz", f, [n, n + 12], dl, -6 + db, 0.8, 0.0, sala, los); o.p("glock", f, n + 12, dl + 3, -19 + db, sala=sala + 0.1, los=los)


def dz(o, kto, f, n, dl=4, db=0.0, pan=0.0, sala=0.16, ile=1.0):  # orkiestra z błota i patyków: każdy odrobinę obok rytmu i obok tonu
    f = f + 0.4 * ile * M.RND.uniform(-1, 1); c = 15 * ile * M.RND.uniform(-1, 1); t = lambda _: c
    if kto == "banjo": o.p("banjo", f, n, dl, -7 + db, pan=0.25 + pan, sala=sala, los=0, wyl=0.12, ton=t)
    elif kto == "cymbalki": o.g("ksylofon", f, n, dl, -12 + db, 100, -0.35 + pan, sala, ton=t)
    elif kto == "klarnet": o.g("klarnet", f, n, dl, -9 + db, 96, -0.2 + pan, sala + 0.06, atak=0.03, wyl=0.12, ton=t)
    elif kto == "gwizd": o.g("gwizd", f, n, dl, -15 + db, 92, 0.4 + pan, sala + 0.1, ton=t)
    elif kto == "flet": o.p("flet_s", f, n, dl, -13 + db, 0.8, 0.35 + pan, sala, los=0, ton=t)
    elif kto == "fagot": o.p("fagot", f, n, dl, -9 + db, 0.8, -0.15 + pan, sala, los=0, ton=t)
    elif kto == "tuba": o.p("tuba_s", f, n, dl, -8 + db, 0.9, 0.05 + pan, sala, los=0, ton=t)
    elif kto == "skrzypki": o.p("pizz", f, n, dl, -11 + db, 0.7, 0.1 + pan, sala, los=0, ton=t)
    elif kto == "wiadro": o.u("tom14", f, 0.6, -14 + db, 0.3 + pan, sala, 1.5, 0.16)
    elif kto == "beben": o.u("tom22", f, 0.7, -11 + db, pan, sala, 1.05, 0.35)
    else: o.nagranie(C + "Woodblock/wood_click_mp.wav", f, -14 + db, -0.3 + pan, sala)  # patyk


def rudy(o, f, n, dl=5, db=0.0, sala=0.2, dorosly=False):  # „RED”: szarpnięta struna
    if dorosly: o.shamisen(f, n, dl, -9 + db, sala, 0.15)
    else: dz(o, "banjo", f, n, dl, db, 0, sala, 0.6); dz(o, "cymbalki", f, n + 12, 3, -3 + db, 0, sala, 0.6)


def czarny(o, f, n, dl=12, db=0.0, sala=0.35, dorosly=False):  # „THREAD”: ton, który trwa, jak nitka
    if dorosly: o.p("wiolonczele", f, n - 12, dl, -11 + db, 0.55, -0.2, sala, los=0, szybko=0.10, wyl=0.45); o.g("klarnet", f, n - 12, dl, -15 + db, 84, -0.1, sala, atak=0.06, wyl=0.3)
    else: o.g("klarnet", f, n, dl, -9 + db, 92, -0.2, sala, atak=0.04, wyl=0.22); o.p("altowki", f, n - 12, dl, -17 + db, 0.45, -0.3, sala, los=0, szybko=0.08, wyl=0.3)


def nitka(o, a, b, db=0.0, n=93, ton=None, szybko=0.5):  # sama nitka: jeden wysoki, cienki ton, urwany równo w b
    o.p("skrzypce", a, n, d(a, b), -25 + db, 0.3, 0.12, 0.55, los=0, szybko=szybko, wyl=0.03, ton=ton); o.g("smyczki", a, n - 12, d(a, b), -34 + db, 80, -0.1, 0.55, atak=szybko, wyl=0.03, ton=ton)


def kapela(o, takty, koniec, i0=0, db=0.0, pyta=True, odpowiada=True, duza=0, t=0, walc=False):  # melodia kałuż; takty: początki półtaktów; i0: od którego półtaktu melodii; duza: 0 błoto i patyki, 1 dochodzą rogi, smyczki i werbel, 2 cała orkiestra
    for j, f in enumerate(takty):
        e = ((takty[j + 1] if j < len(takty) - 1 else koniec) - f) / 3; mel, b, ak = MEL[(i0 + j) % 8]; b += t; ak = [x + t for x in ak]; r = (i0 + j) % 8; kto = "obaj" if r > 5 else "czarny" if r % 2 else "rudy"
        dz(o, "tuba", f, b if b < 43 else b - 12, 2 * e, db - 1 + duza); dz(o, "wiadro", f, 0, db=db); dz(o, "wiadro", f + e, 0, db=db - 3); dz(o, "patyk", f + 2 * e, 0, db=db + 1)
        for x in ((1, 2) if walc else (2,)): dz(o, "skrzypki", f + e * x, ak, 2, db); dz(o, "fagot", f + e * x, ak[0] - 12, 2, db - 6)
        nuty = [(f, mel[0] + t, 2 * e), (f + 2 * e, mel[1] + t, e)] if len(mel) == 2 else [(f + e * i, n + t, e) for i, n in enumerate(mel)]
        for g, n, dl in nuty:
            if kto != "czarny" and pyta:
                dz(o, "banjo", g, n, dl + 1, db); dz(o, "cymbalki", g, n + 12, 3, db)
                if duza: o.p("trabki" if dl > 4 else "trabki_s", g, n, dl, -9 + db + 3 * (duza > 1), sala=0.3); o.p("skrzypce_s" if dl < 5 else "skrzypce", g, n + 12, dl, -12 + db + 2 * (duza > 1), sala=0.3)
            if kto != "rudy" and odpowiada:
                dz(o, "klarnet", g, n, dl, db); dz(o, "fagot", g, n - 12, 3, db - 3)
                if duza: o.p("rogi", g, n - 12, dl, -8 + db + 3 * (duza > 1), 0.9, 0.3, 0.3, los=0); o.p("wiolonczele", g, n - 12, dl, -12 + db + 2 * (duza > 1), 0.9, -0.3, 0.25)
        if duza:
            for i in range(3): o.p("wiolonczele_s", f + e * i, (b - 12 if b > 45 else b) + (0, 12, 12)[i], 1.6, -11 + db, sala=0.15); o.p("altowki_s", f + e * i, ak[(0, 2, 1)[i]], 1.4, -14 + db, pan=0.3, sala=0.15)
            o.zestaw_perk(f + 2 * e, "d", 1 + db); o.taiko(f, 0.6, -13 + db + 2 * duza, "sredni", 0.1, z=j)
        if duza > 1: o.smyczki(f, [b + 12, *ak, ak[0] + 12], 3 * e, -13 + db); o.blacha(f, [b if b < 43 else b - 12, b, ak[0], ak[1]], 2 * e, -10 + db); o.zestaw_perk(f, "s", -3 + db); o.zestaw_perk(f + 2 * e, "w", -5 + db); o.kotly(f, b if b < 46 else b - 12, 0.7, -9 + db, 0.5)


def obietnica(o, a, b, e, db=0.0):  # „skacz pierwszy. …ja tam będę”: B-dur, w którym A czeka, i F-dur, który je odbiera na C i A; te same nuty o północy i o świcie
    pad(o, a, [46, 53, 57, 62], d(a, b) + 3, -21 + db, 0.35); o.p("harfa", a, [46, 58], 20, -17 + db, sala=0.5, los=0); pad(o, b, [41, 53, 60, 65], d(b, e), -20 + db, 0.35); o.p("harfa", b, [41, 53], 24, -15 + db, sala=0.5, los=0)
    k = d(b, e) * 0.42; czarny(o, b + 2, 72, k, -2 + db, 0.45); czarny(o, b + 2 + k, 69, d(b + 2 + k, e), -2 + db, 0.45)


def daszek(o, f, dl, db=0.0):  # łapa nad głową: wysoko rozpięta kwinta, a pod nią jedno powtarzane A, na które już nie pada; te same nuty przy koszulkach i na dachu
    pad(o, f, [41, 53, 60, 67], dl, -20 + db, 0.4, 0.55); o.p("harfa", f, [77, 84], 30, -13 + db, sala=0.6, los=0); o.g("celesta", f, [89, 96], 20, -24 + db, 84, 0.1, 0.6); o.p("solo", f + 1, 84, dl, -23 + db, 0.35, 0.1, 0.6, szybko=0.3, wyl=0.5)
    [o.p("pizz", f + x, 69, 4, -11 + db - 2 * i, 0.5, sala=0.4, los=0) for i, x in enumerate((7, 14, 21)) if x < dl]


def mlody(o, f, k=2.4, db=0.0, n=(77, 75, 72, 68), sala=0.4):  # młody Nine: motyw dorosłego Dziewiątki (F Es C As) na celeście i klawesynie
    for i, x in enumerate(n): o.g("celesta", f + k * i, x, 9, -11 + db, 92, 0.25, sala); o.g("klawesyn", f + k * i, x - 12, 4, -18 + db, 96, 0.3, sala)


def aksamit(o, f, dl, db=-20, n=(37, 56, 60, 63, 65)):  # świat Dziewiątki: bas, piano elektryczne, smyczki
    o.g("akbas", f, n[0], dl * 0.8, db + 9, 92, 0, 0.25); o.g("ep", f + 0.4, list(n[1:]), dl, db + 1, 74, 0.15, 0.4); pad(o, f, [n[0] + 12, *n[1:]], dl + 2, db - 4, 0.3, 0.55)


def werble(o, a, b, k, db0, db1):  # tremolo werbla: k klatek między uderzeniami
    m = rowno(a, b, max(2, int((b - a) / k)))
    for i, f in enumerate(m): o.u("werbel", f, 0.35 + 0.3 * i / len(m), db0 + (db1 - db0) * i / len(m), 0.1, 0.15, los=0.12)


def tremolo_kotlow(o, a, b, n, db0, db1, k=1.6):
    m = rowno(a, b, max(2, int((b - a) / k)))
    for i, f in enumerate(m): o.kotly(f, n, 0.25 + 0.6 * i / len(m), db0 + (db1 - db0) * i / len(m), 0.3)


# ------------------------------------------------------------------ części
def lampa(W):  # pierwsze nuty filmu to odpowiedź: C pod „podałeś”, A pod „jemu”; uśmiech trwa cztery klatki i ma dwie nuty, które wracają przy „uśmiechnął się”
    s = "lampa6"; o = Odcinek(0, U("tytul6", 1) + 0.3, 0.15, 3.0, naz="lampa"); W.append(o); a, b, e = od("g001"), slowo("g001", 1), do("g001")
    pad(o, 1, [38, 45], d(0, od("g002")) - 3, -23, 0.7, gm=False); czarny(o, a + 1, 72, d(a, b) - 1, 1, 0.5, True); czarny(o, b, 69, d(b, e) + 5, 1, 0.5, True)
    f = od("g002"); gra(o, "maly", f + 1, 81, 3, -1); gra(o, "maly", f + 5, 86, 4, 0); f = Z.usmiech; o.p("harfa", f, [77, 81], 4, -9, sala=0.12, los=0, wyl=0.08); o.g("celesta", f, [77, 81], 3.5, -15, 90, 0.1, 0.12, wyl=0.08)
    f, g = Z.lapa, od("g003"); o.p("wiolonczele_p", f, [38, 50], 6, -8, sala=0.35); nitka(o, f + 2, g - 1, 2); o.p("altowki", f + 6, 57, d(f + 6, g), -20, 0.4, 0, 0.4, szybko=0.3, wyl=0.05); o.p("altowki", f + 13, 58, d(f + 13, g), -21, 0.4, 0, 0.4, szybko=0.3, wyl=0.05)
    o.blacha(g, [38, 50, 57, 62, 65], 4, -6, 1.0, True); o.taiko(g, 0.8, -8, z=2); o.p("trabki_s", g, [74, 77], 3, -10, sala=0.3); o.p("tremolo", g + 2, [69, 74, 77], d(g + 2, do("g003")) + 2, -17, 0.7, 0, 0.3, szybko=0.05, wyl=0.05)
    f, g, h = od("g004"), slowo("g004", 1), U(s, 6); pad(o, f, [38, 45, 53, 57], d(f, g), -22, 0.4); pad(o, g, [34, 46, 53, 58], d(g, h), -22, 0.4); o.p("rogi", g, 57, d(g, h) - 3, -18, 0.5, 0.25, 0.5, szybko=0.15, wyl=0.5)
    for f, x in CH.KULEJE: o.p("wiolonczele_p", f, 38 if x == "zdrowa" else 45, 5, -9 - 5 * (x == "chora"), sala=0.35, los=0); x == "zdrowa" and o.taiko(f, 0.35, -18, "sredni", z=3)
    f = od("g005"); [o.p("tuba_s", f + 1.9 * i, (38, 39)[i % 2], 2, -13 - 0.4 * i, sala=0.2) for i in range(9)]; o.p("fagot", f + 1, 50, 3, -12, sala=0.2); f = do("g006")
    pad(o, od("g006"), [41, 53, 57, 60], d(od("g006"), U("tytul6", 1)), -20, 0.4); o.p("harfa", f + 1, [77, 81], 10, -8, sala=0.5, los=0); o.g("celesta", f + 1, [77, 81], 9, -13, 90, 0.1, 0.5)


def tytul(W):  # szalik napina się jak struna: jeden ton jedzie w górę, aż pęka; harfa pyta A i D i nikt jeszcze nie odpowiada
    o = Odcinek(Z.TYTUL, U("dach6", 1) + 12, 0.35, 2.8, naz="tytuł"); W.append(o); a, p = Z.TYTUL, Z.peka; g = lambda t: 500 * min(1.0, t * S.KL / d(a, p)) ** 2
    o.taiko(a, 0.85, -7, z=1); o.p("steinway", a, [26, 38, 45], 40, -9, 0.8, 0, 0.45, wyl=0.4); o.nagranie(C + "Gong 1/gong_mf.wav", a, -20, dl=1.2, wyl=0.6)
    for kto, n, db in (("tremolo", 69, -14), ("altowki", 57, -15), ("wiolonczele", 45, -16)): o.p(kto, a + 1, n, d(a + 1, p), db, 0.7, 0, 0.35, los=0, szybko=0.3, wyl=0.02, ton=g)
    for i, f in enumerate((od("g007") + 3, od("g007") + 11)): o.p("harfa", f, [RED[i], RED[i] + 12], 14, -12, sala=0.5, los=0)
    o.p("pizz", p, [86, 93], 2, -3, sala=0.5, los=0); o.p("banjo", p, 62, 9, -6, sala=0.4, los=0, ton=lambda t: -1500 * min(1.0, t / 0.28)); o.taiko(p, 0.5, -11, "maly", z=2)


def dach(W):  # noc i śnieg: prawie nic; „…nie” kotka ma jedną nutę, za szybko; po „to ja go zostawiłem” harfa pyta, a odpowiada dopiero lato z drugiej strony płatka
    s = "dach6"; o = Odcinek(U(s, 1), Z.CHLUP + 0.3, 0.01, 3.6, naz="dach"); W.append(o); a, z = U(s, 1), Z.CHLUP; pad(o, a + 2, [38, 45], d(a, od("g010")) - 4, -22, 0.9, gm=False)
    for i, f in enumerate(CH.PLATKI): o.g("celesta", f, (93, 88, 86, 81, 89, 84, 93, 86)[i % 8], 14, -20, 78, 0.5 * (-1) ** i, 0.8)
    gra(o, "maly", Z.plop, 62, 4, -3, 0.4); gra(o, "maly", Z.plop + 4, 69, 5, -5, 0.4); f = do("g009") + 1; gra(o, "kotek", f, 50, 4, 0, 0.35)
    f = Z.ogon; [o.p("pizz", CH.NAJEZA + 0.5 * i, n, 2, -13 + 0.7 * i, pan=0.2, sala=0.25, los=0) for i, n in enumerate((57, 62, 65, 69, 74, 77, 81))]; o.p("tremolo", f + 6, [81, 82], 11, -19, 0.7, 0.1, 0.3, szybko=0.05, wyl=0.05); o.p("wiolonczele_p", CH.KLEPIE, [38, 50], 6, -9, sala=0.3)
    f, g = od("g010") - 2, do("g010"); pad(o, f, [46, 53, 57, 62], d(f, g) + 12, -21, 0.5); o.p("steinway", g + 3, [65, 69], 30, -20, 0.2, 0, 0.7, los=0, wyl=0.6); f, g = od("g011"), slowo("g011", 1); o.p("wiolonczele", f - 1, 38, d(f, g), -21, 0.4, 0, 0.5, szybko=0.4, wyl=0.4)
    pad(o, g, [34, 46, 53], d(g, do("g011")) + 6, -21, 0.4); f = do("g011") + 1; k = d(f, Z.platek) / 2; [o.p("harfa", f + k * i, [n, n + 12], 16, -9, sala=0.6, los=0) for i, n in enumerate(RED)]
    f, st = float(Z.platek), 2.2; o.g("celesta", f - 16, 98, 14, -19, 84, 0.4, 0.8)
    for i, n in enumerate((98, 96, 93, 91, 89, 86, 84, 81, 79, 77, 74, 72, 69, 65, 62)):
        if f < z - 0.5: o.g("celesta", f, n, 8, -14 + 0.3 * i, 90, 0.3 * (-1) ** i, 0.5); o.p("harfa", f, n, 6, -14 + 0.4 * i, pan=-0.2 * (-1) ** i, sala=0.4, los=0); f += st; st = max(0.8, st * 0.88)
    o.nagranie(SUS + "cresc_1.5s.wav", z, -16, koniec=True)


def bloto(W):  # pierwsza kałuża: walc z błota i patyków; banjo pyta, klarnet odpowiada, i tak na zmianę; bramka pada razem z puzonem
    s = "bloto6"; o = Odcinek(Z.CHLUP, U("trener6", 1) + 5, 0.15, 1.3, naz="błoto", blask=(0, 2, 0)); W.append(o); a, b, k = Z.CHLUP, U(s, 2), Z.kich; B = [[f for f, _ in t][::3] for t in CH.BLOTO]
    w = CH.WPADA; o.g("celesta", a, 96, 6, -16, 88, 0, 0.4); dz(o, "beben", w, 0, db=4); dz(o, "tuba", w, 29 + 12, 5, 2); [dz(o, "cymbalki", w + 1.5 + 0.8 * i, n, 3, -2 + 0.2 * i, sala=0.25) for i, n in enumerate((65, 69, 72, 74, 77, 81, 84, 86, 89))]; dz(o, "beben", CH.SZKLO, 0, db=2); f = rowno(CH.SZKLO, b, 2); [dz(o, "tuba", x, n, 4, 0) for x, n in zip(f, (36, 41))]; [dz(o, "wiadro", x, 0) for x in f]
    kapela(o, B[0], k, 4, -5, pyta=False, odpowiada=False, walc=True); f = B[0]; [dz(o, "tuba", x, 29 + 12 - 5 * (i % 2), 6, 1) for i, x in enumerate(f)]; [o.p("puzony_s", g, n, 4, -13, 0.8, -0.2, 0.2) for g, n in zip(rowno(b + 4, k - 4, 5), (41, 43, 46, 45, 41))]; gra(o, "golab", do("g012") + 1, 36, 3, -2)  # pięć wielkich szopów: sam bas i puzony
    [dz(o, "cymbalki", k + 4 + 1.3 * i, n, 3, 1 - 0.4 * i) for i, n in enumerate((89, 86, 84, 81, 77, 74, 72))]; dz(o, "tuba", k + 14, 34, 3, -1)
    for i in range(12): dz(o, "klarnet", CH.OTRZAS[0] + 1.45 * i, (72, 74)[i % 2], 1.7, -1 - 0.25 * i, ile=0.4)
    dz(o, "klarnet", CH.OTRZAS[1] + 1, 69, 5, 0); m = rowno(Z.podanieA, Z.GOLA, 12)
    for i, f in enumerate(m): dz(o, "banjo", f, (60, 62, 64, 65, 67, 69, 70, 72, 74, 76, 77, 79)[i], 3, -2 + 0.25 * i, ile=0.6); i % 3 == 0 and dz(o, "tuba", f, (41, 43, 45, 46)[i // 3], 3, 0); dz(o, "wiadro" if i % 3 < 2 else "patyk", f, 0, db=-3 + 0.2 * i)
    f, g = CH.JEDZIE; o.p("puzony", f, 46, d(f, g), -14, 0.7, 0.2, 0.2, szybko=0.05, ton=lambda t: 700 * min(1.0, t * S.KL / d(f, g)))
    g = Z.GOLA; o.zestaw_perk(g, "c", -10); o.taiko(g, 0.6, -9, "sredni", z=5); o.p("rogi_s", g, [57, 60, 65], 4, -11, sala=0.25); [rudy(o, g + x, n, 4, 2) for x, n in ((0, 69), (4, 74))]; [czarny(o, g + x, n, y, 2, 0.2) for x, n, y in ((8.5, 72, 4), (13, 69, 6))]
    zj = lambda t: -900 * min(1.0, t / 0.5) ** 1.5
    for p, q in CH.BRAMKI: o.p("puzony", p, 53, d(p, q) + 5, -13, 0.8, 0.2, 0.2, szybko=0.05, ton=zj); dz(o, "beben", q, 0, db=1); [dz(o, "patyk", q + 1.5 * i, 0, db=-2 * i) for i in range(3)]
    [dz(o, kto, f, n, 4, 1) for f, kto, n in zip(CH.STAWIAJA, ("banjo", "klarnet", "tuba"), (65, 69, 41))]; kapela(o, B[2], Z.GOLB, 6, -2, walc=True)
    kapela(o, B[3], Z.GOLC, 1, -1, walc=True); kapela(o, B[4], S.SCENY[s]["do"], 4, -2, walc=True); [(o.zestaw_perk(f, "c", -13), o.p("rogi_s", f, [57, 60, 65], 4, -13, sala=0.25)) for f in (Z.GOLB, Z.GOLC)]; [(dz(o, "beben", f, 0, db=1), dz(o, "tuba", f + 1, 34, 3, 1)) for f in CH.LEZA]
    f = slowo("g014", 1); [dz(o, "flet", f + x, n, 6, -1) for x, n in ((0, 84), (7, 81))]; e = S.SCENY[s]["do"]; dz(o, "tuba", e, 41, 4, 0); dz(o, "banjo", e, [65, 69], 5, -1)


def trener(W):  # gołąb stoi w kałuży nie wiadomo od kiedy: fagot na palcach między kroplami. „Widziałem, kto podał”: fagot zaczyna odpowiedź, czarny pyta „ja?”, a kiwnięcie jest drugą nutą
    s = "trener6"; o = Odcinek(U(s, 1) + 5, U("koszulki6", 1) + 6, 0.25, 1.9, naz="trener"); W.append(o); a, b = U(s, 1), U(s, 2)
    for i, f in enumerate(CH.KAP[:4]): gra(o, "golab", f + 6, (41, 43, 44, 41)[i % 4], 3, -1); o.p("wiolonczele_p", f + 6, (29 + 12, 43, 44, 41)[i % 4], 4, -14, sala=0.2)
    f, g, h = od("g015"), slowo("g015", 1), do("g015"); [dz(o, "banjo", x, (65, 69)[i % 2], 2, -4 + 0.2 * i, ile=0.5) for i, x in enumerate(rowno(f, g, 8))]; [dz(o, "cymbalki", x, n, 3, -1) for x, n in zip(rowno(g, h, 7), (65, 67, 69, 72, 74, 77, 81))]; [dz(o, "tuba", x, n, 3, -2) for x, n in zip(rowno(f, h, 4), (41, 36, 41, 36))]
    f, j, k, g = slowo("g016", 1), Z.ja, Z.kiwa, od("g017"); pad(o, f, [46, 53, 58], d(f, j), -22, 0.5, gm=False); x = do("g016") + 1; o.p("fagot", x, 60, d(x, j), -7, 0.7, -0.1, 0.35, los=0, wyl=0.3); o.g("klarnet", x, 60, d(x, j), -15, 84, -0.1, 0.35, atak=0.04)
    czarny(o, j + 8, 72, d(j + 8, k) - 2, -5, 0.4); o.p("fagot", k, 57, 8, -5, 0.8, -0.1, 0.4, los=0, wyl=0.3); o.g("klarnet", k + 6, 69, d(k + 6, g), -12, 88, -0.2, 0.4, atak=0.06, wyl=0.3); pad(o, k, [41, 53, 57, 65], d(k, g) + 4, -18, 0.25); o.p("harfa", k, [69, 81], 18, -12, sala=0.5, los=0)
    for i, f in enumerate((od("g017"), slowo("g017", 1))): gra(o, "golab", f, (41, 48)[i], 3, 0); gra(o, "golab", f + 6, (36, 41)[i], 3, -1); [o.zestaw_perk(f + x, "d", -5) for x in (0, 6, 9)]
    f = do("g018"); rudy(o, f, 69, 3, -1); rudy(o, f + 4, 74, 4, 0); f = do("g019"); [o.p("wiolonczele_p", x, n, 5, -12 - i, sala=0.3) for i, (x, n) in enumerate(zip(CH.STAWIA, (48, 45, 43, 41, 36)))]
    e = U("koszulki6", 1); pad(o, f - 6, [41, 53, 57, 60], d(f - 6, e) + 4, -20, 0.35); [(o.p("harfa", x, [69, 81], 18, -8, sala=0.5, los=0), o.p("pizz", x, 69, 4, -12, sala=0.3, los=0)) for x in CH.KRESKI11]


def koszulki(W):  # dwie koszulki spadają na dwie głowy, puf i puf: „ty” i „ja” to dwa takie same A, banjo i klarnet; potem deszcz na pizzicato i dach nad głową
    s = "koszulki6"; o = Odcinek(U(s, 1), U("kartka6", 1) + 4, 0.2, 2.4, naz="koszulki"); W.append(o); a, b, c = U(s, 1), od("g021") - 2, Z.krople; x = CH.DACH7; e = U("kartka6", 1)
    pad(o, a, [41, 53, 57, 60], d(a, CH.DWOJE[0]), -19, 0.4); [o.p("harfa", f, n, 12, -11, pan=0.2 * (-1) ** i, sala=0.45, los=0.1) for i, (f, n) in enumerate(zip(rowno(a + 2, CH.DWOJE[0] - 4, 8), (53, 60, 65, 69, 72, 69, 65, 60)))]
    [o.p("wiolonczele_p", f, n, 4, -8, sala=0.25) for f, n in zip(CH.SPADAJA, (48, 41))]; pad(o, CH.DWOJE[0], [46, 53, 58, 62], d(CH.DWOJE[0], b), -20, 0.3); rudy(o, CH.DWOJE[0], 69, 8, -2, 0.3); czarny(o, CH.DWOJE[1], 69, 14, -2, 0.4); pad(o, b, [43, 50, 58, 62], d(b, c), -20, 0.3); f = do("g021"); rudy(o, f + 1, 69, 4, -4, 0.3)
    for i, f in enumerate(CH.KROPLE): o.p("pizz", f, (81, 84, 77, 86, 79, 88, 81)[i % 7], 2, -10 + 0.4 * i, pan=0.45 * (-1) ** i, sala=0.35, los=0.1); i % 2 == 0 and o.p("glock", f, (81, 84, 77, 86, 79, 88, 81)[i % 7] + 12, 4, -24, sala=0.4)
    pad(o, c, [48, 55, 58, 64], d(c, x), -20, 0.3); daszek(o, x, d(x, e) + 1)


def kartka(W):  # wiatr przewraca nuty, papier zatyka mu pyszczek; stara tajemnica: akord, który nie wie, czy jest dur; „gdzie reszta?” pyta banjo, „sami ją wymyślimy” odpowiada klarnet
    s = "kartka6"; o = Odcinek(U(s, 1), U("karton6", 1) + 3, 0.12, 2.2, naz="kartka"); W.append(o); a, p, k = Z.wiatr, Z.plask, Z.kartka; o.p("tremolo", a, [65, 69, 73], d(a, p), -17, 0.8, 0, 0.35, szybko=0.3, wyl=0.03, ton=lambda t: 500 * t)
    [o.p("flet_s", a + 0.95 * i, n, 2, -14 + 0.4 * i, 0.8, 0.3, 0.3, los=0) for i, n in enumerate((72, 74, 76, 78, 80, 82, 84, 86, 88, 90, 92)) if a + 0.95 * i < p - 0.5]; o.p("wiolonczele_p", p, [36, 41], 4, -5, sala=0.2); dz(o, "patyk", p, 0, db=2); o.p("fagot", CH.ODDECH, 41, 3, -10, sala=0.2)
    pad(o, k, [41, 53, 57, 61], d(k, slowo("g023", 1)), -20, 0.5); [(o.g("celesta", f, n, 12, -13, 88, 0.2 * (-1) ** i, 0.6), o.p("harfa", f, n - 12, 14, -14, sala=0.6, los=0)) for i, (f, n) in enumerate(zip(rowno(k + 3, od("g023") - 1, 5), (77, 81, 85, 89, 93)))]
    m = rowno(od("g023"), slowo("g023", 1), 6); [o.p("wiolonczele_p", f, (41, 45, 49, 45, 41, 49)[i], 3, -10, sala=0.25) for i, f in enumerate(m)]; f = do("g023") + 1; rudy(o, f, 69, 3, -2, 0.3); rudy(o, f + 4, 74, 4, -1, 0.3)
    a, b, e = od("g024") - 1, do("g024"), U("karton6", 1); pad(o, a, [46, 53, 58, 62], d(a, b), -20, 0.4); pad(o, b, [41, 53, 57, 60], d(b, e) + 2, -19, 0.12); czarny(o, b, 72, 5, 0); czarny(o, b + 5, 69, d(b + 5, e) + 2, 0)


def karton(W):  # pazur jedzie po czerwonej kresce: jeden cienki ton idzie w górę po gamie; „czerwone” dopowiada banjo, „nitka” klarnet; cisza; i obaj naraz krzyczą, co odkryli
    s = "karton6"; o = Odcinek(U(s, 1), U("polnoc6", 1) + 6, 0.2, 2.0, naz="karton", blask=(0, 2, 0)); W.append(o); (a, b), (c, e) = CH.KREDKA; r, n, x = od("g025"), od("g026"), od("g027")
    nitka(o, a, b, 5, 81, lambda t: 300 * min(1.0, t * S.KL / d(a, b))); nitka(o, c, e, 7, 84, lambda t: 500 * min(1.0, t * S.KL / d(c, e)), 0.05); pad(o, a, [41, 48], d(a, r), -23, 0.6, gm=False)
    f = wyraz("g025", "akai"); pad(o, f, [46, 53, 58, 62], d(f, n), -20, 0.2); rudy(o, f, 69, 4, 1, 0.3); rudy(o, f + 5, 74, 6, 1, 0.3); pad(o, n, [41, 53, 57, 60], d(n, U(s, 3)), -20, 0.2); nitka(o, n + 11, U(s, 3) - 1, 3, 93, szybko=0.1); czarny(o, n + 6, 72, 7, 0); czarny(o, n + 13, 69, d(n + 13, U(s, 3)) - 2, 0)
    y = slowo("g027", 0) + 0.5 * d(x, do("g027")); e = U("polnoc6", 1); o.taiko(x, 0.8, -8, "sredni", z=1); kapela(o, [x, y], do("g027"), 0, 1, duza=1); kapela(o, [do("g027")], e, 7, 1, duza=1); o.zestaw_perk(x, "c", -10); o.zestaw_perk(e, "c", -14); o.p("rogi_s", e, [57, 60, 65], 4, -9, sala=0.3); dz(o, "tuba", e, 41, 4, 2)


def polnoc(W):  # „a jak nie zdążysz?”: akord bez rozwiązania; „skacz pierwszy, ja tam będę”: obietnica; dwie nieudane próby na wesoło
    s = "polnoc6"; o = Odcinek(U(s, 1) + 3, Z.SKOK6 + 0.3, 0.02, 2.6, naz="północ"); W.append(o); a, b, c, e = U(s, 1), od("g029"), slowo("g029", 1), U(s, 3); pad(o, a + 5, [43, 50, 53, 60], d(a, b) - 6, -21, 0.4); o.p("harfa", do("g028") + 1, [67, 72], 14, -14, sala=0.5, los=0); obietnica(o, b, c, e, 2)
    f = od("g030"); rudy(o, f, 69, 3, 1); rudy(o, f + 5, 74, 5, 2); [dz(o, "tuba", x, n, 3, 0) for x, n in ((f, 41), (f + 11, 41))]; p = Z.plaskA; o.p("puzony", p - 5, 58, 6, -13, 0.7, 0.2, 0.2, szybko=0.05, ton=lambda t: -1300 * min(1.0, t / 0.2)); dz(o, "beben", p, 0, db=5); dz(o, "tuba", p, 29 + 5, 4, 3); dz(o, "wiadro", p + 5, 0, db=3); dz(o, "cymbalki", p + 6, 84, 3, -4)
    g = Z.paczka; [dz(o, ("fagot", "klarnet")[i % 2], g + 2 + 2.6 * i, (57, 60, 58, 61, 57, 60)[i] + 0 * i, 2.4, 0) for i in range(6)]; [dz(o, "patyk", g + 19 + 3 * i, 0, db=0) for i in (0, 1)]  # dwaj w paczce: mrug, mrug


def red_thread(W):  # skok: harfa w górę i wszystko gaśnie, zostaje nitka i serce; koralik jedzie po niej coraz szybszym pizzicato; kopnięcie oddaje całą orkiestrę z błota; kokarda, bramka siada, trzy klaśnięcia
    s = "polnoc6"; o = Odcinek(Z.SKOK6, U("droga6", 1) + 0.3, 0.02, 2.4, klej=0.8, naz="red thread", blask=(1, 4, 0.2)); W.append(o); a, z, k, x, q, p = Z.SKOK6, Z.szarzeje, Z.koralik, Z.STRZAL6, Z.KOKARDA6, Z.pada6
    [o.p("harfa", a + 0.75 * i, n, 8, -11 + 0.3 * i, pan=-0.3 + 0.06 * i, sala=0.5, los=0) for i, n in enumerate((57, 62, 65, 69, 74, 77, 81, 86, 89, 93, 98))]; o.p("tremolo", a, [62, 69], d(a, z), -17, 0.7, 0, 0.4, szybko=0.1, wyl=0.3)
    nitka(o, z - 1, x - 0.5, 9, 93, szybko=0.15); [o.wlej(serce(0.8), f, -8, gr="perkusja") for f in rowno(z, x, 4)]; f, st, i = float(k), 3.4, 0
    while f < x - 0.8: n = 81 + (0, 2, 3, 5, 7, 8, 10, 12, 12, 12, 12, 12, 12, 12)[min(i, 13)]; o.p("pizz", f, n, 1.5, -13 + 0.5 * i, 0.6, -0.5 + 0.09 * i, 0.4, los=0); o.g("celesta", f, n, 4, -18 + 0.4 * i, 84, -0.5 + 0.09 * i, 0.5); f += st; st = max(0.9, st * 0.84); i += 1
    o.huk(x, -4, 41); tutti(o, x, 5, 41, [57, 60, 65, 69], -4, chor=False); y = x + 0.45 * d(x, q); o.p("rogi", x, [60, 72], d(x, y), -6, 1.0, 0.25, 0.35, los=0); o.p("rogi", y, [57, 69], d(y, q) + 5, -6, 1.0, 0.25, 0.35, los=0); czarny(o, x, 72, d(x, y), 3); czarny(o, y, 69, d(y, q) + 5, 3)
    o.p("wiolonczele_s", y, [41, 53], 2, -8, sala=0.2); o.taiko(y, 0.7, -8, "sredni", z=6); [o.p("harfa", q + 1 + 0.95 * i, n, 6, -11 + 0.3 * i, pan=0.4 - 0.06 * i, sala=0.5, los=0) for i, n in enumerate((65, 69, 72, 77, 81, 84, 89, 93, 96, 101, 105))]
    m = [q, CH.SUPLY[0]]; kapela(o, m, p + 1, 6, 2, duza=1); o.zestaw_perk(q, "c", -8); o.p("glock", CH.SUPLY[0], [89, 93], 8, -11, sala=0.5, los=0); zj = lambda t: -900 * min(1.0, t / 0.35) ** 1.5; o.p("puzony", CH.PADAJA[0][0], 53, 12, -10, 0.8, 0.2, 0.2, szybko=0.04, ton=zj); dz(o, "beben", CH.PADAJA[0][1], 0, db=5); dz(o, "tuba", CH.PADAJA[0][1], 34, 5, 2)
    e = U("droga6", 1); [dz(o, "tuba", f, n, 2.5, 0) for f, n in zip(CH.SZOPY, (41, 43, 45))]; [dz(o, "banjo", f, n, 2.5, -1) for f, n in zip(rowno(e - 9, e, 3), (65, 67, 72))]


def droga(W):  # trzy mecze: ta sama kapela, za każdym razem o ton wyżej i większa; pyta połowa trybun i odpowiada druga połowa
    s = "droga6"; o = Odcinek(U(s, 1), U(s, 6) + 4, 0.1, 1.5, klej=0.8, naz="droga", blask=(1, 4, 0.2)); W.append(o)
    for j, (a, x, b) in enumerate(CH.MECZE):
        t = (0, 2, 4)[j]; w = [(a, x)] * (x > a) + [(x, b)]; i = 0 if x > a else 1
        for p, q in w: n = max(1, round((q - p) / 13)); n = n + 1 if n == 1 and q - p > 17 else n; kapela(o, rowno(p, q, n), q, i, (-1, 0, 0)[j], duza=(0, 1, 2)[j], t=t); i = 1 if p == a and x > a else i + n
        o.zestaw_perk(x, "cs", -9 + 2 * j); o.taiko(x, 0.7 + 0.1 * j, -9 + j, z=20 + j); o.kotly(x, 41 + t - (12 if t > 3 else 0), 0.8, -9 + j, 0.6); f = CH.SUPLY[1 + j]; [o.p("glock", f + 1.2 * i, n + t, 6, -15 + j, sala=0.4, los=0) for i, n in enumerate((84, 89, 93))]
        x > a and werble(o, x - 9, x, 1.3, -22 + 2 * j, -13 + 2 * j)
    e = U(s, 6); o.blacha(e, [33 + 12, 57, 61, 64, 69], 3, -8, 1.0, True); dz(o, "tuba", e, 33, 4, 2)


def tylko_podaje(W):  # zachód słońca: „masz zero goli!” kapela staje w pół kroku; „ja tylko podaję”: C i A, najciszej, jak umie; gołąb i pierwszy grzmot
    s = "droga6"; o = Odcinek(U(s, 6) + 2, U("mecz6", 1) + 14, 0.4, 3.0, naz="tylko podaję"); W.append(o); a, b, c, g = U(s, 6), do("g036"), do("g037"), Z.GRZMOT
    f = wyraz("g036", "zero"); pad(o, a + 4, [41, 53, 57, 60], d(a, f) - 2, -21, 0.4); [dz(o, "skrzypki", x, n, 3, 1) for x, n in zip(CH.PAZURY, (77, 77, 77))]; o.p("fagot", f + 11, 41, 3, -10, sala=0.2)
    pad(o, b, [46, 53, 58, 62], d(b, c), -20, 0.35); czarny(o, c - 12, 72, 9, 0, 0.45); czarny(o, c - 3, 69, d(c, od("g038")) + 16, 0, 0.45); pad(o, c - 3, [41, 53, 57, 60], d(c, od("g038")) + 14, -19, 0.3)
    f = od("g038"); m = [f, slowo("g038", 1), slowo("g038", 2)]; [gra(o, "golab", x, n, 4, 0) for x, n in zip(m, (41, 38, 34))]; o.g("kontrabas", m[1], [26, 38], d(m[1], g), -17, 92, 0, 0.45, atak=0.8); o.p("tremolo", m[2], [57, 62], d(m[2], g), -24, 0.5, 0, 0.45, szybko=0.8); tremolo_kotlow(o, m[2], g, 38, -30, -17)
    o.taiko(g, 1, -4, z=7); o.taiko(g + 1, 0.8, -8, "sredni", 0.3, z=8); o.blacha(g, [26, 38, 45], 16, -9, 0.8); o.p("steinway", g, [26, 38], 30, -9, 0.9, 0, 0.5, wyl=0.5); o.nagranie(C + "Gong 1/gong_mf.wav", g, -16, dl=1.5, wyl=0.8)


def dywan(W):  # mistrzowie: klawesyn, dzwonki i aksamit w Des-dur; „błoto to nie nasza specjalność”; ślizg przez pół boiska zjeżdża razem z motywem, a kończy go bardzo godny akord
    s = "mecz6"; o = Odcinek(Z.dywan + 2, Z.TRZECH + 0.3, 0.03, 1.9, naz="dywan"); W.append(o); a, b, z, k = Z.dywan, od("g039"), Z.slizg, od("g040"); e = Z.TRZECH; aksamit(o, a + 3, d(a, b) - 2, -18); aksamit(o, b, d(b, z), -20, (42, 58, 61, 65, 68)); mlody(o, a + 7, 4.2, 1); mlody(o, a + 25, 2.6, 0, (80, 77, 75))
    f, g = CH.SLIZG; [o.g("klawesyn", x, n, 2, -13, 100, 0.4 - 0.05 * i, 0.25) for i, (x, n) in enumerate(zip(rowno(f, g, 14), (89, 87, 84, 80, 77, 75, 72, 68, 65, 63, 60, 56, 53, 49)))]; o.p("puzony", f, 61, d(f, g), -14, 0.7, 0.2, 0.25, szybko=0.05, ton=lambda t: -1200 * min(1.0, t * S.KL / d(f, g)))
    dz(o, "beben", g, 0, db=3); o.g("celesta", g + 7, [61, 65, 68, 77], 8, -12, 96, 0.2, 0.4); o.g("klawesyn", g + 7, [49, 56, 61, 65], 6, -15, 100, 0.3, 0.3); m = rowno(k, e, 6)
    [dz(o, "wiadro", f + x, 0, db=1) for f in m for x in (0, 4)]; [dz(o, "gwizd", f, n, d(k, e) / 6, 3) for f, n in zip(m, (65, 69, 72, 69, 74, 77))]; [dz(o, "tuba", f, (41, 36)[i % 2], 3, 0) for i, f in enumerate(m)]; werble(o, e - 10, e, 1.3, -24, -13)


def trzy_naraz(W):  # trzech Nine'ów: jego motyw w kanonie, trzy razy naraz; trzecia piłka wpada; „jeden”: smutny chórek opada
    s = "mecz6"; o = Odcinek(Z.TRZECH, Z.MLYN + 0.2, 0.03, 1.9, naz="trzy naraz"); W.append(o); a, b, c = Z.TRZECH, Z.GOL01, od("g042"); aksamit(o, a, d(a, b), -19)
    for j in range(3): mlody(o, CH.TRZY[j] - 8, 2.2, -1 + j, tuple(x + (0, 5, 12)[j] for x in (77, 75, 72, 68)), 0.3); o.p("pizz", CH.TRZY[j], (68, 73, 80)[j], 2, -6, pan=(-0.5, 0, 0.5)[j], sala=0.25, los=0)
    o.blacha(b, [37, 49, 56, 61, 65], 5, -7, 1.0, True); o.taiko(b, 0.9, -7, z=9); o.zestaw_perk(b, "c", -10); o.p("puzony", b + 5, [53, 56], 10, -14, 0.7, 0.2, 0.25, szybko=0.05, ton=lambda t: -200 * min(1.0, t / 0.35))
    f = od("g041"); [gra(o, "golab", x, n, 3, -1) for x, n in zip(rowno(f, c, 3), (45, 41, 40))]; e = do("g042"); [(o.p("tuba_s", x, n, 5, -9, sala=0.25), dz(o, "klarnet", x, n + 24, 6, -3), dz(o, "fagot", x, n + 15, 5, -3)) for x, n in ((c + 8, 41), (c + 20, 40), (e, 38))]


def kontra(W):  # kontratak: marsz THE PUDDLES w pełnym biegu; mistrz podaje na klawesynie, czarny przyjmuje na klarnecie; „RED!”; rudy krąży na szaliku i orkiestra kręci się z nim; „THREAD!” i 1:1
    s = "mecz6"; o = Odcinek(Z.MLYN, U(s, 12) + 6, 0.15, 1.5, klej=0.8, naz="kontra", blask=(2, 5, 0.3)); W.append(o); a, r, m, x, g, e = Z.MLYN, od("g043"), Z.mlot, Z.STRZAL11, Z.GOL11, U(s, 12)
    n = max(2, round(d(a, r) / 12.5)); kapela(o, rowno(a, r, n), r, 2 if n == 4 else 8 - n, 0, duza=1); o.zestaw_perk(a, "cs", -8); o.g("klawesyn", a + 37, [65, 72], 4, -9, 104, 0.4, 0.3); czarny(o, a + 43, 72, 4, 0); q = r + 0.55 * d(r, m); rudy(o, r, 69, 5, 3); rudy(o, r + 7, 74, 8, 4); o.p("trabki", r, 69, 7, -6, sala=0.35); o.p("trabki", r + 7, 74, d(r + 7, m), -5, sala=0.35); tutti(o, r, 5, 34, [58, 62, 65, 69], -4, chor=False); o.p("tremolo", q, [62, 69, 74], d(q, m), -14, 0.8, 0, 0.3, szybko=0.1)
    for i, f in enumerate(CH.KOLA): h = (CH.KOLA + [x])[i + 1]; [o.p("skrzypce_s" if j > 2 else "altowki_s", f + (h - f) / 7 * j, y + i * 2, 1.4, -10 + 0.6 * i, pan=0.6 * math.cos(j * 0.9), sala=0.2, los=0) for j, y in enumerate((57, 62, 65, 69, 74, 77, 81))]; o.taiko(f, 0.6 + 0.1 * i, -9 + i, "sredni", 0.4 * (-1) ** i, z=30 + i); o.p("rogi", f, 57 + 2 * i, d(f, h), -10 + i, sala=0.3)
    werble(o, m + 6, x, 1.2, -20, -8); o.nagranie(SUS + "cresc_1.5s.wav", x, -10, koniec=True); y = x + 0.42 * d(x, g); o.huk(x, -2, 41); tutti(o, x, d(x, y), 41, [60, 65, 69, 72], -3, chor=False); o.p("trabki", x, 72, d(x, y), -4, sala=0.35); o.p("trabki", y, 69, d(y, g), -4, sala=0.35); o.p("rogi", x, 60, d(x, y), -5, sala=0.35); o.p("rogi", y, 57, d(y, g), -5, sala=0.35); tutti(o, y, d(y, g), 41, [57, 60, 65, 69], -4, chor=False)
    k = max(2, round(d(g, e) / 14)); kapela(o, rowno(g, e, k), e, 8 - k, 1, duza=2); o.zestaw_perk(g, "cs", -6); [o.p("glock", CH.SUPLY[4] + 1.2 * i, y, 6, -12, sala=0.4, los=0) for i, y in enumerate((84, 89, 93))]; tutti(o, e, 3, 41, [60, 65, 69, 77], -3, chor=False)


def czarnego(W):  # wszyscy cieszą się z rudego; młody Nine patrzy gdzie indziej: jego motyw schodzi w dół i w moll, pod nim zbiera się burza
    s = "mecz6"; o = Odcinek(U(s, 12) + 3, U("podanie6", 1) + 0.3, 0.02, 2.4, naz="czarnego"); W.append(o); a, b, e = U(s, 12), od("g045"), U("podanie6", 1); mlody(o, a + 6, 3.6, -1, (77, 75, 72, 68), 0.6); o.g("kontrabas", a + 8, [25, 37], d(a + 8, e), -15, 94, 0, 0.4, atak=0.8)
    pad(o, b, [37, 44, 52, 56], d(b, do("g045")), -20, 0.4); f = wyraz("g045", "tomenasai"); o.taiko(f, 0.5, -12, z=3); o.g("wibrafon", f, [56, 63], 12, -15, 88, 0.2, 0.5); f = do("g045"); mlody(o, f - 2, 1.6, 0, (65, 63, 60, 56), 0.5); o.p("tremolo", f - 10, [56, 57], d(f - 10, e), -17, 0.7, 0, 0.35, szybko=0.4); tremolo_kotlow(o, f - 14, e, 37, -26, -10); werble(o, f - 6, e, 1.3, -22, -12)


def sekundy(W):  # dziesięć sekund: galop w d-moll, pod nim zegar; „RED!!”; dwa uniki; trzask ucina wszystko
    s = "podanie6"; o = Odcinek(U(s, 1), Z.zwalnia, 0.012, 1.3, klej=0.8, naz="sekundy", blask=(1, 4, 0.2)); W.append(o); a, r, m, n, x = U(s, 1), od("g047"), Z.mija1, Z.mija2, Z.TRZASK; k = 3.0; o.huk(a, -4, 38); i, f = 0, float(a)
    while f < x - 1:
        t = 0 if f < r else 1 if f < m else 2 if f < n else 3; w = i % 6; o.p("wiolonczele_s", f, 38 + t + (0, 0, 7, 0, 12, 7)[w], 1.6, -9, sala=0.15); o.p("skrzypce_s" if w % 2 else "altowki_s", f, 62 + t + (0, 3, 7, 12, 7, 3)[w], 1.4, -12, pan=0.35 * (-1) ** i, sala=0.18); w in (0, 3) and o.zestaw_perk(f, "s", -6); w in (2, 5) and o.zestaw_perk(f, "w", -10); w == 0 and (o.p("bas", f, 38 + t, 5, -8), o.kotly(f, 38 + t, 0.7, -10, 0.4)); w == 3 and o.nagranie(C + "Woodblock/wood_click_mp.wav", f, -12, 0.4, 0.2); f += k; i += 1
    o.p("rogi", a + 2, [57, 62], d(a, r) - 3, -11, 0.8, 0.25, 0.3); tutti(o, r, 5, 34, [58, 62, 65, 69], -3, chor=False); o.p("trabki", r, 69, 7, -5, sala=0.4); o.p("trabki", r + 7, 74, d(r + 7, m), -4, sala=0.4); rudy(o, r, 69, 5, 3); rudy(o, r + 7, 74, 9, 4); o.p("skrzypce", r + 7, [86], d(r + 7, m), -10, sala=0.4)
    for f, y in ((m, (62, 65, 69, 74, 77, 81)), (n, (63, 66, 70, 75, 78, 82))): [o.p("pizz", f + 1.4 * i, z, 2, -7, pan=-0.4 + 0.16 * i, sala=0.2, los=0) for i, z in enumerate(y)]; o.blacha(f, [38, 50, y[0], y[1]], 3, -8, 1.0, True); o.taiko(f, 0.8, -8, "sredni", z=11)
    werble(o, n, x, 1.2, -18, -8); o.blacha(x, [26, 32, 38, 44, 50], 4, -2, 1.0, True); o.taiko(x, 1, -2, z=12); o.p("puzony", x, [44, 50], 7, -6, 1.0, 0, 0.3, szybko=0.02, ton=lambda t: -500 * min(1.0, t / 0.25)); o.p("steinway", x, [25, 26, 37], 10, -6, 1.0, 0, 0.3)


def serce6(W):  # świat zwalnia: burza zjeżdża w dół i zostaje serce i nitka. Rudy pyta na dwóch uderzeniach; na trzecim zawsze była odpowiedź, a teraz jest samo serce; przychodzi na czwartym, razem ze słowem, i jej pierwszą nutę ucina cisza
    o = Odcinek(Z.zwalnia - 1, Z.PODANIE, 0.012, 4.2, naz="serce"); W.append(o); a, e = Z.zwalnia, Z.PODANIE; [o.p(kto, a - 1, n, 30, db, 0.8, 0, 0.5, los=0, szybko=0.02, wyl=0.5, ton=lambda t: -1300 * min(1.0, t / 0.9) ** 1.2) for kto, n, db in (("tremolo", [62, 69], -13), ("wiolonczele", [38, 50], -13), ("rogi", [57], -16))]
    for i, f in enumerate(CH.SERCE): o.wlej(serce(1.0), f, -1, gr="perkusja"); o.wlej(serce(0.6), f + 4.6, -3, gr="perkusja"); o.taiko(f, 0.3, -17, z=13)
    nitka(o, Z.wisi - 8, e, 8, 93, szybko=1.0); o.g("kontrabas", Z.wisi, [26, 38], d(Z.wisi, e), -21, 90, 0, 0.5, atak=1.2, wyl=0.03)
    for f, n in zip(CH.PYTANIE, RED): o.p("harfa", f, [n, n + 12], 40, -6, sala=0.9, los=0); o.g("szkatulka", f, n + 12, 30, -14, 92, 0.1, 0.9); o.p("banjo", f, n, 20, -11, pan=0.2, sala=0.9, los=0)
    f = CH.ODPOWIEDZ; czarny(o, f, 72, d(f, e) + 2, 2, 0.5); czarny(o, f, 72, d(f, e) + 2, 0, 0.5, True); pad(o, f, [46, 53, 62], d(f, e) + 2, -20, 0.3)


def gol21(W):  # kopnięcie oddaje wszystko naraz: A, druga nuta odpowiedzi, na całą orkiestrę; marsz THE PUDDLES; na szczycie sterty pyta rudy, przy słupku odpowiada czarny i jego A boli (B-moll), zanim zrobi się ciepłe
    s = "podanie6"; o = Odcinek(Z.STRZAL21, Z.BIEGNIE + 0.3, 0.05, 2.6, klej=0.8, naz="dwa jeden", blask=(2, 6, 0.3)); W.append(o); a, g, k, e, r, c = Z.STRZAL21, Z.GOL21, od("g049"), do("g049"), od("g050"), od("g051")
    o.huk(a, 2, 41, gong=True); tutti(o, a, d(a, g), 41, [60, 65, 69, 81], 1); o.p("trabki", a, [69, 81], d(a, g), -3, sala=0.4); o.p("rogi", a, [57, 69], d(a, g), -4, sala=0.4); o.p("skrzypce", a, [81, 84, 89, 93], d(a, g), -7, 1.0, 0, 0.4); [o.p("harfa", a + 0.8 * i, n, 10, -10, pan=0.4 * math.cos(i), sala=0.5, los=0) for i, n in enumerate((53, 57, 60, 65, 69, 72, 77, 81, 84, 89, 93, 96, 101))]
    n = max(2, round(d(g, k) / 14)); kapela(o, rowno(g, k, n), k, 8 - n, 2, duza=2); o.zestaw_perk(g, "cs", -5); [o.p("glock", CH.SUPLY[5] + 1.2 * i, y, 6, -11, sala=0.4, los=0) for i, y in enumerate((84, 89, 93, 96))]; n = max(2, 2 * round(d(k, e) / 26)); kapela(o, rowno(k, e, n), e, 0 if n > 2 else 6, -1, duza=1)
    tutti(o, e, 4, 41, [60, 65, 69, 77], -3, chor=False); o.taiko(e, 0.8, -8, z=15); f = do("g050"); pad(o, r - 2, [46, 53, 58, 62], d(r, f) + 2, -19, 0.3); rudy(o, f - 1, 69, 4, 0, 0.35); rudy(o, f + 4, 74, 6, 0, 0.35); x = do("g051"); pad(o, f + 4, [46, 53, 58, 61], d(f + 4, x), -20, 0.4); czarny(o, c + 3, 72, d(c + 3, x), -2, 0.45); czarny(o, x, 69, d(x, Z.BIEGNIE) + 1, 0, 0.45); pad(o, x, [41, 53, 57, 60], d(x, Z.BIEGNIE) + 1, -19, 0.3)


def biegnie(W):  # gołąb biegnie, raz w całym serialu: fagot, który nigdy się nie spieszył, i smyczki, które się boją
    o = Odcinek(Z.BIEGNIE, U("jedno6", 1) + 0.3, 0.02, 1.6, naz="biegnie"); W.append(o); a, e = Z.BIEGNIE, U("jedno6", 1); m = CH.KROKI_G; N = len(m)
    for i, f in enumerate(m): gra(o, "golab", f, (38, 41, 45, 41, 38, 42, 45, 42)[i % 8] + 12 * (i % 2), 2.4, -5 + 5 * i / N); [o.p("altowki_s", f + 2 * j, (62, 65)[j], 1.4, -16 + 7 * i / N, pan=0.3 * (-1) ** (i + j), sala=0.2) for j in range(2)]; o.p("wiolonczele_s", f, 38 + (i // 3) % 3, 2.4, -14 + 6 * i / N, sala=0.2)
    o.p("tremolo", a, [69, 74], d(a, e), -24, 0.6, 0, 0.35, szybko=0.9, ton=lambda t: 120 * t); o.g("kontrabas", a, [26, 38], d(a, e), -15, 94, 0, 0.35, atak=0.9); werble(o, a + 14, e, 1.3, -28, -14); o.nagranie(SUS + "cresc_1.5s.wav", e, -13, koniec=True)


def jedno(W):  # deszcz na kartonie; parasol przynosi Des-dur; „jedno” to jedna nuta; „to dla—”: motyw Nine'a urywa się na drugiej nucie, bo czarny wchodzi ze swoim C i A; A i As zostają obok siebie o sekundę za długo
    s = "jedno6"; o = Odcinek(U(s, 1), U("szalik6", 1) + 1, 0.05, 3.0, naz="jedno"); W.append(o); a, b, c = U(s, 1), od("g053"), Z.parasol; w = slowo("g052", 1); pad(o, a + 6, [38, 45, 53], d(a, w) - 4, -21, 0.7); pad(o, w, [34, 46, 53, 57], d(w, b), -21, 0.4); [o.p("steinway", f, n, 24, -17, 0.25, 0, 0.6, los=0, wyl=0.5) for f, n in ((a + 10, 69), (a + 20, 65))]
    [o.p("wiolonczele_p", f, n, 5, -12, 0.6, sala=0.35, los=0) for f, n in zip(rowno(w + 4, b - 2, 3), (50, 48, 46))]; f = do("g053"); pad(o, b, [43, 50, 58, 62], d(b, f), -20, 0.25); pad(o, f, [41, 53, 57, 60], d(f, c) + 1, -19, 0.2); rudy(o, f, 69, 4, -2, 0.35); rudy(o, f + 5, 74, 6, -2, 0.35)
    g, h, q = od("g054"), wyraz("g054", "hitotsu"), od("g055"); aksamit(o, c, d(c, g) + 4, -19); mlody(o, c + 11, 3.2, 0); aksamit(o, g + 4, d(g + 4, h), -21, (42, 58, 61, 65, 68)); aksamit(o, h, d(h, q), -21, (44, 58, 61, 65, 66)); o.p("harfa", do("g054") + 1, [77, 89], 24, -11, sala=0.6, los=0)
    f = do("g055") + 1; rudy(o, f - 1, 69, 8, -2, 0.45); p, x, y, e = od("g056"), od("g057"), do("g057"), U("szalik6", 1); pad(o, p, [37, 49, 56, 60], d(p, x), -21, 0.3); mlody(o, x - 9, 4.2, 0, (77, 75), 0.35)
    pad(o, x, [41, 53, 57], d(x, y), -21, 0.1); czarny(o, x + 1, 72, d(x, y) * 0.5, 2, 0.3); czarny(o, x + 1 + d(x, y) * 0.5, 69, d(x + d(x, y) * 0.5, e) - 7, 1, 0.4); z = Z.zadlugo; o.g("celesta", z + 3, 80, 26, -13, 90, 0.3, 0.6); o.p("altowki", z + 3, 68, d(z + 3, e) - 5, -19, 0.4, 0.3, 0.5, los=0, szybko=0.5, wyl=0.4)


def swit(W):  # najwięcej oddechu w całym odcinku: jeden akord fortepianu na ujęcie; dwie kreski to dwie takie same nuty; obietnica z północy; uścisk jest jedyną melodią
    s = "szalik6"; o = Odcinek(U(s, 2) - 2, Z.idzie6 + 6, 0.3, 3.8, naz="świt", blask=(0, 2, 0)); W.append(o); f = lambda x, n, dl=60, db=0: o.p("steinway", x, n, dl, -11 + db, 0.28, 0, 0.55, los=0, wyl=0.6)
    f(U(s, 2), [41, 53, 60]); f(U(s, 2) + 9, 69, 50, 1); f(U(s, 3), [38, 50, 57]); f(do("g060") + 1, 65, 30, 0); a, b = U(s, 4), slowo("g061", 1); f(a + 1, [34, 46, 53, 62]); f(a + 11, 65, 40, -1); f(b - 6, [36, 48, 55, 64], 50, 1); pad(o, a, [46, 53], d(a, b), -25, 0.8, gm=False)
    g, h = od("g062"), do("g062"); f(g - 1, [33, 45, 52, 60], 50, 0); pad(o, g + 8, [45, 52, 57, 60], d(g + 8, h), -23, 0.6); k1, k2 = Z.kreska1, Z.kreska2; pad(o, k1 + 3, [41, 53, 57], d(k1, Z.koszulka11) - 6, -23, 0.6, gm=False)
    for x in (k1, k2): o.p("harfa", x, [69, 81], 40, -6, sala=0.6, los=0); o.g("szkatulka", x, 81, 24, -18, 88, 0.1, 0.6)
    x = Z.koszulka11; j, q, r, u = od("g064"), do("g065"), od("g066"), Z.przytul; pad(o, x, [38, 50, 57, 65], d(x, j), -21, 0.5); obietnica(o, j, r, u, 1); rudy(o, q + 1, 69, 5, -4, 0.5); rudy(o, q + 6, 74, 7, -4, 0.5)
    e = Z.idzie6; k = d(u, e) / 4; AK = ((34, 46, 53, 57), (33, 45, 53, 60), (31, 43, 53, 58), (29, 41, 53, 57))
    for i, n in enumerate((69, 74, 72, 69)): y = u + k * i; o.p("solo" if i < 2 else "wiolonczele", y, n if i < 2 else n - 12, k + 1.5, -10, 0.55, (0.15, 0.15, -0.2, -0.2)[i], 0.5, los=0, szybko=0.12, wyl=0.4); o.p("skrzypce", y, n, k + 1.5, -15, 0.5, 0, 0.5, szybko=0.15, wyl=0.4); pad(o, y, [m + 12 for m in AK[i][:1]] + list(AK[i][1:]), k + 2, -16, 0.25); f(y, list(AK[i][:2]), 30, 0)


def wezel6(W):  # szalik rozwija się i napina: ton rośnie razem z nim; rudy pyta, czarny zaczyna odpowiadać i przegryza ją w połowie; czerwony koniec odlatuje na flecie
    s = "szalik6"; o = Odcinek(Z.idzie6 + 2, CH.PEKA, 0.02, 3.2, naz="napina"); W.append(o); a, n, u, p = Z.idzie6, Z.NAPINA, U(s, 11), CH.PEKA; pad(o, a + 6, [41, 48], d(a + 6, p), -22, 0.8, gm=False); [o.p("pizz", f, (53, 57, 60, 65)[i % 4], 4, -13, 0.5, sala=0.4, los=0) for i, f in enumerate(CH.KOPYTKA)]
    nitka(o, a + 4, p, 10, 81, lambda t: 100 * min(1.0, t * S.KL / d(a + 4, n)) ** 2, 0.8); o.p("wiolonczele", n, 34, d(n, u), -20, 0.4, 0, 0.5, szybko=0.3, wyl=0.4); k = d(u, Z.GRYZIE) / 2.6
    for i, x in enumerate(RED): f = u + 1 + k * i; o.p("harfa", f, [x, x + 12], 24, -8, sala=0.6, los=0); o.p("banjo", f, x, 8, -12, pan=0.2, sala=0.5, los=0)
    f = u + 1 + 2 * k; czarny(o, f, 72, d(f, p) + 4, 1, 0.45); o.p("steinway", f, [41, 53, 60], 20, -14, 0.28, 0, 0.5, los=0)


def odlatuje(W):  # nikt nie kończy tej melodii; cztery nuty w górę, jak ptak, i pusta kwinta
    o = Odcinek(Z.odlatuje, U("nikt6", 1) + 6, 0.4, 4.0, naz="odlatuje"); W.append(o); a, e = Z.odlatuje, U("nikt6", 1); [(o.p("flet", f, n, d(a, e) / 5 + 3, -13 - i, 0.5, 0.2 + 0.1 * i, 0.8, los=0, szybko=0.1, wyl=0.4), o.p("harfa", f, n, 16, -15 - i, pan=0.1 * i, sala=0.8, los=0)) for i, (f, n) in enumerate(zip(rowno(a + 1, a + 0.62 * d(a, e), 4), (74, 77, 81, 88)))]
    f = a + 0.66 * d(a, e); o.p("steinway", f, [38, 45], 40, -14, 0.3, 0, 0.6, los=0, wyl=0.5); pad(o, f, [38, 45], d(f, e) + 5, -23, 0.5, gm=False)


def nikt(W):  # dorosłe „RED!!” w pustym stadionie: pytanie, jego echo, jeszcze cichsze echo i nic; tu nie gra ani jedna nuta odpowiedzi
    s = "nikt6"; o = Odcinek(U(s, 1), S.CISZA[1][0], 0.12, 4.5, naz="nikt"); W.append(o); a, r = U(s, 1), od("g067"); o.p("tremolo", a, [62, 69], d(a, r), -20, 0.6, 0, 0.5, szybko=0.15, wyl=0.3); k = 0.45 * d(r, do("g067"))
    for f, q, db in ((r, k, 2), (Z.echo1, k, -7), (Z.echo2, k, -15)):
        for i, n in enumerate(RED): rudy(o, f + q * i, n, 8, db, 0.6 if db > 0 else 1.1, True); o.p("harfa", f + q * i, [n, n + 12], 20, -11 + db, sala=0.7 if db > 0 else 1.2, los=0)


def komin(W):  # „a on nie przyszedł”: jeden fortepian; „teraz jest”: trzy nuty małego; za kominem goryl szlocha na tubie, ogony Nine'a wstają, a potem kamera płynie na drugą stronę i coraz głośniej słychać nitkę
    s = "komin6"; o = Odcinek(U(s, 1) + 2, U("druga_strona", 1) + 10, 0.3, 3.2, naz="komin"); W.append(o); a, b, g, k, q, e = U(s, 1), slowo("g068", 1), do("g068"), Z.komin, Z.obrecz, U("druga_strona", 1); pad(o, a + 4, [38, 45], d(a, b), -23, 0.7, gm=False); pad(o, b, [34, 46, 53], d(b, od("g069")), -22, 0.5); o.p("steinway", g + 2, [50, 57, 62], 30, -14, 0.25, 0, 0.6, los=0, wyl=0.5)
    f = do("g069"); pad(o, od("g069"), [43, 50, 58], d(od("g069"), k), -21, 0.4); [gra(o, "maly", x, n, 5, -4, 0.4) for x, n in zip(rowno(f, k, 3), T)]
    for i, f in enumerate(CH.PLACZE): o.p("tuba_s", f, 46 - i, 3, -8, 1.0, -0.3, 0.2, ton=lambda t: -260 * min(1.0, t / 0.12)); o.p("tuba_s", f + 3, 45 - i, 2, -11, 0.9, -0.3, 0.2)
    [o.g("wibrafon", k + 5 + 0.8 * i, n, 6, -13, 92, 0.35, 0.3) for i, n in enumerate((68, 70, 72, 73, 75, 77, 80, 84, 89))]; [o.p("flet_s", CH.PIORO + 1 + 5.2 * i, n, 5, -17, 0.6, 0.1, 0.4) for i, n in enumerate((86, 84, 81, 79, 76))]; f = do("g071"); [gra(o, x, f + 0.4 * i, 53, 3, -1) for i, x in enumerate(("golab", "dziewiatka"))]
    o.g("kontrabas", q, [26, 38], d(q, e), -15, 92, 0, 0.45, atak=0.6); [o.p("harfa", x, n, 20, -12, pan=-0.6 + 1.2 * i / 8, sala=0.6, los=0) for i, (x, n) in enumerate(zip(rowno(CH.LOT[0], CH.LOT[2], 8), (50, 57, 62, 65, 69, 72, 74, 77)))]; pad(o, q + 10, [46, 53, 57, 62], d(q + 10, e) + 8, -20, 0.8); nitka(o, CH.LOT[1], e + 9, 5, 93, szybko=1.0)


def druga(W):  # mały idzie dookoła dachu; „czemu nie przyszedłeś?”; końce szalika się schodzą i odzywa się jedna nuta odpowiedzi, C, i nic więcej; „byłem w drodze”
    s = "druga_strona"; o = Odcinek(Z.tup, U("sam6", 1) + 6, 0.3, 3.4, naz="druga strona"); W.append(o); [o.p("pizz", f, (62, 69, 65, 69)[i % 4] + 12, 2, -13 + 0.5 * i, 0.6, -0.4 + 0.1 * i, 0.4, los=0) for i, f in enumerate(CH.TUP)]; o.g("kontrabas", Z.tup, 38, d(Z.tup, od("g072")), -20, 88, 0, 0.4, atak=0.5)
    b, g, p, l, e = slowo("g072", 1), od("g073"), CH.STYK, Z.lapa2, U("sam6", 1); f = od("g072"); pad(o, b, [38, 45, 53], d(b, g), -23, 0.5, gm=False); o.p("wiolonczele", g, 38, d(g, Z.pasuje), -17, 0.45, -0.2, 0.5, szybko=0.3, wyl=0.4)
    pad(o, p, [41, 53, 57, 65], d(p, l) + 2, -18, 0.3); czarny(o, p, 72, d(p, l) - 4, 2, 0.6, True); o.p("harfa", p, [60, 72, 84], 40, -7, sala=0.7, los=0); o.g("celesta", p, 84, 24, -16, 88, 0.1, 0.7)
    pad(o, l, [46, 53, 58, 61], d(l, od("g074")) + 2, -21, 0.4); a, c = od("g074"), slowo("g074", 1); pad(o, a, [38, 50, 57, 65], d(a, c), -21, 0.35); pad(o, c, [34, 46, 53, 62], d(c, e) + 5, -20, 0.4); o.p("steinway", do("g074") + 2, [46, 65], 30, -16, 0.25, 0, 0.6, los=0, wyl=0.5)


def rano(W):  # czarny macha: akord uścisku; gdy uśmiech gaśnie, akord traci nutę po nucie; dwie miski to dwa takie same A, drugie cichsze; „obiecuję”: jego C i A, których nikt nie słyszy
    o = Odcinek(U("sam6", 1), U("trening6", 1) + 8, 0.3, 3.2, naz="rano"); W.append(o); a, g, b = Z.macha, Z.gasnie, U("miski6", 1); [o.p("wiolonczele" if n < 55 else "altowki" if n < 66 else "skrzypce", a, n, d(a, e), -15, 0.5, 0.3 * math.cos(n), 0.45, los=0, szybko=0.2, wyl=0.5) for n, e in ((77, g + 2), (72, g + 12), (65, g + 22), (53, g + 30), (60, g + 34), (69, b + 4))]
    [o.p("harfa", a + 2 + 5 * i, n, 14, -13 - i, sala=0.5, los=0) for i, n in enumerate((65, 69, 72, 77, 81)) if a + 2 + 5 * i < g]
    for f, db in ((Z.mleko1, 0), (Z.mleko2, -4)): o.p("harfa", f + 4, [69, 81], 30, -8 + db, sala=0.6, los=0)
    q = Z.dotyka; w, x, e = slowo("g075", 1), do("g075"), U("trening6", 1); [o.g("szkatulka", q + 4 + 6 * i, n + 12, 14, -16, 86, 0.3, 0.8) for i, n in enumerate(RED)]; pad(o, q + 4, [46, 53, 58], d(q, w) - 2, -21, 0.5); pad(o, w, [41, 53, 57, 60], d(w, e) + 6, -20, 0.4); czarny(o, w, 72, d(w, x), -1, 0.45); czarny(o, x, 69, d(x, e) + 6, 0, 0.45)


def trening(W):  # „pof” gra samo; potem każde kopnięcie dokłada jeden dźwięk akordu i jeden bęben; na końcu z „pof” robi się huk, a w nim po raz pierwszy C i A na rogach
    s = "trening6"; o = Odcinek(Z.owija, U("kaluze6", 1) + 12, 0.35, 2.2, klej=0.8, naz="trening", blask=(1, 4, 0.2)); W.append(o); a, p, q, b, e = Z.owija, Z.pofT, Z.seria, Z.BUM, U("kaluze6", 1); o.p("altowki", a + 2, 57, d(a, p) - 6, -18, 0.4, -0.2, 0.45, szybko=0.3, wyl=0.3); f = od("g076"); gra(o, "maly", p + 8, 69, 4, -4, 0.3); w = slowo("g076", 1); gra(o, "maly", do("g076"), 69, 3, -2, 0.3); gra(o, "maly", do("g076") + 4, 74, 4, -2, 0.3); pad(o, w, [38, 45], d(w, q), -23, 0.5, gm=False)
    AK = (38, 45, 50, 57, 62, 65, 69, 74); m = list(S.SERIA)
    for i, f in enumerate(m):
        v = CH.MOC[i]; n = AK[i]; o.p("wiolonczele" if n < 55 else "altowki" if n < 66 else "skrzypce", f, n, d(f, b), -17 + 0.5 * i, 0.5 + 0.06 * i, 0.3 * (-1) ** i, 0.35, los=0, szybko=0.04, wyl=0.1); o.p("wiolonczele_p", f, [38, 50], 4, -14 + 1.2 * i, sala=0.25)
        i and o.taiko(f, 0.25 + 0.75 * v, -20 + 15 * v, "sredni" if i < 4 else "duzy", 0.15 * (-1) ** i, z=40 + i); i > 2 and o.kotly(f, 38, 0.4 + 0.5 * v, -17 + 9 * v, 0.6); i > 3 and o.p("rogi", f, (50, 53, 57, 62)[i - 4], d(f, b), -15 + i, 0.7, 0.3, 0.35, los=0)
    werble(o, m[4], b, 1.3, -26, -9); tremolo_kotlow(o, m[5], b, 38, -20, -9); o.nagranie(SUS + "cresc_1.5s.wav", b, -10, koniec=True); o.huk(b, 0, 41, gong=True); y = b + 0.4 * d(b, e); tutti(o, b, d(b, y), 41, [60, 65, 69, 72], -2); tutti(o, y, d(y, e), 41, [57, 60, 65, 69], -4, chor=False); o.p("rogi", b, [60, 72], d(b, y), -5, sala=0.4); o.p("rogi", y, [57, 69], d(y, e) + 6, -6, sala=0.4); o.p("trabki", b, 72, d(b, y), -7, sala=0.4); o.p("trabki", y, 69, d(y, e), -9, sala=0.4)


def kaluze(W):  # THE PUDDLES bez braci: marsz pełznie w moll i płacze na trzy głosy, pod nim bije bęben z treningu; „kto chce strzelić?” i marsz rusza, ale tam, gdzie wołał rudy, jest dziura; „tylko dziesięciu”: słychać już samą dziurę
    s = "kaluze6"; o = Odcinek(U(s, 1), U("razem6", 1) + 0.3, 0.03, 1.7, klej=0.8, naz="kałuże", blask=(1, 4, 0.2)); W.append(o); a, c, g, k = U(s, 1), od("g077"), Z.Gmamut, od("g078")
    for i, f in enumerate(CH.PULS): f >= a and o.taiko(f, 0.4 + 0.3 * i / len(CH.PULS), -17 + 8 * i / len(CH.PULS), "sredni", 0.1 * (-1) ** i, z=60 + i)
    [o.p("tuba_s", f, n, 5, -10, 0.8, 0.1, 0.25) for f, n in zip(rowno(a + 3, c - 8, 4), (38, 36, 34, 33))]; zj = lambda t: -180 * min(1.0, t / 0.35)
    for j, (kto, n) in enumerate((("klarnet", 74), ("flet", 81), ("fagot", 65))): [(o.g("klarnet", f, n - i, 6, -14, 90, 0.4, 0.3, ton=zj) if kto == "klarnet" else o.p("flet_s" if kto == "flet" else "fagot", f, n - i, 6, -14, 0.7, (0, -0.3, 0.2)[j], 0.3, ton=zj)) for i, f in enumerate(rowno(a + 5 + 3.5 * j, c - 8, 3))]
    o.p("wiolonczele_p", c - 5, [41, 53], 4, -8, sala=0.25); f = do("g077"); pad(o, c, [46, 53, 58, 62], d(c, f), -20, 0.4); czarny(o, f - 14, 72, 8, 0); czarny(o, f - 6, 69, d(f - 6, g), 0); werble(o, f - 6, g, 1.3, -24, -10); o.nagranie(SUS + "cresc_1.5s.wav", g, -13, koniec=True)
    p1, p2 = Z.Gglowy, Z.Gosiem; m = [(g, p1), (p1, p2), (p2, k)]; i = 7  # mamut, trzy głowy, ośmiornica: każdy ma swój kawałek marszu
    for j, (x, y) in enumerate(m): n = max(1, round(d(x, y) / 12)); kapela(o, rowno(x, y, n), y, i, -1 + j, pyta=False, duza=1 + (j > 0), t=(0, 2, 4)[j]); i += n + (i + n) % 2; o.zestaw_perk(x, "cs", -8 + j); o.taiko(x, 0.8, -9 + j, z=80 + j)
    o.p("tuba", g + 4, 41, 7, -7, 1.0, -0.2, 0.25, ton=lambda t: 500 * min(1.0, t / 0.2)); [o.p("trabki_s", p1 + 3 + 4.5 * j, (67, 71, 74)[j], 3, -7, pan=0.4 * (j - 1), sala=0.3) for j in range(3)]; [o.g("ksylofon", p2 + 2 + 2.3 * j, (69, 71, 73, 76, 78, 81, 83, 85)[j], 3, -10, 104, -0.4 + 0.1 * j, 0.25) for j in range(8)]
    e, r = do("g078"), od("g079"); n = max(4, 2 * round(d(k, e) / 24)); kapela(o, rowno(k, e, n), e, 0, 0, pyta=False, duza=2, t=0); tutti(o, e, 4, 41, [60, 65, 69, 77], -3, chor=False); o.taiko(e, 0.9, -7, z=90)
    x = do("g079"); n = max(2, 2 * round(d(r, x) / 30)); m = rowno(r, x, n)
    for j, f in enumerate(m): h = d(r, x) / n / 3; mel, bas, ak = MEL[(0, 1, 2, 3)[j % 4]]; dz(o, "tuba", f, bas if bas < 43 else bas - 12, 3, -3); dz(o, "skrzypki", f + 2 * h, ak, 2, -3); dz(o, "patyk", f + 2 * h, 0, db=-3); j % 2 and [dz(o, "klarnet", f + z, y, 2 * h, -3) for z, y in ((0, mel[0]), (2 * h, mel[1]))]
    q, u, e = od("g080"), do("g080"), U("razem6", 1); pad(o, q - 2, [46, 53, 58, 62], d(q, u), -21, 0.3); czarny(o, u - 16, 72, 10, 0, 0.4, True); czarny(o, u - 6, 69, d(u - 6, e) + 1, 0, 0.4, True); pad(o, u - 6, [41, 53, 57, 60], d(u - 6, e), -20, 0.3)


def razem(W):  # mały wyciąga zły wniosek biegiem; „nie”: wszystko staje; „grać z nim, jeszcze raz”: z drugiej strony dachu słychać dwie nuty shamisenu; Nine wychodzi z cienia
    s = "razem6"; o = Odcinek(U(s, 1), U("prawda6", 1) + 2, 0.1, 3.0, naz="razem"); W.append(o); a, h, w, e, n, x = U(s, 1), od("g082"), slowo("g082", 1), do("g082"), Z.nine, U("prawda6", 1); [gra(o, "maly", f, (62, 65, 69, 65, 74, 69, 77, 74, 81)[i % 9], 2, -5 + 0.3 * i, 0.25) for i, f in enumerate(rowno(a, do("g081"), 9))]
    o.p("wiolonczele", h, 38, d(h, w), -17, 0.45, -0.2, 0.5, szybko=0.2, wyl=0.4); pad(o, w, [46, 53, 57, 62], d(w, e), -21, 0.5); f = wyraz("g082", "yaru"); pad(o, e - 3, [41, 53, 60, 65], d(e, n) + 3, -20, 0.4); [rudy(o, e + 1 + 6 * i, y, 10, -5, 1.0, True) for i, y in enumerate(RED)]
    y, z = od("g083"), do("g083"); aksamit(o, n, d(n, y) + 6, -18); [gra(o, "dziewiatka", CH.WCHODZI9[0] + 1.6 * i, m, 6, 1, 0.35) for i, m in enumerate((77, 75, 72, 68))]; aksamit(o, y + 6, d(y + 6, z), -20, (42, 58, 61, 65, 68)); aksamit(o, z, d(z, x), -21, (41, 56, 60, 63, 68)); f = do("g084"); o.p("wiolonczele", f - 8, [38, 45], d(f - 8, x) + 1, -14, 0.5, -0.2, 0.5, szybko=0.1, wyl=0.4); o.taiko(f - 8, 0.35, -16, z=4)


def prawda(W):  # to samo miejsce minutę wcześniej: Nine kończy swój motyw, tym razem cały; „moje?”: jedyny raz pyta klarnet; rudy śpiewa w kartonie swoje pół i nikt mu nie odpowiada; „weź jego”: C i A, ostatnie podanie
    s = "prawda6"; o = Odcinek(Z.cofa + 5, U("notes6", 1) + 1, 0.06, 3.4, naz="prawda"); W.append(o); a, w, m, n, p, k, e = od("g085"), slowo("g085", 1), od("g086"), od("g087"), Z.spiewa, od("g088"), U("notes6", 1)
    aksamit(o, a - 3, d(a, w) + 2, -20); aksamit(o, w, d(w, m), -20, (42, 58, 61, 65, 68)); mlody(o, w + 2, 5.0, -1); f = do("g086"); pad(o, m, [46, 53, 58], d(m, n), -21, 0.4); o.g("klarnet", m + 9, 69, 9, -10, 90, -0.2, 0.45, atak=0.05); o.g("klarnet", m + 18, 74, d(m + 18, n) + 2, -11, 86, -0.2, 0.45, atak=0.05, wyl=0.3)
    b = CH.PARASOL9; aksamit(o, n + 2, d(n, b), -21, (37, 56, 60, 63, 65)); pad(o, b, [39, 51, 55, 58, 62], d(b, do("g087")), -20, 0.5); pad(o, do("g087"), [41, 48, 53, 57], d(do("g087"), p) + 6, -20, 0.3); o.p("harfa", do("g087") + 1, [65, 69, 72], 24, -13, sala=0.55, los=0)
    pad(o, p, [46, 53], d(p, k), -23, 0.4, gm=False); x, y = slowo("g088", 1), do("g088"); pad(o, k, [43, 50, 58, 62], d(k, x), -21, 0.4); pad(o, x, [36, 48, 55, 58], d(x, y), -21, 0.4); g = y - 3; czarny(o, g, 72, 8, 2, 0.5); czarny(o, g + 8, 69, d(g + 8, e), 2, 0.5); pad(o, g + 8, [41, 53, 57, 60], d(g + 8, e), -19, 0.2)


def notes(W):  # oburzenie na pizzicato; dziób na fagocie; błysk: temat małego z odcinka 1, w jedną sekundę; „jestem trenerem”; „ja tylko podaję”: te same nuty co na drodze, o oktawę niżej
    s = "notes6"; o = Odcinek(U(s, 1), U("sekret6", 1) + 4, 0.2, 2.6, naz="notes"); W.append(o); a, z, m, p = U(s, 1), Z.dziob, Z.mig, U(s, 4); o.p("pizz", a, [69, 74, 81], 3, -6, sala=0.25, los=0); o.p("wiolonczele_p", a, [38, 50], 5, -8, sala=0.25); f = do("g089"); gra(o, "maly", f, 76, 3, -2); gra(o, "maly", f + 3, 75, 3, -2)
    [gra(o, "golab", z + 2 + 3 * i, n, 2, -4) for i, n in enumerate((50, 49, 50))]; f = do("g090"); gra(o, "golab", f, 45, 5, 0); k = d(m, p) / 5; o.nagranie(SUS + "hit_mp1.wav", m, -13, dl=0.8, wyl=0.5); [(o.p("steinway", m + k * i, [n, n + 12], 20, -8, 0.5, 0, 0.6, los=0, wyl=0.4), o.p("flet", m + k * i, n + 12, k + 1, -14, 0.6, 0.2, 0.6, wyl=0.3)) for i, n in enumerate(T)]; pad(o, m, [38, 45, 53, 57], d(m, p), -18, 0.1)
    f = do("g091"); [gra(o, "maly", od("g091") - 9 + 3 * i, n, 2, -4) for i, n in enumerate((74, 76, 77))]; [gra(o, "golab", f + 1 + 2 * i, n, 2, 0) for i, n in enumerate((41, 41))]; f = do("g092"); [gra(o, "golab", f + 2.5 * i, n, 2.5, 1) for i, n in enumerate((45, 43, 38))]
    w, g, h, e = Z.wzrusza, od("g093"), do("g093"), U("sekret6", 1); pad(o, w, [46, 53, 58, 62], d(w, h - 12), -20, 0.35); czarny(o, h - 12, 72, 9, 1, 0.5, True); czarny(o, h - 3, 69, d(h - 3, e) + 3, 1, 0.5, True); pad(o, h - 3, [41, 53, 57, 60], d(h - 3, e) + 2, -19, 0.3)


def sekret(W):  # pościg kończy się w powietrzu; „chcę prawdziwej jedenastki”; łapa nad głową: ten sam dach co nad koszulkami; „pamięta?”; twarz: najcieplejszy akord odcinka i wciąż bez zakończenia
    s = "sekret6"; o = Odcinek(U(s, 1), U("szatnia6", 1) + 2, 0.15, 3.6, naz="sekret", blask=(0, 2, 0)); W.append(o); a, l, b = U(s, 1), Z.lapie, od("g095"); [gra(o, "maly", f, (62, 65, 69, 74, 69, 74, 77, 81)[i % 8], 2, -4, 0.2) for i, f in enumerate(rowno(a, l, 9))]; o.p("wiolonczele_p", l, [38, 45], 5, -6, sala=0.25); [o.p("pizz", f, (81, 82)[i % 2], 1.2, -12 - 0.4 * i, sala=0.25, los=0) for i, f in enumerate(CH.NOZKI)]
    c, g, h, r = slowo("g095", 1), od("g096"), do("g096"), CH.DACH8; o.p("wiolonczele", b, 38, d(b, c), -17, 0.45, -0.2, 0.5, szybko=0.25, wyl=0.4); pad(o, c, [34, 46, 53, 57], d(c, g), -21, 0.5); x = wyraz("g096", "honmono"); pad(o, g, [43, 50, 58, 62], d(g, x), -21, 0.5); pad(o, x, [36, 48, 55, 58, 64], d(x, h), -20, 0.5)
    pad(o, Z.daszek, [36, 48, 55, 58], d(Z.daszek, r) + 2, -23, 0.5); daszek(o, r, d(r, od("g098")) - 4, 0); f = do("g097"); gra(o, "maly", f - 8, 69, 4, -5, 0.4); gra(o, "maly", f, 81, 5, -4, 0.4); q, y, z, e = od("g098"), do("g098"), Z.twarz, U("szatnia6", 1); pad(o, q - 2, [38, 50, 57, 60], d(q, z) + 1, -21, 0.5); nitka(o, q, z, 3, 93, szybko=0.8)
    pad(o, z, [34, 46, 53, 57, 62], d(z, e) * 0.55, -16, 0.35); f = z + d(z, e) * 0.5; pad(o, f, [41, 53, 60, 65, 69], d(f, e) + 1, -16, 0.3); [o.p("solo", z + 1 + d(z, e) / 5 * i, n, d(z, e) / 5 + 2, -13, 0.5, 0.1, 0.55, los=0, szybko=0.12, wyl=0.4) for i, n in enumerate((69, 74, 77, 81))]; o.p("harfa", z, [46, 58, 65], 30, -13, sala=0.55, los=0); o.p("harfa", f, [41, 53, 69], 30, -13, sala=0.55, los=0)


def szatnia(W):  # dwa węzły; kotek spokojny jak nigdy, więc shamisen chodzi na palcach; mały rośnie jak balon: gama w górę, coraz gęściej, i na szczycie trzyma dziób
    s = "szatnia6"; o = Odcinek(U(s, 1), U("tunel6", 1) + 0.3, 0.02, 1.5, naz="szatnia"); W.append(o); a, g, h, b, m = U(s, 1), od("g099"), do("g099"), Z.balon, od("g101"); [(gra(o, "kotek", f, n, 3, 1), o.p("wiolonczele_p", f, 38, 4, -12, sala=0.25)) for f, n in zip(CH.WEZLY, (57, 62))]
    n = max(6, round(d(g, h) / 9)); [o.p("wiolonczele_p", f, (41, 48, 45, 48, 46, 50, 48, 43)[i % 8], 5, -12, sala=0.25) for i, f in enumerate(rowno(g, h, n))]; w = slowo("g099", 1); pad(o, w, [41, 48, 53, 57], d(w, h), -22, 0.5); [gra(o, "kotek", f, x, 4, -4, 0.3) for f, x in ((w - 6, 65), (h + 1, 69), (h + 5, 65))]
    f, k, i = float(CH.POMPKI[0]), 5.0, 0
    while f < m - 0.5: y = 60 + i; o.p("pizz", f, [y, y + 12] if y < 84 else y, 1.6, -13 + 0.2 * i, sala=0.2, los=0); i % 2 == 0 and o.p("fagot", f, y - 24 if y < 90 else 60, 2, -15 + 0.2 * i, 0.7, 0, 0.2); f += k; k = max(1.3, k * (0.93 if i > 1 else 1)); i = min(i + 1, 30)
    f = do("g100"); [gra(o, "goryl", x, y, 3, -1) for x, y in ((od("g100"), 41), (slowo("g100", 1), 36))]; e = U("tunel6", 1); [o.p("skrzypce_s", m + 1.2 * i, (89, 90)[i % 2], 1.3, -9 + 0.15 * i, sala=0.2, los=0) for i in range(int(d(m, e) / 1.2))]; werble(o, m, e, 1.2, -20, -9); o.nagranie(SUS + "cresc_1.5s.wav", e, -11, koniec=True)


def tunel(W):  # kotek poznaje ich wszystkich; dwie drużyny, dwa instrumenty naraz: shamisen pyta w swoim tempie, wiolonczele odpowiadają w swoim, i mijają się; obie drużyny ruszają z tej samej łapy
    s = "tunel6"; o = Odcinek(U(s, 1), U("gwizdek6", 1) + 0.3, 0.02, 2.4, klej=0.8, naz="tunel"); W.append(o); a, p, k, u, r, e = U(s, 1), Z.poznaje, od("g102"), od("g103"), Z.ruszaja, U("gwizdek6", 1); o.g("kontrabas", a, [26, 38], d(a, r), -15, 92, 0, 0.45, atak=0.8); pad(o, a + 4, [38, 45, 50], d(a, k), -21, 0.7); tremolo_kotlow(o, a, r, 38, -32, -20, 2.4)
    [dz(o, kto, p + 3 + 4 * i, n, 5, -6, sala=0.6) for i, (kto, n) in enumerate((("tuba", 41), ("klarnet", 69), ("cymbalki", 77), ("fagot", 48)))]; f = CH.BLYSK8; o.p("rogi", f, [53, 57, 60], d(f, do("g102")) + 4, -13, 0.7, 0.25, 0.45, szybko=0.1)
    k1, k2 = 8.2, 11.6; q = do("g102") + 2; g = lambda x: -9 + 9 * min(1.0, max(0.0, (x - q) / d(q, e))); f, i = q, 0
    while f < e - 2: rudy(o, f, RED[i % 3 % 2] if i % 3 < 2 else 0, 5, g(f), 0.3, True) if i % 3 < 2 else None; f += k1; i += 1
    f, i = q + 5.0, 0
    while f < e - 2: czarny(o, f, NIT[i % 3], k2, g(f) + 1, 0.4, True) if i % 3 < 2 else None; f += k2; i += 1
    [gra(o, "urzednik", f, n, 3, -5) for f, n in ((u, 62), (slowo("g103", 1), 62), (do("g103"), 63))]
    for i, f in enumerate(CH.MARSZ): o.taiko(f, 0.6 + 0.08 * i, -10 + i, z=70 + i); o.kotly(f, 38, 0.6, -13 + i, 0.5); o.p("wiolonczele_s", f, [38, 50], 2, -9 + i, sala=0.2)
    werble(o, r, e, 1.4, -26, -11); pad(o, r, [38, 45, 50, 57, 64], d(r, e), -16, 0.6); o.nagranie(SUS + "cresc_1.5s.wav", e, -8, koniec=True)


def gwizdek(W):  # światło i ryk: D-dur jeszcze bez tercji; mały nabiera powietrza razem ze smyczkami, a gwizdek ucina i jego, i orkiestrę
    s = "gwizdek6"; o = Odcinek(Z.ryk, Z.GWIZDEK, 0.012, 2.0, klej=0.8, naz="gwizdek", blask=(2, 6, 0.3)); W.append(o); a, g, w, e = Z.ryk, od("g104"), slowo("g104", 1), Z.GWIZDEK; o.huk(a, -2, 38, gong=True); tutti(o, a, d(a, g) + 2, 38, [62, 64, 69, 74], -2); pad(o, g, [38, 50, 57, 62, 64], d(g, e) + 3, -18, 0.2)
    n = max(8, round(d(g, e) / 3)); [o.p("skrzypce_s" if i % 2 else "altowki_s", f, (62, 69, 64, 69)[i % 4] + 12 * (i % 2), 1.6, -17 + 8 * i / n, pan=0.3 * (-1) ** i, sala=0.2) for i, f in enumerate(rowno(g, e, n))]; m = rowno(w, e, 8); [gra(o, "maly", f, y, 3, -4 + 0.5 * i, 0.25) for i, (f, y) in enumerate(zip(m, (69, 74, 76, 74, 76, 77, 79, 81)))]; tremolo_kotlow(o, w, e, 45, -24, -9); werble(o, w + 10, e, 1.2, -24, -9); o.p("rogi", w, [57, 62], d(w, e) + 3, -14, 0.8, 0.25, 0.4, szybko=0.3)


def koniec(W):  # ostatnia plansza pyta: A, D. Odpowiedź jest na początku filmu
    o = Odcinek(Z.KARTA7, Z.pstryk2 - 1, 0.5, 3.6, naz="koniec"); W.append(o); a = Z.KARTA7; o.taiko(a, 0.9, -7, z=1); o.p("steinway", a, [26, 38, 45], 50, -11, 0.7, 0, 0.5, wyl=0.5)
    for i, n in enumerate(RED): f = a + 14 + 13 * i; rudy(o, f, n, 16, 0, 0.5, True); o.p("harfa", f, [n, n + 12], 30, -9, sala=0.7, los=0)


CZESCI = [lampa, tytul, dach, bloto, trener, koszulki, kartka, karton, polnoc, red_thread, droga, tylko_podaje, dywan, trzy_naraz, kontra, czarnego, sekundy, serce6, gol21, biegnie, jedno, swit, wezel6, odlatuje, nikt, komin, druga, rano, trening, kaluze, razem, prawda, notes, sekret, szatnia, tunel, gwizdek, koniec]
SCENY = dict(lampa="lampa6 tytul6", tytul="tytul6 dach6", dach="dach6 bloto6", bloto="bloto6 trener6", trener="trener6 koszulki6", koszulki="koszulki6 kartka6", kartka="kartka6 karton6", karton="karton6 polnoc6", polnoc="polnoc6", red_thread="polnoc6 droga6", droga="droga6", tylko_podaje="droga6 mecz6", **dict.fromkeys("dywan trzy_naraz kontra".split(), "mecz6"), czarnego="mecz6 podanie6",
             **dict.fromkeys("sekundy serce6 gol21".split(), "podanie6"), biegnie="podanie6 jedno6", jedno="jedno6 szalik6", swit="szalik6", wezel6="szalik6", odlatuje="szalik6 nikt6", nikt="nikt6", komin="komin6 druga_strona", druga="druga_strona sam6", rano="sam6 miski6 trening6", trening="trening6 kaluze6", kaluze="kaluze6 razem6", razem="razem6 prawda6", prawda="prawda6 notes6", notes="notes6 sekret6", sekret="sekret6 szatnia6", szatnia="szatnia6 tunel6", tunel="tunel6 gwizdek6", gwizdek="gwizdek6", koniec="koniec6")  # z czego część bierze czas
FALA = {}  # głośność części w czasie: nazwa → funkcja zwracająca [(klatka, dB)]
POZIOM = dict(dict.fromkeys(SCENY, 2))  # o ile dB głośniej cała część (bez liczenia jej od nowa)


def _chwile(a, b):  # wszystko z chwile.py, co wypada w tych scenach, liczone od ich początku
    w = []
    def zbierz(n, x):
        if isinstance(x, (int, float)): a <= x < b and w.append((n, round(x - a, 2)))
        elif isinstance(x, (list, tuple)): [zbierz(n, y) for y in x]
        elif isinstance(x, dict): [zbierz(n + str(k), y) for k, y in x.items()]
        elif isinstance(x, str): w.append((n, x))
    [zbierz(n, v) for n, v in sorted(vars(CH).items()) if n.isupper() and n not in ("S", "Z", "OD", "TU", "SLOWA", "_G", "_DL", "_B", "PORY", "MOC", "CISZA")]; return w


def odcisk(c):  # zmienia się, gdy zmieni się zapis tej części, zespół, instrumenty albo czas w jej scenach (sam przesuw całej sceny i nowe nagranie kwestii niczego nie zmieniają)
    g = lambda p: open(p, encoding="utf-8").read().split(D.ZNAK)[0].split('"""', 2)[-1]; n = SCENY[c.__name__].split(); a = S.SCENY[n[0]]["od"]; b = S.SCENY[n[-1]]["do"]
    czas = [(k, S.SCENY[k]["od"] - a, S.SCENY[k]["ujecia"], S.SCENY[k]["n"]) for k in n] + [(k, v - a) for k, v in S.ZD.items() if a <= v < b] + [(q["id"], q["rom"], CH.SLOWA.get(q["id"]), [slowo(q["id"], i) - a for i in range(3)], q["do"] - a) for q in S.GLOSY if a <= q["od"] < b] + _chwile(a, b)
    return hashlib.sha1((g(os.path.join(TU, "muzyka.py")) + g(os.path.join(OD.WSP, "odc3", "muzyka.py")) + g(os.path.join(OD.WSP, "muzyka.py")) + inspect.getsource(M.muzyka_instrumenty) + inspect.getsource(c) + repr(czas) + (inspect.getsource(FALA[c.__name__]) if c.__name__ in FALA else "")).encode()).hexdigest()[:12]


D.__dict__.update({c.__name__: c for c in CZESCI}, CZESCI=CZESCI, SCENY=SCENY, FALA=FALA, POZIOM=POZIOM, odcisk=odcisk)  # liczy, składa i pamięta części wspólny kod z odcinka 3
if __name__ == "__main__":
    if sys.argv[1:2] == ["czesc"]: D.licz(sys.argv[2])
    else:  # brakujące części po kolei, w jednym procesie (pamięć dzieli kilka osób), a na końcu cała ścieżka
        for c in CZESCI:
            if not os.path.exists(os.path.join(D.KATALOG, c.__name__ + "_" + odcisk(c) + ".npy")): print(D.licz(c.__name__), end=" ", flush=True)
        "czesci" in sys.argv or D.main("bilans" in sys.argv)
