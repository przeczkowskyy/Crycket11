--!native
-- Bramka: słupki z białych klocków i siatka w kwadratowe oczka, która naprawdę ugina się od piłki. Układ bramki: +Z wychodzi z bramki w stronę boiska.
local L = require(script.Parent.Klocki)
local Ceg = require(script.Parent.Cegielki)
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local exp, max, min = math.exp, math.max, math.min
local B = {}
B.__index = B
local SZER, WYS, GL_D, GL_G = 8, 7.4, 3.6, 1.5 -- pół szerokości, wysokość, głębokość na dole i na górze
B.SZER, B.WYS = SZER, WYS -- strzały i obrony biorą wymiary stąd; to samo SZER_BRAMKI ma BoiskoDane.luau (kolizje i płot)
function B.tyl(y) return -(GL_D + (GL_G - GL_D) * y / WYS) end

-- belka z klocków: długość wzdłuż X, przekrój g × g, środek w zerze; wyp: wypustki na górze. Każdy rodzaj buduje się raz, potem idą kopie. Barwa siedzi w wierzchołkach, bo na części z obrazkiem Part.Color nie działa.
local WYP = 0.12 -- wysokość wypustki
local OSIE = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }
local wzory = {}
local function belka(dl, g, wyp, kolor)
	local klucz = ("%.2f %.2f %.2f"):format(dl, g, kolor.B)
	if not wzory[klucz] then
		local v, n, c, t, uv = {}, {}, {}, {}, {}
		local function klocek(sr, r, bezSpodu)
			for i = 0, 5 do
				local N = OSIE[i // 2 + 1] * (if i % 2 == 0 then 1 else -1)
				if not (bezSpodu and N.Y < 0) then
					local A = V3(math.abs(N.Y), math.abs(N.Z), math.abs(N.X))
					local C, nr = N:Cross(A), #v
					for q, e in { -A - C, A - C, A + C, C - A } do
						v[nr + q], n[nr + q], c[nr + q] = sr + (N + e) * r / 2, N, kolor
						uv[nr + q] = Ceg.uv(v[nr + q], N, g)
					end
					table.insert(t, { nr + 1, nr + 2, nr + 3 })
					table.insert(t, { nr + 1, nr + 3, nr + 4 })
				end
			end
		end
		local dol = if wyp then -WYP / 2 else 0
		klocek(V3(0, dol, 0), V3(dl, g, g))
		if wyp then
			local ile = math.round(dl / 0.9)
			for i = 1, ile do klocek(V3(dl * ((i - 0.5) / ile - 0.5), g / 2, 0), V3(0.4, WYP, 0.28), true) end
		end
		wzory[klucz] = Ceg.siatka(v, n, c, t, uv, { ciasna = true })
	end
	return wzory[klucz]:Clone()
end

function B.nowa(dom, cf)
	local s = setmetatable({ cf = cf, slupki = {}, spokoj = false, zar = -1 }, B)
	local function daj(a, b, g, kolor, wyp)
		local p = belka((b - a).Magnitude, g, wyp, kolor)
		p.Name, p.CastShadow = "Bramka", false
		p.CFrame = cf * CFrame.lookAt((a + b) / 2, b, if math.abs(b.Y - a.Y) > 1 then Vector3.zAxis else Vector3.yAxis) * CFrame.Angles(0, math.pi / 2, 0) * CF(0, if wyp then WYP / 2 else 0, 0)
		p.Parent = dom
		table.insert(s.slupki, p)
	end
	local BI, SZ, G = RGB(255, 252, 244), RGB(206, 212, 236), 0.44
	for _, x in { -SZER, SZER } do
		daj(V3(x, 0, 0), V3(x, WYS - G / 2, 0), G, BI)
		daj(V3(x, WYS, 0), V3(x, WYS, -GL_G), 0.22, SZ)
		daj(V3(x, WYS, -GL_G), V3(x, 0, -GL_D), 0.20, SZ) -- cieńsze o włos, żeby ścianki w rogach się nie pokrywały
		daj(V3(x, 0.11, 0), V3(x, 0.11, -GL_D), 0.22, SZ)
	end
	daj(V3(-SZER - G / 2, WYS, 0), V3(SZER + G / 2, WYS, 0), G, BI, true)
	daj(V3(-SZER, WYS, -GL_G), V3(SZER, WYS, -GL_G), 0.18, SZ)
	daj(V3(-SZER, 0.10, -GL_D), V3(SZER, 0.10, -GL_D), 0.20, SZ)

	-- siatka: każda nitka to łamana, której punkty odsuwa uderzenie
	local em = L.siatka()
	L.naroza(em, 9)
	local kol = em:AddColor(RGB(246, 248, 255), 0.88)
	s.nitki = {}
	local function nitka(n, f, bok)
		local t = { bok = bok * 0.045, p = {}, a = {}, b = {} }
		for i = 0, n do
			local p = f(i / n)
			t.p[i], t.a[i], t.b[i] = p, em:AddVertex(p - t.bok), em:AddVertex(p + t.bok)
			if i > 0 then
				em:SetFaceColors(em:AddTriangle(t.a[i - 1], t.a[i], t.b[i - 1]), { kol, kol, kol })
				em:SetFaceColors(em:AddTriangle(t.b[i - 1], t.a[i], t.b[i]), { kol, kol, kol })
			end
		end
		table.insert(s.nitki, t)
	end
	local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
	local NX, NY = 20, 10
	local OKO = 2 * SZER / NX -- oczka 0.8 × 0.74 studa
	for i = 0, NX do
		local x = -SZER + OKO * i
		nitka(18, function(q) return V3(x, WYS * q, B.tyl(WYS * q)) end, X)
		nitka(2, function(q) return V3(x, WYS, -GL_G * q) end, X)
	end
	for i = 0, NY do
		local y = WYS * i / NY
		nitka(28, function(q) return V3(-SZER + 2 * SZER * q, y, B.tyl(y)) end, Y)
		for _, x in { -SZER, SZER } do nitka(4, function(q) return V3(x, y, B.tyl(y) * q) end, Y) end
	end
	nitka(20, function(q) return V3(-SZER + 2 * SZER * q, WYS, -GL_G / 2) end, Z)
	for i = 1, 4 do -- na bokach pionowe nitki kończą się na skosie
		local h = WYS * min(1, (GL_D - OKO * i) / (GL_D - GL_G))
		for _, x in { -SZER, SZER } do nitka(8, function(q) return V3(x, h * q, -OKO * i) end, Z) end
	end
	s.em = L.zywa(em)
	local m = L.czesc(s.em, Enum.Material.SmoothPlastic, 0.02, true)
	m.Name, m.DoubleSided, m.CFrame, m.Parent = "Siatka", true, cf, dom
	s.siatka = m
	return s
end

-- łuna ognia na słupkach i siatce, 0–1
function B:swiec(x, kolor) -- kolor: barwa, w którą przechodzą słupki i siatka
	x = math.floor(x * 50 + 0.5) / 50
	if x == self.zar then return end
	self.zar = x
	local k = Color3.new(1, 1, 1):Lerp(kolor, x)
	for _, p in self.slupki do Ceg.barwa(p, k) end
	self.siatka.Color = k
end
-- punkt: miejsce trafienia w układzie bramki, moc: ugięcie w studach (ujemne = odbicie), fala: drobne drżenie po trafieniu
function B:ustaw(punkt, moc, fala, faza)
	local cicho = math.abs(moc) < 0.002 and fala < 0.002
	if cicho and self.spokoj then return end
	self.spokoj = cicho
	local em = self.em
	for _, n in self.nitki do
		for i, p in n.p do
			local od = p - punkt
			local r2 = od:Dot(od)
			-- brzegi trzymają się słupków
			local luz = max(0, 1 - (math.abs(p.X) / SZER) ^ 4) * max(0, 1 - (p.Y / WYS) ^ 6) * min(1, -p.Z / 1.2)
			local d = moc * exp(-r2 / 5.5) + fala * math.sin(math.sqrt(r2) * 1.7 - faza) * exp(-r2 / 30)
			local q = p + V3(0, 0, -d * luz) - (if r2 > 0.01 then od * (0.10 * moc * exp(-r2 / 7) * luz) else Vector3.zero)
			em:SetPosition(n.a[i], q - n.bok)
			em:SetPosition(n.b[i], q + n.bok)
		end
	end
end
return B
