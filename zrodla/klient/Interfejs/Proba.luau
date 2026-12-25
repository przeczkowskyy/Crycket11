-- Próba przy bramce („skill check” w treningu): po kole wokół kotka i jego piłki toczy się druga piłka. Klik, gdy jest na złotym polu, to „PERFECT! ×2”
-- i następne kopnięcia liczą się podwójnie. Pudło („TOO EARLY!”, „TOO LATE!”) i brak kliku niczego nie zabierają. Złote pole kończy się tuż przed kopnięciem, więc zaraz po trafieniu
-- pada pierwsze złote kopnięcie, a trafiać można okiem albo w rytm zamachu. Pierwsze próby są wolniejsze, z większym polem i podpisem.
-- Tu jest wejście, rysunek i liczenie kopnięć do pokazania; ile naprawdę jest podwójnych, liczy serwer tą samą zasadą (Akcje.luau, Stan.luau). Liczby: Katalog.TRENING.proba.
--   s:start(nast), s:stop() początek i koniec treningu;  s:zeruj() zejście z placu;  s:kop(nast) → razy, pierwsze po trafieniu?; nast: chwila następnego kopnięcia
--   s:gdzie(srodek, pilka, r) miejsca w świecie i promień piłki, co klatkę;  s:klatka(t, wolno) rysuje;  s:odmowa() serwer nie przyjął trafienia
--   s.naTraf(seria), s.naKolo(), s.naPudlo() podpina init.client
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
local R, GRUBE, BOK, KAFLI = 100, 20, 236, 12 -- promień toru, jego grubość i bok całej tarczy w jednostkach koła; z tylu kafelków jest złote pole
local STUDY, NAJMNIEJ = 9.4, 116 -- średnica koła w studach (kotek mieści się w środku) i najmniejsza w pikselach
local WEJSCIE, SLEPE = 0.2, 0.25 -- koło wyskakuje, a piłka jeszcze stoi; kliki z tej pierwszej chwili się nie liczą
local PRZED = 0.05 -- o tyle przed kopnięciem kończy się złote pole: trafienie wyprzedza swoje pierwsze złote kopnięcie także przy 25 klatkach na sekundę
-- palec na kole: po PALEC sekundach bez ruchu to już klik. Palec obok koła zwykle zaraz obróci kamerę, więc liczy się tylko puszczony bez ruchu przed STUK
local PALEC, STUK, RUCH = 0.10, 0.30, 11 -- RUCH: palec, który przejechał więcej pikseli, obraca kamerę
local PALCE = { "palec", "obok" }
local STOI, ZWIJA, NAPIS = 0.26, 0.16, 0.7 -- pudło: tyle koło jeszcze stoi, zwija się i tyle widać „TOO EARLY!”
local OD, DO = 0.46, 0.80 -- gdzie na kole może wypaść środek pola (0 i 1 = góra, dalej z zegarem)
local OKRES = Katalog.TRENING.odstep
local ZLOTO, JASNE, TOR = RGB(255, 196, 40), RGB(255, 238, 150), RGB(112, 88, 178)
local ZGASLE, ZGASLE2 = RGB(158, 152, 182), RGB(188, 183, 206) -- złoto i jego połysk po pudle

local function kolo(u) return sin(2 * pi * u), -cos(2 * pi * u) end
local function sprezyna(x) return if x >= 1 then 1 else 1 - exp(-6 * x) * cos(9 * x) end -- 0 → 1 z małym odbiciem

---------------------------------------------------------------- budowa: wszystko raz, potem tylko zmienia miejsce
local function znaczek(rodzic, nazwa) -- „×2”, które ubywa jak bateria: ile podwójnych kopnięć zostało
	local o = B.ramka(rodzic, { Name = nazwa, AnchorPoint = V2(0.5, 0.5), Size = UO(60, 32), BackgroundTransparency = 0, BackgroundColor3 = RGB(74, 48, 128), Visible = false, ZIndex = 5 })
	B.rogi(o, UDim.new(0.5, 0))
	B.nowy("UIStroke", { Color = B.ATRAMENT, Thickness = 3 }, o)
	local w = B.ramka(o, { Name = "Pelne", Size = US(1, 1), BackgroundTransparency = 0, BackgroundColor3 = ZLOTO })
	B.rogi(w, UDim.new(0.5, 0))
	B.napis(o, { Text = "×" .. Q.razy, Position = US(0.5, 0.48), Size = US(0.9, 0.86), Obrys = 3, ZIndex = 3 })
	return { o = o, w = w, sk = B.nowy("UIScale", {}, o) }
