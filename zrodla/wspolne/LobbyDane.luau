-- Świat w liczbach: jeden korytarz między ścianami. Wszystko w układzie lobby: rząd sześciu zagród (+Z) → plac → łąka → pustynia → candy → ocean → wulkan → kosmos → lodowiec → miasto → olimp → widmo → smocza (coraz dalej w −Z).
-- Boisko każdego pasa ma ten sam układ osi, tylko przesunięty: punkt boiska = punkt lobby − V3(0, 0, Z[nr]). Posadzka wszędzie na y = 0.
-- Gdzie świat stoi naprawdę, wie u klienta Swiat.luau (Swiat.lobby(), Swiat.pas(nr)); CF to tylko miejsce na start (używa go serwer).
-- Każdy CFrame stoi na ziemi i patrzy (−Z) tam, gdzie przód: sprzedawca na gracza, zagroda na plac.
local B = require(script.Parent.BoiskoDane)
local V3, CF, KAT, PI = Vector3.new, CFrame.new, CFrame.Angles, math.pi
local floor, sqrt, abs, sin, cos, min, max = math.floor, math.sqrt, math.abs, math.sin, math.cos, math.min, math.max
local D = {}

---------------------------------------------------------------- pasy
-- w układzie boiska: pas zajmuje z od OD (wejście) do DO (tu zaczyna się następny)
D.OD, D.DO = B.TYL + 14, -54
D.KROK = D.OD - D.DO -- od początku pasa do początku następnego
D.WEJSCIE_NA_PASY = -44 -- tu kończy się plac (układ lobby)
D.Z = {} -- łąka, pustynia, candy, ocean, wulkan, kosmos, lodowiec, miasto, olimp, widmo, smocza (kolejność jak Katalog.STREFY)
for i = 1, 11 do D.Z[i] = D.WEJSCIE_NA_PASY - D.OD - D.KROK * (i - 1) end
D.CF = B.CF * CF(0, 0, -D.Z[1])
D.HX = 73 -- wewnętrzna strona ścian: |x|
D.DZIEDZINIEC = { z = -4, x = 115 } -- plac jest szerszy: od tego z ściany stoją przy |x| = 115, żeby zmieściło się sześć zagród, a za kotkiem przy skrajnej była kamera (x + 1 dzieli się przez 4: tak leżą płytki w Lobby)
-- w układzie boiska:
local PX = B.SZER + 1.6
D.PLOT = { x = PX, z0 = -35.1, z1 = B.TYL + 1.4, wejscie = { 17, PX - 4, PX - 4, PX - 4, PX - 4, PX - 4, PX - 4, PX - 4, PX - 4, PX - 4, PX - 4 } } -- linie płotu wokół murawy; wejscie: połowa szerokiej przerwy z tyłu (dalej mieszczą się w niej obie ścieżki spod łuków)
D.PRZEJSCIE = { x = B.SZER_BRAMKI + 13, szer = 10, luk = -53.5, noga = 6.7 } -- przerwy po obu stronach bramki i łuki nad nimi; noga: jak daleko od środka łuku stoją jego nogi (4 × 4)
D.PODWORKO = { x = B.SZER_BRAMKI + 3.5, z = -51.6 } -- puste miejsce za bramką dla obron skilli: |x| i dokąd sięga
D.KONIEC = -80 -- ściana za ostatnim pasem
D.TYL = 132 -- ściana za zagrodami (układ lobby); dzieli się przez 4, bo tak leżą płytki w Lobby

