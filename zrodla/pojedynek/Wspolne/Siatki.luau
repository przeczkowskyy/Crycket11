--!native
--!optimize 2
-- Siatki pojedynku: piłka, a z kostek i pikselowych pól (styl MIX) ognista łapa, odcisk, kręgi, księżyc i niebo.
-- Barwy są w wierzchołkach. Wzory płaskie leżą w XZ i mają promień 1; łapa leży w XY, przodem do +Z.
local AssetService = game:GetService("AssetService")
local L = require(script.Parent.Klocki)
local gladko, mix = L.gladko, L.mix
local V3, RGB = Vector3.new, Color3.fromRGB
local sin, cos, pi, min, max = math.sin, math.cos, math.pi, math.min, math.max
local TAU = 2 * pi
local S = {}

local E = L.E -- barwa z ekranu → barwa do wpisania w materiał Neon
S.E = E
local function nowa(r)
	local em = L.siatka()
	L.naroza(em, r)
	return em
end
local function gotowa(em, przezr, dwie)
	local m = L.czesc(em, Enum.Material.Neon, przezr or 0.02)
	if dwie then m.DoubleSided = true end
	return m
end

---------------------------------------------------------------- piłka: 12 pięciokątów i 20 sześciokątów na kuli o średnicy 1
local PHI = (1 + math.sqrt(5)) / 2
local IKO = {}
for _, a in { -1, 1 } do
	for _, b in { -PHI, PHI } do
		table.insert(IKO, V3(0, a, b).Unit)
		table.insert(IKO, V3(a, b, 0).Unit)
		table.insert(IKO, V3(b, 0, a).Unit)
	end
end
S.IKO = IKO
local IKO_KR, IKO_SC = {}, {}
for i = 1, 12 do
	for j = i + 1, 12 do
		if IKO[i]:Dot(IKO[j]) > 0.4 then
			table.insert(IKO_KR, { i, j })
			for k = j + 1, 12 do
				if IKO[i]:Dot(IKO[k]) > 0.4 and IKO[j]:Dot(IKO[k]) > 0.4 then table.insert(IKO_SC, { i, j, k }) end
			end
		end
	end
end
S.IKO_KRAWEDZIE = IKO_KR
function S.pilka()
	local em = L.siatka()
	local srodki = {}
	for _, p in IKO do table.insert(srodki, { p, 2.327, true }) end
	for _, f in IKO_SC do table.insert(srodki, { (IKO[f[1]] + IKO[f[2]] + IKO[f[3]]).Unit, 2.267, false }) end
	local bialy, szary, granat = RGB(255, 246, 226), RGB(150, 96, 70), RGB(74, 36, 40)
	local N, pam = 18, {}
	local function punkt(p)
		p = p.Unit
		local id = string.format("%.4f,%.4f,%.4f", p.X, p.Y, p.Z)
		if not pam[id] then
			local b1, b2, pi5 = -9, -9, false
			for _, s in srodki do
				local w = p:Dot(s[1]) / s[2]
				if w > b1 then b1, b2, pi5 = w, b1, s[3] elseif w > b2 then b2 = w end
			end
			local szew = 1 - gladko(0.0008, 0.0060, b1 - b2)
			local c = (if pi5 then granat else bialy):Lerp(if pi5 then RGB(255, 170, 80) else szary, szew)
			pam[id] = { em:AddVertex(p * (0.5 - 0.006 * szew)), em:AddColor(c, 1) }
		end
		return pam[id]
	end
	for _, f in IKO_SC do
		local A, B, C = IKO[f[1]], IKO[f[2]], IKO[f[3]]
		if (B - A):Cross(C - A):Dot(A) < 0 then B, C = C, B end
		local function q(i, j) return punkt(A + (B - A) * (i / N) + (C - A) * (j / N)) end
		for i = 0, N - 1 do
			for j = 0, N - 1 - i do
				local a, b, c = q(i, j), q(i + 1, j), q(i, j + 1)
				em:SetFaceColors(em:AddTriangle(a[1], b[1], c[1]), { a[2], b[2], c[2] })
				if i + j < N - 1 then
					local d = q(i + 1, j + 1)
					em:SetFaceColors(em:AddTriangle(b[1], d[1], c[1]), { b[2], d[2], c[2] })
				end
			end
		end
	end
	return L.czesc(em, Enum.Material.SmoothPlastic, 0)
end


