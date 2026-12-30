--!native
--!optimize 2
-- ROZDYMKA: ciało, mina, płetwy i kolce. Ciało to jedna z dwóch rzeźb (mała i duża), a oczy, usta, płetwy i kolce stoją na jego powierzchni osobno: dzięki temu ryba
-- może puchnąć, zgniatać się i robić miny, a oczy zostają okrągłe. Rzeźby: modele/skille/rozdymka.py. Nic nie pamięta: `ustaw` liczy wszystko od zera.
--   local r = Ryba.nowa(dom)         r:schowaj()
--   r:ustaw({ cf = środek ryby (−Z to przód), R = pół szerokości w studach, s = Vector3 zgniecenie, duza = która rzeźba, … mina … })   -- miejsca są już na boisku
--   mina: oko (wielkość 0–1 promienia), zr = { x, y } dokąd patrzy (−1…1, w jej prawo i w górę), zrs = wielkość źrenicy, pow = powieka 0–1, kat = skos powiek (dodatni: gniew, ujemny: smutek),
--         wes = łuk „^” 0–1, usta = "Dziobek" | "Och" | "Smiech", us = wielkość ust, uy = o ile wyżej usta, pol = policzki, kolce = 0–1 albo funkcja(i), pl = machanie płetw (stopnie), plw = ich wielkość
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Dane, DaneM = require(script.Parent.DaneRyby), require(script.Parent.DaneRybki)
local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, sqrt, max, min, rad, pi = math.sin, math.cos, math.sqrt, math.max, math.min, math.rad, math.pi
local ZERO, Y = Vector3.zero, Vector3.yAxis
local Ryba = {}
Ryba.__index = Ryba
Ryba.WYS, Ryba.GL = 0.90, 0.94 -- wysokość i głębokość ciała względem szerokości

-- kolce: kierunki od środka. Najpierw wieniec, który widać z przodu jako obrys, potem czoło i tył; kolejność to kolejność, w jakiej wyskakują
local KOLCE = {}
do
	local function kier(az, el) -- az 0 przód, 90 prawa ryby
		az, el = rad(az), rad(el)
		return V3(sin(az) * cos(el), sin(el), -cos(az) * cos(el))
	end
	for i = 0, 9 do -- wieniec trochę przed środkiem
		local a = (i * 3 % 10 + 0.5) / 10 * 2 * pi
		table.insert(KOLCE, V3(sin(a), cos(a), -0.12).Unit)
	end
	for _, k in { { 0, 40 }, { 34, 58 }, { -34, 58 }, { 150, 30 }, { -150, 30 }, { 180, 62 }, { 112, -14 }, { -112, -14 }, { 62, -38 }, { -62, -38 }, { 24, -52 }, { -24, -52 } } do table.insert(KOLCE, kier(k[1], k[2])) end
end
Ryba.KOLCOW = #KOLCE

local function kopia(dom, dane, nazwa)
	local m = Mix.czesc(dane, nazwa):Clone()
	m.Name, m.Transparency, m.Parent = "Ryba" .. nazwa, 1, dom
	return { m = m, b = m.Size, wl = false, w = ZERO }
end
Ryba.kopia = kopia
-- jedna część: miejsce i wielkość (liczba albo Vector3; prawie zero: nie ma jej)
local function poloz(x, cf, w)
	local wl = if type(w) == "number" then w > 0.02 else min(w.X, w.Y, w.Z) > 0.012
	if x.wl ~= wl then
		x.wl = wl
		x.m.Transparency = if wl then 0 else 1
	end
	if not wl then return end
	if x.w ~= w then
		x.w = w
		x.m.Size = x.b * w
	end
	L.stan(x.m, cf)
end
Ryba.poloz = poloz

function Ryba.nowa(dom)
	local s = setmetatable({ kolce = {}, wszystkie = {} }, Ryba)
	local function daj(dane, nazwa)
		local x = kopia(dom, dane, nazwa)
		table.insert(s.wszystkie, x)
		return x
	end
	s.duza, s.mala, s.flak = daj(Dane, "Cialo"), daj(DaneM, "Cialo"), daj(DaneM, "Flak")
	for _, n in { "Oko", "Zrenica", "Powieka", "Luk", "Policzek", "Pletwa" } do s[n] = { daj(Dane, n), daj(Dane, n) } end
	for _, n in { "Dziobek", "Och", "Smiech", "Grzebien", "Ogon" } do s[n] = daj(Dane, n) end
	for i = 1, #KOLCE do s.kolce[i] = daj(Dane, "Kolec") end
	return s
end
function Ryba:schowaj()
	for _, x in self.wszystkie do poloz(x, nil, 0) end
	self.cf = nil
end

local function wzdluz(n, gora) -- układ, którego −Z patrzy wzdłuż n
	return CFrame.lookAlong(ZERO, n, gora or Y)
