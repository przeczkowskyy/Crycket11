-- Otwieranie notatnika: zeszyt budzi się pod pachą, z obrotem wskakuje w łapki, szarpie się i strzela okładką, a potem idą trzy akty
-- (literki, żarówki i baner skilla rysuje Interfejs/Ksiega.luau):
--   1 NAPIĘCIE  kartki lecą coraz szybciej i każda zmienia światło na następną rzadkość; gdy serwer odpowie, bęben zwalnia i staje na prawdziwej
--   2 STRZAŁ    kamera najeżdża i zamiera, kotek się kuli, książka się zamyka i wybucha światłem; odrzut kamery pokazuje kotka
--   3 FINAŁ     „1 in N” jest pełne: kotek unosi zeszyt nad głowę, od epickich podskakuje i idzie drugi wybuch
-- Wszystko jest funkcją czasu sceny `n.e` (sekundy od pierwszego `ustaw`); miejsca liczą się w układzie kotka, więc może stać gdziekolwiek i patrzeć w dowolną stronę.
--   n = Notatnik.graj({ m = model z Rzeczy.notatnik })        -- kamera rusza z miejsca, w którym jest teraz
--   pozy = n:ustaw(t, dt, cf)   → pola dla Postac:ustaw (czyta, niesie, lapy, glowa, skok, radosc, smutek, kuca, sklon); cf: kotek w świecie, bez skoku
--   n:rysuj(R)                  → po Postac:ustaw; ustawia książkę i światło
--   n:wynik(w)                  → odpowiedź serwera { skill, rzadkosc, szansa, nowy }; od tej chwili n.os ma wszystkie dalsze chwile (w czasie n.e)
--   n:przyspiesz()              → gracz dotknął ekranu: reszta biegnie szybciej, aż stanie baner
--   cf, fov = n:kamera(); n:skad() → środek stron w świecie; n:zamknij(), potem n.koniec = true i n:usun()
--   dla Ksiegi: n.kartka (która ruszyła), n:strona(i) i n:barwaKartki(i), n:stopien() (szczebel wspinaczki 0–5), n.cisza 0–1, n.os (chwile), Notatnik.POCZATEK
--   kat = Notatnik.kierunek(p, kat, wolne) → najbliższy obrót kotka, przy którym jest miejsce na książkę i kamerę
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local L = require(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Klocki"))
local Cegielki = require(game:GetService("ReplicatedStorage"):WaitForChild("Pojedynek"):WaitForChild("Wspolne"):WaitForChild("Cegielki"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Lighting = game:GetService("Lighting")
local gladko, mix, los = L.gladko, L.mix, L.los
local V3, CF, KAT, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local sin, cos, rad, pi, max, min, exp, abs = math.sin, math.cos, math.rad, math.pi, math.max, math.min, math.exp, math.abs
local N = {}
N.__index = N

---------------------------------------------------------------- oś czasu (sekundy)
local LAPY = { 0.14, 0.54 } -- łapki idą przed siebie
local SKOK = { 0.20, 0.66 } -- zeszyt, który od początku drży pod pachą, przeskakuje z obrotem w łapki
local OTW = { 0.84, 1.00 } -- wcześniej okładka się szarpie, teraz strzela i lekko odbija
local BUCH = OTW[1] + 0.05 -- z otwartych stron sypie się światło i pierwsze literki
N.POCZATEK = { budzi = 0.03, skok = SKOK[1], lapie = SKOK[2], otwiera = OTW[1] } -- chwile dla dźwięku
N.BUCH = BUCH
-- Bęben: każda kartka przynosi następną barwę rzadkości (szara, zielona, niebieska, fioletowa, złota i od nowa). Najpierw lecą coraz szybciej.
-- Po odpowiedzi serwera wracają do szarej i wspinają się coraz wolniej: common staje od razu, legenda przechodzi przez wszystkie pięć stopni.
local KIEDY, TRWA = { 1.10, 1.38, 1.60, 1.78, 1.93 }, { 0.46, 0.42, 0.38, 0.34, 0.32 }
local DALEJ, DTRWA = 0.15, 0.30 -- szósta i każda następna, dopóki nie ma odpowiedzi
local SIEGA = 0.24 -- tyle przed pierwszą kartką łapka puszcza okładkę
local WSPIN, WTRWA = { 0.17, 0.21, 0.29, 0.46 }, { 0.32, 0.36, 0.43, 0.54 } -- stopnie od zielonej do złotej
local OKRAZENIE = 5 -- tyle jest rzadkości
local ZMIANA = 0.45 -- w tej części ruchu kartki zmienia się światło
local PUSC = 0.68 -- w tej części ruchu łapka puszcza kartkę
local SZYBCIEJ = 4 -- tyle razy szybciej po dotknięciu ekranu
local function odS(i) return KIEDY[i] or KIEDY[5] + (i - 5) * DALEJ end

---------------------------------------------------------------- miejsca w układzie kotka (−Z przed nim, stopy w zerze)
local PION = rad(54) -- jak bardzo strony patrzą w górę
local NORM, WGORE = V3(0, sin(PION), cos(PION)), V3(0, cos(PION), -sin(PION)) -- normalna stron i kierunek „w górę strony”
local KSIAZKA = V3(0, 4.20, -3.66)
local DLON_X, DLON_V, DLON_GR = 1.72, -0.42, 0.345 -- gdzie pod okładką leży dłoń; połowa jej grubości
local CZYTA = { V3(0.95, 10.15, 0.48), V3(0.04, 4.0, -3.32), 46 } -- kamera nad ramieniem: miejsce, na co patrzy, kąt
local BLISKO = 5.5 -- o tyle stopni zwęża się kąt, gdy rośnie napięcie
local ZBLIZ = 0.26 -- o taką część drogi do książki podjeżdża kamera w ciszy
local BANER = { V3(1.4, 13.4, 5.8), V3(0, 6.5, -3.6), 48 } -- dalej i wyżej: nad książką jest miejsce na baner, a pod nim widać uszy i łapki kotka
local WYJSCIE = { V3(0.4, 11.6, 11.5), V3(0, 4.6, -1.4) } -- przy zamykaniu kamera cofa się w stronę zwykłej, za kotkiem
local DLON_SR = 0.304 -- kość dłoni jest w nadgarstku, środek dłoni tyle dalej
local PRZELOT = V3(-3.8, 6.4, -3.0) -- tędy zeszyt leci spod pachy w łapki
local BLYSK, BIEL = RGB(255, 244, 214), Color3.new(1, 1, 1)
local NOC, MROK = RGB(204, 194, 242), RGB(52, 34, 96) -- odcień przygaszonego świata i zgaszonych stron
-- światło jest z kostek: iskry z ogonkiem, snopy z grzbietu, kwadratowy pierścień dookoła stron i jedna kostka ciszy
local ISKIER, SNOPOW, W_SNOPIE, W_PIERSCIENIU = 20, 5, 4, 20
local OD_SNOPOW = 2 * ISKIER
local OD_PIERSCIENIA = OD_SNOPOW + SNOPOW * W_SNOPIE
local PUNKT = OD_PIERSCIENIA + W_PIERSCIENIU + 1
local DALEKO = CF(0, 4000, 0) -- tu czekają niewidoczne kostki

---------------------------------------------------------------- barwy: przy szybkich kartkach zmienia się odcień, a jasność zostaje ta sama, więc nic nie miga
local function jasnosc(c)
	local function l(x) return if x <= 0.04045 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4 end
	return 0.2126 * l(c.R) + 0.7152 * l(c.G) + 0.0722 * l(c.B)
end
local BARWY, BLADE = {}, {}
for _, r in Katalog.RZADKOSCI do
	BARWY[r.nr] = r.kolor
	local a, b = 0, 1
	for _ = 1, 12 do
		local x = (a + b) / 2
		if jasnosc(r.kolor:Lerp(BIEL, x)) < 0.61 then a = x else b = x end
	end
	BLADE[r.nr] = r.kolor:Lerp(BIEL, b)
end

function N.graj(o)
	local s = setmetatable({ m = o.m, e = 0, tempo = 1, kartka = 0, cisza = 0, nap = 0, koniec = false }, N)
	local function niewidoczna(nazwa)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = nazwa, true, false, false, false, 1, V3(1, 1, 1)
		return p
	end
	local dom = niewidoczna("Notatnik")
	dom.CFrame = CFrame.identity
	s.dom = dom
	s.kostki, s.cfy, s.boki = {}, {}, {}
	for i = 1, PUNKT do
		local k = niewidoczna("Kostka")
		k.Transparency, k.CastShadow, k.Material, k.Color = 0, false, Enum.Material.Neon, BLYSK
		k.CFrame, k.Parent = DALEKO, dom
		s.kostki[i], s.cfy[i], s.boki[i] = k, DALEKO, 1
	end
	-- lampa barwi łapki i pyszczek, a świat dookoła lekko przygasa
	s.latarnia, s.lampa = niewidoczna("Latarnia"), Instance.new("PointLight")
	s.lampa.Range, s.lampa.Brightness, s.lampa.Shadows, s.lampa.Parent = 13, 0, false, s.latarnia
	s.latarnia.Parent = dom
	s.cc = Instance.new("ColorCorrectionEffect")
	s.cc.Name, s.cc.Enabled, s.cc.Parent = "SwiatloNotatnika", false, Lighting
	dom.Parent = workspace
	return s
end

---------------------------------------------------------------- kartki
function N:_od(i) -- kiedy rusza i-ta kartka
	local K = self.K
	if not K or i <= K then return odS(i) end
	local x = odS(K)
	for j = 1, i - K do x += WSPIN[min(j, #WSPIN)] end
	return x
end
function N:_dl(i) -- jak długo leci
	local K = self.K
	return if K and i > K then WTRWA[min(i - K, #WTRWA)] else TRWA[i] or DTRWA
end
function N:strona(i) return self:_od(i) + ZMIANA * self:_dl(i) end -- kiedy i-ta kartka zmienia światło
function N:nrKartki(i) return (i - 1) % OKRAZENIE + 1 end -- która to rzadkość
function N:barwaKartki(i) return BARWY[(i - 1) % OKRAZENIE + 1] end
function N:swieci() -- która kartka teraz świeci
	local i = self.kartka
	return if i > 0 and self.e < self:strona(i) then i - 1 else i
end
function N:stopien() -- na którym szczeblu od szarego (1) do złotego (5) jest wspinaczka; 0, dopóki kartki lecą na oślep
	return if self.K then math.clamp(self:swieci() - self.K + 1, 0, OKRAZENIE) else 0
end
function N:_kartki(e) -- → jak daleko jest każda z trzech luźnych kartek i która leży wyżej; numer ostatnio ruszonej
	local ost = self.ost or math.huge
	local ile = self.kartka
	while ile < ost and e >= self:_od(ile + 1) do ile += 1 end
	self.kartka = ile
	local u, w = {}, {}
	for j = 1, 3 do
		local i = ile - (ile - j) % 3 -- ostatni ruch tej kartki
		if i < 1 then
			u[j], w[j] = 0, 4 - j
		elseif i == ile - 2 and ile < ost and e >= self:_od(ile) + self:_dl(ile) then -- przykryta po lewej: wraca niezauważona na prawą
			u[j], w[j] = 0, 1
		else
			u[j], w[j] = math.clamp((e - self:_od(i)) / self:_dl(i), 0, 1), 3 - (ile - i)
		end
	end
	return u, w, ile
end
function N:_swiatlo() -- → barwa, jak mocno barwi strony (0–1), puls po ostatniej zmianie (1 → 0)
	local e, i = self.e, self:swieci()
	if i < 1 then return BLYSK, 0, 0 end
	local K = self.K or math.huge
	local function barwa(j)
		if j < 1 then return BLYSK end
		local nr = self:nrKartki(j)
		return BLADE[nr]:Lerp(BARWY[nr], if j > K or (j == K and self.ost == K) then 0.45 + 0.14 * (j - K) else 0) -- przy wolnych barwy są pełniejsze
	end
	local q = e - self:strona(i)
	local x = gladko(0, 0.09, q)
	local kol = barwa(i - 1):Lerp(barwa(i), x)
	if i == self.ost then kol = kol:Lerp(BARWY[self:nrKartki(i)], gladko(0, 0.22, q)) end
	if self.os then kol = kol:Lerp(BARWY[self.os.nr], gladko(1.2, 2.4, self.tempo)) end -- przyspieszony bęben nie miga: od razu świeci prawdziwą barwą
	local odstep = self:_od(i + 1) - self:_od(i)
	return kol, if i > K or i == self.ost then 0.85 else 0.95, exp(-8 * q) * x * min(1, odstep / 0.34)
end

---------------------------------------------------------------- jedna chwila
local function bezier(a, b, c, x) return a:Lerp(b, x):Lerp(b:Lerp(c, x), x) end
function N:ustaw(t, dt, cf)
	local m = self.m
	if not self.od then -- pierwsza klatka: skąd rusza książka i kamera
		self.od = t
		self.skala0 = m.sk
		self.start = if m.zawias then cf:Inverse() * m.zawias * CF(-m.SZER / 2 * m.sk, 0, 0) else CF(-1.6, 1.4, -0.4) -- środek zamkniętej
		local k = workspace.CurrentCamera -- punkty w świecie, bo kotek może się jeszcze obracać
		self.kam0 = { k.CFrame.Position, k.CFrame.Position + k.CFrame.LookVector * max(4, (k.CFrame.Position - cf * V3(0, 3, 0)).Magnitude), k.FieldOfView }
	end
	if self.t then -- własny zegar: po dotknięciu ekranu biegnie szybciej, aż ostatni znak siądzie na banerze
		local cel = if self.chce and self.os and self.e < self.os.SIADA - 0.1 then SZYBCIEJ else 1
		self.tempo += (cel - self.tempo) * (1 - exp(-(dt or 1 / 60) * 16))
		self.e += (t - self.t) * self.tempo
	end
	self.t, self.dt = t, dt
	local e = self.e
	self.cf = cf
	local zam = if self.zo then e - self.zo else -1 -- od zamknięcia
	local ozywa = self:_moc()

	-- książka: skok po łuku w łapki, lekkie ugięcie, potem oddech
	local x = gladko(SKOK[1], SKOK[2], e)
	local q = max(0, e - SKOK[2])
	local os_ = self.os
	self.nap = if e < OTW[2] then 0 else 1 - exp(-(e - OTW[2]) / 0.85) -- napięcie rośnie aż do wybuchu
	self.cisza = if os_ then gladko(os_.STAJE + 0.10, os_.WYBUCH - 0.09, e) else 0 -- ostatnie 0,09 s nic się nie rusza
	local wyb = if os_ then e - os_.WYBUCH else -1
	local cel = KSIAZKA + V3(0, 0.035 * sin(t * 2.1) - 0.46 * exp(-9 * q) * sin(16 * q), 0.02 * sin(t * 1.6))
	local ku, kw, ile = self:_kartki(e)
	local kolysz, trzes = 0, 0
	local rwie = if e < OTW[1] then gladko(SKOK[2] + 0.02, OTW[1], e) else 0 -- zamknięta szarpie się w łapkach
	trzes = rad(3.4) * rwie * sin(e * 52)
	local krok = 0 -- kopnięcie przy każdym szczeblu wspinaczki (1 → 0)
	if self.K and wyb < 0 and self:swieci() >= self.K then krok = exp(-9 * (e - self:strona(self:swieci()))) end
	self.krok = krok
	cel += NORM * 0.13 * krok * (1 - self.cisza)
	if ile > 0 and wyb < 0 then
		local cykl = (e - self:_od(ile)) / self:_dl(ile)
		if cykl < 1.3 then kolysz = rad(1.6) * sin(pi * math.clamp(cykl / 1.3, 0, 1)) end
		trzes = rad(1.7) * self.nap ^ 2 * (1 - self.cisza) * sin(e * 41) * (0.6 + 0.4 * sin(e * 27)) -- książka drży coraz mocniej, w ciszy zamiera
	end
	-- kotek: kuli uszy, gdy zeszyt się budzi i w ciszy; wybuch podrzuca go i odchyla; przy pełnej liczbie unosi zeszyt nad głowę i skacze
	local skok, kuca, sklon, radosc = 0, 0, 0, 0
	local strach = 0.9 * gladko(0, 0.05, e) * (1 - gladko(0.24, 0.55, e)) + 0.55 * rwie + 0.45 * krok
	kuca = 0.13 * gladko(0, 0.12, e) * (1 - gladko(0.18, 0.36, e)) + (if q > 0 then 0.24 * exp(-7 * q) * min(1, 14 * q) else 0)
	if os_ then
		if wyb < 0 then
			strach, kuca, sklon = max(strach, 0.9 * self.cisza), kuca + 0.26 * self.cisza, 6 * self.cisza
		else
			local s0 = 0.36 + 0.02 * ozywa
			if wyb < s0 then skok = (0.16 + 0.06 * ozywa) * sin(pi * wyb / s0) end
			strach, sklon = exp(-4 * wyb), mix(6, -15 * exp(-3.2 * wyb), min(1, 16 * wyb))
			kuca = 0.26 * exp(-18 * wyb) + (if wyb > s0 then 0.16 * exp(-9 * (wyb - s0)) * min(1, 16 * (wyb - s0)) else 0)
		end
		local w = e - os_.PELNA
		local SKOKI, S1 = ({ 0, 0, 1, 2, 3 })[ozywa], 0.38 -- ile podskoków i jak długi jest jeden
		kuca += (0.06 + 0.03 * ozywa) * gladko(-0.16, -0.03, w) * (1 - gladko(-0.03, 0.05, w)) -- przysiad tuż przed
		if w > 0 then
			local nr = w // S1
			if nr < SKOKI then skok += (0.10 + 0.09 * ozywa) * sin(pi * (w % S1) / S1) * (1 - 0.28 * nr) end
			local dlugo = 0.5 + 0.28 * ozywa
			local u = min(1, 1 - exp(-11 * w) * cos(13 * w)) * mix(1, 0.25, gladko(dlugo, dlugo + 0.6, w)) * (if zam > 0 then 1 - gladko(0, 0.2, zam) else 1)
			cel += V3(0, 0.18 + 0.16 * ozywa, 0.05 * ozywa) * u
			radosc = (0.30 + 0.14 * ozywa) * gladko(0, 0.2, w) * mix(1, 0.4, gladko(1.6, 3, w))
		end
	end
	cel += V3(0, skok, 0) - NORM * 0.22 * self.cisza * (if wyb < 0 then 1 else 0)
	if wyb > 0 then cel += NORM * (0.24 + 0.05 * ozywa) * exp(-7 * wyb) * sin(16 * wyb) end -- odrzut
	local strona = CFrame.fromMatrix(cel, WGORE:Cross(-NORM), WGORE, -NORM) * KAT(0, kolysz, 0.4 * kolysz + trzes) -- X w lewo od kotka, Y w górę strony, strony patrzą w −Z
	local qo = e - OTW[1]
	local otw = if qo > 0.5 then 1 elseif qo > 0 then 1 - exp(-20 * qo) * cos(20 * qo) else 0.11 * rwie * abs(sin(38 * qo))
	if wyb < 0 then otw *= 1 - 0.52 * self.cisza else otw *= 1 - 0.52 * exp(-26 * wyb) * cos(30 * wyb) * (if wyb < 0.4 then 1 else 0) end -- okładki składają się do środka i odskakują
	local sk = mix(self.skala0 or 1, 1, x)
	local srodek = strona
	if x < 1 then
		local bu = gladko(0, 0.06, e) * (1 - gladko(SKOK[1], SKOK[1] + 0.10, e)) -- drży pod pachą, coraz mocniej
		local od = self.start * CF(0.05 * bu * sin(e * 61), 0.06 * bu * sin(e * 47), 0) * KAT(0, 0, rad(7) * bu * sin(e * 55))
		local z = od:Lerp(strona, x) -- bokiem obok głowy, w łapki wpada z góry, po drodze robi pełny obrót
		srodek = (z.Rotation + bezier(od.Position, PRZELOT, cel, x)) * KAT(0, 0, 2 * pi * x)
	end
	if zam > 0 then
		otw *= 1 - gladko(0, 0.16, zam) -- klap, podskakuje, kręci się i znika
		sk = max(0.04, sk * (1 + 0.10 * sin(pi * math.clamp((zam - 0.10) / 0.16, 0, 1))) * (1 - gladko(0.24, 0.44, zam)))
		srodek = (srodek + V3(0, 1.0 * sin(0.5 * pi * gladko(0.12, 0.40, zam)), 0)) * KAT(0, 0, 3.6 * gladko(0.14, 0.46, zam))
	end
	self.zawias = cf * srodek * CF(m.SZER / 2 * sk * (1 - otw), 0, 0)
	self.otw, self.sk, self.strony, self.wyzej, self.gdzie = otw, sk, ku, kw, srodek.Position
	m:katy(otw)

	-- dłonie: pod okładkami, palcami w górę strony, lekko do środka
	local baza = strona * CF(m.SZER / 2 * (1 - otw), 0, 0)
	local function dlon(zaw, k, znak, xl, v, bok) -- zaw: grzbiet; k: kąt okładki; znak: 1 tylna (prawa), −1 przednia (lewa)
		local o = zaw * KAT(0, -k, 0)
		local n = o.ZVector * -znak
		local p = o * V3(-xl, v, znak * ((if znak > 0 then m.grubP else m.grub) + DLON_GR))
		local y = -o.YVector
		return CFrame.fromMatrix(p + y * DLON_SR, y:Cross(-n), y, -n) * KAT(0, 0, bok)
	end
	local prawa = dlon(baza, m.kp, 1, DLON_X, DLON_V, rad(9))
	local lewaZ = dlon(baza, m.kp, 1, 0.16, DLON_V, rad(-9)) -- pod zamkniętą książką
	local lewaO = dlon(strona, if os_ and zam <= 0 then m.kl else m.klO, -1, DLON_X, DLON_V, rad(-9)) -- pod otwartą lewą okładką
	local ol = min(1, otw)
	local lewa = lewaZ:Lerp(lewaO, if os_ and zam <= 0 then 1 else ol) - NORM * (if os_ and zam <= 0 then 0 else 0.22 * sin(pi * ol)) + V3(0, -1.3, 0) * sin(pi * gladko(0, 0.6, e) ^ 0.6) -- najpierw w dół, żeby zeszyt miał którędy wylecieć
	-- prawa łapka przy kartkach: chwyta brzeg od góry, przetacza się pod niego, puszcza za połową i wraca po następną
	local wzrok = 0.5
	local function przy(px, h, kat) -- miejsce dłoni nad stronami: px w prawo od grzbietu, h nad stroną; palce w stronę grzbietu, więc ręka sięga z boku
		local y = V3(-0.80, -0.60, 0)
		return strona * CF(-px, DLON_V - 0.25, -h) * KAT(0, kat, 0) * CFrame.fromMatrix(y * DLON_SR, V3(0, 0, 1), y)
	end
	local ostk = self.ost
	local function okres(i) return if i == ostk then self:_dl(i) * 0.72 else self:_od(i + 1) - self:_od(i) end -- jeden ruch łapki tam i z powrotem
	local function chwyt(i, c) -- c 0–1: część cyklu tej kartki; za PUSC łapka zostaje, a kartka leci dalej sama
		if c > PUSC - 0.15 then c = PUSC - 0.15 * exp((PUSC - 0.15 - c) / 0.15) end
		local b, k = m:brzeg(math.clamp(c * okres(i) / self:_dl(i), 0, 1))
		local a = mix(rad(90), rad(-55), gladko(0, 0.42, c))
		local kx, kh = cos(k), sin(k)
		return V3(-b.X, -b.Z, 0) + (V3(kx, kh, 0) * cos(a) + V3(-kh, kx, 0) * sin(a)) * 0.38, k
	end
	local CHW = chwyt(1, 0)
	local POD = V3(DLON_X, -(m.grubP + DLON_GR), 0)
	local lokiec = 0
	if e > KIEDY[1] - SIEGA and zam <= 0 then
		local p, kat = CHW, 0
		if ile == 0 then
			p = bezier(POD, V3(3.05, -0.05, 0), CHW, gladko(KIEDY[1] - SIEGA, KIEDY[1], e))
		else
			local ostatnia = ile == ostk
			local c = (e - self:_od(ile)) / okres(ile)
			local z, k = chwyt(ile, c)
			local w = (1 - gladko(0.55, 1, c)) * math.clamp(okres(ile) / 0.26, 0.45, 1) -- przy szybkich kartkach łapka tylko śmiga przy brzegu
			local wraca = CHW + V3(0, 0.45 * sin(pi * math.clamp((c - 0.5) / 0.5, 0, 1)) ^ 2, 0)
			if ostatnia then wraca = bezier(CHW + V3(0, 0.6, 0), V3(3.2, 0.1, 0), POD, gladko(PUSC, 2.7, c)) end
			p = wraca:Lerp(z, w)
			kat = 0.3 * k * w
		end
		wzrok = p.X
		-- na początku i na końcu łapka jest dokładnie tam, gdzie podpiera okładkę
		lokiec = if ile == 0 then gladko(KIEDY[1] - SIEGA, KIEDY[1] - 0.03, e) elseif ile == ostk then 1 - gladko(1.6, 2.7, (e - self:_od(ile)) / okres(ile)) else 1
		prawa = prawa:Lerp(przy(p.X, p.Y, kat), lokiec)
	end

	-- głowa: patrzy za łapką, a gdy lecą literki, podnosi wzrok
	local czy = gladko(LAPY[1], LAPY[2], e) * (if zam > 0 then 1 - gladko(0.12, 0.44, zam) else 1)
	local wgore = if os_ then gladko(os_.WYBUCH - 0.02, os_.WYBUCH + 0.5, e) else 0
	self.hx = (self.hx or 0.5) + (wzrok - (self.hx or 0.5)) * (1 - exp(-(dt or 1 / 60) * 9))
	local glowa = { mix(-15 - 7 * self.cisza, 3 + 4 * radosc, wgore) + 1.2 * sin(t * 1.9) + 5 * krok, -(self.hx - 0.4) * 8 * (1 - wgore) + 1.5 * sin(t * 0.9) * wgore }
	self.koniec = zam > 0.50
	strach *= 1 - radosc
	return { radosc = radosc, smutek = strach, kuca = kuca, sklon = sklon - 10 * strach, czyta = czy, niesie = 1 - gladko(0.17, 0.42, e), lapy = { Right = cf * prawa, Left = cf * lewa, lokiec = lokiec }, glowa = glowa, skok = skok, trzyma = 0 }
end
function N:_moc() return if self.w then Katalog.RZADKOSCI[self.w.rzadkosc].nr else 0 end

---------------------------------------------------------------- odpowiedź serwera: na którym zębie staje bęben i co kiedy się dzieje
function N:wynik(w)
	if self.w then return end
	local nr = Katalog.RZADKOSCI[w.rzadkosc].nr
	local K = OKRAZENIE + 1
	while odS(K) < self.e do K += OKRAZENIE end
	self.w, self.K, self.ost = w, K, K + nr - 1
	local o = { nr = nr }
	o.STAJE = self:strona(self.ost) -- prawdziwa barwa
	o.WYBUCH = o.STAJE + 0.26 + 0.05 * nr -- najazd kamery i cisza
	o.BANER = o.WYBUCH + 0.31 -- baner spada i uderza
	o.ZNAK_OD, o.ZNAK_CO, o.LOT = o.WYBUCH + 0.04, 0.15 + 0.01 * nr, 0.50 + 0.012 * nr -- cztery znaki nazwy
	o.SIADA = o.ZNAK_OD + 3 * o.ZNAK_CO + o.LOT
	o.NAZWA, o.SZANSA = o.SIADA + 0.08, o.SIADA + 0.24
	o.PELNA = o.SZANSA + 0.24 + 0.10 * nr -- liczba stoi
	o.NOWY, o.GUZIKI = o.PELNA + 0.08, o.PELNA + 0.18 + 0.02 * nr + ({ 0, 0, 0, 0.10, 0.22 })[nr] -- rzadki finał ma chwilę dla siebie
	self.os = o
	return o
end
function N:przyspiesz() self.chce = true end
function N:zamknij() if not self.zo then self.zo = self.e end end
function N:skad() return if self.zawias then (self.cf * CFrame.identity) * (KSIAZKA + NORM * 0.15) else self.m.srodek end

---------------------------------------------------------------- książka i światło
function N:rysuj()
	local m, e = self.m, self.e
	m:skaluj(self.sk)
	m:poloz(self.zawias, self.otw, self.strony, self.wyzej)
	local cf = self.cf
	local sr = cf * KSIAZKA
	local n, wg = cf:VectorToWorldSpace(NORM), cf:VectorToWorldSpace(WGORE)
	local prawo = cf.XVector
	local o, moc = self.os, self:_moc()
	local wyb = if o then e - o.WYBUCH else -1 -- od wybuchu
	local fin = if o and moc >= 4 then e - o.PELNA else -1 -- od epickich drugi wybuch razem z pełną liczbą
	local fm = if moc == 5 then 1 else 0.5 -- u epickich o połowę mniejszy
	local zam = if self.zo then e - self.zo else -1
	local ga = (if self.zo then 1 - gladko(0, 0.3, e - self.zo) else 1) * gladko(OTW[1], OTW[1] + 0.12, e)

	-- barwa: strony, lampa i kostki świecą tym samym światłem
	local kol, barwi, puls = self:_swiatlo()
	if wyb > 0 then barwi = mix(0.30 + 0.09 * moc, 0.85, exp(-3 * wyb)) end
	barwi *= ga
	local wolno = 1 - gladko(1.2, 2.4, self.tempo) -- przyspieszona scena przygasa i podjeżdża słabiej, żeby nic nie błyskało
	local gasnie = if wyb < 0 then (0.30 + 0.38 * wolno) * self.cisza else 0 -- w ciszy strony ciemnieją, zostaje tylko punkt światła na grzbiecie
	if kol ~= self.kolS or abs(barwi - (self.barwiS or -1)) > 0.01 or gasnie ~= self.gasnieS then
		self.kolS, self.barwiS, self.gasnieS = kol, barwi, gasnie
		local k, ok = BIEL:Lerp(kol, barwi):Lerp(MROK, gasnie), BIEL:Lerp(kol, 0.45 * barwi):Lerp(MROK, gasnie)
		for _, kart in m.kartki do for _, x in ipairs(kart) do Cegielki.barwa(x, k) end end -- strony mają obrazek, więc samo Color nic by nie zmieniło
		for _, c in m.okl do Cegielki.barwa(c.m, ok) end
		self.lampa.Color = kol
		local tony = { kol:Lerp(BLYSK, 0.65), kol:Lerp(BLYSK, 0.28), kol }
		for j, x in self.kostki do x.Color = if j == PUNKT then BLYSK else tony[j % 3 + 1] end
	end
	-- siła światła: rośnie z napięciem i mruga z każdą kartką, w ciszy przygasa, przy wybuchu uderza, potem zostaje tym mocniejsza, im rzadszy skill
	local sila
	if wyb < 0 then
		sila = (0.36 + 0.52 * self.nap + 0.40 * puls) * (1 - 0.80 * self.cisza)
	else
		sila = 0.30 + 0.13 * moc + (0.75 + 0.10 * moc) * exp(-4.5 * wyb) + (if fin > 0 then 0.9 * fm * exp(-3 * fin) else 0)
	end
	sila *= ga
	self.latarnia.CFrame = CF(sr + n * 1.5)
	self.lampa.Brightness = 2.0 * sila

	-- świat przygasa w pierwszym akcie; po wybuchu rozjaśnia się tym wolniej, im rzadszy skill
	local ciemno = gladko(0.45, 1.25, e) * (1 + 0.45 * wolno * self.cisza * exp(-6 * max(0, wyb))) * (if self.zo then ga else 1) -- w ciszy najciemniej
	if wyb > 0 then ciemno *= mix(0.10 + 0.13 * moc, 1, exp(-(4.4 - 0.5 * moc) * wyb)) end
	local cc = self.cc
	cc.Enabled = ciemno > 0.01
	cc.Brightness, cc.Contrast, cc.Saturation, cc.TintColor = -0.09 * ciemno, 0.06 * ciemno, 0.08 * ciemno, BIEL:Lerp(NOC, ciemno)

	table.clear(self.cfy)
	local plasko = CFrame.fromMatrix(sr, prawo, wg, n) -- układ stron: X w prawo, Y w górę strony, Z do czytającego

	-- kwadratowy pierścień: drży dookoła stron, w ciszy zbiega się do jednej kostki na grzbiecie, a przy każdym uderzeniu rozchodzi się falą
	local bl, br = e - BUCH, 2.6
	if wyb > 0 then bl, br = wyb, 3.0 + 0.7 * moc end
	if fin > 0 then bl, br = fin, 3.2 + 3.3 * fm end
	if self.zo then bl = -1 end
	local x = bl / (if wyb > 0 and not self.zo then 0.55 else 0.42)
	local fala = x > 0 and x < 1
	local duze = if fin > 0 then 1.6 else 1 -- w finale kamera stoi dalej, więc kostki są większe
	for i = 1, W_PIERSCIENIU do
		local u = i / W_PIERSCIENIU * 4 + (if fala then 0 else 0.16 * e) -- obwód kwadratu: bok i miejsce na nim
		local b, m1 = u // 1 % 4, u % 1 * 2 - 1
		local q = if b == 0 then V3(m1, 1, 0) elseif b == 1 then V3(1, -m1, 0) elseif b == 2 then V3(-m1, -1, 0) else V3(-1, m1, 0)
		if fala then
			self:_kostka(OD_PIERSCIENIA + i, plasko * CF(q * (0.9 + br * L.wyjscie(x)) + V3(0, 0, 0.4)), duze * (0.26 + 0.03 * moc) * (1 - x) ^ 0.8)
		elseif wyb < 0 then
			local kr = self.krok or 0 -- przy każdym szczeblu ramka odskakuje od stron
			local zbieg = (1 - 0.92 * self.cisza) * (1 + 0.30 * kr)
			local p = q * V3(2.35, 1.75, 0) * zbieg + V3(0, 0, 0.25 + 0.12 * sin(e * 3 + i * 1.9))
			self:_kostka(OD_PIERSCIENIA + i, plasko * CF(p), (0.10 + 0.05 * sin(e * 4.4 + i * 2.4) + 0.12 * kr) * min(1.5, 0.5 + sila) * ga)
		end
	end
	if wyb < 0 and self.cisza > 0 then self:_kostka(PUNKT, plasko * CF(0, 0, 0.5) * KAT(0, 0, 2.5 * e), mix(0.1, 0.34, self.cisza) * (1 + 0.08 * sin(e * 60))) end

	for i = 1, SNOPOW do -- snopy z grzbietu: w napięciu coraz dłuższe, po wybuchu zostają od rzadkich w górę
		local dr = 0.75 + 0.25 * sin(e * (2.4 + 0.5 * i) + i * 1.7)
		local a, dlg
		if wyb < 0 then
			a, dlg = 0.42 * sila * self.nap, 0.8 + 1.7 * self.nap * (1 - self.cisza)
		else
			local zost = if moc >= 3 then 0.10 + 0.10 * (moc - 2) else 0
			local ud = exp(-5 * wyb) + (if fin > 0 then fm * exp(-1.6 * fin) else 0)
			a, dlg = zost + 0.65 * ud, 1.6 + 0.45 * moc + (if fin > 0 then 3.4 else 2.2) * min(1, ud) -- w finale snopy strzelają wysoko
		end
		local bok = (i - (SNOPOW + 1) / 2) * 0.42
		local od, kier = V3(bok, 0.35 * sin(i * 2.4), 0), V3(bok * (0.8 + 0.35 * dlg), 0, dlg)
		for j = 1, W_SNOPIE do -- kostki płyną w górę snopa i maleją
			local y = (j + 1.1 * e + 0.37 * i) % W_SNOPIE / W_SNOPIE
			self:_kostka(OD_SNOPOW + (i - 1) * W_SNOPIE + j, plasko * CF(od + kier * y), duze * 0.34 * min(1, 1.5 * a * dr) ^ 0.7 * min(1, 6 * y) * (1 - y) ^ 0.6 * ga)
		end
	end
	local od2 = if fin > 0 then fin elseif wyb > 0 then wyb else e - BUCH
	local ILE2 = if wyb > 0 then 9 + 2.2 * moc else 10
	local gdzie = cf * self.gdzie
	local function iskra(i, tor, y, ogon, bok) -- kostka i mniejsza za nią
		local kr = KAT(3 * e + i, 2 * e + 2 * i, 0)
		self:_kostka(2 * i - 1, CF(tor(y)) * kr, bok)
		self:_kostka(2 * i, CF(tor(y - ogon)) * kr, 0.55 * bok)
	end
	for i = 1, ISKIER do
		local ZYCIE = 0.7 + 0.5 * los(i, 1)
		if zam > 0 then -- światło zeszytu wpada spiralą w kotka
			local y = (zam - 0.16 - 0.10 * los(i, 5)) / 0.24
			if y > 0 and y < 1 then
				local serce = cf * V3(0, 3.3, -0.9)
				iskra(i, function(z)
					local w = math.clamp(z, 0, 1)
					local a, r = 2 * pi * (i / ISKIER + 0.7 * w), 1.5 * sin(pi * min(1, w + 0.12)) ^ 0.8
					return gdzie:Lerp(serce, w * w) + prawo * (r * cos(a)) + V3(0, r * sin(a), 0)
				end, y, 0.12, 0.26 * min(1, 6 * y) * (1 - 0.6 * y))
			end
			continue
		end
		if e < BUCH then -- zamknięty zeszyt: światło sypie się ze szpar, najpierw spod pachy, potem smugą w locie
			local y = (e + 0.3 * los(i, 2)) % 0.3 / 0.3
			if i <= 12 then
				local kier = V3(los(i, 6) - 0.5, los(i, 7) - 0.3, los(i, 8) - 0.5) * 2.6
				iskra(i, function(z) return gdzie + kier * (0.35 + max(0, z)) end, y, 0.2, 0.26 * gladko(0, 0.1, e) * min(1, 6 * y) * (1 - y) ^ 0.7)
			end
			continue
		end
		if od2 > 0 and od2 < 0.85 then -- wybuch: na wszystkie strony i ku kamerze
			local y = od2 / (0.5 + 0.35 * los(i, 1))
			if y < 1 and i <= ILE2 then
				local a = 2 * pi * (i + los(i, 2)) / ILE2
				local kier = prawo * cos(a) + wg * sin(a) + n * (0.5 + 1.1 * los(i, 3))
				local zas = 2.0 + 0.3 * moc + 1.2 * los(i, 4)
				iskra(i, function(z) return sr + kier * (0.3 + zas * (1 - (1 - max(0, z)) ^ 3)) end, y, 0.14, ga * duze * 0.30 * (1 - y) ^ 0.8)
			end
			continue
		end
		-- stały strumień: w napięciu gęstnieje, potem tyle, ile należy się rzadkości
		local ile = if wyb < 0 then 3 + 13 * self.nap * (1 - self.cisza) else 1 + 3 * moc
		if i > ile then continue end
		local y = ((e + 3 * los(i, 2)) % ZYCIE) / ZYCIE
		local nr = (e + 3 * los(i, 2)) // ZYCIE + i * 7
		iskra(i, function(z)
			local bok = (los(nr, 3) - 0.5) * 2.8 * (0.55 + 0.6 * z) + 0.22 * sin(z * 5 + i)
			return sr + prawo * bok + wg * ((los(nr, 4) - 0.5) * 1.8 + 0.8 * z) + n * (0.1 + (1.7 + 1.1 * los(nr, 5)) * (1 - (1 - z) ^ 2))
		end, y, 0.09, ga * 0.22 * min(1, y * 8) * (1 - y) ^ 0.8)
	end
	self:_kostki()
end
function N:_kostka(i, cf, bok) -- od razu ma dobry rozmiar; zbyt mała się nie pokazuje
	if bok < 0.03 then return end
	self.cfy[i] = cf
	if abs(bok - self.boki[i]) > 0.004 then
		self.boki[i] = bok
		self.kostki[i].Size = V3(bok, bok, bok)
	end
end
function N:_kostki() -- wszystkie naraz; te bez miejsca w tej klatce czekają daleko
	for i = 1, PUNKT do self.cfy[i] = self.cfy[i] or DALEKO end
	workspace:BulkMoveTo(self.kostki, self.cfy, Enum.BulkMoveMode.FireCFrameChanged)
end

---------------------------------------------------------------- kamera: okrąża kotka i staje nad jego ramieniem, potem robi miejsce na baner
function N:kamera()
	local e, cf = self.e, self.cf
	local a = self.kam0
	local a1, a2 = cf:PointToObjectSpace(a[1]), cf:PointToObjectSpace(a[2])
	local x, xr = gladko(0.04, 1.02, e), 1 - (1 - gladko(0, 0.94, e)) ^ 3 -- najpierw się zbliża, potem okrąża
	local o = self.os
	local b = if o then 1 - (1 - math.clamp((e - o.WYBUCH) / 0.95, 0, 1)) ^ 3.2 else 0 -- wybuch odrzuca kamerę: od razu szybko, potem hamuje
	local ci = self.cisza * (1 - gladko(1.2, 2.4, self.tempo))
	local cp, cl = CZYTA[1]:Lerp(KSIAZKA, ZBLIZ * ci):Lerp(BANER[1], b), CZYTA[2]:Lerp(KSIAZKA, 0.7 * ci):Lerp(BANER[2], b)
	local st = self:stopien() -- każdy szczebel wspinaczki podciąga kamerę bliżej
	self.stK = (self.stK or 0) + (st - (self.stK or 0)) * (1 - exp(-(self.dt or 1 / 60) * 14))
	local fov = mix(CZYTA[3] - BLISKO * self.nap - 0.8 * self.stK - 1.4 * (self.krok or 0) * (1 - ci) - 2.5 * ci, BANER[3], b)
	if self.zo then
		local w = 0.65 * gladko(0.04, 0.50, e - self.zo)
		cp, cl = cp:Lerp(WYJSCIE[1], w), cl:Lerp(WYJSCIE[2], w)
	end
	-- droga po łuku: kąt, promień i wysokość osobno, więc kamera nigdy nie przelatuje przez kotka
	local ka, kb = math.atan2(a1.X, a1.Z), math.atan2(cp.X, cp.Z)
	local dk0 = self.dk or 0
	local dk = dk0 + (kb - ka - dk0 + pi) % (2 * pi) - pi -- raz wybrana strona zostaje, choć kotek się obraca
	self.dk = dk
	local ra, rb = (a1 * V3(1, 0, 1)).Magnitude, (cp * V3(1, 0, 1)).Magnitude
	local k, r = ka + dk * x, mix(ra, rb, xr)
	local p = V3(sin(k) * r, mix(a1.Y, cp.Y, xr), cos(k) * r)
	local q = a2:Lerp(cl, x)
	-- powolny oddech, a przy wybuchu i pełnej liczbie krótkie pchnięcie; drży lekko i tylko od epickich
	p += V3(0.07 * sin(e * 0.9), 0.05 * sin(e * 1.3), 0) * x * (1 - ci * (1 - b))
	local lup = e - BUCH -- okładka strzela
	if lup > 0 and lup < 1 then fov += 2.2 * exp(-7 * lup) * cos(11 * lup) * min(1, lup * 30) end
	if o then
		local moc = o.nr
		if b > 0 then fov -= 2.6 * gladko(o.SZANSA, o.PELNA, e) * (1 - gladko(0, 0.3, e - o.PELNA)) end -- liczba rośnie, kamera powoli najeżdża
		for _, od in { o.WYBUCH, o.PELNA } do
			local w = e - od
			if w <= 0 or w > 1.5 then continue end
			fov -= (0.5 + 0.55 * moc) * exp(-5 * w) * cos(9 * w) * min(1, w * 30)
			if moc >= 4 then q += V3(sin(w * 47), cos(w * 41), 0) * 0.05 * (moc - 3) * exp(-9 * w) end
		end
	end
	return cf * CFrame.lookAt(p, q), mix(a[3], fov, x)
end

-- wolne(p) → true, gdy w tym miejscu (układ lobby, jak p) nic nie stoi. Książka potrzebuje miejsca przed kotkiem, kamera tuż za nim.
function N.kierunek(p, kat, wolne)
	for i = 0, 11 do
		local k = kat + rad(30) * ((i + 1) // 2) * (if i % 2 == 0 then 1 else -1)
		local przod, bok = V3(-sin(k), 0, -cos(k)), V3(cos(k), 0, -sin(k))
		if wolne(p + przod * 2.4) and wolne(p + przod * 4.4) and wolne(p + przod * 3.4 + bok * 1.6) and wolne(p + przod * 3.4 - bok * 1.6) and wolne(p - przod * 2.6) then return k end
	end
	return kat
end

function N:usun()
	self.cc:Destroy()
	self.dom:Destroy()
	self.m:usun()
end
return N
