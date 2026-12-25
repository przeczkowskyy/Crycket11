--!native
--!optimize 2
-- Woda bramkarza („Tidal Claw”): ciało fali z klocków (jedna żywa siatka), kręgi i tafle na murawie, barwy kropel.
-- Łapa, kłęby piany, mała fala, wiadro i czapka to rzeźby z DaneLapy.luau, DanePiany.luau i DaneWody.luau (robi je modele/fala.py).
local L = require(script.Parent.Klocki)
local Mix = require(script.Parent.Mix)
local Cegielki = require(script.Parent.Cegielki)
local DaneWody, DanePiany = require(script.Parent.DaneWody), require(script.Parent.DanePiany)
local mix, los, E = L.mix, L.los, L.E
local V3, V2, RGB = Vector3.new, Vector2.new, Color3.fromRGB
local sin, abs, min, max, sqrt = math.sin, math.abs, math.min, math.max, math.sqrt
local W = {}
-- tony kropel i piany (kostki świecą, więc to barwy z ekranu): 1–4 woda od jasnej do ciemnej, 5–6 piana
W.TONY = { RGB(178, 255, 244), RGB(74, 226, 226), RGB(20, 166, 190), RGB(12, 108, 150), RGB(252, 254, 255), RGB(196, 212, 248) }

function W.bryla(nazwa) return Mix.czesc(if nazwa:find("^P") then DanePiany else DaneWody, nazwa):Clone() end -- Piana1, Piana2, Para1, Kula, Grzbiet, Czapka

