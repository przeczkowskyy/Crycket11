# -*- coding: utf-8 -*-
"""Miejsca na kadrze, do których grafika 2D przyczepia błyski, dźwięki i strzałki: piłka, oczy, korona, motylek. Liczy je z zapisanych scen (robocze/film_anime2/sceny/<id>.pkl), więc po zmianie sceny grafika sama trafia tam, gdzie trzeba.
ODC=2 PYTHONUTF8=1 python -B swiat/film_anime/odc2/kotwice.py  → odc2/nakladki_kotwice.py (nie poprawiać ręcznie). Uruchomić po każdej zmianie scen; scen, których jeszcze nie ma, nie rusza."""
import math, os, pickle, re, sys
os.environ.setdefault("ODC", "2")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.dirname(TU))
import numpy as np  # noqa: E402
import odcinek as OD  # noqa: E402
import scenariusz as SC  # noqa: E402
WYNIK = os.path.join(TU, "nakladki_kotwice.py")
CO = {  # nazwa: (scena, część jako „folder/nazwa”, od, do) w klatkach filmu
    "kapsula_g": ("gniazdo", "kapsula_taty/Szyba", 96, 180), "glowa_damy_g": ("gniazdo", "pajeczyca/Glowa", 120, 180), "tata_g": ("gniazdo", "tata/Glowa", 156, 180),
    "pilka_g": ("goryl2", "pilka/Pilka", 216, 264), "glowa_goryla": ("goryl2", "goryl/Glowa", 216, 264), "kokon_goryla": ("goryl2", "kokon_goryla/Kokon", 247, 264),
    "notes": ("golab2", "[Nn]otat|[Nn]otes|[Zz]eszyt", 264, 300), "glowa_golebia": ("golab2", "golab/Glowa", 264, 300), "kokon_golebia": ("golab2", "kokon_golebia/Kokon", 284, 300),
    "glowa_damy_w": ("wloczka", "pajeczyca/Glowa", 336, 408), "zrenica1_w": ("wloczka", "pajeczyca/Zrenica1", 354, 360), "zrenica2_w": ("wloczka", "pajeczyca/Zrenica2", 354, 360),
    "kokon_kotka_s": ("sam", "kokon_kotek.*/Kokon", 432, 504), "glowa_malego_s": ("sam", "pisklak/Glowa", 432, 504),
    "glowa_malego_p": ("pof", "pisklak/Glowa", 504, 552), "pilka_p": ("pof", "pilka/Pilka", 504, 588), "motylek_p": ("pof", "motylek/Cialo", 552, 588), "glowa_damy_p": ("pof", "pajeczyca/Glowa", 504, 588), "notes_p": ("pof", "[Nn]otat|[Nn]otes|[Zz]eszyt", 552, 588),
    "motylek_l": ("lancuch", "motylek/Cialo", 588, 612), "kaczka": ("lancuch", "^postacie/kaczka_laka/Glowa", 636, 654), "glowa_szarego": ("lancuch", "^postacie/kibic/Kotek", 612, 636), "kapibara": ("lancuch", "^postacie/kapibara/(Tulow|Glowa)", 702, 720), "glowa_malego_l": ("lancuch", "pisklak/Glowa", 720, 744),
    "oko_o_l": ("oczy8", "olbrzym/ZrenicaP", 774, 792), "oko_o_p": ("oczy8", "olbrzym/ZrenicaL", 774, 792), "glowa_malego_o": ("oczy8", "pisklak/Glowa", 768, 792), "glowa_damy_o": ("oczy8", "pajeczyca/Glowa", 744, 768),
    **{"zrenica%d" % i: ("oczy8", "pajeczyca/Zrenica%d" % i, 752, 768) for i in range(1, 9)},
    "pilka_b": ("burza2", "pilka/Pilka", 792, 888), "oczy_kotka": ("gol2", "kotek/Oczy", 930, 948), "kotek_g": ("gol2", "kotek/Kotek", 930, 948), "kula_damy": ("gol2", "kula_damy/Klebek", 912, 948),
    "kapsula_t": ("tata2", "kapsula/Szyba", 948, 984), "korona": ("tata2", "tata/Korona", 972, 1008), "glowa_malego_t": ("tata2", "pisklak/Glowa", 984, 1044), "glowa_goryla_t": ("tata2", "goryl/Glowa", 1008, 1044), "glowa_taty": ("tata2", "tata/Glowa", 948, 1044),
    "glowa_damy_k": ("kawaii2", "pajeczyca/Glowa", 1092, 1140), "glowa_malego_u": ("turniej", "pisklak/Glowa", 1140, 1200), "koperta": ("turniej", "koperta/", 1140, 1152)}


