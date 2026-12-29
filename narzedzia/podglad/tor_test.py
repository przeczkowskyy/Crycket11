# -*- coding: utf-8 -*-
"""Czy piłka i kamera lecą płynnie z każdego miejsca boiska: od kopnięcia do obrony, klatka po klatce (60 na sekundę), bez rysowania efektów.
python -B narzedzia/podglad/tor_test.py [--strzal lod,smok] [--obrona dzwon,fala] [--miejsca "0,62;-40,50"]
Błąd to skok piłki albo kamery w jednej klatce, dużo większy niż w klatkach obok. Zamierzone: teleport przez lustro (`lustro`) i ukryte w chmurze cięcie w `sen`,
gdzie piłka i kamera przenoszą się razem (wtedy liczy się tylko piłka widziana z kamery), oraz cięcia samej kamery, które strzał podaje w `Strzal.CIECIA` (piłka na boisku musi wtedy lecieć płynnie, chyba że ta sama chwila stoi też w `Strzal.SKOKI`: wtedy z cięciem przeskakuje i piłka).
RED THREAD ma jeszcze swoją próbę (z każdym bramkarzem): szalik, nitka, kawałki włóczki i ścieg przez całą scenę trzymają się z dala od szyi i pyszczków obu braci i bramkarza,
z kamery widać buzie obu braci (nad „THREAD!!” i od lądowania do końca) i bramkarza obok nich, a po golu i po obronie barwy wracają, zanim scena się skończy."""
import concurrent.futures as cf, os, re, shutil, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import podglad as P
sys.stdout.reconfigure(encoding="utf-8")
MIEJSCA = "0,28;16,4;-7,13;0,62;-40,50;38,58;24,-10"
TELEPORT, CIECIE = {"lustro"}, {"sen"}
KOD = '''
local Atak = require({ _mod = "init" })
local U = require({ _mod = "Uklad" })
local Czas = require({ _mod = "Czas" })
workspace.CurrentCamera.FieldOfView = 43
workspace.CurrentCamera.ViewportSize = { X = 667, Y = 375 }
local a = Atak.nowy(nowy("Folder"))
local ciecia, skoki = require({ _mod = "Strzal" }).CIECIA or {}, require({ _mod = "Strzal" }).SKOKI or {}
a._czesc = function() return nil end -- bez efektów: liczy się tylko tor
for _, m in { %s } do
	a:naBoisku({ G = U.BRAMA * Vector3.new(m[1], 0, m[2] + 33) })
	local pp, rp, sp, sr = nil, nil, nil, nil
	local naj, kiedy, najr, kiedyr = 0, 0, 0, 0
	for i = 0, math.ceil((Czas.KON + 0.1 - Czas.U1 + 0.05) * 60) do
		local t = Czas.U1 - 0.05 + i / 60
		local kam = a:ujecie(t)
		a:ustaw(t, kam)
		local p, r = a.poz, kam:PointToObjectSpace(a.poz) -- piłka na boisku i piłka widziana z kamery
		local function blisko(lista) -- prędkość porównuje się z poprzednią, więc cięcie widać w dwóch klatkach
			for _, c in lista do if t >= c and t - 2 / 60 < c then return true end end
			return false
		end
		local tnie, skok = blisko(ciecia), blisko(skoki)
		if pp then
			local v, w = p - pp, r - rp
			if sp then -- skok: zmiana prędkości między klatkami, w studach na klatkę
				local s, u = (v - sp).Magnitude, (w - sr).Magnitude
				if s > naj and not skok then naj, kiedy = s, t end
				if u > najr and not tnie then najr, kiedyr = u, t end
			end
			sp, sr = v, w
		end
		pp, rp = p, r
	end
	print(("TOR %%g,%%g %%.2f %%.2f %%.2f %%.2f"):format(m[1], m[2], naj, kiedy, najr, kiedyr))
end
'''

