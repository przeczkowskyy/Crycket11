-- Panel admina: monety, siła, rzeczy i każda animacja na życzenie. Buduje się tylko temu, komu serwer przysłał `st.admin` (Siec.luau);
-- o tym, co wolno, i tak decyduje serwer (akcja "proba"). Animacje są tylko pokazem: nie dają zwierzaków ani nie zmieniają postępu.
--   Admin.nowy(gui, f) → a;  a:pokazGuzik(tak);  a:przelacz();  a:zamknij();  a.otwarte
--   f: { proba(tabela) → ok, powód; strefa() → kraina, w której stoi gracz, albo nil; strzal({ atak, obrona, gol, pet }); kapsula(pet); notatnik(skill); stan() → stan gracza; zmiana() po otwarciu i zamknięciu }
--   strzal, kapsula i notatnik zwracają false, "powód po angielsku", gdy teraz się nie da
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local B = require(script.Parent:WaitForChild("Baza"))
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Skille = require(Crycket:WaitForChild("Skille"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local Liczby = require(Crycket:WaitForChild("Liczby"))
local UO, US, V2 = UDim2.fromOffset, UDim2.fromScale, Vector2.new
local K = Enum.KeyCode
local A = {}
A.__index = A
local SZER, WYS = 240, 108 -- okno w pikselach rysunku, tak jak plecak
local X0 = 104 -- lewy brzeg przycisków; na lewo od niego stoi ikona rzędu
local XN = 348 -- tuż za zakładkami: uwaga, a pod nią nazwa strzału; w tym samym wierszu z prawej stoi szansa, więc miejsca jest akurat na najdłuższe (pilnuje tego ekran_test)
local PETY = table.clone(Katalog.PETY) -- na końcu sekretne i bohaterowie, więc z pierwszego zwierzaka do bohaterów jest jedno albo dwa „<”
for _, l in { Katalog.SEKRETNE, Katalog.BOHATEROWIE } do for _, p in l do table.insert(PETY, p) end end
local BRAMKARZE = {} -- w kolejności krain, więc nowa kraina sama tu dochodzi
for i, s in Katalog.STREFY do BRAMKARZE[i] = { s.obrona, s.bramkarz:upper() } end
local HINT = "P: CLOSE  ·  R: PLAY LAST AGAIN"
local POKAZ = "ONLY THE NOTEBOOK GIVES REWARDS"

function A.nowy(gui, f)
	local s = setmetatable({ f = f, otwarte = false, zakl = "pokaz", atak = "dzwiek", obrona = 2, gol = true, pet = 1, wariant = 1, rozmiar = 2 }, A)
	s.maly = B.przycisk(gui, { Name = "AdminGuzik", Barwa = "Z", Szer = 39, Wys = 11, Tekst = "ADMIN", Px = 3, Klawisz = "P", AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -12, 0.5, -60), Visible = false })
	B.palec(s.maly, 0, 72)
	s.k = B.kontekst("Admin", 2200)
	B.akcja(s.k, "Panel", { K.P }, s.maly):Connect(function() s:przelacz() end)
	B.akcja(s.k, "Powtorz", { K.R }):Connect(function() if not s.otwarte and s.ostatnie then s:_graj(s.ostatnie) end end)

	local dom = B.ramka(gui, { Name = "Admin", Size = US(1, 1), Visible = false, ZIndex = 20 })
	s.dom, s.okno = dom, B.okno(dom, { Tytul = "ADMIN PANEL", Szer = SZER, Wys = WYS })
	local o = s.okno.rama
	B.klik(s.okno.zamknij, function() s:zamknij() end)
	s.uwaga = B.napis(o, { Name = "Uwaga", Text = "", Px = 3, Szer = 540, Do = "Left", Position = UO(XN, 58), ZIndex = 3 })
	local function guzik(rodzic, x, y, w, klik) -- x: lewy brzeg
		w.AnchorPoint, w.Position, w.Px, w.ZIndex = V2(0, 0.5), UO(x, y), w.Px or 3, 3
		local g = B.przycisk(rodzic, w)
		B.palec(g, 0, 70)
		return B.klik(g, klik)
	end

	-- dwie zakładki, żeby na telefonie każdy przycisk mieścił palec
	s.strony, s.zakladki = {}, {}
	for i, z in { { "pokaz", "PLAY" }, { "daj", "GIVE" } } do
		s.strony[z[1]] = B.ramka(o, { Name = "Strona_" .. z[1], Size = US(1, 1), ZIndex = 2 })
		local b = B.guzik(o, "zakl2", { Name = "Zakl_" .. z[1], Position = UO(118 + (i - 1) * 152, 70), ZIndex = 3 })
		B.napis(b, { Text = z[2], Px = 4, Position = US(0.5, 0.52) })
		B.palec(b)
		B.klik(b, function() s:_zakladka(z[1]) end)
		s.zakladki[z[1]] = b
	end

	-- GIVE: liczby i rzeczy
	local daj = s.strony.daj
	local function rzad(y, tekst, ikona)
		B.obraz(daj, ikona, { Position = UO(72, y + 14), ZIndex = 3 })
		B.rowny(daj, { Text = tekst, Px = 3, Do = "Left", Position = UO(X0, y - 24), ZIndex = 3, TextColor3 = B.LILA })
	end
	local function liczba(y, tekst, ikona, pole, kwoty)
		rzad(y, tekst, ikona)
		s[pole .. "T"] = B.rowny(daj, { Name = pole, Text = "0", Px = 4, Szer = 220, Do = "Left", Position = UO(X0 + B.szer(tekst, 3) + 24, y - 24), ZIndex = 3, TextColor3 = B.ZLOTO })
		for i, ile in kwoty do -- sześć w rzędzie, do cen i siły ostatniej krainy
			if not ile then continue end -- wolne miejsce na inny przycisk
			guzik(daj, X0 + 128 * (i - 1), y + 20, { Name = tekst .. ile, Szer = 30, Px = 4, Barwa = if ile == 0 then "C" else "G", Tekst = if ile == 0 then "ZERO" else "+" .. Liczby.skrot(ile):gsub("^(%d)000$", "%1K") }, function()
				s:_proba({ [pole] = if ile == 0 then 0 else f.stan()[pole] + ile })
			end)
		end
	end
	liczba(138, "PAW COINS", "monety", "monety", { 1000, 1e6, 1e9, 1e12, 1e15, 0 })
	liczba(236, "KICK POWER", "kop", "sila", { false, 10000, 1e6, 1e9, 1e11, 0 })
	-- TAP: tyle siły, żeby bramkarz tej krainy (na placu: pierwszego, którego gracz jeszcze nie pokona) był silniejszy o kilkanaście procent. Prawdziwy strzał kończy się wtedy na TAP TAP TAP
	guzik(daj, X0, 256, { Name = "SilaTap", Szer = 30, Px = 4, Barwa = "O", Tekst = "TAP" }, function()
		local st = table.clone(f.stan())
		local z = f.strefa and f.strefa()
		for _, x in Katalog.STREFY do if not z and not Wzory.czyGol(st, x) then z = x end end
		z = z or Katalog.STREFY[#Katalog.STREFY]
		local _, stala = Wzory.strzal(st, st.skill or "zwykly")
		st.sila = 1e6
		st.sila = math.ceil((0.88 * z.sila - stala) / ((Wzory.silaRazem(st) - stala) / 1e6))
		if st.sila < 0 or Wzory.szanseZ(st, z) ~= "tap" then return s:_powiedz("SKILL TOO STRONG: EQUIP PLAIN KICK") end
		s:_proba({ sila = st.sila }, "NOW SHOOT: " .. z.bramkarz:upper())
	end)
	rzad(334, "GET ALL", "puchar")
	local x = X0
	for _, w in { -- czerwone zaczynają coś od nowa. TUTORIAL: samouczek jak u nowego gracza, z siłą i golami od zera; monety, zwierzaki i rzeczy zostają
		{ "SKILLS", "G", { wszystko = "skille" } }, { "BOOTS", "G", { wszystko = "buty" } }, { "GOALS", "G", { wszystko = "bramki" } },
		{ "SLOTS", "G", { miejsca = Katalog.MIEJSCA_MAKS } }, { "TUTORIAL", "C", { samouczek = true } }, { "RESET ALL", "C", { reset = true } },
	} do
		local szer = if w[2] == "C" then 38 else 30
		guzik(daj, x, 354, { Name = w[1], Szer = szer, Barwa = w[2], Tekst = w[1] }, function() s:_proba(w[3], nil, w[3].samouczek) end)
		x += szer * B.U + 6
	end

	-- PLAY: skill, bramkarz i wynik, zwierzak
	local pokaz = s.strony.pokaz
	s.skillT = B.rowny(pokaz, { Name = "Skill", Text = "", Px = 3, Szer = 270, Do = "Left", Position = UO(XN, 84), ZIndex = 3 })
	s.skille = {}
	local wRzedzie = math.ceil(#Katalog.SKILLE / 2) -- dwa rzędy przez całe okno
	local krok = 860 // wRzedzie
	local kaf = math.min(56, krok - 1) -- od 31. skilla kafelek jest trochę mniejszy, żeby sąsiedzi się nie stykali; stąd pełna nazwa obrazka (sama rodzina „slot” wróciłaby do 56)
	for i, k in Katalog.SKILLE do
		local g = B.guzik(pokaz, "slot_14x14", { Name = k.id, Size = UO(kaf, kaf), Position = UO(SZER * B.U / 2 + krok * ((i - 1) % wRzedzie - (wRzedzie - 1) / 2), 126 + 58 * ((i - 1) // wRzedzie)), ZIndex = 3 })
		B.palec(g, krok, 58)
		B.obraz(g, Skille.A[k.id].ikona .. "_m", { Position = US(0.5, 0.49), ZIndex = 2 })
		B.klik(g, function() s:_wybierz("atak", k.id) end)
		s.skille[k.id] = g
	end
	local function przewijak(y, pole, ile) -- „< nazwa >” → napis
		for i, w in { { "BtnBack", "Wstecz", -1 }, { "BtnNext", "Dalej", 1 } } do
			local g = B.guzik(pokaz, w[1], { Name = pole .. w[2], Position = UO(X0 + 34 + (i - 1) * 348, y), ZIndex = 3 })
			B.palec(g, 70, 70)
			B.klik(g, function()
				s:_wybierz(pole, (s[pole] - 1 + w[3]) % ile + 1)
				if pole == "pet" then s:_powiedz("TAP ITS NAME: NEXT LAND", B.LILA) end
			end)
		end
		return B.rowny(B.obraz(pokaz, "plyta_68x14", { Position = UO(X0 + 208, y), ZIndex = 3 }), { Text = "", Px = 3, Szer = 268, Position = US(0.5, 0.52) })
	end
	s.obronaI = B.obraz(pokaz, "rekawica", { Name = "ObronaIkona", Position = UO(72, 244), ZIndex = 3 }) -- obrona, która ma własny kafel, pokazuje go zamiast rękawicy
	s.obronaT = przewijak(244, "obrona", #BRAMKARZE)
	s.wyniki = {}
	for i, w in { { true, "GOAL" }, { "tap", "TAP" }, { false, "SAVED" } } do -- TAP: brakło trochę siły, gola trzeba wystukać
		s.wyniki[w[1]] = guzik(pokaz, X0 + 424 + 130 * (i - 1), 244, { Name = w[2], Barwa = "S", Szer = 30, Tekst = w[2] }, function() s:_wybierz("gol", w[1]) end)
	end
	B.obraz(pokaz, "lapka", { Position = UO(72, 302), ZIndex = 3 })
	s.petT = { pet = przewijak(302, "pet", #PETY) }
	-- kilkadziesiąt zwierzaków po jednym to dużo stukania: klik w nazwę przeskakuje na początek następnej krainy
	local dalej = B.nowy("TextButton", { Name = "petKraina", Text = "", BackgroundTransparency = 1, Position = UO(X0 + 76, 272), Size = UO(264, 60), ZIndex = 4 }, pokaz)
	dalej.Activated:Connect(function()
		local function grupa(p) return p.strefa or p.rzadkosc end -- po krainach sekretne, potem bohaterowie
		local i, tu = s.pet, grupa(PETY[s.pet])
		repeat i = i % #PETY + 1 until grupa(PETY[i]) ~= tu
		s:_wybierz("pet", i)
	end)
	for i, w in { { "rozmiar", "ROZMIARY", 44 }, { "wariant", "WARIANTY", 50 } } do -- każde kliknięcie daje następny
		local g = guzik(pokaz, X0 + 424 + 184 * (i - 1), 302, { Name = w[1], Barwa = "Z", Szer = w[3], Tekst = "NO VARIANT" }, function()
			local p = PETY[s.pet]
			if p.bohater and i == 1 then return s:_proba({ gole = p.gole - 1 }, p.gole - 1 .. " GOALS SET. SCORE ONE MORE!") end -- bohater nie ma wielkości: przycisk ustawia licznik tuż przed jego golem, więc następny prawdziwy strzał go przyprowadzi
			s:_wybierz(w[1], s[w[1]] % #Katalog[w[2]] + 1)
		end)
		s.petT[w[1]] = g.Napis
	end
	s.szansaT = B.rowny(pokaz, { Name = "Szansa", Text = "", Px = 3, Szer = 320, Do = "Right", Position = UO(912, 84), ZIndex = 3 })
	x = 50
	for _, w in {
		{ "PLAY SHOT", 44, "O", function() s:_graj({ "strzal", { atak = s.atak, obrona = BRAMKARZE[s.obrona][1], gol = s.gol, pet = if s.gol then s:_pet() else nil } }) end },
		{ "CAPSULE", 38, "O", function() s:_graj({ "kapsula", s:_pet() }) end },
		{ "NOTEBOOK", 44, "O", function() s:_graj({ "notatnik", s.atak }) end },
		{ "GIVE SKILL", 44, "B", function()
			local k = Katalog.wg.SKILLE[s.atak]
			if k.zawsze then return s:_powiedz("PLAIN KICK IS ALWAYS YOURS") end
			if k.gole and (f.stan().skille[k.id] or 0) > 0 then return s:_proba({ gole = k.gole - 1, oddajSkill = k.id }, k.gole - 1 .. " GOALS SET. SCORE ONE MORE!") end -- strzał za gole jest jeden: drugie naciśnięcie oddaje go i ustawia licznik tuż przed nim, więc następny gol przynosi go od nowa, razem ze sceną
			s:_proba({ skill = k.id }, if k.gole then "TAP AGAIN TO EARN IT WITH A GOAL" else nil)
		end },
		{ "GIVE PET", 38, "B", function()
			local p = s:_pet()
			if Katalog.wg.PETY[p.id].bohater and Wzory.maBohatera(f.stan(), p.id) then return s:_powiedz("YOU ALREADY HAVE THIS HERO") end -- jest jeden na gracza
			s:_proba({ pet = p })
		end },
	} do
		guzik(pokaz, x, 360, { Name = w[1], Barwa = w[3], Szer = w[2], Tekst = w[1] }, w[4])
		x += w[2] * B.U + 7
	end
	s:_zakladka(s.zakl)
	s:_odswiez()
	return s
end

function A:_zakladka(z)
	self.zakl = z
	for id, b in self.zakladki do
		B.dajObraz(b, if id == z then "zakl" else "zakl2")
		self.strony[id].Visible = id == z
	end
end
function A:_postac() -- zwierzak, jego wielkość i wariant (wpisy z Katalogu); sekretny i bohater mają jedną postać
	local p = PETY[self.pet]
	if p.rozmiar then return p, Katalog.wg.ROZMIARY[p.rozmiar], Katalog.WARIANTY[1] end
	return p, Katalog.ROZMIARY[self.rozmiar], Katalog.WARIANTY[self.wariant]
end
function A:_pet()
	local p, r, w = self:_postac()
	return { id = p.id, wariant = w.id, rozmiar = r.id }
end
function A:_powiedz(tekst, kolor)
	self.uwaga.Text, self.uwaga.TextColor3 = tekst, kolor or B.CZERWIEN
end
function A:_wybierz(pole, x)
	self[pole] = x
	self:_odswiez()
end
function A:_odswiez()
	for id, g in self.skille do B.dajObraz(g, if id == self.atak then "slotG_14x14" else "slot_14x14") end
	for w, g in self.wyniki do B.dajObraz(g, if w == self.gol then "guzZ" else "guzS") end
	local p, r, w = self:_postac()
	self.skillT.Text, self.obronaT.Text = Katalog.wg.SKILLE[self.atak].nazwa:upper(), BRAMKARZE[self.obrona][2]
	local kafel = BRAMKARZE[self.obrona][1]:gsub("^%l", string.upper)
	B.dajObraz(self.obronaI, if B.rozmiar("Obrona" .. kafel) then "Obrona" .. kafel else "rekawica", true)
	self.petT.pet.Text = p.nazwa:upper()
	self.petT.rozmiar.Text = if p.bohater then "GOALS: " .. p.gole - 1 elseif r.nazwa == "" then "NORMAL" else r.nazwa
	self.petT.wariant.Text = if w.nazwa == "" then "NO VARIANT" else w.nazwa
	local x = Katalog.RZADKOSCI[Wzory.rzadkoscPeta(p.id, w.id, r.id)]
	self.szansaT.Text = Wzory.napisPeta(p.id, w.id, r.id):upper() .. " · " .. x.nazwa
	B.barwaRz(self.szansaT, x, 0.3)
end
function A:_proba(x, tekst, zamyka) -- tekst: co napisać, gdy się uda; zamyka: panel znika, żeby było widać, co się dzieje
	if self.zajete then return end
	self.zajete = true
	task.spawn(function()
		local ok, powod = self.f.proba(x)
		self.zajete = false
		if ok then self:_powiedz(tekst or "DONE", B.ZIELEN) else self:_powiedz(tostring(powod):upper()) end
		if ok and zamyka then self:zamknij() end
	end)
end
function A:_graj(co) -- { "strzal" | "kapsula" | "notatnik", dane }; R powtarza ostatnie
	self.ostatnie = co
	self:zamknij()
	local ok, powod = self.f[co[1]](co[2])
	if ok == false then
		self:przelacz()
		self:_powiedz(powod or "NOT NOW")
	end
end

function A:stan(st)
	B.pisz(self.monetyT, Liczby.skrot(st.monety))
	B.pisz(self.silaT, Liczby.skrot(st.sila))
end
function A:pokazGuzik(tak) -- tylko na placu i na boisku, nie w czasie scen
	self.k.Enabled = tak
	self.maly.Visible = tak and not self.otwarte
	if not tak and self.otwarte then self:zamknij() end
end
function A:dopasuj(wysokosc, szerokosc, dotyk)
	self.okno.sk.Scale = math.min(1, wysokosc / self.okno.pelna, szerokosc / (SZER * B.U + 24))
	self.dotyk, self.maly.Klawisz.Visible = dotyk, not dotyk
	self.maly.Napis.Position = UDim2.new(if dotyk then 0.5 else 0.63, 0, 0.52, 0)
end
function A:przelacz()
	if self.otwarte then return self:zamknij() end
	self.otwarte = true
	self:_powiedz(if self.dotyk then POKAZ else HINT, B.LILA)
	self:stan(self.f.stan())
	self.dom.Visible, self.maly.Visible = true, false
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = self.zakladki[self.zakl] end
	self.f.zmiana()
end
function A:zamknij()
	if not self.otwarte then return end
	self.otwarte = false
	self.dom.Visible, self.maly.Visible = false, self.k.Enabled
	GuiService.SelectedObject = nil
	self.f.zmiana()
end
return A
