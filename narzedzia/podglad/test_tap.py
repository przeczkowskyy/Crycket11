# -*- coding: utf-8 -*-
"""Próba „TAP TAP TAP!!!” poza Studio: drugi wynik tej samej pary (Skladanka.drugi) wchodzi w środku siłowania i nikt tego nie widzi.
python -B narzedzia/podglad/test_tap.py [--wszystkie] [--strzal lod,smok] [--obrona paszcza] [--procesy 2] [--krok 0.05] [--czesc 1/4] [-v]
Dla każdej pary: 1) w chwili zamiany nic nie skacze (z -v także: w czym „obrona” i „gol” różnią się wcześniej); 2) zbudowanie drugiego wyniku nie psuje pierwszego; 3) po zamianie widać dokładnie to, co w świeżo
zbudowanym golu, a ta sama para może potem strzelić jeszcze raz (drugi gol wygląda jak pierwszy); 4) z siedmiu miejsc na boisku nic nie skacze i żaden kotek nie przelatuje między planszami; 5) ile dokłada
drugi wynik. Bez --wszystkie idą 32 pary (każdy strzał i każda obrona co najmniej raz, ok. 3 min) zamiast 330 (ok. 30 min). Po zmianie jednego strzału: --strzal <nazwa> --krok 0.5.
Sprawdza też, że moduły wspólne dla obu wyników (Skladanka.wspolny) naprawdę nie zależą od wyniku, a bez --strzal i --obrona także prawdziwą Skladankę i `dobuduj` z init.client:
kilka strzałów tą samą parą, budowę drugiego wyniku w czasie strzału, nieudaną budowę, sprzątanie i liczbę żywych siatek.
--czesc 1/4: tylko co czwarta próba, więc części można puścić obok siebie (tak robi sprawdz.py)."""
import concurrent.futures as cf, os, re, sys, tempfile
TU = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TU)
sys.stdout.reconfigure(encoding="utf-8")
import podglad as P
WSP = os.path.join(os.path.dirname(P.P), "wspolne")
lista = lambda f: sorted(os.listdir(os.path.join(P.P, f)))
PRZESUW = 2.0  # studa: o tyle kotek może się przesunąć w czasie przejścia i nikt tego nie zauważy (obejrzane: 1,3)


def wspolny(n):  # to samo co Skladanka.wspolny
    return n in ("Klocki", "Siatki", "Cegielki", "Mix", "Godla", "Sceneria", "Bramka") or n.startswith(("Dane", "Napisy", "Styl"))


def zalezne(atak, obrona):  # moduły wspólne, które przez `require` sięgają po moduł zależny od wyniku
    zle = []
    for n, f in P.pliki(atak, obrona).items():
        if wspolny(n):
            for x in re.findall(r"require\(script(?:\.Parent)?\.(\w+)\)", open(f, encoding="utf-8").read()):
                if not wspolny(x):
                    zle.append("%s → %s" % (n, x))
    return zle


