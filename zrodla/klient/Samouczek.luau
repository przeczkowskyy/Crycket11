-- SAMOUCZEK: co w tej chwili mówi Two the Penguin, co świeci, gdzie stoi strzałka i gdzie ma być sam pingwin (projekt i powody: Sejf/Gra/Samouczek.md).
-- Sama logika: nie rysuje, nie pyta serwera i niczego nie blokuje. Wszystko wynika ze stanu gry i z tego, gdzie jest gracz, więc kto zrobi coś szybciej, straci piłkę, wróci do domu albo wyjdzie w połowie, zawsze widzi właściwy krok.
--   local s = Samouczek.nowy()
--   s:zdarzenie(co)   -- "kop" (kopnięcie w treningu) | "traf" (trafiona próba) | "strata" (obrońca zabrał piłkę) | "obrot" (ruletka)
--   s:zdarzenie("skill", id)   -- strzał zdobyty z notatnika: Two powie, co daje i jak go zobaczyć
--   s:zdarzenie("najlepsze")   -- EQUIP BEST w plecaku
--   s:pomin()         -- SKIP: od razu, bez czekania na serwer
--   local w = s:klatka(dt, x)   -- co klatkę; w to zawsze ta sama tabela
--   x: st (stan z serwera), tryb (g.tryb z init.client), nr (pas, 0 = plac), p (kotek), przod (dokąd patrzy kamera, poziomo), ma (piłkę), u (0–1: ile szczęścia nabite), czeka (strzał zamówiony, skill się jeszcze buduje),
--      dotyk, pad, okno (otwarte okno), kolo (na ekranie jest koło próby), zajete (na środku ekranu stoi coś ważniejszego); miejsca: pilka (na pasie gracza, a z placu ta na łące), laka (gdzie piłka czeka na łące), zagroda (może być nil), sklepy = { bramki, buty, notatniki } (kręgi wejścia); niesie (trzyma w łapkach notatnik); torba (otwarta zakładka plecaka albo nil).
--      Wszystkie miejsca w układzie lobby
--   w: krok (1–12, 0: samouczka nie ma), nowy (właśnie doszedł krok), t1, t2, pasek, ile, kropka, pomin (dymek: Interfejs/Dymek; t1 nil: Two milczy), swieci (nazwa z Dymek.MIEJSCA), strzalka (punkt), mocno (gracz nie wie, co dalej: wszystko większe),
--      prosto (schowaj przyciski, które na razie mylą), cel, jak, gest (Two w świecie: Przewodnik.idz i gest; przy "obok" cel to tylko to, co pokazuje), wyslij (akcja "samouczek" do serwera), koniec ("druzyna": właśnie wypada z kapsuły, a samouczek idzie dalej | "meta" | "pomin": Two znika z trawy),
--      rada (tylko przy otwartym plecaku: { zdanie na dolny pasek okna, co świeci: zakładka, "najlepsze" albo "zamknij" })
local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
local Katalog = require(Crycket:WaitForChild("Katalog"))
local Wzory = require(Crycket:WaitForChild("Wzory"))
local skrot = require(Crycket:WaitForChild("Liczby")).skrot
local V3 = Vector3.new
local K = Katalog.SAMOUCZEK
local PIERWSZA, TWO = Katalog.STREFY[1], K.przewodnik
local GRA = { lobby = true, trening = true, boisko = true } -- tylko wtedy gracz biega; w scenach, pod pasami i nad notatnikiem Two milczy, a zegary stoją
local PATRZY, KONIEC = 4, 6 -- tyle sekund stoi zdanie przy zagrodzie i ostatnie, o następnym celu
local PODBIEGA, PROWADZI = 3.5, 6 -- kto długo nie rusza: Two na zmianę podbiega do niego i znów prowadzi do celu
local WIDZIAL, PRZERWA, PO_SKIP, SPOKOJ = 1.5, 3, 10, 0.8 -- zdanie „na później” liczy się za przeczytane po tylu sekundach; cisza między dwoma zdaniami i po SKIP; tyle musi być spokojnie, zanim padnie
local WYSOKO, NISKO = V3(0, 7, 0), V3(0, 2.4, 0) -- strzałka nad bramą zagrody i sklepem; tuż nad piłką: wyżej zasłaniałaby siłę bramkarza, który stoi w tej samej linii
local PRZY_SKLEPIE = 5 -- z tylu studów widać już zielony przycisk sklepu
-- kroki po dołączeniu Two: sklep, najtańsza rzecz, na którą starcza prezent, i co ona daje
local ZAKUPY = {
	[7] = { sklep = "bramki", rzecz = Katalog.BRAMKI[2], po = "GOAL = MORE POWER!", kup = "BUY A NEW GOAL!" },
	[8] = { sklep = "buty", rzecz = Katalog.BUTY[1], po = "BOOTS = SPEED!", kup = "BUY YOUR BOOTS!" },
	[9] = { sklep = "notatniki", rzecz = Katalog.NOTATNIKI[1], po = "NOTEBOOK = SKILL!", kup = "BUY A NOTEBOOK!" },
}
local JESZCZE = { [6] = { "ONE MORE GOAL", "AND I'M IN!" }, [12] = { "SCORE A GOAL", "TO SEE YOUR SKILL!" } } -- kroki, w których gracz umie już strzelać: jedno zdanie aż do strzału
-- kroki 10 i 11, już w oknie plecaka: gdzie leży to, co gracz przed chwilą kupił
local RZECZY = { { "bramki", "GOALS", "YOUR NEW GOAL IS HERE!" }, { "buty", "BOOTS", "YOUR BOOTS ARE HERE!" }, { "skille", "SKILLS", "YOUR SKILLS ARE HERE!" } }
local CZYTA = 2.2 -- tyle sekund stoi zdanie w oknie, zanim przyjdzie następne
local S = {}
S.__index = S