end

function P.nowa(gui, swiat, hud)
	local s = setmetatable({ gui = gui, swiat = swiat, hud = hud, t = 0, wolno = true, gra = false, nast = 0, cel = 0, podw = 0, seria = 0, wprawa = 0, puls = -9 }, P)
	local o = B.ramka(swiat, { Name = "Proba", AnchorPoint = V2(0.5, 0.5), Size = UO(BOK, BOK), Visible = false, ZIndex = 0 }) -- pod cyferkami „+8”
	s.o, s.sk = o, B.nowy("UIScale", {}, o)
	local function pierscien(r, grubosc, kolor, z)
		local f = B.ramka(o, { AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = UO(2 * r, 2 * r), ZIndex = z })
		B.rogi(f, UDim.new(0.5, 0))
		return f, B.nowy("UIStroke", { Thickness = grubosc, Color = kolor }, f)
	end
	local _, a = pierscien(R - GRUBE / 2 - 4, GRUBE + 8, B.ATRAMENT, 1)
	local _, b = pierscien(R - GRUBE / 2, GRUBE, TOR, 2)
	s.tor = { a, b }
	s.fala, s.falaS = pierscien(R, 9, JASNE, 1)
	s.pole = {}
	for i = 1, KAFLI do
		local x = {}
		for j, kolor in { B.ATRAMENT, ZLOTO, JASNE } do -- obrys, złoto, połysk
			x[j] = B.ramka(o, { Name = "Pole", AnchorPoint = V2(0.5, 0.5), BackgroundTransparency = 0, BackgroundColor3 = kolor, ZIndex = 2 + j })
			B.rogi(x[j], UDim.new(0, if j == 1 then 6 else 2))
		end
		s.pole[i] = x
	end
	s.lapka = B.obraz(o, "lapka", { Name = "Lapka", ZIndex = 6 })
	s.slad = {}
	for i = 1, 5 do
		local f = B.ramka(o, { Name = "Slad", AnchorPoint = V2(0.5, 0.5), Size = UO(24 - 3 * i, 24 - 3 * i), BackgroundTransparency = 0.25 + 0.13 * i, BackgroundColor3 = B.BIEL, ZIndex = 7 })
		B.rogi(f, UDim.new(0.5, 0))
		s.slad[i] = f
	end
	s.pil = B.obraz(o, "IconBall", { Name = "Pilka", ZIndex = 8 })
	-- napisy stoją obok koła, a nie w nim, żeby nie malały razem z nim
	s.podpis = B.napis(swiat, { Name = "ProbaPodpis", Text = "", Obrys = 3, Visible = false, ZIndex = 6 })
	s.brawo = B.napis(swiat, { Name = "ProbaBrawo", Text = "PERFECT! ×" .. Q.razy, Obrys = 4.5, TextColor3 = B.ZLOTO, Visible = false, ZIndex = 7 })
	s.ciag = B.napis(swiat, { Name = "ProbaSeria", Text = "", Obrys = 3, Visible = false, ZIndex = 7 })
	s.przySile, s.przyPilce = znaczek(hud.silaO, "Razy"), znaczek(swiat, "Razy")
	s.przyPilce.o.ZIndex = -1 -- pod kołem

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
	return Q.razy, self.podw == Q.podwojne - 1
