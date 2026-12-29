--!native
--!optimize 2
-- ZDOBYWANIE RED THREAD (pewna nagroda za 77 goli): tak jak przy strzałach z notatnika, tylko zamiast zeszytu jest stara, wyrwana kartka, ta sama, którą bracia znaleźli w odcinku 6.
--   OTWIERANIE  wiatr wnosi kartkę zza kamery i przykleja ją kotkowi do pyszczka. Kotek szuka jej na oślep, odkleja i prostuje w łapkach: dwa koty, piłka, czerwona kreska, NEEDS TWO i oderwany dół.
--   AKT         świat blednie, a kreska ożywa: schodzi z papieru, rozgląda się, odlatuje i przyciąga brakujący dół. Pięć ściegów zszywa kartkę (każdy zapala piątą część żarówek), nitka wyszywa RED THREAD i zawiązuje kokardę.
--   STRZAŁ      cisza, a potem nitka wystrzeliwuje z kartki, zwija się na niebie w skręcony krąg z kokardą i wschodzi w nim godło. Dalej baner, cztery znaki i „77 GOALS!”, jak przy najrzadszych skillach.
-- To podklasa sceny notatnika (Notatnik.luau): ma te same metody i pola, więc kamerę po wybuchu, pozę kotka, Ksiegę i godło prowadzi ten sam kod. Własne są: kartka, nitka, kamera otwierania i aktu.
--   Kartka.przygotuj()          oddaje klatki; buduje siatki kartki, liter i kokardy (wołane, gdy przychodzi nagroda), Kartka.gotowa() → czy już są
--   m = Kartka.nowa(rodzic)     kartka, na razie niewidoczna (to samo co Rzeczy.notatnik)
--   n = Kartka.graj({ m = m })  dalej jak Notatnik.graj: n:wynik({ skill = "bracia", rzadkosc = "hero", gole = 77, nowy = true, szansa = 1 }), n:ustaw, n:rysuj, n:kamera, n:zamknij, n.koniec, n:usun
-- Kartka to sztywne pasy (12 na górze, 4 na oderwanym dole), które wyginają się jak papier: lot i dół ciągnięty za róg policzył Blender (KartkaDane.luau, pisze go swiat/bracia/kartka_zapiecz.py), resztę liczy _wygiecie.
-- Nitka ma własne świecące kostki i leży na pasach, więc zawsze idzie za kartką. Po wybuchu w łapkach zostaje kartka z nitką narysowaną na stałe.
-- Szalik i nitka nigdy nie dotykają szyi ani pyszczka: na pyszczek trafia sam papier (oglądają to dzieci).
-- Układ kartki (S): X w prawo czytającego, Y w górę strony, Z do czytającego; zero w środku całej kartki. Piksel kartki ma D.PX studa, wiersz 0 jest u góry.
local RS = game:GetService("ReplicatedStorage")
local L = require(RS:WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local N = require(script.Parent:WaitForChild("Notatnik"))
local Efekty = require(script.Parent:WaitForChild("NotatnikEfekty"))
local D = require(script.Parent:WaitForChild("KartkaDane"))
local gladko, mix, wyjscie, los = L.gladko, L.mix, L.wyjscie, L.los
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, exp, abs, clamp, floor = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.abs, math.clamp, math.floor
local TAU = 2 * pi
local Q, A = D.q, D.a -- chwile: otwierania (od pierwszej klatki) i aktu (od chwili, gdy kotek czyta)
local PX = D.PX
local SZER, WYS = D.SZER * PX, D.WYS * PX
local DALEKO = CF(0, 4000, 0)
local K = setmetatable({}, { __index = N })
K.__index = K

---------------------------------------------------------------- siatki: pasy kartki
local BARWY = { T = Color3.fromHex("EBDCB4"), L = Color3.fromHex("C2CBC9") } -- T, L: tył kartki to czysty papier w blade linie
for z, hex in D.barwy do BARWY[z] = Color3.fromHex(hex) end
local GRUB, NIZEJ, ZAKLAD = 0.012, 0.007, 0.5 -- połowa grubości papieru; pod sąsiada wchodzi pół piksela papieru, odrobinę niżej, więc na zgięciu nie ma szpary
local function pas(G, od, ile, jest) -- G: 46 wierszy rysunku, od: pierwszy wiersz (od zera), jest(x, y): czy piksel należy do tej części kartki
	local em = L.siatka()
	L.naroza(em, SZER / 2 + 0.02)
	local kol = {}
	local function sciana(x0, x1, y0, y1, z, b) -- piksele; b: znak barwy
		kol[b] = kol[b] or em:AddColor(BARWY[b], 1)
		local k = kol[b]
		local X0, X1, Y0, Y1 = (x0 - D.SZER / 2) * PX, (x1 - D.SZER / 2) * PX, (od + ile / 2 - y1) * PX, (od + ile / 2 - y0) * PX
		local a, c = em:AddVertex(V3(X0, Y0, z)), em:AddVertex(V3(X1, Y1, z))
		local b1, d1 = em:AddVertex(V3(X1, Y0, z)), em:AddVertex(V3(X0, Y1, z))
		if z < 0 then b1, d1 = d1, b1 end -- tył patrzy w drugą stronę
		em:SetFaceColors(em:AddTriangle(a, b1, c), { k, k, k })
		em:SetFaceColors(em:AddTriangle(a, c, d1), { k, k, k })
	end
	local function papier(x, y)
		if x < 0 or x >= D.SZER or y < 0 or y >= D.WYS or not jest(x, y) then return nil end
		local z = string.sub(G[y + 1], x + 1, x + 1)
		return if z == "." then nil else z
	end
	for strona = 1, 2 do
		local z = if strona == 1 then GRUB else -GRUB
		local function barwa(x, y)
			local b = papier(x, y)
			return if not b or strona == 1 then b elseif y % 4 == 2 then "L" else "T"
		end
		local zajete = {}
		for y = od, od + ile - 1 do -- sąsiednie piksele tej samej barwy łączą się w prostokąty
			for x = 0, D.SZER - 1 do
				local b = barwa(x, y)
				if not b or zajete[y * 100 + x] then continue end
				local x1, y1 = x + 1, y + 1
				while barwa(x1, y) == b and not zajete[y * 100 + x1] do x1 += 1 end
				while y1 < od + ile do
					local ok = true
					for i = x, x1 - 1 do if barwa(i, y1) ~= b or zajete[y1 * 100 + i] then ok = false break end end
					if not ok then break end
					y1 += 1
				end
				for j = y, y1 - 1 do for i = x, x1 - 1 do zajete[j * 100 + i] = true end end
				sciana(x, x1, y, y1, z, b)
			end
		end
		for _, s in { { od, -1, od - ZAKLAD, od }, { od + ile - 1, 1, od + ile, od + ile + ZAKLAD } } do -- zakładki pod sąsiednie pasy
			local x = 0
			while x < D.SZER do
				local b = if papier(x, s[1] + s[2]) then barwa(x, s[1]) else nil
				local x1 = x + 1
				if b then
					while x1 < D.SZER and barwa(x1, s[1]) == b and papier(x1, s[1] + s[2]) do x1 += 1 end
					sciana(x, x1, s[3], s[4], if z > 0 then z - NIZEJ else z + NIZEJ, b)
				end
				x = x1
			end
		end
	end
	return L.czesc(em, Enum.Material.SmoothPlastic, 0)
end
local PASOW_G, PASOW_D, PASOW_K = D.GORA // D.W_G, (D.WYS - D.DOL_OD) // D.W_D, 6 -- góra, oderwany dół i gotowa kartka (ta prawie się nie wygina, więc wystarczy sześć)
local function wK(k) return (k - 1) * D.WYS // PASOW_K, k * D.WYS // PASOW_K - (k - 1) * D.WYS // PASOW_K end -- pierwszy wiersz i ile wierszy
local wzory = {} -- [nazwa] = pas; powstaje raz, potem są tylko kopie
local function lista()
	local w = {}
	for k = 1, PASOW_G do table.insert(w, { "g" .. k, D.stara, (k - 1) * D.W_G, D.W_G, function(x, y) return y < D.rozdarcie[x + 1] end }) end
	for k = 1, PASOW_D do table.insert(w, { "d" .. k, D.stara, D.DOL_OD + (k - 1) * D.W_D, D.W_D, function(x, y) return y >= D.rozdarcie[x + 1] end }) end
	for k = 1, PASOW_K do
		local od, ile = wK(k)
		table.insert(w, { "k" .. k, D.gotowa, od, ile, function() return true end })
	end
	return w
end

---------------------------------------------------------------- litery i kokarda (świecące płaskorzeźby z pikseli)
local CZERW, CIEMNA, JASNA, KREM = L.E(RGB(236, 38, 62)), L.E(RGB(188, 20, 44)), L.E(RGB(255, 150, 150)), L.E(RGB(255, 240, 214))
local LITERY = { "R", "E", "D", "T", "H", "A" }
local function litera(z)
	return function()
		return L.plaskorzezba(5, 0.5, function(px, py)
			local x, y = floor((px + 0.5) * 5), 4 - floor((py + 0.5) * 5)
			return if x >= 1 and x <= 3 and string.sub(D.znaki[z][y + 1], x, x) == "#" then CZERW else nil, 0.13
		end)
	end
end
local KOKARDA = {
	"..####.....####..",
	".#aaaa#...#aaaa#.",
	"#aa##aa#.#aa##aa#",
	"#aa#.#aa#aa#.#aa#",
	"#aa##aabcbaa##aa#",
	".#aaaaabcbaaaaa#.",
	"..####abbba####..",
	"....#aa#.#aa#....",
	"...#aa#...#aa#...",
	"..#aa#.....#aa#..",
	".#aa#.......#aa#.",
	"#a#a#.......#a#a#",
	".#.#.........#.#.",
	".................",
	".................",
	".................",
	".................",
}
local function kokarda()
	local b = { a = CZERW, b = CIEMNA, c = JASNA, ["#"] = L.E(RGB(150, 14, 38)) }
	return L.plaskorzezba(17, 0.5, function(px, py)
		local x, y = floor((px + 0.5) * 17), 16 - floor((py + 0.5) * 17)
		local z = string.sub(KOKARDA[y + 1], x + 1, x + 1)
		return b[z], if z == "b" or z == "c" then 0.070 elseif z == "a" then 0.050 else 0.036
	end)
end
local WZORY = { { "lit", {}, 2 }, { "kok", { { "kartka_kokarda", kokarda } }, 1 } }
for _, z in LITERY do table.insert(WZORY[1][2], { "kartka_" .. z, litera(z) }) end

K.skill = "bracia" -- czyja to scena (id z Katalogu)
K.nuta = "nitka_scieg" -- każdy ścieg ma własny dźwięk, coraz wyżej (Ksiega.luau, Dzwiek.luau)
local buduje, gotowa, proby = false, false, 0
function K.gotowa() return gotowa end
function K.przygotuj()
	if buduje or gotowa or proby >= 5 then return end -- brak pamięci na siatki mija po sprzątaniu; po pięciu razach gracz dostaje sam napis
	buduje, proby = true, proby + 1
	local brak = false
	for _, w in lista() do
		if not wzory[w[1]] then
			local ok, x = pcall(pas, w[2], w[3], w[4], w[5])
			if ok then wzory[w[1]] = x else
				brak = true
				warn("Kartka, " .. w[1] .. ": " .. tostring(x))
			end
		end
	end
	if brak then task.wait(proby) else
		Efekty.przygotuj(WZORY)
		gotowa = true
	end
	buduje = false
end

---------------------------------------------------------------- kartka jako rzecz (to samo, co daje Rzeczy.notatnik)
local M = {}
M.__index = M
function K.nowa(rodzic)
	local m = setmetatable({ id = "kartka", sk = 1, SZER = SZER, WYS = WYS, grub = 0.02, grubP = 0.02, kp = 0, kl = 0, klO = 0, kartki = {}, okl = {}, srodek = V3(0, 4000, 0), cz = {}, cfy = {}, nr = {}, dom = Instance.new("Folder") }, M)
	m.dom.Name = "Kartka"
	for _, w in lista() do
		local x = wzory[w[1]]
		if not x then continue end
		local c = x:Clone()
		c.Name, c.CFrame, c.Parent = "Kartka", DALEKO, m.dom
		table.insert(m.cz, c)
		m.nr[w[1]], m.cfy[#m.cz] = #m.cz, DALEKO
	end
	m.bok = if m.cz[1] then m.cz[1].Size else V3(1, 1, 1)
	m.dom.Parent = rodzic
	return m
end
function M:stan(nazwa, cf) local i = self.nr[nazwa] if i then self.cfy[i] = cf end end
function M:oddaj(sk) -- wszystkie pasy naraz; sk: wielkość przy zamykaniu
	if abs(sk - self.sk) > 0.004 then
		self.sk = sk
		for _, c in self.cz do c.Size = self.bok * sk end
	end
	workspace:BulkMoveTo(self.cz, self.cfy, Enum.BulkMoveMode.FireCFrameChanged)
end
function M:skaluj() end
function M:katy() end
function M:poloz() end
function M:brzeg() return V3(-1.7, 0, 0), 0 end
function M:niesiony() end
function M:usun() self.dom:Destroy() end

---------------------------------------------------------------- ruch z Blendera
local function wypakuj(T) -- → [pas][próbka] = CFrame
	local w = {}
	for k, s in T.s do
		local r = {}
		local function dwa(i)
			local a, b = string.byte(s, i, i + 1)
			return (if a > 92 then a - 36 else a - 35) * 91 + (if b > 92 then b - 36 else b - 35)
		end
		for f = 0, T.ile - 1 do
			local o = f * 14
			local p = T.lo + V3(dwa(o + 1) * T.kr.X, dwa(o + 3) * T.kr.Y, dwa(o + 5) * T.kr.Z)
			r[f + 1] = CF(p.X, p.Y, p.Z, dwa(o + 7) / 4140 - 1, dwa(o + 9) / 4140 - 1, dwa(o + 11) / 4140 - 1, dwa(o + 13) / 4140 - 1)
		end
		w[k] = r
	end
	return w
end
local LOT, DOL = wypakuj(D.gora), wypakuj(D.dol)
local function probka(T, W, k, t)
	local x = clamp((t - T.od) * T.na_s, 0, T.ile - 1)
	local i = min(floor(x), T.ile - 2)
	return W[k][i + 1]:Lerp(W[k][i + 2], x - i)
end
local TWARZ = LOT[7][D.gora.ile] * CF(0, -(D.SZER / 2 - 6.5 * D.W_G) * PX, 0) -- cała kartka, gdy leży na pyszczku (siódmy pas jest przyklejony)
local TWARZ_O = TWARZ:Inverse()
local GLOWA_O = (CF(0, 2.908, -0.144)):Inverse() -- głowa spokojnie stojącego kotka: od niej liczy się, jak przyklejona kartka rusza się razem z głową
local function krzywa(T, t) -- Catmull-Rom przez klucze { czas, x, y, z, … } → tablica liczb
	local n = #T
	if t <= T[1][1] then return T[1] elseif t >= T[n][1] then return T[n] end
	local i = 1
	while T[i + 1][1] < t do i += 1 end
	local a, b, c, d = T[max(1, i - 1)], T[i], T[i + 1], T[min(n, i + 2)]
	local h = c[1] - b[1]
	local x = (t - b[1]) / h
	local w = { t }
	for j = 2, #b do
		local m1, m2 = (c[j] - a[j]) / max(1e-6, c[1] - a[1]) * h, (d[j] - b[j]) / max(1e-6, d[1] - b[1]) * h
		w[j] = (2 * x ^ 3 - 3 * x ^ 2 + 1) * b[j] + (x ^ 3 - 2 * x ^ 2 + x) * m1 + (3 * x ^ 2 - 2 * x ^ 3) * c[j] + (x ^ 3 - x ^ 2) * m2
	end
	return w
end
local function drgnie(u, gasnie, tempo) return if u > 0 then exp(-gasnie * u) * sin(tempo * u) else 0 end -- szarpnięcie, które zaczyna się od zera
local function odbije(u, gasnie, tempo) return if u > 0 then 1 - exp(-gasnie * u) * cos(tempo * u) else 0 end -- 0 → 1 ze sprężyną

---------------------------------------------------------------- otwieranie
local OTW = { czas = Q.CZAS, lapie = Q.PROSTUJE, otwiera = Q.CIECIE,
	chwile = { { 0.05, "kartka_wiatr" }, { Q.PLASK, "kartka_plask" }, { Q.ODKLEJA, "kartka_odkleja" }, { Q.PROSTUJE, "kartka_prostuje" } } }
local function wiatr(q) return gladko(0, 0.35, q) * (1 - 0.8 * gladko(1.9, 2.5, q)) end
local function srodekLotu(q) return (probka(D.gora, LOT, 6, q).Position + probka(D.gora, LOT, 7, q).Position) / 2 end
function OTW.ustaw(_, q)
	local u = q - Q.PLASK
	local p = srodekLotu(clamp(q, Q.LOT_OD, Q.PLASK))
	local leci = gladko(0.22, 0.42, q) * (1 - gladko(Q.PLASK - 0.06, Q.PLASK + 0.02, q))
	local kreci = gladko(0.12, 0.3, u) * (1 - gladko(1.70, 1.90, q)) -- i kotek kręci głową
	local zrywa = gladko(Q.ODKLEJA - 0.10, Q.ODKLEJA + 0.06, q) * (1 - gladko(Q.ODKLEJA + 0.10, Q.PROSTUJE, q))
	return {
		lapy = gladko(0.04, 0.20, u), otw = 1,
		sklon = -6 * wiatr(q) * (1 - gladko(0, 0.1, u)) - (if u > 0 then 19 * exp(-4.2 * u) * cos(8 * u) else 0) + 7 * gladko(1.78, 1.96, q) * (1 - gladko(1.96, 2.1, q)) - 9 * zrywa,
		kuca = (if u > 0 then 0.20 * exp(-6 * u) * sin(min(pi, 13 * u)) else 0) + 0.10 * gladko(1.80, 1.98, q) * (1 - gladko(1.98, 2.12, q)),
		skok = if u > 0 and u < 0.26 then 0.30 * sin(pi * u / 0.26) else 0,
		strach = if u > 0 then 0.85 * (1 - gladko(Q.ODKLEJA, Q.PROSTUJE, q)) else 0,
		pozy = { wzrok = leci * math.atan2(-p.X, -(p.Z + 0.6)) + kreci * 0.34 * sin(15 * u) },
	}
end
local KAM_O, CEL_O, KAT_O = D.kam[1], D.kam[2], D.kam[3]
function OTW.kamera(_, q)
	local u = q - Q.PLASK
	if q < Q.CIECIE then -- z przodu: widać, jak kartka leci i plaska w pyszczek
		local blizej = 0.10 * gladko(0, 1.2, q) + 0.16 * gladko(Q.PLASK - 0.10, Q.PLASK + 0.05, q)
		local d = drgnie(u, 8, 34)
		return { KAM_O:Lerp(CEL_O, blizej) + V3(0.05 * sin(1.7 * q), 0.04 * sin(2.3 * q), 0), CEL_O + V3(0.05 * d, 0.22 * d, 0), KAT_O - 2.5 * gladko(0, 1.2, q), 1, rad(1.6) * sin(2.1 * q) * wiatr(q) + rad(1.2) * d }
	end
	return { V3(2.1, 11.0, 2.4), V3(0, 4.1, -2.8), 50, 1 - gladko(Q.CIECIE + 0.12, Q.CZAS, q) } -- cięcie: zza ramienia, kamera zjeżdża do kartki
end

---------------------------------------------------------------- chwile nitki
local ROG_LINY = 14 -- z tylu kostek jest wolny kawałek nitki
local KRESKA, SZEW = D.kreska, D.szew
local KRESEK, SZWOW = #KRESKA - 1, #SZEW - 1
local TS = { 2.36 } -- kiedy nitka dochodzi do każdego punktu szwu
for i, t in A.SCIEGI do
	table.insert(TS, t - 0.085)
	table.insert(TS, t)
end
for _, t in { 3.320, 3.345, 3.370, 3.400, 3.520, 3.640, 3.760 } do table.insert(TS, t) end
table.insert(TS, A.NAPISANE)
local TL, LNR = {}, {} -- kiedy wyskakuje litera i która to część w ef.lit
do
	local ile = {}
	for j, l in D.litery do
		TL[j] = mix(3.40, A.NAPISANE, clamp((l[1] + 1.5 - 8) / 36, -0.05, 1))
		ile[l[3]] = (ile[l[3]] or 0) + 1
		LNR[j] = (table.find(LITERY, l[3]) - 1) * 2 + ile[l[3]]
	end
end
local LOT_NITKI = { -- koniec nitki w układzie kartki: rozgląda się, cofa jak kot przed skokiem i odlatuje
	{ 1.54, 1.80, 1.75, 1.60 }, { A.LECI, 1.25, 1.60, 1.30 }, { 1.73, 4.60, 1.05, 1.60 }, { 1.86, 9.40, -0.40, 2.30 }, { A.SZARPIE, 10.5, -1.4, 2.4 },
}
local UJECIA = { -- kamera aktu: czas, miejsce, na co patrzy, kąt, przechył w stopniach
	{ 0.00, 0.95, 10.15, 0.48, 0.04, 4.00, -3.32, 45, 0 },
	{ 0.55, 1.05, 9.60, -0.30, 0.25, 4.15, -3.40, 42, 0 },
	{ 1.10, 1.50, 8.90, -1.00, 0.85, 4.60, -3.60, 39, -1 },
	{ 1.60, 1.70, 8.70, -1.10, 1.05, 4.80, -3.65, 38, -1.5 },
	{ 1.88, 1.10, 9.80, -0.70, 1.25, 4.10, -3.45, 48, 3 },
	{ 2.22, 0.80, 9.70, -1.10, 0.75, 3.85, -3.25, 46, 2 },
	{ 2.52, 0.75, 8.90, -1.40, 0.50, 3.80, -3.15, 43, 0 },
	{ 3.28, -0.15, 8.90, -1.70, -0.35, 3.80, -3.10, 41, -1 },
	{ 3.52, -0.10, 8.70, -1.90, -0.30, 3.65, -2.95, 41, 0 },
	{ 3.88, 0.45, 8.70, -1.90, 0.35, 3.65, -2.95, 41, 0 },
	{ 4.16, 0.50, 9.70, -2.00, 0.05, 4.05, -3.10, 45, 0 },
	{ 4.80, 0.25, 9.30, -2.05, 0.02, 4.05, -3.10, 43, 0 },
}

---------------------------------------------------------------- scena
function K.graj(o)
	local s = setmetatable(N.graj(o), K)
	s.wl, s.e = OTW, 1 - Q.CZAS -- własne otwieranie kończy się w tej samej chwili zegara, co w notatniku
	s.OTW, s.BUCH = s.e + Q.CIECIE, -100 -- z kartki nie sypią się literki
	s.klasa, s.szczeble = 6, { "hero" }
	s.pg, s.pd, s.pk, s.wY, s.wZ = {}, {}, {}, {}, {}
	return s
end
function K:_od() return math.huge end -- żadna kartka się nie przewraca
function K:swieci() -- ile ściegów już trzyma; szósty jest napis
	local o, n = self.os, 0
	while o and n < 6 and self.e >= o.SZCZEBLE[n + 1] do n += 1 end
	return n
end
function K:stopien() return self:swieci() end
function K:strona(i) return if self.os and i >= 1 then self.os.SZCZEBLE[min(i, 6)] else math.huge end
function K:nrKartki(i) return min(i, 5) end
function K:barwaKartki() return nil end
function K:swiatlo()
	local a, n = self.e - 1, self:swieci()
	if not self.os or a < A.ZYJE then return Efekty.BLYSK, 0, 0 end
	local cieplo = if a < A.WYBUCH then RGB(255, 230, 216) else RGB(236, 40, 62) -- do wybuchu światło jest prawie białe, bo czerwona ma być tylko nitka
	return Efekty.BLYSK:Lerp(cieplo, gladko(A.ZYJE, A.ZYJE + 0.3, a)), 0.3 + 0.05 * n, if n > 0 then exp(-8 * (self.e - self:strona(n))) else 0.6 * exp(-5 * (a - A.ZYJE))
end

function K:wynik(w)
	if self.w then return end
	self.w, self.naj, self.ost = w, K.akt, 6 -- szóste „światło” to gotowy napis: gra wtedy „staje”, więc już bez dźwięku ściegu
	self.tablica = (w.gole or 77) .. " GOALS!" -- powód nagrody, stoi na dole ekranu przez cały akt
	local W = 1 + A.WYBUCH
	local S = {}
	for i, t in A.SCIEGI do S[i] = 1 + t end
	S[6] = 1 + A.NAPISANE
	local o = { nr = 6, SZCZEBLE = S, STAJE = S[6], AKT = 1, WYBUCH = W, GODLO = W + K.akt.godlo, BANER = W + K.akt.baner, ZNAK_CO = 0.22, LOT = 0.50 }
	o.ZNAK_OD = o.BANER - 0.06
	o.SIADA = o.ZNAK_OD + 3 * o.ZNAK_CO + o.LOT
	o.NAZWA, o.TABLICA, o.SZANSA = o.SIADA + 0.05, o.SIADA + 0.28, o.SIADA + 0.46
	o.PELNA = o.SZANSA + 0.80
	o.NOWY, o.GUZIKI = o.PELNA + 0.08, o.PELNA + 0.80
	local d = { { W - 0.40, "cisza", 6 }, { o.GODLO, "godlo", 6 }, { o.TABLICA, "korona", 6 } }
	for i, x in Efekty.fale(6) do table.insert(d, { o.PELNA + x, "ziemia", 6, i }) end
	for _, c in K.akt.chwile do table.insert(d, { 1 + c[1], c[2], 6, c[3] }) end
	table.sort(d, function(a, b) return a[1] < b[1] end)
	o.dzwieki = d
	self.os = o
	self.ef:wezNajlepsze(K.akt)
	self.ef:wezGodlo(w.skill)
	return o
end

---------------------------------------------------------------- kartka w łapkach
local DLON_U, DLON_V, DLON_GR, DLON_SR = 1.84, -0.42, 0.345, 0.304 -- gdzie za kartką leży dłoń; połowa jej grubości; nadgarstek jest tyle od środka dłoni
local function dlon(S, z, sk) -- z: 1 prawa, −1 lewa
	local p, y = S * V3(z * DLON_U * sk, DLON_V * sk, -(GRUB + DLON_GR)), -S.YVector
	return CFrame.fromMatrix(p + y * DLON_SR, y:Cross(-S.ZVector), y, -S.ZVector) * KAT(0, 0, rad(9 * z))
end
local function maca(z, u) -- z kartką na pyszczku kotek szuka na oślep, co mu się przykleiło
	local y = V3(0, -0.50, 0.85)
	local k = V3(0, -0.86, -0.50)
	return CFrame.fromMatrix(V3(z * (1.45 + 0.40 * sin(15 * u + z)), 3.55 + 0.80 * sin(18 * u + 1.7 * z), -2.70 - 0.35 * cos(15 * u + z)), y:Cross(k).Unit, y.Unit)
end
local PRZED = 0.24 -- tyle przed pyszczkiem wisi przyklejona kartka: oczy i nos wystają z głowy
function K:_ramka(q, R) -- gdzie jest cała kartka: na pyszczku (i rusza się z głową), a od odklejenia w łapkach
	if q >= Q.PROSTUJE then return self.kart end
	local w = gladko(Q.PLASK - 0.02, Q.PLASK + 0.05, q)
	local S = self.cf * (if R and w > 0 then CF():Lerp(self.cf:Inverse() * R.Head * GLOWA_O, w) else CF()) * CF(0, 0, -PRZED) * TWARZ
	return if q <= Q.ODKLEJA then S else S:Lerp(self.kart, gladko(Q.ODKLEJA, Q.PROSTUJE - 0.06, q))
end
function K:ustaw(t, dt, cf)
	local p = N.ustaw(self, t, dt, cf)
	local q, a = self:odPoczatku(), self.e - 1
	local kart = self.zawias * CF(-SZER / 2 * self.sk * (1 - self.otw), 0, 0) * KAT(0, pi, 0) -- bez składania okładek
	if self.os then -- pod banerem kartka maleje (dół zostaje w miejscu), więc nie zasłania jej godło
		local x = 0.20 * gladko(self.os.BANER - 0.7, self.os.BANER, self.e)
		kart *= CF(0, -0.5 * WYS * x, 0)
		self.sk *= 1 - x
	end
	if a > 0 and not self.zo then
		local ciagnie = 0.10 * gladko(A.LECI, A.LECI + 0.1, a) * (1 - gladko(A.LECI + 0.1, A.SZARPIE, a)) + 0.30 * drgnie(a - A.SZARPIE, 7, 20) -- nitka odlatuje, a potem chwyta oderwany dół
		local wiaze = drgnie(a - A.KOKARDA, 9, 26)
		kart *= CF(ciagnie, 0.10 * wiaze, 0.10 * wiaze) * KAT(0, 0, -rad(9) * ciagnie)
	end
	self.kart = kart
	local S = self:_ramka(q, self.R)
	p.lapy = { Right = dlon(S, 1, self.sk), Left = dlon(S, -1, self.sk), lokiec = 0 }
	local szuka = 1 - gladko(1.72, 1.94, q)
	if szuka > 0 then
		p.lapy.Right, p.lapy.Left = p.lapy.Right:Lerp(cf * maca(1, q - Q.PLASK), szuka), p.lapy.Left:Lerp(cf * maca(-1, q - Q.PLASK), szuka)
	end
	local w = if q < Q.CZAS then wiatr(q) else 0.2
	p.ped = cf.LookVector * (17 * w) + cf.RightVector * (3 * w * sin(5 * t))
	if a > 0 and self.os and a < A.WYBUCH then -- głowa idzie za końcem nitki
		local g = self.wzrok or V3()
		p.glowa = { p.glowa[1] + 5 * clamp(g.Y, 0, 1.5) + 7 * self.cisza + 4 * gladko(A.WSTAJE, A.LECI, a) * (1 - gladko(A.LECI, A.SZARPIE, a)), -clamp(9 * g.X, -26, 26) }
		p.smutek = max(p.smutek or 0, 0.6 * gladko(A.SZARPIE - 0.02, A.SZARPIE + 0.05, a) * (1 - gladko(2.21, 2.56, a)))
	end
	return p
end

function K:_wygiecie(q) -- kartka jako łańcuch wierszy: gdzie w układzie kartki jest każda krawędź wiersza (v w górę, w do czytającego). Dodatnie zgięcie: oba końce do czytającego
	local Y, Z, e = self.wY, self.wZ, self.e
	local u, wyb = q - Q.PROSTUJE, if self.os then e - self.os.WYBUCH else -1
	local zg = if u < 0 then 1.05 * (1 - gladko(Q.ODKLEJA, Q.PROSTUJE, q)) + 0.22 * sin(41 * q) else -0.80 * drgnie(u, 7.5, 25) - 0.05
	local fala = if u < 0 then 0.10 else 0.045 * (1 - self.cisza)
	if self.os then
		zg += 0.30 * drgnie(wyb, 6, 20) - 0.45 * drgnie(e - self.os.PELNA, 5, 17) + 0.35 * drgnie(e - 1 - A.SZARPIE, 7, 22)
		for _, t in A.SCIEGI do zg += 0.16 * drgnie(e - 1 - t, 11, 34) end
	end
	local J = 28 -- ten wiersz trzymają łapki
	Y[J], Z[J] = (D.WYS / 2 - J) * PX, 0
	local function kat(j)
		local d = (J - j - 0.5) * PX
		return zg * d + fala * sin(2.3 * e + 1.5 * d) * min(1, abs(d))
	end
	for j = J - 1, 0, -1 do
		local f = kat(j)
		Y[j], Z[j] = Y[j + 1] + PX * cos(f), Z[j + 1] + PX * sin(f)
	end
	for j = J, D.WYS - 1 do
		local f = kat(j)
		Y[j + 1], Z[j + 1] = Y[j] - PX * cos(f), Z[j] - PX * sin(f)
	end
end
function K:_pasek(od, ile) -- ustawienie pasa w układzie kartki
	local y0, z0, y1, z1 = self.wY[od], self.wZ[od], self.wY[od + ile], self.wZ[od + ile]
	return CF(0, (y0 + y1) / 2, (z0 + z1) / 2) * KAT(math.atan2(z0 - z1, y0 - y1), 0, 0)
end
local DOL_P, DOL_L = 0, 0 -- o ile niżej, niż powinien, jest prawy i lewy koniec oderwanego dołu, gdy nitka go puszcza
do
	local a = DOL[2][D.dol.ile]
	local srodek = a * CF(0, 0, 0)
	local kat = math.atan2(a.XVector.Y, a.XVector.X)
	local dv = (D.DOL_OD + 1.5 * D.W_D - D.WYS / 2) * PX + srodek.Y
	DOL_P, DOL_L = dv + math.tan(kat) * SZER / 2, dv - math.tan(kat) * SZER / 2
end
function K:_polozKartke(R)
	local m, q, a = self.m, self:odPoczatku(), self.e - 1
	for i in m.cfy do m.cfy[i] = DALEKO end
	if q >= Q.LOT_OD then
		local S = self:_ramka(q, R)
		self.S = S
		self:_wygiecie(q)
		if self.os and self.e >= self.os.WYBUCH then -- już zszyta
			local sk = self.sk
			for k = 1, PASOW_K do
				local r = self:_pasek(wK(k))
				self.pk[k] = S * CF(r.Position * sk) * r.Rotation
				m:stan("k" .. k, self.pk[k])
			end
		else
			for k = 1, PASOW_G do
				local c
				if q < Q.PLASK then c = self.cf * CF(0, 0, -PRZED * gladko(Q.PLASK - 0.14, Q.PLASK, q)) * probka(D.gora, LOT, k, q)
				elseif q < Q.ODKLEJA then
					c = S * TWARZ_O * probka(D.gora, LOT, k, q)
					if k > PASOW_G - 4 then -- dół trzepocze na wietrze
						local u = q - Q.PLASK
						local f = (0.22 + 0.16 * sin(33 * u)) * gladko(0.05, 0.2, u) * (k - PASOW_G + 4) / 4
						c *= CF(0, D.W_G * PX / 2, 0) * KAT(f, 0, 0) * CF(0, -D.W_G * PX / 2, 0)
					end
				else c = S * (TWARZ_O * probka(D.gora, LOT, k, q)):Lerp(self:_pasek((k - 1) * D.W_G, D.W_G), gladko(Q.ODKLEJA, Q.ODKLEJA + 0.22, q)) end
				self.pg[k] = c
				m:stan("g" .. k, c)
			end
			if a >= A.DOL_OD then
				local p, l = DOL_P, DOL_L -- prawy koniec dociągają pierwsze ściegi, lewy ostatnie
				for i, t in A.SCIEGI do
					local x = if a > t then 1 - exp(-20 * (a - t)) else 0
					p -= DOL_P * (({ 0.60, 0.40, 0, 0, 0 })[i]) * x
					l -= DOL_L * (({ 0.05, 0.15, 0.25, 0.30, 0.25 })[i]) * x
				end
				local O = CF(0, (p + l) / 2 - 1, 0.05 * (1 - gladko(A.SCIEGI[1], A.SCIEGI[2], a))) * KAT(0, 0, (p - l) / SZER) * CF(0, 1, 0)
				for k = 1, PASOW_D do
					local c = O * self:_pasek(D.DOL_OD + (k - 1) * D.W_D, D.W_D)
					if a < A.DOL_DO + 0.12 then c = probka(D.dol, DOL, k, a):Lerp(c, gladko(A.DOL_DO - 0.06, A.DOL_DO + 0.12, a)) end
					self.pd[k] = S * c
					m:stan("d" .. k, self.pd[k])
				end
			end
		end
	end
	m:oddaj(self.sk)
end
-- punkt na kartce → świat: x, y w pikselach, w: ile nad papierem
function K:_g(x, y, w)
	local k = clamp(floor(y / D.W_G) + 1, 1, PASOW_G)
	return self.pg[k] * V3((x - D.SZER / 2) * PX, ((k - 0.5) * D.W_G - y) * PX, w)
end
function K:_d(x, y, w)
	local k = clamp(floor((y - D.DOL_OD) / D.W_D) + 1, 1, PASOW_D)
	return self.pd[k] * V3((x - D.SZER / 2) * PX, (D.DOL_OD + (k - 0.5) * D.W_D - y) * PX, w)
end

function K:rysuj(R)
	self.R = R or self.R
	self:_polozKartke(self.R)
	self.ef:rysuj(self)
	local a, cc = self.e - 1, self.ef.cc -- odkąd kreska ożywa, świat traci barwy; wracają z wybuchem
	local x = gladko(A.ZYJE, A.ZYJE + 0.5, a) * (if a > A.WYBUCH then exp(-5 * (a - A.WYBUCH)) else 1)
	if x > 0.01 then cc.Enabled, cc.Saturation = true, cc.Saturation - 0.42 * x end
end

---------------------------------------------------------------- nitka
local GR = 0.078 -- grubość nitki
local function odcinek(ef, i, a, b, n, gr, kol, wys) -- kostka od punktu do punktu; n: normalna kartki
	local d = b - a
	local dl = d.Magnitude
	if dl < 0.012 then return end
	local x = d / dl
	local z = n - x * n:Dot(x)
	z = if z.Magnitude > 0.02 then z.Unit else x:Cross(Vector3.yAxis).Unit
	ef:_plytka(ef.najP.n + i, CFrame.fromMatrix((a + b) / 2, x, z:Cross(x), z), V3(dl + 0.7 * gr, gr, wys or gr), kol)
end
local function tonNitki(i, blask) return if blask > 0.5 then JASNA elseif i % 2 == 0 then CIEMNA else CZERW end
function K:_kreska(ef, a) -- narysowana kreska: od łapy czarnego do prawego brzegu. Na papierze jest płaska, ożywiona robi się okrągła
	local n = self.S.ZVector
	local zyje = gladko(A.ZYJE, A.ZYJE + 0.12, a)
	local koniec = mix(45.6, 38.4, gladko(A.WSTAJE, A.WSTAJE + 0.22, a) * (1 - gladko(A.LECI, A.LECI + 0.12, a))) -- od tego miejsca nitka wstała już z papieru
	local w = GRUB + mix(0.012, 0.5 * GR, zyje)
	local puls = (a - A.ZYJE) / 0.26 -- światło biegnie wzdłuż kreski
	for i = 1, KRESEK do
		local p, r = KRESKA[i], KRESKA[i + 1]
		if p[1] >= koniec then break end
		local x1, y1 = r[1], r[2]
		if x1 > koniec then
			y1 = mix(p[2], y1, (koniec - p[1]) / (x1 - p[1]))
			x1 = koniec
		end
		local bl = if puls > 0 and puls < 1.2 then max(0, 1 - 4 * abs(puls - i / KRESEK)) else 0
		odcinek(ef, i, self:_g(p[1], p[2], w), self:_g(x1, y1, w), n, GR * (1 + 0.5 * bl), if zyje < 0.5 then CIEMNA else tonNitki(i, bl), if zyje < 0.5 then 0.02 else nil)
	end
	local yk = mix(18.0, 16.2, clamp((koniec - 37.4) / 3.8, 0, 1))
	if koniec > 41.2 then yk = mix(16.2, 14.2, (koniec - 41.2) / 4.4) end
	return self:_g(koniec, yk, w)
end
function K:_lina(ef, a, P0) -- wolny koniec: wstaje, rozgląda się, odlatuje, ciągnie dół; na końcu jest z niej kawałek przy prawym brzegu
	local S = self.S
	local n = S.ZVector
	local function kier(x, y, z) return S:VectorToWorldSpace(V3(x, y, z)) end
	local W = {}
	local leci = gladko(A.LECI - 0.03, A.LECI + 0.05, a)
	if leci < 1 then -- jak mały wąż: im dalej od kartki, tym bardziej w górę, a głowa kiwa się na boki
		local dl = 0.70 * gladko(A.WSTAJE, A.WSTAJE + 0.22, a) + 1.15 * gladko(A.WSTAJE + 0.06, A.WSTAJE + 0.36, a) - 0.45 * gladko(A.LECI - 0.16, A.LECI - 0.02, a) -- przed skokiem kurczy się
		local wst = gladko(A.WSTAJE, A.WSTAJE + 0.24, a)
		local p = P0
		for i = 1, ROG_LINY do
			local u = i / ROG_LINY
			local k = wst * (2.5 * u ^ 0.8 - 1.5 * max(0, u - 0.62) / 0.38)
			local b = wst * u * (0.95 * sin(13 * (a - A.WSTAJE) - 2.6 * u) + 0.25)
			p += kier(cos(k) * cos(b), sin(b), sin(k) * cos(b)) * (dl / ROG_LINY)
			W[i] = p
		end
	end
	if leci > 0 then
		local g = krzywa(LOT_NITKI, a)
		local H = S * V3(g[2], g[3], g[4])
		if a >= A.DOL_OD - 0.08 then
			local rog = if a >= A.DOL_OD then self:_d(SZEW[1][1], SZEW[1][2], GRUB + 0.5 * GR) else S * (probka(D.dol, DOL, 2, A.DOL_OD) * V3(SZER / 2 - 0.2, 0.1, 0.05))
			H = H:Lerp(rog, gladko(A.DOL_OD - 0.08, A.DOL_OD, a))
		end
		local luz = 1 - gladko(A.LECI + 0.1, A.SZARPIE, a) -- za sobą ciągnie luźny łuk, przy szarpnięciu się napina
		local zwis = gladko(2.14, 2.46, a)
		local C = (P0 + H) / 2 + kier(0.1 * luz, 0.9 * luz, 0.8 * luz) + kier(0.55 * sin(pi * min(1, zwis)) + 0.17 * zwis, 0, 0.35 * sin(pi * zwis) + 0.05)
		local fala = 0.34 * luz + 0.16 * (if a > A.SZARPIE then exp(-6 * (a - A.SZARPIE)) else 0)
		local bok = kier(0, 0.8, 0.6)
		for i = 1, ROG_LINY do
			local u = i / ROG_LINY
			local p = P0:Lerp(C, u):Lerp(C:Lerp(H, u), u) + bok * (fala * sin(pi * u) * sin(9 * u - 34 * a))
			W[i] = if W[i] then W[i]:Lerp(p, leci) else p
		end
	end
	local p = P0
	for i = 1, ROG_LINY do
		odcinek(ef, KRESEK + i, p, W[i], n, GR, tonNitki(i + 1, 0))
		p = W[i]
	end
	return p
end
function K:_szew(ef, a) -- ściegi, lewy brzeg i kreska pod napisem → gdzie jest teraz koniec nitki
	local n = self.S.ZVector
	local w = GRUB + 0.5 * GR
	local function pkt(i) local p = SZEW[i] return if p[3] == 0 then self:_g(p[1], p[2], w) else self:_d(p[1], p[2], w) end
	local p = pkt(1)
	for i = 1, SZWOW do
		if a <= TS[i] then return p end
		local r = pkt(i + 1)
		local x = min(1, (a - TS[i]) / (TS[i + 1] - TS[i]))
		if x < 1 then r = p:Lerp(r, x) + n * ((if i <= 10 then 0.30 else 0.05) * sin(pi * x)) end -- igła przeskakuje łukiem nad papierem
		odcinek(ef, KRESEK + ROG_LINY + i, p, r, n, GR, tonNitki(i, if x >= 1 and a - TS[i + 1] < 0.05 then 1 else 0))
		p = r
	end
	return p
end
local function przestaw(m, cf, bok) -- część z wzoru: niewidoczna, gdy za mała
	if not m then return end
	if not cf or bok < 0.03 then
		if m.CFrame ~= DALEKO then m.CFrame = DALEKO end
		return
	end
	m.Size, m.CFrame = V3(bok, bok, bok), cf
end
function K:_literyIKokarda(ef, a, wyb)
	for j, l in D.litery do
		local m, u = ef.lit and ef.lit[LNR[j]], a - TL[j]
		if not m then continue end
		if u <= 0 or wyb >= 0 then przestaw(m) continue end
		local k = clamp(floor((l[2] + 2.5 - D.DOL_OD) / D.W_D) + 1, 1, PASOW_D)
		local bok = 5 * PX * (1 - exp(-13 * u) * cos(19 * u))
		przestaw(m, self.pd[k].Rotation + self:_d(l[1] + 1.5, l[2] + 2.5, GRUB + 0.13 * bok + 0.5 * exp(-12 * u) * sin(min(pi, 16 * u))), bok)
	end
	local u = a - A.KOKARDA
	local m = ef.kok and ef.kok[1]
	if m then
		if u <= 0 then przestaw(m) else
			local x, y, w = 45.0, 47.2, GRUB + 0.06
			local P, k
			if wyb >= 0 then
				k = PASOW_K
				local od, ile = wK(k)
				P = self.pk[k] * V3((x - D.SZER / 2) * PX * self.sk, (od + ile / 2 - y) * PX * self.sk, w)
			else P = self:_d(x, y, w) end
			przestaw(m, (if wyb >= 0 then self.pk[PASOW_K] else self.pd[PASOW_D]).Rotation * KAT(0, 0, rad(-13) + rad(20) * drgnie(u, 7, 24)) + P, 0.92 * self.sk * odbije(u, 11, 20))
		end
	end
end

---------------------------------------------------------------- otwieranie: smugi wiatru, uderzenie, strzępki
local WIATR = L.E(RGB(226, 240, 252))
function OTW.rysuj(ef, s, q)
	local cf = s.cf
	for i = 1, 16 do -- blade smugi lecą zza kamery w stronę kotka
		local x = (q * (1.5 + 0.6 * los(i, 1)) + los(i, 2)) % 1
		local g = wiatr(q) * (1 - gladko(1.85, 2.10, q)) * min(1, 6 * x, 5 * (1 - x))
		local bok = (los(i, 3) - 0.5) * 11
		ef:_plytka(i, cf * CF(bok + 0.5 * sin(7 * x + i), 0.8 + 8.2 * los(i, 4) + 0.4 * sin(5 * x + 2 * i), -9.0 + 14 * x) * KAT(0.1 * cos(5 * x + 2 * i), 0.12 * cos(7 * x + i), 0), V3(0.055 * g, 0.055 * g, 1.9), WIATR)
	end
	local u = (q - Q.PLASK) / 0.42 -- pac: kurz wokół głowy
	if u > 0 and u < 1 then
		for i = 1, 12 do
			local k = TAU * i / 12 + 0.3
			local r = 1.5 + 1.5 * wyjscie(u, 2.6) * (0.8 + 0.4 * los(i, 5))
			ef:_kostka(16 + i, cf * CF(r * cos(k), 4.1 + 0.8 * r * sin(k) - 0.7 * u * u, -1.6 - 0.5 * u) * KAT(3 * u, i, 2 * u), 0.26 * (1 - u) ^ 0.8, if i % 2 == 0 then KREM else WIATR)
		end
	end
	u = (q - Q.PROSTUJE) / 0.55 -- strzepnięta kartka gubi okruszki papieru
	if u > 0 and u < 1 and s.S then
		for i = 1, 9 do
			local p = s:_g(6 + 4 * i, 32, 0.05) + s.S:VectorToWorldSpace(V3((los(i, 1) - 0.5) * 1.2, -0.5, 0.8 + 0.6 * los(i, 2))) * u
			ef:_kostka(28 + i, CF(p - V3(0, 1.4 * u * u, 0)) * KAT(5 * u + i, 4 * u, 0), 0.13 * (1 - u), KREM)
		end
	end
	if s.S and ef.najP and (q < 0.92 or q > Q.CIECIE) then s:_kreska(ef, -1) end -- między tymi chwilami widać tylko tył kartki
end

---------------------------------------------------------------- akt i finał
local LIN, NA_LINE = 4, 13 -- z tylu lin po tyle kostek zwija się krąg wokół godła
local AKT = { od = 0, akt = A.WYBUCH, godlo = 0.50, baner = 1.95, finalWlasny = true, wiersz = { V3(0.10, 13.3, -11.0), 12.6, V3(0, 7.30, -4.40), 2.30, 1, 2 }, -- godło jak w klasie MYTHIC
	 kostek = { neon = LIN * NA_LINE, plastik = 0 }, wzory = WZORY,
	noc = { RGB(38, 39, 50), RGB(49, 50, 64) },
	chwile = { { A.ZYJE, "nitka_zyje" }, { A.LECI, "nitka_smig" }, { A.SZARPIE, "kartka_dol" }, { A.PISZE, "nitka_pisze" }, { A.KOKARDA - 0.17, "nitka_kokarda" } } }
K.akt = AKT
function AKT.kamera(_, a, wyb)
	local u = krzywa(UJECIA, a)
	local w = gladko(0, 0.5, a) * (if wyb > 0 then 1 - gladko(0, 0.14, wyb) else 1)
	local d = 0.05 * drgnie(a - A.SZARPIE, 7, 30)
	return { V3(u[2], u[3], u[4]), V3(u[5] + 2 * d, u[6] + d, u[7]), u[8], w, rad(u[9]) }
end
function AKT.rysuj(ef, s, a, wyb, o)
	if not s.S or not ef.najP then return end
	if wyb < 0 then
		local P0 = s:_kreska(ef, a)
		local glowka
		if a >= A.WSTAJE then glowka = s:_lina(ef, a, P0) end
		if a > TS[1] then glowka = s:_szew(ef, a) end
		s:_literyIKokarda(ef, a, wyb)
		glowka = glowka or P0
		s.wzrok = s.S:PointToObjectSpace(glowka)
		if a > A.ZYJE and a < A.KOKARDA + 0.05 then ef:_kostka(1, s.S.Rotation * KAT(0, 0, 9 * a) + glowka, 0.17 + 0.05 * sin(24 * a), JASNA) end -- żywy koniec nitki
		for i, t in A.SCIEGI do -- spod każdego ściegu tryskają strzępki wełny
			local u = (a - t) / 0.42
			if u <= 0 or u >= 1 then continue end
			local z = SZEW[2 * i + 1]
			local p = s:_d(z[1], z[2], 0.1)
			for j = 1, 4 do
				local k = TAU * (j + los(i * 7 + j, 1)) / 4
				local r = 0.9 * wyjscie(u, 2.4)
				ef:_kostka(1 + (i - 1) * 4 + j, CF(p + s.S:VectorToWorldSpace(V3(r * cos(k), r * sin(k) - 0.5 * u * u, 0.9 * sin(pi * min(1, 1.2 * u))))) * KAT(6 * u + j, 5 * u, 0), 0.15 * (1 - u) ^ 0.7, if j % 2 == 0 then CZERW else KREM)
			end
		end
		return
	end
	s:_literyIKokarda(ef, a, wyb)

	-- wybuch: cztery liny wystrzeliwują z kartki i zwijają się na niebie w skręcony krąg; gdy stoi, wschodzi w nim godło
	local G = AKT.wiersz
	local g, gb = o.g or -1, o.gb or 0
	local zam = o.zam or -1
	local ekran = o.ekran or s.krag or s.S
	if o.ekran then s.krag = o.ekran.Rotation + o.srG end
	local stoi = gladko(0.25, 0.70, g) -- krąg czeka na niebie, aż godło do niego dorośnie
	local srodek = (s.cf * G[1]):Lerp(o.srG or s.cf * G[1], if zam > 0 then 1 else stoi)
	local bok = mix(G[2], gb, if zam > 0 then 1 else stoi)
	local fin = o.fin or -1
	local puls = if fin > 0 then 0.20 * exp(-4 * fin) * cos(9 * fin) else 0
	local r = 0.80 * bok * (1 + puls)
	local X, Y, Z = ekran.XVector, ekran.YVector, ekran.ZVector
	local tw, TG = o.tw or 9, s:zamarcie(AKT.godlo)
	local x = clamp(tw / TG, 0, 1)
	local obr = 0.35 * max(0, wyb - 0.3) + (if fin > 0 then 1.6 * wyjscie(min(1, fin / 1.2), 3) else 0)
	local start = s.S * V3(0, 0, 0.2)
	local ILE = LIN * NA_LINE
	local znika = if zam > 0 then 1 - gladko(0, 0.22, zam) else 1 -- przy zamykaniu krąg gaśnie pierwszy, zanim światło kartki wpadnie w kotka
	local function krag(kk, rr) return X * (rr * cos(kk)) + Y * (rr * sin(kk)) end
	local function miejsce(v, k) -- droga kostki: z kartki po spirali na swoje miejsce w kręgu
		return start:Lerp(srodek, 1 - (1 - v) ^ 2.2) + krag(k - 3.4 * (1 - v) ^ 1.4, r * (1.18 * sin(0.5 * pi * min(1, 1.25 * v)) - 0.18 * gladko(0.7, 1, v)))
	end
	for i = 0, ILE - 1 do
		local lina, j = i // NA_LINE, i % NA_LINE
		local para, sp = i // 2, i % 2 -- dwie skręcone nitki: co druga kostka
		local k = TAU * (para + 0.5 * sp) / (ILE / 2) + obr
		local u = clamp(1.35 * x - 0.35 * (1 - j / (NA_LINE - 1)), 0, 1) -- początek liny leci pierwszy
		local p, dir, gr, dl
		if u < 1 then
			p = miejsce(u, k)
			dir = miejsce(min(1, u + 0.02), k) - miejsce(max(0, u - 0.02), k)
			dir = if dir.Magnitude > 1e-3 then dir.Unit else X
			gr = mix(0.10, 0.050 * bok, u)
			dl = mix(0.5, TAU * r / ILE * 2.2, u)
		else
			p = srodek + krag(k, r) + Z * ((sp - 0.5) * 0.016 * bok)
			dir = krag(k + pi / 2, cos(0.60)) + krag(k, sin(0.60)) -- wszystkie kostki leżą na ten sam skos, na przemian jasna i ciemna, więc krąg wygląda jak skręcony sznur
			gr, dl = 0.058 * bok, TAU * r / ILE * 2.0
		end
		gr *= znika
		if gr < 0.02 then continue end
		local z = Z - dir * Z:Dot(dir)
		z = if z.Magnitude > 0.02 then z.Unit else X
		ef:_plytka(ef.najP.n + 1 + i, CFrame.fromMatrix(p, dir, z:Cross(dir), z), V3(dl, gr, gr), if sp == 0 then CZERW else CIEMNA)
	end
	if zam > 0 then return end
	-- wełniane kostki: rozprysk z kartki, potem spokojnie krążą za godłem, a przy pełnej liczbie tryskają jeszcze raz
	for i = 1, 24 do
		local u = wyb / (0.75 + 0.5 * los(i, 1))
		if u < 1 then
			local k, v = TAU * (i * 0.618 % 1), 3.5 + 4.5 * los(i, 2)
			local w = 1 - (1 - u) ^ 2.4
			ef:_kostka(i, CF(start + s.S:VectorToWorldSpace(V3(v * cos(k) * w, v * sin(k) * w, (1.5 + 2.5 * los(i, 3)) * w)) - V3(0, 2.2 * u * u, 0)) * KAT(5 * u + i, 4 * u, 0), 0.34 * (1 - u) ^ 0.7 * min(1, 12 * u), if i % 3 == 0 then KREM elseif i % 3 == 1 then CZERW else CIEMNA)
			continue
		end
		if fin > 0 and fin < 1.1 and i <= 16 then
			local y = fin / 1.1
			local k, w = TAU * (i + los(i, 4)) / 16, 1 - (1 - y) ^ 2.6
			ef:_kostka(i, ekran.Rotation * KAT(4 * y + i, 3 * y, 0) + srodek + X * (cos(k) * w * 1.9 * bok) + Y * (sin(k) * w * 1.5 * bok - 0.7 * bok * y * y), 0.13 * bok * (1 - y) ^ 0.7, if i % 3 == 0 then KREM else CZERW)
		elseif i <= 12 and g > 0.4 then
			local k = TAU * i / 12 - 0.5 * g
			ef:_kostka(i, ekran.Rotation * KAT(g + i, 0.7 * g, 0) + srodek + X * (1.08 * bok * cos(k)) + Y * (1.08 * bok * sin(k)) - Z * (0.14 * bok), bok * (0.045 + 0.014 * sin(3 * g + 2 * i)) * gladko(0.4, 0.8, g), if i % 3 == 0 then KREM else CIEMNA)
		end
	end
end
return K
