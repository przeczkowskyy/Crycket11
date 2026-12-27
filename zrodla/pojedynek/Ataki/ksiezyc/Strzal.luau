--!native
--!optimize 2
-- STRZAŁ „MOONFALL HOWL”: zza horyzontu wschodzi ogromny księżyc z klocków, kotek wyje do niego, a księżyc zaczyna drżeć i odrywa się od nieba.
-- Spada na bramkę OD TYŁU: wisi ogromny za obroną jak tło (nic nie zasłania) i ściąga do siebie płonącą piłkę. Przy każdym pchnięciu siada niżej,
-- wypuszcza krąg blasku i porywa z ziemi kamienie, a murawa pęka. Gol: podrywa się wysoko nad bramkę, chwila ciszy (zostaje tylko rosnący cień)
-- i spada za bramkę razem z napisem GOAL!: płyty murawy stają na sztorc, wali się fala pyłu i skał. Obrona: odbity kurczy się, przelatuje nad bokiem obrony,
-- odskakuje po trawie jak piłeczka i zawstydzony wraca na niebo.
-- Rzeźby: modele/skille/ksiezyc.py, kostki: Mix.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK i `odjazd` (StylObrony).
-- Księżyc, płyty, skały i pył liczą się od razu NA BOISKU (naBoisku), bo są większe niż droga strzału; miejsce na niebie zależy od gracza (M.miejsce).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local DaneK = require(script.Parent.DaneKsiezyca)
local DaneS = require(script.Parent.DaneGruzu)
local ODJAZD = require(script.Parent.StylObrony).odjazd or 0.6 -- 1: obrona jest wysoka, 0: niska
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 krem, 2 złoto, 3 pomarańcz, 4 ogień, 5 jasny błękit, 6 błękit, 7 lila, 8 ciemna lila
local TONY = { RGB(255, 240, 200), RGB(255, 204, 74), RGB(255, 146, 34), RGB(236, 84, 26), RGB(176, 206, 255), RGB(104, 140, 250), RGB(176, 146, 240), RGB(104, 84, 170) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local WSCHOD, WYCIE, DRZY, ZRYW = 0.50, 1.95, 2.14, 2.88 -- księżyc wschodzi, kotek wyje, księżyc drży, odrywa się od nieba
local SZCZYT, SPADA, UPADEK = TE + 0.02, TE + 0.10, TE + 0.36 -- (gol) najwyżej, rusza w dół, uderza w ziemię (razem z napisem)
local ODLOT = 13.95 -- (gol) księżyc wraca na niebo
local SPADL = 0.96 -- (obrona) tyle po odbiciu pierwszy raz uderza w trawę
-- tak daleko za linią bramki wisi: przed nim mieści się każda obrona (z posągiem Lucky Fortress za płotem) i bramy następnej krainy (21 za bramką).
-- Zmierzone we wszystkich krainach: bliżej wchodziłby w te bramy, dalej w trybuny następnego boiska.
local GLAB = 60
local RB, RL = 28, 14.5 -- promień za obroną i po upadku
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }

---------------------------------------------------------------- tor piłki: nisko i prosto, jak meteor
local DROGA = { { U1, 0 }, { U1 + 0.16, 0.14 }, { 3.70, 0.36 }, { 4.30, 0.62 }, { 4.72, 0.82 }, { KON, 1 } }
local WYS = { { U1, B0.Y }, { U1 + 0.22, 2.3 }, { 3.80, 3.1 }, { 4.50, 3.3 }, { KON, PK.Y } }
local function lot(t)
	local x = klucze(DROGA, t, 2)
	return V3(mix(B0.X, PK.X, x), klucze(WYS, t, 2), mix(B0.Z, PK.Z, x))
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami; druga wartość: chwile odbić
	for _ = 1, 5 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
