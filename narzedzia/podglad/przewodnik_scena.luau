-- Próby i podgląd przewodnika samouczka (zrodla/klient/Przewodnik.luau) poza Studio. Skleja to podglad_przewodnika.py: przed tym plikiem stoją TRYB, KROPKI (kadry), SZER, WYS.
-- Sztuczny gracz biega jak w init.client.luau (17 studów/s, te same kolizje), a kamera stoi za nim jak w Kamera.luau. Wszystko w układzie lobby.
local V3, CF = Vector3.new, CFrame.new
local sin, cos, pi, max, min, abs, exp, clamp, atan2 = math.sin, math.cos, math.pi, math.max, math.min, math.abs, math.exp, math.clamp, math.atan2
local RSW = function(n) return require(wezel("RS/Crycket/" .. n)) end
local Swiat, LD, BD = RSW("Swiat"), RSW("LobbyDane"), RSW("BoiskoDane")
local Przewodnik = require(wezel("RS/Przewodnik"))
local ZERO, Y = Vector3.zero, Vector3.yAxis
local cam = workspace.CurrentCamera
cam.ViewportSize, cam.FieldOfView = { X = SZER, Y = WYS }, 50
local swiat = nowy("Folder")
swiat.Parent = workspace
math.randomseed(7)
local DT = 1 / 60
local PILKA = BD.PILKA * V3(1, 0, 1) + V3(0, 0, LD.Z[1]) -- piłka czeka na łące
local BRAMKA = V3(0, 0, LD.Z[1] + BD.BRAMKA.Z)
local function zawin(x) return (x + pi) % (2 * pi) - pi end

---------------------------------------------------------------- gracz i kamera
local G = {}
G.__index = G
local function gracz(p, kat) return setmetatable({ p = p, v = ZERO, kat = kat or 0, kam = kat or 0, bieg = 0, faza = 0, obraca = 2.2, dal = 1 }, G) end
function G:kamera()
	local C, s = Swiat.lobby(), self.dal
	local a = self.p + V3(sin(self.kam) * 24 * s, 4.2 + 7.8 * s, cos(self.kam) * 24 * s)
	cam.CFrame = CFrame.lookAt(C * a, C * (self.p + Y * 4.2))
end
function G:krok(dt, cel, pred) -- biegnie do celu drogą, którą i tak pobiegłby człowiek; nil: stoi
	local ch = ZERO
	if cel then
		self.droga = self.droga or {}
		if (self.cel ~= cel) or not self.droga[1] then
			self.cel = cel
			assert(Przewodnik.trasa(self.p, cel, self.droga), "gracz nie ma drogi z " .. tostring(self.p) .. " do " .. tostring(cel))
		end
		while self.droga[1] and (self.droga[1] - self.p).Magnitude < 0.8 do table.remove(self.droga, 1) end
		if self.droga[1] then ch = (self.droga[1] - self.p) * V3(1, 0, 1) end
		if ch.Magnitude > 0.1 then ch = ch.Unit else ch = ZERO end
	end
	self.v += (ch * (pred or 17) - self.v) * (1 - exp(-dt * (if ch.Magnitude > 0.1 then 9 else 13)))
	self.p = Swiat.wypchnij(self.p + self.v * dt, 1.3) * V3(1, 0, 1)
	local m = self.v.Magnitude
	if m > 1.2 then self.kat = zawin(self.kat + zawin(atan2(-self.v.X, -self.v.Z) - self.kat) * (1 - exp(-dt * 11))) end
	self.bieg += (min(1, m / 17) - self.bieg) * (1 - exp(-dt * 12))
	self.faza += m / 5.6 * 2 * pi * dt
	local r = zawin(self.kat - self.kam)
	if m > 3 then self.kam = zawin(self.kam + clamp(r, -self.obraca * dt, self.obraca * dt)) end -- człowiek dokręca kamerę za kotkiem
	self:kamera()
	return cel ~= nil and self.droga[1] == nil
end
function G:kier() return V3(-sin(self.kat), 0, -cos(self.kat)) end

