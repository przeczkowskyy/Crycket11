--!strict
-- ANCIENT NOTEBOOK: stara księga sama unosi się nad kotkiem, zapieczętowana. Z ziemi wyrywa się sześć kamiennych tabliczek i jedna po drugiej, coraz szybciej, wskakuje w okładkę jak zapadki zamka; gdy krąg się domknie, pieczęć pęka na kawałki.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze, wyjscie = L.gladko, L.mix, L.los, L.klucze, L.wyjscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, exp, clamp, atan2 = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.clamp, math.atan2
local Y = Vector3.yAxis
local WSKOK, PEKA, LAPIE, OTWIERA, CZAS = { 0.50, 0.61, 0.71, 0.79, 0.86, 0.92 }, 1.01, 1.24, 1.42, 1.60 -- kiedy która tabliczka trafia w okładkę
local AZYMUT, SK = 104, 1.40 -- skąd patrzy kamera (0: zza kotka) i o ile większa jest księga w tym ujęciu
local LOT = 0.13 -- tyle trwa skok tabliczki
local DALEKO = CF(0, 4000, 0)
local ZLOTO, JASNE = L.E(RGB(255, 178, 48)), L.E(RGB(255, 232, 160))
local ZIEMIA = { RGB(146, 104, 62), RGB(196, 150, 96), RGB(112, 78, 46) }
local LAK = { L.E(RGB(224, 34, 60)), L.E(RGB(248, 84, 102)), L.E(RGB(166, 18, 44)) }
local GRUD, ODLAMKOW = 18, 16

---------------------------------------------------------------- miejsca na okładce i dookoła księgi (układ księgi widzianej od okładki: X w lewo patrzącego, Y w górę)
local GNIAZDA: { Vector3 } = {} -- gdzie na okładce siada tabliczka: kolejno, zgodnie z zegarem, od lewej na górze
local CZEKA: { Vector3 } = {} -- gdzie wisi, zanim skoczy: tylko tam, gdzie nie zasłania jej głowa kotka
for i = 1, 6 do
	local a = rad(150 - 60 * (i - 1))
	GNIAZDA[i] = V3(-cos(a) * 0.62, sin(a) * 0.84, 0)
	local c = rad(158 - 43 * (i - 1))
	CZEKA[i] = V3(-cos(c) * 2.70, sin(c) * 2.10 + 0.1, 0)
end

local RAMKA: { any } = { -- { która tabliczka ją zapala, x0, y0, x1, y1 } w ułamkach połowy boku
	{ 1, 1, 0, 1, 1 }, { 1, 1, 1, 0.5, 1 }, { 2, 0.5, 1, -0.5, 1 }, { 3, -0.5, 1, -1, 1 }, { 3, -1, 1, -1, 0 },
	{ 4, -1, 0, -1, -1 }, { 4, -1, -1, -0.5, -1 }, { 5, -0.5, -1, 0.5, -1 }, { 6, 0.5, -1, 1, -1 }, { 6, 1, -1, 1, 0 },
}

---------------------------------------------------------------- pomocnicze
local function bok(s: any): number -- z której strony patrzy kamera; wybrane raz (1 z prawej kotka, −1 z lewej)
	if not s.otwBok then
		local a, b = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
		s.otwBok = if a.X - b.X < -0.5 then -1 else 1
	end
	return s.otwBok
end
local function przodem(p: Vector3, n: Vector3): CFrame -- książka w punkcie p, okładką w stronę n
	local z = -n.Unit
	local x = Y:Cross(z).Unit
	return CFrame.fromMatrix(p, x, z:Cross(x), z)
end
local function dlon(p: Vector3, palce: Vector3, wnetrze: Vector3): CFrame -- dłoń: środek, dokąd palce, dokąd poduszki
	local y = -palce.Unit
	local z = (wnetrze - y * wnetrze:Dot(y)).Unit
	return CFrame.fromMatrix(p + y * 0.30, y:Cross(z), y, z)
end
local function trzyma(s: any, K: CFrame, znak: number): CFrame -- łapka pod zamkniętą książką, tam gdzie w Notatnik.luau; znak: 1 prawa, −1 lewa
	return K * CF(if znak > 0 then -0.829 else 0.731, -0.724, s.m.grubP + 0.345) * KAT(0, 0, pi + rad(9) * znak)