KOD_BRACI = '''
local Atak = require({ _mod = "init" })
local U, T = require({ _mod = "Uklad" }), require({ _mod = "Tempo" })
workspace.CurrentCamera.FieldOfView = 43
workspace.CurrentCamera.ViewportSize = { X = 667, Y = 375 }
local a = Atak.nowy(nowy("Folder"))
local s = a.strzal
a:naBoisku({ G = U.BRAMA * Vector3.new(-7, 0, 46) })
local function odl(m, p) -- od punktu do ściany kostki; 0: punkt jest w środku
	local q, z = m.CFrame:PointToObjectSpace(p), m.Size / 2
	return Vector3.new(math.max(0, math.abs(q.X) - z.X), math.max(0, math.abs(q.Y) - z.Y), math.max(0, math.abs(q.Z) - z.Z)).Magnitude
end
local naj, koty = {}, {}
for kto, k in { rudy = a.kot, czarny = s.brat, bramkarz = a.bramkarz } do
	for _, c in k.cz do if c.k == "Head" then koty[kto] = { c.m, Vector3.new(0, 0.80, -0.84) * k.k, k } end end -- ostatni wpis to prawdziwa głowa: jej środek leży w stawie szyi, a pyszczek z przodu
end
for i = 0, math.floor(14.7 * 40) do
	local t = i / 40
	a:ustaw(t, a:ujecie(t))
	for kto, b in koty do
		local w = b[3].w -- brat i kotek mają dwie skóry (zwykłą i z atramentu), a głowa rusza się zawsze
		if not (if w then w.jest else b[1].Transparency < 1) then continue end
		for co, zbior in { nitka = s.nic.cz, szalik = s.szal.cz, wloczka = s.wloczki.cz, scieg = s.sciegi.cz } do
			for _, c in zbior do
				if not c.wl then continue end
				for gdzie, p in { szyja = b[1].Position, pysk = b[1].CFrame * b[2] } do
					local n, d = kto .. " " .. gdzie .. " " .. co, odl(c.m, p)
					if not naj[n] or d < naj[n][1] then naj[n] = { d, t } end
				end
			end
		end
	end
end
for n, w in naj do print(("BLISKO %s %.2f %.2f"):format(n, w[1], w[2])) end
print(("BARWY %.2f %.2f"):format(T.DZIEN + 1.3, T.KONIEC_SCENY))
-- TWARZE: z kamery widać buzie obu braci, gdy wiszą nad „THREAD!!” (szalik ich nie zasłania) i od lądowania do końca (nie zasłania ich to, co zostawił bramkarz),
-- a bracia nie zasłaniają bramkarza. Finał sprawdza się z dwóch miejsc na telefonie i z jednego na tablecie.
-- Promienie z kamery do 20 punktów na buzi, trafiane w dokładne trójkąty. Wynik: ile punktów zasłoniętych naraz, najgorzej i średnio.
local V3 = Vector3.new
local PKT = {}
for _, y in { 0.40, 0.72, 1.04, 1.32 } do for _, x in { -0.62, -0.32, 0, 0.32, 0.62 } do table.insert(PKT, V3(x, y, -0.95)) end end
local SCIANY = { { 0, 1, 3 }, { 0, 3, 2 }, { 4, 5, 7 }, { 4, 7, 6 }, { 0, 1, 5 }, { 0, 5, 4 }, { 2, 3, 7 }, { 2, 7, 6 }, { 0, 2, 6 }, { 0, 6, 4 }, { 1, 3, 7 }, { 1, 7, 5 } }
local function trojkaty(d)
	local e, w, p = rawget(d, "_em"), {}, {}
	if e then
		local sk = V3(d.Size.X / math.max(1e-6, e.roz.X), d.Size.Y / math.max(1e-6, e.roz.Y), d.Size.Z / math.max(1e-6, e.roz.Z))
		for i, q in e.em.w do p[i] = d.CFrame * ((q - e.sr) * sk) end
	else
		local h = d.Size / 2
		for i = 0, 7 do p[i] = d.CFrame * V3(if i % 2 == 1 then h.X else -h.X, if (i // 2) % 2 == 1 then h.Y else -h.Y, if i // 4 == 1 then h.Z else -h.Z) end
	end
	for _, f in if e then e.em.t else SCIANY do table.insert(w, { p[f[1]], p[f[2]], p[f[3]] }) end
	return w
end
local function trafia(o, d, q) -- odcinek o → o + d
	local e1, e2, h = q[2] - q[1], q[3] - q[1], d:Cross(q[3] - q[1])
	local m = e1:Dot(h)
	if math.abs(m) < 1e-9 then return false end
	local r = o - q[1]
	local g, u = r:Cross(e1), r:Dot(h) / m
	local v, l = d:Dot(g) / m, e2:Dot(g) / m
	return u >= 0 and v >= 0 and u + v <= 1 and l > 0.001 and l < 0.995
end
local function zaslania(kam, k, czesci) -- ile punktów buzi zasłania to, co jest w `czesci`
	local K, zas, ile = kam.Position, {}, 0
	for _, d in czesci do
		local r, c, tr = d.Size.Magnitude / 2, d.CFrame.Position - kam.Position, nil
		for j, p in PKT do
			local v = k[1].CFrame * (p * k[3].k) - K
			local l = c:Dot(v.Unit)
			if zas[j] or l < -r or l > v.Magnitude + r or (c - v.Unit * l).Magnitude > r then continue end
			tr = tr or trojkaty(d)
			for _, q in tr do
				if trafia(K, v, q) then
					zas[j], ile = true, ile + 1
					break
				end
			end
		end
	end
	return ile
end
local bracia = { rudy = koty.rudy, czarny = koty.czarny }
local function twarze(nazwa, kogo, od, do_, krok, zbierz)
	for kto, k in kogo do
		local najg, kiedy, suma, n = 0, od, 0, 0
		for t = od, do_, krok do
			local kam = a:ujecie(t)
			a:ustaw(t, kam)
			local ile = zaslania(kam, k, zbierz())
			suma, n = suma + ile, n + 1
			if ile > najg then najg, kiedy = ile, t end
		end
		print(("TWARZE %s %s %d %.2f %.2f"):format(nazwa, kto, najg, kiedy, suma / n))
	end
end
local function widoczne(f, w)
	for _, d in f:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 0.6 and d.CFrame.Position.Y > -200 then table.insert(w, d) end end
	return w
end
local function nitki()
	local w = {}
	for _, z in { s.szal.cz, s.nic.cz, s.wloczki.cz, s.sciegi.cz } do for _, c in z do if c.wl then table.insert(w, c.m) end end end
	return w
end
local function ciala()
	local w = {}
	for _, k in bracia do for _, z in { k[3].cz, k[3].cs or {}, k[3].tusz or {} } do for _, c in z do if c.m.Transparency < 0.6 then table.insert(w, c.m) end end end end
	return w
end
twarze("nad_napisem", bracia, 3.54, 3.92, 0.04, nitki)
for i, m in { { V3(-7, 0, 46), 667, 375 }, { V3(0, 0, 61), 667, 375 }, { V3(0, 0, 61), 1024, 768 } } do
	workspace.CurrentCamera.ViewportSize = { X = m[2], Y = m[3] }
	a:naBoisku({ G = U.BRAMA * m[1] })
	twarze("final" .. i, bracia, 12.06, 14.62, 0.16, function() return widoczne(a.dom:FindFirstChild("obrona"), nitki()) end)
	twarze("final" .. i, { bramkarz = koty.bramkarz }, 12.40, 13.90, 0.25, ciala)
end
'''


