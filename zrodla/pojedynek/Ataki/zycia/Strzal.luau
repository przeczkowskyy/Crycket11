--!native
--!optimize 2
-- STRZAŁ „NINE LIVES”: dziewięć ognistych duchów wpada w piłkę, leci kometa z klocków, a za nią dziewięć żyć. Wszystko z kostek (Mix.luau).
-- Po golu łapa wbija piłkę do siatki i zostaje jako odcisk nad bramką, po obronie ogień gaśnie i wyskakują obrażone duchy.
-- Umowa jest w KONTRAKT.md. Z obrony strzał bierze tylko lapy(t) i znacznik WODA (woda: duchy mokną, a piłkę po golu niesie fala).
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Kot = require(script.Parent.Kot)
local Mix = require(script.Parent.Mix)
local N = require(script.Parent.SiatkiZyc)
local Dane = require(script.Parent.DaneZyc) -- rzeźby z kostek: modele/zycia.py
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, RGB = Vector3.new, CFrame.new, Color3.fromRGB
local sin, cos, abs, max, min, exp, pi, sqrt, rad = math.sin, math.cos, math.abs, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad
local X, Y, Z, ZERO = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis, Vector3.zero
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local TAU = 2 * pi
local PCHA = if GOL then Czas.KR else Czas.SM -- do tej chwili kometa siłuje się z obroną
local TE = if GOL then Czas.U2 else Czas.SM -- koniec komety: siatka albo zgaszona w obronie
local USZY = 4.28 -- duchy widzą, co stoi w bramce, i kładą uszy
local PIEC, ZNIKA = if GOL then 12.35 else 1e3, if GOL then 14.30 else 1e3 -- (gol) ognisty odcisk nad bramką i jego gaśnięcie
local N9 = 9
local LS = 4.4 -- wielkość ognistej łapy
local RP, B0, T, F, R, O, PK, HIT, BRAMA, KAM = U.RP, U.B0, U.T, U.F, U.R, U.O, U.PK, U.HIT, U.BRAMA, U.KAM
local IMP = if GOL then BRAMA * V3(HIT.X, HIT.Y + 0.2, 0.2) else PK
local ODC = BRAMA * V3(-3.1, 4.7, 0.9) -- odcisk łapy w bramce, pod poprzeczką, bo wyżej kamera już nie sięga
local Obr, WODA -- obrona, wczytana dopiero w `nowy`: kolejność wczytywania zostaje dowolna

