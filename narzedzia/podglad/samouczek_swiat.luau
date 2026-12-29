-- Cały samouczek w prawdziwym świecie, krok po kroku: plac, łąka, bramka treningowa, zagroda, kotek i Two. Prowadzi go prawdziwe podłączenie z init.client.luau (Samouczek.luau i Przewodnik.luau), a sztuczny gracz robi to, o co prosi Two.
-- Skleja to podglad_samouczka.py: przed tym plikiem stoją SZER, WYS, FILM (klatek na sekundę albo nil), FILM_OD i FILM_DO. Każdy kadr to świat dla maluj.js i wiersz „H|numer|tabela” dla samouczek_hud.luau: co wtedy wie interfejs.
--@kawalek narzedzia/podglad/przewodnik_scena.luau|local V3, CF|if TRYB == "pozy"
local Samouczek, Katalog, Wzory = require(wezel("RS/Samouczek")), RSW("Katalog"), RSW("Wzory")
--@kawalek narzedzia/podglad/samouczek_test.luau|local function nowyStan()|---------------------------------------------------------------- udawana gra
local Postac, Zag, Trening = RSW("Postac"), RSW("Zwierzaki/Zagroda"), require(wezel("RS/Trening"))
local NRZ = 4 -- zagroda gracza
local st = nowyStan()
st.nrZagrody = NRZ

---------------------------------------------------------------- świat: ten sam co w filmie Przewodnika
cam.CFrame = Swiat.lobby() * CF(0, 12, 30)
local tlo = nowy("Folder")
tlo.Parent = workspace
local lobby = RSW("Lobby").nowe(tlo)
local boisko = RSW("Boisko").nowe(tlo, "trawa")
lobby:mojaZagroda(NRZ) lobby:moje(NRZ)
lobby:tabliczka(NRZ, "PLAYER")
local zag = Zag.nowa(tlo, LD.ZAGRODY[NRZ])
local dk = require(wezel("RS/DaneKota"))
local kot = Postac.nowa({ kosci = dk.kosci, siatki = dk.siatki, barwy = dk.barwy }, tlo, false)
local bram = Postac.nowa(require(wezel("RS/DaneBramkarza/zwykla")), tlo, true)
local trening = Trening.nowy(tlo)

---------------------------------------------------------------- gra: tyle z init.client.luau, ile potrzebuje samouczek
local t, gr = 0, gracz(LD.START, 0) -- gr: kotek i kamera w układzie lobby
gr:kamera()
local pilka, ma, u, bieglo = PILKA, false, 0, 0
local g = { tryb = "lobby", nr = 0, t = 0, u = 0 }
local kolo, traf, zlotych = nil, nil, 0 -- koło próby: { od, sr (środek złotego pola, 0–1) }; traf: chwila kliknięcia
local URZADZENIA = { { "tel", true, false }, { "pc", false, false }, { "pad", false, true } }
local mowi = {} -- [urządzenie] = w: to samo na trzech sterowaniach
local two = { w = { krok = 0 } }
local function nowaLogika()
	local s = {}
	for i in URZADZENIA do s[i] = Samouczek.nowy() end
	two.s = {
		klatka = function(_, dt, x)
			for i, q in URZADZENIA do
				x.dotyk, x.pad = q[2], q[3]
				mowi[i] = s[i]:klatka(dt, x)
			end
			return mowi[1]
		end,
		zdarzenie = function(_, co) for _, l in s do l:zdarzenie(co) end end,
		pomin = function() for _, l in s do l:pomin() end end,
	}
end
nowaLogika()
local proba = { o = { Visible = false } }
do
	local gracz, kamera, script, LobbyDane, Dane = { PlayerGui = { FindFirstChild = function() end } }, cam, wezel("RS"), LD, BD
	local PLASKO, CI, pas, czeka = V3(1, 0, 1), BD.CF:Inverse(), 0, false
	local Interfejs = { wOknie = function() return false end, proba = proba }
	local hud = { pomin = { Connect = function() end }, przewodnik = function() end, zajete = function() return false end, krzykT = { Visible = false } }
	local Dzwiek = { proba = function() end, sekretny = function() end }
	local Stan = { akcja = function(_, co) -- serwer
		if co == "pomin" then st.samouczek = 0 else st.poznane[co] = true end
		return true
	end }
	local function przesuniecie() return V3(0, 0, if g.nr > 0 then Swiat.Z[g.nr] else 0) end
	local function przodKata(k) return V3(-sin(k), 0, -cos(k)) end
	--@kawalek zrodla/klient/init.client.luau|---------------------------------------------------------------- samouczek: co, kiedy|---------------------------------------------------------------- jedna chwila skilla
