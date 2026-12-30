--!native
--!optimize 2
-- STRZAŁ „TWIN DRAGONS”: z dwóch świecących kręgów po bokach kotka wyrastają smoki z kostek, jadeitowy i karmazynowy, i pochylają nad nim głowy.
-- Po kopnięciu rzucają się za piłką i oplatają jej tor podwójną spiralą, a kotek surfuje na ich grzbietach. Siłowanie: głowy pchają piłkę z obu stron, ciała falują za nią.
-- Gol: wzbijają się nad poprzeczkę, krzyżują i razem nurkują w bramkę; bije z niej słup zielonych i czerwonych kostek, a smoki stają po bokach jak wielkie „C” i zieją do środka.
-- Obrona: głowy zderzają się nosami, smoki maleją i siadają przy kotku jako dwa małe smoczki.
-- Rzeźby: modele/skille/smoki.py, kostki: Mix.luau, szyny smoków i tor piłki: Sploty.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK. Wszystko poza piłką liczy się od razu na boisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Sploty = require(script.Parent.Sploty)
local DaneG = { require(script.Parent.DaneJadeitu), require(script.Parent.DaneKarmazynu) }
local DaneC = require(script.Parent.DaneCzlonow)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- jadeit: 1 jasny, 2 średni, 3 ciemny; karmazyn: 4 jasny, 5 średni, 6 ciemny; 7 złoto, 8 krem
local TONY = { RGB(178, 255, 216), RGB(62, 222, 154), RGB(16, 146, 106), RGB(255, 176, 138), RGB(250, 72, 66), RGB(184, 24, 54), RGB(255, 200, 66), RGB(255, 240, 200) }
local BARWY = { { 1, 2, 3 }, { 4, 5, 6 } }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RP, B0, TS, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA, zryw = Sploty.PCHNIECIA, Sploty.zryw
local ILE, ODS = Sploty.ILE, Sploty.ODS
local SLUP = TE + 0.06 -- (gol) smoki uderzają w bramkę i bije z niej słup
local ZIEJE0, ZIEJE1 = TE + 1.05, 13.9 -- (gol) smoki zieją w bramkę
local ZNIKA = if GOL then 14.0 else 13.5
Sploty.wymiary({ B0 = B0, F = F, PK = PK, BRAMA = BRAMA, O = U.O })

---------------------------------------------------------------- piłka
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami
	for _ = 1, 5 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.65 }, { TE + 0.26, 2.1 }, { TE + 0.42, 0.6 }, { TE + 0.62, 0.95 }, { TE + 0.95, -0.2 }, { TE + 1.4, 0 } }
