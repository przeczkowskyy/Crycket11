--!native
--!optimize 2
-- MACKA krakena: człony z kostek (DaneMacki.luau: modele/skille/kraken.py) ułożone na krzywej, od grubej nasady po czubek. Wszystkie punkty są NA BOISKU.
-- Dwie krzywe, obie mają stałą długość członu, więc macka wysuwa się spod murawy i nigdy się nie rozciąga:
--   m:wolna(G, kier, H, o)      wyrasta z G na H studów i zagina się w stronę kier (poziomy). o: { pochyl, zgiecie, zwoj = stopnie, faza, sila = kołysanie, bok = przechył w bok }
--   m:trzyma(G, C, v, o)        sięga z G pod kulę o środku C i owija ją od strony przeciwnej do v. o: { r = promień kuli, owin = stopnie, wys = jak wysoko idzie łuk, cofnij = dodatkowe odchylenie łuku }
--   m:rysuj(P, skala)           P: tablica { p = punkty 0..N, b = normalna płaszczyzny }; mieszaj(A, B, x) płynnie przechodzi między krzywymi
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Dane = require(script.Parent.DaneMacki)
local V3, CF = Vector3.new, CFrame.new
local sin, cos, rad, max, min, pi = math.sin, math.cos, math.rad, math.max, math.min, math.pi
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local M = { N = 13, KROK = 1.12 }
M.__index = M
local N = M.N
-- człon: rodzaj i pół grubości (na jednostkę skali), od nasady
local GRUB = { { 0, 1.02 }, { 0.30, 0.94 }, { 0.62, 0.70 }, { 0.86, 0.46 }, { 1, 0.36 } }
local SZER = { G = 1, S = 0.75, C = 0.5 } -- szerokość członu w danych

function M.nowa(dom)
	local s = setmetatable({ cz = {} }, M)
	for i = 1, N do
		local u = (i - 1) / (N - 1)
		local g = L.klucze(GRUB, u, 2)
		local rodz = if i == N then "Czub" elseif g > 0.78 then "G" elseif g > 0.52 then "S" else "C"
		local n = if i == N then "Czub" else rodz .. (if i % 2 == 1 then 1 else 2)
		local m = Mix.czesc(Dane, n):Clone()
		m.Name, m.Transparency, m.Parent = "Macka" .. i, 1, dom
		local dl = if i == N then 0.875 else 0.75 -- długość członu w danych
		s.cz[i] = { m = m, b = m.Size, w = 2 * g / (SZER[rodz] or 0.5), dl = M.KROK * (if i == N then 1.15 else 1.42) / dl, wl = false, g = g }
	end
	return s
end
function M:schowaj() for _, x in self.cz do if x.wl then x.wl = false x.m.Transparency = 1 end end end

-- wolna macka: kąt od pionu rośnie dopiero nad murawą, a zwój należy do czubka, więc wynurza się zwinięta i rozprostowuje
function M:wolna(G, kier, H, o)
	local sk = o.skala or 1
	local d = M.KROK * sk
	local bok = kier:Cross(Y)
	local P = {}
	local p = V3(G.X, 0, G.Z) - Y * (N * d - H)
	P[0] = p
	local fi, t = rad(o.pochyl or 0), o.faza or 0
	local fala = o.sila or 1
	for i = 1, N do
		local u = i / N -- 0 nasada, 1 czubek
		if p.Y > -0.6 then
			fi += rad((o.zgiecie or 30) / N * (0.5 + u) + (o.zwoj or 250) * 3.4 * max(0, u - 0.40) ^ 1.5 / N * 1.4)
			fi += rad(5.5 * fala) * sin(t - 3.4 * u) * u * 1.6
		end
		local b = rad((o.bok or 0) + 7 * fala * sin(0.8 * t - 2.2 * u + 1)) * min(1, max(0, p.Y) / 3)
		p += (Y * cos(fi) * cos(b) + kier * sin(fi) + bok * (sin(b) * cos(fi))) * d
		P[i] = p
	end
	return { p = P, b = bok }
end

local function bezier(a, b, c, d, x)
	local y = 1 - x
	return a * (y * y * y) + b * (3 * y * y * x) + c * (3 * y * x * x) + d * (x * x * x)
end
function M:trzyma(G, C, v, o)
	local sk = o.skala or 1
	local d = M.KROK * sk
	G *= POZIOM
	local a = C - G
	v = v.Unit
	a -= v * a:Dot(v)
	a = if a.Magnitude > 0.2 then a.Unit else Y -- wzdłuż ramienia, prostopadle do v
	local R = (o.r or 0.9) + 0.42 * sk
	local ow = rad(o.owin or 150)
	local S = C - v * R
	local h = o.wys or max(1.5, 0.55 * (C - G).Magnitude)
	local B1, B2 = G + Y * h - v * (o.cofnij or 0), S - a * (0.45 * h)
	-- łamana od czubka do nasady
	local w, dl, s = {}, {}, 0
	local function dodaj(q)
		if #w > 0 then s += (q - w[#w]).Magnitude end
		table.insert(w, q)
		table.insert(dl, s)
	end
	for i = 0, 8 do
		local f = ow * (1 - i / 8)
		local R1 = R - 0.10 * f
		dodaj(C - v * (cos(f) * R1) + a * (sin(f) * R1))
	end
	for i = 1, 18 do dodaj(bezier(S, B2, B1, G, i / 18)) end
	dodaj(G - Y * 30)
	local P, j = {}, 1
	for i = 0, N do
		local q = i * d
		while dl[j + 1] < q do j += 1 end
		P[N - i] = w[j]:Lerp(w[j + 1], (q - dl[j]) / max(1e-6, dl[j + 1] - dl[j]))
	end
	local b = a:Cross(v)
	return { p = P, b = -b }
end
function M.mieszaj(A, B, x)
	if x <= 0 then return A elseif x >= 1 then return B end
	local P = {}
	for i = 0, N do P[i] = A.p[i]:Lerp(B.p[i], x) end
	local b = A.b:Lerp(B.b, x)
	return { p = P, b = if b.Magnitude > 0.05 then b.Unit else B.b }
end
function M:rysuj(K, skala, grub)
	skala, grub = skala or 1, grub or 1
	self.P = K.p
	local kam = L.gdzieKamera()
	local gora0
	for i, x in self.cz do
		local a, c = K.p[i - 1], K.p[i]
		local jest = grub > 0.05 and max(a.Y, c.Y) > -0.9 * skala
		if x.wl ~= jest then
			x.wl = jest
			x.m.Transparency = if jest then 0 else 1
		end
		if jest then
			local e, f = K.p[max(0, i - 2)], K.p[min(N, i + 1)]
			local dir = (c - a) * 2 + (f - e)
			dir = if dir.Magnitude > 1e-3 then dir.Unit else Y
			local gora = K.b:Cross(dir)
			gora = if gora.Magnitude > 0.05 then gora.Unit else gora0 or Y
			if gora0 then gora = (gora * 0.6 + gora0 * 0.4) end
			gora0 = gora
			local ku = (kam - a).Unit -- brzuch z przyssawkami trochę obrócony ku kamerze, inaczej z boku widać je tylko na brzegu
			ku -= dir * ku:Dot(dir)
			gora -= ku * 0.62
			local w, l = x.w * skala * grub, x.dl * skala
			x.m.Size = V3(x.b.X * w, x.b.Y * w, x.b.Z * l)
			L.stan(x.m, CFrame.lookAlong((a + c) / 2, dir, gora))
		end
	end
end
return M
