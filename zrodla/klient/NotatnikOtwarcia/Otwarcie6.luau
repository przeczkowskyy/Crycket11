--!strict
-- COSMIC NOTEBOOK: grawitacja się wyłącza. Kamyki, gwiazdki i kotek unoszą się, książka kręci się powoli jak planeta z pierścieniem i księżycami, a kotek płynie do niej pieskiem. Chwila ciszy, ciążenie wraca i wszystko naraz spada: kotek na łapy, książka w łapki, okładka się otwiera.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze, wyjscie, sprezyscie = L.gladko, L.mix, L.los, L.klucze, L.wyjscie, L.sprezyscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, exp, clamp, atan2, abs = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.clamp, math.atan2, math.abs
local Y, DALEKO = Vector3.yAxis, CFrame.new(0, 4000, 0)
local GASNIE, STAJE, SPADA, LADUJE, LAPIE, OTWIERA, CZAS = 0.10, 1.12, 1.30, 1.42, 1.45, 1.60, 1.80
local AZYMUT, SK = 122, 1.22 -- skąd patrzy kamera, gdy wszystko zamiera (0: zza kotka), i o ile większa jest książka, dopóki krąży
local ZLOTO, ROZ, BLEKIT, FIOLET = { L.E(RGB(255, 206, 70)), L.E(RGB(248, 176, 34)) }, { L.E(RGB(240, 176, 255)), L.E(RGB(207, 114, 247)) }, { L.E(RGB(80, 236, 255)), L.E(RGB(196, 250, 255)) }, { L.E(RGB(150, 96, 246)), L.E(RGB(108, 46, 208)) }
local KAMIEN = { RGB(168, 148, 236), RGB(196, 182, 250), RGB(136, 112, 214) }
local PIER, WEW, GWIAZD, FALA = 16, 10, 10, 12 -- w puli: płytki pierścienia, płytki wewnętrzne, gwiazdki po dwie kostki, fala po ziemi
local KAMYKI, KURZ = 14, 8 -- gładkie: kamyki, kurz spod łap
local GRAW = 290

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
local function doKamery(s: any, p: Vector3): CFrame return CFrame.lookAt(p, s.kamP) * KAT(0, pi, 0) end
local function narasta(q: number, a: number, b: number): number -- całka z łagodnego rozpędu od a do b
	local u = clamp((q - a) / (b - a), 0, 1)
	return (b - a) * (u ^ 3 - u ^ 4 / 2) + max(0, q - b)
end
local function krazy(q: number): number return narasta(q, 0.34, 0.60) - narasta(q, STAJE, SPADA - 0.04) end -- ile czasu wszystko już krąży; na końcu zamiera
local PELNY = krazy(SPADA)

---------------------------------------------------------------- niebo wokół książki (układ kotka)
local function srodek(b: number): Vector3 return V3(-0.22 * b, 5.55, -5.65) end
local function planeta(q: number, b: number): CFrame -- oś przechylona jak u planety; powoli odwraca się okładką do kamery i tak zamiera
	local n = V3(b * sin(rad(AZYMUT)), 0.10, cos(rad(AZYMUT)))
	return przodem(srodek(b) + Y * (0.10 * sin(4.2 * q)), n) * KAT(0, 0, rad(-11) * b) * KAT(0, b * (2.1 * (PELNY - krazy(q)) - 0.20), 0)
end
local function tarcza(n: Vector3): CFrame -- płaszczyzna orbity: Y to jej oś
	local y = n.Unit
	local x = y:Cross(V3(0, 0, 1)).Unit
	return CFrame.fromMatrix(Vector3.zero, x, y, x:Cross(y))
end
-- księżyce: szerokość i wysokość orbity, jej pochylenie w głąb i na ekranie (stopnie), prędkość, start, wielkość
local KSIEZYCE = { { 2.95, 2.90, 52, -8, -2.7, 2.75, 1.0 }, { 3.20, 2.95, 118, 20, -3.7, 3.4, 0.80 }, { 2.75, 2.75, 22, 6, -5.6, 2.1, 0.60 } }
local function ksiezyc(i: number, q: number, b: number): Vector3
	local k = KSIEZYCE[i]
	local a, w, p = k[6] + k[5] * krazy(q), rad(k[3]), rad(k[4])
	local bokiem, wGore = cos(a) * k[1], sin(a) * k[2]
	local ex, ey = bokiem * cos(p) - wGore * cos(w) * sin(p), bokiem * sin(p) + wGore * cos(w) * cos(p)
	local kam = V3(b * sin(rad(AZYMUT)), 0, cos(rad(AZYMUT)))
	return srodek(b) + Y * ey + V3(kam.Z * b, 0, -abs(kam.X)) * ex + kam * (wGore * sin(w))
