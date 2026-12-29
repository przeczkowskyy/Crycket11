--!native
-- ZBLIŻENIE OCZU przez cały ekran, chwila ciszy przed kopnięciem: jedna twarz z dwóch połówek. Z lewej jasny kotek z bursztynowym okiem, z prawej czarny brat z okiem z lodu, między nimi nitka.
-- Czerwona kreska przebiega przez ekran, czerń się zamyka, kreska rozchodzi się jak powieki i widać oczy; źrenice się zwężają, powieki się zamykają, a czerń rozsuwa się na skok braci.
-- Wszystko stoi tuż przed kamerą, bliżej niż plansze pojedynku (Starcie.luau rysuje od 1,05 studa, ale tylko liczby siłowania; zapowiedzi od 1,3). Czasy: Plan.luau, rysunek: DaneOczu (modele/skille/bracia_oczy.py).
local L = require(script.Parent.Klocki)
local Plan = require(script.Parent.Plan)
local Dane = require(script.Parent.DaneOczu)
local Kot = require(script.Parent.Kot)
local gladko, udzial, mix, wyjscie = L.gladko, L.udzial, L.mix, L.wyjscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, max, exp, atan2, sqrt = math.sin, math.max, math.exp, math.atan2, math.sqrt
local O = {}
O.__index = O
local NX, NY, SR, SKOS = Dane.nx, Dane.ny, Dane.sr, Dane.skos
local ILE = 0.64 -- jaką część wysokości ekranu zajmują otwarte oczy
local NITKA, ZAR = RGB(255, 40, 54), RGB(255, 170, 160)
O.OD, O.DO = Plan.KRESKA, Plan.ODSLANIA + 0.13

local function rysunek(kto)
	local w, p, z = Dane[kto], {}, if kto == "rudy" then 1 else -1
	for k, h in Dane.barwy[kto] do p[k:byte()] = L.E(Color3.fromHex(h)) end
	return L.plaskorzezba(NX, NX / 2, function(x, y)
		local i, j = (z * x + NX / 2 + 0.5) // 1, (NY / 2 - y + 0.5) // 1
		return p[w[j]:byte(i)], 0
	end, { ny = NY, tyl = false })
end
function O.nowe(dom)
	local s = setmetatable({ wl = true }, O)
	local function wpisz(m, nazwa)
		m.Name, m.Parent = nazwa, dom
		return { m = m, b = m.Size }
	end
	s.polowki = { wpisz(Kot.wzor("oko rudy", function() return rysunek("rudy") end), "OczyRudy"), wpisz(Kot.wzor("oko czarny", function() return rysunek("czarny") end), "OczyCzarny") }
	local function zrenica()
		local czern = L.E(RGB(6, 6, 12))
		return L.plaskorzezba(9, 4.5, function(x, y) return if (x / 3.9) ^ 2 + (y / 10.6) ^ 2 < 1 then czern else nil, 0 end, { ny = 21, tyl = false, polowa = 10.5 })
	end
	s.zrenice = { wpisz(Kot.wzor("zrenica", zrenica), "Zrenica"), wpisz(Kot.wzor("zrenica", zrenica), "Zrenica") }
	local function klocek(barwa, nazwa)
		local m = L.kopia("kostka", dom)
		m.Material, m.Color = Enum.Material.Neon, L.E(barwa)
		return wpisz(m, nazwa)
	end
	s.czern = { klocek(RGB(0, 0, 0), "Czern"), klocek(RGB(0, 0, 0), "Czern") }
	s.brzegi = { klocek(NITKA, "Kreska"), klocek(NITKA, "Kreska") }
	s.nitka = { klocek(NITKA, "NitkaOczu"), klocek(ZAR, "NitkaOczu") }
	s.lista = {}
	for _, g in { s.polowki, s.zrenice, s.czern, s.brzegi, s.nitka } do for _, x in g do table.insert(s.lista, x) end end
	s:schowaj()
	return s
end
function O:_widac(x, jest)
	if x.wl ~= jest then
		x.wl = jest
		x.m.Transparency = if jest then 0 else 1
	end
end
function O:schowaj()
	if not self.wl then return end
	self.wl = false
	for _, x in self.lista do self:_widac(x, false) end
