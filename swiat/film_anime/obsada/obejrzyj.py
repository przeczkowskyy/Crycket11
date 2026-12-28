# -*- coding: utf-8 -*-
"""Podgląd obsady filmu anime poza Studio i bez Blendera: modele buduje prawdziwy kod gry (Siatka.luau), a obraz liczy światło i kreskę tak jak obrobka.py w dzień (dwa–trzy tony, cień rzucany, obwódka, linie na brzegach i załamaniach).
PYTHONUTF8=1 python -B swiat/film_anime/obsada/obejrzyj.py <wynik.jpg> <kto> … [--widok 34] [--roz 460x460] [--kol 0] [--kot] [--gra] [--tlo 9FB4E8] [--slonce 0.5,0.8,-0.6] </dev/null
  kto: <id>[:mina][:Kość=pochyl,w_bok,na_ramie;Kość=…][:-Szalik,-Kokarda][:+Sweter]   np. pisklak:zaciecie:SkrzL1=0,0,-120;Szczeka=-35,0,0:-Szalik
       obroty w stopniach jak CFrame.Angles(x, y, z) w stawie kości; Kość*sx,sy,sz skaluje ją (rozciąganie); bez miny: pierwsza z listy
       kot: nasz kotek; buzia_kota:<nakładka>: kotek z nakładką na pyszczku; sweter_kota: kotek w swetrze (odcinek 2); koszulka_kota, koszulka_kota_biala: kotek w koszulce (odcinek 3); id z gry (pingwin, goryl …) z przedrostkiem gra_: gra_pingwin
  --widok: przod, 34 (z lewej patrzącego), 34p, bok (od +X), bokp, tyl, tyl34, gora, dol, twarz, twarz34, twarzbok, oczy, albo kąt/wysokość/część (np. 20/-10/Glowa); kilka po przecinku = kolumny
  Obrót może mieć sześć liczb (trzy ostatnie to przesunięcie w studach). Bez kotka model czyta się prosto z pliku; --luau: jednak przez kod gry.
  --kot: obok stoi kotek dla skali; --gra: światło jak w grze, bez kreski; --kol: ile obrazów w wierszu (0: jeden wiersz na postać)"""
import math, os, re, sys, tempfile
import numpy as np
from PIL import Image, ImageDraw
TU = os.path.dirname(os.path.abspath(__file__))
KOR = os.path.dirname(os.path.dirname(os.path.dirname(TU)))
sys.path[:0] = [TU, os.path.join(KOR, "narzedzia", "podglad")]
os.environ.setdefault("NUMBA_CACHE_DIR", os.path.join(tempfile.gettempdir(), "c11_numba"))
import podglad as P, podglad_kapsuly as K  # noqa: E402
try:
    from numba import njit
except ImportError:
    njit = lambda *a, **k: (lambda f: f)
sys.stdout.reconfigure(encoding="utf-8")
WIDOKI = {"przod": (0, 4, ""), "34": (-32, 12, ""), "34p": (32, 12, ""), "bok": (-90, 5, ""), "bokp": (90, 5, ""), "tyl": (180, 8, ""), "tyl34": (145, 14, ""), "gora": (-25, 55, ""), "dol": (-20, -28, ""),
          "twarz": (0, 2, "Glowa"), "twarz34": (-35, 8, "Glowa"), "twarzbok": (-80, 5, "Glowa"), "oczy": (0, 0, "Mina")}
