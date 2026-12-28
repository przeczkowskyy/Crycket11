-- Interfejs do kadrów z samouczek_swiat.luau: prawdziwy HUD, dymek, strzałka świata, koło próby i cyferki, w tej samej chwili gry. Skleja to podglad_samouczka.py: przed tym plikiem stoją KADRY, FILM i URZADZENIA.
local hud, proba, Q = Interfejs.hud, Interfejs.proba, Katalog.TRENING.proba
Interfejs.start({ akcja = function() return true end, trzymaj = function() end, slot = function() end })
local function gdzie(q) return if q.tryb == "boisko" or q.tryb == "zamach" then "boisko" else "lobby" end
local function swiat(q, w) -- to, co w grze idzie co klatkę z init.client.luau
	kamera.CFrame, kamera.FieldOfView = CFrame.new(table.unpack(q.kam)), q.fov
	hud:bramkarze(q.bramkarze)
	hud:strzalka(q.strzalka, T, q.kot, if w.mocno then 1.5 else nil)
	if q.nr > 0 then
		local maks = Katalog.STREFY[q.nr].maks
		hud:szczescie(1 + (maks - 1) * q.u, maks, 1, 1)
		hud:ruletka(0, 0, false)
	end
	if q.miejsca then proba:gdzie(table.unpack(q.miejsca)) end
	if q.kolo and q.t >= q.kolo.od and not q.traf then -- koło stoi dokładnie tam, gdzie jest w tej chwili gry
		if not proba.gra or not proba.k or proba.k.nasze ~= q.kolo.od then
			proba:zeruj()
			proba.wprawa = 0
			proba:start(T + 1)
			proba.k = { od = 0, czas = Q.latwa.czas, a = q.kolo.sr - Q.latwa.pole / 2, b = q.kolo.sr + Q.latwa.pole / 2, latwa = true, nasze = q.kolo.od }
		end
		proba.k.od = T - (q.t - q.kolo.od)
	end
	hud:przewodnik(w)
end
local function cyferka(q) if q.plus then hud:plus("+" .. require(CR.Liczby).skrot(q.plus.ile), q.plus.p, if q.plus.razy > 1 then Interfejs.B.ZLOTO else Interfejs.B.BIEL, T, q.plus.razy) end end
local function stan(q, zmiany)
	Interfejs.stan(q.st, zmiany)
	hud:zaznacz(if q.tryb == "trening" then 1 else nil)
end
if not FILM then -- plansza: każdy kadr na każdym urządzeniu, gdy wszystko już stoi na miejscu
	for _, e in URZADZENIA do
		ekran(e[3], e[4], e[5], e[6])
		for i, q in KADRY do
			local w = q.w[e[2]]
			hud:przewodnik({})
			proba:stop()
			stan(q, q.st)
			Interfejs.ekran("") Interfejs.ekran(gdzie(q))
			for n = 1, 100 do
				if n == 90 and q.tryb == "trening" then cyferka(q) end
				swiat(q, w)
				klatki(1)
			end
			zdjecie(("%02d_%s"):format(i, e[1]))
		end
	end
	return
end
local e = URZADZENIA[1]
ekran(e[3], e[4], e[5], e[6])
local stary
for i, q in KADRY do
	local w = q.w[e[2]]
	local dt = if stary then q.t - stary.t else 1
	if not stary or gdzie(stary) ~= gdzie(q) or dt > 0.4 then
		if dt > 0.4 then Interfejs.ekran("") end
		Interfejs.ekran(gdzie(q))
	end
	local zmiany = {}
	for _, k in { "sila", "monety", "gole", "dochod", "samouczek" } do if not stary or stary.st[k] ~= q.st[k] then zmiany[k] = true end end
	if not stary then stan(q, q.st) elseif next(zmiany) or stary.tryb ~= q.tryb then
		if zmiany.gole or zmiany.dochod then for _, k in { "zagroda", "odkryte" } do zmiany[k] = true end end
		stan(q, zmiany)
	end
	if q.traf and not (stary and stary.traf) and proba.k then proba:klik(q.kolo.sr) end
	if q.tryb ~= "trening" and proba.gra then proba:stop() end
	cyferka(q)
	for _ = 1, math.max(1, math.round(math.min(dt, 0.4) * 60)) do
		swiat(q, w)
		klatki(1)
	end
	zdjecie(("%04d"):format(i))
	stary = q
end
