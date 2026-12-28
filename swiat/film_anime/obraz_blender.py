# -*- coding: utf-8 -*-
"""Rysownik filmu anime: własny program na karcie graficznej (moduł gpu Blendera w tle), bez sceny Blendera i bez EEVEE. Uruchamia go tylko rysuj.py:
blender -b --factory-startup -P obraz_blender.py -- <zlecenie.json>     zlecenie: {"szer", "wys", "sceny": [{"pkl", "id", "klatki", "wy", "od", "swiatlo", "ujecia", "proba"}]}
Jedna klatka: dane części → cień słońca (3 zasięgi) → tło (światło, mgła, niebo, pędzel) → gładkie oczy → postacie (stopnie, lampy, obwódka) → kreska → szkło → poświata i barwa → PNG i maska.
Wszystko jest liczone w podwójnej wielkości i zmniejszane. Wygląd (zestawy świateł, GLSL) jest w obrobka.py."""
import bisect, json, math, os, pickle, queue, struct, sys, threading, time, zlib
import numpy as np
import bpy, gpu
from gpu.types import Buffer, GPUBatch, GPUFrameBuffer, GPUShaderCreateInfo, GPUStageInterfaceInfo, GPUTexture, GPUUniformBuf, GPUVertBuf, GPUVertFormat
TU = os.path.dirname(os.path.abspath(__file__)); KOR = os.path.dirname(os.path.dirname(TU)); sys.path[:0] = [TU, os.path.join(KOR, "swiat", "film_promo")]
import obrobka as O  # noqa: E402
gpu.init()  # karta w trybie bez okna
KLASY = {"tlo": 0, "postacie": 1, "pilka": 2, "fx": 3}
MAPA = 4096  # bok mapy cienia


# ------------------------------------------------------------------ PNG bez bibliotek, w osobnych wątkach
def png(p, x):  # x: wys × szer × 3, uint8
    h, w = x.shape[:2]
    f = np.empty((h, 1 + w * 3), np.uint8); f[:, 0] = 1
    r = x.reshape(h, -1); f[:, 1:4] = r[:, :3]; f[:, 4:] = r[:, 3:] - r[:, :-3]
    k = lambda t, b: struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b))
    with open(p + ".nowy", "wb") as o:
        o.write(b"\x89PNG\r\n\x1a\n" + k(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + k(b"IDAT", zlib.compress(f.tobytes(), 2)) + k(b"IEND", b""))
    os.replace(p + ".nowy", p)


KOL = queue.Queue(6)
BLEDY = []


def pisarz():
    while True:
        z = KOL.get()
        if z is None:
            return
        try:
            png(*z)
        except Exception as e:  # noqa: BLE001
            BLEDY.append("%s: %s" % (z[0], e))
        KOL.task_done()


# ------------------------------------------------------------------ siatki
def gladkie(w, t, prog=.62):  # normalne naroży: średnia ścian wokół punktu, które leżą prawie w tej samej płaszczyźnie
    a, b, c = w[t[:, 0]], w[t[:, 1]], w[t[:, 2]]
    n = np.cross(b - a, c - a); pole = np.linalg.norm(n, axis=1, keepdims=True); nj = n / np.maximum(pole, 1e-12)
    q = np.unique(np.round(w * 512).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1)[t].reshape(-1)  # numer miejsca każdego naroża
    ile = len(q); sc = np.repeat(np.arange(len(t)), 3)
    kol = np.argsort(q, kind="stable"); od = np.searchsorted(q[kol], q, "left"); do = np.searchsorted(q[kol], q, "right")
    wal = np.minimum(do - od, 40); wy = np.zeros((ile, 3))
    for k in range(int(wal.max()) if ile else 0):
        m = np.nonzero(wal > k)[0]; s = sc[kol[od[m] + k]]
        z = (nj[s] * nj[sc[m]]).sum(1) > prog
        wy[m[z]] += n[s[z]]
    d = np.linalg.norm(wy, axis=1, keepdims=True)
    return np.where(d > 1e-12, wy / np.maximum(d, 1e-12), nj[sc]).astype(np.float32)


def bryla(n):  # bryły Roblox o boku 1: blok, walec (oś X), kula
    if n == "walec":
        i = np.arange(28); a = i / 28 * math.tau; b = a + math.tau / 28; w, no = [], []
        for x, y in zip(a, b):
            p = [(-.5, math.cos(x) / 2, math.sin(x) / 2), (.5, math.cos(x) / 2, math.sin(x) / 2), (.5, math.cos(y) / 2, math.sin(y) / 2), (-.5, math.cos(y) / 2, math.sin(y) / 2)]
            g = [(0, 2 * q[1], 2 * q[2]) for q in p]
            for j in (0, 1, 2, 0, 2, 3):
                w.append(p[j]); no.append(g[j])
            for sx, r in ((-.5, (p[0], p[3])), (.5, (p[2], p[1]))):
                w += [(sx, 0, 0), *r]; no += [(2 * sx, 0, 0)] * 3
        return popraw(np.array(w, np.float32), np.array(no, np.float32))
    if n == "kula":
        w = []
        for j in range(16):
            for i in range(28):
                f = lambda a, b: (math.cos(b) * math.cos(a) / 2, math.sin(b) / 2, math.cos(b) * math.sin(a) / 2)
                a0, a1, b0, b1 = i / 28 * math.tau, (i + 1) / 28 * math.tau, math.pi * (j / 16 - .5), math.pi * ((j + 1) / 16 - .5)
                q = [f(a0, b0), f(a0, b1), f(a1, b1), f(a1, b0)]
                w += [q[k] for k in (0, 1, 2, 0, 2, 3)]
        w = np.array(w, np.float32)
        return popraw(w, w * 2)
    w, no = [], []
    for o in range(3):
        for z in (-.5, .5):
            u, v = np.eye(3)[(o + 1) % 3] / 2, np.eye(3)[(o + 2) % 3] / 2; s = np.eye(3)[o] * z
            q = [s - u - v, s + u - v, s + u + v, s - u + v]
            w += [q[k] for k in ((0, 1, 2, 0, 2, 3) if z > 0 else (0, 2, 1, 0, 3, 2))]; no += [np.eye(3)[o] * 2 * z] * 6
    return np.array(w, np.float32), np.array(no, np.float32)


def popraw(w, no):  # ustawia kolejność wierzchołków zgodnie z normalną
    t = w.reshape(-1, 3, 3); g = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]); z = (g * no.reshape(-1, 3, 3).mean(1)).sum(1) < 0
    t[z] = t[z][:, ::-1]; n = no.reshape(-1, 3, 3); n[z] = n[z][:, ::-1]
    return t.reshape(-1, 3), n.reshape(-1, 3)


# ------------------------------------------------------------------ obrazki na siatkach
SPIS = {}


def spis():
    if not SPIS:
        SPIS[""] = None
        d = json.load(open(os.path.join(KOR, "assets", "manifest.json"), encoding="utf-8"))
        for x in d.get("assets", d).values():
            if isinstance(x, dict) and x.get("roblox_image") and x.get("processed"):
                SPIS[str(x["roblox_image"])] = os.path.join(KOR, x["processed"])
    return SPIS


def obrazek(n, d):
    if n in d["obrazy"]:
        return d["obrazy"][n]
    try:
        p = spis().get(n)
    except (OSError, ValueError):
        p = None
    p = p or os.path.join(KOR, "assets", "processed", "Crycket11", n + ".png")
    if not os.path.exists(p):
        print("BRAK OBRAZKA", n, flush=True)
        return None
    im = bpy.data.images.load(p); w, h = im.size
    x = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(x); bpy.data.images.remove(im)
    return (x.reshape(h, w, 4)[::-1] * 255 + .5).astype(np.uint8)


