# -*- coding: utf-8 -*-
"""Składa film anime: klatki scen (pelny → szkic → szybkie → plansza zastępcza) + grafika 2D z nakladki.py + dźwięk → mp4.
PYTHONUTF8=1 python -B swiat/film_anime/zloz.py film [--szkic] [--zakres 312-420] [--wynik plik.mp4] [--procesy 2] [--od-nowa]     → robocze/film_anime/film_anime.mp4 (szkic: film_anime_szkic.mp4, 540 × 960)
… zloz.py klatka <f> <wynik.png> [--pole] [--bez]                  jedna klatka; --pole: rysuje przyciski TikToka i bezpieczne pole, --bez: sam obraz bez grafiki
… zloz.py plansza <wynik.jpg> <0,24,60 | od-do[:co] | uderzenia> [szerokość kafla] [kolumn] [--pole] [--bez]
… zloz.py okladka [wynik.jpg]                                       okładka filmu na TikToka: scena „okladka” (gdy jej nie ma, klatka 64) z tytułem odcinka → robocze/film_anime/okladka.jpg
… CZESC=1 zloz.py film --zakres 0-<POLOWA + 24>                      część 1 osobno: z kartą „PART 2” i zatrzymaną ostatnią klatką (odcinek 4)
… CZESC=1|2|3 zloz.py film                                          od odcinka 6: jedna z części SC.CZESCI; zakres klatek (razem z zatrzymaną kartą „PART 2”, „PART 3”) i nazwa …_cz1.mp4 dobierają się same
… zloz.py blyski [plik.mp4]                                         czy film nie miga częściej niż 3 razy na sekundę (kod 1: miga)
Film powstaje w kawałkach po 48 klatek (robocze/film_anime/kawalki); kawałek, w którym nic się nie zmieniło, nie liczy się drugi raz. Dźwięk: robocze/film_anime/dzwiek/film_anime.wav (gdy go nie ma, film jest niemy)."""
import ctypes, hashlib, multiprocessing as mp, os, subprocess, sys, time
import cv2
import numpy as np
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU))
sys.path[:0] = [TU, os.path.join(KOR, "swiat", "film_promo")]
import odcinek as OD  # noqa: E402
import scenariusz as SC  # noqa: E402
DOM = OD.DOM
W, H = SC.ROZMIAR
FOLDERY = (*filter(None, os.environ.get("C11_KLATKI", "").split(";")), "pelny", "szkic", "szybkie")  # C11_KLATKI: foldery z próbnymi klatkami (<id>/NNNN.png, po średniku), mają pierwszeństwo
DRUGA = {b: a for a, b in getattr(SC, "WARSTWY", {}).items()}  # druga warstwa sceny: oczy goryla
DZWIEK = os.path.join(DOM, "dzwiek", OD.NAZWA + ".wav"); KAW = 48
NISKI = getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0)


# ------------------------------------------------------------------ klatki scen
def _jest(fol, id):  # numery gotowych klatek sceny
    try:
        return {int(n[:4]) for n in os.listdir(os.path.join(DOM, fol, id)) if len(n) == 8 and n.endswith(".png")}
    except OSError:
        return set()


_SPIS = {}


def spis(id):  # folder, z którego idzie cała scena (nie mieszamy szkicu z pełnym obrazem), i jego klatki
    if id not in _SPIS:
        n = SC.SCENY[id.removesuffix("g") if id in DRUGA.values() else id]["n"]; q = [(f, _jest(f, id)) for f in FOLDERY]
        w = next(((f, k) for f, k in q if len(k) >= 0.97 * n), None) or max(q, key=lambda t: (len(t[1]), -FOLDERY.index(t[0])))
        _SPIS[id] = (*w, {f: k for f, k in q})
    return _SPIS[id]


def zrodlo(id, g, jedna=False):  # plik klatki albo None; jedna: do podglądu, bierze najlepszą istniejącą
    fol, k, wsz = spis(id)
    if jedna:
        for f in FOLDERY:
            if g in wsz[f]:
                return os.path.join(DOM, f, id, "%04d.png" % g)
    for h in range(g, -1, -1):  # szkic wolno rysować co kilka klatek
        if h in k:
            return os.path.join(DOM, fol, id, "%04d.png" % h)
    return None


