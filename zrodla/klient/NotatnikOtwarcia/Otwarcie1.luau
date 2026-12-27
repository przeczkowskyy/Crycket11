--!strict
-- SCHOOL NOTEBOOK: zeszyt jest piłką. Wypada spod pachy na stopę, kotek podbija go nogą, potem głową i łapie w łapki. Tor lotu rysuje się kredą jak na tablicy trenera, a po główce z zeszytu sypią się kartki.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, wyjscie = L.gladko, L.mix, L.los, L.wyjscie
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, min, exp, clamp = math.sin, math.cos, math.rad, math.pi, math.min, math.exp, math.clamp
local KOP, GLOWA, LAPIE, OTWIERA, CZAS = 0.40, 0.88, 1.25, 1.42, 1.60
local STOP = 0.035 -- na tyle zeszyt przywiera do stopy i do czoła
local NOGA, CZOLO, LAPKI = V3(0.42, 1.74, -2.86), V3(0, 6.30, -1.68), V3(0, 4.20, -3.66)
local PLASKO = rad(36) -- o tyle trzeba odchylić zeszyt z łapek, żeby leżał okładką do góry
local KREDA, BLEKIT, OKLADKA = L.E(RGB(246, 250, 255)), L.E(RGB(150, 206, 255)), L.E(RGB(58, 146, 255))
local KARTEK = 6

---------------------------------------------------------------- tor zeszytu (układ kotka)
local function lot(q: number, start: Vector3, cel: Vector3): Vector3
	if q < KOP then -- wyślizguje się spod pachy w bok i dookoła, prosto na stopę
		local x = clamp((q - 0.04) / (KOP - 0.04), 0, 1)
		local a, b = V3(-5.4, start.Y + 0.8, 0.9), V3(-3.4, start.Y + 2.6, -4.2)
		x = x * (0.8 + 0.2 * x)
		local ab, bc, cd = start:Lerp(a, x), a:Lerp(b, x), b:Lerp(NOGA, x)
		return ab:Lerp(bc, x):Lerp(bc:Lerp(cd, x), x)
	elseif q < GLOWA then -- świeca przed nosem i z góry na czoło
		local x = clamp((q - KOP - STOP) / (GLOWA - KOP - STOP), 0, 1)
		x += 0.045 * sin(2 * pi * x) -- na szczycie chwilę wisi
		local p = NOGA:Lerp(CZOLO, x)
		return V3(p.X, p.Y + 4 * 2.30 * x * (1 - x), p.Z - 4 * 0.80 * x * (1 - x) ^ 1.4)
	end
	local x = clamp((q - GLOWA - STOP) / (LAPIE - GLOWA - STOP), 0, 1)
	local p = CZOLO:Lerp(cel, x)
	return V3(p.X, p.Y + 4 * 1.6 * x * (1 - x), p.Z)
end
-- kreda: kreski co tyle samo studów, policzone raz
local KRESKI: { any } = {}
do
	local dl, przed = 0.0, lot(KOP + STOP, V3(), LAPKI)
	for q = KOP + STOP + 0.02, LAPIE - 0.15, 0.002 do
		local p = lot(q, V3(), LAPKI)
		dl += (p - przed).Magnitude
		przed = p
		if dl > 0.52 and #KRESKI < 32 then
			dl = 0
			table.insert(KRESKI, { q, CFrame.lookAt(p, lot(q + 0.003, V3(), LAPKI)) })
		end
	end
end
local function dlon(p: Vector3, palce: Vector3, wnetrze: Vector3): CFrame -- dłoń: środek, dokąd palce, dokąd poduszki
	local y = -palce.Unit
	local z = (wnetrze - y * wnetrze:Dot(y)).Unit
	return CFrame.fromMatrix(p + y * 0.30, y:Cross(z), y, z)
end
local function trzyma(s: any, K: CFrame, znak: number): CFrame -- łapka pod zamkniętym zeszytem, tam gdzie w Notatnik.luau; znak: 1 prawa, −1 lewa
	return K * CF(if znak > 0 then -0.829 else 0.731, -0.724, s.m.grubP + 0.345) * KAT(0, 0, pi + rad(9) * znak)
