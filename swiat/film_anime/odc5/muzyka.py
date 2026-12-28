# -*- coding: utf-8 -*-
"""Muzyka odcinka 5: dwa tematy o ton od siebie. Temat małego to A D E F z poprzednich odcinków; temat smoka to te same kroki o cały ton niżej, G C D Es.
Na początku temat smoka słychać tylko w najniższej możliwej postaci (tuba, kontrabasy, chór), więc nikt go nie poznaje. Za kulisami gra go pozytywka w prawdziwym rozmiarze. W `lampa` oba tematy pierwszy raz brzmią razem; gdy drużyna klęka, ostatnia nuta smoka zmienia się z Es na E, z moll w dur. W zderzeniu oba grają naraz pełną orkiestrą, a w `trzy` dochodzi trzeci głos.
Od zgaszenia świateł do kulis muzyki nie ma: są tylko nuty samych podań (goryl A, Lady Eight D, kotek E), a brakujące F przychodzi z najcichszym golem świata.
PYTHONUTF8=1 python -B swiat/film_anime/odc5/muzyka.py               → robocze/film_anime5/dzwiek/muzyka_surowa.npy (liczy tylko zmienione części; miks robi dzwiek.py)
PYTHONUTF8=1 python -B swiat/film_anime/odc5/muzyka.py bilans        → to samo i głośność grup instrumentów w każdej części
PYTHONUTF8=1 python -B swiat/film_anime/odc5/muzyka.py czesc <nazwa> → jedna część
Czas bierze się tylko ze scenariusza i chwile.py, nie z nagrań: wymiana kwestii na tak samo długą niczego tu nie liczy od nowa. Zespół i liczenie części: ../muzyka.py, ../muzyka_instrumenty.py i ../odc3/muzyka.py (wczytane, nie skopiowane)."""
import hashlib, importlib.util, inspect, math, os, sys
os.environ.update(ODC="5", OMP_NUM_THREADS="2", OPENBLAS_NUM_THREADS="2")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: moduł z odcinka 3 bierze potem te same)
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("muzyka_odc3", os.path.join(OD.WSP, "odc3", "muzyka.py")); D = importlib.util.module_from_spec(_p); sys.modules["muzyka_odc3"] = D; _p.loader.exec_module(D); os.environ["ODC"] = "5"
M, Z, od, do, U, rowno, Odcinek, pad, marimba, tutti, C, SUS, serce = D.M, D.Z, D.od, D.do, D.U, D.rowno, D.Odcinek, D.pad, D.marimba, D.tutti, D.C, D.SUS, D.serce
_p = importlib.util.spec_from_file_location("chwile_odc5", os.path.join(TU, "chwile.py")); CH = importlib.util.module_from_spec(_p); _p.loader.exec_module(CH); slowo = CH.slowo
T, G = [69, 74, 76, 77], [67, 72, 74, 75]  # temat małego: A D E F; temat smoka: G C D Es
M.GM.update(fagot_d=(0, 70), gwizd=(0, 78), nylon=(0, 24)); M.GRUPA.update(gm_fagot_d="flet", gm_gwizd="flet", gm_nylon="struny")


def gra(o, kto, f, n, dl=4, db=0.0, sala=0.22, los=0.0):  # nasi, każdy na swoim instrumencie z odcinka 4
    if kto == "goryl": o.p("tuba_s" if dl < 8 else "tuba", f, n, dl, -8 + db, 1.0, -0.25, sala, los)
    elif kto == "tata": o.p("rogi_s" if dl < 8 else "rogi", f, n, dl, -9 + db, 0.8, 0.3, sala, los)
    elif kto == "golab": o.p("fagot", f, n, dl, -8 + db, 0.8, -0.1, sala, los)
    elif kto == "kotek": o.shamisen(f, n, dl, -11 + db, sala, 0.15)
    elif kto == "urzednik": marimba(o, f, n, -9 + db, dl)
    elif kto == "pajeczyca": o.g("klawesyn", f, n, dl, -11 + db, 106, 0.35, sala, los)
    elif kto == "mama": o.p("flet_s", f, n, dl, -11 + db, 0.8, -0.35, sala, los)
    elif kto == "dziewiatka": o.g("wibrafon", f, n, dl + 6, -11 + db, 94, 0.2, sala + 0.15)
    else: o.p("pizz", f, [n, n + 12], dl, -6 + db, 0.8, 0.0, sala, los); o.p("glock", f, n + 12, dl + 3, -19 + db, sala=sala + 0.1, los=los)


def kosmita(o, k, f, n, dl=20, db=0.0, sala=0.5, dur=False):  # drużyna z kosmosu: tygrys wiolonczele, robopies fala prostokątna, kosmita dzwonek, który zjeżdża, jednorożec harfa, meduza wibrafon, leniwiec fagot
    if k == 0: o.p("wiolonczele", f, [n, n + 12], dl, -12 + db, 0.6, -0.4, sala, szybko=0.05, wyl=0.5); o.g("kontrabas", f, n, dl, -16 + db, 90, -0.2, sala)
    elif k == 1: o.g("kwadrat", f, n, 3, -21 + db, 90, 0.4, sala); o.g("kwadrat", f + 3, n, dl * 0.4, -27 + db, 80, 0.4, sala)
    elif k == 2: o.g("celesta", f, n, dl, -9 + db, 96, -0.15, sala, ton=lambda t: (-400 if dur else -300) * min(1, t * 4))
    elif k == 3: o.p("harfa", f, [n, n + 7], dl, -10 + db, pan=0.25, sala=sala, los=0)
    elif k == 4: o.g("wibrafon", f, [n, n + (7 if dur else 1)], dl, -15 + db, 88, 0.55, sala + 0.1)
    else: o.g("fagot_d", f, n, dl, -9 + db, 96, -0.3, sala, atak=0.05)


def werble(o, a, b, k, db0, db1):  # tremolo werbla: k klatek między uderzeniami
    m = rowno(a, b, max(2, int((b - a) / k)))
    for i, f in enumerate(m): o.u("werbel", f, 0.35 + 0.3 * i / len(m), db0 + (db1 - db0) * i / len(m), 0.1, 0.15, los=0.12)


def tremolo_kotlow(o, a, b, n, db0, db1, k=1.6):
    m = rowno(a, b, max(2, int((b - a) / k)))
    for i, f in enumerate(m): o.kotly(f, n, 0.25 + 0.6 * i / len(m), db0 + (db1 - db0) * i / len(m), 0.3)


def aksamit(o, f, d, db=-20, n=(37, 56, 60, 63, 65)):  # świat Dziewiątki: bas, piano elektryczne, smyczki
    o.g("akbas", f, n[0], d * 0.8, db + 9, 92, 0, 0.25); o.g("ep", f + 0.4, list(n[1:]), d, db + 1, 74, 0.15, 0.4); pad(o, f, [n[0] + 12, *n[1:]], d + 2, db - 4, 0.3, 0.55)


def olbrzym_gra(o, f, n, dl, db=0.0, szybko=0.35):  # temat smoka w wersji, w której go nie widać: dwie i trzy oktawy za nisko
    o.p("tuba", f, n - 24, dl, -10 + db, 0.8, 0, 0.5, los=0, szybko=szybko, wyl=0.5); o.g("kontrabas", f, [n - 36, n - 24], dl, -11 + db, 96, 0, 0.45, atak=szybko); o.chor(f, [n - 24, n - 12], dl, -21 + db, 96, szybko, 0.7, oo=True)


# ------------------------------------------------------------------ części
def olbrzym(W):  # temat smoka G C D Es, każda nuta na jedno zdanie; mały skacze wysokim pizzicato; z wysokości olbrzyma słychać z niego jedną kropkę
    s = "ciemno"; o = Odcinek(0, Z.swieca + 1, 0.25, 3.4, naz="olbrzym"); W.append(o); a, b, c = slowo("g01", 1), do("g01") + 2, U(s, 2)
    for i, (f, e) in enumerate(((2, a), (a, b), (b, c), (c, Z.swieca - 5))): olbrzym_gra(o, f, G[i], e - f, (-3, 0, -3, -1)[i]); i in (1, 3) and (o.taiko(f, 0.7, -9, z=i), o.kotly(f, (36, 48, 38, 39)[i], 0.6, -12, 1.4))
    for i, f in enumerate(rowno(od("g02"), do("g02") + 2, 5)): o.p("pizz", f, (81, 86, 88, 86, 88)[i], 3, -8, pan=-0.05, sala=0.35, los=0); o.p("glock", f, (81, 86, 88, 86, 88)[i], 5, -23, sala=0.4, los=0)
    o.p("pizz", c + 2, 88, 3, -15, sala=0.9, los=0); o.g("szkatulka", c + 2, 88, 14, -21, 84, 0, 0.9)


