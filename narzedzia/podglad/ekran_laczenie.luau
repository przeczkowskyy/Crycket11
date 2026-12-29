-- Arkusz klatek łączenia zwierzaków (Interfejs/Laczenie.luau): PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py narzedzia/podglad/ekran_laczenie.luau <folder> --plansza 4
-- CO wybiera, co pokazać: { ekran, wariant pary, wielkość, ile par (1: MERGE, więcej: MERGE ALL) }; arkusz jednej próby: usuń resztę wierszy albo podmień CO w kopii poza repo.
local CO = { { "tel", "zwykly", "normal", 1 }, { "tel", "emerald", "normal", 1 }, { "tel", "plasma", "normal", 1 }, { "tel", "mieszane", "normal", 5 }, { "pc", "zwykly", "normal", 1 }, { "pc", "plasma", "normal", 1 } }
local JEDNA = { 0.08, 0.3, 0.45, 0.58, 0.7, 0.8, 0.92, 1.05, 1.3, 1.6, 1.9, 2.1 }
local WIELE = { 0.08, 0.3, 0.5, 0.7, 0.85, 1.0, 1.15, 1.32, 1.42, 1.6, 2.1, 2.6 }
local EKR = { tel = { 667, 375, true }, pc = { 1280, 720, false } }
local GAT = { "jelen", "lis", "kaczka", "jez", "mis", "sfinks" }
local st = { monety = 10950, sila = 1240, poziom = 7, xp = 22, xpMax = 40, buty = {}, bramki = {}, bramka = "bramka01", notesy = {}, skille = {}, zagroda = {}, plecak = {}, miejsca = 8, nrZagrody = 1, dochod = 0 }
local nr = 0
local function pet(id, w, r) nr += 1 return { uid = nr, id = id, wariant = w, rozmiar = r or "normal", dochod = Wzory.dochod(id, w, r or "normal") } end
local function licz() st.dochod = 0 for _, p in st.zagroda do st.dochod += p.dochod end end
local function polacz(uid) -- to samo co Stan.polacz, w skrócie: nowy idzie do zagrody
	local a, b
	for _, l in { st.zagroda, st.plecak } do for _, p in l do if p.uid == uid then a = p end end end
	if not a then return nil end
	for _, l in { st.zagroda, st.plecak } do for _, p in l do if p ~= a and Wzory.takieSame(a, p) then b = p end end end
	local n = b and Wzory.polaczony(a)
	if not n then return nil end
	for _, l in { st.zagroda, st.plecak } do for i = #l, 1, -1 do if l[i] == a or l[i] == b then table.remove(l, i) end end end
	local x = pet(a.id, n.wariant, n.rozmiar)
	table.insert(st.zagroda, x)
	return x
end
Interfejs.start({ akcja = function(_, co, uid)
	if co ~= "polacz" then return true, {} end
	task.wait(0.12)
	local ile, naj = 0, nil
	if uid then
		naj, ile = polacz(uid), 1
	else
		for _, l in { table.clone(st.zagroda), table.clone(st.plecak) } do for _, p in l do
			local x = polacz(p.uid)
			if x then ile += 1 if not naj or x.dochod > naj.dochod then naj = x end end
		end end
	end
	licz() Interfejs.stan(st, { zagroda = true, plecak = true, dochod = true })
	return true, { pet = naj, ile = ile }
end, trzymaj = function() end, slot = function() end })
for i, c in CO do
	st.zagroda, st.plecak = {}, {}
	for q = 1, 5 do table.insert(st.zagroda, pet(GAT[q], "gold", "big")) end
	if c[4] == 1 then
		table.insert(st.zagroda, 2, pet("jelen", c[2], c[3])) table.insert(st.plecak, pet("jelen", c[2], c[3]))
	else
		for q, w in { "obsidian", "ruby", "gold", "zwykly", "rainbow" } do for _ = 1, 2 do table.insert(st.plecak, pet(GAT[q], w, "normal")) end end
	end
	table.insert(st.plecak, pet("kaczka", "zwykly", "small")) table.insert(st.plecak, pet("krolik", "zwykly", "small"))
	licz()
	local e = EKR[c[1]]
	ekran(e[1], e[2], e[3]) Interfejs.ekran("lobby") Interfejs.stan(st, st) klatki(30)
	Interfejs.otworz("plecak", "pety") klatki(60)
	local R = PG.Crycket11.okno.Rama
	if c[4] == 1 then
		for _, x in R.Pety.Lista.Pole:GetChildren() do if x:FindFirstChild("Para") and x.Para.Visible and x.Visible and not R.Info:FindFirstChild("Polacz") then x.Activated:Fire() end end
		R.Info.Polacz.Activated:Fire()
	else
		R.Info.Guzik.Activated:Fire()
	end
	local t = 0
	for _, k in if c[4] == 1 then JEDNA else WIELE do
		while t < k - 1e-6 do klatki(1) t += 1 / 60 end
		zdjecie(("%d_%s_%s_%d"):format(i, c[1], c[2], k * 100 + 0.5))
	end
	klatki(60)
	Interfejs.B.konteksty.Okno.Zamknij.Pressed:Fire() klatki(30)
end
