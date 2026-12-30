-- Kosmos Saturn Slingshot: kopuła granatowego nieba z pikselowych pól (droga mleczna, gwiazdy), widoczna tylko od środka, i tarcza orbit na murawie: dwa koła mapy nieba, które obracają się w przeciwne strony
-- jak astrolabium. Promień 1, +Y w górę. Składa się z L.siatka(), rusza nimi Strzal.luau: kopuła rośnie z piłki jak bańka, więc najpierw widać w niej cały kosmos, a potem kamera jest w środku.
local L = require(script.Parent.Klocki)
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, pi, floor, max, abs, rad = math.sin, math.cos, math.pi, math.floor, math.max, math.abs, math.rad
local los, E = L.los, L.E
local TAU = 2 * pi
local K = {}
local function malarz(r)
	local em = L.siatka()
	L.naroza(em, r)
	local kol = {}
	return em, function(a, b, c, d, barwa) -- czworokąt
		local k = kol[barwa]
		if not k then
			k = em:AddColor(E(barwa), 1)
			kol[barwa] = k
		end
		local v1, v2, v3, v4 = em:AddVertex(a), em:AddVertex(b), em:AddVertex(c), em:AddVertex(d)
		em:SetFaceColors(em:AddTriangle(v1, v2, v3), { k, k, k })
		em:SetFaceColors(em:AddTriangle(v1, v3, v4), { k, k, k })
	end
end

---------------------------------------------------------------- kopuła
local N = 120 -- pól dookoła, po 3 stopnie
local TLO = { { 5, RGB(30, 78, 156) }, { 11, RGB(22, 56, 130) }, { 20, RGB(15, 38, 104) }, { 34, RGB(11, 27, 82) }, { 99, RGB(8, 19, 62) } } -- do ilu stopni nad horyzontem
local DROGA = { RGB(150, 214, 236), RGB(72, 150, 204), RGB(40, 98, 172), RGB(24, 62, 136) } -- droga mleczna od środka
local PYL = RGB(255, 222, 158)
local GWIAZDY = { RGB(255, 244, 214), RGB(255, 208, 104), RGB(120, 236, 228), RGB(255, 255, 255) }
local OSNOWA = V3(0.52, 0.74, 0.42).Unit -- prostopadła do płaszczyzny drogi mlecznej
local function pkt(az, el, r)
	local a, e = rad(az), rad(el)
	return V3(sin(a) * cos(e), sin(e), -cos(a) * cos(e)) * (r or 1)