end
function P:_zaplanuj() -- następne koło: tak, żeby złote pole skończyło się tuż przed kopnięciem w chwili `cel`
	local l = 1 - self.wprawa -- 1 = pierwsza próba, 0 = zwykła
	local czas, pole = Q.czas + (Q.latwa.czas - Q.czas) * l, Q.pole + (Q.latwa.pole - Q.pole) * l
	local srodek = OD + (DO - OD) * math.random()
	local od = self.cel - PRZED - WEJSCIE - (srodek + pole / 2) * czas
	while od < self.t + 0.05 do od += OKRES end -- nie zdążyło (np. okno było otwarte): przy najbliższym kopnięciu
	self.k = { od = od, czas = czas, a = srodek - pole / 2, b = srodek + pole / 2, latwa = l > 0 }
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
	self:koniec(if tak then "traf" else "pudlo")
end
function P:koniec(wynik)
	local k = self.k
	k.wynik, k.wynikOd, self.obok = wynik, self.t, nil
	self.kon.Enabled, self.podpis.Visible = false, false
	self:_nastepna(math.random(Q.co[1], Q.co[2]))
	if wynik == "traf" then
		self.podw, self.seria, self.wprawa = Q.podwojne, self.seria + 1, min(1, self.wprawa + 1 / Q.latwa.ile)
		self.puls, self.brawoOd = self.t, self.t
		if self.naTraf then self.naTraf(self.seria) end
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
-- wolne miejsce na ekranie w pikselach warstwy świata: pod paskiem Robloxa i napisem nad kołem, nad radą i paskiem poziomu
function P:_miejsce(kam, sk)
	local v, rog = kam.ViewportSize, self.swiat.AbsolutePosition
	local gora = self.gui.AbsolutePosition.Y - rog.Y + 40 * sk
	local rada = self.hud.radaT
	local dol = if self.hud.dom.Visible then rada.AbsolutePosition.Y - rog.Y - 3 * sk else v.Y - 8
	return v, gora, max(gora + NAJMNIEJ, dol)
end
function P:_ustawTarcze(sk) -- środek i średnica koła z miejsca kotka i piłki
	local kam = workspace.CurrentCamera
	local v, gora, dol = self:_miejsce(kam, sk)
	local q = kam:WorldToViewportPoint(self.sr or V3(0, 0, 0))
	local x, y, d = v.X / 2, (gora + dol) / 2, NAJMNIEJ
	if self.sr and q.Z > 1 then
		x, y = q.X, q.Y
		d = STUDY * naStud(kam, q.Z)
	end
	d = math.clamp(d, max(NAJMNIEJ, 0.27 * v.Y), max(NAJMNIEJ, min(dol - gora, 0.52 * v.Y, v.X - 16)))
	local r = d / 2
	self.d, self.x, self.y = d, math.clamp(x, r + 8, v.X - r - 8), math.clamp(y, gora + r, max(gora + r, dol - r))
	self.o.Position = UO(self.x, self.y)
end
function P:_ulozPole(rozlot, grubiej, przez) -- złote kafelki na swoim łuku; rozlot: jak daleko odleciały po trafieniu
	local k = self.k
	local krok = (k.b - k.a) / KAFLI
	local szer = 2 * (R + GRUBE / 2 + 8) * math.tan(pi * krok) + 1
	for i, x in self.pole do
		local u = k.a + krok * (i - 0.5)
		local sx, sy = kolo(u)
		local r = R + rozlot * (0.75 + 0.5 * (i * 0.618 % 1))
		local w, h = szer * (1 - 0.5 * min(1, rozlot / 60)), (GRUBE + 8) * grubiej
		for j, f in x do
			f.Rotation = 360 * u
			f.BackgroundTransparency = przez
			local rr = if j == 3 then r + 0.24 * h else r
			f.Position = UO(BOK / 2 + rr * sx, BOK / 2 + rr * sy)
			f.Size = if j == 1 then UO(w + 8, h + 8) elseif j == 2 then UO(w, h) else UO(w, 0.22 * h)
		end
	end
	local sx, sy = kolo((k.a + k.b) / 2)
	self.lapka.Position = UO(BOK / 2 + R * sx, BOK / 2 + R * sy)
	self.lapka.ImageTransparency = przez