if TRYB == "pozy" then ---------------------------------------------------------------- plansza póz: jeden Two, kolejne chwile
	local p = Przewodnik.nowy(swiat, Swiat.lobby)
	local g = gracz(V3(0, 0, 6))
	p:idz(V3(0, 0, 0), "stoj")
	local trawa = nowy("Part")
	trawa.Size, trawa.Color, trawa.Parent = V3(60, 0.1, 60), Color3.fromRGB(96, 186, 78), swiat
	trawa.CFrame = Swiat.lobby() * CF(0, -0.06, 0)
	local nr = 0
	for _, w in POZY do -- { nazwa, sekundy od początku, stan do wymuszenia, kamera: kąt }
		p.p, p.v, p.widac, p.zn, p.chce, p.skala = V3(0, 0, 0), ZERO, true, nil, true, 1
		p.z:pokaz(true, p.dom)
		p.g, p.nastG, p.d, p.stan, p.kat, p.vg, p.K0, p.gy, p.bank, p.zakret, p.bieg = nil, nil, nil, "stoi", pi, ZERO, V3(0, 0, 6), 0, 0, 0, 0
		p.doWidza, p.F, p.cel, p.jak, p.strona, p.rusza, p.faza = pi, V3(0, 0, -1), V3(w.cx or -20, 0, w.cz or -12), w.jak or "stoj", 1, false, 0
		p:_ustawSkale(1)
		local t0 = nr * 20 + 40
		if w.gest then p.g, p.gOd, p.gSlizg, p.pufal, p.rzucil = w.gest, t0, w.stan == "slizg", false, false end
		if w.stan then p.stan, p.od, p.slOd = w.stan, t0, t0 end
		if w.v then p.v, p.rusza = V3(0, 0, w.v), true end
		p.beczka, p.pir, p.wsk, p.doKam = nil, nil, nil, pi + (w.kam or 0.5)
		p.drobne, p.d, p.dOd = 1, w.d and p.DROBNE and p.DROBNE[w.d], t0
		local n = max(1, math.round(w.e / DT))
		for i = 1, n do
			p.t = t0 + w.e * i / n
			p:_snieg(DT, Swiat.lobby())
			p:_rysuj(p.t, DT, Swiat.lobby(), V3(0, 0, 6))
		end
		nr += 1
		local C = Swiat.lobby()
		local a = w.kam or 0.5
		local od = 7.5
		zrzut({ swiat }, nr / 100, CFrame.lookAt(C * V3(sin(a) * od, w.wys or 3.2, cos(a) * od), C * V3(0, 1.3, 0)), 34)
	end
	return
end

---------------------------------------------------------------- próby
local bledy, ile = 0, 0
local function sprawdz(tak, opis)
	ile += 1
	if not tak then
		bledy += 1
		print("ŹLE: " .. opis)
	end