KOD = r'''
local Dane = MOD.BoiskoDane({ Parent = {} })
workspace.CurrentCamera.FieldOfView = 43
workspace.CurrentCamera.ViewportSize = { X = 667, Y = 375 }
local G = Dane.CF * Vector3.new(0, 0, 28)
local swiat = nowy("Folder")
local function zbuduj(gol, wzor, wcz)
	local r = zestaw(gol, wcz)
	local modul = r.require({ _mod = "init", _zestaw = r })
	modul.sily(90, 100)
	local od, tr = LICZ.siatki, LICZ.trojkaty
	local x = modul.nowy(swiat, false, wzor)
	x:naBoisku({ G = G })
	return { a = x, modul = modul, r = r, siatki = LICZ.siatki - od, trojkaty = LICZ.trojkaty - tr }
end
local skroty = {}
local function skrot(e) -- odcisk siatki: te same wierzchołki i barwy = ta sama siatka
	local em = e.em
	if em.zywa then return "zywa" .. #em.w .. "/" .. #em.t end -- kształt żywej siatki porównuje `zywa`
	if skroty[em] then return skroty[em] end
	local h = #em.w * 7 + #em.t * 13
	for i, p in em.w do h = (h * 31 + math.floor(p.X * 500 + 0.5) + 3 * math.floor(p.Y * 500 + 0.5) + 7 * math.floor(p.Z * 500 + 0.5)) %% 1000000007 end
	for i, k in em.k do h = (h * 31 + math.floor(k[1].R * 255 + 0.5) + 3 * math.floor(k[1].G * 255 + 0.5) + 7 * math.floor(k[1].B * 255 + 0.5) + 11 * math.floor(k[2] * 100 + 0.5)) %% 1000000007 end
	skroty[em] = h
	return h
end
local function zywa(em) -- średni kształt siatki, która rusza się co klatkę (bramka, woda)
	local s, k = Vector3.zero, 0
	for _, p in em.w do s += p k += p.X * p.X + 2 * p.Y * p.Y + 3 * p.Z * p.Z end
	return s.X / #em.w, s.Y / #em.w, s.Z / #em.w, k / #em.w / 10
end
local POZA = math.tan(math.rad(43 / 2))
local function wKadrze(kam, c, z) -- część choćby kawałkiem w kadrze telefonu
	local q, r = kam:PointToObjectSpace(c.Position), z.Magnitude / 2
	local g = -q.Z + r
	local kx, ky = POZA * 667 / 375 * 1.05, POZA * 1.05
	if g <= 0 or math.abs(q.X) - r >= g * kx or math.abs(q.Y) - r >= g * ky then return false end
	local za = { 0, 0, 0, 0, 0 } -- dokładniej: pudełko części, którego wszystkie rogi są za jednym brzegiem kadru, jest poza nim
	for i = 0, 7 do
		local p = kam:PointToObjectSpace(c * Vector3.new((i %% 2 - 0.5) * z.X, (i // 2 %% 2 - 0.5) * z.Y, (i // 4 - 0.5) * z.Z))
		for j, x in { p.Z, p.X + p.Z * kx, -p.X + p.Z * kx, p.Y + p.Z * ky, -p.Y + p.Z * ky } do if x > 0 then za[j] += 1 end end
	end
	return math.max(table.unpack(za)) < 8
end
local function obraz(domy, kam) -- wszystko, co widać: { [rodzaj części] = { { liczby }, … } }
	local w, ile = {}, 0
	local function dodaj(k, ...)
		w[k] = w[k] or {}
		table.insert(w[k], { ... })
		ile += 1
	end
	for _, dom in domy do
		for _, d in dom:GetDescendants() do
			if d:IsA("BasePart") then
				if d.Transparency < 0.985 and d.CFrame.Position.Y > -200 and d.Size.Magnitude > 0.003 and wKadrze(kam, d.CFrame, d.Size) then
					local c, z, k, em = d.CFrame, d.Size, d.Color, rawget(d, "_em")
					dodaj(d.Name .. "|" .. (if em then skrot(em) else tostring(d.Shape)) .. "|" .. tostring(d.Material), c.X, c.Y, c.Z, z.X, z.Y, z.Z, k.R, k.G, k.B, d.Transparency, c.XVector.X, c.XVector.Y, c.XVector.Z, c.YVector.X, c.YVector.Y, c.YVector.Z)
					if em and em.em.zywa then dodaj("zywa" .. #em.em.w, zywa(em.em)) end
				end
			elseif d:IsA("PointLight") and d.Brightness > 1e-3 then
				local c, k = d.Parent.CFrame, d.Color
				dodaj("swiatlo", c.X, c.Y, c.Z, d.Brightness, d.Range, k.R, k.G, k.B)
			elseif d:IsA("Beam") and d.Enabled then
				local a, b = d.Attachment0.CFrame, d.Attachment1.CFrame
				dodaj("wstega", a.X, a.Y, a.Z, b.X, b.Y, b.Z, d.Width0 or 0, d.Width1 or 0)
			end
		end
	end
	return w, ile
end
local LUZ = 2e-3
local function bliskie(p, q) for i, x in p do if math.abs(x - q[i]) > LUZ * math.max(1, math.abs(x) * 0.02) then return false end end return true end
local function roznice(a, b) -- → ile części nie ma pary po drugiej stronie, przykłady
	local ile, opis = 0, {}
	local function brak(k, n, d) ile += n if #opis < 6 then table.insert(opis, (k:gsub("|.*", "")) .. "×" .. n .. (if d then (" o %%.3f"):format(d) else "")) end end
	for k, la in a do
		local lb = table.clone(b[k] or {})
		local n, d = 0, nil
		for i, p in la do
			local jest = if lb[i] and bliskie(p, lb[i]) then i else nil
			if not jest then for j, q in lb do if q and bliskie(p, q) then jest = j break end end end
			if jest then lb[jest] = false else
				n += 1
				local q = b[k] and b[k][i] -- o ile (największa z liczb: studów, barwy, osi)
				if q then for j, x in p do d = math.max(d or 0, math.abs(x - q[j])) end end
			end
		end
		if n > 0 then brak(k, n, d) end
	end
	for k, lb in b do if #lb > #(a[k] or {}) then brak("+" .. k, #lb - #(a[k] or {})) end end
	return ile, table.concat(opis, ", ")
end
local function klatka(x, t, ...)
	local kam = x.a:ujecie(t)
	x.a:ustaw(t, kam)
	local w, n = obraz({ x.a.dom, ... }, kam)
	w.kamera = { { kam.X, kam.Y, kam.Z, kam.XVector.X, kam.XVector.Y, kam.XVector.Z, kam.YVector.X, kam.YVector.Y, kam.YVector.Z } }
	w.poswiata = { { x.a.bloom.Intensity, x.a.bloom.Size, x.a.poz.X, x.a.poz.Y, x.a.poz.Z } }
	return w, n
end
local function porownaj(co, od, do_, krok, f, g) -- wypisuje, kiedy (przedziały) i czym się różnią
	local pierwsza, opis, klatek, zle, czesci, kiedy = nil, "", 0, 0, 0, {}
	for i = 0, math.floor((do_ - od) / krok + 1e-6) do
		local t = od + i * krok
		local a, n = f(t)
		local r, o = roznice(a, (g(t)))
		klatek += 1
		czesci = math.max(czesci, n)
		if r > 0 then
			zle += 1
			local o1 = kiedy[#kiedy]
			if o1 and t - o1[2] < krok * 1.5 then o1[2] = t else table.insert(kiedy, { t, t }) end
			pierwsza, opis = t, o .. " (" .. r .. ")"
		end
	end
	print(("%%s|%%d|%%d|%%s|%%s|%%d"):format(co, klatek, zle, if pierwsza then (function() local w = {} for i, x in kiedy do w[i] = ("%%.2f–%%.2f"):format(x[1], x[2]) end return table.concat(w, ", ") end)() else "-", opis, czesci))
end
local O = zbuduj(false) -- świeża obrona
local C = zbuduj(true) -- świeży gol
local Cz = O.r.require({ _mod = "Czas", _zestaw = O.r })
local Te = O.r.require({ _mod = "Tempo", _zestaw = O.r })
local ZAMIANA = Te.TAP.zamiana
local KONIEC = Te.KONIEC_SCENY
porownaj("oba do zamiany", 0, ZAMIANA, %(krok)s, function(t) return klatka(O, t) end, function(t) return klatka(C, t) end)
local A = zbuduj(false)
A.a:ustaw(0, A.a:ujecie(0)) -- jak w grze: drugi powstaje po pierwszym ustawieniu pierwszego
local B = zbuduj(true, A.a, A.r.WCZ)
print(("KOSZT|%%d|%%d|%%d|%%d"):format(A.siatki, A.trojkaty, B.siatki, B.trojkaty))
porownaj("pierwszy po budowie drugiego", ZAMIANA, KONIEC, 0.45, function(t) return klatka(A, t) end, function(t) return klatka(O, t) end)
do -- sama zamiana: ta sama chwila tuż przed i tuż po
	local a = klatka(A, ZAMIANA)
	B.a:zamiast(ZAMIANA)
	LUZ = 0.06 -- tyle rusza się wszystko i tak z klatki na klatkę
	porownaj("skok przy zamianie", ZAMIANA, ZAMIANA, 1, function() return a, 0 end, function(t) return klatka(B, t, A.a.dom) end)
	LUZ = 2e-3
end
local WZOR = {} -- pierwszy gol świeżej pary, klatka po klatce
porownaj("drugi po zamianie", ZAMIANA + 0.46, KONIEC, 0.15, function(t) return klatka(B, t, A.a.dom) end, function(t) WZOR[t] = klatka(C, t) return WZOR[t] end)
do -- ta sama para strzela jeszcze raz, od pierwszego wyniku (tak jak robi to Skladanka.schowaj i init.client)
	B.a.starcie.w.Parent = nil
	B.a:schowajSie()
	for _, x in { A, O } do
		x.a:schowajSie()
		x.a:naBoisku({ G = G })
		x.a:wyjdzNaBoisko()
	end
	B.a:naBoisku({ G = G })
	porownaj("pierwszy w następnym strzale", 0, KONIEC, 0.45, function(t) return klatka(A, t, B.a.dom) end, function(t) return klatka(O, t) end)
end
-- zamiana z innych miejsc na boisku: strzał albo obrona może ustawiać rzeczy zależnie od tego, z której strony stoi gracz. Para gra już kolejny raz, a gol tą parą już padł
local function gdzie(k, kam) -- tułów kotka i czy widać go w skośnej przerwie między planszami (środek choć jednej części)
	local p, w = nil, false
	for _, q in if k.jestTusz then k.tusz else k.cz do
		if q.k == "LowerTorso" then p = q.m.Position end
		local c = kam:PointToObjectSpace(q.m.CFrame.Position)
		local x, y = c.X / -c.Z / POZA, c.Y / -c.Z / POZA -- w połowach wysokości kadru
		w = w or c.Z < 0 and math.abs(y) < 1 and math.abs(x - 0.27 * y - 0.07) < 0.75
	end
	return p, w
end
for nr, m in { { 0, 28 }, { 16, 4 }, { -7, 13 }, { 20, -6 }, { -18, 10 }, { 5, 40 }, { -20, -6 } } do
	local G1 = Dane.CF * Vector3.new(m[1], 0, m[2])
	local gdzieO = {}
	for _, x in { O, C } do -- tyle kotki muszą się przesunąć w czasie przejścia
		x.a:schowajSie() x.a:naBoisku({ G = G1 }) x.a:wyjdzNaBoisko()
		local kam
		for i = 0, 24 do kam = x.a:ujecie(ZAMIANA * i / 24) x.a:ustaw(ZAMIANA * i / 24, kam) end
		for _, n in { "kot", "bramkarz" } do
			local p, w = gdzie(x.a[n], kam)
			if x == O then gdzieO[n] = { p, w } else
				print(("PRZESUW|%%s|%%d,%%d|%%.2f|%%s"):format(n, m[1], m[2], (p - gdzieO[n][1]).Magnitude, if w or gdzieO[n][2] then "widać" else "zasłonięty"))
			end
		end
	end
	B.a.starcie.w.Parent = nil
	B.a:schowajSie() A.a:schowajSie()
	A.a:naBoisku({ G = G1 }) B.a:naBoisku({ G = G1 })
	A.a:wyjdzNaBoisko()
	for i = 0, 24 do A.a:ustaw(ZAMIANA * i / 24, A.a:ujecie(ZAMIANA * i / 24)) end
	local a = klatka(A, ZAMIANA)
	B.a:zamiast(ZAMIANA)
	LUZ = 0.06
	porownaj(("skok przy zamianie z miejsca %%d,%%d"):format(m[1], m[2]), ZAMIANA, ZAMIANA, 1, function() return a, 0 end, function(t) return klatka(B, t, A.a.dom) end)
	LUZ = 0.02
	if nr == 1 then porownaj("drugi gol tą samą parą", ZAMIANA + 0.46, KONIEC, 0.15, function(t) return klatka(B, t, A.a.dom) end, function(t) return WZOR[t] end) end
	LUZ = 2e-3
end
print("KONIEC")
'''


