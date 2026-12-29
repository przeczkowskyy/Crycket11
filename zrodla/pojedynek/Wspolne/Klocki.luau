--!native
--!optimize 2
-- Klocki do efektów: krzywe, losowość z numeru, przełożenie sceny na boisko, siatki, a z kostek (styl MIX): Wstega, Smuga i dysk, Siec (pioruny,
-- płomienie, macki) oraz plaskorzezba (kręgi, tarcze i odciski z pikseli). Większe rzeczy (rój, dym, płomień, wybuch, rzeźby, napisy): Mix.luau.
-- Zasady i pułapki: .claude/skills/animacje-i-efekty/references/plynny-efekt.md
local AssetService = game:GetService("AssetService")
local V3, CF = Vector3.new, CFrame.new
local sin, cos, abs, max, min, pi = math.sin, math.cos, math.abs, math.max, math.min, math.pi
local TAU = 2 * pi

local Klocki = {}
---------------------------------------------------------------- krzywe
local function gladko(a, b, t)
	local x = math.clamp((t - a) / (b - a), 0, 1)
	return x * x * x * (x * (x * 6 - 15) + 10)
end
local function udzial(a, b, t) return math.clamp((t - a) / (b - a), 0, 1) end
local function wyjscie(x, p) return 1 - (1 - x) ^ (p or 4) end
local function sprezyscie(x)
	if x <= 0 then return 0 elseif x >= 1 then return 1 end
	return 1 + 2.4 * (x - 1) ^ 3 + 1.4 * (x - 1) ^ 2
end
local function mix(a, b, x) return a + (b - a) * x end
local function los(i, k)
	local x = sin(i * 127.1 + k * 311.7) * 43758.5453
	return x - math.floor(x)
end
-- Gładka krzywa przez klucze {czas, wartości…} (Hermite, ciągła prędkość).
local function klucze(tab, t, kol)
	local n = #tab
	if t <= tab[1][1] then return tab[1][kol] end
	if t >= tab[n][1] then return tab[n][kol] end
	local i = 1
	while tab[i + 1][1] < t do i += 1 end
	local function nach(j)
		if j <= 1 or j >= n then return 0 end
		local a = (tab[j][kol] - tab[j - 1][kol]) / (tab[j][1] - tab[j - 1][1])
		local b = (tab[j + 1][kol] - tab[j][kol]) / (tab[j + 1][1] - tab[j][1])
		if a * b <= 0 then return 0 end
		return 2 * a * b / (a + b) -- średnia harmoniczna: bez przestrzeleń
	end
	local h = tab[i + 1][1] - tab[i][1]
	local x = (t - tab[i][1]) / h
	local x2, x3 = x * x, x * x * x
	return (2 * x3 - 3 * x2 + 1) * tab[i][kol] + (x3 - 2 * x2 + x) * h * nach(i)
		+ (-2 * x3 + 3 * x2) * tab[i + 1][kol] + (x3 - x2) * h * nach(i + 1)
end

---------------------------------------------------------------- przełożenie sceny na boisko
-- Strzał i obrona liczą wszystko w układzie sceny: strzelec stoi w U.O, bramka w U.BRAMA. Bramka na boisku stoi w tym samym miejscu,
-- a gracz gdziekolwiek. Dlatego część przy strzelcu jest przesuwana sztywno do gracza (A), część przy bramce zostaje, a droga
-- między nimi rozciąga się płynnie. Włącza to init.luau tylko na czas rysowania strzelca i strzału.
local prz
local U0, U1 = 0.16, 0.86 -- od jakiej części drogi zaczyna się rozciąganie i gdzie się kończy
local function waga(p)
	local x = math.clamp(((p - prz.B):Dot(prz.F) / prz.D - U0) / (U1 - U0), 0, 1)
	return x * x * (3 - 2 * x)
end
local function PP(p) -- punkt sceny → punkt na boisku
	if not prz then return p end
	local w = waga(p)
	if w >= 1 then return p end
	local q = prz.A * p
	return if w <= 0 then q else q:Lerp(p, w)
end
local function obrot(p) -- obrót sceny w tym miejscu: przy strzelcu taki jak kotka, przy bramce żaden, w drodze zgodny z kierunkiem lotu
	local w = waga(p)
	if w <= 0 then return prz.A.Rotation elseif w >= 1 then return CFrame.identity end
	local f = prz.F
	local d = (PP(p + f * 0.05) - PP(p - f * 0.05)) * V3(1, 0, 1)
	if d.Magnitude < 1e-3 then return prz.A.Rotation:Lerp(CFrame.identity, w) end
	return CFrame.lookAlong(Vector3.zero, d) * CFrame.lookAlong(Vector3.zero, f):Inverse()