end

---------------------------------------------------------------- kadr
local function lit(v) -- tabela jako kod Luau; punkty jako V3(…)
	if type(v) == "string" then return ("%q"):format(v) end
	if type(v) ~= "table" then return if type(v) == "number" then ("%.6g"):format(v) else tostring(v) end
	if getmetatable(v) == getmetatable(ZERO) then return ("V3(%.4f,%.4f,%.4f)"):format(v.X, v.Y, v.Z) end
	local l = {}
	for k, x in v do if type(x) ~= "function" then table.insert(l, (if type(k) == "string" then ("[%q]="):format(k) else ("[%d]="):format(k)) .. lit(x)) end end
	return "{" .. table.concat(l, ",") .. "}"
end
local poza, bylo, nrK, nastK, strzalOd = { zamach = 0, kop = 0, skok = 0 }, 0, 0, 0, 0
local function rysuj(nazwa)
	local C, przes = Swiat.lobby(), t - bylo
	bylo = t
	kot:ustaw(C * CF(gr.p) * CFrame.Angles(0, gr.kat, 0), { t = t, dt = max(DT, min(przes, 0.2)), bieg = gr.bieg, faza = gr.faza, ped = gr.v, stopa = 0, zamach = poza.zamach, kop = poza.kop, skok = poza.skok })
	bram:ustaw(Swiat.pas(1) * CF(BD.BRAMKA.Position + V3(0, 0, 1.6)) * CFrame.Angles(0, pi, 0), { t = t, dt = 1 / 30, broni = 1 })
	Swiat.ustaw(gr.p, 1 / 30)
	lobby:ustaw(t, 1 / 30, { gracz = gr.p })
	boisko:ustawPilke(pilka - V3(0, 0, LD.Z[1]) + Y * (BD.RP - pilka.Y), CFrame.Angles(-gr.faza, 0, 0))
	local widoczne, sa, oko, przod = {}, {}, cam.CFrame.Position, cam.CFrame.LookVector -- do kadru idzie tylko to, co kamera może widzieć
	for _, r in { tlo, workspace } do for _, d in r:GetDescendants() do
		if (d._klasa == "MeshPart" or d._klasa == "Part") and not sa[d] then
			local x, rr = d.CFrame.Position - oko, d.Size.Magnitude / 2
			if x:Dot(przod) > -rr and x.Magnitude < 230 + rr then
				sa[d] = true
				table.insert(widoczne, d)
			end
		end
	end end
	nrK += 1
	print(("KADR %d %.3f %s"):format(nrK, t, nazwa or two.w.krok))
	local a, b, r = nil, nil, nil
	if g.tryb == "trening" then a, b, r = trening:miejsca() end
	local s1, kam = Katalog.STREFY[1], {}
	for i = 1, 12 do kam[i] = cam.CFrame[i] end
	print(("H|%d|%s"):format(nrK, lit({
		t = t, nazwa = nazwa, st = st, tryb = g.tryb, nr = g.nr, ma = ma, u = u, w = mowi, kot = C * gr.p, strzalka = two.w.strzalka and C * two.w.strzalka, kam = kam, fov = cam.FieldOfView,
		kolo = kolo, traf = traf, zlotych = zlotych, miejsca = if a then { a, b, r } else nil, plus = g.plus, bramkarze = { { p = Swiat.pas(1) * V3(0, 7.2, -BD.DL + 2.4), nazwa = s1.bramkarz, sila = s1.sila, jak = Wzory.szanseZ(st, s1) } },
	})))
	zrzut({ { GetDescendants = function() return widoczne end } }, nrK / 100, cam.CFrame, cam.FieldOfView)
	g.plus = nil