def program(atak, obrona, krok):
    out = [open(os.path.join(TU, "rbx.luau"), encoding="utf-8").read(), "local MOD, WSPOLNE = {}, {}", "local require"]
    for n, f in P.pliki(atak, obrona).items():
        if wspolny(n):
            out.append('WSPOLNE["%s"] = true' % n)
    # zestaw: osobny komplet modułów; `wcz`: komplet pierwszego wyniku, z którego drugi bierze moduły wspólne
    out.append('''local function zestaw(gol, wcz)
	local r = { WCZ = {} }
	local K = setmetatable({ Name = if gol then "ParaGol" else "ParaObrona" }, { __index = function(_, k) if k == "WaitForChild" then return function(_, n) return { _mod = n, _zestaw = r } end end return { _mod = k, _zestaw = r } end })
	function r.require(m)
		local n = m._mod
		if r.WCZ[n] == nil then
			assert(MOD[n], "brak modułu " .. tostring(n))
			r.WCZ[n] = if wcz and WSPOLNE[n] then wcz[n] else MOD[n](if n == "init" then K else { Parent = K, Name = n })
		end
		return r.WCZ[n]
	end
	return r
end
function require(m) return m._zestaw.require(m) end''')
    pl = dict(P.pliki(atak, obrona))
    pl["BoiskoDane"] = os.path.join(WSP, "BoiskoDane.luau")
    for n, f in pl.items():
        out.append('MOD["%s"] = function(script)\n%s\nend' % (n, open(f, encoding="utf-8").read()))
    out.append(KOD % dict(krok=krok))
    return "\n".join(out)


