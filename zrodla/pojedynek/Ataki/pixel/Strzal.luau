--!native
--!optimize 2
-- STRZAŁ „GLITCH BREAK”: kotek uderza łapą w murawę jak w wielki przycisk i świat się psuje: murawa podnosi się kwadratami, pod nią widać pustą siatkę,
-- róż i cyjan rozjeżdżają się. Piłka wpada w cyjanową ramkę i w tej samej chwili wypada z różowej w innym miejscu, cztery razy, coraz szybciej; wzrok prowadzi
-- ślad z pikseli, a następna ramka jest otwarta, zanim piłka z niej wyleci. Na końcu tunel z ramek i uderzenie w obronę.
-- Gol: wszystko rozpada się na lecące okna z kawałkami boiska, które potem zamykają się jak na komputerze. Obrona: wyskakują okna błędu, ramki spadają i się rozsypują.
-- Bez błysków całego ekranu: miga najwyżej mały element. Ramki, okna i kafle: Okna.luau, piksele: Mix.luau. Umowa: KONTRAKT.md.
-- Wszystko oprócz toru piłki liczy się już na boisku (L.P), dlatego rysuje się w L.naBoisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Okna = require(script.Parent.Okna)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.floor
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 biel, 2 jasny cyjan, 3 cyjan, 4 jasny róż, 5 róż, 6 fiolet
local TONY = { RGB(246, 252, 255), RGB(170, 246, 255), RGB(72, 214, 255), RGB(255, 170, 226), RGB(255, 70, 180), RGB(150, 84, 246) }
local M = {}
M.__index = M
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local BUM = 0.56 -- łapa uderza w murawę
local ROZKLADA = 1.86 -- kotek rozkłada łapy, kafle podskakują
local ZBIERA0, ZBIERA1 = 2.46, 2.92 -- wszystko wraca na miejsce albo wpada w piłkę
local ZBIEGA = PCHA - 0.44 -- (gol) ramki zbiegają się na piłce, cisza przed wybuchem
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }

---------------------------------------------------------------- tor piłki: odcinki między ramkami
local function punkt(p) return V3(mix(B0.X, PK.X, p[1]), p[3], mix(B0.Z, PK.Z, p[1])) + R * p[2] end
-- część drogi, w prawo od linii strzału, wysokość; ramka, w którą wpada, i ramka, z której wypada
local WPADA = { { 0.14, 0.2, 3.4 }, { 0.36, 0.6, 6.6 }, { 0.54, -0.6, 2.7 }, { 0.70, 0.4, 6.4 } }
local WYPADA = { { 0.25, -2.6, 7.0 }, { 0.45, 2.0, 2.4 }, { 0.62, -2.0, 7.2 }, { 0.77, 0.2, 2.7 } }
local TW = { 3.40, 3.76, 4.06, 4.30 } -- wpada
local SKOK = { 0.09, 0.08, 0.07, 0.06 } -- tyle jej nie widać
local ILE = #WPADA
local ODC = {}
do
	local t0, p0 = U1, B0
	for i = 1, ILE do
		ODC[i] = { t0 = t0, p0 = p0, t1 = TW[i], p1 = punkt(WPADA[i]) }
		t0, p0 = TW[i] + SKOK[i], punkt(WYPADA[i])
	end
	ODC[ILE + 1] = { t0 = t0, p0 = p0, t1 = KON, p1 = PK }
end
local function lot(t) -- punkt i numer odcinka; numer nil: piłka jest między ramkami
	for i, o in ODC do
		if t < o.t0 and i > 1 then return ODC[i - 1].p1:Lerp(o.p0, udzial(ODC[i - 1].t1, o.t0, t)), nil end
		if t <= o.t1 then
			local x = udzial(o.t0, o.t1, t)
			return o.p0:Lerp(o.p1, if i == ILE + 1 then mix(x, x * x, 0.65) else 1 - (1 - x) ^ 1.25), i
		end
	end
	return PK, ILE + 1