end
local PODPIS = { Touch = "TAP", Gamepad = "PRESS A", KeyboardAndMouse = "CLICK" }
local function podpis() -- co nacisnąć na tym urządzeniu
	for n, t in PODPIS do if UserInputService.PreferredInput == Enum.PreferredInput[n] then return t end end
	return PODPIS.KeyboardAndMouse
end
function P:_pokazKolo(k)
	k.widac = true
	self.kon.Enabled, self.o.Visible = true, true
	for i, x in self.pole do x[2].BackgroundColor3, x[3].BackgroundColor3 = ZLOTO, JASNE end
	for _, x in self.tor do x.Transparency = 0 end
	self.falaS.Transparency = 1
	self.lapka.Size, self.pil.Size, self.pil.ImageTransparency = UO(38, 38), UO(50, 50), 0
	self:_ulozPole(0, 1, 0)
	self.podpis.Visible, self.napisP, self.pudloOd = k.latwa, podpis(), nil
	self.podpis.TextTransparency, self.podpis.UIStroke.Transparency = 0, 0
	if self.naKolo then self.naKolo() end
end
function P:_wskazowka(u, rusza)
	local sx, sy = kolo(u)
	self.pil.Position = UO(BOK / 2 + R * sx, BOK / 2 + R * sy)
	self.pil.Rotation = 1100 * u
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
	self:_ustawTarcze(sk)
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
		local jasno = exp(-7 * q)
		for _, f in self.pole do f[2].BackgroundColor3 = ZLOTO:Lerp(B.BIEL, jasno) end
		self:_ulozPole(62 * max(0, x - 0.12) ^ 0.7, 1 + 0.5 * exp(-9 * q), max(0, (x - 0.35) / 0.65))
		for _, s in self.tor do s.Transparency = min(1, x * 1.6) end
		self.fala.Size, self.falaS.Transparency = UO(2 * R + 90 * x, 2 * R + 90 * x), x
		self:_wskazowka(k.u, false)
		local w = 50 * (1 + 0.7 * sin(pi * min(1, q / 0.3)))
		self.pil.Size, self.pil.ImageTransparency = UO(w, w), max(0, (x - 0.5) / 0.5)
		self.lapka.Size = UO(38 * (1 + 0.8 * x), 38 * (1 + 0.8 * x))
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
			for _, f in self.pole do f[2].BackgroundColor3, f[3].BackgroundColor3 = ZLOTO:Lerp(ZGASLE, g), JASNE:Lerp(ZGASLE2, g) end
			self.lapka.ImageTransparency = 0.6 * g
		end
		self:_wskazowka(k.u or 1, false)
		self.sk.Scale = skala * (1 - max(0, x) ^ 2)
	else
		local u = if self.palec then self.palec.u else self:teraz()
		self:_wskazowka(u, true)
		local wPolu = u >= k.a and u <= k.b
		if wPolu ~= k.wPolu then -- w polu wszystko jaśnieje: teraz!
			k.wPolu = wPolu
			for _, f in self.pole do f[2].BackgroundColor3 = if wPolu then RGB(255, 226, 96) else ZLOTO end
		end
		local bije = if wPolu then 1.22 else 1 + 0.08 * sin(t * 9)
		self.lapka.Size = UO(38 * bije, 38 * bije)
		if wPolu or k.grubo then
			k.grubo = wPolu
			self:_ulozPole(0, if wPolu then 1.16 else 1, 0)
		end
		self.sk.Scale = skala * max(0.05, sprezyna(e / WEJSCIE * 0.7))
		if k.latwa then
			local za = k.wczesnie and t - k.wczesnie < 0.7
			self.podpis.Text = if wPolu then "NOW!" elseif za then "WAIT FOR GOLD!" else self.napisP .. " ON GOLD = ×" .. Q.razy
			self.podpis.TextColor3 = if wPolu then B.ZLOTO else B.BIEL
		end
	end
	if not k.wynik and k.latwa then self:_podpis(max(20, 32 * sk) * (if k.wPolu then 1.3 else 1), sk) end