end
local function naOkladke(s: any, q: number, K: CFrame, otw: number): CFrame -- lewa łapka po złapaniu: spod książki na brzeg okładki, a potem razem z nią na drugą stronę
	local cel = K * CF(s.m.SZER / 2 * (1 - otw), 0, 0) * KAT(0, -s.m.klO * otw, 0) * CF(-1.72, -0.724, -s.m.grub - 0.345) * KAT(pi, 0, rad(-9))
	if q >= OTWIERA then return cel end
	local w = gladko(LAPIE + 0.01, OTWIERA - 0.01, q)
	return trzyma(s, K, -1):Lerp(cel, w) + K:VectorToWorldSpace(V3(0, -1.1 * sin(pi * w), 0))
end
local function stuk(q: number): (number, number) -- odbicie po ostatnim trafieniu 1 → 0 i numer tabliczki
	for i = 6, 1, -1 do
		if q >= WSKOK[i] then return exp(-13 * (q - WSKOK[i])), i end
	end
	return 0, 0
end
local function wisi(q: number, b: number): CFrame -- księga w powietrzu: płynie, każda tabliczka ją odpycha i przechyla, przed pęknięciem cała drży
	local K = przodem(V3(0.3 * b, 4.95, -4.95), V3(b * sin(rad(AZYMUT - 10)), 0.04, cos(rad(AZYMUT - 10))))
	K = K * CF(0, 0.10 * sin(4.4 * q), 0) * KAT(rad(2.5) * sin(3.1 * q), rad(3) * sin(2.6 * q + 1), rad(2.5) * sin(2.2 * q))
	for i, t in WSKOK do
		local x = q - t
		if x > 0 then
			local w = (0.75 + 0.09 * i) * exp(-11 * x) * cos(15 * x)
			local g = GNIAZDA[i]
			K = K * CF(0, 0, 0.42 * w) * KAT(0.30 * g.Y * w, -0.42 * g.X * w, 0)
		end
	end
	local dr = gladko(0.90, PEKA, q)
	return K * CF(0.05 * dr * sin(90 * q), 0.04 * dr * sin(71 * q), 0) * KAT(0, 0, rad(2.4) * dr * sin(83 * q))
end

