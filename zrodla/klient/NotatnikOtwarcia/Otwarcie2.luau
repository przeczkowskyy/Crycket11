--!strict
-- LEATHER NOTEBOOK: dziennik podróżnika spięty paskiem z klamrą. Kotek zapiera się i ciągnie za pasek raz, drugi, trzeci, aż klamra strzela (klik!), pasek odwija się jak bicz, a wirująca książka sypie dookoła piaskiem.
local L: any = (require :: any)(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local gladko, mix, los, klucze = L.gladko, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, exp, clamp, atan2 = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.clamp, math.atan2
local Y = Vector3.yAxis
local CIAGNIE, KLIK, TRZASK, LAPIE, OTWIERA, CZAS = { 0.42, 0.57, 0.71 }, 0.80, 1.03, 1.24, 1.42, 1.60
local AZYMUT, SK = 122, 1.25 -- skąd patrzy kamera (0: zza kotka) i o ile większa jest książka w tym ujęciu
local LAPKI = V3(0, 4.20, -3.66)
local NAPIECIE: { any } = { { 0.32, 0 }, { 0.42, 0.50 }, { 0.49, 0.24 }, { 0.57, 0.76 }, { 0.63, 0.44 }, { 0.71, 1.0 }, { KLIK, 1.14 } }
local SKORA = { RGB(188, 108, 48), RGB(150, 80, 34) }
local JASNA = RGB(232, 158, 84)
local ZLOTO, ZLOTO2 = RGB(255, 198, 52), RGB(255, 230, 140)
local PIASEK = { RGB(255, 208, 112), RGB(242, 172, 70), RGB(255, 234, 178), RGB(222, 146, 56) }
local BICZ = rad(126) -- w tę stronę strzela koniec paska: nad głowę kotka
local BLYSK, KREM = L.E(RGB(255, 250, 226)), L.E(RGB(255, 226, 150))
local PASEK, ZIAREN, NITEK = 16, 46, 9 -- ile klocków ma pasek, ile jest ziaren piasku i ile nitek pryska ze szwów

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
local function sila(q: number): number return if q < KLIK then klucze(NAPIECIE, q, 2) else 0 end -- jak mocno kotek ciągnie
local function drzy(q: number): number return sin(76 * q) * gladko(0.62, KLIK, q) end -- tuż przed pęknięciem wszystko drży
local function stoi(b: number): CFrame return przodem(V3(0.15 * b, 3.12, -3.62), V3(b * sin(rad(AZYMUT)), 0.10, cos(rad(AZYMUT)))) end
local function lapa(q: number, b: number): Vector3 -- łapka z końcem paska
	local c = sila(min(q, KLIK - 0.001))
	local p = V3((1.75 + 1.05 * c) * b, 2.66 - 0.14 * c + 0.06 * drzy(min(q, KLIK)), -1.75 + 1.05 * c)
	return p:Lerp(V3(2.6 * b, 3.75, 0.2), gladko(KLIK, KLIK + 0.11, q)) -- pasek puścił: łapka leci do tyłu
end
local function trzymana(q: number, b: number): CFrame -- książka w łapce: pasek szarpie ją do kotka
	local c = sila(min(q, KLIK - 0.001))
	local K = stoi(b)
	return (K + V3(0.34 * b, -0.05, 0.34) * c + Y * (0.04 * drzy(min(q, KLIK)))) * KAT(0, 0, b * (rad(11) * c + rad(2.6) * drzy(min(q, KLIK))))
end
local function wLocie(q: number): number return clamp((q - KLIK - 0.02) / (LAPIE - KLIK - 0.02), 0, 1) end
local function tor(q: number, b: number, cel: Vector3): Vector3 -- wyrwana książka leci w górę i spada w łapki
	local u = wLocie(q)
	return trzymana(KLIK, b).Position:Lerp(cel, u) + Y * (4 * 1.30 * u * (1 - u))
end
local function wir(q: number, b: number): number return -b * 2 * pi * (1 - (1 - wLocie(q)) ^ 1.35) end -- kręci się jak bąk, z którego zerwano sznurek

---------------------------------------------------------------- kamera: { sekunda, na co patrzy x, y, z, obrót dookoła kotka, wysokość (stopnie), odległość, kąt }
local function kamera(s: any, q: number): any
	local b = bok(s)
	local a, c = s.cf:PointToObjectSpace(s.kam0[1]), s.cf:PointToObjectSpace(s.kam0[2])
	local d = a - c
	local az = b * AZYMUT + (math.deg(atan2(d.X, d.Z)) - b * AZYMUT + 180) % 360 - 180 -- krótszą drogą
	local T: { any } = {
		{ 0, c.X, c.Y, c.Z, az, math.deg(math.asin(d.Y / d.Magnitude)), d.Magnitude, s.kam0[3] },
		{ 0.36, 0, 3.45, -1.75, b * AZYMUT, 6, 7.0, 50 },
		{ KLIK - 0.02, 0.05 * b, 3.45, -1.75, b * (AZYMUT + 4), 5, 6.4, 47 },
		{ KLIK + 0.10, 0.2 * b, 4.05, -1.15, b * (AZYMUT - 2), 4, 7.9, 53 },
		{ TRZASK + 0.03, 0.2 * b, 4.35, -1.35, b * 106, 8, 8.1, 53 },
		{ CZAS - 0.08, 0.04, 4.0, -3.32, 13.5, 57.6, 7.29, 46 },
	}
	local w = {}
	for i = 2, 8 do w[i] = klucze(T, q, i) end
	local cel, e, k = V3(w[2], w[3], w[4]), rad(w[6]), rad(w[5])
	return { cel + V3(sin(k) * cos(e), sin(e), cos(k) * cos(e)) * w[7], cel, w[8], 1 - gladko(CZAS - 0.30, CZAS, q) }
end

return {
	czas = CZAS, lapie = LAPIE, otwiera = OTWIERA,
	kostek = { plastik = PASEK + 5 + ZIAREN + NITEK },
	chwile = { { 0.03, "budzi" }, { CIAGNIE[1], "skrzyp", 1 }, { CIAGNIE[2], "skrzyp", 2 }, { CIAGNIE[3], "skrzyp", 3 }, { KLIK, "klamra" }, { TRZASK, "bicz" }, { LAPIE, "lapie" }, { OTWIERA, "otwiera" } },
	kamera = kamera,
	ustaw = function(s, q: number, o)
		local b = bok(s)
		local start: CFrame, strona: CFrame = o.start, o.strona
		local r: any = { lapy = gladko(0.05, 0.28, q), niesie = 1 - gladko(0.04, 0.14, q) }
		local K = trzymana(q, b)
		if q < LAPIE then
			r.otw = 0
			if q < KLIK then
				local x = gladko(0.05, 0.34, q)
				if x < 1 then -- wyślizguje się spod pachy i staje przed kotkiem, okładką do kamery
					local bu = gladko(0, 0.04, q) * (1 - gladko(0.05, 0.12, q))
					local p0, p1, p2, p3 = start.Position + V3(0.05 * sin(61 * q), 0.05 * sin(47 * q), 0) * bu, V3(-4.4, 2.0, -1.2), V3(-2.4, 3.4, -5.2), K.Position
					local ab, bc, cd = p0:Lerp(p1, x), p1:Lerp(p2, x), p2:Lerp(p3, x)
					r.srodek = start.Rotation:Lerp(K.Rotation, x) + ab:Lerp(bc, x):Lerp(bc:Lerp(cd, x), x)
				else
					r.srodek = K
				end
				r.sk = mix(o.skala0, SK, x)
			else
				local u = wLocie(q)
				local R = trzymana(KLIK, b).Rotation:Lerp(strona.Rotation, gladko(0.30, 1, u))
				r.srodek = KAT(0, wir(q, b), 0) * R + tor(q, b, strona.Position)
				r.sk = mix(SK, 1, gladko(0.35, 1, u))
				r.otw = 0.09 * sin(pi * u)
			end
		elseif q < OTWIERA then
			r.otw = 0.12 * gladko(LAPIE + 0.06, OTWIERA, q) * math.abs(sin(38 * (q - OTWIERA))) -- okładka już się wyrywa
		end
		-- kotek zapiera się i ciągnie, a gdy pasek puści, leci do tyłu
		local c = sila(q)
		local x = q - KLIK
		local pada = gladko(0, 0.09, x) * (1 - gladko(0.14, 0.38, x))
		r.sklon = -19 * c - 1.5 * drzy(min(q, KLIK)) * (if x < 0 then 1 else 0) - 22 * pada
		r.kuca = 0.24 * c
		r.skok = 0.42 * sin(pi * clamp((x - 0.01) / 0.26, 0, 1))
		r.strach = 0.62 * gladko(0.36, 0.46, q) * (1 - gladko(KLIK, KLIK + 0.05, q)) + 0.9 * pada
		r.radosc = gladko(LAPIE - 0.10, LAPIE + 0.02, q) * (1 - gladko(OTWIERA, CZAS, q))
		local wzrok = mix(mix(0, -14, gladko(0.10, 0.34, q)), 14, gladko(0, 0.16, x))
		wzrok = mix(wzrok, -20.5, gladko(LAPIE - 0.14, LAPIE + 0.02, q))
		r.glowa = { wzrok + 20.5 + 1.1 * r.sklon, -b * 16 * gladko(0.16, 0.36, q) * (1 - gladko(LAPIE - 0.18, LAPIE, q)) }
		-- łapki: jedna trzyma książkę od tyłu, druga ciągnie za pasek
		if q < LAPIE then
			local wraca = gladko(KLIK + 0.13, LAPIE - 0.03, q)
			local kier = (K.Position - lapa(q, b)).Unit
			local ciagnie = dlon(lapa(q, b), kier + V3(0, 0.55, 0), V3(-b, 0, 0.2)):Lerp(dlon(lapa(q, b), V3(0.3 * b, 1, 0), V3(0, 0, -1)), gladko(0, 0.10, x))
			local tyl = K * V3(-0.10 * b, -0.42, 0.62)
			local niesie = dlon(tyl:Lerp(V3(-2.7 * b, 3.9, -0.7), gladko(0, 0.10, x)), V3(0.35 * b, 0.35, -1):Lerp(V3(-0.5 * b, 1, 0), gladko(0, 0.10, x)), K.LookVector:Lerp(V3(0, 0, -1), gladko(0, 0.10, x)))
			r.prawa = (if b > 0 then ciagnie else niesie):Lerp(trzyma(s, strona, 1), wraca)
			r.lewa = (if b > 0 then niesie else ciagnie):Lerp(trzyma(s, strona, -1), wraca)
		end
		if q >= LAPIE then r.lewa = naOkladke(s, q, strona, if q < OTWIERA then r.otw else o.otw) end
		return r
	end,
	rysuj = function(ef, s, q: number, _)
		local cf: CFrame = s.cf
		local b, P = bok(s), ef.otwP.p
		local x = q - KLIK
		local K = cf * CF(s.gdzie) * (cf:Inverse() * s.zawias).Rotation -- książka w tej klatce
		local sk = s.sk
		local c = sila(q)
		---------------------------------------------------------------- pasek: od łapki, przez okładkę, za grzbiet; po „klik” łapka trzyma sam koniec i bicz odwija się na drugą stronę
		if q > 0.08 and x < 0.38 then
			local ros = gladko(0.08, 0.20, q)
			local LP = cf * lapa(q, b)
			local gz = (s.kamP - LP).Unit
			local gx = Y:Cross(gz).Unit
			local gy = gz:Cross(gx)
			local pol, gr = 0.891 * sk, 0.27 * sk + 0.05
			local BRZEG = K * V3(pol * b, -0.05, -gr)
			local koniec = (K * V3(pol * b, -0.95, -gr - 0.35)):Lerp(LP, gladko(0.20, 0.36, q)) -- wolny koniec dynda, aż złapie go łapka
			local pkt, norm = {}, {}
			for i = 0, PASEK do
				local p, n
				if i <= 6 then
					local u = i / 6
					p = koniec:Lerp(BRZEG, u) - Y * (0.55 * (1 - min(1, 1.2 * c)) * 4 * u * (1 - u) * 0.6)
					n = gz:Lerp(-K.ZVector, u)
				elseif i <= 12 then
					p, n = K * V3(pol * b * (1 - 2 * (i - 6) / 6), -0.05, -gr), -K.ZVector
				elseif i == 13 then
					p, n = K * V3(-pol * b, -0.05, gr), -K.XVector * b
				else
					p, n = K * V3(pol * b * (-1 + 0.5 * (i - 13)), -0.05, gr), K.ZVector
				end
				pkt[i], norm[i] = p, n
			end
			if x > 0 then
				local w = gladko(0, 0.06, x)
				local d0 = BRZEG - LP
				local k0 = atan2(d0:Dot(gy), d0:Dot(gx) * b)
				local p = LP
				local spada, dlg = gy * (-40 * max(0, x - 0.27) ^ 2), mix(0.30, 0.185, gladko(0.06, 0.22, x))
				for i = 0, PASEK do
					pkt[i], norm[i] = pkt[i]:Lerp(p + spada, w), gz
					local k = mix(k0, BICZ, gladko(0, 0.12, x - 0.13 * i / PASEK)) + 0.35 * sin(9 * i / PASEK - 30 * x) * exp(-5 * x)
					p += (gx * (b * cos(k)) + gy * sin(k)) * dlg
				end
				ros = 1 - gladko(0.27, 0.38, x)
			end
			for i = 1, PASEK do
				local a, d = pkt[i - 1], pkt[i] - pkt[i - 1]
				local dl = d.Magnitude
				if dl > 0.02 then
					local ox = d / dl
					local n = norm[i] - ox * norm[i]:Dot(ox)
					local oz = if n.Magnitude > 0.01 then n.Unit else gz
					ef:_plytka(P + i, CFrame.fromMatrix(a + d / 2, ox, oz:Cross(ox), oz), V3(dl + 0.05, 0.46 * ros, 0.13), if i % 2 == 0 then SKORA[2] else SKORA[1]:Lerp(JASNA, clamp(c, 0, 1)))
				end
			end
		end
		---------------------------------------------------------------- klamra: ramka z czterech klocków i bolec; po „klik” leci, wirując, obok kamery
		if q > 0.08 and x < 0.24 then
			local ros = gladko(0.08, 0.20, q) * (1 + 0.10 * c)
			local M = K * CF(0, -0.05, -0.27 * sk - 0.16) * KAT(0, 0, rad(3) * drzy(min(q, KLIK)))
			if x > 0 then
				local od = (cf * trzymana(KLIK, b)) * CF(0, -0.05, -0.27 * SK - 0.16)
				local KA = CFrame.lookAt(s.kamP, cf * V3(0, 3.7, -1.6))
				local cel = KA * V3(1.9 * b, 1.0, -0.6)
				local u = x / 0.24
				M = od.Rotation * KAT(2.2 * u, 0, -b * 11 * u) + od.Position:Lerp(cel, u) + Y * (0.7 * u * (1 - u) * 4)
			end
			for i, k in { { 0, 0.36, 0.94, 0.20 }, { 0, -0.36, 0.94, 0.20 }, { 0.37, 0, 0.20, 0.54 }, { -0.37, 0, 0.20, 0.54 }, { 0.08, 0, 0.62, 0.13 } } do
				ef:_plytka(P + PASEK + i, M * CF(V3(k[1], k[2], if i == 5 then -0.09 else 0) * ros), V3(k[3], k[4], 0.20) * ros, if i == 5 or i == 1 then ZLOTO2 else ZLOTO)
			end
		end
		-- błysk metalu: pikselowa gwiazdka
		if x > 0 and x < 0.12 then
			local M = cf * trzymana(KLIK, b) * V3(-0.30 * b, 0.30, -0.27 * SK - 0.6)
			local gz = (s.kamP - M).Unit
			local gx = Y:Cross(gz).Unit
			local EK = CFrame.fromMatrix(M, gx, gz:Cross(gx), gz)
			local w = 0.85 * sin(pi * (x / 0.12) ^ 0.5)
			ef:_kostka(1, EK, 0.62 * w, BLYSK)
			for i = 1, 4 do
				local KI = EK * KAT(0, 0, i * pi / 2)
				ef:_kostka(3 * i - 1, KI * CF(0.50 * w, 0, 0), 0.40 * w, BLYSK)
				ef:_kostka(3 * i, KI * CF((if i % 2 == 0 then 0.92 else 0.80) * w, 0, 0), 0.27 * w, BLYSK)
				ef:_kostka(3 * i + 1, KI * CF((if i % 2 == 0 then 1.32 else 1.06) * w, 0, 0), 0.17 * w, KREM)
			end
		end
		-- koniec bicza: krótkie kreski trzasku
		local y = (q - TRZASK) / 0.17
		if y > 0 and y < 1 then
			local LP = cf * lapa(q, b)
			local gz = (s.kamP - LP).Unit
			local gx = Y:Cross(gz).Unit
			local kier = V3(b * cos(BICZ), sin(BICZ), 0)
			local EK = CFrame.fromMatrix(LP, gx, gz:Cross(gx), gz) * CF(kier * (0.185 * PASEK * 0.99)) * KAT(0, 0, atan2(kier.Y, kier.X))
			for i = 1, 5 do
				local dl = (if i % 2 == 1 then 0.66 else 1.0) * sin(pi * min(1, 0.2 + 0.8 * y))
				ef:_plytka(13 + i, EK * KAT(0, 0, rad(-88 + 44 * (i - 1))) * CF(0.45 + 0.7 * y + dl / 2, 0, 0), V3(dl, 0.17 * (1 - y ^ 3), 0.12), KREM)
			end
		end
		---------------------------------------------------------------- przy każdym szarpnięciu puszczają nitki szwów
		for nr, t in CIAGNIE do
			local u = (q - t) / 0.26
			if u <= 0 or u >= 1 then continue end
			for i = 1, 3 do
				local k = 3 * (nr - 1) + i
				local M = cf * trzymana(t, b) * CF(V3((los(k, 1) - 0.5) * 1.6, -0.05 + 0.3 * (los(k, 2) - 0.5), -0.5))
				local v = M:VectorToWorldSpace(V3((los(k, 3) - 0.5) * 8, 3 + 4 * los(k, 4), -4))
				local t2 = 0.26 * u
				ef:_plytka(P + PASEK + 5 + ZIAREN + k, CF(M.Position + v * t2 - Y * (14 * t2 * t2)) * M.Rotation * KAT(9 * u + k, 0, 7 * u), V3(0.34, 0.09, 0.09) * (1 - u ^ 2), PIASEK[3])
			end
		end
		---------------------------------------------------------------- piasek: wirująca książka rozrzuca go spiralą, ziarna spadają i zostają na ziemi
		if x > 0 then
			for i = 1, ZIAREN do
				local pac = i > ZIAREN - 12 -- ostatnie wyskakują, gdy książka plaska w łapki
				local t0 = if pac then LAPIE elseif i <= 12 then KLIK else KLIK + 0.02 + 0.36 * (i / ZIAREN)
				local t = q - t0
				if t <= 0 then continue end
				local k = if pac then 2 * pi * los(i, 11) else wir(t0, b) * 1.5 + 2 * pi * (i % 3 / 3 + 0.12 * los(i, 11))
				local wyrz = V3(cos(k), 0, sin(k))
				local p = tor(t0, b, LAPKI) + wyrz * (if pac then 1.0 else 0.8) - Y * (if pac then 0.2 else 0.9 - 1.6 * los(i, 12)) + wyrz * ((2.6 + 4.0 * los(i, 13)) * min(t, 0.45)) + Y * ((if pac then 4 else 1.8) * t - (if pac then 14 else 9) * t * t)
				local g = (0.15 + 0.19 * los(i, 14)) * min(1, 16 * t) * (1 - gladko(CZAS - 0.22, CZAS - 0.02, q))
				ef:_kostka(P + PASEK + 5 + i, cf * CF(p.X, max(p.Y, 0.05 + g / 2), p.Z) * KAT(0, i, 0), g, PIASEK[i % 4 + 1])
			end
		end
	end,
}
