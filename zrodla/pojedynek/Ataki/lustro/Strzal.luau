--!native
--!optimize 2
-- STRZAŁ „MIRROR MAZE”: wokół kotka wyrasta osiem wysokich srebrnych luster, a jego odbicia robią to samo co on. Lustra stają parami po obu stronach drogi:
-- piłka wpada w jedno, wypada z sąsiedniego i leci zygzakiem coraz szybciej, a za nią zostaje cienka złota linia. Minięte lustra lecą nad bramkę i stają
-- w wachlarz, z którego w siłowaniu biją promienie; szkło pęka przy każdym pchnięciu. Gol: lustra rozpryskują się jedno po drugim na wielkie odłamki.
-- Obrona: szkło osypuje się na ziemię, puste ramy przewracają się na plecy. Te same osiem luster przechodzi przez wszystkie fazy.
-- Lustra i odłamki: Szklo.luau, kostki: Mix.luau. Umowa: KONTRAKT.md. Wszystko oprócz toru piłki liczy się już na boisku (L.P).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Szklo = require(script.Parent.Szklo)
local Kot = require(script.Parent.Kot)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- okruchy szkła: 1 lód, 2 jasny błękit, 3 błękit, 4 lila, 5 fiolet, 6 złoto
local TONY = { RGB(240, 248, 255), RGB(196, 220, 255), RGB(140, 176, 250), RGB(196, 150, 255), RGB(140, 96, 230), RGB(255, 226, 150) }
local M = {}
M.__index = M
local GOL, D, U1, KON, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
local N = 8 -- luster
local SZER = 3.9 -- szerokość lustra; wysokość ok. 7,5 studa
local WYS = SZER * Szklo.PROP
local SRODEK = Szklo.SZYBA[3] -- środek szyby pod środkiem lustra (w szerokościach)
local WYP = 0.1 + WYS / 2 + SRODEK * SZER -- na tej wysokości piłka wchodzi w szybę
local ROZPRYSK = if GOL then TE + 0.02 else PCHA + 0.42 -- pierwsze lustro pęka

---------------------------------------------------------------- droga: 3 pary luster; piłka wpada w A, wypada z B stojącego obok
local PARY = 3
local BOK = { 5.0, 5.0, 4.0 } -- jak daleko od środka drogi stoi para
local ZNIKA = 0.08 -- tyle piłki nie ma
local LOTY = { 0.55, 0.46, 0.37, 0.28 } -- czasy odcinków zygzaka: coraz krótsze
local KROK = 0.13 -- odstęp A–B jako część drogi; miejsce() liczy z prawdziwej długości
local STR = 1 -- po której stronie stoi pierwsza para
local wA, wB, od, doo = {}, {}, {}, {} -- wejścia i wyjścia w scenie; od[k], doo[k]: czas początku i końca odcinka k
local function ustawDroge(dl)
	KROK = min(0.17, (SZER + 0.45) / dl)
	local wolne = 1 - 3 * KROK
	local x = 0
	for i = 1, PARY do
		x += wolne * ({ 0.30, 0.26, 0.22 })[i]
		local s = STR * (if i % 2 == 1 then 1 else -1) * BOK[i]
		local a, b = B0:Lerp(PK, x), B0:Lerp(PK, x + KROK)
		wA[i], wB[i] = V3(a.X, WYP, a.Z) + R * s, V3(b.X, WYP, b.Z) + R * s
		x += KROK
	end
end
do
	local t = U1
	for k = 1, PARY + 1 do
		od[k], doo[k] = t, t + LOTY[k]
		t = doo[k] + ZNIKA
	end
	doo[PARY + 1] = KON
end
ustawDroge(26)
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
local WE, WY = 14.10, 14.26 -- (gol) piłka wskakuje w lustro w bramce i wypada z drugiego przy kotku
local OBOK = R * 3.0 - F * 0.6 -- to drugie stoi obok miejsca strzału
local function wBramce(tt) -- jak piłka układa się w siatce
	local q = tt - TE
	local w = klucze(UGI, min(tt, TE + 0.28), 2)
	local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
	return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
end
local function wLustroB() return wBramce(13.6) - BX * 2.4 end -- gdzie stoi lustro w bramce
local function zryw(t) -- 0–1: strzał dopycha mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.30, s, t) * (1 - gladko(s + 0.05, s + 0.45, t))) end
	return w