end
-- K: kamera na boisku, tg: tangens połowy kąta widzenia w pionie, pol: połowa szerokości kadru na jednostkę głębi
function O:ustaw(t, K, tg, pol)
	if t < O.OD or t >= O.DO then return self:schowaj() end
	self.wl = true
	local px0 = max(ILE * 2 * tg / NY, 1.03 * pol / SR) -- bok piksela na jednostkę głębi; na bardzo szerokim ekranie większy, żeby starczyło rysunku
	local otw = wyjscie(udzial(Plan.OTWIERA, Plan.OTWIERA + 0.10, t), 3) * (1 - gladko(Plan.ZAMYKA, Plan.ODSLANIA, t))
	local zbl = 1 + 0.07 * udzial(Plan.OTWIERA, Plan.ODSLANIA, t) -- powolny najazd
	local e = t - Plan.MRUZY
	local dr = if e > 0 then 0.9 * exp(-14 * e) else 0 -- drgnięcie, gdy źrenice się zwężają
	local dx, dy = dr * sin(t * 160), dr * sin(t * 131 + 1)
	local function naEkran(x, y, g) -- x, y w pikselach od środka ekranu
		return K * CF((x + dx) * px0 * g, (y + dy) * px0 * g, -g)
	end
	local function kostka(q, cf, sz, wys, g)
		local jest = sz > 0.05 and wys > 0.05
		self:_widac(q, jest)
		if not jest then return end
		q.m.Size = V3(sz * px0 * g, wys * px0 * g, 0.004)
		L.stan(q.m, cf)
	end
	-- czerń: dwie płyty schodzą się na środku i na końcu się rozchodzą
	local zam = gladko(Plan.KRESKA + 0.01, Plan.OTWIERA, t) * (1 - gladko(Plan.ODSLANIA, O.DO, t) ^ 1.3)
	local szer, wys = 2.3 * pol / px0, 1.25 * tg / px0
	for i, q in self.czern do
		local z = if i == 1 then 1 else -1
		kostka(q, naEkran(0, z * wys * (0.5 + 1 - zam), 1.24), szer, wys + 0.4, 1.24)
	end
	-- połówki i źrenice
	local jest = otw > 0.02
	for i, q in self.polowki do
		local z = if i == 1 then -1 else 1
		self:_widac(q, jest)
		self:_widac(self.zrenice[i], jest)
		if jest then
			local k = px0 * 1.18 * zbl
			q.m.Size = V3(q.b.X * k, q.b.Y * k * otw, 0.004)
			L.stan(q.m, naEkran(z * (SR - NX / 2) * zbl, 0, 1.18))
			local zr = self.zrenice[i]
			local wasko = mix(1.55, 0.62, wyjscie(udzial(Plan.MRUZY, Plan.MRUZY + 0.07, t), 3)) -- z szerokiej w szparkę
			k = px0 * 1.17 * zbl
			zr.m.Size = V3(zr.b.X * k * wasko, zr.b.Y * k * otw, 0.004)
			L.stan(zr.m, naEkran(z * Dane.oko[1] * zbl, Dane.oko[2] * zbl * otw, 1.17))
		end
	end
	-- kreska przebiega od lewej do prawej, rozchodzi się w oba brzegi kadru, na chwilę znowu jest jedna, a potem odjeżdża razem z czernią w górę i w dół (na środku przecinałaby braciom szyje)
	local bieg = gladko(Plan.KRESKA, Plan.KRESKA + 0.06, t)
	local pol_, dl = pol / px0, 2.1 * pol / px0
	local gr = mix(1.5, 0.9, otw) * (1 + 0.5 * exp(-30 * max(0, t - Plan.ODSLANIA)) * gladko(Plan.ZAMYKA, Plan.ODSLANIA, t))
	local brzeg = if t < Plan.ODSLANIA then NY / 2 * zbl * otw else wys * (1 - zam)
	for i, q in self.brzegi do
		local z = if i == 1 then 1 else -1
		kostka(q, naEkran(-1.05 * pol_ + dl * bieg / 2, z * brzeg, 1.16), dl * bieg, gr, 1.16)
	end
	-- ukośna nitka między połówkami: czerwona, z jasnym rdzeniem, drży jak struna
	local a, b = SKOS * zbl, NY / 2 * zbl * otw
	local kat = atan2(b, a)
	local dlg = 2 * sqrt(a * a + b * b)
	local puls = 1 + 0.25 * sin(t * 90)
	kostka(self.nitka[1], naEkran(0, 0, 1.165) * KAT(0, 0, kat), if jest then dlg else 0, 2.0 * puls, 1.165)
	kostka(self.nitka[2], naEkran(0, 0, 1.155) * KAT(0, 0, kat), if jest then dlg else 0, 0.7 * puls, 1.155)
end
return O