end
local function WW(cf) -- ustawienie bryły w scenie → ustawienie na boisku
	if not prz then return cf end
	local p = cf.Position
	return CF(PP(p)) * obrot(p) * cf.Rotation
end
local function wektor(p, d) -- prędkość w punkcie p
	if not prz then return d end
	return (PP(p + d * 0.02) - PP(p - d * 0.02)) / 0.04
end
-- x: { A, B, F, D } — przesunięcie do gracza, piłka przy kopnięciu, kierunek strzału, długość drogi; nil wyłącza
function Klocki.przeloz(x) prz = x end
-- Odwrotność PP: punkt sceny, który po przełożeniu trafia dokładnie w punkt boiska q. x jak wyżej, domyślnie bieżące przełożenie.
-- Dla każdej wagi w punkt wynika wprost z (1 − w)·A·p + w·p = q, więc szukamy jednej liczby (połowienie). Metoda Newtona gubiła się
-- przy strzałach z daleka: piłka skakała nawet o 40 studów. Pilnuje tego narzedzia/podglad/tor_test.py.
function Klocki.doSceny(q, x)
	x = x or prz
	if not x then return q end
	local A, B, F, D = x.A, x.B, x.F, x.D
	local c, sn, o = A.XVector.X, A.XVector.Z, A.Position
	local function punkt(w)
		local v = 1 - w
		local a, b = v * c + w, v * sn
		local X, Z, m = q.X - v * o.X, q.Z - v * o.Z, math.max(a * a + b * b, 1e-4)
		return V3((a * X + b * Z) / m, q.Y - v * o.Y, (a * Z - b * X) / m)
	end
	local lo, hi = 0, 1
	for _ = 1, 26 do
		local w = (lo + hi) / 2
		local s = math.clamp(((punkt(w) - B):Dot(F) / D - U0) / (U1 - U0), 0, 1)
		if s * s * (3 - 2 * s) > w then lo = w else hi = w end
	end
	if hi == 1 then return q end -- przy bramce nic się nie przekłada
	return punkt(if lo == 0 then 0 else (lo + hi) / 2)
end
function Klocki.kameraSceny(p, kcf) -- gdzie stoi kamera, gdy patrzeć na nią z układu sceny w okolicy punktu p
	if not prz then return kcf end
	return CF(p) * obrot(p):Inverse() * CF(-PP(p)) * kcf
end
Klocki.P, Klocki.W, Klocki.obrot = PP, WW, function(p) return if prz then obrot(p) else CFrame.identity end
-- Rysowanie rzeczy, której punkty są już policzone na boisku (smok: stała długość z każdego miejsca): w środku f() nic się nie przekłada.
function Klocki.naBoisku(f)
	local bylo = prz
	prz = nil
	f()
	prz = bylo
end

---------------------------------------------------------------- siatki
-- Edytowalnych siatek może być u gracza naraz tylko kilka (pomiar w Play: 8), dlatego wszyscy biorą je z tej kolejki.
-- Miejsce zwalnia czesc() albo zywa(). Po 4 s czekania siatka i tak powstaje, żeby dwie budowy nie zablokowały się nawzajem.
shared.C11Siatki = shared.C11Siatki or {} -- wspólne także dla kopii modułów, które robi Skladanka
shared.C11Naraz = shared.C11Naraz or 5 -- na starcie gry, gdy ekran jest zasłonięty, więcej (Mieszanka.szybko)
local otwarte = shared.C11Siatki
local function wolne()
	local n = 0
	for em, od in otwarte do if os.clock() - od > 6 then otwarte[em] = nil else n += 1 end end
	return n < shared.C11Naraz
end
function Klocki.siatka()
	if shared.C11Klatka and shared.C11Klatka == coroutine.running() then warn(debug.traceback("Siatka powstaje w środku klatki gry")) end
	local od = os.clock()
	local cierpliwosc = if shared.C11Naraz > 5 then 9 else 4 -- na starcie w kolejce stoi plac, łąka i cztery kotki naraz, a zacięcie silnika nie może wpuścić ich ponad limit
	while not wolne() and os.clock() - od < cierpliwosc do task.wait() end
	local em = AssetService:CreateEditableMesh()
	while not em and os.clock() - od < cierpliwosc + 8 do -- pamięć zwalnia się przy sprzątaniu
		task.wait(0.1)
		em = AssetService:CreateEditableMesh()
	end
	assert(em, "za mało pamięci na siatkę")
	otwarte[em] = os.clock()
	return em
end
-- Niewidoczne naroża: środek siatki zostaje w zerze, a rozmiar jest stały.
function Klocki.naroza(em, r)
	local k = em:AddColor(Color3.new(), 0)
	for _, z in { -r, r } do -- po jednym trójkącie o zerowym polu w obu narożnikach: jeden długi było widać jako czarną kreskę
		local p = V3(z, z, z)
		em:SetFaceColors(em:AddTriangle(em:AddVertex(p), em:AddVertex(p), em:AddVertex(p)), { k, k, k })
	end
