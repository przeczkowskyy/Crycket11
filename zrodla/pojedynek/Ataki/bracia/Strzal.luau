--!native
--!optimize 2
-- STRZAŁ „RED THREAD”: atramentowa noc, ogromny biały księżyc i jedyna barwa: czerwona nitka.
-- Kotek woła „RED!!” i rzuca szalik w ciemność, która zasłania księżyc. Łapie go czarny brat z siódemką i kręci kotkiem jak młotem. Zbliżenie oczu przez cały ekran, cisza (Oczy.luau).
-- Bracia wiszą na tle księżyca i kopią razem: „THREAD!!”. Z nitki wyskakują dwa olbrzymie koty (Bestia.luau), pędzą na widza obok piłki, przy bramce splatają się w jednego: jedno oko z bursztynu, drugie z lodu.
-- Siłowanie: spleciony kot obejmuje to, co postawił bramkarz, i zaciska na nim zwoje. Gol: staje dęba, miażdży i zwija się w dwa motki z oczami, które obiegają bramkę i zawiązują na niej wielką kokardę; wracają barwy, bracia przybijają piątkę.
-- Obrona: nitki strzelają, kot zwija się w jeden motek z oczami, który wtacza się z braćmi.
-- Szalik jest zawsze w łapach albo luźno na barkach. Ani on, ani nitka nie owijają nikomu szyi ani buzi, bramkarzowi też nie: przy jego głowie nitka się urywa (Odc.omija).
-- Bracia: Kot.luau i Plan.luau (ruch), siatki z modele/skille/bracia_kot.py. Umowa: KONTRAKT.md.
-- Tor piłki jest w układzie sceny; wszystko inne liczy się już na boisku (L.P), więc rysuje się w L.naBoisku.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local Tempo = require(script.Parent.Tempo)
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Kot = require(script.Parent.Kot)
local Plan = require(script.Parent.Plan)
local Oczy = require(script.Parent.Oczy)
local Bestia = require(script.Parent.Bestia)
local Bramka = require(script.Parent.Bramka)
local Napisy = require(script.Parent.Napisy)
local StylObrony = require(script.Parent.StylObrony)
local DaneK = require(script.Parent.DaneKota)
local DaneB = require(script.Parent.DaneBrata)
local DaneM = require(script.Parent.DaneMotka)
local DaneKok = require(script.Parent.DaneKokardy)
local gladko, udzial, wyjscie, sprezyscie, mix, los, klucze = L.gladko, L.udzial, L.wyjscie, L.sprezyscie, L.mix, L.los, L.klucze
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, tan, max, min, exp, pi, sqrt, rad, abs, clamp = math.sin, math.cos, math.tan, math.max, math.min, math.exp, math.pi, math.sqrt, math.rad, math.abs, math.clamp
local Y, ZERO, POZIOM = Vector3.yAxis, Vector3.zero, V3(1, 0, 1)
local TAU = 2 * pi
local function zPlanu(p) return L.P(U.O + U.R * p.X + Y * p.Y - U.F * p.Z) end -- miejsce z Plan.luau (x w prawo, −z w stronę strzału) → boisko
local M = {}
M.__index = M
local GOL, D, U1, KON, PEK, WRACA = Czas.GOL, Czas.D, Czas.U1, Czas.KON, Czas.PEK, Czas.WRACA
local PCHA = if GOL then Czas.KR else Czas.SM
local TE = if GOL then Czas.U2 else 99
local RP, B0, T, F, R, PK, HIT, BRAMA = U.RP, U.B0, U.T, U.F, U.R, U.PK, U.HIT, U.BRAMA
local BZ, BX = BRAMA.ZVector, BRAMA.XVector
local OS = CFrame.lookAlong(ZERO, F)
local PCHNIECIA = { Czas.BOJ + 0.55, Czas.BOJ + 1.52, Czas.BOJ + 2.45 }
local KOP, PUSZCZA, SPLOT = Plan.KOP, Plan.PUSZCZA, Plan.SPLOT
local STAJE_OD = 10.28 -- (gol) spleciony kot puszcza i staje dęba; wcześniej z lewej stoi plansza strzelca
local MROK_PLAN = V3(0.10, 0, 1).Unit -- dokąd patrzy ciemność (układ Plan.luau)
-- barwy: w nocy tego strzału czerwone są tylko szalik i nitka
local NIC, NIC2 = RGB(255, 40, 54), RGB(200, 14, 42)
local WYBLAKLY, CZERW = RGB(147, 168, 204), RGB(222, 42, 62)
local ISKRY = { RGB(255, 236, 232), RGB(255, 150, 146), RGB(255, 96, 100), RGB(255, 40, 54) } -- szew biegnie po szaliku
local SCIEG = RGB(255, 128, 122) -- szwy na murawie: jasne i cienkie. Żadnych plam ani ciemnej czerwieni na ziemi (gra jest dla dzieci)
local WLOCZKI = { noc = { RGB(255, 132, 126), RGB(255, 58, 70), RGB(255, 236, 232) }, dzien = { RGB(255, 92, 112), RGB(255, 178, 50), RGB(120, 206, 255), RGB(255, 246, 240), RGB(186, 148, 255) } } -- kawałki włóczki: w nocy czerwone i białe, po golu we wszystkich barwach
local MROK = { RGB(4, 4, 9), RGB(10, 10, 18), RGB(24, 25, 38), RGB(226, 230, 246) } -- ciemność; czwarta barwa to gwiazdy
local BIEL = { RGB(236, 238, 246), RGB(150, 154, 176) } -- kreski pędu

---------------------------------------------------------------- miejsce i kamera
local KOPNIETA = V3(B0.X, 1.2 + Plan.WYSOKO, B0.Z) -- (scena) tu trafiają ją obaj
local G0, KIER, PRAWO, WIDOK, BOK = U.O * POZIOM, F, R, -BZ, V3(BZ.Z, 0, -BZ.X)
local CIECIE = 3.24 -- pod zbliżeniem oczu kamera przeskakuje zza kotka przed braci
local TNIE = Plan.TNIE -- a potem na bramkę, z boku
M.CIECIA = { CIECIE, TNIE }
M.SKOKI = { TNIE } -- przy tym cięciu przeskakuje też piłka: z każdego miejsca boiska koty wpadają na bramkarza z tej samej strony, z lewej, i widać je w całości
M.DYSTANS = 33 -- z bliska kamera, która ucieka przed kotami, wjechałaby w bramkę
local PRZ = { A = CFrame.identity, B = B0, F = F, D = (PK - B0):Dot(F) } -- przełożenie sceny na boisko (Klocki.doSceny)
local DW = PRZ.D -- ile studów boiska leci piłka
local START = B0 -- (boisko) skąd leci po kopnięciu
local PILKA = V3(0.48, 0, 0) -- pod piłką, układ Plan.luau
local function naBoisko(p) return G0 + PRAWO * p.X + Y * p.Y - KIER * p.Z end -- miejsce z Plan.luau → boisko (tu przełożenie sceny jest wyłączone)
function M.miejsce(G, kier)
	G0, KIER, PRAWO = G, kier, V3(-kier.Z, 0, kier.X)
	local fi = math.atan2(-kier:Dot(BX), -kier:Dot(BZ))
	local psi = clamp(fi + (if fi <= 0 then 0.68 else -0.68), -0.6, 0.6) -- ten sam bok, z którego init.luau pokazuje bramkę
	WIDOK = -(BZ * cos(psi) + BX * sin(psi))
	BOK = V3(-WIDOK.Z, 0, WIDOK.X) -- w prawo na ekranie
	PRZ.A = CF(G) * CFrame.lookAlong(ZERO, kier) * CFrame.lookAlong(ZERO, F):Inverse() * CF(-U.O)
	START = PRZ.A * KOPNIETA
	DW = ((PK - START) * POZIOM).Magnitude
end

---------------------------------------------------------------- tor piłki: od kopnięcia do obrony liczony na boisku, do układu sceny wraca przez doSceny()
local function skokNaBramke(x) -- z lewej, łukiem na tle księżyca: u góry przez mgnienie wisi, potem spada na bramkarza
	local e = 0.42 * x + 0.58 * x ^ 2.4
	return PK - BOK * (7.6 * (1 - e)) + WIDOK * (2.5 * (1 - e)) + Y * (4.6 * (1 - e ^ 1.8) + 2.4 * sin(pi * e))
end
local function lot(t)
	if t < KOP then -- szalik podrzuca ją prosto w górę, tam wisi razem z braćmi
		local x = min(1, (t - U1) / 0.62)
		return B0 + Y * ((KOPNIETA.Y - B0.Y) * (1 - (1 - x) ^ 2.4) + 0.05 * sin(13 * t) * gladko(3.5, 3.7, t) * (1 - gladko(KOP - 0.08, KOP, t)))
	end
	if t <= PUSZCZA then return KOPNIETA end
	if t >= KON then return PK end
	if t < TNIE then -- prosto, na widza
		local x = udzial(PUSZCZA, KON, t)
		return L.doSceny(START:Lerp(PK, x) + Y * (0.8 * sin(pi * x)), PRZ)
	end
	return L.doSceny(skokNaBramke(udzial(TNIE, KON, t)), PRZ)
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
local NIES0, NIES1 = 13.95, WRACA
local function zryw(t) -- 0–1: bracia ciągną mocniej
	local w = 0
	for _, s in PCHNIECIA do w = max(w, gladko(s - 0.35, s, t) * (1 - gladko(s + 0.05, s + 0.4, t))) end
	return w
end
function M.pilka(t)
	local C = V3(B0.X, RP, B0.Z)
	if t <= U1 then
		return V3(B0.X, mix(RP, B0.Y, gladko(2.5, U1 - 0.05, t)), B0.Z)
	elseif t <= KON then
		return lot(t)
	elseif t <= PCHA then
		return PK + BX * (0.045 * sin(t * 57)) + Y * (0.045 * sin(t * 49 + 1)) - BZ * (0.10 * sin(t * 21) + 0.16 * zryw(t))
	elseif not GOL then
		return C + Y * (skoki(0, 4.2, 26, 0, t - WRACA, 0.40))
	end
	if t <= TE then return PK:Lerp(T, udzial(PCHA, TE, t) ^ 1.3) + Y * (0.6 * sin(pi * udzial(PCHA, TE, t))) end
	local function wSiatce(tt)
		local q = tt - TE
		local w = klucze(UGI, min(tt, TE + 0.28), 2)
		local z = HIT.Z + RP - w + 1.8 * wyjscie(udzial(0.28, 1.5, q), 2)
		return BRAMA * V3(HIT.X - 0.5 * wyjscie(udzial(0.3, 2.2, q), 2), skoki(HIT.Y, 0, 17, RP, max(0, q - 0.26), 0.42), z)
	end
	if t < NIES0 then return wSiatce(t) end
	if t < NIES1 then
		local x = udzial(NIES0, NIES1, t)
		return wSiatce(NIES0):Lerp(C, x) + Y * (7.5 * 4 * x * (1 - x)) -- nad głowami braci, a nie przed ich buziami
	end
	return C + Y * skoki(0, 4.0, 26, 0, t - NIES1, 0.40)