---------------------------------------------------------------- na murawie: płaskie pola w XZ, promień 1
local GLEBIA, FALKA, BRZEG, PIANA = E(RGB(14, 92, 118)), E(RGB(22, 118, 142)), E(RGB(62, 206, 214)), E(RGB(226, 252, 255))
function W.tafla(n) -- mokry ślad: dwa płaskie tony, krótkie falki i brzeg z kostek
	local kr = 2 / n
	return L.plaskorzezba(n, 1, function(x, y)
		local q = sqrt(x * x + y * y)
		if q > 1 then return nil end
		if q > 1 - 1.5 * kr then return if (x * 3.1 + y * 2.3) // 0.5 % 3 == 0 then PIANA else BRZEG, 0.55 * kr end
		local i, j = (x / kr) // 1, (y / kr) // 1
		return if (i // 3 + 2 * j) % 7 == 0 and j % 3 == 0 then FALKA else GLEBIA, 0
	end, { lezy = true, tyl = 0 })
end
function W.krag(n) -- rozchodzący się krąg: rząd kostek, co trzecia z piany
	local kr = 2 / n
	return L.plaskorzezba(n, 1, function(x, y)
		local q = sqrt(x * x + y * y)
		if q > 1 or q < 1 - 1.45 * kr then return nil end
		return if ((x + y) / kr) // 2 % 3 == 0 then PIANA else BRZEG, 0.8 * kr
	end, { lezy = true, tyl = 0 })
end

---------------------------------------------------------------- ciało fali: klocki płyną po krzywej od stopy fali do nadgarstka łapy
-- Każdy klocek stoi równo z bramką, więc łuk sam układa się w schody. Grubość klocka rośnie i maleje w rytmie fali.
local N, J = 26, 7 -- rzędów wzdłuż fali i klocków w rzędzie
W.N, W.J = N, J
local PROFIL = { 0.62, 0.86, 1, 1.04, 1, 0.86, 0.62 } -- grubość w poprzek: na brzegach cieńsza
local WODA = { RGB(190, 255, 246), RGB(84, 240, 236), RGB(34, 190, 204), RGB(16, 134, 166), RGB(8, 78, 118) }
local PIANA_W = RGB(255, 255, 255)
-- brzegi fali są jasne, środek ciemny, a wzdłuż biegną długie smugi prądu; każda kolumna zmienia ton w innym miejscu
local KOL = { 2, 2, 4, 4, 4, 2, 2 }
local function tonKlocka(i, j)
	local s = (i + ({ 0, 5, 2, 9, 6, 11, 3 })[j]) % 13
	return WODA[math.clamp(KOL[j] + (if s < 3 then -1 elseif s < 8 then 0 else 1), 1, 5)]
end
-- narożnik klocka: numer 1 + (x > 0) + 2 (y > 0) + 4 (z > 0); ściana: normalna, mnożnik barwy, cztery narożniki od lewego dolnego patrzącego
local SCIANY = {
	{ V3(0, 1, 0), 1.1, { 7, 8, 4, 3 } }, { V3(0, 0, 1), 1, { 5, 6, 8, 7 } }, { V3(0, 0, -1), 0.80, { 2, 1, 3, 4 } },
	{ V3(1, 0, 0), 0.88, { 6, 2, 4, 8 } }, { V3(-1, 0, 0), 0.92, { 1, 5, 7, 3 } }, { V3(0, -1, 0), 0.62, { 1, 2, 6, 5 } },
}
local Cialo = {}
Cialo.__index = Cialo
function W.cialo(dom, osie) -- osie: obrót bramki; klocki stoją równo z nią
	local em, ATR = L.siatka(), Enum.MeshAttribute
	L.naroza(em, 100)
	local v, f, c, fc, fn, fuv = {}, {}, {}, {}, {}, {}
	for i = 1, N do
		for j = 1, J do
			local kol = tonKlocka(i, j)
			local b = #v
			for q = 0, 7 do v[b + q + 1] = V3(i + q % 2, j + q // 2 % 2, q // 4) * 0.02 end
			for nr, s in SCIANY do
				local m, r = s[2], s[3]
				table.insert(c, if nr == 6 then kol:Lerp(WODA[5], 0.55) elseif m > 1 then kol:Lerp(PIANA_W, 0.32) else Color3.new(kol.R * m, kol.G * m, kol.B * m))
				for _, q in { { 1, 2, 3 }, { 1, 3, 4 } } do
					table.insert(f, { b + r[q[1]], b + r[q[2]], b + r[q[3]] })
					table.insert(fc, { #c, #c, #c })
					table.insert(fn, { nr, nr, nr })
					table.insert(fuv, q)
				end
			end
		end
	end
	local function numery(lista, id)
		local w = table.create(#lista)
		for i, x in lista do w[i] = { id[x[1]], id[x[2]], id[x[3]] } end
		return w
	end
	local vi = em:BatchAdd(ATR.Vertex, v)
	local fi = em:BatchAdd(ATR.Face, numery(f, vi))
	local normalne = {}
	for nr, s in SCIANY do normalne[nr] = osie * s[1] end
	em:BatchSetFaceAttributes(fi, numery(fn, em:BatchAdd(ATR.Normal, normalne)))
	em:BatchSetFaceAttributes(fi, numery(fc, em:BatchAdd(ATR.Color, c, table.create(#c, 1))))
	em:BatchSetFaceAttributes(fi, numery(fuv, em:BatchAdd(ATR.UV, { V2(0, 0.125), V2(0.25, 0.125), V2(0.25, 0), V2(0, 0) }))) -- klocek to jedna cegiełka: jasny brzeg u góry, spoina u dołu
	local s = setmetatable({ em = L.zywa(em), v = vi, os = osie, kl = {} }, Cialo)
	for i = 1, N * J do s.kl[i] = { p = Vector3.zero, h = Vector3.zero } end -- środek i połowa boków każdego klocka
	s.m = L.czesc(s.em, Enum.Material.Plaster, 1, true)
	s.m.Name, s.m.TextureID, s.m.Parent = "Fala", Cegielki.OBRAZ, dom
	return s
end
function Cialo:schowaj() if self.m.Transparency < 1 then self.m.Transparency = 1 end end
function Cialo:_oddaj()
	self.m.Transparency = 0
	local em, v, o = self.em, self.v, self.os
	local X, Y, Z = o.XVector, o.YVector, o.ZVector
	for i, k in self.kl do
		local x, y, z, p, b = X * k.h.X, Y * k.h.Y, Z * k.h.Z, k.p, (i - 1) * 8
		local a, c = p - y - z, p + y - z
		local d, e = p - y + z, p + y + z
		em:SetPosition(v[b + 1], a - x)
		em:SetPosition(v[b + 2], a + x)
		em:SetPosition(v[b + 3], c - x)
		em:SetPosition(v[b + 4], c + x)
		em:SetPosition(v[b + 5], d - x)
		em:SetPosition(v[b + 6], d + x)
		em:SetPosition(v[b + 7], e - x)
		em:SetPosition(v[b + 8], e + x)
	end
end
-- tor(u) → środek fali; szer(u) → pół szerokości, pół grubości; bieg: o ile rzędów woda już spłynęła; t: czas
function Cialo:_licz(tor, szer, bieg, t)
	local X, Y, Z = self.os.XVector, self.os.YVector, self.os.ZVector
	for i = 1, N do
		local w = (i - 1 + bieg) / N
		local u = w % 1
		local p = tor(u)
		local st = tor(min(1, u + 0.02)) - tor(max(0, u - 0.02))
		local dl = st.Magnitude * 0.5 / (min(1, u + 0.02) - max(0, u - 0.02)) / N -- połowa odstępu między rzędami
		st = if st.Magnitude > 1e-4 then st.Unit else Y
		local bok = (X - st * X:Dot(st)).Unit
		local g = bok:Cross(st) -- na zewnątrz: ku widzowi
		local A, B = szer(u)
		local zy, zz = abs(st:Dot(Y)), abs(st:Dot(Z))
		local gy, gz = abs(g:Dot(Y)), abs(g:Dot(Z))
		local konc = L.gladko(0, 0.035, u) * (1 - 0.6 * L.gladko(0.93, 1, u)) -- klocek rodzi się pod ziemią i chowa w łapie
		local a = A / J
		for j = 1, J do
			local k = self.kl[(i - 1) * J + j]
			local r = 0.07 * ((i * 2 + j * 3) % 4) + 0.24 * sin(13 * u - 6 * t + 0.9 * j) -- stały relief i fala, która po nim biegnie
			local gr = (B * PROFIL[j] + r * min(1, B)) * konc
			local dd = dl * (1.16 + 0.05 * (i % 3)) * min(1, 0.3 + konc)
			k.p = p + bok * (a * (2 * j - 1 - J)) + g * (0.35 * r)
			k.h = V3(a * (1.03 + 0.05 * ((i + j) % 3)) * konc, zy * dd + gy * gr, zz * dd + gz * gr)
		end
	end
end
function Cialo:pokaz(tor, szer, bieg, t)
	self:_licz(tor, szer, bieg, t)
	self:_oddaj()
end
-- FALA PĘKA: te same klocki rozlatują się i maleją. Najpierw _licz z chwili pęknięcia, e = sekundy od niej, srodek = skąd idzie siła.
function Cialo:rozpad(tor, szer, bieg, t, e, srodek, sila)
	self:_licz(tor, szer, bieg, t)
	for i, k in self.kl do
		local a, b, c = los(i, 1.3), los(i, 2.7), los(i, 4.9)
		local x = min(1, e / (0.85 + 0.55 * a))
		local bk = mix(0.34, 0.74, b * b) * (1 - L.gladko(0.55, 1, x)) -- z płyty robi się kostka
		local q = L.gladko(0, 0.16, e)
		local d = k.p - srodek
		local kier = (d.Unit + V3(a - 0.5, 0.55 + 0.5 * c, b - 0.3)).Unit
		local p = k.p + kier * (sila * (0.5 + 0.9 * c) * (1 - math.exp(-1.6 * e)) / 1.6) - V3(0, 9 * e * e, 0)
		k.p = if p.Y < bk then V3(p.X, bk, p.Z) else p
		k.h = k.h:Lerp(V3(bk, bk, bk), q)
	end
	self:_oddaj()
end
-- miejsce dla piany na klocku fali (rząd, kolumna) → punkt, 0–1: jak duży jest teraz ten klocek
function Cialo:grzbiet(i, j)
	local k = self.kl[(i - 1) * J + j]
	return k.p + self.os.YVector * (0.8 * k.h.Y) + self.os.ZVector * (0.5 * k.h.Z), min(1, k.h.X / 0.35)
end
return W