# ------------------------------------------------------------------ scena: siatki na kartę, ruch do jednej tabeli
def ktory(nazwa, grupa, proba):  # → (klasa, aktor)
    g = grupa.split("/")
    if proba:
        if g[0] == "koty" or g[:2] in (["tlo", "Kotek"], ["tlo", "Zwierzaki"]):
            return 1, "/".join(g[:3])
        if g[0] == "swiat":
            return (2 if any(z in nazwa for z in ("Pilka", "Klebek", "Kula")) else 1), "/".join(g[:3])
    return KLASY.get(g[0], 0), "/".join(g[:2])


TWARZ = ("Oko", "Mina", "Brew", "Zren", "Blik", "Powiek", "Buzia")  # bez cienia; do tego „Oczy”, „OczyL”, „OczyP”
SKRZYDLA, NICI = ("Motyl", "Skrzydlo"), ("Nic", "Siec")  # odcinek 2: świecą własną barwą; białe nici, które nigdy nie są cieńsze niż ok. 2 px
DIODY = ("Dioda", "BlaskZ", "SnopZ")  # odcinek 3: klocki wyświetlacza i lampki, świecą dokładnie podaną barwą, także przygaszoną; światła na „Z” nie robią się fioletowe, gdy są blade
OLBRZYM = "-" if os.environ.get("ODC") in ("3", "4", "5", "6") else "olbrzym"  # motyl-olbrzym z odcinka 2 świeci jak skrzydła; olbrzymy z kolejki w odcinku 3 to zwykłe postacie
CIEMNE = ("wyswietlacz", "czapa")  # odcinek 3: lampy prawie ich nie barwią
BUDOWLE = ("budka", "brama", "wyswietlacz", "tabliczka", "waga", "dzwignia", "latarnie", "lada", "bramka")  # aktorzy z płaskimi ścianami: cień bez zaokrąglania
SWIATLA = ("Snop", "Smuga", "Promien", "Odblask", "Blask")  # przezroczyste części, które są samym światłem: dodają jasność; trzy pierwsze gasną wzdłuż
BEZ_NIEBA = ("Niebo", "Tarcza", "Noc", "Papier", "gwiazdy", "chmura", "Chmury", "slonce", "mglawica", "zorza")  # klockowe niebo z gry: niebo maluje program
FMT = GPUVertFormat()
for _a in (("pos", "F32", 3, "FLOAT"), ("nor", "F32", 3, "FLOAT"), ("kol", "F32", 4, "FLOAT"), ("uv", "F32", 2, "FLOAT"), ("nr", "F32", 1, "FLOAT"), ("sre", "F32", 3, "FLOAT"), ("oko", "F32", 3, "FLOAT")):
    FMT.attr_add(id=_a[0], comp_type=_a[1], len=_a[2], fetch_mode=_a[3])


def sumy(x):  # tablica sum obrazka powtórzonego 2 × 2: średnia z dowolnego pudełka w czterech odczytach
    h, w = x.shape[:2]; a = x[:, :, 3:] > 100; q = np.zeros((2 * h + 1, 2 * w + 1, 4)); q[1:, 1:] = np.tile(np.concatenate([x[:, :, :3] / 255. * a, a], 2), (2, 2, 1)).cumsum(0).cumsum(1)
    return q


GALAKTYKA = (((1, .16, .66), (.66, .04, .60), (1, .58, .90)), ((.36, .11, .90), (.20, .03, .60), (.68, .46, 1)), ((.16, .46, 1), (.10, .20, .86), (.48, .78, 1)))  # róż, fiolet, błękit: zwykły, ciemny, jasny klocek


def zar(c, galaktyka=False):  # energia (kłębki, nitki, iskry) świeci: barwy pełne i nasycone. c: n × 3
    c = np.asarray(c, float).reshape(-1, 3); mx, mn = c.max(1), c.min(1); s = (mx - mn) / np.maximum(mx, 1e-6); h = (c - mn[:, None]) / np.maximum(mx - mn, 1e-6)[:, None]
    v, s2 = np.minimum(1, mx * 1.2), np.minimum(.93, s * 1.42); r = v[:, None] * (1 - s2[:, None] * (1 - h))
    if galaktyka:
        P = np.array(GALAKTYKA); od = np.where(c[:, 0] >= c[:, 2], 0, np.where(c[:, 0] > c[:, 1], 1, 2)); r = P[od, np.where(s < .42, 2, np.where(mx < .7, 1, 0))]
    return np.where(s[:, None] > .06, r, c)


def bez_iskier(k):  # pojedyncze blade odcinki nitek wyglądają z bliska jak okienka: biorą barwę poprzedniego odcinka
    r = k.copy(); t = r.reshape(-1, 3, 4); c = t[:, 0, :3]; z = (c.max(1) > .95) & ((c.max(1) - c.min(1)) / np.maximum(c.max(1), .01) < .42)
    if z.any() and not z.all():
        od = np.maximum.accumulate(np.where(z, -1, np.arange(len(z)))); od[od < 0] = np.nonzero(~z)[0][0]; t[z, :, :3] = t[od[z], :, :3]
    return r


def plamy(w, k):  # dalekie góry: przypadkowe barwy klocków zlewają się w większe plamy, jak malowane
    bok = max(np.ptp(w[:, 1]), 1e-3) / 11; t = w.reshape(-1, 3, 3).mean(1); b = k.reshape(-1, 3, 4)[:, 0, :3].astype(float); wy = np.zeros_like(b)
    for prz in ((0, 0, 0), (.5, .3, .5), (.25, .7, .75), (.75, .5, .25)):  # cztery przesunięte siatki, żeby granice plam nie były równe
        q = np.unique(np.floor(t / bok * (1, 1.6, 1) + prz).astype(int), axis=0, return_inverse=True)[1].reshape(-1); il = np.bincount(q)
        wy += np.stack([np.bincount(q, b[:, j]) / il for j in range(3)], 1)[q] / 4
    r = k.copy(); r[:, :3] = np.repeat(.25 * b + .75 * wy, 3, 0); return r


def srednie(uv, q):  # średnia barwa obrazka w pudełku uv każdego trójkąta (malowana plama zamiast cegiełek i pikseli)
    if q is None:
        return np.ones((len(uv), 3), np.float32)
    h, w = q.shape[0] // 2, q.shape[1] // 2; t = uv.reshape(-1, 3, 2).astype(float); a, b = t.min(1), t.max(1); o = np.floor(a); a, b = a - o, b - o; d = b - a; a = np.where(d >= 1, 0, a); b = np.where(d >= 1, 1, b)
    x0, y0 = np.floor(a[:, 0] * w).astype(int), np.floor(a[:, 1] * h).astype(int); x1, y1 = np.maximum(np.ceil(b[:, 0] * w).astype(int), x0 + 1).clip(1, 2 * w), np.maximum(np.ceil(b[:, 1] * h).astype(int), y0 + 1).clip(1, 2 * h)
    s = q[y1, x1] - q[y0, x1] - q[y1, x0] + q[y0, x0]
    return np.repeat(np.where(s[:, 3:] > .5, s[:, :3] / np.maximum(s[:, 3:], 1), 1), 3, 0).astype(np.float32)


