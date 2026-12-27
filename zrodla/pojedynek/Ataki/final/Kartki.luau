-- Świat mangi z Final Chapter: papierowe ściany, ziemia, kadry i strzępy z rysunków DaneKartek.luau (modele/skille/final_kartki.py). Tu są same siatki, rusza nimi Strzal.luau.
-- Papier świeci własną barwą (Neon z L.E), więc wygląda tak samo w dzień i w nocy; nie jest czysto biały, żeby nie raził. Ściany i ziemię widać tylko od środka.
-- Rysunek leży warstwami: papier na spodzie, szarości wyżej, tusz na wierzchu. Układ ścian to układ bramki (+Z ku strzelcowi).
local L = require(script.Parent.Klocki)
local Dane = require(script.Parent.DaneKartek)
local Cegielki = require(script.Parent.Cegielki)
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, max, min, abs, pi, floor = math.sin, math.cos, math.max, math.min, math.abs, math.pi, math.floor
local los, E, mix = L.los, L.E, L.mix
local K = {}
local TON = { RGB(238, 232, 222), RGB(198, 192, 202), RGB(134, 128, 144), RGB(22, 18, 28), RGB(255, 252, 246), RGB(218, 211, 202) } -- papier, dwie szarości, tusz, czysta biel, odwrót kartki
K.TON = TON
K.TYL, K.GLAB, K.X, K.Z1 = -11.7, -17.4, 32.3, 106 -- ściana za bramką, wnęka na podwórko obron, ściany boczne, koniec za strzelcem
local WYS = 62

---------------------------------------------------------------- siatka z wielokątów
local S = {}
S.__index = S
local function nowa(r)
	local em = L.siatka()
	L.naroza(em, r)
	return setmetatable({ em = em, k = {}, od = os.clock() }, S)
end
function S:barwa(t, m)
	local id = t * 100 + (m or 1) * 50 // 1
	if not self.k[id] then
		local c = E(TON[t])
		m = m or 1
		self.k[id] = self.em:AddColor(Color3.new(c.R * m, c.G * m, c.B * m), 1)
	end
	return self.k[id]
end
function S:wiel(p, t, m) -- wypukły wielokąt, przeciwnie do zegara patrząc z przodu
	if os.clock() - self.od > 0.006 and task then -- długa budowa oddaje klatkę
		task.wait()
		self.od = os.clock()
	end
	local em, k, v = self.em, self:barwa(t, m), {}
	for i, q in p do v[i] = em:AddVertex(q) end
	for i = 2, #p - 1 do em:SetFaceColors(em:AddTriangle(v[1], v[i], v[i + 1]), { k, k, k }) end
end
function S:gotowa() return L.czesc(self.em, Enum.Material.Neon, 0) end
-- prostokąt u, v (w, h) w układzie f(u, v, warstwa) → punkt; f prawoskrętne patrząc z przodu
function S:prost(f, u, v, w, h, t, m) self:wiel({ f(u, v, t), f(u + w, v, t), f(u + w, v + h, t), f(u, v + h, t) }, t, m) end

local rozwiniete = {}
local function czytaj(s) -- napis z danych → { { x, y, w, h, ton }, … }
	local r = rozwiniete[s]
	if r then return r end
	r = {}
	local function n(i)
		local c = s:byte(i)
		return if c == 126 then 57 elseif c == 125 then 58 else c - 35
	end
	for i = 1, #s, 7 do table.insert(r, { n(i) * 85 + n(i + 1), n(i + 2) * 85 + n(i + 3), n(i + 4), n(i + 5), n(i + 6) }) end
	rozwiniete[s] = r
	return r
