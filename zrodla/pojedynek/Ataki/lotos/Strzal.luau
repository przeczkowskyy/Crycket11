--!native
--!optimize 2
-- STRZAŁ „SILENT LOTUS” (SECRET): siła przez ciszę. Świat gaśnie do czerni, zostaje kotek w białym płaszczu na czarnym lustrze wody. Spada jeden czerwony płatek,
-- kotek z zamkniętymi oczami dotyka piłki, a ona sunie po cienkiej białej linii; za nią kręgi na wodzie i białe płatki. W siłowaniu pod piłką powoli otwiera się mały lotos.
-- Gol: lotos zamyka się i znika, piłka bez dźwięku wchodzi w siatkę, czerwony płatek dotyka wody i nad bramką rozkwita ogromny biały lotos, a potem światło zalewa cały świat.
-- Kotek stoi do niego tyłem i nawet się nie ogląda. Obrona: lotos traci płatki, czerwony ląduje na wodzie ostatni, czerń odpływa.
-- CZERŃ to podłoga i ściany z siatek widocznych tylko od środka (szkatułka), ustawione w miejscu bramki. LUSTRO: pod murawą niczego nie widać, więc odbicie jest prawdziwe
-- (te same części odwrócone w pionie), ale przysunięte i pomniejszone względem kamery: na ekranie wygląda tak samo, a leży nad podłogą (doKamery).
-- Płatek i środek kwiatu: modele/skille/lotos.py, kotek: lotos_kot.py. Umowa: KONTRAKT.md. Z obrony strzał bierze tylko U.PK.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Bramka = require(script.Parent.Bramka)
local Dane = require(script.Parent.DaneLotosu)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, max, min, exp, pi, sqrt, rad, abs, floor = math.sin, math.cos, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.floor
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
-- 1 biel, 2 biel z lilą, 3 lila, 4 lila w wodzie, 5 ciemna lila w wodzie, 6 złoto, 7 jasne złoto, 8 czerwień, 9 czerń wody, 10 złoto w wodzie
local TONY = { RGB(255, 253, 248), RGB(236, 226, 252), RGB(198, 180, 240), RGB(112, 98, 160), RGB(58, 50, 92), RGB(255, 196, 82), RGB(255, 232, 176), RGB(222, 40, 62), RGB(9, 8, 16), RGB(150, 106, 56) }
local WODA = 0.05 -- wysokość tafli
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local GASNIE, SCIANY, CZARNO = 0.42, 0.95, 1.50 -- czerń rozlewa się po ziemi, podnosi się na niebo, wszystko zgasło
local LINIA = 1.45 -- biała linia rysuje się przez cały kadr
local SPADA, LADUJE = 1.25, 2.42 -- czerwony płatek: leci, dotyka wody
local PLATEK2 = TE + 0.30 -- (gol) drugi raz: dotyka wody i to otwiera lotos
local ROZKWIT = TE + 0.32
local SWIATLO = TE + 1.02 -- światło rusza z serca lotosu i zalewa świat
local DZIEN = if GOL then 14.30 else 12.95 -- czerń odpływa
local RP, B0, T, F, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }

---------------------------------------------------------------- tor piłki: policzony na boisku (tor), do układu sceny wraca przez doSceny() (te same liczby 0,16 i 0,86 co w Klocki.luau)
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
-- START: piłka przed dotknięciem (na ziemi), KIER: kierunek lotu, BOK: w prawo od lotu (tu stoi kamera), DROGA: ile studów do obrony. Wszystko na boisku.
local START, KIER, BOK, DROGA = B0 * POZIOM, F, U.R, mD
local drogi
local WYSP = { { U1, RP + WODA }, { 4.36, RP + WODA }, { 4.62, mix(RP, PK.Y, 0.30) }, { 4.86, mix(RP, PK.Y, 0.88) }, { KON, PK.Y } } -- przy bramce piłka unosi się, jakby nic nie ważyła
local function droga(t) return klucze(drogi, t, 2) end
local function tor(t) return START + KIER * droga(t) + Y * klucze(WYSP, t, 2) end
local function zryw(t)
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.40, s, t) * (1 - gladko(s + 0.1, s + 0.5, t))) end
	return w