KOD = '''
local Zw, Siatka, Postac = require(wezel("RS/Crycket/Zwierzaki")), require(wezel("RS/Crycket/Zwierzaki/Siatka")), require(wezel("RS/Crycket/Postac"))
local V3, KAT, rad = Vector3.new, CFrame.Angles, math.rad
local function kotek(dom, x)
	local kot = Postac.nowa(require(wezel("RS/DaneKota")), dom, true)
	kot:ustaw(CFrame.new(x, 0, 0), { t = 1, dt = 0.1 })
	kot.cien.Parent = nil
	for _, o in kot.oczy do for _, p in { o.lid, o.a, o.b } do if p.Transparency > 0.9 then p.Parent = nil end end end
	return kot
end
local function aktor(dom, q, korzen, skala)
	local d = Zw.dane(q.id)
	local st, cf, sk, mina = {}, {}, {}, q.mina
	for _, k in d.kosci do
		st[k[1]] = V3(k[3], k[4], k[5]) * skala
		if not mina and string.sub(k[1], 1, 5) == "Mina_" then mina = string.sub(k[1], 6) end
	end
	for _, k in d.kosci do
		local n, r = k[1], k[2]
		local o = q.obr[n]
		sk[n] = q.skl[n] or V3(1, 1, 1)
		if r ~= "" then sk[n] *= sk[r] end
		cf[n] = (if r == "" then korzen * CFrame.new(st[n]) else cf[r] * CFrame.new((st[n] - st[r]) * sk[r])) * (if o then KAT(rad(o[1]), rad(o[2]), rad(o[3])) else CFrame.identity)
	end
	for _, x in Siatka.wzor(d, "zwykly") do
		local n = x.kosc
		local kryj = false
		for _, u in q.ukryte or {} do if string.sub(n, 1, #u) == u then kryj = true end end
		for _, u in q.wid or {} do if string.sub(n, 1, #u) == u then kryj = false end end
		if kryj or q.bez[n] or (string.sub(n, 1, 5) == "Mina_" and n ~= "Mina_" .. (mina or "")) or (q.tylko and n ~= q.tylko and not (q.tylko == "sen" and n == "babelek")) then continue end
		local m = x.m:Clone()
		m.Name, m.Size, m.CFrame, m.Parent = n, m.Size * sk[n] * skala, cf[n], dom
		if n == "Szyba" then m.Transparency = 0.7 end
	end
	return d
end
for nr, q in { %s } do
	local dom = nowy("Folder")
	if q.id == "kot" then kotek(dom, 0)
	elseif q.id == "buzia_kota" then
		local kot = kotek(dom, 0)
		aktor(dom, { id = q.id, obr = q.obr, skl = q.skl, bez = q.bez, tylko = q.mina }, kot.R.Head, Postac.SKALA)
	elseif string.find(q.id, "^sweter_kota") or string.find(q.id, "^koszulka_kota") then -- nakładka na tułów: kości nazywają się jak u kotka
		local kot = kotek(dom, 0)
		for _, x in Siatka.wzor(Zw.dane(q.id), "zwykly") do
			local m = x.m:Clone()
			m.Name, m.Size, m.CFrame, m.Parent = x.kosc, m.Size * Postac.SKALA, kot.R[x.kosc], dom
		end
	else
		local d = aktor(dom, q, CFrame.identity, 1)
		if %s then kotek(dom, -(d.r / 0.8 + 2.2)) end
	end
	local w = {}
	for _, p in dom:GetDescendants() do if (p._klasa == "MeshPart" or p._klasa == "Part") and p.Transparency < 0.985 then table.insert(w, p.Name) end end
	print("N|" .. table.concat(w, ","))
	zrzut({ dom }, nr, CFrame.new(), 30)
end
'''


UKRYTE = {"pajeczyca": ("Sweter", "Drut", "Oko", "Koszulka", "PowiekiSince"), "urzednik": ("Usmiech", "Galaktyka", "Koszulka"), "urzednik_kosmos": ("Usmiech", "Koszulka"), "formularz": ("Odrzucone", "Przyjete"), "pieczatka": ("StopkaZ",),
          "kos_leniwiec": ("DiodaTarcza", "OkoPow"),
          "kos_tytan": ("DiodaWysilek", "DiodaIksy"), "kos_pudla": ("DiodaWysilek", "DiodaIksy"),
          "kos_jednorozec": ("DiodaRog",), "kos_meduza": ("Szczeka",), "kos_robopies": ("DiodaUsta_usmiech", "DiodaUsta_mowi", "DiodaUsta_krzyczy"),
          "kos_ufoludek": ("Usta_dziubek", "Usta_krzywe", "Szczeka", "Policzek", "Warga", "DiodaDziura", "DiodaWir"),
          "kos_smok": ("Koszulka", "DiodaIskra", "BlaskIskry", "Megafon", "Usta_usmiech", "Usta_smutek", "Usta_drzy", "Usta_prosto"),
          **{k: ("Koszulka",) for k in ("pisklak", "mama", "tata", "goryl", "golab")}}  # przedrostki kości, które w filmie widać dopiero po o.widac; tu pokazuje je +Sweter,+DrutP2


