--!native
--!optimize 2
-- Wielki zegar z klocków za bramką: rama, tarcza z liczbami, wskazówki, zębatki i odłamki szkła. Bryły: modele/czas.py → DaneZegara.luau.
-- Położenie każdego kawałka zależy tylko od `tau` (czas świata), więc cofnięcie tau samo składa tarczę z powrotem.
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local S = require(script.Parent.SiatkiCzasu)
local Dane = require(script.Parent.DaneZegara)
local U = require(script.Parent.Uklad)
local gladko, mix, los = L.gladko, L.mix, L.los
local V3, CF = Vector3.new, CFrame.new
local sin, cos, exp, pi, max, min, rad = math.sin, math.cos, math.exp, math.pi, math.max, math.min, math.rad
local Z = {}
Z.__index = Z
Z.R = 8.2
-- Stoi za bramką obok obrony, +Z patrzy na strzelca. Przy wysokiej obronie (odjazd kamery) z lewej, bo prawą stronę zajmują jej ramię albo fala;
-- przy niskiej z prawej, bo z lewej za bramką siedzi posąg Lucky Fortress.
Z.STRONA = if (require(script.Parent.StylObrony).odjazd or 0.6) < 0.5 then 1 else -1
Z.CFR = U.BRAMA * (if Z.STRONA < 0 then CF(-7.8, 9.8, -7.6) else CF(7.0, 9.8, -7.6)) * CFrame.Angles(0, rad(-10 * Z.STRONA), 0)
Z.C = Z.CFR.Position

local ZEBATKI = { -- x, y, z w tarczy, promień, obrót na sekundę; do pęknięcia chowają się za tarczą
	{ -2.6, 2.4, -0.9, 2.2, 0.5 }, { 2.2, -2.4, -0.9, 2.6, -0.42 }, { 3.4, 2.6, -0.9, 1.7, 0.64 }, { -2.7, -3.4, -0.9, 1.6, -0.8 }, { -5.2, -0.7, -0.9, 1.5, -0.7 },
}

local SZKLO = 7
function Z.nowy(dom)
	local s = setmetatable({ k = {} }, Z)
	local nr = 0
	local function dodaj(m, nazwa, c, r, rodzaj, d)
		nr += 1
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		local a, b, e, g = los(nr, 501), los(nr, 502), los(nr, 503), los(nr, 504)
		local f = math.atan2(c.Y, c.X) + 0.7 * (a - 0.5)
		local rr = c.Magnitude / Z.R
		local przod = if rodzaj == "rama" then 1.5 + 3 * b else 4 + 7 * b -- najdalej do siatki: przed bramkarzem nic nie zastyga
		local x = {
			m = m, b = m.Size, c = c, r = r, rodzaj = rodzaj,
			v = V3(cos(f), sin(f) + 0.12, 0) * (if rodzaj == "rama" then 1.2 + 4 * e else 5 + 12 * e) + V3(0, 0, przod),
			os = V3(a - 0.5, e - 0.5, 0.6 * (g - 0.5)).Unit,
			kat = (if rodzaj == "rama" then 0.35 else 1.6 + 2.6 * g) * (if a > 0.5 then 1 else -1),
			op = 0.05 * rr + 0.03 * g, g = 1.0 + 1.8 * g,
		}
		for i, w in d or {} do x[i] = w end
		table.insert(s.k, x)
		return x
	end
	for _, d in Dane.kosci do
		local n, c = d[1], V3(d[3], d[4], d[5])
		local m = Mix.czesc(Dane, n):Clone()
		if n == "Minutowa" or n == "Godzinowa" then
			dodaj(m, n, V3(0, 0, if n == "Minutowa" then 1.15 else 0.55), 3, "wskazowka", { nr = if n == "Minutowa" then 1 else 2 })
		else
			dodaj(m, n, c, 1.6, if n:find("Rama") then "rama" else "plyta")
		end
	end
	local wz = S.zebatka()
	for _, d in ZEBATKI do
		local m = wz:Clone()
		m.Size *= d[4]
		dodaj(m, "Zebatka", V3(d[1], d[2], d[3]), d[4], "zebatka", { obr = d[5] })
	end
	wz:Destroy()
	for q = 1, 3 do -- szyba zegara: odłamki rodzą się przy pęknięciu i lecą w stronę boiska
		local szyba = S.szklo(q)
		for i = q, SZKLO, 3 do
			local f, r = i * 2.4 + 0.4, 2.4 + 4.4 * los(i, 511)
			local m = szyba:Clone()
			local w = 1.2 + 0.8 * los(i, 512)
			m.Size *= w
			dodaj(m, "Szklo", V3(cos(f) * r, sin(f) * r, 1.9), w, "szklo", { kat = 0.9 * (los(i, 515) - 0.5), v = V3(Z.STRONA * (32 * (i - 0.5) / SZKLO - 9), (if i % 2 == 0 then -14 else -1) + 4 * los(i, 516), 5 + 6 * los(i, 514)), op = 0.02 * i / SZKLO, g = 0.8 })
		end
		szyba:Destroy()
	end
	return s
end

-- gdzie jest kawałek w chwili e sekund po pęknięciu (względem tarczy), bez obrotu własnego
local function lot(k, e)
	if e <= 0 then return k.c end
	local h = (1 - exp(-2.6 * e)) / 2.6
	return k.c + k.v * h - V3(0, k.g * e * e, 0)
end
function Z.miejsce(k, e)
	local p = Z.CFR * lot(k, e - k.op)
	return V3(p.X, max(p.Y, 0.35 + 0.35 * min(k.r, 1.2)), p.Z)
end
local function widac(k, jest)
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	return jest
end
function Z:schowaj()
	for _, k in self.k do widac(k, false) end
end
-- e: sekundy od pęknięcia; jest: 0–1 (składanie się i zwijanie tarczy); katy: wskazówki w stopniach; t: do spokojnego obrotu zębatek
function Z:ustaw(e, jest, katM, katG, t)
	if jest < 0.01 then return self:schowaj() end
	local R0 = Z.CFR
	for _, k in self.k do
		local ee = max(0, e - k.op)
		-- kawałki zlatują się spiralą do środka, zewnętrzne ostatnie
		local x = if jest > 0.999 or ee > 0 then 1 else gladko(0, 1, math.clamp(jest * 1.7 - 0.7 * k.c.Magnitude / Z.R, 0, 1))
		if k.rodzaj == "szklo" then x = min(1, ee * 9) elseif k.rodzaj == "zebatka" then x = min(1, ee * 7) end
		if widac(k, x > 0.02) then
			local obr = CFrame.identity
			if k.rodzaj == "zebatka" then
				obr = CFrame.Angles(0, 0, k.obr * (t + 6 * (1 - exp(-1.5 * ee))))
			elseif k.rodzaj == "wskazowka" then
				obr = CFrame.Angles(0, 0, -rad(if k.nr == 1 then katM else katG)) * CFrame.Angles(pi / 2, 0, 0) -- ostrze w górę tarczy, płasko na niej
			end
			if k.x ~= x then
				k.x = x
				k.m.Size = k.b * x
			end
			if ee > 0 then
				obr = CFrame.fromAxisAngle(k.os, k.kat * (1 - exp(-1.7 * ee)) * 1.6) * obr
				L.stan(k.m, L.W(CF(Z.miejsce(k, e)) * R0.Rotation * obr))
			else
				local w = CFrame.Angles(0, 0, 2.4 * (1 - x))
				local s = mix(0.25, 1, x)
				L.stan(k.m, L.W(R0 * CF(w * k.c * V3(s, s, 1)) * w * obr))
			end
		end
	end
end
return Z