end
local OBR = if GOL
	then { { 0, 0 }, { U1, 0 }, { 3.6, 2.2 }, { KOP, 2.9 }, { PUSZCZA, 3.0 }, { 4.2, 8 }, { KON, 21 }, { PCHA, 22 }, { TE, 28 }, { TE + 0.25, 30 }, { TE + 1.4, 29.5 }, { TE + 2.3, 10 * pi }, { NIES0, 10 * pi }, { NIES1 + 0.1, 7 * pi }, { D, 7 * pi } }
	else { { 0, 0 }, { U1, 0 }, { 3.6, 2.2 }, { KOP, 2.9 }, { PUSZCZA, 3.0 }, { 4.2, 8 }, { KON, 21 }, { PCHA, 21.6 }, { Czas.LAP, 23 }, { Czas.RZUT, 23 }, { WRACA, 32 }, { 15.7, 11 * pi }, { D, 11 * pi } }
function M.obrot(t) return CFrame.fromAxisAngle(R, -klucze(OBR, t, 2)) * KAT(0.35, 0.5, 0.2) end
M.WSTRZASY = { { Plan.RZUT + 0.1, 0.05 }, { Plan.NAPIETY, 0.10 }, { Plan.SZARPIE + 0.04, 0.14 }, { Plan.LADUJE, 0.16 }, { KOP, 0.30 }, { PUSZCZA, 0.62 }, { KON, 0.62 } }
for _, s in PCHNIECIA do table.insert(M.WSTRZASY, { s, 0.12 }) end
for _, w in if GOL then { { PCHA, 0.70 }, { TE + 0.03, 0.40 }, { Plan.KOKARDA + 0.06, 0.16 }, { Plan.PIATKA, 0.12 } } else { { PCHA, 0.26 } } do table.insert(M.WSTRZASY, w) end

---------------------------------------------------------------- ujęcia
local BRAMKARZ, ZLAPANA = nil, nil -- gdzie w finale jest głowa bramkarza i (po obronie) piłka w jego łapach; ustala M.nowy
local WASKO = 0 -- 0: telefon i komputer, 1: tablet 4:3; na wąskim ekranie wszystko stoi bliżej środka
local function wasko(pol) return clamp((0.68 - pol) / 0.15, 0, 1) end
local OBROT = 0 -- (rad) o tyle w lewo obraca się kamera w finale
-- FINAŁ: bracia stoją z lewej, blisko kamery, a obok nich ma być widać bramkarza i złapaną piłkę: ani za nimi, ani poza kadrem. Liczy się to raz na układ boiska,
-- z miejsca, w którym wspólna kamera zatrzymuje się na koniec (init.luau). Zwraca odległość braci od kamery, ich przesunięcie w lewo (tangens) i obrót kamery.
local function stopklatka(pol)
	local w = wasko(pol)
	local d = if GOL then 12.4 else mix(11.2, 11.9, w) -- tak blisko, że to, co zostawia na boisku bramkarz (kartony, kolumny, łapa z dyni, paszcza z lawy), stoi dalej niż oni i nie zasłania im twarzy (pilnuje tego tor_test.py)
	local bok = min(0.47 * min(pol, 0.80), 0.97 * pol - 3.9 / d) -- na tablecie bliżej środka: czarny ma się zmieścić cały
	if not BRAMKARZ then return d, bok, 0 end
	local K = PK * POZIOM
	local kam = CFrame.lookAt(K - WIDOK * 16 - BOK * 1.5 + Y * 5.6, K + Y * 3.9)
	local function gdzie(p) local q = kam:PointToObjectSpace(p) return math.atan2(q.X, max(1, -q.Z)) end
	local g, z = gdzie(BRAMKARZ), gdzie(ZLAPANA or BRAMKARZ)
	local od, do_, brzeg, prawy = min(g, z), max(g, z), 3.9 / d - bok, math.atan(0.84 * pol)
	local o = max(0, math.atan(brzeg + 0.20) - od)
	if do_ + o > prawy then o = max(prawy - do_, math.atan(brzeg + mix(0.20, 0.08, w)) - od) end -- gdy nie mieszczą się oboje, ważniejsze, żeby nikt nie zniknął za braćmi
	return d, bok, o
end
local function kadruj(cf, p, x, ile) -- obraca kamerę w bok tak, żeby punkt p stanął w kadrze w `x` (tangens od środka)
	local q = cf:PointToObjectSpace(p)
	return cf * KAT(0, (math.atan(x) - math.atan2(q.X, max(1, -q.Z))) * ile, 0)
end
local WYS_B = { { CIECIE, 1.0 }, { KOP, 1.10 }, { 4.15, 1.5 }, { 4.74, 2.1 } }
local PRZY_TRYBUNIE = 35 -- |x| kamery na boisku: trybuny zaczynają się tuż za 36
local CEL_B = 1.55 -- o tyle wyżej niż piłka patrzy kamera: u góry ekranu stoją koniczyna z mnożnikiem i SKIP, więc oba pyski mają być pod nimi (niżej niż 22% wysokości)
local DAL_B = { { CIECIE, 12.4 }, { 3.5, 12.8 }, { 3.76, 14.3 }, { KOP, 13.9 }, { PUSZCZA, 13.0 }, { 4.16, 13.3 }, { 4.74, 12.2 } }
-- Cztery ujęcia: nisko za kotkiem (księżyc nad bramką), po zbliżeniu oczu nisko przed braćmi (wiszą na tle księżyca), ta sama kamera ucieka przed piłką i dwoma kotami, a potem bramka.
function M.ujecie(t, cf, pil, pol)
	local ek = workspace.CurrentCamera.ViewportSize
	pol = min(pol, U.TG * ek.X / max(1, ek.Y)) -- init.luau podaje co najmniej 16:9, a tablet jest węższy
	if t < CIECIE then
		local w, krag = gladko(0.04, 0.50, t), gladko(1.98, 2.36, t) -- krag: młot, brat w środku wolnej części kadru
		local plask = (cf.LookVector * POZIOM).Unit
		local skad = cf.Position - Y * (mix(3.9, 1.5, krag) * w) - plask * (3.2 * krag)
		local x = (skad - BRAMA.Position):Dot(BX)
		local brak = max(0, abs(x) - PRZY_TRYBUNIE) * -math.sign(x)
		if brak ~= 0 then -- ze skrzydła kamera weszłaby w trybunę: przesuwa się w bok, a gdy to za mało, także do przodu
			local bok = clamp(brak / PRAWO:Dot(BX), -8, 8)
			skad += PRAWO * bok
			brak -= bok * PRAWO:Dot(BX)
			if abs(brak) > 0.01 and abs(KIER:Dot(BX)) > 0.2 then skad += KIER * clamp(brak / KIER:Dot(BX), 0, 4) end
		end
		local pion = mix(math.asin(cf.LookVector.Y), rad(mix(1.0, -5.0, krag)), w)
		cf = CFrame.lookAt(skad, skad + plask * cos(pion) + Y * sin(pion))
		cf = kadruj(cf, naBoisko(Plan.BRAT), 0, gladko(0.50, 1.05, t) * (1 - krag)) -- oczy w ciemności stoją obok planszy strzelca, a nie za nią
		return if krag > 0 then kadruj(cf, naBoisko(Plan.brat(t)), 0.33 * pol, krag) else cf
	elseif t < TNIE then
		local q = naBoisko(PILKA)
		local przed = min((pil - q):Dot(KIER) + klucze(DAL_B, t, 2) * (1 + 0.24 * wasko(pol)), DW - 4)
		local skad = q + KIER * przed - PRAWO * 1.2 + Y * klucze(WYS_B, t, 2)
		local cel = pil + Y * CEL_B
		return kadruj(CFrame.lookAt(skad, cel), pil, -0.32 * pol, 1) -- z prawej stoi plansza bramkarza
	elseif t < 5.85 then
		local w = max(0.5, StylObrony.odjazd or 0.6) -- nie bliżej: skok dwóch kotów ma się zmieścić
		local K = PK * POZIOM
		local moje = kadruj(CFrame.lookAt(K - WIDOK * (20 + 5 * w) + BOK * 2.2 + Y * 3.0, K + Y * (5.2 + 1.8 * w)), PK, -0.24 * pol * (1 - gladko(4.74, 5.06, t)), 1)
		local x = gladko(5.12, 5.85, t)
		return CFrame.lookAt(moje.Position:Lerp(cf.Position, x), (moje.Position + moje.LookVector * 20):Lerp(cf.Position + cf.LookVector * 20, x))
	end
	if GOL and t > STAJE_OD then -- kot staje dęba: kamera schodzi nisko i patrzy w górę
		local x = gladko(STAJE_OD, 10.66, t) * (1 - gladko(PCHA - 0.02, PCHA + 0.30, t))
		if x > 0 then
			local skad, cel = cf.Position, cf.Position + cf.LookVector * 22
			cf = CFrame.lookAt(skad - cf.LookVector * (3.4 * x) - Y * (2.8 * x), cel + Y * (2.3 * x))
		end
	end
	-- bracia lądują z lewej, blisko kamery, przodem do niej: stoją względem kamery, więc niczego nie zasłaniają. Po obronie kamera obraca się za odrzuconym kotem, po golu dopiero, gdy piłka siedzi w siatce
	local d, bok, o = stopklatka(pol)
	cf *= KAT(0, o * (if GOL then gladko(11.36, 11.98, t) else gladko(PCHA + 0.02, 11.58, t)), 0)
	local ku = (-cf.LookVector * POZIOM).Unit
	local praw = (-ku):Cross(Y)
	local przod = (ku + praw * 0.26).Unit
	Kot.SCENA = { cf.Position * POZIOM - ku * d - praw * (bok * d), przod, przod:Cross(Y) }
	return cf
end

