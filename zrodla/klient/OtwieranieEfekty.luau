--!native
--!optimize 2
-- Efekty otwierania kapsuły (Otwieranie.luau): barwy, siatki wzorcowe, pule kostek i ich ruch. Wszystko jest funkcją czasu sceny, nic nie powstaje w funkcji klatki.
-- Styl MIX: kostki i schodkowe płytki, a rzecz znika, bo maleje. Przezroczyste są tylko: bańka z sylwetką, poświata i snopy światła, cień i kręgi na ziemi.
-- DRABINA (MOC): im wyższa klasa, tym więcej, a klasa 6 (MYTHIC) ma rzeczy, których nie ma żadna inna: skorupę z kostek na orbie, wielki słup z klocków,
-- pierścień kostek dookoła zwierzaka i deszcz konfetti w jego barwach. DIVINE (7) dokłada świt: dwie kolumny światła i białe skrzydła, SECRET (8) zaćmienie: czarną
-- tarczę w złotej obręczy za orbem i zwierzakiem.
-- WIELKOŚCI (Otwieranie, SZCZEBLE) mają własne rzeczy, tym więcej, im wyższy szczebel: kostki do nabierania i odrzut, grudy ziemi, od HUGE połamana ziemia (od COLOSSAL więcej, od TITANIC cały wieniec płyt),
-- od GALACTIC gwiazdy na niebie, a przy INFINITE te same gwiazdy układają się w znak nieskończoności; BEYOND, ABSOLUTE i ULTIMATE: w jeden, dwa i trzy pierścienie.
-- SEKRETNE: kocie oko po awansie na SECRET (oko) i sześć aktów w tabeli POPISY (aksolotl, kapibara, zacmienie, flaming, leniwiec, motyl): oprócz kostek mają własne siatki (siatki, ruch w `g`); trzy nowsze budują je z WZORY_AKTU, dopiero gdy ten zwierzak naprawdę wypadł.
-- BOHATEROWIE FILMU (dwojka, dama, jedynka, dziewiatka): scena ma klasę 1, więc nic z drabiny się nie świeci; wszystko robią ich akty w POPISY.
-- UCZCIWOŚĆ: każdy efekt bierze moc z klasy, na której orb stoi TERAZ (c.k), a nie z wyniku. Dopóki orb się wspina, nic nie zdradza, dokąd dojdzie.
local Wspolne = game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local L = require(Wspolne:WaitForChild("Klocki"))
local S = require(Wspolne:WaitForChild("Siatki"))
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, clamp, abs, exp, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.clamp, math.abs, math.exp, math.floor, math.sqrt
local TAU, Y, BIEL = 2 * pi, Vector3.yAxis, Color3.new(1, 1, 1)
local PLASKO = V3(1, 0, 1)
local gladko, mix, los, wyjscie, sprezyscie = L.gladko, L.mix, L.los, L.wyjscie, L.sprezyscie
local KOSTKA, NEON, GLADKI = Enum.PartType.Block, Enum.Material.Neon, Enum.Material.SmoothPlastic
local E = {}

-- barwa rzadkości: odcienie z Katalog.RZADKOSCI, ale nasycone, bo dzienne światło i poświata je rozjaśniają. Części z Neonu dostają ją przez S.E. ORB2: od PRIMAL w górę druga barwa, którą świeci co druga, trzecia kostka
E.ORB = { common = RGB(166, 172, 190), uncommon = RGB(36, 190, 78), rare = RGB(28, 126, 255), epic = RGB(180, 66, 250), legendary = RGB(255, 178, 16), mythic = RGB(255, 40, 96), divine = RGB(70, 232, 214),
	primal = RGB(255, 112, 20), astral = RGB(250, 78, 220), ascended = RGB(120, 210, 255), eternal = RGB(74, 84, 255), godly = RGB(255, 196, 30), omega = RGB(255, 26, 30), secret = RGB(255, 204, 84), hero = RGB(236, 36, 54),
	immortal = RGB(20, 214, 110), supreme = RGB(255, 34, 140), limitless = RGB(255, 246, 255) }
E.ORB2 = { primal = RGB(92, 206, 40), astral = RGB(112, 72, 255), ascended = RGB(236, 250, 255), eternal = RGB(70, 255, 196), godly = RGB(255, 252, 226), omega = RGB(255, 158, 20), hero = RGB(255, 200, 56), immortal = RGB(255, 206, 50), supreme = RGB(60, 226, 255), limitless = RGB(255, 120, 224) }
E.NIC = RGB(226, 232, 246) -- światło przed otwarciem: dla każdej klasy takie samo
-- luna: poświata; ogon: krycie śladu; slup: z ilu klocków, bok: ich wielkość; prom: promienie; isk: iskry; konf: konfetti; orbi: kostki krążące dookoła orbu;
-- kost, wys: fala kostek na ziemi (ile, jak wysoko); fale: kręgi na ziemi; lampa, noc (przygaszenie krainy), blysk: światło
E.MOC = {
	{ luna = 0, ogon = 0.35, slup = 0, bok = 0, fale = 0, prom = 0, isk = 0, konf = 0, orbi = 0, kost = 10, wys = 0.30, lampa = 0, noc = 0, blysk = 0 },
	{ luna = 0.34, ogon = 0.60, slup = 0, bok = 0, fale = 1, prom = 0, isk = 9, konf = 0, orbi = 3, kost = 12, wys = 0.45, lampa = 0.3, noc = 0, blysk = 0.45 },
	{ luna = 0.50, ogon = 0.80, slup = 0, bok = 0, fale = 1, prom = 0, isk = 13, konf = 8, orbi = 6, kost = 14, wys = 0.60, lampa = 0.55, noc = 0.25, blysk = 0.60 },
	{ luna = 0.72, ogon = 0.95, slup = 6, bok = 0.60, fale = 2, prom = 8, isk = 18, konf = 14, orbi = 9, kost = 18, wys = 0.80, lampa = 0.9, noc = 0.70, blysk = 0.80 },
	{ luna = 0.95, ogon = 1.10, slup = 7, bok = 0.90, fale = 2, prom = 12, isk = 24, konf = 22, orbi = 12, kost = 22, wys = 1.05, lampa = 1.35, noc = 1.00, blysk = 1.00 },
	{ luna = 1.05, ogon = 1.25, slup = 9, bok = 1.50, fale = 2, prom = 12, isk = 28, konf = 80, orbi = 18, kost = 26, wys = 1.45, lampa = 1.6, noc = 1.10, blysk = 1.00 },
	{ luna = 1.05, ogon = 1.25, slup = 10, bok = 1.55, fale = 2, prom = 12, isk = 28, konf = 80, orbi = 21, kost = 26, wys = 1.50, lampa = 1.7, noc = 0.80, blysk = 1.00 },
	{ luna = 1.05, ogon = 1.25, slup = 11, bok = 1.65, fale = 2, prom = 14, isk = 30, konf = 80, orbi = 24, kost = 28, wys = 1.60, lampa = 1.8, noc = 1.25, blysk = 1.00 },
}
local CUKIERKI = { RGB(255, 96, 170), RGB(72, 190, 255), RGB(255, 204, 52), RGB(110, 226, 120), RGB(176, 120, 255) }
E.AKCENT = { gold = { RGB(255, 196, 44), RGB(255, 232, 140) }, rainbow = CUKIERKI, diamond = { RGB(120, 214, 255), RGB(226, 248, 255) },
	emerald = { RGB(16, 196, 92), RGB(150, 255, 186) }, ruby = { RGB(232, 18, 62), RGB(255, 142, 156) },
	amethyst = { RGB(146, 52, 240), RGB(222, 176, 255) }, opal = { RGB(255, 176, 220), RGB(170, 246, 236), RGB(255, 246, 206) }, obsidian = { RGB(255, 96, 24), RGB(44, 32, 56) },
	plasma = { RGB(36, 96, 255), RGB(170, 244, 255) }, stellar = { RGB(255, 206, 84), RGB(104, 72, 220) } }
E.PYL = { trawa = RGB(214, 226, 176), pustynia = RGB(246, 216, 158), candy = RGB(255, 220, 236), ocean = RGB(214, 240, 232), wulkan = RGB(150, 120, 130), kosmos = RGB(196, 178, 246), lodowiec = RGB(240, 250, 255), miasto = RGB(178, 146, 255), olimp = RGB(255, 240, 206), widmo = RGB(190, 152, 242), smocza = RGB(255, 214, 226), krol = RGB(255, 236, 180) }
-- odłamki, które wylatują z kapsuły przy otwarciu: c spadają i odbijają się, l unoszą się (co który, jak szybko); neon: lekkie świecą; dl: wydłużone jak posypka
local ODL = {
	trawa = { c = { RGB(104, 204, 72), RGB(54, 150, 60), RGB(255, 250, 240) }, l = { RGB(255, 128, 194), RGB(255, 226, 96) }, co = 3, wznos = 1.6 }, -- darń i płatki
	pustynia = { c = { RGB(248, 200, 120), RGB(206, 142, 74), RGB(28, 190, 188) }, l = { RGB(255, 232, 172), RGB(80, 224, 212) }, co = 4, wznos = 1.2 }, -- cegiełki i piasek
	candy = { c = { RGB(255, 112, 184), RGB(88, 224, 196), RGB(84, 176, 255), RGB(255, 208, 64) }, l = { RGB(255, 246, 250), RGB(255, 190, 224) }, co = 4, wznos = 1.4, dl = 2.3 }, -- posypka i cukier
	ocean = { c = { RGB(255, 142, 112), RGB(255, 232, 200), RGB(250, 188, 96) }, l = { RGB(172, 236, 255), RGB(232, 252, 255) }, co = 2, wznos = 3.6 }, -- muszle i bąbelki
	wulkan = { c = { RGB(74, 54, 76), RGB(112, 82, 98), RGB(52, 38, 58) }, l = { RGB(255, 128, 32), RGB(255, 206, 72) }, co = 2, wznos = 4.4, neon = true }, -- bazalt i żar
	kosmos = { c = { RGB(132, 104, 214), RGB(92, 74, 170) }, l = { RGB(255, 255, 255), RGB(196, 160, 255), RGB(112, 226, 255) }, co = 2, wznos = 1.9, neon = true }, -- okruchy planety i gwiezdny pył
	lodowiec = { c = { RGB(40, 126, 222), RGB(112, 88, 206), RGB(255, 255, 255) }, l = { RGB(36, 224, 140), RGB(255, 84, 204) }, co = 2, wznos = 1.8, neon = true }, -- lód i zorza
	miasto = { c = { RGB(52, 44, 84), RGB(84, 70, 124) }, l = { RGB(255, 74, 180), RGB(60, 232, 255), RGB(255, 226, 90) }, co = 2, wznos = 3, neon = true }, -- ciemny beton i neony
	olimp = { c = { RGB(255, 250, 238), RGB(62, 92, 208), RGB(255, 190, 48) }, l = { RGB(255, 240, 170), RGB(255, 255, 255) }, co = 2, wznos = 2, neon = true }, -- marmur i złoto
	widmo = { c = { RGB(92, 52, 140), RGB(255, 140, 40), RGB(58, 36, 92) }, l = { RGB(180, 255, 110), RGB(255, 190, 90) }, co = 2, wznos = 2.4, neon = true }, -- dynie i duchy
	smocza = { c = { RGB(200, 36, 52), RGB(52, 180, 124), RGB(255, 200, 72) }, l = { RGB(255, 150, 196), RGB(255, 232, 242), RGB(255, 214, 96) }, co = 2, wznos = 1.6, neon = true }, -- czerwień, jadeit, płatki wiśni
	krol = { c = { RGB(255, 204, 48), RGB(52, 88, 204), RGB(255, 253, 250) }, l = { RGB(255, 240, 160), RGB(255, 210, 58) }, co = 2, wznos = 2.4, neon = true }, -- kula ze sklepu, nie z krainy: złoto, szafir i biel zamiast darni
}

---------------------------------------------------------------- siatki wzorcowe
-- Każdy wzór to jedna siatka o promieniu 1, potem tylko kopie; barwę i krycie daje część.
-- sciany: { cztery rogi, krycie, ciemniej = 0–1, kol = własna barwa }
local function siatka(sciany, material)
	local em = L.siatka()
	L.naroza(em, 1.01)
	for _, q in sciany do
		local w = {}
		for i = 1, 4 do w[i] = em:AddVertex(q[i]) end
		local k = em:AddColor((q.kol or BIEL):Lerp(Color3.new(), q.ciemniej or 0), q[5] or 1)
		em:SetFaceColors(em:AddTriangle(w[1], w[2], w[3]), { k, k, k })
		em:SetFaceColors(em:AddTriangle(w[1], w[3], w[4]), { k, k, k })
	end
	local m = L.czesc(em, material or NEON, 0.02)
	m.DoubleSided = true
	return m
end
local function pudelko(w, a, b, kr, kol)
	local function r(x, y, c) return V3(if x > 0 then b.X else a.X, if y > 0 then b.Y else a.Y, if c > 0 then b.Z else a.Z) end
	table.insert(w, { r(0, 1, 0), r(0, 1, 1), r(1, 1, 1), r(1, 1, 0), kr, kol = kol })
	table.insert(w, { r(0, 0, 0), r(1, 0, 0), r(1, 0, 1), r(0, 0, 1), kr, ciemniej = 0.35, kol = kol })
	for _, c in { 0, 1 } do
		table.insert(w, { r(0, 0, c), r(0, 1, c), r(1, 1, c), r(1, 0, c), kr, ciemniej = 0.12, kol = kol })
		table.insert(w, { r(c, 0, 0), r(c, 1, 0), r(c, 1, 1), r(c, 0, 1), kr, ciemniej = 0.22, kol = kol })
	end
end
-- pola siatki n × n w ośmiokącie o promieniu 1: f(odległość od środka) → krycie albo nil; sąsiednie pola w rzędzie to jeden prostokąt; h: wysokość ścianek
local function pola(n, f, h)
	local w, b = {}, 2 / n
	local function jest(i, j)
		local x, y = abs(i + 0.5 - n / 2) * b, abs(j + 0.5 - n / 2) * b
		return f(max(x, y, 0.72 * (x + y)))
	end
	for j = 0, n - 1 do
		local i = 0
		while i < n do
			local k, i0 = jest(i, j), i
			repeat i += 1 until i >= n or jest(i, j) ~= k
			local x0, x1, z0, z1 = i0 * b - 1, i * b - 1, j * b - 1, (j + 1) * b - 1
			if k then
				table.insert(w, { V3(x0, 0, z0), V3(x0, 0, z1), V3(x1, 0, z1), V3(x1, 0, z0), k })
				if h then
					for _, x in { x0, x1 } do table.insert(w, { V3(x, 0, z0), V3(x, 0, z1), V3(x, -h, z1), V3(x, -h, z0), k, ciemniej = 0.25 }) end
				end
			end
			if h and k then
				for q = i0, i - 1 do
					for _, d in { 0, 1 } do
						if not jest(q, j + d * 2 - 1) then
							local x, zz = q * b - 1, (j + d) * b - 1
							table.insert(w, { V3(x, 0, zz), V3(x + b, 0, zz), V3(x + b, -h, zz), V3(x, -h, zz), k, ciemniej = 0.15 })
						end
					end
				end
			end
		end
	end
	return w
end
-- PĘKNIĘCIA: ścieżki z kostek na przedniej stronie kuli (kostka = 1/20 średnicy, x w prawo, y w górę od równika, przód −Z). Ciemny brzeg, w środku światło.
-- Omijają zamek (|x| < 5) i pas (|y| < 2). Zapis: { x, y, kroki }, krok: g d l p.
local PEK = {
	{ { 6, 2, "gglgp" } }, -- pierwsze szarpnięcie: jedna krótka rysa
	{ { -6, 2, "ggpgglg" }, { 7, 5, "pg" } }, -- drugie: rysa z drugiej strony i odnoga pierwszej
	{ { 3, 6, "glgpg" }, { -8, 4, "lg" }, { -3, 7, "gg" } }, -- trzecie: siatka pęknięć na całym wieku
}
local PEK_DOL = { nil, { { 6, -2, "ddpd" } }, { { -6, -2, "ddlddp" }, { 5, -4, "dld" } } }
local KROK = { g = { 0, 1 }, d = { 0, -1 }, l = { -1, 0 }, p = { 1, 0 } }
local RYSA, SWIATLO = S.E(RGB(62, 38, 92)), S.E(E.NIC)
local PRZYGASLE = RGB(168, 138, 214) -- przez tę barwę mnoży się światło rys w ciszy
local function pekniecie(lista)
	local w = {}
	local function zz(x, y) return -sqrt(max(4, 100 - x * x - y * y)) / 10 end -- promień kuli = 1
	for _, r in lista do
		local x, y = r[1], r[2]
		local n = #r[3]
		for i = 1, n do -- każdy krok to jeden klocek od kostki do kostki, więc rysa jest ciągła; ostatni cieńszy
			local k = KROK[string.sub(r[3], i, i)]
			local x2, y2 = x + k[1], y + k[2]
			local z0, z1 = min(zz(x, y), zz(x2, y2)), max(zz(x, y), zz(x2, y2))
			local g = if i == n then 0.032 else 0.048
			local lo, hi = V3(min(x, x2) / 10, min(y, y2) / 10, z0), V3(max(x, x2) / 10, max(y, y2) / 10, z1)
			pudelko(w, lo - V3(g + 0.022, g + 0.022, 0.035), hi + V3(g + 0.022, g + 0.022, 0.10), 1, RYSA)
			pudelko(w, lo - V3(g, g, 0.060), hi + V3(g, g, 0.05), 1, SWIATLO)
			x, y = x2, y2
		end
	end
	return siatka(w)
end
local WZORY = {
	krag = function() return siatka(pola(18, function(d) return if d > 0.80 and d <= 1 then 1 else nil end, 0.10)) end, -- pierścień z kostek na ziemi
	plama = function() return siatka(pola(12, function(d) return if d <= 1 then 1 else nil end), GLADKI) end, -- cień
	luna = function() return siatka(pola(16, function(d) return if d < 0.40 then 0.62 elseif d < 0.70 then 0.36 elseif d <= 1 then 0.16 else nil end)) end, -- poświata w trzech stopniach
	promien = function() -- wzdłuż −Z: rząd klocków, każdy następny mniejszy
		local w = {}
		for _, q in { { 0, 0.30, 1 }, { 0.36, 0.60, 0.80 }, { 0.66, 0.82, 0.56 }, { 0.90, 1, 0.34 } } do
			pudelko(w, V3(-q[3], -q[3], -q[2]), V3(q[3], q[3], -q[1]))
		end
		return siatka(w)
	end,
	kreska = function() -- wzdłuż X, najgrubsza w środku
		local w = {}
		for _, q in { { -0.5, 0.5, 1 }, { -0.8, -0.5, 0.6 }, { 0.5, 0.8, 0.6 }, { -1, -0.8, 0.3 }, { 0.8, 1, 0.3 } } do
			pudelko(w, V3(q[1], -q[3], -q[3]), V3(q[2], q[3], q[3]))
		end
		return siatka(w)
	end,
	pek1 = function() return pekniecie(PEK[1]) end, pek2 = function() return pekniecie(PEK[2]) end, pek3 = function() return pekniecie(PEK[3]) end,
	pekD2 = function() return pekniecie(PEK_DOL[2]) end, pekD3 = function() return pekniecie(PEK_DOL[3]) end,
	pilka = S.pilka, -- ta sama, którą gracz strzelał
}
local WZORY_AKTU = {} -- wzory jednego aktu (witraż motyla …): powstają w tle dopiero wtedy, gdy ten zwierzak naprawdę wypadł
local wzory = {}
local function wzor(n)
	if not wzory[n] then wzory[n] = (WZORY[n] or WZORY_AKTU[n])() end
	return wzory[n]
end
function E.przygotuj() for n in WZORY do wzor(n) end end
function E.ileWzorow() local n = 0 for _ in wzory do n += 1 end return n end -- wzory aktu zostają w pamięci na następny raz; test odejmuje je od nieposprzątanych części

---------------------------------------------------------------- części
local function krycie(m, x) if m.Transparency ~= x then m.Transparency = x end end
local function barwa(m, c) if m.Color ~= c then m.Color = c end end
local function rozmiar(c, v)
	if c.roz ~= v then
		c.roz = v
		c.m.Size = c.b * v
	end
end
local function kopia(s, n, kolor) -- część z jednego z WZORÓW
	local m = wzor(n):Clone()
	m.Name, m.Color, m.Transparency, m.Parent = n, kolor, 1, s.dom
	return { m = m, b = m.Size }
end
local function czesc(dom, kolor, mat)
	local p = Instance.new("Part")
	p.Shape, p.Color, p.Material, p.Size = KOSTKA, kolor, mat or GLADKI, V3(0.3, 0.3, 0.3)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency, p.Parent = true, false, false, false, false, 1, dom
	return p
end
local function kostka(m, p, bok, obrot) -- kostka o boku bok; mniejsza niż widać: schowana
	local jest = bok > 0.03
	krycie(m, if jest then 0 else 1)
	if not jest then return end
	m.Size = V3(bok, bok, bok)
	m.CFrame = CF(p) * (obrot or CFrame.identity)
end
local function tarcza(x, p, patrz, r, kr) -- poświata przodem do kamery
	krycie(x.m, 1 - min(1, kr))
	if kr < 0.01 then return end
	x.m.Size = x.b * r
	x.m.CFrame = CFrame.lookAlong(p, patrz) * KAT(pi / 2, 0, 0)
end
local function lezy(x, p, y, r) -- krąg albo cień na ziemi
	x.m.Size = V3(x.b.X * r, x.b.Y, x.b.Z * r)
	x.m.CFrame = CF(p.X, y, p.Z)
end
E.krycie, E.barwa, E.rozmiar, E.kopia, E.tarcza = krycie, barwa, rozmiar, kopia, tarcza