def kosmiczna(W):  # pięć konturów, pięć instrumentów, jeden ciemny akord; leniwiec dokłada swoją nutę sekundę za późno, w środek zapowiedzi; pod kolanem goryla marimba udaje, że jej tu nie ma
    s = "ciemno"; o = Odcinek(Z.swieca, Z.TYTUL + 0.3, 0.05, 2.6, naz="kosmiczna drużyna"); W.append(o); e = do("g04")
    for i, f in enumerate(CH.SWIECA): kosmita(o, i, f, (36, 55, 87, 74, 70)[i], e - f, (1, 0, 0, 0, 0)[i])
    kosmita(o, 5, CH.LENIWIEC, 42, 11, 2, 0.35); o.p("tremolo", od("g04"), [60, 63, 67], e - od("g04"), -20, 0.6, 0, 0.4, szybko=0.8); werble(o, slowo("g04", 1), e, 1.4, -26, -13); tremolo_kotlow(o, slowo("g04", 1), e, 36 + 7, -24, -14)
    o.blacha(e, [36, 48, 55, 60, 63], 3.5, -6, 1.0, True); o.taiko(e, 0.9, -7, z=3); o.zestaw_perk(e, "c", -10); a = U(s, 4)
    o.p("wiolonczele_p", a + 1, [36, 48], 6, -7, sala=0.3); gra(o, "goryl", a + 9, 36, 4, -5); o.p("wiolonczele_p", a + 17, [43], 5, -11, sala=0.3); gra(o, "kotek", do("g05") + 1, 55, 4, -2)
    f = do("g06"); [gra(o, "urzednik", f + 1.7 * i, n, 2, -1 - i) for i, n in enumerate((75, 74, 75, 72))]; o.p("glock", f + 8, 96, 4, -22, sala=0.5, los=0)


def litery(W):  # G, C, D na harfie; zamiast czwartej nuty litery mrugają (jak klapa w odcinku 4)
    o = Odcinek(Z.TYTUL, U("pojedynki", 1) + 4, 0.12, 2.6, naz="litery"); W.append(o); b = Z.TYTUL
    o.taiko(b, 0.8, -8, z=1); o.p("steinway", b, [24, 36, 43], 34, -11, 0.8, 0, 0.4, wyl=0.4); o.nagranie(C + "Gong 1/gong_mf.wav", b, -21, dl=1.2, wyl=0.6); pad(o, b + 3, [36, 43, 48], 32, -22)
    for i, f in enumerate(CH.LITERY): o.p("pizz", f, (60, 63, 67, 72, 75, 79, 84, 87, 91, 96, 99)[i], 2, -15, pan=-0.5 + 0.1 * i, sala=0.35, los=0)
    for i, f in enumerate(rowno(od("g07") + 1, CH.MRUGA[0], 3)): o.p("harfa", f, [G[i], G[i] + 12], 12, -10, sala=0.5, los=0); o.g("celesta", f, G[i] + 12, 9, -17, 92, 0.1, 0.5)


def zero_hour(W):  # świat przyspiesza jak przewijana taśma: szesnastki coraz gęściej i coraz wyżej; leniwiec swoim krokiem na fagocie; STOP ucina w pół nuty
    s = "pojedynki"; o = Odcinek(Z.idzie, Z.STOP + 0.2, 0.006, 1.1, naz="zero hour"); W.append(o); f, k, i = Z.idzie + 1.0, 5.5, 0
    while f < Z.STOP - 0.3:
        g = min(1, (f - Z.idzie) / (od("g08") - Z.idzie)); t = int(9 * g); n = (60, 67, 63, 67, 62, 67, 65, 67)[i % 8] + t; cicho = -5.5 * (f > od("g08")) - 3 * g
        marimba(o, f, n + 12, -10 + cicho, 1.5); o.p("pizz", f, n, 1.2, -9 + cicho, pan=0.35 * (-1) ** i, sala=0.12, los=0); i % 2 == 0 and o.g("ksylofon", f, n + 24, 1, -17 + cicho, 96, -0.3, 0.12); i % 4 == 0 and o.zestaw_perk(f, "d", -10 + cicho)
        f += k; k = max(1.45, k * 0.90); i += 1
    for i, f in enumerate(CH.KROKI_L): kosmita(o, 5, f, (48, 43, 48, 43, 44)[i], 13, -1 + (i < 2)); o.p("wiolonczele_p", f, (36, 31, 36, 31, 32)[i] + 12, 6, -9, sala=0.25)


def stoi(W):  # czas stoi: orkiestra zamarzła na jednym akordzie i powoli się osuwa, pod nią co drugie tyknięcie najniższa nuta fortepianu
    o = Odcinek(Z.STOP, Z.GOL_A + 0.3, 0.01, 3.2, naz="stoi"); W.append(o); a, b = Z.STOP, Z.GOL_A; zj = lambda t: -70 * t
    o.p("tremolo", a, [61, 67, 73, 79], b - a + 2, -19, 0.6, 0, 0.55, szybko=0.02, ton=zj); o.chor(a, [49, 55], b - a, -22, 96, 0.02, 0.7, oo=True); o.blacha(a, [37, 49, 55], 2, -9, 0.9, True); o.g("dzwonki", a, [97, 103], 18, -19, 90, 0.2, 0.7)
    for i, f in enumerate(CH.TYKA): o.p("steinway", f, (25, 31)[i % 2], 9, -14 + 0.6 * i, 0.5, (-0.2, 0.2)[i % 2], 0.5, los=0); o.g("celesta", f, (85, 91)[i % 2], 8, -22, 80, (-0.4, 0.4)[i % 2], 0.6)


def godzina(W):  # 0:1; leniwiec kończy zdanie i nutę, goryl kończy ziewanie
    o = Odcinek(Z.GOL_A, Z.strzalB + 0.3, 0.03, 1.8, naz="po wszystkim"); W.append(o); a = Z.GOL_A; zj = lambda t: -300 * min(1.0, t / 0.9)
    o.p("puzony", a + 2, [43, 49, 55], od("g09") - a + 6, -11, 0.9, 0.2, 0.3, ton=zj); o.taiko(a, 0.8, -8, z=4); kosmita(o, 5, od("g09") + 2, 51, 10, -2); f = do("g09"); o.p("wiolonczele_p", f, [36, 48], 5, -8, sala=0.25)
    o.p("wiolonczele_p", (f + do("g10")) / 2, 43, 5, -14, sala=0.3); f = do("g10") + 1; gra(o, "goryl", f, 43, 2.5, -1); gra(o, "goryl", f + 3, 38, 4, 0)