end
local UGI = { { TE - 0.06, 0 }, { TE + 0.16, 0.85 }, { TE + 0.60, 0.55 }, { TE + 1.10, 0 } } -- siatka ugina się miękko, jak zasłona
local OPADA = { { TE, HIT.Y, 0 }, { TE + 0.16, HIT.Y, -0.7 }, { TE + 0.9, RP + WODA, 0.9 }, { TE + 1.3, RP + WODA, 1.3 }, { 16, RP + WODA, 1.5 } } -- czas, wysokość, głębokość
local NIES0, NIES1 = 14.35, WRACA
local function wSiatce(t) return BRAMA * V3(HIT.X, klucze(OPADA, t, 2), HIT.Z + RP + klucze(OPADA, t, 3)) end
function M.pilka(t)
	local C = V3(B0.X, RP + WODA, B0.Z)
	if t <= U1 then return C
	elseif t <= KON then return doSceny(tor(t))
	elseif t <= PCHA then return PK + Y * (0.05 * sin(2.4 * t)) * gladko(KON, KON + 0.6, t) * (1 - gladko(PCHA - 0.4, PCHA, t)) - BZ * (0.22 * zryw(t))
	elseif not GOL then return C end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.1) end
	if t < NIES0 then return wSiatce(t) end
	return wSiatce(NIES0):Lerp(C, gladko(NIES0, NIES1, t)) + Y * (3 * sin(pi * udzial(NIES0, NIES1, t)))
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0 }, { 3.6, 0.8 }, { KON, 3.4 }, { PCHA, 4.4 }, { TE, 5.6 }, { TE + 1.3, 2 * pi }, { NIES0, 2 * pi }, { NIES1, 4 * pi }, { D, 4 * pi } }
	else { { 0, 0 }, { U1, 0 }, { 3.6, 0.8 }, { KON, 3.4 }, { PCHA, 4.4 }, { Czas.LAP, 6 }, { Czas.RZUT, 6 }, { WRACA, 4 * pi }, { D, 4 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(U.R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = if GOL then { { ROZKWIT + 0.10, 0.42 }, { ROZKWIT + 0.42, 0.20 } } else {} -- cisza nie trzęsie kamerą

---------------------------------------------------------------- kamera: z boku i nisko, żeby linia szła przez cały kadr, a pod nią było lustro
local KATY -- { czas, kąt od kierunku lotu w stronę BOK (180 = za kotkiem), odległość, wysokość, na jaką wysokość patrzy, gdzie w poziomie kadru jest cel (−1 … 1), ile studów za piłką jest cel }
local STR = 1 -- −1: scena odbita w lustrze
local SZEROKO = 30.8 -- połowa szerokości czarnej szkatułki
local OBROT = 0 -- o ile kamera obchodzi bramkę w siłowaniu, żeby stać po stronie BOK
local FINAL_KAT = 0.10
local function kier(k) return KIER * cos(rad(k)) + BOK * sin(rad(k)) end
local function wBoisku(p)
	local q = BRAMA:PointToObjectSpace(p)
	return abs(q.X) < 30.5 and q.Z < 100
end
local function bezpiecznie(G, k, d) -- najbliższy kąt, przy którym kamera nie wychodzi za płot
	for i = 0, 100, 4 do
		for z = -1, 1, 2 do
			local a = k + i * z
			if a > 20 and a < 176 and wBoisku(G + kier(a) * d) then return a end
		end
	end
	return 170
end
local function ciasno(G, k, d) return abs(bezpiecznie(G, k, d) - k) end -- o ile stopni kamera musi zejść ze swojego miejsca
local function kadr(G, k, d, h, y, x0, pol)
	local dir = kier(k)
	local bok = (-dir):Cross(Y)
	G -= bok * (x0 * pol * d)
	return G + dir * d + Y * h, G + Y * y
end
function M.ujecie(t, cf, _, pol)
	if t > 15.2 then return cf end
	local c2, l2
	if t < 5.35 then
		local a = {}
		for i = 2, 7 do a[i] = klucze(KATY, t, i) end
		local G = START + KIER * ((if t <= U1 then 0 else droga(min(t, KON))) - a[7])
		c2, l2 = kadr(G, a[2], a[3], a[4], a[5], a[6], pol)
		local q = BRAMA:PointToObjectSpace(c2)
		c2 += BX * (math.clamp(q.X, -30.4, 30.4) - q.X) -- nigdy za płotem
	end
	-- przy bramce: zwykła kamera pojedynku, trochę niżej
	local ob = OBROT * (1 - gladko(14.0, 15.1, t))
	if ob ~= 0 then cf = CF(PK) * KAT(0, ob, 0) * CF(-PK) * cf end
	local p, cel = cf.Position, cf.Position + cf.LookVector * 20
	local niz = gladko(4.4, 5.2, t) * (1 - gladko(14.0, 15.1, t))
	p -= Y * (1.3 * niz)
	cel -= Y * (0.5 * niz)
	if c2 then
		local x = gladko(4.42, 5.30, t)
		p, cel = c2:Lerp(p, x), l2:Lerp(cel, x)
	end
	if GOL then
		local x = gladko(PCHA - 0.15, ROZKWIT + 0.10, t) * (1 - gladko(14.35, 15.1, t))
		if x > 0 then
			local dir = BZ * cos(FINAL_KAT) + BX * sin(FINAL_KAT)
			local d = 31.5 + 4.5 * gladko(ROZKWIT - 0.1, ROZKWIT + 1.0, t)
			local G = BRAMA * V3(0.4, 0, 0)
			local a, b = G + dir * d + Y * 3.6, G + Y * mix(6.0, 9.4, gladko(TE - 0.1, ROZKWIT + 0.5, t))
			-- kotek: z lewej, blisko kamery, tyłem do bramki
			local praw = (-dir):Cross(Y)
			local miejsce = (G + dir * d) * POZIOM - dir * 19 - praw * (0.60 * min(pol, 0.80) * 19)
			local przod = (dir + praw * 0.42).Unit
			Kot.SCENA = { miejsce, przod, przod:Cross(Y) }
			p, cel = p:Lerp(a, x), cel:Lerp(b, x)
		end
	end
	return CFrame.lookAt(p, cel)
end

local function ustawMiejsce(S, k)
	START, KIER, BOK = S * POZIOM, k, V3(-k.Z, 0, k.X)
	-- kamera stoi po prawej stronie lotu; gdy tam jest płot (strzał spod prawej krawędzi), cała scena jest odbita: kamera, kotek i łapa po lewej
	local e0 = (PK * POZIOM - START):Dot(k)
	STR = if ciasno(START, 88, 16) + ciasno(START, 56, 17) + ciasno(START + k * (e0 - 5), 88, 17) > 60 then -1 else 1
	BOK *= STR
	Kot.STRONA = STR
	DROGA = (PK * POZIOM - START):Dot(k)
	SZEROKO = math.clamp(abs(BRAMA:PointToObjectSpace(START - k * 3.2).X) + 1.6, 30.8, 33) -- strzał spod płotu: ściana musi stać za kotkiem
	local e = DROGA
	drogi = { { U1, 0 }, { 3.26, 0.30 }, { 3.56, 1.9 }, { 3.80, 3.6 }, { 4.02, mix(3.6, e - 6.4, 0.5) }, { 4.24, e - 6.4 }, { 4.50, e - 4.2 }, { 4.80, e - 1.2 }, { KON, e } }
	local fi = math.atan2(-k:Dot(BX), -k:Dot(BZ))
	local a1, a2 = bezpiecznie(START, 56, 17), max(bezpiecznie(START, 88, 16), bezpiecznie(START + k * (e - 5), 88, 17))
	local a3 = max(a2, 180 + STR * math.deg(fi) - 64) -- przed bramką kamera nie może stanąć za jej linią
	KATY = {
		{ 0.00, 170, 17.0, 7.6, 2.6, 0.26, 1.5 }, { 0.30, 168, 17.0, 7.4, 2.5, 0.28, 1.5 },
		{ 1.40, a1 + 6, 16.6, 3.4, 1.7, 0.44, 1.2 }, { 2.62, a1, 14.6, 2.7, 1.5, 0.42, 1.1 },
		{ 3.15, mix(a1, a2, 0.70), 13.2, 2.6, 1.6, 0.06, 0.6 }, { 3.72, mix(a1, a2, 0.75), 15.0, 2.4, 1.6, -0.30, 0 }, { 4.35, a3, 16.5, 2.8, 2.0, -0.34, 0 }, { 5.35, a3, 18.0, 3.6, 3.0, -0.1, 0 },
	}
	if STR < 0 then -- w odbiciu kotek jest na prawo od piłki, a bramka nadjeżdża z lewej
		for i, x in { 0.10, 0.10, 0.22, 0.20, -0.14, -0.40, -0.26, 0.06 } do KATY[i][6] = x end
	end
	local psi = math.clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- tak ustawia kamerę init.luau
	OBROT = (if STR > 0 then min(fi + 0.68, 0.6) else max(fi - 0.68, -0.6)) - psi
	FINAL_KAT = 0.10 * (if fi < 0 then -1 else 1)
end
ustawMiejsce(B0, F)
function M.miejsce(G, k) -- woła init.luau, gdy strzał dostaje miejsce na boisku
	mA = CF(G) * CFrame.lookAlong(ZERO, k) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	ustawMiejsce(mA * B0, k)
end

---------------------------------------------------------------- lustro
local kam = V3(0, 3, 20) -- kamera na boisku, ustawia ją ustaw()
local function doKamery(p, q) return kam + (p - kam) * q end -- przysunięte do kamery i tyle samo razy mniejsze: na ekranie bez zmian
local function ileBlizej(h, r) return min(1, (kam.Y - WODA - 0.03) / max(0.1, kam.Y + h + r)) end -- h: głębokość środka pod taflą, r: promień

---------------------------------------------------------------- lotos: { kąt na ekranie (0 w górę, + w prawo), ile wnętrze patrzy w górę, długość, szerokość, głębokość ku kamerze, opóźnienie, czerwony }
local KWIAT = {
	{ -84, 34, 18.5, 0.95, 0.6, 0.02 }, { 84, 34, 18.5, 0.95, 0.6, 0.04 }, -- dolne, rozłożone nad taflą
	{ -58, 26, 19.0, 1.12, 0.0, 0.09 }, { 58, 26, 19.0, 1.12, 0.0, 0.07 },
	{ -30, 20, 18.6, 1.12, -1.4, 0.16 }, { 30, 20, 19.6, 1.24, -1.0, 0.30, true }, -- tylne; jeden czerwony
	{ 0, 16, 18.8, 1.10, -2.2, 0.13 },
	{ -46, 34, 13.0, 1.25, 2.6, 0.20 }, { 46, 34, 13.0, 1.25, 2.6, 0.22 }, { 0, 22, 9.6, 1.35, 2.2, 0.26 }, -- przednie, krótsze
}

---------------------------------------------------------------- budowa
local E = L.E
local CZERN = E(RGB(8, 7, 15))
local PASY = { { 0.075, RGB(255, 250, 226) }, { 0.15, RGB(255, 232, 160) }, { 0.26, RGB(255, 208, 108) }, { 0.40, RGB(255, 178, 92) }, { 0.56, RGB(246, 142, 116) }, { 0.72, RGB(206, 112, 160) }, { 0.87, RGB(138, 92, 198) }, { 1.0, RGB(70, 52, 132) } } -- słońce za lotosem: ciepłe, żeby biały kwiat był na nim naprawdę biały
local function pas(r) -- barwa słońca w ułamku promienia
	for _, p in PASY do if r < p[1] then return E(p[2]) end end
	return nil
end
local function krag(n, f) return L.plaskorzezba(n, 1, f, { lezy = true, tyl = false }) end
local function szkatulka() -- ściany widoczne tylko od środka; w układzie bramki, góra jest postrzępiona w schodki, bo podnosi się jak przypływ. Wysokość 1.
	local em = L.siatka()
	L.naroza(em, 110)
	local k = { em:AddColor(Color3.new(1, 1, 1), 1) } -- barwę nadaje część: czerń, a przy świetle barwa słońca
	local function sciana(a, b, y0, y1, ton) -- widać ją od strony, po której a jest z lewej
		local v = { em:AddVertex(a + Y * y0), em:AddVertex(b + Y * y0), em:AddVertex(b + Y * y1), em:AddVertex(a + Y * y1) }
		em:SetFaceColors(em:AddTriangle(v[1], v[2], v[3]), { k[ton], k[ton], k[ton] })
		em:SetFaceColors(em:AddTriangle(v[1], v[3], v[4]), { k[ton], k[ton], k[ton] })
	end
	-- za bramką ściana ma wnękę na podwórko obron (|x| < 10.85); po bokach i nad wnęką stoi bliżej, bo krainy wieszają tam szyldy, latarnie i tęczę
	local X, A, Z, Z0, Z1 = 32.3, 10.85, -11.7, -17.4, 106.6
	local rogi = { V3(-X, 0, Z1), V3(-X, 0, -5.5), V3(-29.6, 0, Z), V3(-A, 0, Z), V3(-A, 0, Z0), V3(A, 0, Z0), V3(A, 0, Z), V3(29.6, 0, Z), V3(X, 0, -5.5), V3(X, 0, Z1) }
	for i, a in rogi do -- od środka patrząc idziemy w prawo
		local b = rogi[i % 10 + 1]
		local n = max(1, math.round((b - a).Magnitude / 8))
		for j = 1, n do sciana(a:Lerp(b, (j - 1) / n), a:Lerp(b, j / n), 0, if i >= 4 and i <= 6 then 0.32 else 0.80 + 0.20 * floor(4 * los(j, i)) / 3, 1) end
	end
	sciana(V3(-A, 0, Z), V3(A, 0, Z), 0.23, 1, 1)
	local m = L.czesc(em, Enum.Material.Neon, 0)
	return m
end
local function stopien() -- czarne stopnie po bokach podwórka za bramką: zasłaniają niski płot; w układzie bramki, wysokość 1
	local em = L.siatka()
	L.naroza(em, 40)
	local c = em:AddColor(Color3.new(1, 1, 1), 1)
	local function pole(a, b, d, e)
		local v = { em:AddVertex(a), em:AddVertex(b), em:AddVertex(d), em:AddVertex(e) }
		em:SetFaceColors(em:AddTriangle(v[1], v[2], v[3]), { c, c, c })
		em:SetFaceColors(em:AddTriangle(v[1], v[3], v[4]), { c, c, c })
	end
	local A, X, Z0, Z1 = 10.8, 32.4, -17.5, -0.55
	for z = -1, 1, 2 do
		local l, p = if z < 0 then -X else A, if z < 0 then -A else X
		pole(V3(l, 0, Z1), V3(p, 0, Z1), V3(p, 1, Z1), V3(l, 1, Z1)) -- przód
		pole(V3(l, 1, Z1), V3(p, 1, Z1), V3(p, 1, Z0), V3(l, 1, Z0)) -- wierzch
		if z < 0 then pole(V3(p, 0, Z1), V3(p, 0, Z0), V3(p, 1, Z0), V3(p, 1, Z1)) else pole(V3(l, 0, Z0), V3(l, 0, Z1), V3(l, 1, Z1), V3(l, 1, Z0)) end -- bok od strony bramki
	end
	for z = -1, 1, 2 do -- słupek w rogu boiska: zasłania chorągiewkę
		local a, b, h = z * 31.5 - 0.95, z * 31.5 + 0.95, 1.42
		pole(V3(a, 0, 0.9), V3(b, 0, 0.9), V3(b, h, 0.9), V3(a, h, 0.9))
		if z < 0 then pole(V3(b, 0, 0.9), V3(b, 0, -1.2), V3(b, h, -1.2), V3(b, h, 0.9)) else pole(V3(a, 0, -1.2), V3(a, 0, 0.9), V3(a, h, 0.9), V3(a, h, -1.2)) end
		pole(V3(a, h, 0.9), V3(b, h, 0.9), V3(b, h, -1.2), V3(a, h, -1.2))
	end
	return L.czesc(em, Enum.Material.Neon, 0)
end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, kwiat = {}, odb = {}, kregi = {} }, M)
	local function rzecz(m, n)
		m.Name, m.Transparency, m.Parent = n, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	local cz = E(TONY[9])
	s.tafla = rzecz(krag(44, function(x, y) return if x * x + y * y < 1 then cz else nil, 0 end), "Tafla")
	s.sciany, s.stopien = rzecz(szkatulka(), "Czern"), rzecz(stopien(), "CzernStopien")
	local bialy = E(TONY[2])
	for i = 1, 7 do -- kręgi na wodzie: jeden rząd pikseli
		s.kregi[i] = rzecz(if i == 1 then krag(56, function(x, y)
			local r = sqrt(x * x + y * y)
			return if r < 0.99 and r > 0.93 then bialy else nil, 0.02
		end) else s.kregi[1].m:Clone(), "Krag" .. i)
	end
	for i, k in KWIAT do s.kwiat[i] = rzecz(Mix.czesc(Dane, if k[7] then "Czerwony" else "Bialy"):Clone(), "Platek" .. i) end
	s.czerwony = rzecz(Mix.czesc(Dane, "Czerwony"):Clone(), "CzerwonyPlatek")
	s.preciki = rzecz(Mix.czesc(Dane, "Preciki"):Clone(), "Preciki")
	if GOL then
		local function slonce(x, y)
			local r = sqrt(x * x + y * y)
			return pas(r), 0
		end
		s.swiatlo = rzecz(L.plaskorzezba(48, 1, slonce, { tyl = false }), "Swiatlo")
		s.swiatloW = rzecz(krag(48, slonce), "SwiatloNaWodzie")
	end
	s.roj = Mix.roj(dom, 92, TONY, {})
	s.pl = Mix.roj(dom, 48, TONY, {})
	local wzor = L.plaskorzezba(5, 0.5, function(x, y) -- drobny płatek: kilka kostek w dwóch tonach
		local z = ({ ".ab..", "aabb.", "aaabb", ".aabb", "..ab." })[3 - math.round(y * 5)]:sub(math.round(x * 5) + 3, math.round(x * 5) + 3)
		return if z == "a" then Color3.new(1, 1, 1) elseif z == "b" then Color3.new(0.80, 0.78, 0.86) else nil, 0.13
	end)
	for i, x in s.pl.cz do
		local m = if i == 1 then wzor else wzor:Clone()
		m.Name, m.Transparency, m.Parent = "Platek", 1, dom
		x.m:Destroy()
		x.m = m
	end
	-- odbicie kotka: kopie jego części; lewa ręka w lustrze ma kształt prawej
	local czesci = {}
	for _, c in sc.kot.cz do czesci[c.k] = c.m end
	local function odbicie(m, wzor)
		local k = wzor:Clone()
		local x = rzecz(k, "Odbicie")
		x.zr, x.r = m, 0
		table.insert(s.odb, x)
		return x
	end
	for _, c in sc.kot.cz do
		local inna = if c.k:find("Left") then c.k:gsub("Left", "Right") elseif c.k:find("Right") then c.k:gsub("Right", "Left") else c.k
		odbicie(c.m, czesci[inna] or c.m).m.Color = RGB(118, 108, 150)
	end
	for _, o in sc.kot.oczy do for _, n in { "lid", "a", "b" } do
		local x = odbicie(o[n], o[n])
		x.oko, x.m.Color = true, o[n].Color:Lerp(RGB(40, 32, 66), 0.55)
	end end
	s.odbPilki = rzecz(sc.pilka.m:Clone(), "OdbiciePilki")
	Mix.barwa(s.odbPilki.m, RGB(128, 118, 172))
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 246, 238), 24, 0, false, s.lampaZ
	s.lampa = l
	return s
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
	self.roj:schowaj()
	self.pl:schowaj()
	for _, k in { self.tafla, self.sciany, self.stopien, self.czerwony, self.preciki, self.odbPilki } do self:_poloz(k) end
	for _, g in { self.kregi, self.kwiat, self.odb } do for _, k in g do self:_poloz(k) end end
	if GOL then
		self:_poloz(self.swiatlo)
		self:_poloz(self.swiatloW)
	end
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- czerń
function M:_czern(t)
	local koniec = if GOL then gladko(DZIEN, DZIEN + 0.35, t) else gladko(DZIEN, DZIEN + 0.9, t)
	local ro = 135 * udzial(GASNIE, 1.32, t) ^ 2.2 * (1 - koniec) ^ 1.6
	local C = if t < 7 then START else BRAMA * V3(0, 0, 0)
	if ro < 0.3 then self:_poloz(self.tafla) else self:_poloz(self.tafla, V3(self.tafla.b.X * ro, 0.1, self.tafla.b.Z * ro), CF(C.X, WODA, C.Z)) end
	local h = 62 * gladko(SCIANY, CZARNO, t) * (1 - (if GOL then koniec else gladko(DZIEN, DZIEN + 0.55, t)))
	if h < 0.2 then
		self:_poloz(self.sciany)
		self:_poloz(self.stopien)
	else
		self:_poloz(self.sciany, V3(self.sciany.b.X * mix(SZEROKO, 30.8, gladko(4.2, 4.6, t)) / 32.3, self.sciany.b.Y * h, self.sciany.b.Z), BRAMA * CF(0, WODA - 0.1, 0))
		self:_poloz(self.stopien, V3(self.stopien.b.X, self.stopien.b.Y * min(3.0, h), self.stopien.b.Z), BRAMA * CF(0, WODA - 0.1, 0))
	end
	local jas = self.zalew or 0 -- światło lotosu dochodzi do ścian: zmieniają się w te same pasy co słońce
	for i, k in { self.sciany, self.stopien } do
		local c = CZERN
		if jas > 0 then c = pas((if i == 1 then 40 else 28) / max(1, jas)) or CZERN end
		if k.c ~= c then k.c, k.m.Color = c, c end
	end
	self.mrok = gladko(GASNIE + 0.2, 1.3, t) * (1 - koniec)
	return ro