-- główne barwy zwierzaka (do 5), od najczęstszej: z wierzchołków jego siatek
function E.barwyZwierzaka(dane)
	local ile, lista = {}, {}
	for _, d in dane.siatki do
		local v = d.v
		for i = 1, #v, 12 * 5 do
			local r, g, b = string.byte(v, i + 9, i + 11)
			if not b then break end
			local function x(q) return (if q == 125 then 58 else q - 35) / 89 end
			r, g, b = x(r), x(g), x(b)
			if max(r, g, b) < 0.35 then continue end -- oczy i cienie nie są na konfetti
			local k = floor(r * 5) * 36 + floor(g * 5) * 6 + floor(b * 5)
			if not ile[k] then
				ile[k] = { n = 0, c = Color3.new(r, g, b) }
				table.insert(lista, ile[k])
			end
			ile[k].n += 1
		end
	end
	table.sort(lista, function(a, b) return a.n > b.n end)
	local w = {}
	for i = 1, min(5, #lista) do w[i] = lista[i].c end
	return w
end

-- barwy klasy k, która w tej krainie nazywa się rz; liczone raz na scenę: Neon dostaje już przeliczone
function E.barwy(k, rz)
	local kl, kl2 = E.ORB[rz], E.ORB2[rz]
	local sw = if rz == "legendary" then RGB(255, 222, 84) else kl -- słup i promienie: pomarańcz na tle błękitnego nieba robi się różowy
	if rz == "secret" then -- czarny orb ze złotem; srodek: światło spod pękającej skorupy, bl: błysk
		local cz, z_ = RGB(22, 16, 32), S.E(kl)
		return { kl = kl, jasny = kl:Lerp(BIEL, 0.45), neon = z_, neonJ = cz, sw = z_, swJ = RGB(40, 28, 54), srodek = S.E(RGB(255, 190, 50)), bl = S.E(RGB(255, 232, 160)), kula = cz, lapka = z_, blik = S.E(RGB(255, 232, 160)) }
	end
	local szary = rz == "common" -- zwykły jest matowy, każda inna rzadkość świeci
	return { srodek = S.E(if k == 8 then RGB(255, 190, 50) else kl:Lerp(BIEL, if k == 7 then 0.75 else 0.45)), -- klasa 8: to samo światło co przed SECRET, żeby do awansu nie było wiadomo, co wyjdzie
		 bl = S.E(sw:Lerp(BIEL, 0.40)), kl = kl, jasny = kl2 or kl:Lerp(BIEL, 0.45), neon = S.E(kl), neonJ = S.E(kl2 or kl:Lerp(BIEL, 0.45)), sw = S.E(sw), swJ = S.E(kl2 or sw:Lerp(BIEL, 0.40)),
		kula = if szary then kl else S.E(kl), lapka = if szary then kl:Lerp(BIEL, 0.27) else S.E(kl2 or kl:Lerp(BIEL, 0.45)), blik = if szary then kl:Lerp(BIEL, 0.53) else S.E(kl:Lerp(BIEL, 0.88)) }
end

---------------------------------------------------------------- popisy (ruch: Otwieranie, POPIS)
-- n: ile kostek, kol: barwy po kolei, neon: które świecą (co ile; 0: żadna), barwa: numer barwy zamiast „po kolei”, f(i, q, n) → miejsce, bok, obrót, spłaszczenie (V3) albo nil. q: u sekunda popisu, k wielkość, s scena, c chwila,
-- p miejsce zwierzaka na ziemi, wys jego wysokość, r promień, a jak bardzo wolno się rozpędzić (0–1), trop(u) miejsce o innej porze, kosc(nazwa) → CFrame. Miary mnoży się przez k.
local function wokol(q, f) return q.s.F * cos(f) + q.s.R * sin(f) end
local function pryska(q, i, n, t0, zyc, sr, v, h, b, zakres) -- kostki lecą na boki i opadają; sr: skąd, zakres: { od kąta, do kąta }
	local e = (q.u - t0) / zyc - 0.12 * los(i, 31)
	if e <= 0 or e >= 1 then return nil end
	local z = zakres or { 0, TAU }
	local f = z[1] + (z[2] - z[1]) * (i - 0.5) / n + 0.3 * (los(i, 32) - 0.5)
	local d = wokol(q, f) * (v * (0.7 + 0.6 * los(i, 33)) * wyjscie(e, 2) * q.k)
	return sr + d + Y * (q.k * (h * (0.6 + 0.8 * los(i, 34)) * 4 * e * (1 - e))), q.k * b * (0.7 + 0.6 * los(i, 35)) * min(1, e / 0.1) * (1 - e) ^ 0.5, KAT(5 * e + i, 2 * i, 4 * e)
end
local function spada(q, i, t0, zyc, sr, szer, b) -- śnieg z czapy: zsuwa się na boki i opada do ziemi
	local e = (q.u - t0 - 0.16 * los(i, 41)) / zyc
	if e <= 0 or e >= 1 then return nil end
	local f = TAU * (i * 0.618 % 1)
	local d = wokol(q, f) * (q.k * szer * (0.45 + 0.55 * wyjscie(e, 2)) * (0.7 + 0.5 * los(i, 42)))
	local y0 = sr.Y - q.s.y
	return V3(sr.X, q.s.y, sr.Z) + d + Y * max(0.05, y0 * (1 - e * e) + 0.25 * q.k * sin(pi * min(1, e * 2.4))), q.k * b * (0.7 + 0.6 * los(i, 43)) * min(1, e / 0.08) * (1 - gladko(0.75, 1, e)), KAT(3 * e + i, i, 2 * e)
end
local function kwadrat(x) -- 0–1 po obwodzie kwadratu od −1 do 1
	local a = x % 1 * 4
	local b = a % 1 * 2 - 1
	if a < 1 then return b, 1 elseif a < 2 then return 1, -b elseif a < 3 then return -b, -1 end
	return -1, b
end
local function falaZPyska(q, i, n, t0, zyc, sr, r0, r1, dal, b) -- kwadratowa ramka z kostek leci z pyska do widza i rośnie
	local e = (q.u - t0) / zyc
	if e <= 0 or e >= 1 then return nil end
	local x, y = kwadrat((i - 0.5) / n)
	local r = q.k * mix(r0, r1, wyjscie(e, 1.7)) * (0.5 + 0.5 * q.a)
	return sr + q.s.F * (q.k * dal * e * q.a) + q.s.R * (x * r) + Y * (y * r), q.k * b * min(1, e / 0.10) * (1 - gladko(0.45, 1, e)), q.s.przod
end
local function smuga(q, i, zyc, skad, gestosc, b, dy) -- i-ta kostka śladu: rodzi się w skad + i / gestosc i maleje na miejscu
	local t0 = skad + i / gestosc
	local e = (q.u - t0) / zyc
	if e <= 0 or e >= 1 then return nil end
	return q.trop(t0) + Y * (dy * q.k), q.k * b * min(1, e / 0.12) * (1 - e) ^ 0.7, KAT(0, 1.5 * e + i, 0)
end
local MEANDER = { { 0, 0 }, { 0, 1 }, { 0, 2 }, { 1, 2 }, { 2, 2 }, { 2, 1 }, { 2, 0 }, { 3, 0 } } -- jeden ząb greckiego wzoru: wzdłuż, w głąb
local function garb(u, a, b) return sin(pi * clamp((u - a) / (b - a), 0, 1)) end
local function luk(u, a, b) local x = clamp((u - a) / (b - a), 0, 1) return 4 * x * (1 - x) end
local BIEL2, LOD, LOD2 = RGB(244, 250, 255), RGB(150, 214, 248), RGB(92, 170, 236)
local ROZ, CYJAN, ZLOTO, ZLOTO2 = RGB(255, 52, 190), RGB(40, 224, 255), RGB(255, 190, 40), RGB(255, 226, 120)
local POPISY = {
	mors = { n = 14, kol = { BIEL2, LOD }, f = function(i, q) -- śnieg spod brzucha
		if i <= 6 then return pryska(q, i, 6, 0.15, 0.42, q.trop(0.16), 1.9, 0.35, 0.20, { -2.0, 2.0 }) end
		local p, b, o = smuga(q, i - 6, 0.34, 0.16, 14, 0.24, 0.10)
		if not p then return nil end
		return p + q.s.F * (0.9 * q.r) + Y * (0.25 * q.k * los(i, 2)), b, o
	end },
	sowa = { n = 12, kol = { BIEL2, LOD, BIEL2 }, f = function(i, q) return spada(q, i, 0.92, 0.42, q.trop(0.95) + Y * (0.86 * q.wys), 1.25, 0.17) end },
	mamut = { n = 18, kol = { BIEL2, BIEL2, LOD }, f = function(i, q)
		if i <= 12 then return spada(q, i, 0.62, 0.52, q.p + Y * (0.95 * q.wys), 1.55, 0.24) end
		return pryska(q, i - 12, 6, 1.02, 0.34, q.p, 2.1, 0.3, 0.22, { -1.4, 1.4 })
	end },
	yeti = { n = 32, kol = { BIEL2, LOD, BIEL2, LOD2 }, f = function(i, q) -- kwadratowa fala śniegu od miejsca lądowania
		if i > 24 then return pryska(q, i - 24, 8, 1.17, 0.50, q.p, 1.8, 1.0, 0.24) end
		local e = (q.u - 1.18) / 0.42
		if e <= 0 or e >= 1 then return nil end
		local x, z = kwadrat((i - 0.5) / 24)
		local r = q.k * mix(0.9, 2.7, wyjscie(e, 2))
		local b = q.k * 0.42 * min(1, e / 0.1) * (1 - e) ^ 0.6
		return q.p + q.s.R * (x * r) + q.s.F * (z * r) + Y * (0.4 * b + q.k * 0.45 * sin(pi * e)), b, q.s.przod
	end },
	narwal = { n = 44, kol = { RGB(255, 84, 210), RGB(44, 236, 130), RGB(40, 214, 220) }, neon = 1, f = function(i, q) -- za skokiem zostaje falująca zorza, a przy lądowaniu pryska woda
		if i > 36 then return pryska(q, i - 36, 8, 1.01, 0.44, q.p, 1.9, 0.9, 0.22) end
		local kol = (i - 1) // 3 -- dwanaście słupków po trzy kostki
		local t0 = 0.30 + 0.72 * kol / 12
		local e = (q.u - t0 - 0.03) / 0.80
		if e <= 0 or e >= 1 then return nil end
		local rz = (i - 1) % 3
		local b = 0.40 * q.k * min(1, e / 0.08) * (1 - gladko(0.35, 1, e))
		return q.trop(t0) - q.s.F * (0.55 * q.r) + Y * ((0.35 + 0.42 * rz * (0.8 + 0.7 * e)) * q.k + 0.16 * q.k * sin(4 * q.u + 0.8 * kol)), b, q.s.przod
	end },
	mysz = { n = 14, kol = { CYJAN, ROZ }, neon = 1, f = function(i, q) return smuga(q, i, 0.24, 0.02, 20, 0.17, 0.30) end },
	szop = { n = 10, kol = { CYJAN, RGB(255, 226, 90), ROZ }, neon = 1, f = function(i, q)
		if i <= 5 then -- krzyżyk z pięciu kostek na goglach
			local w = gladko(0.80, 0.87, q.u) * (1 - gladko(0.92, 1.06, q.u))
			local b = 0.24 * q.k * w
			local x, y = ({ 0, 1, -1, 0, 0 })[i], ({ 0, 0, 0, 1, -1 })[i]
			return q.kosc("Oczy").Position + q.s.F * (0.42 * q.k) + (q.s.R * (0.42 * q.k + x * b) + Y * (0.16 * q.k + y * b)), if i == 1 then 1.05 * b else 0.8 * b, q.s.przod
		end
		return pryska(q, i - 5, 5, if i % 2 == 0 then 0.17 else 0.51, 0.30, q.p, 1.5, 0.5, 0.15)
	end },
	kameleon = { n = 24, kol = { CYJAN, ROZ, RGB(110, 90, 255) }, neon = 1, f = function(i, q) -- w miejscu, z którego uciekł, zostają na chwilę paski obrazu
		local nr = (i - 1) // 6
		local t0 = ({ 0.06, 0.21, 0.36, 0.51 })[nr + 1]
		local e = (q.u - t0 - 0.02) / 0.22
		if e <= 0 or e >= 1 then return nil end
		local j = (i - 1) % 6
		local kier = if nr % 2 == 0 then -1 else 1
		local dl = 0.7 + 1.1 * los(i, 3)
		return q.trop(t0) + q.s.R * (kier * q.k * (0.95 + 0.35 * los(i, 4) + 0.4 * e)) + q.s.F * (0.5 * q.r) + Y * (q.wys * (0.08 + 0.15 * j)), q.k * 0.9 * (1 - e) ^ 0.8, q.s.przod, V3(dl, 0.17, 0.17)
	end },
	pantera = { n = 22, kol = { ROZ, ROZ, CYJAN }, neon = 1, f = function(i, q) -- neonowe pasy za susem
		if i > 14 then return pryska(q, i - 14, 8, 0.93, 0.34, q.p, 2.0, 0.25, 0.18) end
		local p, b, o = smuga(q, (i + 1) // 2, 0.36, 0.40, 14, 0.24, if i % 2 == 0 then 0.55 else 1.15)
		return p and p - q.s.F * (0.35 * q.r), b, o
	end },
	trex = { n = 54, kol = { RGB(255, 128, 32), CYJAN }, neon = 1, barwa = function(i) return if i <= 42 then (i - 1) // 14 % 2 + 1 else i % 2 + 1 end, f = function(i, q) -- trzy fale ryku; przedtem odpryski spod łap
		if i > 42 then
			local d = i > 48
			return pryska(q, (i - 43) % 6 + 1, 6, if d then 0.52 else 0.24, 0.32, q.p + q.s.R * ((if d then -0.5 else 0.5) * q.r), 1.6, 0.6, 0.20)
		end
		local nr = (i - 1) // 14 -- ramki ruszają zza szczęki i mijają pysk bokami, więc twarz jest odsłonięta
		return falaZPyska(q, (i - 1) % 14 + 1, 14, 0.82 + 0.16 * nr, 0.50, q.kosc("UchoSzczeka").Position + q.s.F * (0.5 * q.k) - Y * (0.05 * q.k), 1.05, 2.7, 1.3, 0.25)
	end },
	golab = { n = 18, kol = { BIEL2, RGB(204, 228, 255) }, f = function(i, q) -- obłoczek przy każdym machnięciu
		local nr = (i - 1) // 6
		local t0 = 0.17 + 0.18 * nr
		return pryska(q, (i - 1) % 6 + 1, 6, t0, 0.36, q.trop(t0) + Y * (0.15 * q.k), 1.7, 0.12, 0.27)
	end },
	baran = { n = 20, kol = { BIEL2, RGB(255, 240, 222), RGB(255, 204, 72) }, f = function(i, q)
		if i <= 8 then return pryska(q, i, 8, 0.57, 0.36, q.trop(0.58) + q.s.F * (0.7 * q.r), 1.9, 0.5, 0.20, { -1.5, 1.5 }) end -- darń spod kopyt przy hamowaniu
		return pryska(q, i - 8, 12, 0.76, 0.52, q.p + Y * (0.45 * q.wys), 1.9, 0.55, 0.24) -- kłaczki runa
	end },
	lewek = { n = 32, kol = { ZLOTO, ZLOTO2 }, neon = 1, f = function(i, q) -- dwie kwadratowe złote fale
		local nr = (i - 1) // 16
		return falaZPyska(q, (i - 1) % 16 + 1, 16, 0.40 + 0.17 * nr, 0.50, q.kosc("Oczy").Position + q.s.F * (0.3 * q.k) - Y * (0.35 * q.k), 0.95, 2.5, 0.9, 0.25)
	end },
	hydra = { n = 27, kol = { RGB(120, 255, 206), ZLOTO }, neon = 3, f = function(i, q)
		if i > 15 then return pryska(q, i - 15, 12, 1.39, 0.44, q.p, 2.2, 0.55, 0.24) end
		local nr = (i - 1) // 5 -- bąbelki nad głową, która się właśnie obudziła
		local g = q.kosc(({ "OczyL", "OczyP", "Oczy" })[nr + 1]).Position
		return pryska(q, (i - 1) % 5 + 1, 5, 0.18 + 0.16 * nr, 0.36, g + Y * (0.55 * q.k), 0.8, 0.5, 0.15)
	end },
	kirin = { n = 47, kol = { ZLOTO, ZLOTO2 }, neon = 2, kolP = { RGB(64, 168, 255), RGB(140, 214, 255) }, f = function(i, q)
		if i <= 7 then -- schodki łukiem pod kopytami: wyskakują tuż przed nim i znikają za nim
			local t0 = 0.50 + 0.64 * (i - 0.5) / 7
			local w = sprezyscie(clamp((q.u - t0 + 0.20) / 0.18, 0, 1)) * (1 - gladko(t0 + 0.24, t0 + 0.46, q.u))
			return q.trop(t0) - Y * (0.20 * q.k), 0.62 * q.k * w, q.s.przod, V3(1.15, 0.52, 1.7)
		end
		local j = i - 8
		local z, m = j // 8, MEANDER[j % 8 + 1]
		local x = z * 4 + m[1] - 9.5 -- −9,5 … 9,5 wzdłuż łuku
		local e = (q.u - 1.16 - 0.014 * abs(x)) / 0.14
		local w = sprezyscie(clamp(e, 0, 1)) * (1 - gladko(1.56, 1.72, q.u))
		return q.p + wokol(q, 0.125 * x) * (q.r * 1.72 + 0.37 * q.k * m[2]) + Y * (0.12 * q.k * w), 0.36 * q.k * w, CFrame.lookAlong(Vector3.zero, wokol(q, 0.125 * x)), V3(1, 0.5, 1)
	end },
}
---------------------------------------------------------------- akty trzech sekretnych (Otwieranie, POPIS.aksolotl …)
-- jaka(i) → barwa, czy świeci; siatki: kopie WZORÓW { nazwa, barwa }, a g(q, x) ustawia je przez kladz() i stawiaj()
local FIOL, MAGENTA, MAGENTA2, TON, TON2 = RGB(150, 60, 255), RGB(255, 40, 190), RGB(255, 130, 224), RGB(20, 10, 38), RGB(58, 30, 92)
local SLON, SLON2, BLASK = RGB(255, 176, 24), RGB(255, 112, 20), RGB(255, 236, 170)
local function promienS(q) return 2.05 * q.r end -- promień otchłani aksolotla
local function kladz(x, p, r, w, obr) -- płasko na ziemi
	krycie(x.m, if w > 0.03 then 0 else 1)
	if w <= 0.03 then return end
	x.m.Size = V3(x.b.X * r * w, x.b.Y, x.b.Z * r * w)
	x.m.CFrame = CF(p) * KAT(0, obr or 0, 0)
end
local function stawiaj(x, p, patrz, rx, ry, obr) -- przodem do kamery
	krycie(x.m, if rx > 0.04 and ry > 0.04 then 0 else 1)
	if rx <= 0.04 or ry <= 0.04 then return end
	x.m.Size = V3(x.b.X * rx, x.b.Y * max(rx, ry), x.b.Z * ry)
	x.m.CFrame = CFrame.lookAlong(p, patrz) * KAT(0, 0, obr or 0) * KAT(pi / 2, 0, 0)
end
local function ramka(q, i, n, t0, zyc, sr, r0, r1, b, obr) -- kwadratowy pierścień kostek rośnie przodem do kamery
	local e = (q.u - t0) / zyc
	if e <= 0 or e >= 1 then return nil end
	local x, y = kwadrat((i - 0.5) / n)
	local r = q.k * mix(r0, r1, wyjscie(e, 2.4))
	local a = (obr or 0) * e
	x, y = x * cos(a) - y * sin(a), x * sin(a) + y * cos(a)
	return sr + q.c.bok * (x * r) + q.c.gora * (y * r), q.k * b * min(1, e / 0.06) * (1 - e) ^ 0.7, q.c.os * KAT(0, 0, a)
end
local function naZiemi(q, i, n, t0, zyc, r0, r1, b, h) -- to samo na ziemi: grzbiet kostek ucieka od zwierzaka
	local e = (q.u - t0) / zyc
	if e <= 0 or e >= 1 then return nil end
	local x, z = kwadrat((i - 0.5) / n)
	local r = q.r * mix(r0, r1, wyjscie(e, 2.2))
	local bok = q.k * b * min(1, e / 0.08) * (1 - e) ^ 0.6
	return q.p + q.s.R * (x * r) + q.s.F * (z * r) + Y * (0.4 * bok + q.k * h * sin(pi * e)), bok, q.s.przod
end
local KRZYZYK = { { 0, 0 }, { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local KULA3 = { V3(1, 0.70, 0.70), V3(0.70, 1, 0.70), V3(0.70, 0.70, 1) } -- kula ze schodków: trzy skrzyżowane klocki

-- VOID AXOLOTL: 1–32 brzeg otchłani, 33–50 bryzgi i wciąganie, 51–102 fontanna, 103–122 cztery gwiazdki, 123–158 dwie fale ze skrzeli
POPISY.aksolotl = { n = 158, siatki = { { "plama", TON }, { "plama", TON2 }, { "krag", MAGENTA, true } },
	jaka = function(i)
		if i <= 32 then return ({ MAGENTA, FIOL, TON2, MAGENTA2 })[i % 4 + 1], i % 4 ~= 2 end
		if i <= 50 then return if i % 3 == 0 then MAGENTA elseif i % 3 == 1 then TON2 else FIOL, i % 3 == 0 end
		if i <= 102 then return ({ MAGENTA, MAGENTA2, TON2, CYJAN, MAGENTA, FIOL })[i % 6 + 1], i % 6 ~= 2 end
		if i <= 122 then return if (i - 103) // 5 % 2 == 0 then BLASK else CYJAN, true end
		return if i % 3 == 0 then CYJAN else MAGENTA, true
	end,
	g = function(q, x) -- czarna tafla, jaśniejszy stopień i świecący brzeg; przed wyskokiem zaciska się, po nim znika z trzaskiem
		local u = q.u
		local w = sprezyscie(clamp((u - 0.02) / 0.50, 0, 1)) * (1 - 0.30 * gladko(2.28, 2.58, u) * (1 - gladko(2.60, 2.70, u))) * (1 - gladko(3.24, 3.46, u))
		local R = promienS(q) * (1 + 0.07 * exp(-5 * max(0, u - 1.06)) * (if u > 1.06 then 1 else 0) + 0.10 * exp(-5 * max(0, u - 2.62)) * (if u > 2.62 then 1 else 0))
		local p = q.p + Y * 0.20
		kladz(x[2], p, 0.97 * R, w)
		kladz(x[1], p + Y * 0.03, (0.80 + 0.04 * sin(3 * u)) * R, w)
		kladz(x[3], p + Y * 0.05, R * 1.10, w)
	end,
	f = function(i, q)
		local u, R = q.u, promienS(q)
		if i <= 32 then -- kostki krążą po brzegu coraz szybciej i podskakują, gdy coś przebija taflę
			local w = sprezyscie(clamp((u - 0.10 - 0.010 * i) / 0.30, 0, 1)) * (1 - gladko(3.22, 3.44, u))
			local f = TAU * i / 32 + 0.7 * u + 0.35 * u * u
			local fala = 0
			for _, t0 in { 1.06, 2.62 } do if u > t0 then fala += exp(-4 * (u - t0)) * abs(sin(9 * (u - t0))) end end
			local r = R * (1.16 - 0.24 * gladko(2.28, 2.58, u) * (1 - gladko(2.60, 2.72, u)) + 0.05 * sin(i * 2.4))
			return q.p + wokol(q, f) * r + Y * (q.k * (0.10 + 0.07 * sin(5 * u + 1.9 * i) + (0.4 + 0.5 * los(i, 51)) * fala)), q.k * (0.20 + 0.12 * los(i, 52)) * w, KAT(0.4 * u + i, f, 0.6 * u)
		elseif i <= 50 then
			local j = i - 32
			if u < 2.0 then return pryska(q, j, 18, 1.07, 0.62, q.p, 1.9, 1.25, 0.30) end -- plusk po nurkowaniu
			local x = clamp((u - 2.26 - 0.10 * los(j, 53)) / 0.26, 0, 1) -- cisza przed wyskokiem: wszystko wpada w otchłań
			if x > 0 and x < 1 then
				local f = TAU * j / 18 + 1.6 * x
				return q.p + wokol(q, f) * (R * mix(1.75, 0.10, x * x)) + Y * (q.k * mix(1.1 + 1.4 * los(j, 54), 0.05, x * x)), q.k * 0.24 * sin(pi * x) ^ 0.7, KAT(6 * x + i, i, 0)
			end
			return pryska(q, j, 18, 3.49, 0.55, q.p, 2.3, 0.70, 0.30, { -2.4, 2.4 }) -- lądowanie rozbija resztki
		elseif i <= 102 then -- fontanna: słup w środku, który rozchodzi się na boki i opada
			local j = i - 50
			local t0 = 2.60 + 0.46 * (j / 52) ^ 1.3
			local e = u - t0
			local zyc = 0.85 + 0.35 * los(j, 55)
			if e <= 0 or e >= zyc then return nil end
			local f = TAU * (j * 0.618 % 1)
			local v0 = 6.6 + 2.4 * los(j, 56) - 1.6 * j / 52
			local w = wokol(q, f)
			local przod = w:Dot(q.c.patrz)
			if przod < 0 then -- z przodu tylko co trzecia i nisko: pyszczek ma być widać
				if j % 3 == 0 then v0 *= 0.55 else w -= q.c.patrz * (2 * przod) end
			end
			local h = v0 * e - 5.4 * e * e
			if h < -0.1 then return nil end
			return q.p + w * (q.r * (0.30 + 0.45 * los(j, 57)) + q.k * (0.5 + 1.7 * los(j, 58)) * e ^ 1.4 * 1.5) + Y * (q.k * h), q.k * (0.26 + 0.20 * los(j, 59)) * min(1, e / 0.06) * (1 - gladko(zyc - 0.35, zyc, e)), KAT(4 * e + i, 2 * e + i, 0)
		elseif i <= 122 then -- gwiazdki-krzyżyki wylatują z fontanny i zawisają dookoła
			local nr, x = (i - 103) // 5, KRZYZYK[(i - 103) % 5 + 1]
			local a = u - 2.72 - 0.07 * nr
			local w = sprezyscie(clamp(a / 0.28, 0, 1)) * (1 - gladko(3.86 + 0.08 * nr, 4.26 + 0.08 * nr, u))
			local b = q.k * 0.21 * w
			local str = if nr % 2 == 0 then -1 else 1
			local sr = q.p + q.c.bok * (str * q.r * (1.45 + 0.35 * (nr // 2)) * wyjscie(clamp(a / 0.5, 0, 1), 3)) + Y * (q.wys * (0.95 - 0.50 * (nr // 2)) * wyjscie(clamp(a / 0.5, 0, 1), 3) + 0.10 * q.k * sin(3 * u + 2 * nr))
			local d = 0.25 * sin(1.7 * u + nr)
			return sr + (q.c.bok * cos(d) + q.c.gora * sin(d)) * (x[1] * b) + (q.c.gora * cos(d) - q.c.bok * sin(d)) * (x[2] * b), if x[1] == 0 and x[2] == 0 then 1.04 * b else 0.92 * b, q.c.os * KAT(0, 0, d)
		end
		local j = i - 123
		local nr = j // 18
		return ramka(q, j % 18 + 1, 18, if nr == 0 then 3.06 else 3.72, 0.60, q.kosc("Glowa").Position + Y * (0.45 * q.k) - q.s.F * (0.35 * q.r), 0.9, 2.9, 0.30, 0.5)
	end }

-- COSMIC CAPYBARA: 1–21 siedem planet, 22–33 pierścień i księżyc, 34–75 ogony, 76–91 skały z ziemi, 92–107 słońce i promienie, 108–147 supernowa
local PLANETY = { -- promień orbity (promienie zwierzaka), wielkość, faza, tempo, nachylenie, barwa, jaśniejszy pas, ogon
	{ 1.04, 0.44, 0.6, 1.50, 0.50, RGB(186, 170, 206), RGB(140, 122, 170) },
	{ 1.24, 0.54, 2.4, 1.26, 0.44, RGB(255, 150, 56), RGB(255, 204, 110) },
	{ 1.46, 0.62, 4.3, 1.10, 0.42, RGB(44, 120, 246), RGB(70, 206, 110) },
	{ 1.66, 0.50, 5.6, 0.97, 0.36, RGB(236, 70, 52), RGB(255, 128, 84) },
	{ 1.92, 0.98, 1.5, 0.84, 0.34, RGB(236, 178, 122), RGB(196, 108, 74) },
	{ 2.18, 0.80, 3.4, 0.74, 0.28, RGB(250, 206, 96), RGB(255, 232, 160) },
	{ 2.42, 0.62, 0.0, 0.66, 0.30, RGB(60, 220, 226), RGB(150, 246, 255) },
}
local function planeta(q, nr, cofnij) -- gdzie jest planeta (cofnij: o ile radianów wcześniej) i jak duża (0–1)
	local d, u = PLANETY[nr], q.u
	local w = sprezyscie(clamp((u - 0.08 - 0.13 * nr) / 0.34, 0, 1)) * (1 - gladko(4.16 + 0.05 * nr, 4.44 + 0.04 * nr, u))
	local rozped = clamp((u - 0.6) / 2.5, 0, 1)
	local po = max(0, u - 3.44)
	local f = d[3] + d[4] * (0.9 * min(u, 3.36) + 13.0 * rozped ^ 2.6 + (if po > 0 then 3.2 * (1 - exp(-2.2 * po)) else 0)) - (cofnij or 0)
	local wpada = clamp((u - 2.86 - 0.035 * (nr - 1)) / 0.36, 0, 1) ^ 2 * (1 - (if po > 0 then 1 else 0))
	local r = q.r * d[1] * (if po > 0 then 0.1 + 0.9 * sprezyscie(clamp(po / 0.46, 0, 1)) else 1) * (1 - 0.05 * sin(2 * u + nr))
	local x, z = sin(f), cos(f)
	local p = q.p + (q.s.R * (x * r) + q.s.F * (z * 0.82 * r)) + Y * (0.50 * q.wys - z * r * d[5] + 0.10 * r * x * (if nr % 2 == 0 then 1 else -1))
	if wpada > 0 then p = p:Lerp(q.slo, wpada) end
	return p, w * (1 - 0.75 * wpada) * (if u > 3.24 and po <= 0 then 0 else 1), f
end
POPISY.kapibara = { n = 147, siatki = { { "plama", SLON, true }, { "plama", RGB(255, 226, 120), true } },
	g = function(q, x) -- tarcza słońca za głową: rośnie razem z pomarańczą, kurczy się na chwilę ciszy i wybucha
		local u, c = q.u, q.c
		local w = sprezyscie(clamp((u - 0.9) / 0.5, 0, 1)) * (1 - gladko(4.10, 4.40, u))
		local ros = 0.62 + 0.34 * gladko(1.2, 2.8, u) + 0.50 * gladko(2.90, 3.26, u) - 0.95 * gladko(3.30, 3.41, u)
		if u > 3.42 then ros = 0.85 + 1.5 * exp(-6 * (u - 3.42)) end
		local R = q.k * w * ros * (1 + 0.03 * sin(7 * u))
		local sr = q.slo + c.patrz * (1.3 * q.r)
		stawiaj(x[1], sr + c.patrz * 0.1, c.patrz, 1.30 * R, 1.30 * R)
		stawiaj(x[2], sr, c.patrz, 1.02 * R, 1.02 * R)
	end,
	jaka = function(i)
		if i <= 21 then local d = PLANETY[(i - 1) // 3 + 1] return if i % 3 == 1 then d[7] else d[6], i % 3 == 1 end
		if i <= 33 then return if i == 33 then RGB(226, 224, 236) else (if i % 2 == 0 then RGB(214, 150, 92) else RGB(255, 226, 170)), false end
		if i <= 75 then local d = PLANETY[(i - 34) // 6 + 1] return d[6]:Lerp(d[7], 0.4), true end
		if i <= 91 then return if i % 2 == 0 then RGB(120, 96, 150) else RGB(92, 70, 124), false end
		if i <= 107 then return if i <= 94 then SLON elseif i <= 97 then BLASK else ZLOTO2, true end
		return ({ BLASK, SLON, ZLOTO2 })[i % 3 + 1], true
	end,
	f = function(i, q)
		local u, k = q.u, q.k
		if i == 1 then
			q.slo = q.kosc("OczySlonce").Position
			for nr = 1, #PLANETY do q.pl = q.pl or {} q.pl[nr] = q.pl[nr] or {} q.pl[nr][1], q.pl[nr][2], q.pl[nr][3] = planeta(q, nr) end
		end
		if i <= 21 then
			local x = q.pl[(i - 1) // 3 + 1]
			return x[1], k * PLANETY[(i - 1) // 3 + 1][2] * x[2], q.s.przod * KAT(0.25, 0.8 * u + i // 3, 0.2), KULA3[(i - 1) % 3 + 1]
		elseif i <= 33 then
			if i == 33 then -- księżyc obok niebieskiej
				local x = q.pl[3]
				return x[1] + (q.s.R * cos(5 * u) + q.s.F * sin(5 * u) + Y * (0.4 * sin(5 * u))) * (0.52 * k * x[2]), 0.14 * k * x[2], q.s.przod
			end
			local x, f = q.pl[6], TAU * (i - 22) / 11 + 1.5 * u
			local d = q.s.R * cos(f) + q.s.F * sin(f) + Y * (0.35 * cos(f) - 0.30 * sin(f))
			return x[1] + d * (0.58 * k * x[2]), 0.17 * k * x[2], CFrame.lookAlong(Vector3.zero, d), V3(1.3, 0.45, 1)
		elseif i <= 75 then -- ogon: tym dłuższy, im szybciej kręci się układ
			local nr, j = (i - 34) // 6 + 1, (i - 34) % 6 + 1
			local d = PLANETY[nr]
			local szyb = 0.03 + 0.17 * clamp((u - 1.2) / 1.7, 0, 1) ^ 1.4 * (if u > 3.44 then 0.25 else 1)
			local krok = szyb * (0.7 + 0.5 * d[4])
			local p, w = planeta(q, nr, j * krok)
			local p0 = planeta(q, nr, (j - 1) * krok)
			local dl = (p - p0).Magnitude -- klocki stykają się końcami, więc przy pełnej prędkości ogon jest wstęgą
			if dl < 0.02 or w < 0.05 then return nil end
			local gr = k * d[2] * w * (0.58 - 0.08 * j) * gladko(0.9, 1.6, u)
			return p0:Lerp(p, 0.5), gr, CFrame.lookAlong(Vector3.zero, p - p0), V3(1, 1, max(1, 1.04 * dl / max(0.03, gr)))
		elseif i <= 91 then -- ciążenie puszcza: skały odrywają się od ziemi, a po wybuchu spadają
			local j = i - 75
			local f = TAU * j / 16 + 0.25 * u + 0.5 * los(j, 61)
			local w = gladko(1.30 + 0.5 * los(j, 62), 1.75 + 0.5 * los(j, 62), u) * (1 - gladko(4.0, 4.3, u))
			local g = (0.5 + 1.5 * los(j, 63)) * gladko(1.3, 3.2, u) * (1 - 0.75 * clamp(-2 * wokol(q, f):Dot(q.c.patrz), 0, 1)) -- przed zwierzakiem wiszą nisko, żeby nie zasłaniać pyszczka
			if u > 3.44 then g *= max(0, 1 - ((u - 3.44) / (0.26 + 0.14 * los(j, 64))) ^ 2) end
			return q.p + wokol(q, f) * (q.r * (1.25 + 1.15 * los(j, 65))) + Y * (k * (g + 0.08)), k * (0.17 + 0.17 * los(j, 66)) * w, KAT(u * (if u > 3.7 then 0 else 1) + j, 0.7 * j, 0.5 * j)
		elseif i <= 107 then -- słońce nad głową: rośnie z każdą planetą, sekunda ciszy, wybuch
			local w = gladko(1.0, 1.6, u) * (1 - gladko(4.10, 4.40, u)) -- pomarańcza na głowie jest z modelu (Otwieranie: razyCo); tu tylko jej promienie i biały błysk wybuchu
			local ros = 1 + 0.35 * gladko(1.2, 2.8, u) + 1.15 * gladko(2.90, 3.26, u) - 0.45 * gladko(3.30, 3.41, u)
			if u > 3.42 then ros = 1 + 1.5 * exp(-9 * (u - 3.42)) end
			local b = k * 0.50 * w * ros
			local sr = q.slo + Y * (0.32 * b)
			if i <= 97 then
				if u < 3.42 then return nil end
				b = 3.1 * k * (1 - clamp((u - 3.42) / 0.30, 0, 1)) ^ 1.6 * min(1, (u - 3.40) / 0.05)
				return sr, b * (if i <= 94 then 1 else 0.80), q.s.przod * KAT(0.3, 0.7 * u, 0) * (if i <= 94 then CFrame.identity else KAT(0, pi / 4, 0)), KULA3[(i - 92) % 3 + 1]
			end
			local f = TAU * (i - 97.5) / 10 + 0.6 * u
			local d = q.c.bok * cos(f) + q.c.gora * sin(f)
			local dl = (0.30 + 0.14 * sin(3 * u + 2.1 * i)) * (if u > 3.42 then 1 + 3 * exp(-5 * (u - 3.42)) else ros)
			return sr + d * (1.15 * b + (0.30 + 0.5 * dl) * k * w), k * w, CFrame.lookAlong(Vector3.zero, d, q.c.patrz), V3(0.19, 0.19, dl)
		end
		local j = i - 108
		if j < 20 then return ramka(q, j + 1, 20, 3.44, 0.80, q.slo, 0.6, 4.4, 0.55, 0.6) end
		return naZiemi(q, j - 19, 20, 3.50, 0.60, 0.8, 3.6, 0.40, 0.35)
	end }

-- ECLIPSE DRAGON: 1–32 promienie słońca, potem korona, 33–74 trzy ramki ryku, 75–98 fala uderzenia, 99–110 gwiazdy, 111–115 „diamentowy pierścień”, 116–127 grudy
local KORONA = RGB(255, 206, 64)
local function slonceZ(q) -- środek tarczy: wisi za smokiem, a gdy ten spada, dogania go z opóźnieniem
	local u = q.u
	local h = 1.62 * gladko(0.30, 1.10, u) - 1.10 * gladko(3.02, 3.60, u)
	return q.p + Y * (0.55 * q.wys + q.k * h) + q.c.patrz * (1.9 * q.r), q.wys * (0.70 + 0.05 * gladko(2.0, 2.9, u) + 0.10 * garb(u, 2.0, 2.5))
end
POPISY.zacmienie = { n = 127, siatki = { { "plama", RGB(255, 196, 40), true }, { "krag", BLASK, true }, { "plama", RGB(104, 62, 176), true }, { "krag", KORONA, true } },
	jaka = function(i)
		if i <= 32 then return if i % 2 == 0 then BLASK else KORONA, true end
		if i <= 74 then return if i % 3 == 0 then BLASK else KORONA, true end
		if i <= 98 then return if i % 2 == 0 then BLASK else KORONA, true end
		if i <= 115 then return if i <= 110 and i % 3 == 0 then RGB(190, 170, 255) else BLASK, true end
		return if i % 2 == 0 then TON2 else RGB(120, 92, 70), false
	end,
	g = function(q, x)
		local u, c = q.u, q.c
		local sr, R = slonceZ(q)
		local w = sprezyscie(clamp((u - 0.36) / 0.50, 0, 1)) * (1 - gladko(4.52, 4.80, u))
		local zakr = gladko(1.32, 2.04, u) -- księżyc wjeżdża z prawej
		local ks = (1 - zakr) * 2.5
		local jest = sprezyscie(clamp((u - 1.16) / 0.30, 0, 1)) * (1 - gladko(4.52, 4.80, u))
		local pelne = gladko(1.98, 2.06, u)
		stawiaj(x[1], sr + c.patrz * 0.30, c.patrz, R * w, R * w)
		stawiaj(x[2], sr + c.patrz * 0.22, c.patrz, 0.80 * R * w * (1 - pelne), 0.80 * R * w * (1 - pelne))
		stawiaj(x[3], sr + c.bok * (ks * R) + c.gora * (0.35 * ks * R), c.patrz, 0.94 * R * jest, 0.94 * R * jest)
		local ob = R * (1.10 + 0.04 * sin(5 * u) + 0.30 * exp(-5 * max(0, u - 2.06)) + 0.30 * exp(-4 * max(0, u - 3.62)) * (if u > 3.62 then 1 else 0)) * w * pelne
		stawiaj(x[4], sr + c.patrz * 0.15, c.patrz, ob, ob)
	end,
	f = function(i, q)
		local u, k, c = q.u, q.k, q.c
		if i == 1 then q.sl, q.R = slonceZ(q) end
		if i <= 32 then -- szesnaście promieni po dwa klocki; przy zaćmieniu gasną i strzelają na nowo jako płomienie korony
			local j, dru = (i - 1) // 2, i % 2 == 0
			local f = TAU * j / 16 + 0.22 * u
			local d = c.bok * cos(f) + c.gora * sin(f)
			local dzien = sprezyscie(clamp((u - 0.62 - 0.012 * j) / 0.36, 0, 1)) * (1 - gladko(1.36, 1.96, u))
			local kor = sprezyscie(clamp((u - 2.04 - 0.010 * (j % 4)) / 0.26, 0, 1)) * (1 - gladko(4.50, 4.78, u))
			local dl = 0.30 * dzien + kor * (0.44 + 0.22 * sin(2.6 * u + 2.4 * j) + 0.16 * (j % 2) + 0.55 * exp(-4 * max(0, u - 2.06)) + (if u > 3.62 then 0.60 * exp(-3 * (u - 3.62)) else 0))
			local w = max(dzien, kor)
			if w <= 0.03 or dl <= 0.02 then return nil end
			local g = (if dru then 0.10 else 0.17) * w
			return q.sl + c.patrz * 0.35 + d * (q.R * (1.24 + (if dru then dl * 1.05 else 0.35 * dl))), q.R, CFrame.lookAlong(Vector3.zero, d, c.patrz), V3(g, g, dl * (if dru then 0.55 else 0.75))
		elseif i <= 74 then
			local j = i - 33
			local nr = j // 14
			return falaZPyska(q, j % 14 + 1, 14, 3.62 + 0.17 * nr, 0.62, q.kosc("Oczy").Position + q.s.F * (0.35 * k) - Y * (0.30 * k), 1.0, 3.1, 1.5, 0.32)
		elseif i <= 98 then
			return naZiemi(q, i - 74, 24, 3.18, 0.62, 0.8, 3.6, 0.46, 0.55)
		elseif i <= 110 then -- w pełni zaćmienia widać gwiazdy
			local j = i - 98
			local w = sprezyscie(clamp((u - 1.90 - 0.03 * j) / 0.25, 0, 1)) * (1 - gladko(3.60, 3.85, u))
			local x, y = (j * 0.618 % 1) * 2 - 1, 0.25 + 0.70 * los(j, 71)
			return c.kamP + c.patrz * 60 + c.bok * (x * 46) + c.gora * (y * 28), (0.8 + 0.5 * los(j, 72)) * w * (0.8 + 0.2 * sin(3 * u + j)), c.os * KAT(0, 0, 0.8)
		elseif i <= 115 then -- ostatni promień na brzegu tarczy
			local x = KRZYZYK[i - 110]
			local w = garb(u, 1.92, 2.30)
			local b = 0.17 * q.R * w
			return q.sl - c.patrz * 0.2 + c.bok * (-0.76 * q.R + x[1] * b) + c.gora * (0.62 * q.R + x[2] * b), if i == 111 then 1.25 * b else b, c.os
		end
		return pryska(q, i - 115, 12, 3.18, 0.75, q.p, 2.3, 1.5, 0.34, { -2.5, 2.5 })
	end }

---------------------------------------------------------------- HAUNTED HOLLOW i DRAGON SHRINE
local LIMA, LIMA2, FIOLET, FIOLET2, KREM, KREM2 = RGB(176, 255, 40), RGB(224, 255, 130), RGB(150, 72, 220), RGB(92, 40, 150), RGB(255, 244, 222), RGB(232, 212, 180)
local DYNIA, DYNIA2, ZAR = RGB(255, 140, 24), RGB(226, 98, 16), RGB(255, 214, 70)
local WISNIA, WISNIA2, WISNIA3 = RGB(255, 92, 164), RGB(255, 236, 244), RGB(255, 150, 200)
local CZERWIEN, JADEIT, JADEIT2, WODA, WODA2 = RGB(226, 32, 48), RGB(24, 186, 116), RGB(120, 244, 180), RGB(40, 170, 246), RGB(196, 240, 255)
local PLATEK = V3(1, 0.28, 0.74)
-- DUSZKI manty: kiedy który odrywa się od skrzydła i gdzie wtedy jest (układ zwierzaka: −Z do widza, + X w lewo na ekranie); czyta to też ruch (Otwieranie, POPIS.manta)
E.DUSZKI = { "OczyDuchL1", "OczyDuchP1", "OczyDuchL2", "OczyDuchP2", "OczyDuch0" }
local FAZY = { -0.6 * pi, 0.6 * pi, -0.2 * pi, 0.2 * pi, pi } -- kąt startu, 0 to przód: co jedną piątą koła i wszystkie w tę samą stronę, więc krąg jest równy
function E.duszek(i, u) -- → waga (0: siedzi na skrzydle), miejsce
	local od = 0.70 + 0.05 * i
	local w = gladko(od, od + 0.30, u) * (1 - gladko(1.90 + 0.03 * i, 2.18 + 0.03 * i, u))
	local f = FAZY[i] + TAU * gladko(0, 1, clamp((u - od) / (2.10 - od), 0, 1))
	local r = 2.00 + 0.12 * sin(2.3 * u + 2 * i)
	return w, CF(r * sin(f), 1.72 - 0.95 * cos(f) + 0.16 * sin(5 * u + 1.7 * i), -1.15 * cos(f)) * KAT(0, 0.35 * sin(3 * u + i), 0.22 * sin(4 * u + i))
end
local function platki(q, i, t0, t1, zyc, szer, wys, b) -- płatki wiśni: każdy spada raz, kołysze się i obraca po swojemu
	local e = (q.u - t0 - (t1 - t0) * (i * 0.618 % 1)) / zyc
	if e <= 0 or e >= 1 then return nil end
	local x, z = (i * 0.382 % 1) * 2 - 1, 0.8 * los(i, 81) - 1.0
	if abs(x) < 0.45 then z = -1.1 end -- przed pyszczkiem nic nie leci
	local fal = sin(5.5 * e + 6 * los(i, 82))
	return q.p + q.s.R * (q.k * (szer * x + 0.35 * fal + 0.5 * e)) + q.s.F * (q.k * 1.5 * z) + Y * (q.k * (wys * (1 - e) * (0.8 + 0.3 * los(i, 83)) + 0.08)), q.k * b * (0.7 + 0.6 * los(i, 84)) * min(1, e / 0.12) * (1 - gladko(0.80, 1, e)), KAT(0.6 * fal + i, 3 * e + i, 0.9 * fal), PLATEK
end
local function wZwierzaku(q, n, x, y, z) return q.kosc(n) * V3(x * q.k, y * q.k, z * q.k) end -- punkt w układzie kości

POPISY.kruk = { n = 12, kol = { FIOLET, FIOLET2, LIMA }, f = function(i, q) -- piórka przy otrząsaniu i obłoczek przy lądowaniu
	if i > 7 then return pryska(q, i - 7, 5, 0.95, 0.34, q.p, 1.5, 0.25, 0.17) end
	local e = (q.u - 0.26 - 0.035 * i) / 0.62
	if e <= 0 or e >= 1 then return nil end
	local str = if i % 2 == 0 then -1 else 1
	return q.p + q.s.R * (q.k * (str * (0.7 + (0.7 + 0.4 * los(i, 2)) * wyjscie(e, 2)) + 0.16 * sin(9 * e + i))) + q.s.F * (q.k * (0.7 * los(i, 3) - 0.2)) + Y * (q.wys * (0.42 + 0.25 * los(i, 4)) * (1 - e * e) + 0.1 * q.k), 0.32 * q.k * min(1, e / 0.1) * (1 - gladko(0.7, 1, e)), KAT(0.5 * sin(9 * e + i), i, 0.7 * sin(9 * e + i)), V3(1, 0.24, 0.5)
end }
local function rogSieci(q, sr, j, r) local f = TAU * (j - 0.5) / 8 return sr + q.c.bok * (r * cos(f)) + q.c.gora * (r * sin(f)) end
local function pret(a, b, gr, patrz) -- belka od a do b
	local d = b - a
	local dl = d.Magnitude
	if dl < 0.03 or gr <= 0.03 then return nil end
	return a:Lerp(b, 0.5), gr, CFrame.lookAlong(Vector3.zero, d, patrz), V3(1, 1, dl / gr)
end
POPISY.pajak = { n = 25, jaka = function(i) -- 1: nitka, 2–9: promienie sieci, 10–25: dwa ośmiokąty
		return if i == 1 then BIEL2 elseif i <= 9 then LIMA elseif i % 2 == 0 then LIMA2 else LIMA, i > 1
	end, f = function(i, q)
		local u, k = q.u, q.k
		if i == 1 then -- nitka wystrzeliwuje w górę, a potem ucieka do nieba
			local w = gladko(0.0, 0.06, u) * (1 - gladko(0.68, 0.86, u))
			local a = q.kosc("OczySiec").Position + Y * (0.2 * k + 9 * k * gladko(0.70, 0.86, u))
			return pret(a, a + Y * (9 * k * gladko(0, 0.09, u)), 0.085 * k * w, q.c.patrz)
		end
		local w = sprezyscie(clamp((u - 1.14 - (if i <= 9 then 0 else 0.05)) / 0.20, 0, 1)) * (1 - gladko(1.44, 1.56, u))
		if w < 0.03 then return nil end
		local sr = q.trop(1.28) + Y * (0.58 * q.wys) + q.c.patrz * (1.15 * q.r)
		local R = 2.05 * k * w
		if i <= 9 then return pret(sr, rogSieci(q, sr, i - 1, R), 0.15 * k * min(1, w), q.c.patrz) end
		local j, rz = (i - 10) % 8 + 1, (i - 10) // 8
		local r = R * (if rz == 0 then 0.90 else 0.62)
		return pret(rogSieci(q, sr, j, r), rogSieci(q, sr, j + 1, r), 0.15 * k * min(1, w), q.c.patrz)
	end }
POPISY.mumia = { n = 30, kol = { KREM, KREM2 }, f = function(i, q) -- kurz spod stóp, a w piruecie bandaż rozwija się spiralą i wraca
		local u, k = q.u, q.k
		if i > 22 then return pryska(q, (i - 23) % 4 + 1, 4, if i <= 26 then 1.30 else 1.44, 0.30, q.p, 1.4, 0.3, 0.15) end
		if i <= 4 then -- po jednym kłębku na krok
			local e = (u - 0.12 - 0.15 * (i - 1)) / 0.30
			if e <= 0 or e >= 1 then return nil end
			return q.trop(0.12 + 0.15 * (i - 1)) + q.s.R * ((if i % 2 == 0 then 0.6 else -0.6) * k) + Y * (0.35 * e * k), 0.30 * k * sin(pi * e), KAT(0, 2 * e + i, 0)
		end
		local j = (i - 4.5) / 18 -- 0–1 wzdłuż wstęgi
		local w = gladko(0.68 + 0.16 * j, 0.80 + 0.16 * j, u) * (1 - gladko(1.12 + 0.12 * (1 - j), 1.24 + 0.12 * (1 - j), u))
		if w <= 0.03 then return nil end
		local f = 2.15 * TAU * j - 2.6 * TAU * gladko(0.62, 1.30, u)
		local r = q.r * (1.05 + 0.75 * sin(pi * gladko(0.66, 1.30, u)) * (0.6 + 0.4 * j))
		local d = wokol(q, f)
		return q.p + d * r + Y * (q.wys * (0.08 + 0.56 * j) + 0.10 * k * sin(3 * f)), 0.38 * k * w, CFrame.lookAlong(Vector3.zero, d), V3(3.7, 0.86, 0.16)
	end }
-- PUMPKIN GORILLA: 1–30 sześć dyń (bryła, szypułka, dwa oczka, buzia), 31–54 fala, 55–66 okruchy, 67–70 błysk uderzeń w pierś
local DYNIE = { -2.35, -1.45, -0.80, 0.80, 1.45, 2.35 } -- kąt od przodu; przed pyszczkiem wolne miejsce
POPISY.goryl = { n = 72, jaka = function(i)
		if i <= 30 then
			local j = (i - 1) % 5
			if j == 0 then return if (i - 1) // 5 % 2 == 0 then DYNIA else DYNIA2, false elseif j == 1 then return RGB(92, 150, 48), false end
			return ZAR, true
		end
		if i <= 54 then return if i % 3 == 0 then ZAR else DYNIA, true end
		if i <= 66 then return ({ DYNIA, FIOLET2, RGB(110, 170, 50) })[i % 3 + 1], false end
		return ZAR, true
	end, f = function(i, q)
		local u, k = q.u, q.k
		if i <= 30 then
			local nr, j = (i - 1) // 5, (i - 1) % 5
			local t0 = 1.12 + 0.045 * (({ 5, 3, 0, 1, 2, 4 })[nr + 1])
			local e = u - t0
			local w = sprezyscie(clamp(e / 0.22, 0, 1)) * (1 - gladko(1.84 + 0.02 * nr, 1.98, u))
			if w <= 0.03 then return nil end
			local f = DYNIE[nr + 1]
			local d = wokol(q, f)
			local bok = k * (0.62 + 0.16 * los(nr, 91) + (if abs(f) > 1 then 0.18 else 0)) * w
			local skacze = k * (0.75 * luk(e, 0.02, 0.34) + 0.28 * luk(e, 0.36, 0.56) + 0.22 * luk(u, 1.52 + 0.02 * nr, 1.76 + 0.02 * nr)) -- drugi raz skaczą, gdy goryl się pręży
			local cf = CFrame.lookAlong(q.p + d * (q.r * 1.62) + Y * (0.42 * bok + skacze), (q.s.F + d * 0.25).Unit) * KAT(0, 0, 0.16 * sin(9 * e + nr))
			if j == 0 then return cf.Position, bok, cf.Rotation, V3(1.12, 0.84, 1) end
			if j == 1 then return cf * V3(0, 0.52 * bok, 0), 0.24 * bok, cf.Rotation, V3(1, 1.3, 1) end
			if j == 4 then return cf * V3(0, -0.14 * bok, -0.49 * bok), 0.60 * bok, cf.Rotation, V3(1, 0.26, 0.14) end
			return cf * V3((if j == 2 then -0.24 else 0.24) * bok, 0.13 * bok, -0.49 * bok), 0.23 * bok, cf.Rotation, V3(1, 1, 0.4)
		elseif i <= 54 then return naZiemi(q, i - 30, 24, 1.08, 0.55, 0.8, 2.9, 0.42, 0.50)
		elseif i <= 66 then return pryska(q, i - 54, 12, 1.07, 0.60, q.p + q.s.F * (0.5 * q.r), 2.1, 1.0, 0.24, { -2.2, 2.2 }) end
		local nr = (i - 67) % 6
		local t0 = 0.14 + 0.15 * (if nr < 3 then (if u < 0.36 then 0 else 2) else (if u < 0.51 then 1 else 3))
		local e = (u - t0) / 0.13
		if e <= 0 or e >= 1 then return nil end
		local str = if nr < 3 then 1 else -1
		return q.p + Y * (0.40 * q.wys) + q.s.F * (0.95 * q.r) + (q.s.R * (str * (0.5 + 0.8 * e)) + Y * (0.45 * (nr % 3 - 1) * (0.5 + e))) * k, 0.20 * k * (1 - e), q.s.przod
	end }
-- PHANTOM MANTA: 1–30 ogony pięciu duszków, 31–48 wir za beczką, 49–64 ogniki z ziemi, 65–84 fala przy powrocie duszków
POPISY.manta = { n = 84, jaka = function(i)
		if i <= 30 then return if (i - 1) % 6 < 2 then LIMA2 else LIMA, true end
		if i <= 48 then return ({ RGB(170, 140, 255), RGB(80, 214, 206), RGB(120, 110, 246) })[i % 3 + 1], true end
		if i <= 64 then return if i % 3 == 0 then RGB(80, 214, 206) else LIMA, true end
		return if i % 2 == 0 then LIMA else RGB(80, 214, 206), true
	end, f = function(i, q)
		local u, k = q.u, q.k
		if i <= 30 then
			local nr, j = (i - 1) // 6 + 1, (i - 1) % 6 + 1
			local w = E.duszek(nr, u - 0.045 * j)
			if w < 0.5 or E.duszek(nr, u) < 0.5 then return nil end
			local _, cf = E.duszek(nr, u - 0.045 * j)
			return (CF(q.p + Y * q.h) * q.s.przod) * (cf.Position * k) - Y * (0.05 * j * k), k * (0.30 - 0.038 * j) * gladko(0.5, 0.9, w), q.s.przod * KAT(0, 0, 2 * u + j)
		elseif i <= 48 then -- dwie śruby za końcami skrzydeł
			local j = (i - 31) // 2
			local t0 = 0.34 + 0.62 * j / 9
			local e = (u - t0) / 0.42
			if e <= 0 or e >= 1 then return nil end
			local f = TAU * gladko(0.02, 0.98, clamp((t0 - 0.28) / 0.72, 0, 1)) + (if i % 2 == 0 then pi else 0)
			return q.trop(t0) + Y * (0.52 * q.wys) + (q.s.R * cos(f) - Y * sin(f)) * (1.75 * k * (1 + 0.25 * e)) - q.s.F * (0.4 * k), 0.40 * k * min(1, e / 0.1) * (1 - e) ^ 0.7, q.s.przod * KAT(0, 0, f)
		elseif i <= 64 then -- ogniki wypływają z murawy i kołyszą się w górę
			local j = i - 48
			local e = (u - 0.72 - 0.75 * los(j, 86)) / 0.95
			if e <= 0 or e >= 1 then return nil end
			local f = 0.55 + (TAU - 1.1) * j / 16
			return q.p + wokol(q, f) * (q.r * (1.25 + 0.75 * los(j, 87))) + q.s.R * (0.16 * k * sin(7 * e + j)) + Y * (k * (0.1 + 2.5 * e)), k * (0.17 + 0.12 * los(j, 88)) * sin(pi * e ^ 0.7) ^ 0.7, KAT(0, 2 * e + j, 0)
		end
		return ramka(q, i - 64, 20, 2.10, 0.42, q.p + Y * (q.h + 0.52 * q.wys) + q.c.patrz * (0.9 * q.r), 0.8, 2.5, 0.30, 0.4)
	end }
POPISY.karp = { n = 16, jaka = function(i) return if i <= 2 then (if i == 1 then WODA else WODA2) elseif i <= 11 then (if i % 3 == 0 then WODA2 else WODA) else ZLOTO2, i > 11 end, f = function(i, q)
		local u, k = q.u, q.k
		if i <= 2 then -- kałuża: otwiera się przed wyskokiem i drugi raz przy plusku
			local w = sprezyscie(clamp(u / 0.14, 0, 1)) * (1 - gladko(0.24, 0.44, u)) + sprezyscie(clamp((u - 0.66) / 0.12, 0, 1)) * (1 - gladko(0.92, 1.10, u))
			local b = 3.0 * k * w * (if i == 1 then 1 else 0.66)
			return q.p + Y * (0.10 + 0.05 * i), b, q.s.przod * KAT(0, pi / 4 * (i - 1), 0), V3(1, 0.10 / max(0.1, b), 1)
		elseif i <= 11 then
			if u < 0.60 then return pryska(q, i - 2, 9, 0.15, 0.40, q.p, 1.1, 0.75, 0.22) end
			return pryska(q, i - 2, 9, 0.73, 0.42, q.p, 1.9, 0.90, 0.26)
		end
		local x, w = KRZYZYK[i - 11], gladko(0.86, 0.93, u) * (1 - gladko(0.98, 1.10, u))
		local b = 0.26 * k * w
		return wZwierzaku(q, "Tulow", -0.10, -0.46, -1.66) + q.c.bok * (x[1] * b) + q.c.gora * (x[2] * b), if i == 12 then 1.05 * b else 0.85 * b, q.c.os
	end }
-- PAPER CRANE: 1–4 ćwiartki kartki, 5–9 kwiat na środku, 10–27 płatki za lotem
POPISY.zuraw = { n = 27, jaka = function(i)
		if i <= 4 then return if i % 2 == 1 then BIEL2 else WISNIA2, false end
		if i <= 9 then return if i == 5 then ZLOTO else CZERWIEN, false end
		return ({ WISNIA, WISNIA2, WISNIA3 })[i % 3 + 1], false
	end, f = function(i, q)
		local u, k = q.u, q.k
		if i > 9 then
			local j = i - 9
			local t0 = 0.84 + 0.62 * j / 18
			local e = (u - t0) / 0.55
			if e <= 0 or e >= 1 then return nil end
			return q.trop(t0) + (q.s.R * (los(j, 2) - 0.5) + q.s.F * (los(j, 3) - 0.5)) * (1.5 * k * (0.5 + e)) + Y * (k * (0.9 + 0.8 * los(j, 4) - 1.0 * e)), 0.42 * k * min(1, e / 0.12) * (1 - e) ^ 0.5, KAT(4 * e + j, 3 * e + j, 2 * e), PLATEK
		end
		local w = sprezyscie(clamp((u - 0.05) / 0.16, 0, 1)) * (1 - gladko(0.58, 0.68, u))
		if w <= 0.03 then return nil end
		local wst = gladko(0.12, 0.30, u) -- kartka podnosi się przodem do widza
		local f1, f2 = pi * 0.99 * gladko(0.30, 0.42, u), pi * 0.98 * gladko(0.44, 0.56, u)
		local S = 1.30 * k * w
		local B = CF(q.p + Y * (0.10 + k * (1.25 * wst - 0.45 * gladko(0.44, 0.60, u)))) * CFrame.fromMatrix(Vector3.zero, q.s.R, Y:Lerp(-q.s.F, 1 - 0.86 * wst).Unit) * KAT(0, 0, 0.12 * sin(TAU * u / 0.5) * wst)
		if i > 4 then
			if f1 > 0.05 then return nil end
			local x = KRZYZYK[i - 4]
			return B * V3(x[1] * 0.26 * S, x[2] * 0.26 * S, 0.06 * S), 0.26 * S, B.Rotation, V3(1, 1, 0.25)
		end
		local sx, sy = if i == 1 or i == 4 then -1 else 1, if i <= 2 then 1 else -1
		local cf = B * KAT(if sy > 0 then f2 else 0, 0, 0) * KAT(0, if sx > 0 then -f1 else 0, 0) * CF(0.5 * sx * S, 0.5 * sy * S, 0)
		return cf.Position, S, cf.Rotation, V3(1, 1, 0.06)
	end }
POPISY.malpa = { n = 62, jaka = function(i) -- trzy kwadratowe fale i iskry salta
		if i <= 50 then return ({ ZLOTO, CZERWIEN })[i % 2 + 1], i % 2 == 0 end
		return if i % 2 == 0 then ZLOTO2 else CZERWIEN, i % 2 == 0
	end, f = function(i, q)
		if i <= 14 then return naZiemi(q, i, 14, 0.24, 0.42, 0.7, 2.0, 0.32, 0.32)
		elseif i <= 28 then return naZiemi(q, i - 14, 14, 0.50, 0.42, 0.7, 2.0, 0.32, 0.32)
		elseif i <= 50 then return naZiemi(q, i - 28, 22, 0.80, 0.56, 0.8, 2.9, 0.42, 0.55) end
		return pryska(q, i - 50, 12, 1.45, 0.48, q.p, 2.1, 0.9, 0.24)
	end }
-- JADE TURTLE: 1–20 fala lądowania, 21–40 cztery błyski lampionów, 41–70 iskry z dachu
local LAMPIONY = { "PrzodP", "PrzodL", "TylL", "TylP" }
POPISY.zolw = { n = 70, jaka = function(i)
		if i <= 20 then return if i % 2 == 0 then JADEIT else JADEIT2, i % 2 == 1 end
		if i <= 40 then return ZLOTO2, true end
		return ({ ZLOTO, ZLOTO2, CZERWIEN })[i % 3 + 1], i % 3 ~= 2
	end, f = function(i, q)
		local u, k = q.u, q.k
		if i <= 20 then
			if u < 0.90 then return naZiemi(q, i, 20, 0.46, 0.44, 0.8, 2.7, 0.42, 0.45) end
			return naZiemi(q, i, 20, 0.92, 0.50, 0.8, 2.2, 0.32, 0.30)
		elseif i <= 40 then -- krzyżyk z pięciu kostek przed lampionem, który się właśnie zapalił
			local nr, x = (i - 21) // 5, KRZYZYK[(i - 21) % 5 + 1]
			local e = (u - 1.04 - 0.12 * nr) / 0.40
			if e <= 0 or e >= 1 then return nil end
			local b = k * 0.34 * sprezyscie(min(1, e / 0.35)) * (1 - gladko(0.45, 1, e))
			return q.kosc("OczySwiatlo" .. LAMPIONY[nr + 1]).Position - q.c.patrz * (0.45 * k) + (q.c.bok * x[1] + q.c.gora * x[2]) * (b * (1 + 0.8 * e)), if x[1] == 0 and x[2] == 0 then b else 0.72 * b, q.c.os
		end
		local j = i - 40 -- fontanna z czubka dachu
		local e = u - 1.52 - 0.24 * (j / 30)
		local zyc = 0.55 + 0.15 * los(j, 93)
		if e <= 0 or e >= zyc then return nil end
		local d = wokol(q, TAU * (j * 0.618 % 1)) * (k * (1.7 + 2.4 * los(j, 94)) * e / 0.5)
		return q.kosc("Tulow") * V3(0, 2.75 * k, 0.1 * k) + d + Y * (k * (2.3 * e - 5.6 * e * e)), k * (0.28 + 0.14 * los(j, 95)) * min(1, e / 0.05) * (1 - gladko(zyc - 0.25, zyc, e)), KAT(6 * e + j, j, 5 * e)
	end }
-- BLOSSOM DRAGON: 1–40 deszcz płatków, 41–60 spirala za ogonem, 61–72 promienie perły, 73–92 pierścień płatków, który zwija się razem ze smokiem
POPISY.ryu = { n = 92, jaka = function(i)
		if i <= 40 then return ({ WISNIA2, WISNIA3, WISNIA2 })[i % 3 + 1], false end
		if i <= 60 then return if i % 3 == 0 then ZLOTO2 elseif i % 3 == 1 then JADEIT2 else JADEIT, true end
		if i <= 72 then return if i % 2 == 0 then ZLOTO2 else ZLOTO, true end
		return if i % 3 == 0 then ZLOTO2 elseif i % 3 == 1 then WISNIA else WISNIA2, i % 3 == 0
	end, f = function(i, q)
		local u, k = q.u, q.k
		if i <= 40 then return platki(q, i, 0.05, 1.60, 0.95, 2.6, 4.2, 0.40)
		elseif i <= 60 then
			local j = i - 40
			local t0 = 0.12 + 0.84 * j / 20
			local e = (u - t0 - 0.05) / 0.55
			if e <= 0 or e >= 1 then return nil end
			return q.trop(t0) + Y * (k * (0.35 + 0.10 * sin(4 * u + j))) - q.s.F * (0.35 * k), 0.36 * k * min(1, e / 0.1) * (1 - e) ^ 0.7, KAT(0, 2 * e + j, 0)
		end
		local per = q.kosc("OczyPerla").Position
		if i <= 72 then
			local f = TAU * (i - 61) / 12 + 0.5 * u
			local w = gladko(1.02, 1.08, u) * (1 - gladko(1.30, 1.56, u))
			local d = q.c.bok * cos(f) + q.c.gora * sin(f)
			local dl = k * (0.45 + 0.25 * (i % 2)) * w * (1 + 0.8 * exp(-6 * max(0, u - 1.06)))
			return per + q.c.patrz * (0.25 * k) + d * (0.62 * k + 0.5 * dl), 0.11 * k * w, CFrame.lookAlong(Vector3.zero, d, q.c.patrz), V3(1, 1, dl / max(0.02, 0.11 * k * w))
		end
		local j = i - 72
		local e = gladko(1.30, 2.02, u)
		local w = gladko(1.26 + 0.01 * j, 1.42 + 0.01 * j, u) * (1 - gladko(2.20, 2.50, u))
		local f = TAU * j / 20 + 2 * TAU * e + 0.6 * u
		local r = q.r * mix(2.1, 1.28, e)
		return q.p + wokol(q, f) * r + Y * (k * (0.25 + mix(1.6, 0.05, e) * (0.5 + 0.5 * sin(f * 2 + j)))), 0.36 * k * w, KAT(f, 2 * f, 0.4), PLATEK
	end }
---------------------------------------------------------------- akty drugiej trójki sekretnych (Otwieranie, POPIS.motyl …)
local TECZA7 = { RGB(255, 44, 90), RGB(255, 126, 20), RGB(255, 210, 30), RGB(60, 224, 90), RGB(24, 206, 255), RGB(64, 100, 255), RGB(176, 70, 255) }
-- siatka pól w × h sklejona w jak najmniej prostokątów: klucz(x, y) → co tu jest albo nil (x od 1 w prawo, y od 1 w dół); daj(x1, y1, x2, y2, klucz)
local function sklejone(w, h, klucz, daj)
	local pole, zaj = {}, {}
	for y = 1, h do for x = 1, w do pole[y * 256 + x] = klucz(x, y) end end
	for y = 1, h do
		for x = 1, w do
			local k = pole[y * 256 + x]
			if not k or zaj[y * 256 + x] then continue end
			local x2, y2 = x, y
			while x2 < w and pole[y * 256 + x2 + 1] == k and not zaj[y * 256 + x2 + 1] do x2 += 1 end
			local function pelny(yy) for q = x, x2 do if pole[yy * 256 + q] ~= k or zaj[yy * 256 + q] then return false end end return true end
			while y2 < h and pelny(y2 + 1) do y2 += 1 end
			for a = x, x2 do for b = y, y2 do zaj[b * 256 + a] = true end end
			daj(x, y, x2, y2, k)
		end
	end
end
-- PRISM BUTTERFLY „witraż”: szara poczwarka → rysa → olbrzymie skrzydła z szarego szkła, szybki zapalają się kolejno barwami tęczy → promień uderza w nie od tyłu i tęcza biegnie na obie strony boiska
-- → szybki rozlatują się w stadko, które na mgnienie układa się w serce → jedno machnięcie i po murawie idzie fala kolorów
do
	-- Prawa połowa skrzydeł jako mapa pikseli, barkiem do lewej: „#” ołów, „o” biała kropka, litera to szybka (mała przy barku, wielka przy brzegu). y: numer górnego wiersza, zero w barku
	local PIKSEL = 1 / 34
	local WITRAZ = {
		{ y = 29, ".....................####", "................####o##o#####", "..............##o##########o##", "............#####BBBBBB##CCC###", "..........##o##BBBBBBB##CCCCC#o#", ".........###A#BBBBBBB##CCCCCCC##", ".......####AA#BBBBBB##CCCCCCCC###", "......###AAA#BBBBBB##CCCCCCCC##o#", ".....###AAAA#B######CCCCCCCC#DD##", ".....##AAAA##bbbb##c##CCCC##DDD##", "....#AAAA###bbbb##cccc#CC##DDD###", "...##AA#aa#bbbbb#ccccc###DDDDD#o", "...#AA#aa##bbbb#cccccc##DDDDDD##", "..#AA#aaa#bbbb#cccccc#d#DDDDDD##", "..#A#aaa##bbb#ccccc##dd#DDDDD###", ".###aaaa#bbb#ccccc##ddd#DDDDD#o", ".##aaaa##bb#ccccc#ddddd#DDD####", ".##aaaa#####ccc##ddddd#DD##EE##", "##aaa######ccc##dddddd###EEE###", "##a##rrrrr####ddddddd##EEEEE#o", "###rrrrrrrr##ddddd###e#EEEEE##", "##rrrrrrrrr#dddd###eeeEEEEE###", "#rrrrrrrrrr#dd##eeeee#EEEE#o#", "#rrrrrrrrr####eeeeeee#EEE###", "#rrrrrrrrr#eeeeeeeee#EEE####", "#rrrrrrrr##eeeeeeee#EEE###", "#rrrrrrrr#eeeeeeee#EE####", "#rrrrrrr#eeeeeee#######", "#rrrrrr#eeee########", "#rrrr##########", ".######" },
		{ y = -2, "#####################", "#sssssss##ffffff####o##", ".#sssssss#ffffffffFFFF###", "..#ssssss###ffffff#FFFF#o#", "..#sssssss#g###ffff#FFFFF##", "...#ssssss#gggg###f#FFFFF#o", "....#ssss###gggggg##FFFFF##", "....######hh##gggg#G###FF##", ".....#iii#hhh##gg##GGG#####", "......#ii##hhhh###GGGGGG#o#", "......##ii#hhhh###GGGGGG###", ".......#iii#hh#HH##GGGGG##", "........#iii#h#HHHH#GGG#o", "........##iii#HHHHHH#G##", ".........##ii##HHHHH#o#", ".........##i#I#HHHH###", "..........##III#HH##", "..........##IIII#H##", "...........##III##o#", "...........##IIII##", "............##III##", "............###I#o", ".............#o###", "...............#" },
	}
	local SZYBKI = { -- w kolejności zapalania, od ogonka do czubka: znaki, skrzydło (1 górne, 2 dolne), barwa przy barku i na brzegu
		{ "s", 2, RGB(150, 255, 210) }, { "iI", 2, RGB(70, 104, 255), RGB(140, 120, 255) }, { "hH", 2, RGB(30, 200, 255), RGB(110, 230, 255) }, { "gG", 2, RGB(24, 220, 120), RGB(86, 246, 170) }, { "fF", 2, RGB(156, 240, 40), RGB(206, 255, 84) },
		{ "r", 1, RGB(120, 226, 255) }, { "eE", 1, RGB(255, 192, 30), RGB(255, 230, 84) }, { "dD", 1, RGB(255, 118, 24), RGB(255, 156, 50) }, { "cC", 1, RGB(255, 44, 84), RGB(255, 94, 116) }, { "bB", 1, RGB(255, 48, 200), RGB(255, 108, 218) }, { "aA", 1, RGB(164, 74, 255), RGB(220, 84, 255) },
	}
	local OLOW = RGB(30, 20, 50)
	local function X(x) return (x - 1) * PIKSEL end
	local function znakW(nr, x, y)
		local r = WITRAZ[nr][y]
		return if not r or x < 1 or x > #r then "." else string.sub(r, x, x)
	end
	local function H(nr, y) return (WITRAZ[nr].y + 2 - y) * PIKSEL end -- górny brzeg wiersza
	local function szybka(nr, ktore, kol) -- kol(znak, odcień: 0 ciemny brzeg, 1, 2 jasny brzeg) → barwa
		local w = {}
		sklejone(33, #WITRAZ[nr], function(x, y)
			local c = znakW(nr, x, y)
			if not string.find(ktore, c, 1, true) then return nil end
			if not kol then return "x" end
			return c .. (if znakW(nr, x, y + 1) ~= c or znakW(nr, x + 1, y) ~= c then 0 elseif znakW(nr, x, y - 1) ~= c or znakW(nr, x - 1, y) ~= c then 2 else 1)
		end, function(x, y, x2, y2, k)
			table.insert(w, { V3(X(x), H(nr, y), 0), V3(X(x2 + 1), H(nr, y), 0), V3(X(x2 + 1), H(nr, y2 + 1), 0), V3(X(x), H(nr, y2 + 1), 0), 1, kol = if kol then S.E(kol(string.sub(k, 1, 1), tonumber(string.sub(k, 2, 2)))) else nil })
		end)
		return siatka(w)
	end
	local SRODKI = {} -- środek każdej szybki w układzie wzoru: stąd maleje i stąd wylatuje motylek
	for i, d in SZYBKI do
		local x, y, n = 0, 0, 0
		for wr, r in ipairs(WITRAZ[d[2]]) do
			for k = 1, #r do if string.find(d[1], string.sub(r, k, k), 1, true) then x, y, n = x + (k - 0.5) * PIKSEL, y + H(d[2], wr) - 0.5 * PIKSEL, n + 1 end end
		end
		SRODKI[i] = V3(x / n, y / n, 0)
		WZORY_AKTU["szybka" .. i] = function()
			return szybka(d[2], d[1], function(z, ton)
				local k = if z == string.upper(z) and d[4] then d[4] else d[3]
				return if ton == 0 then k:Lerp(Color3.new(), 0.12) elseif ton == 2 then k:Lerp(BIEL, 0.55) else k:Lerp(BIEL, 0.08)
			end)
		end
	end
	for nr = 1, 2 do
		WZORY_AKTU["szklo" .. nr] = function() return szybka(nr, "abcdefghirsABCDEFGHI") end -- wszystkie szybki, zanim się zapalą
		WZORY_AKTU["olow" .. nr] = function() -- rama ma grubość: przód, tył i ścianki od zewnątrz
			local w, g = {}, 0.5 * PIKSEL
			sklejone(33, #WITRAZ[nr], function(x, y) local c = znakW(nr, x, y) return if c == "#" or c == "o" then 1 else nil end, function(x, y, x2, y2)
				for _, z in { -g, g } do table.insert(w, { V3(X(x), H(nr, y), z), V3(X(x2 + 1), H(nr, y), z), V3(X(x2 + 1), H(nr, y2 + 1), z), V3(X(x), H(nr, y2 + 1), z), 1, kol = OLOW }) end
			end)
			local function sciana(ax, ay, bx, by) table.insert(w, { V3(X(ax), H(nr, ay), -g), V3(X(bx), H(nr, by), -g), V3(X(bx), H(nr, by), g), V3(X(ax), H(nr, ay), g), 1, kol = OLOW:Lerp(BIEL, 0.16) }) end
			for y = 1, #WITRAZ[nr] do
				for d = 0, 1 do
					local od = nil
					for x = 1, #WITRAZ[nr][y] + 1 do
						local brzeg = znakW(nr, x, y) ~= "." and znakW(nr, x, y + 2 * d - 1) == "."
						if brzeg and not od then od = x elseif not brzeg and od then sciana(od, y + d, x, y + d) od = nil end
					end
				end
				for x = 1, #WITRAZ[nr][y] do
					if znakW(nr, x, y) ~= "." then
						if x > 1 and znakW(nr, x - 1, y) == "." then sciana(x, y, x, y + 1) end
						if znakW(nr, x + 1, y) == "." then sciana(x + 1, y, x + 1, y + 1) end
					end
				end
			end
			return siatka(w, GLADKI)
		end
		WZORY_AKTU["kropki" .. nr] = function()
			local w = {}
			for y, r in ipairs(WITRAZ[nr]) do
				for x = 1, #r do
					if string.sub(r, x, x) == "o" then
						local a = V3(X(x) + 0.5 * PIKSEL, H(nr, y) - 0.5 * PIKSEL, 0)
						pudelko(w, a - V3(0.5, 0.5, 0.75) * PIKSEL, a + V3(0.5, 0.5, 0.75) * PIKSEL, 1)
					end
				end
			end
			return siatka(w)
		end
	end
	local MOTYLEK = { ".aaaaa", "bbaaaa", "abbaaa", "aaabb.", ".bbb..", "baaaa.", "abaaa.", ".abaa.", "..aa.." } -- skrzydełko małego motylka, ciałem do lewej: „b” ciemniejsza żyłka
	WZORY_AKTU.motylek = function()
		local w = {}
		sklejone(6, 9, function(x, y) local c = string.sub(MOTYLEK[y], x, x) return if c == "." then nil else c end, function(x, y, x2, y2, c)
			local a, b, g, d = (x - 0.6) / 6, (x2 + 0.4) / 6, (5.5 - y) / 6, (4.5 - y2) / 6
			table.insert(w, { V3(a, g, 0), V3(b, g, 0), V3(b, d, 0), V3(a, d, 0), 1, ciemniej = if c == "b" then 0.42 else 0 })
		end)
		return siatka(w)
	end
	local ROZ1, ROZ2 = RGB(255, 34, 92), RGB(255, 132, 182) -- serce na dole i na górze
	local SERCE = {} -- prawa połowa serca wysokiego na 1: 13 miejsc w równych odstępach, od wcięcia u góry do czubka na dole
	do
		local function pkt(t) return V3(16 * sin(t) ^ 3, 13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t) + 2.5, 0) / 29 end
		local droga = { 0 }
		for i = 1, 120 do droga[i + 1] = droga[i] + (pkt(pi * i / 120) - pkt(pi * (i - 1) / 120)).Magnitude end
		local i = 1
		for m = 1, 13 do
			while droga[i] < droga[121] * (m - 0.5) / 13 do i += 1 end
			SERCE[m] = pkt(pi * (i - 1) / 120)
		end
	end
	local PROFIL = { 0.16, 0.27, 0.38, 0.47, 0.53, 0.56, 0.56, 0.52, 0.46, 0.38, 0.27, 0.14 } -- poczwarka: promień kolejnych warstw od dołu
	local SZARE = { RGB(186, 188, 204), RGB(214, 216, 228), RGB(238, 240, 248) }
	WZORY_AKTU.poczwarka = function() -- owinięta szarymi pasami, bez jednej barwy
		local w = {}
		for i, r in PROFIL do
			local y0 = -1 + (i - 1) / 6
			local k = SZARE[(i * 2) % 3 + 1]
			for j, v in { V3(r, 0, 0.60 * r), V3(0.60 * r, 0, r), V3(0.84 * r, 0, 0.84 * r) } do
				pudelko(w, V3(-v.X, y0, -v.Z), V3(v.X, y0 + 1 / 6, v.Z), 1, if j == 3 then k:Lerp(Color3.new(), 0.10) else k)
			end
		end
		return siatka(w, GLADKI)
	end
	WZORY_AKTU.luk = function() -- tęcza: spłaszczony łuk z siedmiu pasów, środek w zerze na ziemi, wszerz −1…1
		local w, W, WY = {}, 50, 31
		sklejone(2 * W, WY, function(x, y)
			local d = sqrt(((x - W - 0.5) / W) ^ 2 + ((WY - y + 0.5) / WY) ^ 2)
			return if d < 1 and d >= 0.755 then clamp(floor((1 - d) / 0.035) + 1, 1, 7) else nil
		end, function(x, y, x2, y2, k)
			local a, b, c, d = (x - 1 - W) / W, (x2 - W) / W, (WY - y + 1) / W, (WY - y2) / W
			table.insert(w, { V3(a, c, 0), V3(b, c, 0), V3(b, d, 0), V3(a, d, 0), 1, kol = S.E(TECZA7[k]) })
		end)
		return siatka(w)
	end
	local function widmo(f) return floor(f * 13.999) % 7 + 1 end -- dwa pełne widma na połowę koła, lewa i prawa strona jak w lustrze
	WZORY_AKTU.teczaFala = function() -- pierścień na ziemię, barwa zależy od kierunku
		local w, n = {}, 40
		sklejone(n, n, function(i, j)
			local x, z = (2 * i - 1) / n - 1, (2 * j - 1) / n - 1
			local a, c = abs(x), abs(z)
			local d = max(a, c, 0.72 * (a + c))
			return if d <= 1 and d > 0.82 then widmo(abs(math.atan2(x, z)) / pi) else nil
		end, function(i, j, i2, j2, k)
			local a, b, c, d = 2 * (i - 1) / n - 1, 2 * i2 / n - 1, 2 * (j - 1) / n - 1, 2 * j2 / n - 1
			table.insert(w, { V3(a, 0, c), V3(a, 0, d), V3(b, 0, d), V3(b, 0, c), 1, kol = S.E(TECZA7[k]) })
		end)
		return siatka(w)
	end

	local SIATKI = {}
	for _ = 1, 2 do -- najpierw połowa z prawej na ekranie, potem z lewej
		for i = 1, #SZYBKI do table.insert(SIATKI, { "szybka" .. i, BIEL, true }) end
		for _, x in { { "olow1", BIEL }, { "olow2", BIEL }, { "kropki1", BIEL, true }, { "kropki2", BIEL, true }, { "szklo1", RGB(150, 156, 184), true }, { "szklo2", RGB(150, 156, 184), true } } do table.insert(SIATKI, x) end
	end
	local POL = #SIATKI / 2 -- tyle siatek ma jedna połowa
	for _, x in { { "poczwarka", BIEL }, { "luk", BIEL, true }, { "teczaFala", BIEL, true }, { "luna", RGB(255, 250, 235), true } } do table.insert(SIATKI, x) end
	for i = 0, 51 do table.insert(SIATKI, { "motylek", TECZA7[(i // 4) // 2 + 1], true }) end -- stadko: 26 motylków po dwa skrzydełka, barwy tęczy od wcięcia serca do czubka

	local PEKA, TECZA_OD, STADO, FALA = 1.80, 3.46, 4.02, 5.06
	local function trzaskP(u, t0) return if u > t0 then exp(-10 * (u - t0)) * cos(20 * (u - t0)) else 0 end -- zgniecenie po upadku
	local RYSA_P = {} -- zygzak na przedzie poczwarki, od dołu
	for i, x in { 0.02, -0.13, 0.09, -0.11, 0.13, -0.07, 0.10, -0.02 } do
		local y = -0.94 + 0.262 * (i - 1)
		RYSA_P[i] = V3(x, y, -(PROFIL[clamp(floor((y + 1) * 6) + 1, 1, 12)] + 0.03))
	end
	local function zapala(j) return 2.42 + 0.064 * (j - 1) end -- kiedy zapala się j-ta szybka (Otwieranie: chwile „szybka”)
	local ROZP = 4.55 -- rozpiętość połowy skrzydeł w wielkościach zwierzaka
	-- skrzydło: strona 1 z prawej na ekranie, −1 z lewej; nr 1 górne, 2 dolne (spóźnia się) → CFrame z osią X na zewnątrz i wielkość wzoru
	local function skrzydlo(q, strona, nr)
		local u = q.u - (if nr == 2 then 0.05 else 0)
		local otw = sprezyscie(clamp((u - 2.00) / 0.44, 0, 1))
		local kat = 1.50 * (1 - otw) + 0.62 * gladko(3.16, 3.41, u) * (1 - gladko(3.42, 3.49, u)) + 0.05 * sin(2.4 * u) * otw
		if u > TECZA_OD then kat -= 0.34 * exp(-5 * (u - TECZA_OD)) * cos(9 * (u - TECZA_OD)) end
		kat += 1.15 * gladko(4.18, 4.46, u)
		local R = ROZP * q.k * (0.30 + 0.70 * wyjscie(clamp((u - 1.96) / 0.42, 0, 1), 3)) * (1 - 0.72 * gladko(4.22, 4.48, u))
		if u < 1.97 or u > 4.47 then R = 0 end
		local d = q.s.R * (strona * cos(kat)) - q.s.F * sin(kat)
		return CFrame.fromMatrix(q.bark + d * (0.10 * q.k) + Y * ((if nr == 1 then 0.05 else -0.02) * q.k), d, Y), R
	end
	-- 1–18 skorupa, 19–25 rysa, 26–30 promień, 31–58 grzbiet fali, 59–80 iskry z szybek
	POPISY.motyl = { n = 80, siatki = SIATKI,
		jaka = function(i)
			if i <= 18 then return SZARE[i % 3 + 1], false end
			if i <= 25 then return RGB(255, 252, 240), true end
			if i <= 30 then return ({ BIEL, RGB(255, 120, 170), RGB(120, 220, 255), RGB(255, 208, 90), RGB(170, 120, 255) })[i - 25], true end
			if i <= 58 then return TECZA7[widmo(((i - 31) % 14 + 0.5) / 14)], true end
			return SZYBKI[(i - 59) // 2 + 1][4] or BIEL, true
		end,
		g = function(q, x)
			local u, k, c = q.u, q.k, q.c
			local function daj(m, jest, roz, cf)
				krycie(m.m, if jest then 0 else 1)
				if jest then m.m.Size, m.m.CFrame = roz, cf end
			end
			for s = 0, 1 do
				for nr = 1, 2 do
					local W, R = q.skrz[s * 2 + nr], q.skrzR[s * 2 + nr]
					for j, d in SZYBKI do
						if d[2] ~= nr then continue end
						local m, sr, t0 = x[s * POL + j], SRODKI[j], zapala(j)
						local zn = gladko(STADO + 0.016 * (#SZYBKI - j), STADO + 0.016 * (#SZYBKI - j) + 0.16, u) -- rozlatuje się od czubka
						local e = u - t0
						local w = (if e < 0.06 then 0.55 + 10 * e else 1 + 0.15 * exp(-10 * (e - 0.06))) * (1 - zn)
						local bum = if u > TECZA_OD then 0.10 * exp(-6 * (u - TECZA_OD)) else 0
						daj(m, R > 0.05 and e > 0 and w > 0.05, m.b * (R * (w + bum)), W * CF(sr * (R * (1 - w - bum))))
						local ja = floor(50 * (0.84 + 0.16 * max(exp(-6 * max(e, 0)), gladko(TECZA_OD - 0.06, TECZA_OD, u)))) / 50 -- przy szczycie szkło jaśnieje
						if e > 0 then barwa(m.m, Color3.new(ja, ja, ja)) end
					end
					local o, kr, sz = x[s * POL + #SZYBKI + nr], x[s * POL + #SZYBKI + 2 + nr], x[s * POL + #SZYBKI + 4 + nr]
					daj(o, R > 0.05, o.b * R, W)
					daj(kr, R > 0.05, kr.b * R, W)
					daj(sz, R > 0.05 and u < 3.30, sz.b * R, W - q.s.F * (0.05 * k))
					local sw = 0.45 + 0.55 * gladko(3.08, 3.18, u)
					if R > 0.05 then barwa(kr.m, Color3.new(sw, sw, sw)) end
				end
			end
			local po, lk, tf, lu = x[2 * POL + 1], x[2 * POL + 2], x[2 * POL + 3], x[2 * POL + 4]
			-- poczwarka: wskakuje na miejsce, dwa razy bije w niej serce, drży, aż pęka
			local pw = if u < PEKA then sprezyscie(clamp((u - 0.40) / 0.16, 0, 1)) else 0
			daj(po, pw > 0.05, V3(po.b.X * q.pocz.X, po.b.Y * q.pocz.Y, po.b.Z * q.pocz.X) * pw, q.poczG)
			-- tęcza wystrzela spod skrzydeł na obie strony, a na końcu wsiąka w murawę
			local te = clamp((u - TECZA_OD) / 0.46, 0, 1)
			local szer, wys = 0.25 + 0.75 * wyjscie(te, 4) + 0.10 * sin(pi * te) * (1 - te), (0.45 + 0.55 * wyjscie(te, 3)) * (1 - gladko(4.06, 4.46, u))
			daj(lk, te > 0 and wys > 0.02, V3(lk.b.X * 9.6 * k * szer, lk.b.Y * 9.6 * k * wys, lk.b.Z), CFrame.fromMatrix(q.p - q.s.F * (1.5 * k) - Y * (0.1 * k), q.s.R, Y))
			-- fala kolorów po murawie
			local fa = clamp((u - FALA) / 0.56, 0, 1)
			local wid = if fa > 0 and fa < 1 then 1 - fa ^ 3 else 0
			krycie(tf.m, 1 - wid)
			if wid > 0.01 then
				tf.m.Size = tf.b * (k * mix(1.2, 15, wyjscie(fa, 1.8)))
				tf.m.CFrame = CF(q.p + Y * 0.24) * q.s.przod * KAT(0, pi, 0)
			end
			-- stadko: z każdej szybki wylatują motylki, układają się w różowe serce, które raz uderza, i rozlatują się z falą
			for i = 0, 51 do
				local x1, nr, str = x[2 * POL + 5 + i], i // 2, 1 - 2 * (i % 2)
				local strona, m = 1 - 2 * (nr % 2), nr // 2 + 1
				local j = (m * 5) % #SZYBKI + 1
				local e = clamp((u - STADO - 0.016 * (#SZYBKI - j) - 0.04 - 0.02 * (nr % 3)) / 0.42, 0, 1)
				if e <= 0 or u > 5.60 then
					krycie(x1.m, 1)
					continue
				end
				local a = q.bark + q.s.R * (strona * SRODKI[j].X * ROZP * k) + Y * (SRODKI[j].Y * ROZP * k)
				local cel = (q.s.R * (strona * SERCE[m].X) + Y * SERCE[m].Y) * (5.2 * k * (1 + 0.14 * garb(u, 4.66, 4.92)))
				local p = a:Lerp(q.p + Y * (3.05 * k) + cel - q.s.F * (0.9 * k), gladko(0, 1, e)) + q.s.R * (strona * 1.1 * k * sin(pi * e) * (0.5 + los(nr, 95))) + Y * (0.7 * k * sin(TAU * e) * (los(nr, 96) - 0.2)) + q.s.F * (0.9 * k * sin(pi * e))
				local w = min(1, e / 0.15)
				if u > FALA then -- kilka leci prosto na widza
					local z = clamp((u - FALA) / 0.54, 0, 1)
					p += (cel.Unit * (2.6 + 1.6 * los(nr, 97)) + Y * 0.9 + q.s.F * (if nr % 4 == 0 then 3.2 else 0)) * (k * wyjscie(z, 1.8))
					w = 1 - z ^ 2
				end
				local mach = 0.12 + 0.86 * abs(sin(8.5 * u + 1.7 * nr))
				local kier = q.s.R * (str * cos(mach)) + q.s.F * (0.9 * sin(mach))
				barwa(x1.m, S.E(if u > 4.52 + 0.010 * m and u < FALA + 0.008 * m then ROZ1:Lerp(ROZ2, SERCE[m].Y + 0.5) else TECZA7[(m - 1) // 2 + 1]))
				daj(x1, true, x1.b * (0.66 * k * w), CFrame.fromMatrix(p + Y * (0.06 * k * sin(8 * u + 2 * nr)), kier.Unit, Y) * KAT(0, 0, 0.16))
			end
			-- światło za szybkami
			local bl = 0.30 * gladko(2.30, 2.90, u) * (1 - gladko(3.16, 3.38, u)) + (if u > TECZA_OD then 0.85 * exp(-3.4 * (u - TECZA_OD)) else 0)
			tarcza(lu, q.bark + c.patrz * (1.1 * k), c.patrz, k * (if u > TECZA_OD then 2.4 + 2.0 * wyjscie(clamp((u - TECZA_OD) / 0.4, 0, 1), 3) else 2.2), bl)
		end,
		f = function(i, q)
			local u, k, c = q.u, q.k, q.c
			if i == 1 then
				q.bark = 0.25 * (q.kosc("SkrzL").Position + q.kosc("SkrzP").Position + q.kosc("SkrzL2").Position + q.kosc("SkrzP2").Position) - q.s.F * (0.30 * k)
				q.skrz, q.skrzR = q.skrz or {}, q.skrzR or {}
				for s = 0, 1 do for nr = 1, 2 do q.skrz[s * 2 + nr], q.skrzR[s * 2 + nr] = skrzydlo(q, 1 - 2 * s, nr) end end
				local bije = 0
				for _, t0 in { 0.86, 1.18 } do if u > t0 then bije += exp(-9 * (u - t0)) * sin(15 * (u - t0)) end end
				local spada = trzaskP(u, 0.54)
				q.pocz = V3(1 + 0.18 * bije + 0.30 * spada, 1 - 0.06 * bije - 0.34 * spada, 0) * (0.86 * k)
				local drzy = gladko(1.40, 1.78, u)
				q.poczG = CF(q.p + Y * q.pocz.Y) * q.s.przod * CF(0, -q.pocz.Y, 0) * KAT(0, 0.25, 0.07 * sin(5.5 * u) * gladko(0.7, 1.0, u) + 0.10 * drzy * sin(46 * u)) * CF(0, q.pocz.Y, 0)
			end
			if i <= 18 then -- skorupa: szare klocki owijają motyla, a przy pęknięciu odlatują
				local f, h = TAU * i * 0.382, ((i - 0.5) / 18 * 2 - 1) * 0.86
				local r = PROFIL[clamp(floor((h + 1) * 6) + 1, 1, 12)]
				if u < PEKA then
					local e = clamp((u - 0.06 - 0.010 * i) / 0.34, 0, 1)
					if e <= 0 or u > 0.58 then return nil end
					local z = 1 - wyjscie(e, 2)
					return q.p + wokol(q, f + 5.5 * z) * (k * 0.86 * (r + 3.4 * z)) + Y * (0.86 * k * (1 + h) + 0.8 * k * z * los(i, 91)), k * 0.36 * min(1, e / 0.25), KAT(5 * z, f, 3 * z)
				end
				local e = u - PEKA
				local zyc = 0.80 + 0.35 * los(i, 92)
				if e > zyc then return nil end
				return q.p + wokol(q, f) * (k * (0.86 * r + (1.9 + 1.5 * los(i, 93)) * wyjscie(min(1, e / zyc), 2))) + Y * max(0.12 * k, k * (0.86 * (1 + h) + (2.6 + 2.2 * los(i, 94)) * e - 5.2 * e * e)), k * 0.40 * (1 - gladko(zyc - 0.3, zyc, e)), KAT(6 * e + i, f, 5 * e)
			elseif i <= 25 then -- rysa biegnie zygzakiem od dołu, a tuż przed pęknięciem rozchodzi się
				local j = i - 18
				local w = clamp((u - 1.44 - 0.036 * (j - 1)) / 0.05, 0, 1) * (if u < PEKA then 1 else 0)
				if w <= 0 then return nil end
				local a, b, r = RYSA_P[j], RYSA_P[j + 1], q.pocz
				local gr = k * (0.075 + 0.11 * gladko(1.62, 1.78, u))
				return pret(q.poczG * V3(a.X * r.X, a.Y * r.Y, a.Z * r.X), q.poczG * V3(mix(a.X, b.X, w) * r.X, mix(a.Y, b.Y, w) * r.Y, mix(a.Z, b.Z, w) * r.X), gr, c.patrz)
			elseif i <= 30 then -- biały promień z barwną krawędzią: ucieka do nieba, a przed szczytem wraca i uderza w skrzydła od tyłu
				local j = i - 25
				local wraca = clamp((u - 3.33) / 0.13, 0, 1)
				local w = if u < 3.0 then gladko(PEKA - 0.02, PEKA + 0.10, u) * (1 - gladko(2.20, 2.60, u)) elseif u > 3.33 then (0.7 + 1.1 * exp(-30 * (u - TECZA_OD) ^ 2)) * (1 - gladko(3.62, 3.98, u)) else 0
				if w <= 0.02 then return nil end
				local dol = if u < 3.0 then q.p + Y * (0.6 * k) else q.bark + Y * (mix(24, 0.3, wraca ^ 1.5) * k)
				local gr = k * w * (if j == 1 then 0.30 elseif j <= 3 then 0.13 else 0.07)
				local bok = k * w * ({ 0, -0.215, 0.215, -0.315, 0.315 })[j]
				local dl = k * (if u < 3.0 then 24 * gladko(PEKA - 0.02, PEKA + 0.10, u) else 24)
				return dol + Y * (0.5 * dl) + c.bok * bok + q.s.F * (if u < 3 then -0.9 * k else -0.25 * k), gr, q.s.przod, V3(1, dl / max(0.03, gr), 1)
			elseif i <= 58 then -- grzbiet fali kolorów
				local j = i - 30
				local e = (u - FALA) / 0.56
				if e <= 0 or e >= 1 then return nil end
				local f = pi * (((j - 1) % 14 + 0.5) / 14) * (if j <= 14 then 1 else -1)
				local b = k * 0.42 * min(1, e / 0.1) * (1 - e) ^ 0.5
				return q.p + wokol(q, f) * (k * mix(1.2, 14.2, wyjscie(e, 1.8))) + Y * (0.5 * b + 0.5 * k * sin(pi * min(1, 1.6 * e))), b, KAT(4 * e + j, f, 3 * e)
			end
			local j, s = (i - 59) // 2 + 1, (i - 59) % 2 -- iskierka z każdej szybki po obu stronach
			local e = (u - zapala(j)) / 0.42
			if e <= 0 or e >= 1 then return nil end
			local W, R = q.skrz[s * 2 + SZYBKI[j][2]], q.skrzR[s * 2 + SZYBKI[j][2]]
			return W * (SRODKI[j] * (R * (1 + 0.55 * wyjscie(e, 2)))) + q.s.F * (0.6 * k), 0.20 * k * (1 - e), c.os * KAT(0, 0, 0.8 + 2 * e)
		end }
end
-- DISCO FLAMINGO: świecący parkiet 7 × 7 rośnie pierścieniami spod nogi, za plecami zjeżdża z nieba kula z lusterek większa od niego, zza niej kręcą się snopy światła, po niebie i murawie suną zajączki, w takt wyskakują nutki;
-- w ciszy wszystko gaśnie oprócz jednego kafla i jednego reflektora, a w szczycie fala koloru idzie od środka po całym parkiecie. Kolory zmieniają się co pół sekundy
do
	local function okno(u, a, b, c, d) return gladko(a, b, u) * (1 - gladko(c, d, u)) end
	local DISCO7 = { RGB(255, 84, 184), RGB(255, 222, 60), RGB(70, 224, 255), RGB(176, 116, 255), RGB(140, 250, 90), RGB(255, 156, 60) }
	WZORY_AKTU.kulaDysko = function() -- trzynaście pasów po dwadzieścia cztery lusterka, każde w innym odcieniu
		local LUSTRA = { BIEL, BIEL, RGB(222, 230, 252), RGB(222, 230, 252), RGB(188, 198, 238), RGB(188, 198, 238), RGB(150, 158, 212), RGB(150, 158, 212), RGB(120, 122, 184), RGB(255, 168, 222), RGB(160, 236, 255), RGB(255, 238, 160) }
		local w, n, m = {}, 13, 24
		local function r(i) return sqrt(max(0, 1 - (-1 + (2 * i - 1) / n) ^ 2)) end
		for i = 1, n do
			local a, b = -1 + 2 * (i - 1) / n, -1 + 2 * i / n
			local c = mix(a, b, 0.12)
			for j = 1, m do
				local f, g = TAU * (j - 1) / m, TAU * j / m
				local h = mix(f, g, 0.10) -- fuga między lusterkami
				local function P(x, y, k) return V3(sin(x) * k, y, cos(x) * k) end
				local k = LUSTRA[1 + floor(#LUSTRA * los(i * 31 + j, 7) * 0.9999)]:Lerp(Color3.new(), 0.30 * (1 - i / n) ^ 1.5)
				table.insert(w, { P(h, c, r(i)), P(h, b, r(i)), P(g, b, r(i)), P(g, c, r(i)), 1, kol = S.E(k) })
				if i < n and j % 2 == 0 then
					for _, e in { { f - TAU / m, f }, { f, g } } do table.insert(w, { P(e[1], b, r(i)), P(e[1], b, r(i + 1)), P(e[2], b, r(i + 1)), P(e[2], b, r(i)), 1, kol = RGB(72, 66, 128) }) end
				end
			end
		end
		for i = 1, n do for j = 1, m do -- ciemny spód fug
			local f, g, a, b, k = TAU * (j - 1) / m, TAU * j / m, -1 + 2 * (i - 1) / n, -1 + 2 * i / n, 0.985 * r(i)
			table.insert(w, { V3(sin(f) * k, a, cos(f) * k), V3(sin(f) * k, b, cos(f) * k), V3(sin(g) * k, b, cos(g) * k), V3(sin(g) * k, a, cos(g) * k), 1, kol = RGB(72, 66, 128) })
		end end
		return siatka(w)
	end
	WZORY_AKTU.snop = function() -- snop światła: schodki coraz szersze i coraz bledsze, w dół od zera
		local w = {}
		for i = 0, 7 do
			local r = 0.02 + 0.13 * (i + 0.5) / 8
			table.insert(w, { V3(-r, -i / 8, 0), V3(r, -i / 8, 0), V3(r, -(i + 1) / 8, 0), V3(-r, -(i + 1) / 8, 0), 0.84 - 0.62 * i / 7 })
		end
		return siatka(w)
	end
	WZORY_AKTU.reflektor = function() -- stożek z reflektora: równo jasny aż do ziemi
		local w = {}
		for i = 0, 11 do
			local r = 0.10 + 0.34 * (i + 0.5) / 12
			table.insert(w, { V3(-r, -i / 12, 0), V3(r, -i / 12, 0), V3(r, -(i + 1) / 12, 0), V3(-r, -(i + 1) / 12, 0), 0.62 - 0.14 * i / 11 })
		end
		return siatka(w)
	end
	local NUTKA = { "...##..", "...###.", "...#.##", "...#..#", "...#...", ".###...", "####...", "####...", ".##...." }
	WZORY_AKTU.nutka = function()
		local w = {}
		sklejone(7, 9, function(x, y) return if string.sub(NUTKA[y], x, x) == "#" then 1 else nil end, function(x, y, x2, y2)
			pudelko(w, V3((x - 4.5) / 9, (4.5 - y2) / 9, -0.06), V3((x2 - 3.5) / 9, (5.5 - y) / 9, 0.06), 1)
		end)
		return siatka(w)
	end
	local SIATKI = { { "kulaDysko", BIEL, true }, { "luna", DISCO7[1], true } }
	for _ = 1, 8 do table.insert(SIATKI, { "snop", BIEL, true }) end
	table.insert(SIATKI, { "reflektor", RGB(255, 246, 220), true })
	for i = 1, 6 do table.insert(SIATKI, { "nutka", DISCO7[i]:Lerp(BIEL, 0.35), true }) end

	local DISCO, KUL, D = 3.50, 2.15, 0.80 -- szczyt, promień wielkiej kuli i odstęp kafli w wielkościach zwierzaka
	local ZAPAL, GASNIE = { [0] = 0.50, 0.75, 1.00, 1.25 }, { [0] = 4.66, 4.59, 4.52, 4.45 }
	local CIEMNY = RGB(58, 34, 98)
	local PIERSCIEN = { 1, 4, 3, 2, 6 } -- barwy pierścieni parkietu (numery z DISCO7), bez zieleni, bo ta ginie na murawie
	local NUTY = { { 1.52, -3.4 }, { 2.02, 3.5 }, { 2.52, -3.9 }, { 3.56, 3.3 }, { 3.70, -3.3 }, { 4.02, 4.1 } } -- kiedy wyskakują i po której stronie
	local function kafel(gx, gz, r, u) -- → numer barwy (0 ciemny, −1 biały) i ile jasności zostało od uderzenia
		local b = (u - 0.5) / 0.5
		local nr, gasnie = floor(b), 1 - 0.16 * (b % 1)
		if u < 1.50 then return PIERSCIEN[4 - r], gasnie
		elseif u < 2.50 then return (if (gx + gz) % 2 == 0 then (if nr == 2 then 1 else 2) elseif nr == 2 then 3 else 4), gasnie -- szachownica: różowo-niebieska, potem żółto-fioletowa
		elseif u < 3.00 then return (floor((math.atan2(gx, gz) / TAU + 0.5) * 5.999) + nr) % 6 + 1, gasnie -- wycinki dookoła piruetu
		elseif u < DISCO + 0.045 * r then return if r == 0 then -1 else 0, 1 end
		local e = u - DISCO - 0.045 * r
		if e < 0.09 then return -1, 1 end
		return PIERSCIEN[(r - floor(e / 0.5)) % 5 + 1], 1 - 0.14 * (e / 0.5 % 1)
	end
	-- 1 spód parkietu, 2–50 kafle, 51 linka, 52–75 zajączki w powietrzu, 76–83 na murawie, 84–113 konfetti, 114 i 115 błysk na okularach
	POPISY.flaming = { n = 115, siatki = SIATKI,
		jaka = function(i)
			if i == 1 then return RGB(34, 24, 60), false end
			if i == 51 then return RGB(206, 210, 230), true end
			if i > 113 then return BIEL, true end
			return (if i <= 50 then CIEMNY else DISCO7[i % 6 + 1]:Lerp(BIEL, if i <= 83 then 0.35 else 0)), true
		end,
		g = function(q, x)
			local u, k, c = q.u, q.k, q.c
			local function daj(m, jest, roz, cf)
				krycie(m.m, if jest then 0 else 1)
				if jest then m.m.Size, m.m.CFrame = roz, cf end
			end
			daj(x[1], q.kulR > 0.01, x[1].b * q.kulR, CF(q.kul) * q.s.przod * KAT(0, q.kat, 0))
			local cisza = okno(u, 2.96, 3.06, 3.47, DISCO)
			local sz = 1 - 0.68 * cisza
			barwa(x[1].m, Color3.new(sz, sz, sz))
			local bum = if u > DISCO then exp(-3.5 * (u - DISCO)) else 0
			local gra = okno(u, 1.36, 1.50, 2.94, 3.02) + okno(u, DISCO, DISCO + 0.06, 4.28, 4.48)
			tarcza(x[2], q.kul + c.patrz * (0.6 * k), c.patrz, 1.45 * q.kulR * (1 + 0.35 * bum), min(1, 0.30 * gra + 0.50 * bum))
			for j = 1, 8 do -- zza kuli: co drugi dłuższy, wolno się kręcą
				local z = x[2 + j]
				krycie(z.m, 1 - gra)
				if gra > 0.01 then
					local b = floor((max(u, 1.5) - 1.5) / 0.5)
					barwa(z.m, S.E(DISCO7[(j + b) % 4 + 1 + (j + b) // 4 % 2]))
					z.m.Size = z.b * V3((8 + 2 * bum) * k, (if j % 2 == 0 then 9.5 else 7.5) * k * (0.4 + 0.6 * gra), 1)
					z.m.CFrame = CFrame.fromMatrix(q.kul - q.s.F * (0.3 * k), q.s.R, Y) * KAT(0, 0, TAU * (j - 0.5) / 8 + 0.45 * u + (if u > DISCO then 0.5 * (1 - bum) else 0))
				end
			end
			local re = x[11] -- reflektor w ciszy
			krycie(re.m, 1 - cisza)
			if cisza > 0.01 then
				re.m.Size = re.b * V3(8.4 * k, 11 * k, 1)
				re.m.CFrame = CFrame.fromMatrix(q.sr + Y * (10.4 * k) - q.s.F * (5.6 * k), q.s.R, Y) -- za kulą, więc widać na nim jej cień
			end
			for i, d in NUTY do
				local e = (u - d[1]) / 1.0
				local w = if e > 0 and e < 1 then sprezyscie(min(1, e / 0.16)) * (1 - gladko(0.72, 1, e)) else 0
				daj(x[11 + i], w > 0.02, x[11 + i].b * (1.35 * k * w), CFrame.fromMatrix(q.sr + q.s.R * ((d[2] + 0.35 * sin(7 * e + i)) * k) - q.s.F * (0.8 * k) + Y * ((0.7 + 3.0 * wyjscie(max(0, min(1, e)), 1.6)) * k), q.s.R, Y) * KAT(0, 0.5 * sin(6 * e), 0.22 * sin(9 * e + i)))
			end
		end,
		f = function(i, q)
			local u, k, c = q.u, q.k, q.c
			if i == 1 then
				q.sr = V3(q.s.Q2.X, q.p.Y, q.s.Q2.Z) -- parkiet i kula stoją, tańczy tylko flaming
				q.stopa = if u > 1.5 and u < 2.5 then floor((q.p - q.sr):Dot(q.s.R) / (D * k) + 0.5) else 9
				-- kula zjeżdża na lince i odbija się na końcu, w szczycie puchnie, a potem maleje i wraca nad głowę
				local gora, wraca = q.sr + Y * (2.95 * k) - q.s.F * (3.1 * k), gladko(4.40, 4.74, u)
				gora += Y * (k * 9 * (1 - sprezyscie(clamp((u - 0.78) / 0.62, 0, 1))))
				q.kul = gora:Lerp(q.kosc("OgonOrbita").Position, wraca)
				q.kulR = if u < 0.72 or u > 4.74 then 0 else k * mix(KUL * (1 + (if u > DISCO then 0.10 * exp(-6 * (u - DISCO)) else 0)), 0.50, wraca)
				q.kat = 0.9 * min(u, 3) + 0.9 * max(0, u - DISCO) + (if u > DISCO then 1.2 * (1 - exp(-2.2 * (u - DISCO))) else 0)
				if u > 0.12 and u < 0.62 then -- jego własna kula wyskakuje w górę; w tym czasie nad głową jest schowana
					q.kul, q.kulR = q.kosc("OgonOrbita").Position + Y * (8.5 * k * wyjscie(clamp((u - 0.13) / 0.42, 0, 1), 1.5)), 0.46 * k
				end
				local r = 0.2
				for j = 0, 3 do r += gladko(ZAPAL[j], ZAPAL[j] + 0.12, u) * (1 - gladko(GASNIE[j], GASNIE[j] + 0.12, u)) end
				if r <= 0.25 then return nil end
				local b = (2 * r - 1.1) * D * k
				return q.sr + Y * 0.10, b, q.s.przod, V3(1, 0.16 / b, 1)
			elseif i <= 50 then
				local gx, gz = (i - 2) % 7 - 3, (i - 2) // 7 - 3
				local r = max(abs(gx), abs(gz))
				local w = sprezyscie(clamp((u - ZAPAL[r]) / 0.17, 0, 1)) * (1 - gladko(GASNIE[r], GASNIE[r] + 0.13, u))
				if w <= 0.02 then return nil end
				local nr, jas = kafel(gx, gz, r, u)
				if gz == 0 and gx == q.stopa then nr, jas = -1, 1 end -- kafel pod nogą
				local kol = if nr == 0 then CIEMNY elseif nr < 0 then BIEL else DISCO7[nr]
				local h = 0.09 * k * (1 + (if u > DISCO + 0.045 * r then 2.6 * exp(-9 * (u - DISCO - 0.045 * r)) else 1.2 * (jas - 0.84)))
				local b = 0.93 * D * k * min(1, w)
				return q.sr + q.s.R * (gx * D * k) + q.s.F * (gz * D * k) + Y * (0.08 + 0.5 * h * w), b, q.s.przod, V3(1, h * w / b, 1), S.E(kol:Lerp(Color3.new(), floor(8 * (1 - jas) + 0.5) / 8))
			elseif i == 51 then
				if q.kulR <= 0.01 or u < 0.70 or u > 4.44 then return nil end
				local p, b, o, f = pret(q.kul + Y * (0.9 * q.kulR), q.kul + Y * (16 * k), 0.10 * k, c.patrz)
				return p, b, o, f
			elseif i <= 83 then -- zajączki od kuli
				local j = i - 52
				local w = okno(u, 1.36, 1.52, 2.94, 3.04) + okno(u, DISCO, DISCO + 0.08, 4.30, 4.55)
				if w <= 0.02 then return nil end
				if j < 24 then
					local f = (TAU * (j / 24) + 0.9 * (j % 4) + 0.75 * q.kat) % TAU - pi -- tylko tylna połowa walca
					local z = clamp((1.75 - abs(f)) / 0.35, 0, 1)
					return q.sr + q.s.R * (7.6 * k * sin(f)) - q.s.F * ((2.4 + 3.4 * cos(f)) * k) + Y * ((1.1 + 1.5 * (j % 4) + 0.6 * los(j, 61)) * k), 0.46 * k * w * z, c.os, V3(1, 1, 0.12)
				end
				local f = TAU * (j - 24) / 8 + 0.5 * q.kat
				local p = q.sr + wokol(q, f) * ((3.9 + 1.5 * los(j, 62)) * k)
				return p + Y * 0.10, 0.66 * k * w, q.s.przod * KAT(0, -f, 0), V3(1, 0.10 / (0.66 * k), 0.8)
			end
			if i > 113 then -- okulary wskakują na miejsce: błysk z dwóch belek
				local w = garb(u, 3.52, 3.80)
				if w <= 0.02 then return nil end
				return q.kosc("OczyOkulary") * V3(-0.62 * k, 0.12 * k, -0.35 * k) + q.s.F * (0.2 * k), 0.16 * k * w, c.os * KAT(0, 0, 0.5 * (u - 3.52)), if i == 114 then V3(6.5, 1, 0.5) else V3(1, 6.5, 0.5)
			end
			local j = i - 83 -- konfetti zza kuli
			local e = (u - DISCO - 0.10 * los(j, 63)) / 1.25
			if e <= 0 or e >= 1 then return nil end
			local d = wokol(q, TAU * j * 0.382) * ((1.4 + 3.4 * los(j, 64)) * wyjscie(e, 2.2) * k)
			return q.sr + Y * (3.2 * k) - q.s.F * (0.8 * k) + d + Y * (k * (2.6 * los(j, 65) * sin(pi * min(1, 1.5 * e)) - 3.1 * e * e)), 0.24 * k * min(1, e / 0.08) * (1 - gladko(0.8, 1, e)), KAT(7 * e + j, 3 * j, 5 * e), V3(1, 0.2, 0.7)
		end }
end
-- CHRONO SLOTH: fala zatrzymanego czasu odciska na murawie wielką tarczę zegara z dwunastoma słupkami i dwiema wskazówkami. Grudy ziemi i piłka wiszą w powietrzu (zegar świata: Otwieranie, POPIS.leniwiec.czas), z głowy lecą Zzz;
-- wskazówki kręcą się wstecz i zapalają słupki, o dwunastej z tarczy strzelają kolumny światła i zębatki, a za pędzącym leniwcem ciągną się smugi
do
	local function okno(u, a, b, c, d) return gladko(a, b, u) * (1 - gladko(c, d, u)) end
	local GRANAT, ZLOT, JASNE, SZARY, TURKUS = RGB(34, 40, 92), RGB(255, 200, 58), RGB(255, 246, 216), RGB(120, 130, 182), RGB(72, 232, 214)
	WZORY_AKTU.cyferblat = function() -- płaska tarcza na murawę, promień 1
		local w, n = {}, 44
		sklejone(n, n, function(i, j)
			local x, z = (2 * i - 1) / n - 1, (2 * j - 1) / n - 1
			local d = max(abs(x), abs(z), 0.72 * (abs(x) + abs(z)))
			d = mix(d, sqrt(x * x + z * z), 0.75)
			if d > 0.985 then return nil end
			return if d > 0.93 then 1 elseif d > 0.885 then 2 elseif d > 0.60 and d < 0.645 then 3 elseif d < 0.30 then 2 else 4
		end, function(i, j, i2, j2, k)
			local a, b, c, d = 2 * (i - 1) / n - 1, 2 * i2 / n - 1, 2 * (j - 1) / n - 1, 2 * j2 / n - 1
			table.insert(w, { V3(a, 0, c), V3(a, 0, d), V3(b, 0, d), V3(b, 0, c), 1, kol = S.E(({ ZLOT, RGB(22, 26, 66), TURKUS, GRANAT })[k]) })
		end)
		return siatka(w)
	end
	WZORY_AKTU.wskazowka = function() -- leży na tarczy, od osi w stronę −Z, długa na 1
		local w = {}
		for _, d in { { 0.055, -0.16, 0.70 }, { 0.15, 0.62, 0.76 }, { 0.11, 0.76, 0.85 }, { 0.07, 0.85, 0.93 }, { 0.03, 0.93, 1.0 } } do pudelko(w, V3(-d[1], 0, -d[3]), V3(d[1], 0.09, -d[2]), 1) end
		return siatka(w)
	end
	local ZET = { "#####", "...##", "..##.", ".##..", "#####" }
	WZORY_AKTU.zet = function()
		local w = {}
		sklejone(5, 5, function(x, y) return if string.sub(ZET[y], x, x) == "#" then 1 else nil end, function(x, y, x2, y2) pudelko(w, V3((x - 3.5) / 5, (2.5 - y2) / 5, -0.10), V3((x2 - 2.5) / 5, (3.5 - y) / 5, 0.10), 1) end)
		return siatka(w)
	end
	local ZEB = { "...###...", ".#.###.#.", ".#######.", "###...###", "###...###", "###...###", ".#######.", ".#.###.#.", "...###..." }
	WZORY_AKTU.zebatka = function()
		local w = {}
		sklejone(9, 9, function(x, y) return if string.sub(ZEB[y], x, x) == "#" then 1 else nil end, function(x, y, x2, y2) pudelko(w, V3((x - 5.5) / 9, (4.5 - y2) / 9, -0.09), V3((x2 - 4.5) / 9, (5.5 - y) / 9, 0.09), 1) end)
		return siatka(w, GLADKI)
	end
	local SIATKI = { { "cyferblat", BIEL, true }, { "wskazowka", JASNE, true }, { "wskazowka", TURKUS, true }, { "pilka", BIEL }, { "krag", JASNE, true }, { "zet", JASNE, true }, { "zet", JASNE, true }, { "zet", JASNE, true } }
	for i = 1, 6 do table.insert(SIATKI, { "zebatka", if i % 3 == 0 then RGB(214, 120, 62) elseif i % 3 == 1 then ZLOT else RGB(206, 214, 232) }) end

	local STOI, COFA, BONG = 0.36, 2.40, 3.50
	local PROM = 2.95 -- słupki godzin, w wielkościach zwierzaka
	local MIN0, GODZ0 = -TAU / 6, TAU / 6 -- dziesięć po dziesiątej; dwunasta jest z przodu, a kąt rośnie wstecz (z przodu w prawo)
	local function wsk(u) -- kąt dużej i małej wskazówki
		if u < COFA then return MIN0, GODZ0 end
		local e = clamp((u - COFA) / 0.96, 0, 1) ^ 2.2
		if u < BONG then return mix(MIN0, 2 * TAU, e), mix(GODZ0, TAU, e) end
		local z = wyjscie(clamp((u - BONG) / 1.0, 0, 1), 2.5) -- pędzi do przodu
		return -3 * TAU * z, -TAU * 0.75 * z
	end
	local function wStrone(p, f, y, q) return CF(p + Y * y) * q.s.przod * KAT(0, -f, 0) end -- −Z wzoru patrzy wtedy w stronę wokol(q, f)
	-- 1–12 słupki, 13–21 kolumny światła, 22–47 grudy, 48–50 smugi za piłką, 51–56 smugi za leniwcem, 57–62 kreski dzwoniącego budzika
	POPISY.leniwiec = { n = 62, siatki = SIATKI,
		jaka = function(i)
			if i <= 12 then return SZARY, true elseif i <= 21 then return if i % 2 == 0 then JASNE else ZLOT, true elseif i <= 47 then return BIEL, false elseif i <= 50 or i > 56 then return JASNE, true end
			return ({ ZLOT, TURKUS, JASNE })[i % 3 + 1], true
		end,
		g = function(q, x)
			local u, k, s = q.u, q.k, q.s
			local function daj(m, jest, roz, cf)
				krycie(m.m, if jest then 0 else 1)
				if jest then m.m.Size, m.m.CFrame = roz, cf end
			end
			local bum = if u > BONG then exp(-4 * (u - BONG)) else 0
			local r = 3.35 * k * wyjscie(clamp((u - STOI - 0.02) / 0.30, 0, 1), 2.5) * (1 - gladko(4.66, 4.98, u)) * (1 + 0.07 * bum)
			daj(x[1], r > 0.05, V3(x[1].b.X * r, x[1].b.Y, x[1].b.Z * r), CF(q.sr + Y * 0.12) * s.przod)
			local ja = floor(20 * (0.78 + 0.22 * bum)) / 20
			barwa(x[1].m, Color3.new(ja, ja, ja))
			local w = sprezyscie(clamp((u - 0.62) / 0.16, 0, 1)) * (1 - gladko(4.60, 4.82, u))
			for i = 2, 3 do
				local d = (if i == 2 then 2.72 else 1.95) * k
				daj(x[i], w > 0.03, V3(x[i].b.X * 1.9 * k * w, x[i].b.Y * 1.5 * k, x[i].b.Z * d * w), wStrone(q.sr, if i == 2 then q.min else q.godz, (if i == 2 then 0.16 else 0.06) * k + 0.12, q))
			end
			-- piłka
			daj(x[4], q.pilR > 0.02, x[4].b * (2 * q.pilR), CF(q.pil) * KAT(0, q.pilO, 0) * KAT(0.4, 0, -0.9 * q.t))
			-- fala po murawie: przy zatrzymaniu i o dwunastej
			local e = if u < BONG then (u - STOI) / 0.34 else (u - BONG) / 0.42
			local z = if e > 0 and e < 1 then 1 - e ^ 3 else 0
			krycie(x[5].m, 1 - z)
			if z > 0.01 then
				barwa(x[5].m, S.E(if u < BONG then JASNE else ZLOT))
				local rr = k * mix(0.8, 11, wyjscie(e, 1.8))
				x[5].m.Size, x[5].m.CFrame = V3(x[5].b.X * rr, x[5].b.Y * 1.5, x[5].b.Z * rr), CF(q.sr + Y * 0.2) * s.przod
			end
			for i = 1, 3 do -- Zzz
				local z0 = clamp((u - 1.02 - 0.32 * (i - 1)) / 0.80, 0, 1)
				local kon = 1 - gladko(2.10, 2.16, u)
				local wz = sprezyscie(min(1, z0 / 0.25)) * kon
				daj(x[5 + i], z0 > 0 and wz > 0.03, x[5 + i].b * (k * (0.34 + 0.13 * i) * wz), CFrame.fromMatrix(q.glowa + s.R * (-(0.95 + 0.62 * (i - 1) + 0.25 * wyjscie(z0, 2) + 0.06 * sin(5 * u + i)) * k) + Y * ((0.35 + 0.42 * (i - 1) + 0.30 * wyjscie(z0, 2)) * k), s.R, Y) * KAT(0, 0, 0.14 * sin(3 * u + 2 * i)))
			end
			for i = 1, 6 do -- zębatki wylatują z tarczy
				local e1 = (u - BONG) / (0.95 + 0.25 * los(i, 71))
				local f = (0.29 + 0.42 * (i - 0.5) / 6) * TAU -- za plecami i na boki, nigdy przed pyszczkiem
				local m = x[8 + i]
				daj(m, e1 > 0 and e1 < 1, m.b * (k * (0.95 + 0.4 * los(i, 72)) * min(1, max(e1, 0) / 0.1) * (1 - gladko(0.75, 1, e1))), CF(q.sr + wokol(q, f) * (k * (1.5 + 3.2 * wyjscie(clamp(e1, 0, 1), 1.6))) + Y * (k * (0.3 + (2.4 + 2.2 * los(i, 73)) * 4 * e1 * (1 - e1)))) * s.przod * KAT(0.5 * sin(i), 1.2 * e1 + i, 0) * KAT(0, 0, 9 * e1))
			end
		end,
		f = function(i, q)
			local u, k, c, s = q.u, q.k, q.c, q.s
			if i == 1 then
				q.sr = V3(s.Q2.X, q.p.Y, s.Q2.Z)
				q.t = s.pop.czas(u)
				q.min, q.godz = wsk(u)
				q.glowa = q.kosc("Glowa").Position + Y * (0.9 * k)
				-- piłka: nadlatuje z lewej, zawisa nad ramieniem, cofa się, a po dwunastej leniwiec łapie ją w locie
				local e = min(1, q.t / STOI)
				q.pil = q.sr + s.R * (mix(-10, 2.55, e) * k) + Y * ((1.4 + 2.35 * sin(0.5 * pi * e)) * k) - s.F * (0.7 * k)
				q.pilR = if q.t <= 0.01 then 0 else 0.46 * k
				q.pilO = 0
				if u > BONG then
					local w2 = clamp((u - 3.72) / 0.17, 0, 1)
					local lapa = q.kosc("RekaL") * V3(-0.18 * k, 0.05 * k, -1.02 * k) + Y * (0.40 * k)
					q.pil = (q.sr + s.R * (mix(-11, -3.0, w2) * k) + Y * (2.2 * k)):Lerp(lapa, gladko(0.60, 1, w2))
					q.pilO = 13 * (u - BONG)
					q.pilR = if u < 3.72 then 0 else 0.46 * k * (1 - gladko(4.84, 5.06, u))
				end
			end
			if i <= 12 then -- słupki godzin: wyrastają za falą, zapalają się, gdy mija je duża wskazówka
				local f = -TAU * (i - 1) / 12
				local w = sprezyscie(clamp((u - 0.44 - 0.022 * (i - 1)) / 0.20, 0, 1)) * (1 - gladko(4.60 + 0.02 * i, 4.76 + 0.02 * i, u))
				if w <= 0.02 then return nil end
				local mija = (f - MIN0) % TAU
				local ile = q.min - MIN0 - mija
				local jest = u >= BONG or u > COFA and ile > 0
				local gl = i % 3 == 1
				local b = k * (if gl then 0.62 else 0.42)
				local wy = (if i == 1 then 0.55 elseif gl then 0.95 else 0.80) * (1 + (if u > BONG then 0.8 * exp(-7 * (u - BONG)) elseif jest then 0.35 * exp(-2.2 * ile) else 0))
				return q.sr + wokol(q, f) * (PROM * k) + Y * (0.5 * b * wy * w), b, s.przod * KAT(0, -f, 0), V3(1, wy * w, 0.8), S.E(if jest then (if gl then JASNE else ZLOT) else SZARY)
			elseif i <= 21 then -- kolumny światła ze słupków po bokach i z tyłu
				local nr = i - 13 + 3 -- 3–11: bez trzech z przodu, żeby nie zasłoniły pyszczka
				local e = (u - BONG - 0.018 * abs(nr - 7)) / 0.62
				if e <= 0 or e >= 1 then return nil end
				local a = q.sr + wokol(q, -TAU * (nr - 1) / 12) * (PROM * k)
				local p, b, o, z = pret(a + Y * (0.2 * k), a + Y * (k * (0.3 + 7.5 * wyjscie(e, 3))), k * 0.40 * (1 - e) ^ 0.7, c.patrz)
				return p, b, o, z
			elseif i <= 47 then -- grudy ziemi
				local j = i - 21
				local e = q.t / (0.92 + 0.16 * los(j, 74))
				if e <= 0.02 or e >= 1 then return nil end
				local f = mix(0.62, TAU - 0.62, (j - 0.5) / 26) + 0.12 * (los(j, 75) - 0.5) -- nie przed pyszczkiem
				local kr = (ODL[s.strefa] or ODL.trawa).c
				local y = 4 * e * (1 - e)
				return q.sr + wokol(q, f) * (k * (1.45 + (1.6 + 2.2 * los(j, 76)) * e)) + Y * (k * (0.15 + (1.2 + 1.7 * los(j, 77)) * y)), k * (0.28 + 0.26 * los(j, 78)) * min(1, e / 0.12) * (1 - gladko(0.86, 1, e)), KAT(4 * e + j, 2 * j, 3 * e), nil, if j % 4 == 0 then s.pylN else kr[j % #kr + 1]
			elseif i <= 50 then -- kreski za piłką
				local j = i - 47
				if u >= BONG or q.pilR <= 0.02 or q.t < 0.06 then return nil end
				local a = q.pil + Y * ((j - 2) * 0.32 * k) - s.R * (0.62 * k)
				return pret(a, a - s.R * ((if j == 2 then 2.2 else 1.4) * k) - Y * (0.12 * k), 0.09 * k, c.patrz)
			end
			if i > 56 then
				local w = okno(u, 2.11, 2.14, 2.36, 2.44) * (0.75 + 0.25 * sin(62 * u))
				if w <= 0.02 then return nil end
				local f = ({ 1.05, 1.57, 2.05, -1.05, -1.57, -2.05 })[i - 56]
				local d = c.bok * sin(f) + c.gora * cos(f)
				local a = q.p + Y * (1.55 * k)
				return pret(a + d * (1.95 * k), a + d * ((2.05 + 0.75 * w) * k), 0.21 * k, c.patrz)
			end
			local j = i - 50 -- smugi za pędzącym leniwcem
			if u < 3.76 or u > 4.42 then return nil end
			local y = Y * ((0.45 + 0.60 * (j - 1)) * k) - s.F * (0.4 * k)
			local a, b = q.trop(u - 0.015), q.trop(max(3.7, u - 0.15 - 0.025 * (j % 3)))
			a, b = V3(a.X, q.p.Y, a.Z), V3(b.X, q.p.Y, b.Z)
			if (a - b).Magnitude < 0.25 * k then return nil end
			return pret(a + y, b + y, 0.30 * k * min(1, (a - b).Magnitude / k), c.patrz)
		end }
end
---------------------------------------------------------------- bohaterowie filmu (Otwieranie, POPIS.dwojka, dama, jedynka i dziewiatka)
do
	local function okno(u, a, b, c, d) return gladko(a, b, u) * (1 - gladko(c, d, u)) end
	-- PISMO z kostek w ciemnym obrysie: jedna kostka to 1 / KP wzoru, środek napisu w zerze, przodem w +Z. Barwę liter daje część.
	local KP, OBRYS = 16, RGB(44, 22, 74)
	local PISMO = {
		P = { "####.", "#...#", "#...#", "####.", "#....", "#....", "#...." }, O = { ".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###." }, W = { "#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#" },
		E = { "#####", "#....", "#....", "####.", "#....", "#....", "#####" }, R = { "####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#" }, H = { "#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#" }, ["!"] = { "#", "#", "#", "#", "#", ".", "#" },
		["2"] = { ".####.", "######", "##..##", "...###", "..###.", ".###..", "######", "######" }, x = { "##..##", "######", ".####.", ".####.", "######", "##..##" }, -- te dwa są grubsze, bo na końcu urosną
	}
	local function napis(tekst, pelny) -- pelny: obrys wypełnia też wcięcia, więc między × a 2 nie prześwituje boisko
		return function()
			local pali, szer, wys = {}, 0, 0
			for i = 1, #tekst do
				local g = PISMO[string.sub(tekst, i, i)]
				if i > 1 then szer += 1 end
				for y, r in g do
					for x = 1, #r do if string.sub(r, x, x) == "#" then pali[y * 256 + szer + x] = true end end
				end
				szer += #g[1]
				wys = max(wys, #g)
			end
			local w = {}
			local function rys(z0, z1, gr, kolor)
				sklejone(szer, wys, function(x, y) return if pali[y * 256 + x] then 1 else nil end, function(x, y, x2, y2)
					pudelko(w, V3(x - 1 - szer / 2 - gr, wys / 2 - y2 - gr, z0) / KP, V3(x2 - szer / 2 + gr, wys / 2 + 1 - y + gr, z1) / KP, 1, kolor)
				end)
			end
			rys(-0.2, 0.8, 0)
			if pelny then
				for x = 1, szer do
					local gora, dol
					for y = 1, wys do if pali[y * 256 + x] then gora, dol = gora or y, y end end
					for y = gora or 1, dol or 0 do pali[y * 256 + x] = true end
				end
			end
			rys(-1.1, -0.1, 0.62, S.E(OBRYS))
			return siatka(w)
		end
	end
	WZORY_AKTU.napisPOWER, WZORY_AKTU.napisRazy, WZORY_AKTU.napis2, WZORY_AKTU.napisOH, WZORY_AKTU.napisHO = napis("POWER"), napis("x", true), napis("2", true), napis("OH"), napis("HO")
	WZORY_AKTU.napisHOw = napis("HO!")
	WZORY_AKTU.ksiezyc = function() -- pełna tarcza ze schodkowym brzegiem, przodem w +Z, promień 1
		local w, n = {}, 24
		sklejone(n, n, function(x, y) return if (x - 0.5 - n / 2) ^ 2 + (y - 0.5 - n / 2) ^ 2 <= (n / 2) ^ 2 then 1 else nil end, function(x, y, x2, y2)
			pudelko(w, V3((x - 1) * 2 / n - 1, 1 - y2 * 2 / n, -0.02), V3(x2 * 2 / n - 1, 1 - (y - 1) * 2 / n, 0.02), 1)
		end)
		return siatka(w)
	end
	local function daj(m, jest, roz, cf)
		krycie(m.m, if jest then 0 else 1)
		if jest then m.m.Size, m.m.CFrame = roz, cf end
	end

	-- TWO THE PENGUIN: kapsuła jest pusta (parę płatków śniegu), pada śnieg, w miejscu kapsuły zostaje mała piłka. Za pingwinem zostają ślady łapek. Tabliczka POWER 2 stoi nad piłką, a × czeka pod czapą śniegu
	local ZIEM, KROKI, POF, TABL, TRZASK, SYPIE, PING, RAZEM = { 0.62, 1.15 }, 10, 2.45, 2.80, 3.10, 3.30, 3.56, 3.90
	local CZERWIEN, ZLOTY, JASNY, SNIEG = RGB(226, 40, 58), RGB(255, 210, 56), RGB(255, 238, 150), RGB(212, 228, 255)
	local CZAPA = { { 12.3, 0.2, 6.4 }, { 10.6, 2.6, 5.0 }, { 14.0, 2.9, 5.2 }, { 10.4, -2.0, 4.6 }, { 14.2, -2.2, 4.4 }, { 12.2, 4.9, 4.6 }, { 17.2, 4.4, 3.8 }, { 20.2, 4.6, 2.8 } } -- { w prawo, w górę: w kostkach pisma od środka tabliczki, bok }
	local SIATKI = { { "pilka", BIEL }, { "napisPOWER", BIEL, true }, { "napisRazy", ZLOTY, true }, { "napis2", CZERWIEN, true }, { "krag", ZLOTY, true }, { "luna", ZLOTY, true } }
	for i = 1, 10 do table.insert(SIATKI, { "promien", if i % 2 == 0 then ZLOTY else JASNY, true }) end
	local KONF2 = { ZLOTY, RGB(240, 44, 60), JASNY, BIEL, ZLOTY, RGB(255, 120, 110) }
	-- 1–26 śnieg, 27–36 ślady, 37–44 czapa, 45–50 płatki z pustej miski, 51–58 iskry spod ×, 59–88 konfetti
	POPISY.dwojka = { n = 88, siatki = SIATKI,
		jaka = function(i)
			if i > 58 then return KONF2[i % #KONF2 + 1], false elseif i > 50 then return JASNY, true end
			return if i % 3 == 0 then SNIEG else BIEL, false
		end,
		g = function(q, x)
			local u, k, s, c = q.u, q.k, q.s, q.c
			local kon, e = 1 - gladko(5.20, 5.42, u), u - RAZEM
			daj(x[1], q.pilR * kon > 0.02, x[1].b * (2 * q.pilR * kon), CF(q.pil) * CFrame.fromAxisAngle(s.F, q.pilO) * KAT(0.5, 0.3, 0))
			local w, px = sprezyscie(clamp((u - TABL) / 0.22, 0, 1)), q.px * kon
			local function litery(m, wx, b, sk, kat) -- wx: w kostkach pisma od środka tabliczki
				daj(m, sk > 0.03, m.b * (KP * b * sk), CFrame.fromMatrix(q.tab + s.R * (wx * b), s.R, Y) * KAT(0, 0.16 * sin(2.4 * max(0, e)), kat or 0))
			end
			litery(x[2], -8, px, w * (1 - gladko(RAZEM - 0.04, RAZEM + 0.08, u)))
			local wr = if u > PING then sprezyscie(clamp((u - PING) / 0.16, 0, 1)) * (1 + 0.55 * exp(-9 * (u - PING))) else 0
			local bije = if e > 0 then 1 + 0.10 * exp(-5 * e) + 0.035 * sin(9 * e) else 1
			litery(x[3], mix(12.5, -3.6, q.zoom), px, wr * bije, if e < 0 then 0.9 * exp(-7 * max(0, u - PING)) else 0)
			litery(x[4], mix(19.5, 3.6, q.zoom), px, w * bije)
			barwa(x[4].m, S.E(if e < 0 then CZERWIEN else ZLOTY))
			-- szczyt: fala po ziemi, poświata i promienie za ×2
			local z = if e > 0 and e < 0.7 then 1 - (e / 0.7) ^ 3 else 0
			krycie(x[5].m, 1 - z)
			if z > 0.01 then lezy(x[5], q.C, s.y + 0.16, k * mix(0.6, 8, wyjscie(e / 0.7, 2.2))) end
			local sw = if e > 0 then wyjscie(min(1, e / 0.22), 3) * (1 - 0.35 * gladko(0.3, 1.2, e)) * kon else 0
			tarcza(x[6], q.tab + c.patrz * (1.3 * k), c.patrz, 2.5 * k * max(0.05, sw), 0.62 * sw)
			for i = 1, 10 do
				local m = x[6 + i]
				krycie(m.m, if sw > 0.04 then 0 else 1)
				if sw <= 0.04 then continue end
				local f = TAU * i / 10 + 0.5 * e
				local d = c.bok * cos(f) + c.gora * sin(f)
				m.m.Size = V3(m.b.X * 0.085 * k * sw, m.b.Y * 0.085 * k * sw, m.b.Z * (if i % 2 == 0 then 3.4 else 2.7) * k * sw * (1 + 0.5 * exp(-6 * e)))
				m.m.CFrame = CFrame.lookAlong(q.tab + c.patrz * (1.1 * k) + d * (0.5 * k), d)
			end
		end,
		f = function(i, q)
			local u, k, s = q.u, q.k, q.s
			if i == 1 then
				q.C = V3(s.C.X, s.y, s.C.Z)
				local r, e = 0.5 * k, clamp((u - POF) / 0.75, 0, 1)
				local dal = 0.62 * k * wyjscie(e, 2) -- pół studa
				q.pilR = if u > 1.72 then r * sprezyscie(clamp((u - 1.72) / 0.16, 0, 1)) else 0
				q.pil = q.C - s.R * dal + s.F * (0.8 * k * wyjscie(clamp((u - 3.90) / 0.34, 0, 1), 2)) + Y * (r + k * (0.55 * luk(u, 1.72, 1.98) + 0.15 * luk(u, 1.98, 2.12) + 0.30 * luk(u, 3.90, 4.24) + 0.10 * luk(u, 4.24, 4.42))) -- w szczycie odskakuje do widza, żeby nie stać przed ×2
				q.pilO = dal / r
				q.zoom = if u < RAZEM then 0 else sprezyscie(clamp((u - RAZEM) / 0.24, 0, 1))
				q.px = k * mix(0.086, 0.236, q.zoom) * (1 - 0.14 * gladko(3.66, 3.88, u) * (1 - gladko(RAZEM, RAZEM + 0.04, u))) -- bok kostki pisma; tuż przed szczytem kurczy się
				local drzy = okno(u, TRZASK, TRZASK + 0.02, SYPIE - 0.06, SYPIE) + 0.7 * gladko(3.66, 3.88, u) * (1 - gladko(RAZEM, RAZEM + 0.03, u))
				q.tab0 = q.C + s.R * (0.12 * k) + Y * (2.42 * k) - s.F * (0.4 * k)
				q.tab = (q.C + s.R * (0.12 * k) + Y * (k * (2.42 + 0.5 * (1 - gladko(TABL, TABL + 0.16, u)) * -1)) - s.F * (0.4 * k)):Lerp(q.C - s.R * (0.05 * k) + Y * (2.16 * k) - s.F * (0.5 * k), q.zoom) + s.R * (0.035 * k * drzy * sin(88 * u)) + Y * (0.03 * k * sin(4.5 * u))
			end
			if i <= 26 then -- śnieg pada przez całą ciszę, w szczycie płatki robią się złote i lecą od ×2 na boki
				local e = u - RAZEM
				local a1, a2, a3 = los(i, 81), los(i, 82), los(i, 83)
				local y = (a1 * 6 - (0.95 + 0.35 * a2) * min(u, RAZEM) - 0.35 * max(0, e)) % 6
				local p = q.C + s.R * (((i * 0.618 % 1) * 11 - 5 + 0.18 * sin(1.8 * u + i)) * k) + s.F * ((a3 * 7.4 - 4.6) * k) + Y * (y * k)
				if e > 0 then p += (p - q.tab).Unit * (0.9 * k * wyjscie(min(1, e / 0.5), 3)) end
				return p, k * (0.075 + 0.055 * a2) * gladko(0.02, 0.35, u) * (1 - gladko(5.5, 6, y)) * (1 + (if e > 0 then 0.7 * exp(-3 * e) else 0)), KAT(u + i, 1.3 * u + 2 * i, 0), nil, if e > 0.02 then (if i % 2 == 0 then ZLOTY else JASNY) else (if i % 3 == 0 then SNIEG else BIEL)
			elseif i <= 36 then -- ślady: po jednym na krok, raz z lewej, raz z prawej
				local n = i - 26
				local t0 = ZIEM[1] + ZIEM[2] * n / KROKI
				local w = gladko(t0 - 0.02, t0 + 0.04, u) * (1 - gladko(RAZEM + 0.03 * n, RAZEM + 0.03 * n + 0.2, u))
				if w <= 0.02 or n == KROKI then return nil end
				local x = 1 - n / KROKI
				return s.Q2 + s.R * ((0.9 * x + (if n % 2 == 0 then 0.17 else -0.17)) * k) - s.F * (8.2 * x * k) + Y * 0.05, 0.25 * k * w, s.przod, V3(1, 0.16, 1.25)
			elseif i <= 44 then -- czapa śniegu na ×: pęka, zjeżdża i spada w 0,45 s; ostatnia grudka ląduje pingwinowi na głowie
				local d = CZAPA[i - 36]
				local w = sprezyscie(clamp((u - TABL - 0.03) / 0.22, 0, 1))
				if w <= 0.02 then return nil end
				local b, tab = if u < SYPIE then q.px / k else 0.086, if u < SYPIE then q.tab else q.tab0 -- co już spada, nie rośnie razem z tabliczką
				local rozsun = 0.7 * gladko(TRZASK, TRZASK + 0.05, u) + 0.8 * gladko(TRZASK + 0.10, TRZASK + 0.16, u)
				local p = tab + s.R * ((d[1] + (d[1] - 12.4) * 0.10 * rozsun) * b * k) + Y * ((d[2] + 0.10 * rozsun * d[2]) * b * k) + s.F * (0.9 * b * k)
				local bok, obr = d[3] * b * k * w, s.przod * KAT(0, 0, 0.12 * (los(i, 84) - 0.5) + 0.10 * rozsun * (if i % 2 == 0 then 1 else -1))
				local e = u - SYPIE - 0.016 * (i - 37)
				if e <= 0 then return p, bok, obr end
				if i == 44 and s.pet then -- na głowę, a przy podskoku spada
					local z = clamp(e / 0.36, 0, 1)
					local gl = q.kosc("Glowa") * V3(0.10 * k, 0.86 * k, -0.02 * k)
					local zlot = clamp((u - 4.24) / 0.5, 0, 1)
					return p:Lerp(gl, z) + Y * (0.5 * k * 4 * z * (1 - z)) + s.R * (1.1 * k * zlot) + Y * (k * (1.5 * zlot - 3.4 * zlot * zlot)), mix(bok, 0.34 * k, z) * (1 - gladko(0.75, 1, zlot)), obr * KAT(3 * zlot, 0, -4 * zlot), V3(1, mix(1, 0.62, z), 1)
				end
				local zi = p.Y - s.y
				local spad = min(zi - 0.25 * bok, 10.5 * k * e * e)
				local lezyE = max(0, e - sqrt((zi - 0.25 * bok) / (10.5 * k)))
				local na = min(1, lezyE / 0.08)
				return p + s.R * ((d[1] - 12.4) * 0.030 * k * min(1, e / 0.4)) + s.F * (k * (0.25 + 0.5 * los(i, 85)) * min(1, e / 0.4)) - Y * spad, bok * (1 + 0.15 * na) * (1 - gladko(0.35, 0.80, lezyE)), obr * KAT(1.6 * min(e, 0.45), 0, 1.2 * min(e, 0.45) * (if i % 2 == 0 then 1 else -1)), V3(1, 1 - 0.55 * na, 1)
			elseif i <= 50 then -- z miski wylatuje tylko parę płatków
				local j = i - 44
				local e = (u - 0.05 * j) / 1.1
				if e <= 0 or e >= 1 then return nil end
				local f = TAU * j / 6
				return q.C + (s.R * cos(f) + s.F * sin(f)) * (0.35 + 0.9 * wyjscie(e, 2)) + Y * (1.2 + 1.9 * wyjscie(e, 2) - 1.2 * e * e), 0.17 * min(1, e / 0.1) * (1 - gladko(0.6, 1, e)), KAT(3 * e + j, 2 * e, j)
			elseif i <= 58 then -- „ping!”
				local e = (u - PING) / 0.36
				if e <= 0 or e >= 1 then return nil end
				local f = TAU * (i - 0.5) / 8
				return q.tab + s.R * (12.5 * q.px) + s.F * (0.25 * k) + (s.R * cos(f) + Y * sin(f)) * (k * (0.35 + 0.75 * wyjscie(e, 2.4))), 0.16 * k * (1 - e) ^ 0.8, q.c.os * KAT(0, 0, 0.8)
			end
			local j = i - 58 -- konfetti zza ×2
			local e = (u - RAZEM - 0.05 * los(j, 86)) / 1.30
			if e <= 0 or e >= 1 then return nil end
			local d = (s.R * cos(TAU * j * 0.382) + s.F * (0.5 * sin(TAU * j * 0.382))) * ((1.4 + 3.0 * los(j, 87)) * wyjscie(e, 2.4) * k)
			return q.tab + d + Y * (k * ((1.4 + 1.9 * los(j, 88)) * sin(pi * min(1, 1.5 * e)) - 2.9 * e * e)), 0.19 * k * min(1, e / 0.07) * (1 - gladko(0.8, 1, e)), KAT(7 * e + j, 3 * j, 5 * e), V3(1, 0.22, 0.75)
		end }

	-- LADY EIGHT: zza niej wschodzi ciemnoróżowy księżyc, na którym widać czarną sylwetkę z rogami kokardy, a w ciemności świecą oczy. Od BACH: trzy reflektory z góry, kręgi na scenie, za rękawicami pawi ogon z promieni, litery „OH HO HO HO!” i konfetti;
	-- osiem największych kawałków wpada po kolei w rękawice (ta sama kolejność co gest `lap`: Zwierzaki/Sekrety)
	local OCZY, CO, DUZE, BACH, HOHO, LAP = 0.98, 0.14, 1.84, 2.20, 2.95, 3.90
	local ROZOWY, ROZ2, FIOLET, BLADY = RGB(255, 70, 176), RGB(255, 150, 214), RGB(150, 84, 255), RGB(255, 226, 246)
	local SYL = { { 0, "napisOH", -2.35, 2.35 }, { 0.33, "napisHO", 2.35, 2.45 }, { 0.53, "napisHO", -2.75, 3.50 }, { 0.73, "napisHOw", 2.80, 3.60 } } -- kiedy, co, gdzie (w prawo, w górę): raz z jednej, raz z drugiej strony; te same chwile co Sekrety.SYLABY
	local SIATKI2 = { { "luna", ROZOWY, true }, { "reflektor", BLADY, true }, { "reflektor", ROZOWY, true }, { "reflektor", FIOLET, true }, { "krag", ROZOWY, true }, { "krag", FIOLET, true } }
	for i = 1, 8 do table.insert(SIATKI2, { "promien", ({ ROZOWY, FIOLET, ZLOTY, ROZ2 })[if i <= 4 then i else 9 - i], true }) end -- symetrycznie, od dołu do góry
	for i, d in SYL do table.insert(SIATKI2, { d[2], if i % 2 == 1 then ROZ2 else BLADY, true }) end
	table.insert(SIATKI2, { "ksiezyc", RGB(255, 84, 204), true }) -- jasny, bo w ciemności świata zostaje z niego ciemny róż
	local PIORA = { -1.88, -1.32, -0.83, -0.32, 0.32, 0.83, 1.32, 1.88 } -- kąty od pionu, takie jak rękawice w pozie `wachlarz`
	local KONF3 = { ROZOWY, ZLOTY, FIOLET, BIEL, RGB(70, 224, 255), ROZ2, RGB(255, 226, 90) }
	local DLONIE = { { "L", 1, -0.03, 0.40, -0.10 }, { "P", 1, 0.03, 0.40, -0.10 }, { "L", 2, -0.33, 0.14, -0.10 }, { "P", 2, 0.33, 0.14, -0.10 }, { "L", 3, 0.02, -0.36, -0.22 }, { "P", 3, -0.02, -0.36, -0.22 }, { "L", 4, -0.13, -0.36, -0.02 }, { "P", 4, 0.13, -0.36, -0.02 } } -- środek dłoni od nadgarstka
	-- 1–8 oczy w ciemności, 9–20 mrok z kapsuły, 21–32 pierścień przy BACH, 33–40 kawałki, które złapie, 41–100 deszcz konfetti
	POPISY.dama = { n = 100, siatki = SIATKI2,
		jaka = function(i)
			if i <= 8 then return if i <= 6 then RGB(255, 186, 238) else RGB(255, 90, 200), true elseif i <= 20 then return if i % 2 == 0 then RGB(44, 18, 74) else RGB(72, 28, 112), false elseif i <= 32 then return if i % 2 == 0 then ROZOWY else BLADY, true end
			return KONF3[i % #KONF3 + 1], false
		end,
		g = function(q, x)
			local u, k, s, c = q.u, q.k, q.s, q.c
			local kon = 1 - gladko(4.95, 5.28, u)
			local e = u - BACH
			local wsch = gladko(0.34, 0.86, u)
			if s.pet and s.petCien ~= (e < 0) then -- do BACH jest czarną sylwetką; barwa części działa tylko bez obrazka spoin
				s.petCien = e < 0
				s.petObr = s.petObr or {}
				for i, m in s.pet.m do
					local o = s.petObr[i] or { m.TextureID, m.Color }
					s.petObr[i] = o
					m.TextureID, m.Color = if e < 0 then "" else o[1], if e < 0 then RGB(20, 8, 34) else o[2]
				end
			end
			daj(x[19], e < 0 and wsch > 0.03, x[19].b * (k * (2.5 * wsch + 0.02 * sin(9 * u))), CFrame.lookAlong(q.sr + Y * (mix(0.9, 3.1, wsch) * k) + c.patrz * (1.9 * k), c.patrz))
			tarcza(x[1], q.sr + Y * (2.5 * k) + c.patrz * (1.9 * k), c.patrz, k * (2.9 + 0.5 * exp(-5 * max(0, e))), if e < 0 then 0 else (0.34 + 0.40 * exp(-6 * e)) * kon)
			local w = if e > 0 then wyjscie(min(1, e / 0.10), 2) * kon else 0
			for i = 1, 3 do -- reflektory: źródło jest ponad kadrem
				local m = x[1 + i]
				krycie(m.m, 1 - w)
				if w <= 0.01 then continue end
				local str = if i == 1 then 0 elseif i == 2 then -1 else 1
				m.m.Size = m.b * V3((if i == 1 then 7.6 else 5.2) * k * (0.6 + 0.4 * w), 10.4 * k, 1)
				m.m.CFrame = CFrame.fromMatrix(q.sr + s.R * (4.9 * k * str) + Y * (9.6 * k) - s.F * ((1.5 + 0.2 * i) * k), s.R, Y) * KAT(0, 0, -str * (0.47 + 0.05 * sin(2.2 * e + i)))
			end
			for i = 1, 2 do
				local r = (if i == 1 then 2.15 else 2.75) * k * sprezyscie(clamp((e - 0.05 * i) / 0.25, 0, 1)) * (1 + 0.03 * sin(6 * u + 2 * i))
				krycie(x[4 + i].m, if e > 0.05 * i then 1 - 0.9 * kon else 1)
				if e > 0.05 * i then lezy(x[4 + i], q.sr, s.y + 0.12 + 0.03 * i, max(0.05, r)) end
			end
			for i = 1, 8 do -- pawi ogon: promienie rozkładają się razem z rękawicami, od środka na boki
				local m, a = x[6 + i], PIORA[i]
				local z = sprezyscie(clamp((e - 0.03 - 0.05 * abs(a)) / 0.30, 0, 1)) * kon
				krycie(m.m, if z > 0.04 then 0 else 1)
				if z <= 0.04 then continue end
				a = a * min(1.05, z) + 0.05 * sin(5 * u - abs(a))
				local d = s.R * sin(a) + Y * cos(a)
				m.m.Size = V3(m.b.X * 0.20 * k * z, m.b.Y * 0.05 * k, m.b.Z * 2.75 * k * z)
				m.m.CFrame = CFrame.lookAlong(q.pas + d * (0.9 * k) - s.F * (0.75 * k), d, s.F)
			end
			for i, d in SYL do
				local z = u - HOHO - d[1]
				local sk = if z > 0 then sprezyscie(min(1, z / 0.13)) * (1 - gladko(0.62, 0.84, z)) else 0
				local m = x[14 + i]
				daj(m, sk > 0.03, m.b * (KP * 0.115 * k * sk * (if i == 4 then 1.15 else 1)), CFrame.fromMatrix(q.sr + s.R * ((d[3] + 0.18 * z) * k) + Y * ((d[4] + 0.15 * z) * k) + s.F * (0.9 * k), s.R, Y) * KAT(0, 0, (if i % 2 == 0 then -0.10 else 0.08) + 0.10 * sin(16 * z) * exp(-4 * max(0, z))))
			end
		end,
		f = function(i, q)
			local u, k, s = q.u, q.k, q.s
			if i == 1 then
				q.sr = V3(s.Q2.X, s.y, s.Q2.Z)
				q.pas = q.p + Y * (q.h + 1.75 * k)
			end
			if i <= 8 then -- oczy: w ciemności mają świecić, od BACH widać zwykłe
				if not s.pet then return nil end
				local t0 = if i <= 6 then OCZY + CO * (i - 1) else DUZE
				local w = sprezyscie(clamp((u - t0) / 0.10, 0, 1)) * (1 - gladko(BACH - 0.02, BACH + 0.06, u))
				if w <= 0.03 then return nil end
				w *= 1 + 0.7 * exp(-14 * (u - t0))
				if i <= 6 then return q.kosc("OczyM" .. i).Position + s.F * (0.05 * k), 0.17 * k * w, s.przod, V3(1, 1, 0.4) end
				local str = if i == 7 then 1 else -1
				return q.kosc("Oczy") * V3(0.33 * k * str, 0, -0.22 * k), 0.13 * k * w, s.przod * KAT(0, 0, -0.30 * str), V3(2.9, 1, 0.5)
			elseif i <= 20 then -- z otwartej kapsuły wylewa się mrok
				local j = i - 8
				local e = (u - 0.025 * j) / 0.75
				if e <= 0 or e >= 1 then return nil end
				local d = wokol(q, TAU * j / 12)
				return V3(s.C.X, s.y, s.C.Z) + d * (0.5 + 2.6 * wyjscie(e, 2)) + Y * (1.3 + 2.0 * sin(pi * min(1, 0.7 * e))), 1.5 * min(1, e / 0.15) * (1 - e) ^ 0.6, KAT(e + j, 2 * j, e)
			elseif i <= 32 then
				return ramka(q, i - 20, 12, BACH, 0.50, q.sr + Y * (2.3 * k) - s.F * (0.6 * k), 0.8, 4.2, 0.34, 0.5)
			elseif i <= 40 then -- osiem kawałków trafia w rękawice i zostaje w nich do końca
				if not s.pet then return nil end
				local nr = i - 32
				local d = DLONIE[nr]
				local t1 = LAP + 0.085 * (nr - 1) + 0.12
				local z = clamp((u - t1 + 0.62) / 0.62, 0, 1)
				if z <= 0 then return nil end
				local cel = q.kosc("Dlon" .. d[1] .. d[2]) * (V3(d[3], d[4], d[5]) * k)
				local str = if d[1] == "L" then 1 else -1 -- jej lewa jest z prawej na ekranie
				local skad = q.sr + s.R * ((1.2 + 0.75 * d[2]) * str * k) + Y * (7.4 * k)
				local zl = if u > t1 then exp(-9 * (u - t1)) else 0
				return skad:Lerp(cel, z ^ 1.5) + s.R * (0.35 * k * sin(9 * z + nr) * (1 - z)), k * (0.33 + 0.18 * zl) * min(1, z / 0.1), if u < t1 then KAT(8 * z + nr, 3 * nr, 6 * z) else s.przod * KAT(0, 0, 0.5 * nr), V3(1, 0.85, 0.5)
			end
			local j = i - 40 -- deszcz konfetti
			local e = (u - 3.28 - 1.05 * los(j, 91)) / (1.25 + 0.3 * los(j, 92))
			if e <= 0 or e >= 1 then return nil end
			local bok = (j * 0.618 % 1) * 9.6 - 4.8
			local wglab = if abs(bok) < 1.8 then -2.4 + 1.1 * los(j, 93) else -2.4 + 4.0 * los(j, 93) -- przed nią samą nie pada
			return q.sr + s.R * ((bok + 0.18 * sin(6 * e + j)) * k) + s.F * (wglab * k) + Y * (k * 7.2 * (1 - e)), k * (0.13 + 0.07 * los(j, 94)) * min(1, e / 0.06) * (1 - gladko(0.88, 1, e)), KAT(8 * e + j, 3 * j, 6 * e), V3(1, 0.25, 0.75)
		end }

	-- BIG ONE: smugi za kapsułą, murawa spod łap i przy każdym BUM, promienie przy „łap”, okruchy i litery POP!, trzy kręgi za plecami, a na końcu cztery fontanny łez i kałuża
	do
		local SPADL, LAP, PYK, BUM, PUSZCZA = 0.46, 1.02, 2.02, { 2.46, 2.82, 3.18 }, 4.22 -- te same chwile co w POPIS.jedynka
		local TRAWA, TRAWA2, ZIEMIA, WODA, PIANA = RGB(104, 190, 78), RGB(140, 220, 96), RGB(150, 98, 62), RGB(96, 196, 255), RGB(214, 244, 255)
		local BLASK2, CZERW2 = RGB(255, 232, 140), RGB(235, 56, 60)
		local LUKI = { { 1.5, 9.6, 9.0, 3.0, 0.95 }, { -1.5, -9.6, 9.0, 3.0, 0.95 }, { 1.7, 7.4, 10.6, 2.2, 0.72 }, { -1.7, -7.4, 10.6, 2.2, 0.72 } } -- fontanna: skąd w bok od oczu, gdzie spada (w bok, na boisko), jak wysoko, jak gruba
		WZORY_AKTU.napisPOP = napis("POP!")
		-- 1–72 murawa, potem krople; 73–88 smugi, promienie; 89–118 okruchy kapsuły
		POPISY.jedynka = { n = 118, siatki = { { "krag", BLASK2, true }, { "krag", ZLOTY, true }, { "krag", BIEL, true }, { "krag", ZLOTY, true }, { "plama", WODA }, { "napisPOP", BIEL, true }, { "krag", PIANA } },
			jaka = function(i)
				if i <= 72 then return if i % 3 == 0 then ZIEMIA elseif i % 3 == 1 then TRAWA else TRAWA2, false end
				if i <= 88 then return if i % 2 == 0 then ZLOTY else JASNY, true end
				return ({ ZLOTY, BIEL, JASNY, CZERW2 })[i % 4 + 1], i % 2 == 0
			end,
			g = function(q, x)
				local u, s, c = q.u, q.s, q.c
				local B = s.BR
				local function krag(m, t0, dl, p, r0, r1, lezyT) -- rośnie i cienieje
					local e = (u - t0) / dl
					local jest = e > 0 and e < 1
					krycie(m.m, if jest then min(1, 0.05 + 0.95 * e ^ 2.2) else 1)
					if not jest then return end
					local r = mix(r0, r1, wyjscie(e, 2.4))
					if lezyT then lezy(m, p, s.y + 0.16, r) return end
					m.m.Size, m.m.CFrame = V3(m.b.X * r, m.b.Y, m.b.Z * r), CFrame.lookAlong(p, c.patrz) * KAT(pi / 2, 0, 0)
				end
				krag(x[1], if u < 0.95 then SPADL else LAP, if u < 0.95 then 0.42 else 0.36, B * (if u < 0.95 then V3(0, 0, 2.2) else V3(0, 5.6, 0.6)), if u < 0.95 then 4 else 4.5, if u < 0.95 then 12 else 11.5, u < 0.95)
				for i, t in BUM do krag(x[1 + i], t, 0.46, B * V3(0, 6.2, 1.2 - 0.4 * i), 5.2, 13.5) end
				local e = u - PYK
				local w = if e > 0 then sprezyscie(min(1, e / 0.12)) * (1 - gladko(0.30, 0.42, e)) else 0
				daj(x[6], w > 0.03, x[6].b * (KP * 0.27 * w), CFrame.fromMatrix(B * V3(3.7, 12.7, 7.6), c.bok, c.gora) * KAT(0, 0, 0.12 + 0.10 * sin(20 * e) * exp(-6 * max(0, e))))
				local wo = sprezyscie(clamp((u - PUSZCZA - 0.10) / 0.42, 0, 1)) * (1 - gladko(5.22, 5.40, u))
				krycie(x[5].m, if wo > 0.03 then 0.22 else 1)
				if wo > 0.03 then lezy(x[5], B * V3(-0.6, 0, 8.6), s.y + 0.10, 14 * wo) end
				local f = (u * 0.9) % 1 -- krąg na wodzie dookoła łódki
				krycie(x[7].m, if wo > 0.5 and u > 4.62 then 0.25 + 0.75 * f else 1)
				if wo > 0.5 and u > 4.62 then lezy(x[7], B * V3(-9.6, 0, 10.4), s.y + 0.14, mix(2.4, 5.0, f)) end
			end,
			f = function(i, q)
				local u, s = q.u, q.s
				local B = s.BR
				if i == 1 then
					local o = s:_kosc("Oczy")
					q.oczy = if o then B:PointToObjectSpace(o.Position) else V3(0, 11, 5.4)
				end
				if i <= 72 then
					if u < 1.4 then -- ląduje
						if i > 36 then return nil end
						return pryska(q, i, 36, SPADL, 0.72, B * V3(0, 0.2, 2.4), 3.0, 1.15, 0.17)
					elseif u < PUSZCZA then
						local nr = (i - 1) // 24 + 1
						return pryska(q, (i - 1) % 24 + 1, 24, BUM[nr], 0.60, B * V3(0, 0.2, 2.6), 3.6, 0.95, 0.16)
					end
					local L_ = LUKI[(i - 1) // 18 + 1]
					local j = (i - 1) % 18
					local x = (j / 18 + 1.5 * (u - PUSZCZA)) % 1 -- krople płyną łukiem
					local czolo, tyl = (u - PUSZCZA) / 0.42, (u - 5.02) / 0.42 -- pierwsza kropla musi dolecieć, ostatnia też
					if x > czolo or x < tyl then return nil end
					local p = V3(L_[1], q.oczy.Y - 0.3, q.oczy.Z):Lerp(V3(L_[2], 0.2, L_[3]), x) + V3(q.oczy.X * (1 - x) + 0.15 * sin(9 * x + i), 4 * L_[4] * x * (1 - x), 0)
					return B * p, (1.02 - 0.30 * x) * L_[5] * min(1, x / 0.06), KAT(4 * x + i, 2 * i, 3 * x), nil, if i % 3 == 0 then PIANA else WODA
				elseif i <= 88 then
					local j = i - 72
					if u < 0.98 then -- smugi za kapsułą: długie, póki leci szybko
						local v = okno(u, 0.10, 0.16, 0.28, 0.40) + 0.35 * okno(u, 0.30, 0.42, 0.80, 0.95)
						if j > 11 or v <= 0.03 then return nil end
						local d = B:VectorToWorldSpace(V3(-0.15, 0.10, 0.98).Unit)
						local uk = CFrame.lookAlong(Vector3.zero, d)
						local dl = (2.2 + 2.6 * los(j, 61)) * v
						local o = uk.RightVector * (1.4 * cos(2.4 * j)) + uk.UpVector * (1.4 * sin(2.4 * j))
						return q.c.G.Position + o + d * (1.6 + 0.5 * dl + 1.6 * ((3 * u + los(j, 62)) % 1)), 0.16, uk, V3(1, 1, dl / 0.16)
					end
					local e = (u - LAP) / 0.34 -- promienie dookoła rękawic
					if e <= 0 or e >= 1 then return nil end
					local a = TAU * j / 16
					local d = q.c.bok * cos(a) + q.c.gora * sin(a)
					local r = 4.4 + 4.2 * wyjscie(e, 2.2) + 0.8 * los(j, 63)
					local dl = (1.4 + 1.6 * los(j, 64)) * (1 - e) ^ 0.7
					return B * V3(0, 5.1, 9.2) + d * r, 0.30 * (1 - 0.5 * e), CFrame.lookAlong(Vector3.zero, d), V3(1, 1, dl / 0.30)
				end
				local j = i - 88
				local e = (u - PYK - 0.04 * los(j, 65)) / 0.62
				if e <= 0 or e >= 1 then return nil end
				local a, b = TAU * los(j, 66), pi * (los(j, 67) - 0.5)
				local d = V3(cos(a) * cos(b), 0.8 * sin(b), 0.6 * sin(a) * cos(b))
				return B * (V3(2.26, 7.87, 7.6) + d * (1.0 + (3.4 + 2.6 * los(j, 68)) * wyjscie(e, 2.4)) - Y * (6.5 * e * e)), (0.26 + 0.24 * los(j, 69)) * min(1, e / 0.08) * (1 - gladko(0.62, 1, e)), KAT(8 * e + j, 3 * j, 6 * e)
			end }
	end

	-- NINE THE FOX: ośmiu towarzyszy (kopie dwóch wzorów: lis bez nogi i noga, która kopie), stary strój, dziewięć świecących podań, które składają się w gwiazdę, a przy BACH strój rozpryskuje się na kostki
	do
		local GRANAT, BIELK, ZL9 = RGB(46, 38, 104), RGB(236, 232, 248), RGB(255, 190, 40)
		local BARWY9 = { RGB(255, 96, 110), RGB(255, 150, 60), RGB(255, 214, 70), RGB(150, 240, 110), RGB(80, 230, 190), RGB(90, 200, 255), RGB(130, 140, 255), RGB(190, 120, 255), RGB(255, 130, 220) }
		local LILA = RGB(232, 222, 255)
		local BOK9, REKA9 = 0.09, 0.30 -- bok kostki modelu; tak rozstawione ręce mają kopie
		local function dane9() return require(game:GetService("ReplicatedStorage"):WaitForChild("Crycket"):WaitForChild("Zwierzaki")) end
		local function kostki9(tulow, lewa, prawa) -- stary strój: granat ze złotą dziewiątką i białe rękawy, w układach podanych kości (nil: bez tej części)
			local w, b = {}, BOK9
			if tulow then
				table.insert(w, { V3(12.9, 11.4, 8.2) * b, tulow * CF(V3(0, 1.8, -0.55) * b), GRANAT })
				table.insert(w, { V3(13.2, 0.9, 8.5) * b, tulow * CF(V3(0, -3.6, -0.55) * b), ZL9 })
				for _, x in { { 0, 3, 5, 1 }, { 0, 0, 5, 1 }, { 0, -3, 5, 1 }, { 2, 1.5, 1, 2 }, { -2, 0, 1, 5 } } do -- cyfra z pięciu listew: środek i wymiary w kratkach
					table.insert(w, { V3(x[3] * 0.84, x[4] * 0.84, 0.5) * b, tulow * CF(V3(x[1] * 0.84, x[2] * 0.84 + 2.2, -4.75) * b), ZL9 })
				end
			end
			for str, r in { [-1] = lewa or false, [1] = prawa or false } do
				if not r then continue end
				local d = V3(0.24 * str, -1, -0.16).Unit
				table.insert(w, { V3(5.2, 8.6, 5.6) * b, r * CF((V3(str, 0.2, 0) + d * 2.7) * b) * CFrame.fromMatrix(Vector3.zero, (-d):Cross(Vector3.zAxis).Unit, -d), BIELK })
			end
			return w
		end
		local BEZ = { OgonKorona = true, OczyDuze = true, OczyRumien = true, NogaP1 = true }
		local function stawy9()
			local w = {}
			for _, k in dane9().dane("dziewiatka").kosci do w[k[1]] = CF(k[3], k[4], k[5]) end
			return w
		end
		local function lisi(jest, klocki, zero) return require(game:GetService("ReplicatedStorage").Crycket.Zwierzaki:WaitForChild("Siatka")).zlepek(dane9().dane("dziewiatka"), jest, klocki, zero) end
		WZORY_AKTU.lis9 = function()
			local st = stawy9()
			local l, p = KAT(0.25, 0, -REKA9), KAT(0.25, 0, REKA9)
			return lisi(function(k)
				if BEZ[k] or string.sub(k, 1, 4) == "Ogon" and string.sub(k, -1) ~= "5" then return nil end
				return if k == "RekaL" then l elseif k == "RekaP" then p else true
			end, kostki9(st.Tulow, st.RekaL * l, st.RekaP * p))
		end
		WZORY_AKTU.noga9 = function() return lisi(function(k) return k == "NogaP1" end, nil, stawy9().NogaP1.Position) end
		WZORY_AKTU.stroj9 = function() return lisi(function() return nil end, kostki9(CFrame.identity)) end
		WZORY_AKTU.rekawL9 = function() return lisi(function() return nil end, kostki9(nil, CFrame.identity)) end
		WZORY_AKTU.rekawP9 = function() return lisi(function() return nil end, kostki9(nil, nil, CFrame.identity)) end
		local SIATKI9 = { { "stroj9", BIEL, false, true }, { "rekawL9", BIEL, false, true }, { "rekawP9", BIEL, false, true }, { "krag", JASNY, true }, { "krag", ZLOTY, true } }
		for _ = 1, 8 do
			table.insert(SIATKI9, { "lis9", BIEL, false, true })
			table.insert(SIATKI9, { "noga9", BIEL, false, true })
		end
		local function zgniot(g) return V3(1 + 0.42 * g, 1 - g, 1 + 0.42 * g) end
		-- 1–9 podania, 10–27 promienie przy BACH, 28–91 kostki: obłoczki, iskry przy liczeniu, stary strój, na końcu konfetti
		POPISY.dziewiatka = { n = 91, siatki = SIATKI9,
			jaka = function(i)
				if i <= 9 then return BARWY9[i], true elseif i <= 27 then return if i % 2 == 0 then ZLOTY else BIEL, true end
				return if i % 5 == 0 then ZL9 elseif i % 5 < 3 then GRANAT else BIELK, false
			end,
			g = function(q, x)
				local u, s, N = q.u, q.s, q.s.pop.nine
				local B = s.BR
				local stary = s.pet ~= nil and u > N.WYSK + 0.01 and u < N.BACH -- stary strój na nim: chodzi z tułowiem i rękami
				for i, n in { "Tulow", "RekaL", "RekaP" } do
					local cf = if stary then s:_kosc(n) else nil
					daj(x[i], cf ~= nil, x[i].b * (q.k * 1.01 * (s.gn or Vector3.one)), cf)
				end
				local t9 = N.KIEDY[10]
				local e = (u - t9) / 0.34 -- gotowa gwiazda: fala po murawie
				krycie(x[4].m, if e > 0 and e < 1 then e ^ 2 else 1)
				if e > 0 and e < 1 then lezy(x[4], B * N.SR, s.y + 0.2, mix(5.6, 12, wyjscie(e, 2))) end
				e = (u - N.BACH) / 0.5
				krycie(x[5].m, if e > 0 and e < 1 then 0.05 + 0.95 * e ^ 2.2 else 1)
				if e > 0 and e < 1 then
					local r = mix(4.6, 13.5, wyjscie(e, 2.4))
					x[5].m.Size, x[5].m.CFrame = V3(x[5].b.X * r, x[5].b.Y, x[5].b.Z * r), CFrame.lookAlong(B * V3(0, 6.4, 6.5), q.c.patrz) * KAT(pi / 2, 0, 0)
				end
				for i = 1, 8 do
					local cf, k, g = N.kopia(i, u, s.kk)
					local a, b = x[4 + 2 * i], x[5 + 2 * i]
					local v = if cf then zgniot(g) * k else nil
					daj(a, cf ~= nil, if v then a.b * v else nil, if cf then B * cf else nil)
					local kop = 0
					for j = 1, 9 do
						if N.PODAJA[j] == i then
							local t = N.KIEDY[j]
							kop += okno(u, t - 0.04, t, t + 0.05, t + 0.14) - 0.7 * okno(u, t - 0.13, t - 0.06, t - 0.05, t - 0.01)
						end
					end
					daj(b, cf ~= nil, if v then b.b * v else nil, if cf then B * cf * CF(N.NOGA * v) * KAT(1.05 * kop, 0, 0) else nil)
				end
			end,
			f = function(i, q)
				local u, s, N = q.u, q.s, q.s.pop.nine
				local B, k = s.BR, q.k
				if i <= 9 then -- podanie zostawia świecącą kreskę; dziewięć kresek to gwiazda
					local t0, t1 = N.KIEDY[i], N.KIEDY[i + 1]
					if u <= t0 or u >= N.GORA + 0.12 then return nil end
					local a, b = N.noga(N.PODAJA[i]) - Y * (0.80 - 0.02 * i), N.noga(N.PODAJA[i + 1]) - Y * (0.80 - 0.02 * i)
					b = a:Lerp(b, min(1, (u - t0) / (t1 - t0)))
					local w = sprezyscie(clamp((u - N.KIEDY[10]) / 0.14, 0, 1)) -- gotowa wzlatuje nad głowy, więc nic jej nie zasłania
					if w > 0 then
						local o = CF(N.SR + V3(0, 6.4, 3.0) * w) * KAT(0, 0.35 * w, 0)
						a, b = o * ((a - N.SR) * (1 + 0.10 * w)), o * ((b - N.SR) * (1 + 0.10 * w))
					end
					local g = 0.42 + 0.34 * exp(-9 * max(0, u - t1)) * (if u > t1 then 1 else 0) + 0.46 * gladko(N.KIEDY[10], N.KIEDY[10] + 0.05, u)
					g *= 1 - gladko(N.GORA - 0.02, N.GORA + 0.12, u)
					local dl = (b - a).Magnitude
					if dl < 0.05 then return nil end
					return B * ((a + b) / 2), g, CFrame.lookAlong(Vector3.zero, B:VectorToWorldSpace((b - a).Unit)), V3(1, 0.5, (dl + 0.5 * g) / g)
				elseif i <= 27 then
					local e = (u - N.BACH) / 0.42
					if e <= 0 or e >= 1 then return nil end
					local j = i - 9
					local a = TAU * j / 18
					local d = q.c.bok * cos(a) + q.c.gora * sin(a)
					local r = 7.4 + 5.0 * wyjscie(e, 2.2) + 0.8 * los(j, 71)
					return B * V3(0, 6.2, 6) + d * r, 0.40 * (1 - 0.5 * e), CFrame.lookAlong(Vector3.zero, d), V3(1, 1, (2.2 + 2.4 * los(j, 72)) * (1 - e) ^ 0.7 / 0.40)
				end
				local j = i - 27
				if u < 1.7 then -- obłoczki: gdy wyskakują ogony i gdy zza niego wybiegają kopie
					if j > 48 then return nil end
					local t0 = if j <= 20 then N.OGON else N.ROZ + 0.012 * (j - 20)
					local e = (u - t0) / (0.42 + 0.2 * los(j, 73))
					if e <= 0 or e >= 1 then return nil end
					local a = TAU * los(j, 74)
					local d = V3(cos(a), 0.35 * sin(a) + 0.25, 0.8 * sin(a)) * ((if j <= 20 then 2.2 else 4.2) * (0.6 + los(j, 75)) * wyjscie(e, 2.4))
					return B * (N.A + V3(0, if j <= 20 then 2.6 else 1.0, -1) + d), (0.36 + 0.34 * los(j, 76)) * min(1, e / 0.1) * (1 - e) ^ 0.6, KAT(4 * e + j, 2 * j, 3 * e), nil, if j % 3 == 0 then BIEL else LILA
				elseif u < N.BACH then -- przy każdym ogonie garść iskier w jego barwie
					local nr = (j - 1) % 9 + 1
					local t0 = N.licz(nr)
					local e = (u - t0) / 0.40
					if e <= 0 or e >= 1 then return nil end
					local a = TAU * los(j, 77)
					local d = V3(cos(a), sin(a), 0.4 * los(j, 78)) * (k * (0.9 + 1.5 * wyjscie(e, 2.2) * (0.6 + 0.6 * los(j, 79))))
					return B * (N.ja(u) + V3(0, 1.7 * k, -0.6 * k) + d), (0.24 + 0.24 * los(j, 80)) * min(1, e / 0.1) * (1 - e) ^ 0.7, KAT(5 * e + j, 3 * j, 4 * e), nil, BARWY9[nr]
				elseif u < 4.45 then -- strój pęka na kostki; lecą na boki, twarz i numer zostają odsłonięte
					local e = (u - N.BACH) / (0.62 + 0.25 * los(j, 81))
					if e >= 1 then return nil end
					local a, b = TAU * los(j, 82), pi * (los(j, 83) - 0.5)
					local d = V3(cos(a) * cos(b), sin(b), abs(sin(a)) * cos(b))
					local p = V3(0, 5.0, 10) + V3(1.7 * d.X, 2.6 * d.Y, 1.2 * d.Z) + (d + V3(if d.X < 0 then -0.55 else 0.55, 0.25, 0)) * ((6.5 + 5.5 * los(j, 84)) * wyjscie(e, 2.2)) - Y * (7 * e * e)
					return B * p, (0.45 + 0.75 * los(j, 85)) * min(1, e / 0.05) * (1 - gladko(0.55, 1, e)), KAT(7 * e + j, 3 * j, 6 * e), nil, if i % 5 == 0 then ZL9 elseif i % 5 < 3 then GRANAT else BIELK
				end
				local e = (u - N.WSTYD - 0.10 - 0.55 * los(j, 86)) / (1.0 + 0.3 * los(j, 87)) -- konfetti w barwach podań
				if e <= 0 or e >= 1 then return nil end
				local bok = (j * 0.618 % 1) * 28 - 14
				if abs(bok) < 5.4 then bok = if bok < 0 then bok - 5.4 else bok + 5.4 end
				return B * V3(bok + 0.4 * sin(6 * e + j), 16.5 * (1 - e), 4 + 9 * los(j, 88)), (0.34 + 0.22 * los(j, 89)) * min(1, e / 0.06) * (1 - gladko(0.88, 1, e)), KAT(8 * e + j, 3 * j, 6 * e), V3(1, 0.3, 0.8), BARWY9[j % 9 + 1]
			end }
	end
end
local function popis(s, c)
	local P = s.popE
	if not P then return end
	local w, p = P.q, c.pop
	if not p then
		if P.jest then
			for _, m in s.popK do krycie(m, 1) end
			for _, x in ipairs(s.popS) do krycie(x.m, 1) end
		end
		P.jest = false
		return
	end
	P.jest = true
	w.u, w.k, w.c, w.r, w.wys = p.u, c.kP, c, c.rk, c.wys
	w.a = s:_sila(c.t)
	w.p, w.h = s.Q2 + s.oR * p.X + s.oF * p.Z, p.H -- na ziemi i jak wysoko nad nią, zanim trop() policzy inną chwilę
	local konc = 1 - gladko(s.KY - 0.10, s.KY, c.t)
	for i, m in s.popK do
		local q, bok, obr, plaska, kol = P.d.f(i, w, #s.popK)
		bok = if q then bok * konc else 0
		kostka(m, q or Vector3.zero, bok, obr)
		if plaska and bok > 0.03 then m.Size = plaska * bok end
		if kol then barwa(m, kol) end
	end
	if P.d.g and s.popS.jest then P.d.g(w, s.popS) end
end
---------------------------------------------------------------- pule: raz na scenę, tyle, ile potrzeba dla klasy wyniku
local WSYS, NA_PYL, ODLAMKI, ZNIKA, SKORUPA = 8, 7, 14, 9, 16 -- neutralne kostki, pył na jedno zdarzenie, odłamki krainy, iskry znikającego zwierzaka, skorupa orbu 5 → 6
E.ZNIKA = ZNIKA
local CZERN, CZERN2 = RGB(22, 16, 32), RGB(52, 38, 70)
local TECZA = {}
for i, k in { RGB(255, 60, 120), RGB(255, 140, 40), RGB(255, 214, 40), RGB(70, 224, 110), RGB(50, 170, 255), RGB(160, 90, 255) } do TECZA[i] = S.E(k) end
local ZBIOR, GRUD = { 8, 10, 12, 12, 14, 16 }, { 6, 9, 12, 14, 16, 18 } -- kostki do nabierania i grudy ziemi na szczeblu
local PLYT, RYS, GWIAZD, KRYSZ = 14, 16, 26, { 0, 0, 0, 8, 12, 12, 13, 14, 15, 16 } -- połamana ziemia (od HUGE), gwiazdy (GALACTIC), kryształy (od EMERALD w górę)
-- KOCIE OKO: zapowiedź tylko dla sekretnych, już po awansie na SECRET. Tarcza zaćmienia za orbem otwiera się jak oko w barwie zwierzaka, szuka wzrokiem, patrzy na gracza i mruga
local TECZOWKA = { aksolotl = RGB(255, 52, 190), kapibara = RGB(40, 214, 210), zacmienie = RGB(255, 176, 24), motyl = RGB(255, 96, 214), flaming = RGB(255, 74, 168), leniwiec = RGB(40, 220, 190) }
local POWIEK = 14 -- kostek na jedną powiekę
local function oko(s, c)
	if not s.oko then return end
	local q = c.oko
	local x, pow = s.oko, s.powieki
	if not q or s.szybko then
		for _, y in x do krycie(y.m, 1) end
		for _, m in pow do krycie(m, 1) end
		return
	end
	local otw = sprezyscie(clamp((q - 0.02) / 0.22, 0, 1)) * (1 - gladko(0.90, 0.99, q))
	local bok = -0.40 * gladko(0.26, 0.33, q) + 0.80 * gladko(0.44, 0.52, q) - 0.40 * gladko(0.60, 0.67, q)
	local zr = 0.24 + 0.34 * gladko(0.68, 0.76, q) + 0.03 * sin(30 * q) -- źrenica rozszerza się, gdy widzi gracza
	local R = 2.25
	local sr = s.C + s.F * 0.6 + Y * (0.5 * s.SRED + 4.05)
	local w = max(0.02, otw)
	stawiaj(x[4], sr + c.patrz * 0.5, c.patrz, 1.72 * R, 1.10 * R * w)
	stawiaj(x[1], sr + c.bok * (0.55 * bok) + c.patrz * 0.4, c.patrz, R, R * w)
	stawiaj(x[2], sr + c.bok * (0.55 * bok) + c.patrz * 0.3, c.patrz, 0.98 * R, 0.98 * R * w)
	stawiaj(x[3], sr + c.bok * (1.15 * bok) + c.patrz * 0.1, c.patrz, zr * R, 0.86 * R * w)
	stawiaj(x[5], sr + c.bok * (0.75 * bok - 0.40 * R) + c.gora * (0.42 * R * w), c.patrz, 0.17 * R, 0.17 * R * w) -- odblask
	local function luk(v) return max(0, 1 - v * v) ^ 0.75 * 1.16 * R * w end
	for i, m in pow do
		local gora = i <= POWIEK
		local v = ((i - 1) % POWIEK + 0.5) / POWIEK * 2 - 1
		local h0, h1 = luk(v - 1 / POWIEK), luk(v + 1 / POWIEK)
		local gr = max(0.30 + 0.30 * (1 - abs(v)), abs(h1 - h0) + 0.18) -- schodek sięga do następnego, więc powieka nie ma dziur
		krycie(m, 0)
		m.Size = V3(2 * 1.95 * R / POWIEK * 1.02, gr, 0.4)
		m.CFrame = CFrame.lookAlong(sr - c.patrz * 0.1 + c.bok * (v * 1.95 * R) + c.gora * ((if gora then 1 else -0.90) * (0.5 * (h0 + h1) + 0.06)), c.patrz)
	end
end
function E.pule(s)
	local dom, M, nic = s.dom, E.MOC[s.klasa], S.E(E.NIC)
	s.cienie, s.kregi = {}, {} -- kręgi 1–2: pod bańką i zwierzakiem, dalej fale
	for i = 1, 2 do s.cienie[i] = kopia(s, "plama", RGB(38, 62, 96)) end
	for i = 1, 2 + max(1, M.fale) do s.kregi[i] = kopia(s, "krag", nic) end
	s.pek = { { kopia(s, "pek1", BIEL) }, { kopia(s, "pek2", BIEL), kopia(s, "pekD2", BIEL) }, { kopia(s, "pek3", BIEL), kopia(s, "pekD3", BIEL) } }
	s.szpara, s.blask = kopia(s, "kreska", nic), kopia(s, "luna", nic) -- szpara pod wiekiem i piłka w łapach: dla każdej klasy takie same
	local function pula(n, kolor, mat)
		local w = {}
		for i = 1, n do w[i] = czesc(dom, if type(kolor) == "function" then kolor(i) else kolor, mat) end
		return w
	end
	s.slad = pula(WSYS, nic, NEON)
	s.pyl = pula(2 * NA_PYL, E.PYL[s.strefa] or E.PYL.trawa)
	local o = ODL[s.strefa] or ODL.trawa
	s.odl, s.odlS = {}, o
	for i = 1, ODLAMKI do
		local lekki = i % o.co == 0
		local c = if lekki then o.l[i // o.co % #o.l + 1] else o.c[i % #o.c + 1]
		s.odl[i] = { m = czesc(dom, if lekki and o.neon then S.E(c) else c, if lekki and o.neon then NEON else nil), lekki = lekki }
	end
	s.ogon = pula(7, nic, NEON)
	s.fal = pula(M.kost, nic, NEON)
	s.isk = pula(max(ZNIKA, M.isk), nic, NEON)
	s.orbi = pula(M.orbi, function(i) return s.KOL[E.klasaOrbity(i)].neon end, NEON)
	s.slup = pula(M.slup, nic, NEON)
	local akc = E.AKCENT[s.wynik.wariant]
	local swoje = E.barwyZwierzaka(s.dane)
	s.konf = pula(M.konf, function(i) -- barwy zwierzaka, klasy i wariantu
		if akc and i % 3 == 0 then return akc[i // 3 % #akc + 1] end
		if #swoje > 0 and i % 2 == 0 then return swoje[i // 2 % #swoje + 1] end
		return if i % 3 == 1 then s.KOL[s.klasa].jasny else s.KOL[s.klasa].kl
	end)
	s.akcN = if akc then {} else nil -- barwy wariantu dla Neonu
	for i, k in akc or {} do s.akcN[i] = S.E(k) end
	s.war = if akc then pula(({ 14, 14, 16, 24, 28 })[min(s.moc, 5)] or 14, function(i) return s.akcN[i % #akc + 1] end, NEON) else {}
	s.krysz = pula(if akc then KRYSZ[s.moc] or 0 else 0, function(i) return if i % 3 == 0 then akc[2] else akc[1] end)
	local n = #s.wzrost
	s.zbior = pula(ZBIOR[min(n, #ZBIOR)] or 0, nic, NEON)
	s.grud = pula(GRUD[min(n, #GRUD)] or 0, function(i) return if i % 4 == 0 then s.pylN else o.c[i % #o.c + 1] end)
	s.plyt = pula(if n >= 2 then PLYT else 0, function(i) return if i % 3 == 0 then s.pylN else o.c[i % 2 + 1] end)
	s.rysy = pula(if n >= 2 then RYS else 0, RGB(46, 30, 66))
	s.gwiazdy = pula(if n >= 5 then GWIAZD else 0, function(i) return if i % 4 == 0 then S.E(RGB(255, 226, 140)) elseif i % 4 == 2 then S.E(RGB(190, 170, 255)) else BIEL end, NEON)
	s.kolumny = pula(if s.klasa >= 7 then 12 else 0, function(i) return if i % 2 == 0 then s.KOL[7].neonJ else S.E(RGB(255, 250, 236)) end, NEON)
	s.skrzydla = pula(if s.klasa >= 7 then 18 else 0, function(i) return if (i - 1) % 9 // 3 == 2 then s.KOL[7].neon else S.E(RGB(252, 250, 255)) end, NEON)
	if s.OKO then
		local k = TECZOWKA[s.wynik.id] or E.ORB.secret
		s.oko = { kopia(s, "plama", S.E(k)), kopia(s, "krag", S.E(k:Lerp(RGB(40, 10, 60), 0.45))), kopia(s, "plama", CZERN), kopia(s, "plama", TON2), kopia(s, "plama", BIEL) }
		s.oko[1].m.Material, s.oko[5].m.Material = NEON, NEON
		s.powieki = pula(2 * POWIEK, function(i) return if i <= POWIEK then S.E(k:Lerp(BIEL, 0.35)) else S.E(k) end, NEON)
	end
	if s.klasa >= 8 then s.zacm = { kopia(s, "plama", RGB(58, 42, 86)), kopia(s, "krag", s.KOL[8].neon) } end
	local d = s.pop and POPISY[s.wynik.id]
	if d then
		local function swieci(i) return d.neon and i % d.neon == 0 end
		s.popK, s.popS = {}, {}
		task.spawn(function() -- wzory aktu mogą powstawać dopiero teraz; scena na nie nie czeka, bo do aktu jest jeszcze kilkanaście sekund
			for i, x in d.siatki or {} do
				wzor(x[1])
				if s.po then return end
				s.popS[i] = kopia(s, x[1], if x[3] then S.E(x[2]) else x[2])
				if not x[4] then s.popS[i].m.Material = if x[3] then NEON else GLADKI end -- x[4]: wzór ze spoinami, zostaje taki, jaki jest
			end
			s.popS.jest = true
		end)
		for i = 1, d.n do
			if d.jaka then
				local k, sw = d.jaka(i)
				s.popK[i] = czesc(dom, if sw then S.E(k) else k, if sw then NEON else nil)
				continue
			end
			local k = if d.kolP and i <= 7 then d.kolP[i % #d.kolP + 1] else d.kol[if d.barwa then d.barwa(i) else i % #d.kol + 1]
			s.popK[i] = czesc(dom, if swieci(i) then S.E(k) else k, if swieci(i) then NEON else nil)
		end
		s.popE = { d = d, q = { s = s, trop = function(u) return s:_trop(u) end, kosc = function(n)
			local z = if s.petZ and s.petZ.dom.Parent then s.petZ else s.pet
			return z.w2 and z.w2[n] or z.w[n]
		end } }
	end
	s.prom = {}
	for i = 1, M.prom do s.prom[i] = kopia(s, "promien", nic) end
	if M.luna > 0 then s.luna, s.luna2, s.blysk = kopia(s, "luna", nic), kopia(s, "luna", nic), kopia(s, "luna", nic) end
	if M.lampa > 0 then
		s.latarnia = czesc(dom, BIEL)
		s.lampa = Instance.new("PointLight")
		s.lampa.Range, s.lampa.Brightness, s.lampa.Shadows, s.lampa.Color, s.lampa.Parent = 16, 0, false, E.ORB.common, s.latarnia
	end
end
function E.klasaOrbity(i) return if i <= 15 then (i - 1) // 3 + 2 elseif i <= 18 then 6 else (i - 19) // 3 + 7 end -- trzy kostki za każdy awans, w barwie tego awansu; za MYTHIC sześć

---------------------------------------------------------------- kapsuła: pęknięcia, pył, odłamki
-- c: chwila sceny, wspólna dla wszystkich efektów (pola opisuje Otwieranie:_rysuj)
function E.pekniecia(s, c, Dol, Gora)
	for i, para in s.pek do
		local t0 = if s.WST[i] then s.WST[i][1] + 0.06 else math.huge -- pęka w chwili najmocniejszego przechyłu; kapsuła bohatera szarpie się tylko raz
		local q = c.t - t0
		local jest = q > 0 and c.odK < 0
		for j, x in para do
			krycie(x.m, if jest then 0 else 1)
			if not jest then continue end
			-- wyskakuje, świeci przy każdym szarpnięciu, a w ciszy światło chowa się do środka
			local sw = clamp(0.62 + 0.08 * c.nrS + 0.65 * c.mocS + 0.7 * exp(-7 * q), 0, 1)
			barwa(x.m, Color3.new(sw, sw, sw):Lerp(PRZYGASLE, c.cisza))
			local k = c.kk / 2 * (1 + 0.05 * exp(-14 * q))
			x.m.Size = x.b * (c.sy * k)
			x.m.CFrame = if j == 1 then Gora else Dol
		end
	end
end
local function odbicie(vy, g, y0, q) -- wysokość kostki, która dwa razy odbija się od trawy
	local t1 = (vy + sqrt(vy * vy + 2 * g * y0)) / g
	if q < t1 then return y0 + vy * q - g / 2 * q * q end
	q -= t1
	local vb = (g * t1 - vy) * 0.40
	if q > 2 * vb / g then
		q -= 2 * vb / g
		vb *= 0.4
	end
	return max(0, vb * q - g / 2 * q * q)
end
local function odlamki(s, c)
	if s.boh then return end -- z kapsuły bohatera nic nie wypada
	local o = s.odlS
	for i, x in s.odl do
		local q = c.od - 0.012 * (i % 4)
		local zyc = if x.lekki then 1.05 + 0.4 * los(i, 3) else 0.85 + 0.3 * los(i, 3)
		if q <= 0 or q >= zyc then
			krycie(x.m, 1)
			continue
		end
		local f = TAU * (i / ODLAMKI + 0.07 * los(i, 1))
		local d, v = V3(cos(f), 0, sin(f)), 2.0 + 2.6 * los(i, 2)
		local r = (0.20 + 0.14 * los(i, 4)) * min(1, q / 0.05) * (1 - gladko(zyc - 0.35, zyc, q))
		local p
		if x.lekki then -- unosi się i kołysze
			local w = 1 - exp(-3.2 * q)
			p = d * (0.5 + 0.55 * v * w + 0.12 * sin(q * 7 + i)) + Y * (0.45 * s.SRED + 1.3 * w + o.wznos * 0.5 * q)
		else
			p = d * (0.4 + v * (1 - exp(-1.5 * q))) + Y * (odbicie(5.5 + 3.5 * los(i, 5), 22, 0.45 * s.SRED, q) + 0.5 * r)
		end
		local b = if o.dl and not x.lekki then V3(r * 0.62, r * o.dl * 0.62, r * 0.62) else V3(r, r, r)
		krycie(x.m, if r > 0.03 then 0 else 1)
		if r > 0.03 then
			x.m.Size = b
			x.m.CFrame = CF(s.C + p) * KAT((if x.lekki then 1.5 else 7) * q + i, i * 2, (if x.lekki then 1 else 5) * q)
		end
	end
end
local function neutralne(s, c) -- ślad rzuconej piłki, iskry z pęknięć przy szarpnięciach, a w ciszy wszystko wraca do środka
	local t, zg, sk = c.t, c.zg, c.sk
	local le = if s.bram and t > s.RZUT and t < s.LAD then sin(pi * clamp((t - s.RZUT) / (s.LAD - s.RZUT), 0, 1)) ^ 0.6 else 0
	local wst
	for i, w in s.WST do if t > w[1] + 0.05 and t < w[1] + 0.42 then wst = i end end
	for i, m in s.slad do
		if sk > 0 and sk < 1 then -- piłka zmienia się w kulę krainy: kostki pryskają na boki i w górę, z dala od pyszczka
			local a = pi * (i - 0.5) / WSYS
			kostka(m, c.G.Position + (c.bok * cos(a) + c.gora * (0.25 + 0.75 * sin(a))) * (s.RP * (1.0 + 1.3 * wyjscie(sk, 3))), if i % 2 == 0 then 0.34 * s.RP * (1 - sk) ^ 0.7 else 0.22 * s.RP * (1 - sk) ^ 0.7, KAT(i, zg * 5 + i, 0))
		elseif le > 0 then
			kostka(m, s:_tor(max(s.RZUT, t - 0.032 * i)), (1.0 - 0.115 * i) * s.RP * le, KAT(i, zg * 5 + i, 0))
		elseif wst and i <= 2 + 2 * wst then
			local q = (t - s.WST[wst][1] - 0.05) / 0.37
			local a = (if i % 2 == 0 then 1 else -1) * (0.5 + 0.9 * los(i, wst))
			local d = (c.bok * sin(a) + c.gora * cos(a) + s.F * 0.5).Unit
			kostka(m, c.G.Position + d * (0.52 * c.kk + (0.7 + 0.35 * wst) * wyjscie(q, 2)) - Y * (0.9 * q * q), (0.12 + 0.035 * wst) * (1 - q) ^ 0.6, KAT(i, 6 * q + i, 0))
		elseif c.wsys > 0 and c.wsys < 1 then
			local x = clamp(c.wsys * 1.25 - 0.25 * los(i, 6), 0, 1)
			local a = TAU * i / WSYS + 1.4 * x
			kostka(m, c.G.Position + (c.bok * cos(a) + c.gora * sin(a) * 0.8 + s.F * 0.35) * mix(2.9, 0.9, x * x), 0.24 * sin(pi * min(1, x)) ^ 0.7, KAT(i, zg * 4 + i, 0))
		else
			krycie(m, 1)
		end
	end
end
local function pyl(s, c)
	local grupa, t = {}, c.t
	local function dodaj(t0, p, daleko, duzy, dl, strona) if t0 and t > t0 and t < t0 + dl then table.insert(grupa, { t0, p, daleko, duzy, dl, strona }) end end
	if s.bram then dodaj(s.ODB, s.B1, 1.0, 0.20, 0.30) end
	dodaj(s.LAD, s.C, 1.3, 0.26, 0.34)
	for i, w in s.WST do dodaj(w[1] + 0.08, s.C + s.R * (s.STRONA[i] * (0.5 + 0.3 * i)), 0.55 + 0.25 * i, 0.12 + 0.07 * i, 0.34, s.STRONA[i]) end
	if not (s.pop and s.pop.kaps) then dodaj(s.ZNIK + 0.10, s.C + Y * 0.6, 1.5, 0.36, 0.46) end
	if not s.boh then dodaj(s.L1, c.Qt, 1.5, 0.26, 0.42) end
	if s.PYK then dodaj(s.PYK, c.Qt + Y * (0.4 * c.wys), 1.5, 0.22, 0.40) end
	if c.szcz then
		dodaj(c.szcz.g, c.Qt, 0.5 + 1.0 * s.dane.r * c.szcz.k0, 0.16 + 0.07 * s.dane.r * c.szcz.k0, 0.36)
		dodaj(c.szcz.u, c.Qt, 1.2 + 0.9 * c.ziemia, 0.26 + 0.10 * c.ziemia, 0.60)
	end
	dodaj(s.KY + 0.10, c.Qt, 0.8 + 0.5 * s.rk, 0.16 + 0.05 * s.rk, 0.42)
	for i, p in s.pyl do
		local z = grupa[#grupa - (i - 1) // NA_PYL] -- najnowsze zdarzenia mają pierwszeństwo
		if not z then
			krycie(p, 1)
			continue
		end
		local q = clamp((t - z[1]) / z[5], 0, 1)
		local j = (i - 1) % NA_PYL
		local f = TAU * (j / NA_PYL + 0.1 * los(j, z[1]))
		local d = if z[6] then s.R * (z[6] * (0.6 + 0.8 * los(j, 2))) + s.F * (j / (NA_PYL - 1) * 2 - 1) * 0.9 else V3(cos(f), 0, sin(f))
		local r = z[4] * (0.6 + 0.7 * los(j, 5 + z[1])) * max(0, sin(pi * min(1, q * 0.85 + 0.15))) ^ 0.7
		kostka(p, z[2] + d * (z[3] * (0.45 + 0.55 * wyjscie(q, 3))) + Y * (r * 0.7 + 0.5 * q * (0.4 + los(j, 7))), 1.7 * r, KAT(0, f + 2 * q, 0))
	end
end

---------------------------------------------------------------- orb: awanse, orbita, słup, promienie
local function ogon(s, c)
	local dl, t0 = 0.10 + 0.03 * c.k, if c.t < s.SPAD then s.ORBT else s.KY + 0.16
	for i, m in s.ogon do
		local u = i / #s.ogon
		if c.leci and c.ore > 0.02 and c.t - dl * u > t0 then
			barwa(m, if i % 3 == 0 then c.B.neonJ else c.B.neon)
			kostka(m, c.leci(c.t - dl * u), (0.90 - 0.72 * u) * c.ore * min(1, 0.6 + 0.4 * E.MOC[c.k].ogon), KAT(0.7 * i, c.zg * 4 + i, 0))
		else
			krycie(m, 1)
		end
	end
end
-- kostki krążące dookoła orbu: po trzy za każdy awans, w jego barwie, więc widać, jak daleko orb już doszedł. MYTHIC zabiera je potem do zwierzaka.
local function orbita(s, c)
	local t, eo = c.t, c.eo
	local n = #s.orbi
	for i, m in s.orbi do
		local kl = E.klasaOrbity(i)
		local a0 = s.AW[kl] + E.stop(kl)
		local q = t - a0
		if q <= 0 or t >= s.KY + 0.24 then
			krycie(m, 1)
			continue
		end
		local dolny = i > 9
		local f = TAU * (if dolny then (i - 10) / max(1, n - 9) else (i - 1) / min(9, n)) + c.zg * (if dolny then -1.7 else 2.1)
		local prz = if dolny then -0.42 else 0.36
		local R = s.R * cos(prz) + Y * sin(prz)
		local r, bok, sr = c.ore * 1.75 + 0.14, 0.15 + 0.02 * kl, c.op or c.Qt
		if t >= s.SPAD then
			local x = gladko(s.SPAD, s.SPAD + 0.35, t)
			r, bok = mix(r, c.RB * 1.16, x), mix(bok, 0.30, x)
			sr = s.Q + Y * c.RB
		end
		r *= wyjscie(min(1, q / 0.30), 3) * (1 + 0.45 * exp(-5 * q)) -- wylatuje z uderzenia i wraca na orbitę
		bok *= min(1, q / 0.08)
		local p = sr + (R * cos(f) + s.F * sin(f)) * r
		if eo > 0 then
			if s.klasa < 6 then -- pierścień pęka razem z bańką
				p += (p - sr) * (1.2 * wyjscie(min(1, eo / 0.5), 2)) - Y * (3.0 * eo * eo)
				bok *= 1 - gladko(0.10, 0.50, eo)
			else
				local x = gladko(s.L1 - 0.10, s.L1 + 0.55, t)
				local g = f + (if dolny then pi / 9 else 0)
				local rz = max(1.7, 1.55 * c.rk) + 0.25 * sin(c.zg * 3 + i)
				local wokol = c.Qt + (s.R * cos(g) + s.F * sin(g)) * rz + Y * ((if dolny then 0.16 else 0.34) * c.wys + 0.14 * sin(c.zg * 2.6 + 2 * i))
				p = (p + (p - sr) * (0.7 * sin(pi * x))):Lerp(wokol, x)
				bok = mix(bok, 0.20 + 0.05 * c.rk, x) * (1 - gladko(s.KY, s.KY + 0.22, t)) * c.tlo
				local w6 = s.wzrost[6] -- przed INFINITE wpada w zwierzaka i robi miejsce znakowi nieskończoności
				if w6 then
					local z6 = gladko(w6.z, w6.g - 0.1, t)
					p, bok = p:Lerp(c.sr, z6), bok * (1 - z6)
				end
			end
		end
		kostka(m, p, bok, KAT(c.zg * 2 + i, c.zg * 3 + 2 * i, 0))
	end
end
-- słup z klocków: wyskakują jeden na drugim, chwilę stoją i znikają od dołu; przy awansach od epickiego i pod zwierzakiem od legendy
local function slup(s, c)
	if #s.slup == 0 then return end
	local t0, p, k, dl, sk
	for i = 4, s.klasa do if c.t >= s.AW[i] and c.eo < 0 then t0, p, k, dl, sk = s.AW[i], s.C - s.F * 1.7, i, if i >= 6 then 0.62 else 0.24, 1 end end
	if (s.klasa >= 5 or #s.wzrost >= 3) and c.t >= s.BUM then t0, p, k, dl, sk = s.BUM, s.Q2 - s.F * (1.2 + 1.5 * s.rk), s.klasa, 0.34, max(0.8 + 0.12 * s.kk, if #s.wzrost >= 3 then 1.5 * s.wysK / (E.MOC[s.klasa].slup * E.MOC[s.klasa].bok) else 0) end -- od COLOSSAL słup wyrasta ponad głowę
	local M = k and E.MOC[k]
	for j, m in s.slup do
		if not M or j > M.slup then
			krycie(m, 1)
			continue
		end
		local q = c.t - t0 - 0.022 * (j - 1)
		local w = sprezyscie(clamp(q / 0.17, 0, 1)) * (1 - gladko(dl + 0.035 * j, dl + 0.035 * j + 0.20, q)) * c.tlo -- akt sekretnego gasi też słup
		local b = M.bok * sk
		barwa(m, if j % 2 == 0 then c.B.sw else c.B.swJ)
		kostka(m, p + Y * (b * (j - 0.5) * (0.55 + 0.45 * min(1, max(0, q) / 0.12))), b * (if j % 2 == 0 then 0.98 else 0.80) * w, s.przod * KAT(0, 0.5 * (1 - min(1, max(0, q) / 0.2)), 0))
	end
end
function E.stop(k) return 0.02 + 0.014 * min(k, 6) end -- zatrzymanie klatki po uderzeniu: im wyższa klasa, tym dłuższe
-- fala kostek: przy awansie pierścień dookoła orbu, przy lądowaniu zwierzaka wyskakują z ziemi
local function falaKostek(s, c)
	local t, k = c.t, c.k
	local M = E.MOC[k]
	local aw = if k > 1 and c.eo < 0 then t - s.AW[k] - E.stop(k) else -1
	local z -- { chwila, promień, wysokość, bok, długość, ile w pierwszym rzędzie }
	if c.eo > 0 and not s.boh then
		local r = s.dane.r
		local ile = M.kost
		if t >= s.L1 then z = { s.L1, 1.4 + 1.8 * r + 0.25 * k, M.wys, 0.26 + 0.02 * k, 0.42 } end
		if s.PYK and t >= s.PYK then z = { s.PYK, 1.0 + 1.6 * r, 0.8, 0.20, 0.40 } end
		for _, w in s.wzrost do if t >= w.u then z = { w.u, 1.6 + 2.2 * r * w.k, 0.5 + 0.55 * w.k, 0.30 + 0.12 * w.k, 0.62 } end end
		if z then z[6] = if ile > 14 then ile // 2 else ile end
	end
	for i, m in s.fal do
		if aw > 0 and aw < 0.40 and i <= M.kost then
			local q = aw / 0.40
			local f = TAU * i / M.kost + 0.3 * k
			local bx, by = cos(f), sin(f)
			local kw = 1 / max(abs(bx), abs(by), 0.72 * (abs(bx) + abs(by))) -- ośmiokąt, nie koło
			barwa(m, if i % 2 == 0 then c.B.neon else c.B.neonJ)
			kostka(m, c.op + (c.bok * bx + c.gora * by) * (kw * (c.ore * 1.1 + (0.8 + 0.34 * k) * wyjscie(q, 3))), (0.17 + 0.035 * k) * (1 - q) ^ 0.7, KAT(0, 0, f))
		elseif z then
			local drugi = i > z[6]
			local q = (t - z[1] - (if drugi then 0.10 else 0)) / z[5]
			if q <= 0 or q >= 1 then
				krycie(m, 1)
				continue
			end
			local n = if drugi then #s.fal - z[6] else z[6]
			local f = TAU * ((i + (if drugi then 0.5 else 0)) / n + 0.01 * los(i, 2))
			local r = z[2] * (if drugi then 0.72 else 1) * (0.30 + 0.70 * wyjscie(q, 2.2))
			local b = z[4] * (0.75 + 0.5 * los(i, 3)) * (1 - q) ^ 0.45
			barwa(m, if i % 3 == 0 then c.B.neonJ elseif i % 3 == 1 then c.B.neon else s.pylN)
			kostka(m, c.Qt + V3(cos(f), 0, sin(f)) * r + Y * (z[3] * sin(pi * min(1, q * 1.12)) * (0.7 + 0.6 * los(i, 4)) + 0.4 * b), b, KAT(2 * q * los(i, 5), f, 2 * q))
		else
			krycie(m, 1)
		end
	end
end
local function promienie(s, c) -- za orbem od epickiego wzwyż, w napięciu przed odsłonięciem i za zwierzakiem
	if #s.prom == 0 then return end
	local eo, t = c.eo, c.t
	local n = E.MOC[c.k].prom
	local w, D, sr = 0, 1, c.sr -- grubość 0–1, długość, środek
	if eo > 0 then
		w, D = gladko(0, 0.12, eo) * c.widK * (0.62 + 0.38 * exp(-1.6 * eo)), (2.3 + 0.42 * c.k) * max(1, c.kP * 0.85) * wyjscie(min(1, eo / 0.4), 3)
	elseif c.op and t > s.ORBT then
		w = if t < s.SPAD then gladko(s.AW[4] or 0, (s.AW[4] or 0) + 0.16, t) * (1 + 0.5 * exp(-6 * max(0, t - s.AW[c.k]))) else max(0.8 * c.napiecie, 1 - gladko(s.SPAD, s.SPAD + 0.25, t))
		D, sr = c.ore * 1.2 + 0.26 * c.k, c.op
	end
	if s.OKO and eo < 0 and t < s.WYL then w *= 1 - s:_chowa(t) end
	for i, x in s.prom do
		local jest = i <= n and w > 0.04
		krycie(x.m, if jest then 0 else 1)
		if not jest then continue end
		local f = i / n * TAU + c.zg * 0.5 + 0.15 * sin(c.zg * 0.9 + i)
		local d = c.bok * cos(f) + c.gora * sin(f)
		local a, dl = sr + c.patrz * (1.6 + (if eo > 0 then 0.6 * c.rk else 0)), D * (1 + 0.28 * los(i, 5))
		local gr = (0.05 + 0.028 * D) * min(1.3, w)
		barwa(x.m, if i % 2 == 0 then c.B.sw else c.B.swJ)
		x.m.Size = V3(x.b.X * gr, x.b.Y * gr, x.b.Z * dl)
		x.m.CFrame = CFrame.lookAlong(a + d * 0.4, d)
	end
end

---------------------------------------------------------------- iskry, konfetti, fala wariantu
local function iskry(s, c)
	local t, eo, zg = c.t, c.eo, c.zg
	local M, akc = E.MOC[c.k], s.akcN
	local pekaO -- skorupa z kostek na orbie: złota przed MYTHIC, czarna przed SECRET
	for k = 6, s.klasa, 2 do if t > s.MR[k] + 0.12 and t < s.AW[k] + E.stop(k) then pekaO = k end end
	local function zeSkorupy(i, k) return if k == 8 then (if i % 2 == 0 then CZERN else CZERN2) elseif i % 2 == 0 then s.KOL[5].neon else s.KOL[5].neonJ end
	local aw = if c.k > 1 and eo < 0 then t - s.AW[c.k] - E.stop(c.k) else -1
	for i, x in s.isk do
		local a1, a2, a3 = los(i, 1), los(i, 2), los(i, 3)
		local f = TAU * (i / #s.isk + 0.05 * a1)
		local ma = i <= M.isk
		local obrot = KAT(zg * 3 + i, zg * 4 + 2 * i, 0)
		local jaka = if i % 3 == 0 then c.B.neonJ else c.B.neon
		if pekaO and i <= SKORUPA then
			-- kostki obrastają złoty orb i coraz mocniej odstają, a spod nich wychodzi różowe światło
			local d = E.naKuli(i, SKORUPA)
			local q = clamp((t - s.MR[pekaO] - 0.12 - 0.012 * i) / 0.18, 0, 1)
			local wych = c.peka * (0.10 + 0.16 * a1)
			barwa(x, zeSkorupy(i, pekaO))
			kostka(x, c.op + c.os:VectorToWorldSpace(d) * (c.ore * (0.80 + wych)), c.ore * 0.62 * sprezyscie(q), c.os)
		elseif aw > 0 and aw < 0.75 and ma then
			local d, v = E.naKuli(i, M.isk), (2.6 + 0.8 * min(c.k, 6)) * (0.7 + 0.6 * a2)
			local muszla = (c.k == 6 or c.k == 8) and i <= SKORUPA -- to samo złoto, które przed chwilą było skorupą
			local b = if muszla then c.ore * 0.55 else 0.15 + 0.03 * c.k
			if muszla then jaka = zeSkorupy(i, c.k) end
			barwa(x, jaka)
			kostka(x, c.op + d * (c.ore * 0.9 + v * (1 - exp(-3.4 * aw)) / 2.2) - Y * (3.4 * aw * aw), b * (1 - clamp(aw / (if c.k == 7 then 0.36 else 0.45 + 0.30 * a1), 0, 1)) ^ 0.7, obrot)
		elseif ma and eo < 0 and t > s.LK then -- przed odsłonięciem wszystko leci do bańki
			local cz = s.ODS - 0.08 - s.LK
			local q = ((t - s.LK) / cz * 1.6 + a1) % 1
			local wid = sin(pi * q) * gladko(s.LK, s.LK + 0.15, t) * (1 - gladko(s.ODS - 0.14, s.ODS - 0.05, t))
			local d = V3(cos(f + q * 1.6), 0.10 + 0.6 * a2, sin(f + q * 1.6))
			barwa(x, jaka)
			kostka(x, s.Q + Y * c.RB + d * (c.RB * 0.9 + (2.0 + 0.8 * a3) * (1 - q) ^ 1.4), 0.27 * max(0, wid), obrot)
		elseif ma and eo > 0 and eo < 0.9 and t < s.KY + 0.05 then -- bańka pęka na kostki
			local d = E.naKuli(i, M.isk)
			local v = (2.4 + 0.7 * c.k) * (0.6 + 0.6 * a3)
			if akc and i % 2 == 0 and t > (s.W0 or 0) then jaka = akc[i // 2 % #akc + 1] end
			barwa(x, jaka)
			kostka(x, s.Q + Y * c.RB + d * (c.RB * 0.95 + v * (1 - exp(-3.6 * eo)) / 2.6) - Y * (2.6 * eo * eo), 0.38 * (1 - clamp(eo / (0.5 + 0.4 * a1), 0, 1)) ^ 0.8, obrot)
		elseif i <= ZNIKA and t > s.KY + 0.06 and t < s.KON then
			-- spirala dookoła znikającego zwierzaka, potem wszystkie doganiają mały orb
			local dl = s.KON - s.KY - 0.10
			local q = clamp((t - s.KY - 0.06) / dl, 0, 1)
			local g = f + 5 * q
			local w = s.Q2 + Y * ((0.15 + 0.6 * a2) * s.wysK + 1.2 * q) + V3(cos(g), 0, sin(g)) * ((0.5 + 0.5 * a3) * (s.rk + 0.4) * (1 - 0.6 * q))
			barwa(x, if akc and i % 2 == 0 then akc[i // 2 % #akc + 1] else jaka)
			kostka(x, w:Lerp((s:_odlot(t - 0.03 - 0.10 * a1)), gladko(0.22 + 0.25 * a1, 0.85, q)), (0.26 + 0.05 * s.rk) * max(0, sin(pi * q ^ 0.6)) ^ 0.7, obrot)
		else
			krycie(x, 1)
		end
	end
end
function E.naKuli(i, n) -- kierunki rozłożone równo na kuli
	local y = 1 - 2 * (i - 0.5) / n
	local r, f = sqrt(1 - y * y), 2.39996 * i
	return V3(r * cos(f), y, r * sin(f))
end
local FONTANNA = 22 -- tyle kostek wystrzela spod zwierzaka i odbija się od trawy, reszta (tylko MYTHIC) pada z góry jak deszcz
local function konfetti(s, c)
	for i, p in s.konf do
		local bum = s.KONF or s.BUM -- u sekretnych konfetti czeka na szczyt aktu
		local q = c.t - bum - 0.04 * los(i, 9)
		if i > FONTANNA then
			local n = #s.konf - FONTANNA
			local j = i - FONTANNA
			q -= 0.10 + 1.25 * (j * 0.618 % 1)
			local dl = 1.25 + 0.3 * los(i, 8)
			local x = q / dl
			if x <= 0 or x >= 1 or c.t > s.KY + 0.2 then
				krycie(p, 1)
				continue
			end
			local h = 6.5 + 1.1 * s.wysK
			local bok = (j / n * 2 - 1) * (4.2 + 1.2 * s.rk)
			local r = (0.24 + 0.14 * los(i, 7)) * (0.8 + 0.2 * s.kk) * min(1, x / 0.08) * (1 - gladko(0.86, 1, x))
			kostka(p, s.Q2 + s.R * (bok + 0.35 * sin(q * 5 + i)) - s.F * (0.6 + s.rk + 2.2 * los(i, 5)) + Y * (h * (1 - x) + r), r, KAT(4 * q + i, i, 5 * q))
			continue
		end
		local zycie = min(1.5 + 0.4 * los(i, 8), s.KON - bum - 0.06)
		if q <= 0 or q > zycie then
			krycie(p, 1)
			continue
		end
		local f = 0.7 + (TAU - 1.4) * ((i - 0.5) / min(FONTANNA, #s.konf) + 0.05 * (los(i, 4) - 0.5)) -- nie leci prosto do widza, bo zasłoniłoby zwierzaka
		local d = s.F * cos(f) + s.R * sin(f)
		local r = (0.12 + 0.10 * los(i, 7)) * (0.8 + 0.2 * s.kk) * min(1, q / 0.08) * (1 - gladko(zycie - 0.35, zycie, q))
		local h = odbicie((8 + 5 * los(i, 6)) * (0.85 + 0.15 * s.kk), 24, 0.5, q)
		kostka(p, s.Q2 + d * (0.4 + 0.8 * s.rk + (2.0 + 3.4 * los(i, 5)) * (1 - exp(-1.1 * q))) + Y * (h + r), 1.7 * r, KAT(5 * h, i + 2 * h, 0))
	end
end
local function falaWariantu(s, c) -- pierścień kostek jedzie po zwierzaku od łap do czubka; za nim zostaje już nowa barwa (Otwieranie:_wariant)
	if #s.war == 0 then return end
	local x = (c.t - s.W0) / (s.W1 - s.W0)
	local po = (c.t - s.W1) / 0.40
	for i, m in s.war do
		if x <= 0 or po >= 1 or c.t > s.KY then
			krycie(m, 1)
			continue
		end
		local drugi = s.moc >= 4 and i % 2 == 0 -- od EMERALD w górę: drugi pierścień jedzie z góry na dół i mija się z pierwszym
		local f = TAU * i / #s.war + (if drugi then -5 else 5) * x
		local r = 1.30 * s.rk * (1 + 0.10 * sin(pi * x)) + 0.12
		local b = (0.20 + 0.07 * s.rk) * min(1, x / 0.12)
		local h = s.wysK * (if drugi then 1.03 - 0.98 * clamp(x, 0, 1) else 0.05 + 0.98 * clamp(x, 0, 1))
		if po > 0 then -- na czubku pryska w górę i na boki
			r += 1.2 * s.rk * wyjscie(po, 2)
			h += (1.1 + 0.8 * los(i, 3)) * wyjscie(po, 2) - 1.6 * po * po
			b *= (1 - po) ^ 0.7
		end
		kostka(m, c.Qt + V3(cos(f), 0, sin(f)) * r + Y * h, b, KAT(c.zg * 3 + i, f, 0))
	end
end

local function krysztaly(s, c) -- od EMERALD w górę: zaraz za falą koloru dookoła zwierzaka wyrastają z ziemi kryształy
	local n = #s.krysz
	for i, m in s.krysz do
		local q = clamp((c.t - s.W1 + 0.16 - 0.018 * i) / 0.30, 0, 1)
		local w = sprezyscie(q) * (1 - gladko(s.KY - 0.05, s.KY + 0.20, c.t))
		krycie(m, if w > 0.02 then 0 else 1)
		if w <= 0.02 then continue end
		local f = 0.95 + (TAU - 1.9) * (i - 0.5) / n -- przód zostaje wolny
		local d = s.F * cos(f) + s.R * sin(f)
		local tyl = 0.5 - 0.5 * cos(f) -- z tyłu wyższe
		local h = s.wysK * (0.20 + 0.42 * tyl + 0.14 * los(i, 2)) * w
		local b = 0.18 + (0.20 + 0.10 * los(i, 3)) * s.rk
		m.Size = V3(b, h, b)
		m.CFrame = CFrame.lookAlong(s.Q2 + d * ((if #s.plyt > 0 then 1.75 else 1.45) * s.rk + 0.3) - Y * 0.1, d) * KAT(-0.20, 0, 0) * CF(0, 0.5 * h, 0) * KAT(0, i, 0)
	end
end

---------------------------------------------------------------- wielkości
-- nabieranie: kostki z całej okolicy wpadają w zwierzaka, a przy wybiciu uciekają spod łap
local function nabieranie(s, c)
	local w = c.szcz
	local ile = if w then ZBIOR[min(w.nr, #ZBIOR)] else 0
	for i, m in s.zbior do
		local t = c.t
		if i > ile or t > w.g + 0.36 then
			krycie(m, 1)
			continue
		end
		local a1, a2 = los(i, 11), los(i, 12)
		local f = TAU * (i / ile + 0.08 * a1)
		barwa(m, if w.nr == 6 then TECZA[i % 6 + 1] elseif i % 3 == 0 then c.B.neonJ else c.B.neon)
		if t < w.g then
			local x = clamp(((t - w.z) / (w.g - w.z) - 0.42 * a2) / 0.56, 0, 1)
			local d = (s.R * cos(f + 1.6 * x) + s.F * sin(f + 1.6 * x) + Y * (0.15 + 0.9 * a1)).Unit
			kostka(m, c.sr + d * mix(1.6 + 2.2 * c.rk, 0.3 * c.rk, x * x), (0.15 + 0.07 * c.rk) * (1 + 0.06 * w.nr) * max(0, sin(pi * x)) ^ 0.7, KAT(c.zg * 4 + i, c.zg * 3 + i, 0))
		else
			local q = (t - w.g) / 0.36
			kostka(m, c.Qt + (s.R * cos(f) + s.F * sin(f)) * (s.dane.r * w.k0 * (0.4 + 1.5 * wyjscie(q, 3))) + Y * (0.2 + 0.5 * a1 * q), (0.18 + 0.08 * s.dane.r * w.k0) * (1 - q) ^ 0.7, KAT(6 * q + i, i, 0))
		end
	end
end
-- grudy ziemi wyrzucone uderzeniem: z każdym szczeblem więcej, większe i wyżej
local function grudy(s, c)
	local w = c.szcz
	if w and c.t < w.u then w = s.wzrost[w.nr - 1] end
	local ile = if w then GRUD[min(w.nr, #GRUD)] else 0
	for i, m in s.grud do
		local q = if w then c.t - w.u - 0.03 * los(i, 1) else 0
		local zyc = if w then 0.62 + 0.10 * w.nr + 0.2 * los(i, 2) else 0
		if i > ile or q <= 0 or q >= zyc then
			krycie(m, 1)
			continue
		end
		local rk = s.dane.r * w.k
		local f = 0.6 + (TAU - 1.2) * (i - 0.5 + 0.5 * (los(i, 3) - 0.5)) / ile
		local d = s.F * cos(f) + s.R * sin(f)
		local b = (0.16 + 0.085 * rk) * (0.7 + 0.7 * los(i, 4)) * min(1, q / 0.05) * (1 - gladko(zyc - 0.25, zyc, q))
		local h = odbicie((4.5 + 1.5 * w.nr) * clamp(0.8 + 0.10 * rk, 1, 2) * (0.8 + 0.5 * los(i, 5)), 22, 0.2, q)
		kostka(m, w.Q + d * (0.9 * rk + (1.2 + 0.75 * rk) * (0.6 + 0.6 * los(i, 6)) * (1 - exp(-2.6 * q))) + Y * (h + 0.4 * b), b, KAT(6 * q + i, 2 * i, 4 * q))
	end
end
-- HUGE: ziemia pęka i staje dęba pięć mniejszych płyt; COLOSSAL: rys jest dwa razy więcej, a płyty są większe i dochodzą następne; TITANIC: cały wieniec. Rozsuwają się przy każdym następnym uderzeniu
local function ziemia(s, c)
	if #s.rysy == 0 then return end
	local kon = (1 - gladko(s.KY - 0.02, s.KY + 0.24, c.t)) * c.tlo -- akt sekretnego robi z ziemią własne rzeczy
	local pod = 0 -- podskakują przy każdym uderzeniu
	for i = 3, #s.wzrost do
		local e = c.t - s.wzrost[i].u
		if e > 0 then pod = exp(-6 * e) end
	end
	local rk = c.ziemia
	for i, m in s.plyt do
		local male = i % 3 == 2
		local x = s.wzrost[if male then 2 elseif i % 2 == 1 then 3 else 4]
		local w = if x then sprezyscie(clamp((c.t - x.u - 0.010 * i) / 0.20, 0, 1)) * kon else 0
		krycie(m, if w > 0.02 then 0 else 1)
		if w <= 0.02 then continue end
		if male then w *= if s.wzrost[3] then 0.66 + 0.34 * wyjscie(clamp((c.t - s.wzrost[3].u) / 0.2, 0, 1), 3) else 0.66 end
		local f = 0.50 + (TAU - 1.0) * (i - 0.5) / PLYT
		local d = s.F * cos(f) + s.R * sin(f)
		local v = V3((0.42 + 0.14 * los(i, 1)) * rk, 0.16 * rk, (0.46 + 0.20 * los(i, 2)) * rk) * w
		m.Size = v
		m.CFrame = CFrame.lookAlong(c.Qt * PLASKO + Y * (s.y + (0.10 + 0.10 * los(i, 3) + 0.10 * pod) * rk * w) + d * (1.42 * rk), d) * KAT((0.42 + 0.30 * los(i, 4)) * w + 0.15 * pod, 0, 0.25 * (los(i, 5) - 0.5))
	end
	for i, m in s.rysy do -- ciemne szczeliny promieniście od zwierzaka, każda z dwóch odcinków: drugi jest węższy i skręca
		local nr, dalszy = (i + 1) // 2, i % 2 == 0
		local x = s.wzrost[if nr % 2 == 1 then 2 else 3]
		local w = if x then wyjscie(clamp((c.t - x.u - (if dalszy then 0.10 else 0)) / 0.16, 0, 1), 3) * kon else 0
		krycie(m, if w > 0.02 then 0 else 1)
		if w <= 0.02 then continue end
		local f = TAU * (nr + 0.3 * los(nr, 6)) / (RYS // 2)
		local d, dl = s.F * cos(f) + s.R * sin(f), (0.55 + 0.35 * los(nr, 7)) * rk
		local p = c.Qt * PLASKO + Y * (s.y + (if dalszy then 0.042 else 0.045)) + d * (1.05 * rk)
		if dalszy then
			p += d * (0.96 * dl)
			f += if los(nr, 8) < 0.5 then -0.55 else 0.55
			d, dl = s.F * cos(f) + s.R * sin(f), 0.85 * dl
		end
		dl *= w
		m.Size = V3((0.28 + 0.06 * rk) * (if dalszy then 0.55 else 1), 0.04, dl)
		m.CFrame = CFrame.lookAlong(p + d * (0.5 * dl), d)
	end
end
-- GALACTIC: gwiazdy wschodzą na całym niebie; INFINITE: wpadają w zwierzaka, a po uderzeniu krążą za nim po znaku nieskończoności. Każda następna wielkość rozplata znak na pierścienie za zwierzakiem
local function gwiazdy(s, c)
	if #s.gwiazdy == 0 then return end
	local w5, w6, t = s.wzrost[5], s.wzrost[6], c.t
	local tg = math.tan(math.rad(28))
	local D = 58
	for i, m in s.gwiazdy do
		local a1, a2 = los(i, 21), los(i, 22)
		local od = w5.z + (w5.g - w5.z) * 0.9 * a1
		if t <= od or t > s.KY + 0.3 then
			krycie(m, 1)
			continue
		end
		local x, y = (i * 0.618 % 1) * 2 - 1, 0.02 + 0.92 * a2
		local niebo = c.kamP + c.patrz * D + c.bok * (x * 1.65 * D * tg) + c.gora * (y * D * tg)
		local bn = (0.55 + 0.75 * los(i, 23)) * sprezyscie(clamp((t - od) / 0.25, 0, 1)) * (0.75 + 0.25 * sin(c.zg * (2 + 2 * a1) + i)) * (1 + 0.8 * exp(-5 * max(0, t - w5.u)) * (if t > w5.u then 1 else 0))
		local p, b = niebo, bn
		if w6 then
			local wpada = clamp(((t - w6.z) / (w6.g - w6.z) - 0.35 * a1) / 0.62, 0, 1) ^ 2.2
			p, b = niebo:Lerp(c.sr, wpada), bn * (1 - wpada)
			if t > w6.u then
				local q = wyjscie(clamp((t - w6.u - 0.006 * i) / 0.55, 0, 1), 3)
				local g = TAU * i / GWIAZD + 0.9 * (t - w6.u)
				local m2 = 1 + sin(g) ^ 2
				local A = max(2.8 * c.rk, 1.2 * c.wys) -- pętle wychodzą na boki, obok zwierzaka, nad płyty i nad głowę bramkarza, a skrzyżowanie jest za plecami
				local x = cos(g) / m2
				p = (c.sr):Lerp(c.sr + Y * (0.21 * c.wys + 0.92 * A * sin(g) * x) - s.F * (0.95 * c.rk * (1 - x * x)) + s.R * (A * x), q)
				b = 0.145 * A * (0.86 + 0.14 * sin(g * 2 + 3 * c.zg)) * min(1, q * 2)
				for ile = 1, #s.wzrost - 6 do -- BEYOND jeden pierścień, ABSOLUTE dwa na krzyż, ULTIMATE trzy
					local w = s.wzrost[6 + ile]
					local x2 = wyjscie(clamp((t - w.u - 0.006 * i) / 0.55, 0, 1), 3)
					if x2 <= 0 then break end
					local nr = i % ile
					local g2 = TAU * (i // ile) / (GWIAZD // ile) + (if nr % 2 == 0 then 0.9 else -0.9) * (t - w.u)
					local A, r = 0.80 + 0.30 * nr, c.wys -- owale jeden w drugim, każdy kręci się w inną stronę; szersze od tarczy SECRET i trochę za środkiem zwierzaka, więc nie zasłaniają pyszczka
					p = p:Lerp(c.sr + s.R * (max(1.9 * c.rk, 1.05 * r) * A * cos(g2)) + Y * (0.60 * r * (0.62 + 0.19 * nr) * sin(g2)) - s.F * (0.25 * c.rk), x2)
					b *= mix(1, 0.62 + 0.10 * ile, x2)
				end
				barwa(m, TECZA[(i + floor(c.zg * 5)) % 6 + 1])
			end
		end
		kostka(m, p, b * (1 - gladko(s.KY - 0.05, s.KY + 0.25, t)), KAT(c.zg + i, c.zg * 1.3 + i, 0))
	end
end

---------------------------------------------------------------- DIVINE i SECRET
local function kolumny(s, c) -- świt: po obu stronach orbu wstają dwie kolumny światła, potem jeszcze raz po bokach zwierzaka
	for i, m in s.kolumny do
		local str, j = if i <= 6 then -1 else 1, (i - 1) % 6
		local p, b, w
		if c.eo < 0 then
			local t0 = s.MR[7] + (if str < 0 then 0.10 else 0.36) + 0.045 * j
			w = sprezyscie(clamp((c.t - t0) / 0.20, 0, 1)) * (1 - gladko(s.AW[7] + 0.55 + 0.03 * j, s.AW[7] + 0.80 + 0.03 * j, c.t))
			p, b = s.C + s.R * (4.5 * str) - s.F * 2.6, 1.2
		elseif s.klasa == 7 then
			local t0 = s.BUM + 0.035 * j
			w = sprezyscie(clamp((c.t - t0) / 0.18, 0, 1)) * (1 - gladko(t0 + 0.80, t0 + 1.05, c.t))
			b = 0.75 + 0.30 * s.rk
			p = s.Q2 + s.R * (str * (2.3 * s.rk + 1.3)) - s.F * (1.2 * s.rk)
		else
			w = 0
		end
		kostka(m, if p then p + Y * (b * (j + 0.5)) else Vector3.zero, if p then b * (if j % 2 == 0 then 0.98 else 0.80) * w else 0, s.przod * KAT(0, 0.4 * (1 - w), 0))
	end
end
local function skrzydla(s, c) -- białe skrzydła z klocków: najpierw przy orbie, potem za plecami zwierzaka
	if #s.skrzydla == 0 then return end
	local w, sr, sk
	if c.eo < 0 then
		w = sprezyscie(clamp((c.t - s.AW[7]) / 0.34, 0, 1)) * (1 - gladko((s.MR[8] or s.WYL) + 0.05, (s.MR[8] or s.WYL) + 0.30, c.t))
		sr, sk = (c.op or s.C) - s.F * 0.25, 1.75 * max(0.1, c.ore)
	else
		w = if s.klasa == 7 then sprezyscie(clamp((c.t - s.BUM - 0.06) / 0.36, 0, 1)) * (1 - gladko(s.KY - 0.06, s.KY + 0.18, c.t)) else 0
		sr, sk = c.sr + Y * (0.06 * c.wys) - s.F * (0.65 * c.rk), 1.15 * max(c.rk, 0.42 * c.wys)
	end
	local mach = 0.16 * sin(c.zg * 3.2)
	for i, m in s.skrzydla do
		krycie(m, if w > 0.03 then 0 else 1)
		if w <= 0.03 then continue end
		local str, j = if i <= 9 then -1 else 1, (i - 1) % 9
		local rz, kol = j // 3, j % 3 -- trzy rzędy piór, każdy niższy krótszy
		local a = (0.62 - 0.40 * rz + mach) * w -- kąt uniesienia
		local d = s.R * (str * cos(a)) + Y * sin(a)
		local dl = 0.62 * (1 - 0.14 * rz)
		m.Size = V3(dl * sk * w, 0.30 * sk * w, 0.16 * sk)
		m.CFrame = CFrame.fromMatrix(sr + d * (sk * w * (0.95 + kol * dl * 0.96)) - Y * ((0.26 * rz + 0.07 * kol * kol) * sk), d * str, s.F:Cross(d * str).Unit)
	end
end
local function zacmienie(s, c) -- SECRET: czarna tarcza w złotej obręczy, za orbem i za zwierzakiem
	if not s.zacm then return end
	local w, p, r
	if c.eo < 0 then
		w = sprezyscie(clamp((c.t - s.AW[8]) / 0.36, 0, 1)) * (1 - (if s.OKO then gladko(s.OKO - 0.10, s.OKO + 0.10, c.t) else gladko(s.WYL - 0.05, s.SPAD, c.t)))
		p, r = (c.op or s.C) + c.patrz * 1.2, 2.5 * max(0.1, c.ore)
	else
		w = sprezyscie(clamp((c.t - s.BUM - 0.05) / 0.40, 0, 1)) * (1 - gladko(s.KY - 0.06, s.KY + 0.20, c.t))
		p, r = c.sr + c.patrz * (1.3 * c.rk + 0.8), max(1.35 * c.rk, 0.66 * c.wys)
		w *= c.tlo
	end
	for i, x in s.zacm do
		krycie(x.m, if w > 0.03 then 0 else 1)
		if w > 0.03 then
			x.m.Size = x.b * (r * w * (if i == 1 then 1 else 1.22 + 0.03 * sin(c.zg * 3)))
			x.m.CFrame = CFrame.lookAlong(p + c.patrz * (0.1 * i), c.patrz) * KAT(pi / 2, 0, 0)
		end
	end
end

---------------------------------------------------------------- światło i ziemia
local function swiatlo(s, c)
	local t, eo, ek, B, M = c.t, c.eo, c.ek, c.B, E.MOC[c.k]
	if s.luna then
		local p, r, m = c.op, c.ore * 2.1, 0.9
		if t >= s.SPAD and eo < 0 then
			r, m = c.RB * 1.75 * (1 + 0.10 * exp(-9 * ek)), 0.75 + 0.35 * c.napiecie
		elseif eo >= 0 and t < s.KY + 0.16 then
			p = nil
		end
		barwa(s.luna.m, B.neon)
		barwa(s.luna2.m, B.neon)
		tarcza(s.luna, (p or c.Qt) + c.patrz * 0.3, c.patrz, 0.75 * r, if p and c.ore > 0.02 then min(0.95, M.luna * m) else 0)
		tarcza(s.luna2, c.sr + c.patrz * (1.0 + 0.6 * c.rk), c.patrz, (0.80 + 0.05 * c.k) * c.wys * wyjscie(clamp(eo / 0.25, 0, 1), 3),
			if eo > 0 and t < s.KY + 0.3 then min(0.9, M.luna * (0.55 + 0.45 * exp(-1.5 * eo)) * (1 - gladko(s.KY, s.KY + 0.3, t)) * c.tlo) else 0)
		-- błysk: przy awansie, lądowaniu orbu i odsłonięciu; po przyspieszeniu gaśnie, żeby nie zrobiła się z nich seria
		local bl, br, bp = 0, 1, c.sr
		local function blysk(t0, dl, sila, r0, r1, q0)
			local q = (t - t0) / dl
			if q > 0 and q < 1 then bl, br, bp = sila * (1 - q) ^ 1.5, r0 + r1 * wyjscie(q, 3), q0 end
		end
		if c.k > 1 and c.op and eo < 0 then blysk(s.AW[c.k], 0.24 + 0.02 * c.k, 1, c.ore * 1.5, 0.5 + 0.28 * c.k, c.op) end
		if not s.szybko then blysk(s.SPAD, 0.22, 0.5, 1.2, 1.4, s.Q + Y * c.RB) end
		blysk(s.ODS - 0.02, 0.26, 0.9, 1.8, 1.0 + 0.3 * c.k, s.Q + Y * c.RB)
		if s.W0 then blysk(s.W1 - 0.04, 0.30, 0.9, 1.0 * s.rk, 1.2 * s.rk, c.sr) end
		if c.szcz and not s.szybko then blysk(c.szcz.u, 0.24, 0.40 + 0.08 * c.szcz.nr, 0.9 * c.rk, 0.8 * c.rk, c.sr) end
		blysk(s.KY + 0.10, 0.26, 0.8, 0.7, 0.5 * s.wysK, s.Q2 + Y * (0.6 * s.wysK))
		barwa(s.blysk.m, B.bl)
		tarcza(s.blysk, bp + c.patrz * 0.1, c.patrz, 0.8 * br, if s.szybko and t < s.ODS - 0.03 then 0 else bl * M.blysk)
	end
	-- krąg pod bańką i zwierzakiem, w barwie klasy
	local puls = if eo < 0 then exp(-9 * ek) else 0
	for i = 1, 2 do
		local x = s.kregi[i]
		local r = (if i == 1 then 1.0 else 1.24) * max(c.RB * 1.12, s.dane.r * c.kP * 1.45) * (1 + 0.07 * puls + 0.02 * sin(c.zg * 4 + i)) * sprezyscie(clamp((t - s.SPAD) / 0.3, 0, 1))
		local kr = c.widK * (if i == 1 then (if c.k == 1 then 0.70 else 0.95) else (if c.k >= 3 then 0.5 else 0))
		krycie(x.m, 1 - kr)
		if kr > 0.01 then
			barwa(x.m, if i == 1 then B.neon:Lerp(B.neonJ, 0.15 + 0.6 * puls) else B.neon)
			lezy(x, c.Qt, s.y + 0.07 + 0.02 * i, r)
		end
	end
	-- fale na ziemi: zatrzask, awanse, lądowanie orbu, uderzenia zwierzaka. Szary orb ma tylko cichy krąg przy zatrzasku
	local fale = {}
	local function fala(t0, r, dl, kol, p) if t0 and t >= t0 and t < t0 + dl then table.insert(fale, { (t - t0) / dl, r, kol, p or c.Qt }) end end
	fala(s.ZAT, 1.5, 0.32, E.ZATRZASK, c.G.Position)
	if M.fale > 0 then
		if eo < 0 then
			fala(s.AW[c.k], 2.2 + 0.6 * c.k, 0.45, B.neon, s.C)
			if c.k >= 5 then fala(s.AW[c.k] + 0.10, 3.4 + 0.8 * c.k, 0.60, B.neonJ, s.C) end
			fala(s.SPAD, 2.4 + 0.4 * c.k, 0.45, B.neon)
		else
			fala(s.L1, 3.4 + 0.7 * c.k, 0.50, B.neon)
			if M.fale > 1 then fala(s.L1 + 0.12, 4.6 + 1.0 * c.k, 0.65, B.neonJ) end
			for _, w in s.wzrost do
				fala(w.u, 3.0 + 3.4 * min(w.k, 5), 0.60, B.neon)
				if w.nr > 1 then fala(w.u + 0.12, 4.0 + 4.4 * min(w.k, 5), 0.80, B.neonJ) end
			end
		end
	end
	for i = 3, #s.kregi do
		local x, f = s.kregi[i], fale[#fale - (i - 3)]
		krycie(x.m, if f then 1 - 0.95 * (1 - f[1]) ^ 1.4 else 1)
		if f then
			barwa(x.m, f[3])
			lezy(x, f[4], s.y + 0.14 + 0.02 * i, 0.6 + f[2] * wyjscie(f[1], 3))
		end
	end
	-- cienie: pod kapsułą i pod orbem albo zwierzakiem
	local function cien(i, p, r, h)
		local x = s.cienie[i]
		local w = if p then clamp(1 - h / 9, 0, 1) else 0
		local jest = w > 0.02 and r > 0.05
		krycie(x.m, if jest then 1 - 0.5 * w else 1)
		if jest then lezy(x, p, s.y + 0.03 + 0.005 * i, r) end
	end
	local gp = c.G.Position
	cien(1, if c.skz > 0.05 then gp else nil, 0.46 * c.kk, max(0, gp.Y - s.y - 0.5 * c.kk))
	if eo > 0 and t < s.KY + 0.25 then
		local p = c.pop
		local gdzie = if s.boh and p then (if p.ukryty then nil else c.Qt + s.R * p.X + s.F * p.Z) else c.Qt -- pod bohaterem cień idzie razem z nim
		cien(2, gdzie, s.dane.r * c.kP * 1.05 * (1 - gladko(s.KY, s.KY + 0.25, t)), c.wzlot)
	else
		cien(2, c.op, min(c.ore, 1.4) * 0.8, if c.op then max(0, c.op.Y - s.y - c.ore) else 0)
	end
	-- lampa idzie za światłem
	if s.lampa then
		local lm, lp = 0, s.C + Y * (0.6 * s.SRED)
		if t < s.SPAD then
			lm = if c.od > 0 then 0.7 + 0.8 * exp(-5 * max(0, t - s.AW[c.k])) else 0 -- wcześniej zostawia na trawie odblask, który niczego nie znaczy
			if c.op then lp = c.op + s.F * 0.8 end
		else
			lm, lp = c.widK * (if eo > 0 then 0.6 + 1.2 * exp(-4 * eo) else 0.5 + 0.3 * c.napiecie + 0.2 * puls), c.Qt + Y * 2.2 + s.F * 1.6
		end
		barwa(s.lampa, B.kl)
		s.latarnia.CFrame = CF(lp)
		s.lampa.Brightness = lm * M.lampa
	end
end
E.ZATRZASK = S.E(RGB(255, 196, 70))

function E.rysuj(s, c)
	neutralne(s, c)
	odlamki(s, c)
	pyl(s, c)
	ogon(s, c)
	orbita(s, c)
	slup(s, c)
	falaKostek(s, c)
	promienie(s, c)
	iskry(s, c)
	konfetti(s, c)
	falaWariantu(s, c)
	krysztaly(s, c)
	nabieranie(s, c)
	grudy(s, c)
	ziemia(s, c)
	gwiazdy(s, c)
	kolumny(s, c)
	skrzydla(s, c)
	zacmienie(s, c)
	popis(s, c)
	oko(s, c)
	swiatlo(s, c)
end
return E