def lua(x):
    c = x.split(":")
    q = dict(id=c[0], mina="", obr="", skl="", bez="")
    ukryte, bez = list(UKRYTE.get(c[0], ())) + (["Sweter"] if c[0] not in UKRYTE else []), []
    for s in c[1:]:
        if s.startswith("-"):
            bez += [n.strip().lstrip("-") for n in s.split(",")]
        elif s.startswith("+"):
            q["wid"] = q.get("wid", []) + [n.strip().lstrip("+") for n in s.split(",")]
        elif "=" in s or "*" in s:
            for w in filter(None, s.split(";")):
                n, zn, v = re.match(r"(\w+)([=*])(.*)", w).groups()
                if zn == "=":
                    q["obr"] += "%s = { %s }, " % (n, v)
                else:
                    q["skl"] += "%s = V3(%s), " % (n, v)
        elif s:
            q["mina"] = s
    lista = lambda w: ", ".join('"%s"' % n for n in w)
    return '{ id = "%s", mina = %s, obr = { %s }, skl = { %s }, bez = { %s }, ukryte = { %s }, wid = { %s } }' % (q["id"].replace("gra_", ""), '"%s"' % q["mina"] if q["mina"] else "nil", q["obr"], q["skl"], ", ".join('["%s"] = true' % n for n in bez), lista(ukryte), lista(q.get("wid", [])))


liczby = lambda s, t=float: np.array(s.split(), t)
BRYLY = {}


def bryly():
    v = np.array([(x, y, z) for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)])
    t = []
    for a, b, c, d in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)):
        t += [(a, b, c), (a, c, d)]
    BRYLY["blok"] = v, np.array(t)
    n = 24
    v = np.array([(x, math.cos(i / n * math.tau) / 2, math.sin(i / n * math.tau) / 2) for i in range(n) for x in (-.5, .5)] + [(-.5, 0, 0), (.5, 0, 0)])
    t = []
    for i in range(n):
        j = (i + 1) % n
        t += [(2 * i, 2 * i + 1, 2 * j + 1), (2 * i, 2 * j + 1, 2 * j), (2 * n, 2 * j, 2 * i), (2 * n + 1, 2 * i + 1, 2 * j + 1)]
    BRYLY["walec"] = BRYLY["kula"] = v, np.array(t)


def gladkie(w, t, prog=.62):  # normalne naroży jak w obraz_blender.py: średnia ścian wokół punktu, które leżą prawie w tej samej płaszczyźnie
    n = np.cross(w[t[:, 1]] - w[t[:, 0]], w[t[:, 2]] - w[t[:, 0]])
    nj = n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    q = np.unique(np.round(w * 512).astype(np.int64), axis=0, return_inverse=True)[1].reshape(-1)[t].reshape(-1)
    ile = len(q); sc = np.repeat(np.arange(len(t)), 3)
    kol = np.argsort(q, kind="stable"); od = np.searchsorted(q[kol], q, "left"); do = np.searchsorted(q[kol], q, "right")
    wal = np.minimum(do - od, 40); wy = np.zeros((ile, 3))
    for k in range(int(wal.max()) if ile else 0):
        m = np.nonzero(wal > k)[0]; s = sc[kol[od[m] + k]]
        z = (nj[s] * nj[sc[m]]).sum(1) > prog
        wy[m[z]] += n[s[z]]
    d = np.linalg.norm(wy, axis=1, keepdims=True)
    return np.where(d > 1e-12, wy / np.maximum(d, 1e-12), nj[sc]).reshape(-1, 3, 3)


def wczytaj(plik):  # → lista scen; scena: tablice trójkątów (punkty świata, normalne naroży, barwa, część, neon, krycie) i nazwy części
    M, G, sceny, naz = {}, {}, [], None
    for l in open(plik, encoding="utf-8"):
        s = l.rstrip("\n").split("|")
        if s[0] == "M" and len(s) > 5:
            M[s[1]] = liczby(s[2]), liczby(s[3]).reshape(-1, 3), liczby(s[4], int).reshape(-1, 6), liczby(s[5]).reshape(-1, 4)
        elif s[0] == "N":
            naz = s[1].split(",")
        elif s[0] == "F":
            sc = dict(T=[], K=[], cz=[], neon=[], kr=[], N=[], G=[], naz=naz); i = 0
        elif s[0] == "P":
            roz, cf, kol = liczby(s[2]), liczby(s[3]), liczby(s[4])
            R = cf[3:].reshape(3, 3)
            if s[1] in M:
                r0, w, t, k = M[s[1]]
                w = w * (roz / np.where(r0 < 1e-9, 1, r0))
                t, C = t[:, :3], k[t[:, 3], :3] * (1 if len(s) > 7 and s[7] else kol[:3])
            else:
                w, t = BRYLY[s[1]]
                w, C = w * roz, np.tile(kol[:3], (len(t), 1))
            T, n = w[t], gladkie(w, t)
            sr, po = (w.min(0) + w.max(0)) / 2, np.maximum(np.ptp(w, axis=0) / 2, 1e-4)
            e = (T - sr) / po ** 2; e /= np.maximum(np.linalg.norm(e, axis=2, keepdims=True), 1e-9)
            g = n + e; g /= np.maximum(np.linalg.norm(g, axis=2, keepdims=True), 1e-9)
            for q, x in (("T", T @ R.T + cf[:3]), ("K", C), ("N", n @ R.T), ("G", g @ R.T), ("cz", np.full(len(T), i)), ("neon", np.full(len(T), s[5] == "1")), ("kr", np.full(len(T), 1 - kol[3]))):
                sc[q].append(x)
            i += 1
        elif s[0] == "E":
            for k in ("T", "K", "N", "G", "cz", "neon", "kr"):
                sc[k] = np.concatenate(sc[k])
            sceny.append(sc)
        elif l.strip():
            print(l.rstrip()[:300])
    return sceny