def stan(d, q, f):
    st = None
    for e in d["ruch"][q]:
        if e[0] > f: break
        st = e
    return None if st is None or st[1] is None else st


def rzut(d, f, ids):  # → środek i promień prostopadłościanów na kadrze 1080 × 1920
    k = d["kamera"][f]; c, R, p = np.array(k[:3]), np.array(k[3:12]).reshape(3, 3), []
    for q in ids:
        st = stan(d, q, f)
        if st is None: continue
        rz, cf = np.array(st[2], float), np.array(st[3], float); p += [cf[:3] + cf[3:12].reshape(3, 3) @ (rz * z) for z in ((0, 0, 0), *[(a, b, g) for a in (-.5, .5) for b in (-.5, .5) for g in (-.5, .5)])]
    if not p: return None
    v = (np.array(p) - c) @ R; g = -v[:, 2]; v, g = v[g > 0.05], g[g > 0.05]
    if len(g) < 5: return None
    s = 960 / math.tan(math.radians(k[12]) / 2); x, y = 540 + v[:, 0] / g * s, 960 - v[:, 1] / g * s; return [round(float(x.min() + x.max()) / 2), round(float(y.min() + y.max()) / 2), round(float(max(np.ptp(x), np.ptp(y))) / 2)]


def oczy_w_mroku(d, od):  # kolejne małe oczy z ciemności: piksele „Oko”, które pojawiają się w tej samej klatce → (klatka, x, y, r)
    g = {}
    for q, (n, fol) in d["czesci"].items():
        if n == "Oko" and fol == "postacie": g.setdefault(next(e[0] for e in d["ruch"][q] if e[1] is not None), []).append(q)
    return [(f + od, *rzut(d, min(f + 1, d["n"] - 1), w)) for f, w in sorted(g.items()) if f + od >= 104]


def kurczenie(d, od):  # klatka, w której źrenica staje się mała
    w = []
    for i in range(1, 9):
        q = next(q for q, v in d["czesci"].items() if v == ("Zrenica%d" % i, "postacie/pajeczyca")); s = [(f, float(st[2][0])) for f in range(d["n"]) if (st := stan(d, q, f)) is not None]; duza = s[0][1]; w.append((next((f + od for f, r in s if r < 0.7 * duza), 9999), i))
    return sorted(w)


if __name__ == "__main__":
    stare = {}
    if os.path.exists(WYNIK): exec(open(WYNIK, encoding="utf-8").read().split("def gdzie")[0], stare)
    K = dict(stare.get("K", {})); SPEC = dict(stare.get("SPEC", {})); sceny = {}
    for nazwa, (sc, wz, a, b) in CO.items():
        p = os.path.join(OD.DOM, "sceny", sc + ".pkl")
        if not os.path.exists(p): continue
        if sc not in sceny: sceny.clear(); sceny[sc] = pickle.load(open(p, "rb"))
        d = sceny[sc]; od = SC.SCENY[sc]["od"]; ids = [q for q, v in d["czesci"].items() if re.search(wz, v[1] + "/" + v[0])]
        if sc == "gniazdo" and nazwa == "kapsula_g": SPEC["oczy_mrok"] = oczy_w_mroku(d, od)
        if nazwa == "zrenica1": SPEC["zrenice"] = kurczenie(d, od)
        if not ids: print("BRAK CZĘŚCI", nazwa, sc, wz); continue
        K[nazwa] = [a, [rzut(d, f - od, ids) for f in range(a, min(b, od + d["n"]))]]; w = [q for q in K[nazwa][1] if q]; print(nazwa, len(ids), "klatek", len(w), "pierwsza", w[:1], "ostatnia", w[-1:])
    with open(WYNIK, "w", encoding="utf-8", newline="\n") as o:
        o.write('# -*- coding: utf-8 -*-\n"""Miejsca na kadrze policzone ze scen przez kotwice.py (nie poprawiać ręcznie, tylko uruchomić go jeszcze raz). K: nazwa → [pierwsza klatka filmu, [[x, y, promień] albo None, …]]"""\nK = {\n')
        for n, v in K.items(): o.write("    %r: %s,\n" % (n, repr(v).replace(" ", "")))
        o.write("}\nSPEC = %r\n\n\ndef gdzie(nazwa, f, domyslnie=(540, 960, 100)):  # najbliższa znana klatka; „domyslnie”, gdy scena jeszcze nie jest policzona\n    if nazwa not in K: return domyslnie\n    od, w = K[nazwa]; i = min(max(f - od, 0), len(w) - 1); return tuple(next((w[j] for d in range(len(w)) for j in (i - d, i + d) if 0 <= j < len(w) and w[j]), domyslnie))\n" % SPEC)
    print(WYNIK)