# ---- prawdziwa Skladanka.luau i prawdziwe `dobuduj` z init.client na drzewie skryptów, które zachowuje się jak w Roblox: require pamięta wynik skryptu, klon to nowy skrypt,
# dzieci znajduje się po nazwie, zniszczonej rzeczy nie da się już nigdzie włożyć, a siatka oddana przez Destroy nie może być potem na ekranie
DRZEWO = r'''
local ZR = {}
local staryIndex, staryNowy = I.__index, I.__newindex
I.__index = function(s, k)
	if k == "MeshContent" then return { Object = rawget(s, "_em") and rawget(s, "_em").em } end
	local x = staryIndex(s, k)
	if x == nil then for _, d in rawget(s, "_dz") do if rawget(d, "_p").Name == k then return d end end end
	return x
end
I.__newindex = function(s, k, v)
	if k == "Parent" and v ~= nil and rawget(s, "_zniszczony") then error("Parent zniszczonej rzeczy: " .. s.Name) end
	staryNowy(s, k, v)
end
function Obiekt.Destroy(s)
	for _, d in table.clone(s._dz) do d:Destroy() end
	s.Parent = nil
	rawset(s, "_zniszczony", true)
end
local OTWARTE, NAJWIECEJ = {}, 0 -- edytowalne siatki, których nikt jeszcze nie oddał
local function licz()
	local n = 0
	for _ in OTWARTE do n += 1 end
	NAJWIECEJ = math.max(NAJWIECEJ, n)
	return n
end
local nowaS, nowaA = Obiekt.CreateEditableMesh, Obiekt.CreateEditableMeshAsync
function Obiekt.CreateEditableMesh(...) local em = nowaS(...) OTWARTE[em] = true licz() return em end
function Obiekt.CreateEditableMeshAsync(...) local em = nowaA(...) OTWARTE[em] = true licz() return em end
function EM:Destroy() OTWARTE[self] = nil self.oddana = true end
function Obiekt.CreateDataModelContentAsync(_, c) return "CreateContentResult.Success", { em = setmetatable(table.clone(c.em), EM) } end -- zwykła zawartość: osobna kopia
local ROB = nil -- współprogram robotnika: tylko on oddaje klatki
task.wait = function() if ROB and coroutine.running() == ROB then coroutine.yield() end return 0 end
local ZEPSUTE = nil -- nazwa modułu, który ma się nie wczytać
local require
function require(m)
	assert(rawget(m, "_klasa") == "ModuleScript", "require nie na skrypcie")
	if rawget(m, "_wynik") == nil then
		if ZEPSUTE == m.Name then error("próba: zepsuty moduł " .. m.Name, 0) end
		rawset(m, "_wynik", m.Zrodlo(m))
	end
	return rawget(m, "_wynik")
end
local RS = nowy("ReplicatedStorage")
uslugi.ReplicatedStorage = RS
local function folder(n, r) local f = nowy("Folder") f.Name, f.Parent = n, r return f end
local function skrypt(n, r, f) local m = nowy("ModuleScript") m.Name, m.Zrodlo, m.Parent = n, f, r return m end
local PO = folder("Pojedynek", RS)
'''
SKLADANKA = r'''
local Dane = ZR.BoiskoDane({ Parent = {} })
local Skladanka = ZR.Skladanka(nil)
local kamera, BC = workspace.CurrentCamera, Dane.CF
kamera.FieldOfView, kamera.ViewportSize, kamera.CFrame = 43, { X = 667, Y = 375 }, CFrame.new()
local G = Dane.CF * Vector3.new(0, 0, 28)
local zle = 0
local function spr(ok, co) if not ok then zle += 1 print("ŹLE " .. co) end end
local Wzory, st, g = { silaRazem = function() return 90 end }, {}, { strefa = { sila = 100 } }
local para, proba = nil, nil
local ostrzezen = 0
local function warn(...) ostrzezen += 1 if ZEPSUTE == nil then print("UWAGA", ...) end end
%(dobuduj)s
local function robotnik(f, ...) -- do końca, bez gry w tle → ile klatek oddał
	local ar, n = { ... }, 0
	ROB = coroutine.create(function() f(table.unpack(ar)) end)
	while coroutine.status(ROB) ~= "dead" do n += 1 local ok, e = coroutine.resume(ROB) if not ok then error(e, 0) end end
	ROB = nil
	return n
end
local function buduj(gol) -- jak zbuduj() w init.client
	local x
	robotnik(function()
		x = Skladanka.zbuduj("%(atak)s", "%(obrona)s", gol, 90, 100)
		x.klucz = "para"
		x.stan:naBoisku({ G = BC * Dane.START })
		x.stan:ustaw(0, kamera.CFrame)
		x.stan:wejdzPoKawalku(workspace)
	end)
	return x
end
local function klatka(p, t)
	local kam = p.stan:ujecie(t)
	p.stan:ustaw(math.min(t, p.tempo.KONIEC_SCENY), kam)
	local d = (p.pierwszy or p).drugi
	return obraz(if d then { (p.pierwszy or p).stan.dom, d.stan.dom } else { p.stan.dom }, kam)
end
local function widoczne(korzen) -- co jeszcze widać nad wyspą i czy nie rysuje oddanej siatki
	local n, oddane, nazwy = 0, 0, {}
	for _, d in korzen:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.985 then
			if d.CFrame.Position.Y > -200 then n += 1 if #nazwy < 5 then table.insert(nazwy, d.Name) end end
			local e = rawget(d, "_em")
			if e and e.em.oddana then oddane += 1 end
		end
	end
	return n, oddane, table.concat(nazwy, ", ")
end
local function wejdz(p) -- jak wejdz() w init.client
	for _, x in { p, p.drugi or false } do if x then x.stan:naBoisku({ G = G }) end end
	p.stan:wyjdzNaBoisko()
	p.stan:ustaw(0, kamera.CFrame)
end
local KROK = %(krok)s
local O, C = buduj(false), buduj(true)
local T = O.tempo
local KON = T.KONIEC_SCENY
wejdz(O) wejdz(C)
local function porownajSceny(co, p, wzor, od, do_, coKlatke)
	local zlych, opis = 0, ""
	for i = 0, math.floor((do_ - od) / KROK) do
		local t = od + i * KROK
		if coKlatke then coKlatke(t) end
		local r, o = roznice((klatka(p, t)), (klatka(wzor, t)))
		if r > 0 then zlych += 1 opis = ("%%.2f s: %%s"):format(t, o) end
	end
	spr(zlych == 0, co .. ": inaczej w " .. zlych .. " klatkach, na końcu " .. opis)
end
local function scena(co, p, stuka, koniec) -- cały strzał: stuka = true (przebił), false (za mało albo zwykły); koniec: chwila sceny, w której gracz ją pomija
	para = p
	Skladanka.sily(p, 90, 100) Skladanka.sily(O, 90, 100) Skladanka.sily(C, 90, 100)
	wejdz(p)
	porownajSceny(co .. ", do okna", p, O, 0, T.TAP.od)
	if p.drugi then
		for i = 0, 6 do -- okno: słowa i rosnąca siła
			local s = T.TAP.od + (T.TAP.do_ - T.TAP.od) * i / 6
			Skladanka.sily(para, 90 + i, 100)
			Skladanka.dogrywka(para, { faza = "tap", t = i / 3, stuk = 0.05 * i, znika = 0 })
			local _, n = klatka(para, s)
		end
		Skladanka.dogrywka(para, { faza = if stuka then "moc" else "slabo", t = 0.4, stuk = 0.4, znika = 0.5 })
		klatka(para, T.TAP.zamiana)
		Skladanka.dogrywka(para, nil)
	end
	if stuka then -- liczba, która przebiła bramkarza, zostaje do końca, także w drugim wyniku
		Skladanka.sily(p, 106, 100) Skladanka.sily(C, 106, 100)
	else
		Skladanka.sily(p, 90, 100)
	end
	if stuka then
		para = Skladanka.zamien(para, T.TAP.zamiana)
		spr(para ~= p and para.gol == true, co .. ": po zamianie gra gol")
		klatka(para, T.TAP.zamiana)
		for i = 0, 40 do C.stan:ustaw(T.TAP.zamiana * i / 40, C.stan:ujecie(T.TAP.zamiana * i / 40)) end -- wzór też gra od początku, jak w grze: część, której strzał akurat nie rusza, stoi tam, gdzie ją zostawił
		porownajSceny(co .. ", po zamianie", para, C, T.TAP.zamiana + 0.46, koniec or KON)
	else
		porownajSceny(co .. ", do końca", para, O, T.TAP.zamiana, KON)
	end
	Skladanka.schowaj(para)
	para = nil
	local n, _, nazwy = widoczne(workspace)
	spr(n == 0, co .. ": po scenie zostało na ekranie " .. n .. " części: " .. nazwy)
end
O.stan.dom.Parent, C.stan.dom.Parent = nil, nil -- wzory nie stoją w świecie
local stalych, pusto = licz(), #workspace:GetDescendants()
local A = buduj(false)
local poA = licz()
local klatek = robotnik(dobuduj, A)
spr(A.drugi ~= nil and A.drugiGotowy == true, "drugi wynik powstał")
print(("SIATKI|%%d|%%d"):format(poA - stalych, licz() - stalych)) -- żywe siatki pary: sam pierwszy wynik, oba
spr(licz() - stalych + 1 + shared.C11Naraz <= 8, "żywych siatek z boiskiem i kolejką: " .. licz() - stalych + 1 + shared.C11Naraz)
spr((widoczne(workspace)) == 0, "świeża para czeka pod wyspą")
scena("przebił", A, true)
scena("za mało stuknięć po poprzednim golu", A, false)
scena("przebił drugi raz, pominięte na napisie", A, true, T.scena(T.NAPIS) + 0.5)
scena("zwykły strzał po pominiętym golu", A, false)
local przed = shared.C11Naraz
robotnik(Skladanka.zwolnij, A)
spr(shared.C11Naraz == 5, "kolejka siatek wróciła do 5, jest " .. shared.C11Naraz)
spr(#workspace:GetDescendants() == pusto, "po zwolnieniu w świecie nic nie zostało: " .. #workspace:GetDescendants() - pusto)
spr(licz() == stalych, "po zwolnieniu nie ma żywych siatek pary: " .. licz() - stalych)

-- gracz strzela, zanim drugi wynik powstał: budowa idzie dalej w tle i niczego nie widać
local B = buduj(false)
para = B
Skladanka.sily(B, 90, 100)
wejdz(B)
ROB = coroutine.create(function() dobuduj(B) end)
local wTrakcie = 0
porownajSceny("budowa drugiego w czasie strzału", B, O, 0, KON, function()
	for _ = 1, 4 do
		if coroutine.status(ROB) ~= "dead" then
			local ok, e = coroutine.resume(ROB)
			if not ok then error(e, 0) end
		end
	end
	if B.drugi then wTrakcie += 1 end
end)
spr(wTrakcie > 0 and not B.drugiGotowy, "drugi wynik powstał w czasie strzału i czeka na jego koniec")
Skladanka.schowaj(B)
para = nil
while coroutine.status(ROB) ~= "dead" do local ok, e = coroutine.resume(ROB) if not ok then error(e, 0) end end
ROB = nil
spr(B.drugiGotowy == true, "po strzale drugi wynik gotowy")
do local n, _, nazwy = widoczne(workspace) spr(n == 0, "po budowie w tle zostało na ekranie " .. n .. ": " .. nazwy) end
scena("przebił po budowie w tle", B, true)
robotnik(Skladanka.zwolnij, B)
spr(#workspace:GetDescendants() == pusto and licz() == stalych, "druga para zwolniona")

-- drugi wynik się nie zbudował: zostaje zwykły strzał
local D = buduj(false)
ZEPSUTE = "Strzal"
robotnik(dobuduj, D)
ZEPSUTE = nil
spr(D.drugi == nil and D.bezDrugiego == 1 and ostrzezen == 1, "nieudany drugi wynik zgłoszony raz")
spr(shared.C11Naraz == 5, "po nieudanej próbie kolejka siatek jak przedtem: " .. shared.C11Naraz)
scena("strzał po nieudanej budowie drugiego", D, false)
robotnik(dobuduj, D)
spr(D.drugiGotowy == true, "druga próba się udała")
scena("przebił po drugiej próbie", D, true)
robotnik(Skladanka.zwolnij, D)
spr(#workspace:GetDescendants() == pusto and licz() == stalych, "trzecia para zwolniona")
do -- wzory dalej całe: żadna para nie oddała cudzej siatki
	local _, a = widoczne(O.stan.dom)
	local _, b = widoczne(C.stan.dom)
	spr(a + b == 0, "wzory rysują oddane siatki: " .. a + b)
end
print(("SKLADANKA|%%d|%%d|%%d"):format(zle, klatek, NAJWIECEJ))
print("KONIEC")
'''