@njit(cache=True)
def rastr(X, W, H, zb, idb, lico, ub, vb):
    """X: trójkąty × 3 × (x ekranu, y ekranu, 1/z). Zapisuje 1/z, numer trójkąta i dwie współrzędne w trójkącie."""
    for n in range(X.shape[0]):
        ax, ay, az, bx, by, bz, cx, cy, cz = X[n, 0, 0], X[n, 0, 1], X[n, 0, 2], X[n, 1, 0], X[n, 1, 1], X[n, 1, 2], X[n, 2, 0], X[n, 2, 1], X[n, 2, 2]
        if az <= 0 or bz <= 0 or cz <= 0:
            continue
        ar = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
        if abs(ar) < 1e-9 or (lico and ar > 0):
            continue
        x0, x1 = max(0, int(math.ceil(min(ax, bx, cx) - .5))), min(W - 1, int(math.floor(max(ax, bx, cx) - .5)))
        y0, y1 = max(0, int(math.ceil(min(ay, by, cy) - .5))), min(H - 1, int(math.floor(max(ay, by, cy) - .5)))
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                u = ((bx - x - .5) * (cy - y - .5) - (by - y - .5) * (cx - x - .5)) / ar
                v = ((cx - x - .5) * (ay - y - .5) - (cy - y - .5) * (ax - x - .5)) / ar
                w = 1 - u - v
                if u < -1e-7 or v < -1e-7 or w < -1e-7:
                    continue
                z = u * az + v * bz + w * cz
                if z > zb[y, x]:
                    zb[y, x] = z
                    idb[y, x] = n
                    ub[y, x] = u * az / z
                    vb[y, x] = v * bz / z


def sasiad(a, dy, dx, brak):  # tablica przesunięta: wartość sąsiada (y + dy, x + dx), poza kadrem `brak`
    w = np.full_like(a, brak)
    H, W = a.shape[:2]
    w[max(0, -dy):H - max(0, dy), max(0, -dx):W - max(0, dx)] = a[max(0, dy):H - max(0, -dy), max(0, dx):W - max(0, -dx)]
    return w


TWARZ = ("Oko", "Oczy", "Mina", "Brew", "Zren", "Blik", "Powiek", "Buzia")  # tych części obrobka.py prawie nie cieniuje