function S.nowy()
	return setmetatable({ w = { krok = 0 }, krok = 0, naj = 0, stoi = 0, bezruch = 0, stal = 9, przerwa = 0, spokoj = 0, wyslane = {}, gestOd = 0 }, S)
end
function S:_odNowa() -- z panelu admina: jak u nowego gracza
	for _, k in { "pominiety", "kopal", "trafil", "strata", "obrocil", "przy", "widzial", "final", "pozne", "czekaGest", "kotwica", "klucz", "nauczyl", "daje", "obejrzane", "wZagrodzie", "najlepsze", "dosc" } do self[k] = nil end
	self.krok, self.naj, self.przerwa, self.wyslane = 0, 0, 0, {}
end
function S:pomin()
	self.pominiety = true
end
function S:zdarzenie(co, id)
	if co == "kop" then
		self.kopal = true
		if self.klucz == "kopie" then self.stoi, self.czekaGest = 0, "skok" end -- kto ma już dość siły i dalej kopie, ten nie wie, że pora biec
	elseif co == "traf" then
		self.trafil, self.czekaGest = true, "brawo"
	elseif co == "strata" then
		self.strata = true
	elseif co == "obrot" then
		self.obrocil = true
	elseif co == "skill" then
		self.nauczyl = id
	elseif co == "najlepsze" then
		self.najlepsze = true
	end
end

---------------------------------------------------------------- pomocnicze
local function jak(x, palec, pad, klawisz) return if x.dotyk then palec elseif x.pad then pad else klawisz end
local function daleko(a, b) return ((a - b) * V3(1, 0, 1)).Magnitude end
local PUSTE = {}
local function zna(st, id) return (st.poznane or PUSTE)[id] end -- co gracz już widział, według serwera
local function coDaje(st, w) -- liczby założonego strzału
	local szczescie, sila = Wzory.strzal(st)
	w.t1, w.t2 = "X" .. tostring(szczescie) .. " LUCK FOR PETS", "+" .. skrot(sila) .. " KICK POWER!"
end
local function odkryte(st) -- ile różnych zwierzaków gracz już miał
	local n = 0
	for _ in st.odkryte or {} do n += 1 end
	return n