end
local function skoki(y, vy, g, r, cz, odb)
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.65 }, { TE + 0.28, 2.10 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1, NIES2 = 13.95, 14.25, 14.40 -- (gol) piłka wpada w ramkę w bramce i wypada z ramki nad strzelcem
local SPADA = 5.6
local function zryw(t) -- 0–1: strzał dopycha mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.30, s, t) * (1 - gladko(s + 0.05, s + 0.45, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		local pods = 1.5 * 4 * udzial(BUM, BUM + 0.5, t) * (1 - udzial(BUM, BUM + 0.5, t)) -- uderzenie w murawę podrzuca piłkę
		return V3(B0.X, mix(RP, B0.Y, gladko(2.5, U1 - 0.05, t)) + pods, B0.Z)
	elseif t <= KON then
		return (lot(t))
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.6 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then return wSiatce(NIES0) + Y * (1.6 * gladko(NIES0, NIES1, t)) end
	if t < NIES2 then return (wSiatce(NIES0) + Y * 1.6):Lerp(C + Y * SPADA, udzial(NIES1, NIES2, t)) end
	return C + Y * skoki(SPADA, 0, 2 * SPADA / (WRACA - NIES2) ^ 2, 0, t - NIES2, 0.36)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0.6 }, { 3.6, 5 }, { 4.1, 12 }, { 4.5, 17 }, { KON, 26 }, { PCHA, 27 }, { TE, 36 }, { TE + 0.25, 38 }, { TE + 1.4, 37 }, { TE + 2.3, 12 * pi }, { NIES0, 12 * pi }, { WRACA, 13 * pi }, { D, 13 * pi } }
	else { { 0, 0 }, { U1, 0.6 }, { 3.6, 5 }, { 4.1, 12 }, { 4.5, 17 }, { KON, 26 }, { PCHA, 26.4 }, { Czas.LAP, 30 }, { Czas.RZUT, 30 }, { WRACA, 37 }, { 15.7, 13 * pi }, { D, 13 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { BUM + 0.02, 0.20 }, { U1, 0.12 }, { KON, 0.55 } }
for i, t in TW do table.insert(M.WSTRZASY, { t + SKOK[i], 0.05 + 0.02 * i }) end
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.09 }) end
for _, w in if GOL then { { PCHA, 0.60 }, { TE + 0.03, 0.35 } } else { { PCHA, 0.22 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera (haczyk w init.luau): jedzie obok piłki po gładkiej prostej, więc skoki między ramkami widać w całości
local G0, KIER, WIDOK
local KONC = if GOL then TE else PCHA
local JAZDA = { { U1 - 0.3, -0.10 }, { U1, 0.0 }, { TW[1], 0.17 }, { TW[2], 0.36 }, { TW[3], 0.54 }, { TW[4], 0.68 }, { 4.6, 0.80 }, { KON, 0.95 } }
function M.miejsce(G, kier)
	G0, KIER = G, kier
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- ten sam bok, z którego init.luau pokazuje bramkę
	WIDOK = -(BZ * cos(psi) + BX * sin(psi))
	-- pierwsza ramka stoi zawsze z tej strony, z której nie zasłania jej kotek ani plansza bramkarza
	local w = WPADA[1]
	ODC[1].p1 = if kier:Dot(V3(-WIDOK.Z, 0, WIDOK.X)) > 0 then punkt(w) else punkt({ w[1] + 0.02, -3.6, 4.0 })
end
function M.ujecie(t, cf, pil, pol)
	if t > KONC then -- trochę dalej i wyżej: wokół bramki wiszą okna
		local x = gladko(KONC + 0.02, KONC + 0.45, t) * (1 - gladko(13.1, 14.2, t)) * (if GOL then 1 else 0.7)
		local tyl = -(cf.LookVector * POZIOM).Unit
		return CFrame.lookAt(cf.Position + tyl * (5.0 * x) + Y * (0.4 * x), cf.Position + cf.LookVector * 18 + Y * (2.2 * x))
	end
	local w = gladko(U1 - 0.05, U1 + 0.36, t) * (1 - gladko(TW[4] - 0.05, 4.62, t))
	if w < 1e-3 or not G0 then return cf end
	local Q = G0:Lerp(PK * POZIOM, klucze(JAZDA, t, 2))
	local v = KIER:Lerp(WIDOK, gladko(U1 - 0.1, TW[2], t)).Unit
	local pr = V3(-v.Z, 0, v.X)
	local odl = 21.5
	local gdzie = -0.31 - 0.10 * math.clamp(KIER:Dot(pr) * 3, -1, 1) -- piłka w lewej części kadru, bo z prawej stoi plansza bramkarza
	local cel = Q + Y * 4.7 - pr * (gdzie * pol * odl)
	local skad = cel - v * odl + Y * 2.4
	return CFrame.lookAt(cf.Position:Lerp(skad, w), (cf.Position + cf.LookVector * odl):Lerp(cel, w))
end

---------------------------------------------------------------- budowa
local KAFLE = {} -- kafle murawy wokół kotka: równa siatka co 2,1 studa; do przodu i w prawo od piłki, pierścień 1–3
for a = -2, 5 do
	for b = -4, 4 do
		local pier = max(abs(a), abs(b))
		local n = #KAFLE + 1
		if pier >= 1 and not (a <= 0 and abs(b) <= 1) and (pier <= 2 and los(a * 7 + b, 3) > 0.10 or pier > 2 and los(a * 7 + b, 5) > 0.60) and n <= 30 then
			KAFLE[n] = { a = a * 2.1, b = b * 2.1, pier = pier, lata = los(n, 1) > 0.36, wys = los(n, 2), kol = if (a + b) % 2 == 0 then "kafelC" else "kafelR", obr = los(n, 4) }
		end
	end
end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	s.ok = Okna.nowy(dom)
	s.roj = Mix.roj(dom, 116, TONY, { obr = OS })
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(170, 170, 255), 22, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:schowaj()
	self.ok:schowaj()
	self.roj:schowaj()
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- kształty (punkty na boisku)
local function staje(p, n) -- ustawienie płaskiej rzeczy: pionowo, przodem (+Z) w stronę n
	n = (n * POZIOM).Unit
	return CFrame.fromMatrix(p, Y:Cross(n), Y)
end
local function zacina(t, i, co) return los(floor(t / co + i * 0.37), i) - 0.5 end -- skokowe drgnięcie −0,5…0,5, co `co` sekund: tak zacina się obraz
-- RÓŻ I CYJAN: dwa płaskie odbicia piłki wystają zza niej na boki
function M:_duchy(p, rozjazd, t)
	if rozjazd < 0.05 then return end
	local z = p + self.wGlab * 0.75
	self.ok:daj("duchC", self.doKam + z - self.prawo * rozjazd + self.gora * (0.35 * rozjazd * zacina(t, 1, 0.12)), 2.0 * RP)
	self.ok:daj("duchR", self.doKam + z + self.prawo * rozjazd + self.gora * (0.35 * rozjazd * zacina(t, 2, 0.12)) + self.wGlab * 0.08, 2.0 * RP)
end
-- PIKSELE: kwadraty rozlatują się z punktu i gasną, ustawione równo do kamery
function M:_piksele(p, e, n, zas, bok, zyc, ziarno, spad, od)
	if e <= 0 or e >= zyc then return end
	local x = e / zyc
	self.roj:grupa(p, self.doKam)
	for i = 1, n do
		local a, q = i * 2.39996 + ziarno, 0.45 + 0.55 * los(i, ziarno)
		local d = (od or 0) + floor(zas * q * wyjscie(x, 3) * 3) / 3 -- skacze po siatce pikseli; od: pusty środek, żeby nie zasłonić piłki
		self.roj:kostka(p + (self.prawo * cos(a) + self.gora * (0.8 * sin(a))) * d - Y * ((spad or 0) * e * e), bok * (0.6 + 0.8 * los(i, ziarno + 2)) * min(1, x * 10 + 0.3) * (1 - gladko(0.5, 1, x)), 1 + i % 5)
	end
end
-- PROMIENIE: ramiona z kwadratów z przerwami; dziura w środku rośnie, więc piłkę dalej widać
function M:_promienie(p, e, zyc, dl, gr, n, faza)
	if e < 0 or e > zyc then return end
	local x = e / zyc
	local c = p + self.wGlab * (RP + 0.6)
	local rosnie, znika = wyjscie(min(1, e / 0.12), 3), 1 - gladko(0.35, 1, x)
	for i = 1, n do
		local a = faza + i / n * TAU
		local r = self.prawo * cos(a) + self.gora * sin(a)
		self.roj:grupa(c, CFrame.lookAlong(ZERO, r, -self.wGlab))
		local d = dl * (if i % 2 == 0 then 1 else 0.66) * rosnie
		for j = 1, 3 do
			local s0, s1 = ({ 0.10, 0.44, 0.76 })[j], ({ 0.40, 0.70, 1 })[j]
			local od, do_ = max(d * s0 + 2.2 * x * j, gr * (0.9 + 4.6 * x)), d * s1 + 2.2 * x * j
			local g = gr * ({ 0.62, 0.8, 0.55 })[j] * znika
			if g > 0.06 and do_ - od > 0.1 then self.roj:kostka(c + r * ((od + do_) / 2), V3(g, 0.3, do_ - od), if j == 1 then 1 elseif i % 2 == 0 then 3 else 5) end
		end
	end
end

---------------------------------------------------------------- 1. PRZYGOTOWANIE: murawa podnosi się kwadratami
function M:_przygotowanie(t)
	if t > 3.35 then return end
	local C, obr = self.C, self.obr
	local fw, pr = obr * F, obr * R
	local plasko = obr * OS * KAT(-pi / 2, 0, 0) -- kafel leży, przodem w górę
	local wraca = gladko(ZBIERA0, ZBIERA1, t)
	for i, k in KAFLE do
		local t0 = BUM + 0.07 * (k.pier - 1) + 0.05 * los(i, 6)
		local e = t - t0
		if e > 0 and t < 3.3 then
			local p = C + fw * k.a + pr * k.b
			local znik = gladko(ZBIERA1 - 0.10, ZBIERA1 + 0.10 + 0.05 * los(i, 7), t)
			self.ok:daj("dziura", CF(p.X, 0.03 + 0.002 * i, p.Z) * obr * OS, 2.05 * sprezyscie(udzial(0, 0.12, e)) * (1 - znik))
			local hop = sprezyscie(udzial(0, 0.34, e)) -- wyskakuje, a potem albo wisi nisko, albo leci w górę skokami
			local pods = 0.8 * exp(-((t - ROZKLADA - 0.12) / 0.14) ^ 2)
			if k.lata then
				local h = (2.0 + 5.2 * k.wys) * wyjscie(udzial(0, 1.5, e), 2)
				h += 0.5 * zacina(t, i, 0.30) + pods
				local kreci = gladko(0.05, 0.6, e) * (1 - wraca)
				local stoi = self.doKam.Rotation * KAT(0, rad(40 * (k.obr - 0.5)), rad(10 * (k.obr - 0.5)))
				self.ok:daj(k.kol, CF(p + Y * mix(max(0.15, hop * h), 0.12, wraca ^ 1.5)) * plasko:Lerp(stoi, kreci), 2.0 * mix(1, 0.62, kreci) * (1 - znik))
			else
				self.ok:daj(k.kol, CF(p + Y * mix(0.15 + hop * (0.35 + 1.0 * k.wys) + 0.10 * sin(3 * t + i) + pods, 0.12, wraca ^ 1.5)) * plasko * KAT(rad(7 * sin(2.1 * t + i) * (1 - wraca)), rad(7 * sin(1.7 * t + 2 * i) * (1 - wraca)), 0), 2.0 * (1 - znik))
			end
		end
	end
	-- fala: kwadratowy pierścień po murawie
	local x = udzial(BUM, BUM + 0.50, t)
	if x > 0 and x < 1 then
		Mix.pierscien(self.roj, 32, CF(C.X, 0.25, C.Z) * obr * OS, mix(1.5, 10.5, wyjscie(x, 2)), 0.95 * (1 - x ^ 2), function(_, i) return ({ 3, 1, 5, 4 })[i % 4 + 1] end, { kat = 6 })
	end
	-- piksele wylatują z dziur w górę, w równych kolumnach
	if t > BUM + 0.2 and t < ZBIERA1 then
		local w = gladko(BUM + 0.2, 1.1, t) * (1 - gladko(ZBIERA0, ZBIERA1 - 0.1, t))
		self.roj:grupa(C, self.doKam)
		for i = 1, 20 do
			local k = KAFLE[(i * 5) % #KAFLE + 1]
			local z = (t * (0.45 + 0.3 * los(i, 8)) + los(i, 9)) % 1
			self.roj:kostka(C + fw * (k.a + 1.4 * (los(i, 3) - 0.5)) + pr * (k.b + 1.4 * (los(i, 4) - 0.5)) + Y * (0.4 + floor(9 * z * 2) / 2), 0.42 * w * min(1, z * 6) * (1 - z ^ 3), 2 + i % 4)
		end
	end
	-- dwie puste ramki otwierają się obok kotka, a potem wpadają w piłkę
	for i, q in { { 7.0, 8.0, 5.0, 3.4 }, { 7.4, 1.4, 5.8, 3.0 } } do
		local o = udzial(1.0 + 0.4 * i, 1.28 + 0.4 * i, t)
		if o > 0 and t < 3.0 then
			local x2 = gladko(ZBIERA0, ZBIERA1, t) ^ 1.5
			local p = (C + fw * q[1] + pr * q[2] + Y * (q[3] + 0.4 * zacina(t, i, 0.4))):Lerp(self.p, x2)
			self.ok:daj(if i == 1 then "ramkaR" else "ramkaC", staje(p, -self.wGlab) * KAT(0, rad(if i == 1 then -22 else 24), rad(4 * sin(1.5 * t + i))), Okna.rozmiar(q[4] * (1 - 0.92 * x2), o, 0))
		end
	end
	-- odbicia kotka i piłki rozjeżdżają się przy uderzeniu i gdy rozkłada łapy
	local r = 0
	for _, s in { BUM, ROZKLADA } do
		local e = t - s
		if e > 0 and e < 0.55 then r = max(r, (1 - floor(e / 0.11) / 5) * 1.0) end -- schodkami, jak zacięty obraz
	end
	if r > 0.05 then
		local k = self.kotP + self.wGlab * 1.3
		self.ok:daj("kotC", staje(k - self.prawo * (0.9 * r), -self.wGlab), 3.9)
		self.ok:daj("kotR", staje(k + self.prawo * (0.9 * r) + self.wGlab * 0.1, -self.wGlab), 3.9)
	end
	self:_duchy(self.p, max(0.8 * r, 0.42 * gladko(ZBIERA0, ZBIERA1, t)) * (1 - gladko(U1, U1 + 0.1, t)), t)
end

---------------------------------------------------------------- 2. LOT: z ramki do ramki, na końcu tunel
local TUNEL = { { 0.32, 0.50 }, { 0.62, 0.76 }, { 0.90, 0.95 } } -- część drogi, kiedy piłka przelatuje
function M:_lot(t)
	if t < U1 - 0.05 or t > KON + 0.5 then return end
	for i = 1, ILE do
		local A, B, ta, tb = self.A[i], self.B[i], TW[i], TW[i] + SKOK[i]
		local wlot, wylot = (A - (if i == 1 then self.B0 else self.B[i - 1])), (if i == ILE then self.PK else self.A[i + 1]) - B
		-- wlot: cyjan, z portalem w środku; otwiera się, gdy piłka rusza w jego stronę
		local o, z = udzial(ta - 0.32, ta - 0.14, t), udzial(tb + 0.02, tb + 0.20, t)
		if o > 0 and z < 1 then
			local puls = 1 + 0.16 * exp(-((t - ta) / 0.05) ^ 2)
			local cf = staje(A, -(wlot * POZIOM).Unit * 0.8 - self.wGlab)
			local sk = Okna.rozmiar(3.5 * puls, o, z)
			self.ok:daj("ramkaC", cf, sk)
			self.ok:daj("portalC", cf * CF(0, 0, -0.16), sk * 0.84)
		end
		-- wylot: różowa, pusta; jest otwarta, zanim piłka zniknie w poprzedniej
		o, z = udzial(ta - 0.17, ta - 0.02, t), udzial(tb + 0.17, tb + 0.34, t)
		if o > 0 and z < 1 then
			local puls = 1 + 0.22 * exp(-((t - tb) / 0.06) ^ 2)
			self.ok:daj("ramkaR", staje(B, -(wylot * POZIOM).Unit * 0.8 - self.wGlab), Okna.rozmiar(3.5 * puls, o, z))
		end
		-- ślad z pikseli prowadzi wzrok od wlotu do wylotu
		local s0, s1 = ta - 0.10, tb + 0.02
		if t > s0 and t < s1 + 0.20 then
			local g = udzial(s0, s1, t)
			self.roj:grupa(A, self.doKam)
			for j = 1, 11 do
				local x = j / 12
				if x <= g then self.roj:kostka(A:Lerp(B, x), (0.62 - 0.20 * abs(x - g)) * (1 - gladko(s1, s1 + 0.20, t)), if j % 3 == 0 then 1 elseif x < 0.5 then 3 else 5) end
			end
		end
		self:_piksele(A, t - ta, 9, 2.4, 0.46, 0.34, i, 0, 0.5)
		self:_piksele(B + self.wGlab * 0.5, t - tb, 12, 1.9, 0.46, 0.38, i + 5, 0, 1.5)
	end
	local p, nr = lot(t)
	-- odbicia ciągną się za piłką, za nimi ślad ułożony w siatkę pikseli
	if t > U1 and t < KON and nr then
		local o = ODC[nr]
		self:_duchy(self.p, 0.50 + 0.25 * abs(zacina(t, 3, 0.10)), t)
		self.roj:grupa(self.p, self.doKam)
		for j = 1, 12 do
			local tt = t - 0.013 * j
			if tt > o.t0 then
				local q = self.slad[j]
				q = V3(floor(q.X / 0.45 + 0.5), floor(q.Y / 0.45 + 0.5), floor(q.Z / 0.45 + 0.5)) * 0.45
				local s = if j % 2 == 0 then 1 else -1 -- dwie smugi po bokach, środek pusty: lecącą piłkę widać od tyłu
				self.roj:kostka(q + self.prawo * (0.95 * s) + self.gora * (0.55 * ((j // 2 % 3) - 1)), 0.52 * (1 - j / 15), if s > 0 then (if j % 3 == 0 then 4 else 5) else (if j % 3 == 0 then 2 else 3))
			end
		end
	end
	-- tunel: ramki otwierają się jedna za drugą, piłka przelatuje środkiem i każdą strąca
	local a, b = self.B[ILE], self.PK
	for i, d in TUNEL do
		local od = TW[ILE] + 0.05 + 0.06 * i
		local kiedy = ODC[ILE + 1].t0 + (KON - ODC[ILE + 1].t0) * d[2]
		local o, z = udzial(od, od + 0.20, t), udzial(kiedy + 0.02, kiedy + 0.24, t)
		if o > 0 and z < 1 then
			local ucieka = 1 + 1.5 * z
			self.ok:daj(if i % 2 == 0 then "ramkaC" else "ramkaR", staje(a:Lerp(b, d[1]), -((b - a) * POZIOM).Unit * 0.9 - self.wGlab * 0.8) * KAT(0, 0, rad(5 * (if i % 2 == 0 then 1 else -1))), Okna.rozmiar((2.9 + 0.6 * i) * ucieka, o, gladko(0.3, 1, z)))
		end
	end
end

---------------------------------------------------------------- 3. SIŁOWANIE: obraz zacina się wokół piłki
local RAMKI = { { 3.5, "ramkaC", 0 }, { 5.0, "ramkaR", 5 }, { 6.6, "ramkaC", -6 } }
function M:_ramkaBoju(i, t) -- ustawienie i-tej ramki wokół piłki
	local d = RAMKI[i]
	local z = zryw(t)
	local p = self.p - self.wGlab * (0.9 + 0.35 * i)
	p += self.prawo * (0.55 * zacina(t, i, 0.42)) + self.gora * (0.45 * zacina(t, i + 4, 0.42))
	local sk = d[1] * (1 + 0.16 * z)
	p = V3(p.X, max(p.Y, 0.62 * sk + 0.35), p.Z) -- dolna krawędź zostaje nad murawą
	return CF(p) * self.doKam * KAT(0, 0, rad(d[3] + 9 * zacina(t, i + 8, 0.42))), sk
end
function M:_silowanie(t)
	if t < KON or t > PCHA then return end
	local p, z = self.p, zryw(t)
	local zb = if GOL then gladko(ZBIEGA, PCHA - 0.10, t) else 0
	self:_piksele(p, t - KON, 22, 6.5, 0.8, 0.55, 3, 4)
	for i, d in RAMKI do
		local o = udzial(KON + 0.02 + 0.06 * i, KON + 0.24 + 0.06 * i, t)
		if o > 0 then
			local cf, sk = self:_ramkaBoju(i, t)
			self.ok:daj(d[2], cf:Lerp(CF(p) * self.doKam, zb), Okna.rozmiar(sk * (1 - 0.62 * zb), o, 0))
		end
	end
	self:_duchy(p, (0.42 + 0.5 * z + 0.25 * abs(zacina(t, 3, 0.16))) * (1 - 0.8 * zb), t)
	-- paski obrazu wjeżdżają w piłkę od strony strzelca: cyjan górą, róż dołem
	local w = gladko(KON + 0.1, KON + 0.35, t) * (1 - zb)
	if w > 0.03 then
		self.roj:grupa(p, self.doKam)
		for i = 1, 18 do
			local x = (t * (1.1 + 0.6 * los(i, 1)) + los(i, 2)) % 1
			local h = ((i - 1) % 9 - 4) * 0.62
			local dl = 0.7 + 1.5 * los(i, 5)
			local d = mix(8.0, 1.3, x)
			local g = 0.40 * w * min(1, x * 5) * (1 - gladko(0.85, 1, x)) * (1 + 0.4 * z)
			if g > 0.04 then self.roj:kostka(p - self.prawo * d + self.gora * (h * mix(1.25, 0.55, x)) - self.wGlab * 0.8, V3(dl, g, g), if h > 0.1 then 2 + i % 2 elseif h < -0.1 then 4 + i % 2 else 1) end
		end
	end
	for i = 1, 6 do -- kafle krążą dookoła
		local a = i / 6 * TAU + 0.35 * t
		local o = sprezyscie(udzial(KON + 0.2 + 0.04 * i, KON + 0.5 + 0.04 * i, t)) * (1 - zb)
		local q = p + (self.prawo * cos(a) + self.gora * (0.72 * sin(a))) * (mix(5.4, 1.5, zb) + 0.7 * z + 0.5 * zacina(t, i, 0.5)) - self.wGlab * 1.4
		if q.Y > 0.7 then self.ok:daj(if i % 2 == 0 then "kafelC" else "kafelR", CF(q) * self.doKam * KAT(0, rad(24 * sin(t + i)), rad(12 * sin(1.3 * t + i))), (0.95 + 0.4 * los(i, 3)) * o) end
	end
	for i, s in PCHNIECIA do self:_piksele(p, t - s, 14, 5.0, 0.6, 0.45, i, 0) end
end

---------------------------------------------------------------- 4. GOL: świat rozpada się na okna
-- obrazek, x, y, z w układzie bramki, wielkość, skręt; kolejność zamykania
local OKNA = {
	{ "drzewo", -9.8, 5.4, 2.2, 4.8, 24, 2 }, { "gory", 9.6, 6.2, 2.4, 4.4, -24, 4 }, { "kot", 3.4, 10.6, 0.6, 4.8, -6, 8 }, { "bramka", -1.4, 10.0, 0.4, 3.8, 10, 5 },
	{ "pilka", 7.8, 10.6, 0.4, 3.6, -16, 6 }, { "gory", -8.4, 1.8, 4.2, 3.6, 28, 1 }, { "pilka", 9.4, 1.9, 4.4, 3.6, -28, 3 }, { "bramka", -3.6, 1.3, 7.4, 2.9, 14, 7 },
}
function M:_gol(t)
	local e = t - PCHA
	if e < 0 or t > 13.6 then return end
	local c = self.PK
	self:_promienie(c, e, 0.46, 13, 1.35, 12, rad(8))
	if e < 0.4 then self:_duchy(self.p, 0.9 * (1 - e / 0.4), t) end
	for i = 1, 12 do -- kafle rozlatują się dalej niż okna
		local a, x = i * 2.39996, e / (0.9 + 0.5 * los(i, 1))
		if x < 1 then
			local q = c + (self.prawo * cos(a) + self.gora * (0.4 + 0.8 * sin(a))) * (2.6 + 9 * (0.6 + 0.5 * los(i, 2)) * wyjscie(x, 3)) - self.wGlab * (5 * x) - Y * (5 * e * e)
			self.ok:daj(if i % 2 == 0 then "kafelC" else "kafelR", CF(V3(q.X, max(0.6, q.Y), q.Z)) * self.doKam * KAT(0, rad(200 * x * (los(i, 4) - 0.5)), rad(260 * x * (los(i, 3) - 0.5))), 1.5 * min(1, 0.3 + e * 8) * (1 - gladko(0.6, 1, x)))
		end
	end
	for i, d in OKNA do
		local t0, t1 = PCHA + 0.02 + 0.018 * i, 12.10 + 0.085 * d[7]
		local x = udzial(t0, t0 + 0.55, t)
		local z = udzial(t1, t1 + 0.20, t)
		if t > t0 and z < 1 then
			local cel = BRAMA * V3(d[2], d[3], d[4]) + Y * (0.16 * sin(1.8 * t + i))
			local w = wyjscie(x, 3)
			local p = c:Lerp(cel, mix(0.24, 1, w)) - self.wGlab * (2.2 * sin(pi * w)) + Y * (1.2 * sin(pi * w))
			local kreci = 1 - wyjscie(x, 2)
			self.ok:daj(d[1], staje(p, self.kam - p) * KAT(rad(-5), rad(0.5 * d[6]), rad(150 * kreci * (if i % 2 == 0 then 1 else -1) + 5 * sin(1.3 * t + i))), Okna.rozmiar(d[5] * mix(0.12, 1, w), 1, z))
			if z > 0 then self:_piksele(p, t - t1 - 0.12, 7, 2.2, 0.42, 0.35, i, 0) end
		end
	end
	local e2 = t - TE
	if e2 > 0 then
		self:_promienie(self.T, e2, 0.40, 7.5, 1.0, 10, rad(20))
		self:_piksele(self.T, e2, 26, 7.0, 0.72, 0.95, 4, 5)
	end
	if e2 < 0 then -- ślad do bramki
		self.roj:grupa(self.p, self.doKam)
		for j = 1, 12 do
			local x = j / 13
			local q = c:Lerp(self.p, x)
			self.roj:kostka(q + self.gora * (if j % 2 == 0 then 0.75 else -0.75), 0.6 * x, if j % 3 == 0 then 1 elseif j % 2 == 0 then 3 else 5)
		end
	end
end
function M:_powrot(t) -- (gol) piłka wpada w ramkę w bramce i wypada z ramki nad strzelcem
	if t < NIES0 - 0.2 or t > WRACA then return end
	local a, b = self.wBramce, self.C0 + Y * SPADA
	self.ok:daj("ramkaC", staje(a, -self.wGlab), Okna.rozmiar(3.0, udzial(NIES0 - 0.15, NIES0 + 0.05, t), udzial(NIES2, NIES2 + 0.2, t)))
	self.ok:daj("ramkaR", CF(b) * self.obr * OS * KAT(rad(-80), 0, 0), Okna.rozmiar(3.0, udzial(NIES1 - 0.2, NIES1, t), udzial(NIES2 + 0.2, NIES2 + 0.4, t)))
	self:_piksele(a, t - NIES1, 10, 2.6, 0.5, 0.4, 2, 0)
	self:_piksele(b, t - NIES2, 10, 2.6, 0.5, 0.4, 3, 0)
end

---------------------------------------------------------------- 5. OBRONA: okna błędu, ramki spadają i się rozsypują
function M:_obroniony(t)
	local e = t - PCHA
	if e < 0 or t > 13.4 then return end
	local c = self.PK
	self:_piksele(c, e, 20, 6.0, 0.7, 0.6, 6, 4)
	for i, d in RAMKI do
		local lad = 0.42 + 0.10 * i -- po tylu sekundach leży na murawie
		local bok = -self.prawo * (1.6 * i)
		local gdzie = V3(c.X, 0.15, c.Z) + bok - self.wGlab * POZIOM * (0.8 + 0.7 * i)
		if e < lad then
			local x = e / lad
			local q = c:Lerp(gdzie, x)
			q = V3(q.X, mix(c.Y, 0.15, x * x) + 1.4 * sin(pi * x), q.Z)
			self.ok:daj(d[2], CF(q) * self.doKam:Lerp(self.obr * OS * KAT(-pi / 2, 0, 0), gladko(0.2, 1, x)), d[1] * 0.72)
		else
			self:_piksele(gdzie + Y * 0.6, e - lad, 13, 3.6, 0.62, 0.7, i, 3)
		end
	end
	for i = 1, 4 do -- okna błędu wyskakują jedno na drugim, każde bliżej kamery
		local t0, t1 = PCHA + 0.10 + 0.13 * i, 12.30 + 0.11 * (5 - i)
		local o, z = udzial(t0, t0 + 0.18, t), udzial(t1, t1 + 0.20, t)
		if o > 0 and z < 1 then
			local p = BRAMA * V3(0.6 + 1.7 * i, 11.4 - 1.05 * i, 2.0)
			p += (self.kam - p).Unit * (3.4 + 0.7 * i) -- schodkami nad bramką: nie zasłaniają bramkarza ani napisu
			self.ok:daj("blad", staje(p, self.kam - p), Okna.rozmiar(3.7, o, z))
			if z > 0 then self:_piksele(p, t - t1 - 0.12, 7, 2.2, 0.42, 0.35, i, 0) end
		end
	end
end

---------------------------------------------------------------- klatka
function M:sila(t) -- 0–1: ile poświaty dostaje ta chwila
	local w = 0.40 * gladko(BUM, BUM + 0.2, t) * (1 - gladko(2.8, 3.1, t)) + 0.40 * gladko(U1, U1 + 0.1, t) * (1 - gladko(PCHA + 1.2, PCHA + 2.2, t))
	w = max(w, 0.6 * exp(-((t - KON - 0.03) / 0.12) ^ 2))
	if GOL then w = max(w, 0.85 * exp(-((t - PCHA - 0.05) / 0.16) ^ 2), 0.6 * exp(-((t - TE - 0.05) / 0.15) ^ 2)) end
	return w
end
function M:ustaw(t, r)
	self.ok:zacznij()
	self.roj:zacznij()
	-- wszystkie punkty od razu na boisku
	self.A, self.B = {}, {}
	for i = 1, ILE do self.A[i], self.B[i] = L.P(ODC[i].p1), L.P(ODC[i + 1].p0) end
	self.B0, self.PK, self.T, self.p, self.obr = L.P(B0), L.P(PK), L.P(T), L.P(r.p), L.obrot(U.O)
	self.C0 = self.B0 * POZIOM
	if GOL then self.wBramce = L.P(M.pilka(NIES1)) end
	self.C, self.kotP = L.P(U.O - F * 1.2) * POZIOM, L.P(U.O - F * 4.6) + Y * 2.75
	local slad = {}
	if t > U1 and t < KON then for j = 1, 12 do slad[j] = L.P((lot(t - 0.013 * j))) end end
	self.slad = slad
	local kam = L.gdzieKamera()
	self.kam = kam
	self.wGlab = (self.p - kam).Unit
	self.prawo = self.wGlab:Cross(Y).Unit
	self.gora = self.prawo:Cross(self.wGlab)
	self.doKam = CFrame.fromMatrix(ZERO, self.prawo, self.gora) -- przodem (+Z) do kamery
	local lapie = t > U1 and t < KON and select(2, lot(t)) == nil or GOL and t > NIES1 and t < NIES2
	if lapie then self.sc.pilka.m.Transparency = 1 end -- piłka jest między ramkami; init.luau co klatkę pokazuje ją z powrotem
	L.naBoisku(function()
		self:_przygotowanie(t)
		self:_lot(t)
		self:_silowanie(t)
		if GOL then
			self:_gol(t)
			self:_powrot(t)
		else
			self:_obroniony(t)
		end
	end)
	self.ok:skoncz()
	self.roj:skoncz()
	self.lampaZ.CFrame = L.W(CF(r.p + Y * 1.5))
	self.lampa.Brightness = 2.0 * self:sila(t)
end
return M
