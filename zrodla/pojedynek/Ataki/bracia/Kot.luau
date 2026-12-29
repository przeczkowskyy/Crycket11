--!native
-- Bracia z Red Thread: rudy kotek gracza i jego czarny brat (DaneKota i DaneBrata: modele/skille/bracia_kot.py; model kotka bez zmian, inne są tylko barwy, koszulka i miny).
-- Kot.nowy(dom, skala) to rudy, Kot.nowy(dom, skala, nil, DaneBrata) to czarny. Co kto robi w chwili t (miejsce, poza, mina), mówi Plan.luau; ten plik tylko ustawia kości.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local DaneB = require(script.Parent.DaneBrata)
local Czas = require(script.Parent.Czas)
local Plan = require(script.Parent.Plan)
local gladko, mix, udzial, wyjscie, sprezyscie = L.gladko, L.mix, L.udzial, L.wyjscie, L.sprezyscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, min, max, sqrt, abs = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.sqrt, math.abs
local Y = Vector3.yAxis
local TAU = 2 * pi
local P = {}
P.__index = P
local UDO, GOLEN = 0.30, 0.27
P.SKALA = 1.6
P.DLUGOSC = 16
function P.czas(t) return t end -- wszystko w czasie sceny
P.SCENA = nil -- { miejsce, przód, prawo } na boisku: tam bracia kończą scenę; podaje Strzal.ujecie

local function hex(s) return Color3.fromHex(s) end
local function siatka(d, barwy) -- część w skali 1, bez rodzica
	local em = L.siatka()
	local r = 0
	for _, x in d.v do r = max(r, abs(x) / 1000) end
	L.naroza(em, r + 0.02)
	local kol = {}
	for i, b in barwy do kol[i] = em:AddColor(hex(b), 1) end
	local function w(i) return em:AddVertex(V3(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000) end
	for i = 1, #d.t, 4 do
		local c = kol[d.t[i + 3]]
		em:SetFaceColors(em:AddTriangle(w(d.t[i]), w(d.t[i + 1]), w(d.t[i + 2])), { c, c, c })
	end
	local m = L.czesc(em, if d.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, 0)
	if d.neon then m.Color = RGB(205, 205, 210) end
	return m
end
local function zDanych(Dane, d, klucz) -- siatki braci powstają raz: czarny brat jest w golu i w obronie, a jego głowa jeszcze na planszy
	local g = Dane.gotowe
	if not g then return siatka(d, Dane.barwy) end
	while g[klucz] == "budowa" do task.wait() end
	if not g[klucz] then
		g[klucz] = "budowa"
		local ok, m = pcall(siatka, d, Dane.barwy)
		g[klucz] = if ok then m else nil
		if not ok then error(m, 0) end
	end
	return g[klucz]:Clone()
end
-- cz: { m, k = kość, n = nazwa dodatku, b = rozmiar w skali 1 }; dodatki stoją na liście przed ciałem: Klocki.pozy bierze z każdej kości ostatni wpis, a to ma być prawdziwy tułów i głowa
local function bezDolu(k) return not (k:find("Leg") or k:find("Foot") or k:find("Tail")) end
function P.nowy(dom, skala, wzor, dane, popiersie) -- wzor: gotowy kotek, z którego plansza kopiuje siatki; dane: inny strój (bramkarz, brat); popiersie: bez nóg i ogona
	local Dane = dane or DaneK
	local s = setmetatable({ k = skala, cz = {}, st = {}, rodz = {}, cs = {} }, P)
	s.kto = if wzor then wzor.kto elseif Dane == DaneK then "rudy" elseif Dane.dodatki then "czarny" else nil -- nil: bramkarz
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	local function wpisz(m, k, b, n)
		local c = { m = m, k = k, b = b, n = n }
		m.Name, m.Size, m.Parent = "Kotek", b * skala, dom
		table.insert(s.cz, c)
		if n then
			c.wid, m.Transparency = false, 1
			s.cs[n] = c
		end
	end
	if wzor then
		for _, c in wzor.cz do
			if not (c.k:find("Leg") or c.k:find("Foot") or s.kto and c.k:find("Tail")) then wpisz(c.m:Clone(), c.k, c.b, c.n) end
		end
	else
		for i, d in Dane.dodatki or {} do
			if popiersie and d.cz == "Szal" then continue end
			local m = zDanych(Dane, d, "d" .. i)
			wpisz(m, d.kosc, m.Size, d.cz)
		end
		for i, d in Dane.siatki do
			if d.boisko or popiersie and not bezDolu(d.kosc) then continue end -- nieruchomy szalik kotka z boiska
			local m = zDanych(Dane, d, i)
			wpisz(m, d.kosc, m.Size)
		end
	end
	if s.kto then
		if s.cs.Szal then s.cs.Szal.m.Color = RGB(222, 42, 62) end
		if wzor and s.kto == "rudy" then -- plansza: przy siłowaniu zza kotka wychyla się brat i obaj ciągną tę samą nitkę
			local f = Instance.new("Folder")
			f.Name = "Brat"
			s.drugi = P.nowy(f, skala * 1.06, nil, DaneB, true)
			s.drugi.f, s.drugi.dom = f, dom
			s.nitka = {}
			for i = 1, 2 do
				local m = L.kopia("kostka", f)
				m.Name, m.Material, m.Color, m.Transparency = "NitkaPlanszy", Enum.Material.Neon, L.E(RGB(255, 40, 54)), 0
				s.nitka[i] = m
			end
		end
		return s
	end
	local function klocek(rozm, kolor, mat)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material = "Kotek", rozm, kolor, mat or Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Parent = dom
		return p
	end
	if wzor then
		s.pow = {}
		for _, x in { -0.43, 0.43 } do
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFB43C"), Enum.Material.Neon) })
		end
	else
		s.oczy = {}
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")), b = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")) })
		end
	end
	return s