end
local function pole(az, el)
	local p = pkt(az, el)
	local ziarno = los(floor(az / 6), floor(el / 6) + 3)
	local d = abs(p:Dot(OSNOWA) + 0.035 * sin(az * 0.11) + 0.05 * (ziarno - 0.5))
	if d < 0.035 and ziarno > 0.80 then return PYL end
	for i, g in { 0.035, 0.085, 0.145, 0.215 } do if d < g then return DROGA[i] end end
	for _, w in TLO do if el < w[1] then return w[2] end end
	return TLO[#TLO][2]
end
local function kopula()
	local em, plyta = malarz(1.04)
	local RZEDY = { -9 }
	for e = -6, 45, 3 do table.insert(RZEDY, e) end
	for _, e in { 54, 64, 76, 90 } do table.insert(RZEDY, e) end
	-- podszewka: gładka kopuła tuż za właściwą. Rzędy mają pola różnej szerokości, więc na ich styku zostają cienkie szpary i świeciło w nich fioletowe niebo gry
	local PODSZEWKA = { -9, 0, 8, 22, 36, 50 } -- pola do 16 stopni i promień 1,035: ich cięciwy nie wchodzą przed właściwą kopułę
	for j = 1, #PODSZEWKA - 1 do
		local e0, e1 = PODSZEWKA[j], PODSZEWKA[j + 1]
		local c
		for _, w in TLO do if (e0 + e1) / 2 < w[1] then c = w[2] break end end
		for i = 0, 23 do plyta(pkt(i * 15, e0, 1.035), pkt(i * 15 + 15, e0, 1.035), pkt(i * 15 + 15, e1, 1.035), pkt(i * 15, e1, 1.035), c) end
	end
	for i = 0, 23 do -- dno pod wyspą boiska: za jego końcem było widać fioletową równinę gry (leży 17 studów niżej)
		local a, b = pkt(i * 15, 0), pkt(i * 15 + 15, 0)
		local y = V3(0, -0.138, 0)
		plyta(a * 0.30 + y, b * 0.30 + y, b * 1.0 + y, a * 1.0 + y, TLO[2][2])
	end
	local od = os.clock()
	for j = 1, #RZEDY - 1 do
		local e0, e1 = RZEDY[j], RZEDY[j + 1]
		local n = if e0 >= 45 then 30 elseif e0 < -6 then 24 else N
		local kr = 360 / n
		local i = 0
		while i < n do
			local c = pole((i + 0.5) * kr, (e0 + e1) / 2)
			local w = 1
			while i + w < n and w < (if n == N then 7 else 2) and pole((i + w + 0.5) * kr, (e0 + e1) / 2) == c do w += 1 end
			plyta(pkt(i * kr, e0), pkt((i + w) * kr, e0), pkt((i + w) * kr, e1), pkt(i * kr, e1), c)
			i += w
		end
		if os.clock() - od > 0.006 then
			task.wait()
			od = os.clock()
		end
	end
	for i = 1, 130 do -- gwiazdy: pojedyncze piksele tuż przed kopułą, co ósma to krzyżyk
		local az, el = los(i, 1) * 360, 4 + 58 * los(i, 2) ^ 1.2
		local b = 0.26 + 0.44 * los(i, 3) ^ 3
		local s = cos(rad(el))
		local c = GWIAZDY[i % 4 + 1]
		local function kw(bx, by) plyta(pkt(az - bx / s, el - by, 0.968), pkt(az + bx / s, el - by, 0.968), pkt(az + bx / s, el + by, 0.968), pkt(az - bx / s, el + by, 0.968), c) end
		if i % 8 == 0 then
			kw(0.95, 0.20)
			kw(0.20, 0.95)
		else
			kw(b / 2, b / 2)
		end
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end

---------------------------------------------------------------- tarcza orbit: 1 zewnętrzna (podziałka i znaki), 2 wewnętrzna (orbity, gwiazda, kocie gwiazdozbiory)
local GRANAT, GRANAT2, ZLOTO, KREM, TURKUS, BLEKIT, RUDY = RGB(16, 30, 92), RGB(11, 22, 72), RGB(255, 204, 84), RGB(255, 240, 200), RGB(70, 226, 214), RGB(58, 112, 224), RGB(255, 138, 70)
local GLOWA = { -- kocia głowa z gwiazd: punkty i połączenia (jednostki koła, środek 0)
	{ -0.090, 0.075 }, { -0.105, -0.085 }, { -0.045, -0.035 }, { 0.045, -0.035 }, { 0.105, -0.085 }, { 0.090, 0.075 }, { 0, 0.115 },
}
local function tarcza(ktora)
	local em, plyta = malarz(1.01)
	local function b(r, a, y) return V3(r * cos(a), y, r * sin(a)) end
	local function luk(r0, r1, a0, a1, y, c) plyta(b(r0, a0, y), b(r0, a1, y), b(r1, a1, y), b(r1, a0, y), c) end -- przodem w górę
	local function krag(r0, r1, n, y, c, wyp) -- c: lista barw na przemian; wyp: jaka część segmentu jest zamalowana (1: linia ciągła)
		for i = 1, n do luk(r0, r1, TAU * (i - 1) / n, TAU * (i - 1 + (wyp or 1)) / n, y, c[i % #c + 1]) end
	end
	local function gwiazda(x, z, r, y, c) plyta(V3(x - r, y, z), V3(x, y, z + r), V3(x + r, y, z), V3(x, y, z - r), c) end
	local function kreska(x0, z0, x1, z1, g, y, c)
		local d = V3(x1 - x0, 0, z1 - z0)
		local n = V3(-d.Z, 0, d.X).Unit * g
		local p, q = V3(x0, y, z0) + d.Unit * 0.018, V3(x1, y, z1) - d.Unit * 0.018
		plyta(p - n, p + n, q + n, q - n, c)
	end
	if ktora == 1 then
		krag(0.64, 0.985, 48, 0, { GRANAT, GRANAT2 })
		krag(0.965, 1.0, 48, 0.5, { ZLOTO })
		krag(0.885, 0.900, 48, 0.5, { KREM }, 0.62)
		krag(0.655, 0.675, 48, 0.5, { ZLOTO })
		for i = 1, 72 do -- podziałka
			local a, gr = TAU * i / 72, if i % 6 == 0 then 0.011 else 0.005
			luk(if i % 6 == 0 then 0.905 else 0.932, 0.965, a - gr, a + gr, 0.5, if i % 6 == 0 then KREM else ZLOTO)
		end
		for i = 1, 12 do -- znaki: planety i gwiazdki na przemian
			local a = TAU * (i + 0.5) / 12
			local x, z = 0.78 * cos(a), 0.78 * sin(a)
			if i % 2 == 0 then
				gwiazda(x, z, 0.050, 0.5, KREM)
			else
				local c = ({ RUDY, TURKUS, ZLOTO })[(i // 2) % 3 + 1]
				for j = 0, 3 do plyta(V3(x, 0.5, z), V3(x, 0.5, z) + b(0.042, TAU * (j + 1) / 8 * 2, 0), V3(x, 0.5, z) + b(0.042, TAU * (j + 0.5) / 8 * 2, 0), V3(x, 0.5, z) + b(0.042, TAU * j / 4, 0), c) end
				if c == ZLOTO then kreska(x - 0.09, z - 0.02, x + 0.09, z + 0.02, 0.007, 0.8, KREM) end
			end
		end
	else
		krag(0, 0.64, 24, 0, { GRANAT2, GRANAT })
		krag(0.500, 0.516, 40, 0.5, { TURKUS }, 0.68)
		krag(0.340, 0.354, 32, 0.5, { ZLOTO }, 0.68)
		krag(0.190, 0.202, 20, 0.5, { RUDY }, 0.68)
		for i = 1, 8 do -- ośmioramienna gwiazda
			local a = TAU * i / 8
			local r = if i % 2 == 0 then 0.150 else 0.090
			plyta(V3(0, 0.6, 0), b(0.034, a + 0.39, 0.6), b(r, a, 0.6), b(0.034, a - 0.39, 0.6), if i % 2 == 0 then ZLOTO else KREM)
		end
		for i = 0, 2 do -- trzy kocie głowy z gwiazd, uszami od środka
			local a = TAU * i / 3 + 0.4
			local cx, cz = 0.425 * cos(a), 0.425 * sin(a)
			local fi = a + pi / 2
			local pt = {}
			for j, q in GLOWA do pt[j] = { cx + (q[1] * cos(fi) - q[2] * sin(fi)) * 0.72, cz + (q[1] * sin(fi) + q[2] * cos(fi)) * 0.72 } end
			for j, q in pt do
				local d = pt[j % #pt + 1]
				kreska(q[1], q[2], d[1], d[2], 0.0035, 0.7, BLEKIT)
				gwiazda(q[1], q[2], if j % 2 == 0 then 0.015 else 0.011, 0.8, KREM)
			end
		end
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end

-- Każda siatka powstaje raz, a sceny dostają kopie. Nazwa pliku zaczyna się od „Dane”, więc Skladanka dzieli go między gola i obronę i drugi wynik nie buduje kosmosu od nowa.
local wzory = {}
local function raz(nazwa, buduj)
	while wzory[nazwa] == "budowa" do task.wait() end
	if not wzory[nazwa] then
		wzory[nazwa] = "budowa"
		local ok, m = pcall(buduj)
		wzory[nazwa] = if ok then m else nil
		if not ok then error(m, 0) end
	end
	return wzory[nazwa]:Clone()
end
function K.kopula() return raz("kopula", kopula) end
function K.tarcza(ktora) return raz("tarcza" .. ktora, function() return tarcza(ktora) end) end
return K