end
function S:rysunek(s, f, krok, x0, y0) for _, q in czytaj(s) do self:prost(f, (q[1] - x0) * krok, (q[2] - y0) * krok, q[3] * krok, q[4] * krok, q[5]) end end
local function brzeg(s) -- krawędzie sylwetki (papier to cała sylwetka) → odcinki { x, y, długość, "g" | "d" | "l" | "p" }
	local pole, w, h = {}, 0, 0
	for _, q in czytaj(s) do
		if q[5] == 1 then
			for x = q[1], q[1] + q[3] - 1 do for y = q[2], q[2] + q[4] - 1 do pole[x * 1000 + y] = true end end
			w, h = max(w, q[1] + q[3]), max(h, q[2] + q[4])
		end
	end
	local out = {}
	for _, d in { { "g", 0, 1 }, { "d", 0, -1 }, { "l", -1, 0 }, { "p", 1, 0 } } do
		local poziom = d[2] == 0
		for a = 0, (if poziom then h else w) - 1 do
			local od = nil
			for b = 0, if poziom then w else h do
				local x, y = if poziom then b else a, if poziom then a else b
				local jest = pole[x * 1000 + y] and not pole[(x + d[2]) * 1000 + y + d[3]]
				if jest and not od then od = b end
				if not jest and od then
					table.insert(out, if poziom then { od, a, b - od, d[1] } else { a, od, b - od, d[1] })
					od = nil
				end
			end
		end
	end
	return out
end

---------------------------------------------------------------- pudełko z papieru: ściany z rysunkiem i kreskami na niebie; wysokość 1 = pełna
local WARSTWA = { 0, 0.05, 0.10, 0.15, 0.2, 0 }
local function sciany() -- f dla każdej ściany: u w prawo patrząc od środka
	return {
		tyl = function(u, v, t) return V3(u, v, K.TYL + WARSTWA[t]) end,
		wneka = function(u, v, t) return V3(u, v, K.GLAB + WARSTWA[t]) end,
		lewa = function(u, v, t) return V3(-K.X + WARSTWA[t], v, -u) end, -- u rośnie ku bramce
		prawa = function(u, v, t) return V3(K.X - WARSTWA[t], v, u) end, -- u rośnie ku strzelcowi
	}
end
function K.pudlo()
	local s, f = nowa(110), sciany()
	s:rysunek(Dane.sciana, f.tyl, 0.5, 60, 0)
	s:rysunek(Dane.wneka, f.wneka, 0.5, 22, 0)
	s:rysunek(Dane.bok, f.prawa, 0.5, 11, 0)
	s:rysunek(Dane.bok, f.lewa, 0.5, 119, 0)
	s:prost(f.tyl, -30, 44, 60, WYS - 44, 1)
	s:prost(f.prawa, -5.5, 44, 65, WYS - 44, 1)
	s:prost(f.lewa, -59.5, 44, 65, WYS - 44, 1)
	s:prost(f.prawa, 59.5, 0, K.Z1 - 59.5, WYS, 1)
	s:prost(f.lewa, -K.Z1, 0, K.Z1 - 59.5, WYS, 1)
	s:wiel({ V3(K.X, 0, K.Z1), V3(-K.X, 0, K.Z1), V3(-K.X, WYS, K.Z1), V3(K.X, WYS, K.Z1) }, 1)
	for z = -1, 1, 2 do -- ścięte rogi i boki wnęki
		local a, b = V3(z * 30, 0, K.TYL), V3(z * K.X, 0, -5.5)
		if z > 0 then s:wiel({ a, b, b + V3(0, WYS, 0), a + V3(0, WYS, 0) }, 1) else s:wiel({ b, a, a + V3(0, WYS, 0), b + V3(0, WYS, 0) }, 1) end
		local c, d = V3(z * 11, 0, K.GLAB), V3(z * 11, 0, K.TYL)
		if z > 0 then s:wiel({ c, d, d + V3(0, 14.5, 0), c + V3(0, 14.5, 0) }, 1) else s:wiel({ d, c, c + V3(0, 14.5, 0), d + V3(0, 14.5, 0) }, 1) end
	end
	s:wiel({ V3(-11, 14.5, K.TYL), V3(-11, 14.5, K.GLAB), V3(11, 14.5, K.GLAB), V3(11, 14.5, K.TYL) }, 1) -- sufit wnęki
	-- linie prędkości na bokach: poziome kliny, które zbiegają się ku bramce
	for z = -1, 1, 2 do
		for i = 1, 46 do
			local y = 14 + 44 * los(i, z + 3) ^ 0.9
			local a, b = 96 - 40 * los(i, z + 5), 4 + 40 * los(i, z + 7)
			local g = 0.10 + 0.34 * los(i, z + 9)
			local x = z * (K.X - 0.17)
			local p, q, r = V3(x, y - g, a), V3(x, y + g, a), V3(x, mix(y, 14, 0.25), b)
			if z > 0 then s:wiel({ p, q, r }, 4) else s:wiel({ q, p, r }, 4) end
		end
	end
	return s:gotowa()