end
local function klatka(cel, pred) -- jedna klatka gry; cel: dokąd biegnie gracz
	t += DT
	local z0, jest = gr.p, gr:krok(DT, cel, pred)
	g.nr = if gr.p.Z < LD.WEJSCIE_NA_PASY then 1 else 0
	if g.tryb == "lobby" and g.nr > 0 then g.tryb = "boisko" elseif g.tryb == "boisko" and g.nr == 0 then g.tryb = "lobby" end
	poza = { zamach = if g.tryb == "zamach" then min(1, (t - strzalOd) / 0.3) else 0, kop = 0, skok = 0 }
	if g.nr == 0 then zag:ustaw(t, DT) end
	st.monety += st.dochod * DT
	if g.tryb == "trening" then
		gr.kat = zawin(gr.kat + zawin(trening.kat - gr.kat) * (1 - exp(-DT * 11)))
		local w, kopnal = trening:ustaw(t)
		poza = w
		if traf == nil and kolo and t >= kolo.klik then
			traf, zlotych, proba.o.Visible = t, Katalog.TRENING.proba.podwojne, false
			two.s:zdarzenie("traf")
			trening:blysk()
		end
		if kopnal then
			local razy = if zlotych > 0 then Katalog.TRENING.proba.razy else 1
			zlotych = max(0, zlotych - 1)
			g.plus = { razy = razy, ile = razy * Wzory.zaKopniecie(st), p = Swiat.lobby() * (gr.p + trening.d * 2.6 + V3(0, 2.4, 0)) }
			st.sila = min(Katalog.STREFY[1].sila, st.sila + g.plus.ile)
			two.s:zdarzenie("kop")
		end
		trening:zloto(zlotych > 0)
		proba.o.Visible = kolo ~= nil and t >= kolo.od and traf == nil
	end
	if g.tryb == "boisko" then
		if not ma and (gr.p - pilka).Magnitude < 2.6 and g.wolno then ma, bieglo, st.samouczek = true, 0, max(st.samouczek, if st.samouczek > 0 then 4 else 0) end
		if ma then
			bieglo += (gr.p - z0).Magnitude
			u = min(1, bieglo / 95)
			pilka = gr.p + gr:kier() * 2.2
		else u = 0 end
	else u = 0 end
	if st.samouczek == 2 and st.sila >= Katalog.STREFY[1].sila then st.samouczek = 3 elseif st.samouczek == 1 and st.sila > 0 then st.samouczek = 2 end
	if st.samouczek == 5 and st.poznane.zagroda then st.samouczek = 6 end
	local V = V3(0, 0, if g.nr > 0 then Swiat.Z[g.nr] else 0)
	g.t, g.p, g.kat, g.pp, g.ma, g.u = t, gr.p - V, gr.kat, pilka - V + Y * BD.RP, ma, u
	two.klatka(DT)
	if FILM and g.tryb ~= "scena" and t >= FILM_OD and t <= FILM_DO and t + 1e-6 >= nastK then
		nastK = max(nastK, FILM_OD) + 1 / FILM
		rysuj()
	end
	return jest
end
local function zdjecie(nazwa) if not FILM then rysuj(nazwa) end end
local function czekaj(s, f) for _ = 1, math.round(s / DT) do klatka() if f and f() then return end end end
local function biegnij(cel, do_, pred) -- do_: kiedy skończyć przed celem
	gr.droga, gr.cel = {}, nil
	for _ = 1, 60 * 40 do if klatka(cel, pred) or do_ and do_() then return end end
	error("gracz nie dobiegł do " .. tostring(cel))
end
local function scena(s) -- strzał i kapsuła: tu ich nie rysujemy, widać je w podglad_kapsuly.py
	g.tryb, strzalOd = "zamach", t
	czekaj(0.35)
	g.tryb, ma, u = "scena", false, 0
	czekaj(s)
end

---------------------------------------------------------------- cały samouczek
-- 1: Two wita
czekaj(1.15) zdjecie("1 HI") czekaj(1.75)
-- 2: trening, w nim pierwsza próba
local pocz = t
gr.kat = 0
assert(trening:start(t, gr.p, gr.kam - math.rad(52), st.bramka), "nie ma miejsca na trening")
g.tryb = "trening"
czekaj(2.9)
st.sila = 11 -- skrót: następne kopnięcia wyglądają tak samo
czekaj(0.12) zdjecie("2 KICK")
do
	local Q = Katalog.TRENING.proba
	local sr = 0.63
	local pelny = 0.2 + (sr + Q.latwa.pole / 2) * Q.latwa.czas + 0.05 -- z Proba.luau: wejście koła, obieg do końca złotego pola, zapas przed kopnięciem
	local kopnie = trening:nastepny()
	while kopnie - pelny < t + 0.1 do kopnie += Katalog.TRENING.odstep end
	kolo = { od = kopnie - pelny, sr = sr }
	kolo.klik = kolo.od + 0.2 + sr * Q.latwa.czas
	czekaj(kolo.klik - t - 0.55) zdjecie("2 GOLD") czekaj(0.9, function() return traf ~= nil end)