---------------------------------------------------------------- tor komety: łuk w górę, zawahanie przed obroną, uderzenie w nią (PK) i dalej do siatki
local TOR, KROK, DT, DK = {}, 0.25, 0, 0
do
	local W = { B0 - F * 3 - Y * 1.2, B0, V3(-2.6, 3.6, 2.4), V3(0.9, 7.1, 0.8), V3(4.2, 7.6, -0.7), PK, T, T + (T - PK) }
	local surowe, dl = {}, { 0 }
	for i = 2, #W - 2 do
		local a, b, c, d = W[i - 1], W[i], W[i + 1], W[i + 2]
		for q = 0, 59 do
			local x = q / 60
			table.insert(surowe, 0.5 * (2 * b + (c - a) * x + (2 * a - 5 * b + 4 * c - d) * x * x + (3 * b - a - 3 * c + d) * x ^ 3))
		end
	end
	table.insert(surowe, T)
	for i = 2, #surowe do dl[i] = dl[i - 1] + (surowe[i] - surowe[i - 1]).Magnitude end
	DT, DK = dl[#dl], dl[4 * 60 + 1]
	local i = 1
	for q = 0, DT // KROK do
		local s = q * KROK
		while dl[i + 1] < s do i += 1 end
		TOR[q] = surowe[i]:Lerp(surowe[i + 1], (s - dl[i]) / (dl[i + 1] - dl[i]))
	end
	TOR[#TOR + 1] = T
end
local function tor(s)
	local x = math.clamp(s / KROK, 0, #TOR)
	local i = min(#TOR - 1, x // 1)
	return TOR[i]:Lerp(TOR[i + 1], x - i)
end
local function kierunek(s) return (tor(min(DT, s + 0.4)) - tor(max(0, s - 0.4))).Unit end
-- czas lotu: podczas siłowania stoi, po golu biegnie dalej
local function tau(t) return if t <= PCHA then min(t, KON) else KON + min(t, TE) - PCHA end
local LOT = { { 2.75, -0.33 }, { U1, 0 }, { 3.45, 0.33 }, { 3.90, 0.62 }, { 4.26, 0.735 }, { 4.62, 0.758 }, { 4.83, 0.87 }, { KON, 1 }, { 5.2, 1.18 } }
local function droga(u) -- mocny start, zawahanie przy 4.3–4.55 (duchy kładą uszy), szarża
	if u <= KON then return DK * math.clamp(klucze(LOT, u, 2), 0, 1) end
	return DK + (DT - DK) * udzial(KON, KON + TE - PCHA, u) ^ 1.25
end
local function skoki(y, vy, g, r, cz, odb) -- pionowy ruch z odbiciami od posadzki
	for _ = 1, 4 do
		local l = (vy + sqrt(max(0, vy * vy + 2 * g * (y - r)))) / g
		if cz <= l then break end
		cz -= l
		vy, y = (g * l - vy) * odb, r
		if vy < 0.7 then vy, cz = 0, 0 end
	end
	return max(r, y + vy * cz - g / 2 * cz * cz)
end
M.UGI = { { TE, 0 }, { TE + 0.10, 1.45 }, { TE + 0.28, 1.95 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } } -- ugięcie siatki
local NIES0, NIES1 = 13.85, WRACA -- piłka wraca z bramki pod nogi strzelca (po golu)
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(1.1, 2.7, t)), B0.Z)
	elseif t <= KON then
		return tor(droga(t))
	elseif t <= PCHA then
		return PK + X * (0.05 * sin(t * 61)) + Y * (0.05 * sin(t * 53 + 1)) - BRAMA.ZVector * (0.10 * sin(t * 23))
	elseif not GOL then -- po WRACA: podskok u nóg strzelca
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return tor(droga(tau(t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(M.UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.9 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x * x * (3 - 2 * x)) + Y * (1.20 * sin(pi * min(1, x * 1.02)) ^ 0.7 + 0.10 * sin(x * 19) * sin(pi * x))
	end
	return C + Y * skoki(0, 2.4, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { 1.0, 0 }, { 2.6, 0.8 }, { U1, 1.1 }, { U1 + 0.25, 6 }, { KON, 30 }, { PCHA, 62 }, { TE, 70 }, { TE + 0.25, 72 }, { TE + 1.4, 70 }, { TE + 2.3, 22 * pi }, { NIES0, 22 * pi }, { NIES1 + 0.1, 16 * pi }, { D, 16 * pi } }
	else { { 0, 0 }, { 1.0, 0 }, { 2.6, 0.8 }, { U1, 1.1 }, { U1 + 0.25, 6 }, { KON, 30 }, { PCHA, 62 }, { Czas.LAP, 67 }, { Czas.RZUT, 67 }, { WRACA, 74.5 }, { 15.7, 24 * pi }, { D, 24 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * CFrame.Angles(0.35, 0.5, 0.2) end
M.WSTRZASY = if GOL then { { U1, 0.16 }, { KON, 0.36 }, { TE, 0.30 }, { PIEC, 0.10 } } else { { U1, 0.16 }, { KON, 0.36 } }

---------------------------------------------------------------- dziewięć żyć
local function T1(i) return 1.32 + 0.08 * i end -- rusza do piłki
local WPAD = 0.86 -- tyle leci
local function T2(i) return if GOL then 13.12 + 0.075 * i else 13.42 + 0.06 * i end -- wraca do strzelca (z poprzeczki albo znad boiska)
local function ZAP(i) return 14.90 + 0.075 * i end -- zgaszony duch znów staje w ogniu
local function orbita(i, t)
	local a = i / N9 * TAU + 5 * TAU * t / D
	local c = O + F * Kot.przod(t) + V3(0, 3.35 + 0.16 * sin(TAU * t / D * 8 + i * 2.1), 0)
	return c + X * (3.65 * cos(a)) + (Y * 0.74 - Z * 0.67) * (3.9 * sin(a))
end
local ODC_CF = CFrame.lookAt(ODC, KAM.Position) * CFrame.Angles(0, pi, 0) * CFrame.Angles(0, 0, rad(7))
local ODC_SK = 2.3
local KU = (KAM.Position - PK).Unit -- od bramki do widza
-- Życia lecą wokół komety: d studów boiska za piłką, każde na swojej śrubie. m: miarka toru (Mix.miarka), bez niej liczy się droga w scenie.
local function przy(i, d, t, m)
	local s0 = droga(tau(t))
	local xx = if m then m(d) else s0 - d
	local pt, n = tor(xx) + (if xx < 0 then F * xx else ZERO), kierunek(max(0, xx))
	local bok = n:Cross(Y).Unit
	local f = i / N9 * TAU + 1.5 * (t - U1) - 0.16 * d
	local r = gladko(0, 5, d) * (2.7 + 0.7 * (i % 2)) + 0.15 * sin(t * 5 + i * 2)
	local p = pt + (bok * cos(f) + bok:Cross(n) * sin(f)) * r
	return V3(p.X, max(0.9, p.Y), p.Z)
end
local function GDZIE(i) return 4.0 + 0.62 * ((i * 5) % N9) end -- tyle za piłką leci życie i
local function obrazony(i, t) -- obrażone duchy wiszą obok bramki w dwóch rzędach, więc widać wszystkie dziewięć
	local nr = (i * 4) % N9
	return BRAMA * V3(-7.4 - 1.45 * nr - 0.10 * (t - PCHA), (if nr % 2 == 0 then 2.0 else 4.3) + 0.08 * (t - PCHA) + 0.28 * sin(1.9 * t + i * 1.7), 1.6)
end
-- gdy piłki nie niesie woda, z bramki do strzelca przenoszą ją dwa duchy, po jednym z każdej strony
local NOSI = { [1] = -1, [2] = 1 }
local function niesie(i, t) return M.pilka(t) + (R * 0.2 + X) * (1.22 * NOSI[i]) + V3(0, 0.62 + 0.10 * sin(t * 15 + 2 * i), 0.35) end
local PRAWO, DOKAM, NAWPROST = X, KU, 0 -- z każdej klatki: prawa strona kamery, kierunek do niej i 0–1: czy kamera patrzy wzdłuż ogona komety
local function zOsi(q, t) -- gdy kamera patrzy wzdłuż lotu, życia w siłowaniu rozstępują się, żeby nie zasłonić piłki
	local w = 3.6 * NAWPROST * gladko(KON, KON + 0.4, t)
	if w < 0.01 then return q end
	local d = q - PK
	local v = d - DOKAM * d:Dot(DOKAM)
	local ile = max(0.05, v.Magnitude)
	return q + v * (sqrt(ile * ile + w * w) / ile - 1)
end
-- położenie, wielkość, wersja (1 ognisty, 2 uszy po sobie, 3 zgaszony)
local function duch(i, t, m)
	t %= D
	local a = T1(i)
	if t < a then return orbita(i, t), 1, 1 end
	if t < U1 + 0.10 then
		local x = udzial(a, a + WPAD, t)
		local u = x ^ 1.35
		local f = i / N9 * TAU * 2 + 5.4 * u
		local r = 2.5 * (1 - u) ^ 0.75
		local sp = M.pilka(t) + V3(cos(f) * r, 6.4 * (1 - u) ^ 1.25, sin(f) * r)
		return orbita(i, t):Lerp(sp, gladko(a, a + 0.48, t)), mix(1, 0.62, gladko(a, a + WPAD, t)) * (1 - gladko(a + WPAD - 0.16, a + WPAD, t)), 1
	end
	local z = USZY + 0.018 * ((i * 4) % N9) -- każdy zauważa obronę o ułamek później
	if t < TE + (if GOL then 0.12 else 0) then -- biegną na ogonach komety
		local wyl = U1 + 0.16 + 0.035 * i
		local d = GDZIE(i) * (1 + 0.35 * gladko(z, z + 0.18, t) * (1 - gladko(4.58, 4.86, t))) * gladko(U1, U1 + 0.6, t) * (1 - 0.35 * gladko(KON, KON + 0.3, t)) -- hamują, gdy zobaczą obronę
		local strach = if t > z then exp(-9 * (t - z)) * min(1, (t - z) * 25) else 0
		local koniec = if GOL then 1 - gladko(TE - 0.10, TE + 0.10, t) else 1 - gladko(PCHA - 0.04, PCHA + 0.14, t)
		local q = przy(i, d, t, m)
		local stop = gladko(z - 0.10, z + 0.10, t) * (1 - gladko(4.66, 4.90, t)) -- stają dookoła piłki, przodem do kamery: widać położone uszy i da się policzyć do dziewięciu
		if stop > 0 then
			local nr = (i * 5) % N9
			local f = nr / N9 * TAU + 0.6 * (t - z)
			q = q:Lerp(M.pilka(t) + PRAWO * (4.1 * cos(f)) + Y * (3.9 * sin(f)) + KU * 2.4, stop)
		end
		return zOsi(q, t) + Y * (0.55 * strach * sin(min(pi, (t - z) * 16))), 0.98 * sprezyscie(udzial(wyl, wyl + 0.34, t)) * (1 - 0.35 * strach) * koniec, if t < z then 1 else 2
	end
	local b = T2(i)
	if GOL then
		local zr, sk0 = BRAMA * V3(-5.4 + 1.35 * (i - 1), 8.3 + 0.10 * sin(t * 5 + i), 0.1), 0.74 -- po odcisku dziewięć żyć siada rzędem na poprzeczce
		if t < b then return zr, sk0 * sprezyscie(udzial(PIEC + 0.05 * i, PIEC + 0.05 * i + 0.3, t)), 1 end
		if NOSI[i] and not WODA then
			local w, w2 = gladko(b, NIES0 - 0.04, t), gladko(NIES1 + 0.04, 15.85, t)
			return zr:Lerp(niesie(i, t), w):Lerp(orbita(i, t), w2) + V3(0, 0, 2.2) * sin(pi * w) + Y * (0.9 * sin(pi * w2)), mix(sk0, 1, gladko(b, b + 0.45, t)), 1
		end
		local w = gladko(b, b + 1.25, t)
		return zr:Lerp(orbita(i, t), w) + V3(0, 1.9 * sin(pi * w), 3.0 * sin(pi * w)), mix(sk0, 1, gladko(b, b + 0.45, t)), 1
	end
	local wy = PCHA + 0.10 + 0.05 * ((i * 4) % N9) -- wyskakuje z obrony
	if t < wy then return PK, 0, 3 end
	local p = PK:Lerp(obrazony(i, t), wyjscie(udzial(wy, wy + 1.15, t), 3)) + Y * (0.9 * sin(pi * udzial(wy, wy + 0.8, t)))
	if t > b then
		local w = gladko(b, b + 1.35, t)
		p = p:Lerp(orbita(i, t), w) + Y * (6 * sin(pi * w)) -- górą, nie przed kamerą
	end
	local zp = ZAP(i)
	return p, 0.92 * sprezyscie(udzial(wy, wy + 0.40, t)) * (1 + (if t > zp then 0.45 * exp(-7 * (t - zp)) else 0)) / (if t > zp then mix(0.92, 1, 1 - exp(-7 * (t - zp))) else 1), if t < zp then 3 else 1
end
local function moc(t) -- ile żyć jest już w piłce, 0–1
	local m = 0
	for i = 1, N9 do m += gladko(T1(i) + WPAD - 0.14, T1(i) + WPAD + 0.06, t) / N9 end
	return m
end

---------------------------------------------------------------- dym: przy zgaszeniu komety (nie w wodzie, tam jest para obrony) i mały kłębek za każdym zgaszonym duchem
local DYM = {} -- chwila, miejsce, dokąd, promień, czas życia, kostek
if not GOL then
	for i = 1, 5 do
		local a, b, c = los(i, 141), los(i, 142), los(i, 143)
		DYM[i] = { PCHA - 0.02 + 0.07 * (i - 1), PK + V3(-0.2 - 0.9 * i, 1.1 * (i % 2) + 0.6 * b, 0.6), V3(-1.0 - 1.2 * a, 1.6 + 1.2 * b, 0.6 * c), 1.15 + 0.25 * c, 1.1, 12 }
	end
	for i = 1, N9 do
		local wy = PCHA + 0.75 + 0.05 * ((i * 4) % N9)
		DYM[5 + i] = { wy, obrazony(i, wy + 0.2) + V3(0.75, -0.15, -0.5), V3(0.9, 0.5, 0), 0.6, 0.9, 5 }
	end
end

---------------------------------------------------------------- budowa
local TONY = { -- ogień od najjaśniejszego, dym (6–8) i para (9–11): góra, środek, dół
	RGB(255, 246, 184), RGB(255, 214, 80), RGB(255, 154, 40), RGB(244, 90, 38), RGB(204, 42, 60),
	RGB(190, 178, 214), RGB(146, 132, 180), RGB(104, 92, 144), RGB(255, 255, 255), RGB(228, 234, 255), RGB(188, 200, 240),
}
local DUCH = { "Ognisty", "Strach", "Zgasly" }
local PRZESWIT = 0.14 -- duchy lekko prześwitują
local KOM, DLK = 4, 0.6 -- kawałki komety i długość jednego w modelu
local KW = 3.8 -- wielkość komety: kostka 0,38 studa
function M.nowy(dom, sc)
	Obr = require(script.Parent.Obrona)
	WODA = Obr.WODA == true
	local s = setmetatable({ sc = sc }, M)
	local function bryla(m, przezr)
		m.Transparency, m.Parent = 1, dom
		return { m = m, b = m.Size, wl = false, przezr = przezr or 0 }
	end
	local function kostki(nazwa, n, przezr)
		local t = {}
		for i = 1, n do
			t[i] = bryla(Mix.czesc(Dane, nazwa):Clone(), przezr)
			t[i].m.Name = nazwa
		end
		return t
	end
	s.roj = Mix.roj(dom, 150, TONY, { obr = CFrame.lookAlong(ZERO, F) })
	s.duchy = {}
	for w = 1, if GOL then 2 else 3 do s.duchy[w] = kostki(if w == 3 and WODA then "Mokry" else DUCH[w], N9, PRZESWIT) end
	s.kometa = {}
	for i = 1, KOM do s.kometa[i] = kostki("Kometa" .. i, 1)[1] end
	s.krag, s.odcisk = bryla(N.krag()), bryla(N.odcisk())
	s.lapa = if GOL then { dlon = kostki("Dlon", 1)[1], palce = kostki("Palec", 4), podu = kostki("Poduszka", 1)[1], opus = kostki("Opuszek", 4) } else nil
	s.lampy = {}
	for i = 1, 2 do
		local a = L.zaczep(sc.kotwica)
		local l = Instance.new("PointLight")
		l.Color, l.Shadows, l.Brightness, l.Range, l.Parent = RGB(255, 150, 70), false, 0, 14, a
		s.lampy[i] = { a = a, l = l }
	end
	return s
end

---------------------------------------------------------------- pomocnicze
local function poloz(k, skala, cf) -- bryła z kostek (cf już na boisku): skala 0 ją chowa
	local jest = skala > 0.02
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then k.przezr else 1
	end
	if not jest then return end
	if k.skala ~= skala then
		k.skala = skala
		k.m.Size = k.b * skala
	end
	L.stan(k.m, cf)
end
-- płomień z kostek najwyżej o boku `bok` (Mix.plomien przy szerokim ogniu robi bloki większe od piłki); szer: promień przy nasadzie
local function plomien(roj, n, p, kier, dl, szer, bok, t, ziarno, ton)
	kier = kier.Unit
	local u = (if abs(kier.Y) < 0.9 then Y else X):Cross(kier).Unit
	local v = kier:Cross(u)
	roj:grupa(p)
	for i = 1, n do
		local a, b = los(i, ziarno), los(i, ziarno + 2.3)
		local x = (t * (0.9 + 0.4 * b) + i / n) % 1
		local f, ro = a * TAU + 0.6 * sin(t * 2 + i), szer * (0.25 + 0.75 * b) * (1 - x) ^ 0.7
		roj:kostka(p + kier * (dl * x) + (u * cos(f) + v * sin(f)) * ro, bok * (0.7 + 0.45 * a) * gladko(0, 0.12, x) * (1 - x) ^ 0.6, ton[min(#ton, x * #ton // 1 + 1)])
	end
end
local function sciezka(s) return if s >= 0 then tor(s) else B0 + F * s end
local function blysk(d, szybko) return if d < 0 then gladko(-0.05, 0, d) else exp(-d * szybko) end

function M:schowaj()
	self.roj:schowaj()
	for _, g in self.duchy do for _, k in g do poloz(k, 0) end end
	for _, k in self.kometa do poloz(k, 0) end
	for _, k in { self.krag, self.odcisk } do poloz(k, 0) end
	if self.lapa then self:_lapa(CF(), 0, 0) end
	for _, l in self.lampy do l.l.Brightness = 0 end
end

-- Ognista łapa: środek dłoni w `cf`, sk = połowa jej wysokości, cialo = 0–1 wielkość dłoni i palców; `pod` zabiera poduszki w inne miejsce (odcisk nad bramką).
function M:_lapa(cf, sk, cialo, pod)
	local l, w = self.lapa, sk / 0.9 -- w danych połowa dłoni ma 0,9
	poloz(l.dlon, w * cialo, cf)
	for i, k in l.palce do
		local p = N.PALCE[i]
		poloz(k, w * p[4] * cialo, cf * CF(V3(p[1], p[2], 0.03) * (sk * cialo)) * CFrame.Angles(0, 0, rad(p[3])))
	end
	for i = 0, 4 do
		local p = if i == 0 then { 0, -0.17, 0, 1.05 } else N.PALCE[i]
		local q, wp = cf * CF(V3(p[1], p[2], 0.27) * (sk * cialo)) * CFrame.Angles(0, 0, rad(p[3])), sk * p[4] * cialo
		if pod then q, wp = pod(i, p, q, sk * p[4]) end
		poloz(if i == 0 then l.podu else l.opus[i], wp / 0.9, q)
	end
end

---------------------------------------------------------------- jedna chwila
function M:ustaw(t, r)
	local p, roj = r.p, self.roj
	PRAWO, DOKAM = r.prawo, (r.kcf.Position - PK).Unit
	NAWPROST = gladko(0.68, 0.92, abs(kierunek(droga(min(t, KON)) - 1.5):Dot(DOKAM))) * gladko(U1 + 0.3, U1 + 0.7, t)
	local d1, d2, dk = t - U1, t - TE, t - KON
	local glowa = droga(tau(t))
	local en = moc(t)
	local grzeje = en * (1 - gladko(U1, U1 + 0.15, t)) -- ogień w stojącej piłce
	local leci = gladko(U1, U1 + 0.08, t) * (1 - (if GOL then gladko(TE, TE + 0.25, t) else gladko(PCHA, PCHA + 0.28, t)))
	local wLocie = t > U1 and leci > 0
	local m = if wLocie then Mix.miarka(sciezka, glowa, 15) else nil
	roj:zacznij()

	-- 0. PIŁKA I BRAMKA
	Mix.barwa(self.sc.pilka.m, Color3.new(1, 1, 1):Lerp(RGB(255, 206, 120), max(grzeje, leci) * 0.8))
	do
		local gol, br = GOL and d2 >= 0, self.sc.bramka
		br:ustaw(HIT, if gol then klucze(M.UGI, t, 2) else 0, if gol then 0.26 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
		br:swiec(if gol then exp(-2.2 * d2) * (1 - gladko(1.5, 2.2, d2)) + 0.25 * gladko(PIEC - 0.1, PIEC, t) * (1 - gladko(ZNIKA, ZNIKA + 0.6, t)) else 0, RGB(255, 169, 84))
	end

	-- 1. DZIEWIĘĆ ŻYĆ, za każdym smużka z kostek
	for i = 1, N9 do
		local q, sk, wer = duch(i, t, m)
		local smutny = wer == 3
		for w, g in self.duchy do
			local jest = w == wer and sk > 0.05
			poloz(g[i], if jest then 1.75 * sk * (1 + 0.04 * sin(TAU * t / D * 18 + i)) else 0, if jest
				then L.W(CF(q) * r.naKamere * CFrame.Angles((if smutny then 0.16 else 0) + 0.10 * sin(TAU * t / D * 10 + i * 1.7), 0.30 * sin(TAU * t / D * 6 + i * 1.3) * (if wer == 2 then 0.35 else 1), 0.14 * sin(TAU * t / D * 11 + i * 2.3)))
				else nil)
		end
		if not smutny and sk > 0.05 then
			local od, ton = if t < U1 then -9 elseif t < TE + 0.6 then U1 else T2(i), i % 3
			for j = 1, 4 do
				local s = if m then q + przy(i, GDZIE(i) + 0.75 * j, t, m) - przy(i, GDZIE(i), t, m) else duch(i, max(od, t - 0.055 * j))
				roj:grupa(s)
				roj:kostka(s - Y * 0.1, 0.50 * sk * (1 - 0.19 * j) * (if m then 1 else gladko(od, od + 0.3, t)), min(5, 1 + j + (if ton == 0 then 1 else 0)))
			end
		end
	end

	-- 2. PIECZĘĆ Z ŁAPĄ pod piłką: każde życie, które wpadło w piłkę, zapala jeden z dziewięciu płomyków
	do
		local je = gladko(0.2, 1.0, t) * (1 - gladko(U1 + 0.02, U1 + 0.35, t))
		local roz = 2.75 * je * (1 + 0.5 * wyjscie(udzial(U1, U1 + 0.35, t), 3))
		local c = CF(B0.X, 0.06, B0.Z + 0.7)
		poloz(self.krag, roz, L.W(c * CFrame.Angles(0, t * 0.5, 0)))
		poloz(self.odcisk, roz * 0.66 * (1 + 0.03 * sin(t * 5)), L.W(c * CF(0, 0.02, 0)))
		if je > 0.05 and t < U1 + 0.35 then
			for i = 1, N9 do
				local zap = gladko(T1(i) + WPAD - 0.12, T1(i) + WPAD + 0.14, t) * je
				if zap > 0.02 then
					local f = i / N9 * TAU + t * 0.5
					local q = c * V3(cos(f) * roz * 0.95, 0, sin(f) * roz * 0.95)
					roj:grupa(q)
					for j, b in { 0.50, 0.36, 0.22 } do
						roj:kostka(q + V3(0.05 * j * sin(t * 6 + i + j), 0.10 + 0.36 * j * zap, 0), b * zap * (1 + 0.12 * sin(t * 7 + 2 * i + j)), 4 - j)
					end
				end
			end
		end
	end

	-- 3. OGIEŃ PIŁKI: stojąca płonie do góry, w locie zmienia się w kometę z czterech kawałków
	if grzeje > 0.05 then plomien(roj, 16, p - Y * 0.5, Y, 1.6 + 1.6 * grzeje, 1.0, 0.55 * grzeje, t, 3, { 2, 3, 4, 5 }) end
	do
		local w = if wLocie then gladko(U1 + 0.02, U1 + 0.50, t) * (if GOL then (1 - 0.35 * gladko(PCHA, TE, t)) * (1 - gladko(TE, TE + 0.25, t)) else 1) else 0
		local waski = 1 - 0.38 * NAWPROST -- od czoła ogon jest węższy i odchyla się w górę, żeby było widać kierunek, piłkę i obronę
		local function wgore(d) return Y * (0.55 * NAWPROST * d) end
		local dl = DLK * KW * w
		local a = if w > 0.02 then L.P(p) else nil
		for i, k in self.kometa do
			if not a then
				poloz(k, 0)
			else
				local b = L.P(sciezka(m(dl * i))) + wgore(dl * i)
				local fala = 1 + 0.05 * sin(t * 8 - 1.3 * i)
				poloz(k, KW * w * fala * waski * (if GOL then 1 else 1 - gladko(PCHA + 0.05 * (KOM - i), PCHA + 0.10 + 0.05 * (KOM - i), t)), CFrame.lookAlong(a, a - b) * CFrame.Angles(0, 0, 0.25 * sin(t * 4 - 0.9 * i)))
				a = b
			end
		end
		if a then
			local q0, q1 = sciezka(m(dl * 1.4)) + wgore(dl * 1.4), sciezka(m(dl * 2.2)) + wgore(dl * 2.2)
			if not GOL then w *= 1 - gladko(PCHA, PCHA + 0.22, t) end
			plomien(roj, 22, q0, q1 - q0, 9 * w, 2.2 * w * waski, 0.62 * w, t, 7, { 3, 3, 4, 4, 5 })
		end
	end

	-- 4. KOPNIĘCIE: ognisty sierp za nogą; pierścienie i wybuchy przy kopnięciu, uderzeniu i golu
	local nm = gladko(U1 - 0.24, U1 - 0.12, t) * (1 - gladko(U1 + 0.22, U1 + 0.50, t))
	if nm > 0.02 then
		Mix.wstega(roj, 10, function(q) return self.sc.kot:but(max(U1 - 0.26, min(t, U1 + 0.24) - 0.22 * q)) end, function(q) return 0.62 * nm * (1 - 0.8 * q) end, function(q) return math.floor(1 + 4.5 * q) end)
	end
	local function uderzenie(d, cel, os, R, n, kier, ziarno)
		if d <= 0 or d > 1.3 then return end
		local y = d / 0.60
		if y < 1 then Mix.pierscien(roj, 20, CFrame.lookAlong(cel, os) * CFrame.Angles(pi / 2, 0, 0), mix(0.8, R, wyjscie(y, 3)), 0.72 * (1 - gladko(0.35, 1, y)), function(_, i) return 2 + i % 3 end, { kat = 4 }) end
		Mix.wybuch(roj, n, cel, d, { zas = R, zyc = 0.9, bok = 0.56, kier = kier, ziarno = ziarno, ton = { 1, 3, 2, 4, 3, 5 } })
	end
	uderzenie(d1, B0, F + Y * 0.45, 3.4, 14, F * 3, 1)
	uderzenie(dk, PK, BRAMA.ZVector + Y * 0.25, 5.0, 20, V3(-3, 1.6, 1), 2)
	if not GOL then Mix.wybuch(roj, 16, PK, t - PCHA, { zas = 4.2, zyc = 0.8, bok = 0.60, spad = 5, ziarno = 8, odRazu = true, ton = { 3, 2, 4 } }) end -- ogień pryska na boki
	if GOL then uderzenie(d2, IMP, BRAMA.ZVector + Y * 0.2, 5.6, 22, BRAMA.ZVector * 3, 3) end

	-- 5. DYM za zgaszoną kometą i duchami
	for i, d in DYM do
		if WODA and i <= 5 then continue end
		local y = (t - d[1]) / d[5]
		if y > 0 and y < 1 then Mix.klab(roj, d[6], d[2] + d[3] * wyjscie(y, 2), d[4], y, i, if WODA then { 9, 10, 11 } else { 6, 7, 8 }) end
	end

	-- 6. PO GOLU: ognista łapa wbija piłkę do siatki, a jej poduszki zostają jako odcisk nad bramką
	if GOL then
		if t < PEK - 0.05 or t > ZNIKA + 1 then
			self:_lapa(CF(), 0, 0)
		else
			local bx = CFrame.fromMatrix(ZERO, Y:Cross((KAM.Position - IMP).Unit).Unit, Y)
			local za = CF(PK - F * 2.4 + KU * 1.4 + Y * 1.0) * bx -- wyrasta za piłką i pcha ją przez obronę
			local fcf = za:Lerp(CF(IMP - F * 0.9 + KU * 0.8) * bx, udzial(PCHA, TE, t) ^ 1.25)
			local cialo = gladko(PEK - 0.05, PCHA - 0.05, t) * (1 + 0.03 * sin(t * 24) * (1 - gladko(PCHA, TE, t))) * (1 - gladko(TE + 0.34, TE + 0.62, t))
			local sk = LS * mix(0.72, 1.0, gladko(PCHA, TE, t)) * (1 + (if d2 > 0 then 0.12 * exp(-7 * d2) * sin(26 * d2) else 0))
			local odcf = ODC_CF * CFrame.Angles(0, 0, 0.05 * sin(t * 2.2)) + V3(0, 0.25 * sin(t * 1.7), 0)
			local zapal = if t > PIEC then exp(-5 * (t - PIEC)) * min(1, (t - PIEC) * 20) else 0
			self:_lapa(fcf, sk, cialo, if t > TE + 0.30 then function(i, l, zl, wp)
				local w = gladko(TE + 0.32 + 0.05 * i, PIEC - 0.16 + 0.04 * i, t)
				local g = gladko(ZNIKA + 0.05 * i, ZNIKA + 0.55 + 0.05 * i, t)
				local zo = odcf * CF(V3(l[1], l[2], 0) * ODC_SK) * CFrame.Angles(0, 0, rad(l[3]) + 0.04 * sin(t * 3 + i * 2))
				local z0 = fcf * CF(V3(l[1], l[2], 0.27) * sk) * CFrame.Angles(0, 0, rad(l[3]))
				return z0:Lerp(zo, w) + V3(0, 0.8, 1.2) * sin(pi * w), mix(wp, ODC_SK * l[4] * 1.08, w) * (1 + 0.04 * sin(t * 6 + i * 2) * w + 0.22 * zapal) * (1 - g)
			end else nil)
			plomien(roj, 24, fcf.Position - KU * 0.8, V3(-0.6, 0.8, 0) - F * 0.4, 6.5 * cialo, 3.4 * cialo, 0.75 * cialo, t, 11, { 2, 3, 4, 5 }) -- ogień za łapą
			Mix.wybuch(roj, 26, fcf.Position, t - TE - 0.40, { zas = 3.2, zyc = 0.9, bok = 0.62, spad = 3, ziarno = 6, dol = false, ton = { 3, 4, 2, 5 }, skad = function(i) -- dłoń rozsypuje się w żar
				local a = i * 2.4
				return fcf:VectorToWorldSpace(V3(cos(a), sin(a) - 0.2, 0) * (sk * 0.85 * sqrt(i / 26)))
			end })
			local pl = gladko(PIEC - 0.10, PIEC + 0.25, t) * (1 - gladko(ZNIKA - 0.1, ZNIKA + 0.6, t))
			if pl > 0.02 then plomien(roj, 24, odcf.Position - KU * 1.0 - Y * 1.6, Y, 4.6 * (1 + 0.3 * zapal), 2.6, 0.60 * pl, 0.7 * t, 13, { 4, 4, 5 }) end
		end
	end

	-- 7. ŻAR W POWIETRZU i iskry, które sypią się z komety
	for i = 1, 7 do
		local a, b, c = los(i, 91), los(i, 92), los(i, 93)
		local y = (t / D * (2 + i % 2) + a) % 1
		local q = V3((b - 0.5) * 32 + 1.6 * sin(TAU * y + a * 9), 0.6 + 6 * los(i, 94) + 3.4 * y, 2 - 7 * c)
		roj:grupa(q)
		roj:kostka(q, (0.20 + 0.14 * c) * sin(pi * y) ^ 0.6, 2 + i % 3)
	end
	for i = 1, 12 do
		local a, b, c = los(i, 101), los(i, 102), los(i, 103)
		local t0 = U1 + 0.12 + (KON - U1 - 0.15) * (i - 0.5) / 12
		local y = (t - t0) / (0.7 + 0.5 * b)
		if y > 0 and y < 1 then
			local x0 = droga(t0)
			local n = kierunek(x0)
			local bok, f = n:Cross(Y).Unit, c * TAU
			local q = tor(x0) + (bok * cos(f) + Y * sin(f)) * (1.4 + 2.2 * a * wyjscie(y, 2)) + n * (3.4 * wyjscie(y, 2)) - Y * (2.2 * y * y)
			roj:grupa(q)
			roj:kostka(q, 0.40 * min(1, y * 8) * (1 - gladko(0.4, 1, y)), 2 + i % 3)
		end
	end
	roj:skoncz()

	-- 8. ŚWIATŁO
	self.lampy[1].a.CFrame, self.lampy[1].l.Brightness = L.W(CF(p + V3(0, 0.3, 1.8))), 1.1 * max(grzeje, leci)
	self.lampy[2].a.CFrame, self.lampy[2].l.Brightness = L.W(CF(ODC + V3(0, -2, 3))), if GOL then 1.0 * gladko(PIEC - 0.1, PIEC, t) * (1 - gladko(ZNIKA, ZNIKA + 0.6, t)) + 1.4 * (if d2 > -0.05 then blysk(d2, 6) else 0) else 0
end

function M:sila(t)
	local d1, dk, d2 = t - U1, t - KON, t - TE
	local leci = gladko(U1, U1 + 0.08, t) * (1 - (if GOL then gladko(TE, TE + 0.25, t) else gladko(PCHA, PCHA + 0.28, t)))
	return max(if d1 > -0.05 then blysk(d1, 10) else 0, 0.35 * leci, if dk > -0.05 then blysk(dk, 6) else 0, if GOL and d2 > -0.05 then blysk(d2, 6) else 0)
end
return M