end
local function nastepnaKraina(st) -- pierwsza za łąką, na którą gracz jest za słaby. Łąka się nie liczy, choćby brakowało mu na niej siły: kto kończy samouczek, ten już na niej strzelał, najwyżej z „TAP TAP TAP”
	for _, s in Katalog.STREFY do if s ~= PIERWSZA and not Wzory.czyGol(st, s) then return s end end
	return nil
end
local function nastepnaNagroda(st) -- bohater albo strzał, na który trzeba jeszcze pozbierać gole; tej, która przyjdzie przy najbliższym golu, nie trzeba zapowiadać
	local n, brakuje = Wzory.nastepnaNagroda(st)
	return if n and brakuje > 0 then n else nil
end

---------------------------------------------------------------- który krok
function S:_ktory(x)
	local st = x.st
	if (st.samouczek or 0) == 0 or self.pominiety then return 0 end
	if Wzory.maBohatera(st, TWO) then
		local ile = Wzory.poTwo(st)
		return if ile < 6 then 7 + ile else 0
	end
	if st.gole > 0 then return if x.zagroda and (self.przy or not (self.widzial or zna(st, "zagroda"))) then 5 else 6 end
	local szansa = Wzory.szanseZ(st, PIERWSZA)
	if szansa == "gol" or szansa == "tap" and x.nr > 0 then return if x.ma then 4 else 3 end
	return if self.kopal or st.sila > 0 or x.tryb == "trening" then 2 else 1
end

---------------------------------------------------------------- w otwartym plecaku: Two milczy, a prowadzą pasek na dole okna i pierścień
function S:_torba(dt, x, w)
	if w.krok == 10 then
		local o = self.obejrzane or {}
		self.obejrzane = o
		for _, r in RZECZY do
			if (o[r[1]] or 0) >= CZYTA then continue end
			if x.torba ~= r[1] then
				w.rada = { "TAP " .. r[2] .. "!", r[1] }
			else
				o[r[1]] = (o[r[1]] or 0) + dt
				w.rada = { r[3] }
			end
			return
		end
		if x.st.skill == "zwykly" then -- na banerze wybrał OK
			w.rada = if x.torba == "skille" then { "TAP YOUR SKILL, THEN EQUIP!" } else { "TAP SKILLS!", "skille" }
		else
			w.wyslij = self:_raz("ekwipunek")
			w.rada = { "NOW TAP PETS!", "pety" }
		end
	elseif w.krok == 11 then
		if x.torba ~= "pety" then
			w.rada = { "NOW TAP PETS!", "pety" }
			return
		end
		local t = self.wZagrodzie or 0
		if t < CZYTA then
			self.wZagrodzie, w.rada = t + dt, { "PETS IN THE PEN MAKE PAWS!" }
		elseif not self.najlepsze then
			w.rada = { "TAP EQUIP BEST!", "najlepsze" }
		elseif t < 2.5 * CZYTA then
			self.wZagrodzie, w.rada = t + dt, { "TAP A PET TWICE TO MOVE IT" }
		else
			w.wyslij, self.dosc = self:_raz("zwierzaki"), true
			w.rada = { "ALL DONE! CLOSE THE BAG", "zamknij" }
		end
	elseif w.krok == 12 and self.dosc then
		w.rada = { "ALL DONE! CLOSE THE BAG", "zamknij" }
	end
end
function S:_raz(id) -- do serwera tylko raz
	if self.wyslane[id] then return nil end
	self.wyslane[id] = true
	return id
end

---------------------------------------------------------------- co mówi w tym kroku → klucz zdania i miara postępu (ma maleć)
local function pasek(w, ma, trzeba)
	w.pasek, w.ile = math.min(1, ma / trzeba), skrot(ma) .. "/" .. skrot(trzeba)
