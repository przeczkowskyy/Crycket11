-- Próba przy bramce („skill check” w treningu): po kole wokół kotka i jego piłki toczy się druga piłka. Klik, gdy jest na złotym polu, to „GREAT! ×2”, a na kociej łapce w środku pola „PERFECT! ×4”
-- i następne kopnięcia liczą się tyle razy. Pudło („TOO EARLY!”, „TOO LATE!”) i brak kliku niczego nie zabierają. Złote pole kończy się tuż przed kopnięciem, więc zaraz po trafieniu
-- pada pierwsze złote kopnięcie, a trafiać można okiem albo w rytm zamachu. Pierwsze próby są wolniejsze, z większym polem i podpisem.
-- Tu jest wejście, rysunek i liczenie kopnięć do pokazania; ile naprawdę jest podwójnych, liczy serwer tą samą zasadą (Akcje.luau, Stan.luau). Liczby: Katalog.TRENING.proba.
--   s:start(nast), s:stop() początek i koniec treningu;  s:zeruj() zejście z placu;  s:kop(nast) → razy, pierwsze po trafieniu?; nast: chwila następnego kopnięcia
--   s:gdzie(srodek, pilka, r) miejsca w świecie i promień piłki, co klatkę;  s:klatka(t, wolno) rysuje;  s:odmowa() serwer nie przyjął trafienia
--   s.naTraf(seria, czy w łapkę), s.naKolo(), s.naPudlo() podpina init.client
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Q = Katalog.TRENING.proba
local UO, US, V2, V3, RGB = UDim2.fromOffset, UDim2.fromScale, Vector2.new, Vector3.new, Color3.fromRGB
local sin, cos, pi, min, max, exp = math.sin, math.cos, math.pi, math.min, math.max, math.exp
local K = Enum.KeyCode
local P = {}
P.__index = P
local R, BOK, KLOCKI = 100, 236, 26 -- promień toru i bok całej tarczy w jednostkach koła; z tylu klocków (24 × 24) jest cały pierścień
local STUDY, NAJMNIEJ = 9.4, 116 -- średnica koła w studach (kotek mieści się w środku) i najmniejsza w pikselach
local WEJSCIE, SLEPE = 0.2, 0.25 -- koło wyskakuje, a piłka jeszcze stoi; kliki z tej pierwszej chwili się nie liczą
local PRZED = 0.05 -- o tyle przed kopnięciem kończy się złote pole: trafienie wyprzedza swoje pierwsze złote kopnięcie także przy 25 klatkach na sekundę
-- palec na kole: po PALEC sekundach bez ruchu to już klik. Palec obok koła zwykle zaraz obróci kamerę, więc liczy się tylko puszczony bez ruchu przed STUK
local PALEC, STUK, RUCH = 0.10, 0.30, 11 -- RUCH: palec, który przejechał więcej pikseli, obraca kamerę
local PALCE = { "palec", "obok" }
local STOI, ZWIJA, NAPIS = 0.26, 0.16, 0.7 -- pudło: tyle koło jeszcze stoi, zwija się i tyle widać „TOO EARLY!”
local OD, DO = 0.46, 0.80 -- gdzie na kole może wypaść środek pola (0 i 1 = góra, dalej z zegarem)
local OKRES = Katalog.TRENING.odstep
local ZLOTO, JASNE, TOR, ZGASLE = RGB(255, 200, 36), RGB(255, 240, 104), RGB(152, 96, 236), RGB(176, 170, 198) -- pole, pole gdy piłka jest w środku, reszta toru, pole po pudle

local function kolo(u) return sin(2 * pi * u), -cos(2 * pi * u) end
local function sprezyna(x) return if x >= 1 then 1 else 1 - exp(-6 * x) * cos(9 * x) end -- 0 → 1 z małym odbiciem