---------------------------------------------------------------- odcinki: kostka rozciągnięta między dwoma punktami
local Odc = {}
Odc.__index = Odc
local function noweOdcinki(dom, n, barwy, mat, nazwa)
	local s = setmetatable({ cz = {}, nr = 0, n = n }, Odc)
	for i = 1, n do
		local m = L.kopia("kostka", dom)
		m.Name, m.Material, m.Color = nazwa, mat, barwy[(i - 1) % #barwy + 1]
		s.cz[i] = { m = m, wl = false }
	end
	return s
end
function Odc:zacznij() self.nr = 0 end
local OMIJA = 2.40 -- promień kuli wokół szyi i pyszczka bramkarza, do której nitka nie wchodzi
function Odc:daj(p, q, g, h, gora) -- p, q już na boisku; g grubość, h szerokość (deseczka)
	local o = self.omija
	if o then -- odcinek przechodzi przez kulę: rysuje się tylko to, co wystaje, jakby nitka szła za głową
		local d, c = q - p, p - o
		local a, b = d:Dot(d), c:Dot(d)
		local R = OMIJA + 0.5 * g
		local delta = b * b - a * (c:Dot(c) - R * R)
		if a > 1e-6 and delta > 0 then
			local w = sqrt(delta)
			local x0, x1 = (-b - w) / a, (-b + w) / a
			if x0 < 1 and x1 > 0 then
				if x0 > 0 then self:_kostka(p, p + d * x0, g, h, gora) end
				if x1 < 1 then self:_kostka(p + d * x1, q, g, h, gora) end
				return
			end
		end
	end
	self:_kostka(p, q, g, h, gora)
end
function Odc:_kostka(p, q, g, h, gora)
	local d = q - p
	local dl = d.Magnitude
	if g < 0.02 or dl < 0.01 or self.nr >= self.n then return end
	self.nr += 1
	local x = self.cz[self.nr]
	if not x.wl then
		x.wl = true
		x.m.Transparency = 0
	end
	x.m.Size = V3(h or g, g, dl + 0.6 * g)
	local e = d / dl
	gora = gora or Y
	L.stan(x.m, CFrame.lookAlong((p + q) / 2, e, if abs(e:Dot(gora)) > 0.97 then (if abs(e.X) < 0.9 then Vector3.xAxis else Vector3.zAxis) else gora))
end
function Odc:skoncz()
	for i = self.nr + 1, self.n do
		local x = self.cz[i]
		if x.wl then
			x.wl = false
			x.m.Transparency = 1
		end
	end
end
function Odc:schowaj() self.nr = 0 self:skoncz() end
-- łamana: pkt[1..n]; widać część od `a` do `b` (0–1 długości), g: grubość albo funkcja(udział)
function Odc:linia(pkt, a, b, g)
	if b - a < 0.004 then return end
	local s, dl = 0, 0
	for i = 2, #pkt do dl += (pkt[i] - pkt[i - 1]).Magnitude end
	if dl < 0.01 then return end
	for i = 2, #pkt do
		local p, q = pkt[i - 1], pkt[i]
		local l = (q - p).Magnitude / dl
		if l > 0 then
			local x0, x1 = max(0, (a - s) / l), min(1, (b - s) / l)
			if x1 > x0 then self:daj(p:Lerp(q, x0), p:Lerp(q, x1), if type(g) == "function" then g(s + l * (x0 + x1) / 2) else g) end
		end
		s += l
	end
end

---------------------------------------------------------------- budowa
local N = #DaneK.szal - 1 -- członów szalika
local LITERY_R = { RGB(255, 236, 232), RGB(255, 74, 84), RGB(196, 14, 40), RGB(120, 6, 30), RGB(14, 5, 12) }
local LITERY_T = { RGB(255, 255, 255), RGB(255, 206, 204), RGB(226, 22, 44), RGB(130, 6, 28), RGB(8, 6, 14) }
local THREAD = { "T", "H", "R", "E", "A", "D", "!", "!" }
local floor, E = math.floor, L.E
local KRATERY = { { -0.34, 0.30, 0.21 }, { 0.27, 0.44, 0.13 }, { 0.12, -0.10, 0.25 }, { -0.54, -0.18, 0.13 }, { 0.56, -0.04, 0.10 }, { -0.18, -0.58, 0.16 }, { 0.42, -0.52, 0.12 }, { -0.05, 0.72, 0.08 } } -- x, y, promień
local TARCZA = { RGB(234, 237, 247), RGB(207, 212, 231), RGB(172, 178, 206), RGB(130, 136, 168) }
local function ksiezyc() -- biała tarcza z pikseli, promień 1
	return L.plaskorzezba(44, 1, function(x, y)
		local r = sqrt(x * x + y * y)
		if r > 1 then return nil end
		local ton = if 0.55 * x - 0.83 * y + 0.12 * sin(7 * x + 3 * y) > 0.66 then 2 else 1 -- światło z góry z lewej
		if r > 0.94 then ton += 1 end
		for _, k in KRATERY do
			local a, b = x - k[1], y - k[2]
			local q = sqrt(a * a + b * b) / k[3]
			if q < 1 then ton = max(ton, if q > 0.70 and 0.55 * a - 0.83 * b < 0 then 3 else 2) end
		end
		return E(TARCZA[min(4, ton)]), 0
	end, { tyl = false })
end
local ZARYS = { 0.98, 0.90, 0.74, 0.50, 0.36, 0.18 } -- chmura atramentu: pół szerokości kolejnych rzędów od dołu
local function chmura()
	local function jest(x, j) return ZARYS[j] ~= nil and abs(x + 0.16 * sin(j * 1.7)) < ZARYS[j] * (0.88 + 0.12 * sin(11 * x + j * 2.1)) end
	return L.plaskorzezba(40, 1, function(x, y)
		local j = floor((y + 0.15) / 0.05 + 0.01) + 1
		if not jest(x, j) then return nil end
		return E(if not jest(x, j + 1) then RGB(70, 73, 100) else RGB(11, 11, 20)), 0
	end, { ny = 6, tyl = false })
end
local function czerwone() return Napisy.slowo("RED!!", LITERY_R, { gesto = 2, wypustki = true }) end
local function litera(z) return function() return Napisy.slowo(z, LITERY_T, { gesto = 2, wypustki = true }) end end
function M.nowy(dom, sc)
	local s = setmetatable({ sc = sc, bestie = {} }, M)
	sc.bramkarz:ustaw(13.2) -- poza bramkarza jest funkcją czasu: ustawiona na moment, żeby odczytać, gdzie będzie stał w finale; najbliższa klatka stawia go z powrotem
	for _, c in sc.bramkarz.cz do if c.k == "Head" then BRAMKARZ = c.m.Position end end
	if not GOL then ZLAPANA = require(script.Parent.Obrona).pilka(13.2, sc.bramkarz) end -- dopiero tutaj: niektóre obrony same wczytują strzał
	Kot.naraz({ -- trzy najdłuższe budowy naraz; reszta to kopie kostki
		function() s.brat = Kot.nowy(dom, Kot.SKALA * Plan.SKALA.czarny, nil, DaneB) end,
		function() for i = 1, 2 do s.bestie[i] = Bestia.nowa(dom) end end,
		function()
			s.oczy = Oczy.nowe(dom)
			Kot.wzor("ksiezyc", ksiezyc)
			Kot.wzor("chmura", chmura)
			Kot.wzor("RED!!", czerwone)
			for _, z in THREAD do Kot.wzor(z, litera(z)) end
			if GOL then s.kok = Mix.rzezba(dom, DaneKok) end
			s.motek = Mix.rzezba(dom, DaneM)
		end,
	})
	s.brat:ustaw_miejsce(U.O, U.F, U.R)
	s.glowy = {}
	for _, k in { sc.kot, s.brat, sc.bramkarz } do
		local g
		for _, c in k.cz do if c.k == "Head" then g = c.m end end -- ostatni wpis to prawdziwa głowa: jej środek leży w stawie szyi
		table.insert(s.glowy, g)
		if k == sc.bramkarz then s.glowaBr = g end
	end
	s.szal = noweOdcinki(dom, N, { E(NIC), E(NIC2) }, Enum.Material.Neon, "Szalik")
	s.nic = noweOdcinki(dom, 96, { E(NIC), E(NIC2) }, Enum.Material.Neon, "Nitka")
	s.ped = noweOdcinki(dom, 18, { E(BIEL[1]), E(BIEL[2]) }, Enum.Material.Neon, "Ped")
	s.mrok = Mix.roj(dom, 40, MROK, { obr = OS })
	s.roj = Mix.roj(dom, 5, ISKRY, { obr = OS })
	s.sciegi = noweOdcinki(dom, 26, { E(SCIEG) }, Enum.Material.Neon, "Scieg")
	s.wloczki = noweOdcinki(dom, 84, { E(SCIEG) }, Enum.Material.Neon, "Wloczka")
	local function rzecz(m, nazwa)
		m.Name, m.Transparency, m.Parent = nazwa, 1, dom
		return { m = m, b = m.Size, wl = false }
	end
	s.ksiezyc = rzecz(Kot.wzor("ksiezyc", ksiezyc), "Ksiezyc")
	local noc = L.kopia("kostka", dom)
	noc.Material, noc.Color, noc.Size = Enum.Material.Neon, E(RGB(8, 8, 14)), V3(130, 60, 0.2)
	s.kulisa = rzecz(noc, "Kulisa")
	s.chmury = {}
	for i = 1, 2 do s.chmury[i] = rzecz(Kot.wzor("chmura", chmura), "Chmura") end
	s.red = rzecz(Kot.wzor("RED!!", czerwone), "Okrzyk")
	s.litery, s.szer = {}, 0
	for i, z in THREAD do
		local m, sz = Kot.wzor(z, litera(z))
		local q = rzecz(m, "Litera")
		q.x, q.sz = s.szer + sz / 2, sz
		s.szer += sz + 0.14
		s.litery[i] = q
	end
	s.szer -= 0.14
	s.oczyK = {} -- który kot pożyczył motkowi oczy
	if GOL then -- po ciosie dwa motki z oczami, każdy z białym zarysem (tarcza księżyca za motkiem)
		s.motki = { s.motek, Mix.rzezba(dom, DaneM) }
		s.obwodki = { rzecz(Kot.wzor("ksiezyc", ksiezyc), "Obwodka"), rzecz(Kot.wzor("ksiezyc", ksiezyc), "Obwodka") }
	end
	local c = Instance.new("Part") -- miękki cień brata, taki jak u kotka (init.luau)
	c.Name, c.Shape, c.Size, c.Color, c.Material, c.Transparency = "CienBrata", Enum.PartType.Cylinder, V3(0.04, 3.4, 3.4), RGB(20, 22, 60), Enum.Material.SmoothPlastic, 1
	c.Anchored, c.CanCollide, c.CanTouch, c.CanQuery, c.CastShadow, c.Parent = true, false, false, false, false, dom
	s.cien = c
	s.lampaZ = L.zaczep(sc.kotwica)
	local l = Instance.new("PointLight") -- białe światło sprzed kadru: dwa koty pędzą pod światło, a bez niego były prawie czarne
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = RGB(255, 255, 255), 40, 0, false, s.lampaZ
	s.lampa = l
	return s
end
local function widac(x, jest)
	if x.wl ~= jest then
		x.wl = jest
		x.m.Transparency = if jest then 0 else 1
	end
	return jest
end
function M:schowaj()
	for _, x in { self.szal, self.nic, self.ped, self.sciegi, self.wloczki, self.mrok, self.roj, self.oczy, self.bestie[1], self.bestie[2] } do x:schowaj() end
	self.brat:pokaz(false, false)
	self.brat:_mina("brak", nil, false)
	self.bratWid = false
	self.motek:schowaj()
	if GOL then
		self.kok:schowaj()
		self.motki[2]:schowaj()
		for _, x in self.obwodki do widac(x, false) end
	end
	for _, x in { self.ksiezyc, self.kulisa, self.chmury[1], self.chmury[2], self.red } do widac(x, false) end
	for _, x in self.litery do widac(x, false) end
	self:_oczyKlebka(1, false)
	self:_oczyKlebka(2, false)
	self.cien.Transparency = 1
	self.lampa.Brightness = 0
end

---------------------------------------------------------------- księżyc: stoi bardzo daleko, a przy każdym cięciu kamery jest tam, gdzie dzieje się najważniejsze
local KSIEZYC, KULISA = 420, 21 -- jak daleko stoi księżyc; ile studów za braćmi stoi czarna kulisa
function M:_ksiezyc(t)
	local kier, wys, r
	local dal = KSIEZYC
	if t < CIECIE then -- wschodzi nad bramką, za kotkiem i napisem
		kier, wys, r = (KIER * 16 + PRAWO * 6.4).Unit, mix(-15, 9, wyjscie(udzial(0.45, 1.15, t), 3)), 14.5
	elseif t < TNIE then -- za braćmi, tuż przed kulisą
		kier, wys, r = (-KIER * 12.6 + PRAWO * 1.2).Unit, 21, 20
		dal = 0.93 * ((self.kam - naBoisko(PILKA)):Dot(KIER) + KULISA) / cos(rad(wys))
	else -- za bramką
		kier, wys, r = (WIDOK * 20 - BOK * 1.4).Unit, 9.5, 14.5
	end
	local zach = gladko(Tempo.DZIEN - 0.10, Tempo.DZIEN + 0.35, t) -- z falą dnia zachodzi
	local x = gladko(0.42, 0.55, t) * (1 - zach)
	wys = rad(wys - 14 * zach)
	local k = self.ksiezyc
	if widac(k, x > 0.02) then
		local d = kier * cos(wys) + Y * sin(wys)
		local p = self.kam + d * dal
		k.m.Size = k.b * (dal * tan(rad(r)) * x)
		L.stan(k.m, CFrame.lookAlong(p, d))
		local pr = d:Cross(Y).Unit
		for i, c in self.chmury do
			local z = if i == 1 then 1 else -1
			widac(c, true)
			local R1 = dal * tan(rad(r)) * x
			c.m.Size = c.b * (R1 * (if i == 1 then 0.78 else 0.62))
			L.stan(c.m, CFrame.lookAlong(self.kam + (d * dal + pr * (R1 * (z * 0.66 - 0.05 * z * t)) + d:Cross(pr) * (R1 * (if i == 1 then 0.42 else -0.12))) * 0.97, d))
		end
	else
		for _, c in self.chmury do widac(c, false) end
	end
end

-- KULISA: kamera patrzy na braci pod prąd, więc za nimi stałoby lobby albo poprzedni pas w zwykłych barwach. Zasłania je czarna ściana z gwiazdami, a księżyc wisi tuż przed nią.
local GWIAZDY = { { -0.86, 0.80, 2 }, { -0.62, 0.93, 1 }, { -0.95, 0.42, 1 }, { -0.70, 0.60, 1 }, { 0.10, 0.96, 1 }, { 0.34, 0.80, 2 }, { 0.47, 0.55, 1 }, { 0.62, 0.90, 1 }, { 0.80, 0.70, 1 }, { 0.92, 0.94, 2 }, { -0.90, 0.10, 2 }, { 0.52, 0.25, 1 } } -- miejsce na ekranie (−1…1) i wielkość
function M:_kulisa(t, K, tg, pol)
	local jest = t >= CIECIE and t < TNIE
	if not widac(self.kulisa, jest) then return end
	local s = naBoisko(PILKA) - KIER * KULISA
	L.stan(self.kulisa.m, CFrame.lookAlong(s + Y * 26, KIER))
	self.mrok:zacznij()
	L.naBoisku(function()
		local przod = CFrame.lookAlong(ZERO, KIER)
		self.mrok:grupa(s, przod)
		for i, g in GWIAZDY do
			local d = K:VectorToWorldSpace(V3(g[1] * pol, g[2] * tg, -1))
			local dal = (s + KIER * 0.4 - K.Position):Dot(KIER) / d:Dot(KIER)
			local p = K.Position + d * dal
			if p.Y > 3 then self.mrok:kostka(p, g[3] * 0.20 * (0.85 + 0.15 * sin(t * 9 + i * 2)), 4) end
		end
	end)
	self.mrok:skoncz()
end

---------------------------------------------------------------- szalik: N członów od łap kotka do łap brata
local function wzdluz(a, b, luz, t, faza) -- punkty od a do b; luz: ile studów szalika zostało do rozłożenia (fałdy)
	local w, d = {}, b - a
	local e = if d.Magnitude > 0.05 then d.Unit else KIER
	local gora = Y - e * Y:Dot(e)
	gora = if gora.Magnitude > 0.05 then gora.Unit else KIER
	local bok = e:Cross(gora)
	for i = 0, N do
		local u = i / N
		local k = sin(pi * u)
		w[i + 1] = a + d * u + (gora * (cos(i * 2.4 + faza) * luz * 0.16) + bok * (sin(i * 1.7 + t * 7 + faza) * luz * 0.13)) * min(1, 2.2 * k) - Y * (luz * 0.22 * k)
	end
	return w
end
local function mieszaj(a, b, x, rozrzut) -- każdy punkt rusza trochę później niż poprzedni
	local w = {}
	for i = 1, N + 1 do
		local u = clamp(x * (1 + rozrzut) - rozrzut * (i - 1) / N, 0, 1)
		w[i] = a[i]:Lerp(b[i], u * u * (3 - 2 * u))
	end
	return w
end
-- iskra (świecąca kostka) już na boisku: roj sam przelicza punkty ze sceny, więc kostki czekają w kolejce i rysują się razem w L.naBoisku
function M:_iskra(p, bok, ton, obr) table.insert(self.iskry, { p, bok, ton, obr }) end
local RZUCA = Plan.RZUT + 0.09 -- łapa jest już przed głową: wolny koniec leci w ciemność
function M:_szalik(t, lapyK, lapyB)
	-- Szalik jest zawsze w łapach, nigdy na szyi ani przed buzią (pilnuje tego tor_test.py). Przy rzucie i kopnięciu trzyma go tylko łapa wysunięta do przodu:
	-- środek między łapami wypada wtedy w piersi.
	local jedna = gladko(3.22, 3.44, t)
	local sr = ((lapyK[1] + lapyK[2]) / 2):Lerp(lapyK[1], max(jedna, 1 - gladko(0.86, 1.02, t)))
	local sb = ((lapyB[1] + lapyB[2]) / 2):Lerp(lapyB[2], jedna)
	local pkt
	if t < Plan.NAPIETY then
		pkt = {}
		local tyl = gladko(0.10, 0.40, t) -- zwisa z prawej łapy, a przy zamachu wlecze się za nią, z boku kotka
		for j = 0, N do
			local p = lapyK[1] + (Y * -0.30 + PRAWO * (0.06 + 0.12 * tyl) - KIER * (0.05 + 0.15 * tyl)) * j + (PRAWO * sin(j * 1.1 - t * 22) + Y * 0.5 * cos(j * 0.9 - t * 19)) * (0.045 * j)
			pkt[j + 1] = V3(p.X, max(0.16, p.Y), p.Z)
		end
		if t > RZUCA then
			local x = udzial(RZUCA, Plan.NAPIETY, t)
			local glowa = lapyK[1]:Lerp(sb, wyjscie(x, 1.7)) + Y * (2.6 * sin(pi * x) * (1 - 0.3 * x))
			pkt = mieszaj(pkt, wzdluz(sr, glowa, mix(1.7, 0.05, x), t, 0), udzial(RZUCA, RZUCA + 0.10, t), 0)
		end
	elseif t < 2.97 then
		local e = t - Plan.NAPIETY
		pkt = wzdluz(sr, sb, 0.10 + 0.5 * exp(-16 * e) * abs(cos(40 * e)) + 0.9 * gladko(1.98, 2.06, t) * (1 - gladko(2.06, 2.20, t)), t, 0)
	elseif t < CIECIE then -- leży nisko za piłką, a potem naciąga się jak trampolina
		local srodek = L.P(V3(B0.X, 0, B0.Z))
		local wys = klucze({ { 2.97, 0.16 }, { 3.09, 0.16 }, { 3.18, 1.75 }, { 3.30, 2.05 } }, t, 2)
		pkt = {}
		for i = 0, N do
			local u = i / N
			local pr = sr:Lerp(sb, u)
			local k = max(0, 1 - ((u - 0.5) / 0.30) ^ 2)
			pkt[i + 1] = pr:Lerp(V3(mix(pr.X, srodek.X, 0.9), wys, mix(pr.Z, srodek.Z, 0.9)) - KIER * 0.1, k * gladko(2.97, 3.05, t))
		end
	elseif t < KOP then -- w powietrzu: od pierwszej klatki wisi nisko, pod numerami na koszulkach. Spada zaraz przy łapach, z boku obu ciał, więc nie przechodzi przed szyją ani przed buzią
		local opada = 0.45 * gladko(3.50, 3.86, t) + 0.12 * exp(-7 * (t - 3.50)) * cos(24 * (t - 3.50))
		local d1, d2 = self.glowy[1].Position.Y - 1.20 * Kot.SKALA, self.glowy[2].Position.Y - 1.20 * Kot.SKALA * Plan.SKALA.czarny
		local przod = 0.75 * (1 - gladko(3.66, 3.80, t))
		pkt = {}
		for i = 0, N do
			local u = i / N
			local p, k = sr:Lerp(sb, u), 4 * u * (1 - u)
			local dno = mix(d1, d2, u) - opada * k
			pkt[i + 1] = V3(p.X, mix(p.Y, min(p.Y, dno), 1 - abs(2 * u - 1) ^ 5), p.Z) - KIER * (0.9 * k - przod * sin(TAU * u) ^ 2)
		end
	elseif t < TNIE then -- pęka na dwie połówki, z każdej wychodzi nitka do kota
		local b = L.P(M.pilka(t))
		pkt = {}
		for i = 0, N do
			local lewa = i > N / 2
			local od = if lewa then sb else sr
			local j = if lewa then N - i else i
			local d = b - od
			local dl = min(0.42, d.Magnitude / (N / 2 + 1))
			pkt[i + 1] = od + d.Unit * (j * dl) + Y * (0.10 * sin(j * 1.3 - t * 16) * j / 4 - 0.02 * j * j * gladko(4.05, 4.4, t))
		end
		self.konce = { pkt[N // 2 + 1], pkt[N // 2 + 2] }
	end
	if not pkt then return nil end
	self.szal:zacznij()
	for i = 1, N do
		if not (t >= KOP and i == N // 2 + 1) then self.szal:daj(pkt[i], pkt[i + 1], 0.28, 0.60 * (if t < 0.3 then 0.92 else 1)) end
	end
	return pkt
end

-- młot: za kotkiem zostaje gruby czerwony krąg
function M:_krag(t)
	if t < 2.14 or t > 3.04 then return end
	local pkt, g = {}, 0.62 * gladko(2.14, 2.34, t) * (1 - gladko(2.86, 3.04, t))
	for i = 0, 18 do
		local p, a = Plan.mlot(max(Plan.MLOT, t - 0.032 * i)) -- ślad ciągnie się za ogonem kotka, z dala od szyi
		pkt[i + 1] = zPlanu(p + V3(0.8 * sin(rad(a)), 0.9 + 0.12 * sin(i * 1.3 + t * 20), -0.8 * cos(rad(a))))
	end
	self.nic:linia(pkt, 0, 1, function(u) return g * (1 - 0.75 * u) end)
end

---------------------------------------------------------------- dwa koty z włóczki
local POZY = Bestia.POZY
-- SIŁOWANIE: kot stoi z lewej strony piłki, bokiem do widza, a buzię odwraca do kamery i patrzy na piłkę. Głowa ma stałe miejsce NA EKRANIE: w wolnym pasie między planszami (r.uk: krawędzie plansz),
-- nad piłką i bliżej kamery niż to, co postawił bramkarz. Dzięki temu przy każdym bramkarzu i przy każdej różnicy sił widać oboje oczu.
local W = { bok = 0.42, daleko = -0.46, wys = 0.44, szer = 0.0150, blizej = 3.4 } -- środek głowy (w połowach wysokości ekranu): ile od krawędzi planszy strzelca, najdalej w lewo od piłki, jak wysoko; wielkość kota na jednostkę odległości; o ile studów bliżej niż piłka
function M:_obrotGlowy(prawo, dol, przechyl) return self.K.Rotation * KAT(0, pi + rad(prawo), 0) * KAT(rad(-dol), 0, rad(przechyl)) end -- stopnie; 0 = prosto w kamerę, na plusie w prawo na ekranie i w dół
function M:_walczy(t) -- → układ ciała (miejsce poprawia _staw), poza, środek głowy, obrót głowy, wielkość, ile teraz pcha (0–1)
	local z = max(zryw(t), 1 - gladko(KON + 0.05, KON + 0.45, t))
	local p = Bestia.miedzy(POZY.TRZYMA, POZY.PCHA, z)
	p.zx, p.zy, p.b = -0.9, -0.7, 12 + 8 * z -- źrenice na piłce, brwi schodzą się przy pchnięciu
	local ks = clamp(self.pol / self.tg / 2.15, 0.66, 1) -- na węższym ekranie wolny pas jest węższy
	local d = -self.K:PointToObjectSpace(PK).Z - W.blizej
	local wys = W.wys - 0.05 * z + 0.012 * sin(t * 4.4) + 0.006 * sin(t * 61) * z
	local x = ks * W.daleko
	if self.uk and self.uk.eA then x = max(x, self.uk.eA + 0.2857 * wys + ks * W.bok) end -- krawędź planszy jest skośna
	x += ks * (0.05 * z + 0.012 * sin(t * 2.6))
	local glowa = self.K * (V3(x * self.tg, wys * self.tg, -1) * d)
	return CFrame.lookAlong(PK * POZIOM, (BOK * 0.94 - WIDOK * 0.34).Unit) * KAT(rad(-4 * z), 0, rad(1.5 * sin(t * 2.1))), p, glowa, self:_obrotGlowy(27 + 6 * z, 5 + 5 * z, -5 * z + 2.5 * sin(t * 1.7)), W.szer * 2 * d * ks, z
end
-- stawia kota tak, żeby środek jego głowy trafił w punkt `glowa` (x: 0 = kot stoi tam, gdzie cf)
function M:_staw(q, cf, sk, p, oczy, t, glowa, x, o)
	q:ustaw(cf, sk, p, oczy, t, o)
	if x > 0 then q:ustaw(cf + (glowa - q:glowa()) * x, sk, p, oczy, t, o) end
end
-- łapy: bliższa pcha piłkę z boku, dalsza sięga nad nią i opiera się o obronę
local function lapy(q, x, z)
	q:siegnij("P", PK - BOK * (RP * 0.98) - WIDOK * 0.05 - Y * 0.30, Y - WIDOK * 0.2, x)
	local w = StylObrony.odjazd or 0.6 -- mała obrona: bramkarz sam trzyma piłkę, więc druga łapa kładzie się na niej z góry
	q:siegnij("L", (PK - BOK * 0.25 + Y * (RP * 0.95) + WIDOK * 0.55):Lerp(PK + BOK * (2.1 + 0.25 * z) + Y * 1.9 - WIDOK * 1.2, w), (Y + BOK * 0.4):Lerp(BOK, 1 - w), x)
end
local function kokarda() -- środek kokardy: w finale zawsze z prawej strony kadru, nad poprzeczką, więc przesuwa się razem z obrotem kamery
	local kam = -WIDOK * 16 - BOK * 1.5
	return PK * POZIOM + kam + KAT(0, OBROT, 0) * (BOK * (5.2 - 1.4 * WASKO) + Y * 7.5 - WIDOK * 0.8 - kam)
end
local OCZY = { "A", "B" }
local ODRZUT, KLEBEK = ZERO, ZERO -- (obrona) gdzie ląduje odrzucony kot i gdzie zwija się w kłębek; liczy M:ustaw, bo zależy od miejsca strzału
local function krzywa(p, v) -- krzywa Béziera przez cztery punkty sterujące
	local a, b, c = p[1]:Lerp(p[2], v), p[2]:Lerp(p[3], v), p[3]:Lerp(p[4], v)
	return a:Lerp(b, v):Lerp(b:Lerp(c, v), v)
end
-- ZWIJANIE: kot znika zawsze cały, bo maleje jednym kawałkiem do środka motka, który w tej samej chwili rośnie. Żadna jego część nie zostaje ani na klatkę osobno.
-- (gol) po ciosie robią się z niego dwa motki z oczami, bursztynowymi i lodowymi. Obiegają słupki, przez mgnienie wiszą nad bramką, wpadają na siebie i zawiązują kokardę. Ciągnie się za nimi cienka, jasna nitka.
-- (obrona) jeden motek, z okiem każdego z braci (_motek).
local ZWIJA = PCHA + (if GOL then 0.05 else 0.06)
local ZWINIETY = ZWIJA + (if GOL then 0.10 else 0.14)
local RUSZA = ZWIJA + 0.05
local function zwin(cf, sk, c, t) -- układ i wielkość kota, który maleje do punktu c
	local w = udzial(ZWIJA, ZWINIETY, t) ^ 1.4
	return CF(cf.Position:Lerp(c, w)) * cf.Rotation * KAT(-0.9 * w, 0, 0), sk * (1 - w)
end
local function motekGola(i, u) -- droga motka: 1 z prawej strony kadru, 2 z lewej; u: 0–1
	local z = if i == 1 then 1 else -1
	local bok = z * (if BX:Dot(BOK) > 0 then 1 else -1)
	return krzywa({ PK + BOK * (z * 1.5 - 0.6) + Y * 4.2 - WIDOK * 2.6, BRAMA * V3(bok * 11.4, 4.0, 4.5), BRAMA * V3(bok * 9.4, 9.6, 2.0), kokarda() + BOK * (z * 1.6) + Y * 0.3 }, u)
end
local function biegMotka(t) -- rusza ostro, u góry wisi, wpada w kokardę
	local x = udzial(RUSZA, Plan.KOKARDA + 0.02, t)
	return x + 0.11 * sin(TAU * x)
end
function M:_bestie(t, b)
	local A = self.bestie
	if t < PUSZCZA - 0.02 or t >= ZWINIETY then
		A[1]:schowaj()
		A[2]:schowaj()
		return
	end
	if t < SPLOT + 0.07 then
		local wx, wp, wb, wo, ws = self:_walczy(max(t, KON))
		for i, q in A do
			local z = if i == 1 then 1 else -1 -- kot rudego biegnie z jego strony
			local cf, sk, p
			if t < TNIE then -- pędzą na widza po obu stronach piłki
				local e = t - PUSZCZA - 0.025 * (i - 1)
				sk = 0.80 * wyjscie(udzial(-0.02, 0.24, e), 2)
				local h, poch
				p, h, poch = Bestia.galop(3.1 * e + 0.12 + 0.22 * i)
				local tyl = mix(2.6, 8.8, wyjscie(udzial(0, 0.22, e), 2)) - 3.2 * gladko(TNIE - 0.13, TNIE + 0.04, t)
				local o = b * POZIOM + PRAWO * (z * mix(1.2, 3.3, udzial(0, 0.2, e)) + 0.1) - KIER * tyl + Y * (h * sk + (if i == 2 then 0.5 else 0))
				cf = CFrame.lookAlong(o, (KIER - PRAWO * (z * 0.12)).Unit) * KAT(poch, 0, 0)
			else -- skaczą na bramkę, okrążają się i zlewają w jednego
				local u, u0 = udzial(TNIE, SPLOT, t), udzial(TNIE, KON, t)
				sk = mix(0.60, 0.95, u)
				local os = CFrame.lookAlong(ZERO, (skokNaBramke(min(1, u0 + 0.06)) - skokNaBramke(max(0, u0 - 0.06))).Unit:Lerp(BOK, 0.35).Unit)
				local r, kat = mix(3.9, 1.0, u ^ 1.6), (if i == 1 then 0 else pi) + 3.6 * u + 1.2
				local o = b + os * V3(cos(kat) * r, sin(kat) * r * 0.75 + 0.6, mix(4.5, 7.0, u))
				cf = CF(o) * os * KAT(rad(-6), 0, 0.9 * sin(kat) + 0.6 * z * (1 - u)) * CF(0, -5.4 * sk, 0)
				p = POZY.Z_BOKU
			end
			local x = gladko(SPLOT - 0.10, SPLOT + 0.07, t)
			if x > 0 then
				cf, p = cf:Lerp(wx, x), Bestia.miedzy(p, wp, x)
				sk = if i == 1 then mix(sk, ws, x) else sk * (1 - x)
			end
			self:_staw(q, cf, sk, p, if i == 1 and x > 0.5 then "AB" else OCZY[i], t, wb, if i == 1 then x else 0, { przod = t < TNIE, bok = t < SPLOT, patrzy = if x > 0 then wo else nil, waga = x })
			if i == 1 then lapy(q, x, 1) end
		end
		return
	end
	local cf, p, glowa, obrot, sk, z = self:_walczy(t)
	if GOL and t > STAJE_OD then
		if t < ZWIJA then -- staje dęba na tle księżyca, zawisa i z góry wali łapami w obronę
			local w1, w2 = gladko(STAJE_OD, STAJE_OD + 0.42, t), udzial(10.79, PCHA, t) ^ 2
			p = Bestia.miedzy(Bestia.miedzy(p, POZY.STAJE, w1), POZY.WALI, w2)
			local gora = CFrame.lookAlong(PK * POZIOM - BOK * (6.4 - 2.2 * WASKO) + WIDOK * 3.4 - Y * 0.4, (BOK * 0.93 - WIDOK * 0.36).Unit) * KAT(rad(9 + 8 * gladko(10.5, 10.79, t)), 0, rad(1.2 * sin(t * 40)))
			local dol = cf * CF(0, 0.6, 0.4) * KAT(rad(-8), 0, 0)
			self:_staw(A[1], cf:Lerp(gora, w1):Lerp(dol, w2), mix(sk, 0.74, w1), p, "AB", t, glowa, 1 - gladko(0, 0.35, w1), { patrzy = self:_obrotGlowy(mix(27, 20, w1), mix(5, -4, w1) + 20 * w2, 0), waga = 1 })
			lapy(A[1], 1 - gladko(0, 0.30, w1), 1)
			A[2]:schowaj()
		else -- cios trwa jeszcze chwilę, a potem kot zwija się w dwa motki (_klebki)
			cf, sk = zwin(cf * CF(0, 0.6, 0.4) * KAT(rad(-8), 0, 0), 0.74, motekGola(1, 0):Lerp(motekGola(2, 0), 0.5), t)
			A[1]:ustaw(cf, sk, POZY.WALI, "AB", t, { patrzy = self:_obrotGlowy(20, 16, 0), waga = 1 })
			A[2]:schowaj()
		end
		return
	elseif t > PEK then -- (obrona) nitka strzela i odrzuca kota w głąb, w lewo; po ciosie bramkarza zwija się w motek (_motek)
		local w = wyjscie(udzial(PEK + 0.03, PCHA - 0.04, t), 2)
		local e = max(0, t - PCHA)
		p = Bestia.miedzy(p, POZY.ODRZUT, gladko(PEK, PEK + 0.22, t))
		local stoi = CFrame.lookAlong(ODRZUT + Y * (2.4 * sin(pi * w)) - BOK * (1.2 * wyjscie(min(1, e / 0.2), 2)), (BOK * 0.95 + WIDOK * 0.31).Unit) * KAT(rad(14 * w + 3 * sin(t * 60) * (1 - w)), 0, 0)
		sk = mix(sk, 0.66, w)
		cf = cf.Rotation:Lerp(stoi.Rotation, w) + stoi.Position
		if t > ZWIJA then cf, sk = zwin(cf, sk, KLEBEK, t) end
		self:_staw(A[1], cf, sk, p, "AB", t, glowa, 1 - w, { patrzy = self:_obrotGlowy(18, 0, 14 * w), waga = 1 })
		A[2]:schowaj()
		return
	end
	self:_staw(A[1], cf, sk, p, "AB", t, glowa, 1, { patrzy = obrot, waga = 1 })
	lapy(A[1], 1, z)
	A[2]:schowaj()
end
-- nitki, które łączą piłkę, oba koty i braci
function M:_smuga(t, b)
	if t < KOP or t > KON + 0.2 then return end
	local g = 0.40 * gladko(KOP, PUSZCZA + 0.04, t) * (1 - gladko(KON - 0.05, KON + 0.2, t))
	for i, q in self.bestie do
		local z = if i == 1 then 1 else -1
		if q.rz.wl then
			local s = q:kosc("Klatka") * V3(0, 0, -3.0 * q.rz.skala)
			local pkt = {}
			for j = 0, 6 do -- uprząż: z piersi kota do piłki
				local u = j / 6
				pkt[j + 1] = s:Lerp(b, u) + Y * (sin(pi * u) * (0.35 * sin(t * 50 + i * 2) - 0.5)) + PRAWO * (z * 0.5 * sin(pi * u))
			end
			self.nic:linia(pkt, 0, 1, g)
			local k = self.konce and self.konce[i]
			if k and t >= TNIE then -- z ogona do połówki szalika (od przodu niewidoczne)
				local o = q:kosc("Ogon3").Position
				pkt = {}
				for j = 0, 8 do
					local u = j / 8
					pkt[j + 1] = o:Lerp(k, u) + (Y * sin(u * 9 - t * 22) + PRAWO * cos(u * 8 - t * 19)) * (0.8 * sin(pi * u))
				end
				self.nic:linia(pkt, 0, 1, function(u) return g * (0.9 - 0.5 * u) end)
			end
		end
	end
	-- dwa zwoje pędzą dookoła piłki
	local pkt = {}
	for z = 0, 1 do
		for j = 0, 8 do
			local a = j / 8 * 5.2 + t * 30 + z * pi
			pkt[j + 1] = b + (PRAWO * cos(a) + Y * sin(a)) * 1.28 - KIER * (0.5 * j / 8 - 0.3 + 0.3 * z)
		end
		self.nic:linia(pkt, 0, 1, 0.5 * g)
	end
end
-- (obrona) nitki z miejsc, w których przed chwilą były łapy i ogon, nawijają się na motek
local LUZNE = { { -5.2, 6.6 }, { -3.8, 0.6 }, { 3.6, 1.0 }, { -2.0, 0.4 }, { 4.8, 2.4 }, { 2.2, 8.4 } } -- w prawo, w górę
function M:_nawija(t)
	local e = t - PCHA
	if GOL or e < 0.02 or e > 0.62 then return end
	for i, s in LUZNE do
		local od = 0.05 + 0.035 * i
		local x = udzial(od, od + 0.36, e)
		if x > 0 and x < 1 then
			local o, r = ODRZUT + BOK * s[1] + Y * s[2], self.klR or 1
			local pkt = {}
			for j = 0, 9 do -- koniec dobiega do kłębka i jeszcze go obiega
				local u = j / 9
				local a = i * 1.3 - 9 * t + 3.2 * u
				local kolo = KLEBEK + (BOK * cos(a) + Y * sin(a)) * (r * 1.04) - WIDOK * (0.4 * r)
				pkt[j + 1] = o:Lerp(kolo, min(1, u * 1.5)) + Y * (1.5 * sin(pi * min(1, u * 1.5)))
			end
			self.nic:linia(pkt, wyjscie(x, 2), 1, 0.36 * (1 - gladko(0.8, 1, x)))
		end
	end
end
-- ŚCIEGI: nitka szyje po murawie. Przy młocie okrąg wokół brata, w siłowaniu okrąg wokół piłki: przy każdym pchnięciu ktoś mocniej ściąga nitkę i okrąg się zaciska
function M:_okrag(p, R0, n, x, obr) -- x: 0–1, ile okręgu jest już uszyte
	for i = 1, n do
		local u = (i - 1) / n
		local k = sprezyscie(udzial(0.75 * u, 0.75 * u + 0.25, x))
		if k > 0.03 then
			local a = u * TAU + obr
			local h = PRAWO * cos(a) + KIER * sin(a)
			local w = (KIER * cos(a) - PRAWO * sin(a)) * (0.30 * TAU * R0 / n * k)
			self.sciegi:daj(p + h * R0 - w, p + h * R0 + w, 0.07, 0.20 * min(1, k), Y)
		end
	end
end
function M:_sciegi(t)
	self.sciegi:zacznij()
	if t > Plan.SZARPIE and t < CIECIE then
		self:_okrag(zPlanu(Plan.BRAT) * POZIOM + Y * 0.09, 4.4 + 0.25 * sin(t * 9), 22, udzial(Plan.SZARPIE, Plan.MLOT + 0.45, t) * (1 - gladko(3.02, 3.16, t)), -2.2 * t)
	elseif t > KON and t < PCHA + 0.16 then
		local R0, e = 7.0, t - KON
		for _, s in PCHNIECIA do
			local q = t - s
			if q > 0 then R0 -= 0.9 * (1 - exp(-14 * q) * cos(30 * q)) end
		end
		local koniec = if GOL then gladko(PCHA - 0.02, PCHA + 0.15, t) else gladko(PEK, PEK + 0.35, t) -- gol: okrąg pęka od ciosu, obrona: nitka puszcza razem z kotem
		self:_okrag(PK * POZIOM + Y * 0.09, R0 + 5 * koniec, 26, min(1, e / 0.42) * (1 - koniec), 0.25 * t)
	end
	L.naBoisku(function() self:_klebki(t) end)
	self.sciegi:skoncz()
end
-- KAWAŁKI WŁÓCZKI zamiast kostek wybuchu: każdy to trzy odcinki zwinięte w przecinek, który się obraca
local PRZECINEK = { V3(-0.62, -0.16, 0), V3(-0.24, 0.26, 0), V3(0.26, 0.24, 0), V3(0.56, -0.20, 0) }
function M:_wloczki(t)
	local q = self.wloczki
	q:zacznij()
	local buzie = {}
	for i, g in self.glowy do
		if i == 2 and not self.brat.w.jest then continue end -- schowany brat stoi tam, gdzie go zostawiła ostatnia chwila
		table.insert(buzie, g.CFrame * (V3(0, 0.40, -0.42) * Kot.SKALA))
	end
	local function kawalek(i, p, barwy, bok, f)
		q.nr = 3 * (i - 1) -- kawałek i ma zawsze te same trzy odcinki, więc nie zmienia barwy
		for _, b in buzie do bok *= gladko(2.6, 3.6, (p - b).Magnitude) end -- przy szyi i pyszczku kawałek znika
		if bok < 0.12 then
			for j = 1, 3 do
				local x = q.cz[q.nr + j]
				if x.wl then x.wl, x.m.Transparency = false, 1 end
			end
			return
		end
		if self.barwyW ~= barwy then
			self.barwyW = barwy
			for j, x in q.cz do x.m.Color = E(barwy[((j - 1) // 3) % #barwy + 1]) end
		end
		local r = KAT(f * (1 + los(i, 1.1)), f * 0.7 + i, f * (0.5 + los(i, 2.3)))
		for j = 1, 3 do
			local a, b = p + r * (PRZECINEK[j] * bok), p + r * (PRZECINEK[j + 1] * bok)
			q:_kostka(V3(a.X, max(0.1, a.Y), a.Z), V3(b.X, max(0.1, b.Y), b.Z), 0.20 * bok)
		end
	end
	local function krag(od, zyc, n, sr, e1, e2, r1, bok, barwy) -- rozchodzą się w okręgu
		local e = (t - od) / zyc
		if e <= 0 or e >= 1 then return end
		for i = 1, n do
			local a = (i + 0.5 * los(i, 3.7)) / n * TAU
			kawalek(i, sr + (e1 * cos(a) + e2 * sin(a)) * (r1 * (0.12 + 0.88 * wyjscie(e, 3)) * (0.75 + 0.4 * los(i, 5.1))), barwy, bok * (0.75 + 0.5 * los(i, 6.6)) * (1 - e ^ 3), 5 * e + i)
		end
	end
	krag(PUSZCZA, 0.45, 18, L.P(KOPNIETA), PRAWO, Y, 7.5, 1.15, WLOCZKI.noc)
	krag(KON, 0.55, 24, PK, BOK, Y, 9, 1.2, WLOCZKI.noc)
	if GOL then
		krag(PCHA, 0.5, 26, PK, BOK, Y, 11, 1.4, WLOCZKI.noc)
		local e = t - Plan.KOKARDA - 0.06
		if e > 0 and e < 1.9 then -- z kokardy sypią się nitki we wszystkich barwach
			local sr = kokarda()
			for i = 1, 28 do
				local a, c = (i + los(i, 1.9)) * 2.399, los(i, 7.3)
				local h = 1 - 2 * (i - 0.5) / 28
				local d = (BOK * cos(a) - WIDOK * sin(a)) * sqrt(1 - h * h) + Y * (0.55 * h + 0.45)
				kawalek(i, sr + d * ((5 + 5 * c) * wyjscie(min(1, e / 0.9), 3)) + BOK * (0.35 * sin(3 * e + i)) - Y * (3.1 * e * e), WLOCZKI.dzien, 1.25 * (0.8 + 0.5 * c) * (1 - gladko(1.35, 1.9, e)), 3.2 * e + i)
			end
		end
	else
		krag(PEK, PCHA - PEK, 22, PK, BOK, Y, 10, 1.4, WLOCZKI.noc) -- nitka pęka
		krag(PCHA, 0.6, 26, PK - BOK * 2, BOK, Y, 8, 1.3, WLOCZKI.noc)
	end
	q:skoncz()
end
-- białe kreski pędu: lecą od środka kadru za kamerę
function M:_ped(t, K, tg, pol)
	local x = max(gladko(PUSZCZA, PUSZCZA + 0.05, t) * (1 - gladko(TNIE - 0.03, TNIE, t)), gladko(TNIE, TNIE + 0.05, t) * (1 - gladko(KON - 0.06, KON, t)))
	self.ped:zacznij()
	if x > 0.02 then
		for i = 1, 18 do
			local a, f = (i + 0.7 * los(i, 1.5)) / 18 * TAU, (los(i, 8.8) + t * 3.6) % 1
			local r = 0.85 + 0.5 * los(i, 4.4)
			local g0, g1 = mix(30, 5, f), mix(30, 5, min(1, f + 0.16))
			local q = V3(cos(a) * pol * r, sin(a) * tg * r, -1)
			if q.Y > -0.30 * tg or abs(q.X) > 0.8 * pol then self.ped:daj(K * (q * g0), K * (q * g1), 0.0075 * g1 * x) end
		end
	end
	self.ped:skoncz()
end

---------------------------------------------------------------- gol: bramka jak paczka
local SZER, WYSB = 8, 7.4 -- połowa szerokości i wysokość bramki
local PAS = 0.86 * WYSB -- pozioma wstążka: nad głową bramkarza, który siedzi albo stoi w bramce
local OWIJKI = {} -- zwoje: wzdłuż słupka od dołu, potem po poprzeczce do środka
for i = 0, 11 do table.insert(OWIJKI, { SZER, 0.32 + 0.60 * i, false }) end
for i = 0, 12 do table.insert(OWIJKI, { SZER - 0.42 - 0.60 * i, WYSB, true }) end
function M:_paczka(t)
	if not GOL or t < Plan.OWIJA then return end
	local zn = 1 - gladko(14.1, 14.5, t)
	if zn < 0.02 then return end
	for z = 1, -1, -2 do
		for i, w in OWIJKI do
			local od = Plan.OWIJA + 0.0145 * i
			local x = sprezyscie(udzial(od, od + 0.10, t)) * zn
			if x > 0.03 then -- cienki zwój: obejmuje belkę dookoła i jest trochę skośny
				local p = BRAMA * V3(z * w[1], w[2], 0)
				local os = if w[3] then BX else Y
				local wzd = (if w[3] then Y + BX * (z * 0.22) else BX + Y * (z * 0.22)).Unit
				local h = 0.23 * x
				self.nic:daj(p - wzd * h, p + wzd * h, 0.27 * x, 0.62 * x, os)
			end
		end
	end
	local dol = sprezyscie(udzial(Plan.KOKARDA + 0.02, Plan.KOKARDA + 0.20, t)) * zn -- wstążki na krzyż, jak na prezencie: pion i poziom od słupka do słupka
	if dol > 0.03 then
		self.nic:daj(BRAMA * V3(0, WYSB, 0.1), BRAMA * V3(0, WYSB * (1 - dol), 0.1), 0.20, 0.62, BZ)
		for z = 1, -1, -2 do self.nic:daj(BRAMA * V3(z * SZER, PAS, 0.1), BRAMA * V3(z * SZER * (1 - dol), PAS, 0.1), 0.20, 0.62, BZ) end
	end
end
-- wielka kokarda: węzeł się zaciska, pętle wystrzeliwują z niego w miejscu, w którym zwinęły się oba koty, na końcu opadają końce
function M:_kokarda(t)
	local k = self.kok
	if not k then return end
	local zn = 1 - gladko(14.1, 14.5, t)
	if t < Plan.KOKARDA or zn < 0.03 then return k:schowaj() end
	local function rosnie(op, ile) return max(0.02, sprezyscie(udzial(Plan.KOKARDA + op, Plan.KOKARDA + op + ile, t))) end
	local e = t - Plan.KOKARDA
	local drga = exp(-4.5 * e) * sin(22 * e)
	local kok = kokarda()
	local ku = ((self.kam - kok) * V3(1, 0.3, 1)).Unit
	local s = (0.60 - 0.08 * WASKO) * zn * (1 + 0.02 * sin(t * 4))
	k:ustaw(CFrame.lookAlong(kok, ku) * KAT(0, 0, rad(-7 + 4 * drga)), s, {
		PetlaL = KAT(0, 0, rad(9 * drga + 2 * sin(t * 3.1))), PetlaP = KAT(0, 0, rad(-9 * drga - 2 * sin(t * 3.1 + 1))),
		KoniecL = KAT(rad(5 * sin(t * 3.7)), 0, rad(-16 * drga)), KoniecP = KAT(rad(5 * sin(t * 3.7 + 1.5)), 0, rad(16 * drga)),
	})
	for n, x in { Wezel = rosnie(0, 0.12), PetlaL = rosnie(0.04, 0.22), PetlaP = rosnie(0.07, 0.22), KoniecL = rosnie(0.14, 0.26), KoniecP = rosnie(0.17, 0.26) } do
		local q = k.k[n]
		q.m.Size = q.b * (s * x)
	end
end

function M:_klebki(t)
	if not GOL then return end
	local e = t - ZWIJA
	local zn = 1 - gladko(Plan.KOKARDA - 0.01, Plan.KOKARDA + 0.07, t)
	for i, m in self.motki do
		if not widac(self.obwodki[i], e > 0.01 and zn > 0.03) then
			m:schowaj()
			self:_oczyKlebka(i, false)
			continue
		end
		local u = biegMotka(t)
		local k = mix(1.32, 0.95, u) * max(0.05, sprezyscie(udzial(0, 0.14, e))) * zn
		local p = motekGola(i, u)
		local ku = (self.kam - p).Unit
		local z = if i == 1 then 1 else -1
		m:ustaw(CF(p) * CFrame.lookAlong(ZERO, -WIDOK) * KAT(0, 0, z * (11 * u + 0.4)) * KAT(0, 0.5, 0), k)
		local o = self.obwodki[i]
		o.m.Size = o.b * (Plan.MR * k * 1.20)
		L.stan(o.m, CFrame.lookAlong(p, -ku))
		self:_oczyKlebka(i, e > 0.05, p, k, sprezyscie(udzial(0.05, 0.15, e)), 1 - 0.92 * gladko(0.34, 0.37, e) * (1 - gladko(0.39, 0.43, e)), rad(-z * 14 * sin(pi * u)))
		local pkt = {} -- nitka: tędy przeleciał, luźna i coraz cieńsza
		for j = 0, 12 do
			local v = max(0, u - 0.034 * j)
			pkt[j + 1] = motekGola(i, v) + (BOK * sin(j * 1.1 - t * 24) + Y * cos(j * 0.9 - t * 21)) * (0.05 * j) - Y * (0.012 * j * j)
		end
		self.sciegi:linia(pkt, 0, 1, function(v) return 0.24 * zn * (1 - 0.6 * v) end)
	end
end

-- obrona: kot z nici zwinął się w kłębek. Kłębek jeszcze przez chwilę ma jego oczy, mruga, spada na murawę i toczy się przed kamerę, do braci
local TOCZY = 11.58
local OCZY_M = if GOL then { { "OkoAL", "OkoAP" }, { "OkoBL", "OkoBP" } } else { { "OkoAL", "OkoBP" }, {} } -- po golu każdy motek ma oczy jednego brata, po obronie po jednym z każdego
function M:_oczyKlebka(nr, jest, m, k, ile, pow, przechyl) -- oczy i źrenice kota numer nr patrzą z motka; m: środek, k: wielkość motka, ile: 0–1, pow: 0–1 jak są otwarte
	local rz = self.bestie[nr].rz
	local nazwy = OCZY_M[nr]
	if not jest or not nazwy[1] then
		if self.oczyK[nr] then
			if rz.wl then self.bestie[nr]:swojeOczy() else for _, n in { nazwy[1], nazwy[2], "ZrenicaL", "ZrenicaP" } do rz.k[n].m.Transparency = 1 end end
		end
		self.oczyK[nr] = false
		return
	end
	self.oczyK[nr] = true
	local ku = ((self.kam - m) * V3(1, 0.6, 1)).Unit
	local uklad = CFrame.lookAlong(m, ku) * KAT(0, 0, przechyl or 0)
	for i, n in { nazwy[1], nazwy[2], "ZrenicaL", "ZrenicaP" } do
		local o = rz.k[n]
		o.skala = nil
		o.m.Transparency = 0
		o.m.Size = o.b * (0.40 * k * max(0.02, ile)) * V3(1, pow, 1)
		L.stan(o.m, uklad * CF((if i % 2 == 1 then 0.80 else -0.80) * k, 0.25 * k, -Plan.MR * k * (if i > 2 then 0.98 else 0.95)))
	end
end
function M:_motek(t)
	if GOL then return end
	local s, x = Kot.SCENA, 1 - gladko(Plan.DO - 0.35, Plan.DO, t)
	local e = t - PCHA
	self.klR = nil
	if not s or e < 0.04 or x < 0.03 then
		self:_oczyKlebka(1, false)
		return self.motek:schowaj()
	end
	local p, a = Plan.motek(t)
	local baza = CFrame.fromMatrix(s[1], s[3], Y)
	local u = udzial(TOCZY, Plan.STAJE, t)
	local rosnie = sprezyscie(udzial(0.05, 0.27, e))
	local k = mix(1.75 * max(0.02, rosnie), 1, gladko(0, 1, u)) * x
	local meta = baza * p
	local m = KLEBEK:Lerp(meta, u * (2 - u) * 0.5 + u * 0.5)
	local wys = mix(KLEBEK.Y + 0.25 * sin(t * 9), 0, min(1, u * 2.2) ^ 2) -- spada, odbija się i toczy
	m = V3(m.X, max(Plan.MR * k, wys) + 1.1 * abs(sin(pi * clamp((u - 0.45) / 0.40, 0, 1))) * (1 - u), m.Z)
	self.klR = Plan.MR * k
	local zwij = -16 * wyjscie(udzial(0, 0.55, e), 2) - 7.5 * u + a
	local prawo = s[3]
	L.naBoisku(function()
		self.motek:ustaw(CFrame.fromMatrix(m, prawo, Y) * KAT(0, 0.5, zwij), k)
		self:_oczyKlebka(1, e > 0.12 and t < TOCZY + 0.07, m, k, sprezyscie(udzial(0.12, 0.24, e)) * (1 - gladko(TOCZY, TOCZY + 0.07, t)), 1 - 0.92 * gladko(0.46, 0.50, e) * (1 - gladko(0.52, 0.57, e)))
	end)
	local pkt = {}
	for i = 0, 9 do
		local v = i / 9
		pkt[i + 1] = baza * V3(p.X + 0.9 + 9 * v, 0.12 + 0.5 * (1 - v) ^ 3, p.Z + 0.7 * sin(v * 7) * v)
	end
	self.nic:linia(pkt, 0, 1, 0.24 * x * gladko(0.9, 1, u))
end

---------------------------------------------------------------- ciemność, z której wychodzi brat
-- ściana ciemności i oczy stoją między kotkiem a kamerą, żeby oczy było widać wprost; ściana zasłania księżyc
function M:_mrok(t)
	if t < 0.24 or t > 2.42 then
		if t < CIECIE or t >= TNIE then self.mrok:schowaj() end -- dalej to gwiazdy (_kulisa)
		return
	end
	local w = zPlanu(Plan.BRAT)
	local przod = CFrame.lookAlong(ZERO, ((zPlanu(Plan.BRAT + MROK_PLAN) - w) * POZIOM).Unit)
	L.naBoisku(function() self:_mrokRysuj(t, w, przod) end)
end
function M:_mrokRysuj(t, w, przod)
	self.mrok:zacznij()
	self.mrok:grupa(w, przod)
	local peka = udzial(Plan.SZARPIE, 2.40, t)
	for i = 1, 40 do
		local kol, wrs = (i - 1) % 5, (i - 1) // 5 -- 5 kolumn, 8 rzędów
		local x, y = (kol - 2) * 1.28, 0.55 + wrs * 0.98
		local brzeg = max(abs(x) / 3.1, (y - 1) / 6.8)
		local gl = if y < 3.0 then 0.9 else 0.30 -- ściana stoi tuż za oczami
		local rosnie = sprezyscie(udzial(0.24 + 0.045 * wrs + 0.03 * abs(kol - 2), 0.50 + 0.045 * wrs + 0.03 * abs(kol - 2), t))
		local oddech = 1 + 0.07 * sin(t * 8 + i * 1.9)
		local bok = 1.42 * rosnie * oddech * (1 - 0.22 * brzeg) * (1 - peka) ^ 1.4
		if bok > 0.04 then
			local p = V3(x * (1 + 0.8 * peka), y + 0.6 * peka, -gl - 1.2 * peka * (0.5 + los(i, 1)))
			self.mrok:kostka(w + przod * p, bok, 1 + (if brzeg > 0.80 then 2 elseif brzeg > 0.55 then 1 else 0))
		end
	end
	self.mrok:skoncz()
end

---------------------------------------------------------------- okrzyki z klocków
function M:_red(t, p, wys, K, pol)
	local s, od, do_ = self.red, Plan.KRZYK, 1.92
	local x = if t < od or t > do_ then 0 else sprezyscie(udzial(od, od + 0.22, t)) * (1 - gladko(do_ - 0.16, do_, t))
	if not widac(s, x > 0.03) then return end
	local e = t - od
	local dr = 0.25 * exp(-5 * e)
	local q = K:PointToObjectSpace(p) -- słowo nie wychodzi za brzegi wolnej części ekranu, a na tablecie jest mniejsze
	local brzeg = 0.95 * pol * -q.Z
	wys = min(wys, 0.86 * brzeg / s.b.X)
	local lewy = mix(-0.95, -0.02, gladko(0.45, 0.85, t)) * pol * -q.Z -- z lewej wjeżdża plansza strzelca z godłem
	p = K * V3(min(max(q.X, lewy + wys * s.b.X / 2), brzeg - wys * s.b.X / 2), min(q.Y, 0.94 * self.tg * -q.Z - 0.62 * wys), q.Z)
	s.m.Size = s.b * (wys * x)
	L.stan(s.m, CF(p) * self.doKam * CF(dr * sin(t * 71), dr * cos(t * 63), 0) * KAT(0, 0, rad(-4 + 2 * sin(t * 20) * exp(-4 * e))))
end
-- „THREAD!!” stoi względem kamery: nitka wbiega z lewej, a litery wskakują na nią jak korale. Potem całe słowo stoi nieruchomo (co najmniej 0,8 s, koty pędzą za nim) i rozsypuje się na cięciu.
local STOI_DO = TNIE - 0.02
function M:_thread(t, K, tg, pol)
	local od, G = Plan.SLOWO, 6.4
	if t < od or t > STOI_DO + 0.30 then
		for _, q in self.litery do widac(q, false) end
		return
	end
	local h = min(0.38 * tg * G, (0.96 + 0.11 * clamp((pol / tg - 1.33) / 0.82, 0, 1)) * pol * G / self.szer) -- wysokość litery: 19% ekranu albo tyle, ile mieści się obok planszy bramkarza
	local x0, y0, skos = -0.93 * pol * G, -0.76 * tg * G, 0.07
	local e = max(0, t - STOI_DO)
	for i, q in self.litery do
		local t0 = od + 0.008 * (i - 1)
		local x = sprezyscie(udzial(t0, t0 + 0.06, t)) * (1 - gladko(0.10 + 0.012 * i, 0.20 + 0.01 * i, e))
		if widac(q, x > 0.03) then
			local a, c = los(i, 3.3) - 0.5, los(i, 6.1)
			local X = x0 + q.x * h + (7 * a + (i - 4.5) * 2.2) * e
			local Yp = y0 + q.x * h * skos + 0.10 * h * sin(i * 2.1) + (3 + 8 * c) * e - 18 * e * e
			q.m.Size = q.b * (h * x)
			L.stan(q.m, K * CF(X, Yp, -G + 5 * c * e) * KAT(3 * a * e, 6 * a * e, rad(5 * sin(i * 1.7)) + 7 * a * e))
		end
	end
	local koniec = udzial(od - 0.02, od + 0.12, t) * (self.szer * h + 0.5)
	local zerwana = gladko(0, 0.12, t - PUSZCZA) -- kopnięcie zrywa nitkę, litery stoją dalej
	if zerwana < 1 then
		local pkt = {}
		for i = 0, 6 do
			local X = x0 - 0.3 + koniec * i / 6
			pkt[i + 1] = K * V3(X, y0 + (X - x0) * skos + 0.03 * sin(i * 2 + t * 80), -G - 0.25)
		end
		self.nic:linia(pkt, 0, 1 - zerwana, 0.13 * h)
	end
end

---------------------------------------------------------------- jedna chwila
function M:sila(t) return max(0.8 * gladko(PUSZCZA - 0.04, PUSZCZA, t) * (1 - gladko(PUSZCZA + 0.1, PUSZCZA + 0.6, t)), 0.5 * zryw(t), 0.7 * gladko(KON - 0.03, KON, t) * (1 - gladko(KON + 0.05, KON + 0.4, t)), if GOL then gladko(PCHA - 0.1, PCHA, t) * (1 - gladko(TE, TE + 0.8, t)) else 0) end
function M:ustaw(t, r)
	local kot, brat = self.sc.kot, self.brat
	local wWalce = t > Plan.SZARPIE and t < TNIE
	local jest = wWalce or t > Plan.FINAL_OD and t < Plan.DO -- wcześniej brata nie ma wcale: zjawia się dopiero w ciemności
	local wMroku = t > Plan.OCZY - 0.1 and t <= Plan.SZARPIE -- w ciemności widać tylko oczy
	brat:pokaz(jest, brat.w.at) -- przed `ustaw`: rusza się tylko ta skóra, którą widać, więc inaczej pierwsza klatka pokazałaby go w starym miejscu
	if jest or wMroku then brat:ustaw(t) else brat:_mina("brak", nil, false) end
	self.cien.Transparency = if jest then 0.62 else 1
	if wMroku then -- same oczy, większe niż naprawdę, tuż przed ścianą
		brat:_mina(brat.oczyT, nil, false)
		local c = brat.cs[brat.oczyT]
		if c then
			local x = 2.5 * sprezyscie(udzial(Plan.OCZY, Plan.OCZY + 0.16, t))
			local m = if brat.w.at and c.t then c.t else c.m
			m.Size = c.b * (brat.k * max(0.05, x))
			local w = zPlanu(Plan.BRAT)
			m.CFrame = CFrame.lookAlong(L.P(brat.glowa.Position), (zPlanu(Plan.BRAT + MROK_PLAN) - w) * POZIOM) * CF(0, 0.87 * brat.k * (1 - x), 0.84 * brat.k * (x - 1)) -- od razu na boisku: dalej od strzelca układ sceny się rozciąga
		end
		self.duze = true
	elseif self.duze then
		self.duze = false
		for _, c in brat.cs do
			c.m.Size = c.b * brat.k
			if c.t then c.t.Size = c.m.Size end
		end
	end
	-- wyblakły szalik brata czerwienieje, gdy dojdzie do niego szew
	brat:barwaSzalika(WYBLAKLY:Lerp(CZERW, gladko(2.20, 2.62, t)))
	if jest then
		brat:_widac("Szal", t < PUSZCZA + 0.05 or t > Plan.FINAL_OD) -- w locie zasłaniają go koty z nici
		local q
		for _, c in brat.cz do if c.k == "LowerTorso" then q = c.m.Position end end
		local g = 3.7 / (1 + 0.12 * max(0, q.Y - 1.5))
		self.cien.Size, self.cien.CFrame = V3(0.04, g, g), CF(q.X, 0.068, q.Z) * KAT(0, 0, pi / 2)
	end
	local b = L.P(r.p)
	local kam = L.gdzieKamera()
	self.kam = kam
	local ek = workspace.CurrentCamera -- prawdziwa kamera: zbliżenie oczu, litery i kreski pędu stoją względem ekranu
	local tg = tan(rad(ek.FieldOfView / 2))
	local pol = tg * ek.ViewportSize.X / max(1, ek.ViewportSize.Y)
	local K = CF(b) * L.obrot(r.p) * CF(-r.p) * r.kcf
	self.K, self.tg, self.pol, self.uk = K, tg, pol, r.uk
	self.doKam = CFrame.lookAlong(ZERO, -((kam - (if t < 3.0 then zPlanu(Plan.KOTEK) else b)) * V3(1, 0.4, 1)).Unit) -- +Z patrzy w kamerę
	local prawoK = self.doKam.RightVector
	local final = t > Plan.FINAL_OD and t < Plan.DO
	local function lapy(k)
		if final then return k.lapy end
		return { L.P(k.lapy[1]), L.P(k.lapy[2]) }
	end
	local lk = lapy(kot)
	local lb = if jest then lapy(brat) else { zPlanu(Plan.BRAT + V3(0.3, 2.6, 1.1)), zPlanu(Plan.BRAT + V3(-0.3, 2.6, 1.1)) }
	self.konce = nil
	WASKO = wasko(pol)
	_, _, OBROT = stopklatka(pol)
	ODRZUT = PK * POZIOM - BOK * (10.4 - 2.4 * WASKO) + WIDOK * 1.8 -- (obrona) z lewej, trochę za piłką
	KLEBEK = ODRZUT + BOK * 2.0 + Y * 4.0
	self:_mrok(t)
	self:_ksiezyc(t)
	self:_kulisa(t, K, tg, pol)
	self.oczy:ustaw(t, K, tg, pol)
	self.iskry = {}
	local gb = self.glowaBr
	self.nic.omija = if gb then gb.CFrame * (V3(0, 0.40, -0.42) * Kot.SKALA) else nil -- środek między szyją a pyszczkiem
	self.sciegi.omija = self.nic.omija
	self.nic:zacznij()
	local pkt = self:_szalik(t, lk, lb)
	if pkt then self.szal:skoncz() else self.szal:schowaj() end
	if pkt and t > 2.02 and t < 2.7 then -- szew: iskry biegną po szaliku do brata
		for i = 1, 5 do
			local u = udzial(2.02, 2.62, t) * 1.25 - 0.06 * i
			if u > 0 and u < 1 then
				local j = u * N + 1
				self:_iskra(pkt[j // 1]:Lerp(pkt[min(N + 1, j // 1 + 1)], j % 1) + Y * 0.12, 0.44 - 0.05 * i, min(4, i))
			end
		end
	end
	self:_krag(t)
	L.naBoisku(function()
		self:_bestie(t, b)
		self:_smuga(t, b)
		self:_kokarda(t)
	end)
	self:_nawija(t)
	self:_paczka(t)
	self:_motek(t)
	self:_thread(t, K, tg, pol)
	self.nic:skoncz()
	self:_ped(t, K, tg, pol)
	self.lampa.Brightness = if t < TNIE then 0.9 * gladko(PUSZCZA - 0.02, PUSZCZA + 0.06, t) else 0
	if t < TNIE then self.lampaZ.WorldPosition = b + KIER * 5 - PRAWO * 1.5 + Y * 5 end
	self:_sciegi(t)
	self:_wloczki(t)
	-- piłka zgniata się na łapach
	local zg = gladko(KOP - 0.02, KOP + 0.02, t) * (1 - gladko(PUSZCZA, PUSZCZA + 0.08, t)) + 0.55 * gladko(KON - 0.01, KON + 0.02, t) * (1 - gladko(KON + 0.05, KON + 0.20, t))
	if zg > 0.02 and self.sc.pilka then
		local m = self.sc.pilka.m
		m.Size = m.Size * V3(1 + 0.26 * zg, 1 + 0.26 * zg, 1 - 0.46 * zg)
		m.CFrame = CFrame.lookAlong(m.Position, KIER)
	end
	L.naBoisku(function()
		self.roj:zacznij()
		for _, w in self.iskry do
			self.roj:grupa(w[1], w[4])
			self.roj:kostka(w[1], w[2], w[3])
		end
		self.roj:skoncz()
	end)
	self:_red(t, zPlanu(Plan.KOTEK) - prawoK * mix(0.9, 2.2, gladko(0.50, 1.05, t)) + Y * 7.6, 1.8, K, pol) -- kamera obraca się na oczy w ciemności, więc napis odsuwa się od brzegu ekranu
end
return M