---------------------------------------------------------------- kamera: { sekunda, na co patrzy x, y, z, obrót dookoła kotka, wysokość (stopnie), odległość, kąt }
local function kamera(s: any, q: number): any
	local b = bok(s)
	local a, c = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
	local d = a - c
	local az = b * AZYMUT + (math.deg(atan2(d.X, d.Z)) - b * AZYMUT + 180) % 360 - 180 -- krótszą drogą
	local T: { any } = {
		{ 0, c.X, c.Y, c.Z, az, math.deg(math.asin(d.Y / d.Magnitude)), d.Magnitude, s.kam0[3] },
		{ 0.38, 0, 5.02, -3.15, b * AZYMUT, 3, 9.6, 46 },
		{ PEKA - 0.02, 0, 4.98, -3.35, b * (AZYMUT + 3), 2, 8.6, 43 },
		{ PEKA + 0.10, 0, 4.60, -3.00, b * (AZYMUT - 10), 7, 9.2, 48 },
		{ CZAS - 0.08, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
	}
	local w = {}
	for i = 2, 8 do w[i] = klucze(T, q, i) end
	local cel, e, k = V3(w[2], w[3], w[4]), rad(w[6]), rad(w[5])
	return { cel + V3(sin(k) * cos(e), sin(e), cos(k) * cos(e)) * w[7], cel, w[8] - 1.2 * (stuk(q)), 1 - gladko(CZAS - 0.30, CZAS, q) }
end

---------------------------------------------------------------- rzeźby: trzy tabliczki (łapka, ryba, fala) i pieczęć z łapką
local ZNAKI = {
	{ "..##.##..", "#.##.##.#", "#.......#", "..#####..", ".#######.", ".#######.", "..##.##.." },
	{ ".........", "..###...#", ".#####.##", "##.######", ".#####.##", "..###...#", "........." },
	{ "#...#...#", "##.###.##", ".###.###.", "..#...#..", "#...#...#", "##.###.##", ".###.###." },
}
local function tabliczka(nr: number)
	local Z = ZNAKI[nr]
	local K1, K2, K3, RYT, BRZEG = L.E(RGB(206, 178, 134)), L.E(RGB(188, 158, 114)), L.E(RGB(160, 130, 90)), L.E(RGB(255, 196, 70)), L.E(RGB(104, 72, 42))
	return L.plaskorzezba(13, 0.5, function(px, py)
		local x, y = (px + 0.5) * 13 // 1, 12 - (py + 0.5) * 13 // 1
		local wx, wy = min(x, 12 - x), min(y, 12 - y)
		if wx + wy < 1 + (x * 3 + y + nr) % 2 then return nil, 0 end -- obtłuczone rogi
		if wx == 0 or wy == 0 then return K3, 0.13 end
		local w = Z[y - 2]
		local function jest(i, j) local r = Z[j - 2] return r ~= nil and i >= 2 and string.sub(r, i - 1, i - 1) == "#" end
		if w and jest(x, y) then return RYT, 0.17 end
		for i = -1, 1 do for j = -1, 1 do if jest(x + i, y + j) then return BRZEG, 0.10 end end end
		return if (x // 3 + y // 3 + nr) % 2 == 0 then K1 else K2, 0.13
	end) -- siatka świeci, więc ryty żarzą się w każdym świetle; sam kamień ma przygaszone barwy
end
local function pieczec()
	local Z = ZNAKI[1]
	return L.plaskorzezba(15, 0.5, function(px, py)
		local x, y = (px + 0.5) * 15 // 1 - 7, 7 - (py + 0.5) * 15 // 1
		local r = (x * x + y * y) ^ 0.5 + (if (x * 5 + y * 3) % 7 == 0 then 0.5 else 0)
		if r > 7.6 then return nil, 0 end
		local w = Z[y + 4]
		if w and x >= -4 and x <= 4 and string.sub(w, x + 5, x + 5) == "#" then return L.E(RGB(255, 206, 70)), 0.17 end
		return if r > 5.9 then LAK[if x + y > 0 then 3 else 2] else LAK[1], if r > 5.9 then 0.15 else 0.09
	end)
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA,
	kostek = { plastik = GRUD },
	wzory = {
		{ "tabliczkiO3", { { "tabliczka lapka", function() return tabliczka(1) end }, { "tabliczka ryba", function() return tabliczka(2) end }, { "tabliczka fala", function() return tabliczka(3) end } }, 2 },
		{ "pieczecO3", { { "pieczec z laku", pieczec } }, 0 },
	},
	chwile = { { 0.03, "budzi" }, { 0.16, "kamienie" }, { WSKOK[1], "zapadka", 1 }, { WSKOK[2], "zapadka", 2 }, { WSKOK[3], "zapadka", 3 }, { WSKOK[4], "zapadka", 4 }, { WSKOK[5], "zapadka", 5 }, { WSKOK[6], "zapadka", 6 }, { PEKA, "pieczec" }, { LAPIE, "lapie" }, { OTWIERA, "otwiera" } },
	kamera = kamera,
	ustaw = function(s, q: number, o)
		local b = bok(s)
		local start: CFrame, strona: CFrame = o.start, o.strona
		local r: any = { lapy = gladko(0.06, 0.30, q), niesie = 1 - gladko(0.04, 0.16, q) }
		local x = q - PEKA
		if q < LAPIE then
			r.otw = 0
			local K = wisi(min(q, PEKA), b)
			if x < 0 then
				local u = gladko(0.04, 0.38, q)
				local p0, p1, p2 = start.Position, V3(-4.6, 2.0, -2.2), V3(-2.2, 6.4, -5.6)
				local ab, bc, cd = p0:Lerp(p1, u), p1:Lerp(p2, u), p2:Lerp(K.Position, u)
				r.srodek = if u < 1 then start.Rotation:Lerp(K.Rotation, u) + ab:Lerp(bc, u):Lerp(bc:Lerp(cd, u), u) else K
				r.sk = mix(o.skala0, SK, u)
			else -- pieczęć pękła: księga podskakuje i spada w łapki
				local u = clamp(x / (LAPIE - PEKA), 0, 1)
				r.srodek = K.Rotation:Lerp(strona.Rotation, gladko(0, 0.95, u)) + K.Position:Lerp(strona.Position, u * (0.4 + 0.6 * u)) + Y * (4 * 0.55 * u * (1 - u))
				r.sk = mix(SK, 1, gladko(0.1, 1, u)) * (1 + 0.12 * exp(-16 * x) * sin(40 * x))
			end
		elseif q < OTWIERA then
			r.otw = 0.12 * gladko(LAPIE + 0.06, OTWIERA, q) * math.abs(sin(38 * (q - OTWIERA))) -- okładka już się wyrywa
		end
		-- kotek zadziera głowę, przy każdym stuknięciu wciąga szyję, a gdy pieczęć pęka, zasłania się łapkami
		local w, nr = stuk(q)
		if x > 0 then w = 0 end
		local pada = gladko(0, 0.06, x) * (1 - gladko(0.10, 0.24, x))
		r.kuca = (0.06 + 0.02 * nr) * w + 0.12 * gladko(0.88, PEKA, q) * (1 - gladko(0, 0.05, x)) + 0.10 * pada
		r.sklon = -7 * gladko(0.14, 0.40, q) * (1 - gladko(LAPIE - 0.16, LAPIE, q)) - 11 * pada
		r.skok = 0.34 * sin(pi * clamp((x + 0.01) / 0.22, 0, 1))
		r.strach = 0.30 * w + 0.35 * gladko(0.88, PEKA, q) * (1 - gladko(0, 0.05, x)) + 0.9 * pada
		r.radosc = gladko(LAPIE - 0.06, LAPIE + 0.05, q) * (1 - gladko(OTWIERA, CZAS, q))
		local wzrok = mix(0, 24, gladko(0.12, 0.36, q))
		wzrok = mix(wzrok, -20.5, gladko(PEKA + 0.08, LAPIE + 0.02, q))
		r.glowa = { wzrok + 20.5 + 1.1 * r.sklon - 7 * w, 0 }
		if q < LAPIE then
			local wraca = gladko(PEKA + 0.09, LAPIE - 0.03, q)
			for _, znak in { 1, -1 } do
				local cud = V3((2.35 + 0.18 * w) * znak, 3.30 + 0.12 * sin(5 * q + znak) - 0.5 * w, -1.05) -- „ojej”: łapki szeroko, wnętrzem do księgi
				local osl = V3(1.05 * znak, 4.15, -2.15)
				local H = dlon(cud:Lerp(osl, pada), V3(0.55 * znak, 1, -0.25):Lerp(V3(-0.25 * znak, 1, 0), pada), V3(-0.2 * znak, 0.1, -1)):Lerp(trzyma(s, strona, znak), wraca)
				if znak > 0 then r.prawa = H else r.lewa = H end
			end
		end
		if q >= LAPIE then r.lewa = naOkladke(s, q, strona, if q < OTWIERA then r.otw else o.otw) end
		return r
	end,
	rysuj = function(ef, s, q: number, _)
		local cf: CFrame = s.cf
		local b, P = bok(s), ef.otwP.p
		local x = q - PEKA
		local K = cf * CF(s.gdzie) * (cf:Inverse() * s.zawias).Rotation -- księga w tej klatce
		local sk = s.sk
		local przod = -(0.30 * sk + 0.02) -- powierzchnia okładki
		local WIS = cf * wisi(PEKA, b) -- księga w chwili pęknięcia
		---------------------------------------------------------------- tabliczki
		for i, m in ef.tabliczkiO3 or {} do
			local nr = (i - 1) // 2 + 1 + 3 * ((i - 1) % 2) -- lista ma parami te same znaki; na okładce idą na przemian
			local od = 0.12 + 0.025 * nr
			local G, H = GNIAZDA[nr], CZEKA[nr]
			local bokT = 1.20
			local M: CFrame
			if q < od or x > 0.36 then
				m.CFrame = DALEKO
				continue
			elseif x < 0 then
				local K0 = cf * wisi(0.4, b) -- czekające nie drgają razem z księgą
				local w = wyjscie(clamp((q - od) / 0.26, 0, 1), 3)
				local wez = K0 * V3(H.X, H.Y + 0.10 * sin(5 * q + 2 * nr), -0.25)
				local dol = V3(wez.X, cf.Y - 0.9, wez.Z)
				local t = q - (WSKOK[nr] - LOT)
				if t < 0 then -- wyskakuje z ziemi i wisi, przed skokiem cofa się
					local cof = gladko(-0.09, 0, t)
					M = CF(dol:Lerp(wez, w) + (wez - K0.Position).Unit * (0.55 * cof)) * K0.Rotation * KAT(0, pi + 4 * (1 - w) * (if nr % 2 == 0 then 1 else -1), rad(9) * sin(3 * q + nr))
				else
					local u = min(1, t / LOT) ^ 2.2
					local cel = K * CF(G.X * sk, G.Y * sk, przod - 0.06 * sk) * KAT(0, pi, 0)
					local od2 = CF(wez + (wez - K0.Position).Unit * 0.55) * K0.Rotation * KAT(0, pi, rad(9) * sin(3 * (WSKOK[nr] - LOT) + nr))
					M = od2:Lerp(cel, u)
					bokT = mix(1.20, 0.50 * sk, u) * (1 + 0.35 * exp(-16 * max(0, t - LOT)) * gladko(LOT - 0.001, LOT, t))
				end
			else -- pieczęć pękła: tabliczki odskakują z okładki na boki i spadają
				local g = WIS * CF(G.X * SK, G.Y * SK, przod - 0.1)
				local v = WIS:VectorToWorldSpace(V3(G.X * 22, G.Y * 9 + 5, 1 + 3 * los(nr, 1)))
				M = CF(g.Position + v * ((1 - exp(-2 * x)) / 2) - Y * (13 * x * x)) * WIS.Rotation * KAT(0, pi, 0) * KAT(9 * x * (los(nr, 2) - 0.5), 7 * x, 8 * x * (los(nr, 3) - 0.5))
				bokT = mix(0.50 * SK, 0.95, gladko(0, 0.1, x)) * (1 - gladko(0.20, 0.36, x))
			end
			m.Size = V3(bokT, bokT, bokT * 1.4)
			m.CFrame = M
		end
		---------------------------------------------------------------- pieczęć: jest od początku, puchnie i pęka
		local pie = ef.pieczecO3
		if pie then
			if q < 0.10 or x > 0 then
				pie.CFrame = DALEKO
			else
				local w = stuk(q)
				local g = 0.80 * sk * gladko(0.10, 0.24, q) * (1 + 0.10 * w + 0.16 * gladko(0.93, PEKA, q))
				pie.Size = V3(g, g, g * 1.3)
				pie.CFrame = K * CF(0, 0, przod - 0.05) * KAT(0, pi, 0)
			end
		end
		if x > 0 and x < 0.46 then -- kawałki laku lecą na boki i na widza
			for i = 1, ODLAMKOW do
				local zyje = 0.28 + 0.16 * los(i, 21)
				local x = max(0, x - 0.035) -- przez dwie klatki widać pieczęć w kawałkach, dopiero potem lecą
				local u = x / zyje
				if u >= 1 then continue end
				local a = 2 * pi * (i + 0.7 * los(i, 22)) / ODLAMKOW
				local wn = i % 3 == 0
				local r0 = if wn then 0.18 else 0.45
				local v = WIS:VectorToWorldSpace(V3(-cos(a) * (6 + 6 * los(i, 23)), sin(a) * (6 + 5 * los(i, 24)) + 2.5, -6 - 7 * los(i, 25)))
				local p = WIS * V3(-cos(a) * r0 * SK, sin(a) * r0 * SK, przod - 0.12) + v * ((1 - exp(-3 * x)) / 3) - Y * (14 * x * x)
				local g = (if wn then 0.52 else 0.40) * (0.8 + 0.5 * los(i, 26)) * (1 - u ^ 3)
				ef:_plytka(40 + i, CF(p) * WIS.Rotation * KAT(12 * x * (los(i, 27) - 0.5), 10 * x * (los(i, 28) - 0.5), a + 9 * x * (los(i, 29) - 0.5)), V3(g, g * 0.8, 0.20), LAK[i % 3 + 1])
			end
		end
		---------------------------------------------------------------- grudy ziemi spod tabliczek
		if q < 0.80 then
			local K0 = cf * wisi(0.4, b)
			for i = 1, GRUD do
				local nr = (i - 1) % 6 + 1
				local t = q - (0.13 + 0.025 * nr)
				local zyje = 0.36 + 0.14 * los(i, 31)
				if t <= 0 or t >= zyje then continue end
				local w = K0 * V3(CZEKA[nr].X, 0, -0.25)
				local a = 2 * pi * los(i, 32)
				local p = V3(w.X, cf.Y, w.Z) + V3(cos(a) * (0.4 + 3 * t), 7.5 * (0.7 + 0.5 * los(i, 33)) * t - 19 * t * t, sin(a) * (0.4 + 3 * t))
				local g = (0.30 + 0.22 * los(i, 34)) * (1 - (t / zyje) ^ 3)
				ef:_kostka(P + i, CF(p.X, max(p.Y, cf.Y + g / 2), p.Z) * KAT(6 * t, i, 5 * t), g, ZIEMIA[i % 3 + 1])
			end
		end
		---------------------------------------------------------------- ramka dookoła księgi: każde trafienie zapala następną część, zgodnie z zegarem; domknięta bieleje i zaciska się na pieczęci
		if x < 0 then
			local bialy = gladko(0.92, PEKA - 0.04, q)
			local zacisk = 1 - 0.72 * gladko(0.94, PEKA, q) ^ 2
			local A, B = (0.891 * sk + 0.30) * zacisk, (1.2075 * sk + 0.30) * zacisk
			for i, k in RAMKA do
				local t = q - WSKOK[k[1]]
				if t <= 0 then continue end
				local a, c = V3(k[2] * A, k[3] * B, 0), V3(k[4] * A, k[5] * B, 0)
				local d = (c - a) * min(1, t / 0.06)
				local gr = (0.17 + 0.16 * exp(-14 * t) + 0.08 * bialy) * (0.5 + 0.5 * zacisk)
				ef:_plytka(i, K * CF(a + d / 2 + V3(0, 0, przod - 0.30)), V3(math.abs(d.X) + gr, math.abs(d.Y) + gr, 0.16), if bialy > 0.4 or t < 0.05 then JASNE else ZLOTO)
			end
		end
		if x > 0 and x < 0.20 then -- i odskakuje na zewnątrz, gdy pieczęć puszcza
			local u = x / 0.20
			local w = mix(0.30, 1.75, wyjscie(u, 3))
			for i, k in RAMKA do
				local a, c = V3(k[2] * 1.7 * w, k[3] * 2.1 * w, 0), V3(k[4] * 1.7 * w, k[5] * 2.1 * w, 0)
				local d = c - a
				local gr = 0.30 * (1 - u ^ 2)
				ef:_plytka(i, WIS * CF((a + c) / 2 + V3(0, 0, przod - 0.35)), V3(math.abs(d.X) * (1 - 0.4 * u) + gr, math.abs(d.Y) * (1 - 0.4 * u) + gr, 0.16 * (1 - u) + 0.03), JASNE)
			end
		end
		for nr, t0 in WSKOK do -- iskry spod wbitej tabliczki
			local t = (q - t0) / 0.22
			if t <= 0 or t >= 1 or x > 0 then continue end
			local G = GNIAZDA[nr] * sk
			for i = 1, 5 do
				local a = 2 * pi * (i + 0.5 * (nr % 2)) / 5
				local w = wyjscie(t, 3)
				ef:_kostka(#RAMKA + 5 * (nr - 1) + i, K * CF(G.X + cos(a) * (0.35 + 1.0 * w), G.Y + sin(a) * (0.35 + 1.0 * w) - 0.5 * t * t, przod - 0.25 - 0.3 * w) * KAT(0, 0, a), 0.24 * (1 - t) ^ 0.7, if i % 2 == 0 then JASNE else ZLOTO)
			end
		end
	end,
}