end

function P:ustaw_miejsce(O, przod, prawo) self.O, self.f, self.r = O, przod, prawo end
function P.przod(t) return -Plan.ruch("rudy", t).m.Position.Z end -- gdzie stoi: wzdłuż strzału
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = L.W(R[c.n or c.k] or R[c.k] or R.Head) end end
function P:_od(a, b) return CF((self.st[b] - self.st[a]) * self.k) end -- staw b względem stawu a, w spoczynku
function P:_skala(q) -- q: ułamek pełnej wielkości; tylko popiersia na planszy, żeby zmieściły się obie głowy
	self.k0 = self.k0 or self.k
	if self.k == self.k0 * q then return end
	self.k = self.k0 * q
	for _, c in self.cz do c.m.Size = c.b * self.k end
end

-- uszy, ogon i ręce: wspólne dla całej postaci i zbliżenia
function P:_dodatki(R, t, ucho, ogon, wyzej) -- wyzej: o ile stopni ogon jest podniesiony
	for i, n in { "LeftEar", "RightEar" } do
		local z = if i == 1 then 1 else -1
		R[n] = R.Head * self:_od("Head", n) * KAT(rad(ucho + 2.5 * sin(t * TAU / P.DLUGOSC * 15 + i)), 0, rad(z * 3 * sin(t * TAU / P.DLUGOSC * 12 + i * 2)))
	end
	if ogon then
		local w = TAU / P.DLUGOSC
		R.Tail = R.LowerTorso * self:_od("LowerTorso", "Tail") * KAT(rad(6 * sin(t * w * 10) + (wyzej or 0)), rad(14 * sin(t * w * 10 + 0.6) + ogon), 0)
		R.TailTip = R.Tail * self:_od("Tail", "TailTip") * KAT(rad(9 * sin(t * w * 10 - 0.7)), 0, rad(12 * sin(t * w * 10 - 0.4)))
	end
end
function P:_reka(R, n, przod, bok, lok, wyd, skr) -- wyd: o ile ręka się wyciąga (bramkarz w paradzie), skr: o ile przedramię zgina się do środka
	wyd = (wyd or 0) * self.k
	local z = if n == "Right" then 1 else -1
	local bark = R.UpperTorso * self:_od("UpperTorso", n .. "UpperArm") * KAT(rad(przod), 0, rad(z * bok))
	R[n .. "UpperArm"] = bark
	R[n .. "LowerArm"] = bark * CF(0, -0.55 * wyd, 0) * self:_od(n .. "UpperArm", n .. "LowerArm") * KAT(0, rad(z * (skr or 0)), 0) * KAT(rad(lok), 0, 0)
	R[n .. "Hand"] = R[n .. "LowerArm"] * CF(0, -0.45 * wyd, 0) * self:_od(n .. "LowerArm", n .. "Hand") * KAT(rad(lok * 0.15), 0, 0)
end
-- udo i goleń do kostki `st` (odwrotna kinematyka); zwraca kostkę w zasięgu nogi i kolano
function P:_noga(R, n, st)
	local K, bio = self.k, R.LowerTorso
	local H = (bio * self:_od("LowerTorso", n .. "UpperLeg")).Position
	local d = st - H
	local U, G = UDO * K, GOLEN * K
	local dl = math.clamp(d.Magnitude, 0.15 * K, U + G - 0.004)
	local e = d.Unit
	st = H + e * dl
	local x0 = (U * U - G * G + dl * dl) / (2 * dl)
	local kol = H + e * x0 + bio.RightVector:Cross(e).Unit * sqrt(max(0, U * U - x0 * x0))
	local function kosc(p, q)
		local y = (p - q).Unit
		local x = bio.RightVector
		return CFrame.fromMatrix(p, (x - y * x:Dot(y)).Unit, y)
	end
	R[n .. "UpperLeg"], R[n .. "LowerLeg"] = kosc(H, kol), kosc(kol, st)
	return st, kol