def bracia(q):  # → lista błędów i najmniejsza odległość
    ob, k, tmp = q
    p = os.path.join(tmp, "bracia_%s_%s.luau" % (ob, k))
    open(p, "w", encoding="utf-8", newline="\n").write(P.sklej("bracia", ob, k, "") + KOD_BRACI)
    b = P.luau(p, p[:-5] + ".txt")
    w = open(p[:-5] + ".txt", encoding="utf-8", errors="replace").read()
    od = [(kto, gdzie, co, float(d), float(t)) for kto, gdzie, co, d, t in re.findall(r"^BLISKO (\S+) (\S+) (\S+) (\S+) (\S+)$", w, re.M)]
    ba = re.search(r"^BARWY (\S+) (\S+)$", w, re.M)
    if b or not ba or len({x[:3] for x in od}) != 24:  # trzy koty, szyja i pyszczek; szalik, nitka, kawałki włóczki i ścieg na murawie
        return ["BŁĄD bracia + %s (%s): %s" % (ob, k, (b or "za mało wyników: %d" % len(od))[:300])], None
    zle = ["BŁĄD bracia + %s (%s): %s za blisko, %s ma do %s %.2f studa (%.2f s)" % (ob, k, co, kto, "szyi" if gdzie == "szyja" else "pyszczka", d, t) for kto, gdzie, co, d, t in od if d < Z_DALA]
    if "-v" in sys.argv:
        print("bracia + %s (%s): %s" % (ob, k, ", ".join("%s %s %s %.2f (%.2f s)" % x for x in sorted(od, key=lambda x: x[3])[:3])))
    tw = [(n, kto, int(x), float(t), float(sr)) for n, kto, x, t, sr in re.findall(r"^TWARZE (\S+) (\S+) (\d+) (\S+) (\S+)$", w, re.M)]
    if len(tw) != 11:
        zle.append("BŁĄD bracia + %s (%s): próba twarzy nie dobiegła do końca (%d z 11)" % (ob, k, len(tw)))
    zle += ["BŁĄD bracia + %s (%s): %s, twarz (%s) zasłonięta: %d z 20 punktów (%.2f s), średnio %.1f" % (ob, k, n, kto, x, t, sr) for n, kto, x, t, sr in tw if x > 6 or sr > 1.0]
    if float(ba[1]) >= float(ba[2]) - 0.2:
        zle.append("BŁĄD bracia + %s (%s): barwy wracają dopiero w %s s, a scena kończy się w %s s" % (ob, k, *ba.groups()))
    return zle, min(x[3] for x in od)