end
local function zakupy(x, w, z) -- kroki 7–9: do domu, do sklepu, kup; z notatnikiem jeszcze: weź do łapek i otwórz
	local st, cel = x.st, x.sklepy[z.sklep]
	local maNotes = w.krok == 9 and #st.notesy > 0
	if not maNotes and st.monety < z.rzecz.cena then -- wydał prezent na co innego: to zdanie zostaje, także na boisku, dopóki nie uzbiera całej ceny
		w.t1 = "SAVE UP PAWS!" -- sam pasek: strzałka pod monetami wchodziłaby na licznik nagród
		pasek(w, st.monety, z.rzecz.cena)
		return "zbiera", -100 * st.monety / z.rzecz.cena
	elseif x.nr > 0 then
		w.t1, w.t2, w.swieci = if w.krok == 7 then "+" .. skrot(K.prezent) .. " PAWS FOR YOU!" else "LET'S GO SHOPPING!", jak(x, "TAP HOME TO SHOP!", "PRESS B TO SHOP!", "PRESS H TO SHOP!"), "dom"
		return "dom"
	elseif maNotes then
		if x.niesie then
			w.t1, w.t2 = "OPEN IT NOW!", jak(x, "TAP THE BUTTON!", "PRESS X!", "PRESS E!")
			return "otworz"
		end
		w.t1, w.t2, w.swieci = "HOLD YOUR NOTEBOOK!", jak(x, "TAP IT BELOW!", "OPEN YOUR BAG!", "PRESS 2!"), if x.pad then "plecak" else "notes"
		return "wez"
	end
	local d = daleko(x.p, cel)
	w.cel, w.jak = cel, "prowadz"
	if d < PRZY_SKLEPIE then
		w.t1, w.t2 = z.kup, jak(x, "TAP THE BUTTON!", "PRESS X!", "PRESS E!")
		return "sklep" .. w.krok
	end
	w.t1, w.t2, w.strzalka = z.po, "FOLLOW ME!", cel + WYSOKO
	return "do sklepu" .. w.krok, d