def wczytaj(p):
    a = cv2.imread(p, cv2.IMREAD_COLOR_RGB)
    return a if a is None or a.shape[:2] == (H, W) else cv2.resize(a, (W, H), interpolation=cv2.INTER_CUBIC if a.shape[1] < W else cv2.INTER_AREA)


def zastepcza(id, g):  # plansza zamiast obrazu, którego jeszcze nie ma
    B = dict(zloty=((104, 150, 214), (252, 214, 176)), groza=((14, 16, 44), (44, 80, 110)), noc=((16, 20, 58), (50, 74, 136)), zorza=((20, 30, 80), (70, 160, 160)), trening=((24, 26, 76), (92, 86, 160)), tunel=((24, 24, 40), (214, 196, 170)), burza=((30, 34, 62), (96, 108, 140)),
             mrok=((10, 8, 28), (34, 22, 66)), fiolet=((40, 18, 88), (150, 84, 206)), swit=((132, 150, 216), (250, 198, 190)), dzien=((70, 156, 246), (196, 232, 255)), pastel=((255, 220, 238), (220, 240, 255)),
             scena=((58, 16, 74), (236, 96, 168)), smutek=((44, 62, 112), (150, 176, 214)), szmaragd=((8, 52, 60), (70, 200, 150)),
             zachod=((92, 84, 150), (255, 170, 104)), zmierzch=((26, 30, 84), (176, 110, 150)), swieto=((34, 28, 96), (255, 176, 84)), wspomnienie=((70, 74, 84), (176, 180, 188)))
    s = SC.SCENY[id.removesuffix("g") if id in DRUGA.values() else id]; a, b = B.get(s["swiatlo"], ((60, 60, 80), (120, 120, 140)))
    y = np.linspace(0, 1, H, dtype=np.float32)[:, None, None]; im = np.repeat((np.float32(a) * (1 - y) + np.float32(b) * y).astype(np.uint8), W, 1)
    u = max(i for i, q in enumerate(s["ujecia"]) if q <= g); t = "%s %s  %d" % (id, chr(97 + u), g)
    cv2.putText(im, t, (120, 980), cv2.FONT_HERSHEY_DUPLEX, 2.2, (255, 255, 255), 4, cv2.LINE_AA)
    return np.ascontiguousarray(im)


def obraz(f, jedna=False):  # → obraz, maska, czy to plansza zastępcza
    import nakladki
    f = nakladki.ZATRZYMANE.get(f, f); id, g = SC.gdzie(f)
    if SC.SCENY[id]["swiatlo"] is None:
        return None, None, False
    w = []
    for i in (id, DRUGA.get(id)):
        if i:
            p = zrodlo(i, g, jedna); a = wczytaj(p) if p else None; m = wczytaj(p[:-4] + "_m.png") if p and os.path.exists(p[:-4] + "_m.png") else None
            w.append((zastepcza(i, g) if a is None else a, m, a is None))
    if len(w) == 2:
        o, m = nakladki.polacz(w[0][0], w[0][1], w[1][0], w[1][1], f)
        return o, m, w[0][2] or w[1][2]
    return w[0]


def gotowa(f, bez=False, jedna=False):  # klatka filmu z grafiką
    import nakladki
    o, m, pusta = obraz(f, jedna)
    if bez:
        return np.zeros((H, W, 3), np.uint8) if o is None else o, pusta
    return nakladki.naloz(o, m, f), pusta


def pole(a):  # bezpieczne pole i przyciski TikToka
    q = a.copy()
    cv2.rectangle(q, (60, 200), (940, 1420), (255, 255, 255), 3)
    for y in (880, 1010, 1140, 1270, 1400): cv2.circle(q, (1010, y), 46, (255, 255, 255), -1)
    cv2.rectangle(q, (30, 1500), (760, 1700), (255, 255, 255), -1); cv2.rectangle(q, (0, 1800), (W, H), (0, 0, 0), -1); cv2.rectangle(q, (300, 90), (780, 140), (255, 255, 255), -1)
    return cv2.addWeighted(q, 0.45, a, 0.55, 0)


