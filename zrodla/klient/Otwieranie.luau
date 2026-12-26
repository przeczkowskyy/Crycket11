--!native
--!optimize 2
-- Otwieranie kapsuły po golu. Cała scena jest funkcją czasu:
-- bramkarz bierze piłkę z siatki → kinowe zbliżenie: unosi ją nad głowę → rzuca w stronę kamery → piłka odbija się raz, ląduje przed kamerą
-- i zamyka się w kapsułę z uszami → trzy coraz mocniejsze szarpnięcia (toczy się po ziemi bez poślizgu) → skobel puszcza, wieko
-- odskakuje na zawiasie → wypływa orb → siada na ziemi i staje się bańką: pod dużym pytajnikiem zmieniają się sylwetki → odsłonięcie, bramkarz w tle
-- reaguje → (duże rosną skokami) → zwierzak zmienia się w iskry i małym orbem odlatuje do zagrody (+Z boiska). Po końcu nic nie zostaje.
-- MIEJSCE: zawsze to samo, na wolnej murawie przed bramką pasa, który stoi w BoiskoDane.CF. Kamera jest między graczem a bramką, więc gracza nie widać.
-- SKIN KRAINY: każda strefa ma własną kapsułę (Dane/kapsula_<strefa>, modele/kostki_kapsuly.py), strefę mówi zwierzak. Bramkarz podnosi zwykłą piłkę;
-- nad głową, w pierwszym rozbłysku zbliżenia (SKIN), piłka zmienia się w kulę krainy, więc widać ją już w zamachu i w całym rzucie.
-- Uszy, pas, zamek i ozdoby krainy wyskakują jak dotąd przy lądowaniu. Skin mówi tylko o krainie, nigdy o rzadkości.
-- SZCZERY ORB: barwa = Wzory.klasa wyniku (1 szary, 2 zielony, 3 niebieski, 4 fioletowy, 5 złoty), wielkość = wielkość zwierzaka, siła efektów = klasa (MOC).
-- Do otwarcia kapsuły nic nie zdradza klasy: piłka w łapach i szpara pod wiekiem świecą neutralnie, barwa wybucha dopiero z orbem.
--   Otwieranie.przygotuj(strefa)          -- wcześniej, np. przy wejściu na boisko: buduje siatki, potem graj startuje od razu
--   local o = Otwieranie.graj({ wynik, pilka = nil | CFrame w świecie, bramkarz = nil | { kot = Postac, od = Klocki.pozy, t = czas }, kamera, napis = function(co, dane) end,
--       powrot = nil | CFrame | function() → CFrame, FOV })
--       -- nie oddaje klatek; bramkarz: kto podaje piłkę (od: poza, z której płynnie rusza); bez niego scena rusza od lądowania piłki
--       -- pilka: gdzie leży po golu (nil: w siatce); powrot: dokąd kamera wraca pod koniec (np. za kotka), bez tego zostaje przy zwierzaku
--       -- napis: "tasma" { szansa, nr, ile, klasa } przy każdej sylwetce, "licznik" { szansa } gdy liczba przewija się między nimi, "wynik" (wynik), "koniec"
--       -- szansa w "tasma" i "licznik" jest zawsze całkowita; 1 znaczy „jeszcze nie wiadomo” (napis „1 IN ?”)
--   o:ustaw(dt) → koniec?    o:kamera() → CFrame, FOV    o:kino() → jak bardzo wsunięte są czarne pasy (0–1), nil po początku
--   o:przyspiesz(poczatek)   -- true: tylko początek z bramkarzem (o.szybkoP), bez tego cała reszta sceny (o.szybko)    o:usun()    o.klasa: 1–5
--   o.CH: chwile (sekundy z o.t); o.CH.dzwieki = { { chwila, co } } po kolei, nazwy dla Dzwiek.kapsula
local Lighting = game:GetService("Lighting")
local RS = game:GetService("ReplicatedStorage")
local Wspolne = RS:WaitForChild("Pojedynek"):WaitForChild("Wspolne")
local Crycket = RS:WaitForChild("Crycket")
local L = require(Wspolne:WaitForChild("Klocki"))
local S = require(Wspolne:WaitForChild("Siatki"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Boisko = require(Crycket:WaitForChild("BoiskoDane"))
local Zwierzaki = require(Crycket:WaitForChild("Zwierzaki"))
local Siatka = require(Crycket.Zwierzaki:WaitForChild("Siatka"))
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, pi, max, min, clamp, abs, exp, floor, sqrt = math.sin, math.cos, math.pi, math.max, math.min, math.clamp, math.abs, math.exp, math.floor, math.sqrt
local TAU, Y, BIEL = 2 * pi, Vector3.yAxis, Color3.new(1, 1, 1)
local PLASKO = V3(1, 0, 1)
local gladko, mix, los, wyjscie, sprezyscie, klucze = L.gladko, L.mix, L.los, L.wyjscie, L.sprezyscie, L.klucze
local O = {}
O.__index = O

-- barwa klasy: odcienie z Katalog.RZADKOSCI, ale nasycone, bo dzienne światło i poświata je rozjaśniają. Części z Neonu dostają ją przez S.E.
local ORB = { RGB(166, 172, 190), RGB(36, 190, 78), RGB(28, 126, 255), RGB(180, 66, 250), RGB(255, 178, 16), RGB(255, 40, 96) }
local NIC = RGB(226, 232, 246) -- światło przed otwarciem: dla każdej klasy takie samo
local WIELKOSC = { small = 0.42, normal = 0.58, big = 0.82, huge = 1.12, colossal = 1.50 } -- promień orbu
-- ile czego dostaje klasa. zawis: jak długo orb wisi nad kapsułą
local MOC = {
	{ luna = 0, ogon = 0.35, slup = 0, fale = 0, prom = 0, isk = 0, konf = 0, lampa = 0, noc = 0, blysk = 0, zawis = 0.10 },
	{ luna = 0.34, ogon = 0.60, slup = 0, fale = 1, prom = 0, isk = 7, konf = 0, lampa = 0.3, noc = 0.15, blysk = 0.45, zawis = 0.14 },
	{ luna = 0.50, ogon = 0.80, slup = 0.40, fale = 1, prom = 0, isk = 12, konf = 6, lampa = 0.55, noc = 0.40, blysk = 0.65, zawis = 0.20 },
	{ luna = 0.72, ogon = 0.95, slup = 0.75, fale = 2, prom = 8, isk = 18, konf = 12, lampa = 0.9, noc = 0.75, blysk = 0.85, zawis = 0.34 },
	{ luna = 0.95, ogon = 1.10, slup = 1.00, fale = 2, prom = 12, isk = 26, konf = 22, lampa = 1.35, noc = 1.00, blysk = 1.00, zawis = 0.50 },
	{ luna = 1.05, ogon = 1.25, slup = 1.00, fale = 2, prom = 12, isk = 30, konf = 26, lampa = 1.5, noc = 1.00, blysk = 1.00, zawis = 0.60 },
}
local CUKIERKI = { RGB(255, 96, 170), RGB(72, 190, 255), RGB(255, 204, 52), RGB(110, 226, 120), RGB(176, 120, 255) }
local AKCENT = { gold = { RGB(255, 190, 44) }, rainbow = CUKIERKI, diamond = { RGB(150, 226, 255) } } -- wariant barwi tylko część iskier i konfetti
local PYL = { trawa = RGB(214, 226, 176), pustynia = RGB(246, 216, 158), candy = RGB(255, 220, 236), ocean = RGB(214, 240, 232), wulkan = RGB(150, 120, 130), kosmos = RGB(196, 178, 246) }

---------------------------------------------------------------- przygotowanie siatek
-- Efekty są z kostek i ze schodkowych płytek. Każdy wzór to jedna siatka o promieniu 1, potem tylko kopie; barwę i krycie daje część.
-- sciany: { cztery rogi, krycie, ciemniej = 0–1 }
local function siatka(sciany, material)
	local em = L.siatka()
	L.naroza(em, 1.01)
	for _, q in sciany do
		local w = {}
		for i = 1, 4 do w[i] = em:AddVertex(q[i]) end
		local k = em:AddColor(BIEL:Lerp(Color3.new(), q.ciemniej or 0), q[5] or 1)
		em:SetFaceColors(em:AddTriangle(w[1], w[2], w[3]), { k, k, k })
		em:SetFaceColors(em:AddTriangle(w[1], w[3], w[4]), { k, k, k })
	end
	local m = L.czesc(em, material or Enum.Material.Neon, 0.02)
	m.DoubleSided = true
	return m
end
local function pudelko(w, a, b, kr)
	local function r(x, y, c) return V3(if x > 0 then b.X else a.X, if y > 0 then b.Y else a.Y, if c > 0 then b.Z else a.Z) end
	table.insert(w, { r(0, 1, 0), r(0, 1, 1), r(1, 1, 1), r(1, 1, 0), kr })
	table.insert(w, { r(0, 0, 0), r(1, 0, 0), r(1, 0, 1), r(0, 0, 1), kr, ciemniej = 0.35 })
	for _, c in { 0, 1 } do
		table.insert(w, { r(0, 0, c), r(0, 1, c), r(1, 1, c), r(1, 0, c), kr, ciemniej = 0.12 })
		table.insert(w, { r(c, 0, 0), r(c, 1, 0), r(c, 1, 1), r(c, 0, 1), kr, ciemniej = 0.22 })
	end
end
-- pola siatki n × n w ośmiokącie o promieniu 1: f(odległość od środka) → krycie albo nil; sąsiednie pola w rzędzie to jeden prostokąt; h: wysokość ścianek
local function pola(n, f, h)
	local w, b = {}, 2 / n
	local function jest(i, j)
		local x, y = abs(i + 0.5 - n / 2) * b, abs(j + 0.5 - n / 2) * b
		return f(max(x, y, 0.72 * (x + y)))
	end
	for j = 0, n - 1 do
		local i = 0
		while i < n do
			local k, i0 = jest(i, j), i
			repeat i += 1 until i >= n or jest(i, j) ~= k
			local x0, x1, z0, z1 = i0 * b - 1, i * b - 1, j * b - 1, (j + 1) * b - 1
			if k then
				table.insert(w, { V3(x0, 0, z0), V3(x0, 0, z1), V3(x1, 0, z1), V3(x1, 0, z0), k })
				if h then
					for _, x in { x0, x1 } do table.insert(w, { V3(x, 0, z0), V3(x, 0, z1), V3(x, -h, z1), V3(x, -h, z0), k, ciemniej = 0.25 }) end
				end
			end
			if h and k then
				for q = i0, i - 1 do
					for _, d in { 0, 1 } do
						if not jest(q, j + d * 2 - 1) then
							local x, zz = q * b - 1, (j + d) * b - 1
							table.insert(w, { V3(x, 0, zz), V3(x + b, 0, zz), V3(x + b, -h, zz), V3(x, -h, zz), k, ciemniej = 0.15 })
						end
					end
				end
			end
		end
	end
	return w
end
local WZORY = {
	krag = function() return siatka(pola(18, function(d) return if d > 0.80 and d <= 1 then 1 else nil end, 0.10)) end, -- pierścień z kostek na ziemi
	plama = function() return siatka(pola(12, function(d) return if d <= 1 then 1 else nil end), Enum.Material.SmoothPlastic) end, -- cień
	luna = function() return siatka(pola(16, function(d) return if d < 0.40 then 0.62 elseif d < 0.70 then 0.36 elseif d <= 1 then 0.16 else nil end)) end, -- poświata w trzech stopniach
	promien = function() -- wzdłuż −Z, coraz cieńszy
		local w = {}
		for _, q in { { 0, 0.46, 1, 0.9 }, { 0.50, 0.72, 0.75, 0.7 }, { 0.76, 0.88, 0.5, 0.5 }, { 0.92, 1, 0.3, 0.35 } } do
			pudelko(w, V3(-q[3], -q[3], -q[2]), V3(q[3], q[3], -q[1]), q[4])
		end
		return siatka(w)
	end,
	kreska = function() -- wzdłuż X, najgrubsza w środku
		local w = {}
		for _, q in { { -0.5, 0.5, 1 }, { -0.8, -0.5, 0.6 }, { 0.5, 0.8, 0.6 }, { -1, -0.8, 0.3 }, { 0.8, 1, 0.3 } } do
			pudelko(w, V3(q[1], -q[3], -q[3]), V3(q[2], q[3], q[3]))
		end
		return siatka(w)
	end,
	pilka = S.pilka, -- ta sama, którą gracz strzelał
}
local wzory = {}
local function wzor(n)
	if not wzory[n] then wzory[n] = WZORY[n]() end
	return wzory[n]
end
function O.przygotuj(strefa)
	for _, s in Katalog.STREFY do if not strefa or s.id == strefa then Zwierzaki.przygotuj("kapsula_" .. s.id) end end -- tylko skin tej krainy
	for _, id in { "orb", "znak" } do Zwierzaki.przygotuj(id) end
	for n in WZORY do wzor(n) end
	for _, p in Katalog.PETY do if not strefa or p.strefa == strefa then Zwierzaki.przygotuj(p.id, "cien") end end
end

---------------------------------------------------------------- oś czasu
local SRED = 2.9 -- średnica kapsuły; piłka ma 2 × Boisko.RP
local RP = Boisko.RP
-- początek: bramkarz chwyta piłkę, staje z nią przed bramką, unosi ją nad głowę, bierze zamach, rzuca; odbicie i lądowanie
local CHWYT, STOI, GORA, ZAMACH, RZUT, ODB, LAD = 0.52, 1.02, 1.24, 1.84, 2.20, 2.68, 2.88
local SKIN = GORA + 0.18 -- szczyt pierwszego rozbłysku nad głową: piłka zmienia się w kulę krainy
local POCZ = LAD - 0.52 -- stąd rusza scena, gdy nie ma bramkarza
local ZAT = LAD - 0.02 -- zatrzask krawędzi
local WST = { { LAD + 0.26, 0.34, 0.27 }, { LAD + 0.71, 0.38, 0.44 }, { LAD + 1.20, 0.46, 0.66 } } -- szarpnięcia: start, długość, przechył (radiany)
local ZAM, OTW, ORBT = LAD + 1.80, LAD + 1.88, LAD + 1.94 -- skobel, wieko, wylot orbu
local KIWNIECIE = { { 0, 0 }, { 0.12, -0.13 }, { 0.36, 1 }, { 0.63, -0.40 }, { 0.83, 0.12 }, { 1, 0 } } -- zamach, przechył, odbicie z powrotem, spokój
local SZPARA = { 0.08, 0.13, 0.21 } -- o ile radianów uchyla się wieko
-- „1 IN N” w kolejnych krokach: najpierw 1, czyli „1 IN ?” (Wzory.napisSzansy), potem rośnie do prawdziwej liczby, zawsze całkowite, każdy skok nie mniejszy
-- od poprzedniego; gdy N jest za małe na tyle kroków, pytajnik się powtarza
local function liczby(n, ile)
	local w = { [1] = if ile > 1 then 1 else n }
	local d = 1
	for i = 2, ile do
		local v = if i == ile then n else max(w[i - 1], min(n - (ile - i), max(w[i - 1] + d, floor(n ^ (((i - 1) / (ile - 1)) ^ 1.6) + 0.5))))
		d = max(d, if i < ile then min(v - w[i - 1], (n - v) // (ile - i)) else 0)
		w[i] = v
	end
	return w
end
local function osCzasu(s, w)
	local n = max(1, floor((w.szansa or 1) + 0.5))
	local kl = s.klasa
	local kon = Katalog.wg.ROZMIARY[w.rozmiar] or Katalog.wg.ROZMIARY.normal
	s.kk = kon.skala
	local wzr = {}
	for _, r in Katalog.ROZMIARY do
		if (r.skala > 1 and r.skala <= kon.skala) or (r.skala < 1 and kon.skala < 1) then table.insert(wzr, r.skala) end
	end
	s.WYL = ORBT + 0.24 + 0.02 * kl + MOC[kl].zawis -- koniec zawisu
	s.SPAD = s.WYL + 0.36
	-- kroki losowania: na początku wszystkie wyniki wyglądają podobnie, potem liczba ucieka w górę, a kroki zwalniają; przed ostatnim wszystko na chwilę zawisa
	local ile, D, zawis = 5 + kl, 0.72 + 0.20 * kl, 0.36 + 0.05 * kl
	if n <= 6 then ile, D, zawis = 5, 0.52, 0.32 end -- najzwyklejszy: nie ma do czego rosnąć, więc krócej
	local N = liczby(n, ile)
	s.kroki = {}
	local ost
	for i = 1, ile do
		local u = min(1, (i - 1) / (ile - 2))
		local id
		if i == ile then
			id = w.id
		else
			local k = floor(los(i, 3.1 + s.z) * #s.losowe) + 1
			for j = 0, #s.losowe - 1 do
				id = s.losowe[(k + j - 1) % #s.losowe + 1]
				if id ~= ost and (i < ile - 1 or id ~= w.id) then break end
			end
		end
		ost = id
		s.kroki[i] = {
			t = s.SPAD + 0.10 + D * (0.45 * u + 0.55 * u * u) + (if i == ile then zawis else 0),
			szansa = N[i], id = id, klasa = if i == ile then kl else min(kl, Wzory.klasaSzansy(s.strefa, N[i])),
		}
	end
	s.LK = s.kroki[ile].t
	s.ODS = s.LK + 0.30 + 0.055 * kl
	-- wielkość rośnie skokami
	s.wzrost = {}
	local t = s.ODS + 0.40
	for _, k in wzr do
		table.insert(s.wzrost, { t = t, k = k })
		t += 0.26
	end
	s.KY = max(s.ODS + 1.25 + 0.25 * kl, (if #wzr > 0 then s.wzrost[#wzr].t + (if kon.skala > 1 then 1.35 else 1.10) else 0)) -- zwierzak zmienia się w iskry; przedtem jest czas nacieszyć się nim i przeczytać trzy linijki
	s.KON = s.KY + 0.66 -- przy dalekim powrocie kamery trochę później (ulozenie)
	s.ZNIK = s.ODS + 0.12 -- kapsuła robi miejsce zwierzakowi
end
local function chwile(s) -- to, co ma swój dźwięk
	local d = {}
	if s.bram then d = { { CHWYT, "podnosi" }, { GORA, "unosi" }, { ZAMACH + 0.08, "zamach" }, { RZUT, "rzut" }, { ODB, "odbicie" } } end
	table.insert(d, { LAD, "ladowanie" })
	for _, w in WST do table.insert(d, { w[1], "drga" }) end
	table.insert(d, { OTW, "otwarcie" })
	s.CH = {
		poczatek = s.t, podniesienie = CHWYT, gora = GORA, zamach = ZAMACH, rzut = RZUT, odbicie = ODB, zatrzask = ZAT, ladowanie = LAD,
		wstrzasy = { WST[1][1], WST[2][1], WST[3][1] }, zamek = ZAM, otwarcie = OTW, spadek = s.SPAD,
		kroki = s.kroki, odsloniecie = s.ODS, wzrost = s.wzrost, powrot = s.KY, koniec = s.KON, dzwieki = d,
	}
end
-- przechył kapsuły (radiany, + od kotka), uchylenie wieka i światło w szparze
local STRONA = { 1, -1, 1 } -- najmocniejsze szarpnięcie idzie od kotka
local function kiwa(t)
	local kat, szp, moc, nr = 0, 0, 0, 0
	for i, w in WST do
		local u = (t - w[1]) / w[2]
		if u > 0 then nr = i end
		if u > 0 and u < 1 then
			kat = w[3] * STRONA[i] * klucze(KIWNIECIE, u, 2)
			local p = max(0, sin(pi * min(1, u / 0.80))) ^ 0.8
			szp, moc = SZPARA[i] * p, (0.45 + 0.25 * i) * p
		end
	end
	return kat, szp, moc, nr
end

---------------------------------------------------------------- miejsca. Układ bramki BR: zero na środku linii bramkowej, +X w prawo na ekranie, +Z na boisko
local BR = Boisko.CF * Boisko.BRAMKA
local W_SIATCE = V3(0.5, RP, -1.75) -- piłka po golu, gdy nikt nie powie, gdzie leży
local RZUCA = V3(2.2, 0, 2.4) -- stąd bramkarz rzuca: krok przed bramką, żeby piłka nad głową minęła poprzeczkę
local SKOS_KAM = math.rad(20) -- kamera stoi trochę z prawej i patrzy w lewo w głąb: bramka i bramkarz są w tle po prawej, zwierzak na środku
local BOK, GLAB = 8.0, 12.0 -- o ile bramkarz jest w prawo i dalej od zwierzaka
local BANKA, SYLW, PYT = 2.3, 2.75, 1.4 -- promień bańki, wysokość sylwetki i pytajnika nad nią
-- Górna trzecia część ekranu jest na liczbę i nazwę: zwraca wysokość, na którą patrzy kamera z wysokości h i odległości dal,
-- żeby czubek (wys) był najwyżej `gora` połowy ekranu nad środkiem.
local function celuj(h, dal, wys, fov, gora)
	local tg = math.tan(math.rad(fov / 2))
	local czubek = math.atan((wys - h) / dal) - math.atan(gora * tg)
	local srodek = math.atan((0.5 * wys - h) / dal) + math.atan(0.24 * tg)
	return h + dal * math.tan(max(czubek, srodek))
end
-- u: 0–1 postęp w obrębie kadru → skąd, na co, FOV. 1: kapsuła w dolnej połowie ekranu, 2: bańka z sylwetkami, 3: zwierzak
local function kadr(s, nr, u)
	local cel, dal, h, y, fov
	if nr == 1 then
		cel, dal, h, y, fov = s.C + s.R * 1.7, mix(7.7, 7.2, u), 3.3, 3.0, 50
	elseif nr == 2 then
		dal, h, fov = mix(8.4, 8.0, u), 2.9, 50
		cel, y = s.Q - s.R * 0.35, celuj(h, dal, 2 * BANKA, 50, 0.40)
	else
		dal, h, fov = s.dal, 2.0 + 0.30 * s.wysK, s.fovK
		cel, y = s.Q2 + s.R * (0.085 * dal), celuj(h, dal, s.wysK, fov, 0.25)
	end
	return cel + s.F * dal + Y * h, cel + Y * y, fov
end
-- F: od sceny do widza, R: w prawo na ekranie, st: po której stronie kapsuły stanie zwierzak
local function ulozenie(s, a, kam)
	local BI = BR:Inverse()
	s.y = BR.Y
	s.kam0, s.st = kam, 1
	s.F = BR:VectorToWorldSpace(V3(sin(SKOS_KAM), 0, cos(SKOS_KAM)))
	s.R = Y:Cross(s.F)
	local dane = Zwierzaki.dane(a.wynik.id)
	s.rk, s.wysK = dane.r * s.kk, dane.wys * s.kk
	s.fovK = if s.kk > 3 then 56 else 50 -- kolosalny: trochę szerszy kadr zamiast cofania się
	s.dal = clamp(s.wysK / (1.04 * math.tan(math.rad(s.fovK / 2))) + 0.8 * s.rk, 7.8, 21)
	s.K2 = BR * RZUCA
	s.Q = s.K2 - s.R * BOK + s.F * GLAB
	s.C = s.Q - s.R * 4.2 - s.F * 0.8
	s.Q2 = s.Q + s.R * ((s.rk - dane.r) * 0.25) - s.F * ((s.rk - dane.r) * 0.45)
	s.przod = CFrame.lookAlong(Vector3.zero, s.F).Rotation -- przodem do widza
	-- piłka po golu
	local p = if a.pilka then BI * a.pilka.Position else W_SIATCE
	if not a.pilka or p.Magnitude > 16 or p.Z < -3.4 then p = W_SIATCE end
	s.obrB = if a.pilka then a.pilka.Rotation else s.przod
	s.B = BR * V3(p.X, max(RP, p.Y), p.Z)
	s.B1 = s.C - (s.C - s.K2).Unit * 3.4 -- tu odbija się od murawy
	local b = a.bramkarz
	if b and b.kot then
		local cf = b.od and b.od.kosci.LowerTorso or BR * CF(3, 1, 1.4) * KAT(0, pi, 0)
		local k0, d0 = BI * cf.Position, BI:VectorToWorldSpace(cf.LookVector)
		k0 = V3(clamp(k0.X, -8, 8), 0, clamp(k0.Z, -2, 9))
		-- staje obok piłki, bokiem do kamery i jak najmniej w siatce; gdy piłka leży przed bramką, staje za nią, żeby jej nie zasłonić
		local przed = p.Z > 0.4
		local k1 = p * PLASKO + V3(if k0.X >= p.X then 1 else -1, 0, if przed then -0.8 else 0.25).Unit * 2.05
		k1 = V3(clamp(k1.X, -4.7, 4.7), 0, max(-0.9, k1.Z))
		local function kat(v) return math.atan2(-v.X, -v.Z) end
		local h0, h1 = kat(d0), kat(p - k1)
		local h2 = kat(BI:VectorToWorldSpace(s.C + s.F * 6 - s.K2)) -- do kamery
		h1 = h0 + (h1 - h0 + pi) % TAU - pi
		h2 = h1 + (h2 - h1 + pi) % TAU - pi
		s.bram = { kot = b.kot, od = b.od, t = b.t or 0, k0 = k0, k1 = k1, h0 = h0, h1 = h1, h2 = h2, kamX = if przed then 0.5 * p.X else p.X + (if k1.X >= p.X then -5.5 else 5.5), kroki = max(1, floor((k1 - k0).Magnitude / 2.2 + 0.5)), poza = { ped = Vector3.zero }, pilka = { r = RP } }
		s.wyrzut = s:_wLapach(RZUT)
	end
	-- skąd rusza kamera; gdy patrzyła z daleka (pominięty skill, panel admina), ekran jest zasłonięty pasami, więc od razu staje na swoim miejscu
	s.ciecie = (kam.Position - (BR * V3(0, 5, 15))).Magnitude > 24
	local q = a.powrot
	if type(q) == "function" then q = q() end
	if q then s.KON += clamp(((q.Position - (s.Q2 + s.F * s.dal)).Magnitude - 25) * 0.006, 0, 0.4) end
end

---------------------------------------------------------------- bramkarz: idzie po piłkę, schyla się, unosi ją nad głowę, rzuca, potem patrzy i reaguje na wynik
-- { chwila, pochylenie (stopnie), o ile niżej biodra }
local SKLON = { { 0, 4, 0 }, { 0.24, 12, 0.10 }, { CHWYT, 60, 0.42 }, { CHWYT + 0.10, 56, 0.38 }, { 0.88, 4, 0.02 }, { GORA, -5, 0 }, { ZAMACH, -4, 0.02 }, { ZAMACH + 0.23, -25, 0.18 }, { RZUT, 30, 0 }, { RZUT + 0.16, 40, 0.10 }, { RZUT + 0.52, 4, 0 } }
-- piłka w łapach, w układzie bramkarza: { chwila, wysokość, do przodu }
local LAPY = { { CHWYT, 0.95, 2.0 }, { 0.68, 1.75, 2.05 }, { 0.90, 2.55, 1.95 }, { 1.06, 4.5, 2.35 }, { GORA + 0.02, 6.08, 0.72 }, { ZAMACH, 6.10, 0.70 }, { ZAMACH + 0.23, 5.9, -0.75 }, { RZUT, 6.0, 2.1 } }
function O:_stoi(t) -- → gdzie stoi bramkarz (świat, przodem w −Z), siła kroku, faza kroku
	local b = self.bram
	local x1, x2 = gladko(0, CHWYT - 0.14, t), gladko(CHWYT + 0.06, STOI + 0.06, t)
	local p = b.k0:Lerp(b.k1, x1):Lerp(RZUCA, x2)
	local h = mix(mix(b.h0, b.h1, gladko(0, 0.30, t)), b.h2, gladko(CHWYT + 0.04, 0.94, t))
	local idzie = 4 * max(x1 * (1 - x1), x2 * (1 - x2))
	return BR * CF(p) * KAT(0, h, 0), 0.42 * idzie, TAU * (b.kroki * x1 + 1.5 * x2)
end
function O:_wLapach(t) -- środek piłki, dopóki nie wyleci z łap
	local s = self
	local r = s.y + RP
	local lezy = V3(s.B.X, r + max(0, s.B.Y - r) * (1 - clamp(t / 0.24, 0, 1) ^ 2), s.B.Z) -- po golu mogła jeszcze być w powietrzu
	if t <= CHWYT then return lezy end
	local p = (s:_stoi(t)) * V3(0, klucze(LAPY, t, 2), -klucze(LAPY, t, 3))
	if t > GORA and t < ZAMACH then p += Y * (0.05 * sin((t - GORA) * 40)) end
	return lezy:Lerp(p, gladko(CHWYT, CHWYT + 0.20, t))
end
function O:_bramkarz(t)
	local s, b = self, self.bram
	if not b then return end
	local cf, bieg, faza = s:_stoi(t)
	local q = b.poza
	local skok, rad_, gl, wz, sm, kol = 0, 0, 0, 0, gladko(0.05, 0.35, t) * (1 - gladko(GORA - 0.02, GORA + 0.14, t)), 0 -- smutny tylko, gdy podnosi piłkę
	local wzrok = 0.10 * sin(s.zegar * 0.9)
	if t > ZAMACH then skok = 0.55 * sin(pi * clamp((t - ZAMACH - 0.22) / 0.34, 0, 1)) end
	for i, w in WST do -- podskakuje razem z kapsułą, coraz bardziej ciekawy
		skok += (0.12 + 0.12 * i) * sin(pi * clamp((t - w[1] - 0.12) / 0.26, 0, 1))
	end
	local e = t - s.ODS - 0.12
	if e > 0 then
		local kon = 1 - gladko(s.KON - 0.20, s.KON - 0.02, t)
		local w = gladko(0, 0.20, e) * kon
		if s.klasa == 5 then
			rad_, skok = w, 1.5 * abs(sin(e * 7.2)) * kon
		elseif s.klasa == 4 then -- nie wierzy własnym oczom
			gl, kol = w, w * 0.16 * sin(e * 11)
			skok = 0.7 * sin(pi * clamp(e / 0.34, 0, 1))
		elseif s.klasa == 3 then
			rad_ = w * (1 - gladko(0.75, 1.05, e))
			skok = 0.9 * abs(sin(pi * min(e, 0.9) / 0.45))
		else -- „no cóż”
			wz = w * (1 - gladko(0.85, 1.15, e))
			skok = 0.16 * wz * abs(sin(e * 9))
			wzrok += 0.35 * wz
		end
	end
	q.t, q.dt, q.bieg, q.faza = b.t + s.zegar, 1 / 60, bieg, faza
	q.sklon, q.kuca = klucze(SKLON, t, 2) - 6 * gl, klucze(SKLON, t, 3) + 0.10 * gl
	q.skok, q.radosc, q.smutek, q.wzrok = skok, rad_, sm, wzrok
	q.zaGlowe, q.wzrusza = if gl > 0 then gl else nil, if wz > 0 then wz else nil
	local w = gladko(CHWYT - 0.22, CHWYT, t) * (1 - gladko(RZUT, RZUT + 0.16, t))
	if w > 0 then
		b.pilka.p, b.pilka.w = if t < RZUT then s:_wLapach(t) else s.wyrzut, w
		q.pilka = b.pilka
	else
		q.pilka = nil
	end
	b.kot:ustaw(cf * KAT(0, 0, kol), q)
	if b.od and t < 0.30 then L.przenikaj(b.kot, b.od, gladko(0, 0.30, t)) end -- z pozy, w której skończył skill
end
-- środek piłki aż do lądowania i jak daleko jest w locie (0–1)
function O:_tor(t)
	local s = self
	local na, cel = s.B1 + Y * RP, s.C + Y * (0.5 * SRED)
	if not s.bram then -- jeden łuk z miejsca, w którym leży
		local x = clamp((t - POCZ) / (LAD - POCZ), 0, 1)
		return s.B:Lerp(cel, x) + Y * (4 * x * (1 - x) * 3.2), x
	elseif t <= RZUT then
		return s:_wLapach(t), 0
	elseif t < ODB then
		local x = (t - RZUT) / (ODB - RZUT)
		return s.wyrzut:Lerp(na, x) + Y * (4 * x * (1 - x) * 2.6), 0.78 * x
	end
	local x = min(1, (t - ODB) / (LAD - ODB))
	return na:Lerp(cel, x) + Y * (4 * x * (1 - x) * 1.1), mix(0.78, 1, x)
end

---------------------------------------------------------------- budowa
local function krycie(m, x) if m.Transparency ~= x then m.Transparency = x end end
local function barwa(m, c) if m.Color ~= c then m.Color = c end end
local function kopia(s, n, kolor) -- część z jednego z WZORÓW
	local m = wzor(n):Clone()
	m.Name, m.Color, m.Transparency, m.Parent = n, kolor, 1, s.dom
	return { m = m, b = m.Size }
end
local function czesc(dom, ksztalt, kolor, mat)
	local p = Instance.new("Part")
	p.Shape, p.Color, p.Material, p.Size = ksztalt, kolor, mat or Enum.Material.SmoothPlastic, V3(0.3, 0.3, 0.3)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.Transparency, p.Parent = true, false, false, false, false, 1, dom
	return p
end
local KOSTKA, NEON = Enum.PartType.Block, Enum.Material.Neon
local ZATRZASK = S.E(RGB(255, 196, 70))
local ZNIKA, NA_PYL = 9, 7 -- iskry znikającego zwierzaka, obłoczki pyłu na jedno zdarzenie
local function zbuduj(s)
	local dom, M, kl = s.dom, MOC[s.klasa], ORB[s.klasa]
	local function model(id)
		local w, st = {}, {}
		for _, k in Zwierzaki.dane(id).kosci do st[k[1]] = V3(k[3], k[4], k[5]) end
		for _, x in Siatka.wzor(Zwierzaki.dane(id), "zwykly") do
			local m = x.m:Clone()
			m.Name, m.Transparency, m.Parent = x.kosc, 1, dom
			w[x.kosc] = { m = m, b = m.Size, st = st[x.kosc] }
		end
		return w, st
	end
	s.kaps, s.kst = model("kapsula_" .. s.strefa)
	s.pilka = kopia(s, "pilka", BIEL)
	s.kula = model("orb")
	-- klasa 1 to matowa kulka, reszta świeci własną barwą
	for n, x in { Kula = 0, Lapka = 0.45, Blik = 0.88 } do
		local m = s.kula[n].m
		m.TextureID = "" -- bez spoin: przez bańkę ma być widać sylwetki
		if s.klasa == 1 then
			m.Material, m.Color = Enum.Material.SmoothPlastic, kl:Lerp(BIEL, x * 0.6)
		else
			m.Material, m.Color = NEON, S.E(kl:Lerp(BIEL, x))
		end
	end
	s.zar = s.kaps.Zar -- światło w środku kapsuły
	s.zar.m.TextureID, s.zar.m.Material, s.zar.m.Color = "", NEON, s.nic -- z obrazkiem spoin barwa części nie działa
	s.cienie, s.kregi = {}, {} -- kręgi 1–2: pod bańką i zwierzakiem, dalej fale
	for i = 1, 2 do s.cienie[i] = kopia(s, "plama", RGB(38, 62, 96)) end
	for i = 1, 2 + max(1, M.fale) do s.kregi[i] = kopia(s, "krag", s.neon) end
	s.szpara, s.blask = kopia(s, "kreska", s.nic), kopia(s, "luna", s.nic) -- szpara pod wiekiem i piłka w łapach: dla każdej klasy takie same
	s.slad, s.ogon, s.pyl, s.prom, s.isk, s.konf, s.slup = {}, {}, {}, {}, {}, {}, {}
	for i = 1, 4 do s.slad[i] = czesc(dom, KOSTKA, s.nic, NEON) end
	for i = 1, 7 do s.ogon[i] = czesc(dom, KOSTKA, if i % 3 == 0 then s.neonJ else s.neon, NEON) end
	for i = 1, 2 * NA_PYL do s.pyl[i] = czesc(dom, KOSTKA, s.pylK) end
	for i = 1, max(ZNIKA, M.isk) do s.isk[i] = czesc(dom, KOSTKA, s.neon, NEON) end
	local jasne = S.E(s.swiatlo:Lerp(BIEL, 0.40))
	if M.luna > 0 then s.luna, s.luna2, s.blysk = kopia(s, "luna", s.neon), kopia(s, "luna", s.neon), kopia(s, "luna", jasne) end
	if M.slup > 0 then s.slup = { kopia(s, "promien", S.E(s.swiatlo)), kopia(s, "promien", jasne) } end
	for i = 1, M.prom do s.prom[i] = kopia(s, "promien", if i % 2 == 0 then S.E(s.swiatlo) else jasne) end
	local akc = AKCENT[s.wynik.wariant]
	for i = 1, M.konf do s.konf[i] = czesc(dom, KOSTKA, if akc and i % 2 == 0 then akc[i // 2 % #akc + 1] else (if i % 3 == 0 then kl:Lerp(BIEL, 0.55) else kl)) end
	if M.lampa > 0 then
		s.latarnia = czesc(dom, KOSTKA, BIEL)
		s.lampa = Instance.new("PointLight")
		s.lampa.Range, s.lampa.Brightness, s.lampa.Shadows, s.lampa.Color, s.lampa.Parent = 16, 0, false, kl, s.latarnia
	end
	s.syl, s.skS = {}, {}
	for _, id in s.losowe do
		if s.po then return end
		s.syl[id] = Zwierzaki.sama(id)
		s.syl[id].znak.Transparency = 1 -- pytajnik jest jeden, wspólny, nad sylwetką
		local d = Zwierzaki.dane(id)
		s.skS[id] = min(SYLW / d.wys, 1.62 / d.r) -- wszystkie podobnie duże
	end
	local z = Siatka.wzor(Zwierzaki.dane("znak"), "zwykly")[1].m:Clone()
	z.Name, z.Material, z.Color, z.Transparency, z.Parent = "Pytajnik", NEON, RGB(236, 234, 246), 1, dom
	z.TextureID = "" -- z obrazkiem spoin barwa części nie działa, a obrys ma być ciemny
	s.znak = { m = z, b = z.Size, obrys = {} }
	for i = 1, 4 do -- ciemny obrys z czterech kopii: biały pytajnik ma być czytelny na jasnej bańce i na niebie
		local o = z:Clone()
		o.Name, o.Material, o.Color, o.Parent = "PytajnikObrys", Enum.Material.SmoothPlastic, RGB(36, 26, 78), dom
		s.znak.obrys[i] = o
	end
	if s.po then return end -- usunięte w trakcie budowy: nic nie może zostać w Lighting ani w Workspace
	if M.noc > 0 then
		s.cc = Instance.new("ColorCorrectionEffect")
		s.cc.Name, s.cc.Enabled, s.cc.Parent = "SwiatloOtwierania", false, Lighting
	end
	dom.Parent = workspace
	s.gotowe = true
end

function O.graj(a)
	local w = a.wynik
	local s = setmetatable({ t = 0, wynik = w, napis = a.napis or function() end, dom = Instance.new("Folder"), z = (os.clock() * 7.13) % 50, nrKroku = 0, czeka = 0, brak = 0, zegar = 0, licznik = {} }, O)
	s.dom.Name = "Otwieranie"
	s.strefa = Katalog.wg.PETY[w.id].strefa
	s.klasa = clamp(Wzory.klasa(w.id, w.wariant, w.rozmiar), 1, 6)
	s.rO = (WIELKOSC[w.rozmiar] or WIELKOSC.normal) * (0.96 + 0.04 * s.klasa)
	local kl = ORB[s.klasa]
	s.jasny = kl:Lerp(BIEL, 0.45)
	s.swiatlo = if s.klasa == 5 then RGB(255, 222, 84) else kl -- słup i promienie: pomarańcz na tle błękitnego nieba robi się różowy
	s.neon, s.neonJ = S.E(kl), S.E(s.jasny)
	s.nic = S.E(NIC)
	s.pylK = PYL[s.strefa] or PYL.trawa
	s.losowe = {} -- legenda miga wśród sylwetek tylko przy złotym orbie: przy innym na pewno jej nie ma
	for _, p in Katalog.PETY do
		if p.strefa == s.strefa and (p.id == w.id or s.klasa == 5 or p.rzadkosc ~= "legendary") then table.insert(s.losowe, p.id) end
	end
	osCzasu(s, w)
	local kam = a.kamera
	kam = if typeof(kam) == "Instance" then kam.CFrame elseif typeof(kam) == "CFrame" then kam else workspace.CurrentCamera.CFrame
	s.fov0 = if typeof(a.kamera) == "Instance" then a.kamera.FieldOfView else 50
	ulozenie(s, a, kam)
	s.powrot = a.powrot
	if not s.bram then s.t = POCZ end
	s.t0 = s.t
	chwile(s)
	task.spawn(function()
		zbuduj(s)
		if s.po then s:usun() end
	end)
	task.spawn(function() -- właściwy zwierzak buduje się, gdy kapsuła się trzęsie
		local z = Zwierzaki.nowy(w.id, w.wariant, 1)
		if s.po or s.bezPeta then return z:usun() end
		s.pet = z
	end)
	return s
end
function O:usun() -- można wołać wiele razy i w dowolnej chwili, także w trakcie budowy
	self.po = true
	if self.cc then self.cc:Destroy() end
	for _, z in self.syl or {} do z:usun() end
	if self.pet then self.pet:usun() end
	self.cc, self.pet = nil, nil
	if self.syl then table.clear(self.syl) end
	self.dom:Destroy()
end
function O:przyspiesz(poczatek) -- reszta w ok. 1,5 s: krótko do wyniku, a sam wynik da się jeszcze przeczytać; true: tylko początek, piłka zaraz ląduje
	if poczatek then self.szybkoP = true else self.szybko = true end
end

---------------------------------------------------------------- kapsuła
local function rozmiar(c, v)
	if c.roz ~= v then
		c.roz = v
		c.m.Size = c.b * v
	end
end
local function kostka(m, p, bok, kr, obrot) -- kostka o boku bok; mniejsza niż widać: schowana
	local jest = bok > 0.03 and kr > 0.01
	krycie(m, if jest then 1 - kr else 1)
	if not jest then return end
	m.Size = V3(bok, bok, bok)
	m.CFrame = CF(p) * (obrot or CFrame.identity)
end
local function tarcza(x, p, patrz, r, kr) -- poświata przodem do kamery
	krycie(x.m, 1 - min(1, kr))
	if kr < 0.01 then return end
	x.m.Size = x.b * r
	x.m.CFrame = CFrame.lookAlong(p, patrz) * KAT(pi / 2, 0, 0)
end
local function promien(x, a, b, gr, kr) -- słupek z kostek z a do b, gr: połowa grubości
	local d = b - a
	local jest = kr > 0.01 and d.Magnitude > 0.05
	krycie(x.m, if jest then 1 - min(1, kr) else 1)
	if not jest then return end
	x.m.Size = V3(x.b.X * gr, x.b.Y * gr, x.b.Z * d.Magnitude)
	x.m.CFrame = CFrame.lookAlong(a, d)
end
function O:_kapsula(t)
	local s, st = self, self.kst
	local k = mix(2 * RP, SRED, gladko(if s.bram then ODB else POCZ + 0.10, LAD + 0.03, t))
	local sk = t - (if s.bram then SKIN else POCZ + 0.06) -- ile czasu minęło od zmiany piłki w kulę krainy
	-- lot: obrót w przód (w kierunku lotu), lądowanie przodem do widza; potem jedno niskie odbicie
	local px, x = s:_tor(t)
	local lot = (s.C - (s.wyrzut or s.B)) * PLASKO
	local os = Y:Cross(lot.Unit)
	local rot = s.przod
	if t < LAD then
		-- jeden pełny obrót: kula krainy jest w łapach wiekiem do góry i tak samo ląduje, a w locie zdąży się pokazać
		rot = CFrame.fromAxisAngle(os, -TAU * (1 - x) ^ 1.3) * (if sk < 0 then s.obrB else s.przod)
		if s.bram then rot *= KAT(0.35 * gladko(CHWYT, GORA, t) * (1 - gladko(RZUT, RZUT + 0.20, t)), 0, 0) end
	end
	local wys = px.Y - s.y
	local e = t - LAD
	if e > 0 then
		local q = e / 0.20
		wys = 0.5 * k + (if q < 1 then 4 * q * (1 - q) * 0.34 else 0)
	end
	local eo = t - ODB -- spłaszcza się także przy odbiciu, a w locie wydłuża
	local zgn = if e > 0 then 0.24 * exp(-16 * e) + (if e > 0.20 then 0.12 * exp(-9 * (e - 0.20)) * cos((e - 0.20) * 24) else 0)
		elseif s.bram and eo > 0 then 0.26 * exp(-18 * eo)
		elseif s.bram and t <= RZUT then 0
		else -0.10 * sin(pi * min(1, x / 0.78))
	-- szarpnięcia: środek kuli jedzie o kąt × promień, więc punkt styku nie ślizga się po ziemi
	local kat, szp, moc, nr = kiwa(t)
	kat *= s.st -- od teraz + w prawo ekranu
	local M = CFrame.fromAxisAngle(s.F, -kat) * KAT(0, 0.18 * kat, 0)
	-- skobel puszcza: przysiad, potem wieko odskakuje z przestrzeleniem
	local od = t - OTW
	zgn += 0.16 * gladko(ZAM - 0.12, OTW - 0.01, t) * (1 - gladko(OTW - 0.01, OTW + 0.05, t))
	if od > 0 then zgn -= 0.17 * exp(-7 * od) * cos(od * 18) end
	-- koniec: nadyma się i znika w obłoczku, żeby zwierzak miał miejsce
	local zn = t - s.ZNIK
	local skz = if zn <= 0 then 1 else max(0, (1 + 0.11 * clamp(zn / 0.10, 0, 1)) * (1 - gladko(0.08, 0.26, zn)))
	k *= skz
	if zn > 0 then wys = 0.5 * k end
	local sy = V3(1 + zgn * 0.5, 1 - zgn, 1 + zgn * 0.5)
	local srodek = V3(px.X, s.y + wys - 0.5 * k * zgn, px.Z) + s.R * (kat * 0.5 * k)
	local G = CF(srodek) * M * rot
	local jest = skz > 0.02
	local function daj(n, cf, sk)
		local c = s.kaps[n]
		krycie(c.m, if jest and sk > 0.01 then 0 else 1)
		if not jest or sk <= 0.01 then return end
		c.m.CFrame = cf
		rozmiar(c, sy * (k * sk))
	end
	-- zwykła piłka aż do rozbłysku: trochę się ściska, a kula krainy wyskakuje z niej z lekkim przestrzeleniem
	krycie(s.pilka.m, if sk < 0 then 0 else 1)
	if sk < 0 then
		s.pilka.m.CFrame = G
		rozmiar(s.pilka, sy * (k * (1 - 0.14 * gladko(-0.10, 0, sk))))
	end
	local kula = if sk < 0 then 0 elseif sk < 0.30 then 1 + 0.20 * exp(-9 * sk) * cos(sk * 21) else 1
	local function staw(a, b) return CF((st[b] - st[a]) * sy * k) end
	-- złote krawędzie zjeżdżają z biegunów i zatrzaskują się na równiku
	local u = clamp((t - ZAT + 0.24) / 0.24, 0, 1)
	local kr = (1 + 0.42 * (1 - u) ^ 2) * gladko(0, 0.18, u)
	local zj = 0.42 * (1 - u) ^ 1.6 * k
	local wieko = szp + (if od > 0 then 1.95 * (1 - exp(-6.5 * od) * cos(od * 12)) else 0)
	local Z = G * staw("Dol", "Gora") * KAT(wieko, 0, 0)
	daj("Dol", G, kula)
	daj("KrawD", G * CF(0, -zj, 0), kr)
	daj("Gora", if kula == 1 then Z else G * CF((st.Gora - st.Dol) * sy * (k * kula)), kula)
	local ZK = Z * staw("Gora", "KrawG")
	daj("KrawG", ZK * CF(0, zj, 0), kr)
	-- uszy wyskakują przy zatrzasku i potem spóźniają się za ruchem
	local uu = clamp((t - ZAT + 0.03) / 0.22, 0, 1)
	local ee = max(0, e)
	daj("Uszy", ZK * KAT(0.10 * exp(-8 * ee) * sin(ee * 26), 0, -0.10 * kat), if uu <= 0 then 0 else mix(0.62, 1, sprezyscie(uu)))
	-- skobel opada na dolną krawędź, przy szarpnięciach podzwania, na końcu odskakuje do góry
	local v = clamp((t - ZAT) / 0.16, 0, 1)
	local za, ez = t - ZAM, max(0, t - ZAT - 0.16)
	local skb = max(0, 1.9 * (1 - wyjscie(v, 2)) - 0.10 * exp(-9 * ez) * sin(ez * 34)) + 0.35 * abs(kat) + (if za > 0 then 2.5 * (1 - exp(-13 * za) * cos(za * 16)) else 0)
	daj("Skobel", Z * staw("Gora", "Skobel") * KAT(skb, 0, 0), if v <= 0 then 0 else sprezyscie(min(1, v * 1.6)))
	-- światło w środku: w szparze pod wiekiem, po otwarciu na dnie miski
	local sw = if od > 0 then (0.35 + 0.13 * s.klasa) * (1 - 0.6 * gladko(0.4, 1.3, od)) * skz else moc
	krycie(s.zar.m, if sw > 0.02 and jest then 1 - min(0.95, sw) else 1)
	barwa(s.zar.m, if od > 0 then s.neon else s.nic) -- barwa klasy dopiero po otwarciu
	local gr = if od > 0 then 0.03 * k else (0.05 + 0.5 * sin(szp)) * k
	s.zar.m.Size = s.zar.b * V3(k, gr / 0.05, k)
	s.zar.m.CFrame = if od > 0 then G * CF(0, -0.055 * k * sy.Y, 0) else G * CF(0, 0.5 * gr - 0.02 * k, 0) * KAT(0.5 * szp, 0, 0)
	return G, k, kat, moc, nr, skz
end

---------------------------------------------------------------- orb
function O:_orb(t) -- wypływa z miski, wisi nad kapsułą, potem łukiem siada na ziemi
	local s, r = self, self.rO
	local a = s.C + Y * (0.42 * SRED)
	local h = s.C + s.F * 0.35 + Y * (0.62 * SRED + 0.9 + r)
	local b = s.Q + Y * BANKA
	local w = wyjscie(clamp((t - ORBT) / (0.34 + 0.02 * s.klasa), 0, 1), 3)
	local p = a:Lerp(h, w) + Y * (0.10 * sin((t - ORBT) * 7) * w)
	local x = clamp((t - s.WYL) / (s.SPAD - s.WYL), 0, 1)
	if x > 0 then p = p:Lerp(b, x * x * (1.6 - 0.6 * x)) + Y * (6 * x * (1 - x) * (1 - 0.3 * x)) end
	return p
end
function O:_odlot(t) -- mały orb z miejsca zwierzaka do zagrody: w górę, potem coraz szybciej w +Z boiska
	local s = self
	local x = clamp((t - s.KY - 0.16) / (s.KON - s.KY - 0.18), 0, 1)
	local a = s.Q2 + Y * (0.5 * s.wysK)
	local z = Boisko.CF:VectorToWorldSpace(Vector3.zAxis)
	return a + Y * (3.2 * wyjscie(x, 2) + 9 * x ^ 2.2) + z * (3 * x + 44 * x ^ 2.6), x
end
local function skala(s, t) -- wielkość zwierzaka po odsłonięciu
	local k = 1
	for _, w in s.wzrost do
		if t > w.t then k = mix(k, w.k, sprezyscie(min(1, (t - w.t) / 0.24))) end
	end
	return k
end

---------------------------------------------------------------- jedna chwila
function O:_rysuj(t)
	local s = self
	local zg = s.zegar -- ruchy w tle idą dalej, nawet gdy scena czeka na model
	local kam = s:kamera()
	L.kamera(kam.Position)
	local bok, gora, patrz = kam.RightVector, kam.UpVector, kam.LookVector
	s:_bramkarz(t)
	local G, kk, kat, mocS, nrS, skz = s:_kapsula(t)
	local M, kl = MOC[s.klasa], ORB[s.klasa]
	local ODS, KY, SPAD = s.ODS, s.KY, s.SPAD
	local od, eo = t - OTW, t - ODS
	local dW = Zwierzaki.dane(s.wynik.id)

	-- który krok losowania trwa
	local nr = 0
	for i, k in s.kroki do if t >= k.t then nr = i end end
	local krok = s.kroki[nr]
	local ek = if krok then t - krok.t else 9
	local kP = if eo > 0 then skala(s, t) else 1
	local Qt = s.Q:Lerp(s.Q2, if s.kk ~= 1 then clamp((kP - 1) / (s.kk - 1), 0, 1) else 0)
	local napiecie = gladko(s.LK + 0.08, ODS - 0.06, t)

	-- przygaszenie świata od klasy, od otwarcia: przy szarym orbie nic się nie dzieje
	if s.cc then
		local c = M.noc * gladko(OTW - 0.04, OTW + 0.30, t) * (1 - gladko(KY - 0.1, s.KON - 0.15, t))
		s.cc.Enabled = c > 0.01
		s.cc.Brightness, s.cc.Contrast, s.cc.Saturation = -0.07 * c, 0.05 * c, 0.08 * c
		s.cc.TintColor = BIEL:Lerp(RGB(222, 216, 250), c)
	end

	-- pasek światła w szczelinie, przechyla się razem z kapsułą
	local a = if od < 0 then mocS else 0
	if nrS == 3 and od < 0 then a = max(a, 0.30 * gladko(WST[3][1], WST[3][1] + 0.2, t)) end -- po trzecim szarpnięciu zostaje cienka linia
	krycie(s.szpara.m, if a > 0.02 then 1 - 0.9 * a else 1)
	if a > 0.02 then
		local d = CFrame.fromAxisAngle(s.F, -kat) * s.R
		local gr = 0.05 + 0.10 * a
		s.szpara.m.Size = s.szpara.b * V3(0.56 * kk, gr, gr)
		s.szpara.m.CFrame = CFrame.fromMatrix(G.Position + s.F * (0.50 * kk) + Y * (0.02 * kk), d, s.F:Cross(d))
	end

	-- piłka w łapach pulsuje neutralnym światłem, w locie zostawia krótki ślad
	local pu = if s.bram then gladko(GORA - 0.14, GORA + 0.08, t) * (1 - gladko(RZUT, RZUT + 0.14, t)) else 0
	local f = 0.5 - 0.5 * cos((t - GORA) * TAU / 0.36) -- niecałe trzy łagodne oddechy na sekundę
	local sk = if s.bram then (t - SKIN) / 0.34 else -1 -- 0–1: piłka właśnie zmieniła się w kulę krainy
	local bl = if sk > 0 and sk < 1 then (1 - sk) ^ 1.5 else 0
	tarcza(s.blask, G.Position + patrz * 0.4, patrz, RP * (1.7 + 0.5 * f + 0.9 * bl), pu * (0.42 + 0.30 * f + 0.25 * bl))
	local le = if s.bram and t > RZUT and t < LAD then sin(pi * clamp((t - RZUT) / (LAD - RZUT), 0, 1)) ^ 0.6 else 0
	for i, m in s.slad do
		if sk > 0 and sk < 1 then -- te same kostki rozpryskują się na boki i w górę, z dala od pyszczka
			local a = pi * (i - 0.5) / #s.slad
			kostka(m, G.Position + (bok * cos(a) + gora * (0.25 + 0.75 * sin(a))) * (RP * (1.0 + 1.3 * wyjscie(sk, 3))), 0.34 * RP * (1 - sk) ^ 0.7, 1, KAT(i, zg * 5 + i, 0))
			continue
		end
		kostka(m, s:_tor(max(RZUT, t - 0.045 * i)), (1.0 - 0.18 * i) * RP * le, 0.75, KAT(i, zg * 5 + i, 0))
	end

	-- orb: kula z łapką. Najpierw leci, potem jest bańką dookoła sylwetek, na końcu mały odlatuje do zagrody
	local op, ore, okr, wid, leci = nil, 0, 0, 1, nil -- miejsce, promień, przezroczystość, widoczność dodatków, tor ogona
	local RB = BANKA
	if t >= ORBT and t < SPAD then
		op, leci = s:_orb(t), function(q) return s:_orb(q) end
		ore = s.rO * mix(0.30, 1, sprezyscie(clamp((t - ORBT) / 0.36, 0, 1))) * (1 + 0.035 * sin((t - ORBT) * 11))
	elseif t >= SPAD and eo < 0.12 then
		local q = clamp((t - SPAD) / 0.22, 0, 1)
		ore = mix(s.rO, RB, sprezyscie(q)) * (1 + 0.05 * exp(-10 * ek) - 0.07 * napiecie + (if eo > 0 then 0.09 + 1.6 * eo else 0))
		op = s.Q + Y * max(ore, RB) + s.R * (0.05 * napiecie * sin(zg * 68))
		okr, wid = mix(0, 0.78, gladko(0, 0.8, q)), 1 - gladko(0, 0.6, q)
		if eo > 0 then okr = mix(okr, 1, eo / 0.12) end
	elseif s.bezPeta and eo >= 0 and t < KY + 0.16 then -- model się nie zbudował: zamiast zwierzaka orb jego klasy
		op, ore = Qt + Y * (0.5 * s.wysK + 0.15 * sin(zg * 3)), s.rO * 1.3 * sprezyscie(clamp(eo / 0.25, 0, 1))
	elseif t >= KY + 0.16 and t < s.KON then
		local x
		op, x = s:_odlot(t)
		leci = function(q) return (s:_odlot(q)) end
		ore = (0.30 + 0.22 * s.rO) * sprezyscie(clamp((t - KY - 0.16) / 0.14, 0, 1)) * (1 - gladko(0.86, 1, x))
	end
	for n, c in s.kula do
		local kr = if op and ore > 0.02 then (if n == "Lapka" then 1 - (1 - okr) * wid elseif n == "Blik" then 1 - (1 - okr) * (0.45 + 0.55 * wid) else okr) else 1
		krycie(c.m, kr)
		if kr < 1 then
			rozmiar(c, 2 * ore)
			c.m.CFrame = CFrame.lookAt(op, kam.Position) * KAT(0, 0, 0.12 * sin(zg * 2.3)) -- przodem do kamery, lekko się kołysze
		end
	end
	local dl, t0 = 0.10 + 0.03 * s.klasa, if t < SPAD then ORBT else KY + 0.16
	for i, m in s.ogon do
		local u = i / #s.ogon
		if leci and ore > 0.02 and t - dl * u > t0 then
			kostka(m, leci(t - dl * u), (0.90 - 0.72 * u) * ore, min(1, 0.95 * M.ogon), KAT(0.7 * i, zg * 4 + i, 0))
		else
			krycie(m, 1)
		end
	end
	-- poświata za orbem, bańką i zwierzakiem
	if s.luna then
		local p, r, m = op, ore * 2.1, 0.9
		if t >= SPAD and eo < 0 then
			r, m = RB * 1.75 * (1 + 0.10 * exp(-9 * ek)), 0.75 + 0.35 * napiecie
		elseif eo >= 0 and t < KY + 0.16 then
			p = nil
		end
		tarcza(s.luna, (p or Qt) + patrz * 0.3, patrz, 0.75 * r, if p and ore > 0.02 then min(0.95, M.luna * m) else 0)
		local h = dW.wys * kP
		tarcza(s.luna2, Qt + Y * (0.52 * h) + patrz * 1.2, patrz, (0.80 + 0.05 * s.klasa) * h * wyjscie(clamp(eo / 0.25, 0, 1), 3),
			if eo > 0 and t < KY + 0.3 then min(0.9, M.luna * (0.55 + 0.45 * exp(-1.5 * eo)) * (1 - gladko(KY, KY + 0.3, t))) else 0)
	end

	-- słup światła: przy otwarciu z miski, przy odsłonięciu pod zwierzakiem
	for i, x in s.slup do
		local q, p, w, h = od, s.C + Y * (0.5 * SRED), 1.0, 7
		if eo > -0.02 then q, p, w, h = eo + 0.02, Qt, 0.8 + 0.33 * dW.wys * kP, 6 + 1.5 * s.wysK end
		local ak = if q > 0 then gladko(0, 0.08, q) * (1 - gladko(0.22 + 0.10 * i, 0.70 + 0.15 * i, q)) * M.slup else 0
		p += patrz * (if eo > -0.02 then 1.0 + 0.5 * s.rk else 0.9) -- za orbem i za zwierzakiem, żeby ich nie zasłaniał
		promien(x, p, p + Y * (h * wyjscie(clamp(q / 0.30, 0, 1), 3) + 0.1), (if i == 1 then 0.62 else 0.30) * w, ak * (if i == 1 then 0.45 else 0.7))
	end

	-- krąg pod bańką i zwierzakiem, w barwie klasy
	local widK = gladko(SPAD, SPAD + 0.15, t) * (1 - gladko(KY - 0.05, KY + 0.22, t))
	local puls = if eo < 0 then exp(-9 * ek) else 0
	for i = 1, 2 do
		local c = s.kregi[i]
		local r = (if i == 1 then 1.0 else 1.24) * max(RB * 1.12, dW.r * kP * 1.45) * (1 + 0.07 * puls + 0.02 * sin(zg * 4 + i)) * sprezyscie(clamp((t - SPAD) / 0.3, 0, 1))
		local kr = widK * (if i == 1 then (if s.klasa == 1 then 0.70 else 0.95) else (if s.klasa >= 3 then 0.5 else 0))
		krycie(c.m, 1 - kr)
		if kr > 0.01 then
			local kol = if i == 1 then s.neon:Lerp(s.neonJ, 0.15 + 0.6 * puls) else s.neon
			barwa(c.m, kol)
			c.m.Size = V3(c.b.X * r, c.b.Y, c.b.Z * r)
			c.m.CFrame = CF(Qt.X, s.y + 0.07 + 0.02 * i, Qt.Z)
		end
	end
	-- fale: zatrzask, otwarcie, lądowanie orbu, odsłonięcie, wzrost. Szary orb ma tylko cichy krąg przy zatrzasku
	local fale = {}
	local function fala(t0, r, dl, kol, p) if t >= t0 and t < t0 + dl then table.insert(fale, { (t - t0) / dl, r, kol, p or Qt }) end end
	fala(ZAT, 1.5, 0.32, ZATRZASK, G.Position)
	if M.fale > 0 then
		fala(OTW, 2.6 + 0.6 * s.klasa, 0.50, s.neon, s.C)
		fala(SPAD, 2.4 + 0.4 * s.klasa, 0.45, s.neon)
		fala(ODS, 4.0 + 0.9 * s.klasa, 0.60, s.neon)
		if M.fale > 1 then fala(ODS + 0.12, 5.5 + 1.2 * s.klasa, 0.75, s.neonJ) end
		for _, w in s.wzrost do if w.k > 1 then fala(w.t, 2.0 + 2.2 * w.k, 0.42, s.neon) end end
	end
	for i = 3, #s.kregi do
		local c, f = s.kregi[i], fale[#fale - (i - 3)]
		if f then
			local r = 0.6 + f[2] * wyjscie(f[1], 3)
			c.m.Transparency = 1 - 0.95 * (1 - f[1]) ^ 1.4
			barwa(c.m, f[3])
			c.m.Size = V3(c.b.X * r, c.b.Y, c.b.Z * r)
			c.m.CFrame = CF(f[4].X, s.y + 0.14 + 0.02 * i, f[4].Z)
		else
			krycie(c.m, 1)
		end
	end

	-- cienie: pod kapsułą i pod orbem albo zwierzakiem
	local function cien(i, p, r, h)
		local c = s.cienie[i]
		local w = if p then clamp(1 - h / 9, 0, 1) else 0
		local jest = w > 0.02 and r > 0.05
		krycie(c.m, if jest then 1 - 0.5 * w else 1)
		if jest then
			c.m.Size = V3(c.b.X * r, c.b.Y, c.b.Z * r)
			c.m.CFrame = CF(p.X, s.y + 0.03 + 0.005 * i, p.Z)
		end
	end
	local gp = G.Position
	cien(1, if skz > 0.05 then gp else nil, 0.46 * kk, max(0, gp.Y - s.y - 0.5 * kk))
	if eo > 0 and t < KY + 0.25 then
		cien(2, Qt, dW.r * kP * 1.05 * (1 - gladko(KY, KY + 0.25, t)), 0)
	else
		cien(2, op, min(ore, 1.4) * 0.8, if op then max(0, op.Y - s.y - ore) else 0)
	end

	-- pył: lądowanie, szarpnięcia (po stronie, na którą się toczy), zniknięcie kapsuły, odsłonięcie, zniknięcie zwierzaka
	local grupa = {}
	local function pyl(t0, p, daleko, duzy, dl, strona) if t > t0 and t < t0 + dl then table.insert(grupa, { t0, p, daleko, duzy, dl, strona }) end end
	if s.bram then pyl(ODB, s.B1, 1.0, 0.20, 0.30) end
	pyl(LAD, s.C, 1.3, 0.26, 0.34)
	for i, w in WST do pyl(w[1] + 0.08, s.C + s.R * (s.st * STRONA[i] * (0.5 + 0.3 * i)), 0.55 + 0.22 * i, 0.13 + 0.05 * i, 0.34, s.st * STRONA[i]) end
	pyl(ODS, s.Q, 1.3, 0.22, 0.42)
	pyl(s.ZNIK + 0.10, s.C + Y * 0.6, 1.5, 0.36, 0.46)
	pyl(KY + 0.10, Qt, 0.8 + 0.5 * s.rk, 0.16 + 0.05 * s.rk, 0.42)
	for i, p in s.pyl do
		local z = grupa[(i - 1) // NA_PYL + 1]
		if not z then
			krycie(p, 1)
			continue
		end
		local q = clamp((t - z[1]) / z[5], 0, 1)
		local j = (i - 1) % NA_PYL
		local f = TAU * (j / NA_PYL + 0.1 * los(j, z[1]))
		local d = if z[6] then s.R * (z[6] * (0.6 + 0.8 * los(j, 2))) + s.F * (j / (NA_PYL - 1) * 2 - 1) * 0.9 else V3(cos(f), 0, sin(f))
		local r = z[4] * (0.6 + 0.7 * los(j, 5 + z[1])) * max(0, sin(pi * min(1, q * 0.85 + 0.15))) ^ 0.7
		kostka(p, z[2] + d * (z[3] * (0.45 + 0.55 * wyjscie(q, 3))) + Y * (r * 0.7 + 0.5 * q * (0.4 + los(j, 7))), 1.7 * r, 1, KAT(0, f + 2 * q, 0))
	end

	-- w bańce: na dole sylwetka, inna w każdym kroku, a nad nią jeden duży pytajnik
	local jaki = if t >= SPAD and eo < 0 then (krok or s.kroki[1]).id else nil
	local wejZ = 0
	if jaki then
		local z = s.syl[jaki]
		local wej = sprezyscie(clamp((t - SPAD - 0.04) / 0.22, 0, 1))
		local pod = if krok then exp(-11 * ek) else 0
		local ostatni = nr == #s.kroki
		wejZ = wej
		z:rozmiar(max(0.05, s.skS[jaki] * wej * (1 + 0.12 * pod * (if ostatni then 1.6 else 1) - 0.10 * napiecie)))
		local dr = napiecie * 0.05
		z:ustaw(CF(s.Q + s.R * (dr * sin(zg * 71)) + Y * (0.12 + 0.20 * pod)) * s.przod * KAT(0, -0.30 * s.st + 0.45 * pod * (if nr % 2 == 0 then 1 else -1), dr * 0.8 * sin(zg * 63)), { t = zg, oko = kam.Position })
		local k = PYT * wej * (1 + 0.16 * pod + 0.10 * napiecie)
		local p = s.Q + Y * (0.12 + SYLW + 0.5 * PYT + 0.12 * pod + 0.04 * sin(zg * 3.4)) - s.R * (dr * sin(zg * 71))
		s.znak.m.Size = s.znak.b * max(0.05, k)
		local doK = ((kam.Position - p) * PLASKO).Unit
		p += doK * (BANKA + 0.15) -- przed bańką: nic go nie barwi ani nie rozjaśnia
		local cf = CFrame.lookAlong(p, doK) * KAT(0, 0, 0.09 * sin(zg * 2.6) + 0.16 * pod * (if nr % 2 == 0 then 1 else -1))
		s.znak.m.CFrame = cf
		for i, o in s.znak.obrys do
			o.Size = s.znak.m.Size
			o.CFrame = cf * CF(0.075 * k * (if i <= 2 then 1 else -1), 0.075 * k * (if i % 2 == 0 then 1 else -1), 0.12)
		end
	end
	krycie(s.znak.m, if wejZ > 0.02 then 0 else 1)
	for _, o in s.znak.obrys do krycie(o, if wejZ > 0.02 then 0 else 1) end
	if s.bylS ~= jaki then
		if s.bylS then s.syl[s.bylS]:pokaz(false) end
		if jaki then s.syl[jaki]:pokaz(true, s.dom) end
		s.bylS = jaki
	end

	-- właściwy zwierzak
	if s.pet then
		local widP = eo >= 0 and t < KY + 0.24
		if widP then
			local kon = (t - KY) / 0.24 -- na końcu wybija się w górę, wiruje i maleje do zera
			local wy = if kon > 0 then (1 + 0.12 * sin(pi * min(1, kon * 2))) * (1 - gladko(0.25, 1, kon)) else 1
			s.pet:rozmiar(max(0.02, kP * (0.55 + 0.45 * sprezyscie(clamp(eo / 0.24, 0, 1))) * wy))
			-- radosny skok z obrotem, przy każdym wzroście przysiad i kolejny podskok
			local sk, kr = 0, 0
			local x = eo / 0.56
			if x < 1 then sk, kr = 4 * x * (1 - x) * (0.8 + 0.22 * s.klasa), (if s.klasa > 1 then TAU * gladko(0, 1, x) else 0) end
			local zgn = if eo > 0.54 then exp(-9 * abs(eo - 0.60)) else 0
			for _, w in s.wzrost do
				local q = (t - w.t) / 0.26
				if q > 0 and q < 1 then sk += 4 * q * (1 - q) * 0.45 * w.k end
				if q > 1 and q < 2 then zgn = max(zgn, sin(pi * (q - 1))) end
			end
			if kon > 0 then sk, kr = sk + 0.5 * s.wysK * wyjscie(min(1, kon), 2), kr + TAU * kon * kon end
			s.pet:ustaw(CF(Qt) * s.przod * KAT(0, -0.30 * s.st + kr, 0), { t = zg, skok = sk, zgniot = zgn, radosc = max(0, 1 - max(0, eo - 0.7) * 0.6), patrz = 0.12 * s.st })
		end
		if s.bylP ~= widP then
			s.bylP = widP
			s.pet:pokaz(widP, s.dom)
		end
	end

	-- błysk (nie dla szarych) i promienie za zwierzakiem (fiolet i złoto)
	local srP = Qt + Y * (0.52 * dW.wys * kP)
	if s.blysk then
		local bl, br, bp = 0, 1, srP
		local function blysk(t0, dl, sila, r0, r1, p)
			local q = (t - t0) / dl
			if q > 0 and q < 1 then bl, br, bp = sila * (1 - q) ^ 1.5, r0 + r1 * wyjscie(q, 3), p end
		end
		blysk(OTW, 0.26, 0.8, 1.4, 2.0, s.C + Y * (0.6 * SRED))
		blysk(SPAD, 0.22, 0.7, 1.2, 1.4, s.Q + Y * RB)
		blysk(ODS - 0.03, 0.34, 1, 2.0, 1.2 + 0.4 * s.klasa, srP)
		blysk(KY + 0.10, 0.26, 0.8, 0.7, 0.5 * s.wysK, s.Q2 + Y * (0.6 * s.wysK))
		tarcza(s.blysk, bp, patrz, 0.8 * br, bl * M.blysk)
	end
	local prA, prD, prS = 0, 1, srP -- krycie, długość, środek
	if eo > 0 then
		prA, prD = gladko(0, 0.12, eo) * widK * (0.62 + 0.30 * exp(-1.2 * eo)), (2.6 + 0.5 * s.klasa) * max(1, kP * 0.8) * wyjscie(min(1, eo / 0.4), 3)
	elseif t > ORBT and op then -- za orbem, a potem dopiero w napięciu tuż przed odsłonięciem
		local w = if t < SPAD then gladko(ORBT, ORBT + 0.3, t) else max(0.75 * napiecie, 1 - gladko(SPAD, SPAD + 0.25, t))
		prA, prD, prS = 0.70 * w, ore * 1.2 + 0.3 * s.klasa, op
	end
	for i, x in s.prom do
		local f = i / M.prom * TAU + zg * 0.5 + 0.15 * sin(zg * 0.9 + i)
		local d = bok * cos(f) + gora * sin(f)
		local sr = prS + patrz * 1.6
		promien(x, sr + d * 0.4, sr + d * (prD * (1 + 0.28 * los(i, 5))), 0.05 + 0.035 * prD, prA)
	end

	-- iskry: z miski przy otwarciu, do środka przed odsłonięciem, rozprysk przy odsłonięciu, na końcu tyle zostaje ze zwierzaka
	local akc = AKCENT[s.wynik.wariant]
	for i, x in s.isk do
		local a1, a2, a3 = los(i, 1), los(i, 2), los(i, 3)
		local f = TAU * (i / #s.isk + 0.05 * a1)
		local ma = i <= M.isk
		local obrot = KAT(zg * 3 + i, zg * 4 + 2 * i, 0)
		local kol = if akc and i % 2 == 0 and eo > 0 then akc[i // 2 % #akc + 1] else (if i % 3 == 0 then s.jasny else kl)
		if ma and od > 0 and od < 0.8 then
			local v = V3(cos(f) * (1.2 + 2.2 * a2), 6.0 + 4.5 * a3, sin(f) * (1.2 + 2.2 * a2))
			local q = od - 0.10 * a1
			local function m(q2) return s.C + Y * (0.5 * SRED) + v * q2 - Y * (9 * q2 * q2) end
			barwa(x, S.E(kol))
			kostka(x, m(q), if q > 0 then 0.27 * max(0, sin(pi * clamp(q / 0.70, 0, 1))) ^ 0.7 else 0, 1, obrot)
		elseif ma and eo < 0 and t > s.LK then
			local cz = ODS - 0.08 - s.LK
			local q = ((t - s.LK) / cz * 1.6 + a1) % 1
			local wid2 = sin(pi * q) * gladko(s.LK, s.LK + 0.15, t) * (1 - gladko(ODS - 0.14, ODS - 0.05, t))
			local d = V3(cos(f + q * 1.6), 0.10 + 0.6 * a2, sin(f + q * 1.6))
			local r = RB * 0.9 + (2.0 + 0.8 * a3) * (1 - q) ^ 1.4
			local c = s.Q + Y * RB
			barwa(x, S.E(kol))
			kostka(x, c + d * r, 0.27 * max(0, wid2), 1, obrot)
		elseif ma and eo > 0 and eo < 1.0 and t < KY + 0.05 then
			local d = V3(cos(f), 0.25 + 1.1 * a2, sin(f)).Unit
			local v = (3.6 + 0.8 * s.klasa) * (0.6 + 0.6 * a3)
			local function m(q) return srP + d * (0.8 + v * (1 - exp(-3.2 * q)) / 2.0) - Y * (2.2 * q * q) end
			barwa(x, S.E(kol))
			kostka(x, m(eo), 0.34 * (1 - clamp(eo / (0.6 + 0.4 * a1), 0, 1)) ^ 0.8, 1, obrot)
		elseif i <= ZNIKA and t > KY + 0.06 and t < s.KON then
			-- spirala dookoła znikającego zwierzaka, potem wszystkie doganiają mały orb
			local dl = s.KON - KY - 0.10
			local function m(tt)
				local q = clamp((tt - KY - 0.06) / dl, 0, 1)
				local g = f + 5 * q
				local c = s.Q2 + Y * ((0.15 + 0.6 * a2) * s.wysK + 1.2 * q)
				local w = c + V3(cos(g), 0, sin(g)) * ((0.5 + 0.5 * a3) * (s.rk + 0.4) * (1 - 0.6 * q))
				return w:Lerp((s:_odlot(tt - 0.03 - 0.10 * a1)), gladko(0.22 + 0.25 * a1, 0.85, q))
			end
			local q = clamp((t - KY - 0.06) / dl, 0, 1)
			barwa(x, S.E(kol))
			kostka(x, m(t), (0.26 + 0.05 * s.rk) * max(0, sin(pi * q ^ 0.6)) ^ 0.7, 1, obrot)
		else
			krycie(x, 1)
		end
	end
	-- cukrowe konfetti od niebieskich wzwyż: kostki odbijają się od trawy
	for i, p in s.konf do
		local q = eo - 0.04 * los(i, 9)
		local zycie = min(1.5 + 0.4 * los(i, 8), s.KON - ODS - 0.06)
		if q <= 0 or q > zycie then
			krycie(p, 1)
		else
			local f = 0.7 + (TAU - 1.4) * ((i - 0.5) / #s.konf + 0.05 * (los(i, 4) - 0.5)) -- nie leci prosto do widza, bo zasłoniłoby zwierzaka
			local d = s.F * cos(f) + s.R * sin(f)
			local v, vy = 2.0 + 3.4 * los(i, 5), 8 + 5 * los(i, 6)
			local g, h, tt, y0 = 24, 0, q, 0.5
			local t1 = (vy + sqrt(vy * vy + 2 * g * y0)) / g -- pierwszy lot, potem dwa niższe odbicia
			if tt < t1 then
				h = y0 + vy * tt - g / 2 * tt * tt
			else
				tt -= t1
				local vb = (g * t1 - vy) * 0.42
				if tt > 2 * vb / g then
					tt -= 2 * vb / g
					vb *= 0.4
				end
				h = max(0, vb * tt - g / 2 * tt * tt)
			end
			local r = (0.10 + 0.09 * los(i, 7)) * min(1, q / 0.08) * (1 - gladko(zycie - 0.35, zycie, q))
			kostka(p, s.Q + d * (1.2 + v * (1 - exp(-1.1 * q))) + Y * (h + r), 1.7 * r, 1, KAT(5 * h, i + 2 * h, 0))
		end
	end

	-- lampa idzie za światłem
	if s.lampa then
		local lm, lp = 0, s.C + Y * (0.6 * SRED)
		if t < SPAD then
			lm = if od > 0 then 0.7 + 0.8 * exp(-4 * od) else 0 -- wcześniej zostawia na trawie odblask, który niczego nie znaczy
			if op then lp = op + s.F * 0.8 end
		else
			lm, lp = widK * (if eo > 0 then 0.6 + 1.2 * exp(-4 * eo) else 0.5 + 0.3 * napiecie + 0.2 * puls), Qt + Y * 2.2 + s.F * 1.6
		end
		s.latarnia.CFrame = CF(lp)
		s.lampa.Brightness = lm * M.lampa
	end
end

---------------------------------------------------------------- kamera: siatka → kinowe zbliżenie → odskok przed rzutem → kapsuła → bańka → zwierzak → powrót do gracza
-- Cały czas jest nad wolną murawą przed bramką, więc nie przelatuje przez siatkę, płot ani ozdoby.
function O:kino() -- czarne pasy: 0–1, nil po początku
	local s, t = self, self.t
	if not s.bram or t >= LAD then return nil end
	return gladko(0.78, 1.10, t) * (1 - gladko(ZAMACH + 0.06, RZUT + 0.02, t))
end
function O:kamera()
	local s, t = self, self.t
	local p, c, fov
	local w2 = gladko(s.WYL - 0.10, s.SPAD + 0.22, t)
	local w3 = gladko(s.ODS - 0.02, s.ODS + (if s.kk > 1.2 then 0.40 + 0.26 * #s.wzrost else 0.45), t)
	local p1, c1, f1 = kadr(s, 1, gladko(LAD, OTW, t))
	local p2, c2 = kadr(s, 2, gladko(s.SPAD, s.ODS, t))
	local p3, c3, f3 = kadr(s, 3, 0)
	p, c, fov = p1:Lerp(p2, w2):Lerp(p3, w3), c1:Lerp(c2, w2):Lerp(c3, w3), mix(f1, f3, w3)
	c += Y * (0.9 * sin(pi * clamp((t - ORBT) / (s.SPAD - ORBT), 0, 1)) ^ 2) -- za orbem w powietrzu
	local w0 = if s.bram then gladko(ZAMACH, RZUT + 0.16, t) else 1
	if w0 < 1 then
		-- siatka: patrzy na piłkę i bramkarza i wyraźnie się od nich odsuwa, żeby zbliżenie miało się od czego odbić; zbliżenie: nisko, coraz bliżej, węższy kąt
		local b = s.bram
		local mx = 0.5 * (b.k1.X + (BR:PointToObjectSpace(s.B)).X)
		local x = gladko(CHWYT + 0.10, STOI, t)
		local pa, ca = V3(b.kamX, 5.4, 18.5 + 5.0 * gladko(0.05, 0.85, t)), V3(mix(mx, RZUCA.X, x), 2.6, mix(-0.4, RZUCA.Z, x))
		local z = gladko(0.80, 1.28, t)
		local bl = 9.4 - 1.0 * gladko(1.10, ZAMACH + 0.1, t)
		local d = BR:VectorToObjectSpace((s.C + s.F * 9 - s.K2) * PLASKO).Unit
		local pb, cb = RZUCA + d * bl + V3(-0.7, 2.2, 0), RZUCA + V3(0, 5.0, 0)
		p, c = (BR * pa:Lerp(pb, z)):Lerp(p, w0), (BR * ca:Lerp(cb, z)):Lerp(c, w0)
		fov = mix(mix(50, 40, z), fov, w0)
	end
	-- drgnięcie: rzut, odbicie, lądowanie, każde szarpnięcie, otwarcie i odsłonięcie rzadkiego
	local d = 0
	local function uderz(t0, sila)
		local e = t - t0
		if e > 0 and e < 0.4 then d += sila * exp(-12 * e) * sin(e * 46) end
	end
	if s.bram then uderz(ODB, 0.05) end
	uderz(LAD, 0.06)
	for i, w in WST do uderz(w[1] + 0.05, 0.03 + 0.025 * i) end
	uderz(OTW, 0.04 + 0.015 * s.klasa)
	if s.klasa >= 3 then uderz(s.ODS, 0.02 * s.klasa) end
	fov -= if t > s.ODS then (0.6 + 0.35 * s.klasa) * exp(-7 * (t - s.ODS)) else 0
	local cf = CFrame.lookAt(p + Y * d, c + Y * (0.6 * d))
	local od = if s.ciecie then 1 else gladko(s.t0, s.t0 + 0.72, t)
	if od < 1 then cf, fov = s.kam0:Lerp(cf, od), mix(s.fov0, fov, od) end
	local wr = if s.powrot then gladko(s.KY + 0.06, s.KON, t) else 0
	if wr > 0 then
		local q, f = s.powrot, nil
		if type(q) == "function" then q, f = q() end
		if q then -- prosto w tył, a nad kotkiem łukiem
			local dl = (q.Position - cf.Position).Magnitude
			cf, fov = cf:Lerp(q, wr) + Y * (min(5, 0.12 * dl) * sin(pi * wr)), mix(fov, f or 50, wr)
		end
	end
	return cf, fov
end
-- „1 IN N” w tej chwili: na każdym kroku staje na jego liczbie, a potem przewija się do następnej; przed ostatnim krokiem prawie zawisa
function O:_liczba(t, nr)
	local a, b = self.kroki[nr], self.kroki[nr + 1]
	if not b then return a.szansa end
	local q = clamp((t - a.t) / (b.t - a.t), 0, 1)
	local u = if nr == #self.kroki - 1 then 0.14 * wyjscie(q, 2) else clamp((q - 0.22) / 0.78, 0, 1) ^ 1.5
	return floor(a.szansa + (b.szansa - a.szansa) * u + 1e-6)
end

local CZEKA_SCENA, CZEKA_PET = 5, 4 -- najdłuższe czekanie na siatki; potem gra idzie dalej bez nich
function O:ustaw(dt)
	local s = self
	if s.po then return true end
	if not s.gotowe then s:_bramkarz(s.t0) end -- stoi tam, gdzie skończył
	if not s.gotowe then -- pierwsze użycie: siatki jeszcze się budują, scena czeka na pierwszej klatce
		s.czeka += dt
		if s.czeka > CZEKA_SCENA then
			s.napis("wynik", s.wynik)
			s.napis("koniec")
			s:usun()
			return true
		end
		return false
	end
	s.zegar += dt
	local tempo = 1
	if s.szybko then
		s.tS = s.tS or s.t
		tempo = if s.t < s.ODS then max(1, (s.ODS - s.tS) / 0.5) else max(1, (s.KON - max(s.ODS, s.tS)) / 0.95)
	end
	local t = s.t + dt * tempo
	if s.szybkoP and not s.szybko and s.t < LAD then
		s.tP = s.tP or s.t
		t = min(LAD, s.t + dt * max(1, (LAD - s.tP) / 0.45)) -- ląduje co do klatki, choćby krok był długi
	end
	if s.t < s.ODS and t >= s.ODS and not s.pet and not s.bezPeta then -- zwierzak jeszcze się buduje: bańka drży dalej
		s.brak += dt
		if s.brak > CZEKA_PET then s.bezPeta = true else t = s.ODS - 0.001 end
	end
	s.t = t
	-- napisy
	local nr = s.nrKroku
	while s.kroki[nr + 1] and t >= s.kroki[nr + 1].t do nr += 1 end
	if nr > s.nrKroku then
		s.nrKroku = nr
		local k = s.kroki[nr]
		s.liczba = k.szansa
		if t < s.ODS then s.napis("tasma", { szansa = k.szansa, nr = nr, ile = #s.kroki, klasa = k.klasa }) end
	elseif nr > 0 and t < s.ODS then
		local n = s:_liczba(t, nr)
		if n ~= s.liczba then
			s.liczba, s.licznik.szansa = n, n
			s.napis("licznik", s.licznik)
		end
	end
	if t >= s.ODS and not s.bylWynik then
		s.bylWynik = true
		s.napis("wynik", s.wynik)
	end
	if t >= s.KON then
		s.napis("koniec")
		s:usun()
		return true
	end
	s:_rysuj(t)
	return false
end
return O