def uklad_oka(naz, w, k):  # → (u, v w układzie oka −1…1, typ) dla każdego naroża, bok kratki naklejki. Typ: 1 źrenica kotka, 3 oko z dużych pikseli, 4 oko z drobnej kratki (ma własne barwy)
    o = np.zeros((len(w), 3), np.float32); t = w.reshape(-1, 3, 3).astype(float); b = np.round(k.reshape(-1, 3, 4)[:, 0, :3] * 255); jest = lambda c, e=5: np.abs(b - np.array(c)).max(1) < e; bok = 0.; c = t.mean(1)
    if naz == "Kotek":  # dwa krążki i cztery kostki odblasku; odblask maluje program
        m = (jest((27, 22, 37)) | jest((244, 241, 234))) & (c[:, 1] > .62) & (c[:, 1] < 1.10) & (np.abs(c[:, 0]) > .24) & (np.abs(c[:, 0]) < .62) & (c[:, 2] < -.7); r = m & jest((27, 22, 37)); typ = 1
    elif naz.startswith("Mina"):
        n = np.cross(t[:, 1] - t[:, 0], t[:, 2] - t[:, 0]); pl = np.abs(n[:, 2]) > .999 * np.maximum(np.linalg.norm(n, axis=1), 1e-12)
        if pl.sum() < 40:
            return o, bok
        z = np.round(c[pl, 2], 3); u, ile = np.unique(z, return_counts=True); pl = np.abs(t[:, :, 2] - u[ile.argmax()]).max(1) < .0085  # główna płaszczyzna naklejki
        g = np.abs(np.diff(t[pl][:, :, :2], axis=1, append=t[pl][:, :1, :2])).ravel(); g = g[g > .004]; bok = float(np.percentile(g, 8)) if len(g) else 0.; typ = 3 if len(np.unique(b[pl], axis=0)) < 7 else 4
        o[np.repeat(pl, 3), 2] = typ; m = pl & ~jest((255, 169, 183)); r = m & ~jest((158, 223, 255)) & ~jest((123, 203, 255)) & ~jest((135, 209, 255)) & ~jest((221, 246, 255))
    else:
        return o, bok
    for s in (-1, 1):
        q = np.nonzero(m & (np.sign(c[:, 0]) == s))[0]; p = t[r & (np.sign(c[:, 0]) == s)].reshape(-1, 3)
        if len(q) and len(p):
            a, e = p.min(0), p.max(0); v = np.repeat(q, 3) * 3 + np.tile([0, 1, 2], len(q)); o[v, :2] = np.clip((w[v, :2] - (a + e)[:2] / 2) / np.maximum((e - a)[:2] / 2, 1e-4), -1.25, 1.25); o[v, 2] = typ
    return o, bok