---------------------------------------------------------------- plac
D.START = V3(0, 0, 6)
D.KAT = 0 -- na starcie kotek patrzy w −Z, na pasy
D.KAMERA = { V3(0, 12, 30), V3(0, 4.2, 6), 50 } -- podpowiedź na start: skąd, na co, FOV
D.PLAC = { x0 = -64, x1 = 64, z0 = -20, z1 = 34 } -- wolne miejsce na trening: bez kolizji, wszystko płaskie
D.GRANICE = { x0 = 3 - D.DZIEDZINIEC.x, x1 = D.DZIEDZINIEC.x - 3, z0 = D.Z[#D.Z] + D.PLOT.z0, z1 = D.TYL - 4 } -- dokąd w ogóle dojdzie kotek

local function przod(cf, d) return (cf * CF(0, 0, -d)).Position end

---------------------------------------------------------------- sklepy: budynek 20 × 12, lada z przodu, krąg wejścia przed ladą; środek placu zostaje wolny
-- Bramki i notatniki stoją symetrycznie po obu stronach drogi na łąkę. Bliżej ścian szyld GOALS wchodzi pod monety w lewym górnym rogu ekranu (Hud.luau): z kamery startowej
-- ma zaczynać się na prawo od nich, a sklep ma się kończyć przed drogą (|x| = 14).
D.SKLEPY = {}
for id, w in { buty = { -60.2, -30.5, PI + 0.34 }, bramki = { -26, -37, PI + 0.2 }, notatniki = { 26, -37, PI - 0.2 } } do
	local cf = CF(w[1], 0, w[2]) * KAT(0, w[3], 0)
	D.SKLEPY[id] = {
		cf = cf, szer = 20, gl = 12, -- budynek
		p = przod(cf, 11.5), r = 3.4, -- krąg wejścia
		kasa = cf * CF(0, 0.65, -2.4), -- sprzedawca stoi za ladą; jego głowa jest ok. 5 studów wyżej
	}
end
D.PRZESWIT = { x = 15, z = -37 } -- między sklepami przy drodze: tylko tędy widać z placu, co jest na łące
D.POMNIK = CF(59.5, 0, -30.5) * KAT(0, PI - 0.34, 0) -- złoty kotek z piłką, na czwartym miejscu

---------------------------------------------------------------- klomby: po jednym z lewej i z prawej strony boiska, w przerwie między bramami dwóch skrajnych zagród: kamienny krąg z kwiatami, przed nim i za nim ławka. Nic wyższego od kotka: drzewa zasłaniały stąd skrajne zagrody (Paweł, 25.12.2026)
D.KLOMBY = {}
for i, x in { -1, 1 } do
	local cf = CF(x * 78, 0, 22) * KAT(0, x * PI / 2, 0) -- przód (−Z) na środek placu
	D.KLOMBY[i] = { cf = cf, r = 6, bruk = 12, lawki = { cf * CF(-9.5, 0, 0) * KAT(0, -PI / 2, 0), cf * CF(9.5, 0, 0) * KAT(0, PI / 2, 0) } } -- lawki: tyłem do kwiatów
end

---------------------------------------------------------------- zagrody: cf to środek podłoża, −Z to wejście (na plac)
D.ZAGRODY = {}
D.WEJSCIE = 10 -- szerokość wejścia do zagrody
D.OZDOBY = { legowisko = { x = -10.5, sz = 7 }, miska = { x = -2, sz = 3 }, drapak = { x = 4.5, sz = 4 }, pilka = { x = 11.5, sz = 3 } } -- przy tylnym płotku: środek i szerokość; stoją w pasie 1–5 studów od końca zagrody
D.PRZED = 58 -- przód zagród (z): między linią boiska a bramami biegnie jeszcze deptak
D.DEPTAK = { z0 = 44, z1 = 54 } -- droga z kostki wzdłuż wszystkich bram; stoją przy niej tabliczki i kręgi E
for i = 1, 6 do -- 34 × 68 studów co 38: zwykłe zestawy zwierzaków chodzą tu w pełnej wielkości, a w tłoku maleją najpierw olbrzymy (liczy to Zwierzaki/Zagroda.luau); brzegi na parzystych studach, bo tak leżą płytki placu
	local szer, gl = 34, 68
	local cf = CF(38 * (i - 3.5), 0, D.PRZED + gl / 2)
	D.ZAGRODY[i] = {
		cf = cf, szer = szer, gl = gl, -- szer wzdłuż wejścia, gl w głąb
		tabliczka = cf * CF(0, 0, -gl / 2), -- szyld nad wejściem
		wejscie = przod(cf, gl / 2 + 5), -- przed bramą: tu prowadzi strzałka „zobacz swoje zwierzaki”
		licznik = cf * CF(-13.5, 0, -gl / 2 - 2.5), -- tabliczka „PETS 7/12” obok bramy, z prawej strony dla patrzącego: nie zasłania ani wejścia, ani pasa widocznego między słupami
		ulepsz = { p = (cf * CF(-7.6, 0, -gl / 2 - 7.5)).Position, r = 3 }, -- tu właściciel wciska E: krąg między tabliczką a wejściem; stojąc w nim, kotek nie zasłania napisu
	}
end

---------------------------------------------------------------- kolizje: { x, z, r } to koło, { x, z, sx, sz, kat } to prostokąt o pełnych bokach sx, sz obrócony jak CFrame.Angles(0, kat, 0)
D.KOLIZJE = {}
local function kolo(x, z, r) table.insert(D.KOLIZJE, { x = x, z = z, r = r }) end
local function prost(cf, sx, sz)
	local l = cf.LookVector
	table.insert(D.KOLIZJE, { x = cf.X, z = cf.Z, sx = sx, sz = sz, kat = math.atan2(-l.X, -l.Z) })
end
local function pole(x0, x1, z0, z1) prost(CF((x0 + x1) / 2, 0, (z0 + z1) / 2), x1 - x0, z1 - z0) end
for _, s in D.SKLEPY do prost(s.cf, s.szer, s.gl + 1.6) end
kolo(D.POMNIK.X, D.POMNIK.Z, 6.6)
for _, k in D.KLOMBY do
	kolo(k.cf.X, k.cf.Z, k.r + 0.4)
	for _, l in k.lawki do prost(l, 6, 2.2) end
end
for _, z in D.ZAGRODY do
	local s, g = z.szer / 2, z.gl / 2
	prost(z.cf * CF(0, 0, g), z.szer + 1, 1.2)
	for _, x in { -1, 1 } do
		prost(z.cf * CF(x * s, 0, 0), 1.2, z.gl + 1)
		prost(z.cf * CF(x * (s + D.WEJSCIE / 2) / 2, 0, -g), s - D.WEJSCIE / 2, 1.2)
	end
	prost(z.cf * CF(0, 0, -g), D.WEJSCIE, 1.2)
	z.kolFurtki = D.KOLIZJE[#D.KOLIZJE] -- furtka w wejściu: do swojej zagrody właściciel wchodzi, bo Lobby:moje ustawia jej kolFurtki.nie = true
	for _, o in D.OZDOBY do prost(z.cf * CF(o.x, 0, g - 2.8), o.sz, 3.6) end
	prost(z.licznik, 9, 1.2)
	z.kolLicznika = D.KOLIZJE[#D.KOLIZJE] -- wolna zagroda nie ma tabliczki: Lobby ustawia wtedy kolLicznika.nie = true
end
for i = 1, #D.ZAGRODY - 1 do -- między zagrodami latarnie i krzewy
	local a, b = D.ZAGRODY[i], D.ZAGRODY[i + 1]
	pole(a.cf.X + a.szer / 2, b.cf.X - b.szer / 2, a.cf.Z - a.gl / 2, D.TYL)
end
for _, x in { -1, 1 } do
	local function bok(x0, x1, z0, z1) pole(min(x * x0, x * x1), max(x * x0, x * x1), z0, z1) end
	bok(36.5, 90, -66, -36) -- zieleń obok sklepów i za nimi: na łąkę wchodzi się tylko środkiem
	bok(17.6, 40, -66, -43.5)
	bok(69, 90, -40, -18)
	bok(70, D.DZIEDZINIEC.x + 9, -50, D.DZIEDZINIEC.z + 2.6) -- ściany węższej części placu i to, co przy nich rośnie; róg dziedzińca
	bok(D.GRANICE.x1, D.DZIEDZINIEC.x + 9, D.DZIEDZINIEC.z, D.TYL)
	local P, J, G = D.PLOT, D.PRZEJSCIE, D.PODWORKO
	for nr, z in D.Z do
		local ost = nr == #D.Z
		bok(P.wejscie[nr], P.x + 6, z + P.z1 - 0.45, z + P.z1 + 0.45) -- płot z tyłu murawy
		if ost then
			bok(0, P.x + 6, z - 60, z + P.z0 + 0.45) -- za ostatnim pasem nie ma już nic
		else
			bok(G.x - 0.5, J.x - J.szer / 2, z + P.z0 - 0.45, z + P.z0 + 0.45) -- płot przy linii bramki, po obu stronach przejścia
			bok(J.x + J.szer / 2, P.x + 6, z + P.z0 - 0.45, z + P.z0 + 0.45)
			bok(J.x - J.noga - 2, J.x - J.noga + 2, z + J.luk - 2.2, z + J.luk + 2.2) -- nogi łuku
			bok(J.x + J.noga - 2, P.x + 6, z + J.luk - 2.2, z + J.luk + 2.2)
		end
	end
end
for nr, z in D.Z do
	pole(-B.SZER_BRAMKI - 2.2, B.SZER_BRAMKI + 2.2, z - 37, z - 29) -- bramka razem z miejscem bramkarza
	if nr < #D.Z then pole(-D.PODWORKO.x - 0.5, D.PODWORKO.x + 0.5, z + D.DO - 1.5, z + D.PLOT.z0) end -- podwórko za bramką
end
for nr, l in { -- rzeczy krain, które stoją przy samym płocie w przejściu obok bramki (układ boiska): { |x|, z, bok x, bok z } albo { |x|, z, promień }
	[8] = { { 30.5, -38.6, 1.2, 6 }, { 30.5, -49, 1.2, 6 } }, -- miasto: świecące pachołki
	[10] = { { 31.4, -47.6, 1.8 } }, -- widmo: małe dynie
} do
	for _, q in l do for _, x in { -1, 1 } do
		if q[4] then prost(CF(x * q[1], 0, D.Z[nr] + q[2]), q[3], q[4]) else kolo(x * q[1], D.Z[nr] + q[2], q[3]) end
	end end
end

-- kolizje w kubełkach wzdłuż z: jedno zapytanie patrzy tylko na to, co jest blisko
local KUBEL, ZAPAS = 14, 6 -- ZAPAS: największy promień, o jaki wolno pytać
local kubelki = {}
for _, k in D.KOLIZJE do
	local h = k.r
	if not h then
		k.s, k.c = sin(k.kat), cos(k.kat)
		h = abs(k.s) * k.sx / 2 + abs(k.c) * k.sz / 2
	end
	for i = floor((k.z - h - ZAPAS) / KUBEL), floor((k.z + h + ZAPAS) / KUBEL) do
		kubelki[i] = kubelki[i] or {}
		table.insert(kubelki[i], k)
	end
end
local PUSTY = {}
local G = D.GRANICE
local WASKO = D.Z[1] + D.OD -- od tego miejsca w −Z korytarz jest tak szeroki jak płot boiska
-- wypycha kotka (koło o promieniu r ≤ 6) z kolizji całego świata i pilnuje granic; p w układzie lobby
function D.wypchnij(p, r)
	local x, z = p.X, p.Z
	for _ = 1, 3 do
		local x0, z0 = x, z
		for _, k in kubelki[floor(z / KUBEL)] or PUSTY do
			if k.nie then continue end
			local dx, dz = x - k.x, z - k.z
			if k.r then
				local d, m = sqrt(dx * dx + dz * dz), k.r + r
				if d < m then
					if d < 1e-3 then dx, dz, d = 0, 1, 1 end
					x, z = k.x + dx / d * m, k.z + dz / d * m
				end
			else
				local s, c = k.s, k.c
				local u, w = dx * c - dz * s, dx * s + dz * c -- układ prostokąta
				local hu, hw = k.sx / 2, k.sz / 2
				local eu, ew = u - min(max(u, -hu), hu), w - min(max(w, -hw), hw)
				local d2 = eu * eu + ew * ew
				if d2 < r * r then
					if d2 > 1e-6 then
						local q = r / sqrt(d2) - 1
						u, w = u + eu * q, w + ew * q
					elseif hu - abs(u) < hw - abs(w) then -- środek kotka w bryle: najkrótszą drogą na zewnątrz
						u = (if u < 0 then -1 else 1) * (hu + r)
					else
						w = (if w < 0 then -1 else 1) * (hw + r)
					end
					x, z = k.x + u * c + w * s, k.z - u * s + w * c
				end
			end
		end
		local gx = (if z < WASKO then D.PLOT.x - 0.4 else G.x1) - r
		x, z = min(max(x, -gx), gx), min(max(z, G.z0 + r), G.z1 - r)
		if abs(x - x0) + abs(z - z0) < 1e-4 then break end
	end
	return V3(x, p.Y, z)
end
return D
