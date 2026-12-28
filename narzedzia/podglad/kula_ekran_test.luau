-- Test ekranu otwierania kul w trybie 3D (RobuxPokaz.luau): kamera i okno sklepu wracają, SKIP działa zawsze, awaria sali nie zabiera graczowi wyniku, napisy mieszczą się i nie nachodzą.
-- Zamiast KulaKrola.luau stoi posłuszna atrapa: sama scena ma testy w kula_test.luau. Uruchamia go podglad_kuli.py --test <folder> ekran. Kończy się napisem WSZYSTKO DOBRZE.
local Oferta, Liczby = require(CR.Oferta), require(CR.Liczby)
uslugi.RunService = { IsStudio = function() return true end }
uslugi.MarketplaceService = { GetProductInfoAsync = function() return nil end, PromptProductPurchase = function() end, PromptGamePassPurchase = function() end, PromptProductPurchaseFinished = sygnal(), PromptGamePassPurchaseFinished = sygnal() }
uslugi.GroupService = { PromptJoinAsync = function() return Enum.GroupMembershipStatus.Joined end }
workspace.GetServerTimeNow = function() return 1000 + T end
local ostrzezenia = {}
warn = function(x) table.insert(ostrzezenia, tostring(x)) end -- globalna: widzą ją moduły gry
local BLEDY = 0
local function sprawdz(ok, co, ...)
	if ok then return end
	BLEDY += 1
	if BLEDY <= 25 then print("BLAD: " .. co, ...) end
end
local function rowne(a, b, co) sprawdz(a == b, co, a, "ma być", b) end