local NIES0, NIES1 = 13.95, WRACA
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.0, 2.7, t)) + 0.04 * sin(27 * t) * gladko(2.0, 2.3, t) * (1 - gladko(2.8, U1, t)), B0.Z)
	elseif t <= KON then
		return Sploty.scena(Sploty.pilka(t))
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.09 * sin(t * 21) + 0.18 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(TS, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.5 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local g = max(0, klucze(UGI, min(tt, TE + 0.26), 2))
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 30, RP, max(0, q - 0.16), 0.5), HIT.Z + RP - g + 2.6 * wyjscie(udzial(0.26, 1.5, q), 2))
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { 2.0, 0 }, { U1, 1.0 }, { KON, 15 }, { PEK, 17.5 }, { PCHA, 18.2 }, { TE, 25 }, { TE + 0.25, 27 }, { TE + 1.4, 26 }, { TE + 2.3, 8 * pi }, { NIES0, 8 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { 2.0, 0 }, { U1, 1.0 }, { KON, 12 }, { PEK, 13.8 }, { PCHA, 14.2 }, { Czas.LAP, 17 }, { Czas.RZUT, 17 }, { WRACA, 22.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { Sploty.WSTAJE + 0.25, 0.12 }, { Sploty.STOJA, 0.10 }, { U1, 0.16 }, { KON, 0.55 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.14 }) end
for _, w in if GOL then { { PCHA, 0.40 }, { SLUP, 0.55 }, { ZIEJE0 + 0.1, 0.18 } } else { { PCHA, 0.26 }, { PCHA + 0.62, 0.16 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- miejsce na boisku i kamera
local LEWO, TYL, PION = 0.5, 28.0, 3.2 -- zapowiedź: kamera nisko i daleko za plecami kotka, żeby zmieściły się oba smoki
local BOK_BOISKA = 30 -- dalej stoją już płoty, trybuny i budynki
local skrec = 0 -- o tyle kamera zapowiedzi obchodzi kotka, żeby przy strzale z boku nie wjechać w wystrój
function M.miejsce(G)
	Sploty.miejsce(G)
	skrec = 0
	for i = 0, 24 do
		for _, z in { 1, -1 } do
			local fi = z * i * 0.05
			local x = (BRAMA:Inverse() * (Sploty.G - Sploty.KI * (cos(fi) * TYL) + Sploty.NI * (sin(fi) * TYL))).X
			if abs(x) <= max(BOK_BOISKA, abs((BRAMA:Inverse() * Sploty.G).X)) then
				skrec = fi
				return
			end
		end
	end
end
M.miejsce(U.O)
function M.ujecie(t, cf, pil, pol)
	local G, KI, NI, SG = Sploty.G, Sploty.KI, Sploty.NI, Sploty.SG
	local a = gladko(0.20, 1.10, t)
	local b = gladko(3.24, 4.00, t) -- z tyłu na bok spirali
	local bp = gladko(U1 - 0.06, 3.60, t)
	local k = gladko(4.50, KON + 0.22, t) -- oddaje kamerę siłowaniu
	local c = if GOL then gladko(PCHA - 0.05, TE + 0.25, t) * (1 - gladko(14.0, 15.2, t)) else gladko(PCHA + 0.1, PCHA + 0.8, t) * (1 - gladko(13.6, 14.8, t)) * 0.7
	local d = gladko(KON - 0.2, KON + 0.5, t) * (1 - gladko(PEK - 0.2, PEK + 0.3, t))
	local p, look = cf.Position, cf.LookVector
	local tyl = -(look * POZIOM).Unit
	local cel = p + look * 20
	if GOL then -- cała „lira” ze smoków w kadrze
		p += tyl * (16.0 * c) - Y * (0.4 * c)
		cel += tyl * (16.0 * c) + Y * (3.6 * c) - cf.RightVector * (1.2 * c)
	else
		local bok = cf.RightVector * (-SG * 5.0 * c) -- mieszczą się i bramkarz, i kotek z oboma smoczkami
		p += tyl * (11.5 * c) + Y * (0.8 * c) + bok
		cel += tyl * (11.5 * c) + Y * (1.2 * c) + bok
	end
	if d > 0 then
		cel += Y * (1.3 * d)
		local za = max(0, 24.0 - ((PK - p) * POZIOM).Magnitude) * d
		p, cel = p + tyl * za, cel + tyl * za
	end
	if a > 0 and k < 1 then
		local a1, a2 = rad(12.5), rad(8.8 - 7.5 * gladko(2.75, 3.25, t)) -- patrzy w lewo od kotka: para smoków stoi po prawej, bo z lewej jest plansza
		a1 *= 1 - gladko(2.70, U1, t) * 0.9 -- plansza znika: smoki na środek
		local K0 = KI * cos(skrec) - NI * sin(skrec)
		local N0 = V3(-K0.Z, 0, K0.X)
		local kier0 = (K0 * cos(a1) - N0 * sin(a1)) * cos(a2) + Y * sin(a2)
		local q0 = Sploty.gdzie(max(t, 3.5))
		local sp = Sploty.os(q0) * POZIOM -- lot: z boku i trochę z przodu
		local f0, f1 = math.atan2(-LEWO, TYL) + skrec, SG * mix(1.05, 1.42, gladko(3.4, 4.5, t))
		local fi, ro = mix(f0 + SG * 0.20 * gladko(2.75, 3.15, t), f1, b), mix(sqrt(TYL * TYL + LEWO * LEWO), 26.0, b) + 5 * sin(pi * b)
		local sr = G:Lerp(sp, b)
		local q = sr - KI * (cos(fi) * ro) + NI * (sin(fi) * ro) + Y * mix(PION + 4.5 * gladko(2.75, 3.25, t), 6.4, b)
		local qb = BRAMA:Inverse() * q
		q = BRAMA * V3(math.clamp(qb.X, -BOK_BOISKA - 1.5, BOK_BOISKA + 1.5), qb.Y, min(qb.Z, 104))
		local os = ((sp + Y * 6.3) - q).Unit
		local kier1 = (CFrame.lookAlong(ZERO, os) * KAT(0, -math.atan((if SG > 0 then 0.14 else 0.50) * pol), 0)).LookVector
		local kier = kier0:Lerp(kier1, bp).Unit
		local s = a * (1 - k)
		p = p:Lerp(q, s)
		cel = p + (cel - p).Unit:Lerp(kier, s).Unit * 20
	end
	return CFrame.lookAt(p, cel)
end

---------------------------------------------------------------- budowa
local LAPY = { 5, 14 } -- przy tych członach wyrastają łapy
local function czesc(dom, kosc)
	local m = Mix.czesc(DaneC, kosc):Clone()
	m.Name, m.Transparency, m.Parent = "Smok" .. kosc, 1, dom
	return { m = m, b = m.Size, wl = false, r = ZERO }
end
local function widac(x, jest)
	if x.wl == jest then return end
	x.wl = jest
	x.m.Transparency = if jest then 0 else 1
end
local function poloz(x, cf, r)
	widac(x, true)
	r = Vector3.new(math.round(r.X * 160) / 160, math.round(r.Y * 160) / 160, math.round(r.Z * 160) / 160) -- co 0,006: rozmiar zależy tylko od chwili sceny, a nie od tego, co było przedtem (drugi gol wygląda jak pierwszy)
	if x.r ~= r then
		x.r = r
		x.m.Size = x.b * r
	end
	L.stan(x.m, cf)
end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, smok = {} }, M)
	for nr, li in { "J", "K" } do
		local x = { glowa = Mix.rzezba(dom, DaneG[nr]), cz = {}, lapy = {} }
		for i = 1, ILE do x.cz[i] = czesc(dom, li .. (if i % 2 == 1 then "A" else "B")) end
		for i = 1, 2 * #LAPY do x.lapy[i] = czesc(dom, li .. "L") end
		x.ogon = czesc(dom, li .. "O")
		s.smok[nr] = x
	end
	s.roj = Mix.roj(dom, 106, TONY, { obr = OS })
	s.kl = Mix.roj(dom, 40, TONY, { obr = OS })
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.lampa = {}
	for nr, c in { RGB(120, 255, 190), RGB(255, 150, 120) } do -- każdy smok ma swoje światło od strony kamery
		local z = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = c, 32, 0, false, z
		s.lampa[nr] = { z = z, l = l }
	end
	return s
end
function M:_schowajSmoka(x)
	x.glowa:schowaj()
	for _, c in x.cz do widac(c, false) end
	for _, c in x.lapy do widac(c, false) end
	widac(x.ogon, false)
end
function M:schowaj()
	self.roj:schowaj()
	self.kl:schowaj()
	for _, x in self.smok do self:_schowajSmoka(x) end
	for _, l in self.lampa do l.l.Brightness = 0 end
end

---------------------------------------------------------------- smok
local GRUBOSC = { { 0, 0.92 }, { 0.12, 0.98 }, { 0.34, 1.06 }, { 0.62, 0.86 }, { 0.84, 0.58 }, { 1, 0.36 } }
local MALY = 0.32 -- (obrona) skala smoczka
local function cialo(nr, t, d) -- punkt d studów za głową (0: kark) → miejsce, grzbiet
	local r = Sploty.S[nr]
	local s = Sploty.glowa(nr, t)
	local p, g = Sploty.punkt(r, s - d)
	return p, g
end
local function wZejsciu(nr, t, i) -- (obrona) mały smoczek zwinięty przy kotku: ta sama litera S co na początku, tylko mniejsza
	local r = Sploty.S[nr]
	local p, g = Sploty.punkt(r, r.sGora - i * ODS + 0.5 * sin(2.6 * t + nr))
	local c = Sploty["C" .. nr]
	local obr = CFrame.lookAlong(ZERO, -Sploty.KAM) * CFrame.lookAlong(ZERO, Sploty.KI):Inverse() -- jak w zapowiedzi, tylko od strony kamery wyniku
	return Sploty.spadl() + Sploty.RC * (if nr == 1 then -3.8 else 3.8) + Sploty.KAM * 0.8 + obr * ((p - c) * MALY), obr * g
end
function M:_smok(nr, t)
	local x = self.smok[nr]
	local W = Sploty.skala(t)
	local zn = gladko(ZNIKA + 0.10 * (nr - 1), ZNIKA + 0.10 * (nr - 1) + 0.55, t) -- znika od ogona
	if t < Sploty.WSTAJE - 0.05 or zn >= 1 then
		x.cf = nil
		return self:_schowajSmoka(x)
	end
	local osiada = if GOL then 0 else gladko(PCHA + 0.40, PCHA + 1.02, t)
	local P, G = {}, {}
	local fala = 0.42 * gladko(U1, U1 + 0.5, t) + 0.10
	if t > KON and t < PCHA then fala = 0.55 + 0.30 * zryw(t) end
	if GOL and t > PCHA then fala = mix(0.2, 0.38, gladko(TE + 0.9, TE + 1.5, t)) end
	for i = 0, ILE + 1 do
		local p, g = cialo(nr, t, i * ODS)
		P[i], G[i] = p, g
	end
	for i = 0, ILE + 1 do -- fala biegnie od karku do ogona
		local q = (P[max(0, i - 1)] - P[min(ILE + 1, i + 1)])
		q = if q.Magnitude > 0.01 then q.Unit else Y
		local bok = q:Cross(G[i])
		bok = if bok.Magnitude > 0.05 then bok.Unit else ZERO
		local f = 0.62 * i - 6.2 * t + 1.7 * nr
		local am = fala * gladko(0.5, 5, i)
		if GOL or osiada < 1 then P[i] += bok * (am * sin(f)) + bok:Cross(q) * (am * 0.6 * cos(f)) end
	end
	if osiada > 0 then
		for i = 0, ILE + 1 do
			local p, g = wZejsciu(nr, t, i)
			P[i], G[i] = P[i]:Lerp(p, osiada) + Y * (1.6 * sin(pi * osiada)), G[i]:Lerp(g, osiada)
		end
	end
	-- człony
	local puls = nil -- przy pchnięciu od ogona do karku biegnie zgrubienie
	for _, s in PCHNIECIA do
		local u = udzial(s - 0.55, s + 0.05, t)
		if u > 0 and u < 1 then puls = mix(ILE, -2, u) end
	end
	for i, c in x.cz do
		local u = (i - 1) / (ILE - 1)
		local g = klucze(GRUBOSC, u, 2) * W * (if puls then 1 + 0.26 * exp(-((i - puls) / 2.2) ^ 2) else 1)
		g *= gladko(0, 0.12, (1 - zn) * 1.12 - u)
		if g < 0.03 or P[i].Y < -1.9 then
			widac(c, false)
		else
			local d = P[i - 1] - P[i + 1]
			if d.Magnitude < 1e-3 then d = Y end
			poloz(c, CFrame.lookAlong(P[i], d, G[i]), V3(g, g, W * (if i % 2 == 1 then 1.02 else 0.98)))
		end
	end
	do
		local d = P[ILE] - P[ILE + 1]
		local g = 0.95 * W * gladko(0, 0.12, (1 - zn) * 1.12 - 1)
		if g < 0.05 or P[ILE + 1].Y < -1.9 then widac(x.ogon, false) else
			poloz(x.ogon, CFrame.lookAlong(P[ILE + 1], if d.Magnitude > 1e-3 then d else Y, G[ILE]) * KAT(0.2 * sin(5 * t + nr), 0.35 * sin(6.2 * t + nr), 0), V3(g, g, g))
		end
	end
	for j, i in LAPY do
		local d = P[i - 1] - P[i + 1]
		for z = -1, 1, 2 do
			local c = x.lapy[2 * j - (if z < 0 then 1 else 0)]
			local g = 0.95 * W * gladko(0, 0.12, (1 - zn) * 1.12 - i / ILE)
			if g < 0.05 or P[i].Y < 0.2 then widac(c, false) else
				local bieg = sin(9 * t + (if z > 0 then pi else 0) + 1.5 * j + nr)
				poloz(c, CFrame.lookAlong(P[i], d, G[i]) * CF(z * 1.0 * g, -0.35 * g, 0) * KAT(0.35 + 0.45 * bieg, 0, z * 0.62), V3(g, g, g))
			end
		end
	end
	-- głowa: patrzy przed siebie, w zapowiedzi na kotka i drugiego smoka, w siłowaniu na piłkę, po golu w bramkę
	local przod = P[0] - P[2]
	przod = if przod.Magnitude > 1e-3 then przod.Unit else Y
	local bok = if nr == 1 then -1 else 1
	local cel, sila = nil, 0
	if t < U1 + 0.1 then
		cel = Sploty.G + Sploty.KI * 1.5 + Y * 6.6
		sila = 0.75 * gladko(1.35, 2.0, t) * (1 - gladko(U1 - 0.1, U1 + 0.1, t))
	elseif t < PCHA + (if GOL then 0.25 else 0.55) then
		cel = L.P(PK) + Sploty.KK * 3
		sila = 0.85 * gladko(KON - 0.4, KON, t) * (1 - gladko(PCHA, PCHA + (if GOL then 0.22 else 0.50), t))
	elseif GOL then
		cel = BRAMA * V3(0, 3.6, -0.6)
		sila = 0.8 * gladko(TE + 0.75, TE + 1.15, t)
	end
	if cel then przod = przod:Lerp((cel - P[0]).Unit, sila).Unit end
	local gora = G[0]:Lerp(Y, max(0.8 * sila, 0.9 * gladko(KON - 0.4, KON, t) * (if GOL then 1 - gladko(PCHA, PCHA + 0.22, t) else 1)))
	local sk = 1.12 * W * (1 - gladko(0.86, 1, zn))
	if P[0].Y < -3.5 or sk < 0.05 then
		x.glowa:schowaj()
		x.cf = nil
		return
	end
	local ryk = 0.18 + 0.10 * sin(3.3 * t + nr) -- jak szeroko otwarta paszcza
	ryk = max(ryk, 0.95 * gladko(1.55 + 0.12 * nr, 1.80 + 0.12 * nr, t) * (1 - gladko(2.35, 2.6, t)))
	ryk = max(ryk, 0.70 * gladko(U1, U1 + 0.15, t) * (1 - gladko(KON - 0.1, KON, t)))
	local trz = 0
	if t > KON and t < PCHA then
		ryk = 0.22 + 0.55 * zryw(t)
		trz = 0.03 * sin(31 * t + 2 * nr)
	end
	if GOL and t > PCHA then ryk = mix(0.75, mix(0.35, 1.0, gladko(ZIEJE0 - 0.12, ZIEJE0 + 0.04, t) * (1 - gladko(ZIEJE1 - 0.2, ZIEJE1, t))), gladko(TE + 0.6, TE + 0.9, t)) end
	local e = t - PCHA
	local kiwa, opad = 0, 0
	if not GOL and e > 0 then
		ryk = mix(ryk, 0.15 + 0.3 * max(0, sin(5 * t + nr)), osiada)
		-- po zderzeniu nosami oszołomione kiwają głowami
		kiwa = 0.45 * sin(7 * e + nr) * gladko(0.2, 0.4, e) * (1 - gladko(1.6, 2.1, e))
		opad = -0.35 * gladko(0.3, 0.7, e) * (1 - gladko(1.8, 2.3, e))
	end
	local cf = CFrame.lookAlong(P[0], przod, gora) * KAT(opad + trz, trz, kiwa + 0.06 * sin(2.4 * t + 2 * nr))
	x.glowa:ustaw(cf, sk, { Zuchwa = KAT(-0.62 * ryk, 0, 0) })
	x.cf, x.sk = cf, sk
	x.pysk = cf * V3(0, -0.2 * sk, -3.2 * sk)
	-- wąsy: dwa sznury złotych kostek od nosa, falują do tyłu
	local roj = self.roj
	local ZWAS = if GOL and t > SLUP then 3 else 4
	if sk > 0.6 then
		roj:grupa(cf.Position, cf.Rotation)
		for z = -1, 1, 2 do
			for j = 1, ZWAS do
				local u = j / ZWAS
				local p = cf * (V3(z * (1.05 + 0.95 * u + 0.25 * sin(5 * t - 3 * u + z)), 0.75 - 0.2 * u + 0.75 * u * sin(4.2 * t - 2.6 * u + nr), -3.5 + 3.3 * u * u) * sk)
				roj:kostka(p, (0.34 - 0.18 * u) * sk, if j == ZWAS then BARWY[nr][1] else 7)
			end
		end
	end
end

---------------------------------------------------------------- kręgi, z których wyrastają
function M:_kregi(t)
	local s = gladko(0.12, 0.50, t) * (1 - gladko(U1 + 0.25, U1 + 0.7, t))
	if s < 0.03 then return end
	for nr = 1, 2 do
		local c, b, z = Sploty["C" .. nr] + Y * 0.16, BARWY[nr], if nr == 1 then 1 else -1
		local obr = CFrame.lookAlong(c, Sploty.KI)
		Mix.pierscien(self.roj, 18, obr, 4.5 * s, 0.82 * s, function(_, j) return b[j % 3 + 1] end, { kat = 2, faza = 1.3 * z * t })
		self.roj:grupa(c, obr.Rotation)
		for j = 1, 6 do -- iskry wirujące w górę
			local v = (0.55 * t + los(j, nr)) % 1
			local a = z * (2.4 * t + j * 0.785)
			local ro = 4.4 - 1.8 * v
			self.roj:kostka(c + V3(cos(a) * ro, 0.4 + 7.5 * v, sin(a) * ro), 0.50 * s * sin(pi * v ^ 0.6), b[j % 2 + 1])
		end
	end
end

---------------------------------------------------------------- (gol) słup z bramki, potem dwa strumienie z paszcz
function M:_slup(t)
	local e = t - SLUP
	if not GOL or e < 0 then return end
	local roj, kl = self.roj, self.kl
	local s = gladko(0, 0.12, e) * (1 - gladko(0.72, 1.06, e))
	if s > 0.03 then
		local H = 21 * wyjscie(udzial(0, 0.42, e), 3)
		roj:grupa(BRAMA.Position, BRAMA.Rotation)
		for nr = 1, 2 do -- dwie grube taśmy skręcone w słup
			local b = BARWY[nr]
			for i = 1, 20 do
				local v = ((i - 0.5) / 20 + 0.55 * e) % 1
				local a = nr * pi + 5.6 * v - 5.5 * e
				local ro = (4.6 - 1.4 * v + 1.8 * v * v) * s
				roj:kostka(BRAMA * V3(cos(a) * ro, 0.4 + H * v, -1.2 + sin(a) * ro * 0.8), 2.5 * s * (1 - 0.42 * v) * gladko(0, 0.05, v) * (1 - gladko(0.9, 1, v)), b[(i + 1) % 3 + 1])
			end
		end
		kl:grupa(BRAMA.Position, BRAMA.Rotation)
		for i = 1, 10 do -- złoty środek
			local v = ((i - 0.5) / 10 + 0.8 * e) % 1
			local bok = 3.0 * s * (1 - 0.5 * v) * gladko(0, 0.06, v) * (1 - gladko(0.86, 1, v))
			if bok > 0.05 then kl:kostka(BRAMA * V3(0.3 * sin(9 * v), 0.5 + H * 0.92 * v, -1.2), V3(bok, bok * 1.25, bok), if i % 2 == 0 then 8 else 7) end
		end
	end
	-- kręgi zieleni i czerwieni rozchodzą się po murawie
	local z = wyjscie(udzial(0.05, 0.9, e), 3) * (1 - gladko(ZNIKA - 0.3, ZNIKA + 0.2, t))
	if z > 0.03 then
		local c = BRAMA * V3(0, 0.18, 1.2)
		for j = 1, 18 do
			local a = pi * (j - 0.5) / 18 -- połówki przed bramką: zielona z lewej, czerwona z prawej
			local ro = (if j % 2 == 0 then 11.6 else 9.2) * z + 0.25 * sin(4 * t + j)
			kl:grupa(c, BRAMA.Rotation)
			local bok = 0.95 * (0.75 + 0.35 * los(j, 3)) * z
			kl:kostka(BRAMA * V3(-cos(a) * ro * 1.12, 0.16, 1.0 + sin(a) * ro * 0.62), V3(bok, 0.34, bok), if j <= 9 then 1 + j % 3 else 4 + j % 3)
		end
	end
	-- strumienie: smoki zieją na krzyż w środek bramki
	local q = gladko(ZIEJE0, ZIEJE0 + 0.16, t) * (1 - gladko(ZIEJE1 - 0.35, ZIEJE1, t))
	if q > 0.03 then
		local dol = BRAMA * V3(0, 2.6, -0.8)
		for nr, x in self.smok do
			if x.cf then
				local b, od = BARWY[nr], x.pysk
				local d = dol - od
				roj:grupa(od, CFrame.lookAlong(ZERO, d.Unit))
				for i = 1, 16 do
					local v = ((i - 0.5) / 16 + 1.9 * t) % 1
					local a = 2.4 * i + 5 * t
					local sz = 0.25 + 0.75 * v
					local pr = d.Unit:Cross(Y).Unit
					roj:kostka(od + d * (v * q) + (pr * cos(a) + d.Unit:Cross(pr) * sin(a)) * (0.55 * sz), (0.75 + 1.25 * sz) * q * gladko(0, 0.05, v) * (1 - 0.5 * gladko(0.85, 1, v)), if i % 4 == 0 then 8 else b[1 + i % 2])
				end
			end
		end
		roj:grupa(dol, BRAMA.Rotation)
		for i = 1, 8 do -- w środku bramki strumienie mieszają się i tryskają na boki
			local v = (1.5 * t + los(i, 4)) % 1
			local a = los(i, 5) * TAU
			roj:kostka(dol + BRAMA:VectorToWorldSpace(V3(cos(a) * 6.5 * v, -1.6 + 5.0 * v * (1.2 - v) * (0.6 + los(i, 6)), 0.6 + 4.5 * v * abs(sin(a)))), 0.95 * q * (1 - v) * gladko(0, 0.1, v), if cos(a) < 0 then 1 + i % 2 else 4 + i % 2)
		end
	end
end

---------------------------------------------------------------- reszta
local UDERZENIA = { -- chwila, miejsce (scena), oś, promień, kostek, dokąd lecą
	{ U1, B0, F + Y * 0.45, 3.2, 12, F * 4 + Y * 2 },
	{ KON, PK, BZ + Y * 0.25, 6.0, 14, BZ * 2.6 + Y * 2 },
	{ PCHA, PK, BZ + Y * 0.2, 5.5, 14, if GOL then BZ * -3 + Y else BZ * 2 + Y * 2 },
}
function M:_naMiejscu(t)
	local roj = self.roj
	self:_smok(1, t)
	self:_smok(2, t)
	self:_kregi(t)
	self:_slup(t)
	for nr = 1, 2 do -- wyskakują spod murawy
		local e = t - Sploty.WSTAJE - 0.22 - 0.10 * (nr - 1)
		if e > 0 and e < 0.8 then Mix.wybuch(roj, 9, Sploty["C" .. nr] + Y * 0.4, e, { zas = 4, zyc = 0.6, bok = 0.62, spad = 5, kier = Y * 4, ziarno = nr, ton = { BARWY[nr][1], BARWY[nr][2], 7 } }) end
	end
	if t > U1 + 0.05 and t < KON + 0.2 then -- dwubarwny warkocz iskier za piłką
		local q = Sploty.gdzie(min(t, KON))
		for i = 1, 14 do
			local v = (i - 0.5) / 14
			local qq = q - 0.8 - 7.5 * v
			if qq > 0 then
				local nr = i % 2 + 1
				local a = nr * pi + 9 * v - 13 * t
				local kk = Sploty.kier(qq)
				local p = Sploty.os(qq) + (V3(-kk.Z, 0, kk.X) * cos(a) + Y * sin(a)) * (0.45 + 0.75 * v)
				roj:grupa(p)
				roj:kostka(p, 0.70 * (1 - v) * (1 - gladko(KON - 0.1, KON + 0.2, t)), if v < 0.2 then 7 else BARWY[nr][1 + i % 3])
			end
		end
	end
	local pk = L.P(PK)
	for i, s in PCHNIECIA do Mix.wybuch(roj, 14, pk + Y * 0.3, t - s, { zas = 4.4, zyc = 0.8, bok = 0.48, spad = 6, kier = -Sploty.KK * 1.6 + Y * 1.8, ziarno = 50 + i, ton = { 2, 5, 7, 1, 4 } }) end
	if t > KON + 0.2 and t < PEK then -- iskry spod nosów
		for i = 1, 14 do
			local v = (1.7 * t + los(i, 7)) % 1
			local nr = i % 2 + 1
			local p = pk - Sploty.KK * (0.6 + 4.5 * v) + V3(-Sploty.KK.Z, 0, Sploty.KK.X) * ((if nr == 1 then -1 else 1) * (1.3 + 2.2 * v)) + Y * (1.4 * sin(5 * i) + 2.4 * v * (1 - v) * 2)
			roj:grupa(p)
			roj:kostka(p, 0.46 * (1 - v) * gladko(0, 0.15, v), if i % 5 == 0 then 7 else BARWY[nr][1 + i % 2])
		end
	end
	if GOL then
		local e = t - SLUP
		Mix.wybuch(roj, 8, BRAMA * V3(0, 3.6, 1.0), e, { zas = 9, zyc = 0.8, bok = 0.8, spad = 6, kier = BZ * 6 + Y * 3, ziarno = 31, ton = { 1, 4, 2, 5, 7 } })
	else -- zderzenie nosami: gwiazdki i dwa kłęby, z których wychodzą małe smoczki
		Mix.wybuch(roj, 14, pk - Sploty.KK * 6 + Y * 2.5, t - PCHA - 0.20, { zas = 3.4, zyc = 0.7, bok = 0.5, spad = 4, kier = Y * 3, ziarno = 41, ton = { 7, 8, 7, 1, 4 } })
		for nr = 1, 2 do Mix.klab(self.kl, 12, Sploty.spadl() + Sploty.RC * (if nr == 1 then -3.5 else 3.5) + Y * 1.0, 1.6, (t - PCHA - 0.72) / 0.75, nr * 3, if nr == 1 then { 8, 1, 2 } else { 8, 4, 5 }) end
	end
	for nr, x in self.smok do -- znikają w iskrach
		local e = t - ZNIKA - 0.36 - 0.10 * (nr - 1)
		if e > 0 and e < 0.9 then
			local p = if GOL then (BRAMA * V3((if nr == 1 then -1 else 1) * 7, 13, 0)) else Sploty.spadl() + Sploty.RC * (if nr == 1 then -3.5 else 3.5) + Y * 2
			Mix.wybuch(roj, 18, p, e, { zas = if GOL then 6 else 2.6, zyc = 0.7, bok = if GOL then 0.8 else 0.45, spad = 2, kier = Y * 2, ziarno = 20 + nr, ton = { BARWY[nr][1], BARWY[nr][2], 7 } })
		end
	end
end
function M:ustaw(t, r)
	local d2 = t - TE
	local br, roj, kl = self.sc.bramka, self.roj, self.kl
	br:ustaw(HIT, if d2 >= 0 then klucze(UGI, t, 2) else 0, if d2 >= 0 then 0.26 * min(1, d2 * 12) * exp(-2.4 * d2) else 0, d2 * 15)
	br:swiec(if d2 >= 0 then 0.6 * gladko(0.1, 0.4, d2) * (1 - gladko(2.2, 3.0, d2)) else 0, TONY[7])
	roj:zacznij()
	kl:zacznij()
	L.naBoisku(function() self:_naMiejscu(t) end)
	for i, z in UDERZENIA do
		local e = t - z[1]
		if e > 0 and e < 1.1 then
			local x = e / 0.45
			if x < 1 then Mix.pierscien(roj, 14, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.66 * (1 - gladko(0.35, 1, x)), function(_, j) return if j <= 7 then 1 + j % 2 else 4 + j % 2 end, { kat = 3 }) end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4], zyc = 0.75, bok = 0.50, kier = z[6], ziarno = i, ton = { 1, 4, 7, 2, 5 } })
		end
	end
	if GOL and t > NIES0 and t < NIES1 + 0.3 then
		for i = 1, 14 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(p, 0.5 * (1 - i / 15), if i % 2 == 0 then 2 else 5)
			end
		end
	end
	roj:skoncz()
	kl:skoncz()
	-- światła: przy głowach, od strony kamery
	local kam = L.gdzieKamera()
	for nr, l in self.lampa do
		local x = self.smok[nr]
		local b = 0
		if x.cf then
			local z = x.cf.Position
			l.z.CFrame = CF(z + (kam - z).Unit * 7)
			b = 1.15 * gladko(0.6, 1.3, t) * (1 - gladko(ZNIKA, ZNIKA + 0.4, t)) * Sploty.skala(t)
			if GOL then b += 0.7 * gladko(0, 0.15, t - SLUP) * exp(-1.2 * max(0, t - SLUP)) end
		end
		l.l.Brightness = b
	end
end

function M:sila(t)
	local s = 0.32 * gladko(0.4, 1.4, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { 1.75, 0.45, 3 }, { U1, 0.5, 5 }, { KON, 0.5, 6 }, { SLUP + 0.05, 0.9, 1.6 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