---------------------------------------------------------------- budowa: wszystko raz, potem tylko zmienia miejsce
local function znaczek(rodzic, nazwa) -- „×2”, które ubywa jak bateria: ile podwójnych kopnięć zostało
	local p = B.pasek(rodzic, { Name = nazwa, Szer = 72, Barwa = "Z", Visible = false, ZIndex = 5 })
	local n = B.napis(p.dom, { Text = "x" .. Q.razy, Px = 4, Position = US(0.5, 0.52), ZIndex = 3 })
	return { n = n, o = p.dom, p = p, sk = B.nowy("UIScale", {}, p.dom) }
end

function P.nowa(gui, swiat, hud)
	local s = setmetatable({ gui = gui, swiat = swiat, hud = hud, t = 0, wolno = true, gra = false, nast = 0, cel = 0, podw = 0, razy = Q.razy, seria = 0, wprawa = 0, puls = -9 }, P)
	local o = B.ramka(swiat, { Name = "Proba", AnchorPoint = V2(0.5, 0.5), Size = UO(BOK, BOK), Visible = false, ZIndex = 0 }) -- pod cyferkami „+8”
	s.o, s.sk = o, B.nowy("UIScale", {}, o)
	s.klocki, s.cien, s.fala, s.slad = {}, {}, {}, {} -- cien: ciemny obrys, wspólny dla całego pierścienia
	for i = 1, KLOCKI do
		s.klocki[i] = B.obraz(o, "klocek", { Name = "Klocek" })
		s.cien[i] = B.ramka(o, { Name = "Obrys", AnchorPoint = V2(0.5, 0.5), Size = UO(32, 32), BackgroundColor3 = B.ATRAMENT })
	end
	for i = 1, 20 do s.fala[i] = B.ramka(o, { Name = "Fala", AnchorPoint = V2(0.5, 0.5), Size = UO(12, 12), BackgroundColor3 = JASNE, ZIndex = 1 }) end
	s.lapka = B.obraz(o, "lapka_m", { Name = "Lapka", ZIndex = 6 })
	s.lapkaW = UO(60, 52) -- tak szeroka jak miejsce, które daje ×4 (Q.lapka)
	for i = 1, 5 do
		s.slad[i] = B.ramka(o, { Name = "Slad", AnchorPoint = V2(0.5, 0.5), Size = UO(24 - 4 * i, 24 - 4 * i), BackgroundTransparency = 0.1 + 0.13 * i, BackgroundColor3 = B.BIEL, ZIndex = 7 })
	end
	s.pil = B.obraz(o, "IconBall", { Name = "Pilka", ZIndex = 8 })
	-- napisy stoją obok koła, a nie w nim, żeby nie malały razem z nim
	s.podpis = B.napis(swiat, { Name = "ProbaPodpis", Text = "", Px = 4, Visible = false, ZIndex = 6 })
	s.brawo = B.napis(swiat, { Name = "ProbaBrawo", Text = "", Px = 6, TextColor3 = B.ZLOTO, Visible = false, ZIndex = 7 })
	s.ciag = B.napis(swiat, { Name = "ProbaSeria", Text = "", Px = 3, Visible = false, ZIndex = 7 })
	s.przySile = znaczek(hud.silaO, "Razy")

	-- klawisze i pad idą przez Input Action System. Palec i mysz osobno: tylko tu widać, czy klik zajął przycisk albo gałka (`zajete`) i czy palec nie obraca kamery
	s.kon = B.kontekst("Proba", 2500)
	-- bez Sink: w treningu E i X nie mają czego otworzyć, a klawisz 1 i plecak mają działać także przy kole
	B.akcja(s.kon, "Traf", { K.Space, K.E, K.ButtonA, K.ButtonX, K.ButtonR2 }):Connect(function() s:klik(s:teraz()) end)
	UserInputService.InputBegan:Connect(function(w, zajete)
		if not s:czeka() then return end
		if w.UserInputType == Enum.UserInputType.MouseButton1 then
			if not zajete then s:klik(s:teraz()) end
		elseif w.UserInputType == Enum.UserInputType.Touch then
			local x = { w = w, p = w.Position, od = s.t, u = s:teraz() } -- liczy się chwila dotknięcia, nie puszczenia
			if s:_naKole(w.Position) then
				s.palec = x -- także `zajete`: brzeg koła może leżeć na polu gałki, a przycisków pod kołem nie ma
			elseif not zajete and not s.obok then
				s.obok = x
			end
		end
	end)
	UserInputService.InputChanged:Connect(function(w)
		for _, n in PALCE do
			local x = s[n]
			if x and x.w == w and (w.Position - x.p).Magnitude > RUCH then s[n] = nil end
		end
	end)
	UserInputService.InputEnded:Connect(function(w)
		local a, b = s.palec, s.obok
		if a and a.w == w then
			s:klik(a.u)
		elseif b and b.w == w then
			s.obok = nil
			if s.t - b.od <= STUK and s:czeka() then s:klik(b.u) end
		end
	end)
	return s
