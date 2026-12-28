-- Próby życia sekretnych zwierzaków i bohaterów filmu w zagrodzie (Sekrety.luau), poza Studio. Uruchamia je podglad_sekretow.py --test (skleja zegar i planistę z test_kapsuly.luau, moduły gry i ten plik).
-- CZESC: 1 i 2 to popisy (po pięć zwierzaków), 3 to reszta, pusta: wszystko.
-- Pilnują: nic nie zostaje po zwierzaku ani po zagrodzie, najwyżej ILE kostek na zwierzaka i MAKS zwierzaków naraz, sąsiedzi wracają na ziemię i do swojego czasu,
-- nikt nie skacze między klatkami ani nie wychodzi za płotek, kostki nie wchodzą w ziemię, nie wylatują poza zagrodę i nie zasłaniają napisu z zarobkiem.
local function mod(sc) return require(wezel("RS/Crycket/" .. sc)) end
local Katalog, Swiat, LD, Zag, Zw, Sek, Zarobki = mod("Katalog"), mod("Swiat"), mod("LobbyDane"), mod("Zwierzaki/Zagroda"), mod("Zwierzaki"), mod("Zwierzaki/Sekrety"), mod("Zwierzaki/Zarobki")
local V3, CF = Vector3.new, CFrame.new
local KL, NR = 1 / 60, 3
local PLOT_X, PLOT_Z = LD.ZAGRODY[NR].szer / 2, LD.ZAGRODY[NR].gl / 2
local cam = workspace.CurrentCamera
cam.ViewportSize, cam.FieldOfView = { X = 667, Y = 375 }, 50
local BLEDY = 0
local function sprawdz(ok, co, ...)
	if ok then return end
	BLEDY += 1
	if BLEDY <= 25 then print("BLAD: " .. co, ...) end
end
local CZESCI = 0 -- ile części stworzyły moduły od początku próby
local bezLicznika = nowy
nowy = function(k)
	if k == "Part" then CZESCI += 1 end
	return bezLicznika(k)
end
Swiat.kotwicz(1)
local dom = Instance.new("Folder")
dom.Parent = workspace
local IDS = {}
for _, l in { Katalog.SEKRETNE, Katalog.BOHATEROWIE } do for _, q in l do table.insert(IDS, q.id) end end
local function rozmiar(id) return Katalog.wg.PETY[id].rozmiar or "huge" end -- bohater ma jedną wielkość (dwojka jest najmniejsza w grze), sekretne sprawdzamy jako olbrzymy
local ZWYKLE = { { "krolik", "normal" }, { "lis", "big" }, { "kaczka", "normal" }, { "chomik", "big" }, { "owca", "normal" }, { "jelen", "normal" }, { "sowa", "small" } }
for _, id in IDS do task.spawn(Zw.przygotuj, id, "zwykly") end
for _, q in ZWYKLE do task.spawn(Zw.przygotuj, q[1], "zwykly") end
for _ = 1, 60 do tik(KL) end

local function widok(od, na) cam.CFrame = Swiat.lobby() * LD.ZAGRODY[NR].cf * CFrame.lookAt(od or V3(0, 13, -PLOT_Z - 16), na or V3(0, 3, -10)) end
widok()
local t = 100
local function sekretne(ids) -- opisy zwierzaków: te sekretne i siódemka zwykłych
	local w = {}
	for i, id in ids do table.insert(w, { uid = "s" .. i, id = id, wariant = "zwykly", rozmiar = rozmiar(id), dochod = 1.2e6 }) end
	return w