class Scena:
    def __init__(self, z):
        t0 = time.time()
        d = pickle.load(open(z["pkl"], "rb"))
        self.d, self.z, self.n, proba = d, z, d["n"], z.get("proba")
        nowe = {gr for naz, gr in d["czesci"].values() if naz == "Srodek"}  # kule z prawdziwych nitek mają już gotowe, nasycone barwy
        energia, bez_cienia = set(), set(); egz, wier, ME = {}, [], {}  # egzemplarz = (część, siatka, obrazek, dwustronna)
        self.czesci, akt, self.czesci_od, self.naz = [], {}, {}, {}
        tex = {}
        for nr, (naz, gr) in d["czesci"].items():
            if naz.startswith("BC_"):  # część nie rzuca cienia (mur, za którym wisi słońce)
                naz = naz[3:]; bez_cienia.add(nr)
            if gr.split("/")[0] == "tlo" and naz.startswith(BEZ_NIEBA) or "/Niebo" in gr:
                continue
            kl, ak = ktory(naz, gr, proba); akt.setdefault((kl, ak), len(akt)); od, kl_f = len(wier), []
            for e in d["ruch"][nr]:
                kl_f.append(e[0])
                if e[1] is None:
                    wier.append([-1] + [0] * 21); continue
                f, s, roz, cf, bar, neon, te, dw = e
                m = d["siatki"].get(s) if s not in ("blok", "walec", "kula") else None
                if s not in ("blok", "walec", "kula") and (m is None or not len(m["t"])) or neon and max(roz) > 1500:
                    wier.append([-1] + [0] * 21); continue
                k = (nr, s, te, bool(dw)); egz.setdefault(k, (len(egz), kl, akt[(kl, ak)], naz, gr))
                if te:
                    tex.setdefault(te, None)
                r0 = m["roz"] if m is not None else (1, 1, 1)
                wier.append([egz[k][0], *cf[:3], *cf[3:12], *[a / b if b > 1e-6 else a for a, b in zip(roz, r0)], *(zar(bar[:3])[0] if neon and kl > 1 and gr not in nowe and not naz.startswith(SKRZYDLA + NICI + DIODY) else bar[:3]), bar[3], 1 if neon else 0, 0])
                if neon and kl > 1 and gr not in nowe and not naz.startswith(SKRZYDLA + NICI + DIODY):
                    energia.add(k)
            self.czesci.append((od, kl_f)); self.czesci_od[nr] = od
        self.wier = np.array(wier, np.float64).reshape(-1, 22); self.ile = max(1, len(egz)); self.akt = akt; self.ile_akt = max(1, len(akt))
        # obrazki: jedna tablica warstw
        lista = [(n, x) for n, x in ((n, obrazek(n, d)) for n in tex) if x is not None]
        duze = sum(max(x.shape[:2]) > 512 for _, x in lista); bok = min(1024 if len(lista) <= 24 and duze else 512, max([64] + [max(x.shape[:2]) for _, x in lista]))
        A = np.ones((max(1, len(lista)), bok, bok, 4), np.float32)
        for i, (n, x) in enumerate(lista):
            tex[n] = i; h, w = x.shape[:2]
            A[i] = x[(np.arange(bok) * h // bok)[:, None], (np.arange(bok) * w // bok)[None]] / 255
        obr = {n: sumy(x) for n, x in lista}
        self.obrazy = GPUTexture((bok, bok), layers=len(A), format="RGBA8", data=Buffer("FLOAT", A.size, A.ravel())); self.obrazy.filter_mode(False); self.obrazy.extend_mode("REPEAT")
        # stałe części: klasa, aktor, znaki, pudełko siatki
        self.stale = np.zeros((self.ile, 4), np.float32); self.srod, self.pol = np.zeros((self.ile, 3)), np.ones((self.ile, 3)) * .5; self.klasa = np.zeros(self.ile, int); self.aktor = np.zeros(self.ile, int); self.miesz = np.zeros(self.ile); self.kratka = np.zeros(self.ile); self.siatka, self.platki = np.zeros(self.ile, bool), np.zeros(self.ile, bool); self.nici, self.rola = np.zeros(self.ile, int), np.zeros(self.ile, int); szyby = {}; SR, OK = {}, {}
        paczki = {0: [], 1: []}; self.trojk = 0
        for (nr, s, te, dw), (i, kl, ak, naz, gr) in egz.items():
            if s not in ME:
                m = d["siatki"].get(s)
                if m is None or s in ("blok", "walec", "kula"):
                    w, n = bryla(s); ME[s] = (w, n, np.ones((len(w), 4), np.float32), np.zeros((len(w), 2), np.float32))
                else:
                    w, t = m["w"].astype(np.float64), m["t"]
                    k = m["k"][t[:, 3:].ravel()].astype(np.float32).copy(); k[:, 3] = 1
                    ME[s] = (w[t[:, :3].ravel()].astype(np.float32), gladkie(w, t[:, :3], .9 if gr in nowe else .62), k, m["uv"].reshape(-1, 2).astype(np.float32) if m["uv"] is not None else np.zeros((len(t) * 3, 2), np.float32))
            w, n, k, uv = ME[s]
            if (nr, s, te, dw) in energia:
                k = k.copy(); k[:, :3] = zar(k[:, :3], "galaktyka" in gr)
            elif kl == 2 and gr in nowe:
                k = bez_iskier(k)
            if kl == 0 and naz.rstrip("0123456789") in ("Gora", "Gory"):
                k = plamy(w, k)
            if (s, te) not in SR:
                SR[(s, te)] = srednie(uv, obr.get(te))
            if (s, naz) not in OK:
                OK[(s, naz)] = uklad_oka(naz, w, k)
            self.srod[i], self.pol[i] = (w.min(0) + w.max(0)) / 2, np.maximum((w.max(0) - w.min(0)) / 2, 1e-4); self.kratka[i] = OK[(s, naz)][1]
            self.klasa[i], self.aktor[i], self.naz[i] = kl, ak, naz
            self.miesz[i] = 0 if kl in (0, 3) or kl == 1 and gr.split("/")[1:2] and gr.split("/")[1] in BUDOWLE else .5
            if kl == 0 and naz.rstrip("0123456789") in ("Gora", "szczyt"):  # góra: jeden jasny i jeden ciemny stok
                self.miesz[i] = .62; self.srod[i, 1] = w[:, 1].min(); self.pol[i, 1] = np.ptp(w[:, 1])
            self.siatka[i] = kl == 0 and naz == "Siatka"; self.platki[i] = kl == 3 and naz == "Snieg"
            self.nici[i] = 0 if not naz.startswith(NICI) else 1 if s in ("blok", "walec") else 2; self.rola[i] = 1 if kl and "/pisklak" in gr else 2 if kl and "motylek" in gr else 0
            if naz.startswith("Szyba") or kl == 2 and "klebek" in gr:
                szyby.setdefault((ak, kl), []).append((i, nr)); self.miesz[i] = 1
            zn = (2 if dw else 0) | (4 if kl == 1 and (naz.startswith(TWARZ) or naz in ("Oczy", "OczyL", "OczyP") or "/Mina" in gr) else 0) | (64 if naz.startswith("Szyba") else 0) | (8 if kl > 1 and naz in ("Nitka", "Petla") else 0) | (128 if naz == "Strona" else 0) | (256 | 16 if kl == 2 and naz == "Srodek" and "klebek" in gr else 0) | (512 if kl == 2 and naz.startswith("Lod") else 0) | (1024 if naz.startswith(SWIATLA) else 0) | (2048 if naz.startswith(SWIATLA[:3]) else 0) | (4096 if kl and (naz.startswith(SKRZYDLA) or "motylek" in gr or OLBRZYM in gr) else 0) | (8192 if kl and naz.startswith(NICI) else 0) | (16384 if "motylek" in gr or OLBRZYM in gr and naz.startswith(("Skraj", "Oko", "Zrenica", "Pol", "Zam")) else 0) | (32768 if kl == 1 and "pajeczyca" in gr and naz.startswith("Mina") else 0) | (65536 if kl == 1 and "koszulka" in gr else 0) | (131072 if kl and naz.startswith(DIODY) else 0) | (16 if nr in bez_cienia else 0) | (262144 if kl == 1 and gr.split("/")[1:2] and gr.split("/")[1] in CIEMNE else 0)
            self.stale[i] = kl * 1000 + ak, 0, zn, -1 if not te or tex.get(te) is None else tex[te]
            paczki[1 if kl else 0].append((w, n, k, uv, np.full(len(w), i, np.float32), SR[(s, te)], OK[(s, naz)][0])); self.trojk += len(w) // 3
        del obr; self.partie = {}
        for g, p in paczki.items():
            if not p:
                continue
            v = GPUVertBuf(FMT, sum(len(q[0]) for q in p))
            for j, a in enumerate(("pos", "nor", "kol", "uv", "nr", "sre", "oko")):
                v.attr_fill(a, np.ascontiguousarray(np.concatenate([q[j] for q in p]), np.float32))
            self.partie[g] = GPUBatch(type="TRIS", buf=v)
        for v in szyby.values():  # szyba albo kula z kilku kawałków ma wspólną kulę, żeby odblask i rdzeń były jedne
            pud = []
            for i, nr in v:
                r = next((self.wier[j] for j in range(self.czesci_od[nr], len(self.wier)) if self.wier[j, 0] == i), None)
                if r is not None:
                    pud.append((i, r[1:4], r[4:13].reshape(3, 3), self.srod[i] * r[13:16], self.pol[i] * np.abs(r[13:16]), r[13:16]))
            if not pud:
                continue
            R0 = pud[0][2]; a = np.min([R0.T @ p + R0.T @ M @ c - h for _, p, M, c, h, _ in pud], 0); b = np.max([R0.T @ p + R0.T @ M @ c + h for _, p, M, c, h, _ in pud], 0)
            for i, p, M, c, h, sk in pud:
                self.srod[i] = (M.T @ (R0 @ ((a + b) / 2) - p)) / sk; self.pol[i] = (b - a) / 2 / np.abs(sk)
        # przezroczyste części rysujemy po jednej, od najdalszej: zakresy wierzchołków
        self.zakres = {}
        for g, p in paczki.items():
            od = 0
            for q in p:
                self.zakres[int(q[4][0])] = (g, od, len(q[0])); od += len(q[0])
        self.kam, self.ust_uj, self.ciemnosc, self.pogoda = {}, {}, None, None
        if os.environ.get("ODC") == "6":  # odcinek 6: kałuże, deszcz, krople na obiektywie, szary świat z czerwoną nitką
            import obraz_pogoda; self.pogoda = obraz_pogoda.Pogoda(self, program); d["ciemnosc"] = [q for q in d.get("ciemnosc", ()) if q[0] not in obraz_pogoda.NOWE]
        if d.get("ciemnosc"):  # odcinek 5: kreska rysowana dźwiękiem i ekran z mgły
            import obraz_ciemnosc; self.ciemnosc = obraz_ciemnosc.Ciemnosc(self, program)
        print("ZBUD %s: %.1f s, części %d, trójkątów %d, obrazków %d (%d px)" % (z["id"], time.time() - t0, self.ile, self.trojk, len(lista), bok), flush=True)

    def dane(self, f):  # → D (część × 9 × 4), środki i promienie w świecie, widoczność
        w = np.array([od + bisect.bisect_right(kl, f) - 1 if kl and kl[0] <= f else -1 for od, kl in self.czesci])
        w = w[w >= 0]; R = self.wier[w]; R = R[(R[:, 0] >= 0) & (R[:, 19] < .995)]
        i = R[:, 0].astype(int); D = np.zeros((self.ile, 9, 4), np.float32)
        D[:, 5] = self.stale
        D[i, 0, :3] = R[:, 1:4]; D[i, 0, 3] = 1
        for k in range(3):
            D[i, 1 + k, :3] = R[:, 4 + 3 * k:7 + 3 * k]; D[i, 1 + k, 3] = R[:, 13 + k]
        D[i, 4, :3] = R[:, 16:19]; D[i, 4, 3] = 1 - R[:, 19]
        D[i, 5, 2] += R[:, 20]
        sk = R[:, 13:16]; D[i, 6, :3] = self.srod[i] * sk; D[i, 6, 3] = self.miesz[i]; D[i, 7, :3] = self.pol[i] * np.abs(sk)
        M = R[:, 4:13].reshape(-1, 3, 3); S = R[:, 1:4] + np.einsum("nij,nj->ni", M, self.srod[i] * sk); r = np.linalg.norm(self.pol[i] * sk, axis=1)
        return D, i, S, r

    def kamera(self, f):  # → położenie, obrót (kolumny: prawo, góra, tył), kąt
        if f not in self.kam:
            if self.z.get("proba"):
                import kamera, plan  # noqa: E401
                a, b, k, p = kamera.kadr(plan.SCENY[self.z["proba"]], f, "pion", self.d["kotwice"])
                U = self.d["uklad"]; UR = np.array(U[3:12]).reshape(3, 3); a, b = UR @ np.array(a, float) + U[:3], UR @ np.array(b, float) + U[:3]
                t = a - b; t /= np.linalg.norm(t); x = np.cross([0, 1, 0], t); x /= np.linalg.norm(x); y = np.cross(t, x); q = math.radians(p)
                x, y = x * math.cos(q) + y * math.sin(q), y * math.cos(q) - x * math.sin(q)
                self.kam[f] = a, np.stack([x, y, t], 1), k
            else:
                q = self.d["kamera"][min(f, len(self.d["kamera"]) - 1)]; self.kam[f] = q[:3], q[3:12].reshape(3, 3), q[12]
        return self.kam[f]

    @staticmethod
    def ostatni(d, f, dom=None):
        k = [x for x in d if x <= f] if d else []
        return d[max(k)] if k else dom


# ------------------------------------------------------------------ karta: programy, płótna
POZ_EKR = GPUVertFormat(); POZ_EKR.attr_add(id="pos", comp_type="F32", len=2, fetch_mode="FLOAT")


def program(nazwa, vs, fs, tekstury=(), wy=(), stale=(), bryla_=False, laczy=None, pre=""):
    i = GPUShaderCreateInfo()
    i.typedef_source("struct Ust { vec4 p[80]; };\n")
    i.uniform_buf(0, "Ust", "u")
    for k, (t, n) in enumerate(tekstury):
        i.sampler(k, t, n)
    for t, n in stale:
        i.push_constant(t, n)
    if bryla_:
        for k, (t, n) in enumerate((("VEC3", "pos"), ("VEC3", "nor"), ("VEC4", "kol"), ("VEC2", "uv"), ("FLOAT", "nr"), ("VEC3", "sre"), ("VEC3", "oko"))):
            i.vertex_in(k, t, n)
    else:
        i.vertex_in(0, "VEC2", "pos")
    if laczy:
        q = GPUStageInterfaceInfo("lacz_" + nazwa)
        for s, t, n in laczy:
            getattr(q, s)(t, n)
        i.vertex_out(q)
    for k, (t, n) in enumerate(wy):
        i.fragment_out(k, t, n)
    i.vertex_source(O.NAZWY + vs)
    i.fragment_source(O.NAZWY + O.WSPOLNE + pre + fs)
    return gpu.shader.create_from_info(i)


BR = [("smooth", "VEC3", "v_w"), ("smooth", "VEC3", "v_n"), ("smooth", "VEC3", "v_g"), ("smooth", "VEC3", "v_l"), ("smooth", "VEC4", "v_k"), ("smooth", "VEC2", "v_uv"), ("smooth", "VEC3", "v_o"), ("smooth", "VEC3", "v_s"), ("flat", "FLOAT", "v_nr")]
F2, FA = "FLOAT_2D", "FLOAT_2D_ARRAY"


class Karta:
    def __init__(self, w, h):
        self.w, self.h = w, h; W, H = self.W, self.H = 2 * w, 2 * h
        T = lambda f, s=1, **k: GPUTexture((max(1, W // s), max(1, H // s)), format=f, **k)
        self.t = t = {}
        for g in "tp":  # t: tło, p: postacie
            t[g + "A"], t[g + "B"], t[g + "C"], t[g + "D"], t[g + "E"], t[g + "Z"] = T("RGBA8"), T("RGBA16F"), T("RG32F"), T("RGBA16F"), T("RGBA8"), T("DEPTH_COMPONENT32F")
        t["pA2"], t["pE2"] = T("RGBA8"), T("RGBA8")
        t["tlo2"], t["tlo1"], t["tlo0"] = T("RGBA16F"), T("RGBA16F", 2), T("RGBA16F", 2)
        t["kol"], t["mas"], t["swi"], t["brz"], t["brz2"], t["kre"] = T("RGBA16F"), T("RGBA8"), T("RGBA16F"), T("RGBA16F"), T("RGBA16F"), T("RGBA8")
        t["zk"], t["zs"], t["zm"] = T("RGBA16F"), T("RGBA16F"), T("RGBA8")
        for a in ("ok", "os"):
            t[a] = T("RGBA16F", 2)
        t["om"] = T("RGBA8", 2); t["wy"], t["wm"] = T("RGBA8", 2), T("RGBA8", 2)
        for k in range(1, 5):
            t["p%da" % k], t["p%d" % k] = T("RGBA16F", 2 * 2 ** k), T("RGBA16F", 2 * 2 ** k)
        t["o3a"], t["o3"] = T("RGBA16F", 16), T("RGBA16F", 16); t["prom"] = T("RGBA16F", 8)
        for k in range(3):
            t["c%d" % k] = GPUTexture((MAPA, MAPA), format="R32F")
        t["cz"] = GPUTexture((MAPA, MAPA), format="DEPTH_COMPONENT32F")
        for n in t:
            if n[-1] != "Z" and n != "cz":
                t[n].filter_mode(n not in ("tC", "pC", "c0", "c1", "c2")); t[n].extend_mode("EXTEND")
        F = lambda *k, z=None: GPUFrameBuffer(color_slots=[t[x] for x in k], depth_slot=t[z] if z else None)
        self.f = dict(tlo=F("tA", "tB", "tC", "tD", "tE", z="tZ"), pos=F("pA", "pB", "pC", "pD", "pE", z="pZ"), oczy=F("pA2", "pE2"), tlo2=F("tlo2"), tlo1=F("tlo1"), tlo0=F("tlo0"), cel=F("kol", "mas", "swi"), brz=F("brz"), brz2=F("brz2"), kre=F("kre"), zl=F("zk", "zs", "zm"), ok=F("ok"), os=F("os"), om=F("om"),
                      wy=F("wy", "wm"), o3a=F("o3a"), o3=F("o3"), prom=F("prom"), **{"c%d" % k: F("c%d" % k, z="cz") for k in range(3)}, **{"p%d%s" % (k, a): F("p%d%s" % (k, a)) for k in range(1, 5) for a in ("a", "")})
        v = GPUVertBuf(POZ_EKR, 3); v.attr_fill("pos", np.array([[-1, -1], [3, -1], [-1, 3]], np.float32)); self.ekran = GPUBatch(type="TRIS", buf=v)
        V4 = "VEC4"; p = self.p = {}
        p["bufor"] = program("bufor", O.VS_BRYLA, O.FS_BUFOR, [(F2, "dane"), (FA, "obrazy"), (F2, "tloC")], [(V4, "oA"), (V4, "oB"), ("VEC2", "oC"), (V4, "oD"), (V4, "oE")], [("INT", "tryb")], True, BR)
        p["cien"] = program("cien", O.VS_CIEN, O.FS_CIEN, [(F2, "dane")], [("FLOAT", "oH")], [("INT", "kask")], True, [("smooth", "FLOAT", "v_h")])
        cie = [(F2, "cien0"), (F2, "cien1"), (F2, "cien2")]
        p["tlo"] = program("tlo", O.VS_EKRAN, O.FS_TLO, [(F2, "gA"), (F2, "gB"), (F2, "gC"), (F2, "gD"), *cie], [(V4, "oK")], pre=O.SWIAT + O.NIEBO + O.CIENIE)
        p["mniej"] = program("mniej", O.VS_EKRAN, O.FS_ZMNIEJSZ, [(F2, "we")], [(V4, "oK")])
        p["kuw"] = program("kuw", O.VS_EKRAN, O.FS_KUWAHARA, [(F2, "we"), (F2, "gleb")], [(V4, "oK")], [("INT", "promien_px")])
        p["oczy"] = program("oczy", O.VS_EKRAN, O.FS_OCZY, [(F2, "gA"), (F2, "gC"), (F2, "gE"), (F2, "dane")], [(V4, "oA"), (V4, "oE")])
        p["postac"] = program("postac", O.VS_EKRAN, O.FS_POSTAC, [(F2, "gA"), (F2, "gB"), (F2, "gC"), (F2, "gD"), (F2, "gE"), (F2, "dane"), *cie], [(V4, "oK"), (V4, "oM"), (V4, "oS")], pre=O.SWIAT + O.CIENIE)
        p["brzeg"] = program("brzeg", O.VS_EKRAN, O.FS_BRZEG, [(F2, "gA"), (F2, "gB"), (F2, "gC"), (F2, "gE"), (F2, "dane"), (F2, "swiat")], [(V4, "oE")])
        p["czysc"] = program("czysc", O.VS_EKRAN, O.FS_CZYSC, [(F2, "brzeg")], [(V4, "oE")])
        p["kreska"] = program("kreska", O.VS_EKRAN, O.FS_KRESKA, [(F2, "brzeg"), (F2, "kolor")], [(V4, "oK")])
        p["szklo"] = program("szklo", O.VS_BRYLA, O.FS_SZKLO, [(F2, "dane"), (FA, "obrazy"), (F2, "tloC"), (F2, "gC")], [(V4, "oK"), (V4, "oS"), (V4, "oM")], [("INT", "tryb")], True, BR)
        p["sklad"] = program("sklad", O.VS_EKRAN, O.FS_SKLAD, [(F2, "tlo"), (F2, "kolor"), (F2, "kreska"), (F2, "maska"), (F2, "swiat"), (F2, "tloC")], [(V4, "oK"), (V4, "oS"), (V4, "oM")])
        p["rozmyj"] = program("rozmyj", O.VS_EKRAN, O.FS_ROZMYJ, [(F2, "we")], [(V4, "oK")], [("VEC2", "kier"), ("VEC2", "skala_wy")])
        p["prom"] = program("prom", O.VS_EKRAN, O.FS_PROMIENIE, [(F2, "we")], [(V4, "oK")], [("VEC2", "skala_wy")])
        p["koniec"] = program("koniec", O.VS_EKRAN, O.FS_KONIEC, [(F2, "obraz"), (F2, "maska"), (F2, "p1"), (F2, "p2"), (F2, "p3"), (F2, "p4"), (F2, "o3"), (F2, "prom")], [(V4, "oK"), (V4, "oM")])
        self.U = np.zeros((80, 4), np.float32); self.ubo = GPUUniformBuf(Buffer("FLOAT", 320, self.U.ravel())); self.buf = [Buffer("UBYTE", w * h * 4), Buffer("UBYTE", w * h * 4)]

    def rys(self, prog, cel, tex, co=None, **st):  # jeden przebieg na cały kadr (albo partia brył)
        p = self.p[prog]
        with self.f[cel].bind():
            p.bind(); p.uniform_block("u", self.ubo)
            for n, x in tex.items():
                p.uniform_sampler(n, self.t[x] if isinstance(x, str) else x)
            for n, x in st.items():
                (p.uniform_int if isinstance(x, int) else p.uniform_float)(n, x)
            (co or self.ekran).draw(p)


# ------------------------------------------------------------------ jedna klatka
def kierunek(R, sl):  # (obrót w prawo od patrzenia, wysokość) → wektor do światła
    a, h = map(math.radians, sl); p = -R[:, 2] * [1, 0, 1]; p = p / max(np.linalg.norm(p), 1e-6) if np.linalg.norm(p) > .15 else np.array([R[0, 1], 0, R[2, 1]]) / max(np.linalg.norm([R[0, 1], R[2, 1]]), 1e-6)
    b = np.array([-p[2], 0, p[0]])
    return (p * math.cos(a) + b * math.sin(a)) * math.cos(h) + np.array([0, math.sin(h), 0])


def ustaw(K, S, f, i, Sr, r):
    z = S.z; uj = max([u for u in z.get("ujecia", [0]) if u <= f] or [0]); nazwa = z.get("proba_swiatla") or S.ostatni(S.d.get("swiatlo"), f, z["swiatlo"]); s = O.zestaw(nazwa)
    s.update(O.POPRAWKI.get((z["id"], uj), {}))
    if S.pogoda:
        S.pogoda.zestaw(s, f)
    P, R, kat = S.kamera(f); R0 = S.kamera(uj)[1]; t = math.tan(math.radians(kat) / 2); W, H = K.W, K.H
    U = K.U; U[:] = 0
    bl, da = .08, 6000.; V = np.eye(4); V[:3, :3] = R.T; V[:3, 3] = -R.T @ P
    Pr = np.array([[1 / (t * W / H), 0, 0, 0], [0, 1 / t, 0, 0], [0, 0, -(da + bl) / (da - bl), -2 * da * bl / (da - bl)], [0, 0, -1, 0]]); VP = Pr @ V
    U[0:4] = VP.T; U[12] = *P, t; U[13] = *R[:, 0], W / H; U[14] = *R[:, 1], (z["od"] + f) / 30; U[15] = *R[:, 2], 2 * t / H; U[16] = W, H, K.w, K.h
    k = S.ostatni(S.d.get("slonce"), f); slo = -np.asarray(k, float) / np.linalg.norm(k) if k is not None else kierunek(R0, s["slonce"])
    U[17] = *slo, s["prog"]; U[18] = *s["klucz"], s["nasyc"]; U[19, :3] = s["cien1"]; U[20, :3] = s["cien2"]; U[21] = *s["rim"], s["rim_px"]; U[22] = *s["rim_skad"], s["rim_sila"], s["blask"]
    U[23] = *s["kreska"], s["kreska_px"]; U[24] = *s["mgla"], s["mgla_d"]; U[25] = s["mgla_max"], s["mgla_h"], s["mgla_niebo"], s["kreska_w"]
    U[26] = *s["zenit"], s["el_srodek"]; U[27] = *s["srodek"], s["el_zenit"]; U[28] = *s["horyzont"], s["zaspy"]; U[74] = s["od_dolu"]; U[75] = s["ton"]; U[76] = s["mgla_dol"], s["oczy_dol"], *s["snop"][1:]; U[77] = s["dal"]; U[29] = *slo, s["tarcza"]; U[30] = *s["tarcza_b"], s["halo"]
    U[31] = s["chmury"], s["chm_skala"], s["chm_ziarno"], s["chm_wys"]; U[32] = *s["chm_jasne"], s["cirrus"]; U[33] = *s["chm_cien"], s["snop"][0]; U[34, :2] = s["gwiazdy"], s["ksiezyc"]; U[35, :3] = kierunek(R0, s["ksiezyc_k"])
    if S.pogoda:
        S.pogoda.niebo(U, f)
    U[36] = s["zorza"], s["zorza_el"], s["zorza_az"], 0; U[37, :3] = s["zorza_1"]; U[38, :3] = s["zorza_2"]; U[39] = *s["tlo_klucz"], s["pedzel"]; U[40, :3] = s["tlo_cien"]
    la = []
    for n, v in S.d.get("lampy", {}).items():
        q = S.ostatni(v, f)
        if q is not None and q[6] > .001:
            q = np.array([*q, n.startswith(("czerwona", "niebieska"))], float); q[6] *= s["lampy_sila"]; q[7] *= -s["oczy_zas"] if n.startswith("oczy") else 1; la.append(q)  # oczy goryla: twardo ucięta plama, tylko na twarzy
    if (S.rola[i] == 2).any() and not any(n.startswith("motylek") for n in S.d.get("lampy", {})):  # złoty motylek sam oświetla to, co obok
        q = S.rola[i] == 2; c = Sr[q].mean(0); ro = (np.linalg.norm(Sr[q] - c, axis=1) + r[q]).max(); la.append(np.array([*c, 1, .78, .34, .85, 5.5 * ro, 0]))
    b = s["swiatelko"]
    if b[3] > .01 and (S.rola[i] == 1).any():  # blady snop z góry na pingwinie: lampa i stożek światła w tle
        q = S.rola[i] == 1; c = Sr[q].mean(0); ro = (np.linalg.norm(Sr[q] - c, axis=1) + r[q]).max(); y0 = (Sr[q, 1] - r[q]).min(); v = R.T @ (np.array([c[0], y0, c[2]]) - P)
        if v[2] < -.3:
            wi = ro / (-v[2] * t * W / H) / 2; x, y = v[0] / (-v[2] * t * W / H) / 2 + .5, v[1] / (-v[2] * t) / 2 + .5; sl = b[3] * min(1, max(0, (.30 - wi) / .10)) * min(1, max(0, (.62 - abs(x - .5)) / .1))
            U[9] = x + .05, 1.12, x, y; U[10, :3] = max(.02, wi * .55), max(.045, wi * 1.75), .30 * sl; U[11, :3] = b[:3]
            if not any(n.startswith("blade") for n in S.d.get("lampy", {})):
                la.append(np.array([*(c + np.array([0, 2.6 * ro, 0]) + R[:, 2] * [1, 0, 1] * .7 * ro), *b[:3], .85 * b[3], 5.2 * ro, 0]))
    U[4] = s["reflektory"], s["iskry"], s["szew"], s["szarosc"]; U[5] = *s["refl_1"], s["gladko"]; U[6, :3] = s["refl_2"]; U[7, :3] = s["iskry_1"]; U[8, :3] = s["iskry_2"]
    la = sorted(la, key=lambda q: np.linalg.norm(q[:3] - P) / max(abs(q[7]), .1))[:8]
    U[41] = *s["tlo_mnoz"], len(la)
    for i, q in enumerate(la):
        U[42 + 2 * i] = *q[:3], q[7]; U[43 + 2 * i] = *q[3:6], q[6]; U[78 + i // 4, i % 4] = q[8]  # 1: lampa barwi całą powierzchnię, 0: tylko rozjaśnia i daje rant
    U[58], U[59] = s["gora"], s["dol"]; U[60] = s["poswiata"], s["prog_posw"], s["winieta"], s["promienie"]
    c = R.T @ slo; w = np.array([c[0] / (-c[2] * t * W / H), c[1] / (-c[2] * t)]) / 2 + .5 if c[2] < -.05 else np.array([.5, .5]); U[61, :3] = *w, max(0, min(1, (-c[2] - .05) * 4)) * max(0, 1 - max(0, abs(w - .5).max() - .5) * 1.5)
    U[62] = *s["postac"], s["przezr"]; U[63, 0] = z.get("ziarno", 3.0)
    return s, slo, P, R, t


def kaskady(U, S, slo, P, R, t, i, Sr, r):  # trzy zasięgi cienia: najbliższa postać, wszystkie postacie, całe tło
    a = np.cross(slo, [0, 1, 0] if abs(slo[1]) < .95 else [1, 0, 0]); a /= np.linalg.norm(a); b = np.cross(slo, a)
    v = (Sr - P) @ R; z = -v[:, 2]; m = (S.klasa[i] == 1) & (z > -r) & (np.abs(v[:, 0]) < np.maximum(z, 0) * t * 9 / 16 * 1.3 + r) & (np.abs(v[:, 1]) < np.maximum(z, 0) * t * 1.3 + r)
    wyn = []
    if m.any():
        blis = {}
        for k in np.unique(S.aktor[i[m]]):
            q = m & (S.aktor[i] == k); c = Sr[q].mean(0); blis[k] = (max(-((c - P) @ R)[2], .3), c, (np.linalg.norm(Sr[q] - c, axis=1) + r[q]).max())
        _, c, ro = min(blis.values(), key=lambda q: q[0] / min(q[2], 3)); wid = max(-((c - P) @ R)[2], .3) * t
        wyn.append((c, min(ro * 1.15, max(wid * 1.6, .8))))
        c = Sr[m].mean(0); ro = (np.linalg.norm(Sr[m] - c, axis=1) + r[m]).max(); wyn.append((c, min(ro * 1.3 + 1, 90)))
    else:
        c = P - R[:, 2] * 14; wyn = [(c, 9), (c, 26)]
    d = wyn[1][1]; q = P - R[:, 2] * max(60, 2 * d); q[1] = max(q[1] * .3, 0); wyn.append((q, max(170, 4 * d)))
    for k, (c, ro) in enumerate(wyn):
        ro = 2. ** (math.ceil(math.log2(ro) * 4) / 4); te = 2 * ro / MAPA; c = c - a * math.fmod(np.dot(c, a), te) - b * math.fmod(np.dot(c, b), te)  # stały zasięg i siatka: brzeg cienia nie drga
        U[64 + 3 * k] = *c, ro; U[65 + 3 * k] = *a, MAPA; U[66 + 3 * k] = *b, max(600, ro * 3)


def klatka(K, S, f):
    D, i, Sr, r = S.dane(f); s, slo, P, R, t = ustaw(K, S, f, i, Sr, r); U = K.U
    if S.nici.any():  # nitka z klocków: co najmniej 2,4 px grubości; sieć z jednej siatki: każda ścianka o 0,6 px dalej
        gl = np.maximum(-((Sr - P) @ R)[:, 2], .05); q = S.nici[i] == 1; mn = 2.4 * 2 * t * gl[q] / 1920
        for k in range(3):
            w = np.maximum(1, mn / np.maximum(2 * D[i[q], 7, k], 1e-5)); D[i[q], 1 + k, 3] *= w; D[i[q], 6, k] *= w; D[i[q], 7, k] *= w
        D[i[S.nici[i] == 2], 0, 3] = 1.6
    if S.siatka.any() and (S.klasa[i] == 1).any():  # siatka bramki między kamerą a najbliższą postacią: prawie przezroczysta
        gl = -((Sr - P) @ R)[:, 2]; m = (S.klasa[i] == 1) & (gl > .5); q = S.siatka[i] & (gl < (gl[m].min() - (1.5 if any(k[1] == "postacie/bramka" for k in S.akt) else 0) if m.any() else 0)); D[i[q], 4, 3] = s["siatka"]
    if S.platki.any():
        gl = np.maximum(-((Sr - P) @ R)[:, 2], .05); q = S.platki[i] & (r * 1920 / t / gl > 78); D[i[q], 1:4, 3] *= (78 * t * gl[q] / 1920 / np.maximum(r[q], 1e-6))[:, None]
    kaskady(U, S, slo, P, R, t, i, Sr, r)
    # wielkość aktora na ekranie: szerokość obwódki i gęstość nierówności kreski
    z = np.maximum(-((Sr - P) @ R)[:, 2], .3); px = 1920 / (2 * t)
    for k in np.unique(S.aktor[i]):
        q = S.aktor[i] == k
        if S.klasa[i[q][0]] == 0:
            continue
        c = Sr[q].mean(0); ro = (np.linalg.norm(Sr[q] - c, axis=1) + r[q]).max(); zz = max(-((c - P) @ R)[2], ro * .5, .3); D[i[q], 7, 3] = .04 * 2 * ro * px / zz
        D[i[q], 5, 1] = 2. ** round(math.log2(px / zz / 80)); h = r[q]; y0, y1 = (Sr[q, 1] - h).min(), (Sr[q, 1] + h).max()
        D[i[q], 8] = np.stack([1.9 * S.kratka[i[q]] * D[i[q], 1, 3] * K.H / (2 * t) / z[q], np.full(q.sum(), y0), np.full(q.sum(), 1 / max(y1 - y0, .01)), np.full(q.sum(), 2 * ro * px / zz)], 1)
        n = S.nici[i[q]] > 0
        if n.any():  # kreska nitki zależy od jej własnej grubości, nie od wielkości aktora
            j = i[q][n]; D[j, 8, 3] = np.where(S.nici[j] == 1, 2 * np.sort(D[j, 7, :3], 1)[:, 1] * px / z[q][n], 0)
    K.ubo.update(Buffer("FLOAT", 320, U.ravel())); cm, tl, tc = S.ciemnosc, "tlo2", "tC"
    if cm:
        cm.przed(D, f)
    dane = GPUTexture((9, S.ile), format="RGBA32F", data=Buffer("FLOAT", D.size, D.ravel())); dane.filter_mode(False)
    st = gpu.state; st.blend_set("NONE"); st.depth_mask_set(True); st.face_culling_set("NONE")
    for k in range(3):
        with K.f["c%d" % k].bind():
            K.f["c%d" % k].clear(color=(-1e9, 0, 0, 0), depth=1.0); st.depth_test_set("LESS_EQUAL")
        for b in S.partie.values():
            K.rys("cien", "c%d" % k, dict(dane=dane), b, kask=k)
    for g, c in ((0, "tlo"), (1, "pos")):
        with K.f[c].bind():
            K.f[c].clear(color=(0, 0, 0, 0), depth=1.0)
        if g in S.partie:
            st.depth_test_set("LESS_EQUAL"); K.rys("bufor", c, dict(dane=dane, obrazy=S.obrazy, tloC="tC" if g else "pC"), S.partie[g], tryb=2 if g else 0)
    st.depth_test_set("NONE"); st.depth_mask_set(False)
    cie = dict(cien0="c0", cien1="c1", cien2="c2")
    K.rys("tlo", "tlo2", dict(gA="tA", gB="tB", gC="tC", gD="tD", **cie))
    if cm:
        tl, tc = cm.ekran(K, f, P, R, t, s)
    K.rys("mniej", "tlo1", dict(we=tl)); K.rys("kuw", "tlo0", dict(we="tlo1", gleb=tc), promien_px=max(2, round(5 * K.w / 1080 * s["pedzel"])))
    K.rys("oczy", "oczy", dict(gA="pA", gC="pC", gE="pE", dane=dane))
    K.rys("postac", "cel", dict(gA="pA2", gB="pB", gC="pC", gD="pD", gE="pE2", dane=dane, **cie))
    K.rys("brzeg", "brz", dict(gA="pA2", gB="pB", gC="pC", gE="pE2", dane=dane, swiat="swi")); K.rys("czysc", "brz2", dict(brzeg="brz")); K.rys("kreska", "kre", dict(brzeg="brz2", kolor="kol"))
    K.rys("sklad", "zl", dict(tlo="tlo0", kolor="kol", kreska="kre", maska="mas", swiat="swi", tloC=tc))
    if cm:
        cm.ekran2(K); cm.kreska(K, f, dane, tc)
    pg, czer = S.pogoda, []
    if pg:
        pg.kaluze(K, f)
    prz = [(np.dot(Sr[j] - P, -R[:, 2]), int(i[j])) for j in np.nonzero(D[i, 4, 3] < .995)[0]]
    if pg:
        prz, czer = pg.podziel(prz, f)

    def szklo(prz):
        st.blend_set("ALPHA_PREMULT")
        for _, j in sorted(prz, reverse=True):
            g, od, ile = S.zakres[j]; p = K.p["szklo"]
            with K.f["zl"].bind():
                p.bind(); p.uniform_block("u", K.ubo); p.uniform_int("tryb", 1)
                for n, x in dict(dane=dane, obrazy=S.obrazy, tloC=K.t[tc], gC=K.t["pC"]).items():
                    p.uniform_sampler(n, x)
                S.partie[g].draw_range(p, elem_start=od, elem_count=ile)
        st.blend_set("NONE")
    if prz:
        szklo(prz)
    if pg:
        pg.pada(K, f); pg.szary(K, f)
        if czer:
            szklo(czer)
        pg.obiektyw(K, f)
    for a, b in (("zk", "ok"), ("zs", "os"), ("zm", "om")):
        K.rys("mniej", b, dict(we=a))
    we = "os"
    for k in range(1, 5):
        r_ = (float(K.w // 2 ** k), float(K.h // 2 ** k)); K.rys("rozmyj", "p%da" % k, dict(we=we), kier=(1., 0.), skala_wy=r_); K.rys("rozmyj", "p%d" % k, dict(we="p%da" % k), kier=(0., 1.), skala_wy=r_); we = "p%d" % k
    r_ = (float(K.W // 16), float(K.H // 16)); K.rys("rozmyj", "o3a", dict(we="ok"), kier=(3., 0.), skala_wy=r_); K.rys("rozmyj", "o3", dict(we="o3a"), kier=(0., 1.), skala_wy=r_)
    if s["promienie"] > 0:
        K.rys("prom", "prom", dict(we="tlo0"), skala_wy=(float(K.W // 8), float(K.H // 8)))
    K.rys("koniec", "wy", dict(obraz="ok", maska="om", p1="p1", p2="p2", p3="p3", p4="p4", o3="o3", prom="prom"))
    w = []
    for k in range(2):
        with K.f["wy"].bind():
            K.f["wy"].read_color(0, 0, K.w, K.h, 4, k, "UBYTE", data=K.buf[k])
        w.append(np.frombuffer(K.buf[k], np.uint8).reshape(K.h, K.w, 4)[::-1, :, :3].copy())
    return w


def main():
    z = json.load(open(sys.argv[sys.argv.index("--") + 1], encoding="utf-8"))
    t0 = time.time(); K = Karta(z["szer"], z["wys"]); print("KARTA %s, %.1f s" % (gpu.platform.renderer_get(), time.time() - t0), flush=True)
    wat = [threading.Thread(target=pisarz, daemon=True) for _ in range(2)]
    for w in wat:
        w.start()
    for sc in z["sceny"]:
        S = Scena(sc); os.makedirs(sc["wy"], exist_ok=True); t0 = time.time()
        for f in sc["klatki"]:
            a, b = klatka(K, S, f)
            KOL.put((os.path.join(sc["wy"], "%04d.png" % f), a)); KOL.put((os.path.join(sc["wy"], "%04d_m.png" % f), b))
        KOL.join(); n = len(sc["klatki"]); print("KLATKI %s: %d w %.1f s (%.2f s na klatkę)" % (sc["id"], n, time.time() - t0, (time.time() - t0) / max(1, n)), flush=True)
        if BLEDY:
            print("BLAD zapisu", BLEDY[:3]); break
        del S
    for _ in wat:
        KOL.put(None)
    for w in wat:
        w.join(20)
    sys.stdout.flush(); os._exit(1 if BLEDY else 0)


if __name__ == "__main__":
    try:
        main()
    except Exception:  # noqa: BLE001
        import traceback
        traceback.print_exc(); sys.stdout.flush(); sys.stderr.flush(); os._exit(2)