---------------------------------------------------------------- atrapa sali
local A = { gotowa = true, budowa = false, wola = 0, dlugo = 6, usunietych = 0 } -- bladGraj, bladW: chwila awarii
A.__index = A
function A.przygotuj() A.wola += 1 end
function A.gotowe() return A.gotowa and not A.zajeta end
function A.buduje() return A.budowa end
function A.graj(o)
	if A.bladGraj then error("zepsuta sala") end
	A.zajeta = true
	A.ost = setmetatable({ t = 0, o = o, n = #o.zwierzaki, zgl = 0 }, A)
	return A.ost
end
function A:_mow() -- zdarzenia tak samo jak w KulaKrola.luau: „wypadl” w 60%, „grupa” w 80%, „koniec” na końcu
	local g = self.o.zwierzaki[self.n]
	if self.zgl < 1 and self.t >= A.dlugo * 0.6 then
		self.zgl = 1
		self.o.napis("zostalo", { ile = 0 })
		self.o.napis("wypadl", { i = self.n, id = g.id, dochod = g.dochod, klasa = 7, glowny = true, t = A.dlugo * 0.6 })
	end
	if self.zgl < 2 and self.n > 1 and self.t >= A.dlugo * 0.8 then
		self.zgl = 2
		local suma = 0
		for _, x in self.o.zwierzaki do suma += x.dochod end
		self.o.napis("schowaj")
		self.o.napis("grupa", { suma = suma })
	end
	if self.zgl < 3 and self.t >= A.dlugo then
		self.zgl = 3
		self.o.napis("koniec")
	end
end
function A:ustaw(dt)
	if self.po then return true end
	self.t += dt
	if A.bladW and self.t >= A.bladW then error("zepsuta klatka") end
	self:_mow()
	return self.t >= A.dlugo
end
function A:kamera() return CFrame.new(0, 3006, 20 - self.t), 40 + self.t end
function A:etykiety()
	local w = {}
	if self.n > 1 and self.t >= A.dlugo * 0.8 then
		for i, x in self.o.zwierzaki do w[i] = { i = i, id = x.id, dochod = x.dochod, klasa = 3, od = self.t - A.dlugo * 0.8, p = Vector3.new((i - (self.n + 1) / 2) * 2, 3006 + i % 2, 0) } end
	end
	return w
end
function A:przyspiesz()
	if self.t >= A.dlugo then return false end
	if A.bladSkip then error("zepsuty SKIP") end
	self.t = A.dlugo + 0.6
	self:_mow()
	return true
end
function A:usun()
	if self.po then return end
	self.po, A.zajeta = true, false
	A.usunietych += 1
end
local dom = Instance.new("Folder")
modul(dom, "KulaKrola", function() return A end)
INT.Parent = dom

---------------------------------------------------------------- gra: sklep, kamera w lobby
local OKO = { Position = Vector3.new(10, 5, -20), IsA = function(_, k) return k == "BasePart" end }
local function tenSam(a, b) return (a.Position - b.Position).Magnitude < 1e-6 and (a.LookVector - b.LookVector).Magnitude < 1e-6 and (a.UpVector - b.UpVector).Magnitude < 1e-6 end
local GR = game:GetService("Players").LocalPlayer
GR.CameraMinZoomDistance, GR.CameraMaxZoomDistance = 12, 44
local function kameraLobby(cf)
	kamera.CameraType, kamera.CameraSubject, kamera.CFrame, kamera.Focus, kamera.FieldOfView = Enum.CameraType.Custom, OKO, cf or CFrame.lookAt(Vector3.new(10, 17, 4), OKO.Position), CFrame.new(OKO.Position), 50
end
kameraLobby()
local st = { monety = 5e6, sila = 1240000, poziom = 32, xp = 22, xpMax = 40, buty = {}, bramki = {}, bramka = "bramka05", notesy = {}, skille = {}, skill = "zwykly", zagroda = {}, plecak = {}, miejsca = 5, dochod = 1450,
	kule = 0, przepustki = {}, najlepszy = 270e3, losoweWolno = true, losoweZakaz = false, grupa = false, premiaDo = 0, kupione = false, samouczek = 0, gole = 3, golePasy = {}, poznane = {} }
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
Interfejs.stan(st, st)
local ZW, r = { "panda", "pingwin", "wilk", "gryf", "pegaz", "kitsune", "panda", "panda", "pingwin", "pegaz" }, nil
local dzwieki, umieKK = {}, false
r = require(INT.Robux).nowy(PG.Crycket11, {
	akcja = function(_, co, x)
		if co ~= "otworz" then return true, {} end
		local w = {}
		for i = 1, x do w[i] = { uid = "k" .. i, id = ZW[i], dochod = 40000 * i } end
		st.kule -= x
		return true, { zwierzaki = w, kule = st.kule }
	end,
	zmiana = function() end, dzwiek = function(co, nr) table.insert(dzwieki, co .. " " .. tostring(nr)) return if co:sub(1, 3) == "kk_" then umieKK else nil end,
})
local function ruch(ile) for _ = 1, ile do czas(1 / 60) r:klatka(T) end end
local function rozmiar(w, h, dotyk, pad)
	ekran(w, h, dotyk, pad)
	local sk = Interfejs.B.skala(kamera.ViewportSize)
	r:dopasuj(PG.Crycket11.AbsoluteSize.Y / sk, PG.Crycket11.AbsoluteSize.X / sk, dotyk == true)
end
local function kule(n, zostalo) st.kule = n + (zostalo or 0) r:stan(st, st) r:_otworzKule(n) end
local function sklep() if not r.otwarte then ruch(20) r:otworz("orbs") ruch(5) end end
local P
local function wKamerze(co) rowne(kamera.CameraType, Enum.CameraType.Scriptable, co .. ": kamera sceny") sprawdz(kamera.CFrame.Position.Y > 2900, co .. ": kamera w sali") rowne(r.dom.Visible, false, co .. ": okno sklepu schowane") end
local function wrocila(cf, co)
	rowne(kamera.CameraType, Enum.CameraType.Custom, co .. ": rodzaj kamery") rowne(kamera.CameraSubject, OKO, co .. ": na co patrzy") rowne(kamera.FieldOfView, 50, co .. ": kąt")
	sprawdz(tenSam(kamera.CFrame, cf), co .. ": miejsce kamery", kamera.CFrame.Position, cf.Position)
	sprawdz(kamera.Focus.Position == OKO.Position, co .. ": ognisko", kamera.Focus.Position)
	ruch(40)
	rowne(GR.CameraMinZoomDistance, 12, co .. ": najbliżej") rowne(GR.CameraMaxZoomDistance, 44, co .. ": najdalej")
	rowne(A.zajeta or false, false, co .. ": sala nie została zwolniona")
end
local function pod(x) local n = 1 for _, y in x:GetChildren() do n += pod(y) end return n end
rozmiar(667, 375, true)

-- budowa sali zaczyna się przy otwarciu sklepu, raz
rowne(A.wola, 0, "przed sklepem nic się nie buduje")
sklep() P = r.pokaz
rowne(A.wola, 1, "sala buduje się przy otwarciu sklepu")
local LOBBY = kamera.CFrame

-- jedna kula do końca: kamera, napisy, przyciski, powrót
kule(1, 3)
rowne(P.otwarte, true, "pokaz otwarty") rowne(P.rodzaj, "sala", "tryb 3D") wKamerze("start") rowne(P.pom.Visible, true, "SKIP od razu") rowne(P.ileT.Text, "x4", "ile kul") rowne(P.ileO.Visible, true, "licznik kul")
sprawdz(P.tlo.BackgroundTransparency < 0.1, "scena wyłania się z ciemności") ruch(20) rowne(P.tlo.BackgroundTransparency, 1, "tło znika") rowne(P.rzadT.Visible, false, "przed otwarciem kuli nic nie zdradza") rowne(P.nazwaT.Visible, false, "nazwa przed czasem")
ruch(60 * 4) rowne(P.nazwaT.Text, "GOALIE PANDA", "nazwa") rowne(P.rzadT.Text, "RARE!", "rzadkość") rowne(P.nazwaT.Visible and P.rzadT.Visible and P.dochT.Visible, true, "napisy") rowne(P.ileT.Text, "x3", "zostały trzy") rowne(P.dalej.Visible, false, "przyciski dopiero na końcu")
ruch(60 * 2) rowne(P.gotowy, true, "koniec") rowne(P.dalejT.Text, "OPEN 3 MORE", "następne kule") rowne(P.gotoweT.Text, "DONE", "koniec") rowne(P.pom.Visible, false, "SKIP znika") sprawdz((P.dochT.Text:gsub("<[^>]*>", "")) == "+40K/s", "zarobek", P.dochT.Text)
P.gotowe.Activated:Fire() rowne(P.otwarte, false, "zamknięty") rowne(r.dom.Visible, true, "okno sklepu wróciło") wrocila(LOBBY, "po jednej kuli")
local obiektow = pod(PG)

-- dźwięki sceny: gra je ten, kto umie (zwraca true); dopóki nikt nie umie, zamiast nich podobne z rysunku
for _, umie in { false, true } do
	umieKK = umie
	sklep() kule(1) table.clear(dzwieki)
	P.k.o.dzwiek("kk_serce", 3) P.k.o.dzwiek("kk_kwiat", 7) P.k.o.dzwiek("kk_oczy") P.k.o.dzwiek("kk_gest", "panda")
	rowne(table.concat(dzwieki, ", "), if umie then "kk_serce 3, kk_kwiat 7, kk_oczy nil, kk_gest panda" else "kk_serce 3, szczebel 5, kk_kwiat 7, peka 7, kk_oczy nil, kk_gest panda", "dźwięki sceny")
	r:zamknij() rowne(dzwieki[#dzwieki], "kk_stop nil", "wyjście ucisza scenę") wrocila(LOBBY, "po dźwiękach")
end
umieKK = false

-- SKIP w każdej chwili, 1, 5 i 10 kul; wyjście w każdej chwili
for _, n in { 1, 5, 10 } do
	for i = 0, 12 do
		sklep() kule(n, 2)
		ruch(math.floor(i * 30))
		if not P.gotowy then
			P.pom.Activated:Fire()
			rowne(P.gotowy, true, "SKIP od razu na koniec " .. n .. " " .. i) wKamerze("po SKIP") rowne(P.dalejT.Text, "OPEN 2 MORE", "po SKIP przycisk")
			if n == 1 then sprawdz(P.nazwaT.Visible and P.dochT.Visible and (P.dochT.Text:gsub("<[^>]*>", "")) == "+40K/s" and P.tab[1].n.Size.X.Offset > 250, "po SKIP napisy od razu całe", P.dochT.Text, P.tab[1].n.Size.X.Offset)
			else
				rowne(P.tytul.Visible and not P.nazwaT.Visible, true, "po SKIP tytuł grupy") sprawdz((P.tytul.Text:gsub("<[^>]*>", "")):find("^" .. n .. " NEW PETS!") ~= nil, "tytuł", P.tytul.Text)
				local ile = 0
				for _, e in P.etyk do if e.Visible then ile += 1 end end
				rowne(ile, n, "zarobek nad każdym") rowne((P.etyk[2].Text:gsub("<[^>]*>", "")), "+80K/s", "czyj zarobek")
			end
		end
		if i % 3 == 0 then r:zamknij() rowne(r.dom.Visible, false, "sklep zamknięty razem ze sceną") elseif i % 3 == 1 then P:zamknij() rowne(r.dom.Visible, true, "zostaje sklep") else r:wstecz() rowne(P.otwarte, false, "B zamyka pokaz") end
		wrocila(LOBBY, "kul " .. n .. ", próba " .. i)
		sklep() kule(n) ruch(i * 30 + 1) r:zamknij() wrocila(LOBBY, "wyjście w trakcie " .. n .. " " .. i)
		for _, e in P.etyk do rowne(e.Visible, false, "zarobki znikają") end
	end
end

-- OPEN MORE: następna kula bez wracania do sklepu, a na końcu kamera i tak tam, gdzie była na początku
sklep() kule(1, 12) ruch(400) rowne(P.gotowy, true, "pierwsza") local bylo = A.usunietych
P.dalej.Activated:Fire() rowne(P.rodzaj, "sala", "druga scena") rowne(A.usunietych, bylo + 1, "poprzednia usunięta") rowne(P.gotowy, false, "znowu od początku") rowne(#P.l, 10, "dziesięć naraz") rowne(P.ileT.Text, "x12", "wszystkie kule") rowne(P.nazwaT.Visible, false, "stare napisy znikają") wKamerze("druga")
ruch(200) P.pom.Activated:Fire() P.gotowe.Activated:Fire() wrocila(LOBBY, "po dwóch scenach")

-- świat gry przesuwa się w trakcie (nowy początek układu) i ktoś idzie kotkiem: kamera wraca względem kotka
sklep() kule(1) ruch(30) OKO.Position += Vector3.new(500, 0, 30) ruch(30) r:zamknij()
sprawdz((kamera.CFrame.Position - (LOBBY.Position + Vector3.new(500, 0, 30))).Magnitude < 1e-3, "kamera jedzie razem ze światem", kamera.CFrame.Position)
OKO.Position -= Vector3.new(500, 0, 30) kameraLobby() ruch(40)
-- gra sama stawia kamerę w trakcie sceny: wracamy do jej nowego miejsca
sklep() kule(1) ruch(30) local NOWA = CFrame.lookAt(Vector3.new(0, 20, 0), OKO.Position) kameraLobby(NOWA) ruch(1) wKamerze("po przejęciu") ruch(20) r:zamknij() wrocila(NOWA, "nowe miejsce") kameraLobby()

-- sala jeszcze się buduje: kule czekają, potem scena sama rusza
A.gotowa, A.budowa = false, true
sklep() kule(5) rowne(P.rodzaj, "czeka", "czeka na salę") rowne(kamera.CameraType, Enum.CameraType.Custom, "kamera jeszcze stoi") rowne(P.tytul.Text, "OPENING 5 ORBS", "co się dzieje") rowne(P.pola[5].n.Visible, true, "kule widać") rowne(r.dom.Visible, true, "okno pod spodem zostaje")
ruch(60) rowne(P.rodzaj, "czeka", "dalej czeka") A.gotowa, A.budowa = true, false ruch(1) rowne(P.rodzaj, "sala", "ruszyła") rowne(P.pola[5].n.Visible, false, "czekające kule zniknęły") rowne(P.iskry[3].Visible, false, "iskry też") wKamerze("po czekaniu") ruch(500) r:zamknij() wrocila(LOBBY, "po czekaniu")
-- za długo: rysunek; SKIP w trakcie czekania: od razu wynik
A.gotowa, A.budowa = false, true
sklep() kule(1) ruch(60 * 3 + 5) rowne(P.rodzaj, "kule", "po trzech sekundach rysunek") ruch(60 * 4) rowne(P.gotowy, true, "rysunek dochodzi do końca") rowne(P.nazwaT.Text, "GOALIE PANDA", "nazwa w rysunku") rowne(P.rzadT.Text, "RARE!", "rzadkość w rysunku") r:zamknij() wrocila(LOBBY, "po rysunku")
sklep() kule(5) ruch(10) P.pom.Activated:Fire() rowne(P.gotowy, true, "SKIP w czasie czekania") rowne(P.pola[5].zw.Visible, true, "wynik w siatce") r:zamknij() wrocila(LOBBY, "po SKIP w czekaniu")
-- sala nie powstała: przy następnych kulach próbuje jeszcze raz
A.gotowa, A.budowa = false, false bylo = A.wola
sklep() kule(1) rowne(A.wola, bylo + 1, "druga próba budowy") rowne(P.rodzaj, "kule", "a tymczasem rysunek") r:zamknij()
A.gotowa = true

-- układ na ekranach: nic nie wychodzi za brzeg i nic na siebie nie wchodzi
local function pole(n) local a, b = n.AbsolutePosition, n.AbsoluteSize return a.X, a.Y + 58, a.X + b.X, a.Y + 58 + b.Y end -- od góry prawdziwego ekranu
local function litery(n) -- samo pismo, bez pustego pola
	local x0, y0, x1, y1 = pole(n)
	local j = (y1 - y0) / Interfejs.B.WIERSZ
	local px = (y1 - y0) / 11.1
	local szer, sr, ysr = Interfejs.B.szer(n.Text, 1, false) * px, (x0 + x1) / 2, (y0 + y1) / 2
	return sr - szer / 2, ysr - 3.5 * px, sr + szer / 2, ysr + 3.5 * px, j
end
local function osobno(a, b) return a[3] <= b[1] + 0.5 or b[3] <= a[1] + 0.5 or a[4] <= b[2] + 0.5 or b[4] <= a[2] + 0.5 end
for _, e in { { 667, 375, true }, { 844, 390, true }, { 1280, 720, false }, { 1280, 720, false, true }, { 1920, 1080, false }, { 1024, 768, true } } do
	rozmiar(e[1], e[2], e[3], e[4])
	for _, n in { 1, 5, 10 } do
		for _, id in if n == 1 then { "kitsune", "wilk", "panda" } else { "panda" } do
			ZW[1] = id
			local nazwa = ("%d × %d, kul %d, %s"):format(e[1], e[2], n, id)
			sklep() kule(n, 90) ruch(500)
			local w = {}
			if n == 1 then w.rzadkosc, w.nazwa, w.zarobek = { litery(P.rzadT) }, { litery(P.nazwaT) }, { litery(P.dochT) } else w.tytul, w.rada = { litery(P.tytul) }, { litery(P.podT) } end
			w.dalej, w.gotowe, w.ile = { pole(P.dalej) }, { pole(P.gotowe) }, { pole(P.ileO) }
			for a, x in w do
				sprawdz(x[1] >= 0 and x[2] >= 0 and x[3] <= e[1] and x[4] <= e[2], nazwa .. ": " .. a .. " poza ekranem", x[1], x[2], x[3], x[4])
				for b, y in w do if a < b then sprawdz(osobno(x, y), nazwa .. ": " .. a .. " wchodzi na " .. b, x[1], x[2], x[3], x[4], "i", y[1], y[2], y[3], y[4]) end end
			end
			if n == 1 then sprawdz(w.nazwa[4] - w.nazwa[2] >= 20 and w.zarobek[4] - w.zarobek[2] >= 17, nazwa .. ": za małe pismo", w.nazwa[4] - w.nazwa[2], w.zarobek[4] - w.zarobek[2]) end
			if e[3] then sprawdz(P.dalej.Palec.AbsoluteSize.Y >= 40 and P.gotowe.Palec.AbsoluteSize.Y >= 40, nazwa .. ": przyciski na kciuk", P.dalej.Palec.AbsoluteSize.Y) end
			if e[4] then rowne(GS.SelectedObject, P.dalej, nazwa .. ": pad wybiera następne kule") end
			r:zamknij() ruch(40)
		end
	end
	ZW[1] = "panda"
end
rozmiar(667, 375, true)
rowne(#ostrzezenia, 0, "bez ostrzeżeń")
rowne(pod(PG), obiektow, "ekran nie dokłada obiektów")

-- awarie: wynik widać mimo wszystko, kamera wraca, a dalej otwiera się w rysunku. Na końcu, bo po awarii ekran nie wraca do 3D
sklep() A.bladW = 2.5 kule(5, 1) ruch(100) rowne(P.rodzaj, "sala", "jeszcze dobrze") ruch(60)
rowne(P.rodzaj, "kule", "po awarii rysunek") rowne(P.gotowy, true, "od razu wynik") rowne(P.pola[5].zw.Visible, true, "wszystkie zwierzaki") rowne(P.dalejT.Text, "OPEN 1 MORE", "można dalej") rowne(#ostrzezenia, 1, "jedno ostrzeżenie") rowne(r.dom.Visible, true, "okno wróciło") rowne(kamera.CameraType, Enum.CameraType.Custom, "kamera po awarii") sprawdz(tenSam(kamera.CFrame, LOBBY), "miejsce kamery po awarii")
P.dalej.Activated:Fire() rowne(P.rodzaj, "kule", "następna w rysunku") ruch(300) rowne(P.gotowy, true, "następna do końca") r:zamknij() wrocila(LOBBY, "po awarii")
print(if BLEDY == 0 then "WSZYSTKO DOBRZE" else "BŁĘDÓW: " .. BLEDY)