end
function M:_krag(i, C, r, g) -- krąg na wodzie; g: jasność 0–1 (ciemniejąc, znika w czerni)
	local k = self.kregi[i]
	if not C or r < 0.1 or g < 0.04 then return self:_poloz(k) end
	k.m.Color = Color3.new(g, g, g)
	self:_poloz(k, V3(k.b.X * r, k.b.Y * 3, k.b.Z * r), CF(C.X, WODA + 0.004 * i, C.Z))
end

---------------------------------------------------------------- lustro: kotek i piłka
function M:_odbicia(t)
	local jest = t > 1.0 and t < 3.95
	for _, x in self.odb do
		local m = x.zr
		if not jest or (x.oko and m.Transparency > 0.5) then
			self:_poloz(x)
		else
			local cf, r = m.CFrame, m.Size
			local p, a, b, c = cf.Position, cf.XVector, cf.YVector, cf.ZVector
			local h = p.Y - WODA
			local pr = if x.oko then 0.9 else min(r.X, r.Y, r.Z) * 0.36
			if x.oko then h += 0 end
			local q = max(0.27, ileBlizej(h, pr))
			local S = V3(1, -1, 1)
			self:_poloz(x, r * q, CFrame.fromMatrix(doKamery(V3(p.X, WODA - h, p.Z), q), -(a * S), b * S, c * S))
		end
	end
	if jest then -- drobna fala: ciemne poziome kreski przecinają odbicie kotka
		local C = START - KIER * 3
		local bok = Y:Cross(((kam - C) * POZIOM).Unit)
		self.roj:grupa(C, CFrame.lookAlong(ZERO, bok))
		for i = 1, 6 do
			self.roj:kostka(doKamery(C + bok * (0.7 * sin(1.3 * t + 2 * i)) + Y * (WODA - 0.35 - 0.62 * i - 0.08 * sin(1.7 * t + i)), 0.262), V3(0.02, 0.10 + 0.05 * (i % 2), 6.5) * 0.262, 9)
		end
	end
	-- piłka: póki może przykryć ją odbicie kotka, stoi tuż przed kamerą, pomniejszona
	local pil = self.pil
	local m = self.sc.pilka.m
	local h = pil.Y - WODA
	if self.mrok > 0.5 and t < 5.2 then
		local cf = m.CFrame
		local S = V3(1, -1, 1)
		local q = if jest then 0.265 else ileBlizej(h, RP)
		self:_poloz(self.odbPilki, self.odbPilki.b * (2 * RP * q), CFrame.fromMatrix(doKamery(V3(pil.X, WODA - h, pil.Z), q), -(cf.XVector * S), cf.YVector * S, cf.ZVector * S))
		if jest then
			m.Size, m.CFrame = m.Size * 0.24, cf.Rotation + doKamery(pil, 0.24)
		end
	else
		self:_poloz(self.odbPilki)
	end