end

---------------------------------------------------------------- przebieg
function P:_nastepna(ile) self.cel = self.nast + ile * OKRES end -- po ilu jeszcze kopnięciach ma być klik; `cel` to chwila kopnięcia, które pada zaraz po nim
function P:start(nast)
	self.gra, self.seria, self.nast = true, 0, nast
	self:_nastepna(if self.wprawa == 0 then Q.co[1] else math.random(Q.co[1], Q.co[2])) -- nowicjusz nie czeka na pierwszą próbę
end
function P:stop() -- podwójne kopnięcia zostają na następny trening, tak samo jak na serwerze
	self.gra = false
	self:schowaj()
end
function P:zeruj()
	self:stop()
	self.podw = 0
end
function P:odmowa() self.podw, self.seria = 0, 0 end
function P:schowaj()
	self.k, self.palec, self.obok, self.brawoOd, self.pudloOd = nil, nil, nil, nil, nil
	self.kon.Enabled = false
	self.o.Visible, self.podpis.Visible, self.brawo.Visible, self.ciag.Visible = false, false, false, false
end
local function naStud(kam, z) -- pikseli na stud w odległości z
	return kam.ViewportSize.Y / 2 / math.tan(math.rad(kam.FieldOfView) / 2) / z
end
function P:kop(nast) -- padło kopnięcie → ile razy się liczy, czy to pierwsze po trafieniu
	self.nast = nast
	if self.podw <= 0 then return 1, false end
	self.podw -= 1
	self.puls = self.t
	return self.razy, self.podw == Q.podwojne - 1
end
function P:_zaplanuj() -- następne koło: tak, żeby złote pole skończyło się tuż przed kopnięciem w chwili `cel`
	local l = 1 - self.wprawa -- 1 = pierwsza próba, 0 = zwykła
	local czas, pole = Q.czas + (Q.latwa.czas - Q.czas) * l, Q.pole + (Q.latwa.pole - Q.pole) * l
	local srodek = OD + (DO - OD) * math.random()
	local od = self.cel - PRZED - WEJSCIE - (srodek + pole / 2) * czas
	while od < self.t + 0.05 do od += OKRES end -- nie zdążyło (np. okno było otwarte): przy najbliższym kopnięciu
	self.k = { od = od, czas = czas, a = srodek - pole / 2, b = srodek + pole / 2, l = (Q.lapka + (Q.latwa.lapka - Q.lapka) * l) / 2, latwa = l > 0 }
end
function P:czeka() -- koło kręci się i czeka na klik
	local k = self.k
	return k ~= nil and k.widac == true and k.wynik == nil and self.palec == nil and self.t - k.od >= SLEPE
end
function P:_naKole(p) -- palec na tarczy koła; punkt z wejścia liczy się od tego samego rogu co AbsolutePosition
	local rog = self.swiat.AbsolutePosition
	return self.x ~= nil and math.sqrt((p.X - rog.X - self.x) ^ 2 + (p.Y - rog.Y - self.y) ^ 2) <= self.d / 2 + 8