# ------------------------------------------------------------------ okładka
def okladka(wynik):  # profil TikToka pokazuje środkowe 3:4 (y 240–1680): wszystko, co ważne, mieści się w nim i czyta się na miniaturze szerokiej na 200 px
    import nakladki_pismo as P
    from nakladki_os import klocki
    from nakladki_pismo import BIEL, TUSZ
    im = next((wczytaj(os.path.join(DOM, f, "okladka", n)) for f in FOLDERY if f != "szybkie" and os.path.isdir(os.path.join(DOM, f, "okladka")) for n in sorted(os.listdir(os.path.join(DOM, f, "okladka"))) if len(n) == 8 and n.endswith(".png")), None); zapas = im is None
    if os.path.exists(os.path.join(OD.TU, "okladka_tytul.py")):  # odcinek ma własny układ napisów na okładce
        import okladka_tytul; A = okladka_tytul.rysuj((obraz(64, True)[0] if zapas else im).copy()); cv2.imwrite(wynik, cv2.cvtColor(A, cv2.COLOR_RGB2BGR), [cv2.IMWRITE_JPEG_QUALITY, 95]); print(wynik, "(własny układ)"); return 0
    A = (obraz(64, True)[0] if zapas else im).copy(); y = np.arange(H, dtype=np.float32)[:, None, None]
    k = np.clip((y - 1140) / 330, 0, 1) ** 1.3 * 0.74 * (1 - 0.25 * np.clip((y - 1720) / 200, 0, 1)); A = np.clip(A * (1 - k) + np.float32(TUSZ) * k, 0, 255).astype(np.uint8)  # granatowy cień pod tytułem

    def linia(t, wys, x, y, styl="bialy", szer=None):  # (x, y): lewy koniec linii pisma
        o, l, dx, dy, sz = P.slowo(t, "anton", wys, styl, 3, 0.0, 0.045); s = 1 if szer is None else min(1, szer / sz)
        for d in (o, l): P.wklej(A, d, x + dx * s, y + dy * s, s, trzymaj=(0, 0))
        return sz * s
    OK = SC.OKLADKA; a = linia(OK["numer"], 60, 64, 1392, "czerw"); d = klocki("SCORE ANIME GOALS FOR ANIMALS", "zloty", 2, False); s = min(1.2, (1016 - 64 - a - 60) / d.shape[1]); P.wklej(A, d, 1016 - d.shape[1] * s / 2, 1366, s)
    for i, t in enumerate(OK["wiersze"]): linia(t, 122, 60, 1530 + 133 * i, szer=960)
    for i, z in enumerate(OK["jp"]):  # pędzlem w dół prawego brzegu; w wersji zapasowej twarz wypełnia kadr, więc w poprzek nad oczami
        m = P.znak_pedzlem(z, 118, 0.35, 21 + i, "syuku", 0.030); m = P.zapas(m, 16); d = P.zloz([(P.obwodka(m, 10, 3, 0.12), TUSZ), (m, BIEL)]); P.wklej(A, d, *((132 + 117 * i, 318) if zapas else (972, 316 + 116 * i)))
    cv2.imwrite(wynik, cv2.cvtColor(A, cv2.COLOR_RGB2BGR), [cv2.IMWRITE_JPEG_QUALITY, 95]); print(wynik, "(zapas z klatki 64)" if zapas else "(scena okladka)"); return 0


# ------------------------------------------------------------------ film
def _start():
    cv2.setNumThreads(1)
    if os.name == "nt":
        ctypes.windll.kernel32.SetPriorityClass(ctypes.windll.kernel32.GetCurrentProcess(), 0x4000)  # poniżej normalnego