end

---------------------------------------------------------------- płatki w powietrzu i na wodzie (jadą razem z piłką, więc lot wygląda na powolny z każdego miejsca), linia
function M:_platek(p, w, ton, i, t) -- drobny płatek powoli się obraca; razem z odbiciem
	if w < 0.05 then return end
	local pl = self.pl
	local ku = (kam - p) * POZIOM
	local obr = CFrame.lookAlong(ZERO, -ku) * KAT(0.5 * sin(1.1 * t + i), 0.6 * sin(0.8 * t + 2 * i), 0.7 * t * (if i % 2 == 0 then 1 else -1) + i)
	pl:grupa(p, obr)
	pl:kostka(p, w, ton)
	local h = p.Y - WODA
	if h > 0.15 then
		local q = ileBlizej(h, w * 0.6)
		local o = doKamery(V3(p.X, WODA - h, p.Z), q)
		pl:kostka(o, w * q, if ton == 8 then 5 else 4)
	end
end
function M:_linia(t, C, bok, sila) -- cienka biała linia przez cały kadr, na niej kilka leżących płatków; C: punkt pod piłką, bok: kierunek linii
	if sila < 0.02 then return end
	local roj = self.roj
	roj:grupa(C, CFrame.lookAlong(ZERO, bok))
	local dl = 46 * sila
	roj:kostka(V3(C.X, WODA + 0.05, C.Z), V3(0.085, 0.07, 2 * dl), 1)
	local suw = 0.9 * t
	for i = 1, 16 do
		local x = ((i * 3.1 + 1.7 * los(i, 4) - suw) % 48) - 24
		if abs(x) < dl then
			local w = (0.16 + 0.26 * los(i, 5)) * gladko(24, 20, abs(x)) * (1 - 0.7 * exp(-(x / 1.4) ^ 2))
			roj:kostka(C + bok * x + Y * (WODA + 0.05 + w * 0.3), V3(w, w * 0.8, w * 1.5), if i % 3 == 0 then 3 else 2)
		end
	end