end
czekaj(2.1)
st.sila = 23
czekaj(3, function() return st.sila >= Katalog.STREFY[1].sila end)
czekaj(0.7)
-- 3: do piłki
g.tryb, kolo, zlotych = "lobby", nil, 0
trening:stop()
g.wolno = true
czekaj(0.55)
biegnij(PILKA, function() return gr.p.Z < -4 end) zdjecie("3 FOLLOW")
biegnij(PILKA, function() return (gr.p - PILKA).Magnitude < 15 end) zdjecie("3 BALL")
biegnij(PILKA, function() return ma end)
-- 4: szczęście i strzał
biegnij(V3(13, 0, -98), function() return u > 0.2 end) zdjecie("4 RUN")
biegnij(V3(13, 0, -98))
biegnij(V3(-5, 0, -124), function() return u > 0.62 end) zdjecie("4 SHOOT")
czekaj(1.1)
scena(1.2)
-- 5: pierwszy zwierzak; HOME i do zagrody
st.gole, st.samouczek = 1, 5
zwierzak(st, "krolik", 2)
zag:pety(st.zagroda)
g.tryb, pilka, g.wolno = "boisko", PILKA, false
czekaj(1.3) zdjecie("5 HOME") czekaj(0.9)
do -- jak doLobby w init.client.luau
	local z = LD.ZAGRODY[NRZ].wejscie
	local d = z - LD.START
	gr.p, gr.v, gr.kat, g.tryb = LD.START, ZERO, atan2(-d.X, -d.Z), "lobby"
	gr.kam = gr.kat
	gr:kamera()
	czekaj(1.3) zdjecie("5 FOLLOW")
	biegnij(z + V3(3, 0, -1), function() return st.poznane.zagroda end)
	local od = t
	biegnij(z + V3(3, 0, -1), function() return t - od > 1.2 end) -- nie zatrzymuje się od razu, tylko dobiega do bramy
	czekaj(0.9) zdjecie("5 PEN") czekaj(2.6)
end
-- 6: jeszcze jeden gol
biegnij(PILKA, function() return gr.p.Z < 14 end) zdjecie("6 MORE")
g.wolno = true
if FILM then
	biegnij(PILKA, function() return ma end)
	biegnij(V3(-9, 0, -100))
	biegnij(V3(5, 0, -126), function() return u > 0.7 end)
	czekaj(0.8)
else
	g.nr, g.tryb, gr.p, gr.v = 1, "boisko", V3(5, 0, -126), ZERO
end
scena(0.5)
st.gole, st.samouczek = 2, 0
zwierzak(st, Katalog.SAMOUCZEK.przewodnik, 4)
zag:pety(st.zagroda)
g.tryb, pilka, g.wolno = "boisko", PILKA, false
czekaj(2.2) zdjecie("7 NEXT") czekaj(3)
if FILM then return end

---------------------------------------------------------------- zdania „na później”: Two nie chodzi już po trawie, mówi tylko z dymka
local function pozniej(nazwa, p, kat, f)
	st.poznane, st.odkryte, st.notesy, st.monety, st.gole, st.sila = {}, { krolik = true, dwojka = true }, {}, 40, 4, 40
	gr.p, gr.v, gr.kat, gr.kam, pilka, ma, bieglo, g.wolno = p, ZERO, kat, kat, PILKA, false, 0, false
	g.tryb = if p.Z < LD.WEJSCIE_NA_PASY then "boisko" else "lobby"
	gr:kamera()
	nowaLogika()
	czekaj(1.2)
	f()
	for _ = 1, 400 do
		klatka()
		if two.w.t1 then
			czekaj(0.3)
			return zdjecie(nazwa)
		end
	end
	error(nazwa .. ": nic nie powiedział")
end
pozniej("8 SPIN", V3(6, 0, -96), 0.1, function()
	two.s:zdarzenie("strata")
	ma, bieglo = true, 16
end)
pozniej("8 TAP", V3(-4, 0, -120), -0.1, function() st.sila, ma, bieglo = 20, true, 60 end)
pozniej("8 NOTEBOOK", LD.START, 0, function() st.monety = 1200 end)
pozniej("8 INDEX", LD.START, 0.2, function() st.odkryte.kura = true end)
pozniej("8 HERO", V3(0, 0, -84), 0, function() st.gole = Katalog.SAMOUCZEK.gole end)