end
function K.linie() -- kliny skupienia nad bramką: od brzegów kadru do środka. Zero w miejscu trafienia, więc przy rozdarciu mogą uciec na boki
	local s = nowa(70)
	for i = 1, 120 do
		local a = (i + 0.7 * los(i, 1)) / 120 * pi * 1.06 - 0.03 * pi
		local r0, g = 19 + 16 * los(i, 2) ^ 1.5 + 5 * abs(cos(a)), 0.006 + 0.012 * los(i, 3)
		local r1 = min(if abs(cos(a)) > 0.01 then 29.6 / abs(cos(a)) else 99, 57)
		if r1 > r0 + 3 then s:wiel({ V3(cos(a) * r0, sin(a) * r0, 0), V3(cos(a - g) * r1, sin(a - g) * r1, 0), V3(cos(a + g) * r1, sin(a + g) * r1, 0) }, 4) end
	end
	return s:gotowa()
end

local function plotek(s, a, b, h) -- narysowany płotek na ściance od a do b (patrząc z przodu w prawo): papier, sztachety i kreski
	local d = b - a
	local dl = d.Magnitude
	local u = d / dl
	local n = u:Cross(Vector3.yAxis)
	local function f(x, y, t) return a + u * x + V3(0, y, 0) + n * (WARSTWA[t] * 0.3) end
	s:prost(f, 0, 0, dl, h, 1)
	for _, y in { 0, 0.32 * h, 0.52 * h, 0.72 * h, h - 0.14 } do s:prost(f, 0, y, dl, 0.14, 4) end
	for i = 0, max(1, math.round(dl / 3)) do s:prost(f, min(dl - 0.16, i * dl / max(1, math.round(dl / 3))), 0, 0.16, h, 4) end
end
-- Niskie płoty krain i chorągiewki stoją tuż za linią bramki, przed ścianą. Zasłaniają je papierowe schodki z narysowanym płotkiem (te same miejsca co w Silent Lotus).
function K.stopien()
	local s = nowa(40)
	local A, B, Z0, Z1, H = 10.8, 32.4, -17.5, -0.55, 3
	for z = -1, 1, 2 do
		local l, p = if z < 0 then -B else A, if z < 0 then -A else B
		plotek(s, V3(l, 0, Z1), V3(p, 0, Z1), H)
		s:wiel({ V3(l, H, Z1), V3(p, H, Z1), V3(p, H, Z0), V3(l, H, Z0) }, 5)
		if z < 0 then plotek(s, V3(p, 0, Z1), V3(p, 0, Z0), H) else plotek(s, V3(l, 0, Z0), V3(l, 0, Z1), H) end
		local a, b, h = z * 31.5 - 0.95, z * 31.5 + 0.95, 1.42
		plotek(s, V3(a, 0, 0.9), V3(b, 0, 0.9), h)
		if z < 0 then plotek(s, V3(b, 0, 0.9), V3(b, 0, -1.2), h) else plotek(s, V3(a, 0, -1.2), V3(a, 0, 0.9), h) end
		s:wiel({ V3(a, h, 0.9), V3(b, h, 0.9), V3(b, h, -1.2), V3(a, h, -1.2) }, 5)
	end
	return s:gotowa()