end
function M:_czerwonyPlatek(p, w, przechyl, t)
	local k = self.czerwony
	if not p or w < 0.05 then return self:_poloz(k) end
	local ku = ((kam - p) * POZIOM).Unit
	local pr = Y:Cross(ku)
	local cf = CFrame.fromMatrix(p, pr, Y) * KAT(0, 0, przechyl) * KAT(-0.9, 0, 0) * CF(0, -w * 0.45, 0)
	self:_poloz(k, k.b * w, cf)
end

---------------------------------------------------------------- kwiat: C środek, ku kierunek do kamery, skala 1 = wielki; otw(i) 0 pąk … 1 rozkwit
function M:_kwiat(C, ku, skala, otw, t, precik)
	local pr = Y:Cross(ku)
	for i, d in KWIAT do
		local k = self.kwiat[i]
		local x = otw(d, i)
		if not x or skala < 0.02 then
			self:_poloz(k)
			continue
		end
		local f, g = rad(d[1] * mix(0.05, 1, x) + 1.6 * sin(1.3 * t + 1.7 * i) * x), rad(d[2])
		local dl = d[3] * mix(0.62, 1, x) * skala
		local gora = (Y * cos(f) + pr * sin(f) - ku * (0.10 + 0.04 * sin(1.1 * t + i))).Unit
		local w = Y - gora * gora.Y
		local n = ku * cos(g) + (if w.Magnitude > 0.01 then w.Unit * sin(g) else ZERO)
		n = (n - gora * n:Dot(gora)).Unit
		self:_poloz(k, V3(k.b.X * dl * d[4] * mix(0.8, 1, x), k.b.Y * dl, k.b.Z * dl), CFrame.fromMatrix(C + ku * (d[5] * skala) + gora * (0.5 * skala), gora:Cross(n), gora))
	end
	if precik and precik > 0.03 then
		local w = 7.5 * skala * precik
		self:_poloz(self.preciki, self.preciki.b * w, CFrame.fromMatrix(C + ku * (1.4 * skala) - Y * (1.2 * skala), pr, Y))
	else
		self:_poloz(self.preciki)
	end
