--!native
--!optimize 2
-- STRZAŁ „ABYSS BREAKER” (SECRET): boisko okazuje się taflą gwiezdnego morza. Kotek puka łapą w murawę, pod nią otwiera się okno w kosmos z prawdziwą głębią,
-- przepływa ogromny cień i otwiera się kocie oko. Kopnięta piłka NURKUJE pod boisko, wraca między uszami, które tną murawę jak rekin, nurkuje jeszcze raz (świeci pod taflą, a z głębi patrzą na nią złote oczy)
-- i wyskakuje na nosie kota-wieloryba. Siłowanie: wieloryb wygięty w łuk napiera nosem na obronę.
-- Gol: wieloryb daje nura, cisza, z tafli wyrasta ogon i jednym klapnięciem wbija piłkę, całe boisko zamienia się w morze gwiazd, a olbrzym przeskakuje nad bramką.
-- Po nim zostaje gwiazdozbiór. Obrona: wieloryb chowa się po oczy, mruga zawstydzony, puszcza fontannę i macha ogonem na do widzenia.
-- Rzeźby: modele/skille/otchlan.py, układanie ciała: Wieloryb.luau, kostki: Mix.luau. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK.
-- PIŁKĘ WIDAĆ STALE: tor jest liczony na boisku, kamera staje tak, żeby głowa wieloryba była dalej niż piłka (OBROT), pod taflą rysuje ją _podWoda, a drobne kostki znikają przed nią (_czysto).
-- GŁĘBIA: pod murawą niczego nie widać, więc rzeczy „pod wodą” są płaskie i leżą tam, gdzie promień z kamery przecina taflę (podTafla). Kamera się rusza, a gwiazdy przesuwają się jak w oknie.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Bramka = require(script.Parent.Bramka)
local Wieloryb = require(script.Parent.Wieloryb)
local DaneO = require(script.Parent.DaneOka)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.floor
local Y, ZERO, POZIOM, BIEL = Vector3.yAxis, Vector3.zero, V3(1, 0, 1), Color3.new(1, 1, 1)
local TAU = 2 * pi
-- 1 piana, 2 mięta, 3 błękit, 4 lazur, 5 ultramaryna, 6 granat głębi, 7 złoto, 8 jasne złoto, 9 fiolet mgławicy
local TONY = { RGB(226, 255, 248), RGB(124, 240, 232), RGB(92, 178, 255), RGB(62, 108, 246), RGB(44, 58, 196), RGB(20, 22, 92), RGB(255, 190, 50), RGB(255, 232, 150), RGB(150, 84, 240) }
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local PUK, OKNO, CIEN0, CIEN1, OKO0, SZPARA, OKO1 = 0.60, 0.72, 0.80, 1.80, 1.72, 2.62, 3.52 -- puknięcie, okno rośnie, cień płynie, oko się otwiera, źrenica zwęża się, oko znika
local NUREK, USZY, NUR2, SKOK = 3.44, 3.62, 4.08, 4.40 -- piłka wpada pod boisko, uszy tną murawę, drugi nur (z głębi patrzą złote oczy), wyskok
local WYNURZA = SKOK - 0.04 -- od tej chwili piłka siedzi na nosie
local NURKUJE = PCHA - 0.60 -- (gol) wieloryb puszcza obronę i daje nura
local OLBRZYM, WPADA = TE + 0.08, TE + 1.46 -- (gol) skok nad bramką: nos wychodzi z morza, nos wpada
local GWIAZDOZBIOR = TE + 1.70
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }

---------------------------------------------------------------- tor piłki
-- Droga od kopnięcia do obrony jest policzona od razu NA BOISKU (tor), więc nur, uszy i nos wieloryba są tam, gdzie trzeba, z każdego miejsca strzału.
-- init.luau chce piłkę w układzie sceny, dlatego doSceny() odwraca przełożenie z Klocki.luau (te same liczby 0,16 i 0,86).
local mA, mD = CFrame.identity, (PK - B0):Dot(F)
local function przeloz(p)
	local x = max(0, min(1, ((p - B0):Dot(F) / mD - 0.16) / 0.70))
	return (mA * p):Lerp(p, x * x * (3 - 2 * x))
end
local function doSceny(q)
	local p, bl = q, przeloz(q) - q
	if bl.Magnitude < 1e-3 then return q end
	local naj, np = bl.Magnitude, p
	for _, start in { q, mA:Inverse() * q, q:Lerp(mA:Inverse() * q, 0.5) } do -- Newton w poziomie; wysokość się nie zmienia
		p = start
		for _ = 1, 10 do
			local e = przeloz(p) - q
			if e.Magnitude < naj then naj, np = e.Magnitude, p end
			if naj < 1e-3 then return np end
			local a, b = (przeloz(p + V3(0.01, 0, 0)) - q - e) * 100, (przeloz(p + V3(0, 0, 0.01)) - q - e) * 100
			local w = a.X * b.Z - b.X * a.Z
			if abs(w) < 0.05 then break end
			local r = V3((e.X * b.Z - b.X * e.Z) / w, 0, (a.X * e.Z - e.X * a.Z) / w)
			p -= if r.Magnitude > 12 then r.Unit * 12 else r
		end
	end
	return np