end
function P:_podpis(h, sk) self.podpis.Size, self.podpis.Position = UO(12 * h, h), UO(self.x, self.y - self.d / 2 - 20 * sk) end
function P:_pudlo(t, sk) -- „TOO EARLY!” nad kołem: spokojna podpowiedź, bez czerwieni
	local q = t - self.pudloOd
	self.podpis.Visible = q < NAPIS
	if q >= NAPIS then
		self.pudloOd = nil
		return
	end
	self:_podpis(max(24, 38 * sk) * max(0.1, sprezyna(q / 0.2)), sk)
	local przez = max(0, (q - NAPIS + 0.2) / 0.2)
	self.podpis.TextTransparency, self.podpis.UIStroke.Transparency = przez, przez
end
function P:_brawo(t, sk) -- „PERFECT! ×2” nad kołem; przy serii wyżej jeszcze jedna linijka
	local q = t - self.brawoOd
	local widac = q < 0.95
	self.brawo.Visible, self.ciag.Visible = widac, widac and self.seria >= 2
	if not widac then
		self.brawoOd = nil
		return
	end
	local h = max(32, 54 * sk)
	local r = h * (1 + 0.35 * exp(-10 * q)) * max(0.1, sprezyna(q / 0.18))
	local y = self.y - self.d / 2 - 22 * sk - 10 * sk * min(1, q / 0.95)
	local przez = max(0, (q - 0.7) / 0.25)
	self.brawo.Size, self.brawo.Position = UO(9 * r, r), UO(self.x, y)
	self.brawo.Rotation = 5 * exp(-6 * q) * sin(24 * q)
	self.brawo.TextTransparency, self.brawo.UIStroke.Transparency = przez, przez
	if self.ciag.Visible then
		local m = max(16, 24 * sk)
		self.ciag.Text = self.seria .. " IN A ROW!"
		self.ciag.Size, self.ciag.Position = UO(12 * m, m), UO(self.x, y - 0.5 * h - 0.45 * m)
		self.ciag.TextTransparency, self.ciag.UIStroke.Transparency = przez, przez
	end
end
function P:_znaczki(t, sk)
	local widac = self.gra and self.podw > 0
	local a, b = self.przySile, self.przyPilce
	a.o.Visible, b.o.Visible = widac, false
	if not widac then return end
	local x = 1 + 0.3 * exp(-8 * (t - self.puls)) + 0.03 * sin(t * 6)
	local pelne = US(max(0.3, self.podw / Q.podwojne), 1)
	a.sk.Scale, a.w.Size = x, pelne
	local hud = self.hud
	local px = 98 + 20 * #hud.silaT.Text -- zaraz za liczbą; szerokość od liczby znaków, żeby nie drgał, gdy liczba rośnie
	if not hud.dotyk then px = min(px, (hud.slotyO.AbsolutePosition.X - hud.silaO.AbsolutePosition.X) / sk - 42) end -- w wąskim oknie nie wchodzi pod sloty
	a.o.Position = UO(px, 40)
	if not (self.pp and self.wolno) then return end
	local kam = workspace.CurrentCamera
	local q, wKadrze = kam:WorldToViewportPoint(self.pp)
	b.o.Visible = wKadrze and q.Z > 1
	if not b.o.Visible then return end
	local r = self.rp * naStud(kam, q.Z)
	b.sk.Scale, b.w.Size = max(0.6, r / 27) * x, pelne
	b.o.Position = UO(q.X + 0.2 * r, q.Y + 1.35 * r) -- pod leżącą piłką, w środku koła
end
function P:klatka(t, wolno)
	self.t, self.wolno = t, wolno
	if not self.gra then
		self.przySile.o.Visible, self.przyPilce.o.Visible = false, false
		return
	end
	local sk = self.skala()
	if not wolno then self:schowaj() elseif not self.k then self:_zaplanuj() end -- otwarte okno: koło znika bez pudła i wraca po zamknięciu
	if self.k then self:_kolo(t, sk) end
	if self.brawoOd then self:_brawo(t, sk) end
	if self.pudloOd then self:_pudlo(t, sk) end
	self:_znaczki(t, sk)
end
return P