def rysuj(sc, kat, wys, co, roz, gra=False, tlo="9FB4E8", slonce=(.5, .8, -.6), sup=3, granice=None):
    W, H = roz[0] * sup, roz[1] * sup
    T, C, cz = sc["T"], sc["K"], sc["cz"]
    naz = np.array(sc["naz"])
    wyb = np.array([any(n.startswith(q) for q in co.split("+")) for n in naz]) if co else np.ones(len(naz), bool)
    q = T[wyb[cz]].reshape(-1, 3) if granice is None else np.array(granice, float)
    a, h = math.radians(kat), math.radians(wys)
    wprzod = -np.array([math.sin(a) * math.cos(h), math.sin(h), -math.cos(a) * math.cos(h)])
    prawo = np.cross(wprzod, [0, 1, 0]); prawo /= np.linalg.norm(prawo)
    gora = np.cross(prawo, wprzod)
    B = np.array([prawo, gora, wprzod])
    e = q @ B.T
    sr = (e.min(0) + e.max(0)) / 2
    fov = math.radians(26)
    pol = max(np.ptp(e[:, 1]), np.ptp(e[:, 0]) * H / W) / 2 * 1.12
    od = pol / math.tan(fov / 2) + np.ptp(e[:, 2]) / 2
    oko = B.T @ np.array([sr[0], sr[1], sr[2] - od])
    foc = H / 2 / math.tan(fov / 2)
    skala = sup * .45 * roz[1] / 460  # ile naszych pikseli to jeden piksel filmu 1080 × 1920

    def rzut(T):
        v = (T - oko) @ B.T
        z = v[..., 2]
        iz = np.where(z > .05, 1 / np.maximum(z, .05), -1)
        return np.stack([W / 2 + v[..., 0] * iz * foc, H / 2 - v[..., 1] * iz * foc, iz], -1)
    X = rzut(T)
    pelne = sc["kr"] > .98
    zb, idb, ub, vb = np.zeros((H, W)), np.full((H, W), -1), np.zeros((H, W)), np.zeros((H, W))
    nr = np.flatnonzero(pelne)
    rastr(X[nr], W, H, zb, idb, True, ub, vb)
    idb = np.where(idb >= 0, nr[np.maximum(idb, 0)], -1)
    s0 = np.array(slonce, float); s0 /= np.linalg.norm(s0)  # słońce z lewej u góry patrzącego; za kamerą idzie tylko trochę
    ob = math.radians(kat) * .75
    S = np.array([s0[0] * math.cos(ob) - s0[2] * math.sin(ob), s0[1], s0[0] * math.sin(ob) + s0[2] * math.cos(ob)])
    jest = idb >= 0
    i = np.maximum(idb, 0)
    yy, xx = np.mgrid[0:H, 0:W]
    z = 1 / np.maximum(zb, 1e-9)
    kie = np.stack([(xx + .5 - W / 2) / foc, -(yy + .5 - H / 2) / foc, np.ones((H, W))], -1) @ B
    Pw = oko + kie * z[..., None]
    img = np.zeros((H, W, 3)) + np.array([int(tlo[j:j + 2], 16) / 255 for j in (0, 2, 4)])
    wag = np.stack([ub, vb, 1 - ub - vb], -1)
    srednia = lambda A: (lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9))((A[i] * wag[..., None]).sum(-2))
    n, g = srednia(sc["N"]), srednia(sc["G"])
    kol = C[i]
    neon = sc["neon"][i]
    gl = np.array([q.startswith(TWARZ) or q in ("krzyk", "zeby", "miau", "sen", "babelek") for q in naz])[cz][i] & jest
    if gra:
        L = .65 + .29 * np.clip(n @ np.array([.25, .68, .68]) / .993, 0, 1)
        L = np.where(neon, 1.1, L)[..., None] * kol
        l = L @ np.array([.3, .59, .11])
        img = np.where(jest[..., None], l[..., None] + (L - l[..., None]) * 1.25, img)
    else:  # jak FS_POSTAC w obrobka.py, zestaw dzienny
        sp = np.cross(S, [0, 1, 0]); sp /= np.linalg.norm(sp); sg = np.cross(sp, S)
        BS = np.array([sp, sg, S])
        v = T[pelne] @ BS.T
        lo, hi = v.reshape(-1, 3).min(0), v.reshape(-1, 3).max(0)
        MB = 1800
        sk = MB / max(hi[0] - lo[0], hi[1] - lo[1])
        zs, ids, _u, _v = np.zeros((MB + 10, MB + 10)), np.full((MB + 10, MB + 10), -1), np.zeros((MB + 10, MB + 10)), np.zeros((MB + 10, MB + 10))
        rastr(np.stack([(v[..., 0] - lo[0]) * sk + 4, (v[..., 1] - lo[1]) * sk + 4, v[..., 2] - lo[2] + 1], -1), MB + 10, MB + 10, zs, ids, False, _u, _v)
        pp = (Pw + n * .02)[jest] @ BS.T
        px = np.clip(((pp[:, :2] - lo[:2]) * sk + 4).astype(int), 0, MB + 9)
        swiatlo = np.ones((H, W), bool)
        swiatlo[jest] = zs[px[:, 1], px[:, 0]] - 1 + lo[2] <= pp[:, 2] + .05
        krok = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1)
        nl = g @ S
        l1, l2 = krok(.108, .132, nl) * swiatlo, krok(-.432, -.408, nl)
        l1, l2 = np.where(gl, np.maximum(l1, .55), l1)[..., None], np.where(gl, 1, l2)[..., None]

        def nasyc(c):
            l = (c @ np.array([.3, .59, .11]))[..., None]
            return np.clip(l + (c - l) * 1.15, 0, 1)
        KL = np.array([1.04, 1.02, .98])
        c = nasyc(kol * (.44, .38, .72)) * (1 - l2) + nasyc(kol * (.66, .60, .88)) * l2
        c = c * (1 - l1) + kol * KL * l1
        V = -kie / np.linalg.norm(kie, axis=-1, keepdims=True)
        Hh = S + V; Hh /= np.linalg.norm(Hh, axis=-1, keepdims=True)
        bl = (krok(.955, .962, (g * Hh).sum(-1)) * ~gl)[..., None] * l1 * .55
        c = c * (1 - bl) + np.minimum(1, kol * .55 + .52) * KL * bl
        ob = np.zeros((H, W))
        for k in range(3):
            r = 7 * skala * (1 - .16 * k)
            ob += ~sasiad(jest, -round(.6 * r), -round(.8 * r), False) / 3
        ob *= krok(-.35, .05, g @ (prawo * -.8 + gora * .6)) * ~gl * .85
        c = c * (1 - ob[..., None]) + np.minimum(1, np.array([1, .97, .88]) * (.55 + .6 * kol) + .1) * ob[..., None]
        c = np.where(neon[..., None], kol * .78 + .22 * krok(.35, .9, kol @ np.array([.3, .59, .11]))[..., None], c)
        img = np.where(jest[..., None], np.clip(c, 0, 1), img)
    if not gra:  # kreska: brzegi jak w FS_BRZEG, pędzel jak w FS_KRESKA
        D, cs = np.where(jest, z, 1e6), np.where(jest, cz[i], -1)
        prog = .10 + z / foc * 14 * skala
        E = np.zeros((H, W))
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            Dq, cq, nq, gq = sasiad(D, dy, dx, 1e6), sasiad(cs, dy, dx, -1), sasiad(n, dy, dx, 0), sasiad(gl, dy, dx, False)
            kn = (n * nq).sum(-1)
            ta = (cq == cs) & (np.abs(Dq - D) < prog * .5)
            w = np.where(cq < 0, 1.0, np.where(ta, np.where(kn < .55, .34, 0), np.where(Dq > D + prog, .62, np.where((cq != cs) & (Dq >= D) & ((kn < .80) | gl | gq), .36, 0))))
            E = np.maximum(E, np.where(jest, w, 0))
        E = np.where(neon, E * .55, E)
        from scipy.ndimage import distance_transform_edt as edt
        KR = np.zeros((H, W))
        for sila in np.unique(np.round(E[E > 0], 3)):
            d = edt(np.abs(E - sila) > 1e-3)
            KR = np.maximum(KR, np.clip(4.4 * skala * .5 * sila * .97 + .5 - d, 0, 1) * min(1, sila / .3))
        img = img * (1 - KR[..., None]) + (np.array([.09, .08, .22]) * .7 + img * img * .55 * .3) * KR[..., None]
    if (~pelne).any():  # szkło na wierzchu: jaśniejszy brzeg i dwa skośne odblaski
        nr = np.flatnonzero(~pelne)
        z2, id2 = zb.copy(), np.full((H, W), -1)
        rastr(X[nr], W, H, z2, id2, True, ub, vb)
        m = id2 >= 0
        i = nr[np.maximum(id2, 0)]
        wag = np.stack([ub, vb, 1 - ub - vb], -1)
        V = -kie / np.linalg.norm(kie, axis=-1, keepdims=True)
        krok = lambda a, b, x: np.clip((x - a) / (b - a), 0, 1)
        f = 1 - np.abs((srednia(sc["G"]) * V).sum(-1))
        pas = ((xx + (H - yy) * .55) / W * 5.2 * W / 1080 / skala * 1.0 + srednia(sc["N"]) @ prawo * .8) % 1
        odb = ((pas > .11) & (pas < .29)) * 1.0 + ((pas > .37) & (pas < .41))
        br = krok(.62, .66, f)
        if gra:
            odb, br = odb * 0, br * 0
        al = np.clip(sc["kr"][i] * .55 + odb * .34 + br * .55, 0, .92)[..., None] * m[..., None]
        q = np.maximum(odb * .8, br * .75)[..., None]
        img = img * (1 - al) + (C[i] * (1 - q) + q) * al
    img = img.reshape(H // sup, sup, W // sup, sup, 3).mean((1, 3))
    return Image.fromarray((np.clip(img, 0, 1) * 255 + .5).astype(np.uint8))


DANE_GRY = os.path.join(KOR, "zrodla", "wspolne", "Zwierzaki", "Dane")
PAMIEC = {}


def odcinki():
    """foldery obsady kolejnych odcinków, najnowszy pierwszy: ODC=3 → [odc3/obsada, odc2/obsada]; OBSADA_PROBA=<folder>: modele na próbę przed wszystkimi"""
    return ([os.environ["OBSADA_PROBA"]] if os.environ.get("OBSADA_PROBA") else []) + [k for k in (os.path.join(os.path.dirname(TU), "odc%d" % n, "obsada") for n in range(int(os.environ.get("ODC", "1")), 1, -1)) if os.path.isdir(k)]


def dane(id_, gra=False):
    """model prosto z pliku .luau, bez uruchamiania kodu gry: → (kości [(nazwa, rodzic, staw)], siatki [(kość, neon, wierzchołki, trójkąty, barwy, normalne, normalne do cieniowania)])"""
    if (id_, gra) in PAMIEC:
        return PAMIEC[id_, gra]
    odc = odcinki()
    plik = next(p for p in (os.path.join(k, id_ + ".luau") for k in ([DANE_GRY] if gra else [*odc, TU, DANE_GRY])) if os.path.exists(p))
    s = open(plik, encoding="utf-8").read()
    zakres = float(re.search(r"zakres = ([\d.e+-]+)", s)[1])
    kosci = [(m[1], m[2], np.array([float(m[i]) for i in (3, 4, 5)])) for m in re.finditer(r'\{ "(\w+)", "(\w*)", ([-\d.e]+), ([-\d.e]+), ([-\d.e]+) \}', s)]
    cyfry = lambda x: (lambda c: np.where(c == 125, 58, c - 35))(np.frombuffer(x.encode("latin-1"), np.uint8).astype(int))
    siatki = []
    for m in re.finditer(r'\{ kosc = "(\w+)", (.*?)v = \[\[(.*?)\]\], t = \[\[(.*?)\]\]', s, re.S):
        c, q = cyfry(m[3]).reshape(-1, 12), cyfry(m[4]).reshape(-1, 6)
        w, tr = (c[:, 0:6:2] * 90 + c[:, 1:6:2]) * (2 * zakres / 8099) - zakres, q[:, ::2] * 90 + q[:, 1::2]
        n = gladkie(w, tr); sr, po = (w.min(0) + w.max(0)) / 2, np.maximum(np.ptp(w, axis=0) / 2, 1e-4)
        e = (w[tr] - sr) / po ** 2; e /= np.maximum(np.linalg.norm(e, axis=2, keepdims=True), 1e-9)
        g = n + e; g /= np.maximum(np.linalg.norm(g, axis=2, keepdims=True), 1e-9)
        siatki.append((m[1], "neon = true" in m[2], w, tr, c[tr[:, 0], 9:] / 89, n, g))
    PAMIEC[id_, gra] = kosci, siatki
    return kosci, siatki


def kat3(x, y, z):  # CFrame.Angles(x, y, z), stopnie
    a, b, c = map(math.radians, (x, y, z))
    X = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
    Y = np.array([[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]])
    return X @ Y @ np.array([[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]])


def sceny_wprost(kto):  # jak sceny(), ale bez uruchamiania kodu gry (nie umie kotka)
    wynik = []
    for x in kto:
        c = x.split(":")
        gra = c[0].startswith("gra_"); id_ = c[0].replace("gra_", "")
        kosci, siatki = dane(id_, gra)
        ukryte, wid, bez, obr, skl, mina = UKRYTE.get(id_, ("Sweter",)), [], set(), {}, {}, None
        for s in c[1:]:
            if s.startswith("-"):
                bez |= {n.strip().lstrip("-") for n in s.split(",")}
            elif s.startswith("+"):
                wid += [n.strip().lstrip("+") for n in s.split(",")]
            elif "=" in s or "*" in s:
                for w in filter(None, s.split(";")):
                    n, zn, v = re.match(r"(\w+)([=*])(.*)", w).groups()
                    (obr if zn == "=" else skl)[n] = [float(q) for q in v.split(",")]
            elif s:
                mina = s
        mina = mina or next((k[0][5:] for k in kosci if k[0].startswith("Mina_")), None)
        W, st = {}, {k: s for k, _, s in kosci}
        for n, r, s in kosci:
            q = (obr.get(n, [0, 0, 0]) + [0, 0, 0])[:6]
            sk = np.array(skl.get(n, (1, 1, 1)), float)
            R, p, sr = W[r] if r else (np.eye(3), np.zeros(3), np.ones(3))
            W[n] = R @ kat3(*q[:3]), p + R @ ((s - (st[r] if r else 0)) * sr + np.array(q[3:])), sr * sk
        sc = dict(T=[], K=[], cz=[], neon=[], kr=[], N=[], G=[], naz=[])
        for n, neon, w, tr, kol, no, g in siatki:
            if n in bez or n.startswith("Mina_") and n != "Mina_%s" % mina or n.startswith(tuple(ukryte)) and not n.startswith(tuple(wid) or ("?",)):
                continue
            R, p, sk = W[n]
            i = len(sc["naz"]); sc["naz"].append(n)
            for q, v in (("T", (w * sk)[tr] @ R.T + p), ("K", kol), ("N", no @ R.T), ("G", g @ R.T), ("cz", np.full(len(tr), i)), ("neon", np.full(len(tr), neon)), ("kr", np.full(len(tr), .3 if n == "Szyba" else 1.0))):
                sc[q].append(v)
        for k in ("T", "K", "N", "G", "cz", "neon", "kr"):
            sc[k] = np.concatenate(sc[k])
        wynik.append(sc)
    return wynik


def sceny(kto, kot=False, podmien=None):
    if not kot and not podmien and not any(x.split(":")[0] in ("kot", "buzia_kota", "sweter_kota", "koszulka_kota", "koszulka_kota_biala") for x in kto) and "--luau" not in sys.argv:
        return sceny_wprost(kto)
    tmp = tempfile.mkdtemp(prefix="c11_obsada_")
    odc = odcinki()[::-1]  # ODC=2: także postacie tego odcinka
    pod = {"RS/Crycket/Zwierzaki/Dane/" + f[:-5]: os.path.join(k, f) for k in [TU, *odc] for f in os.listdir(k) if f.endswith(".luau")}
    for x in kto:  # model z gry: bez podmiany
        if x.startswith("gra_"):
            pod.pop("RS/Crycket/Zwierzaki/Dane/" + x.split(":")[0][4:], None)
    pod.update(podmien or {})
    p, d = os.path.join(tmp, "g.luau"), os.path.join(tmp, "g.txt")
    open(p, "w", encoding="utf-8", newline="\n").write(K.sklej(KOD % (", ".join(map(lua, kto)), "true" if kot else "false"), podmien=pod))
    b = P.luau(p, d)
    if b:
        print("BLAD (%s)" % p, b[:2500])
    bryly()
    w = wczytaj(d)
    if not b:
        os.remove(p); os.remove(d); os.rmdir(tmp)
    return w


def main():
    a = sys.argv[1:]
    op = {"--widok": "34", "--roz": "460x460", "--kol": "0", "--tlo": "9FB4E8", "--slonce": "0.5,0.8,-0.6"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    kot, gra = "--kot" in a, "--gra" in a
    a = [x for x in a if x not in ("--kot", "--gra", "--luau")]
    if len(a) < 2:
        sys.exit(__doc__)
    roz = tuple(map(int, op["--roz"].split("x")))
    wid = []
    for w in op["--widok"].split(","):
        if w in WIDOKI:
            wid.append(WIDOKI[w])
        else:
            c = w.split("/")
            wid.append((float(c[0]), float(c[1]), c[2] if len(c) > 2 else ""))
    sc = sceny(a[1:], kot)
    ob = []
    for x, s in zip(a[1:], sc):
        for k, h, co in wid:
            if x.split(":")[0] in ("kot", "buzia_kota") and co in ("Glowa", "Mina"):
                im = rysuj(s, k, h, "", roz, gra, op["--tlo"], tuple(map(float, op["--slonce"].split(","))), granice=[(-1.6, 2.9, -1.4), (1.6, 6.2, 1.4)] if co == "Glowa" else [(-1.2, 2.9, -1.4), (1.2, 5.2, -1.2)])
            else:
                im = rysuj(s, k, h, co, roz, gra, op["--tlo"], tuple(map(float, op["--slonce"].split(","))))
            ImageDraw.Draw(im).text((6, roz[1] - 15), "%s  %d tr." % (x[:70], len(s["T"])), fill="white", stroke_width=1, stroke_fill="black")
            ob.append(im)
    kol = int(op["--kol"]) or len(wid)
    A = Image.new("RGB", (roz[0] * min(kol, len(ob)), roz[1] * ((len(ob) + kol - 1) // kol)))
    for i, im in enumerate(ob):
        A.paste(im, (i % kol * roz[0], i // kol * roz[1]))
    A.save(os.path.abspath(a[0]), quality=93)
    print("→", os.path.abspath(a[0]), A.size)


if __name__ == "__main__":
    main()
