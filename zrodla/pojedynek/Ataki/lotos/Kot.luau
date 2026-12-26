--!native
-- Strzelec Silent Lotus: rudy kot gracza w białym płaszczu ze złotym brzegiem i długim trenem (DaneKota.luau: modele/skille/lotos_kot.py).
-- Podchodzi, kłania się i klęka przy piłce z zamkniętymi oczami. Ani razu nie kopie: wyciąga łapę i tylko dotyka.
-- Po golu stoi blisko kamery, tyłem do rozkwitającego lotosu (miejsce daje Strzal.luau: P.SCENA), i dopiero na końcu otwiera jedno oko. Po obronie opuszcza głowę.
-- Budowę, rękę, nogę i portret bierze stąd także Bramkarz.luau. Każda kość to jedna siatka, stopy mają własne tory, kolana liczy odwrotna kinematyka.
local L = require(script.Parent.Klocki)
local DaneK = require(script.Parent.DaneKota)
local Czas = require(script.Parent.Czas)
local gladko, klucze, mix, udzial = L.gladko, L.klucze, L.mix, L.udzial
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, rad, pi, min, max, sqrt = math.sin, math.cos, math.rad, math.pi, math.min, math.max, math.sqrt
local P = {}
P.__index = P
local UDO, GOLEN = 0.30, 0.27
P.SKALA = 1.6
P.STRONA = 1 -- po której stronie lotu stoi kamera (Strzal.luau): −1 to cała poza odbita w lustrze