end
local function zwykle(w, ile)
	for i = 1, ile do
		local q = ZWYKLE[(i - 1) % #ZWYKLE + 1]
		table.insert(w, { uid = "o" .. i, id = q[1], wariant = "zwykly", rozmiar = q[2], dochod = 350 })
	end
	return w
end
local function zagroda(w)
	local g = Zag.nowa(dom, LD.ZAGRODY[NR])
	g:pety(w)
	for _ = 1, #w + 5 do tik(KL) end
	return g
end
local function klatki(g, sek, dt)
	dt = dt or KL
	for _ = 1, math.round(sek / dt) do
		t += dt
		g:ustaw(t, dt)
	end
end
local function kto(g, uid) for _, p in g.p do if p.uid == uid then return p end end return nil end
local function kostki(g) -- → widoczne kostki { cf (układ zagrody), pół boku }, ile wszystkich jest w świecie
	local w, n, inv = {}, 0, (Swiat.lobby() * g.miejsce):Inverse()
	for _, d in g.dom:GetChildren() do
		if d.Name == "Sekret" then
			n += 1
			local cf = inv * d.CFrame
			if cf.Position.Y > -30 then table.insert(w, { cf = cf, r = d.Size / 2, d = d }) end
		end
	end
	return w, n
end
local function zasieg(c, os) return math.abs(c.cf.RightVector[os]) * c.r.X + math.abs(c.cf.UpVector[os]) * c.r.Y + math.abs(c.cf.LookVector[os]) * c.r.Z end -- pół boku pudełka wokół obróconej kostki
local rogi = {}
local function wierzcholki(m)
	local e = rawget(m, "_em")
	if not rogi[e.em] then
		local uz, w = {}, {}
		for _, q in e.em.t do
			local a, b, c = e.em.w[q[1]], e.em.w[q[2]], e.em.w[q[3]]
			if a and b and c and (b - a):Cross(c - a).Magnitude > 1e-5 then uz[q[1]], uz[q[2]], uz[q[3]] = true, true, true end
		end
		for i in uz do table.insert(w, e.em.w[i] - e.sr) end
		rogi[e.em] = w
	end
	return rogi[e.em], m.Size.X / e.roz.X, m.Size.Y / e.roz.Y
end
local function obrys(g, p, co) -- → najdalej w bok za linię płotka, najniżej, najdalej od środka zwierzaka (układ zagrody); co: który wierzchołek
	local inv, bok, dol, dal = (Swiat.lobby() * g.miejsce):Inverse(), -1e9, 1e9, 0
	for _, m in p.z.m do
		local cf, w, k, ky = inv * m.CFrame, wierzcholki(m)
		for i = 1, #w, co or 1 do
			local q = cf * V3(w[i].X * k, w[i].Y * ky, w[i].Z * k)
			bok, dol = math.max(bok, math.abs(q.X) - PLOT_X, math.abs(q.Z) - PLOT_Z), math.min(dol, q.Y)
			dal = math.max(dal, math.sqrt((q.X - p.x) ^ 2 + (q.Z - p.y) ^ 2))
		end
	end
	return bok, dol, dal
end
local function zasloniete(g, p, w) -- jaką część napisu z zarobkiem zasłaniają kostki (promienie z kamery do dziesięciu punktów napisu)
	local n = p.napis
	if not (n and n.jest) then return nil end
	local kam = (Swiat.lobby() * g.miejsce):Inverse() * cam.CFrame
	local sr = kam:PointToObjectSpace(n.at.CFrame.Position) + V3(0, 0, Zarobki.przed(p))
	local m = n.px * -sr.Z / (cam.ViewportSize.Y / 2 / math.tan(math.rad(cam.FieldOfView / 2)))
	local zas = 0
	for i = -2, 2 do for j = 0, 1 do
		local cel, trafiony = kam * (sr + V3(i / 5 * p.szer * m, (1.2 + 3.6 * j) * m, 0)), false
		for _, c in w do
			local a, b = c.cf:PointToObjectSpace(kam.Position), c.cf:PointToObjectSpace(cel)
			local t0, t1 = 0, 1
			for _, os in { "X", "Y", "Z" } do
				local d = b[os] - a[os]
				if math.abs(d) < 1e-9 then
					if math.abs(a[os]) > c.r[os] then t1 = -1 end
				else
					local x, y = (-c.r[os] - a[os]) / d, (c.r[os] - a[os]) / d
					t0, t1 = math.max(t0, math.min(x, y)), math.min(t1, math.max(x, y))
				end
			end
			if t0 <= t1 then trafiony = true end
		end
		if trafiony then zas += 0.1 end
	end end
	return zas
end

---------------------------------------------------------------- 1: każdy sekretny ma własny ruch, własne życie i chwile popisu po kolei
for _, id in IDS do
	local z = Sek.ZYCIE[id]
	sprawdz(z ~= nil and Sek.RUCH[id] ~= nil, "sekretny zwierzak bez własnego ruchu albo życia", id)
	local ost = 0
	for _, c in z.chwile do
		sprawdz(c[1] >= ost and c[1] < z.czas, "chwile popisu nie są po kolei", id, c[2])
		ost = c[1]
	end
	sprawdz(z.czas >= 3 and z.czas <= 8, "długość popisu", id, z.czas)
end
for id in Sek.ZYCIE do sprawdz(table.find(IDS, id) ~= nil, "życie ma zwierzak, który nie jest sekretny", id) end

---------------------------------------------------------------- 2: popis każdego z nich: na środku i przy samym płotku
local NAJ = {}
for nrI, id in IDS do
	if CZESC ~= "" and CZESC ~= (if nrI <= 5 then "1" else "2") then continue end
	local n = { ile = 0, bok = -1e9, dol = 1e9, gora = 0, skok = 0, skokS = 0, plot = -1e9, dal = 0, unies = 0, wolno = 1, hop = 0, napis = 0, widac = 0 }
	NAJ[id] = n
	for nrG, gdzie in { { 0, -12 }, { 40, 40 } } do -- za duże liczby: zagroda sama dosunie go do płotka
		math.randomseed(7)
		local g = zagroda(zwykle(sekretne({ id }), 7))
		local p, MIEJSCA = kto(g, "s1"), { { -9, 3 }, { 9, 4 }, { -11, -14 }, { 11, -13 }, { 0, 9 }, { -6, 16 }, { 7, 17 } }
		sprawdz(g.sek == true and p.sek ~= nil, "zagroda nie wie o sekretnym", id)
		for i = 1, 7 do
			local q = kto(g, "o" .. i)
			q.x, q.y, q.stan, q.czas = MIEJSCA[i][1], MIEJSCA[i][2], "stoi", 0.5 * i
		end
		p.x, p.y, p.stan, p.czas, p.wejscie = gdzie[1], gdzie[2], "stoi", 99, 1
		klatki(g, 1.5)
		p.czas = 99
		local przed, byly = {}, {}
		for _, q in g.p do q.stan, q.czas, q.cel = "stoi", 99, nil end
		klatki(g, 0.5)
		for _, q in g.p do if q ~= p then _, przed[q] = obrys(g, q) end end
		local slychac = {}
		Sek.dzwiek = function(kt, chwila, cf)
			table.insert(slychac, chwila)
			sprawdz(kt == id and ((Swiat.lobby() * g.miejsce * CF(p.x, 0, p.y)).Position - cf.Position).Magnitude < p.z.wys, "dźwięk popisu nie w miejscu zwierzaka", id, chwila)
		end
		Sek.popis(p)
		local zacz, konczy, ruszony = nil, nil, {}
		local dt = if nrG == 1 then KL else 2 * KL
		for k = 1, math.round(12 / dt) do
			t += dt
			g:ustaw(t, dt)
			if p.sek.x and not zacz then zacz = k end
			if zacz and not p.sek.x and not konczy then konczy = k end
			local w, wsz = kostki(g)
			n.ile = math.max(n.ile, #w)
			sprawdz(wsz <= Sek.ILE, "za dużo kostek", id, wsz)
			for _, c in w do
				local a, b = zasieg(c, "X"), zasieg(c, "Z")
				local y = c.cf.Position.Y - zasieg(c, "Y")
				n.bok = math.max(n.bok, math.abs(c.cf.Position.X) + a - PLOT_X, math.abs(c.cf.Position.Z) + b - PLOT_Z)
				n.dol, n.gora = math.min(n.dol, y), math.max(n.gora, c.cf.Position.Y + zasieg(c, "Y"))
				sprawdz(c.d.Material == Enum.Material.Neon or c.d.Material == Enum.Material.SmoothPlastic, "materiał kostki", id)
			end
			for _, q in g.p do -- nikt nie przeskakuje między klatkami
				local m = V3()
				for _, c in q.z.m do m += c.CFrame.Position / #q.z.m end -- środek wszystkich części
				if byly[q] and nrG == 1 then
					local d = (m - byly[q]).Magnitude
					if q == p then n.skokS = math.max(n.skokS, d) else n.skok = math.max(n.skok, d) end
				end
				byly[q] = m
				if q ~= p then
					n.unies, n.hop = math.max(n.unies, q.unies or 0), math.max(n.hop, q.hop or 0)
					if zacz then n.wolno = math.min(n.wolno, q.tempo or 1) end
					if (q.unies or 0) > 0.3 or (q.hop or 0) > 0.3 or (q.tempo or 1) < 0.5 then ruszony[q] = true end
				end
			end
			if zacz and not konczy then
				if k % (if nrG == 1 then 6 else 3) == 0 then
					local bok, _, dal = obrys(g, p, 3)
					n.plot, n.dal = math.max(n.plot, bok), math.max(n.dal, dal / p.z.r)
				end
				local zas = if k % 6 == 0 then zasloniete(g, p, w) else nil
				if zas then
					n.widac += 6 * dt
					if zas > 0.35 then n.napis += 6 * dt end -- sekundy, przez które napis jest zasłonięty
				end
			end
			if konczy and k == konczy + math.round(2.5 / dt) then -- 2,5 s po popisie wszystko jest jak przedtem
				for _, q in g.p do
					if q == p then continue end
					local ok = (q.unies or 0) == 0 and (q.lag or 0) == 0 and (q.hop or 0) == 0 and (q.tempo or 1) == 1 and (q.wisi or 0) == 0 and q.poza == nil
					sprawdz(ok, "sąsiad nie wrócił do siebie", id, q.id, q.unies, q.lag, q.hop, q.tempo, q.wisi)
					q.stan, q.czas, q.cel, q.skok = "stoi", 99, nil, 0
				end
				if id ~= "aksolotl" then sprawdz(p.poza == nil and p.wisi == 0, "poza zostaje po popisie", id, p.wisi) end
			elseif konczy and k > konczy + math.round(2.7 / dt) then
				break
			end
		end
		sprawdz(zacz ~= nil and zacz < 5, "popis nie zaczął się od razu", id, zacz)
		if p.napis and p.napis.jest then -- czy ta próba w ogóle widzi kostkę przed napisem
			local kam = (Swiat.lobby() * g.miejsce):Inverse() * cam.CFrame
			sprawdz(zasloniete(g, p, { { cf = CF(kam.Position:Lerp(p.napis.at.CFrame.Position, 0.5)), r = V3(9, 9, 9) } }) > 0.9, "próba nie widzi zasłoniętego napisu", id)
		end
		sprawdz(konczy ~= nil and math.abs((konczy - zacz) * dt - Sek.ZYCIE[id].czas) < 0.1, "długość popisu w zagrodzie", id, konczy and (konczy - zacz) * dt)
		for _, q in g.p do
			if q == p then continue end
			local _, dol = obrys(g, q)
			sprawdz(math.abs(dol - przed[q]) < 0.12 * q.z.k + 0.05, "sąsiad nie stoi na ziemi", id, q.id, przed[q], dol)
			sprawdz(math.abs(q.x) <= g.hx + 0.02 and math.abs(q.y) <= g.hz + 0.02, "sąsiad za płotkiem", id, q.id)
		end
		local ile = 0
		for _ in ruszony do ile += 1 end
		n.ruszeni = math.min(n.ruszeni or 9, ile)
		local chwile = {}
		for _, c in Sek.ZYCIE[id].chwile do table.insert(chwile, c[2]) end
		sprawdz(table.concat(slychac, " ") == table.concat(chwile, " "), "chwile dźwięku", id, table.concat(slychac, " "))
		Sek.dzwiek = nil
		g:usun()
		sprawdz(#dom:GetDescendants() == 0, "po usunięciu zagrody coś zostało", id, #dom:GetDescendants())
	end
	print(("  %-10s kostek naraz %d, od %.2f do %.1f studa nad ziemią, za płotek %.2f | sam: za płotek %.2f, zasięg %.2f r, najszybciej %.2f studa na klatkę | sąsiedzi: rusza %d z 7, w górę %.1f, podskok %.1f, tempo %.2f, najszybciej %.2f | napis zasłonięty %.1f s z %.1f"):format(
		id, n.ile, n.dol, n.gora, math.max(0, n.bok), math.max(0, n.plot), n.dal, n.skokS, n.ruszeni, n.unies, n.hop, n.wolno, n.skok, n.napis, n.widac))
	sprawdz(n.ile <= Sek.ILE, "kostek naraz", id, n.ile)
	sprawdz(n.bok < 1.6, "kostki wychodzą daleko poza zagrodę", id, n.bok)
	sprawdz(n.dol > -0.12, "kostki wchodzą w ziemię", id, n.dol)
	sprawdz(n.plot < 0.35, "zwierzak w popisie wychodzi za płotek", id, n.plot)
	sprawdz(n.skokS < 1.5 and n.skok < 0.7, "zwierzak przeskakuje", id, n.skokS, n.skok)
	sprawdz(n.widac > 0.9 * Sek.ZYCIE[id].czas and n.napis <= 0.1 * n.widac, "kostki zasłaniają napis z zarobkiem albo go nie ma", id, n.napis, n.widac)
end
-- co który popis robi z sąsiadami
for id, co in { aksolotl = { "hop", 0.2, 1 }, flaming = { "hop", 0.4, 3 }, kapibara = { "unies", 1.2, 3 }, leniwiec = { "wolno", 0.1, 3 }, motyl = { "hop", 0.4, 3 }, dama = { "hop", 0.4, 3 }, dwojka = { "hop", 0.3, 0 }, jedynka = { "hop", 0.6, 3 }, dziewiatka = { "hop", 0.4, 3 } } do
	local n = NAJ[id]
	if n then sprawdz((if co[1] == "wolno" then n.wolno < co[2] else n[co[1]] > co[2]) and n.ruszeni >= co[3], "sąsiedzi nie reagują na popis", id, co[1], n[co[1]], n.ruszeni) end
end
if CZESC == "1" or CZESC == "2" then
	print(if BLEDY == 0 then "WSZYSTKO DOBRZE" else "BŁĘDÓW: " .. BLEDY)
	return
end

---------------------------------------------------------------- 3: znika w środku popisu, zagroda znika, kostki wracają do puli
do
	local po = nil
	for obrot = 1, 2 do
		for i, id in IDS do
			local inny = IDS[i % #IDS + 1]
			local g = zagroda(zwykle(sekretne({ id, inny }), 5))
			local p, q = kto(g, "s1"), kto(g, "s2")
			p.wejscie, q.sek.czeka = 1, 1e6 -- drugi czeka, aż dostanie znak
			klatki(g, 0.2)
			Sek.popis(p)
			klatki(g, 0.5 * Sek.ZYCIE[id].czas, 2 * KL)
			sprawdz(g.popis == p and p.sek.x ~= nil, "nie ma popisu w połowie", id)
			local _, przedtem = kostki(g)
			sprawdz(przedtem == 2 * Sek.ILE, "kostki dwóch zwierzaków", id, przedtem)
			g:pety(zwykle({ { uid = "s2", id = inny, wariant = "zwykly", rozmiar = rozmiar(inny), dochod = 1.2e6 } }, 5)) -- pierwszy znika w połowie popisu
			local _, potem = kostki(g)
			sprawdz(potem == Sek.ILE and g.popis == nil and p.sek == nil, "po zniknięciu zostały jego kostki albo popis", id, potem)
			q.wejscie = 1
			klatki(g, 3, 2 * KL)
			for _, r in g.p do sprawdz((r.unies or 0) == 0 and (r.lag or 0) == 0 and (r.tempo or 1) == 1 and (r.sek or r.poza == nil), "sąsiad został w powietrzu albo w innym czasie", id, r.id, r.unies, r.lag) end
			Sek.popis(q)
			klatki(g, 1.5, 2 * KL)
			sprawdz(g.popis == q, "następny nie zaczął popisu", inny)
			if obrot % 2 == 0 then -- ostatni sekretny odchodzi: zagroda przestaje liczyć
				g:pety(zwykle({}, 5))
				klatki(g, 4, 2 * KL)
				local _, zero = kostki(g)
				sprawdz(zero == 0 and not g.sek, "zagroda bez sekretnych dalej liczy", inny, zero)
			end
			g:usun()
			sprawdz(#dom:GetDescendants() == 0, "po zagrodzie zostało", #dom:GetDescendants())
		end
		if obrot == 1 then po = CZESCI end
	end
	-- jedyne nowe części to po jednej kotwicy napisów na zagrodę
	sprawdz(CZESCI - po <= #IDS, "kostki nie wracają do puli", CZESCI - po)
	print(("  kolejne zagrody po dwa sekretne: nowych części %d (kotwice napisów)"):format(CZESCI - po))
end

---------------------------------------------------------------- 4: z daleka, za plecami i ze schowanej zagrody nie ma kostek; po powrocie są
do
	local g = zagroda(zwykle(sekretne({ "motyl", "zacmienie" }), 3))
	klatki(g, 1)
	local _, blisko = kostki(g)
	sprawdz(blisko == 2 * Sek.ILE, "z bliska nie ma kostek", blisko)
	Sek.popis(kto(g, "s1"))
	klatki(g, 1)
	local x = kto(g, "s1").sek.x
	sprawdz(x ~= nil, "popis przed odejściem")
	for i, q in { { "z daleka", V3(0, 20, -PLOT_Z - 90) }, { "za plecami", V3(0, 13, -PLOT_Z - 30), V3(0, 13, -PLOT_Z - 60) }, { "z innego pasa", V3(0, 20, -PLOT_Z - 330) } } do
		widok(q[2], q[3])
		klatki(g, 0.5)
		local _, ile = kostki(g)
		sprawdz(ile == 0, "kostki zostały, choć nikt nie patrzy", q[1], ile)
		widok()
		klatki(g, 0.3)
		_, ile = kostki(g)
		sprawdz(ile == 2 * Sek.ILE, "po powrocie nie ma kostek", q[1], ile)
	end
	klatki(g, 8)
	sprawdz(kto(g, "s1").sek.x == nil, "popis nie skończył się po powrocie")
	g:usun()
end

---------------------------------------------------------------- 5: wszyscy sekretni i bohaterowie w jednej zagrodzie: kostki ma najwyżej MAKS, popisy po kolei, każdy się doczeka
do
	local ids = table.clone(IDS)
	math.randomseed(3)
	local g = zagroda(zwykle(sekretne(ids), 12))
	local ile, razem, ost, konc, przerwa = {}, 0, nil, nil, 1e9
	for k = 1, 20 * 100 do
		t += 1 / 20
		g:ustaw(t, 1 / 20)
		local n, ten = 0, nil
		for _, p in g.p do if p.sek and p.sek.x then n, ten = n + 1, p end end
		sprawdz(n <= 1 and g.popis == ten, "dwa popisy naraz", n)
		if ten and ten ~= ost then
			ile[ten.uid] = (ile[ten.uid] or 0) + 1
			if konc then przerwa = math.min(przerwa, t - konc) end
		end
		if ost and not ten then konc = t end
		ost = ten
		if k % 10 == 0 then
			local w, wsz = kostki(g)
			sprawdz(wsz <= Sek.MAKS * Sek.ILE, "pula przekroczona", wsz)
			razem = math.max(razem, #w)
		end
	end
	local najm = 9
	for i = 1, #ids do najm = math.min(najm, ile["s" .. i] or 0) end
	print(("  wszyscy naraz przez 100 s: każdy popisał się co najmniej %d raz(y), przerwa co najmniej %.1f s, naraz widać do %d kostek"):format(najm, przerwa, razem))
	sprawdz(najm >= 1, "ktoś nie doczekał się popisu", najm)
	sprawdz(przerwa > 1, "popisy jeden za drugim", przerwa)
	g:usun()
end

---------------------------------------------------------------- 6: wolny telefon (8 klatek na sekundę) i koszt
do
	local g = zagroda(zwykle(sekretne(IDS), 14))
	klatki(g, 60, 1 / 8)
	klatki(g, 20, 0.5) -- bardzo długie klatki: nic się nie psuje
	for _, p in g.p do
		sprawdz(p.x == p.x and math.abs(p.x) <= g.hx + 0.02 and math.abs(p.y) <= g.hz + 0.02, "przy długich klatkach zwierzak uciekł", p.id, p.x, p.y)
		sprawdz((p.unies or 0) >= 0 and (p.unies or 0) < 12 and (p.lag or 0) >= 0, "przy długich klatkach sąsiad odleciał", p.id, p.unies, p.lag)
	end
	g:usun()
	local function koszt(...) -- ms na klatkę: zagrody liczą się na zmianę, po kawałku, i bierze się środkowy kawałek, bo obok mogą pracować inne programy
		local zag, czasy = {}, {}
		for i, w in { ... } do
			math.randomseed(5)
			zag[i], czasy[i] = zagroda(w), {}
			klatki(zag[i], 2)
		end
		for _ = 1, 15 do
			for i, z in zag do
				local s = prawdziwyZegar()
				klatki(z, 0.8)
				table.insert(czasy[i], (prawdziwyZegar() - s) / 48 * 1000)
			end
		end
		for i, z in zag do
			z:usun()
			table.sort(czasy[i])
			czasy[i] = czasy[i][8]
		end
		return czasy[1], czasy[2]
	end
	local dw = {} -- te same miejsca zajmują zwykłe, tej samej wielkości
	for i, id in { "wieloryb", "mamut", "smoczek", "lis", "sowa", "zuraw", "krolik", "foka", "goryl", "fenek" } do
		task.spawn(Zw.przygotuj, id, "zwykly")
		dw[i] = { uid = "s" .. i, id = id, wariant = "zwykly", rozmiar = rozmiar(IDS[i]), dochod = 1.2e6 }
	end
	for _ = 1, 20 do tik(KL) end
	local a, b = koszt(zwykle(dw, 14), zwykle(sekretne(IDS), 14))
	print(("  KOSZT pełnej zagrody z bliska: dziesięć zwykłych %.2f ms na klatkę, sześć sekretnych i czworo bohaterów %.2f ms"):format(a, b))
	sprawdz(b < 2.5 * a + 1, "życie sekretnych kosztuje za dużo", a, b)
	local z = zagroda(zwykle({}, 8))
	klatki(z, 1)
	sprawdz(not z.sek, "zagroda bez sekretnych liczy popisy")
	z:usun()
end
sprawdz(#dom:GetDescendants() == 0, "na końcu zostało", #dom:GetDescendants())
print(if BLEDY == 0 then "WSZYSTKO DOBRZE" else "BŁĘDÓW: " .. BLEDY)
