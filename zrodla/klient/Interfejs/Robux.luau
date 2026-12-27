-- Sklep za Robux: baner z kulą ROYAL ORB, sześć kart z szansami i zarobkiem, paczki 1, 5 i 10 kul, kule gracza, cztery przepustki. Oferta: wspolne/Oferta.luau, zakupy po stronie serwera: serwer/Zakupy.luau.
-- Klient tylko pyta i pokazuje: kule i przepustki pojawiają się dopiero ze stanu z serwera. Szanse, ceny i oszczędność liczą się z oferty i prawdziwych cen, nic nie jest wpisane ręcznie.
-- Zasady Roblox (płatne losowanie): wszystkie sześć szans widać nad przyciskami kupna bez klikania, a 2X LUCK ma DETAILS z szansami przed i po.
--   r = Robux.nowy(gui, f);  r:stan(st, klucze);  r:pokazGuzik(tak);  r:dopasuj(wysokosc, szerokosc, dotyk);  r:klatka(t);  r:otworz("kula" | "przepustki");  r:zamknij();  r.otwarte
--   f: { akcja(nazwa, …) → ok, wynik;  zmiana() po otwarciu i zamknięciu;  plecak() otwiera zakładkę zwierzaków | nil;  dzwiek(co, nr) | nil }
-- Ruch: tylko położenie, wielkość i krycie. Lista przycina to, co wystaje, a obróconych elementów Roblox nie przycina, więc promienie to trzy przenikające się obrazki.
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Pokaz = require(script.Parent:WaitForChild("RobuxPokaz"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local Oferta = require(Crycket:WaitForChild("Oferta"))
local UO, US, U2, V2, RGB = UDim2.fromOffset, UDim2.fromScale, UDim2.new, Vector2.new, Color3.fromRGB
local sin, min, max, floor, clamp, pi = math.sin, math.min, math.max, math.floor, math.clamp, math.pi
local K = Enum.KeyCode
local skrot, obraz, guzik, daj, ROBUX = Liczby.skrot, Pokaz.obraz, Pokaz.guzik, Pokaz.daj, Pokaz.ROBUX
local R = {}
R.__index = R
local SZER, WYS = 992, 456 -- okno 248 × 114 pikseli rysunku
local LX, LY, LS, LW = 28, 36, 936, 392 -- pole listy; każda z dwóch części ma dokładnie jego wysokość
local KARTY, KUP = 132, 316 -- góra kart i przycisków kupna; baner zaczyna się od 0
local ORB = V2(468, 62) -- środek kuli na banerze
local NARAZ = 10 -- najwięcej kul otwieranych naraz (tak samo pilnuje serwer)
local CZEKAJ = 45 -- po zakupie: po tylu sekundach przestajemy blokować przyciski, kule i tak dojdą
local TUSZ = B.ATRAMENT
local PISMO = 10.24 * B.WIERSZ / 12.5 -- TextSize na jeden Px, jak w B.rowny
local WZKUP = { kula1 = "kup1", kula5 = "kup5", kula10 = "kup10" }
local function los(i, s) local x = sin(i * 127.1 + s * 311.7) * 43758.5453 return x - floor(x) end -- stałe „losowe” 0–1
local function bezZer(s) return if s:find(".", 1, true) then (s:gsub("0+$", ""):gsub("%.$", "")) else s end
-- szansa jako procent z pięcioma cyframi znaczącymi (Roblox: zaokrąglenie najwcześniej cztery miejsca za pierwszą cyfrą)
local function procent(p)
	local x = 100 * p
	if x <= 0 then return "0%" end
	return bezZer(string.format("%." .. clamp(4 - floor(math.log10(x) + 1e-9), 0, 12) .. "f", x)) .. "%"
end
R.procent = procent
local function wiersze(tekst, szer, px) -- łamie tekst na wiersze tej szerokości
	local w, b = {}, ""
	for s in tekst:gmatch("%S+") do
		local n = if b == "" then s else b .. " " .. s
		if b ~= "" and B.szer(n, px) > szer then
			table.insert(w, b)
			b = s
		else
			b = n
		end
	end
	if b ~= "" then table.insert(w, b) end
	return w
end
local function cyfry(rodzic, tekst, x, y, z) -- wielkie rysowane cyfry, środek w (x, y); piksele zawsze co 4 jednostki
	local szer = 0
	for c in tekst:gmatch(".") do szer += Pokaz.miara("c" .. (if c == "." then "k" elseif c == "%" then "p" else c)) - 4 end -- obrysy sąsiadów się nakładają
	x -= floor((szer + 4) / 8) * 4
	for c in tekst:gmatch(".") do
		local n = "c" .. (if c == "." then "k" elseif c == "%" then "p" else c)
		obraz(rodzic, n, { Name = "Cyfra", AnchorPoint = V2(0, 0.5), Position = UO(x, y), ZIndex = z })
		x += Pokaz.miara(n) - 4
	end
end
local uslugi = {}
local function usluga(n) -- dopiero przy pierwszym użyciu: zakupów nie potrzebuje nikt, kto nie otworzył sklepu
	uslugi[n] = uslugi[n] or game:GetService(n)
	return uslugi[n]
end

---------------------------------------------------------------- przycisk na ekranie gry; samo okno buduje się przy pierwszym otwarciu
function R.nowy(gui, f)
	local s = setmetatable({ gui = gui, f = f, otwarte = false, st = {}, wpisy = {}, dotyk = false }, R)
	for _, l in { { Oferta.KULA.paczki, "produkt", "Product" }, { Oferta.PRZEPUSTKI, "przepustka", "GamePass" } } do
		for _, x in l[1] do s.wpisy[x.id] = { x = x, numer = x[l[2]], typ = l[3], stan = "nowy", losowe = l[3] == "Product" or x.losowe == true } end
	end
	local g = guzik(gui, "slot", { Name = "SklepGuzik", Visible = false, ZIndex = 2 })
	s.guz = g
	s.guzK = obraz(g, "kula_m", { Name = "Kula", Position = UO(44, 36), ZIndex = 3 })
	B.napis(g, { Name = "Napis", Text = "SHOP", Px = 3, Position = UO(44, 76), ZIndex = 4 })
	s.guzKl = B.klawisz(g, "B", { Position = UO(84, 4), ZIndex = 6 })
	s.guzN = obraz(g, "ile", { Name = "Ile", Position = UO(8, 8), ZIndex = 6, Visible = false }) -- nieotwarte kule czekają
	s.guzNT = B.napis(s.guzN, { Name = "Napis", Text = "", Px = 3, Szer = 40, Position = US(0.52, 0.52) })
	B.palec(g, 92, 96)
	s.kG = B.kontekst("SklepRobux", 2000)
	B.akcja(s.kG, "Otworz", { K.B, K.DPadUp }, g):Connect(function() if os.clock() - (s.zmiana or 0) > 0.2 then s:otworz() end end)
	s.k = B.kontekst("Robux", 2300)
	return s
end
function R:pokazGuzik(tak) -- na placu, bez otwartego okna
	self.guz.Visible = tak and not self.otwarte
	self.kG.Enabled = self.guz.Visible
end

---------------------------------------------------------------- budowa okna
function R:_buduj()
	local s = self
	local dom = B.ramka(s.gui, { Name = "Robux", Size = US(1, 1), Visible = false, ZIndex = 25 })
	s.dom = dom
	local tlo = B.nowy("TextButton", { Name = "Tlo", Text = "", AutoButtonColor = false, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = US(0.5, 0.5), Size = U2(2, 800, 2, 800), BackgroundColor3 = RGB(18, 8, 40), BackgroundTransparency = 0.35, BorderSizePixel = 0 }, dom)
	tlo.Activated:Connect(function() s:zamknij() end)
	local o = obraz(dom, "okno", { Name = "Rama", Position = U2(0.5, 0, 0.5, 8), SelectionGroup = true })
	for _, k in { "Up", "Down", "Left", "Right" } do o["SelectionBehavior" .. k] = Enum.SelectionBehavior.Stop end
	B.nowy("TextButton", { Name = "Pod", Text = "", BackgroundTransparency = 1, Size = US(1, 1), AutoButtonColor = false, Selectable = false, ZIndex = 0 }, o)
	s.rama, s.sk = o, B.nowy("UIScale", {}, o)
	s.zam = B.guzik(o, "BtnClose", { Name = "Zamknij", Position = U2(1, -20, 0, 14), ZIndex = 8 })
	B.palec(s.zam, 84, 84)
	B.akcja(s.k, "Zamknij", { K.B, K.Q, K.Tab, K.ButtonB }, s.zam):Connect(function() s:wstecz() end)
	s.zakladki = {}
	for i, z in { { "kula", "ROYAL ORB" }, { "przepustki", "2X PASSES" } } do
		local b = guzik(o, "zakl2", { Name = "Zakl_" .. z[1], Position = UO(156 + (i - 1) * 216, 8), ZIndex = 6 })
		B.napis(b, { Name = "Napis", Text = z[2], Px = 4, Szer = 200, Position = US(0.5, 0.52) })
		B.palec(b, 0, 68)
		B.klik(b, function() s:_przejdz(z[1]) end)
		s.zakladki[z[1]] = b
	end
	for n, x in { Lewo = { K.ButtonL1, "kula" }, Prawo = { K.ButtonR1, "przepustki" } } do
		B.akcja(s.k, n, { x[1] }):Connect(function() if not s.pokaz.otwarte and not s.det then s:_przejdz(x[2], true) end end)
	end
	local l = B.przewijana(o, { Name = "Lista", Position = UO(LX, LY), Size = UO(LS + 8, LW), CanvasSize = UO(0, 2 * LW), ScrollBarThickness = 6, ZIndex = 3 })
	s.lista = l
	l:GetPropertyChangedSignal("CanvasPosition"):Connect(function() s:_ktoraCzesc() end)
	s.czKula = B.ramka(l, { Name = "Kula", Size = UO(LS, LW) })
	s.czPrz = B.ramka(l, { Name = "Przepustki", Size = UO(LS, LW), Position = UO(0, LW) })
	s:_baner(s.czKula)
	s:_karty(s.czKula)
	s:_paczki(s.czKula)
	s:_przepustki(s.czPrz)
	s.uwagaO = obraz(o, "mata", { Name = "Uwaga", Position = U2(0.5, 0, 1, -32), ZIndex = 9, Visible = false })
	s.uwagaT = B.napis(s.uwagaO, { Name = "Napis", Text = "", Px = 4, Szer = 680, Position = US(0.5, 0.52) })
	s.pokaz = Pokaz.nowy(s.gui, {
		dzwiek = s.f.dzwiek,
		otworz = function(ile) s:_otworzKule(ile) end,
		zamknieto = function() s:_zaznacz() end,
	})
	s.zbudowane = true
	s:_miary()
end

function R:_baner(r)
	local s = self
	local b = obraz(r, "baner", { Name = "Baner", AnchorPoint = V2(0, 0), ClipsDescendants = true })
	s.prom = {}
	for i = 1, 3 do s.prom[i] = obraz(b, "promienie" .. i, { Name = "Promienie" .. i, Position = UO(ORB.X, ORB.Y), ImageTransparency = 0.5, ImageColor3 = B.ZLOTO, ZIndex = 1 }) end
	s.iskry = {}
	for i = 1, 14 do s.iskry[i] = B.obraz(b, "kostkaM", { Name = "Iskra" .. i, ZIndex = if i % 3 == 0 then 6 else 2 }) end
	-- zwierzaki: zwykłe z tyłu, KITSUNE z przodu; każdy podskakuje we własnym tempie
	s.ban = {}
	for i, w in { { "wilk", 396, 62, 2 }, { "panda", 312, 82, 3 }, { "pingwin", 366, 88, 4 }, { "pegaz", 548, 56, 2 }, { "gryf", 572, 86, 3 } } do
		s.ban[i] = { n = obraz(b, w[1], { Name = w[1], Position = UO(w[2], w[3]), ZIndex = w[4] }), x = w[2], y = w[3], f = i * 1.3 }
	end
	table.insert(s.ban, { n = obraz(b, "kitsune_b", { Name = "kitsune", Position = UO(660, 62), ZIndex = 5 }), x = 660, y = 62, f = 0 })
	s.kula = obraz(b, "kula_d", { Name = "Kula", Position = UO(ORB.X, ORB.Y), ZIndex = 5 })
	obraz(b, "logo1", { Name = "Logo1", AnchorPoint = V2(0, 0), Position = UO(16, 6), ZIndex = 7 })
	obraz(b, "logo2", { Name = "Logo2", AnchorPoint = V2(0, 0), Position = UO(16, 56), ZIndex = 7 })
	obraz(b, "korona", { Name = "Korona", Position = UO(200, 84), ZIndex = 7 })
	B.napis(b, { Name = "Pod", Text = #Oferta.PETY .. " EXCLUSIVE PETS", Px = 3, Do = "Left", Position = UO(16, 118), ZIndex = 7 })
	-- kule gracza
	local p = obraz(b, "skrytka", { Name = "Skrytka", AnchorPoint = V2(0, 0), Position = UO(730, 4), ZIndex = 7 })
	s.skr = p
	B.napis(p, { Name = "Tytul", Text = "YOUR ORBS", Px = 3, Szer = 180, Position = UO(100, 20), TextColor3 = B.ZLOTO, ZIndex = 2 })
	s.skrK = obraz(p, "kula_m", { Name = "Kula", Position = UO(40, 60), ZIndex = 2 })
	s.skrN = B.napis(p, { Name = "Ile", Text = "x0", Px = 4, Szer = 74, Position = UO(42, 97), ZIndex = 3 })
	s.skrP = {}
	for i = 1, 2 do s.skrP[i] = B.rowny(p, { Name = "Pusto" .. i, Text = "", Px = 3, Szer = 120, Position = UO(136, 38 + 22 * i), TextColor3 = B.LILA, ZIndex = 2 }) end
	s.otw = {}
	for i, g in { "guzG_28", "guzZ_28" } do
		local x = guzik(p, g, { Name = "Otworz" .. i, Position = UO(136, if i == 1 then 52 else 93), ZIndex = 3, Visible = false })
		s.otw[i] = { g = x, t = B.napis(x, { Name = "Napis", Text = "", Px = 3, Szer = 104, Position = US(0.5, 0.53) }) }
		B.klik(x, function() if s.otw[i].f then s.otw[i].f() end end)
	end
end

function R:_karty(r)
	local s = self
	s.karty = {}
	for i, p in Oferta.PETY do
		local n = obraz(r, "karta_" .. p.rzadkosc, { Name = "Karta_" .. p.id, AnchorPoint = V2(0, 0), Position = UO(2 + (i - 1) * 156, KARTY), ZIndex = 2 })
		B.napis(n, { Name = "Rzadkosc", Text = Katalog.RZADKOSCI[p.rzadkosc].nazwa, Px = 3, Szer = 134, Obrys = 0, TextColor3 = TUSZ, Position = UO(76, 23), ZIndex = 4 })
		local z = obraz(n, p.id, { Name = "Obraz", Position = UO(76, 67), ZIndex = 3 })
		cyfry(B.ramka(n, { Name = "Szansa", Size = US(1, 1), ZIndex = 5 }), bezZer(string.format("%.4f", p.procent)) .. "%", 76, 96, 1)
		local a, b = p.nazwa:upper():match("^(%S+)%s+(.+)$")
		B.rowny(n, { Name = "Nazwa1", Text = a or p.nazwa:upper(), Px = 3, Szer = 146, Obrys = 0, Position = UO(76, 125), ZIndex = 4 })
		B.rowny(n, { Name = "Nazwa2", Text = b or "", Px = 3, Szer = 146, Obrys = 0, Position = UO(76, 143), ZIndex = 4 })
		s.karty[p.id] = { n = n, z = z, d = B.napis(n, { Name = "Dochod", Text = "", Px = 3, Szer = 140, Obrys = 0, TextColor3 = B.ZIELEN, Position = UO(76, 162), ZIndex = 4 }), y = 67, f = i }
	end
end

function R:_paczki(r)
	local s = self
	s.pacz = {}
	local x = 0
	-- środek stosu kul, środek napisów, układ kul w stosie
	local WZOR = {
		kula1 = { 44, 146, { { 0, 0 } } },
		kula5 = { 58, 200, { { -18, -4 }, { 18, -4 }, { 0, 8 } } },
		kula10 = { 84, 270, { { -40, -2 }, { 40, -2 }, { -20, -10 }, { 20, -10 }, { 0, 6 } } },
	}
	for _, p in Oferta.KULA.paczki do
		local w = WZOR[p.id]
		local g = guzik(r, WZKUP[p.id], { Name = "Kup_" .. p.id, AnchorPoint = V2(0, 0), Position = UO(x, KUP), ZIndex = 3 })
		local szer = Pokaz.miara(WZKUP[p.id])
		x += szer + 8
		for i, m in w[3] do obraz(g, "kula_m", { Name = "Kula" .. i, Position = UO(w[1] + m[1], 40 + m[2]), ZIndex = 2 + i }) end
		local duza = p.id == "kula10"
		local pole = 2 * (szer - w[2]) - 16 -- tyle miejsca na napisy
		local y = { g = g, szer = pole, okno = B.ramka(g, { Name = "Blask", Position = UO(8, 16), Size = UO(szer - 16, 44), ClipsDescendants = true, ZIndex = 2 }) }
		B.napis(g, { Name = "Napis", Text = p.ile .. (if p.ile == 1 then " ORB" else " ORBS"), Px = if duza then 5 else 4, Grube = duza, Szer = pole, Position = UO(w[2], 27), ZIndex = 8 })
		y.c = B.rowny(g, { Name = "Cena", Text = "", Px = if duza then 5 else 4, Szer = pole, Position = UO(w[2], 53), ZIndex = 8 })
		if p.ile > 1 then
			y.w = obraz(r, "wstazka", { Name = "Oszczedzasz_" .. p.id, Position = UO(x - 8 - 54, KUP - 1), ZIndex = 6, Visible = false })
			y.wT = B.napis(y.w, { Name = "Napis", Text = "", Px = 3, Szer = 108, Obrys = 0, Position = US(0.52, 0.54) })
		end
		if duza then y.po = B.obraz(y.okno, "polysk", { Name = "Polysk", ImageTransparency = 0.55, Position = UO(-60, 22) }) end
		B.klik(g, function() s:_kup(p.id) end)
		s.pacz[p.id] = y
	end
end

function R:_przepustki(r)
	local s = self
	B.napis(r, { Name = "Naglowek", Text = "BUY ONCE, KEEP FOREVER", Px = 4, Grube = true, Szer = 900, TextColor3 = B.ZLOTO, Position = UO(LS / 2, 20) })
	s.kraj = {}
	for i = 1, 3 do s.kraj[i] = B.rowny(r, { Name = "Kraj" .. i, Text = "", Px = 3, Szer = 450, Position = UO(704, 278 + 24 * i), TextColor3 = B.LILA, Visible = false }) end
	s.prz = {}
	for i, p in Oferta.PRZEPUSTKI do
		local n = obraz(r, "karta_" .. p.id, { Name = "Przepustka_" .. p.id, AnchorPoint = V2(0, 0), ZIndex = 2 })
		local y = { n = n, ik = obraz(n, "i_" .. p.id, { Name = "Ikona", Position = UO(80, 74), ZIndex = 3 }), f = i * 1.7 }
		y.x2 = obraz(n, "x2", { Name = "Razy", Position = UO(80, 134), ZIndex = 4 })
		B.napis(n, { Name = "Nazwa", Text = p.nazwa, Px = 4, Do = "Left", Szer = 280, Position = UO(172, 33), ZIndex = 3 })
		-- pierwsze zdanie: co daje; następne: czego nie daje albo gdzie działa inaczej, na żółto, żeby nikt go nie przeoczył
		local pierwsze, reszta = p.opis:upper():match("^(.-%.)%s+(.+)$")
		local wy = 58
		for q, zd in { pierwsze or p.opis:upper(), reszta } do
			for _, w in wiersze(zd, 278, 3) do
				B.rowny(n, { Name = "Opis", Text = w, Px = 3, Do = "Left", Obrys = 0, Position = UO(174, wy), TextColor3 = if q == 1 then B.BIEL else B.ZLOTO, ZIndex = 3 })
				wy += 18
			end
		end
		y.wz, y.wzS = if p.losowe then "guzG_40" else "guzG_60", if p.losowe then "guzS_40" else "guzS_60"
		y.g = guzik(n, y.wz, { Name = "Kup", AnchorPoint = V2(1, 1), Position = UO(454, 164), ZIndex = 4 })
		y.szer = Pokaz.miara(y.wz) - 16
		y.c = B.rowny(y.g, { Name = "Cena", Text = "", Px = 4, Szer = y.szer, Position = US(0.5, 0.53), ZIndex = 2 })
		B.palec(y.g, 0, 64)
		B.klik(y.g, function() s:_kup(p.id) end)
		if p.losowe then
			y.d = guzik(n, "guzB_28", { Name = "Szczegoly", AnchorPoint = V2(0, 1), Position = UO(174, 164), ZIndex = 4 })
			B.napis(y.d, { Name = "Napis", Text = "DETAILS", Px = 3, Szer = 106, Position = US(0.5, 0.53) })
			B.palec(y.d, 0, 64)
			B.klik(y.d, function() s:_szczegoly(true) end)
		end
		y.ma = B.ramka(n, { Name = "Mam", AnchorPoint = V2(1, 1), Position = UO(454, 164), Size = UO(170, 48), Visible = false, ZIndex = 4 })
		B.obraz(y.ma, "ptaszek_m", { Position = UO(30, 24) })
		B.napis(y.ma, { Name = "Napis", Text = "OWNED", Px = 4, TextColor3 = B.ZIELEN, Position = UO(106, 25) })
		s.prz[p.id] = y
	end
end

---------------------------------------------------------------- DETAILS: szanse z 2X LUCK i bez, liczone tymi samymi wzorami co na serwerze
local DZIALY = { { "PETY", "PETS" }, { "WARIANTY", "VARIANTS" }, { "ROZMIARY", "SIZES" } }
function R.szanse(dzial, strefa, szcz) -- → { { nazwa, p } }
	local w = {}
	local pety = Wzory.szanseStrefy(strefa, szcz)
	if dzial == "PETY" then
		for i, x in pety do w[i] = { Katalog.wg.PETY[x.id].nazwa:upper(), x.p } end
		return w
	end
	local id, p0 = nil, 0 -- losowania są niezależne, więc wystarczy zsumować jeden wymiar u jednego zwierzaka: najczęstszego, bo przy dużym szczęściu najzwyklejszy może mieć 0
	for _, x in pety do if x.p > p0 then id, p0 = x.id, x.p end end
	for i, a in Katalog[dzial] do
		local p = 0
		for _, b in Katalog[if dzial == "WARIANTY" then "ROZMIARY" else "WARIANTY"] do
			p += if dzial == "WARIANTY" then Wzory.prawdopodobienstwo(id, a.id, b.id, szcz) else Wzory.prawdopodobienstwo(id, b.id, a.id, szcz)
		end
		w[i] = { if a.nazwa ~= "" then a.nazwa elseif dzial == "WARIANTY" then "NO VARIANT" else "NORMAL", p / p0 * (1 - Wzory.TAJNE) }
	end
	return w
end
function R:_budujSzczegoly()
	local s = self
	local d = B.ramka(s.rama, { Name = "Szczegoly", Position = UO(LX, LY), Size = UO(LS + 8, LW), BackgroundTransparency = 0, BackgroundColor3 = RGB(30, 16, 66), ZIndex = 7, SelectionGroup = true })
	B.nowy("TextButton", { Name = "Pod", Text = "", BackgroundTransparency = 1, Size = US(1, 1), AutoButtonColor = false, Selectable = false, ZIndex = 0 }, d)
	local o = { dom = d, strefa = 1, dzial = "PETY", w = {}, dz = {}, kol = {} }
	s.detO = o
	B.napis(d, { Name = "Tytul", Text = "WHAT 2X LUCK CHANGES", Px = 5, Grube = true, TextColor3 = B.ZLOTO, Position = UO(LS / 2, 26) })
	for i, w in { { "BtnBack", -1 }, { "BtnNext", 1 } } do
		local g = B.guzik(d, w[1], { Name = if i == 1 then "Wstecz" else "Dalej", Position = UO(44 + (i - 1) * 372, 74), ZIndex = 3 })
		B.palec(g, 70, 66)
		B.klik(g, function()
			o.strefa = (o.strefa - 1 + w[2]) % #Katalog.STREFY + 1
			s:_liczSzczegoly()
		end)
	end
	o.kraina = B.napis(d, { Name = "Kraina", Text = "", Px = 4, Szer = 300, Position = UO(230, 75) })
	for i, z in DZIALY do
		local g = guzik(d, "guzS_40", { Name = "Dzial_" .. z[1], Position = UO(532 + (i - 1) * 164, 74), ZIndex = 3 })
		B.napis(g, { Name = "Napis", Text = z[2], Px = 3, Szer = 148, Position = US(0.5, 0.53) })
		B.palec(g, 0, 64)
		B.klik(g, function()
			o.dzial = z[1]
			s:_liczSzczegoly()
		end)
		o.dz[z[1]] = g
	end
	for i, z in { { "", 40, "Left" }, { "", 560, "Right" }, { "", 896, "Right" } } do
		o.kol[i] = B.rowny(d, { Name = "Kolumna" .. i, Text = z[1], Px = 3, Szer = 300, Do = z[3], Position = UO(z[2], 114), TextColor3 = B.LILA })
	end
	local ile = #Katalog.ROZMIARY -- wierszy tyle, żeby zmieściła się każda lista w całości: szanse muszą być podane wszystkie
	for _, x in Katalog.STREFY do ile = max(ile, #Wzory.szanseStrefy(x.id, 1)) end
	local krok = min(26, floor(224 / ile))
	for i = 1, ile do
		local n = B.ramka(d, { Name = "Wiersz" .. i, Position = UO(24, 126 + (i - 1) * krok), Size = UO(888, krok - 2), BackgroundTransparency = if i % 2 == 1 then 0 else 0.5, BackgroundColor3 = RGB(48, 28, 98) })
		local function pole(nazwa, x, gdzie, barwa) return B.rowny(n, { Name = nazwa, Text = "", Px = 3, Szer = 330, Do = gdzie, Position = UO(x, krok / 2), TextColor3 = barwa }) end
		o.w[i] = { n = n, a = pole("Nazwa", 16, "Left", B.BIEL), b = pole("Przed", 536, "Right", B.BIEL), c = pole("Po", 872, "Right", B.ZIELEN) }
	end
	o.pod = B.rowny(d, { Name = "Podpis", Text = "", Px = 3, Szer = 700, Do = "Left", Position = UO(24, 353), TextColor3 = B.BIEL })
	B.rowny(d, { Name = "Zaokraglenie", Text = "PROBABILITIES ARE ROUNDED.", Px = 3, Szer = 700, Do = "Left", Position = UO(24, 375), TextColor3 = B.LILA })
	o.wroc = guzik(d, "guzB_40", { Name = "Wroc", Position = UO(832, 366), ZIndex = 3 })
	B.napis(o.wroc, { Name = "Napis", Text = "BACK", Px = 4, Position = US(0.5, 0.53) })
	B.palec(o.wroc, 0, 64)
	B.klik(o.wroc, function() s:_szczegoly(false) end)
end
function R:_liczSzczegoly()
	local o, st = self.detO, self.st
	local strefa = Katalog.STREFY[o.strefa]
	local ma = st.przepustki and st.przepustki.szczescie2
	local razy = Oferta.wg.PRZEPUSTKI.szczescie2.razy
	local skill = Katalog.wg.SKILLE[st.skill or ""] or Katalog.SKILLE[1]
	local baza = strefa.maks * skill.szczescie -- pełny pasek szczęścia tej krainy i założony skill
	o.kraina.Text = strefa.nazwa
	o.kol[2].Text, o.kol[3].Text = if ma then "WITHOUT" else "NOW", if ma then "YOU HAVE NOW" else "WITH 2X LUCK"
	for id, g in o.dz do daj(g, if id == o.dzial then "guzZ_40" else "guzS_40") end
	local a, b = R.szanse(o.dzial, strefa.id, baza), R.szanse(o.dzial, strefa.id, razy * baza)
	for i, w in o.w do
		w.n.Visible = a[i] ~= nil
		if a[i] then w.a.Text, w.b.Text, w.c.Text = a[i][1], procent(a[i][2]), procent(b[i][2]) end
	end
	o.pod.Text = "FULL BAR AND YOUR SKILL: LUCK x" .. skrot(baza) .. " BECOMES x" .. skrot(razy * baza)
end
function R:_szczegoly(tak)
	if tak and not self.detO then self:_budujSzczegoly() end
	if not self.detO then return end
	self.det = tak
	self.detO.dom.Visible = tak
	if tak then
		self.detO.strefa = 1
		for i, x in Katalog.STREFY do if Wzory.czyGol(self.st, x.id) then self.detO.strefa = i end end -- najdalsza kraina, w której gracz już strzela gole
		self:_liczSzczegoly()
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = if tak then self.detO.wroc else self.prz.szczescie2.d end
end

---------------------------------------------------------------- ceny i zakup
-- stan wpisu: "nowy", "laduje", "gotowe", "wkrotce" (brak numeru poza Studio), "blad" (cena nie przyszła), "niema" (wyłączone w Creator Dashboard)
function R:_ceny()
	local studio = usluga("RunService"):IsStudio()
	for _, w in self.wpisy do
		if w.stan == "gotowe" or w.stan == "laduje" then continue end
		if w.numer == 0 then
			w.stan, w.cena = if studio then "gotowe" else "wkrotce", if studio then w.x.robux else nil
			continue
		end
		w.stan = "laduje"
		task.spawn(function() -- wszystkie naraz, żeby nie czekać na nie po kolei
			local M = usluga("MarketplaceService")
			local ok, i = pcall(M.GetProductInfoAsync, M, w.numer, Enum.InfoType[w.typ])
			if ok and type(i) == "table" and i.IsForSale == false then
				w.stan = "niema"
			elseif ok and type(i) == "table" and type(i.PriceInRobux) == "number" then
				w.stan, w.cena = "gotowe", i.PriceInRobux
			else
				w.stan = "blad"
			end
			self:_odswiez()
		end)
	end
end
function R:_losowe() -- "tak" | "nie" (zakaz w kraju gracza) | "?" (jeszcze nie wiadomo: serwer też nie sprzeda)
	local st = self.st
	if st.losoweZakaz == true or st.losoweWolno == false and st.losoweZakaz == nil then return "nie" end
	return if st.losoweWolno == true then "tak" else "?"
end
function R:_koniecOkna(numer, kupil) -- zamknęło się okno Robloxa; służy tylko do odblokowania przycisków, niczego nie przyznaje
	local c = self.czeka
	if not c or c.numer ~= numer or c.etap ~= "okno" then return end
	if not kupil then
		self.czeka = nil
		self:_odswiez()
		return self:powiedz("Nothing was bought", B.BIEL)
	end
	c.etap = "dostawa"
	self:_odswiez()
	task.delay(CZEKAJ, function()
		if self.czeka ~= c then return end
		self.czeka = nil
		self:_odswiez()
		self:powiedz(if c.paczka then "Your orbs are on the way" else "Your pass is on the way", B.ZLOTO)
	end)
end
function R:_podlacz()
	if self.podlaczone then return end
	self.podlaczone = true
	local M = usluga("MarketplaceService")
	local ja = game:GetService("Players").LocalPlayer
	M.PromptProductPurchaseFinished:Connect(function(userId, numer, kupil) if userId == ja.UserId then self:_koniecOkna(numer, kupil) end end)
	M.PromptGamePassPurchaseFinished:Connect(function(gracz, numer, kupil) if gracz == ja then self:_koniecOkna(numer, kupil) end end)
end
function R:_kup(id)
	local w = self.wpisy[id]
	if self.czeka or self.otwiera then return end
	if self.st.przepustki and self.st.przepustki[id] then return end
	if w.stan == "wkrotce" then return self:powiedz("Coming soon", B.ZLOTO) end
	if w.stan == "niema" then return self:powiedz("Not for sale right now", B.BIEL) end
	if w.stan == "blad" then -- stuknięcie próbuje jeszcze raz
		self:_ceny()
		return self:_odswiez()
	end
	if w.stan ~= "gotowe" then return end
	if w.losowe and self:_losowe() ~= "tak" then return self:powiedz("Checking your region. Try again in a moment", B.BIEL) end
	local paczka = Oferta.wg.PACZKI[id]
	local c = { id = id, numer = w.numer, paczka = paczka, etap = "pytam", bylo = self.st.kule or 0 }
	self.czeka = c
	self:_odswiez()
	task.spawn(function()
		local bezBledu, ok, x = pcall(self.f.akcja, "kule", if w.numer == 0 then "proba" else "kup", id)
		if self.czeka ~= c then return end -- stan z serwera był szybszy: już po wszystkim
		if not bezBledu or not ok then
			self.czeka = nil
			self:_odswiez()
			return self:powiedz(if bezBledu and type(x) == "string" then x else "Try again", B.CZERWIEN)
		end
		if w.numer == 0 then -- zakup próbny w Studio
			c.etap = "okno"
			return self:_koniecOkna(0, true)
		end
		c.etap = "okno"
		self:_podlacz()
		self:_odswiez()
		local M = usluga("MarketplaceService")
		if not pcall(if paczka then M.PromptProductPurchase else M.PromptGamePassPurchase, M, game:GetService("Players").LocalPlayer, w.numer) then
			self.czeka = nil
			self:_odswiez()
			self:powiedz("Try again", B.CZERWIEN)
		end
	end)
end

---------------------------------------------------------------- otwieranie kul
function R:_wolne() -- ile zwierzaków jeszcze się zmieści (tak samo liczy serwer)
	local st = self.st
	return max(0, (st.miejsca or 0) - #(st.zagroda or {})) + max(0, Katalog.PLECAK - #(st.plecak or {}))
end
function R:_otworzKule(ile)
	if self.otwiera then return end
	ile = min(ile, NARAZ, self.st.kule or 0)
	if ile < 1 then return end
	if self:_wolne() < ile then
		self.pokaz:zamknij()
		return self:powiedz("Your bag is full. Make room first", B.CZERWIEN)
	end
	self.otwiera = true
	self:_odswiez()
	task.spawn(function()
		local bezBledu, ok, w = pcall(self.f.akcja, "kule", "otworz", ile)
		self.otwiera = false
		self:_odswiez()
		if bezBledu and ok and type(w) == "table" and w.zwierzaki and #w.zwierzaki > 0 then
			if self.otwarte then self.pokaz:otworz(w.zwierzaki, w.kule or 0) end -- kto zdążył wyjść, ma zwierzaki w plecaku bez pokazu
		else
			self.pokaz:zamknij()
			self:powiedz(if bezBledu and type(w) == "string" then w else "Try again", B.CZERWIEN)
		end
	end)
end

---------------------------------------------------------------- stan
local OD_CZEGO = { "kule", "przepustki", "najlepszy", "losoweWolno", "losoweZakaz", "miejsca", "zagroda", "plecak", "skill", "sila" }
function R:stan(st, klucze)
	self.st = st
	local c = self.czeka
	local kule = st.kule or 0
	self.guzN.Visible, self.guzNT.Text = kule > 0, if kule > 99 then "99+" else tostring(kule)
	if not self.zbudowane then return end
	if c and c.paczka and kule > c.bylo then
		self.czeka = nil
		self:_odswiez()
		if self.otwarte then self.pokaz:kupione(kule - c.bylo) end
		return
	elseif c and not c.paczka and st.przepustki and st.przepustki[c.id] then
		self.czeka = nil
		self:_odswiez()
		self:powiedz(Oferta.wg.PRZEPUSTKI[c.id].nazwa .. " is yours!", B.ZIELEN)
		B.podskok(self.prz[c.id].ma, 1.4)
		if self.f.dzwiek then self.f.dzwiek("przepustka") end
		self:_zaznacz()
		return
	end
	if not self.otwarte then return end
	if klucze == nil or klucze == st then return self:_odswiez() end
	for _, k in OD_CZEGO do if klucze[k] ~= nil then return self:_odswiez() end end -- monety zmieniają się co chwilę, a sklep od nich nie zależy
end
function R:_cenaTekst(id) -- → napis, czy da się kupić
	local w, c = self.wpisy[id], self.czeka
	if c and c.id == id then return if c.etap == "dostawa" then "DELIVERING" else "ONE MOMENT", false end
	if w.stan == "wkrotce" then return "COMING SOON", false end
	if w.stan == "niema" then return "NOT FOR SALE", false end
	if w.stan == "blad" then return "TAP TO RETRY", true end
	if w.stan ~= "gotowe" then return "LOADING...", false end
	if w.losowe and self:_losowe() == "?" then return "CHECKING...", false end
	return ROBUX .. " " .. (if w.cena >= 10000 then skrot(w.cena) else tostring(w.cena)), c == nil
end
local function wpiszCene(n, tekst, px, szer) -- napis nie może wyjść z przycisku: za długi dostaje mniejsze litery
	while px > 2.4 and Pokaz.szerCeny(tekst, px) > szer - 10 do px -= 0.25 end
	n.Text, n.TextSize, n.UIStroke.Thickness = tekst, PISMO * px, px * 8 / 9
end
function R:_oszczedza(id) -- o ile procent taniej za kulę niż po jednej; tylko z prawdziwych cen, nil = nie wiadomo albo nic
	local a, b = self.wpisy[id], self.wpisy[Oferta.KULA.paczki[1].id]
	if a.stan ~= "gotowe" or b.stan ~= "gotowe" or not b.cena or b.cena <= 0 then return nil end
	local p = floor(100 * (1 - a.cena / (a.x.ile * b.cena / b.x.ile)) + 1e-6) -- w dół, więc nigdy nie obiecuje więcej, niż jest
	return if p >= 1 then p else nil
end
function R:_szary(id) -- przycisk nieczynny: jeszcze bez ceny albo właśnie trwa inny zakup
	return not (self.czeka and self.czeka.id == id) and select(2, self:_cenaTekst(id)) == false
end
function R:_odswiez()
	if not self.zbudowane then return end
	local st = self.st
	self:_kraj(self:_losowe() == "nie")
	for q, k in self.kraj do k.Visible = self.zakaz and (q < 3 or (st.kule or 0) > 0) end
	for _, p in Oferta.PETY do B.pisz(self.karty[p.id].d, "+" .. skrot(Oferta.dochod(p.id, st.najlepszy)) .. "/s") end
	for _, p in Oferta.KULA.paczki do
		local y = self.pacz[p.id]
		local t, czynny = self:_cenaTekst(p.id)
		wpiszCene(y.c, t, if p.id == "kula10" then 5 else 4, y.szer)
		y.czynny = czynny
		daj(y.g, WZKUP[p.id] .. (if self:_szary(p.id) then "S" else ""))
		if y.w then
			local o = self:_oszczedza(p.id)
			y.w.Visible = o ~= nil
			if o then y.wT.Text = "SAVE " .. o .. "%" end
		end
	end
	for _, p in Oferta.PRZEPUSTKI do
		local y = self.prz[p.id]
		local ma = st.przepustki ~= nil and st.przepustki[p.id] == true
		y.g.Visible, y.ma.Visible = not ma, ma
		wpiszCene(y.c, (self:_cenaTekst(p.id)), 4, y.szer)
		daj(y.g, if self:_szary(p.id) then y.wzS else y.wz)
	end
	self:_kuleGracza()
	if self.det then self:_liczSzczegoly() end
end
function R:_kuleGracza()
	local kule, wolne = self.st.kule or 0, self:_wolne()
	self.skrN.Text = "x" .. (if kule < 1000 then tostring(kule) else skrot(kule))
	self.skrK.ImageTransparency = if kule > 0 then 0 else 0.55
	local a, b = self.otw[1], self.otw[2]
	a.f, b.f = nil, nil
	local t1, t2 = "", ""
	if kule == 0 then
		t1, t2 = "GET 1", "BELOW!"
	elseif wolne == 0 then
		t1 = "BAG FULL"
		b.t.Text, b.f = "MAKE ROOM", function()
			if not self.f.plecak then return self:powiedz("Sell a pet to make room", B.BIEL) end
			self:zamknij()
			self.f.plecak()
		end
	else
		local naraz = min(kule, wolne, NARAZ)
		a.t.Text, a.f = if self.otwiera then "..." else "OPEN 1", function() self:_otworzKule(1) end
		if naraz > 1 then b.t.Text, b.f = "OPEN " .. (if naraz == kule then "ALL" else tostring(naraz)), function() self:_otworzKule(naraz) end end
	end
	a.g.Visible, b.g.Visible = a.f ~= nil, b.f ~= nil
	a.g.Position = UO(136, if b.f then 52 else 72)
	for i, t in { t1, t2 } do
		self.skrP[i].Text, self.skrP[i].Visible = t, t ~= ""
		self.skrP[i].Position = UO(if t2 == "" then 128 else 136, if t2 == "" then 54 else 38 + 22 * i)
	end
end
-- zakaz w kraju gracza: część z kulą i karta 2X LUCK znikają razem z zakładką, zostają trzy przepustki i jedno uprzejme zdanie
function R:_kraj(zakaz)
	if self.zakaz == zakaz then return end
	self.zakaz = zakaz
	self.czKula.Visible = not zakaz
	self.czPrz.Position = UO(0, if zakaz then 0 else LW)
	self.lista.CanvasSize = UO(0, if zakaz then LW else 2 * LW)
	self.zakladki.kula.Visible = not zakaz
	self.zakladki.przepustki.Position = UO(if zakaz then 156 else 372, 8)
	if zakaz then
		self.lista.CanvasPosition = V2()
		if self.det then self:_szczegoly(false) end
	end
	self:_ktoraCzesc()
	local i = 0
	for _, p in Oferta.PRZEPUSTKI do
		local n = self.prz[p.id].n
		n.Visible = not (zakaz and p.losowe)
		if n.Visible then
			n.Position = UO((i % 2) * 472, 36 + 180 * (i // 2))
			i += 1
		end
	end
	for q, k in self.kraj do k.Text = ({ "THE ROYAL ORB AND 2X LUCK", "ARE NOT OFFERED IN YOUR REGION.", "YOUR ORBS STAY SAFE HERE." })[q] end
end

---------------------------------------------------------------- okno
function R:powiedz(tekst, kolor)
	if not self.otwarte then return end
	self.uwagaT.Text, self.uwagaT.TextColor3, self.uwagaO.Visible = tostring(tekst):upper(), kolor or B.BIEL, true
	B.podskok(self.uwagaT, 1.2)
	local nr = (self.uwNr or 0) + 1
	self.uwNr = nr
	task.delay(2.6, function() if self.uwNr == nr then self.uwagaO.Visible = false end end)
end
function R:_miary()
	if not self.zbudowane or not self.wys then return end
	local x = min(self.wys / (WYS + 24), self.szer / (SZER + 24))
	self.sk.Scale = if x >= 1.25 then 1.25 elseif x >= 1 then 1 else x -- na dużym ekranie większe, ale co ćwierć, żeby piksele były równe
	self.pokaz:dopasuj(min(if x >= 1.25 then 1.25 else 1, self.wys / 476, self.szer / 964))
end
function R:dopasuj(wysokosc, szerokosc, dotyk, pad) -- pole ekranu w jednostkach (po skali całego interfejsu)
	self.wys, self.szer, self.dotyk = wysokosc, szerokosc, dotyk
	self.guzKl.Visible = not dotyk and not pad
	self.guz.Position = if dotyk then UO(388, 74) else U2(0, 48, 0.5, -112) -- dotyk: obok plecaka u góry; komputer: nad plecakiem przy lewym brzegu
	self:_miary()
end
function R:_skala() return max(0.01, self.lista.AbsoluteSize.Y / LW) end -- przewinięcie listy liczy się w prawdziwych pikselach
function R:_ktoraCzesc()
	local dol = self.zakaz == true or self.lista.CanvasPosition.Y > 0.5 * LW * self:_skala()
	for id, b in self.zakladki do daj(b, if (id == "przepustki") == dol then "zakl" else "zakl2") end
	self.dol = dol
end
function R:_przejdz(czesc, pad)
	if self.zakaz then return end
	if self.det then self:_szczegoly(false) end
	usluga("TweenService"):Create(self.lista, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CanvasPosition = V2(0, if czesc == "przepustki" then LW * self:_skala() else 0) }):Play()
	if pad then GuiService.SelectedObject = if czesc == "przepustki" then self.prz.sila2.g else self.pacz.kula1.g end
end
function R:_zaznacz() -- pad: coś w sklepie musi być zaznaczone
	if not self.otwarte or UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then return end
	local a = self.otw[1].g
	GuiService.SelectedObject = if self.dol then self.zakladki.przepustki elseif a.Visible then a else self.pacz.kula1.g
end
function R:otworz(czesc)
	if self.otwarte then return end
	if not self.zbudowane then self:_buduj() end
	self.otwarte, self.zmiana = true, os.clock()
	self.dom.Visible, self.guz.Visible = true, false
	self.k.Enabled, self.kG.Enabled = true, false
	self.uwagaO.Visible = false
	self:_ceny()
	self:_odswiez()
	self.lista.CanvasPosition = V2(0, if czesc == "przepustki" and not self.zakaz then LW * self:_skala() else 0)
	self:_ktoraCzesc()
	self:_zaznacz()
	self.f.zmiana()
end
function R:wstecz() -- Q, B na padzie i czerwony przycisk: najpierw pomija pokaz, potem zamyka to, co na wierzchu
	if self.pokaz.otwarte then
		if not self.pokaz:pomin() then self.pokaz:zamknij() end
	elseif self.det then
		self:_szczegoly(false)
	elseif os.clock() - (self.zmiana or 0) > 0.2 then
		self:zamknij()
	end
end
function R:zamknij()
	if not self.otwarte then return end
	self.otwarte, self.zmiana = false, os.clock()
	self.pokaz:zamknij()
	if self.det then self:_szczegoly(false) end
	self.dom.Visible, self.k.Enabled = false, false
	GuiService.SelectedObject = nil
	self.f.zmiana()
end

---------------------------------------------------------------- ruch
function R:klatka(t)
	if self.guz.Visible then self.guzK.Position = UO(44, 36 + 2.5 * sin(t * 2.2)) end
	if not self.otwarte then return end
	self.pokaz:klatka()
	if self.pokaz.otwarte or self.det then return end
	if self.dol then
		for _, y in self.prz do y.ik.Position = UO(80, 74 + 3 * sin(t * 1.8 + y.f)) end
		return
	end
	for i, p in self.prom do p.ImageTransparency = 0.95 - 0.6 * (0.5 + 0.5 * sin(2 * pi * (t * 0.22 + i / 3))) end
	self.kula.Position = UO(ORB.X, ORB.Y + 4 * sin(t * 1.9))
	for _, z in self.ban do z.n.Position = UO(z.x, z.y - 3 * math.abs(sin(t * 1.5 + z.f))) end
	for i, q in self.iskry do -- piksele światła wznoszą się wokół kuli
		local f = (t * (0.16 + 0.12 * los(i, 1)) + los(i, 2)) % 1
		local b = 12 * sin(pi * f)
		q.Position, q.Size = UO(ORB.X + 300 * (los(i, 3) - 0.5) + 10 * sin(t * 1.3 + i), 116 - 112 * f), UO(b, b)
		q.ImageColor3 = if i % 2 == 0 then B.ZLOTO else B.BIEL
	end
	for _, k in self.karty do k.z.Position = UO(76, k.y + 2.5 * sin(t * 1.7 + k.f * 1.1)) end
	local y = self.pacz.kula10
	local f = (t % 3) / 0.7 -- co 3 s przez największą paczkę przejeżdża ukośny blask
	y.po.Visible = f < 1 and y.czynny
	if y.po.Visible then y.po.Position = UO(-60 + 500 * f, 22) end
end
return R