---------------------------------------------------------------- kręgi i tarcze z kwadratowych pól
-- krąg z dowolnym rozkładem barwy i krycia: {promień, kolor, krycie, ile dziur}. Mocne pasy to klocki, słabe to płaskie pola, a prawie niewidoczne znikają.
local POLA = 26 -- pól na średnicy
function S.krag(pasy)
	local r = 1.35
	local n = math.round(POLA * r)
	local kr = 2 * r / n
	local function wPunkcie(q, f)
		if q > pasy[#pasy][1] or q < pasy[1][1] then return 0, nil end
		local i = 1
		while pasy[i + 1][1] < q do i += 1 end
		local a, b = pasy[i], pasy[i + 1]
		local x = (q - a[1]) / max(1e-6, b[1] - a[1])
		local p = if x < 0.5 then a else b
		return mix(a[3], b[3], x) * (if p[4] then 1 - p[4] * (0.5 + 0.5 * sin(f * 7 + 2 * sin(3 * f))) else 1), (if a[3] > b[3] then a else b)[2]
	end
	return L.plaskorzezba(n, r, function(x, y)
		local q, f = math.sqrt(x * x + y * y), math.atan2(-y, x)
		local a, c = 0, nil
		for i = -2, 2 do -- cienki krąg ma zostać pełny, więc liczy się najmocniejsze miejsce w całym polu
			local b, d = wPunkcie(max(0, q + i * 0.24 * kr), f)
			if b > a then a, c = b, d end
		end
		if a < 0.28 then return nil end
		if a > 0.75 then return E(c), 0.45 * kr, 1 end
		return E(c), 0, 0.25 * math.ceil(a * 4)
	end, { lezy = true, tyl = 0 })
end

---------------------------------------------------------------- barwy ognia i kształty z gładkiej sumy kół
local ZOLTY, ZLOTO, POMAR, CZERW, KARMIN, MAGENTA = RGB(255, 232, 150), RGB(255, 196, 78), RGB(255, 128, 36), RGB(240, 64, 34), RGB(214, 26, 66), RGB(190, 34, 150)
-- kontur: odległość brzegu od środka w N kierunkach; koła = {x, y, promień}, `m` wygładza ich łączenie
local function kontur(kola, m, N)
	local R = {}
	for i = 0, N - 1 do
		local f = i / N * TAU
		local kx, ky = cos(f), sin(f)
		local r = 0
		for q = 0, 140 do -- najdalszy punkt nadal w środku kształtu
			local x = q / 140 * 1.6
			local d = 9
			for _, k in kola do
				local e = math.sqrt((kx * x - k[1]) ^ 2 + (ky * x - k[2]) ^ 2) - k[3]
				local h = max(m - math.abs(d - e), 0) / m
				d = min(d, e) - h * h * m / 4
			end
			if d < 0 then r = x end
		end
		R[i] = r
	end
	for _ = 1, 3 do -- schodki próbkowania
		local G = {}
		for i = 0, N - 1 do G[i] = (R[(i - 1) % N] + 2 * R[i] + R[(i + 1) % N]) / 4 end
		R = G
	end
	return R
end
-- wypukły kształt z pierścieni {udział promienia, barwa, krycie, druga barwa, siła wzoru}; leży w XY przodem do +Z
local function wypukly(kola, m, wys, pasy, ziarno, plasko)
	local N, r, kr = 72, 1.31, 0.09
	local R = kontur(kola, m, N)
	return L.plaskorzezba(math.round(2 * r / kr), r, function(x, y)
		local f = (math.atan2(y, x) / TAU * N) % N
		local i = f // 1
		local q = math.sqrt(x * x + y * y) / max(1e-3, mix(R[i], R[(i + 1) % N], f - i))
		if q > 1 then return nil end
		local p = pasy[1]
		for _, d in pasy do if d[1] <= q then p = d end end
		local c = p[2]
		if p[4] then -- wzór stopionego złota: kilka fal o różnych kierunkach
			local w = 0.5 + 0.5 * sin(x * 9 + ziarno + 2.2 * sin(y * 7 + ziarno * 2)) * cos(y * 10 - ziarno + 1.8 * sin(x * 6))
			if w > 0.62 then c = c:Lerp(p[4], p[5]) end
		end
		return E(c), if plasko then 0.5 * kr else max(0.5, math.ceil(wys * math.sqrt(1 - q ^ 2.4) / kr)) * kr
	end, { polowa = 2, lezy = plasko, tyl = if plasko then 0 else nil })
end

---------------------------------------------------------------- łapa: poduszki i ciało (jednostka = pół wysokości dłoni)
local PODUSZKA = { { 0, 0.16, 0.30 }, { -0.33, -0.17, 0.23 }, { 0.33, -0.17, 0.23 }, { 0, -0.10, 0.27 } }
local OPUSZEK = { { 0, 0.05, 0.19 }, { 0, -0.05, 0.20 } }
S.PALCE = { { -0.70, 0.36, 30, 0.96 }, { -0.27, 0.78, 9, 1.08 }, { 0.27, 0.78, -9, 1.08 }, { 0.70, 0.36, -30, 0.96 } } -- x, y, obrót, wielkość
local CIALO = { { 0, RGB(250, 92, 30), 0.86, POMAR, 0.8 }, { 0.45, RGB(250, 92, 30), 0.86, POMAR, 0.8 }, { 0.72, POMAR, 0.86, CZERW, 0.7 }, { 0.90, POMAR, 0.90, ZLOTO, 0.8 }, { 0.965, ZLOTO, 0.95 }, { 1, POMAR, 0.80 }, { 1.05, KARMIN, 0.45 }, { 1.17, MAGENTA, 0 } }
function S.dlon() return wypukly({ { 0, 0.08, 0.70 }, { -0.40, -0.12, 0.44 }, { 0.40, -0.12, 0.44 }, { 0, -0.55, 0.46 }, { 0, -0.92, 0.36 } }, 0.35, 0.26, CIALO, 0.6) end
function S.palec() return wypukly({ { 0, 0.04, 0.335 }, { 0, -0.14, 0.31 } }, 0.15, 0.22, CIALO, 3.1) end

---------------------------------------------------------------- pieczęć na posadzce, płomienne łuki i kręgi
function S.odcisk(nr) -- płaskie części odcisku łapy: 0 poduszka, 1–4 palce; leżą w XZ, palcami od widza
	return wypukly(if nr == 0 then PODUSZKA else OPUSZEK, 0.2, 0, { { 0, ZLOTO, 0.75 }, { 0.8, ZLOTO, 0.85 }, { 0.93, ZOLTY, 1 }, { 1, ZOLTY, 0.9 }, { 1.05, POMAR, 0.35 }, { 1.16, CZERW, 0 } }, 1, true)
end
function S.plama() return S.krag({ { 0, RGB(255, 150, 60), 0.62 }, { 0.12, RGB(255, 140, 54), 0.52 }, { 0.3, RGB(244, 104, 44), 0.30 }, { 0.6, RGB(220, 60, 50), 0.10 }, { 1, RGB(200, 40, 60), 0 } }, 48) end
-- kręgi wody: wąski jasny grzbiet między ciemniejszymi zboczami; gr = szerokość
function S.kragWody(gr)
	local a, b, c = RGB(16, 120, 160), RGB(70, 214, 222), RGB(226, 255, 252)
	return S.krag({ { 1 - gr, a, 0 }, { 1 - 0.55 * gr, a, 0.40, 0.4 }, { 1 - 0.28 * gr, b, 0.85, 0.2 }, { 1 - 0.14 * gr, c, 1 }, { 1 - 0.04 * gr, b, 0.80 }, { 1 + 0.10 * gr, a, 0 } }, 96)
end
function S.kaluza() return S.krag({ { 0, RGB(30, 150, 180), 0.62 }, { 0.6, RGB(34, 164, 190), 0.62 }, { 0.90, RGB(60, 200, 212), 0.64 }, { 0.955, RGB(190, 248, 250), 0.80, 0.35 }, { 0.985, RGB(255, 255, 255), 0.95, 0.35 }, { 1.01, RGB(90, 210, 226), 0 } }, 96) end
function S.obrecz(c, gr, dziury) return S.krag({ { 1 - gr, c, 0 }, { 1 - 0.8 * gr, c, 0.9, dziury }, { 1 - 0.2 * gr, c, 0.95, dziury }, { 1, c, 0 } }, 96) end
-- Księżyc: ciepła tarcza z kraterami; leży w XY, promień 1.
function S.ksiezyc(jasny, ciemny, _, nazwa)
	local KR = { { -0.35, 0.30, 0.24 }, { 0.28, 0.42, 0.16 }, { 0.10, -0.05, 0.30 }, { -0.48, -0.30, 0.18 }, { 0.50, -0.20, 0.20 }, { 0.05, -0.58, 0.17 } }
	local m = L.plaskorzezba(22, 1, function(x, y)
		if x * x + y * y > 1 then return nil end
		for _, q in KR do if (x - q[1]) ^ 2 + (y - q[2]) ^ 2 < q[3] ^ 2 then return E(ciemny or RGB(226, 178, 128)), 0.04 end end
		return E(jasny or RGB(255, 226, 170)), 0.09
	end, { polowa = 2.3 })
	m.Name = nazwa or "Ksiezyc"
	return m
end
function S.niebo(r, dol, gora, pasy, dookola) -- dookola: pełny walec, inaczej tylko połowa przed kamerą
	local em, A, R = nowa(r), 40, 28
	local v, k = {}, {}
	for j = 0, A do
		v[j], k[j] = {}, {}
		local f = if dookola then 2 * pi * (j / A) else pi + pi * (j / A)
		for i = 0, R do
			local x = i / R
			v[j][i] = em:AddVertex(V3(cos(f) * r, mix(dol, gora, x), sin(f) * r))
			local c = pasy[1][2]
			for q = 2, #pasy do c = c:Lerp(pasy[q][2], gladko(pasy[q - 1][1], pasy[q][1], x)) end
			k[j][i] = em:AddColor(c, 1)
		end
	end
	for j = 0, A - 1 do
		for i = 0, R - 1 do
			em:SetFaceColors(em:AddTriangle(v[j][i], v[j + 1][i], v[j][i + 1]), { k[j][i], k[j + 1][i], k[j][i + 1] })
			em:SetFaceColors(em:AddTriangle(v[j + 1][i], v[j + 1][i + 1], v[j][i + 1]), { k[j + 1][i], k[j + 1][i + 1], k[j][i + 1] })
		end
	end
	return gotowa(em, 0, true)
end

return S