end
function P:teraz() -- gdzie jest piłka na kole (0–1)
	local k = self.k
	return if k then math.clamp((self.t - k.od - WEJSCIE) / k.czas, 0, 1) else 0
end
local function wLapce(k, u) return math.abs(u - (k.a + k.b) / 2) <= k.l end
function P:klik(u)
	self.palec = nil
	if not self:czeka() then return end
	local k = self.k
	if k.latwa and u < k.a - Q.luz then -- nowicjusz kliknął za wcześnie: podpowiedź zamiast pudła
		k.wczesnie = self.t
		return
	end
	local tak = u >= k.a - Q.luz and u <= k.b + 2 * Q.luz -- późny klik ma większy zapas: obraz i dotyk docierają z opóźnieniem
	k.u = if tak then math.clamp(u, k.a, k.b) else u
	k.lapka = tak and (wLapce(k, u) or wLapce(k, u - Q.luz)) -- ten sam zapas na opóźnienie co na końcu pola
	self:koniec(if tak then "traf" else "pudlo")
end
function P:koniec(wynik)
	local k = self.k
	k.wynik, k.wynikOd, self.obok = wynik, self.t, nil
	self.kon.Enabled, self.podpis.Visible = false, false
	self:_nastepna(math.random(Q.co[1], Q.co[2]))
	if wynik == "traf" then
		self.podw, self.seria, self.wprawa = Q.podwojne, self.seria + 1, min(1, self.wprawa + 1 / Q.latwa.ile)
		self.razy = if k.lapka then Q.razyLapka else Q.razy
		self.puls, self.brawoOd = self.t, self.t
		self.brawo.Text = (if k.lapka then "PERFECT! x" else "GREAT! x") .. self.razy
		self.przySile.n.Text = "x" .. self.razy
		if self.naTraf then self.naTraf(self.seria, k.lapka) end
	else
		self.seria, self.wprawa = 0, max(0, self.wprawa - 0.25) -- komu nie idzie, temu koło trochę zwalnia
		if wynik == "pudlo" then
			self.pudloOd = self.t
			self.podpis.Text, self.podpis.TextColor3 = if k.u < k.a then "TOO EARLY!" else "TOO LATE!", B.BIEL
			if self.naPudlo then self.naPudlo() end
		end
	end
end

---------------------------------------------------------------- rysunek
function P:gdzie(srodek, pilka, r) self.sr, self.pp, self.rp = srodek, pilka, r end
-- wolne miejsce na ekranie w pikselach warstwy świata: pod paskiem Robloxa i napisem nad kołem, nad radą (albo dymkiem przewodnika) i paskiem poziomu
function P:_miejsce(kam, sk)
	local v, rog = kam.ViewportSize, self.swiat.AbsolutePosition
	local gora = self.gui.AbsolutePosition.Y - rog.Y + 48 * sk
	local dol = if self.hud.dom.Visible then self.hud:goraRady() - rog.Y - 3 * sk else v.Y - 8
	return v, gora, max(gora + NAJMNIEJ, dol)
end
function P:_ustawTarcze(k, sk) -- środek i średnica koła z miejsca kotka i piłki
	local kam = workspace.CurrentCamera
	local v, gora, dol = self:_miejsce(kam, sk)
	local q = kam:WorldToViewportPoint(self.sr or V3(0, 0, 0))
	local x, y, d = v.X / 2, (gora + dol) / 2, NAJMNIEJ
	if self.sr and q.Z > 1 then
		x, y = q.X, q.Y
		d = STUDY * naStud(kam, q.Z)
	end
	d = math.clamp(d, max(NAJMNIEJ, 0.27 * v.Y), max(NAJMNIEJ, min(dol - gora, 0.52 * v.Y, v.X - 16)))
	-- wielkość idzie skokami, żeby piksele klocków były równe; raz wybrana zmienia się dopiero przy wyraźnym ruchu kamery
	local krok = if d < BOK then 0.125 else 0.25
	if not k.sk or k.sk * BOK > d or d / BOK - k.sk >= 2 * krok then k.sk = max(NAJMNIEJ / BOK, math.floor(d / BOK / krok) * krok) end
	d = k.sk * BOK
	local r = d / 2
	self.d, self.x, self.y = d, math.clamp(x, r + 8, v.X - r - 8), math.clamp(y, gora + r, max(gora + r, dol - r))
	self.o.Position = UO(self.x, self.y)