end
-- Rzeźba narysowana na papierze: dane z modele/skille/final.py, ale bez świateł świata; ton ściany zależy tylko od tego, w którą stronę patrzy.
function K.rzezba(dane, kosc)
	for _, d in dane.siatki do
		if d.kosc == kosc then
			local r = 0
			for _, x in d.v do r = max(r, abs(x) / 1000) end
			local s = nowa(r + 0.02)
			local em, k, wie = s.em, {}, {}
			local function pkt(i) return V3(d.v[i * 3 - 2], d.v[i * 3 - 1], d.v[i * 3]) / 1000 end
			local t = Cegielki.trojkaty(d)
			for i = 1, #t, 4 do
				if i % 400 == 1 and task and os.clock() - s.od > 0.006 then
					task.wait()
					s.od = os.clock()
				end
				local a, b, c = pkt(t[i]), pkt(t[i + 1]), pkt(t[i + 2])
				local n = (b - a):Cross(c - a).Unit
				local ton = K.ton(n)
				local id = t[i + 3] * 10 + ton * 9 // 1
				if not k[id] then
					local q = E(Color3.fromHex(dane.barwy[t[i + 3]]):Lerp(TON[1], 0.06))
					k[id] = em:AddColor(Color3.new(q.R * ton, q.G * ton, q.B * ton), 1)
				end
				for _, j in { t[i], t[i + 1], t[i + 2] } do wie[j] = wie[j] or em:AddVertex(pkt(j)) end
				em:SetFaceColors(em:AddTriangle(wie[t[i]], wie[t[i + 1]], wie[t[i + 2]]), { k[id], k[id], k[id] })
			end
			return s:gotowa()
		end
	end
	error("brak kości " .. kosc)
end
function K.ton(n) return if n.Y > 0.6 then 1 elseif n.Y < -0.6 then 0.62 elseif abs(n.Z) > abs(n.X) then 0.92 else 0.80 end

---------------------------------------------------------------- ziemia
function K.podloga() -- krąg papieru o promieniu 1
	local c = E(TON[1])
	return L.plaskorzezba(40, 1, function(x, y) return if x * x + y * y < 1 then c else nil, 0 end, { lezy = true, tyl = false })
end
local function zdzblo(s, p, h, w, poch, ku) -- trójkątne źdźbło, widoczne z obu stron; ku: w poprzek kamery
	local a, b, c = p - ku * w, p + ku * w, p + ku * poch + V3(0, h, 0)
	s:wiel({ a, b, c }, 4)
	s:wiel({ b, a, c }, 4)
end
local function lezy(s, x, z, dx, dz, t) -- leżący prostokąt
	s:wiel({ V3(x - dx, 0, z + dz), V3(x + dx, 0, z + dz), V3(x + dx, 0, z - dz), V3(x - dx, 0, z - dz) }, t)