def jeden(q):
    at, ob, mi, tmp = q
    kod = KOD % ", ".join("{ %s }" % m for m in mi)
    p = os.path.join(tmp, "%s_%s.luau" % (at, ob))
    open(p, "w", encoding="utf-8", newline="\n").write(P.sklej(at, ob, "Gol", "") + kod)
    b = P.luau(p, p[:-5] + ".txt")
    w = re.findall(r"^TOR (\S+) (\S+) (\S+) (\S+) (\S+)$", open(p[:-5] + ".txt", encoding="utf-8", errors="replace").read(), re.M)
    return at, ob, b, [(m, *map(float, x)) for m, *x in w]


def main():
    a = sys.argv[1:]
    op = {"--strzal": ",".join(sorted(os.listdir(os.path.join(P.P, "Ataki")))), "--obrona": "fala,dzwon", "--miejsca": MIEJSCA}
    for k in op:
        if k in a:
            op[k] = a[a.index(k) + 1]
    mi = [m for m in op["--miejsca"].split(";")]
    tmp, zle = tempfile.mkdtemp(prefix="c11_tor_"), 0
    pary = [(x, o, mi, tmp) for x in op["--strzal"].split(",") for o in op["--obrona"].split(",")]
    with cf.ThreadPoolExecutor(4) as ex:
        for at, ob, b, w in ex.map(jeden, pary):
            if b or len(w) != len(mi):
                zle += 1
                print("BŁĄD %s + %s: %s" % (at, ob, (b or "za mało wyników: %d" % len(w))[:300]))
            sk = [x for x in w if at not in TELEPORT and ((x[1] > GR and at not in CIECIE) or x[3] > GR)]
            zle += bool(sk)
            naj, nk = max(w, key=lambda x: x[1], default=None), max(w, key=lambda x: x[3], default=None)
            if "--cicho" not in a and naj:
                print("%-9s %-8s na boisku %.2f (%s, %.2f s), z kamery %.2f (%s, %.2f s)" % (at, ob, naj[1], naj[0], naj[2], nk[3], nk[0], nk[4]))
            for x in sk:
                print("BŁĄD skok: %s + %s z miejsca %s: na boisku %.1f studa (%.2f s), z kamery %.1f (%.2f s)" % (at, ob, *x))
        if "bracia" in op["--strzal"].split(","):
            naj, obrony = [], op["--obrona"].split(",") if "--obrona" in a else sorted(os.listdir(os.path.join(P.P, "Obrony")))
            for w, d in ex.map(bracia, [(ob, k, tmp) for ob in obrony for k in ("Gol", "Obrona")]):
                zle += bool(w)
                naj.append(d)
                if w:
                    print("\n".join(w))
            if all(naj):
                print("bracia: %d scen, szalik, nitka i włóczka najbliżej szyi i pyszczka (bracia i bramkarz) %.2f studa, twarze braci odsłonięte, bramkarz obok nich, barwy wracają na czas" % (len(naj), min(naj)))
    shutil.rmtree(tmp, ignore_errors=True)
    print("tory: %d par po %d miejsc, złych %d | %s" % (len(pary), len(mi), zle, "BŁĘDY" if zle else "WSZYSTKO DOBRZE"))
    sys.exit(1 if zle else 0)


GR = 4.0  # studów na klatkę
Z_DALA = 1.0  # studów: bliżej szyi albo pyszczka szalik, nitka i włóczka nie podchodzą nigdy

if __name__ == "__main__":
    main()