def program_skladanki(atak, obrona, krok="0.25"):
    czytaj = lambda *p: open(os.path.join(*p), encoding="utf-8").read()
    out = [czytaj(TU, "rbx.luau"), DRZEWO]
    for rodzic, kat in (("skrypt(\"Wspolne\", PO, nil)", "Wspolne"), ("folder(\"%s\", folder(\"Ataki\", PO))" % atak, os.path.join("Ataki", atak)), ("folder(\"%s\", folder(\"Obrony\", PO))" % obrona, os.path.join("Obrony", obrona))):
        out.append("do local R = " + rodzic)
        for f in sorted(os.listdir(os.path.join(P.P, kat))):
            m = 'function(script)\n%s\nend' % czytaj(P.P, kat, f)
            out.append("R.Zrodlo = " + m if f == "init.luau" else 'skrypt("%s", R, %s)' % (f[:-5], m))
        out.append("end")
    for n in ("BoiskoDane", "Skladanka"):
        out.append('ZR.%s = function(script)\n%s\nend' % (n, czytaj(WSP, n + ".luau")))
    out.append((KOD[KOD.index("local skroty"):KOD.index("local O = zbuduj(false)")] % {}))
    gra = czytaj(os.path.dirname(P.P), "klient", "init.client.luau")
    dob = gra[gra.index("local function dobuduj(p)"):gra.index("local function pewnie(co, f)")]
    out.append(SKLADANKA % dict(atak=atak, obrona=obrona, krok=krok, dobuduj=dob))
    return "\n".join(out)