end
-- odbicie kwiatu na wodzie: poziome pasy światła jak na kaflu skilla, leżą płasko na tafli przed kwiatem
function M:_pasy(C, ku, szer, n, krok, sila, t, zloto)
	if sila < 0.03 then return end
	local roj = self.roj
	local pr = Y:Cross(ku)
	roj:grupa(C, CFrame.lookAlong(ZERO, pr))
	for j = 1, n do
		local d = (j - 0.4) * krok
		local G = V3(C.X, WODA + 0.05, C.Z) + ku * d
		local fala = 0.5 + 0.5 * sin(1.7 * t + 2.3 * j)
		local w = szer * (1 - 0.75 * (j / (n + 1)) ^ 1.3) * (0.80 + 0.2 * fala) * sila
		local g = krok * (0.34 + 0.16 * fala)
		local sr = w * 0.24 * (0.8 + 0.4 * fala)
		roj:kostka(G + pr * (0.3 * sin(j * 2.1)), V3(g, 0.04, sr * 2), if j < 3 then 7 elseif j < 6 then 6 else 10)
		for z = -1, 1, 2 do
			local a = w * (0.30 + 0.06 * sin(j * 1.7 + z))
			roj:kostka(G + pr * (z * (sr + 0.6 + a)), V3(g * 0.8, 0.04, max(0.05, a * 2 - 0.4)), if j < 4 then 3 elseif j < 7 then 4 else 5)
		end
	end
end

function M:ustaw(t, r)
	kam = L.gdzieKamera()
	local roj, pl = self.roj, self.pl
	roj:zacznij()
	pl:zacznij()
	self.pil = L.P(r.p)
	local d2 = t - TE
	self.sc.bramka:ustaw(HIT, if d2 > -0.06 then klucze(UGI, t, 2) else 0, 0, 0)
	self.sc.bramka:swiec(if GOL then 0.35 * gladko(ROZKWIT, ROZKWIT + 0.5, t) * (1 - gladko(13.6, 14.3, t)) else 0, TONY[7])
	L.naBoisku(function() self:_wszystko(t) end)
	roj:skoncz()
	pl:skoncz()
	self.lampaZ.CFrame = CF(self.pil + Y * 2.5 + ((kam - self.pil) * POZIOM).Unit * 3)
	self.lampa.Brightness = 0.7 * self.mrok
end
local function promien(t) -- jak daleko doszło światło lotosu
	local x = udzial(SWIATLO - 0.75, SWIATLO + 0.95, t)
	return 7 * gladko(0, 0.42, x) + 128 * udzial(0.42, 1, x) ^ 2.0