end
function S:_mowi(x, w)
	local st, krok = x.st, w.krok
	local szansa = Wzory.szanseZ(st, PIERWSZA)
	w.jak = "obok"
	if x.czeka then
		w.t1 = "GET READY..."
		return "czeka"
	elseif ZAKUPY[krok] then
		return zakupy(x, w, ZAKUPY[krok])
	elseif krok == 10 or krok == 11 then -- plecak: reszta w S:_torba
		w.t1 = if krok == 10 then "SEE YOUR NEW STUFF" else "NOW SEE YOUR PETS"
		if x.nr > 0 then
			w.t2, w.swieci = jak(x, "TAP HOME FIRST!", "PRESS B FIRST!", "PRESS H FIRST!"), "dom"
			return "dom"
		end
		w.t2, w.swieci = "IN THE BACKPACK!", "plecak"
		return "torba"
	elseif krok == 12 and st.skill == "zwykly" then -- zdjął strzał
		w.t1, w.t2, w.swieci = "EQUIP YOUR SKILL", "IN THE BACKPACK!", if x.nr == 0 then "plecak" else nil
		return "zaloz"
	elseif krok == 12 and not x.ma and (self.daje or 0) < K.zdanie then
		coDaje(st, w)
		return "daje"
	elseif krok == 5 then -- pierwszy zwierzak: niech gracz zobaczy, skąd biorą się monety
		if self.przy then
			w.t1, w.t2 = if (st.dochod or 0) > 0 then "+" .. skrot(st.dochod) .. " PAWS / SEC!" else "PETS MAKE PAWS!", "GET MORE PETS!"
			w.swieci, w.cel, w.jak = "monety", x.zagroda, "prowadz" -- Two stoi już przy wejściu i pokazuje do środka
			return "patrzy"
		end
		w.t1 = "PETS MAKE PAWS!"
		if x.nr > 0 then
			w.t2, w.swieci = jak(x, "TAP HOME TO SEE!", "PRESS B TO SEE!", "PRESS H TO SEE!"), "dom"
			return "dom"
		end
		w.t2, w.strzalka, w.cel, w.jak = "LOOK! FOLLOW ME!", x.zagroda + WYSOKO, x.zagroda, "prowadz"
		return "zagroda", daleko(x.p, x.zagroda)
	end
	if szansa == "slaby" or szansa == "tap" and x.nr == 0 then -- jeszcze za słaby
		if x.nr > 0 then
			w.t1, w.t2, w.swieci = "TOO WEAK!", jak(x, "TAP HOME!", "PRESS B TO TRAIN!", "PRESS H TO TRAIN!"), "dom"
			return "slaby"
		elseif x.tryb == "trening" then
			pasek(w, Wzory.silaRazem(st), PIERWSZA.sila)
			if x.kolo and not self.trafil then w.t1 = "HIT THE GOLD!" else w.t1, w.swieci = "KICK UP TO " .. skrot(PIERWSZA.sila) .. " POWER!", "sila" end
			return "kopie"
		end
		local co = jak(x, "TAP THE GOAL!", "PRESS Y AND KICK!", "PRESS 1 AND KICK!")
		if krok == 1 then w.t1, w.t2 = "HI! I'M TWO!", co else
			w.t1 = co
			pasek(w, Wzory.silaRazem(st), PIERWSZA.sila)
		end
		w.swieci = "trening"
		return "slot"
	elseif x.nr > 1 and Wzory.szanseZ(st, Katalog.STREFY[x.nr]) == "slaby" then -- przebiegł za pierwszą bramkę
		w.t1, w.t2, w.strzalka, w.cel, w.jak = "TOO FAR!", "BACK TO THE MEADOW!", x.laka + WYSOKO, x.laka, "prowadz"
		return "za daleko", daleko(x.p, x.laka)
	elseif x.ma then
		if JESZCZE[krok] then w.t1, w.t2 = JESZCZE[krok][1], JESZCZE[krok][2] else w.t1, w.t2, w.swieci = "RUN!", "LUCK = RARER PETS!", "szczescie" end
		if x.u < K.szczescie then return "biegnie", -50 * x.u end
		w.swieci = "strzal"
		if szansa == "tap" then w.t1, w.t2 = "ALMOST! SHOOT,", "THEN TAP TAP TAP!" else w.t1, w.t2 = "NOW SHOOT!", jak(x, "TAP SHOOT!", "PRESS X!", "PRESS E!") end
		return "strzela"
	end
	if JESZCZE[krok] then w.t1, w.t2 = JESZCZE[krok][1], JESZCZE[krok][2] elseif x.nr > 0 then w.t1, w.t2 = "GET THE BALL!", "RUN INTO IT!" else w.t1, w.t2 = "STRONG ENOUGH!", "FOLLOW ME!" end
	w.strzalka, w.cel, w.jak = x.pilka + NISKO, x.pilka, "prowadz"
	return "pilka" .. math.min(x.nr, 1), daleko(x.p, x.pilka)
end