end
K.POLA = {} -- osiem poletek trawy: { środek x, z }; kolejność nieważna
for i = 0, 7 do K.POLA[i + 1] = { if i % 2 == 0 then -15.5 else 15.5, -2 + 18 * (i // 2) } end
function K.trawa(nr) -- kreski i kępki jednego poletka 31 × 18, zero w jego środku; linie boiska
	local s = nowa(18)
	local c = K.POLA[nr]
	for i = 1, 26 do
		local x, z = (los(i, nr) - 0.5) * 30, (los(i, nr + 20) - 0.5) * 17.4
		if i <= 12 then
			for j = -1, 1 do zdzblo(s, V3(x + 0.42 * j, 0, z), 0.95 - 0.3 * abs(j) + 0.3 * los(i, j + 40), 0.13, 0.34 * j, V3(1, 0, 0)) end
		else
			for j = 0, 2 do lezy(s, x + 1.3 * j, z + 0.5 * (los(i, j) - 0.5), 0.32 + 0.22 * los(i, j + 50), 0.07, if j == 1 then 3 else 4) end
		end
	end
	local function linia(x0, x1, z0, z1) -- (układ bramki) ucięta do poletka
		x0, x1, z0, z1 = max(x0, c[1] - 15.5), min(x1, c[1] + 15.5), max(z0, c[2] - 9), min(z1, c[2] + 9)
		if x1 > x0 and z1 > z0 then lezy(s, (x0 + x1) / 2 - c[1], (z0 + z1) / 2 - c[2], (x1 - x0) / 2, (z1 - z0) / 2, 4) end
	end
	linia(-30, 30, -0.14, 0.14)
	linia(-14, 14, 13.86, 14.14)
	linia(-14.14, -13.86, 0, 14)
	linia(13.86, 14.14, 0, 14)
	linia(-30, 30, 33.86, 34.14)
	return s:gotowa()
end
function K.strona() -- jedna kartka z podłogi: 13 × 13, z wierzchu papier z kreskami, od spodu małe kadry
	local s = nowa(6.6)
	lezy(s, 0, 0, 6.52, 6.52, 1)
	for i = 1, 14 do
		local x, z = (los(i, 61) - 0.5) * 12, (los(i, 62) - 0.5) * 12
		s:wiel({ V3(x - 0.4, 0.02, z + 0.07), V3(x + 0.4, 0.02, z + 0.07), V3(x + 0.4, 0.02, z - 0.07), V3(x - 0.4, 0.02, z - 0.07) }, 4)
	end
	s:rysunek(Dane.strona, function(u, v, t) return V3(u, -0.02 - WARSTWA[t] * 0.6, v) end, 13 / 28, 14, 14)
	return s:gotowa()
end

---------------------------------------------------------------- kadry i strzępy
function K.polowa(nr, ktora) -- połowa stojącego kadru 10 × 12 (pole 1/6), zero na dole w środku kadru, przodem do +Z; grubość 0,3
	local s = nowa(12.1)
	local dane, k, g = Dane.kadry[nr][ktora], 1 / 6, 0.15
	s:rysunek(dane, function(u, v, t) return V3(u, v, g + WARSTWA[t] * 0.35) end, k, 30, 0)
	for _, q in czytaj(dane) do -- tył: czysty papier z czarną ramką
		if q[5] == 1 then s:prost(function(u, v) return V3(-u, v, -g) end, (30 - q[1] - q[3]) * k, q[2] * k, q[3] * k, q[4] * k, 6) end
	end
	for _, e in brzeg(dane) do
		local x, y, d = (e[1] - 30) * k, e[2] * k, e[3] * k
		local zewn = if e[4] == "l" then e[1] == 0 elseif e[4] == "p" then e[1] == 59 else e[2] == 0 or e[2] == 71
		local t = if zewn then 4 else 5
		if e[4] == "g" then s:wiel({ V3(x, y + k, g), V3(x + d, y + k, g), V3(x + d, y + k, -g), V3(x, y + k, -g) }, t)
		elseif e[4] == "d" then s:wiel({ V3(x, y, -g), V3(x + d, y, -g), V3(x + d, y, g), V3(x, y, g) }, t)
		elseif e[4] == "l" then s:wiel({ V3(x, y, -g), V3(x, y, g), V3(x, y + d, g), V3(x, y + d, -g) }, t)
		else s:wiel({ V3(x + k, y, g), V3(x + k, y, -g), V3(x + k, y + d, -g), V3(x + k, y + d, g) }, t) end
	end
	return s:gotowa()
end
-- strzępy ścian: { m, p = środek w układzie bramki, obr = obrót ściany, r = promień, sc = "sciana" | "wneka" | "bok" }; zero w środku strzępu, przodem do +Z
function K.strzepy()
	local out = {}
	for _, d in Dane.strzepy do
		local sc, cx, cy, r, dane = d[1], d[2], d[3], d[4] * 0.5, d[5]
		local s = nowa(r * 1.02)
		s:rysunek(dane, function(u, v, t) return V3(u, v, WARSTWA[t]) end, 0.5, cx, cy)
		for _, q in czytaj(dane) do
			if q[5] == 1 then s:prost(function(u, v) return V3(-u, v, -0.05) end, (cx - q[1] - q[3]) * 0.5, (q[2] - cy) * 0.5, q[3] * 0.5, q[4] * 0.5, 6) end
		end
		local m = s:gotowa()
		if sc == "sciana" then table.insert(out, { m = m, p = V3((cx - 60) * 0.5, cy * 0.5, K.TYL), obr = CFrame.identity, r = r, sc = sc })
		elseif sc == "wneka" then table.insert(out, { m = m, p = V3((cx - 22) * 0.5, cy * 0.5, K.GLAB), obr = CFrame.identity, r = r, sc = sc })
		else
			table.insert(out, { m = m, p = V3(K.X, cy * 0.5, (cx - 11) * 0.5), obr = CFrame.Angles(0, -pi / 2, 0), r = r, sc = sc })
			table.insert(out, { m = m:Clone(), p = V3(-K.X, cy * 0.5, (119 - cx) * 0.5), obr = CFrame.Angles(0, pi / 2, 0), r = r, sc = sc })
		end
	end
	for z = -1, 1, 2 do -- czyste kartki ze ściętych rogów i góra ścian
		local a, b = V3(z * 30, 0, K.TYL), V3(z * K.X, 0, -5.5)
		if z < 0 then a, b = b, a end
		local d = b - a
		local s = nowa(23)
		s:prost(function(u, v) return V3(u, v, 0) end, -d.Magnitude / 2, -22, d.Magnitude, 44, 1)
		table.insert(out, { m = s:gotowa(), p = (a + b) / 2 + V3(0, 22, 0), obr = CFrame.fromMatrix(Vector3.zero, d.Unit, Vector3.yAxis), r = 22, sc = "sciana" })
	end
	for i = 1, 3 do -- boki i sufit wnęki
		local s = nowa(12)
		local w = if i < 3 then 5.7 else 22
		local h = if i < 3 then 14.5 else 5.7
		s:prost(function(u, v) return V3(u, v, 0) end, -w / 2, -h / 2, w, h, 1)
		local zm = (K.TYL + K.GLAB) / 2
		table.insert(out, { m = s:gotowa(), r = 11, sc = "wneka", p = if i < 3 then V3(if i == 1 then -11 else 11, 7.25, zm) else V3(0, 14.5, zm),
			obr = if i == 1 then CFrame.Angles(0, pi / 2, 0) elseif i == 2 then CFrame.Angles(0, -pi / 2, 0) else CFrame.Angles(pi / 2, 0, 0) })
	end
	return out
end

---------------------------------------------------------------- narysowany klocek: biały, z czarną kreską na każdej krawędzi (mur i odłamki); bok 1
function K.klocek()
	local s = nowa(0.5)
	local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
	for _, q in { { X, Y, Z, 0.86 }, { -X, Y, -Z, 0.80 }, { Y, Z, X, 1 }, { -Y, X, Z, 0.62 }, { Z, X, Y, 0.95 }, { -Z, -X, Y, 0.80 } } do
		local n, a, b = q[1], q[2], q[3]
		if a:Cross(b):Dot(n) < 0 then a, b = b, a end
		for i, r in { 0.5, 0.41 } do
			local c = n * (if i == 1 then 0.488 else 0.5)
			s:wiel({ c - a * r - b * r, c + a * r - b * r, c + a * r + b * r, c - a * r + b * r }, if i == 1 then 4 else 5, if i == 1 then 1 else q[4])
		end
	end
	return s:gotowa()
end

---------------------------------------------------------------- promień barwy: schodkowy klin długości 1 (od 0 w górę), szerokość na końcu 1; barwę nadaje część
function K.promien()
	local em = L.siatka()
	L.naroza(em, 1)
	local k = { em:AddColor(Color3.new(1, 1, 1), 1), em:AddColor(Color3.new(0.86, 0.84, 0.88), 1) }
	local N = 12
	for i = 0, N - 1 do
		local w = 0.5 * (i + 1) / N * (if i >= N - 3 then (N - i) / 4 + 0.2 else 1)
		local y0, y1 = i / N, (i + 1) / N
		local v = { em:AddVertex(V3(-w, y0, 0)), em:AddVertex(V3(w, y0, 0)), em:AddVertex(V3(w, y1, 0)), em:AddVertex(V3(-w, y1, 0)) }
		local c = k[i % 2 + 1]
		em:SetFaceColors(em:AddTriangle(v[1], v[2], v[3]), { c, c, c })
		em:SetFaceColors(em:AddTriangle(v[1], v[3], v[4]), { c, c, c })
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
return K