end
function M:_wszystko(t)
	self.zalew = if GOL and t > ROZKWIT and t < DZIEN + 0.3 then promien(t) else 0
	self:_czern(t)
	self:_odbicia(t)
	local pil = self.pil
	local G = pil * POZIOM
	local ku = ((kam - G) * POZIOM).Unit
	local pr = Y:Cross(ku)
	local kr = 0
	local function krag_(C, e, trwa, R, g)
		kr += 1
		if kr > #self.kregi then return end
		local x = e / trwa
		if x <= 0 or x >= 1 then return self:_krag(kr) end
		self:_krag(kr, C, mix(0.4, R, wyjscie(x, 1.7)), (g or 1) * min(1, x * 10) * (1 - x) ^ 0.8)
	end

	-- 1. linia
	local lin = gladko(LINIA, LINIA + 0.65, t) * (1 - gladko(PCHA - 0.1, PCHA + 0.15, t))
	if GOL then lin = max(lin, gladko(TE, TE + 0.30, t) * (1 - gladko(DZIEN - 0.2, DZIEN, t))) end
	local C = if t < PCHA then G else BRAMA * V3(HIT.X, 0, 0)
	-- linia to horyzont: przechodzi pod piłką i zawsze leży w kadrze poziomo; z boku pokrywa się z torem lotu
	local kierL = if t < 5.5 and KIER:Dot(pr) < 0 then -pr else pr
	self:_linia(t, C, kierL, lin)

	-- 2. płatki w powietrzu: wszystko względem piłki
	local ile = gladko(1.3, 2.3, t) * (1 - gladko(PCHA - 0.2, PCHA + 0.3, t))
	if ile > 0.02 then
		local suw = 0.9 * t + 1.5 * gladko(U1, 4.6, t)
		for i = 1, 15 do
			local a, b, c = los(i, 11), los(i, 12), los(i, 13)
			local x = ((i * 2.27 + 3 * a - suw * (0.8 + 0.5 * b)) % 30) - 15
			local y = 0.4 + (5.2 * b + 3 * a - 0.5 * t * (0.6 + 0.6 * c)) % 5.4
			local z = (c - 0.5) * 7 - 2.2
			local w = (0.42 + 0.38 * a) * ile * gladko(15, 12, abs(x)) * gladko(0.3, 0.9, y) * gladko(5.8, 5.0, y)
			local p = G + kierL * x + kierL:Cross(Y) * (z + 0.4 * sin(1.3 * t + i)) + Y * y
			if (p - pil).Magnitude > 1.9 then self:_platek(p, w, if i % 3 == 0 then 3 else 2, i, t) end
		end
	end

	-- 3. czerwony płatek i kręgi
	if t > SPADA and t < 4.0 then
		local x = udzial(SPADA, LADUJE, t)
		local cel = START + KIER * 1.7 + BOK * 1.5
		local wah = (1 - x) * sin(5.0 * t)
		local zostaje = droga(max(U1, t)) -- odpływa razem z kręgami
		self:_czerwonyPlatek(cel - KIER * (0.15 * zostaje) + KIER * (1.1 * wah) + Y * (WODA + 0.12 + 6.4 * (1 - x) ^ 1.1), 1.7 * gladko(0, 0.12, x) * (1 - gladko(3.6, 3.95, t)), 1.57 * mix(0.55, 1, x) + 0.5 * wah, t)
		krag_(cel, t - LADUJE, 1.1, 3.4, 0.9)
	elseif GOL and t > PCHA + 0.02 and t < ROZKWIT + 0.5 then
		local x = udzial(PCHA + 0.02, PLATEK2, t)
		local wah = (1 - x) * sin(9 * t)
		local cel = BRAMA * V3(HIT.X + 1.6, 0, 4.4)
		self:_czerwonyPlatek(cel + pr * (1.0 * wah) + Y * (WODA + 0.15 + 9 * (1 - x) ^ 1.1), 1.9 * gladko(0, 0.15, x) * (1 - gladko(ROZKWIT + 0.2, ROZKWIT + 0.5, t)), 1.57 * mix(0.55, 1, x) + 0.5 * wah, t)
		krag_(cel, t - PLATEK2, 0.9, 9, 1)
	else
		self:_czerwonyPlatek()
	end
	-- dotknięcie i kręgi za sunącą piłką
	krag_(START, t - U1 - 0.02, 1.0, 4.6)
	for i = 1, 4 do
		local t0 = U1 + 0.34 * i
		local e = t - t0
		if t0 < KON - 0.2 and e > 0 then
			krag_(START + KIER * (droga(t) - 2.0 * e * 1.4), e, 1.15, 3.6, 0.8)
		else
			krag_(ZERO, 0, 1, 1)
		end
	end
	if t > KON - 0.1 and t < PCHA + 1 then
		kr = 1
		krag_(PK * POZIOM, t - KON, 1.5, 11, 1) -- uderzenie: nic nie wybucha, tylko jeden wielki krąg
		for _, s in PCHNIECIA do krag_(PK * POZIOM, t - s + 0.1, 1.6, 10, 0.9) end
		krag_(PK * POZIOM, t - PCHA + 0.05, 0.9, 9, 0.9)
	end
	while kr < #self.kregi do krag_(ZERO, 0, 1, 1) end

	-- 4. lotos
	self:_lotos(t, ku)