end
local function niewidac(t) -- piłka jest po drugiej stronie lustra
	for k = 1, PARY do if t > doo[k] and t < od[k + 1] then return true end end
	return GOL and t > WE and t < WY
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.5, U1 - 0.05, t)), B0.Z)
	elseif t <= KON then
		for k = 1, PARY + 1 do
			if t <= doo[k] then
				local x = udzial(od[k], doo[k], t)
				local a = if k == 1 then B0 else wB[k - 1]
				return a:Lerp(if k > PARY then PK else wA[k], 0.85 * x + 0.15 * x * x)
			elseif k <= PARY and t < od[k + 1] then
				return wA[k]:Lerp(wB[k], udzial(doo[k], od[k + 1], t))
			end
		end
		return PK
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * skoki(0, 4.2, 26, 0, t - WRACA, 0.40)
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.6 * sin(pi * udzial(PCHA, TE, t))) end
	if t < WE - 0.34 then return wBramce(t) end
	if t < WE then
		local x = udzial(WE - 0.34, WE, t)
		local a, b = wBramce(WE - 0.34), wLustroB()
		return a:Lerp(V3(b.X, 2.6, b.Z), x) + Y * (1.3 * sin(pi * x))
	end
	local b = C + OBOK
	if t < WY then return V3(b.X, 2.6, b.Z) end
	local x = udzial(WY, WY + 0.42, t)
	if x < 1 then return V3(mix(b.X, C.X, x), 2.6 + (C.Y - 2.6) * x * x + 0.5 * sin(pi * x), mix(b.Z, C.Z, x)) end
	return C + Y * skoki(0, 4.4, 24, 0, t - WY - 0.42, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0.6 }, { 3.6, 6 }, { 4.1, 13 }, { 4.5, 21 }, { KON, 33 }, { PCHA, 34 }, { TE, 42 }, { TE + 0.25, 44 }, { TE + 1.4, 45 }, { TE + 2.3, 46 }, { WE, 48 }, { 14.9, 16 * pi }, { D, 16 * pi } }
	else { { 0, 0 }, { U1, 0.6 }, { 3.6, 6 }, { 4.1, 13 }, { 4.5, 21 }, { KON, 33 }, { PCHA, 33.4 }, { Czas.LAP, 37 }, { Czas.RZUT, 37 }, { WRACA, 44 }, { 15.7, 16 * pi }, { D, 16 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { U1, 0.16 }, { doo[1], 0.08 }, { doo[2], 0.10 }, { doo[3], 0.13 }, { KON, 0.55 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.09 }) end
for _, w in if GOL then { { PCHA, 0.30 }, { ROZPRYSK + 0.02, 0.62 }, { ROZPRYSK + 0.26, 0.30 } } else { { PCHA, 0.22 }, { ROZPRYSK + 0.4, 0.20 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera (haczyk w init.luau): biegnie środkiem drogi między lustrami, więc zygzak widać od ściany do ściany
local KIER, WIDOK, KAT_W = nil, -BZ, 0
local OS = {} -- środek drogi na boisku, co 1/40 lotu
local function postep(q) return 0.45 * q + 0.55 * q * q end
function M.miejsce(G, kier)
	KIER = kier
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- ten sam bok, z którego init.luau pokazuje bramkę
	WIDOK = -(BZ * cos(psi) + BX * sin(psi))
	KAT_W = math.asin(math.clamp(KIER:Cross(WIDOK).Y, -1, 1))
	Kot.STRONA = if KAT_W < 0 then -1 else 1 -- kotek kopie zawsze bokiem do kamery, więc nie zasłania piłki
	STR = Kot.STRONA -- pierwsza para stoi po stronie, w którą patrzy kamera, więc kotek nie zasłania piłki
	local obr = CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse()
	L.przeloz({ A = CF(G) * obr * CF(-U.O), B = B0, F = F, D = (PK - B0):Dot(F) })
	ustawDroge((L.P(PK) - L.P(B0)).Magnitude)
	for i = 0, 40 do OS[i] = L.P(B0:Lerp(PK, i / 40)) end
	L.przeloz(nil)
end
function M.ujecie(t, cf, pil, pol)
	if t > PCHA - 0.4 then -- dalej: wachlarz luster i odłamki są większe niż bramka
		local x = gladko(PCHA - 0.4, PCHA + 0.2, t) * (1 - gladko(13.0, 14.0, t))
		local tyl = -(cf.LookVector * POZIOM).Unit
		return CFrame.lookAt(cf.Position + tyl * (7.5 * x) + Y * (0.2 * x), cf.Position + cf.LookVector * 18 + Y * (2.6 * x))
	end
	local w = gladko(2.66, 3.14, t) * (1 - gladko(4.62, 5.05, t))
	if w < 1e-3 or not KIER then return cf end
	local x = postep(udzial(U1, KON, t)) * 40
	local i = min(39, x // 1)
	local os = OS[i]:Lerp(OS[i + 1], x - i)
	local v = CFrame.Angles(0, mix(if KAT_W < 0 then -0.85 else 0.70, KAT_W, gladko(U1 + 0.1, 4.1, t)), 0) * KIER
	local pr = V3(-v.Z, 0, v.X)
	local odl = 21
	local cel = os * POZIOM + Y * 3.6 + pr * (mix(0.30, 0.40, gladko(3.9, 4.6, t)) * gladko(2.9, 3.4, t) * pol * odl) -- droga w lewej części kadru, bo z prawej stoi plansza bramkarza
	local skad = cel - v * odl + Y * 6.2
	return CFrame.lookAt(cf.Position:Lerp(skad, w), (cf.Position + cf.LookVector * odl):Lerp(cel, w))
end

---------------------------------------------------------------- budowa
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	s.sz = Szklo.nowy(dom, if GOL then { smutny = true } else {})
	s.roj = Mix.roj(dom, 90, TONY, { obr = CFrame.lookAlong(ZERO, F) })
	s.lin = { nr = 0, bylo = 0 } -- cienkie świetlne linie: zygzak i promienie
	for i = 1, 12 do
		local p = Instance.new("Part")
		p.Name, p.Size, p.Material, p.Transparency = "Linia", V3(0.2, 0.2, 1), Enum.Material.Neon, 1
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Parent = true, false, false, false, false, dom
		s.lin[i] = p
	end
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(206, 200, 255), 24, 0, false, s.lampaZ
	s.lampa = l
	return s
end
local ZLOTA, LODOWA = L.E(RGB(255, 232, 160)), L.E(RGB(206, 190, 255))
function M:_linia(a, b, gr, barwa)
	local dl = (b - a).Magnitude
	if gr < 0.03 or dl < 0.05 then return end
	local n = self.lin.nr + 1
	local p = self.lin[n]
	if not p then return end
	self.lin.nr = n
	p.Size, p.Color, p.Transparency = V3(gr, gr, dl), barwa, 0
	L.stan(p, CFrame.lookAt((a + b) / 2, b))
end
function M:_linieKoniec()
	for i = self.lin.nr + 1, self.lin.bylo do self.lin[i].Transparency = 1 end
	self.lin.bylo = self.lin.nr
end
function M:schowaj()
	self.sz:schowaj()
	self.roj:schowaj()
	self.lin.nr = 0
	self:_linieKoniec()
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- gdzie stoi lustro i w kolejnych fazach
local LEZY = CFrame.fromMatrix(ZERO, Vector3.xAxis, V3(0, 0, -1), Y) -- na ziemi, przodem w górę
local function stoi(p, n) -- pionowo, przodem w stronę n
	n = (n * POZIOM).Unit
	return CFrame.fromMatrix(p, Y:Cross(n), Y)
end
local ROLA = { { 3, 1 }, { 1, 1 }, { 1, 2 }, 0, 0, { 2, 1 }, { 2, 2 }, { 3, 2 } } -- lustro → { para, 1 = wejście, 2 = wyjście }; 0: od razu nad bramkę
local WACHLARZ = { 2, 3, 1, 4, 5, 8, 6, 7 } -- lustro → miejsce w wachlarzu nad bramką
local function rosnie(i) return 0.24 + 0.09 * (WACHLARZ[i] - 1) end
function M:_wKregu(i, t)
	local a = rad(-118 + 29 * (i - 1)) + rad(26) * gladko(1.42, 2.1, t)
	local d = -self.ku * cos(a) + self.prawoK * sin(a)
	local x = sprezyscie(udzial(rosnie(i), rosnie(i) + 0.42, t))
	local p = self.C + d * (6.6 + 0.8 * max(0, cos(a))) + Y * (0.1 + WYS / 2 - (WYS + 0.6) * (1 - x))
	return stoi(p, -d + self.ku * 0.55) * KAT(rad(2.5 * sin(1.7 * t + i)), 0, 0)
end
function M:_naDrodze(i, t)
	local r = ROLA[i]
	local p = if r[2] == 1 then self.wA[r[1]] else self.wB[r[1]]
	local s = STR * (if r[1] % 2 == 1 then 1 else -1)
	local tp = if r[2] == 1 then doo[r[1]] else od[r[1] + 1]
	local drga = exp(-((t - tp) / 0.10) ^ 2)
	return stoi(V3(p.X, 0.1 + WYS / 2, p.Z), self.bokD * -s * 0.62 - self.kf * 0.85) * KAT(rad(-7 * drga), 0, 0) * CF(0, 0, -0.35 * drga)
end
function M:_nadBramka(i, t)
	local a = rad(172 - 164 * (WACHLARZ[i] - 1) / (N - 1))
	local d = self.prawoB * cos(a) + Y * sin(a)
	local z = self.z
	local p = self.srodekB + d * (8.6 + 0.35 * sin(1.3 * t + i) - 0.7 * z) + Y * (0.6 + 0.9 * sin(a))
	local pochyl = (a - pi / 2) * 0.55
	return CFrame.fromMatrix(p, self.prawoB * cos(pochyl) + Y * sin(pochyl), Y * cos(pochyl) - self.prawoB * sin(pochyl))
end
local function przelot(a, b, x, wys, obroty) -- z miejsca na miejsce łukiem i z obrotem wokół osi lustra
	local y = x * x * (3 - 2 * x)
	return CF(a.Position:Lerp(b.Position, y) + Y * (wys * sin(pi * y))) * a.Rotation:Lerp(b.Rotation, y) * KAT(0, TAU * obroty * y, 0)
end
local function mija(i) -- kiedy piłka skończyła z tym lustrem
	local r = ROLA[i]
	return if r == 0 then 0 else od[r[1] + 1] + 0.03 + 0.05 * r[2]
end
function M:_lustro(i, t) -- układ i szerokość lustra i w chwili t
	local maloe = 3.35 -- nad bramką są trochę mniejsze
	if ROLA[i] == 0 then
		local x = udzial(2.30 + 0.06 * (i - 4), 3.20, t)
		if x <= 0 then return self:_wKregu(i, t), SZER end
		return przelot(self:_wKregu(i, t), self:_nadBramka(i, t), x, 4, 1), mix(SZER, maloe, x)
	end
	local t1, t2 = 2.08 + 0.07 * (ROLA[i][1] - 1) + 0.03 * ROLA[i][2], mija(i)
	if t < t1 then return self:_wKregu(i, t), SZER end
	if t < t1 + 0.30 then -- zapada się w murawę przy kotku …
		local x = udzial(t1, t1 + 0.30, t)
		return CF(Y * (-(WYS + 0.8) * x * x)) * self:_wKregu(i, t) * KAT(0, 1.2 * x, 0), SZER
	elseif t < t1 + 0.80 then -- … i wyrasta przy drodze
		local x = sprezyscie(udzial(t1 + 0.32, t1 + 0.80, t))
		return CF(Y * (-(WYS + 0.8) * (1 - x))) * self:_naDrodze(i, t) * KAT(0, 1.6 * (1 - x), 0), SZER
	end
	if t < t2 then return self:_naDrodze(i, t), SZER end
	if ROLA[i][1] == PARY and t < KON + 0.75 then -- ostatnia para nie leci nad piłką: zapada się i wyrasta za bramką
		local y = udzial(t2, t2 + 0.24, t)
		if y < 1 then return CF(Y * (-(WYS + 0.8) * y * y)) * self:_naDrodze(i, t) * KAT(0, 1.2 * y, 0), SZER end
		local g = sprezyscie(udzial(KON + 0.18 + 0.06 * ROLA[i][2], KON + 0.68, t))
		return CF(Y * (-14 * (1 - g))) * self:_nadBramka(i, t), maloe
	end
	local x = udzial(t2, t2 + 0.62, t)
	if x >= 1 then return self:_nadBramka(i, t), maloe end
	return przelot(self:_naDrodze(i, t), self:_nadBramka(i, t), x, 5, 1), mix(SZER, maloe, x)
end
local function kiedy(i) -- kiedy pęka: od środka wachlarza na zewnątrz
	return ROZPRYSK + (if GOL then 0.055 else 0.13) * (abs(WACHLARZ[i] - 4.5) - 0.5) + 0.02 * (i % 2)
end
function M:_lustra(t)
	local kot = self.sc.kot
	local skok, skret = kot.skok or 0, kot.skret or 0
	for i = 1, N do
		if t < rosnie(i) then continue end
		local tp = kiedy(i)
		if t >= tp then
			self:_peklo(i, t, tp)
			continue
		end
		local cf, w = self:_lustro(i, t)
		self.sz:daj("rama", cf, w)
		self.sz:daj("szyba", cf, w)
		if sin(3.1 * t + i * 1.9) > -0.55 then self.sz:daj("blask", cf, w) end -- błyski gasną i zapalają się po kolei
		-- odbicie: piłka tuż przed wejściem i wyjściem, poza tym kotek
		local r, pil = ROLA[i], 0
		if r ~= 0 then
			local tw, ty = doo[r[1]], od[r[1] + 1]
			pil = if r[2] == 1 then gladko(tw - 0.20, tw - 0.02, t) * (1 - gladko(tw, tw + 0.10, t)) else gladko(ty - 0.22, ty, t) * (1 - gladko(ty, ty + 0.06, t))
		end
		local s = cf * CF(0, SRODEK * w, 0)
		if pil > 0.05 then
			self.sz:daj("pilka", s, 0.50 * w * pil)
		elseif not (GOL and t > PCHA) then -- w całkiem popękanym lustrze nic już nie widać
			local nadB = gladko(4.4, 5.2, t)
			local wyskok = sprezyscie(udzial(rosnie(i) + 0.22, rosnie(i) + 0.5, t))
			local smutny = not GOL and t > PCHA
			local rusza = if nadB > 0 then 0.22 * abs(sin(5 * t + i * 0.8)) * (0.4 + self.z) else 0
			if smutny then rusza = 0 end
			local ws = 0.655 * w * wyskok
			-- w lustrze ruch jest odwrotny niż u kotka
			self.sz:daj(if smutny then "smutny" else "kot", s * CF(-skret * 0.010, min(0.28, 0.42 * skok) + rusza - 0.25, 0) * KAT(0, 0, rad(-0.35 * skret + (if nadB > 0 then 5 * sin(5 * t + i) * (if smutny then 0 else 1) else 0))), ws)
		end
		for q, tk in PCHNIECIA do -- rysy: przy każdym pchnięciu pęka kolejna część wachlarza
			if t > tk and (i + q) % 3 == 0 or t > PCHA then
				self.sz:daj("rysy", cf, w)
				break
			end
		end
	end
end

---------------------------------------------------------------- odłamki
local RODZ = { "odl1", "odl2", "odl3" }
function M:_odlamek(nr, p0, v, e, w, g, kon, promien) -- promien: leci ostrzem naprzód, jak promień wybuchu; leci łukiem, koziołkuje i wbija się albo kładzie na murawie
	local lad = (v.Y + sqrt(v.Y * v.Y + 2 * g * max(0.1, p0.Y - 0.2))) / g
	local x = min(e, lad)
	local p = p0 + v * x - Y * (0.5 * g * x * x)
	p += v * POZIOM * (0.10 * wyjscie(udzial(0, 0.3, e - lad), 3))
	local spin = (2.5 + 4 * los(nr, 5)) * (if nr % 2 == 0 then 1 else -1)
	local leci = self.obrB * KAT(rad(24 * sin(3 * x + nr)), rad(34 * sin(2.6 * x + 2 * nr)), spin * x + TAU * los(nr, 6)) -- szeroką ścianką do kamery
	if promien then
		local wzdl = (v - self.kuB * (0.8 * v:Dot(self.kuB))).Unit
		local bok = wzdl:Cross(self.kuB).Unit
		leci = CFrame.fromMatrix(ZERO, bok, wzdl) * KAT(rad(-14 + 26 * los(nr, 6)) + 0.5 * x * spin / 4, rad(30 * sin(1.8 * x + 2 * nr)), 0.35 * spin * x)
	end
	local cel, wys
	if nr % 4 == 0 then -- co czwarty wbija się w murawę ostrym końcem
		cel, wys = self.obrB * KAT(rad(-14 + 28 * los(nr, 7)), 0, rad(-24 + 48 * los(nr, 8))), 0.75 * w
	else
		cel, wys = CFrame.Angles(0, TAU * los(nr, 7), 0) * LEZY, 0.16 * w
	end
	local siada = gladko(lad - 0.35, lad, e)
	p = V3(p.X, max(p.Y, mix(0.6 * w, wys, siada)), p.Z)
	self.sz:daj(RODZ[nr % 3 + 1], CF(p) * leci:Lerp(cel, siada), w * min(1, 0.5 + 8 * e) * (1 - gladko(kon - 0.35, kon, self.t)))
end
function M:_peklo(i, t, tp)
	local e = t - tp
	local cf, w = self:_lustro(i, tp)
	local s = cf.Position
	if GOL then
		local d = ((s - self.srodekB) * V3(1, 1, 1)).Unit
		for k = 1, 5 do
			local nr = (i - 1) * 5 + k
			local a, b = los(nr, 1) - 0.5, (k - 3) / 5
			local p0 = cf * V3(a * 0.6 * w, (b * 1.2 + SRODEK) * w, 0.2)
			local v = d * (9 + 8 * los(nr, 2)) + Y * (4 + 7 * los(nr, 3)) + self.prawoB * (a * 8) + self.kuB * (3 + 13 * los(nr, 4))
			self:_odlamek(nr, p0, v, e, 1.35 + 1.45 * los(nr, 9) ^ 2, 25, 14.1 + 0.3 * los(nr, 10), true)
		end
		if e < 1.0 then -- pusta rama odlatuje do tyłu
			self.sz:daj("rama", CF(s + d * (7 * e) - self.kuB * (9 * e) + Y * (5 * e - 9 * e * e)) * cf.Rotation * KAT(-3.2 * e, 0, (i % 2 - 0.5) * 3 * e), w * (1 - gladko(0.55, 1.0, e)))
		end
		Mix.wybuch(self.roj, 5, s, e, { zas = 5, bok = 0.5, zyc = 0.7, ziarno = i, spad = 9, kier = self.kuB * 3, ton = { 1, 2, 4, 3 } })
	else
		for k = 1, 5 do -- szkło osypuje się prosto w dół
			local nr = (i - 1) * 5 + k
			local ek = e - 0.07 * (k - 1)
			local a, b = los(nr, 1) - 0.5, (k - 3) / 5
			local p0 = cf * V3(a * 0.5 * w, (b * 1.2 + SRODEK) * w, 0.15)
			if ek > 0 then
				self:_odlamek(nr, p0, self.kuB * (1.2 + 2 * los(nr, 4)) + self.prawoB * (a * 3), ek, 0.95 + 0.5 * los(nr, 9), 19, 13.3 + 0.3 * los(nr, 10))
			else
				self.sz:daj(RODZ[nr % 3 + 1], CF(p0) * self.obrB * KAT(0, 0, TAU * los(nr, 6)), 0.95 + 0.5 * los(nr, 9))
			end
		end
		-- pusta rama chwieje się, siada na murawie i przewraca na plecy
		local x = udzial(0.25, 0.75, e)
		local na = s.Y + (WYS * 0.43 - s.Y) * x * x
		local pada = udzial(0.80, 1.25, e) ^ 2
		local dol = V3(s.X, na, s.Z) - self.kuB * 1.5
		local pion = stoi(dol, self.kuB)
		local r = cf.Rotation:Lerp(pion.Rotation, x) * KAT(0, 0, rad(7 * sin(16 * e) * (1 - x)))
		self.sz:daj("rama", CF(dol - Y * WYS * 0.43) * CFrame.fromAxisAngle(self.prawoB, -rad(88) * pada) * CF(0, WYS * 0.43, 0) * r, w * (1 - gladko(1.7, 2.1, e)))
	end
end

---------------------------------------------------------------- korona z odłamków wokół piłki (siłowanie)
function M:_korona(t)
	local w = gladko(KON - 0.05, KON + 0.35, t)
	if w < 0.05 then return end
	local e = t - PCHA
	for k = 1, 8 do
		local a = k / 8 * TAU + 0.9 * (t - KON) + 0.8 * self.z
		local d = self.prawo * cos(a) + self.gora * sin(a)
		local p = self.PK + d * (2.7 + 0.8 * self.z + (if k % 2 == 0 then 0.35 else 0)) - self.wGlab * 0.3
		if e <= 0 then
			self.sz:daj(RODZ[k % 3 + 1], CFrame.fromMatrix(p, d:Cross(-self.wGlab), d) * KAT(0, 0.5 * sin(2 * t + k), 0), (0.85 + 0.25 * self.z) * w)
		elseif GOL then
			self:_odlamek(40 + k, p, d * (12 + 5 * los(k, 1)) + Y * 5 - self.wGlab * (5 * los(k, 2)), e, 1.1, 20, 13.9, true)
		else
			self:_odlamek(40 + k, p, d * 3 + Y * 1.5 - self.wGlab * 2, e, 0.9, 17, 13.3)
		end
	end
end

---------------------------------------------------------------- linie: zygzak za piłką, w siłowaniu promienie z luster
function M:_linie(t)
	if t > U1 and t < KON + 0.75 then
		local gr = 0.24 * (1 - gladko(KON + 0.2, KON + 0.75, t))
		local a = self.B0
		for k = 1, PARY + 1 do
			if t <= od[k] then break end
			local b = if k > PARY then self.PK else self.wA[k]
			self:_linia(a, if t < doo[k] then self.p else b, gr * (1 + 0.8 * exp(-max(0, t - doo[k]) / 0.12) * (if t > doo[k] then 1 else 0)), ZLOTA)
			if k <= PARY then
				if t > doo[k] then self:_linia(self.wA[k], self.wA[k]:Lerp(self.wB[k], udzial(doo[k], od[k + 1], t)), gr * 0.6, LODOWA) end -- za szkłem, z lustra do lustra
				a = self.wB[k]
			end
		end
	end
	if t > KON + 0.5 and t < PCHA then
		for i = 1, N do
			local gr = 0.30 * self.z + 0.13 * max(0, sin(4.2 * t - 0.8 * WACHLARZ[i])) ^ 2
			gr *= gladko(KON + 0.5, KON + 0.9, t)
			if gr > 0.04 then
				local cf, w = self:_lustro(i, t)
				self:_linia(cf * V3(0, SRODEK * w, 0.2), self.p, gr, if i % 2 == 0 then ZLOTA else LODOWA)
			end
		end
	end
end
function M:_okruchy(t)
	for k = 1, PARY do -- iskry przy wejściu i wyjściu
		Mix.wybuch(self.roj, 7, self.wA[k], t - doo[k], { zas = 3.2, bok = 0.36, zyc = 0.42, ziarno = k, spad = 5, ton = { 1, 6, 4 } })
		Mix.wybuch(self.roj, 9, self.wB[k], t - od[k + 1], { zas = 4.0, bok = 0.40, zyc = 0.46, ziarno = 5 + k, spad = 5, ton = { 6, 1, 2 } })
	end
	for i = 1, N do -- grudki murawy i szkła, gdy lustro wyrasta
		local c = self:_wKregu(i, rosnie(i)).Position
		Mix.wybuch(self.roj, 5, V3(c.X, 0.4, c.Z), t - rosnie(i) - 0.04, { zas = 2.6, bok = 0.42, zyc = 0.5, ziarno = 20 + i, spad = 8, ton = { 1, 4, 5 } })
	end
	Mix.wybuch(self.roj, 12, self.B0, t - U1, { zas = 3.4, bok = 0.34, zyc = 0.6, ziarno = 40, spad = 8, ton = { 1, 6, 4 } })
	Mix.wybuch(self.roj, 22, self.PK, t - KON, { zas = 6, bok = 0.5, zyc = 0.75, ziarno = 41, spad = 6, ton = { 1, 2, 4, 5 } })
	for i, s in PCHNIECIA do Mix.wybuch(self.roj, 14, self.PK, t - s, { zas = 5, bok = 0.4, zyc = 0.6, ziarno = 42 + i, spad = 6, ton = { 1, 4, 6 } }) end
	Mix.wybuch(self.roj, 24, self.PK, t - PCHA, { zas = if GOL then 8 else 4, bok = 0.5, zyc = 0.8, ziarno = 50, spad = 8, ton = { 1, 2, 4, 6 } })
	if t > U1 and t < KON then -- krótki ogon za piłką
		self.roj:grupa(self.p)
		for j = 1, 9 do
			local tt = t - 0.016 * j
			if tt > U1 and not niewidac(tt) then self.roj:kostka(L.P(M.pilka(tt)), 0.62 * (1 - j / 10.5), if j % 3 == 0 then 4 elseif j % 2 == 0 then 1 else 6) end
		end
	end
end
function M:_kregi(t)
	local w = sprezyscie(udzial(0.12, 0.5, t)) * (1 - gladko(2.3, 2.7, t))
	if w > 0.05 then self.sz:daj("krag", CF(self.C + Y * 0.06) * CFrame.Angles(0, 0.8 * t, 0) * LEZY, 11.5 * w) end
end

---------------------------------------------------------------- (gol) piłka wraca przez dwa lustra
function M:_powrot(t)
	if t < 13.3 or t > 15.4 then return end
	local a, b = L.P(wLustroB()), L.P(V3(B0.X, 0, B0.Z) + OBOK)
	for k, m in { { a, self.kuB + self.prawoB * 0.9, 13.36, 14.5, WE }, { b, self.B0 * POZIOM - b * POZIOM + self.ku, 13.8, 15.0, WY } } do
		local x = sprezyscie(udzial(m[3], m[3] + 0.36, t)) * (1 - gladko(m[4], m[4] + 0.3, t))
		if x < 0.03 then continue end
		local w = 3.0
		if k == 2 then x *= gladko(9, 13, ((self.kam - m[1]) * POZIOM).Magnitude) end -- z bliska stałoby kamerze przed nosem
		if x < 0.03 then continue end
		local wy = w * Szklo.PROP
		local drga = exp(-((t - m[5]) / 0.10) ^ 2)
		local p = m[1]
		local cf = stoi(V3(p.X, 0.1 + wy / 2 - (wy + 0.5) * (1 - x), p.Z), m[2]) * KAT(rad(-8 * drga), 0, 0)
		self.sz:daj("rama", cf, w)
		self.sz:daj("szyba", cf, w)
		self.sz:daj("blask", cf, w)
		local pil = if k == 1 then gladko(m[5] - 0.2, m[5], t) * (1 - gladko(m[5], m[5] + 0.12, t)) else gladko(m[5] - 0.25, m[5], t) * (1 - gladko(m[5], m[5] + 0.06, t))
		if pil > 0.05 then self.sz:daj("pilka", cf * CF(0, SRODEK * w, 0), 0.52 * w * pil) end
	end
end

---------------------------------------------------------------- klatka
function M:sila(t) -- 0–1: ile poświaty dostaje ta chwila
	local w = 0.28 * gladko(0.3, 0.8, t) * (1 - gladko(2.8, 3.1, t)) + 0.35 * gladko(U1, U1 + 0.1, t) * (1 - gladko(PCHA + 1.2, PCHA + 2.2, t))
	w = max(w, 0.55 * exp(-((t - KON - 0.03) / 0.12) ^ 2))
	if GOL then w = max(w, 0.7 * exp(-((t - ROZPRYSK - 0.08) / 0.18) ^ 2)) end
	return w
end
function M:ustaw(t, r)
	self.t = t
	self.sz:zacznij()
	self.roj:zacznij()
	self.lin.nr = 0
	if niewidac(t) then self.sc.pilka.m.Transparency = 1 end
	-- wszystkie punkty od razu na boisku
	self.B0, self.PK, self.p = L.P(B0), L.P(PK), L.P(r.p)
	local obr = L.obrot(U.O)
	self.kf, self.bokD = obr * F, obr * R
	self.C = L.P(U.O - F * 4.3) * POZIOM
	local kam = L.gdzieKamera()
	self.kam = kam
	self.wGlab = (self.p - kam).Unit
	self.prawo = self.wGlab:Cross(Y).Unit
	self.gora = self.prawo:Cross(self.wGlab)
	self.ku = ((kam - self.C) * POZIOM).Unit
	self.prawoK = Y:Cross(self.ku).Unit
	self.kuB = -WIDOK
	self.prawoB = Y:Cross(self.kuB)
	self.obrB = CFrame.fromMatrix(ZERO, self.prawoB, Y)
	self.srodekB = BRAMA * V3(0.3, 3.3, -2.2) + WIDOK * 1.6
	self.z = zryw(t)
	self.wA, self.wB = {}, {}
	for i = 1, PARY do self.wA[i], self.wB[i] = L.P(wA[i]), L.P(wB[i]) end
	L.naBoisku(function()
		self:_kregi(t)
		self:_lustra(t)
		self:_korona(t)
		self:_linie(t)
		self:_okruchy(t)
		if GOL then self:_powrot(t) end
	end)
	self.sz:skoncz()
	self.roj:skoncz()
	self:_linieKoniec()
	self.lampaZ.CFrame = L.W(CF(r.p + Y * 1.5))
	self.lampa.Brightness = 1.8 * self:sila(t)
end
return M