-- MAPA przelicza czas efektu na czas kluczy (przy samym kopnięciu 1:1).
P.DLUGOSC = 9.4
local MAPA = { { 0, 0 }, { 0.3, 0.26 }, { 1.0, 0.94 }, { 1.5, 1.43 }, { 2.2, 2.1 }, { 3.1, 3.0 }, { 3.55, 3.45 }, { 4.6, 4.2 }, { 10.4, 4.45 }, { 11.3, 4.72 }, { 11.85, 5.25 }, { 13.0, 6.4 }, { 15.0, 8.4 }, { 15.7, 9.1 }, { 16, 9.4 } }
function P.czas(t) return klucze(MAPA, t, 2) end
-- czas, przód, wysokość bioder, obrót ku kamerze, pochylenie, skręt barków, prawa ręka (przód, bok, łokieć), lewa ręka, głowa: obrót, pochylenie
local CIALO = {
	{ 0.00, -4.60, 1.10, 0, 4, 0, 6, 12, 20, 6, 12, 20, 0, 0 },
	{ 0.30, -4.30, 1.12, 8, 3, 0, 34, -8, 70, 34, -8, 70, 0, 0 }, -- idzie z łapami schowanymi w rękawach
	{ 0.70, -3.20, 1.10, 26, 2, 0, 26, -12, 62, 26, -12, 62, 0, -2 },
	{ 1.05, -2.82, 1.12, 44, 0, 0, 26, -12, 62, 26, -12, 62, 0, 0 },
	{ 1.35, -2.82, 1.04, 50, 24, 0, 24, 2, 30, 24, 2, 30, 0, -10 }, -- ukłon
	{ 1.75, -2.87, 0.86, 54, 6, 0, 26, 0, 24, 26, 0, 24, 0, -4 }, -- klęka
	{ 2.10, -2.87, 0.82, 54, 3, 0, 24, -2, 26, 24, -2, 26, 0, -5 },
	{ 2.52, -2.87, 0.82, 50, 4, 0, 24, -2, 26, 24, -2, 26, 0, -6 }, -- cisza
	{ 2.78, -2.84, 0.84, 34, 5, 4, 52, 6, 50, 24, -2, 28, -6, -4 }, -- łapa unosi się z rękawa
	{ 3.00, -2.72, 0.88, 22, 11, 10, 80, 2, 4, 20, 2, 26, -10, -4 }, -- dotknięcie
	{ 3.22, -2.68, 0.90, 20, 12, 12, 90, 0, 0, 18, 2, 24, -8, -2 }, -- łapa zostaje w powietrzu
	{ 3.70, -2.70, 0.94, 20, 8, 10, 94, 2, 0, 16, 2, 24, -6, 0 },
	{ 4.20, -2.62, 1.04, 20, 4, 0, 60, 0, 30, 20, 0, 30, 0, 0 }, -- wstaje
	{ 4.48, -2.62, 1.10, 20, 2, 0, 26, -12, 62, 26, -12, 62, 0, -4 }, -- w siłowaniu stoi nieruchomo, łapy w rękawach
	{ 5.60, -2.62, 1.10, 18, 2, 0, 26, -12, 62, 26, -12, 62, 0, -5 }, -- gol: nawet się nie obejrzał
	{ 6.40, -2.62, 1.12, 14, 0, 0, 26, -12, 62, 26, -12, 62, 0, -1 },
	{ 6.75, -2.62, 1.12, 10, 0, 0, 26, -12, 62, 26, -12, 62, 5, 4 }, -- zerka jednym okiem
	{ 7.60, -2.62, 1.10, 8, 1, 0, 26, -12, 62, 26, -12, 62, 5, 3 },
	{ 8.30, -4.40, 1.08, 0, 5, 0, 20, 4, 40, 20, 4, 40, 0, 0 },
	{ 9.40, -4.60, 1.10, 0, 4, 0, 6, 12, 20, 6, 12, 20, 0, 0 },
}
-- czas, przód, wysokość kostki, obrót stopy
local LEWA = {
	{ 0, -4.42, 0.29, 0 }, { 0.26, -4.42, 0.29, 0 }, { 0.44, -3.70, 0.48, 8 }, { 0.60, -3.00, 0.29, 16 }, { 0.86, -3.00, 0.29, 26 }, { 1.00, -3.02, 0.42, 40 }, { 1.14, -2.72, 0.29, 46 },
	{ 7.60, -2.72, 0.29, 26 }, { 8.40, -4.42, 0.29, 0 }, { 9.4, -4.42, 0.29, 0 },
}
local PRAWA = {
	{ 0, -4.86, 0.29, 0 }, { 0.44, -4.80, 0.29, 0 }, { 0.62, -3.90, 0.50, 14 }, { 0.80, -2.90, 0.29, 26 }, { 1.06, -2.80, 0.29, 40 }, { 1.24, -2.97, 0.36, 48 }, { 1.36, -2.92, 0.29, 50 },
	{ 7.60, -2.92, 0.29, 26 }, { 8.40, -4.86, 0.29, 0 }, { 9.4, -4.86, 0.29, 0 },
}
local OBROT = { { 0, 0 } }
if not Czas.GOL then -- obrona: cisza przegrała. Opuszcza głowę, wzdycha i kłania się bramkarzowi
	while CIALO[#CIALO][1] > 4.49 do table.remove(CIALO) end
	for _, w in {
		{ 4.80, -2.62, 1.08, 26, 6, 0, 36, -8, 80, 36, -8, 80, 0, -10 },
		{ 5.30, -2.62, 1.02, 28, 12, 0, 6, 8, 12, 6, 8, 12, 0, -20 },
		{ 6.10, -2.62, 1.00, 28, 13, 0, 4, 8, 10, 4, 8, 10, 4, -20 },
		{ 6.60, -2.62, 1.04, 20, 30, 0, 20, 0, 50, 20, 0, 50, 0, -10 }, -- ukłon
		{ 7.00, -2.62, 1.04, 18, 28, 0, 20, 0, 50, 20, 0, 50, 0, -10 },
		{ 7.60, -2.62, 1.10, 8, 2, 0, 30, -6, 70, 30, -6, 70, 0, 0 },
		{ 8.30, -4.40, 1.08, 0, 5, 0, 20, 4, 40, 20, 4, 40, 0, 0 },
		{ 9.40, -4.60, 1.10, 0, 4, 0, 6, 12, 20, 6, 12, 20, 0, 0 },
	} do table.insert(CIALO, w) end
end
local function podskok() return 0 end -- ani jednego podskoku: spokój to jego siła
-- wiatr na tren 0–1: lekki przy dotknięciu, mocny, gdy za plecami rozkwita lotos
local function wiatr(t)
	local x = 0.05 + 0.16 * gladko(2.9, 3.3, t) * (1 - gladko(3.9, 4.4, t))
	return if Czas.GOL then max(x, (0.80 - 0.45 * gladko(5.5, 6.6, t)) * gladko(5.02, 5.22, t) * (1 - gladko(7.4, 7.9, t))) else x
end
-- oczy zamknięte przez całą drogę i cały strzał; w: które oko (−1 to, które na końcu zerka)
local function zamkniete(t, w)
	local z = gladko(0.35, 0.7, t)
	if Czas.GOL then return z * (1 - (if w < 0 then gladko(6.60, 6.72, t) else 0)) * (1 - gladko(8.0, 8.3, t)) end
	return z * (1 - gladko(5.0, 5.2, t) + 0.55 * gladko(5.2, 5.5, t) * (1 - gladko(7.4, 7.8, t)))
end

local function hex(s) return Color3.fromHex(s) end
function P.nowy(dom, skala, wzor, dane) -- wzor: gotowy kotek, z którego plansza kopiuje siatki; dane: inny strój (bramkarz)
	local Dane = dane or DaneK
	local portret = wzor ~= nil
	local s = setmetatable({ k = skala, cz = {}, st = {}, rodz = {} }, P)
	for _, d in Dane.kosci do s.st[d[1]], s.rodz[d[1]] = V3(d[3], d[4], d[5]), d[2] end
	if wzor then
		for _, c in wzor.cz do
			if not (c.k:find("Leg") or c.k:find("Foot") or c.k:find("Peleryna") or c.k == "Spodnica") then
				local m = c.m:Clone()
				m.Size, m.Parent = c.m.Size * (skala / wzor.k), dom
				table.insert(s.cz, { m = m, k = c.k })
			end
		end
	else
		for _, d in Dane.siatki do
			local em = L.siatka()
			local r = 0
			for _, x in d.v do r = max(r, math.abs(x) / 1000) end
			L.naroza(em, r + 0.02)
			local kol = {}
			for i, b in Dane.barwy do kol[i] = em:AddColor(hex(b), 1) end
			local function w(i) return em:AddVertex(V3(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000) end
			for i = 1, #d.t, 4 do
				local c = kol[d.t[i + 3]]
				em:SetFaceColors(em:AddTriangle(w(d.t[i]), w(d.t[i + 1]), w(d.t[i + 2])), { c, c, c })
			end
			local m = L.czesc(em, if d.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, 0)
			if d.neon then m.Color = RGB(205, 205, 210) end
			m.Name, m.Size, m.Parent = "Kotek", m.Size * skala, dom
			table.insert(s.cz, { m = m, k = d.kosc })
		end
	end
	do
		if portret then s.pow = {} end
		local function klocek(rozm, kolor, mat)
			local p = Instance.new("Part")
			p.Name, p.Size, p.Color, p.Material = "Kotek", rozm, kolor, mat or Enum.Material.SmoothPlastic
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
			p.Parent = dom
			return p
		end
		if portret then
		for _, x in { -0.43, 0.43 } do
			table.insert(s.pow, { x = x, lid = klocek(V3(0.42, 0.5, 0.04), hex("F28A2E")), rz = klocek(V3(0.44, 0.06, 0.05) * skala, hex("1B1625")), sw = klocek(V3(0.22, 0.09, 0.02), hex("FFC23C"), Enum.Material.Neon) })
		end
		else
		s.oczy = {}
		for _, x in { -0.43, 0.43 } do -- powieka i dwie kreski roześmianego oka
			table.insert(s.oczy, { x = x, lid = klocek(V3(0.42, 0.5, 0.05), hex("F28A2E")), a = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")), b = klocek(V3(0.27, 0.08, 0.04), hex("1B1625")) })
		end
		end
	end
	return s
end

function P:ustaw_miejsce(O, przod, prawo) self.O, self.f, self.r = O, przod, prawo end
function P.przod(t) return klucze(CIALO, P.czas(t), 2) end -- gdzie stoi: wzdłuż strzału
function P:but(t) -- czubek prawej łapy
	t = P.czas(t)
	return self.O + self.f * (klucze(PRAWA, t, 2) + 0.7) + self.r * (0.3 * self.k) + V3(0, klucze(PRAWA, t, 3), 0)
end
function P:_poloz(R) for _, c in self.cz do c.m.CFrame = L.W(R[c.k] or R.Head) end end -- korona trzyma się głowy
function P:_od(a, b) return CF((self.st[b] - self.st[a]) * self.k) end -- staw b względem stawu a, w spoczynku

-- uszy, ogon i ręce: wspólne dla całej postaci i zbliżenia
function P:_dodatki(R, t, ucho, ogon)
	for i, n in { "LeftEar", "RightEar" } do
		local z = if i == 1 then 1 else -1
		R[n] = R.Head * self:_od("Head", n) * CFrame.Angles(rad(ucho + 2.5 * sin(t * 2 * pi / P.DLUGOSC * 9 + i)), 0, rad(z * 3 * sin(t * 2 * pi / P.DLUGOSC * 7 + i * 2)))
	end
	if ogon then
		local w = 2 * pi / P.DLUGOSC
		R.Tail = R.LowerTorso * self:_od("LowerTorso", "Tail") * CFrame.Angles(rad(6 * sin(t * w * 6)), rad(14 * sin(t * w * 6 + 0.6) + ogon), 0)
		R.TailTip = R.Tail * self:_od("Tail", "TailTip") * CFrame.Angles(rad(9 * sin(t * w * 6 - 0.7)), 0, rad(12 * sin(t * w * 6 - 0.4)))
	end
end
function P:_reka(R, n, przod, bok, lok, wyd, skr) -- wyd: o ile ręka się wyciąga (bramkarz w paradzie), skr: o ile przedramię zgina się do środka
	wyd = (wyd or 0) * self.k
	local z = if n == "Right" then 1 else -1
	local bark = R.UpperTorso * self:_od("UpperTorso", n .. "UpperArm") * CFrame.Angles(rad(przod), 0, rad(z * bok))
	R[n .. "UpperArm"] = bark
	R[n .. "LowerArm"] = bark * CF(0, -0.55 * wyd, 0) * self:_od(n .. "UpperArm", n .. "LowerArm") * CFrame.Angles(0, rad(z * (skr or 0)), 0) * CFrame.Angles(rad(lok), 0, 0)
	R[n .. "Hand"] = R[n .. "LowerArm"] * CF(0, -0.45 * wyd, 0) * self:_od(n .. "LowerArm", n .. "Hand") * CFrame.Angles(rad(lok * 0.15), 0, 0)
end

-- ucho: uszy położone do tyłu (stopnie); zmruz: 0–1 zaciśnięte oczy; reka: wyciągnięta łapa bliżej krawędzi, 0–1
function P:portret(gl, t, otw, ucho, zmruz, reka, strona)
	ucho, zmruz, reka = ucho or 0, zmruz or 0, reka or 0
	local R = {}
	R.Head = gl * CF(0, -0.75 * self.k, 0)
	R.UpperTorso = R.Head * CFrame.Angles(rad(4), rad(-10), 0) * CF(0, 0.012 * sin(t * 3), 0) * self:_od("UpperTorso", "Head"):Inverse()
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
		p.rz.CFrame = gl * CF(V3(p.x, 0.37 - h, -0.838) * self.k) * CFrame.Angles(0, 0, rad(if p.x > 0 then 7 + 9 * zmruz else -7 - 9 * zmruz) * otw)
		p.sw.Size = V3(0.22, 0.09 * max(0.05, otw), 0.02) * self.k
		p.sw.CFrame = gl * CF(V3(p.x, -0.03, -0.80 - 0.02 * otw) * self.k)
	end
	self:_poloz(R)
end

function P:_wir(t, przod) -- obrót całego kotka wokół osi, która przechodzi przez jego środek
	local a = rad(klucze(OBROT, t, 2) % 360)
	if a < 1e-3 then return CFrame.identity end
	local c = self.O + self.f * przod
	return CF(c) * CFrame.Angles(0, -a, 0) * CF(-c)
end
function P:_tulow(t) -- miednica i tułów w chwili t (czas kluczy); peleryna pyta też o chwile wcześniejsze
	t %= P.DLUGOSC
	local k = {}
	for i = 2, 6 do k[i] = klucze(CIALO, t, i) end
	k[4] *= P.STRONA
	k[6] *= P.STRONA
	local od = sin(t * 2 * pi / P.DLUGOSC * 5) * (1 - gladko(2.0, 2.2, t) * (1 - gladko(5.9, 6.3, t)))
	local sk = podskok(t)
	local alfa = rad(k[4])
	local przod = self.f * cos(alfa) + self.r * sin(alfa)
	local mied = self:_wir(t, k[2]) * CFrame.lookAlong(self.O + self.f * k[2] + V3(0, k[3] + sk + 0.02 * od, 0), przod) * CFrame.Angles(rad(-k[5] * 0.35), 0, 0)
	return mied, mied * self:_od("LowerTorso", "UpperTorso") * CFrame.Angles(rad(-k[5] * 0.75), rad(k[6]), 0) * CF(0, 0.015 * od, 0), od, sk, k
end
function P:_glowa(t, tul, od)
	t %= P.DLUGOSC
	return tul * self:_od("UpperTorso", "Head") * CFrame.Angles(0, rad(-klucze(CIALO, t, 6) * 0.8 + klucze(CIALO, t, 13)) * P.STRONA, 0)
		* CFrame.Angles(rad(klucze(CIALO, t, 5) * 0.85 + klucze(CIALO, t, 14)), 0, rad(1.5 * od))
end
-- O ile łapa się wydłuża: krótka łapa kotka nie sięgnęłaby piłki, więc przy dotknięciu trochę rośnie.
local function siega(t) return 0.72 * gladko(2.72, 3.0, t) * (1 - gladko(3.8, 4.3, t)) end

-- PELERYNA: cztery człony na zawiasach. Każdy idzie za plecami sprzed coraz dawniejszej chwili, wisi pionowo, a rozbieg i wiatr odchylają ją do tyłu.
-- `te` to czas sceny: czas kluczy prawie stoi podczas starcia, a peleryna ma dalej falować.
local HAK = V3(0, DaneK.kosci[#DaneK.kosci][4], DaneK.kosci[#DaneK.kosci][5])
function P:_peleryna(R, t, te)
	local K, w = self.k, wiatr(t)
	local p = R.UpperTorso * ((HAK - self.st.UpperTorso) * K)
	local tyl0 = nil
	for i, dl in DaneK.czlony do
		local od = 0.035 * i
		local _, tul = self:_tulow(t - od)
		local _, przed = self:_tulow(t - od - 0.10)
		local tyl = (tul.ZVector * V3(1, 0, 1)).Unit
		if tyl0 and tyl:Dot(tyl0) < 0.2 then tyl = tyl0:Lerp(tyl, 0.4).Unit end -- przy szybkim obrocie człony skręcają się łagodnie
		tyl0 = tyl
		local v = -((tul.Position - przed.Position) * V3(1, 0, 1)):Dot(tyl) / 0.10 -- jak szybko biegnie do przodu
		local fala = sin(te * mix(1.6, 8.0, w) - i * 0.95)
		local kat = rad(9 + 5 * i * 0.6 + min(62, 7.5 * max(0, v)) + 46 * w + (4 + 11 * w) * fala)
		kat = max(kat, -math.asin(math.clamp(tul.YVector:Dot(tyl), -1, 1)) * 0.9 + rad(7)) -- gdy pochyla się do przodu, materiał leży na plecach
		local d = tyl * sin(kat) - Vector3.yAxis * cos(kat)
		local q = p + d * (dl * K)
		if q.Y < 0.12 then -- dół kładzie się na murawie
			d = V3(d.X, 0, d.Z)
			d = (if d.Magnitude > 0.05 then d.Unit else tyl)
			local y = math.clamp((0.12 - p.Y) / (dl * K), -0.98, 0.98)
			d = d * sqrt(1 - y * y) + Vector3.yAxis * y
			q = p + d * (dl * K)
		end
		local bok = Vector3.yAxis:Cross(tyl).Unit -- +X członu
		bok = (bok + Vector3.yAxis * (0.10 * w * sin(te * 7.3 - i * 0.8))).Unit
		bok = (bok - d * bok:Dot(d)).Unit
		R["Peleryna" .. i] = CFrame.fromMatrix(p, bok, -d)
		p = q
	end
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

-- (gol) P.SCENA = { O, przód, prawo } na boisku: tam kotek stoi, gdy za jego plecami rozkwita lotos
P.SCENA = nil
local OD, DO = 6.5, 14.7
function P:ustaw(te)
	local s = P.SCENA
	if not (Czas.GOL and s and te % Czas.D > OD and te % Czas.D < DO) then return self:_ustaw(te) end
	local O, f, r = self.O, self.f, self.r
	self.O, self.f, self.r = s[1], s[2], s[3]
	L.naBoisku(function() self:_ustaw(te) end)
	self.O, self.f, self.r = O, f, r
end
function P:_ustaw(te)
	local t = P.czas(te % Czas.D)
	local k = {}
	for i = 7, 14 do k[i] = klucze(CIALO, t, i) end
	local K = self.k
	local R = {}
	local mied, tul, od, sk, kk = self:_tulow(t)
	for i = 2, 6 do k[i] = kk[i] end
	R.LowerTorso, R.UpperTorso = mied, tul
	R.Head = self:_glowa(t, tul, od)
	do -- spódnica sięga ziemi: gdy kotek klęka, robi się niższa i szersza
		local y = math.clamp((R.LowerTorso.Position.Y - 0.12) / (0.56 * K), 0.30, 1.15)
		local x = 1 + 0.42 * (1 - min(1, y))
		R.Spodnica = R.LowerTorso
		self.spod = self.spod or (function()
			for _, c in self.cz do if c.k == "Spodnica" then return { m = c.m, b = c.m.Size } end end
			return nil
		end)()
		if self.spod then self.spod.m.Size = self.spod.b * V3(x, y, x) end
	end
	self:_peleryna(R, t, te % Czas.D)
	for _, o in self.oczy do
		local z = zamkniete(t, o.x)
		local h = 0.52 * z
		for _, p in { o.lid, o.a, o.b } do p.Transparency = if z < 0.03 then 1 else 0 end
		o.lid.Size = V3(0.42, max(0.02, h), 0.05) * K
		o.lid.CFrame = L.W(R.Head * CF(V3(o.x, 1.13 - h / 2, -0.825) * K))
		for q, p in { o.a, o.b } do -- spokojny łuk w dół
			local zn = if q == 1 then -1 else 1
			p.CFrame = L.W(R.Head * CF(V3(o.x + zn * 0.095, 1.13 - h * 0.62, -0.852) * K) * CFrame.Angles(0, 0, rad(zn * 20 * gladko(0.75, 1, z))))
		end
	end
	local pr, le = "Right", "Left"
	if P.STRONA < 0 then pr, le = le, pr end
	self:_reka(R, pr, k[7], k[8], k[9], siega(t), 66 * gladko(-4, -12, k[8]))
	self:_reka(R, le, k[10], k[11], k[12], 0, 66 * gladko(-4, -12, k[11]))
	self:_dodatki(R, t, -6 * gladko(1.2, 1.6, t) * (1 - gladko(7.6, 8, t)) - (if Czas.GOL then 0 else 20 * gladko(4.9, 5.3, t) * (1 - gladko(7.2, 7.6, t))), -20)
	local wir = self:_wir(t, k[2])
	local przod = wir:VectorToWorldSpace(self.f * cos(rad(k[4])) + self.r * sin(rad(k[4])))
	for i, n in { "Right", "Left" } do
		local z = if i == 1 then 1 else -1
		local tor = if i == 1 then PRAWA else LEWA
		local wys = klucze(tor, t, 3)
		local st = wir * (self.O + self.f * klucze(tor, t, 2) + self.r * (0.3 * K * z) + V3(0, wys + sk * 0.92, 0))
		local kol
		st, kol = self:_noga(R, n, st)
		local as = rad(klucze(tor, t, 4))
		local kier = wir:VectorToWorldSpace(self.f * cos(as) + self.r * (sin(as) * P.STRONA))
		local lot = 0
		local g = (kol - st).Unit -- w locie stopa przedłuża goleń; jeden kąt zamiast Lerp, który przy zamachu przeskakiwał na drugą stronę
		local ug = math.deg(math.atan2(g:Dot(przod), g.Y))
		if ug < -130 then ug += 360 end
		local kat = mix(-24 * min(1, (wys - 0.29) * 2 + sk * 1.2), -ug - 34, lot)
		R[n .. "Foot"] = CFrame.lookAlong(st, kier:Lerp(przod, lot)) * CFrame.Angles(rad(kat), 0, 0)
	end
	self:_poloz(R)
	self.dlon = R.RightHand * V3(0, -0.12 * K, 0)
end
return P