end
function Ryba:ustaw(o)
	local s, R = o.s or Vector3.one, o.R
	local cf = o.cf
	local r = V3(R * s.X, R * s.Y, R * s.Z) -- skala rzeźby w trzech osiach
	local RX, RY, RZ = r.X, r.Y * Ryba.WYS, r.Z * Ryba.GL -- półosie ciała
	self.cf, self.R, self.r = cf, R, r
	poloz(self.duza, cf, if o.duza then r else 0)
	poloz(self.mala, cf, if o.duza or o.flak then 0 else r)
	poloz(self.flak, cf, if o.flak and not o.duza then r else 0) -- pomarszczona, gdy uszło z niej powietrze
	-- punkt na powierzchni i normalna w układzie ryby
	local function na(d)
		local q = V3(d.X / RX, d.Y / RY, d.Z / RZ)
		return V3(d.X * RX, d.Y * RY, d.Z * RZ), q.Unit
	end
	local function przod(x, y) return V3(x, y, -sqrt(max(0.05, 1 - x * x - y * y))) end
	-- OCZY: patrzą prawie prosto przed siebie, więc z przodu zostają okrągłe
	local e = (o.oko or 0.36) * R / 0.443 -- 0,443: połowa wysokości rzeźby oka
	local ex, ey = o.ex or 0.40, o.ey or 0.34
	local zr = o.zr or { 0, 0 }
	for i = 1, 2 do
		local z = if i == 1 then 1 else -1
		local p, n = na(przod(z * ex, ey))
		local oc = cf * CF(p) * wzdluz((n * 0.45 + V3(0, 0, -1)).Unit) * CF(0, 0, -0.02 * e)
		if i == 1 then self.okoP = oc else self.okoL = oc end
		poloz(self.Oko[i], oc, e)
		local zs = (o.zrs or 1) * e
		local luz = max(0, 1.12 - (o.zrs or 1)) -- mała źrenica ma więcej miejsca
		poloz(self.Zrenica[i], oc * CF(zr[1] * 0.17 * (0.6 + luz) * e, zr[2] * 0.19 * (0.6 + luz) * e, -0.150 * e), zs)
		local pw = max(o.pow or 0, (o.wes or 0))
		local kat = rad((o.kat or 0) * z)
		poloz(self.Powieka[i], oc * KAT(0, 0, kat) * CF(0, 0.455 * e, -0.175 * e), if pw < 0.03 then 0 else V3(1.02 * e, 1.02 * pw * e, 1.9 * e))
		poloz(self.Luk[i], oc * CF(0, -0.02 * e, -0.300 * e), 1.02 * e * (o.wes or 0))
		local pc, pn = na(przod(z * (o.px or 0.66), -0.10))
		local w = 0.62 + 0.34 * (o.pol or 0)
		poloz(self.Policzek[i], cf * CF(pc - pn * (0.02 * R)) * wzdluz((pn + V3(0, 0, -0.5)).Unit), V3(w, w, 0.5 + 0.9 * (o.pol or 0)) * R)
		-- PŁETWY: malutkie, machają na boki
		local fp = na(V3(z * 0.985, -0.10, -0.14))
		local kf = rad(o.pl or 0)
		poloz(self.Pletwa[i], cf * CF(fp) * KAT(0, if z > 0 then 0 else pi, 0) * KAT(0, z * rad(18), kf), (o.plw or 0.55) * R)
	end
	-- USTA
	for _, n in { "Dziobek", "Och", "Smiech" } do
		local jest = o.usta == n
		if jest then
			local p, pn = na(przod(o.ux or 0, (o.uy or 0) - 0.13))
			self.usta = cf * CF(p) * wzdluz((pn * 0.7 + V3(0, 0, -1)).Unit) * CF(0, 0, -0.02 * R)
			local us = (o.us or 1) * R * 0.80
			poloz(self[n], self.usta, if o.uss then o.uss * us else us)
		else
			poloz(self[n], nil, 0)
		end
	end
	-- grzebień i ogon
	local g = na(V3(0, 0.985, 0.10))
	poloz(self.Grzebien, cf * CF(g) * KAT(rad(-8 + (o.gr or 0)), 0, 0), (o.plw or 0.55) * 1.05 * R)
	local og = na(V3(0, 0.10, 0.99))
	poloz(self.Ogon, cf * CF(og) * KAT(0, rad(o.ogon or 0), 0), (o.plw or 0.55) * 1.15 * R)
	-- KOLCE: złożone leżą w ciele, postawione wystają na całą długość
	local kw = (o.kw or 0.85) * R
	for i, d in KOLCE do
		local w = if type(o.kolce) == "function" then o.kolce(i) else o.kolce or 0
		if w < 0.03 then
			poloz(self.kolce[i], nil, 0)
		else
			local p, n = na(d)
			local gora = if math.abs(n.Y) > 0.95 then Vector3.zAxis else Y
			poloz(self.kolce[i], cf * CF(p) * CFrame.lookAlong(ZERO, n:Cross(gora).Unit:Cross(n), n), V3(kw * (0.7 + 0.3 * min(1, w)), kw * w, kw * (0.7 + 0.3 * min(1, w))))
		end
	end
end
return Ryba