end
if TRYB == "drogi" then -- każda droga istnieje, niczego nie dotyka i nie jest dużo dłuższa niż prosta
	local od, do_ = {}, {}
	local function dodaj(t, n, p)
		local q = Swiat.wypchnij(p, 1.3) * V3(1, 0, 1)
		table.insert(t, { n = n, p = q })
	end
	for _, z in LD.ZAGRODY do z.kolLicznika.nie = false end
	dodaj(od, "start", LD.START)
	dodaj(od, "piłka", PILKA)
	dodaj(od, "bramka", BRAMKA + V3(6, 0, 24))
	dodaj(od, "za bramką", BRAMKA + V3(21, 0, -14))
	dodaj(od, "pustynia", V3(12, 0, LD.Z[2] + 20))
	dodaj(od, "buty", LD.SKLEPY.buty.p)
	dodaj(od, "bramki", LD.SKLEPY.bramki.p)
	dodaj(od, "notatniki", LD.SKLEPY.notatniki.p)
	for i, z in LD.ZAGRODY do
		dodaj(od, "w zagrodzie " .. i, z.cf.Position + V3(9, 0, 6))
		od[#od].zagroda = i
		dodaj(do_, "zagroda " .. i, z.wejscie)
		dodaj(do_, "krąg " .. i, z.ulepsz.p)
	end
	for i = 1, 90 do dodaj(od, "plac " .. i, V3(math.random(-108, 108), 0, math.random(-24, 54))) end
	for i = 1, 40 do dodaj(od, "łąka " .. i, V3(math.random(-30, 30), 0, math.random(-168, -60))) end
	dodaj(do_, "piłka", PILKA + V3(3, 0, 0))
	dodaj(do_, "bramka", BRAMKA + V3(5, 0, 22))
	dodaj(do_, "start", LD.START)
	local w, najdl, t0, liczone, wolno = {}, 0, os.clock(), 0, 0
	local function otworz(nr) -- furtka jest otwarta tylko w zagrodzie gracza
		for i, z in LD.ZAGRODY do z.kolFurtki.nie = i == nr end
		Przewodnik.zapomnij()
	end
	for i, z in LD.ZAGRODY do -- do swojej wchodzi się i wychodzi, do cudzej nie
		otworz(i)
		sprawdz(Przewodnik.trasa(LD.START, z.cf.Position + V3(9, 0, 6), w), "nie ma drogi do swojej zagrody " .. i)
		otworz(i % 6 + 1)
		sprawdz(not Przewodnik.trasa(LD.START, z.cf.Position + V3(9, 0, 6), w), "da się wejść do cudzej zagrody " .. i)
	end
	otworz(3)
	for _, a in od do if a.zagroda then otworz(a.zagroda) end for _, b in do_ do
		local t1 = os.clock()
		local jest = Przewodnik.trasa(a.p, b.p, w)
		wolno = max(wolno, os.clock() - t1)
		liczone += 1
		sprawdz(jest, ("nie ma drogi: %s (%s) → %s"):format(a.n, tostring(a.p), b.n))
		if not jest then continue end
		local dl, x = 0, a.p
		local czyste = true
		for _, q in w do
			local d = (q - x).Magnitude
			for i = 0, math.ceil(d / 0.4) do
				local r = x:Lerp(q, i / math.ceil(d / 0.4 + 1e-6))
				if (Swiat.wypchnij(r, 0.95) - r).Magnitude > 0.02 then czyste = false end
			end
			dl += d
			x = q
		end
		sprawdz(czyste, ("droga przez przeszkodę: %s (%s) → %s"):format(a.n, tostring(a.p), b.n))
		local prosto = (b.p - a.p).Magnitude
		if prosto > 12 then
			najdl = max(najdl, dl / prosto)
			sprawdz(dl < 2.1 * prosto + 20, ("droga naokoło: %s → %s: %.0f zamiast %.0f"):format(a.n, b.n, dl, prosto))
		end
	end end
	print(("DROGI: %d, najdłuższa %.2f raza prostej, liczenie średnio %.2f ms, najdłużej %.2f ms; prób %d, błędów %d"):format(liczone, najdl, (os.clock() - t0) * 1000 / liczone, wolno * 1000, ile, bledy))
	if bledy > 0 then error("próby przewodnika: " .. bledy .. " błędów", 0) end
	return
end

---------------------------------------------------------------- cały samouczek po kolei; w próbie sprawdza każdą klatkę, w filmie rysuje
local Kamera2 = { pole = SZER / WYS } -- proporcje ekranu
local function wKadrze(g, q) -- czy punkt q (lobby) jest na ekranie
	local x = cam.CFrame:PointToObjectSpace(Swiat.lobby() * q)
	local d = -x.Z
	if d < 1 then return false end
	local h = d * math.tan(math.rad(25))
	return abs(x.Y) < h and abs(x.X) < h * Kamera2.pole
end
local stworzone = 0
local staryNew = Instance.new
Instance.new = function(...) stworzone += 1 return staryNew(...) end

local function przebieg(nrZ, o) -- o: { obraca, wolny (gracz idzie z przerwami), klatka = f(p, g, t, krok) }
	local g = gracz(LD.START, 0)
	if o.obraca then g.obraca = o.obraca end
	if o.dal then g.dal = o.dal end
	g:kamera()
	local dom = nowy("Folder")
	dom.Parent = swiat
	local p = Przewodnik.nowy(dom, Swiat.lobby)
	local t, krok = 0, "?"
	local arg = { p = g.p, kier = g:kier(), pilka = nil }
	local M = { klatek = 0, kadr = 0, zaslania = 0, zaslaniaNaj = 0, przeszkoda = 0, skok = 0, na_kotku = 0, przed = 0, ruchu = 0, znik = 0, strzal = 0, bramka = 0, czas = 0, czasNaj = 0, naPilce = 0 }
	local stare, zasl = nil, 0
	local ma = false
	local function klatka()
		t += DT
		arg.p, arg.kier = g.p, g:kier()
		arg.pilka = if ma then g.p + g:kier() * 2.4 elseif krok == "trening" or krok == "sila" or krok == "zagroda" then nil else PILKA
		local n0 = stworzone
		local t1 = os.clock()
		p:klatka(t, DT, if o.samo then g.p else arg)
		local c = os.clock() - t1
		M.klatek += 1
		M.czas += c
		M.czasNaj = max(M.czasNaj, c)
		if stworzone ~= n0 then sprawdz(false, ("nowe obiekty w klatce: %d (%s, %.2f s)"):format(stworzone - n0, krok, t)) end
		if p.p and p.widac then
			local q = p.p
			if (Swiat.wypchnij(q, 1.05) - q).Magnitude > 0.03 then
				M.przeszkoda += 1
				if M.przeszkoda < 4 then sprawdz(false, ("stoi w przeszkodzie: %s (%s, %.2f s)"):format(tostring(q), krok, t)) end
			end
			if stare and not p.zn and (q - stare).Magnitude > max(62, 2.4 * (o.predkosc or 17)) * DT then
				M.skok += 1
				if M.skok < 4 then sprawdz(false, ("skok o %.1f studa na oczach (%s, %.2f s)"):format((q - stare).Magnitude, krok, t)) end
			end
			local F = (g.p - Swiat.lobby():PointToObjectSpace(cam.CFrame.Position)) * V3(1, 0, 1)
			F = F.Unit
			local S = V3(-F.Z, 0, F.X)
			local d = q - g.p
			local s, b = d:Dot(F), d:Dot(S)
			if s < 0.3 and s > -11 and abs(b) < 2.6 then -- pół głowy kotka i pół głowy Two
				M.zaslania += 1
				zasl += 1
				M.zaslaniaNaj = max(M.zaslaniaNaj, zasl)
			else
				zasl = 0
			end
			if d.Magnitude < 2.1 then M.na_kotku += 1 end
			if krok == "strzal" then -- czy zasłania bramkę: promienie z kamery do słupków i środka
				M.strzal += 1
				local oko = Swiat.lobby():PointToObjectSpace(cam.CFrame.Position)
				for _, x in { V3(-7, 1, 0), V3(-7, 5, 0), V3(0, 1, 0), V3(0, 4, 0), V3(7, 1, 0), V3(7, 5, 0) } do
					local r = BRAMKA + x - oko
					local u = clamp(((q - oko) * V3(1, 0, 1)):Dot(r * V3(1, 0, 1)) / (r * V3(1, 0, 1)).Magnitude ^ 2, 0, 1)
					local m = oko + r * u
					if ((m - q) * V3(1, 0, 1)).Magnitude < 1.3 and m.Y > 0 and m.Y < 3.6 then
						M.bramka += 1
						break
					end
				end
			end
			if arg.pilka and not ma and (q - arg.pilka).Magnitude < 1.7 and p.v.Magnitude < 3 then M.naPilce += 1 end
			if wKadrze(g, q + Y * 1.4) then M.kadr += 1 end
			stare = if p.zn then nil else q
		else
			stare = nil
		end
		if p.zn == "znika" and M.znal ~= p.znOd then M.znal = p.znOd M.znik += 1 end
		if o.klatka then o.klatka(p, g, t, krok, ma, arg.pilka) end
	end
	local function czekaj(s, f)
		for _ = 1, math.round(s / DT) do
			g:krok(DT, nil)
			if f then f() end
			klatka()
		end
	end
	local function biegnij(cel, przerwy, ladunek) -- → ile sekund biegł; w `prowadz` mierzy, czy Two jest z przodu
		local od, byl, kiedy = t, false, 0
		g.droga, g.cel = {}, nil
		local w = {}
		repeat
			local stoi = przerwy and (t - od) % 3.4 > 2.2
			local jest = g:krok(DT, if stoi then nil else cel, o.predkosc)
			klatka()
			if ladunek then ladunek() end
			if p.jak == "prowadz" and g.v.Magnitude > 12 and p.widac and t - od > 1.2 and Przewodnik.trasa(g.p, cel, w) and #w > 0 then
				M.ruchu += 1
				local u = (w[1] - g.p)
				if u.Magnitude > 9 and (p.p - g.p):Dot(u.Unit) > 0 then M.przed += 1 elseif u.Magnitude <= 9 then M.ruchu -= 1 end
			end
			if jest then byl = true end
			assert(t - od < 60, "gracz nie dobiegł do " .. tostring(cel))
		until byl and not stoi
		return t - od
	end
	local function przyCelu(cel, r, opis) -- Two ma już stać przy celu albo zaraz stanąć
		local od = t
		repeat
			czekaj(DT)
			local ok = p.widac and p.stan == "stoi" and (p.p - cel).Magnitude < r and p.v.Magnitude < 1.5
			if ok then return sprawdz(t - od < 1.3, ("%s: stanął dopiero po %.1f s"):format(opis, t - od)) end
		until t - od > 5
		sprawdz(false, ("%s: po 5 s stoi %.1f studa od celu (%s, stan %s)"):format(opis, (p.p - cel).Magnitude, tostring(p.p), p.stan))
	end
	local nazwa = "zagroda " .. nrZ
	-- 1: przed kotkiem, z lewej
	krok = "trening"
	local boisko1 = LD.START + V3(-6, 0, -5.5)
	p:idz(boisko1, "stoj")
	czekaj(0.6)
	p:gest("macha")
	czekaj(2.2)
	przyCelu(boisko1, 3, nazwa .. ", trening")
	-- 2: kopie co 0,9 s, w tym dwa złote
	krok = "sila"
	for i = 1, 6 do
		p:gest(if i % 3 == 0 then "brawo" else "skok")
		g.kop = t
		czekaj(0.9)
	end
	-- 3: do piłki; gracz rusza po chwili i po drodze przystaje
	krok = "pilka"
	p:idz(if o.samo then PILKA else PILKA + V3(3, 0, 1), "prowadz")
	czekaj(o.postoj or 1.6)
	biegnij(PILKA, o.wolny)
	przyCelu(PILKA, 7, nazwa .. ", piłka")
	-- 4: z piłką pod bramkę
	krok, ma = "strzal", true
	p:idz(nil, "obok")
	biegnij(V3(14, 0, -100))
	biegnij(V3(-9, 0, -122))
	biegnij(V3(4, 0, -138))
	p:gest("skok")
	czekaj(1.2)
	-- strzał i kapsuła: schowany
	krok, ma = "scena", false
	p:pokaz(false)
	czekaj(1.5)
	sprawdz(p.z.dom.Parent == nil, nazwa .. ": w czasie sceny model został w świecie")
	p:pokaz(true)
	-- 5: do zagrody gracza
	krok = "zagroda"
	local zag = LD.ZAGRODY[nrZ]
	p:idz(zag.wejscie, "prowadz")
	czekaj(2.5)
	biegnij(zag.wejscie + V3(0, 0, 1), o.wolny)
	przyCelu(zag.wejscie, 8, nazwa .. ", zagroda")
	p:gest("brawo")
	czekaj(1.2)
	-- 6: z powrotem do piłki
	krok = "druzyna"
	p:idz(if o.samo then PILKA else PILKA + V3(3, 0, 1), "prowadz")
	czekaj(1.2)
	biegnij(PILKA, o.wolny)
	przyCelu(PILKA, 7, nazwa .. ", druga piłka")
	-- HOME: gracz nagle na placu
	krok = "home"
	g.p, g.v = LD.START, ZERO
	p:idz(LD.START + V3(-6, 0, -5.5), "stoj")
	czekaj(1.2)
	sprawdz(p.widac and (p.p - g.p).Magnitude < 14, nazwa .. ": po HOME nie ma go przy graczu")
	-- koniec
	krok = "koniec"
	local bylo = M.znik
	p:znikaj()
	czekaj(4.5)
	sprawdz(#dom:GetChildren() == 0, nazwa .. ": po znikaj() coś zostało w świecie: " .. #dom:GetChildren())
	sprawdz(p.koniec == "po", nazwa .. ": pożegnanie się nie skończyło")
	M.znik = bylo
	dom:Destroy()
	return M, t
end

local function maly(jak, cel, o) -- krótka scena: gracz stoi, kamera może krążyć; zwraca przewodnika, gracza i funkcję jednej klatki
	local g = gracz(o.p or LD.START, 0)
	g:kamera()
	local dom = nowy("Folder")
	dom.Parent = swiat
	local p = Przewodnik.nowy(dom, Swiat.lobby)
	p:idz(cel, jak)
	local t = 0
	return p, g, function()
		t += DT
		g:krok(DT, nil)
		if o.krazy then
			g.kam = zawin(g.kam + o.krazy * DT)
			g:kamera()
		end
		p:klatka(t, DT, if o.sam then g.p else { p = g.p, kier = g:kier() })
	end, dom
end
local function interfejs()
	-- stoi spokojnie: gdy nikt się nie rusza, on też nie chodzi w kółko
	for _, w in { { "stoj", LD.START + V3(-6, 0, -5.5) }, { "obok", nil }, { "prowadz", PILKA } } do
		local p, g, kl, dom = maly(w[1], w[2], { sam = w[1] == "obok" })
		for _ = 1, 240 do kl() end
		local droga, x = 0, p.p
		for _ = 1, 900 do
			kl()
			droga += (p.p - x).Magnitude
			x = p.p
		end
		sprawdz(droga < 1, ("%s: gracz stoi, a Two przeszedł %.1f studa w 15 s"):format(w[1], droga))
		sprawdz(p.widac and (p.p - g.p).Magnitude < 16, w[1] .. ": nie ma go przy graczu")
		p:znikaj(true)
		sprawdz(#dom:GetChildren() == 0, w[1] .. ": znikaj(true) coś zostawiło")
		p:znikaj()
		p:pokaz(true)
		p:gest("skok")
		p:idz(PILKA, "stoj")
		kl()
	end
	-- kamera krąży wokół stojącego gracza: Two ustępuje, nie skacze
	for _, w in { { "stoj", LD.START + V3(-6, 0, -5.5) }, { "obok", nil }, { "prowadz", PILKA } } do
		local p, g, kl = maly(w[1], w[2], { krazy = 0.9 })
		for _ = 1, 120 do kl() end
		local x, naj, zasl, n = p.p, 0, 0, 0
		for _ = 1, 1000 do
			kl()
			naj = max(naj, (p.p - x).Magnitude / DT)
			x = p.p
			local F = ((g.p - Swiat.lobby():PointToObjectSpace(cam.CFrame.Position)) * V3(1, 0, 1)).Unit
			local d = p.p - g.p
			local s, b = d:Dot(F), d:Dot(V3(-F.Z, 0, F.X))
			n += 1
			if s < 0.3 and s > -11 and abs(b) < 2.6 then zasl += 1 end
		end
		sprawdz(naj < 60, ("%s, kamera krąży: %.0f studów/s"):format(w[1], naj))
		sprawdz(zasl / n < 0.03, ("%s, kamera krąży: zasłania %.0f%% czasu"):format(w[1], 100 * zasl / n))
		p:znikaj(true)
	end
	-- gracz długo nie rusza: Samouczek.luau na zmianę każe prowadzić i przywołuje Two do gracza
	do
		local p, g, kl = maly("prowadz", PILKA, { sam = true })
		local zasl, kadr, n = 0, 0, 0
		for i = 1, 2400 do
			local u = i * DT % 9.5
			if u < 6 then p:idz(PILKA, "prowadz") else p:idz(nil, "obok") end
			if u >= 6 and i % 240 == 0 then p:gest("wskazuje") end
			kl()
			if not p.p or not p.widac then continue end
			local d = p.p - g.p
			n += 1
			if d.Z > -0.3 and d.Z < 11 and abs(d.X) < 2.6 then zasl += 1 end
			if wKadrze(g, p.p + Y * 1.4) then kadr += 1 end
		end
		sprawdz(n > 2300 and zasl == 0 and kadr / n > 0.97, ("gracz stoi, Two na zmianę prowadzi i podbiega: klatek %d, zasłania %d, w kadrze %.0f%%"):format(n, zasl, 100 * kadr / n))
		p:znikaj(true)
	end
	-- pożegnanie przerwane schowaniem, schowany znika bez śladu, świat przesunięty w czasie przerwy
	local p, g, kl, dom = maly("obok", nil, {})
	for _ = 1, 60 do kl() end
	p:znikaj()
	for _ = 1, 30 do kl() end
	p:pokaz(false)
	sprawdz(#dom:GetChildren() == 0, "pokaz(false) w czasie pożegnania zostawia ślad")
	p, g, kl, dom = maly("obok", nil, {})
	p:pokaz(false)
	for _ = 1, 30 do kl() end
	sprawdz(p.widac == false, "pokaz(false) od początku, a jednak go widać")
	p:znikaj()
	sprawdz(#dom:GetChildren() == 0, "schowany po znikaj() zostawia ślad")
	p, g, kl, dom = maly("obok", nil, {})
	for _ = 1, 60 do kl() end
	p:pokaz(false)
	Swiat.kotwicz(2)
	for _ = 1, 10 do kl() end
	p:pokaz(true)
	for _ = 1, 40 do kl() end
	local w = Swiat.lobby():PointToObjectSpace(p.cien.CFrame.Position)
	sprawdz((w * V3(1, 0, 1) - p:gdzie()).Magnitude < 0.05, "po przesunięciu świata stoi w starym miejscu")
	Swiat.kotwicz(1)
	kl()
	w = Swiat.lobby():PointToObjectSpace(p.cien.CFrame.Position)
	sprawdz((w * V3(1, 0, 1) - p:gdzie()).Magnitude < 0.05, "po powrocie świata stoi w starym miejscu")
	p:znikaj(true)
	print("INTERFEJS: sprawdzony")
end

if TRYB == "test" then
	interfejs()
	local czasRazem, klatekRazem, najw = 0, 0, 0
	for _, w in {
		{ "kamera za kotkiem", {} },
		{ "kamera się nie obraca", { obraca = 0 } },
		{ "gracz przystaje", { wolny = true } },
		{ "2X SPEED", { predkosc = 34, obraca = 3 } },
		{ "kamera blisko", { dal = 0.5 } },
		{ "kamera daleko", { dal = 1.75 } },
		{ "samo miejsce kotka", { samo = true, wolny = true } },
	} do
		local suma = {}
		for nr = 1, 6 do
			for k, x in przebieg(nr, w[2]) do suma[k] = (suma[k] or 0) + (if type(x) == "number" then x else 0) end
		end
		local n = suma.klatek
		print(("%s: klatek %d, w kadrze %.0f%%, zasłania kotka %.1f%% (najdłużej %.2f s), z przodu w prowadzeniu %.0f%%, na kotku %d, na piłce %d, zasłania bramkę %.1f%% biegu, znikał %d razy, klatka średnio %.3f ms"):format(
			w[1], n, 100 * suma.kadr / n, 100 * suma.zaslania / n, suma.zaslaniaNaj * DT, 100 * suma.przed / max(1, suma.ruchu), suma.na_kotku, suma.naPilce, 100 * suma.bramka / suma.strzal, suma.znik, suma.czas * 1000 / n))
		sprawdz(suma.zaslaniaNaj * DT < 6 * 0.35, w[1] .. ": za długo stał między kamerą a kotkiem")
		sprawdz(suma.zaslania / n < 0.02, w[1] .. ": za często między kamerą a kotkiem")
		sprawdz(suma.na_kotku < 0.004 * n, w[1] .. ": wchodzi na kotka")
		sprawdz(suma.naPilce == 0, w[1] .. ": stoi na piłce")
		sprawdz(suma.bramka / suma.strzal < 0.03, w[1] .. ": zasłania bramkę")
		if not w[2].obraca or w[2].obraca > 0 then
			sprawdz(suma.kadr / n > 0.80, w[1] .. ": za rzadko w kadrze")
			sprawdz(suma.przed / max(1, suma.ruchu) > 0.75, w[1] .. ": za rzadko z przodu")
		end
		czasRazem += suma.czas
		klatekRazem += n
		najw = max(najw, suma.czasNaj)
	end
	print(("PRZEWODNIK: prób %d, błędów %d, klatka średnio %.3f ms"):format(ile, bledy, czasRazem * 1000 / klatekRazem))
	if bledy > 0 then error("próby przewodnika: " .. bledy .. " błędów", 0) end
	return
end

---------------------------------------------------------------- film: prawdziwy plac, łąka, zagroda i kotek
local Postac, Zag = RSW("Postac"), RSW("Zwierzaki/Zagroda")
cam.CFrame = Swiat.lobby() * CF(0, 12, 30)
local tlo = nowy("Folder")
tlo.Parent = workspace
local lobby = RSW("Lobby").nowe(tlo)
local boisko = RSW("Boisko").nowe(tlo, "trawa")
local NRZ = 4
lobby:mojaZagroda(NRZ) lobby:moje(NRZ)
lobby:tabliczka(NRZ, "PLAYER")
lobby:licznik(NRZ, { ile = 1, miejsca = 5, cena = 500, stac = false, klawisz = "E", moja = true })
for i = 1, 6 do if i ~= NRZ then LD.ZAGRODY[i].kolLicznika.nie = true end end
local zag = Zag.nowa(tlo, LD.ZAGRODY[NRZ])
zag:pety({ { uid = "a", id = "lis", wariant = "zwykly", rozmiar = "normal", dochod = 5 } })
local dk = require(wezel("RS/DaneKota"))
local kot = Postac.nowa({ kosci = dk.kosci, siatki = dk.siatki, barwy = dk.barwy }, tlo, false)
local bram = Postac.nowa(require(wezel("RS/DaneBramkarza/zwykla")), tlo, true)
local trening = if DRZEWO["RS/Trening"] then require(wezel("RS/Trening")) else nil
local nrK, nastK = 0, 0
przebieg(NRZ, { postoj = POSTOJ, klatka = function(p, g, t, krok, ma, pilka)
	if t < FILM_OD or t > FILM_DO then return end
	if t + 1e-6 < nastK then return end
	nastK = max(nastK, FILM_OD) + 1 / FPS
	if krok == "scena" then return end
	local C = Swiat.lobby()
	local e = t - (g.kop or -9)
	kot:ustaw(C * CF(g.p) * CFrame.Angles(0, g.kat, 0), { t = t, dt = 1 / FPS, bieg = g.bieg, faza = g.faza, ped = g.v, stopa = 0, zamach = if e > 0.7 and e < 0.9 then (e - 0.7) * 5 else 0, kop = if e < 0.36 then 1 - e / 0.36 else 0 })
	bram:ustaw(Swiat.pas(1) * CF(BD.BRAMKA.Position + V3(0, 0, 1.6)) * CFrame.Angles(0, pi, 0), { t = t, dt = 1 / FPS, broni = 1 })
	Swiat.ustaw(g.p, 1 / FPS)
	lobby:ustaw(t, 1 / FPS, { gracz = g.p })
	zag:ustaw(t, 1 / FPS)
	if boisko.ustawPilke then boisko:ustawPilke((if ma then g.p + g:kier() * 2.4 else PILKA) - V3(0, 0, LD.Z[1]) + Y * BD.RP, CFrame.Angles(-g.faza, 0, 0)) end
	-- do kadru idzie tylko to, co kamera może widzieć
	local widoczne = {}
	local oko, przod = cam.CFrame.Position, cam.CFrame.LookVector
	for _, r in { tlo, swiat } do for _, d in r:GetDescendants() do
		if d._klasa == "MeshPart" or d._klasa == "Part" then
			local x = d.CFrame.Position - oko
			local rr = d.Size.Magnitude / 2
			if x:Dot(przod) > -rr and (x.Magnitude < 230 + rr) then table.insert(widoczne, d) end
		end
	end end
	nrK += 1
	print(("KADR %d %.3f %s"):format(nrK, t, krok))
	zrzut({ { GetDescendants = function() return widoczne end } }, nrK / 100, cam.CFrame, 50)
end })