def para(q):  # krok None: próba Skladanki
    a, o, krok = q
    fd, p = tempfile.mkstemp(suffix=".luau", prefix="tap_%s_%s_" % (a, o))
    os.close(fd)
    try:
        open(p, "w", encoding="utf-8", newline="\n").write(program(a, o, krok) if krok else program_skladanki(a, o))
        blad = P.luau(p, p + ".txt", 900)
        wy = open(p + ".txt", encoding="utf-8").read()
    except Exception as e:  # noqa: BLE001
        blad, wy = repr(e), ""
    for f in (p, p + ".txt"):
        if os.path.exists(f):
            os.remove(f)
    return a, o, blad.strip()[:600], wy, krok


def main():
    a, op = sys.argv[1:], {"--strzal": None, "--obrona": None, "--procesy": "2", "--krok": "0.05", "--czesc": "1/1"}
    for k in list(op):
        if k in a:
            i = a.index(k); op[k] = a[i + 1]; del a[i:i + 2]
    at, ob = lista("Ataki"), lista("Obrony")
    if op["--strzal"] or op["--obrona"] or "--wszystkie" in a:
        pary = [(x, y) for x in (op["--strzal"] or ",".join(at)).split(",") for y in (op["--obrona"] or ",".join(ob)).split(",")]
    else:
        pary = [("zwykly", "zwykla")] + [(x, ob[(i * 4 + 1) % len(ob)]) for i, x in enumerate(at)] + [("dzwiek", "fala")]
    zle, sprawdzone = 0, set()
    for x, y in pary:
        for z in zalezne(x, y):
            if z not in sprawdzone:
                sprawdzone.add(z); zle += 1
                print("ŹLE %s + %s: moduł wspólny zależy od wyniku: %s" % (x, y, z))
    koszt, uwagi = [], set()
    prace = [(x, y, op["--krok"]) for x, y in pary]
    if not op["--strzal"] and not op["--obrona"]:
        prace = [(x, y, None) for x, y in (("klebek", "tytan"), ("zwykly", "zwykla"), ("dzwiek", "fala"), ("final", "dzwon"))] + prace
    k, n = map(int, op["--czesc"].split("/"))
    prace = prace[k - 1::n]
    with cf.ThreadPoolExecutor(int(op["--procesy"])) as ex:
        for x, y, blad, wy, krok in ex.map(para, prace):
            opis = []
            if not krok:
                w = re.search(r"SIATKI\|(\d+)\|(\d+)[\s\S]*SKLADANKA\|(\d+)\|(\d+)\|(\d+)", wy)
                zla = [l for l in wy.splitlines() if l.startswith(("ŹLE", "UWAGA"))]
                if blad or not w or zla:
                    zle += 1
                    print("ŹLE Skladanka, %s + %s: %s" % (x, y, " / ".join(zla)[:900] or "BŁĄD " + (blad or wy[-300:])), flush=True)
                else:
                    print("Skladanka, %s + %s: dobrze; żywych siatek %s, z drugim wynikiem %s; drugi powstaje w %s kawałkach" % (x, y, w[1], w[2], w[4]), flush=True)
                continue
            if blad or "KONIEC" not in wy:
                opis.append("BŁĄD " + (blad or wy[-300:]))
            for l in wy.splitlines():
                c = l.split("|")
                if c[0] == "KOSZT":
                    koszt.append((x, y, *map(int, c[1:])))
                elif c[0] == "PRZESUW":
                    if float(c[3]) > PRZESUW and c[4] == "widać":
                        opis.append("%s przejeżdża %s studa w ułamku sekundy po zamianie, z miejsca %s" % (c[1], c[3], c[2]))
                elif l.startswith("UWAGA") and "zabrak" in l:  # za mała pula kostek w samym strzale albo obronie: tak samo jest bez stukania, pilnuje tego skille_test.py
                    uwagi.add("UWAGA %s + %s: %s" % (x, y, l[5:200].strip()))
                elif l.startswith("UWAGA"):  # wyjątek w środku sceny (`probuj` w Wspolne/init.luau)
                    opis.append(l[:200])
                elif len(c) == 6 and int(c[2]) and c[0] == "oba do zamiany":  # tego gracz nie widzi: do zamiany gra tylko pierwszy wynik; liczy się skok
                    if "-v" in a:
                        print("  %s + %s: do zamiany różnią się w %s s: %s" % (x, y, c[3], c[4]))
                elif len(c) == 6 and int(c[2]):
                    opis.append("%s: różnica w %s s (%s z %s klatek), na końcu: %s" % (c[0], c[3], c[2], c[1], c[4]))
            zle += bool(opis)
            for z in opis:
                print("ŹLE %s + %s: %s" % (x, y, z), flush=True)
            if "-v" in a:
                print("  %s + %s sprawdzone" % (x, y), koszt[-1:], flush=True)
    if koszt:
        sr = lambda i: sum(k[i] for k in koszt) / len(koszt)
        naj = max(koszt, key=lambda k: k[5])
        print("koszt: pierwszy wynik śr. %d siatek i %d tys. trójkątów, drugi śr. %d siatek i %d tys. (najwięcej %s + %s: %d siatek, %d tys.)"
              % (sr(2), sr(3) / 1000, sr(4), sr(5) / 1000, naj[0], naj[1], naj[4], naj[5] / 1000))
    for z in sorted(uwagi):
        print(z)
    print("tap: %d prób, złych %d | %s" % (len(prace), zle, "BŁĘDY" if zle else "WSZYSTKO DOBRZE"))
    sys.exit(1 if zle else 0)


if __name__ == "__main__":
    main()