end

---------------------------------------------------------------- miny braci: najwyżej jedna para oczu i jedna buzia; szalik na barkach osobno
local OCZY, BUZIE = { "Zacisk", "Luki", "Smiale", "Lod", "Zmruz" }, { "Krzyk", "Smiech" }
function P:_widac(n, jest)
	local c = self.cs[n]
	if c and c.wid ~= jest then
		c.wid = jest
		c.m.Transparency = if jest then 0 else 1
	end
end
function P:_mina(oczy, buzia, szal)
	if self.kto == "czarny" and oczy == nil then oczy = "Lod" end
	for _, n in OCZY do self:_widac(n, n == oczy) end
	for _, n in BUZIE do self:_widac(n, n == buzia) end
	self:_widac("Szal", szal == true)
end
function P:barwaSzalika(c) if self.cs.Szal then self.cs.Szal.m.Color = c end end

---------------------------------------------------------------- zbliżenie na planszy
-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	if self.kto then return self:_portret(gl, t, otw, zmruz) end
	local R = {}
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * KAT(rad(4), rad(-10), 0) * CF(0, 0.012 * sin(t * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
	R.LowerTorso = R.UpperTorso * self:_od("LowerTorso", "UpperTorso"):Inverse()
	for _, n in { "Right", "Left" } do
		local r = if n == strona then reka else 0.25 * reka
		self:_reka(R, n, mix(-6, 74, r), mix(14, 20, r), mix(24, 50, r))
	end
	self:_dodatki(R, t, mix(-14, 3, otw) + ucho, 0)
	for _, p in self.pow do
		local h = mix(0.50, 0.10 + 0.13 * zmruz, otw)
		p.lid.Size = V3(0.42, h, 0.04) * self.k
		p.lid.CFrame = gl * CF(V3(p.x, 0.37 - h / 2, -0.835) * self.k)
		p.rz.CFrame = gl * CF(V3(p.x, 0.37 - h, -0.838) * self.k) * KAT(0, 0, rad(if p.x > 0 then 7 + 9 * zmruz else -7 - 9 * zmruz) * otw)
		p.sw.Size = V3(0.22, 0.09 * max(0.05, otw), 0.02) * self.k
		p.sw.CFrame = gl * CF(V3(p.x, -0.03, -0.80 - 0.02 * otw) * self.k)
	end
	self:_poloz(R)
end
-- PORTRET STRZELCA. Zapowiedź (w < 3): woła „RED!!” z łapami przy buzi, potem patrzy śmiało. Starcie: ciągnie nitkę z całych sił, a zza niego wychyla się brat i ciągnie razem z nim.
local ZAPOWIEDZ = 0.62 -- Wspolne/Starcie.luau: zapowiedź liczy czas od 0,62, a starcie od 5,20 i dodaje 3
function P:_popiersie(gl, te, wola, drzy, zmruz, starcie) -- jeden z braci od pasa w górę
	local R = {}
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * KAT(rad(4 + drzy), rad(-10), 0) * CF(0, 0.012 * sin(te * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
	R.LowerTorso = R.UpperTorso * self:_od("LowerTorso", "UpperTorso"):Inverse()
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		self:_reka(R, n, mix(52, 112, wola) + drzy * z, mix(6, -8, wola), mix(70, 62, wola), mix(0.10, 0.30, wola), mix(26, 40, wola))
	end
	self:_dodatki(R, te, mix(3, -20, max(wola, zmruz)), nil)
	self:_mina(if starcie then (if zmruz > 0.5 then "Zacisk" elseif self.kto == "rudy" then "Smiale" else "Zmruz") elseif wola > 0.5 then "Zacisk" else "Smiale", if wola > 0.5 or zmruz > 0.5 then "Krzyk" else nil, false)
	self:_poloz(R)
	return R
end
local BRAT_OD = 5.62 -- brat wychyla się, gdy plansza już stoi
function P:_portret(gl, w, otw, zmruz)
	local starcie = w >= 3
	local te = if starcie then w + 2.2 else w + ZAPOWIEDZ
	local wola = if starcie then 0 else 1 - gladko(1.75, 2.05, te)
	local x = if starcie then sprezyscie(udzial(BRAT_OD, BRAT_OD + 0.30, te)) else 0
	local k = self.k0 or self.k
	self:_skala(1 - 0.27 * x)
	gl *= CF(-0.50 * k * x, -0.30 * k * x, 0) * KAT(0, 0, rad(-5 * x)) -- robi mu miejsce
	local R = self:_popiersie(gl, te, wola, if starcie then 1.2 * sin(te * 31) else 0, zmruz, starcie)
	local b = self.drugi
	if not b then return end
	local jest = starcie and te > BRAT_OD - 0.05
	if b.jest ~= jest then
		b.jest = jest
		b.f.Parent = if jest then b.dom else nil
	end
	if not jest then return end
	b:_skala(0.72)
	local RB = b:_popiersie(gl * CF(mix(0.3, 0.86, x) * k, mix(-0.4, 0.80, x) * k, 0.80 * k) * KAT(rad(-4), rad(-8), rad(13)), te + 0.4, 0, 1.4 * sin(te * 29 + 1), zmruz, true)
	-- nitka: z łap brata do łap kotka i dalej, poza krawędź planszy
	local function lapa(Q, n, kk) return Q[n .. "Hand"] * V3(0, -0.12 * kk, -0.12 * kk) end
	local p = { lapa(RB, "Left", b.k), lapa(R, "Left", self.k), gl * V3(-4.2 * k, -1.5 * k + 0.05 * k * sin(te * 53), -1.0 * k) }
	for i, m in self.nitka do
		local d = p[i + 1] - p[i]
		m.Size = V3(0.13 * k, 0.13 * k, d.Magnitude)
		m.CFrame = L.W(CFrame.lookAlong((p[i] + p[i + 1]) / 2, d.Unit, Y))
	end
end

---------------------------------------------------------------- cały kotek w chwili sceny t
function P:ustaw(te)
	local t = te % Czas.D
	local w = Plan.ruch(self.kto, t)
	local s = if w.sc then P.SCENA else nil
	if s then
		L.naBoisku(function() self:_ustaw(t, w, s[1], s[2], s[3]) end)
	else
		self:_ustaw(t, w, self.O, self.f, self.r)
	end
end
function P:_ustaw(t, w, O, f, r)
	local K, R, p = self.k, {}, w.poza
	local baza = CFrame.fromMatrix(O, r, Y)
	local od = sin(t * TAU / P.DLUGOSC * 8 + (if self.kto == "rudy" then 0 else 1.7))
	local mied = baza * w.m * KAT(rad(-0.35 * p.tp), 0, rad(0.4 * p.tr))
	local tul = mied * self:_od("LowerTorso", "UpperTorso") * KAT(rad(-0.75 * p.tp), rad(p.ty), rad(0.6 * p.tr)) * CF(0, 0.015 * od, 0)
	R.LowerTorso, R.UpperTorso = mied, tul
	R.Head = tul * self:_od("UpperTorso", "Head") * KAT(0, rad(-0.8 * p.ty + p.gy), 0) * KAT(rad(0.85 * p.tp + p.gp), 0, rad(p.gr + 1.5 * od))
	self:_reka(R, "Right", p.pp, p.pb, p.pl, p.pw, p.ps)
	self:_reka(R, "Left", p.lp, p.lb, p.ll, p.lw, p.ls)
	self:_dodatki(R, t, p.uc, p.og, p.ow)
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local pf, py, px, pk = if i == 1 then p.pf else p.lf, if i == 1 then p.py else p.ly, if i == 1 then p.px else p.lx, if i == 1 then p.pk else p.lk
		local wolna = mied * self:_od("LowerTorso", n .. "UpperLeg") * CF(px * z * K, py * K, -pf * K) * KAT(rad(pk), 0, 0) -- stopa względem biodra
		local cf = wolna
		if w.stoi and w.stoi[4] > 0 then
			local a = rad(w.stoi[3])
			local stoi = baza * CF(w.stoi[1] + cos(a) * 0.3 * K * z, 0.18 * K, w.stoi[2] + sin(a) * 0.3 * K * z) * KAT(0, -a, 0)
			cf = wolna:Lerp(stoi, w.stoi[4])
		end
		local st = self:_noga(R, n, cf.Position)
		R[n .. "Foot"] = CF(st) * cf.Rotation
	end
	self:_mina(w.oczy, w.buzia, w.szal)
	self.oczyT = w.oczy
	self:_poloz(R)
	self.lapy = { R.RightHand * V3(0, -0.12 * K, -0.10 * K), R.LeftHand * V3(0, -0.12 * K, -0.10 * K) } -- gdzie trzymają szalik (układ, w którym liczono: scena albo boisko)
	self.tul, self.glowa = tul, R.Head
	self.dlon = self.lapy[1]
end
return P