def lew5(W):  # SUPERNOVA LION: te same dwa stopnie co w odcinku 4; panel; potem wszystko, co gra, znika w dziurze: wysokość i głośność lecą w dół
    s = "pojedynki"; o = Odcinek(Z.strzalB, Z.beknal - 4, 0.02, 1.5, klej=0.8, naz="lew zjedzony", blask=(2, 6, 0.3)); W.append(o); a, p, b = Z.LEWB, Z.PANELB, Z.DZIURA; k = (p - a) / 2; o.huk(Z.strzalB, -5, gong=True)
    for i, (n, ak, tr) in enumerate(((38, (57, 62, 65), (74, 77)), (34, (58, 62, 65), (77, 82)))):
        f = a + k * i; tutti(o, f, k + 0.3, n, [*ak, ak[0] + 12], -1 + 0.5 * i); o.taiko(f, 1, -5, z=40 + i); o.taiko(f + k / 2, 0.8, -8, "sredni", 0.3, z=i); o.shamisen(f, [ak[0], ak[1]], 5, -11); [o.p("trabki", f + k / 2 * q, x, k / 2, -5, sala=0.35) for q, x in enumerate(tr)]
    o.blacha(p, [43, 50, 55, 62], 4, -5, 1.0, True); m = rowno(p, b, 8); [o.taiko(f, 0.6 + 0.05 * i, -9 + 0.4 * i, ("sredni", "maly")[i % 2], 0.4 * (-1) ** i, z=20 + i) for i, f in enumerate(m)]; o.p("tremolo", p, [62, 67, 69], b - p, -14, 0.8, 0, 0.3, szybko=0.1); werble(o, p, b, 1.4, -20, -11)
    d = (Z.beknal - 5 - b) / S.KL; w = lambda t: -4300 * min(1.0, max(0.0, t - 0.12) / d) ** 2.2
    for kto, n, db in (("skrzypce", [77, 81, 86], -11), ("altowki", [65, 69], -11), ("trabki", [74, 77], -12), ("rogi", [57, 62], -12), ("wiolonczele", [41, 53], -11)): o.p(kto, b, n, Z.beknal - 4 - b, db, 0.9, 0, 0.25, szybko=0.03, ton=w)
    o.chor(b, [57, 65, 69], 14, -13); f, st = b + 5.0, 3.2
    for i, n in enumerate((101, 98, 96, 93, 89, 86, 84, 81, 77, 74, 72, 69, 65, 62, 60, 57, 53, 50, 48, 45, 41, 38)):
        if f < Z.beknal - 6: o.p("harfa", f, n, 3, -9, pan=0.5 * math.cos(i * 1.3) * (1 - i / 22), sala=0.2, los=0); f += st; st = max(0.8, st * 0.88)


def zjadl(W):  # „…zjadł go”: dwie nuty w dół
    o = Odcinek(do("g11") - 1, U("pojedynki", 3) + 3, 0.2, 1.6, naz="zjadł"); W.append(o); f = do("g11"); gra(o, "maly", f, 64, 3, -2, 0.35); gra(o, "maly", f + 4, 63, 5, -2, 0.35); o.p("fagot", f + 4, 39, 4, -11, sala=0.3)


def ksiezyc(W):  # rozkaz: temat smoka, dwie nuty; księżyc spada: smyczki zjeżdżają przez trzy oktawy, kotły rosną
    s = "pojedynki"; o = Odcinek(U(s, 3), od("g13") + 1, 0.05, 2.2, naz="księżyc"); W.append(o); a, b, c, d = U(s, 3), slowo("g12", 1), Z.KSIEZYC, od("g13")
    olbrzym_gra(o, a + 2, 67, b - a - 2, -1); olbrzym_gra(o, b, 72, c - b, 0); tremolo_kotlow(o, c - 12, c, 36, -22, -12); o.p("tremolo", b, [75, 79], c - b, -23, 0.5, 0, 0.5, szybko=0.3); o.nagranie(SUS + "cresc_1.5s.wav", c, -14, koniec=True)
    o.huk(c, -4, 36, gong=True); t0 = (d - c) / S.KL; zj = lambda t: -3300 * min(1.0, max(0.0, t - 0.15) / t0) ** 1.6
    for kto, n in (("skrzypce", [91, 94, 96]), ("tremolo", [87, 90]), ("altowki", [79, 82])): o.p(kto, c, n, d - c, -13, 0.85, 0, 0.35, szybko=0.05, ton=zj)
    olbrzym_gra(o, c, 74, d - c, 1, 0.05); tremolo_kotlow(o, c + 4, d, 38, -18, -8, 1.3)


def tytan(W):  # goryl: marsz na tubie; TAITAN: B-dur; robot trzyma, ale obrona leci w dół po pół tonu; osiem rękawic: osiem nut i osiem uderzeń; dwa palce przed linią zostaje jedna wysoka nuta
    s = "pojedynki"; o = Odcinek(od("g13"), od("g15") + 1, 0.10, 1.8, klej=0.8, naz="tytan", blask=(1, 3, 0.1)); W.append(o); a, q, b, c, e = od("g13"), slowo("g13", 1), Z.TYTAN, Z.RAZY8, Z.OBRONA
    for i, f in enumerate(rowno(a, q, 5)): gra(o, "goryl", f, (38, 38, 41, 43, 45)[i], 4, 0); o.kotly(f, (38, 38, 41, 43, 45)[i], 0.7, -9 + i, 0.4); o.taiko(f, 0.5 + 0.1 * i, -12 + i, "sredni", 0.2 * (-1) ** i, z=30 + i)
    tutti(o, q, do("g13") - q, 34, [58, 62, 65, 70], -3, chor=False); o.taiko(q, 1, -5, z=36); werble(o, do("g13") - 8, b, 1.3, -20, -12)
    o.huk(b, -2, 41); tutti(o, b, 6, 41, [57, 60, 65, 69], -1); m = rowno(b + 6, od("g14"), 5)
    for i, f in enumerate(m): d = m[1] - m[0]; o.p("puzony", f, [52 - i, 57 - i, 64 - i], d, -9, 0.9, 0.2, 0.3); o.p("tremolo", f, [69 - i, 76 - i], d + 1, -15, 0.8, -0.2, 0.3, szybko=0.08); o.kotly(f, 40 - i, 0.8, -8, 0.5); gra(o, "goryl", f, 40 - i, 3, 0)
    f = od("g14"); o.p("tremolo", f, [60, 64], c - f, -21, 0.5, 0, 0.35, szybko=0.3); o.p("wiolonczele", f, [36, 43], c - f, -18, 0.6, 0, 0.35, szybko=0.2); g = f + 0.55 * (slowo("g14", 1) - f)
    for i, n in enumerate((62, 65, 69, 74, 77, 81, 86, 89)): gra(o, "pajeczyca", g + (slowo("g14", 1) - g) / 8 * i, n, 3, 0)  # osiem rąk wyciąga się po kolei
    for i, (f, n) in enumerate(zip(CH.LAPIE8, (57, 60, 62, 65, 69, 72, 74, 77))): gra(o, "pajeczyca", f, [n, n + 12], 4, 1); o.p("rogi_s", f, n, 3, -7, 1.0, 0.3 * (-1) ** i, 0.25); o.p("skrzypce_s", f, n + 12, 2, -9, sala=0.2); o.taiko(f, 0.7, -9, "maly", 0.5 * (-1) ** i, z=50 + i)
    f = CH.LAPIE8[-1] + 1.6; up = lambda t: 100 * min(1.0, t / ((e - f) / S.KL)) ** 2
    [o.p("tremolo", f, n, e - f + 1, -9, 0.95, p, 0.3, szybko=0.08, ton=up) for n, p in ((57, -0.3), (64, 0.3), (69, 0), (76, 0.1))]; o.blacha(f, [45, 52, 57, 62], e - f, -9); o.p("bas", f, 33, e - f, -7); tremolo_kotlow(o, f, e, 45, -14, -6, 1.2); werble(o, f, e, 1.1, -16, -8)
    o.p("skrzypce", e, 93, 9, -20, 0.4, 0.1, 0.6, szybko=0.02, wyl=0.3)
    for i, n in enumerate((81, 78, 74, 69, 66, 62, 57, 54, 50, 45)): o.p("pizz" if n > 54 else "wiolonczele_p", e + 5 + 0.9 * i, n, 2, -8, pan=0.4 * (-1) ** i, sala=0.2, los=0.1)
    o.kotly(e + 14, 38, 0.8, -9, 0.6); f = CH.KCIUK; gra(o, "maly", f, 74, 4, 1); o.p("rogi_s", f, [62, 66, 69], 3, -11, sala=0.3)