local UGI = { { TE, 0 }, { TE + 0.10, 1.65 }, { TE + 0.26, 2.1 }, { UPADEK, 1.2 }, { UPADEK + 0.06, -0.7 }, { UPADEK + 0.3, 0.5 }, { UPADEK + 0.6, -0.15 }, { UPADEK + 1.0, 0 } } -- siatka: piłka, potem podmuch upadku od tyłu
local NIES0, NIES1 = 13.95, WRACA
local function zryw(t)
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- przy wyciu unosi się z murawy razem z kamieniami
		return V3(B0.X, mix(RP, B0.Y, gladko(WYCIE, ZRYW, t)) + 0.75 * gladko(WYCIE, WYCIE + 0.5, t) * (1 - gladko(ZRYW, U1 - 0.02, t)) + 0.05 * sin(31 * t) * gladko(DRZY, DRZY + 0.3, t) * (1 - gladko(ZRYW, U1, t)), B0.Z)
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.5 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = max(0, klucze(UGI, min(tt, TE + 0.26), 2))
		local z = HIT.Z + RP - w + 2.2 * wyjscie(udzial(0.26, 1.5, q), 2)
		local pod = max(0, tt - UPADEK) -- upadek księżyca podrzuca piłkę
		local y = if pod > 0 then skoki(RP, 9.5, 24, RP, pod, 0.45) else skoki(HIT.Y, 0, 60, RP, max(0, q - 0.12), 0)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), y, z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { WYCIE, 0 }, { U1, 1.2 }, { KON, 13 }, { PEK, 13.8 }, { 10.8, 14.2 }, { PCHA, 14.5 }, { TE, 22 }, { TE + 0.25, 24 }, { TE + 1.4, 23 }, { TE + 2.3, 7 * pi }, { NIES0, 7 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { WYCIE, 0 }, { U1, 1.2 }, { KON, 13 }, { PEK, 13.8 }, { 10.8, 14.2 }, { PCHA, 14.5 }, { Czas.LAP, 17.5 }, { Czas.RZUT, 17.5 }, { WRACA, 22.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
-- do Czas.BOJ obie wersje są takie same: wynik może się zmienić w trakcie siłowania („TAP TAP TAP!!!”)
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { WYCIE, 0.10 }, { WYCIE + 0.26, 0.08 }, { ZRYW, 0.26 }, { U1, 0.10 }, { KON, 0.60 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.13 }) end
for _, w in if GOL then { { PCHA, 0.40 }, { TE + 0.03, 0.14 }, { UPADEK, 0.95 }, { UPADEK + 0.16, 0.50 } } else { { PCHA, 0.24 }, { PCHA + SPADL, 0.16 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- miejsce na boisku i kamera
local GR, KI, DR = U.O * POZIOM, F, 24 -- gracz, kierunek strzału, droga do obrony
local NI = V3(-F.Z, 0, F.X) -- w prawo od kierunku strzału
function M.miejsce(G, kier)
	GR, KI, DR, NI = G, kier, ((PK - G) * POZIOM).Magnitude, V3(-kier.Z, 0, kier.X)
end
local PION = 2.7 -- wysokość kamery w zapowiedzi: nisko przy murawie, więc kotek stoi na tle księżyca
local function wstep() -- kamera zapowiedzi: niemal za plecami kotka
	local p = GR - KI * 19.0 - NI * 3.6 + Y * PION
	local a, b = rad(6), rad(9.5) -- w lewo, w górę
	return p, (KI * cos(a) - NI * sin(a)) * cos(b) + Y * sin(b)
end
function M.ujecie(t, cf, pil, pol)
	local a = gladko(0.45, 1.50, t) * (1 - gladko(ZRYW - 0.05, U1 + 0.50, t))
	local bok = gladko(ZRYW - 0.10, U1 + 0.08, t) * (1 - gladko(3.62, 4.10, t)) -- przy kopnięciu kamera odjeżdża w lewo: piłka nie chowa się za kotkiem
	local b = gladko(U1 + 0.15, U1 + 0.8, t) * (1 - gladko(4.45, KON + 0.25, t)) -- lot: niżej i dalej, nad piłką mieści się księżyc
	local c = if GOL then gladko(PCHA - 0.1, UPADEK - 0.05, t) * (1 - gladko(14.0, 15.2, t)) else gladko(PCHA + 0.1, PCHA + 0.8, t) * (1 - gladko(13.6, 14.8, t)) * 0.6
	local d = gladko(KON - 0.2, KON + 0.5, t) * (1 - gladko(PEK - 0.4, PEK + 0.45, t))
	if max(a, b, c, d, bok) < 1e-3 then return cf end
	local p, look = cf.Position, cf.LookVector
	local tyl = -(look * POZIOM).Unit
	local cel = p + look * 20
	p += tyl * (5.5 * b + 7.5 * c) - Y * (3.6 * b) + Y * (0.4 * c)
	cel += Y * (2.6 * b + 4.4 * c + (0.9 + 0.9 * ODJAZD) * d)
	if d > 0 then -- siłowanie nigdy z bliska: księżyc wygląda zza każdej obrony, także wysokiej
		local za = max(0, 21 + 4.5 * ODJAZD - ((PK - p) * POZIOM).Magnitude) * d
		p, cel = p + tyl * za, cel + tyl * za
	end
	if a > 0 then
		local q, kier = wstep()
		p = p:Lerp(q, a)
		cel = p + (cel - p).Unit:Lerp(kier, a).Unit * 20
	end
	p, cel = p - NI * (7.5 * bok), cel - NI * (2.5 * bok)
	local s = gladko(U1 + 0.02, U1 + 0.30, t) * (1 - gladko(4.5, KON + 0.1, t))
	if s > 0 then -- piłka zostaje w kadrze: kamera jej nie dogania, nie chowa jej pod dolny brzeg ani pod planszę bramkarza
		tyl = -((cel - p) * POZIOM).Unit
		local za = 15 + tyl:Dot(pil - p)
		za = 0.5 * (za + sqrt(za * za + 1)) * s
		p, cel = p + tyl * za, cel + tyl * za
	end
	local w = CFrame.lookAt(p, cel)
	if s > 0 then
		local q = w:PointToObjectSpace(pil)
		local gleb = pol * max(1, -q.Z)
		local a1, a2 = q.X / gleb + mix(-0.10, 0.08, gladko(3.3, 3.7, t)), -0.52 - q.X / gleb
		local o = (0.5 * (a1 + sqrt(a1 * a1 + 0.004)) - 0.5 * (a2 + sqrt(a2 * a2 + 0.004))) * s
		local minal = gladko(-2, 3, (p - GR):Dot(KI)) -- obok kotka tylko obrót (kotek nie wjeżdża przed piłkę), za kotkiem przesunięcie (bramka nie ucieka z kadru)
		w = w * CF(o * minal * gleb, 0, 0) * KAT(0, -math.atan(o * (1 - minal) * pol), 0)
		q = w:PointToObjectSpace(pil)
		local dol = -rad(13.5) - math.atan2(q.Y, max(1, -q.Z))
		dol = 0.5 * (dol + sqrt(dol * dol + 0.002))
		w *= KAT(-dol * s, 0, 0)
	end
	return w
end

---------------------------------------------------------------- gdzie jest księżyc: środek na boisku, promień, obrót wokół pionu, czy widać pęknięcia
local LAND = BRAMA * V3(0, 0, -25) * POZIOM -- za każdą obroną
local function ekran() -- w prawo i w głąb ekranu przy bramce
	local fw = ((PK - L.gdzieKamera()) * POZIOM).Unit
	return fw:Cross(Y), fw
end
local function siada(t) -- 0–1: jak nisko już zszedł w siłowaniu
	local x = 0
	for _, s in PCHNIECIA do x += gladko(s - 0.12, s + 0.10, t) / 3 end
	return x
end
local function gdzie(t)
	local daleko = DR + 24
	local RS = 0.205 * (daleko + 19)
	local niebo = GR + KI * daleko + NI * (0.10 * daleko + 0.6) + Y * (0.265 * (daleko + 19) + PION)
	if t < U1 then
		local x = udzial(WSCHOD, WSCHOD + 1.05, t)
		local y = -2.2 * RS * (1 - wyjscie(x, 3)) -- wschodzi zza horyzontu
		local dr = gladko(DRZY, DRZY + 0.5, t) * (1 - gladko(ZRYW - 0.10, ZRYW - 0.03, t)) -- drży, na mgnienie nieruchomieje …
		y -= 0.16 * RS * (gladko(ZRYW - 0.02, ZRYW + 0.07, t) - 0.25 * gladko(ZRYW + 0.07, ZRYW + 0.18, t)) -- … i obrywa się
		return niebo + Y * y + NI * (0.022 * RS * dr * sin(61 * t)) + Y * (0.018 * RS * dr * sin(47 * t + 1)), RS
	end
	local prawo, fw = ekran()
	if t <= PCHA then -- zawsze ZA obroną: w głębi za piłką, trochę w lewo, bo z prawej stoi plansza bramkarza
		local kam = L.gdzieKamera()
		local os = ((L.P(if t < KON then lot(t) else PK) - kam) * POZIOM).Unit
		local gl = max(20, ((BRAMA.Position - kam) * POZIOM):Dot(os)) + GLAB
		local w = gladko(U1, 4.05, t)
		local zr, si = zryw(t), siada(t)
		local e = max(0, t - KON)
		local wys = mix(0.14, 0.28, gladko(3.8, 4.55, t)) -- wysokość na ekranie (tangens kąta nad poziomem); w locie niżej, bo kamera patrzy wtedy pod piłkę
		wys += 0.030 * exp(-5 * e) * sin(11 * e) + 0.022 * zr - 0.10 * si + 0.006 * sin(2.6 * t) * gladko(0.3, 0.8, e)
		local c = kam * POZIOM + os * gl + os:Cross(Y) * (gl * (-0.035)) + Y * (kam.Y + wys * gl)
		c += prawo * (0.14 * zr * sin(37 * t)) + Y * (0.11 * zr * sin(43 * t))
		if GOL then c += Y * (10 * gladko(PEK + 0.02, PCHA - 0.10, t)) end -- podrywa się do upadku
		return (niebo - Y * (0.12 * RS)):Lerp(c, w), mix(RS, RB, w)
	end
	local e = t - PCHA
	local styk = gdzie(PCHA)
	if GOL then
		local land = LAND + prawo * 1.0 + Y * (RL * 0.70)
		if t < UPADEK then
			local x = udzial(PCHA, SZCZYT, t)
			local gora = land + Y * 36
			local q = V3(mix(styk.X, gora.X, x), mix(styk.Y, gora.Y, 1 - (1 - x) ^ 1.7), mix(styk.Z, gora.Z, x)) -- wybija się wysoko nad bramkę …
			return q:Lerp(land, udzial(SPADA, UPADEK, t) ^ 2.4), mix(RB, RL, x) -- … i spada
		end
		local q = t - UPADEK
		local lift = udzial(ODLOT, 15.3, t)
		return land - Y * (1.5 * wyjscie(udzial(0, 0.16, q), 2) + 0.35 * exp(-5 * q) * sin(30 * q)) + Y * (34 * lift ^ 2.2), RL * (1 - 0.75 * gladko(0.2, 1, lift))
	end
	-- odbity: kurczy się, przelatuje lewą górą kadru nad bokiem obrony i spada na trawę przed nią, po lewej. Odbija się tam jak piłeczka i na końcu wraca na niebo.
	-- trawy dotyka w chwilach stuków z nagrania: 0,96, 1,53 i 1,88 s po odbiciu
	local r = mix(RB, 1.15, wyjscie(udzial(0, 0.85, e), 2)) * (1 - 0.3 * gladko(2.6, 3.4, e))
	local kam = L.gdzieKamera()
	local od, bok = (styk - kam):Dot(fw), (styk - kam):Dot(prawo)
	local gl = mix(od, ((PK - kam) * POZIOM):Dot(fw) - 5, gladko(0.15, SPADL, e))
	local ek = if workspace.CurrentCamera then workspace.CurrentCamera.ViewportSize else V3(16, 9)
	local pol = 0.394 * ek.X / max(1, ek.Y) -- połowa szerokości kadru: na każdym telefonie i tablecie skacze przy lewym brzegu, z dala od bramkarza
	local w = mix(bok / od, -0.72 * pol, wyjscie(udzial(0, 0.45, e), 2)) - 0.07 * pol * wyjscie(udzial(SPADL, 2.1, e), 2) - 0.28 * pol * gladko(1.95, 3.1, e)
	local y = if e < SPADL then mix(styk.Y, 1.15 * 0.97, e / SPADL) + 30 * e * (SPADL - e) else skoki(0, 6.9, 24, 0, e - SPADL, 0.60) + r * 0.97
	return kam * POZIOM + fw * gl + prawo * (w * gl) + Y * (y + 24 * udzial(1.95, 3.5, e) ^ 2), r * (1 - gladko(3.0, 3.5, e))
end
M.gdzie = gdzie

---------------------------------------------------------------- budowa
local NPL, NSK, NPY = 16, 16, 10
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	local function bryla(dane, n)
		local m = Mix.czesc(dane, n):Clone()
		m.Name, m.Transparency, m.Parent = n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.ks, s.blask, s.pek = bryla(DaneK, "Ksiezyc"), bryla(DaneK, "Blask"), bryla(DaneK, "Pekniecia")
	s.plyty, s.skaly, s.pyl = {}, {}, {}
	for i = 1, NPL do s.plyty[i] = bryla(DaneS, "Plyta" .. (i - 1) % 3 + 1) end
	for i = 1, NSK do s.skaly[i] = bryla(DaneS, "Skala" .. (i - 1) % 3 + 1) end
	for i = 1, NPY do s.pyl[i] = bryla(DaneS, "Pyl" .. (i - 1) % 3 + 1) end
	do -- cień na murawie: ciemna plama ze schodkowym brzegiem
		local ciemny = L.E(RGB(12, 12, 34))
		local m = L.plaskorzezba(24, 1, function(x, y) return if x * x + y * y < 0.96 then ciemny else nil, 0 end, { lezy = true, tyl = 0 })
		m.Name, m.Transparency, m.Parent = "CienKsiezyca", 1, dom
		s.cien = { m = m, b = m.Size, wl = false }
	end
	s.roj = Mix.roj(dom, 100, TONY, { obr = OS })
	s.kl = Mix.roj(dom, 56, TONY, { obr = OS })
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.gw = Mix.roj(dom, 9, { TONY[1], TONY[2], TONY[5] }, { wzor = "krzyz" })
	s.lampaZ, s.blaskK = L.zaczep(sc.kotwica), {}
	local l = Instance.new("PointLight") -- ogień przy piłce
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 190, 110), 20, 0, false, s.lampaZ
	s.lampa = l
	for i = 1, 2 do -- blask księżyca: świeci na jego twarz od strony kamery (to zwykłe klocki, nocą byłyby szare)
		local k = l:Clone()
		k.Color, k.Range, k.Parent = RGB(255, 236, 200), 60, L.zaczep(sc.kotwica)
		s.blaskK[i] = k
	end
	return s
end
function M:_poloz(k, skala, cf) -- skala: liczba albo Vector3; nil chowa; cf na boisku
	local jest = skala ~= nil and (if type(skala) == "number" then skala else skala.X) > 0.02
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	L.stan(k.m, cf)
end
function M:schowaj()
	for _, r in { self.roj, self.kl, self.gw } do r:schowaj() end
	for _, g in { self.plyty, self.skaly, self.pyl, { self.ks, self.blask, self.pek, self.cien } } do for _, k in g do self:_poloz(k) end end
	self.lampa.Brightness = 0
	for _, l in self.blaskK do l.Brightness = 0 end
end

---------------------------------------------------------------- księżyc, jego cień i ogień
function M:_ksiezyc(t)
	local konc = if GOL then 15.3 else PCHA + 3.5
	if t < WSCHOD or t > konc then
		for _, k in { self.ks, self.blask, self.pek, self.cien } do self:_poloz(k) end
		self.c = nil
		return
	end
	local c, r = gdzie(t)
	self.c, self.r = c, r
	local kam = L.gdzieKamera()
	local doK = ((kam - c) * POZIOM).Unit
	local obrot = 0.10 * sin(0.9 * t) + 0.10 * zryw(t) -- przodem do kamery: ścianki kostek stoją równo z ekranem i tarcza jest gładka
	local toczy = 0
	if t > PCHA then
		if GOL then obrot += pi * udzial(PCHA, UPADEK, t) else toczy = 6.5 * wyjscie(udzial(0, 2.0, t - PCHA), 2) end
	end
	local cf = CF(c) * CFrame.lookAlong(ZERO, doK) * KAT(0, 0, 0.06 * sin(0.9 * t) - toczy) * KAT(0, -obrot, 0)
	self.cf = cf
	self:_poloz(self.ks, r, cf)
	self:_poloz(self.blask, r, cf)
	-- pęknięcia: po upadku (gol) albo po odbiciu (obrona)
	local p = if t > PCHA then gladko(0, 0.12, t - (if GOL then UPADEK else PCHA)) else 0
	self:_poloz(self.pek, if p > 0.05 then r * mix(0.93, 1, p) else nil, cf)
	-- cień
	local k = 0
	if t > U1 + 0.1 then
		k = gladko(U1 + 0.1, 4.2, t) * math.clamp(1.25 - (c.Y - r) / 34, 0.25, 1)
		if not GOL then k *= 1 - gladko(PCHA + 1.8, PCHA + 2.7, t) else k *= 1 - gladko(ODLOT, ODLOT + 0.8, t) end
	end
	local sr = c -- cień: w siłowaniu wypełza zza bramki na boisko
	if t > U1 then
		local s0 = if t <= PCHA then c else gdzie(PCHA)
		sr = s0 + (PK - s0) * POZIOM * (0.63 * gladko(4.4, KON, t) + 0.085 * siada(t))
		if t > PCHA then sr = sr:Lerp(if GOL then LAND + BZ * 7.5 else c, gladko(PCHA, if GOL then SZCZYT else PCHA + 0.4, t)) end
	end
	if GOL and t > PCHA then k = mix(k, 1.32, gladko(PCHA + 0.1, UPADEK, t)) * (1 - gladko(ODLOT, ODLOT + 0.8, t)) end
	local w = min(r, 19.5) * 0.98 * k
	self:_poloz(self.cien, if w > 0.1 then V3(w, 1, w) else nil, CF(sr.X, 0.045, sr.Z) * BRAMA.Rotation)
end
function M:_ogien(t) -- języki ognia ciągną się za spadającym księżycem
	if not self.c then return end
	local s = gladko(U1 + 0.5, 4.3, t) * (1 - 0.45 * gladko(KON, KON + 0.5, t) + 0.45 * zryw(t)) * (1 - gladko(PCHA - 0.3, PCHA, t))
	if GOL then s = max(s, gladko(SPADA - 0.03, SPADA + 0.08, t) * (1 - gladko(UPADEK, UPADEK + 0.10, t))) end
	if s < 0.05 then return end
	local v = -Y -- spada, więc języki strzelają w górę zza jego brzegu
	local c, r, roj = self.c, self.r, self.roj
	local u = BX:Cross(v).Unit
	local w = v:Cross(u)
	roj:grupa(c, CFrame.lookAlong(ZERO, ((L.gdzieKamera() - c) * POZIOM).Unit))
	local doK = (L.gdzieKamera() - c).Unit
	for i = 1, 36 do
		local a, b = los(i, 1.3), los(i, 5.1)
		local x = (1.9 * t + i / 36 * 3 + a) % 1
		local f = i * 2.39996
		local ro = r * (0.98 - 0.30 * x * b) -- wieniec na obwodzie
		local p = c + (u * cos(f) + w * sin(f)) * ro - v * (r * (0.10 + (0.9 + 0.7 * b) * x))
		if p.Y > 0.4 then roj:kostka(p, r * 0.22 * (0.6 + 0.7 * a) * gladko(0, 0.12, x) * (1 - x) ^ 0.8 * s * (1 - gladko(0.25, 0.5, (p - c):Dot(doK) / r)), if x < 0.22 then 2 elseif x < 0.6 then 3 else 4) end
	end
end

---------------------------------------------------------------- 1. ZAPOWIEDŹ: krąg na murawie, wycie, unoszące się kamienie
function M:_wstep(t)
	if t > U1 + 0.7 then return end
	local kl, roj, gw = self.kl, self.roj, self.gw
	-- krąg z klocków dookoła kotka
	local w = sprezyscie(udzial(0.95, 1.40, t)) * (1 - gladko(U1, U1 + 0.36, t))
	if w > 0.03 then
		local puls = 0
		for i = 0, 2 do
			local e = t - WYCIE - 0.24 * i
			if e > 0 then puls = max(puls, exp(-7 * e)) end
		end
		Mix.pierscien(kl, 30, CF(GR + Y * 0.22) * CFrame.lookAlong(ZERO, KI), 4.3 * mix(0.4, 1, w) + 0.5 * puls + 3 * gladko(U1, U1 + 0.36, t), V3(0.92, 0.5 + 0.7 * puls, 0.92) * w, function(x) return if x < 0.25 or x > 0.8 then 5 elseif x < 0.55 then 6 else 7 end, { faza = 0.10 * t, kat = 2.6 })
	end
	-- wycie: kręgi lecą z pyska do księżyca i rosną po drodze
	local pysk = self.pysk
	if pysk and self.c then
		for i = 0, 2 do
			local x = (t - WYCIE - 0.03 - 0.24 * i) / 0.62
			if x > 0 and x < 1 then
				local p = pysk:Lerp(self.c, x ^ 1.25 * 0.92)
				local d = (self.c - pysk).Magnitude
				Mix.pierscien(roj, 18, CFrame.lookAlong(p, self.c - pysk) * KAT(pi / 2, 0, 0), mix(0.9, 0.085 * d, x), mix(0.34, 0.017 * d, x) * min(1, x * 8) * (1 - gladko(0.72, 1, x)), if i == 1 then 1 else 5, { kat = 3 })
			end
		end
	end
	-- gwiazdy na niebie dookoła księżyca
	local s = gladko(WSCHOD, WSCHOD + 0.8, t) * (1 - gladko(U1, U1 + 0.5, t))
	if s > 0 and self.c then
		local daleko = DR + 40
		gw:grupa(GR, CFrame.lookAlong(ZERO, -KI))
		for i = 1, 9 do
			local a = mix(-0.46, 0.62, (i - 0.5) / 9) + 0.05 * los(i, 1)
			local h = 0.40 + 0.30 * los(i, 2)
			gw:kostka(GR + (KI * cos(a) + NI * sin(a)) * daleko + Y * (h * daleko), 0.028 * daleko * (0.6 + 0.7 * los(i, 3)) * s * (0.85 + 0.2 * sin(3 * t + 2 * i)), if i % 4 == 0 then 3 else 1 + i % 2)
		end
	end
end

---------------------------------------------------------------- skały: przy kotku, dookoła księżyca i po upadku
function M:_skaly(t)
	for i, k in self.skaly do
		local a, b, g = los(i, 11), los(i, 17), los(i, 23)
		local krec = KAT(a * 6 + (1.0 + b) * t, b * 6 + 0.8 * t, g * 6)
		local p, w = nil, 0
		if GOL and t > UPADEK - 0.02 then
			local e = max(0, t - UPADEK)
			local f = i * 2.39996
			local prawo, fw = ekran()
			-- wylatują z krateru wysoko, zawisają i dopiero potem opadają
			local ro = RL * 0.8 + (5 + 13 * a) * wyjscie(udzial(0, 1.5, e), 3)
			local vy, gg = 17 + 13 * b, 15 + 6 * g
			local y = vy * e - gg / 2 * e * e
			local q = LAND + prawo * (cos(f) * ro * 1.25) - fw * (abs(sin(f)) * ro * 0.45 - 4)
			local spad = (vy + sqrt(vy * vy)) / gg
			w = (1.1 + 1.2 * b) * min(1, e * 14)
			if e > spad then
				y = w * 0.3
				krec = KAT(a * 6, b * 6, 0)
			end
			w *= 1 - gladko(ODLOT - 0.2, ODLOT + 0.6, t)
			p = V3(q.X, max(y, 0.2), q.Z)
		elseif i <= 8 then -- odłamki, które oderwały się od księżyca: lecą dookoła niego
			if self.c and t > DRZY and t < PCHA + 0.4 then
				local s = gladko(DRZY + 0.07 * i, DRZY + 0.3 + 0.07 * i, t) * (1 - gladko(PCHA, PCHA + 0.4, t))
				local f = i / 8 * TAU + 0.35 * t
				local kam = CFrame.lookAlong(self.c, ((L.gdzieKamera() - self.c) * POZIOM).Unit)
				p = kam * (V3(cos(f) * (1.22 + 0.24 * a), sin(f) * (1.10 + 0.20 * b) + 0.1, -0.2 - 0.3 * g) * self.r)
				if p.Y < 0.6 then p = V3(p.X, 0.6, p.Z) end
				w = self.r * (0.085 + 0.075 * g) * s
			end
		else -- kamienie z murawy unoszą się przy wyciu, po kopnięciu lecą za piłką i spadają
			local e = t - WYCIE - 0.05 * (i - 8)
			if e > 0 and t < U1 + 0.8 then
				local f = mix(-2.1, 2.1, (i - 8.5) / 8) -- nie między kamerą a kotkiem
				local ro = 5.2 + 1.8 * a
				local h = (1.0 + 2.6 * b) * wyjscie(udzial(0, 0.9, e), 2) + 0.12 * sin(5 * t + i)
				local q = max(0, t - U1)
				p = GR + (KI * cos(f) + NI * sin(f)) * ro + KI * (12 * q) + Y * max(0.2, h + 3 * q - 11 * q * q)
				w = (0.55 + 0.55 * g) * min(1, e * 7) * (1 - gladko(0.35, 0.8, q))
			elseif t > KON and t < PCHA and self.c then -- siłowanie: za bramką ziemia pęka i kamienie lecą w górę do księżyca
				local nr = (i - 9) % 4 -- 0 od uderzenia, 1–3 z kolejnymi pchnięciami
				local x = (t - (if nr == 0 then KON + 0.05 else PCHNIECIA[nr] - 0.05) - 0.10 * ((i - 9) // 4)) / 1.25
				if x > 0 and x < 1 then
					local prawo, fw = ekran()
					local str = if i <= 12 then -1 else 1
					local od = BRAMA.Position * POZIOM + fw * 14 + prawo * (str * (7 + 5 * a) - 3)
					p = od:Lerp(self.c + prawo * (str * 0.45 * self.r) - fw * (self.r * 0.95), x ^ 1.7) + prawo * (str * 6 * x * (1 - x) * 2)
					w = (1.6 + 1.0 * g) * min(1, x * 8) * (1 - gladko(0.80, 1, x))
				end
			end
		end
		self:_poloz(k, if p then w else nil, if p then CF(p) * krec else nil)
	end
end

---------------------------------------------------------------- płyty murawy: w siłowaniu pękają falami, po upadku stają wieńcem
function M:_plyty(t)
	local prawo, fw = ekran()
	for i, k in self.plyty do
		local a, b = los(i, 31), los(i, 37)
		local w, cf = nil, nil
		if GOL and t > UPADEK then
			local e = t - UPADEK
			-- wieniec przed bramką i po bokach: bliżej krateru płyty stoją stromiej
			local rzad = i % 2
			local kat = mix(-1.32, 1.32, ((i - 1) // 2 + 0.5 * rzad + 0.25) / (NPL / 2)) -- 0: prosto do kamery
			local ro = (if rzad == 0 then 12.5 else 16.2) + 1.4 * a
			local sx = 1.24
			local kier = (prawo * (sin(kat) * sx) - fw * cos(kat)).Unit
			local p = LAND + prawo * (sin(kat) * ro * sx) - fw * (cos(kat) * ro)
			local op = 0.035 * (ro - 12)
			local x = sprezyscie(udzial(op, op + 0.30, e)) * (1 - gladko(ODLOT, ODLOT + 0.9, t))
			local srodek = 1 - gladko(0.25, 0.55, abs(kat)) * 1 -- przed światłem bramki leżą nisko, żeby było widać piłkę
			local stoi = mix(if rzad == 0 then 30 else 17, 7, srodek) + 8 * b
			local wys = mix(if rzad == 0 then 1.5 else 0.7, 0.35, srodek) + 1.6 * exp(-5 * max(0, e - op)) * sin(min(pi, 9 * max(0, e - op)))
			w = (1.05 + 0.45 * b) * min(1, x * 3)
			cf = CF(p + Y * (mix(-1.4, wys, x))) * CFrame.lookAlong(ZERO, kier) * KAT(rad(stoi) * x, 0, rad(10 * (a - 0.5))) * KAT(0, 6 * a, 0)
			if x < 0.02 then w = nil end
		elseif t > KON and t < PCHA + 0.7 then
			local nr = (i - 1) % 4 -- 0 od uderzenia, 1–3 z kolejnymi pchnięciami
			local od = if nr == 0 then KON else PCHNIECIA[nr] - 0.02
			local e = t - od
			if e > 0 then
				local j = (i - 1) // 4
				local ro = 3.0 + 1.9 * nr + 2.2 * a
				local kat = mix(-1.45, 0.10, (j + 0.5 * (nr % 2) + 0.2) / 3.6) -- po lewej i przed piłką: bramkarza widać całego
				local kier = prawo * sin(kat) - fw * cos(kat)
				local x = sprezyscie(udzial(0, 0.32, e)) * (1 - gladko(PCHA + 0.1, PCHA + 0.6, t))
				local p = PK * POZIOM + kier * ro
				w = (0.62 + 0.26 * b) * min(1, x * 3)
				cf = CF(p + Y * (mix(-1.0, 0.2 + 0.7 * b, x) + 0.55 * zryw(t) * (0.4 + b))) * CFrame.lookAlong(ZERO, kier) * KAT(rad(-6 + 34 * b) * x, 0, rad(30 * (a - 0.5))) * KAT(0, 6 * a, 0)
				if x < 0.02 then w = nil end
			end
		end
		self:_poloz(k, w, cf)
	end
end

---------------------------------------------------------------- pył: kłęby toczą się od miejsca uderzenia
function M:_pyl(t)
	local prawo, fw = ekran()
	local kam = L.gdzieKamera()
	for i, k in self.pyl do
		local a, b = los(i, 41), los(i, 47)
		local w, p = nil, nil
		if GOL and t > UPADEK then
			local e = t - UPADEK - 0.015 * (i % 3)
			local x = udzial(0, 2.3 + 0.5 * a, e)
			local str = if i % 2 == 0 then 1 else -1
			local nr = (i - 1) // 2 -- 0 najbliżej kamery … 4 z tyłu
			local od = ({ 9.5, 13.0, 15.5, 13.0, 7.0 })[nr + 1]
			local gl = ({ -8.5, -4.0, 1.0, 5.0, 8.0 })[nr + 1]
			local ucieka = wyjscie(x, 3)
			p = LAND + prawo * (str * (od * (0.55 + 0.62 * ucieka) + 1.5 * a)) + fw * (gl * (0.6 + 0.5 * ucieka) + (if nr < 2 then -2 else 0))
			w = (if nr == 0 then 1.35 elseif nr < 3 then 2.2 else 2.6) * (0.85 + 0.3 * b) * wyjscie(udzial(0, 0.30, e), 3) * (1 - gladko(0.42, 1, x)) * (1 + 0.35 * x)
			p += Y * (w * 0.9 + 1.7 * ucieka * (if nr > 2 then 2.2 else 0.7))
		elseif i <= 6 and t > KON and t < KON + 1.3 then -- uderzenie w obronę: pył rozchodzi się na boki, środek z piłką zostaje odsłonięty
			local e = t - KON
			local x = udzial(0, 0.9 + 0.35 * a, e)
			local str, nr = if i % 2 == 0 then 1 else -1, (i - 1) // 2
			p = PK * POZIOM + prawo * (str * (3.2 + 1.3 * nr + 5.5 * wyjscie(x, 3))) - fw * (1.6 - 1.6 * nr)
			w = (0.70 - 0.08 * nr) * (0.8 + 0.4 * b) * wyjscie(udzial(0, 0.2, e), 3) * (1 - gladko(0.35, 1, x))
			p += Y * (w * 0.9 + 0.8 * x)
		elseif not GOL and i <= 6 and t > PCHA + 0.4 then -- przy każdym odbiciu od trawy
			local nr = (i - 1) // 2
			local e = t - PCHA - ({ SPADL, 1.53, 1.88 })[nr + 1]
			if e > 0 and e < 0.7 then
				local c = gdzie(t - e)
				local x = e / 0.7
				p = c * POZIOM + prawo * ((if i % 2 == 0 then 0.6 else -1) * (1.2 + 1.8 * wyjscie(x, 2)))
				w = (0.55 - 0.1 * nr) * wyjscie(min(1, e * 6), 2) * (1 - gladko(0.3, 1, x))
				p += Y * (w * 0.8)
			end
		end
		self:_poloz(k, w, if p then CF(p) * CFrame.lookAlong(ZERO, ((kam - p) * POZIOM).Unit) * KAT(0, (a - 0.5) * 0.8, 0) else nil)
	end
end

---------------------------------------------------------------- 2. LOT: płonący warkocz za piłką
function M:_slad(t)
	local s = gladko(U1 + 0.02, U1 + 0.14, t) * (1 - gladko(KON - 0.05, KON + 0.12, t))
	if s < 0.03 then return end
	local pkt = {}
	for i = 1, 40 do
		local t0 = t - 0.0115 * i - 0.024
		if t0 < U1 then break end
		pkt[i] = L.P(lot(t0))
	end
	L.naBoisku(function()
		local bok = KI:Cross(Y)
		-- gdy kamera patrzy wzdłuż lotu, warkocz chudnie i schodzi niżej: nie zasłania piłki
		local wzd = if pkt[1] then gladko(0.72, 0.97, ((pkt[1] - L.gdzieKamera()) * POZIOM).Unit:Dot(KI)) else 0
		for i, p in pkt do
			local x = i / 40
			local pas = i % 3 - 1 -- trzy pasma: rozchodzą się jak na arkuszu, środek najjaśniejszy
			local a = 0.25 * sin(17 * t - 0.5 * i + pas)
			local q = p + bok * (pas * (0.34 + 1.15 * x)) + Y * ((if pas == 0 then 0.20 else -0.14) - (0.5 + 2.2 * wzd) * x - 0.35 * wzd + a * x)
			if q.Y < 0.25 then q = V3(q.X, 0.25, q.Z) end
			local g = if pas == 1 then self.kl else self.roj
			g:grupa(q)
			g:kostka(q, 1.05 * (1 - 0.38 * wzd) * s * (1 - x) ^ 0.7 * (0.75 + 0.4 * los(i, 3)), if x < 0.28 then (if pas == 0 then 2 else 3) elseif x < 0.65 then 3 else 4)
		end
	end)
end

local UDERZENIA = { -- chwila, miejsce, oś, promień, kostek, dokąd lecą
	{ U1, B0, F + Y * 0.45, 3.4, 12, F * 4 + Y * 2 },
	{ KON, PK, BZ + Y * 0.25, 6.5, 24, BZ * 2.6 + Y * 2 },
	{ if GOL then PCHA else 99, PK, BZ + Y * 0.2, 5.5, 18, BZ * -3 + Y },
}
function M:ustaw(t, r)
	local d2 = t - TE
	local br, roj, kl, gw = self.sc.bramka, self.roj, self.kl, self.gw
	local w = t - UPADEK
	br:ustaw(HIT, if d2 >= 0 then klucze(UGI, t, 2) else 0, if d2 >= 0 then 0.22 * min(1, d2 * 12) * exp(-3.0 * d2) + (if w > 0 then 0.55 * min(1, w * 12) * exp(-2.2 * w) else 0) * (1 - gladko(1.4, 2.2, w)) else 0, d2 * 15)
	br:swiec(if w >= 0 then 0.35 * gladko(0, 0.08, w) * (1 - gladko(0.8, 2.0, w)) else 0, TONY[2])
	for _, x in { roj, kl, gw } do x:zacznij() end
	L.naBoisku(function() self:_ksiezyc(t) end)
	self.pysk = if self.sc.kot.pysk then L.P(self.sc.kot.pysk) else nil
	self:_naMiejscu(t)
	self:_slad(t)
	for i, z in UDERZENIA do
		local e = t - z[1]
		if e > 0 and e < 1.2 then
			local x = e / 0.5
			if x < 1 then Mix.pierscien(kl, 16, CFrame.lookAlong(z[2], z[3]) * KAT(pi / 2, 0, 0), mix(0.8, z[4], wyjscie(x, 3)), 0.66 * (1 - gladko(0.35, 1, x)), function(_, j) return ({ 1, 2, 5 })[j % 3 + 1] end, { kat = 3 }) end
			Mix.wybuch(roj, z[5], z[2], e, { zas = z[4], zyc = 0.8, bok = 0.46, kier = z[6], ziarno = i, ton = { 2, 3, 1, 4 } })
		end
	end
	if t > KON and t < PCHA then -- iskry w miejscu styku i przy pchnięciach
		for i, s in PCHNIECIA do Mix.wybuch(roj, 14, PK + Y * 0.8, t - s, { zas = 4, zyc = 0.9, bok = 0.40, spad = 5, kier = BZ * 1.4 + Y * 1.6, ziarno = 50 + i, ton = { 2, 3, 1, 4 } }) end
	end
	if GOL and t > NIES0 and t < NIES1 + 0.3 then
		for i = 1, 14 do
			local t0 = t - i * 0.022
			if t0 > NIES0 and t0 < NIES1 then
				local p = M.pilka(t0)
				roj:grupa(p)
				roj:kostka(p, 0.5 * (1 - i / 15), 1 + i % 3)
			end
		end
	end
	for _, x in { roj, kl, gw } do x:skoncz() end
	-- światła
	self.lampaZ.CFrame = L.W(CF(r.p + V3(0, 1.4, 1.2)))
	local bs = 0.9 * gladko(U1, U1 + 0.2, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { U1, 0.8 }, { KON, 1.2 }, { PCHA, 1.0 } } do
		local e = t - z[1]
		if e > -0.03 and e < 1 then bs = max(bs, z[2] * min(1, (e + 0.03) * 24) * exp(-5 * max(0, e))) end
	end
	self.lampa.Brightness = bs
	for i, l in self.blaskK do -- przy zwykłym księżycu obie lampy stoją razem, przy ogromnym rozchodzą się po skosie: jedna (zasięg 60) nie doświetliłaby brzegów
		if self.c then
			local c, R = self.c, self.r
			local ku, od, duzy, str = (L.gdzieKamera() - c).Unit, min(R, 14), gladko(17, 25, R), if i == 1 then 1 else -1
			l.Parent.CFrame = CF(c + ku * mix(R + 0.9 * od, 0.75 * R + 14, duzy) + Y * mix(0.8 * od, 0.4 * R * str, duzy) + ku:Cross(Y).Unit * (0.5 * R * str * duzy))
			l.Brightness = (0.5 + 0.5 * duzy) * (1.5 * gladko(WSCHOD, WSCHOD + 0.5, t) + 1.2 * (if w > 0 then exp(-4 * w) else 0))
		else
			l.Brightness = 0
		end
	end
end
function M:_kregi(t) -- uderzenie i każde pchnięcie: spod brzegu księżyca wychodzi krąg blasku; jest za obroną, więc niczego nie zasłania
	if not self.c or t < KON or t > PCHA + 0.2 then return end
	local cf = CF(self.c) * self.cf.Rotation * KAT(pi / 2, 0, 0)
	for i = 0, 3 do
		local x = (t - (if i == 0 then KON + 0.12 else PCHNIECIA[i])) / 0.85 -- po uderzeniu dopiero wtedy, gdy zniknie warkocz piłki: razem byłoby za dużo kostek
		if x > 0 and x < 1 then
			Mix.pierscien(self.roj, 38, cf, self.r * mix(0.98, 1.42, wyjscie(x, 2)), 0.108 * self.r * min(1, x * 9) * (1 - gladko(0.30, 1, x)), function(_, j) return ({ 1, 2, 5, 2 })[j % 4 + 1] end, { kat = 2.4 })
		end
	end
end
function M:_naMiejscu(t) -- wszystko, co liczy się od razu na boisku
	L.naBoisku(function()
		self:_wstep(t)
		self:_kregi(t)
		self:_ogien(t)
		self:_skaly(t)
		self:_plyty(t)
		self:_pyl(t)
		if GOL and t > UPADEK then -- fala uderzeniowa po ziemi
			for i = 0, 1 do
				local x = (t - UPADEK - 0.13 * i) / 0.75
				if x > 0 and x < 1 then
					Mix.pierscien(self.kl, 28, CF(LAND + BZ * 3 + Y * 0.5) * BRAMA.Rotation, mix(6, 27 - 6 * i, wyjscie(x, 2)), V3(1.5, 1.1, 1.5) * (min(1, x * 9) * (1 - gladko(0.35, 1, x))), if i == 0 then 1 else 7, { kat = 2.6 })
				end
			end
			Mix.wybuch(self.roj, 40, LAND + BZ * 5 + Y * 1.5, t - UPADEK, { zas = 17, zyc = 1.2, bok = 0.8, spad = 12, kier = Y * 11 + BZ * 2, ziarno = 9, ton = { 1, 2, 3, 2 } })
		end
	end)
end

function M:sila(t)
	local s = 0.14 * gladko(WSCHOD, WYCIE, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { WYCIE, 0.35, 4 }, { U1, 0.35, 7 }, { KON, 0.5, 6 }, { UPADEK, 1.0, 8 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