end
-- Siatka, której wierzchołki ruszamy w trakcie: kopia o stałym rozmiarze (te same numery, dużo mniej pamięci).
function Klocki.zywa(em)
	local kopia = AssetService:CreateEditableMeshAsync(Content.fromObject(em), { FixedSize = true })
	otwarte[em] = nil
	assert(kopia, "za mało pamięci na żywą siatkę")
	em:Destroy()
	return kopia
end
-- Zderzeń z siatkami gra nie używa (ruch liczą listy kół i prostokątów). Bez tego silnik liczył każdej dokładny kształt: 3000 trójkątów 85 ms zamiast 30 (pomiar w Play 29.12.2026).
local BEZ_ZDERZEN = { CollisionFidelity = Enum.CollisionFidelity.Box }
function Klocki.czesc(em, material, przezr, zywa)
	local zrodlo
	if zywa then
		zrodlo = Content.fromObject(em)
	else
		-- Limit pamięci EditableMesh u gracza jest mały (w Studio w Edit nie działa, więc błąd widać dopiero w Play).
		-- Siatka, która się nie zmienia, przechodzi na zwykłą zawartość, a edytowalna kopia jest zwalniana.
		local wynik, zawartosc
		for i = 1, 6 do -- brak pamięci mija po sprzątaniu, a jedna nieudana siatka zatrzymuje start gry albo cały skill
			wynik, zawartosc = AssetService:CreateDataModelContentAsync(Content.fromObject(em))
			if wynik == Enum.CreateContentResult.Success then break end
			otwarte[em] = os.clock()
			task.wait(0.25 * i)
		end
		otwarte[em] = nil
		if wynik ~= Enum.CreateContentResult.Success then em:Destroy() end -- odrzucona siatka też zwalnia miejsce od razu, a nie dopiero przy sprzątaniu
		assert(wynik == Enum.CreateContentResult.Success, "siatka: " .. tostring(wynik))
		em:Destroy()
		zrodlo = zawartosc
	end
	local m = AssetService:CreateMeshPartAsync(zrodlo, BEZ_ZDERZEN)
	m.Anchored, m.CanCollide, m.CanTouch, m.CanQuery, m.CastShadow = true, false, false, false, false
	m.Material, m.Transparency = material, przezr
	m.Color = Color3.new(1, 1, 1)
	return m
end


---------------------------------------------------------------- barwy i kostki (styl MIX)
-- Neon z bloomem rozjaśnia barwy (pomiar w references/walka.md): podajemy kolor z ekranu, tu liczymy ten do wpisania.
local EKRAN = { { 0, 0 }, { 17, 20 }, { 38, 42 }, { 68, 62 }, { 165, 98 }, { 205, 112 }, { 226, 140 }, { 242, 154 }, { 255, 184 } }
local function skladowa(x)
	x *= 255
	for i = 2, #EKRAN do
		local a, b = EKRAN[i - 1], EKRAN[i]
		if x <= b[1] then return mix(mix(a[2], b[2], (x - a[1]) / (b[1] - a[1])), x, 0.40) / 255 end
	end
	return 0.8
end
local function E(c) return Color3.new(skladowa(c.R), skladowa(c.G), skladowa(c.B)) end
Klocki.E = E

-- Ruch wielu części naraz: między zbieraj() a oddaj() (robi to init.luau) `L.stan(część, cf)` tylko zapisuje miejsce, a oddaj() przesuwa wszystkie
-- jednym BulkMoveTo. Poza tym czasem stan() to zwykłe przypisanie CFrame. cf jest już na boisku: L.stan(m, L.W(cf)).
local zbiera, ileRuch = false, 0
local ruch, gdzieRuch = {}, {}
function Klocki.zbieraj() zbiera, ileRuch = true, 0 end
function Klocki.stan(m, cf)
	if not zbiera then
		m.CFrame = cf
		return
	end
	ileRuch += 1
	ruch[ileRuch], gdzieRuch[ileRuch] = m, cf
end
function Klocki.oddaj()
	zbiera = false
	for i = #ruch, ileRuch + 1, -1 do ruch[i], gdzieRuch[i] = nil, nil end
	if ileRuch > 0 then workspace:BulkMoveTo(ruch, gdzieRuch, Enum.BulkMoveMode.FireCFrameChanged) end
end