def dziewiec_zyc(W):  # Dziewiątka po naszej stronie: kontrabas chodzi, osiem nut gamy i każda zostaje połknięta (zjeżdża w dół); dziewiąta, As, dopiero w bramce
    s = "pojedynki"; o = Odcinek(U(s, 4), Z.GOL_B + 0.2, 0.01, 1.8, naz="dziewięć żyć"); W.append(o); a, b, c, e = U(s, 4), Z.ZYCIA, od("g16"), Z.GOL_B
    aksamit(o, a + 1, b - a, -18); f = slowo("g15", 1) - 3; [o.g("wibrafon", x, n, 9, -11, 92, 0.2, 0.5) for x, n in ((f, 77), (f + 1.6, 75), (f + 3.2, 72))]
    for i, n in enumerate((61, 63, 65, 68, 70, 73, 75, 77, 80)): o.p("pizz", CH.KOPIE9[i], [n, n + 12], 2, -9 + 0.3 * i, pan=0.4 * (-1) ** i, sala=0.25, los=0)
    for i, f in enumerate(rowno(CH.LYKA[0], c, 9)): o.g("akbas", f, (37, 44, 49, 44, 42, 49, 44, 32, 37)[i], 4, -8, 100, 0, 0.2); o.g("szczotki", f, (40, 38)[i % 2], 4, -17, 84, -0.2, 0.2)
    lyk = lambda t: -1500 * min(1.0, max(0.0, t - 0.07) / 0.16) ** 1.5
    for i, (f, n) in enumerate(zip(CH.LYKA, (61, 63, 65, 68, 70, 73, 75, 77))): o.g("wibrafon", f - 2.2, n, 5, -7 + 0.4 * i, 104, 0.3 * (-1) ** i, 0.25, ton=lyk, wyl=0.05); o.p("trabki_s", f - 2.2, n, 2, -15 + 0.4 * i, sala=0.25)
    aksamit(o, c, e - c, -20, (44, 54, 58, 61, 63)); [gra(o, "golab", f, n, 2, -4) for f, n in ((c + 2, 44), (c + 11, 51), (c + 20, 44))]; werble(o, CH.TURLA, e, 1.2, -24, -12); tremolo_kotlow(o, CH.TURLA, e, 44, -22, -11)


def jeden(W):  # „IS ONE!!”: Des-dur i brakujące As; uścisk: ten sam motyw Dziewiątki, ale już w F-dur drużyny
    s = "pojedynki"; b, c, e = Z.GOL_B, Z.uscisk, Z.W1; o = Odcinek(b, e + 0.4, 0.03, 2.4, klej=0.8, naz="jeden", blask=(2, 5, 0.3)); W.append(o)
    o.huk(b, -1, 37); tutti(o, b, 14, 37, [61, 65, 68, 73], -3, chor=False); tutti(o, b + 14, c - b - 14, 36, [60, 64, 67, 70], -4, chor=False); o.p("trabki", b, [68, 80], 14, -8, sala=0.35); o.g("wibrafon", b, 80, 16, -9, 110, 0.2, 0.4)
    pad(o, c, [41, 53, 57, 60, 65], e - c, -15, 0.12); [(gra(o, "dziewiatka", c + 1 + 5.6 * i, n, 6, 3), o.p("steinway", c + 1 + 5.6 * i, n, 8, -14, 0.5, sala=0.4)) for i, n in enumerate((81, 79, 76, 72))]; o.p("rogi", c, 57, e - c, -15, 0.5, 0.3, 0.4)


def _naped(o, a, b, k, n, db=0.0, start=0):  # szesnastki smyczków i bas, trzy pojedynki po cztery uderzenia
    for i, f in enumerate(rowno(a, b, round((b - a) / (k / 4)))):
        j = i + start; m = n + (0, 0, 12, 0, 7, 0, 12, 3)[j % 8]; o.p("wiolonczele_s", f, m, 1.5, -8 + db, sala=0.15); o.p("skrzypce_s" if m + 24 > 60 else "altowki_s", f, m + 24, 1.5, -11 + db, pan=0.3, sala=0.15)
        if j % 2 == 0: o.p("bas", f, n - 12 if n > 45 else n, 2.2, -9 + db, los=0)