---------------------------------------------------------------- zdania „na później”: każde raz w życiu, w chwili, w której się przydaje, także po SKIP. szybko: może przerwać samouczek, reszta czeka na spokój
-- kiedy: czy to ta chwila; mowi: co i co świeci; juz: gracz właśnie to robi albo chwila minęła, więc zdanie znika przed czasem
local POZNE = {
	{
		id = "obrona", szybko = true, -- mówi dopiero, gdy gracz znów ma piłkę: bez niej ruletka nie działa
		kiedy = function(s, x) return s.strata and x.ma and not s.obrocil end,
		mowi = function(x, w) w.t1, w.t2, w.swieci = jak(x, "TAP SPIN TO GET", "PRESS RB TO SPIN", "PRESS Q TO SPIN"), "PAST THEM!", "ruletka" end,
		juz = function(s, x) return s.obrocil or not x.ma end,
	},
	{
		id = "tap", szybko = true,
		kiedy = function(_, x) return x.ma and x.nr > 0 and x.u >= K.szczescie and Wzory.szanseZ(x.st, Katalog.STREFY[x.nr]) == "tap" end,
		mowi = function(_, w) w.t1, w.t2, w.swieci = "ALMOST! SHOOT,", "THEN TAP TAP TAP!", "strzal" end,
		juz = function(_, x) return not x.ma end,
	},
	{
		id = "notatnik",
		kiedy = function(_, x) return x.nr == 0 and #x.st.notesy == 0 and x.st.monety >= Katalog.NOTATNIKI[1].cena and not Wzory.zNotatnika(x.st) end,
		mowi = function(x, w) w.t1, w.t2, w.strzalka = "A NOTEBOOK!", "LEARN A SKILL!", x.sklepy.notatniki + WYSOKO end,
		juz = function(_, x) return x.nr > 0 or #x.st.notesy > 0 end,
	},
	{
		id = "zaloz", -- na banerze wybrał OK zamiast EQUIP, a zwykłe kopnięcie nic nie daje
		kiedy = function(s, x) return s.nauczyl ~= nil and x.tryb == "lobby" and x.st.skill == "zwykly" end,
		mowi = function(_, w) w.t1, w.t2, w.swieci = "EQUIP YOUR SKILL", "IN THE BACKPACK!", "plecak" end,
		juz = function(_, x) return x.st.skill ~= "zwykly" or x.tryb ~= "lobby" end,
	},
	{
		id = "skill", -- co daje strzał z pierwszego notatnika: baner pokazuje samą nazwę i rzadkość
		kiedy = function(s, x) return s.nauczyl ~= nil and x.st.skill == s.nauczyl end,
		mowi = function(x, w) coDaje(x.st, w) end,
		juz = function(s, x) return x.st.skill ~= s.nauczyl end,
	},
	{
		id = "popis", -- jak wygląda, pokaże najlepiej sam strzał
		kiedy = function(s, x) return s.nauczyl ~= nil and x.st.skill == s.nauczyl and not x.ma and x.tryb ~= "trening" and (s.wyslane.skill or zna(x.st, "skill")) end,
		mowi = function(x, w) w.t1, w.t2, w.strzalka = "SCORE A GOAL", "TO SEE YOUR SKILL!", x.pilka + NISKO end,
		juz = function(_, x) return x.ma or x.tryb == "trening" end,
	},
	{
		id = "polacz", -- pierwsza para takich samych zwierzaków
		kiedy = function(_, x) return x.tryb == "lobby" and Wzory.pary(x.st) > 0 end,
		mowi = function(_, w) w.t1, w.t2, w.swieci = "TWO THE SAME PETS?", "MERGE THEM!", "plecak" end,
		juz = function(_, x) return x.tryb ~= "lobby" or Wzory.pary(x.st) == 0 end,
	},
	{
		id = "index",
		kiedy = function(_, x) return not x.ma and x.tryb ~= "trening" and odkryte(x.st) >= K.okazy end,
		mowi = function(_, w) w.t1, w.t2, w.swieci = "COLLECT THEM ALL!", "OPEN THE INDEX!", "index" end,
		juz = function(_, x) return x.ma or x.tryb == "trening" end,
	},
	{
		id = "bohater", -- następna nagroda za gole. Nazwa stoi sama w wierszu, żeby zmieściła się każda: lista rośnie z odcinkami filmu. Na placu świeci licznik, który po stuknięciu otwiera okno GOAL REWARDS
		kiedy = function(_, x) return not x.ma and x.st.gole >= K.gole and nastepnaNagroda(x.st) ~= nil end,
		mowi = function(x, w)
			local n = nastepnaNagroda(x.st)
			w.t1 = n.nazwa:upper() .. (if n.bohater then "" else " SHOT")
			w.t2 = (if n.bohater then "JOINS AT " else "YOURS AT ") .. skrot(n.gole) .. " GOALS!"
			if x.tryb == "lobby" then w.swieci = "nagrody" end
		end,
		juz = function(_, x) return nastepnaNagroda(x.st) == nil end,
	},
}
S.POZNE = POZNE
function S:_pozne(dt, x, w) -- → czy teraz mówi takie zdanie
	local p = self.pozne
	if p then
		p.t += dt
		if p.t >= WIDZIAL and not self.wyslane[p.z.id] then
			self.wyslane[p.z.id], w.wyslij = true, p.z.id
		end
		if p.t < K.zdanie and not p.z.juz(self, x) then
			p.z.mowi(x, w)
			return true
		end
		self.pozne, self.przerwa = nil, 0
		return false
	end
	self.przerwa += dt
	self.spokoj = if x.zajete or x.czeka then 0 else self.spokoj + dt
	local cicho = w.krok == 0 and not self.final and self.przerwa >= PRZERWA and self.spokoj >= SPOKOJ
	if self.klucz == "zbiera" and w.krok > 0 then return false end -- SAVE UP PAWS! niczym się nie zasłania; podpowiedzi poczekają
	for _, z in POZNE do
		if self.wyslane[z.id] or zna(x.st, z.id) or not (z.szybko or cicho) or not z.kiedy(self, x) then continue end
		self.pozne = { z = z, t = 0 }
		z.mowi(x, w)
		return true
	end
	return false