end
-- klocki pierścienia: złote dzielą swoje pole równo od brzegu do brzegu, więc widać dokładnie te chwile, które się liczą; reszta dzieli resztę
function P:_rozdaj(k)
	local pole = k.b - k.a
	local n = math.floor(pole * KLOCKI + 0.5)
	k.zlote = n
	for i, f in self.klocki do
		local zloty = i <= n
		k[i] = if zloty then k.a + pole * (i - 0.5) / n else k.b + (1 - pole) * (i - n - 0.5) / (KLOCKI - n)
		f.ImageColor3, f.ZIndex = if zloty then ZLOTO else TOR, if zloty then 4 else 2
		self.cien[i].ZIndex = if zloty then 3 else 1
	end
end
local function siatka(x) return math.floor(x / B.U + 0.5) * B.U end
function P:_uloz(wyzej, rozlot, przez) -- wyzej: o ile wystaje złote pole; rozlot: jak daleko odleciało po trafieniu
	local k = self.k
	for i, f in self.klocki do
		local sx, sy = kolo(k[i])
		if i > k.zlote then
			f.Position = UO(BOK / 2 + siatka(R * sx), BOK / 2 + siatka(R * sy))
			f.ImageTransparency = min(1, 1.6 * rozlot / 62)
		else
			local r = R + wyzej + rozlot * (0.75 + 0.5 * (i * 0.618 % 1))
			f.Position = if rozlot > 0 then UO(BOK / 2 + r * sx, BOK / 2 + r * sy) else UO(BOK / 2 + siatka(r * sx), BOK / 2 + siatka(r * sy))
			f.ImageTransparency = przez
		end
		self.cien[i].Position, self.cien[i].BackgroundTransparency = f.Position, min(1, 3 * f.ImageTransparency) -- gaśnie pierwszy, inaczej prześwituje przez klocek
	end
	local sx, sy = kolo((k.a + k.b) / 2)
	self.lapka.Position, self.lapka.ImageTransparency = UO(BOK / 2 + siatka((R + wyzej) * sx), BOK / 2 + siatka((R + wyzej) * sy)), przez