def cios_za_cios(W):  # trzy pojedynki po cztery uderzenia, każdy o pół tonu wyżej: kopnięcie na raz, obrona na trzy, cisza na cztery; przed strzałem gołębia muzyka zamiera jak w samo południe
    s = "pojedynki"; o = Odcinek(Z.W1, Z.W3 + 0.3, 0.01, 1.2, klej=0.8, naz="cios za cios", blask=(1, 4, 0.2)); W.append(o)
    for j, (w, n, ak) in enumerate(((Z.W1, 38, (57, 62, 65, 69)), (Z.W2, 39, (58, 63, 66, 70)))):
        k = 11.0; x = CH.WYMIANA[j + 1]; _naped(o, w, x["obrona"], k, n, j); o.zestaw_perk(w, "cs", -5); [o.zestaw_perk(w + k / 2 * i, "h" if i % 2 else "sw"[i // 2 % 2], -6) for i in range(1, 4)]
        o.blacha(w, [n, n + 12, *ak], 5, -6 + j, 1.0, True); [o.p("trabki", w + 5.5 + 5 * i, ak[(1, 2, 3)[i]] + 12, 5, -9 + j, sala=0.3) for i in range(3)]
        o.blacha(x["obrona"], [n + 7, n + 19, ak[1] + 7, ak[2] + 6], 7, -5 + j, 1.0, True); o.taiko(x["obrona"], 1, -5, z=70 + j); o.zestaw_perk(x["obrona"], "cs", -7); o.p("smyczki" if False else "tremolo", x["obrona"], [ak[0] + 12, ak[1] + 13], x["koniec"] - x["obrona"], -15, 0.7, 0, 0.3, szybko=0.06)
        [o.zestaw_perk(x["koniec"] + (w + 44 - x["koniec"]) / 4 * i, "1234"[i], -5) for i in range(4)]; gra(o, "tata" if j == 0 else "pajeczyca", x["koniec"], ak[0] if j == 0 else [ak[1] + 12, ak[2] + 12], 4, 1)


def samo_poludnie(W):  # gitara i gwizd, jedno uderzenie serca; strzał; piłka wraca na głowę; „obronił!” trzy razy, za każdym razem o stopień wyżej, na końcu bez oddechu
    s = "pojedynki"; o = Odcinek(Z.W3, U("zgaslo", 1) + 0.3, 0.02, 1.7, klej=0.8, naz="samo południe", blask=(1, 3, 0.1)); W.append(o); a = Z.W3; x = CH.WYMIANA[3]; q = [slowo("g53", i) for i in range(3)]; e = do("g53")
    o.g("nylon", a, [40, 47, 52], 14, -6, 112, -0.3, 0.45); o.g("gwizd", a + 1.5, 76, 8, -15, 96, 0.3, 0.7, ton=lambda t: -90 * math.exp(-t * 12) + 22 * math.sin(2 * math.pi * 5.6 * t)); o.g("nylon", a + 5.5, 59, 6, -9, 100, -0.3, 0.45)
    _naped(o, x["kop"], x["obrona"], 11, 40, 1); o.zestaw_perk(x["kop"], "cs", -5); o.blacha(x["kop"], [40, 52, 59, 64, 67], 6, -5, 1.0, True); o.p("tremolo", x["obrona"], [76, 82], x["koniec"] - x["obrona"], -13, 0.8, 0, 0.3, szybko=0.05); o.taiko(x["obrona"], 1, -6, z=77)
    f = x["koniec"]; gra(o, "golab", f, 40, 3, 1); gra(o, "golab", f + 4, 39, 5, 0); o.p("wiolonczele_p", f, [28 + 12, 52], 5, -6, sala=0.2)
    for i, (f, n, ak) in enumerate(zip(q, (41, 42, 43), ((60, 65, 68, 72), (61, 66, 70, 73), (62, 67, 71, 77)))):
        k = (q[i + 1] if i < 2 else e) - f; tutti(o, f, min(k * 0.6, 12) if i < 2 else k, n, list(ak), -5 + i, chor=i == 2); o.zestaw_perk(f, "cs", -6); i < 2 and [o.zestaw_perk(f + k * p, z, -8) for p, z in ((0.5, "w"), (0.75, "3"), (0.88, "4"))]
    werble(o, q[2] + 4, e, 1.2, -18, -8); tremolo_kotlow(o, q[2] + 4, e, 43, -16, -7); o.nagranie(SUS + "cresc_1.5s.wav", e, -10, koniec=True)


def gasnie(W):  # rozkaz cicho; potem akord orkiestry, z którego każda gasnąca lampa zabiera najwyższą nutę; na końcu zostaje samo C i też gaśnie
    s = "zgaslo"; o = Odcinek(U(s, 1), CH.CZERN + 1, 0.02, 2.0, naz="gaśnie"); W.append(o); a, b, c = U(s, 1), slowo("g18", 1), Z.CIEMNO; olbrzym_gra(o, a, 67, b - a, -3, 0.15); olbrzym_gra(o, b, 72, c - b, -1)
    o.p("wiolonczele", c - 3, [36, 43], CH.LAMPY[-1] - c + 3, -11, 0.8, 0, 0.35, szybko=0.1, wyl=0.03)
    for n, e in zip((75, 72, 67, 63, 60, 55, 48, 36), [c, *CH.LAMPY]):
        kto = "wiolonczele" if n < 55 else "altowki" if n < 66 else "skrzypce"; o.p(kto, c - 6, n, e - c + 6, -10, 0.85, 0.3 * math.cos(n), 0.25, los=0, szybko=0.12, wyl=0.02); o.g("chor", c - 6, n, e - c + 6, -18, 100, 0, 0.3, atak=0.2, wyl=0.03); o.g("blacha", c - 6, n, e - c + 6, -19, 96, 0, 0.25, atak=0.2, wyl=0.03)


def roj(W):  # tysiąc skrzydeł: niski klaster narasta do siatki
    o = Odcinek(Z.ROJ, Z.GOL_C + 0.3, 0.02, 1.6, naz="rój"); W.append(o); a, b = Z.ROJ, Z.GOL_C; o.g("kontrabas", a, [24, 25, 31], b - a, -10, 100, 0, 0.3, atak=0.6); o.p("tremolo", a, [55, 56, 61], b - a, -20, 0.7, 0, 0.35, szybko=0.7); o.chor(a, [48, 49, 54], b - a, -20, 100, 0.7, 0.5); tremolo_kotlow(o, a, b, 36, -24, -11)


def podania(W):  # nie ma orkiestry, są dźwięki piłki. Krąg światła mija każdego po kolei: osiem cichych nut. Podania: goryl A, Lady Eight D, kotek E; F przychodzi dopiero z golem, którego nikt nie słyszy
    o = Odcinek(Z.pofB, Z.KULISY, 0.5, 4.5, naz="podania"); W.append(o); NUTY = dict(kotek=64, golab=57, goryl=45, pajeczyca=81, tata=62, mama=86, dziewiatka=77, urzednik=69)
    for f, k in CH.KRAG: x, g = CH.MIEJSCA[k]; gra(o, k, f, NUTY[k], 5, -9 - 5 * g, 0.9)
    for f, w, k in CH.PODANIA:
        if w == "tok": n = dict(goryl=57, pajeczyca=74, kotek=76)[k]; gra(o, k, f + 0.3, n, 7, -5, 0.95); o.p("harfa", f + 0.3, n, 20, -15, pan=CH.MIEJSCA[k][0] * 0.7, sala=1.2, los=0); o.g("oo", f + 1, n, 12, -25, 80, CH.MIEJSCA[k][0] * 0.6, 1.2, atak=0.15)
    f = CH.PUF + 1; o.p("harfa", f, [77, 89], 30, -22, pan=0.3, sala=1.0, los=0); o.g("szkatulka", f, 89, 26, -26, 84, 0.3, 1.0)


def kulisy(W):  # zwrot akcji: temat olbrzyma na pozytywce, w prawdziwym rozmiarze; sprężyna powoli się kończy
    o = Odcinek(Z.KULISY, U("lampa", 1) + 14, 0.4, 3.0, naz="kulisy", blask=(0, 3, 0)); W.append(o); a, b = Z.KULISY + 2, U("lampa", 1) - 1; k = (b - a) / 4.4; pad(o, a, [48, 55, 63], b - a, -23, 0.6)
    for i, x in enumerate((0, 0.92, 1.92, 3.1)): f = a + k * x; o.g("szkatulka", f, [G[i] + 12, G[i] + 24], 26, -6, 98, 0.05, 0.4); o.p("harfa", f, G[i], 20, -13, sala=0.5, los=0); i < 3 and o.g("szkatulka", f + k * 0.5, (75, 79, 79)[i], 12, -14, 84, -0.2, 0.4)


def dwa_glosy(W):  # pierwsza połowa sceny bez muzyki. Potem po dwie nuty między zdaniami, a po „to byłeś TY” oba tematy razem, o ton od siebie: smok powtarza każdy krok małego chwilę później
    s = "lampa"; o = Odcinek(do("g32") - 1, Z.pokrywa + 3, 0.12, 3.6, naz="dwa głosy", blask=(0, 2, 0)); W.append(o); maly = lambda f, n, db=0, dl=22: (o.p("steinway", f, n, dl, -12 + db, 0.3, 0.2, 0.5, los=0, wyl=0.5), o.p("pizz", f, n, 4, -17 + db, 0.4, 0.2, 0.5, los=0))
    smok = lambda f, n, db=0, dl=20: (o.g("szkatulka", f, [n, n + 12], dl, -11 + db, 90, -0.25, 0.5), o.p("harfa", f, n, dl, -17 + db, pan=-0.3, sala=0.5, los=0))
    f = do("g32") + 1; maly(f, 69, -2); maly(f + 5, 74, -3); f = do("g33") + 2; smok(f, 67, -2); smok(f + 6, 72, -3); f = do("g34") + 1; maly(f, 76, -3)
    a, b = do("g35") + 3, Z.pokrywa; k = (b - a) / 4.4; pad(o, a - 1, [41, 48], b - a, -24, 0.8, gm=False)
    for i in range(4): f = a + k * i; maly(f, T[i], 1); smok(f + 2.2, G[i], 1); i == 2 and pad(o, f, [53, 57, 60], b - f + 4, -23, 0.7)


def slonce(W):  # ręka na pokrywie: c-moll drży i waha się; światło: C-dur na całą orkiestrę
    s = "swiatlo"; o = Odcinek(Z.pokrywa, od("g36") + 3, 0.35, 3.2, klej=0.8, naz="słońce", blask=(2, 6, 0.3)); W.append(o); a, w, z, b = Z.pokrywa, CH.WAHA, CH.ZDEJMUJE, Z.SLONCE; c = U(s, 2)
    o.p("tremolo", a, [60, 63], w - a, -21, 0.5, 0, 0.4, szybko=0.3); o.p("tremolo", z, [60, 63, 67, 72], b - z, -13, 0.8, 0, 0.35, szybko=0.25); o.g("kontrabas", a, [24, 36], b - a, -14, 92, 0, 0.35, atak=0.5); o.chor(z, [48, 55, 60], b - z, -17, 100, 0.25, 0.6, oo=True)
    [o.p("harfa", z + (b - z) / 14 * i, n, 8, -11 + 0.4 * i, pan=-0.4 + 0.06 * i, sala=0.4, los=0) for i, n in enumerate((48, 55, 60, 63, 67, 72, 74, 75, 79, 84, 86, 87, 91, 96))]; o.nagranie(SUS + "cresc_1.5s.wav", b, -9, koniec=True); tremolo_kotlow(o, z, b, 43, -18, -7, 1.1)
    o.huk(b, 0, 36, gong=True); tutti(o, b, c - b + 2, 36, [60, 64, 67, 72], 0); o.p("trabki", b, [76, 79], c - b, -6, sala=0.4); o.p("skrzypce", b, [84, 88, 91], c - b + 4, -8, 1.0, 0, 0.45, wyl=0.6); o.p("rogi", b, [55, 64], c - b, -8, 1.0, 0.3, 0.4)
    [o.p("harfa", b + 1.1 * i, n, 10, -13, pan=0.4 * math.cos(i), sala=0.5, los=0) for i, n in enumerate((60, 64, 67, 72, 76, 79, 84, 88, 91, 96, 100, 103))]; o.p("skrzypce", c, 88, od("g36") - c + 4, -22, 0.35, 0.1, 0.6, szybko=0.3, wyl=0.5)


def od_kiedy(W):  # 2:2: komentator traci rozum na pizzicato i drewienkach
    o = Odcinek(od("g36") - 1, U("swiatlo", 3) + 4, 0.15, 1.3, naz="od kiedy"); W.append(o); a, b = slowo("g36", 1), do("g36")
    for i, f in enumerate(rowno(od("g36") + 1, b, 12)): o.p("pizz", f, (72, 76, 74, 77, 76, 79, 77, 81, 79, 83, 81, 84)[i], 2, -10, pan=0.3 * (-1) ** i, sala=0.25, los=0.05); i % 3 == 0 and o.p("wiolonczele_p", f, (48, 43, 45, 43)[i // 3], 4, -10, sala=0.25)
    gra(o, "maly", b + 1, 79, 3, 0); gra(o, "maly", b + 4, 84, 4, 0)


def kapitan(W):  # tygrys: ciepłe wiolonczele; klękanie: te same pięć głosów co w ciemności, teraz w C-dur; temat smoka na rogach i ostatnia nuta E zamiast Es; urzędnik kładzie na nim swoją marimbę
    s = "swiatlo"; o = Odcinek(U(s, 3) - 2, od("g39") + 6, 0.35, 3.2, naz="kapitan", blask=(0, 2, 0)); W.append(o); a, c, e = U(s, 3), U(s, 4), do("g38"); pad(o, a + 1, [44, 51, 56, 60], c - a, -18, 0.5); o.p("wiolonczele", od("g37") + 1, [44, 51], c - od("g37"), -14, 0.5, -0.2, 0.45, szybko=0.3, wyl=0.5)
    o.linia("rogi", [(slowo("g37", 1), 60, 11), (do("g37") - 6, 62, 14)], -14, sala=0.5, pan=0.25, sila=0.55)
    for i, f in enumerate(CH.KLEKA): kosmita(o, i, f, (36, 55, 76, 79, 72)[i], e - f if i == 0 else 24, (0, -2, -1, 0, -2)[i], dur=True)
    AK = ((48, 55, 60, 64), (41, 53, 57, 60), (43, 55, 59, 62), (48, 55, 60, 64)); x = [c + 3, slowo("g38", 1) + 1, slowo("g38", 2) - 1, slowo("g38", 3) - 2, e + 10]
    for i, n in enumerate((67, 72, 74, 76)): d = x[i + 1] - x[i]; pad(o, x[i], AK[i], d, -17, 0.2); o.p("rogi", x[i], n - 12, d + 1, -10, 0.6, 0.25, 0.45, szybko=0.12, wyl=0.3); o.p("skrzypce", x[i], n, d + 1, -15, 0.5, 0.1, 0.5, szybko=0.2, wyl=0.4)
    kosmita(o, 5, x[3] + 12, 48, 16, -3); [gra(o, "urzednik", e - 1 + 2.4 * i, n, 5, -2) for i, n in enumerate((72, 76, 79))]


def do_gry(W):  # „…to gramy!”: werbel, kotły, smyczki ruszają z miejsca
    s = "swiatlo"; o = Odcinek(slowo("g39", 1) - 3, U("final5", 1) + 0.3, 0.02, 1.5, naz="do gry"); W.append(o); a, b = slowo("g39", 1), U("final5", 1); werble(o, a, b, 1.35, -24, -10); tremolo_kotlow(o, a + 8, b, 43, -20, -8); k = (b - a) / 14
    for i in range(14): f = a + k * i; o.p("wiolonczele_s", f, (43, 43, 55, 43)[i % 4], 2, -13 + 0.4 * i, sala=0.2); i > 5 and o.p("skrzypce_s", f, (67, 71, 74, 79)[i % 4], 2, -15 + 0.4 * i, sala=0.2)
    o.p("trabki_s", b - 6, 67, 2.5, -10, sala=0.3); o.p("trabki_s", b - 3, 71, 2.5, -9, sala=0.3); o.nagranie(SUS + "cresc_1.5s.wav", b, -12, koniec=True)


def rozbieg(W):  # dwa rozbiegi na zmianę: nasz d-moll, potem smoka c-moll, wspólny galop
    s = "final5"; o = Odcinek(U(s, 1), Z.SMOKI + 0.3, 0.01, 1.3, klej=0.8, naz="rozbieg", blask=(1, 4, 0.2)); W.append(o); a, b, e = U(s, 1), od("g41") - 1, Z.SMOKI; k = (e - a) / 20
    for i in range(20):
        f = a + k * i; n = 38 if f < b else 36; g = i / 20; o.p("wiolonczele_s", f, n + (0, 7, 12, 7)[i % 4] + 0, 2, -8 + 2 * g, sala=0.2); [o.p("altowki_s" if i % 2 else "skrzypce_s", f + k / 2 * j, n + (24, 27, 31, 36)[(i + j) % 4], 1.4, -12 + 2 * g, pan=0.3 * (-1) ** j, sala=0.2) for j in (0, 1)]
        o.zestaw_perk(f, ("cs" if i == 0 else "s", "h", "w", "h")[i % 4], -6 + g); i % 2 == 0 and o.p("bas", f, n - 12, 3, -9, los=0); i % 4 == 0 and o.kotly(f, n, 0.8, -9, 0.4)
    o.blacha(a, [38, 50, 57, 62, 65], 6, -5, 1.0, True); [o.p("trabki", f, n, d, -10, sala=0.3) for f, n, d in ((do("g40") - 2, 69, 3), (do("g40") + 1, 74, 4))]; o.blacha(b, [36, 48, 55, 60, 63], 6, -6, 1.0, True)
    o.linia("rogi", [(b + 8, 55, 8), (b + 16, 60, 8), (b + 24, 62, 8), (b + 32, 63, e - b - 32)], -11, sala=0.35, pan=0.25, sila=0.8); werble(o, e - 16, e, 1.2, -18, -8)


def smoki(W):  # TWIN DRAGONS: temat smoka pierwszy raz w pełnej sile; „gotowy, partnerze?”: orkiestra cofa się o krok; LWY: temat małego na trąbkach, w dwóch oktawach
    s = "final5"; o = Odcinek(Z.SMOKI, Z.ZDERZENIE + 0.3, 0.01, 1.7, klej=0.8, naz="smoki i lwy", blask=(2, 6, 0.3)); W.append(o); a, c, b, e = Z.SMOKI, od("g42") - 1, Z.LWY, Z.ZDERZENIE; k = (c - a) / 4; o.huk(a, -1, 36, gong=True)
    for i, (n, bas, ak) in enumerate(zip(G, (36, 36, 43, 36), ((60, 63, 67), (60, 63, 67), (59, 62, 67), (60, 63, 67)))): f = a + k * i; tutti(o, f, k + 0.2, bas, [*ak, n], -2); o.p("trabki", f, n, k, -5, sala=0.35); o.p("puzony", f, n - 12, k, -7, sala=0.35); o.taiko(f, 0.9, -7, z=80 + i)
    pad(o, c, [36, 48, 55, 60, 63], b - c, -17, 0.1); o.p("tremolo", c, [67, 72], b - c, -19, 0.6, 0, 0.35, szybko=0.1); [o.wlej(serce(0.8), f, -9, gr="perkusja") for f in rowno(c + 2, b, 6)]; f = do("g42"); gra(o, "kotek", f, 57, 3, 0); gra(o, "maly", f + 1.6, 69, 3, 0); werble(o, od("g43") + 8, b, 1.3, -22, -9)
    k = (e - b) / 4; o.huk(b, 0, 38); o.taiko(CH.KOPIA2[1], 1, -4, z=90)
    for i, (n, bas, ak) in enumerate(zip(T, (38, 38, 45, 34), ((62, 65, 69), (62, 65, 69), (61, 64, 69), (62, 65, 70)))): f = b + k * i; tutti(o, f, k + 0.2, bas, [*ak, n], -1); o.p("trabki", f, [n, n + 12 if n < 75 else n], k, -5, sala=0.35); o.p("skrzypce", f, [n + 12], k, -8, sala=0.35); o.shamisen(f, [n - 12, n], 4, -10); o.taiko(f, 0.9, -7, z=94 + i)


def remis(W):  # oba tematy naraz, o ton od siebie, więc nic nie chce się rozwiązać; z każdym okrążeniem o pół tonu wyżej i ciaśniej; wszystko urywa się przed „pof”
    b, e = Z.ZDERZENIE, CH.CISZA[2][0]; o = Odcinek(b, e + 0.2, 0.012, 1.2, klej=0.6, naz="remis", blask=(2, 6, 0.3)); W.append(o); o.huk(b, 1, 36, gong=True); k = (e - b) / 12
    for i in range(12):
        f = b + k * i; t = i // 4; n, m = T[i % 4] + t, G[i % 4] + t; o.p("trabki", f, n, k, -5, sala=0.3); o.p("skrzypce", f, [n, n + 12], k, -7, sala=0.3); o.p("puzony", f, m - 12, k, -5, sala=0.3); o.p("rogi", f, m, k, -7, sala=0.3); o.chor(f, [m - 12, n], k, -11, 120, 0.02); o.p("tuba", f, 36 + t, k, -6); o.p("bas", f, 24 + t + 12, k, -6)
        o.taiko(f, 0.8 + 0.2 * (i % 2 == 0), -6 + 0.2 * i, ("duzy", "sredni")[i % 2], 0.3 * (-1) ** i, z=100 + i); o.kotly(f + k / 2, 36 + t, 0.8, -9, 0.4); [o.p("skrzypce_s" if j % 2 else "wiolonczele_s", f + k / 4 * j, (n + 12, m - 24 + 12)[j % 2 == 0], 1.4, -11, sala=0.15) for j in range(4)]
    o.p("tremolo", b, [81, 82, 86], e - b, -13, 0.9, 0, 0.3, szybko=0.3, ton=lambda t: 200 * min(1.0, t / 2.3) ** 1.5); werble(o, e - 24, e, 1.1, -16, -7)


def platki(W):  # „+2”: dwie nuty; płatki: harfa opada w F-dur; kosmita wycofuje się na palcach
    s = "final5"; o = Odcinek(CH.PLUS2 - 1, Z.GOL_D + 0.2, 0.01, 3.0, naz="płatki", blask=(0, 4, 0.1)); W.append(o); a, b, e = CH.PLUS2, Z.PEKNIE, Z.GOL_D; [(o.g("celesta", a + 4 * i, n, 9, -10, 96, 0.1, 0.5), o.p("glock", a + 4 * i, n, 8, -14, sala=0.5, los=0)) for i, n in enumerate((77, 81))]
    pad(o, b, [41, 53, 57, 60, 65], od("g44") - b + 12, -15, 0.05); o.chor(b, [53, 60, 65], od("g44") - b + 6, -18, 96, 0.05, 0.7, oo=True)
    [o.p("harfa", b + 1.15 * i, n, 12, -9 - 0.15 * i, pan=0.5 * math.cos(0.9 * i), sala=0.55, los=0) for i, n in enumerate((101, 96, 93, 89, 91, 88, 84, 86, 81, 84, 79, 77, 81, 76, 72, 74, 69, 72, 67, 65))]; [o.g("celesta", b + 3 + 5 * i, n, 9, -16, 84, 0.4 * (-1) ** i, 0.6) for i, n in enumerate((96, 93, 89, 84))]
    f = slowo("g44", 1); [o.p("wiolonczele_p", x, n, 3, -10, sala=0.25) for x, n in ((f - 3, 41), (f + 6, 48))]; m = rowno(CH.ODSUWA - 3, e - 1, 4); [o.p("pizz", x, (65, 67, 69, 72)[i], 2, -10 + i, sala=0.25, los=0) for i, x in enumerate(m)]; werble(o, e - 12, e, 1.2, -22, -10); o.nagranie(SUS + "cresc_1.5s.wav", e, -8, koniec=True)


def trzy_dwa(W):  # 3:2: F-dur; temat małego i zaraz po nim, w odpowiedzi, temat smoka w dur
    s = "final5"; o = Odcinek(Z.GOL_D, U("trzy", 1) + 3, 0.10, 2.4, klej=0.8, naz="trzy dwa", blask=(2, 6, 0.3)); W.append(o); a, e = Z.GOL_D, do("g45"); k = (e - a) / 8; o.huk(a, 1, 41, gong=True)
    for i, (n, bas, ak) in enumerate(zip((*T, 72, 77, 79, 81), (41, 34, 36, 41, 41, 34, 36, 41), ((60, 65, 69), (58, 62, 65), (60, 64, 67), (60, 65, 69), (60, 65, 69), (62, 65, 70), (60, 64, 67), (60, 65, 69)))):
        f = a + k * i; tutti(o, f, k + 0.2, bas, [*ak, ak[0] + 12], -2 if i < 4 else -3, chor=i in (0, 7)); o.p("trabki", f, n, k, -6, sala=0.35); o.p("skrzypce", f, [n, n + 12], k, -8, sala=0.35); o.zestaw_perk(f, "cs" if i % 4 == 0 else "s", -6); o.zestaw_perk(f + k / 2, "w", -7); i % 2 and gra(o, "maly", f, n, 3, -3)
    tutti(o, e, 6, 41, [60, 65, 69, 77], -2); o.taiko(e, 1, -5, z=110)


def o_dwa(W):  # smok liczy, o ile przegrał: pozytywka na palcach; „jeden” to F, „dwa” to G i trzeciej nuty brakuje, więc wszystko zawisa na dominancie i czeka
    s = "trzy"; o = Odcinek(U(s, 1), od("g49") + 0.2, 0.01, 1.8, naz="o dwa"); W.append(o); a = U(s, 1); smok = lambda f, n, db=0: (o.g("szkatulka", f, [n, n + 12], 12, -11 + db, 92, -0.25, 0.4), o.p("pizz", f, n, 3, -14 + db, 0.5, -0.25, 0.3, los=0))
    pad(o, a + 2, [41, 48], slowo("g46", 2) - a, -23, 0.4, gm=False); smok(slowo("g46", 0) + 10, 67); smok(slowo("g46", 0) + 15, 72); smok(slowo("g46", 1) + 7, 74); f = do("g46"); smok(f, 76, 1); o.p("wiolonczele_p", f, 43, 3, -10, sala=0.25)
    gra(o, "maly", slowo("g47", 1) - 3, 65, 2, -2); f = do("g47"); gra(o, "maly", f, 67, 3, 0); gra(o, "maly", f + 3, 67, 3, 1); o.p("wiolonczele_p", f, 41, 4, -9, sala=0.25); o.p("wiolonczele_p", f + 6, 48, 4, -10, sala=0.25)
    b, c, d = od("g48"), slowo("g48", 1), slowo("g48", 2); m = rowno(b, d, 8); [(o.p("wiolonczele_p", f, (41, 48, 43, 48)[i % 4], 4, -12, sala=0.25), i % 2 and o.nagranie(C + "Woodblock/wood_click_pp_rr1.wav", f, -16, 0.3, 0.2)) for i, f in enumerate(m)]
    smok(c - 6, 77, 2); o.p("rogi_s", c - 6, 65, 3, -13, sala=0.3); [gra(o, "maly", d - 8 + 3 * i, 79 - 12, 3, 1) for i in (0, 1)]; e = od("g49")
    for i, f in enumerate(rowno(d, e, 6)): o.nagranie(C + "Woodblock/wood_click_%s.wav" % ("mp", "pp_rr1")[i % 2], f, -11, 0.3 * (-1) ** i, 0.25)
    o.p("tremolo", d, [60, 65, 67], e - d, -19, 0.6, 0, 0.35, szybko=0.3); o.p("wiolonczele", d, [36, 43], e - d, -17, 0.6, 0, 0.35, szybko=0.3); werble(o, do("g48"), e, 1.2, -22, -9); tremolo_kotlow(o, do("g48"), e, 36, -20, -8)


def trzy(W):  # „THREE!!”: brakujące A i cała orkiestra; temat pierwszy raz na trzy głosy; koszulka spada na rogi; Dziewiątka już w F-dur, jak u siebie
    s = "trzy"; o = Odcinek(od("g49"), U("cien5", 1) + 1, 0.08, 2.4, klej=0.8, naz="trzy", blask=(2, 5, 0.3)); W.append(o); a, b = od("g49"), Z.koszulka3; o.huk(a, 0, 41, gong=True); tutti(o, a, 7, 41, [60, 65, 69, 81], -1, chor=False); k = (b - a - 7) / 4
    for i, ak in enumerate(((60, 65, 69), (65, 70, 74), (67, 72, 76), (69, 72, 77))): f = a + 7 + k * i; o.p("trabki", f, ak[2], k, -6, sala=0.35); o.p("rogi", f, ak[1], k, -7, sala=0.35); o.p("puzony", f, ak[0] - 12, k, -8, sala=0.35); o.p("skrzypce", f, [ak[2], ak[2] + 12], k, -9, sala=0.35); o.p("altowki", f, ak[1], k, -10, sala=0.3); o.p("bas", f, (41, 34, 36, 41)[i], k, -7); gra(o, "maly", f, ak[2], 3, -3); o.g("szkatulka", f, ak[1] + 12, 8, -14, 96, -0.3, 0.3); gra(o, "dziewiatka", f, ak[0] + 12, 4, -3); o.zestaw_perk(f, ("cs", "w")[i % 2], -7)
    f = b + 6; gra(o, "goryl", f, 41, 5, 0); o.p("glock", f, [89, 93], 6, -15, sala=0.4, los=0); g, e = od("g50"), do("g50"); pad(o, b, [41, 53, 60], g - b, -20, 0.2); aksamit(o, g - 2, e - g + 4, -20, (41, 57, 60, 64, 67)); o.g("szczotki", g + 8, 40, 8, -20, 80, -0.2, 0.2); o.g("szczotki", g + 24, 38, 8, -20, 80, -0.2, 0.2)
    f = e - 1; [gra(o, "dziewiatka", f + x, n, 6, 1, 0.3) for x, n in ((0, 81), (2.2, 79), (4, 76), (6, 72))]


def kto_siodmy(W):  # błysk: F-dur; „kto jest 7?”: dwie nuty z pytajnikiem; leniwiec mówi swoje, a harmonia pod nim po cichu gaśnie
    s = "cien5"; o = Odcinek(Z.zdjecie5, Z.lampy5 + 0.4, 0.03, 2.6, naz="kto siódmy"); W.append(o); a, g, e = Z.zdjecie5, od("g51"), Z.lampy5; tutti(o, a, 5, 41, [57, 60, 65, 69], -3); o.taiko(a, 1, -6, z=12); o.zestaw_perk(a, "c", -7); gra(o, "maly", a, 77, 5, 1)
    for i, n in enumerate((69, 76)): f = a + 6 + 5 * i; o.p("pizz", f, [n, n + 12], 4, -6, pan=(-0.4, 0.4)[i], sala=0.4, los=0); o.g("celesta", f, n + 12, 10, -13, 92, (-0.4, 0.4)[i], 0.5)
    x = [g, slowo("g51", 1), slowo("g51", 2), e]
    for i, (n, ak) in enumerate(((48, (41, 53, 57, 60)), (46, (41, 53, 56, 60)), (44, (37, 49, 53, 56)))): pad(o, x[i], ak, x[i + 1] - x[i], -21, 0.3); kosmita(o, 5, x[i] + 6, n, 16, -4); o.p("wiolonczele_p", x[i] + 6, n - 12 + (12 if n < 46 else 0), 6, -13, sala=0.3)


def siodemka(W):  # każda lampa zabiera jedną nutę; „bracie”: jeden wysoki flażolet i pod nim jego własny shamisen, za nisko i za wolno; złote oczy otwierają się na G, od którego zaczyna się film
    s = "cien5"; o = Odcinek(Z.lampy5 - 1, S.N - 4, 0.25, 3.2, naz="siódemka"); W.append(o); a, g, h, b = Z.lampy5, od("g52"), do("g52"), Z.oczy5
    for n, e in zip((72, 68, 65, 61, 56, 53), CH.LAMPY5): kto = "wiolonczele" if n < 55 else "altowki" if n < 66 else "skrzypce"; o.p(kto, a - 1, n, e - a + 1.5, -12, 0.7, 0.3 * math.cos(n), 0.35, los=0, szybko=0.08, wyl=0.04); o.g("wolne", a - 1, n, e - a + 1.5, -18, 88, 0, 0.35, atak=0.08, wyl=0.05)
    o.g("kontrabas", a, [25, 37], b - a, -14, 92, 0, 0.4, atak=0.6); o.p("skrzypce", g - 4, 97, b - g + 4, -25, 0.3, 0.2, 0.7, szybko=0.4, wyl=0.05); o.shamisen(h + 1, 50, 9, -10, 0.6, 0.35); o.shamisen(h + 4, 44, 12, -9, 0.6, 0.35)
    olbrzym_gra(o, b + 1, 67, S.N - b - 6, -4, 0.3); o.taiko(CH.OCZY, 0.8, -10, z=13)


CZESCI = [olbrzym, kosmiczna, litery, zero_hour, stoi, godzina, lew5, zjadl, ksiezyc, tytan, dziewiec_zyc, jeden, cios_za_cios, samo_poludnie, gasnie, roj, podania, kulisy, dwa_glosy, slonce, od_kiedy, kapitan, do_gry, rozbieg, smoki, remis, platki, trzy_dwa, o_dwa, trzy, kto_siodmy, siodemka]
SCENY = dict(olbrzym="ciemno", kosmiczna="ciemno tytul5", litery="tytul5 pojedynki", **dict.fromkeys("zero_hour stoi godzina lew5 zjadl ksiezyc tytan dziewiec_zyc jeden cios_za_cios".split(), "pojedynki"), samo_poludnie="pojedynki zgaslo", gasnie="zgaslo", roj="zgaslo", podania="sonar nogi", kulisy="nogi lampa", dwa_glosy="lampa swiatlo", slonce="swiatlo", od_kiedy="swiatlo", kapitan="swiatlo",
             do_gry="swiatlo final5", **dict.fromkeys("rozbieg smoki remis platki".split(), "final5"), trzy_dwa="final5 trzy", o_dwa="trzy", trzy="trzy cien5", kto_siodmy="cien5", siodemka="cien5")  # z czego część bierze czas
FALA = dict(slonce=lambda: [(Z.SLONCE, 0), (U("swiatlo", 2) - 2, -1), (U("swiatlo", 2) + 3, -13)], lew5=lambda: [(Z.DZIURA, 0), (Z.DZIURA + 14, -1), (Z.beknal - 16, -8), (Z.beknal - 7, -26)], remis=lambda: [(Z.ZDERZENIE, 0), (Z.ZDERZENIE + 8, -2.5), (CH.CISZA[2][0], 1.5)])  # głośność części w czasie: nazwa → funkcja zwracająca [(klatka, dB)]
POZIOM = dict(dict.fromkeys(SCENY, 2), olbrzym=5, dwa_glosy=0, kapitan=0, smoki=3, remis=4)  # o ile dB głośniej cała część (bez liczenia jej od nowa)


def _chwile(a, b):  # wszystko z chwile.py, co wypada w tych scenach, liczone od ich początku
    w = []
    def zbierz(n, x):
        if isinstance(x, (int, float)): a <= x < b and w.append((n, round(x - a, 2)))
        elif isinstance(x, (list, tuple)): [zbierz(n, y) for y in x]
        elif isinstance(x, dict): [zbierz(n + str(k), y) for k, y in x.items()]
        elif isinstance(x, str): w.append((n, x))
    [zbierz(n, v) for n, v in sorted(vars(CH).items()) if n.isupper() and n not in ("S", "Z", "OD", "TU", "SLOWA", "_G", "_DL", "PYTA")]; return w


def odcisk(c):  # zmienia się, gdy zmieni się zapis tej części, zespół, instrumenty albo czas w jej scenach (sam przesuw całej sceny i nowe nagranie kwestii niczego nie zmieniają)
    g = lambda p: open(p, encoding="utf-8").read().split(D.ZNAK)[0].split('"""', 2)[-1]; n = SCENY[c.__name__].split(); a = S.SCENY[n[0]]["od"]; b = S.SCENY[n[-1]]["do"]
    czas = [(k, S.SCENY[k]["od"] - a, S.SCENY[k]["ujecia"], S.SCENY[k]["n"]) for k in n] + [(k, v - a) for k, v in S.ZD.items() if a <= v < b] + [(q["id"], [slowo(q["id"], i) - a for i in range(len(CH.SLOWA.get(q["id"], (0,))))], q["do"] - a) for q in S.GLOSY if a <= q["od"] < b] + _chwile(a, b)
    return hashlib.sha1((g(os.path.join(TU, "muzyka.py")) + g(os.path.join(OD.WSP, "odc3", "muzyka.py")) + g(os.path.join(OD.WSP, "muzyka.py")) + inspect.getsource(M.muzyka_instrumenty) + inspect.getsource(c) + (inspect.getsource(_naped) if c in (cios_za_cios, samo_poludnie) else "") + repr(czas) + (inspect.getsource(FALA[c.__name__]) if c.__name__ in FALA else "")).encode()).hexdigest()[:12]


D.__dict__.update({c.__name__: c for c in CZESCI}, CZESCI=CZESCI, SCENY=SCENY, FALA=FALA, POZIOM=POZIOM, odcisk=odcisk)  # liczy, składa i pamięta części wspólny kod z odcinka 3
if __name__ == "__main__":
    D.licz(sys.argv[2]) if sys.argv[1:2] == ["czesc"] else D.main("bilans" in sys.argv)