end
local function upada(p: Vector3, v: Vector3, t: number, g: number): (Vector3, number) -- spada, raz się odbija; drugi wynik: ile czasu od uderzenia w ziemię
	local h = max(0.01, p.Y - g / 2)
	local t1 = (v.Y + (v.Y * v.Y + 2 * GRAW * h) ^ 0.5) / GRAW
	if t < t1 then return p + v * t - Y * (GRAW * t * t / 2), t - t1 end
	local x = t - t1
	return V3(p.X + v.X * (t1 + x * 0.6), g / 2 + max(0, 9 * x - GRAW * x * x / 2), p.Z + v.Z * (t1 + x * 0.6)), x
end

---------------------------------------------------------------- kamera: { sekunda, na co patrzy x, y, z, obrót dookoła kotka, wysokość (stopnie), odległość, kąt }
local function kamera(s: any, q: number): any
	local b = bok(s)
	local a, c = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
	local d = a - c
	local az = b * AZYMUT + (math.deg(atan2(d.X, d.Z)) - b * AZYMUT + 180) % 360 - 180 -- krótszą drogą
	local T: { any } = {
		{ 0, c.X, c.Y, c.Z, az, math.deg(math.asin(d.Y / d.Magnitude)), d.Magnitude, s.kam0[3] },
		{ 0.44, 0, 4.7, -2.8, b * (AZYMUT + 20), 1, 11.0, 54 },
		{ 0.85, 0, 5.1, -3.45, b * (AZYMUT + 11), 1, 9.7, 52 },
		{ SPADA - 0.02, 0, 5.1, -3.55, b * AZYMUT, 3, 9.0, 51 },
		{ LADUJE, 0, 3.7, -2.7, b * (AZYMUT - 12), 11, 9.0, 52 },
		{ CZAS - 0.08, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
	}
	local w = {}
	for i = 2, 8 do w[i] = klucze(T, q, i) end
	local x = q - LADUJE
	local trz = if x > 0 then 0.24 * exp(-9 * x) * sin(46 * x) else 0
	local przechyl = b * rad(5.5) * gladko(0.20, 0.95, q) * (1 - gladko(SPADA, LADUJE, q))
	local cel, e, k = V3(w[2], w[3] + trz, w[4]), rad(w[6]), rad(w[5])
	return { cel + V3(sin(k) * cos(e), sin(e), cos(k) * cos(e)) * w[7], cel, w[8], 1 - gladko(CZAS - 0.30, CZAS, q), przechyl }
end

---------------------------------------------------------------- księżyce z pikseli: lodowy z kraterami, różowy w paski, złoty z plamami
local function kula(barwy: { Color3 }, plama: (number, number) -> boolean)
	return function()
		return L.plaskorzezba(11, 0.5, function(px, py)
			local r = 2 * (px * px + py * py) ^ 0.5
			if r > 1.04 then return nil, 0 end
			local cien = (px - 0.12) ^ 2 + (py - 0.14) ^ 2 > 0.24
			return if cien then barwy[3] elseif plama(px, py) then barwy[2] else barwy[1], 0.05 + 0.20 * (1 - min(1, r) ^ 2) ^ 0.5
		end)
	end
end
local function kratery(px: number, py: number): boolean return (px + 0.14) ^ 2 + (py - 0.17) ^ 2 < 0.013 or (px - 0.19) ^ 2 + (py + 0.10) ^ 2 < 0.018 or (px + 0.19) ^ 2 + (py + 0.20) ^ 2 < 0.008 end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA,
	kostek = { plastik = KAMYKI + KURZ },
	wzory = { { "ksiezyceO6", {
		{ "ksiezyc lodowy", kula({ L.E(RGB(206, 246, 255)), L.E(RGB(120, 206, 246)), L.E(RGB(110, 170, 236)) }, kratery) },
		{ "ksiezyc rozowy", kula({ L.E(RGB(240, 176, 255)), L.E(RGB(207, 114, 247)), L.E(RGB(160, 72, 220)) }, function(px, py) return (py * 11 + 0.18 * px * 11 + 20) // 1 % 3 == 0 end) },
		{ "ksiezyc zloty", kula({ L.E(RGB(255, 222, 110)), L.E(RGB(248, 176, 34)), L.E(RGB(222, 134, 24)) }, kratery) },
	}, 1 } },
	chwile = { { 0.03, "budzi" }, { GASNIE, "bez_ciazenia" }, { 0.42, "pierscien" }, { STAJE, "zamiera" }, { SPADA, "ciazenie" }, { LADUJE, "tup" }, { LAPIE, "lapie" }, { OTWIERA, "otwiera" } },
	kamera = kamera,
	ustaw = function(s, q: number, o)
		local b = bok(s)
		local start: CFrame, strona: CFrame = o.start, o.strona
		local r: any = { lapy = gladko(0.15, 0.40, q), niesie = 1 - gladko(0.12, 0.30, q) }
		local x, y = q - SPADA, q - LAPIE
		local wisi = gladko(GASNIE, 0.56, q)
		local skok = 1.42 * wisi + 0.12 * sin(5.5 * (q - 0.5)) * gladko(0.45, 0.70, q)
		if x > 0 then skok = max(0, skok * (1 - (x / (LADUJE - SPADA)) ^ 2)) end
		local K: CFrame? = nil
		if q < LAPIE then
			r.otw = 0
			local P = planeta(q, b)
			if x < 0 then -- odpływa spod pachy, przekręcając się leniwie
				local u = gladko(0.04, 0.56, q)
				if u < 1 then
					local p0, p1, p2 = start.Position, V3(-2.7, 1.2, -3.0), V3(-2.4, 5.8, -5.2)
					local ab, bc, cd = p0:Lerp(p1, u), p1:Lerp(p2, u), p2:Lerp(P.Position, u)
					P = start.Rotation:Lerp(P.Rotation, gladko(0, 1, u)) + ab:Lerp(bc, u):Lerp(bc:Lerp(cd, u), u)
				end
				K, r.sk = P, mix(o.skala0, SK, u)
			else -- ciążenie wraca: leci w dół jak kamień, w locie obraca się okładką do kotka
				local u = clamp((x - 0.01) / (LAPIE - SPADA - 0.01), 0, 1)
				K = P.Rotation:Lerp(strona.Rotation, gladko(0, 0.92, u)) + V3(mix(P.X, strona.X, gladko(0, 1, u)), mix(P.Y, strona.Y, u ^ 2), mix(P.Z, strona.Z, gladko(0, 1, u)))
				r.sk = mix(SK, 1, u)
			end
		elseif q < OTWIERA then -- ciężka: ugina łapki
			K = strona - Y * (0.42 * sin(pi * clamp(y / 0.13, 0, 1)))
			r.otw = 0.12 * gladko(LAPIE + 0.07, OTWIERA, q) * abs(sin(38 * (q - OTWIERA))) -- okładka już się wyrywa
		end
		r.srodek = K
		-- kotek: unosi się, pochyla i płynie pieskiem do książki; gdy wszystko zamiera, zerka w dół, a potem ląduje przysiadem
		local plynie = gladko(0.34, 0.58, q) * (1 - gladko(STAJE + 0.02, SPADA, q))
		local oj = gladko(STAJE + 0.05, STAJE + 0.12, q)
		local lad = q - LADUJE
		r.skok = skok
		r.sklon = -7 * gladko(GASNIE, 0.26, q) * (1 - gladko(0.28, 0.50, q)) + 30 * gladko(0.30, 0.58, q) * (1 - gladko(STAJE, SPADA - 0.03, q)) + 9 * gladko(0, 0.04, lad) * (1 - gladko(0.10, 0.28, lad))
		r.kuca = 0.44 * gladko(-0.01, 0.04, lad) * (1 - gladko(0.07, 0.25, lad))
		r.strach = 0.85 * oj * (1 - gladko(0.02, 0.16, lad)) + 0.35 * gladko(GASNIE + 0.02, 0.22, q) * (1 - gladko(0.30, 0.46, q))
		r.radosc = gladko(0.04, 0.16, y) * (1 - gladko(OTWIERA, CZAS, q))
		local wzrok = mix(0, -26, gladko(GASNIE, 0.22, q)) -- najpierw patrzy na swoje łapy
		wzrok = mix(wzrok, 4, gladko(0.26, 0.46, q))
		wzrok = mix(wzrok, -8, oj)
		wzrok = mix(wzrok, 14, gladko(0.01, 0.07, x))
		wzrok = mix(wzrok, -20.5, gladko(0.07, LAPIE - SPADA + 0.03, x))
		r.glowa = { wzrok + 20.5 + 1.1 * r.sklon, -b * 40 * oj * (1 - gladko(0.03, 0.12, x)) } -- „oj”: zerka prosto w kamerę
		if q < OTWIERA then
			local wraca = gladko(0.04, LAPIE - SPADA - 0.01, x)
			for _, z in { 1, -1 } do
				local f = 17 * narasta(q, 0.30, 0.52) - 17 * narasta(q, STAJE, SPADA - 0.03) + (if z > 0 then 0 else pi) -- wiosłowanie: naprzód górą, do siebie dołem
				local luz = dlon(V3(2.45 * z, 2.9 + skok + 0.15 * sin(6 * q + z), -0.4), V3(1 * z, 0.5, -0.2), V3(0, -1, -0.3))
				local wio = dlon(V3(1.35 * z, 2.55 + skok + 0.62 * sin(f), -2.15 - 0.80 * cos(f)), V3(-0.15 * z, 0.25 + 0.55 * sin(f), -1), V3(-0.2 * z, -1, 0.35 * cos(f)))
				local gora = dlon(V3(2.35 * z, 4.1 + skok, -0.5), V3(0.8 * z, 1, 0), V3(0, 0.1, -1))
				local H = luz:Lerp(wio, plynie):Lerp(gora, gladko(0, 0.05, x)):Lerp(trzyma(s, if q < LAPIE then strona else K :: CFrame, z), wraca)
				if z > 0 then r.prawa = H else r.lewa = H end
			end
		end
		if q >= LAPIE then r.lewa = naOkladke(s, q, K or strona, if q < OTWIERA then r.otw else o.otw) end
		return r
	end,
	rysuj = function(ef, s, q: number, _)
		local cf: CFrame = s.cf
		local b, P = bok(s), ef.otwP.p
		local x, lad = q - SPADA, q - LADUJE
		local C = srodek(b)
		local kr = krazy(q)
		---------------------------------------------------------------- pierścień: płytki wyskakują jedna po drugiej i krążą; gdy ciążenie wraca, sypią się na ziemię
		local os_ = tarcza(V3(0.34 * b, 1, -0.30))
		for i = 1, PIER + WEW do
			local zew = i <= PIER
			local n, nr = if zew then PIER else WEW, if zew then i else i - PIER
			local a = 2 * pi * nr / n + (if zew then 2.7 else 3.6) * kr * b
			local ros = sprezyscie(clamp((q - 0.40 - 0.24 * nr / n - (if zew then 0 else 0.06)) / 0.16, 0, 1))
			if ros <= 0 then continue end
			local pr = (if zew then 2.22 else 1.74) * (0.45 + 0.55 * ros)
			local M = CF(C) * os_ * KAT(0, a, 0) * CF(0, 0, -pr)
			local roz = if zew then V3(0.72, 0.17, 0.36) else V3(0.66, 0.13, 0.20)
			local kolor = if not zew then ROZ[2] elseif i % 4 == 0 then ROZ[1] else ZLOTO[i % 2 + 1]
			local g = ros
			if x > 0 then
				local v = M.XVector * (-3.2 * b) * (0.5 + los(i, 61)) + (M.Position - C) * 1.3 + Y * (3 * los(i, 62))
				local p, ziemia = upada(M.Position, v, max(0, x - 0.02 * los(i, 63)), 0.17)
				M = M.Rotation * KAT(9 * x * (los(i, 64) - 0.5), 0, 14 * x * (los(i, 65) - 0.5)) + p
				g = 1 - gladko(0.02, 0.15, ziemia)
			end
			if g > 0.02 then ef:_plytka(i, cf * M, roz * g, kolor) end
		end
		---------------------------------------------------------------- księżyce
		for i, m in ef.ksiezyceO6 or {} do
			local k = KSIEZYCE[i]
			local g = k[7] * sprezyscie(clamp((q - 0.46 - 0.07 * i) / 0.18, 0, 1))
			local p = ksiezyc(i, q, b)
			local plask = 1
			if x > 0 then
				local ziemia
				p, ziemia = upada(p, V3(1.5 * (los(i, 71) - 0.5), 1.5, -1.5 * los(i, 72)), x, g)
				plask = 1 - 0.35 * sin(pi * clamp(ziemia / 0.07, 0, 1))
				g *= 1 - gladko(0.08, 0.20, ziemia)
			end
			if g <= 0.03 then
				m.CFrame = DALEKO
			else
				m.Size = V3(g / plask, g * plask, g)
				m.CFrame = doKamery(s, cf * p)
			end
		end
		---------------------------------------------------------------- gwiazdki i kamyki odrywają się od ziemi, wiszą i spadają
		for i = 1, GWIAZD + KAMYKI do
			local gw = i <= GWIAZD
			local t0 = GASNIE + 0.02 + 0.20 * los(i, 81)
			if q <= t0 then continue end
			local a = 2 * pi * (i + 0.7 * los(i, 82)) * 0.382
			local przed = cos(a) * b * sin(rad(AZYMUT)) + sin(a) * cos(rad(AZYMUT)) -- 1: dokładnie między kamerą a kotkiem
			if gw and przed > 0.35 then a += pi end -- gwiazdki trzymają się tła
			local d = if gw then 3.4 + 3.4 * los(i, 83) else 2.0 + 2.6 * los(i, 83)
			local wz = (if gw then 2.2 + 5.6 * los(i, 84) else (0.6 + 3.6 * los(i, 84)) * (if przed > 0.3 then 0.35 else 1)) * wyjscie(clamp((q - t0) / (0.70 + 0.3 * los(i, 85)), 0, 1), 1.8)
			local g = (if gw then 0.66 + 0.42 * los(i, 86) else 0.26 + 0.34 * los(i, 86)) * sprezyscie(clamp((q - t0) / 0.12, 0, 1))
			local p = V3(cos(a) * d, wz + g / 2, sin(a) * d - (if gw then 3.0 else 0.9))
			if x > 0 then
				local ziemia
				p, ziemia = upada(p, V3(cos(a), 0, sin(a)), max(0, x - 0.03 * los(i, 87)), g)
				g *= 1 - gladko(0.02, 0.14, ziemia)
			end
			if g <= 0.02 then continue end
			if gw then
				local E = doKamery(s, cf * p) * KAT(0, 0, 0.25 * sin(2 * q + i))
				local mig = 0.82 + 0.18 * sin(7 * q + 2 * i)
				ef:_plytka(PIER + WEW + 2 * i - 1, E, V3(g * mig, g * 0.28, 0.12), BLEKIT[i % 2 + 1])
				ef:_plytka(PIER + WEW + 2 * i, E, V3(g * 0.28, g * mig, 0.12), BLEKIT[i % 2 + 1])
			else
				ef:_kostka(P + i - GWIAZD, cf * CF(p) * KAT(1.6 * min(q, SPADA) + i, 2.1 * min(q, SPADA) + 2 * i, 0), g, KAMIEN[i % 3 + 1])
			end
		end
		---------------------------------------------------------------- fala po ziemi: płaska i lekka, gdy ciążenie znika; gruba, gdy kotek ląduje
		local fala = if lad > 0 then lad / 0.30 else (q - GASNIE) / 0.40
		if fala > 0 and fala < 1 and (lad > 0 or x < 0) then
			local ciezka = lad > 0
			local rr = (if ciezka then 1.5 else 1.0) + (if ciezka then 3.4 else 4.4) * wyjscie(fala, 2.2)
			for i = 1, FALA do
				local w, m = (i - 1) // 3, ((i - 1) % 3 + 0.5) / 1.5 - 1
				local p = (if w == 0 then V3(m, 0, 1) elseif w == 1 then V3(1, 0, -m) elseif w == 2 then V3(-m, 0, -1) else V3(-1, 0, m)) * rr
				local g = (1 - fala) ^ 0.7
				local roz = if ciezka then V3(0.48, 0.44, 0.44) * g else V3(0.34 * rr * g, 0.08, 0.20 * g)
				ef:_plytka(PIER + WEW + 2 * GWIAZD + i, cf * CF(p + Y * (if ciezka then 0.2 + 0.7 * sin(pi * fala) else 0.08 + 0.5 * fala)) * KAT(0, w * pi / 2, 0), roz, if ciezka then FIOLET[i % 2 + 1] else BLEKIT[1])
			end
		end
		if lad > 0 and lad < 0.26 then -- kurz spod łap
			local u = lad / 0.26
			for i = 1, KURZ do
				local a = 2 * pi * (i + 0.5) / KURZ
				ef:_kostka(P + KAMYKI + i, cf * CF(cos(a) * (0.9 + 1.7 * wyjscie(u, 2)), 0.2 + 0.7 * u, sin(a) * (0.7 + 1.3 * wyjscie(u, 2))) * KAT(3 * u, i, 0), (0.42 + 0.2 * los(i, 91)) * (1 - u) ^ 0.8, KAMIEN[2])
			end
		end
	end,
}