def _podpis(od, do, szkic):  # z czego powstaje kawałek: te same pliki → ten sam podpis
    import nakladki
    h = hashlib.sha1(repr((od, do, szkic, 3, *filter(None, [os.environ.get("CZESC")]))).encode())  # CZESC=1: film w częściach, z kartą końcową
    pliki = {n: k for k in reversed(OD.FOLDERY) for n in os.listdir(k)}  # plik z folderu odcinka zastępuje wspólny o tej samej nazwie
    for n in sorted(pliki):
        if n.startswith("nakladki") and n.endswith(".py") or n == "scenariusz.py":
            h.update(open(os.path.join(pliki[n], n), "rb").read())
    g = os.path.join(DOM, "dzwiek", "glosy.json")
    if os.path.exists(g):
        h.update(open(g, "rb").read())
    for f in range(od, do):
        id, k = SC.gdzie(nakladki.ZATRZYMANE.get(f, f))
        for i in (id, DRUGA.get(id)):
            p = zrodlo(i, k) if i and SC.SCENY[id]["swiatlo"] else None
            for q in (p, p and p[:-4] + "_m.png"):
                if q and os.path.exists(q):
                    s = os.stat(q); h.update(("%s%d%d" % (q, s.st_mtime_ns, s.st_size)).encode())
    return h.hexdigest()[:16]