end

---------------------------------------------------------------- Two w świecie
function S:_two(dt, x, w)
	if w.krok <= 2 and x.nr == 0 then -- stoi przed kotkiem, z lewej strony kadru: z prawej jest bramka treningowa. Gdy gracz się przeniesie, idzie obok i staje dopiero, gdy on stanie
		local k = self.kotwica
		if (not k or daleko(x.p, k.p) > 6) and self.stal > 0.7 then
			local f = x.przod
			k = { p = x.p, cel = x.p + f * 5.5 + V3(f.Z, 0, -f.X) * 6 }
			self.kotwica = k
		end
		if k and daleko(x.p, k.p) <= 6 then w.cel, w.jak = k.cel, "stoj" end
	else
		self.kotwica = nil
	end
	local dlugo = self.stoi - K.stoi[2]
	local podbiega = dlugo >= 0 and w.jak == "prowadz" and dlugo % (PODBIEGA + PROWADZI) < PODBIEGA
	if podbiega then -- do gracza, pokazuje mu stamtąd cel, a potem prowadzi jeszcze raz
		w.jak = "obok"
		if not self.podbiega then self.gestOd, self.pokazal = 0, false end
	end
	self.podbiega = podbiega
	-- gesty: to, co się właśnie stało, przed tym, co robi z nudów. Gdy prowadzi, sam czeka, macha i pokazuje cel (Przewodnik)
	self.gestOd += dt
	if self.czekaGest then
		w.gest, self.czekaGest = self.czekaGest, nil
	elseif podbiega then
		if not self.pokazal and self.gestOd > 1 then self.pokazal, w.gest = true, "wskazuje" end -- najpierw dobiega
	elseif w.jak ~= "prowadz" and dlugo >= 0 and self.gestOd > 4 then
		self.ktory = not self.ktory
		w.gest = if self.ktory then "macha" elseif x.ma and w.krok >= 4 then "wskazuje" else "skok" -- z boku gracza na boisku pokazuje bramkę
	elseif w.mocno and dlugo < 0 and w.jak ~= "prowadz" and self.gestOd > 3 then
		w.gest = "skok"
	elseif w.krok == 1 and not w.mocno and self.gestOd > 5 then
		w.gest = "macha"
	end
	if w.gest then self.gestOd = 0 end
end