end
function M:_lotos(t, ku)
	local C = V3(PK.X, WODA + 0.35, PK.Z) + ku * 1.2
	local OD = KON + 0.45
	if t > OD and t < PCHA + (if GOL then 0.15 else 2.6) then -- siłowanie: mały lotos pod piłką otwiera się z każdym pchnięciem
		local o = 0.20 + 0.04 * sin(1.6 * t)
		for _, s in PCHNIECIA do o += 0.19 * sprezyscie(udzial(s - 0.1, s + 0.4, t)) end
		local rosnie = sprezyscie(udzial(OD, OD + 0.7, t))
		if GOL then
			local z = gladko(PCHA - 0.34, PCHA - 0.08, t) -- zamyka się i tonie w ciemności
			self:_kwiat(C - Y * (2.4 * gladko(PCHA - 0.12, PCHA + 0.14, t)), ku, 0.27 * rosnie * (1 - 0.8 * gladko(PCHA - 0.05, PCHA + 0.14, t)), function() return o * (1 - z) end, t, 0.8 * o * (1 - z))
		else
			self:_opada(t, C, ku, o)
		end
		self:_pasy(C, ku, 5.0 * o + 1.5, 5, 0.75, rosnie * (1 - gladko(PCHA - 0.2, PCHA + 0.1, t)), t)
		return
	end
	if GOL and t > ROZKWIT - 0.02 and t < DZIEN + 0.3 then
		local e = t - ROZKWIT
		C = BRAMA * V3(0, 6.4, -4.6)
		local kuB = (((kam - C) * POZIOM).Unit)
		local rosnie = sprezyscie(udzial(-0.02, 0.36, e))
		self:_kwiat(C - Y * (5 * (1 - rosnie)), kuB, max(0.05, rosnie), function(d) return sprezyscie(udzial(0.16 + d[6], 0.74 + d[6], e)) end, t, gladko(0.3, 0.7, e))
		self:_pasy(BRAMA * V3(0, 0, 2.5), kuB, 17, 9, 1.35, gladko(0.25, 0.9, e), t)
		self:_swiatlo(t, C, kuB)
		-- płatki rozsypują się z serca kwiatu i opadają
		for i = 1, 40 do
			local a, b, c = los(i, 31), los(i, 32), los(i, 33)
			local q = e - 0.30 - 0.35 * c
			if q > 0 then
				local x = wyjscie(min(1, q / 1.6), 3)
				local f = i * 2.39996
				local p = C + Y:Cross(kuB) * (cos(f) * (9 + 17 * a) * x + 0.8 * sin(1.7 * q + i)) + kuB * ((3 + 13 * b) * x) + Y * ((4 + 13 * abs(sin(f))) * x - 1.5 * q * q * (0.5 + b))
				if p.Y > 0.2 then self:_platekB(p, (0.55 + 0.75 * c) * min(1, q * 6), if i % 9 == 0 then 7 elseif i % 3 == 0 then 3 else 2, i, t) end
			end
		end
		return
	end
	for _, k in self.kwiat do self:_poloz(k) end
	self:_poloz(self.preciki)
	if GOL then
		self:_poloz(self.swiatlo)
		self:_poloz(self.swiatloW)
	end
end
function M:_platekB(p, w, ton, i, t) -- bez odbicia
	local ku = (kam - p) * POZIOM
	self.pl:grupa(p, CFrame.lookAlong(ZERO, -ku) * KAT(0.5 * sin(1.1 * t + i), 0.6 * sin(0.8 * t + 2 * i), 0.9 * t * (if i % 2 == 0 then 1 else -1) + i))
	self.pl:kostka(p, w, ton)
end
-- ŚWIATŁO: schodkowe słońce rośnie za lotosem i po wodzie, aż zaleje cały kadr. Rośnie prawie sekundę, więc nie jest to błysk.
function M:_swiatlo(t, C, ku)
	local R = promien(t)
	if R < 0.3 then
		self:_poloz(self.swiatlo)
		return self:_poloz(self.swiatloW)
	end
	local a, b = self.swiatlo, self.swiatloW
	local pr = Y:Cross(ku)
	self:_poloz(a, V3(a.b.X * R, a.b.Y * R, 0.1), BRAMA * CF(0, C.Y + 2.5, -11.2))
	self:_poloz(b, V3(b.b.X * R, 0.1, b.b.Z * R), CF(C.X, WODA + 0.015, C.Z))
end
-- OBRONA: lotos gubi płatki. Każdy odrywa się o swojej porze, opada i zostaje na wodzie; czerwony jest ostatni.
function M:_opada(t, C, ku, o)
	local pr = Y:Cross(ku)
	self:_kwiat(C, ku, 0.27 * sprezyscie(udzial(KON + 0.45, KON + 1.15, t)), function() return o * (1 - 0.35 * gladko(PCHA - 0.2, PCHA + 0.1, t)) end, t, 0.8 * o * (1 - gladko(PCHA - 0.2, PCHA + 0.1, t)))
	if t < PCHA then return end
	for i, d in KWIAT do
		local k = self.kwiat[i]
		local od = if d[7] then 0.75 else 0.05 + 0.045 * i
		local e = t - PCHA - od
		if e > 0 then
			local x = wyjscie(min(1, e / 1.1), 2)
			local f = i / #KWIAT * TAU + 0.4
			local cel = C + pr * (cos(f) * (3.4 + 2.6 * los(i, 3))) + ku * (2.4 + sin(f) * 2.6)
			if d[7] then cel = C + ku * 5.6 + pr * 0.8 end
			local y = max(WODA + 0.12, 2.6 + 2.2 * e - 4.6 * e * e)
			local p = V3(mix(C.X, cel.X, x), if e > 0.3 and y < 0.3 then WODA + 0.12 + 0.04 * sin(2 * t + i) else y, mix(C.Z, cel.Z, x))
			local lezy = gladko(0.1, 0.9, e)
			local w = d[3] * 0.27 * 0.62 * (if d[7] then 0.9 else 1) * (1 - gladko(DZIEN - 0.3, DZIEN + 0.5, t))
			p += Y * (0.20 * w * lezy) -- płatek jest wygięty jak łódka: brzuch opiera się o wodę
			if w < 0.05 then
				self:_poloz(k)
			else
				self:_poloz(k, k.b * w, CF(p) * KAT(0, f + 0.3 * sin(0.9 * t + i), 0) * KAT(-1.45 * lezy, 0, 0.8 * (1 - lezy) * sin(5 * e + i)) * CF(0, -w * 0.4, 0))
			end
		end
	end
end

function M:sila(t)
	if not GOL or t < ROZKWIT - 0.05 then return 0 end
	return 0.55 * gladko(ROZKWIT - 0.05, ROZKWIT + 0.4, t) * (1 - 0.5 * gladko(13.2, 14.2, t))
end
return M