def koder(wy, szkic, kl=SC.KL):
    w, h = (W // 2, H // 2) if szkic else (W, H)
    return ["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (w, h), "-r", str(kl), "-i", "-", "-vf", "scale=out_color_matrix=bt709:out_range=tv,format=yuv420p", "-c:v", "libx264", "-threads", "2",
            "-preset", "veryfast" if szkic else "medium", "-crf", "21" if szkic else "14", "-g", str(KAW), "-bf", "2", "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-color_range", "tv", "-video_track_timescale", "15360", wy]


def _kawalek(z):  # jeden kawałek filmu → plik i miary jasności do kontroli błysków
    import blyski
    od, do, szkic, wy, mnoz = z; mi = []; puste = 0; t0 = time.time()
    p = subprocess.Popen(koder(wy + ".tmp.mp4", szkic), stdin=subprocess.PIPE, creationflags=NISKI)
    for f in range(od, do):
        a, q = gotowa(f); puste += q
        if mnoz is not None and mnoz[f - od].min() < 0.995:  # za dużo błysków w tej sekundzie: jaśniejsze chwile lekko przygasają
            m = cv2.resize(mnoz[f - od].astype(np.float32), (W, H), interpolation=cv2.INTER_CUBIC) ** (1 / 2.2); a = np.clip(a * m[..., None] + 0.5, 0, 255).astype(np.uint8)
        mi.append(cv2.resize(a, (blyski.N, blyski.N), interpolation=cv2.INTER_AREA).astype(np.float32) / 255)
        p.stdin.write((cv2.resize(a, (W // 2, H // 2), interpolation=cv2.INTER_AREA) if szkic else a).tobytes())
    p.stdin.close()
    if p.wait():
        raise RuntimeError("ffmpeg: kod %d" % p.returncode)
    os.replace(wy + ".tmp.mp4", wy); L, R = blyski.miary(mi); np.savez(wy[:-4] + ".npz", L=L, R=R, puste=puste)
    return od, wy, puste, time.time() - t0


def film(a):
    import blyski
    szkic = "--szkic" in a; opc = lambda n, d: a[a.index(n) + 1] if n in a else d
    cz = int(os.environ.get("CZESC") or 0); C = getattr(SC, "CZESCI", None) if cz else None; zak = (0, SC.N)  # od odcinka 6 granice części stoją w SC.CZESCI: [0, część 2, część 3, N]
    if C: import nakladki; zak = (C[cz - 1], C[cz] + sum(f >= C[cz] for f in nakladki.ZATRZYMANE))
    od, do = map(int, opc("--zakres", "%d-%d" % zak).split("-")); proc = int(opc("--procesy", 2)); caly = (od, do) == (0, SC.N)
    wynik = opc("--wynik", os.path.join(DOM, OD.NAZWA + "%s%s.mp4" % ("_szkic" if szkic else "", "" if caly else "_cz%d" % cz if C and (od, do) == zak else "_%d-%d" % (od, do))))
    kat = os.path.join(DOM, "kawalki"); os.makedirs(kat, exist_ok=True); t0 = time.time()
    czesci = []
    for x in range(od // KAW * KAW, do, KAW):
        q, r = max(od, x), min(do, x + KAW); czesci.append((q, r, os.path.join(kat, "%s_%04d_%04d_%s.mp4" % ("s" if szkic else "p", q, r, _podpis(q, r, szkic)))))
    zad = [(q, r, szkic, p, None) for q, r, p in czesci if "--od-nowa" in a or not (os.path.exists(p) and os.path.exists(p[:-4] + ".npz"))]
    print("kawałków %d, do policzenia %d" % (len(czesci), len(zad)), flush=True)
    slabe = [] if szkic else [(i, *spis(i)[:2]) for s, q in SC.SCENY.items() if q["swiatlo"] and q["od"] < do and q["do"] > od for i in (s, DRUGA.get(s)) if i and spis(i)[0] != "pelny"]
    if slabe: print("UWAGA, sceny nie w pełnej jakości: " + ", ".join("%s (%s, klatek %d)" % (i, f, len(k)) for i, f, k in slabe), flush=True)

    def licz(zad):
        if not zad:
            return
        with mp.Pool(min(proc, len(zad)), _start, maxtasksperchild=6) as pula:  # po sześciu kawałkach proces zaczyna od nowa: duszki napisów w pamięci podręcznej urosłyby inaczej do 2 GB na proces
            for i, (q, p, puste, t) in enumerate(pula.imap_unordered(_kawalek, zad)):
                print("  %d/%d klatki od %d, %.0f s%s" % (i + 1, len(zad), q, t, ", bez obrazu %d" % puste if puste else ""), flush=True)
    licz(zad)
    D = [np.load(p[:-4] + ".npz") for _, _, p in czesci]; L, R = (np.concatenate([d[n] for d in D]) for n in "LR")
    mnoz, baza = np.ones_like(L), [p for _, _, p in czesci]
    for proba in range(4):  # po przygaszeniu mierzy jeszcze raz: gładkie przejścia między polami dodają odrobinę światła, więc jedno podejście czasem zostawia pół błysku za dużo
        nowe = blyski.lagodz(L); zle = [i for i, (q, r, _) in enumerate(czesci) if nowe[q - od:r - od].min() < 0.995]
        if not zle:
            break
        mnoz = mnoz * nowe; print("przygaszone przez błyski:", ", ".join("%d–%d (do %.2f)" % (czesci[i][0], czesci[i][1], mnoz[czesci[i][0] - od:czesci[i][1] - od].min()) for i in zle), flush=True)
        n = []
        for i in zle:
            q, r, _ = czesci[i]; m = mnoz[q - od:r - od]; p2 = baza[i][:-4] + "_b" + hashlib.sha1(np.round(m, 3).tobytes()).hexdigest()[:8] + ".mp4"; czesci[i] = (q, r, p2)
            if not os.path.exists(p2):
                n.append((q, r, szkic, p2, m))
        licz(n); D = [np.load(p[:-4] + ".npz") for _, _, p in czesci]; L, R = (np.concatenate([d[n_] for d in D]) for n_ in "LR")
    lista = os.path.join(kat, "lista.txt"); open(lista, "w", encoding="utf-8").write("".join("file '%s'\n" % p.replace("\\", "/") for _, _, p in czesci))
    dz = os.path.exists(DZWIEK); p1 = C[cz] if C else getattr(SC, "POLOWA", 0); czesc1 = cz > 0 and od < p1 < do  # część z zatrzymaną ostatnią klatką: dźwięk kończy się razem z nią, a nie wchodzi już w następną
    kon, cisza = ((do - od) / SC.KL, (do - p1) / SC.KL) if C else ((p1 - od) / SC.KL, 0.3)  # od odcinka 6 dźwięk wybrzmiewa pod kartą (grzmot na końcu części 1); wcześniej milkł przed nią
    k = ["ffmpeg", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", lista] + (["-ss", str(od / SC.KL), "-i", DZWIEK] if dz else []) + ["-map", "0:v", *(["-map", "1:a", *(["-af", "atrim=0:%.4f,afade=t=out:st=%.4f:d=%.4g,apad" % (kon, kon - cisza, cisza)] if czesc1 else []), "-c:a", "aac", "-b:a", "256k", "-ar", "48000"] if dz else []), "-c:v", "copy", "-movflags", "+faststart", "-t", str((do - od) / SC.KL), wynik]
    kod = subprocess.run(k, stdin=subprocess.DEVNULL, creationflags=NISKI).returncode
    uz = {p for _, _, p in czesci} | {p[:-4] + ".npz" for _, _, p in czesci}
    if caly:  # stare kawałki tej samej wielkości nie są już potrzebne
        for n in os.listdir(kat):
            if n.startswith("s_" if szkic else "p_") and os.path.join(kat, n) not in uz and time.time() - os.path.getmtime(os.path.join(kat, n)) > 3600:
                os.remove(os.path.join(kat, n))
    print("%s  kod %d, klatek %d, bez obrazu %d, %s, %.0f s" % (wynik, kod, do - od, sum(int(d["puste"]) for d in D), "z dźwiękiem" if dz else "NIEMY", time.time() - t0))
    return kod or (blyski_raport(L, R, od) if caly else 0)


def blyski_raport(L, R, od=0):
    import blyski
    zle = 0; gdz = lambda f: "%s %d (klatka %d)" % (*SC.gdzie(f + od), f + od)
    for nazwa, X, prog, ciemne in (("jasność", L, 0.1, 0.8), ("czerwień", R, 20, 1e9)):
        naj = []
        for y, x, n in [(0, 0, 8)] + [(y, x, 4) for y in range(5) for x in range(5)]:
            w = blyski.zmiany(X[:, y:y + n, x:x + n].mean((1, 2)), prog, ciemne); q, f = blyski.najgorsza(w); naj.append((q / 2, f, n == 8))
        c = naj[0]; d = max(naj[1:]); zle += c[0] > 3 or d[0] > 3
        print("błyski, %s: cały kadr najwyżej %.1f na sekundę%s; ćwiartka %.1f%s (dozwolone 3)" % (nazwa, c[0], ", " + gdz(c[1]) if c[0] else "", d[0], ", " + gdz(d[1]) if d[0] else ""))
    return int(zle > 0)


def main():
    a = sys.argv[1:]; roz = a[0] if a else ""
    if roz == "film":
        return film(a[1:])
    if roz == "blyski":
        import blyski
        return blyski_raport(*blyski.miary(blyski.klatki(None, a[1] if len(a) > 1 else os.path.join(DOM, OD.NAZWA + ".mp4"))))
    if roz == "okladka":
        return okladka(a[1] if len(a) > 1 else os.path.join(DOM, "okladka.jpg"))
    pol, bez = "--pole" in a, "--bez" in a; a = [x for x in a if not x.startswith("--")]
    kl = lambda f: (pole if pol else lambda q: q)(gotowa(f, bez, True)[0])
    if roz == "klatka":
        cv2.imwrite(a[2], cv2.cvtColor(kl(int(a[1])), cv2.COLOR_RGB2BGR)); print(a[2]); return 0
    if roz == "plansza":
        if a[2] == "uderzenia": fs = [f for f, _, _ in SC.ZDARZENIA]
        elif "-" in a[2]: q, _, co = a[2].partition(":"); x, y = map(int, q.split("-")); fs = list(range(x, y, int(co or 6)))
        else: fs = [int(x) for x in a[2].split(",")]
        sz = int(a[3]) if len(a) > 3 else 270; kol = int(a[4]) if len(a) > 4 else max(1, 2160 // sz); hh = sz * 16 // 9
        A = np.zeros((hh * ((len(fs) + kol - 1) // kol), sz * min(kol, len(fs)), 3), np.uint8)
        for i, f in enumerate(fs):
            q = cv2.resize(kl(f), (sz, hh), interpolation=cv2.INTER_AREA); t = str(f)
            cv2.putText(q, t, (5, 16), cv2.FONT_HERSHEY_SIMPLEX, 0.48, (0, 0, 0), 4, cv2.LINE_AA); cv2.putText(q, t, (5, 16), cv2.FONT_HERSHEY_SIMPLEX, 0.48, (255, 255, 255), 1, cv2.LINE_AA)
            A[i // kol * hh:i // kol * hh + hh, i % kol * sz:i % kol * sz + sz] = q
        cv2.imwrite(a[1], cv2.cvtColor(A, cv2.COLOR_RGB2BGR), [cv2.IMWRITE_JPEG_QUALITY, 92]); print(a[1], A.shape, len(fs)); return 0
    print(__doc__); return 2


if __name__ == "__main__":
    mp.freeze_support(); sys.exit(main())