end
local function naOkladke(s: any, q: number, K: CFrame, otw: number): CFrame -- lewa łapka po złapaniu: spod książki na brzeg okładki, a potem razem z nią na drugą stronę
	local cel = K * CF(s.m.SZER / 2 * (1 - otw), 0, 0) * KAT(0, -s.m.klO * otw, 0) * CF(-1.72, -0.724, -s.m.grub - 0.345) * KAT(pi, 0, rad(-9))
	if q >= OTWIERA then return cel end
	local w = gladko(LAPIE + 0.01, OTWIERA - 0.01, q)
	return trzyma(s, K, -1):Lerp(cel, w) + K:VectorToWorldSpace(V3(0, -1.1 * sin(pi * w), 0))
end

---------------------------------------------------------------- kamera: z miejsca gracza prosto do kotka, z tej strony, z której patrzył; jedzie za zeszytem i staje nad ramieniem
local KONIEC, NA_CO, KAT_K = V3(0.95, 10.15, 0.48), V3(0.04, 4.0, -3.32), 46 -- to samo ujęcie, na którym kończy Notatnik.luau
local OD, DO = rad(112), rad(132) -- z boku widać i nogę, i czoło, i pyszczek
local function kamera(s: any, q: number)
	local a, b = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
	local k0 = math.atan2(a.X, a.Z)
	k0 = (s.otwKat or k0) + (k0 - (s.otwKat or k0) + pi) % (2 * pi) - pi -- ciągły, choć kotek może się jeszcze obracać
	s.otwKat, s.otwBok = k0, s.otwBok or (if k0 < 0 then -1 else 1)
	local k1 = s.otwBok * clamp(s.otwBok * k0, OD, DO)
	local x, y = gladko(0, KOP + 0.03, q), gladko(LAPIE - 0.34, CZAS - 0.05, q)
	local k2 = k1 + (math.atan2(KONIEC.X, KONIEC.Z) - k1 + pi) % (2 * pi) - pi
	local k = mix(mix(k0, k1, gladko(0.06, KOP + 0.06, q)), k2, y) -- najpierw podjeżdża, potem okrąża: zeszyt jest pod dalszą łapką
	local r = mix(mix((a * V3(1, 0, 1)).Magnitude, 7.3, x), (KONIEC * V3(1, 0, 1)).Magnitude, y)
	local p = V3(sin(k) * r, mix(mix(a.Y, 2.8, x), KONIEC.Y, y), cos(k) * r)
	local wys = 3.4 + 1.9 * gladko(KOP + 0.02, KOP + 0.34, q) - 0.4 * gladko(GLOWA, LAPIE, q)
	local cel = b:Lerp(V3(0, wys, -1.7), x):Lerp(NA_CO, y)
	local fov = mix(mix(s.kam0[3], 54, x), KAT_K, y)
	for _, od in { KOP, GLOWA } do -- każde odbicie trąca kamerę
		local w = q - od
		if w > 0 then fov -= 2.4 * exp(-9 * w) * cos(16 * w) * min(1, 40 * w) end
	end
	return { p, cel, fov, 1 - gladko(CZAS - 0.24, CZAS - 0.02, q) }
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA,
	chwile = { { 0.03, "budzi" }, { KOP, "kopie" }, { GLOWA, "glowka" }, { LAPIE, "lapie" }, { OTWIERA, "otwiera" } },
	kamera = kamera,
	ustaw = function(s, q: number, o)
		local r: any = {}
		local start: CFrame, strona: CFrame = o.start, o.strona
		if q < LAPIE then
			local S = strona.Rotation
			local kr: CFrame
			if q < KOP then
				local bu = gladko(0, 0.04, q) * (1 - gladko(0.06, 0.12, q)) -- drży pod pachą
				kr = start.Rotation:Lerp(S * KAT(PLASKO, 0, 0), gladko(0.07, KOP - 0.03, q)) * KAT(0, 0, rad(8) * bu * sin(75 * q))
			elseif q < GLOWA then -- podbity w bliższy brzeg fika do przodu, więc w górę leci okładką do widza
				kr = S * KAT(PLASKO + 2 * pi * clamp((q - KOP - STOP) / (GLOWA - KOP - STOP), 0, 1), 0, 0)
			else
				local x = clamp((q - GLOWA - STOP) / (LAPIE - GLOWA - STOP), 0, 1)
				kr = S * KAT(mix(PLASKO, 2 * pi, x), 0, 0)
			end
			local bok = rad(38) * (s.otwBok or 1) * gladko(KOP, KOP + 0.16, q) * (1 - gladko(LAPIE - 0.22, LAPIE, q)) -- okładką trochę w stronę kamery
			r.srodek = KAT(0, bok, 0) * kr + lot(q, start.Position, strona.Position)
			r.sk = mix(o.skala0, 1, gladko(0, KOP, q))
			r.otw = 0
		elseif q < OTWIERA then
			r.otw = 0.12 * gladko(LAPIE + 0.06, OTWIERA, q) * math.abs(sin(38 * (q - OTWIERA))) -- okładka już się wyrywa
		end
		r.lapy = gladko(0.04, 0.20, q)
		r.niesie = 1 - gladko(0.04, 0.12, q)
		r.pozy = { zamach = gladko(0.12, 0.27, q) * (1 - gladko(0.29, KOP - 0.01, q)), kop = gladko(0.29, KOP, q) * (1 - gladko(KOP + 0.10, KOP + 0.30, q)) }
		-- główka: przysiad, wybicie, skinienie
		local g = q - GLOWA
		r.kuca = 0.34 * gladko(-0.24, -0.11, g) * (1 - gladko(-0.11, -0.02, g))
		r.skok = 0.20 * sin(pi * clamp((q - KOP) / 0.26, 0, 1)) + 0.80 * sin(pi * clamp((g + 0.10) / 0.34, 0, 1))
		r.sklon = -9 * gladko(-0.28, -0.12, g) * (1 - gladko(-0.09, 0, g)) + 14 * gladko(-0.01, 0.06, g) * (1 - gladko(0.10, 0.28, g))
		-- głowa odprowadza zeszyt wzrokiem: na stopę, w górę, bach, i do łapek (stopnie w górę od poziomu)
		local wzrok = -20 * gladko(0.08, 0.26, q)
		wzrok = mix(wzrok, 32, gladko(KOP - 0.03, KOP + 0.13, q)) -- odchyla się, bo zeszyt śmiga mu przed nosem
		wzrok = mix(wzrok, 0, gladko(-0.09, 0, g))
		wzrok = mix(wzrok, -26, gladko(0, 0.06, g))
		wzrok = mix(wzrok, 16, gladko(0.08, 0.20, g))
		wzrok = mix(wzrok, -20.5, gladko(LAPIE - 0.14, LAPIE + 0.02, q))
		r.glowa = { wzrok + 20.5 + 1.1 * r.sklon, 0 }
		r.radosc = gladko(0.02, 0.10, g) * (1 - gladko(0.30, 0.46, g))
		-- łapki szeroko, dla równowagi; dopiero po główce idą po zeszyt
		if q < LAPIE then
			local m = 0.40 * sin(2 * pi * clamp((q - 0.1) / 0.55, 0, 1.4))
			local w = gladko(GLOWA + 0.04, LAPIE - 0.04, q)
			r.prawa = dlon(V3(2.45, 2.3 + r.skok + m, 0.75 - m), V3(0.9, -0.35, 0.3), V3(0, -1, -0.3)):Lerp(trzyma(s, strona, 1), w)
			r.lewa = dlon(V3(-2.45, 2.5 + r.skok - m, 0.35 + m), V3(-0.9, -0.2, 0.1), V3(0, -1, -0.3)):Lerp(trzyma(s, strona, -1), w)
		end
		if q >= LAPIE then r.lewa = naOkladke(s, q, strona, if q < OTWIERA then r.otw else o.otw) end
		return r
	end,
	rysuj = function(ef, s, q: number, _)
		local cf: CFrame = s.cf
		-- kreda: kreski zostają tam, gdzie przeleciał zeszyt
		for i, k in KRESKI do
			local x = q - k[1] - 0.045
			if x <= 0 or x > 0.36 then continue end
			local b = (1 + 0.6 * exp(-16 * x)) * min(1, 30 * x) * (1 - gladko(0.14, 0.36, x))
			ef:_plytka(i, cf * k[2], V3(0.19 * b, 0.19 * b, 0.32 * min(1, b)), if i % 4 == 0 then BLEKIT else KREDA)
		end
		-- kopnięcie, główka i złapanie: kredowe kreski uderzenia, zawsze przodem do kamery
		for nr, od in { KOP, GLOWA, LAPIE } do
			local x = (q - od) / (if nr == 3 then 0.20 else 0.26)
			if x <= 0 or x >= 1 then continue end
			local sr = if nr == 1 then NOGA - V3(0, 0.2, 0) elseif nr == 2 then CZOLO else LAPKI
			local p = cf * sr
			local gz = (s.kamP - p).Unit
			local gx = Vector3.yAxis:Cross(gz).Unit
			local EK = CFrame.fromMatrix(p, gx, gz:Cross(gx), gz)
			local ile, moc = (if nr == 3 then 8 else 12), (if nr == 1 then 1 elseif nr == 2 then 1.15 else 0.7)
			for i = 1, ile do
				local a = 2 * pi * (i - 0.5) / ile
				local dluga = if i % 2 == 0 then 1 else 0.66
				local r0 = (1.45 + 1.5 * wyjscie(x)) * (if nr == 3 then 1.15 else 1)
				local dl = 1.15 * moc * dluga * sin(pi * min(1, 0.18 + 0.82 * x)) ^ 0.8
				local gr = 0.20 * moc * (1 - x ^ 3)
				ef:_plytka(32 + 12 * (nr - 1) + i, EK * KAT(0, 0, a) * CF(r0 + dl / 2, 0, 0), V3(dl, gr, gr), if i % 2 == 0 then KREDA else OKLADKA)
			end
		end
		-- kartki wyrwane główką: bryzgają na boki, chwilę szybują i maleją
		for i, k in ef.kartkiZeszytu or {} do
			local x = q - GLOWA - 0.012 * i
			local zyje = 0.34 + 0.08 * los(i, 1)
			if x <= 0 or x >= zyje then
				k.CFrame = CF(0, 4000, 0)
				continue
			end
			local a = rad(-165 + 150 * (i - 0.5) / KARTEK + 14 * (los(i, 2) - 0.5)) * (s.otwBok or 1) -- na drugą stronę niż kamera, żeby nie zasłoniły zeszytu
			local v = V3(sin(a) * 13, 3.5 + 6.5 * los(i, 3), -cos(a) * 17)
			local p = CZOLO + V3(0, 0.3, 0) + v * ((1 - exp(-4 * x)) / 4) - V3(0, 10 * x * x, 0)
			local b = 1.60 * gladko(0, 0.06, x) * (1 - gladko(zyje - 0.16, zyje, x))
			k.Size = V3(b, b, b)
			k.CFrame = cf * CF(p) * KAT(0, -a, 0) * KAT(0.7 * sin(9 * x + i) - 0.7, 3 * x * (los(i, 4) - 0.5), 7 * x * (los(i, 5) - 0.3))
		end
	end,
	wzory = { { "kartkiZeszytu", { { "kartka z zeszytu", function() -- biała, w niebieskie linie, z czerwonym marginesem
		return L.plaskorzezba(16, 0.5, function(px, py)
			local x, y = (px + 0.5) * 16 // 1, (py + 0.5) * 16 // 1
			if x < 2 or x > 13 or (x == 2 and y % 3 == 1) then return nil, 0 end -- z boku dziurki po sprężynce
			return if x == 4 then RGB(240, 80, 108) elseif y % 3 == 0 and y > 0 and y < 14 then RGB(126, 168, 236) else RGB(250, 251, 255), 0.022
		end, { mat = Enum.Material.SmoothPlastic })
	end } }, KARTEK } },
}