-- PIKSELOWA PŁASKORZEŹBA: siatka z kostek o boku 2r / n. f(x, y) w środku pola → barwa (gotowa dla materiału), wysokość, krycie albo nil (puste pole).
-- o: { lezy = w XZ, przodem w górę (inaczej w XY, przodem do +Z), tyl = głębokość tyłu (domyślnie −wysokość, więc widać z obu stron; false = bez tyłu),
--      mat, ny = pól w pionie (domyślnie n), polowa = pół boku całej siatki (domyślnie r) }
local BOKI4 = { { 1, 0, 0.74 }, { -1, 0, 0.70 }, { 0, 1, 1 }, { 0, -1, 0.56 } }
local function numer(c, a) return ((c.R * 255 // 1 * 256 + c.G * 255 // 1) * 256 + c.B * 255 // 1) * 128 + a * 100 // 1 end
function Klocki.plaskorzezba(n, r, f, o)
	o = o or {}
	local em, kr, m = Klocki.siatka(), 2 * r / n, o.ny or n
	Klocki.naroza(em, o.polowa or r)
	local function pkt(x, y, z) return if o.lezy then V3(x, z, -y) else V3(x, y, z) end
	local pole, barwy, przezr = {}, {}, 0
	local function barwa(c, a, m)
		local id = numer(c, a) + m
		if not barwy[id] then barwy[id] = em:AddColor(Color3.new(c.R * m, c.G * m, c.B * m), a) end
		return barwy[id]
	end
	local function sciana(a, b, c, d, k, ku)
		if (b - a):Cross(c - a):Dot(ku) < 0 then b, d = d, b end
		local va, vb, vc, vd = em:AddVertex(a), em:AddVertex(b), em:AddVertex(c), em:AddVertex(d)
		em:SetFaceColors(em:AddTriangle(va, vb, vc), { k, k, k })
		em:SetFaceColors(em:AddTriangle(va, vc, vd), { k, k, k })
	end
	local od = os.clock()
	for i = 1, n do
		if os.clock() - od > 0.006 then -- długa budowa oddaje klatkę
			task.wait()
			od = os.clock()
		end
		pole[i] = {}
		for j = 1, m do
			local c, h, a = f(-r + (i - 0.5) * kr, (j - 0.5 - m / 2) * kr)
			if c then
				a = a or 1
				if a < 1 then przezr = 0.02 end
				pole[i][j] = { c = c, h = h or 0, a = a, id = numer(c, a) * 16384 + (h or 0) * 1000 // 1 }
			end
		end
	end
	local function X(i) return -r + (i - 1) * kr end
	local function Y(j) return (j - 1 - m / 2) * kr end
	local function dol(p) return if o.tyl == nil then -p.h elseif o.tyl == false then 0 else o.tyl end
	-- przód (i tył): sąsiednie pola tej samej barwy łączą się w prostokąty
	local zajete = {}
	for j = 1, m do
		for i = 1, n do
			local p = pole[i][j]
			if p and not zajete[i * 1000 + j] then
				local i1, j1 = i, j
				local function wolne(a, b) local q = pole[a] and pole[a][b] return q and q.id == p.id and not zajete[a * 1000 + b] end
				while wolne(i1 + 1, j) do i1 += 1 end
				while j1 < m do
					local ok = true
					for a = i, i1 do if not wolne(a, j1 + 1) then ok = false break end end
					if not ok then break end
					j1 += 1
				end
				for a = i, i1 do for b = j, j1 do zajete[a * 1000 + b] = true end end
				local x0, x1, y0, y1, d = X(i), X(i1 + 1), Y(j), Y(j1 + 1), dol(p)
				sciana(pkt(x0, y0, p.h), pkt(x1, y0, p.h), pkt(x1, y1, p.h), pkt(x0, y1, p.h), barwa(p.c, p.a, if o.lezy then 1 else 0.90), pkt(0, 0, 1))
				if o.tyl ~= false then sciana(pkt(x0, y0, d), pkt(x1, y0, d), pkt(x1, y1, d), pkt(x0, y1, d), barwa(p.c, p.a, if o.lezy then 0.56 else 0.80), pkt(0, 0, -1)) end
			end
		end
	end
	-- boki: paski między polem a niższym sąsiadem
	for nr, s in BOKI4 do
		local wzdluzJ = s[1] ~= 0
		for u = 1, if wzdluzJ then n else m do
			local v, vn = 1, if wzdluzJ then m else n
			while v <= vn do
				local i, j = if wzdluzJ then u else v, if wzdluzJ then v else u
				local p = pole[i][j]
				local q = p and pole[i + s[1]] and pole[i + s[1]][j + s[2]]
				local z0 = p and (if q then max(q.h, dol(p)) else dol(p))
				if not p or p.h - z0 < 1e-4 then
					v += 1
				else
					local w = v
					while w < vn do -- przedłuża pasek, póki barwa i sąsiad są takie same
						local i2, j2 = if wzdluzJ then u else w + 1, if wzdluzJ then w + 1 else u
						local p2 = pole[i2][j2]
						local q2 = p2 and pole[i2 + s[1]] and pole[i2 + s[1]][j2 + s[2]]
						if not p2 or p2.id ~= p.id or (if q2 then max(q2.h, dol(p2)) else dol(p2)) ~= z0 then break end
						w += 1
					end
					local W, D = if wzdluzJ then X else Y, if wzdluzJ then Y else X -- osie: w poprzek i wzdłuż paska
					local g = W(if s[1] + s[2] > 0 then u + 1 else u)
					local a, b = D(v), D(w + 1)
					local ton = if o.lezy then 0.72 + 0.03 * nr else s[3]
					local k = barwa(p.c, p.a, ton)
					if wzdluzJ then
						sciana(pkt(g, a, z0), pkt(g, b, z0), pkt(g, b, p.h), pkt(g, a, p.h), k, pkt(s[1], 0, 0))
					else
						sciana(pkt(a, g, z0), pkt(b, g, z0), pkt(b, g, p.h), pkt(a, g, p.h), k, pkt(0, s[2], 0))
					end
					v = w + 1
				end
			end
		end
	end
	return Klocki.czesc(em, o.mat or Enum.Material.Neon, przezr)
end

-- WZORY: kostka (każda ściana ma swój ton, więc świecąca kostka dalej wygląda jak bryła), krzyżyk z pięciu kostek i kanciasta tarcza (dysk).
-- Każdy wzór powstaje raz na moduł, części to jego kopie.
local wzory = {}
local BUDUJ = {
	kostka = function()
		local em = Klocki.siatka()
		local k = {}
		for _, s in { { V3(0, 1, 0), 1 }, { V3(0, 0, 1), 0.86 }, { V3(0, 0, -1), 0.80 }, { V3(1, 0, 0), 0.72 }, { V3(-1, 0, 0), 0.68 }, { V3(0, -1, 0), 0.54 } } do
			local d = s[1]
			local a = if d.Y ~= 0 then Vector3.xAxis else Vector3.yAxis
			local b = d:Cross(a)
			local c = em:AddColor(Color3.new(s[2], s[2], s[2]), 1)
			for i, q in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do k[i] = em:AddVertex((d + a * q[1] + b * q[2]) / 2) end
			em:SetFaceColors(em:AddTriangle(k[1], k[2], k[3]), { c, c, c })
			em:SetFaceColors(em:AddTriangle(k[1], k[3], k[4]), { c, c, c })
		end
		return Klocki.czesc(em, Enum.Material.Neon, 0)
	end,
	krzyz = function()
		local a, b = Color3.new(1, 1, 1), Color3.new(0.80, 0.80, 0.80)
		return Klocki.plaskorzezba(3, 0.5, function(x, y)
			if abs(x) > 0.2 and abs(y) > 0.2 then return nil end
			return if abs(x) + abs(y) < 0.2 then a else b, 0.17
		end)
	end,
	dysk = function() -- promień 0,5: dwanaście jasnych pól w ośmiokącie i cztery ciemniejsze bliżej środka; to, co jest za tarczą, dalej widać
		local a, b = Color3.new(1, 1, 1), Color3.new(0.80, 0.80, 0.80)
		return Klocki.plaskorzezba(11, 0.5, function(x, y)
			local u, v = math.round(abs(x) * 11), math.round(abs(y) * 11)
			if u < v then u, v = v, u end
			if (u == 5 and v <= 1) or (u == 4 and v == 3) or (u == 3 and v == 3) then return a, 0 end
			return if u == 3 and v == 0 then b else nil, 0
		end, { tyl = 0 })
	end,
}
function Klocki.wzor(nazwa)
	while wzory[nazwa] == "budowa" do task.wait() end
	if not wzory[nazwa] then
		wzory[nazwa] = "budowa"
		local ok, x = pcall(BUDUJ[nazwa])
		wzory[nazwa] = if ok then x else nil -- po błędzie następny spróbuje jeszcze raz, zamiast czekać bez końca
		if not ok then error(x, 0) end
	end
	return wzory[nazwa]
end
function Klocki.kopia(nazwa, dom)
	local m = Klocki.wzor(nazwa):Clone()
	m.Name, m.Transparency, m.Parent = "Kostka", 1, dom
	return m
end
local BIEL = Color3.new(1, 1, 1)
-- Stary kod przebarwia smugi tak, jakby były wstęgami Beam: x.b.Color = ColorSequence.new(c0, c1).
local function udawanyBeam(barwa)
	return setmetatable({}, { __newindex = function(_, k, v)
		if k == "Color" then
			local q = v.Keypoints
			barwa(q[1].Value, q[#q].Value)
		end
	end })
end
local function pokaz(x, m, jest) -- x.wl pamięta, czy część widać
	if x.wl ~= jest then
		x.wl = jest
		m.Transparency = if jest then 0 else 1
	end
	return jest
end
local function zaczep(o)
	local a = Instance.new("Attachment")
	a.Parent = o
	return a
end

---------------------------------------------------------------- wstęgi i smugi z kostek
-- Zamiast blednąć, wszystko cienieje i znika: kostki są nieprzezroczyste, a krycie z dawnych wywołań zmienia się w grubość.
local kameraPoz = V3(0, 10, 30) -- prawdziwa kamera
local kameraSc = kameraPoz -- ta sama kamera w układzie sceny (różni się tylko po przełożeniu na boisko)
local function grubosc(k) return if k < 0.06 then 0 else math.sqrt(min(1, k / 0.55)) end

-- Łańcuch kostek wzdłuż dowolnej krzywej f(s). Wszystkie stoją równo z kierunkiem strzału, więc skos wychodzi schodkami, a ruch zostaje płynny.
-- warstwy: najszersza daje barwę większości kostek, ostatnia (rdzeń) co trzeciej.
local Wstega = {}
Wstega.__index = Wstega
function Wstega.nowa(o, n, warstwy)
	local w = setmetatable({ n = math.ceil(1.5 * n), k = {}, warstwy = {} }, Wstega)
	local gr, wag = 0, 0
	for i, d in warstwy do
		local x = { k0 = d.k0, k1 = d.k1 or d.k0, w = d.w }
		x.seg = { udawanyBeam(function(a, b)
			x.k0, x.k1 = a, b
			w:_barwy()
		end) }
		w.warstwy[i] = x
		gr += d.w * (d.a or 1)
		wag += d.a or 1
	end
	w.szer = 0.8 * gr / wag
	for i = 1, w.n do w.k[i] = { m = Klocki.kopia("kostka", o), wl = false } end
	w:_barwy()
	return w
end
function Wstega:_barwy()
	for i, k in self.k do
		local d = self.warstwy[if i % 3 == 0 then #self.warstwy else 1]
		k.m.Color = E(d.k0:Lerp(d.k1, (i - 1) / self.n))
	end
end
function Wstega:schowaj() for _, k in self.k do pokaz(k, k.m, false) end end
-- f(s) → pozycja; g(s) → szerokość, krycie
function Wstega:pokaz(f, g)
	local n = self.n
	local baza = if prz then CFrame.lookAlong(Vector3.zero, prz.F) else CFrame.identity
	local p0 = PP(f(0))
	for i, k in self.k do
		local p1 = PP(f(i / n))
		local s = (i - 0.5) / n
		local sz, kr = g(s)
		local w = sz * self.szer * grubosc(kr)
		if pokaz(k, k.m, w > 0.015) then
			w = min(0.8, w)
			w = max(w, min((p1 - p0).Magnitude, 2.2 * w)) * (1.06 - 0.08 * (i % 3)) -- kostki się stykają, ale ich ścianki nie leżą w jednej płaszczyźnie (migotanie)
			local q = f(s)
			k.m.Size = V3(w, w, w)
			Klocki.stan(k.m, (if prz then obrot(q) * baza else baza) + PP(q))
		end
		p0 = p1
	end
end

-- Jedna kostka rozciągnięta od p0 do p1 (iskra, promień) albo kanciasta tarcza zwrócona do kamery (dysk).
local Smuga = {}
Smuga.__index = Smuga
function Smuga.nowa(o, c0, c1, _, dysk)
	local s = setmetatable({ m = Klocki.kopia(if dysk then "dysk" else "kostka", o), wl = false, tarcza = dysk }, Smuga)
	local function barwa(a, b)
		s.c0, s.c1, s.x = a, b, nil
		if dysk then s.m.Color = E(a:Lerp(b, 0.3):Lerp(BIEL, 0.25)) end
	end
	barwa(c0, c1)
	s.b = udawanyBeam(barwa)
	return s
end
function Smuga:schowaj() pokaz(self, self.m, false) end
function Smuga:pokaz(p0, p1, w0, w1, k0, k1) self:_pokaz(PP(p0), PP(p1), w0, w1, k0, k1) end
function Smuga:_pokaz(p0, p1, w0, w1, k0, k1)
	local d, suma = p1 - p0, max(1e-3, k0 + k1)
	local w = 0.5 * (w0 * k0 + w1 * k1) / suma * grubosc(max(k0, k1))
	local dl = d.Magnitude
	if not pokaz(self, self.m, w > 1e-4 and dl > 1e-3 and grubosc(max(k0, k1)) > 0) then return end
	local x = math.round(4 * k1 / suma) / 4 -- w którą stronę smuga gaśnie: tam jest krótsza i stamtąd ma mniej barwy
	if self.x ~= x then
		self.x = x
		self.m.Color = E(self.c0:Lerp(self.c1, x))
	end
	local a, b = p0 + d * (0.3 * min(1, max(0, 1 - 2 * k0 / suma))), p1 - d * (0.3 * min(1, max(0, 1 - 2 * k1 / suma)))
	self.m.Size = V3(w, w, max(w, (b - a).Magnitude))
	Klocki.stan(self.m, CFrame.lookAlong((a + b) / 2, d))
end
function Smuga:dysk(p, prawo, r, k)
	if prz then p, prawo = PP(p), obrot(p) * prawo end -- przekłada się środek, tarcza zostaje kanciastym kołem
	self:naBoisku(p, prawo, r, k)
end
function Smuga:naBoisku(p, prawo, r, k) -- punkt już przełożony
	local g = 1.2 * r * grubosc(k)
	if not pokaz(self, self.m, g > 1e-3) then return end
	local gora = (kameraPoz - p):Cross(prawo)
	gora = if gora.Magnitude > 1e-4 then gora.Unit else Vector3.yAxis
	prawo = gora:Cross(kameraPoz - p).Unit
	self.m.Size = V3(g, g, g)
	Klocki.stan(self.m, CFrame.fromMatrix(p, prawo, gora))
end

---------------------------------------------------------------- pioruny, płomienie, macki
-- Wszystkie języki efektu to jedna żywa siatka Neon. Każdy język to rząd prostych klocków: jeden na odcinek, coraz węższych, więc brzeg idzie schodkami.
local Siec = {}
Siec.__index = Siec
local Piorun = {}
Piorun.__index = Piorun
local SCIANY = { { 1, 2, 3, 4 }, { 1, 5, 6, 2 }, { 3, 7, 8, 4 }, { 4, 8, 5, 1 }, { 2, 6, 7, 3 } } -- przód, oba boki, oba końce; tył zawsze jest odwrócony od kamery
function Siec.nowa(polowa) -- dalsze argumenty dawnych wywołań (kolejność rysowania) nie są już potrzebne: siatka jest nieprzezroczysta
	local em = Klocki.siatka()
	Klocki.naroza(em, polowa)
	return setmetatable({ em = em, lista = {} }, Siec)
end
function Siec:piorun(n, poswiata, rdzen, ziemia, profil, koniec) -- koniec: barwa, w którą język przechodzi ku czubkowi
	local em = self.em
	local p = setmetatable({ em = em, n = n, v = {}, wl = false, ziemia = ziemia }, Piorun)
	for i = 1, n do
		local a, b, s = poswiata, rdzen, (i - 0.5) / n
		if koniec then a, b = a:Lerp(koniec, s ^ 0.8), b:Lerp(koniec, 0.85 * s ^ 1.3) end
		local ton = if i % 2 == 0 then 0.90 else 1
		local function barwa(c, m) return em:AddColor(Color3.new(c.R * m * ton, c.G * m * ton, c.B * m * ton), 1) end
		local k = { barwa(b:Lerp(a, 0.25), 1), barwa(a, 0.92), barwa(a, 0.72), barwa(a, 0.60), barwa(a, 0.82) }
		local v = {}
		for j = 1, 8 do v[j] = em:AddVertex(Vector3.zero) end
		for j, f in SCIANY do
			em:SetFaceColors(em:AddTriangle(v[f[1]], v[f[2]], v[f[3]]), { k[j], k[j], k[j] })
			em:SetFaceColors(em:AddTriangle(v[f[1]], v[f[3]], v[f[4]]), { k[j], k[j], k[j] })
		end
		p.v[i] = v
	end
	table.insert(self.lista, p)
	return p
end
function Siec:gotowe(nazwa, dom)
	self.em = Klocki.zywa(self.em)
	for _, p in self.lista do p.em = self.em end
	local m = Klocki.czesc(self.em, Enum.Material.Neon, 0, true)
	m.Name, m.CFrame, m.Parent = nazwa, CFrame.identity, dom
	return m
end
function Piorun:_zwin(i)
	for _, x in self.v[i] do self.em:SetPosition(x, Vector3.zero) end
end
function Piorun:schowaj()
	if not self.wl then return end
	self.wl = false
	for i = 1, self.n do self:_zwin(i) end
end
-- pkt[0..n], szerokość, krycie(s) → krycie (zmienia się w grubość), zwężenie
function Piorun:pokaz(pkt, szer, krycie)
	self.wl = true
	local n, em = self.n, self.em
	local a = PP(pkt[0])
	for i = 1, n do
		local b = PP(pkt[i])
		local st, s = b - a, (i - 0.5) / n
		local k, zw = krycie(s)
		local dl = st.Magnitude
		local w = 0.72 * szer * (zw or 1) * grubosc(k) * (if self.pelny then 1 else (0.35 + 0.65 * gladko(0, 0.12, s)) * (0.12 + 0.88 * (1 - gladko(0.72, 1, s)))) -- ostre końce
		w = min(w, 0.45) -- klocek ma najwyżej 0,9 studa
		if w < 0.004 or dl < 1e-4 then
			self:_zwin(i)
		else
			local T = st / dl
			local bok = if self.ziemia then Vector3.yAxis:Cross(T) else (kameraPoz - a):Cross(T)
			bok = if bok.Magnitude > 1e-4 then bok.Unit * w else Vector3.xAxis * w
			local gl = bok:Cross(T) * 0.8 -- odcinki zachodzą na siebie, żeby na załamaniu nie było szpary
			local p, q, v = a - T * (0.35 * w), b + T * (0.35 * w), self.v[i]
			if gl:Dot(if self.ziemia then Vector3.yAxis else kameraPoz - a) < 0 then gl = -gl end
			em:SetPosition(v[1], p - bok + gl)
			em:SetPosition(v[2], q - bok + gl)
			em:SetPosition(v[3], q + bok + gl)
			em:SetPosition(v[4], p + bok + gl)
			em:SetPosition(v[5], p - bok - gl)
			em:SetPosition(v[6], q - bok - gl)
			em:SetPosition(v[7], q + bok - gl)
			em:SetPosition(v[8], p + bok - gl)
		end
		a = b
	end
end
-- Szum o trzech wielkościach załamań: duże zakręty, średnie i drobne. Równy zygzak wygląda jak piła.
-- `okres` > 0 zamyka szum w okrąg (liczba punktów podzielna przez 4).
function Klocki.szumPioruna(i, id, okres)
	local function wezel(krok, ziarno)
		local a = i // krok
		local f = i / krok - a
		local b = a + 1
		if okres and okres > 0 then a, b = a % (okres // krok), b % (okres // krok) end
		return mix(los(a, id + ziarno), los(b, id + ziarno), f) * 2 - 1
	end
	return 0.95 * wezel(4, 0.11) + 0.62 * wezel(2, 0.37) + 0.42 * wezel(1, 0.73)
end
-- Łamana od A do B. Kształt jest stały dla numeru, a z czasem tylko płynnie faluje, więc piorun nie migocze.
function Klocki.zygzak(A, B, id, amp, t, n)
	local d = B - A
	local kier = d.Unit
	local u = kier:Cross(kameraSc - (A + B) / 2)
	u = if u.Magnitude > 1e-3 then u.Unit else Vector3.xAxis
	local w = kier:Cross(u)
	local luk = (los(id, 9.1) - 0.5) * 1.8
	local pkt = {}
	for i = 0, n do
		local s = if i == 0 or i == n then i / n else (i + (los(i, id + 0.7) - 0.5) * 0.8) / n
		local e = sin(pi * s) ^ 0.55
		local a = los(i, id + 0.3)
		local x = (Klocki.szumPioruna(i, id) + 0.22 * sin(t * 7 + a * TAU)) * e + luk * 0.7 * sin(pi * s)
		local z = ((los(i, id + 0.5) - 0.5) * 1.6 + 0.3 * sin(t * 6 + a * 9)) * e
		pkt[i] = A + d * s + u * (x * amp) + w * (z * amp)
	end
	return pkt
end

function Klocki.kamera(p, sc) kameraPoz, kameraSc = p, sc or p end
function Klocki.gdzieKamera() return kameraPoz end
-- Przejście między dwiema postaciami o tych samych częściach (kotek z boiska ↔ kotek ze skilla): zapis póz i płynne przeniknięcie.
function Klocki.pozy(kot)
	local w = {}
	w.n, w.kosci = #kot.cz, {}
	for i, c in kot.cz do w[i], w.kosci[c.k] = c.m.CFrame, c.m.CFrame end
	for q, k in kot.konce or {} do
		w["k" .. q] = {}
		for i, p in k.cz do w["k" .. q][i] = p.CFrame end
	end
	return w
end
function Klocki.przenikaj(kot, od, x) -- x: 0 poza zapisana, 1 obecna
	local tenSam = od.n == #kot.cz -- inny strój ma inne siatki, ale te same kości
	for i, c in kot.cz do
		local z = if tenSam then od[i] else od.kosci[c.k]
		if z then c.m.CFrame = z:Lerp(c.m.CFrame, x) end
	end
	for q, k in kot.konce or {} do
		local z = od["k" .. q]
		if z then for i, p in k.cz do if z[i] then p.CFrame = z[i]:Lerp(p.CFrame, x) end end end
	end
end
Klocki.gladko, Klocki.udzial, Klocki.wyjscie, Klocki.sprezyscie, Klocki.mix, Klocki.los, Klocki.klucze = gladko, udzial, wyjscie, sprezyscie, mix, los, klucze
Klocki.Wstega, Klocki.Smuga, Klocki.Siec, Klocki.zaczep = Wstega, Smuga, Siec, zaczep
return Klocki