end
function P:_barwa(kolor) for i = 1, self.k.zlote do self.klocki[i].ImageColor3 = kolor end end
function P:_fala(x) -- po trafieniu: krąg kostek rozchodzi się i gaśnie
	for i, f in self.fala do
		f.Visible = x < 1
		local sx, sy = kolo(i / #self.fala)
		f.Position, f.BackgroundTransparency = UO(BOK / 2 + (R + 50 * x) * sx, BOK / 2 + (R + 50 * x) * sy), x
	end
end
local PILKA = UO(50, 48)
local PODPIS = { Touch = "TAP", Gamepad = "PRESS A", KeyboardAndMouse = "CLICK" }
local function podpis() -- co nacisnąć na tym urządzeniu
	for n, t in PODPIS do if UserInputService.PreferredInput == Enum.PreferredInput[n] then return t end end
	return PODPIS.KeyboardAndMouse
end
function P:_pokazKolo(k)
	k.widac = true
	self.kon.Enabled, self.o.Visible = true, true
	self:_fala(1)
	self.pil.Size, self.pil.ImageTransparency = PILKA, 0
	self.lapka.Size = self.lapkaW
	self:_rozdaj(k)
	self:_uloz(0, 0, 0)
	self.podpis.Visible, self.napisP, self.pudloOd = k.latwa, podpis(), nil
	self.podpis.TextTransparency, self.podpis.UIStroke.Transparency = 0, 0
	if self.naKolo then self.naKolo() end
end
function P:_wskazowka(u, rusza)
	local sx, sy = kolo(u)
	self.pil.Position = UO(BOK / 2 + R * sx, BOK / 2 + R * sy)
	self.pil.Rotation = 90 * math.floor(1100 * u / 90) -- ćwiartkami: piksele piłki zostają proste
	for i, f in self.slad do
		local v = u - 0.034 * i
		f.Visible = rusza and v > 0
		if f.Visible then
			local ax, ay = kolo(v)
			f.Position = UO(BOK / 2 + R * ax, BOK / 2 + R * ay)
		end
	end
end
function P:_kolo(t, sk)
	local k = self.k
	local e = t - k.od
	if e < 0 then return end
	if not k.widac then self:_pokazKolo(k) end
	self:_ustawTarcze(k, sk)
	local skala = self.d / BOK
	if not k.wynik then
		if self.obok and t - self.obok.od > STUK then self.obok = nil end
		if self.palec and t - self.palec.od >= PALEC then self:klik(self.palec.u) end
		if not k.wynik and self:teraz() >= 1 and not self.palec and not self.obok then self:koniec("brak") end
	end
	if k.wynik == "traf" then -- pole błyska, kafelki rozlatują się, tor rozchodzi się jak fala
		local q = t - k.wynikOd
		if q > 0.5 then
			self.o.Visible, self.k = false, nil
			return
		end
		local x = min(1, q / 0.5)
		self:_barwa(ZLOTO:Lerp(B.BIEL, exp(-7 * q)))
		self:_uloz(4, max(0.01, 62 * max(0, x - 0.12) ^ 0.7), max(0, (x - 0.35) / 0.65))
		self:_fala(x)
		self:_wskazowka(k.u, false)
		local w = 1 + 0.7 * sin(pi * min(1, q / 0.3))
		self.pil.Size, self.pil.ImageTransparency = UO(50 * w, 48 * w), max(0, (x - 0.5) / 0.5)
		self.sk.Scale = skala
	elseif k.wynik then -- brak kliku: koło po prostu się zwija; pudło: złoto najpierw gaśnie, a piłka stoi tam, gdzie padł klik
		local q, pudlo = t - k.wynikOd, k.wynik == "pudlo"
		local x = (q - (if pudlo then STOI else 0)) / ZWIJA
		if x >= 1 then
			self.o.Visible, self.k = false, nil
			return
		end
		if pudlo then
			local g = min(1, q / 0.1)
			self:_barwa(ZLOTO:Lerp(ZGASLE, g))
			self.lapka.ImageTransparency = 0.6 * g
		end
		self:_wskazowka(k.u or 1, false)
		self.sk.Scale = skala * (1 - max(0, x) ^ 2)
	else
		local u = if self.palec then self.palec.u else self:teraz()
		self:_wskazowka(u, true)
		local wPolu = u >= k.a and u <= k.b
		if wPolu ~= k.wPolu then -- w polu wszystko jaśnieje i wystaje o piksel: teraz!
			k.wPolu = wPolu
			self:_barwa(if wPolu then JASNE else ZLOTO)
			self:_uloz(if wPolu then B.U else 0, 0, 0)
		end
		local naLapce = wLapce(k, u)
		if naLapce ~= k.naLapce then -- łapka rośnie, gdy piłka jest dokładnie na niej
			k.naLapce = naLapce
			self.lapka.Size = if naLapce then self.lapkaW + UO(15, 13) else self.lapkaW
		end
		self.sk.Scale = skala * max(0.05, sprezyna(e / WEJSCIE * 0.7))
		if k.latwa then
			local za = k.wczesnie and t - k.wczesnie < 0.7
			self.podpis.Text = if wPolu then "NOW!" elseif za then "WAIT FOR PAW!" else self.napisP .. " ON PAW = x" .. Q.razyLapka
			self.podpis.TextColor3 = if wPolu then B.ZLOTO else B.BIEL
		end
	end
	if not k.wynik and k.latwa then self:_podpis(if k.wPolu then 5 else 4, sk) end
end
function P:_obokSklepu(n, y) -- na telefonie nad kołem, z lewej, stoi przycisk SHOP: napis, który by pod niego wszedł, przesuwa się w prawo
	local g, x, pol = self.hud.sklepO, self.x, n.Size.X.Offset / 2
	if g and g.Visible then
		local rog, a, w = self.swiat.AbsolutePosition, g.AbsolutePosition, g.AbsoluteSize
		local gora = y + rog.Y
		if gora > a.Y - 14 and gora < a.Y + w.Y + 14 and x + rog.X > a.X + w.X / 2 then x = max(x, a.X + w.X - rog.X + 6 + pol) end
	end
	return UO(x, y)
end
function P:_podpis(px, sk) -- px: piksel litery w jednostkach interfejsu
	B.pismo(self.podpis, max(px * 0.55, px * sk))
	self.podpis.Position = self:_obokSklepu(self.podpis, self.y - self.d / 2 - 24 * sk)
end
function P:_pudlo(t, sk) -- „TOO EARLY!” nad kołem: spokojna podpowiedź, bez czerwieni
	local q = t - self.pudloOd
	self.podpis.Visible = q < NAPIS
	if q >= NAPIS then
		self.pudloOd = nil
		return
	end
	self:_podpis(4 * max(0.1, sprezyna(q / 0.2)), sk)
	local przez = max(0, (q - NAPIS + 0.2) / 0.2)
	self.podpis.TextTransparency, self.podpis.UIStroke.Transparency = przez, przez
end
function P:_brawo(t, sk) -- „GREAT! ×2” albo „PERFECT! ×4” nad kołem; przy serii wyżej jeszcze jedna linijka
	local q = t - self.brawoOd
	local widac = q < 0.95
	self.brawo.Visible, self.ciag.Visible = widac, widac and self.seria >= 2
	if not widac then
		self.brawoOd = nil
		return
	end
	local px = 6 * max(0.55, sk)
	local y = self.y - self.d / 2 - 26 * sk - 10 * sk * min(1, q / 0.95)
	local przez = max(0, (q - 0.7) / 0.25)
	B.pismo(self.brawo, px * (1 + 0.35 * exp(-10 * q)) * max(0.1, sprezyna(q / 0.18)))
	self.brawo.Position = self:_obokSklepu(self.brawo, y)
	self.brawo.TextTransparency, self.brawo.UIStroke.Transparency = przez, przez
	if self.ciag.Visible then
		self.ciag.Text = self.seria .. " IN A ROW!"
		B.pismo(self.ciag, 3 * max(0.6, sk))
		self.ciag.Position = self:_obokSklepu(self.ciag, y - 8 * px)
		self.ciag.TextTransparency, self.ciag.UIStroke.Transparency = przez, przez
	end
end
function P:_znaczek(t)
	local a, hud = self.przySile, self.hud
	a.o.Visible = self.podw > 0
	if not a.o.Visible then return end
	a.sk.Scale = 1 + 0.3 * exp(-8 * (t - self.puls))
	a.p.ustaw(self.podw / Q.podwojne)
	a.o.Position = UO(112 + B.szer(hud.silaT.Text, 4), 39) -- zaraz za liczbą
end
function P:klatka(t, wolno)
	self.t, self.wolno = t, wolno
	if not self.gra then
		self.przySile.o.Visible = false
		return
	end
	local sk = self.skala()
	if not wolno then self:schowaj() elseif not self.k then self:_zaplanuj() end -- otwarte okno: koło znika bez pudła i wraca po zamknięciu
	if self.k then self:_kolo(t, sk) end
	if self.brawoOd then self:_brawo(t, sk) end
	if self.pudloOd then self:_pudlo(t, sk) end
	self:_znaczek(t)
end
return P