end
local tor -- tor(t): środek piłki na boisku od U1 do KON (ustawMiejsce)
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
local UGI = { { TE, 0 }, { TE + 0.10, 1.75 }, { TE + 0.28, 2.15 }, { TE + 0.62, 0.10 }, { TE + 0.90, 0.24 }, { TE + 1.30, 0 } }
local NIES0, NIES1 = 13.95, WRACA
local function zryw(t)
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then -- leży na tafli, kołysze się na falach, a gdy oko się zwęża, unosi się
		return V3(B0.X, mix(RP, B0.Y, gladko(SZPARA, U1 - 0.1, t)) + 0.16 * sin(5.2 * (t - PUK)) * gladko(PUK, OKNO + 0.3, t) * (1 - gladko(SZPARA - 0.3, SZPARA, t)) + 0.10 * gladko(PUK, OKNO, t) * (1 - gladko(SZPARA, U1, t)), B0.Z)
	elseif t <= KON then
		return doSceny(tor(t))
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.25) + Y * (0.9 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (4.4 * 4 * x * (1 - x))
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0.6 }, { NUREK, 5 }, { NUR2, 7 }, { KON, 12 }, { PCHA, 13 }, { TE, 22 }, { TE + 0.25, 24 }, { TE + 1.4, 23 }, { TE + 2.3, 7 * pi }, { NIES0, 7 * pi }, { NIES1 + 0.1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { U1, 0.6 }, { NUREK, 5 }, { NUR2, 7 }, { KON, 11 }, { PCHA, 11.4 }, { Czas.LAP, 15 }, { Czas.RZUT, 15 }, { WRACA, 22.5 }, { 15.7, 8 * pi }, { D, 8 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { PUK, 0.06 }, { OKO0 + 0.1, 0.08 }, { U1, 0.12 }, { NUREK, 0.16 }, { SKOK + 0.02, 0.24 }, { KON, 0.50 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.08 }) end
for _, w in if GOL then { { PCHA, 0.34 }, { TE + 0.03, 0.20 }, { OLBRZYM + 0.05, 0.55 }, { WPADA + 0.05, 0.60 } } else { { PCHA, 0.22 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- kamera (haczyk w init.luau): nad oknem patrzy w głąb, przy skoku olbrzyma odjeżdża, żeby zmieścić całe zwierzę
local OBROT, BOKIEM, START = 0, rad(22), B0 * POZIOM -- (ustawMiejsce) o ile kamera obchodzi bramkę w siłowaniu; o ile obchodzi kotka; piłka przed kopnięciem
local STRONA = 1 -- 1: olbrzym skacze nad bramką w prawo, −1: w lewo; zawsze ku kamerze, żeby było widać pysk
M.DYSTANS = 33 -- z bliska kotek stałby tuż przed kamerą, która cofa się przed wielorybem
function M.ujecie(t, cf, pil, pol) -- pil: piłka na boisku; pol: połowa szerokości kadru na jednostkę głębi
	-- w siłowaniu kamera zawsze patrzy z prawej strony wieloryba (OBROT): piłka jest wtedy bliżej niej niż głowa i nic jej nie zasłania
	local ob = OBROT * gladko(NUR2 - 0.15, SKOK + 0.25, t) * (1 - gladko(14.0, 15.3, t))
	if ob ~= 0 then cf = CF(PK) * KAT(0, ob, 0) * CF(-PK) * cf end
	-- przed kopnięciem kamera obchodzi kotka z lewej, żeby nie zasłaniał oka ani piłki
	local bo = gladko(2.45, 3.05, t) * (1 - gladko(NUREK - 0.05, NUREK + 0.5, t))
	if bo > 0 then cf = CF(START) * KAT(0, -BOKIEM * bo, 0) * CF(-START) * cf end
	local a = gladko(0.35, 1.35, t) * (1 - gladko(NUREK + 0.02, NUREK + 0.42, t))
	local b = if GOL then gladko(TE - 0.20, TE + 0.55, t) * (1 - gladko(14.1, 15.2, t)) else 0
	local c = gladko(NUREK, NUREK + 0.35, t) * (1 - gladko(NUR2 - 0.18, NUR2 + 0.12, t)) -- piłka nurkuje i płynie tuż przy murawie: kamera schodzi niżej i patrzy na nią
	local d = gladko(KON + 0.1, KON + 0.7, t) * (1 - (if GOL then gladko(PEK - 0.2, PEK + 0.4, t) else 1.9 * gladko(8.4, 9.7, t) - 0.9 * gladko(PEK - 0.2, PEK + 0.4, t))) -- w siłowaniu trochę w lewo: między planszami zostaje więcej miejsca na głowę wieloryba
	local o = gladko(U1 - 0.15, U1 + 0.28, t) * (1 - gladko(NUREK + 0.12, NUREK + 0.45, t)) -- z prawej wjeżdża plansza bramkarza: oko zostaje w lewej części kadru
	if max(a, b, c, d, o) < 1e-3 and (t < NUR2 - 0.2 or t > KON) then return cf end
	local p, look = cf.Position, cf.LookVector
	local tyl = -(look * POZIOM).Unit
	local cel = p + look * 20
	p += Y * (6.0 * a) - tyl * (2.5 * a) + tyl * (10.5 * b) + Y * (0.6 * b)
	cel += Y * (-0.6 * a + 5.3 * b)
	if GOL then cel += cf.RightVector * (1.9 * STRONA * gladko(OLBRZYM + 0.5, WPADA, t) * (1 - gladko(WPADA + 0.5, WPADA + 1.2, t))) end -- za spadającym olbrzymem
	local gora = gladko(NUR2 - 0.08, NUR2 + 0.16, t) * (1 - gladko(SKOK - 0.02, SKOK + 0.40, t))
	p, cel = p + Y * (4.0 * gora), cel + Y * (1.8 * gora) -- z góry widać oczy, które patrzą z głębi
	p += tyl * (2.0 * c) - Y * (2.6 * c) - cf.RightVector * (1.4 * d)
	cel += cf.RightVector * (3.6 * o - 1.4 * d)
	local s = gladko(U1, U1 + 0.2, t) * (1 - gladko(SKOK + 0.25, KON - 0.05, t))
	if s > 0 then -- kamera nie wyprzedza piłki, która nurkuje tuż przed strzelcem (ważne przy strzale z daleka)
		local c = 12 + tyl:Dot(pil - p)
		c = 0.5 * (c + sqrt(c * c + 1)) * s
		p, cel = p + tyl * c, cel + tyl * c
	end
	local w = CFrame.lookAt(p, cel)
	-- piłka nie ucieka pod dolny brzeg kadru
	if s > 0 then
		local q = w:PointToObjectSpace(V3(pil.X, max(0.4, pil.Y), pil.Z))
		local za = -rad(1.5) - math.atan2(q.Y, max(1, -q.Z))
		za = 0.5 * (za + sqrt(za * za + 0.004))
		w *= KAT(-za * s, 0, 0)
		-- … ani pod planszę bramkarza z prawej, ani za lewy brzeg: kamera jedzie w bok razem z nią
		q = w:PointToObjectSpace(V3(pil.X, max(0.4, pil.Y), pil.Z))
		local gleb = pol * max(1, -q.Z)
		local a1, a2 = q.X / gleb + 0.20, -0.62 - q.X / gleb
		w *= CF((0.5 * (a1 + sqrt(a1 * a1 + 0.004)) - 0.5 * (a2 + sqrt(a2 * a2 + 0.004))) * gleb * s, 0, 0)
	end
	return w
end

---------------------------------------------------------------- krzywe, po których płynie wieloryb: tor(s), s = 0 na końcu krzywej, ujemne za nim; długości liczone raz
local function krzywa(pkt) -- gładka krzywa przez punkty (Catmull-Rom) sparametryzowana długością
	local w, dl, s = {}, {}, 0
	local n = #pkt
	for i = 1, n - 1 do
		local a, b, c, d = pkt[max(1, i - 1)], pkt[i], pkt[i + 1], pkt[min(n, i + 2)]
		for j = 0, 15 do
			local x = j / 16
			local q = 0.5 * ((2 * b) + (c - a) * x + (2 * a - 5 * b + 4 * c - d) * (x * x) + (3 * b - a - 3 * c + d) * (x * x * x))
			if #w > 0 then s += (q - w[#w]).Magnitude end
			table.insert(w, q)
			table.insert(dl, s)
		end
	end
	s += (pkt[n] - w[#w]).Magnitude
	table.insert(w, pkt[n])
	table.insert(dl, s)
	local pocz, kon = (w[1] - w[2]).Unit, (w[#w] - w[#w - 1]).Unit
	return function(x)
		if x >= 0 then return w[#w] + kon * x end
		x += s
		if x <= 0 then return w[1] - pocz * x end
		local a, b = 1, #dl
		while b - a > 1 do
			local m = (a + b) // 2
			if dl[m] <= x then a = m else b = m end
		end
		return w[a]:Lerp(w[b], (x - dl[a]) / (dl[b] - dl[a]))
	end, s, kon
end
local WS = 1.45 -- wielkość wieloryba w locie i w siłowaniu
local OS_ = 2.15 -- wielkość olbrzyma w skoku nad bramką
local TYLP = 26 * rad(1) -- pochylenie nosa przy piłce
local SB = Bramka.SZER -- łuk dopasowuje się do szerokości bramki
local KIERW, KONTAKT, torSkoku, BASEN, BOKW, WEJSCIE, WYJSCIE, torOlbrzyma, DLO, BOKO, SO
-- psi: z której strony stoi kamera pod bramką (jak w init.luau), droga: ile studów ma piłka od strzelca do obrony
local WEJ = { { SKOK - 0.14, -21 }, { SKOK + 0.10, -10.5 }, { 4.72, -5.2 }, { 4.84, -4.0 }, { KON, 0 } } -- ile studów ma nos do piłki w siłowaniu
local function ustawMiejsce(psi, S, kier)
	-- 1. wyskok na obronę: spod tafli z lewej strony kadru, bokiem do kamery
	local patrzy = if BRAMA:PointToObjectSpace(PK).X < -1 then 0.40 else 0.15 -- obrona, która łapie piłkę z boku (łapy tytana), zasłania ją najmniej, gdy kamera stoi dalej w prawo
	OBROT = patrzy - psi
	psi = patrzy
	local a = rad(9) - psi -- 99 stopni między wielorybem i kamerą
	KIERW = BX * cos(a) + BZ * sin(a)
	local function wzgledem(d, y) return V3(PK.X, 0, PK.Z) - KIERW * d + Y * y end
	KONTAKT = PK - (KIERW * cos(TYLP) - Y * sin(TYLP)) * (RP + 0.15)
	torSkoku = krzywa({ wzgledem(18.5, -22), wzgledem(16.0, -10), wzgledem(12.8, -1.5), wzgledem(8.6, PK.Y + 1.9), wzgledem(4.2, PK.Y + 2.2), KONTAKT })
	BASEN, BOKW = wzgledem(12.6, 0), KIERW:Cross(Y)
	-- 2. olbrzym nad bramką: zza bramki, nad poprzeczką, do morza po drugiej stronie, bliżej kamery
	STRONA = if psi < 0 then -1 else 1
	local function br(x, y, z) return BRAMA * V3(STRONA * x, y, z) end
	WEJSCIE, WYJSCIE = br(-SB - 7.2, 0, -6.6), br(SB + 6.4, 0, 0.8)
	torOlbrzyma, DLO = krzywa({ br(-SB - 12.3, -34, -9), br(-SB - 10.3, -12, -8), WEJSCIE, br(-SB - 1.0, 8.8, -5.4), br(0.3, 12.6, -3.4), br(SB + 1.6, 8.9, -1.2), WYJSCIE, br(SB + 8.6, -12, 1.2), br(SB + 10, -50, 1.4) })
	BOKO = ((WYJSCIE - WEJSCIE).Unit):Cross(Y)
	SO = { { OLBRZYM - 0.04, -DLO + 33 }, { OLBRZYM + 0.34, -DLO + 56 }, { OLBRZYM + 0.86, -DLO + 68.5 }, { WPADA, -DLO + 79 }, { WPADA + 0.72, -DLO + 115 } }
	-- 3. tor piłki: kopnięcie prosto w bramkę, z daleka nurkuje tuż przed strzelcem, dalej płynie do miejsca, z którego wyskoczy wieloryb
	START = S
	local x0 = min(0.30 * (PK * POZIOM - S).Magnitude, 13)
	local function naNosie(t) -- piłka na czubku nosa w wyskoku; głowa leży na krzywej tak jak w Wieloryb.luau
		local s0, k = klucze(WEJ, t, 2), Wieloryb.K * WS
		return torSkoku(s0) + (torSkoku(s0 - k) - torSkoku(s0 - 17 * k)).Unit * (RP + 0.15)
	end
	local D0, N0 = S + kier * x0, naNosie(WYNURZA)
	local dalej = (N0 - D0) * POZIOM
	local M2 = dalej.Magnitude
	local dr = { { U1, 0 }, { U1 + 0.14, 0.43 * x0 }, { NUREK, x0 }, { USZY, x0 + 0.14 * M2 }, { NUR2, x0 + 0.62 * M2 }, { WYNURZA, x0 + M2 } }
	local wy = { { U1, B0.Y }, { U1 + 0.15, 3.3 }, { NUREK, 0.1 }, { NUREK + 0.07, -1.5 }, { USZY - 0.02, -0.4 }, { USZY + 0.12, 1.45 }, { NUR2 - 0.10, 1.55 }, { NUR2 + 0.05, -1.4 }, { WYNURZA, N0.Y } }
	function tor(t)
		if t >= WYNURZA then return naNosie(t):Lerp(PK, gladko(KON - 0.08, KON, t)) end
		local d = klucze(dr, t, 2)
		return (if d <= x0 then S + kier * d else D0 + dalej * ((d - x0) / M2)) + Y * klucze(wy, t, 2)
	end
end
ustawMiejsce(0.5, B0 * POZIOM, F)
function M.miejsce(G, kier) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	mA = CF(G) * CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6), (mA * B0) * POZIOM, kier)
end
-- 3. (obrona) wieloryb wystawia z wody tylko oczy
local ZERKA = PK * POZIOM
local ZBOKU = -1 -- −1: z lewej strony kadru, 1: z prawej
local function zerka(bramkarz) -- między kamerą a bramką, po tej stronie, po której nie ma bramkarza z piłką
	local fw = ((PK - L.gdzieKamera()) * POZIOM).Unit
	local pr = fw:Cross(Y)
	local ok, r = pcall(function() return bramkarz:pilka(Czas.LAP + 0.35) end)
	ZBOKU = if ok and typeof(r) == "Vector3" and (r - PK):Dot(pr) < -2 then 1 else -1
	return PK * POZIOM + fw * 0.5 + pr * (7.8 * ZBOKU)
end

local function odcinek(s, a, b) return max(0, min(1, (s - a) / (b - a))) end

---------------------------------------------------------------- budowa
local E = L.E
local function plansza(n, ny, f) return L.plaskorzezba(n, 1, f, { ny = ny, lezy = true, tyl = 0 }) end
local GLEBIA = { RGB(18, 20, 88), RGB(24, 30, 122), RGB(34, 44, 164), RGB(46, 74, 214) }
local function szum(x, y) return sin(x * 5.1 + 1.3) * cos(y * 4.3 + 0.7) + 0.6 * sin(x * 9.7 - y * 7.9 + 2) end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc }, M)
	local function rzecz(m, n)
		m.Name, m.Transparency, m.Parent = n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	-- okno w głąb: jasny schodkowy brzeg, coraz ciemniejsze progi, w środku plamy mgławicy
	s.basen = rzecz(plansza(34, 34, function(x, y)
		local r = sqrt(x * x + y * y) + 0.035 * sin(5 * math.atan2(y, x) + 1)
		if r > 0.97 then return nil end
		if r > 0.90 then return E(TONY[if sin(16 * math.atan2(y, x)) > 0.1 then 1 else 2]), 0.012 end
		if r > 0.83 then return E(TONY[4]), 0.008 end
		local z = szum(x * 1.6, y * 1.6)
		return E(if r > 0.70 then GLEBIA[3] elseif z > 0.75 then RGB(76, 36, 158) elseif r > 0.52 then GLEBIA[2] else GLEBIA[1]), 0.004
	end), "Basen")
	if GOL then
		s.morze = rzecz(plansza(48, 48, function(x, y)
			local r = max(abs(x), abs(y)) * 0.6 + 0.4 * sqrt(x * x + y * y) + 0.02 * sin(9 * math.atan2(y, x))
			if r > 0.97 then return nil end
			if r > 0.93 then return E(TONY[2]), 0.0006 end
			if r > 0.89 then return E(TONY[4]), 0.0004 end
			local z = szum(x * 1.7, y * 1.7)
			return E(if z > 0.95 then RGB(96, 44, 180) elseif z > 0.55 then RGB(52, 34, 150) elseif z < -0.8 then GLEBIA[3] elseif z < -0.35 then GLEBIA[2] else GLEBIA[1]), 0.0002
		end), "Morze")
	end
	s.oko, s.zrenica = rzecz(Mix.czesc(DaneO, "Oko"):Clone(), "WielkieOko"), rzecz(Mix.czesc(DaneO, "Zrenica"):Clone(), "WielkaZrenica")
	s.w = Wieloryb.nowy(dom)
	s.pl = Mix.roj(dom, 112, TONY, {}) -- płaskie płytki na tafli: gwiazdy w głębi, cień, pęknięcie murawy
	s.kl = Mix.roj(dom, 112, TONY, { obr = OS }) -- krople i fale: zwykłe klocki
	for i, c in TONY do s.kl.barwy[i] = c end
	for _, x in s.kl.cz do x.m.Material = Enum.Material.SmoothPlastic end
	s.roj = Mix.roj(dom, 52, TONY, { obr = OS }) -- świecące iskry
	s.gw = Mix.roj(dom, 18, { TONY[8], TONY[7], TONY[2] }, { wzor = "krzyz" })
	for _, r in { s.kl, s.roj, s.gw } do -- małe kostki maleją do zera na drodze między kamerą i piłką: piłkę widać przez każdy plusk i wybuch
		local dawna = r.kostka
		function r.kostka(x, p, bok, ton)
			local c = if s.pil then s:_czysto(L.P(p)) else 1
			if c > 0.05 and (type(bok) == "number" or bok.X * c > 0.02) then dawna(x, p, bok * c, ton) end
		end
	end
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(140, 214, 255), 26, 0, false, s.lampaZ
	s.lampa = l
	return s
end
function M:_czysto(p) -- 0: kostka w punkcie p (na boisku) zasłania piłkę, 1: nie przeszkadza
	local k = L.gdzieKamera()
	local ku = self.pil - k
	local D_ = ku.Magnitude
	local u = ku / D_
	local gl = (p - k):Dot(u)
	if gl > D_ + 0.4 or gl < 0.5 then return 1 end
	return gladko(RP + 0.15, RP + 1.05, (p - k - u * gl).Magnitude * D_ / gl)
end
function M:_poloz(k, rozm, cf)
	local jest = rozm ~= nil
	if k.wl ~= jest then
		k.wl = jest
		k.m.Transparency = if jest then 0 else 1
	end
	if not jest then return end
	k.m.Size = rozm
	L.stan(k.m, cf)
end
function M:schowaj()
	for _, r in { self.pl, self.kl, self.roj, self.gw, self.w } do r:schowaj() end
	for _, k in { self.basen, self.oko, self.zrenica } do self:_poloz(k) end
	if GOL then self:_poloz(self.morze) end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- okno w głąb
local function podTafla(p, h) -- punkt pod murawą → miejsce na tafli, przez które widzi go kamera, i jak bardzo maleje
	local k = L.gdzieKamera()
	local q = (k.Y - h) / max(1, k.Y - p.Y)
	return k + (p - k) * q, q
end
function M:_okno(C, Ro, t, n, ziarno) -- tafla i gwiazdy w głębi; C na boisku
	if Ro < 0.2 then return self:_poloz(self.basen) end
	local b = self.basen.b
	self:_poloz(self.basen, V3(b.X * Ro, b.Y * 4, b.Z * Ro), CF(C.X, 0.045, C.Z) * KAT(0, 0.06 * sin(0.9 * t), 0))
	self:_gwiazdy(C, t, n, ziarno, Ro * 1.7, function(q) return 1 - gladko(0.70, 0.84, ((q - C) * POZIOM).Magnitude / Ro) end)
end
function M:_gwiazdy(C, t, n, ziarno, zas, widac, duze)
	local pl = self.pl
	for i = 1, n do
		local a, r = i * 2.39996, zas * sqrt((i - 0.5) / n)
		local gl = 1.5 + 9 * los(i, ziarno)
		local q, k = podTafla(V3(C.X + r * cos(a) + 0.5 * t, -gl, C.Z + r * sin(a)), 0.075)
		local w = (duze or 1) * (0.34 + 0.50 * los(i, ziarno + 1)) * (0.8 + 0.2 * sin(2.2 * t + 3 * i)) * widac(q)
		pl:grupa(q, CFrame.identity)
		if w > 0.05 then pl:kostka(q, V3(w * 1.25 * k + 0.05, 0.04, w * 1.25 * k + 0.05), if i % 5 == 0 then 7 elseif i % 3 == 0 then 1 else 2) end
	end
end

-- CIEŃ: wieloryb widziany z góry, przepływa pod oknem i patrzy złotymi oczami. Rzędy płytek w poprzek ciała, przycięte do brzegu okna, więc nic nie wystaje na murawę.
local CIEN = { -- rząd od nosa do ogona: połowa szerokości ciała, potem płetwa (albo ucho, albo płat ogona) od–do
	{ 1.3 }, { 2.0 }, { 2.4 }, { 2.6, 2.6, 3.6 }, { 2.7, 2.7, 4.3 }, { 2.7, 2.7, 3.5 }, { 2.7 }, { 2.6, 2.6, 4.4 }, { 2.5, 2.5, 5.8 }, { 2.3, 3.0, 6.8 }, { 2.1, 4.4, 7.2 }, { 1.8, 5.8, 7.2 }, { 1.5 }, { 1.2 }, { 0.9 }, { 0.8 },
	{ 0.8, 0.8, 1.9 }, { 0.8, 0.8, 3.4 }, { 0, 0.9, 4.6 }, { 0, 2.4, 5.2 }, { 0, 4.0, 5.2 },
}
function M:_cien(C, Ro, t)
	local x = udzial(CIEN0, CIEN1, t)
	if x <= 0 or x >= 1 then return end
	local fw = ((C - L.gdzieKamera()) * POZIOM).Unit
	local kier = (fw * 0.30 + fw:Cross(Y) * 0.95).Unit -- w prawo i trochę w głąb ekranu
	local bok = kier:Cross(Y)
	local KR = 0.92 -- długość rzędu
	local nos = C + kier * mix(-Ro, Ro + #CIEN * KR, x)
	local pl, RR = self.pl, Ro * 0.86
	local obr = CFrame.fromMatrix(ZERO, bok, Y, -kier)
	pl:grupa(C, obr)
	local function pas(wz, od, do_, y, ton, dl)
		if abs(wz) + dl / 2 > RR then return end
		local ch = sqrt(RR * RR - (abs(wz) + dl / 2) ^ 2)
		local a, b = max(-ch, od), min(ch, do_)
		if b - a > 0.15 then
			local s = C + kier * wz + bok * ((a + b) / 2)
			pl:kostka(V3(s.X, y, s.Z), V3(b - a, 0.05, dl), ton)
		end
	end
	for i, d in CIEN do
		local u = i / #CIEN
		local wz = (nos - C):Dot(kier) - (i - 0.5) * KR
		local fala = 1.3 * u * u * sin(7 * u - 11 * x)
		if d[2] and d[2] <= d[1] + 0.01 then pas(wz, fala - d[3], fala + d[3], 0.12, 4, KR * 1.02) -- płat zrośnięty z ciałem
		else
			if d[1] > 0 then pas(wz, fala - d[1], fala + d[1], 0.12, 4, KR * 1.02) end
			if d[2] then for z = -1, 1, 2 do pas(wz, fala + min(z * d[2], z * d[3]), fala + max(z * d[2], z * d[3]), 0.12, 4, KR * 1.02) end end
		end
		if i >= 6 and i <= 15 then pas(wz, fala - d[1] * 0.42, fala + d[1] * 0.42, 0.15, 3, KR * 1.02) end -- jaśniejszy grzbiet
		if i == 3 then for z = -1, 1, 2 do pas(wz, fala + z * 1.5 - 0.5, fala + z * 1.5 + 0.5, 0.16, 7, KR) end end -- oczy
	end
end
-- WIELKIE OKO pod boiskiem: otwiera się, szuka piłki, a tuż przed kopnięciem źrenica zwęża się w szparkę
function M:_wielkieOko(C, t)
	local otw = sprezyscie(udzial(OKO0, OKO0 + 0.42, t)) * (1 - gladko(OKO1 - 0.22, OKO1, t))
	otw *= 1 - 0.92 * exp(-((t - 2.28) / 0.055) ^ 2) -- jedno mrugnięcie
	if otw < 0.04 then
		self:_poloz(self.oko)
		return self:_poloz(self.zrenica)
	end
	local gl = 2.2 + 2.5 * gladko(U1, OKO1, t)
	local p, k = podTafla(V3(C.X, -gl, C.Z), 0.12)
	local fw = ((p - L.gdzieKamera()) * POZIOM).Unit
	local pr = fw:Cross(Y)
	local w = 11.5 * k * mix(0.8, 1, gladko(OKO0, OKO0 + 0.4, t)) * (1 + 0.05 * gladko(SZPARA, SZPARA + 0.15, t))
	local obr = CFrame.fromMatrix(ZERO, -pr, fw)
	local b = self.oko.b
	self:_poloz(self.oko, V3(b.X * w, b.Y * w * 1.22 * otw, b.Z * 0.6), obr + p)
	local zr = klucze({ { OKO0, 0.45 }, { OKO0 + 0.35, 0.86 }, { SZPARA - 0.1, 0.74 }, { SZPARA + 0.08, 0.34 }, { OKO1, 0.30 } }, t, 2)
	local ku = (self.pil - p) * POZIOM
	ku = pr * math.clamp(ku:Dot(pr) * 0.18, -1.3, 1.3) + fw * math.clamp(ku:Dot(fw) * 0.10, -0.5, 0.5)
	b = self.zrenica.b
	self:_poloz(self.zrenica, V3(b.X * w * zr, b.Y * w * 1.22 * otw * 1.04, b.Z * 0.6), obr + p + ku + Y * 0.04)
end

-- PIŁKA POD TAFLĄ: pod murawą nic nie widać, więc zanurzona piłka spłaszcza się na tafli w obraz, który z kamery wygląda jak piłka w głębi, ze złotą łuną i świetlnym śladem.
function M:_podWoda(t)
	local p = self.pil
	if t < U1 + 0.1 or t > KON or p.Y > 0.9 then return end
	local z = udzial(0.9, -0.3, p.Y)
	local gl = if p.Y < 0 then -1.5 * (1 - exp(p.Y / 1.5)) else p.Y -- głębiej niż 1,5 studa piłka już nie maleje
	local kam = L.gdzieKamera()
	local q, k = V3(p.X, gl, p.Z), 1
	if gl < 0.25 then q, k = podTafla(q, 0.25) end
	local fw = ((q - kam) * POZIOM).Unit
	local dl = mix(1, min(3.2, 1 / max(0.2, -(q - kam).Unit.Y)), z) -- rozciągnięcie w głąb kadru, żeby spłaszczona dalej była okrągła
	local obr = CFrame.fromMatrix(ZERO, fw:Cross(Y), Y)
	local m, b = self.sc.pilka.m, self.sc.pilka.b * (2 * RP)
	m.Size = V3(b.X * k, b.Y * mix(1, 0.05, z), b.Z * k * dl)
	m.CFrame = CF(q) * obr * (if z > 0.6 then CFrame.identity else self.sc.pilka.m.CFrame.Rotation:Lerp(CFrame.identity, z / 0.6))
	if z < 0.5 then return end
	local pl, s = self.pl, gladko(0.5, 1, z) * (1 + 0.10 * sin(31 * t))
	pl:grupa(q, obr)
	for i, w in { { 3.3, 1.5, 7 }, { 1.5, 3.3, 7 }, { 2.6, 2.6, 7 }, { 2.7, 1.2, 8 }, { 1.2, 2.7, 8 }, { 2.1, 2.1, 8 } } do -- schodkowa złota tarcza
		pl:kostka(V3(q.X, 0.13 + 0.012 * i, q.Z), V3(w[1] * k * s, 0.02, w[2] * k * dl * s), w[3])
	end
	for i = 1, 9 do -- ślad światła
		local t0 = t - 0.018 * i
		if t0 > NUREK + 0.02 then
			local h = tor(t0)
			if h.Y < 0.2 then
				local r = podTafla(V3(h.X, max(-1.5, h.Y), h.Z), 0.12)
				local w = 1.3 * (1 - i / 10) * s
				pl:grupa(r, obr)
				pl:kostka(r, V3(w, 0.03, w * dl), if i < 4 then 8 elseif i < 7 then 7 else 1)
			end
		end
	end
end
-- KTOŚ PATRZY Z GŁĘBI: gdy piłka nurkuje drugi raz, w czarnej toni zapalają się dwa złote oczy, a kocia głowa rośnie, bo wypływa prosto na kamerę
local GLOWA = { { -3.4, 1.7 }, { -2.6, 2.9 }, { -1.8, 3.6 }, { -1.0, 4.0 }, { -0.2, 4.1 }, { 0.6, 4.1 }, { 1.4, 3.9 }, { 2.2, 3.5 } } -- wysokość rzędu, połowa szerokości
function M:_zGlebi(C, Ro, t)
	local x = udzial(NUR2 - 0.02, SKOK + 0.06, t)
	if x <= 0 or x >= 1 then return end
	local kam = L.gdzieKamera()
	local fw = ((C - kam) * POZIOM).Unit
	local pr = fw:Cross(Y)
	local dl = min(3, 1 / max(0.2, -(C - kam).Unit.Y))
	local w = mix(0.75, 1.2, x * x) * min(1, Ro / 6)
	C += fw * (1.2 * w * dl) -- piłka wpada pod nos, oczy zostają nad nią
	local obr = CFrame.fromMatrix(ZERO, pr, Y)
	local pl = self.pl
	pl:grupa(C, obr)
	local RR = Ro * 0.80
	local function pole(a, b, y0, y1, h, ton) -- prostokąt w układzie pyska, przycięty do brzegu okna
		local v0, v1 = max(-RR, y0 * w * dl), min(RR, y1 * w * dl)
		if v1 - v0 < 0.1 then return end
		local ch = sqrt(max(0, RR * RR - max(abs(v0), abs(v1)) ^ 2))
		local u0, u1 = max(-ch, a * w), min(ch, b * w)
		if u1 - u0 < 0.1 then return end
		local p = C + pr * ((u0 + u1) / 2) + fw * ((v0 + v1) / 2)
		pl:kostka(V3(p.X, h, p.Z), V3(u1 - u0, 0.02, v1 - v0), ton)
	end
	for i, d in GLOWA do pole(-d[2], d[2], d[1], d[1] + 0.82, 0.095, if i > 5 then 3 else 4) end
	local otw = sprezyscie(udzial(NUR2 + 0.02, NUR2 + 0.14, t))
	for z_ = -1, 1, 2 do
		for i = 0, 2 do pole(min(z_ * (1.6 + 0.35 * i), z_ * (3.6 - 0.15 * i)), max(z_ * (1.6 + 0.35 * i), z_ * (3.6 - 0.15 * i)), 3.0 + 0.9 * i, 3.95 + 0.9 * i, 0.095, 4) end -- uszy
		local a, b = min(z_ * 0.7, z_ * 3.1), max(z_ * 0.7, z_ * 3.1)
		pole(a, b, -0.2 - 1.0 * otw, -0.2 + 0.9 * otw, 0.108, 7) -- oko: złota tęczówka, jasny dół, szparka
		pole(a + 0.35, b - 0.35, -0.2 - 1.35 * otw, -0.2 + 1.25 * otw, 0.114, 7)
		pole(a + 0.35, b - 0.35, -0.2 - 0.95 * otw, -0.2 - 0.25 * otw, 0.120, 8)
		pole(z_ * 1.9 - 0.32, z_ * 1.9 + 0.32, -0.2 - 1.2 * otw, -0.2 + 1.1 * otw, 0.126, 6)
	end
end

---------------------------------------------------------------- plusk: korona kropli i kręgi na tafli; C na boisku
function M:_plusk(C, e, sila, n, ziarno, kier, r0) -- r0: promień tego, co wpada albo wyskakuje
	if e <= 0 or e > 1.3 then return end
	local kl = self.kl
	kl:grupa(C, OS)
	for i = 1, n do
		local a, b = los(i, ziarno), los(i, ziarno + 3.3)
		local war = i % 3 -- trzy wieńce: wysoki wąski, średni, niski szeroki
		local f = (i + 0.4 * a) / n * TAU * 3
		local vy = (if war == 0 then 13 elseif war == 1 then 9.5 else 6.5) * (0.85 + 0.3 * b) * min(1.35, sqrt(sila))
		local vr = (if war == 0 then 1.6 elseif war == 1 then 3.6 else 6.2) * (0.8 + 0.4 * a) * sqrt(sila)
		local g = 21
		local y = vy * e - g / 2 * e * e
		if y > -0.3 then
			local r = (r0 or 0.5 * sila) + 0.35 * war * sila + vr * e
			local p = C + V3(cos(f) * r, y, sin(f) * r) + (kier or ZERO) * e
			local zyc = 2 * vy / g
			local g_ = if war == 0 then self.roj else kl
			if war == 0 then g_:grupa(C, OS) end
			g_:kostka(p, (0.42 + 0.42 * a) * min(1.4, sqrt(sila)) * min(1, e * 16) * (1 - gladko(0.45, 0.88, e / zyc)), if war == 0 then 1 + i % 2 elseif war == 1 then 2 + i % 3 else 3 + i % 2)
		end
	end
end
function M:_kregi(C, e, R1, n, ton, dlugo)
	local x = e / (dlugo or 0.8)
	if x <= 0 or x >= 1 then return end
	Mix.pierscien(self.kl, n, CF(C.X, 0.12, C.Z) * OS, mix(0.6, R1, wyjscie(x, 2)), V3(1, 0.55, 1) * (0.85 * min(1, x * 8) * (1 - gladko(0.35, 1, x))), ton or 2, { kat = 3 })
end

---------------------------------------------------------------- pęknięcie murawy za płynącą piłką
function M:_szczelina(t)
	if t < NUREK or t > 5.3 then return end
	local pl, kl = self.pl, self.kl
	local glowa = min(t, SKOK - 0.06)
	local N = 15
	local znika = gladko(4.5, 5.2, t)
	local W = {}
	for i = 0, N do W[i] = tor(NUREK + (SKOK - 0.06 - NUREK) * i / N) * POZIOM end
	L.naBoisku(function() for i = 1, N do
		local x = (i - 0.5) / N
		local tt = NUREK + (SKOK - 0.06 - NUREK) * x
		if tt < glowa and x > znika then
			local dl = W[i] - W[i - 1]
			local p, kier = (W[i] + W[i - 1]) / 2, if dl.Magnitude > 1e-3 then dl.Unit else F
			local swiezo = gladko(0, 0.10, glowa - tt) * gladko(znika - 0.02, znika + 0.10, x)
			local sz = (3.6 + 1.0 * (i % 2)) * swiezo
			local bok = kier:Cross(Y)
			local obr = CFrame.fromMatrix(ZERO, bok, Y, -kier)
			pl:grupa(p, obr)
			if sz > 0.1 then
				pl:kostka(V3(p.X, 0.05, p.Z), V3(sz + 0.7, 0.05, dl.Magnitude * 1.03), 2)
				pl:kostka(V3(p.X, 0.075, p.Z), V3(sz, 0.05, dl.Magnitude * 1.05), if i % 3 == 0 then 5 else 6)
			end
			local e = t - tt - 0.02
			if e > 0 and e < 0.55 then -- murawa odskakuje na boki
				kl:grupa(p, obr)
				for z = -1, 1, 2 do
					local y = 5.5 * e - 11 * e * e
					kl:kostka(p + bok * (z * (sz / 2 + 0.5 + 3.4 * e)) + Y * max(0.15, 0.2 + y), (0.62 + 0.3 * los(i, z)) * min(1, e * 20) * (1 - gladko(0.25, 0.55, e)), if i % 2 == 0 then 1 else 3)
				end
			end
		end
	end end)
end

---------------------------------------------------------------- wieloryb: gdzie jest i co robi
function M:_wieloryb(t)
	local w = self.w
	if t > USZY - 0.10 and t < NUR2 + 0.14 then -- uszy tną murawę, piłka jedzie między nimi
		local p, d = tor(t), tor(t + 0.02)
		local kier = ((d - p) * POZIOM).Unit
		local gl = p.Y - RP - 0.45 - 8.4 * Wieloryb.K * WS -- czubek głowy pod piłką
		local nos = V3(p.X, gl, p.Z) + kier * (10 * Wieloryb.K * WS)
		w:ustaw(function(s) return nos + kier * s + Y * (0.36 * (s + 10 * Wieloryb.K * WS)) end, 0, WS, { bok = kier:Cross(Y), uszy = -16 - 4 * sin(30 * t), zrenica = 0, zloz = 40 })
		return
	end
	if t > SKOK - 0.12 and t < (if GOL then NURKUJE + 0.42 else PCHA + 0.62) then
		local e = t - KON
		local s0 = klucze(WEJ, t, 2)
		local wal = gladko(KON, KON + 0.5, t)
		if e > 0 then s0 = -0.9 * exp(-7 * e) * abs(sin(16 * e)) + 0.10 * sin(t * 19) * wal - 0.5 * wal * (1 - zryw(t)) * (0.5 + 0.5 * sin(3.1 * t)) * 0.4 end
		local dol, glowa, pysk = 0, nil, 3 + 9 * zryw(t) * wal
		if t < KON then pysk = 24 * gladko(SKOK, SKOK + 0.2, t) * (1 - gladko(4.86, 4.98, t)) end
		if GOL then
			local x = udzial(NURKUJE, NURKUJE + 0.40, t)
			dol = 17 * x * x
			s0 -= 3.4 * wyjscie(x, 2)
			glowa = KAT(rad(-34 * wyjscie(x, 2)), 0, 0)
		else
			local x = udzial(PCHA, PCHA + 0.6, t)
			dol = 17 * x * x
			s0 -= 6 * wyjscie(x, 2)
			glowa = KAT(rad(26 * wyjscie(min(1, x * 2.5), 2) * (1 - x)), 0, 0)
			if x > 0 then pysk = 16 end
		end
		w:ustaw(function(s)
			local fala = 0.30 * wal * sin(4.2 * t + 0.45 * s) * min(1, max(0, s0 - s) / 5)
			return torSkoku(s) + Y * (fala - dol)
		end, s0, WS, {
			bok = (BOKW + Y * (0.10 * wal * sin(2.3 * t))).Unit, pysk = pysk, glowa = glowa, uszy = -30 * wal - 8 * wal * sin(23 * t) * zryw(t),
			pletwy = if t < KON then 40 * gladko(SKOK, 4.7, t) * (1 - gladko(4.8, KON, t)) else 26 * sin(6.5 * t) * wal, zrenica = if not GOL and t > PCHA then 1 else 0.1, oko = 1 - 0.35 * zryw(t),
		})
		return
	end
	if GOL then
		if t > PCHA - 0.34 and t < PCHA + 0.55 then return self:_ogon(t, PK - KIERW * 6.4, { { PCHA - 0.34, -1 }, { PCHA - 0.10, PK.Y + 4.4 }, { PCHA + 0.02, PK.Y + 3.2 }, { PCHA + 0.14, PK.Y + 4.0 }, { PCHA + 0.52, -3 } }, { { PCHA - 0.34, 0 }, { PCHA - 0.13, -6.0 }, { PCHA - 0.09, -6.2 }, { PCHA, 2.0 }, { PCHA + 0.04, 1.8 }, { PCHA + 0.20, -5.5 }, { PCHA + 0.5, -8 } }) end
		if t > OLBRZYM and t < WPADA + 0.75 then
			local s0 = klucze(SO, t, 2)
			local e = t - OLBRZYM
			w:ustaw(torOlbrzyma, s0, OS_, {
				bok = (BOKO + Y * (0.22 * sin(pi * udzial(0, 1.5, e)))).Unit, pysk = 20 * gladko(0.25, 0.45, e) * (1 - gladko(1.2, 1.45, e)), uszy = -10, zrenica = 0.75 * gladko(0.4, 0.7, e), pletwy = 34 * sin(2.6 * e - 0.6),
			})
			return
		end
	else
		local od = PCHA + 0.50
		if t > od and t < od + 1.95 then -- tylko oczy nad wodą; mruga, puszcza fontannę, chowa się
			local e = t - od
			local fw = ((L.gdzieKamera() - ZERKA) * POZIOM).Unit
			local kier = (fw + fw:Cross(Y) * (0.62 * ZBOKU)).Unit
			local wyn = sprezyscie(udzial(0, 0.45, e)) * (1 - gladko(1.55, 1.9, e))
			local y = -0.35 + 0.10 * sin(3 * t) - 6.5 * (1 - wyn)
			local mrug = max(exp(-((e - 0.75) / 0.06) ^ 2), exp(-((e - 0.98) / 0.06) ^ 2))
			local C = V3(ZERKA.X, y, ZERKA.Z)
			w:ustaw(function(s) return C + kier * s + Y * (0.24 * s) end, 14 * Wieloryb.K * WS, WS, { bok = kier:Cross(Y), zrenica = 1, oko = 1 - 0.9 * mrug, uszy = -34 + 20 * gladko(0.9, 1.3, e), zloz = 30 })
			return
		end
		if t > od + 1.95 and t < 14.45 then return self:_ogon(t, ZERKA, { { od + 1.95, -1 }, { od + 2.25, 6.4 }, { 14.1, 6.2 }, { 14.45, -2.5 } }, nil) end
	end
	w:schowaj()
end
-- sam ogon nad taflą, reszta ciała pionowo pod boiskiem. wys: wysokość ogona; macha: wychylenie wzdłuż KIERW (nil = macha na do widzenia)
function M:_ogon(t, G, wys, macha)
	local H = klucze(wys, t, 2)
	local A = if macha then klucze(macha, t, 2) else 2.6 * sin(9 * (t - wys[1][1])) * gladko(wys[2][1] - 0.1, wys[2][1] + 0.1, t)
	local s0 = Wieloryb.DLUGOSC * WS - H
	G = G * POZIOM
	local fw = ((G - L.gdzieKamera()) * POZIOM).Unit
	local bok = (-fw:Cross(Y) + fw * 0.35).Unit
	self.w:ustaw(function(s)
		local h = -s
		local x = max(0, h) / 8
		return G + Y * h + KIERW * (A * x ^ 1.5)
	end, s0, WS, { bok = bok, zloz = 60 })
end

---------------------------------------------------------------- gwiazdozbiór: krople lecą w niebo i układają się w kota-wieloryba
local OBRYS = { { 9.6, -0.2 }, { 8.4, 2.8 }, { 7.6, 6.2 }, { 5.8, 3.8 }, { 4.2, 6.4 }, { 2.8, 3.8 }, { -2.4, 2.8 }, { -7.0, 0.8 }, { -11.0, 3.8 }, { -9.4, 0.2 }, { -11.0, -2.8 }, { -6.8, -0.8 }, { -0.6, -3.0 }, { 6.4, -2.6 }, { 6.6, 0.9 } }
local LINIE = { { 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 5 }, { 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 9 }, { 9, 10 }, { 10, 11 }, { 11, 12 }, { 12, 13 }, { 13, 14 }, { 14, 1 } }
function M:_gwiazdozbior(t)
	local e = t - GWIAZDOZBIOR
	if e < 0 or e > 2.0 then return end
	local kam = L.gdzieKamera()
	local fw = ((PK - kam) * POZIOM).Unit
	local pr = fw:Cross(Y)
	local C = kam * POZIOM + fw * ((BRAMA * V3(0, 0, -14) - kam):Dot(fw)) + pr * 3.0 + Y * 13.8
	local znika = 1 - gladko(1.35, 1.9, e)
	local obr = CFrame.lookAlong(ZERO, -fw)
	local pkt = {}
	for i, d in OBRYS do
		local x = wyjscie(udzial(0.02 * i, 0.32 + 0.02 * i, e), 3)
		local cel = C + pr * (d[1] * 1.42) + Y * (d[2] * 1.42 + 0.25 * sin(2 * t + d[1] * 0.4) + 1.5 * gladko(1.2, 1.9, e))
		local skad = V3(mix(WYJSCIE.X, cel.X, 0.4 + 0.6 * los(i, 5)), 0, mix(WYJSCIE.Z, cel.Z, 0.5))
		local p = skad:Lerp(cel, x)
		pkt[i] = { p, x }
		self.gw:grupa(p, obr)
		self.gw:kostka(p, (if i == 15 then 3.0 else 2.1) * (0.6 + 0.4 * x) * znika * (0.92 + 0.12 * sin(5 * t + 2 * i)), if i % 4 == 0 then 3 elseif i % 2 == 0 then 1 else 2)
	end
	for i, l in LINIE do
		local a, b = pkt[l[1]], pkt[l[2]]
		local x = gladko(0.36 + 0.02 * i, 0.50 + 0.02 * i, e) * znika
		if x > 0.05 then
			local d = b[1] - a[1]
			local p = a[1] + d * (0.5 * x)
			self.roj:grupa(p, CFrame.lookAlong(ZERO, d))
			self.roj:kostka(p + fw * 0.3, V3(0.40, 0.40, max(0.1, (d.Magnitude - 1.7) * x)), if i % 2 == 0 then 3 else 2)
		end
	end
end

function M:ustaw(t, r)
	local d2 = t - TE
	local gol = d2 >= 0
	local br, roj, kl, pl, gw, w = self.sc.bramka, self.roj, self.kl, self.pl, self.gw, self.w
	br:ustaw(HIT, if gol then klucze(UGI, t, 2) else 0, if gol then 0.30 * min(1, d2 * 12) * exp(-2.0 * d2) * (1 - gladko(1.7, 2.6, d2)) else 0, d2 * 13)
	br:swiec(if gol then 0.5 * gladko(0, 0.10, d2) * (1 - gladko(1.2, 2.4, d2)) else 0, TONY[3])
	for _, x in { roj, kl, pl, gw } do x:zacznij() end
	self.p = r.p
	if not GOL and t > PCHA then ZERKA = zerka(self.sc.bramkarz) end
	local C1 = tor(NUREK) * POZIOM -- piłka wpadnie prosto w źrenicę
	local pil = L.P(r.p)
	self.pil = pil
	self:_szczelina(t)
	self:_wieloryb(t)
	L.naBoisku(function()
		-- 1. puknięcie, okno, cień, oko
		local C0 = pil * POZIOM
		if t < U1 then for i = 0, 1 do self:_kregi(C0, t - PUK - 0.10 * i, 4.2 + 3.2 * i, 22, if i == 1 then 3 else 2, 0.50) end end
		if t < NUR2 - 0.05 then
			local Ro = 10.2 * sprezyscie(udzial(OKNO, OKNO + 0.55, t)) * (1 - gladko(U1 + 0.38, NUR2 - 0.08, t))
			self:_okno(C1, Ro, t, 30, 3)
			if Ro > 3 then self:_cien(C1, Ro, t) end
			self:_wielkieOko(C1, t)
		else
			local konc = if GOL then PCHA + 0.55 else 14.8
			local Ro = 7.6 * sprezyscie(udzial(NUR2 - 0.04, NUR2 + 0.24, t)) * (1 - gladko(konc - 0.45, konc, t))
			local C = BASEN:Lerp(if GOL then PK * POZIOM - KIERW * 6 else ZERKA, if GOL then gladko(NURKUJE, PCHA - 0.2, t) else gladko(PCHA, PCHA + 0.6, t))
			self:_okno(C, Ro, t, 26, 8)
			if t < SKOK + 0.06 then self:_zGlebi(C, Ro, t) end
			-- piana kłębi się na brzegu okna, z którego wychodzi wieloryb
			local pi_ = gladko(SKOK - 0.15, SKOK + 0.1, t) * (1 - gladko(konc - 0.85, konc - 0.45, t))
			if pi_ > 0.05 then
				kl:grupa(C, OS)
				for i = 1, 18 do
					local a = i / 18 * TAU
					local f = 0.5 + 0.5 * sin(3.1 * t + 2.1 * i)
					kl:kostka(C + V3(cos(a), 0, sin(a)) * (Ro * (0.93 + 0.05 * f)) + Y * (0.15 + 0.35 * f), (0.50 + 0.42 * f) * pi_, ({ 1, 3, 1, 2 })[i % 4 + 1])
				end
			end
			self:_poloz(self.oko)
			self:_poloz(self.zrenica)
		end
		-- 2. pluski
		self:_plusk(C1, t - NUREK, 1.0, 24, 11)
		self:_kregi(C1, t - NUREK, 5.5, 20, 2)
		self:_plusk(BASEN, t - SKOK, 1.9, 36, 21, KIERW * 2, 3.4)
		self:_kregi(BASEN, t - SKOK, 11, 26, 2)
		if GOL then
			self:_plusk(BASEN + KIERW * 3, t - NURKUJE - 0.18, 1.0, 24, 31)
			self:_plusk(PK * POZIOM - KIERW * 5.4, t - PCHA + 0.28, 0.9, 18, 41)
			self:_final(t)
		else
			self:_plusk(BASEN + KIERW * 3, t - PCHA - 0.32, 1.1, 30, 31, nil, 2.6)
			local e = t - PCHA - 1.45 -- fontanna
			if e > 0 and e < 0.85 then
				local p = w.glowa and w.glowa * V3(0, 9.5 * Wieloryb.K * WS, -5 * Wieloryb.K * WS) or ZERKA
				Mix.plomien(kl, 30, p, Y, 7.5 * sin(pi * udzial(0, 0.85, e)) ^ 0.6 + 0.1, 1.9, 1.5 * t, 5, { 1, 1, 2, 3 })
			end
		end
		-- 3. w siłowaniu krople lecą przy każdym pchnięciu
		for i, s in PCHNIECIA do self:_plusk(BASEN + KIERW * 4, t - s, 0.8, 18, 60 + i) end
	end)
	L.naBoisku(function() self:_podWoda(t) end)
	-- uderzenie w obronę
	local e = t - KON
	if e > 0 and e < 1.2 then
		Mix.pierscien(kl, 20, CFrame.lookAlong(PK, BZ + Y * 0.25) * KAT(pi / 2, 0, 0), mix(2.2, 6.8, wyjscie(min(1, e / 0.5), 3)), 0.7 * (1 - gladko(0.35, 1, e / 0.5)), function(_, j) return ({ 1, 2, 3 })[j % 3 + 1] end, { kat = 3 })
		Mix.wybuch(roj, 22, PK, e, { zas = 5.5, zyc = 0.85, bok = 0.46, kier = BZ * 2.4 + Y * 1.6, ziarno = 3, ton = { 2, 3, 7, 1 } })
	end
	if GOL then
		e = t - PCHA
		if e > 0 and e < 1 then
			Mix.pierscien(kl, 18, CFrame.lookAlong(PK, BZ + Y * 0.2) * KAT(pi / 2, 0, 0), mix(2.2, 6.0, wyjscie(min(1, e / 0.45), 3)), 0.7 * (1 - gladko(0.35, 1, e / 0.45)), function(_, j) return if j % 2 == 0 then 1 else 7 end, { kat = 3 })
			Mix.wybuch(roj, 16, PK, e, { zas = 4.5, zyc = 0.7, bok = 0.42, kier = BZ * -3, ziarno = 4, ton = { 7, 8, 2 } })
		end
	end
	-- gwiezdny pył z tafli wokół kotka
	if t < U1 + 0.2 then
		local s = gladko(OKNO + 0.2, OKNO + 0.8, t) * (1 - gladko(U1 - 0.1, U1 + 0.15, t))
		gw:grupa(B0, OS)
		for i = 1, 8 do
			local x = (0.35 * t + i / 8) % 1
			local a = i * 2.4
			gw:kostka(U.O + (F * cos(a) + R * sin(a)) * (2.6 + 1.6 * los(i, 2)) + Y * (0.2 + 5 * x), 0.85 * s * gladko(0, 0.15, x) * (1 - gladko(0.6, 1, x)), i % 3 + 1)
		end
	end
	-- złote gwiazdy jak na kaflu: wyskakują razem z wielorybem i krążą za nim w siłowaniu
	if t > SKOK and t < PCHA + 0.3 then
		local e = t - SKOK
		local s = gladko(0, 0.12, e) * (1 - gladko(PCHA - 0.1, PCHA + 0.3, t))
		L.naBoisku(function()
			local fw = ((PK - L.gdzieKamera()) * POZIOM).Unit
			gw:grupa(PK, CFrame.lookAlong(ZERO, -fw))
			for i = 1, 12 do
				local a, b, c = los(i, 21), los(i, 22), los(i, 23)
				local cel = PK * POZIOM - KIERW * (2 + 15 * a) + fw * (4.5 + 3 * c) + Y * (6.5 + 7.5 * b)
				local p = BASEN:Lerp(cel, wyjscie(min(1, e / 0.7), 3)) + V3(0, 0.35 * sin(1.7 * t + 3 * i), 0)
				gw:kostka(p, (1.0 + 1.5 * c) * s * (0.8 + 0.2 * sin(4.3 * t + 2.2 * i)), if i % 5 == 0 then 3 elseif i % 2 == 0 then 1 else 2)
			end
		end)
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
	for _, x in { roj, kl, pl, gw } do x:skoncz() end
	self.lampaZ.CFrame = L.W(CF(r.p * POZIOM + V3(0, max(1.2, r.p.Y + 1), 0)))
	local bs = 0.6 * gladko(OKNO, OKO0, t) * (1 - gladko(PCHA, PCHA + 0.4, t))
	for _, z in { { OKO0, 0.8 }, { NUREK, 0.8 }, { SKOK, 1.0 }, { KON, 1.0 }, { OLBRZYM, 1.4 } } do
		local q = t - z[1]
		if q > -0.03 and q < 1 then bs = max(bs, z[2] * min(1, (q + 0.03) * 24) * exp(-4 * max(0, q))) end
	end
	self.lampa.Brightness = bs
end

---------------------------------------------------------------- FINAŁ: boisko = morze gwiazd, olbrzym przeskakuje nad bramką
local MORZE = BRAMA * V3(0, 0, 0) * POZIOM
function M:_final(t)
	local e = t - PCHA
	local ro = wyjscie(udzial(0.02, 0.55, e), 2) * (1 - gladko(14.0, 14.7, t))
	if e < 0 or ro < 0.02 then
		self:_poloz(self.morze)
	else
		local b, S = self.morze.b, 34 * ro
		self:_poloz(self.morze, V3(b.X * S, b.Y * 34, b.Z * S), CF(MORZE.X, 0.035, MORZE.Z) * BRAMA.Rotation)
		self:_gwiazdy(MORZE + BZ * 2, t, 40, 17, 25, function(q)
			local v = BRAMA:PointToObjectSpace(q)
			return 1 - gladko(0.80, 0.9, max(abs(v.X), abs(v.Z)) / S)
		end, 1.7)
		if e < 0.8 then self:_kregi(MORZE, e, 20, 26, 2, 0.7) end
	end
	self:_plusk(WEJSCIE, t - OLBRZYM - 0.02, 2.6, 34, 71, (WYJSCIE - WEJSCIE).Unit * 3, 4.6)
	self:_plusk(WYJSCIE, t - WPADA - 0.03, 2.8, 38, 81, nil, 5.0)
	self:_kregi(WYJSCIE, t - WPADA - 0.03, 16, 24, 2, 0.9)
	-- krople spadają z ciała
	local kl = self.kl
	for i = 1, 30 do
		local t0 = OLBRZYM + 0.22 + 0.043 * i
		local q = t - t0
		if q > 0 and q < 0.95 then
			local s = klucze(SO, t0, 2) - (4 + 22 * los(i, 6))
			local p = torOlbrzyma(s) + BOKO * (3.5 * (los(i, 7) - 0.3)) - Y * (2.2 + 9 * q * q)
			if p.Y > 0.2 then
				kl:grupa(p, OS)
				kl:kostka(p, (0.5 + 0.6 * los(i, 8)) * min(1, q * 10) * (1 - gladko(0.5, 0.95, q)), 1 + i % 4)
			end
		end
	end
	self:_gwiazdozbior(t)
end

function M:sila(t)
	local s = 0.12 * gladko(OKNO, OKO0, t) * (1 - gladko(PCHA, PCHA + 0.3, t))
	for _, z in { { OKO0, 0.35, 5 }, { NUREK, 0.3, 7 }, { SKOK, 0.4, 6 }, { KON, 0.5, 6 }, { OLBRZYM, 0.9, 6 } } do
		local e = t - z[1]
		if e > -0.05 then s = max(s, z[2] * (if e < 0 then gladko(-0.05, 0, e) else exp(-e * z[3]))) end
	end
	return s
end
return M