---------------------------------------------------------------- jedna klatka
local NA_KROK = { "macha", "skok", "brawo", "brawo", "brawo", "macha", "brawo", "brawo", "brawo", "brawo", "skok", "brawo" } -- czym Two wita nowy krok
function S:klatka(dt, x)
	local st, w = x.st, self.w
	table.clear(w)
	-- samouczek ruszył od nowa: serwer cofa krok tylko na życzenie z panelu admina
	local jest = st.samouczek or 0
	if self.byl and jest > 0 and (self.byl == 0 or jest < self.byl) then self:_odNowa() end
	self.byl = jest
	local gra = GRA[x.tryb] == true and not x.okno
	if gra then
		if self.p and daleko(x.p, self.p) > 3 * dt then self.bezruch, self.stal = 0, 0 else
			self.bezruch += dt
			self.stal += dt
		end
		self.p = x.p
		if self.przy then
			self.przy -= dt
			if self.przy <= 0 then self.przy, self.widzial = nil, true end
		end
	end
	local krok = self:_ktory(x)
	w.krok, w.prosto = krok, krok > 0 and krok <= 5 or krok >= 7 and krok <= 11 and x.nr > 0 -- po prezencie na boisku ma świecić sam HOME, a nie stać w tłoku z plecakiem i sklepem za Robux
	if krok ~= self.krok then
		w.nowy = krok > self.naj and self.naj > 0 -- odzyskana piłka to nie nowy krok
		if w.nowy or self.naj == 0 then self.czekaGest = NA_KROK[krok] end
		if krok > 6 and self.krok > 0 and self.krok <= 6 then w.koniec = "druzyna" end
		self.naj = math.max(self.naj, krok)
		if krok == 0 then
			w.koniec = if self.pominiety then "pomin" else "meta"
			self.przerwa = if self.pominiety then PRZERWA - PO_SKIP else 0
			if not self.pominiety and Wzory.maBohatera(st, TWO) and nastepnaKraina(st) then self.final = KONIEC end
			self.czekaGest = nil
		end
		self.krok = krok
	end
	local zamach = x.tryb == "zamach"
	if zamach and not self.zamach and krok > 0 then w.gest = "brawo" end
	if zamach then self.nauczyl = nil end -- właśnie zobaczy go sam
	self.zamach = zamach
	if not gra then
		if x.torba then self:_torba(dt, x, w) end
		if not x.torba and krok == 12 then self.dosc = nil end
		local p = self.pozne
		if x.okno and p and p.z.id == "index" then self.pozne, self.przerwa, self.wyslane.index, w.wyslij = nil, 0, true, "index" end -- otworzył spis, więc już wie
		return w
	end
	if self:_pozne(dt, x, w) then
		if krok > 0 then -- Two i strzałka zostają przy swoim kroku, zmienia się tylko zdanie
			local t1, t2, sw, wyslij = w.t1, w.t2, w.swieci, w.wyslij
			self:_mowi(x, w)
			w.t1, w.t2, w.swieci, w.wyslij, w.pasek, w.ile = t1, t2, sw, wyslij, nil, nil
			self:_two(dt, x, w)
		end
		return w
	end
	if krok == 0 then
		if self.final then
			if self.final < KONIEC or self.spokoj >= SPOKOJ then -- po scenie i po napisie, ile zarabia
				self.final -= dt
				local s = nastepnaKraina(st)
				if s then w.t1, w.t2 = "NEXT: " .. skrot(s.sila) .. " POWER", "FOR " .. s.nazwa .. "!" end
			end
			if self.final <= 0 then self.final, self.przerwa = nil, 0 end
		end
		return w
	end
	if krok == 5 and x.nr == 0 and not self.przy and x.tryb == "lobby" and daleko(x.p, x.zagroda) < K.blisko then
		self.przy, w.wyslij, self.czekaGest = PATRZY, "zagroda", "wskazuje"
	end
	local klucz, miara = self:_mowi(x, w)
	-- postęp: nowe zdanie albo krok bliżej celu. Kto biega w kółko, też nie wie, co dalej, więc sam ruch się nie liczy
	if klucz ~= self.klucz then
		self.klucz, self.stoi, self.miara = klucz, 0, miara
		if klucz == "strzela" then self.czekaGest = "skok" end -- pora na strzał: Two wyskakuje, zanim gracz przeczyta zdanie
	end
	self.stoi += dt
	if klucz == "daje" then self.daje = (self.daje or 0) + dt end
	if miara then
		if miara < self.miara - 2 then self.miara, self.stoi = miara, 0 elseif miara > self.miara + 6 then self.miara = miara end
	end
	w.mocno = self.stoi >= K.stoi[1] and klucz ~= "patrzy" and klucz ~= "czeka" and klucz ~= "daje"
	if w.mocno and w.jak == "prowadz" and w.strzalka and self.bezruch >= K.stoi[1] / 2 then w.t2 = jak(x, "DRAG TO RUN!", "USE THE LEFT STICK!", "RUN: W A S D KEYS!") end -- może nie wie, jak się biega
	w.kropka = krok
	w.pomin = x.tryb ~= "trening" -- w treningu dzieci stukają po całym ekranie, żeby trafić w złote pole
	self:_two(dt, x, w)
	return w
end
return S
