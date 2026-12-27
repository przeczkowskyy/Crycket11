--!native
--!optimize 2
-- OBROŃCY NA BOISKU: 1–3 koty z zieloną opaską. Jeden goni gracza z piłką i próbuje wślizgu, pozostali zachodzą mu drogę, ale nie podchodzą.
-- Wślizg zawsze zapowiada przysiad, znak nad głową i pas na murawie (ZAPOWIEDZ sekund). Kierunek jest wtedy już ustalony, więc skręt w bok go omija,
-- a po pudle obrońca leży chwilę bez ruchu.
--   local s = Obroncy.nowe(rodzic, strefa)                  strefa: id z Katalog.STREFY; koty budują się w tle
--   s:ustaw(t, dt, { p, v, pilka, ma, unik, spokoj }) → nil | { co = "wybita", v = Vector3 } | { co = "wykopana" } | { co = "unik" }     wszystko w układzie boiska
--   unik: gracz robi właśnie ruletkę (Ruletka.luau) i nikt nie odbierze mu piłki; kto by w nią trafił wślizgiem, przejeżdża i leży dłużej
--   spokoj: gracz ma piłkę, ale nie wolno jej jeszcze zabrać (strzelił i czeka na skill albo dopiero wrócił ze sceny): dobiegają i stają przed nim murem, nikt nie atakuje
--   s:stoj(t, dt): otwarte okno; nikt się nie rusza z miejsca, ale oddycha i mruga
--   s:reset()  s:wracaj() bez przeskoku, gdy ich widać  s:pokaz(tak)  s:usun()
-- Gdy gracz ma piłkę, zawsze ktoś do niego biegnie, wszędzie na boisku, także obok bramki (pilnuje tego narzedzia/obroncy_test/stoi.py).
-- Część z logiką liczy na zwykłych liczbach i nie dotyka gry, więc test narzedzia/obroncy_test/uruchom.py uruchamia dokładnie ten kod.
local O = {}
local sin, cos, max, min, exp, abs, sqrt, pi = math.sin, math.cos, math.max, math.min, math.exp, math.abs, math.sqrt, math.pi

---------------------------------------------------------------- PARAMETRY (tu się stroi trudność; gracz bez butów biega 17, na candy wchodzi z ok. 24, na ocean 26, na wulkan 28, na kosmos 31, na lodowiec 35, na miasto i olimp 36, na widmo i smoczą 36,7 i szybciej już nie będzie)
-- goni: szybkość pościgu; zachodzi: szybkość pozostałych; zasieg: z jakiej odległości zaczyna wślizg; wslizg: szybkość wślizgu; slizg: ile trwa (s)
-- wyprzedza: 0 celuje w gracza tam, gdzie jest, 1 dokładnie tam, gdzie będzie; celuje: przez tyle z zapowiedzi jeszcze poprawia kierunek, potem jest on
-- zamrożony (im bliżej 0,45, tym trudniej uciec); przerwa: spokój między wślizgami całej drużyny (s); lezy: ile leży po pudle (s)
-- trafia: promień trafienia w piłkę lub w gracza; odstep: bliżej pozostali nie podchodzą; skret: jak szybko zmienia kierunek
-- para: co który wślizg jest podwójny. Gdy pierwszy obrońca rusza, drugi (stoi przed graczem, najdalej o parZ od piłki) dopiero się zapowiada, tak samo długo jak zawsze;
-- po parze cała drużyna odpoczywa parOdd sekund. Od widma szybkość butów stoi, więc trudność rośnie tym, a nie pośpiechem.
O.PARAMETRY = {
	trawa = { ilu = 1, goni = 12.5, zachodzi = 10, zasieg = 8.0, wslizg = 20, slizg = 0.42, wyprzedza = 0.55, celuje = 0.24, przerwa = 2.4, lezy = 1.7, trafia = 1.35, odstep = 11, skret = 4.0 },
	pustynia = { ilu = 2, goni = 18.5, zachodzi = 15, zasieg = 10.0, wslizg = 31, slizg = 0.46, wyprzedza = 0.95, celuje = 0.33, przerwa = 1.1, lezy = 1.3, trafia = 1.6, odstep = 9.5, skret = 5.5 },
	candy = { ilu = 3, goni = 26.5, zachodzi = 23, zasieg = 13, wslizg = 45.4, slizg = 0.46, wyprzedza = 1.0, celuje = 0.38, przerwa = 0.55, lezy = 1.0, trafia = 1.75, odstep = 8.5, skret = 7.0 },
	ocean = { ilu = 3, goni = 28.6, zachodzi = 25.3, zasieg = 13.6, wslizg = 48.6, slizg = 0.46, wyprzedza = 1.0, celuje = 0.385, przerwa = 0.5, lezy = 0.95, trafia = 1.8, odstep = 8.3, skret = 7.4 },
	wulkan = { ilu = 3, goni = 29.4, zachodzi = 26.3, zasieg = 13.7, wslizg = 50, slizg = 0.46, wyprzedza = 1.0, celuje = 0.39, przerwa = 0.45, lezy = 0.9, trafia = 1.85, odstep = 8.1, skret = 7.8 },
	kosmos = { ilu = 3, goni = 31.2, zachodzi = 28.1, zasieg = 14.4, wslizg = 53, slizg = 0.46, wyprzedza = 1.0, celuje = 0.395, przerwa = 0.4, lezy = 0.85, trafia = 1.9, odstep = 7.9, skret = 8.2 },
	lodowiec = { ilu = 3, goni = 37.6, zachodzi = 34.6, zasieg = 17.2, wslizg = 66, slizg = 0.46, wyprzedza = 1.0, celuje = 0.4, przerwa = 0.36, lezy = 0.85, trafia = 1.95, odstep = 7.9, skret = 9.6 },
	miasto = { ilu = 3, goni = 39, zachodzi = 36.2, zasieg = 17.8, wslizg = 69, slizg = 0.46, wyprzedza = 1.0, celuje = 0.4, przerwa = 0.34, lezy = 0.85, trafia = 1.96, odstep = 7.9, skret = 10 },
	olimp = { ilu = 3, goni = 39.7, zachodzi = 37.1, zasieg = 18.2, wslizg = 71, slizg = 0.46, wyprzedza = 1.0, celuje = 0.4, przerwa = 0.32, lezy = 0.85, trafia = 2.0, odstep = 7.9, skret = 10.3 },
	widmo = { ilu = 3, goni = 39.7, zachodzi = 37.1, zasieg = 18.2, wslizg = 71, slizg = 0.46, wyprzedza = 1.0, celuje = 0.4, przerwa = 0.32, lezy = 0.85, trafia = 2.0, odstep = 7.9, skret = 10.3, para = 3, parZ = 18, parOdd = 1.0 },
	smocza = { ilu = 3, goni = 39.7, zachodzi = 37.1, zasieg = 18.2, wslizg = 71, slizg = 0.46, wyprzedza = 1.0, celuje = 0.4, przerwa = 0.32, lezy = 0.85, trafia = 2.0, odstep = 7.9, skret = 10.3, para = 2, parZ = 18, parOdd = 0.8 },
}
O.ZAPOWIEDZ = 0.45 -- tyle trwa przysiad ze znakiem
O.WSTAJE = 0.40
O.TUZ_OBOK = 1.5 -- w ruletkę daje się nabrać też ten, kto minąłby gracza o tyle studów
O.NABRANY = 0.8 -- o tyle dłużej leży ten, kto wjechał w ruletkę
local DOTYK, SPOKOJ_DOTYK = 1.75, 0.9 -- lekki kontakt: odległość od obrońcy w biegu; po nim obrońca stoi tyle sekund
local LUZNA = 3.0 -- tyle sekund po wybiciu obrońcy walczą o luźną piłkę
local SPOKOJ_PO = 0.6 -- tyle sekund po końcu `spokoj` nikt jeszcze nie zaczyna wślizgu
-- dokąd dobiegają: tam, gdzie gracz, aż do płotu za linią bramki (PRZOD), tylko nie na pole bramkarza (|x| < BX i z < BZ). W grze O.nowe liczy to z BoiskoDane, test obrońców ma te same liczby
local SZER, TYL, PRZOD, BX, BZ = 32, 74, -33.4, 11.7, -26.5
local function naBoisko(x, z) -- najbliższe miejsce, na którym obrońca może stać
	x, z = math.clamp(x, -SZER + 1.6, SZER - 1.6), math.clamp(z, PRZOD, TYL - 2)
	if z < BZ and abs(x) < BX then
		if BZ - z < BX - abs(x) then z = BZ else x = if x < 0 then -BX else BX end
	end
	return x, z
end
local function przezBramke(x, z, cx, cz) -- prosta droga prowadzi przez pole bramkarza
	for i = 1, 7 do
		local u = i / 8
		if z + (cz - z) * u < BZ - 0.5 and abs(x + (cx - x) * u) < BX - 0.5 then return true end
	end
	return false
end

---------------------------------------------------------------- LOGIKA: same liczby
-- stany: "patrol", "goni", "zachodzi", "znak" (zapowiedź), "wslizg", "lezy", "wstaje", "stoi" (po kontakcie), "bije" (wykop luźnej piłki), "cieszy"
local Lg = {}
Lg.__index = Lg
function O.logika(strefa, ilu, los)
	local P = O.PARAMETRY[strefa] or O.PARAMETRY.trawa
	local u = setmetatable({ P = P, koty = {}, los = los or math.random }, Lg)
	for i = 1, ilu or P.ilu do u.koty[i] = {} end
	u:reset()
	return u
end
function Lg:reset()
	local n = #self.koty
	for i, k in self.koty do
		k.nr = i
		k.dx, k.dz = if n == 1 then 0 else SZER * ((i - 1) / (n - 1) - 0.5), if i % 2 == 1 then 12 else 20 -- miejsce patrolu
		k.x, k.z, k.vx, k.vz, k.kat = k.dx, k.dz, 0, 0, pi -- kat jak w pętli gry: 0 patrzy na bramkę (−Z)
		k.stan, k.od, k.sx, k.sz = "patrol", 0, 0, 1
		k.para, k.drugi = nil, false
	end
	self.t, self.wolne, self.kto, self.zmiana, self.luzna, self.wslizgi = 0, 1.2, nil, 0, 0, 0
end
function Lg:wracaj() -- jak reset, ale każdy zostaje tam, gdzie jest, i na swoje miejsce idzie sam
	for _, k in self.koty do
		if k.stan ~= "patrol" then k.stan, k.od = "patrol", self.t end
		k.para, k.drugi = nil, false
	end
	self.wolne, self.kto, self.zmiana, self.luzna, self.wslizgi = 1.2, nil, 0, 0, 0
end
local function stan(k, t, s) k.stan, k.od = s, t end
local function dal(x, z) return sqrt(x * x + z * z) end
function Lg:lezy(k) return self.P.lezy + (if k.nabrany then O.NABRANY else 0) end -- ile sekund leży po pudle
function Lg:grozi() -- obrońca, który zapowiada wślizg albo już jedzie; z pary najpierw ten, który jedzie
	local w
	for _, k in self.koty do
		if k.stan == "wslizg" and not k.nabrany then return k elseif k.stan == "znak" then w = k end
	end
	return w
end
function Lg:drugi(k, bx, bz, vx, vz) -- kto dokłada drugi wślizg: najbliższy z zachodzących drogę, ale tylko sprzed gracza, bo znaku za plecami nie byłoby widać
	local naj, nd = nil, self.P.parZ
	for _, i in self.koty do
		if i ~= k and i.stan == "zachodzi" and (i.x - bx) * vx + (i.z - bz) * vz > 0 then
			local d = dal(bx - i.x, bz - i.z)
			if d < nd then naj, nd = i, d end
		end
	end
	return naj
end
-- px, pz gracz; vx, vz jego prędkość; bx, by, bz piłka; ma: gracz prowadzi piłkę; unik: w ruletce; spokoj: ma piłkę, ale nikt nie atakuje → nil | "wybita", vx, vy, vz | "wykopana" | "unik"
function Lg:krok(dt, px, pz, vx, vz, bx, by, bz, ma, unik, spokoj)
	local P, koty = self.P, self.koty
	self.t += dt
	local t = self.t
	spokoj = ma and spokoj
	self.wolne = if spokoj then max(self.wolne, SPOKOJ_PO) else self.wolne - dt
	self.luzna = if ma then 0 else self.luzna - dt
	local pred = dal(vx, vz)
	local w, wx, wy, wz
	local walka = ma or self.luzna > 0

	-- kto atakuje: ten, kto ma najbliżej do miejsca, w którym gracz będzie za pół sekundy; zmiana najwyżej co 0,4 s
	local kto = self.kto
	if kto and (kto.stan == "znak" or kto.stan == "wslizg") then
		-- zajęty wślizgiem
	elseif walka and (t >= self.zmiana or not kto) then
		self.zmiana = t + 0.4
		local cx, cz = if ma then px + 0.5 * vx else bx, if ma then pz + 0.5 * vz else bz
		local naj, nd = nil, 1e9
		for _, k in koty do
			if k.stan == "patrol" or k.stan == "goni" or k.stan == "zachodzi" then
				local d = dal(cx - k.x, cz - k.z) - (if k == kto then 2.5 else 0)
				if d < nd then naj, nd = k, d end
			end
		end
		kto = naj
	elseif not walka then
		kto = nil
	end
	self.kto = kto

	local strona = 0
	for _, k in koty do
		local e = t - k.od
		local s = k.stan
		local cx, cz, pr = nil, nil, 0 -- dokąd i jak szybko biegnie
		if s == "patrol" or s == "goni" or s == "zachodzi" then
			if not walka then
				if s ~= "patrol" then stan(k, t, "patrol") end
				cx, cz = k.dx + 7 * sin(t * 0.8 + k.nr * 2.1), k.dz + 5 * cos(t * 0.63 + k.nr * 1.3) -- lekki trucht: wolniej wyglądali, jakby zamarzli
				pr = if dal(cx - k.x, cz - k.z) > 6 then 11 else 7
			elseif spokoj then -- mur przed graczem, jak przy rzucie wolnym: na drodze, którą biegnie, a gdy stoi, od strony bramki
				if s ~= "zachodzi" then stan(k, t, "zachodzi") end
				local r = P.odstep + 5
				local fx, fz = -px, PRZOD - pz
				if pred > 4 then fx, fz = vx, vz end
				local m = max(0.1, dal(fx, fz))
				local x, z = px + fx / m * r, pz + fz / m * r
				if abs(x) > SZER - 3 or z > TYL - 4 or z < BZ + 2 then fx, fz = -px, 20 - pz end -- przy płocie i pod bramką: od środka boiska
				m = max(0.1, dal(fx, fz))
				fx, fz = fx / m, fz / m
				local bok, q = (k.nr - (#koty + 1) / 2) * 5, 2.2 * t + 1.9 * k.nr -- q: małe kółko, żeby nie stał jak słup
				cx, cz = naBoisko(px + fx * r - fz * bok + 1.6 * cos(q), pz + fz * r + fx * bok + 1.6 * sin(q))
				pr = min(P.zachodzi, 6 + 3 * dal(cx - k.x, cz - k.z))
			elseif k == kto then
				if s ~= "goni" then stan(k, t, "goni") end
				if ma then
					local d = dal(bx - k.x, bz - k.z)
					local tt = min(0.8, d / (P.goni + 4)) * P.wyprzedza
					cx, cz, pr = bx + vx * tt, bz + vz * tt, P.goni
					if d < P.zasieg and self.wolne <= 0 and not przezBramke(k.x, k.z, bx, bz) then
						stan(k, t, "znak")
						k.sx, k.sz = (bx - k.x) / max(d, 0.1), (bz - k.z) / max(d, 0.1)
						kto = k
					end
				else -- luźna piłka
					cx, cz, pr = bx, bz, P.goni
					if dal(bx - k.x, bz - k.z) < 1.6 and by < 2.2 then stan(k, t, "bije") end
				end
			else -- zachodzi drogę: staje przed graczem, raz z jednej, raz z drugiej strony, i nie podchodzi bliżej niż `odstep`
				if s ~= "zachodzi" then stan(k, t, "zachodzi") end
				strona += 1
				local bok = if strona % 2 == 1 then 1 else -1
				local fx, fz = 0, -1
				if pred > 4 then fx, fz = vx / pred, vz / pred end
				cx, cz, pr = px + fx * 13 - fz * bok * 8, pz + fz * 13 + fx * bok * 8, P.zachodzi
				local d = dal(k.x - px, k.z - pz)
				if d < P.odstep then -- cofa się, żeby zawsze zostawała droga ucieczki
					cx, cz = k.x + (k.x - px) / max(d, 0.1) * 6, k.z + (k.z - pz) / max(d, 0.1) * 6
				end
				local q = 2 * sin(t * 2.2 + k.nr * 1.9) * max(0, 1 - pred / 8) -- przed stojącym graczem drobi w bok: kto staje jak słup, wygląda na zepsutego
				cx, cz = naBoisko(math.clamp(cx - fz * q, -SZER + 4, SZER - 4), math.clamp(cz + fx * q, PRZOD + 1.4, TYL - 5))
				if dal(cx - k.x, cz - k.z) < 1.2 then pr = min(pr, 7) end
			end
			-- lekki kontakt w biegu: piłka odskakuje o kilka kroków w bok, a obrońca na chwilę staje
			if ma and not unik and not spokoj and not w and min(dal(px - k.x, pz - k.z), dal(bx - k.x, bz - k.z) + 0.35) < DOTYK then
				local fx, fz = vx, vz
				if pred < 2 then fx, fz = px - k.x, pz - k.z end
				local m = max(0.1, dal(fx, fz))
				fx, fz = fx / m, fz / m
				local bok = if (px - k.x) * -fz + (pz - k.z) * fx >= 0 then 1 else -1 -- od obrońcy
				if (px - fz * bok * 9 > SZER - 3) or (px - fz * bok * 9 < -SZER + 3) then bok = -bok end -- nie w bandę
				w, wx, wy, wz = "wybita", -fz * bok * 12 + fx * 3.5, 15, fx * bok * 12 + fz * 3.5
				stan(k, t, "stoi")
				self.luzna, self.wolne, self.zmiana, kto = LUZNA, max(self.wolne, 1.2), t + 0.5, nil
			end
		elseif s == "znak" then -- przysiad: hamuje, celuje, potem zamraża kierunek
			if e < P.celuje then
				local d = dal(bx - k.x, bz - k.z)
				local tt = (O.ZAPOWIEDZ - e + d / P.wslizg) * P.wyprzedza
				local ax, az = bx + vx * tt - k.x, bz + vz * tt - k.z
				local m = max(0.1, dal(ax, az))
				local x = 1 - exp(-dt * 14)
				k.sx, k.sz = k.sx + (ax / m - k.sx) * x, k.sz + (az / m - k.sz) * x
				m = max(0.01, dal(k.sx, k.sz))
				k.sx, k.sz = k.sx / m, k.sz / m
			end
			cx, cz, pr = k.x + k.sx, k.z + k.sz, P.goni * 0.25 * (1 - e / O.ZAPOWIEDZ)
			if not ma or spokoj then
				stan(k, t, "patrol")
				k.para = nil
			elseif e >= O.ZAPOWIEDZ then
				stan(k, t, "wslizg")
				k.nabrany, k.drugi, k.para = false, k.para == true, nil
				self.wslizgi += 1
				if P.para and not k.drugi and self.wslizgi % P.para == 0 then
					local i = self:drugi(k, bx, bz, vx, vz)
					if i then
						stan(i, t, "znak")
						local d = max(0.1, dal(bx - i.x, bz - i.z))
						i.sx, i.sz, i.para = (bx - i.x) / d, (bz - i.z) / d, true
						kto = i
					end
				end
			end
		elseif s == "wslizg" then
			local v = P.wslizg * (1 - 0.45 * min(1, e / P.slizg))
			k.vx, k.vz = k.sx * v, k.sz * v
			local gx, gz = k.x + k.sx * 1.3, k.z + k.sz * 1.3 -- stopy, którymi trafia
			local trafia = ma and not spokoj and not w and not k.nabrany and min(dal(bx - gx, bz - gz), dal(px - gx, pz - gz) + 0.15) < P.trafia + (if unik then O.TUZ_OBOK else 0)
			if trafia and not unik then
				w = "wykopana"
				stan(k, t, "cieszy")
				self.wolne, kto, self.zmiana = P.przerwa + 1.5, nil, t + 1.2
			elseif trafia then -- piłka już się od niego odkręciła: jedzie dalej w pustkę
				w, k.nabrany = "unik", true
			elseif e > P.slizg then
				stan(k, t, "lezy")
				self.wolne = if k.drugi then P.parOdd else P.przerwa
				if kto == k then kto = nil end -- w parze atakuje już ten drugi
			end
		elseif s == "bije" then -- dopadł luźnej piłki: zamach i wykop
			if ma or dal(bx - k.x, bz - k.z) > 2.8 then
				stan(k, t, "patrol")
			elseif e > 0.22 then
				w = "wykopana"
				stan(k, t, "cieszy")
				self.wolne, self.luzna, kto = P.przerwa + 1.5, 0, nil
			end
		elseif s == "lezy" then
			if e > self:lezy(k) then stan(k, t, "wstaje") end
		elseif s == "wstaje" then
			if e > O.WSTAJE then stan(k, t, "patrol") end
		elseif s == "stoi" then
			if e > SPOKOJ_DOTYK then stan(k, t, "patrol") end
		elseif s == "cieszy" then
			if e > 1.6 then stan(k, t, "patrol") end
		end
		-- ruch
		if k.stan ~= "wslizg" then
			local gx, gz = 0, 0
			if cx and pr > 0 then
				if k.z < BZ + 0.4 and abs(k.x) > BX - 0.1 and (abs(cx) < BX or cx * k.x < 0) then -- stoi obok bramki, a biegnie na jej drugą stronę: dookoła, przed bramkarzem
					cx, cz, pr = (if k.x < 0 then 1 - BX else BX - 1), BZ + 1.2, max(pr, 7)
				end
				local m = max(0.05, dal(cx - k.x, cz - k.z))
				local v = pr * min(1, m / 2.5 + 0.15)
				gx, gz = (cx - k.x) / m * v, (cz - k.z) / m * v
			end
			local x = 1 - exp(-dt * (if cx then P.skret else 9))
			k.vx, k.vz = k.vx + (gx - k.vx) * x, k.vz + (gz - k.vz) * x
		end
		for _, i in koty do -- obrońcy nie wchodzą na siebie
			if i ~= k then
				local ax, az = k.x - i.x, k.z - i.z
				local d = dal(ax, az)
				if d < 4 and d > 0.01 and k.stan ~= "wslizg" then
					k.x += ax / d * (4 - d) * min(1, dt * 5)
					k.z += az / d * (4 - d) * min(1, dt * 5)
				end
			end
		end
		k.x, k.z = naBoisko(k.x + k.vx * dt, k.z + k.vz * dt)
		if k.x ~= k.x or k.z ~= k.z then k.x, k.z, k.vx, k.vz = k.dx, k.dz, 0, 0 end -- jedna zła liczba z zewnątrz nie zatrzyma go na zawsze
		-- obrót
		local ax, az = k.vx, k.vz
		if k.stan == "znak" or k.stan == "wslizg" or k.stan == "lezy" or k.stan == "wstaje" then
			ax, az = k.sx, k.sz
		elseif k.stan == "stoi" or k.stan == "bije" or (k.stan == "zachodzi" and dal(ax, az) < 3) then
			ax, az = bx - k.x, bz - k.z
		end
		if dal(ax, az) > 0.4 then
			local r = (math.atan2(-ax, -az) - k.kat + pi) % (2 * pi) - pi
			local d = r * (1 - exp(-dt * (if k.stan == "wslizg" then 30 else 10)))
			k.kat += d
			k.obrot = d / max(dt, 1e-3)
		end
	end
	self.kto = kto
	return w, wx, wy, wz
end

---------------------------------------------------------------- WYGLĄD
-- futro i strój tych samych siatek co kotek gracza, w innych barwach; każda strefa ma swoją drużynę, odciętą od barwy swojej murawy
-- klucze: F28A2E futro, D9601C pręgi, 7A3410 ciemne pręgi, FFD9A6 pyszczek i brzuch, E88A78 łapki, FFF6E8 koszulka, F0544A jej paski, 3C5FD0 spodenki, FFF3DC ich lampas
local FUTRO = {
	trawa = { F28A2E = "9AA6BE", D9601C = "66738F", ["7A3410"] = "3A4460", FFD9A6 = "F1F3F8", E88A78 = "F0A3A8", FFF6E8 = "3D4A70", F0544A = "46C878", ["3C5FD0"] = "2B3452", FFF3DC = "46C878" },
	pustynia = { F28A2E = "B98A62", D9601C = "8A5F40", ["7A3410"] = "4E3222", FFD9A6 = "F6E6CC", E88A78 = "EFA08C", FFF6E8 = "274B3D", F0544A = "5AD684", ["3C5FD0"] = "1C362D", FFF3DC = "F2C14E" },
	candy = { F28A2E = "5B4C7C", D9601C = "3E3260", ["7A3410"] = "241B3E", FFD9A6 = "E9DDF6", E88A78 = "F29AC0", FFF6E8 = "F4EEFF", F0544A = "3FD69A", ["3C5FD0"] = "2F8F70", FFF3DC = "3FD69A" },
	ocean = { F28A2E = "FF8E86", D9601C = "D8505E", ["7A3410"] = "7A2438", FFD9A6 = "FFF1E2", E88A78 = "C9485C", FFF6E8 = "F4F7FB", F0544A = "1E4A86", ["3C5FD0"] = "173A6A", FFF3DC = "F4F7FB" }, -- koralowe koty w marynarskim granacie i bieli: na turkusie widać je z daleka
	wulkan = { F28A2E = "D9CFCB", D9601C = "FF8A2A", ["7A3410"] = "3A2A30", FFD9A6 = "FFF4EA", E88A78 = "E8705A", FFF6E8 = "3A2A30", F0544A = "FFB02E", ["3C5FD0"] = "A3221E", FFF3DC = "FFB02E" }, -- popielate, pręgi jak żar, węglowa koszulka kowala
	kosmos = { F28A2E = "5CE0E8", D9601C = "2A9CC4", ["7A3410"] = "143C6E", FFD9A6 = "F0FFFF", E88A78 = "F09AD0", FFF6E8 = "F1F4FC", F0544A = "FF9A3A", ["3C5FD0"] = "2A2F78", FFF3DC = "FFD35A" }, -- błękitni kosmici w białym skafandrze: fiolet murawy ich nie gubi
	lodowiec = { F28A2E = "4F62A6", D9601C = "32417C", ["7A3410"] = "1E2850", FFD9A6 = "F6F8FF", E88A78 = "F0A3B8", FFF6E8 = "FFFFFF", F0544A = "FF4A5E", ["3C5FD0"] = "C22C48", FFF3DC = "FFFFFF" }, -- granatowe husky w bieli i czerwieni: na jasnym lodzie widać je z daleka
	miasto = { F28A2E = "FF62BE", D9601C = "C22A9A", ["7A3410"] = "4A1A66", FFD9A6 = "FFF0FA", E88A78 = "FF9AD8", FFF6E8 = "2A1F5C", F0544A = "FFD23C", ["3C5FD0"] = "1C1440", FFF3DC = "FFD23C" }, -- neonowy róż w granacie z żółtym: na morskiej murawie świecą, a białe futro zostaje tylko na Olimpie
	olimp = { F28A2E = "F6EEE6", D9601C = "C2B1C0", ["7A3410"] = "4A3A66", FFD9A6 = "FFFAF2", E88A78 = "F09AA8", FFF6E8 = "7C3CC8", F0544A = "FFD866", ["3C5FD0"] = "4A2A8C", FFF3DC = "FFD866" }, -- marmurowe w fiolecie ze złotem, jak kolumny świątyni
	widmo = { F28A2E = "C4A4F4", D9601C = "7E55C0", ["7A3410"] = "3A2060", FFD9A6 = "F8F0FF", E88A78 = "FF9AC8", FFF6E8 = "2E2148", F0544A = "FF8E22", ["3C5FD0"] = "E0661A", FFF3DC = "FFD23C" }, -- liliowe duchy w śliwkowych koszulkach i dyniowych spodenkach
	smocza = { F28A2E = "3F3654", D9601C = "FFC648", ["7A3410"] = "1E182C", FFD9A6 = "FFF0D2", E88A78 = "F28C96", FFF6E8 = "D8303A", F0544A = "FFC648", ["3C5FD0"] = "7C1C32", FFF3DC = "FFC648" }, -- czarne koty strażnicy w czerwieni i złocie
}
local OPASKA, WEZEL = "2FB866", "1F8A4C"
local function klocekDanych(siatka, ax, ay, az, bx, by, bz, barwa) -- prostopadłościan w zapisie DaneKota (tysięczne studa)
	local n = #siatka.v / 3
	for _, x in { ax, bx } do
		for _, y in { ay, by } do
			for _, z in { az, bz } do
				table.insert(siatka.v, x)
				table.insert(siatka.v, y)
				table.insert(siatka.v, z)
			end
		end
	end
	-- numery: 1 aaa, 2 aab, 3 aba, 4 abb, 5 baa, 6 bab, 7 bba, 8 bbb
	for _, s in { { 1, 2, 4, 3 }, { 5, 7, 8, 6 }, { 1, 5, 6, 2 }, { 3, 4, 8, 7 }, { 1, 3, 7, 5 }, { 2, 6, 8, 4 } } do
		for _, q in { { s[1], s[2], s[3] }, { s[1], s[3], s[4] } } do
			for _, i in q do table.insert(siatka.t, n + i) end
			table.insert(siatka.t, barwa)
		end
	end
end
function O.dane(wz, strefa) -- przemalowany kotek z zieloną opaską; `wz` zostaje nietknięte
	local f = FUTRO[strefa] or FUTRO.trawa
	local d = { kosci = wz.kosci, barwy = {}, siatki = table.clone(wz.siatki) }
	for i, b in wz.barwy do d.barwy[i] = f[b] or b end
	table.insert(d.barwy, OPASKA)
	table.insert(d.barwy, WEZEL)
	local o, n = #d.barwy - 1, #d.barwy
	local s = { kosc = "Head", neon = false, v = {}, t = {} }
	klocekDanych(s, -885, 1175, -790, 885, 1365, -715, o) -- pasek z przodu, po bokach i z tyłu; głowa kotka to 1,7 × 1,5
	klocekDanych(s, -885, 1175, 715, 885, 1365, 790, o)
	klocekDanych(s, -890, 1175, -760, -815, 1365, 760, o)
	klocekDanych(s, 815, 1175, -760, 890, 1365, 760, o)
	klocekDanych(s, 180, 1140, 760, 460, 1400, 930, n) -- węzeł i dwa końce
	klocekDanych(s, 60, 760, 800, 240, 1190, 870, o)
	klocekDanych(s, 380, 700, 800, 560, 1190, 870, o)
	table.insert(d.siatki, s)
	return d, d.barwy[1]
end

local S = {}
S.__index = S
function O.nowe(rodzic, strefa)
	local Crycket = game:GetService("ReplicatedStorage"):WaitForChild("Crycket")
	local Dane, Postac, Skladanka = require(Crycket:WaitForChild("BoiskoDane")), require(Crycket:WaitForChild("Postac")), require(Crycket:WaitForChild("Skladanka"))
	local wpis = require(Crycket:WaitForChild("Katalog")).wg.STREFY[strefa]
	local ilu = wpis and wpis.obroncy or 1
	SZER, TYL, PRZOD, BX, BZ = Dane.SZER, Dane.TYL, 0.6 - Dane.DL, Dane.SZER_BRAMKI + 3.7, 7.5 - Dane.DL -- gracz dochodzi do 1,3 od płotu i od bramki (kolizje w LobbyDane)
	local s = setmetatable({ u = O.logika(strefa, ilu), C = Dane.CF, rodzic = rodzic, wid = {}, widac = true, gotowe = false }, S)
	s.dom = Instance.new("Folder")
	s.dom.Name = "Obroncy"
	s.dom.Parent = rodzic
	task.spawn(function() -- pierwszy kotek powstaje z siatek, następne to jego kopie
		local ok, e = pcall(function()
			local dane, powieki = O.dane(Skladanka.dane("Ataki", "zwykly"), strefa)
			local wz = Postac.nowa(dane, nil, nil)
			for _, o in wz.oczy do o.lid.Color = Color3.fromHex(powieki) end
			local kopie = { wz }
			for i = 2, ilu do
				local dom = wz.dom:Clone()
				local z, na, mapa = wz.dom:GetChildren(), dom:GetChildren(), {}
				for j, x in z do mapa[x] = na[j] end
				local k = setmetatable({ dom = dom, k = wz.k, st = wz.st, cz = {}, oczy = {}, konce = {}, mrug = 1 + i, cien = mapa[wz.cien] }, getmetatable(wz))
				for j, c in wz.cz do k.cz[j] = { m = mapa[c.m], k = c.k } end
				for j, o in wz.oczy do k.oczy[j] = { x = o.x, lid = mapa[o.lid], a = mapa[o.a], b = mapa[o.b] } end
				kopie[i] = k
			end
			if s.koniec then
				for _, k in kopie do k:usun() end
				return
			end
			for i, k in kopie do s.wid[i] = s:_ozdoby(k, i) end
			s.gotowe = true
		end)
		if not ok then warn("Obrońcy: " .. tostring(e)) end
	end)
	return s
end
local function kostka(dom, rozm, kolor, neon)
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material, p.Transparency = "Znak", rozm, Color3.fromHex(kolor), if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic, 1
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Parent = dom
	return p
end
function S:_ozdoby(kot, i)
	local d = self.dom
	local w = { kot = kot, faza = i * 1.7, bieg = 0, skret = 0, prz = 0, kur = {}, gw = {}, nrK = 0, kurOd = 0, kuca = 0, broni = 0, zam = 0, kop = 0, ra = 0, sm = 0 }
	local V3 = Vector3.new
	w.kreska = kostka(d, V3(0.7, 1.4, 0.7), "FF5A48", true) -- wykrzyknik z klocków, obrócony razem z kotkiem
	w.kropka = kostka(d, V3(0.7, 0.7, 0.7), "FF5A48", true)
	w.pas = {} -- pas na murawie z płytek: tędy pojedzie wślizg
	for j = 1, 6 do w.pas[j] = kostka(d, V3(1.7, 0.05, 1), "FF5A48", true) end
	for j = 1, 8 do w.kur[j] = { p = kostka(d, V3(0.5, 0.5, 0.5), if j % 2 == 0 then "FFEED0" else "FFFCF4"), od = -9 } end
	for j = 1, 3 do w.gw[j] = kostka(d, V3(0.36, 0.36, 0.36), if j == 2 then "9FE8FF" else "FFD35A", true) end
	kot:pokaz(self.widac, d)
	return w
end

function S:ustaw(t, dt, g)
	if not self.gotowe or not self.widac then return nil end
	dt = min(dt, 0.1)
	local co, x, y, z = self.u:krok(dt, g.p.X, g.p.Z, g.v.X, g.v.Z, g.pilka.X, g.pilka.Y, g.pilka.Z, g.ma, g.unik, g.spokoj)
	for i, k in self.u.koty do self:_rysuj(self.wid[i], k, t, dt, g) end
	if co == "wybita" then return { co = co, v = Vector3.new(x, y, z) } elseif co then return { co = co } end
	return nil
end

function S:stoj(t, dt)
	if not self.gotowe or not self.widac then return end
	for i, k in self.u.koty do self:_rysuj(self.wid[i], k, t, min(dt, 0.1), nil, true) end
end

local function ku(a, b, dt, szybko) return a + (b - a) * (1 - exp(-dt * szybko)) end
function S:_rysuj(w, k, t, dt, g, stoi)
	local V3, CF, KAT = Vector3.new, CFrame.new, CFrame.Angles
	local e, s = self.u.t - k.od, k.stan
	local pred = if stoi then 0 else dal(k.vx, k.vz)
	local jedzie, lezy = s == "wslizg", s == "lezy"
	local C = self.C
	w.bieg = ku(w.bieg, if jedzie or lezy then 0 else min(1, pred / 15), dt, 12)
	w.skret = ku(w.skret, if jedzie then 0 else math.clamp((k.obrot or 0) / 6, -1, 1), dt, 8)
	w.faza += (pred / (4.6 * max(1, pred / 24))) * 2 * pi * dt * (if jedzie then 0 else 1)
	w.broni = ku(w.broni, if s == "znak" then 1 elseif s == "zachodzi" and pred < 5 then 0.8 else 0, dt, 16)
	w.zam = ku(w.zam, if s == "znak" then 0.55 elseif s == "bije" then 1 else 0, dt, 18)
	w.kop = ku(w.kop, if jedzie or (s == "cieszy" and e < 0.30) then 1 else 0, dt, 22)
	w.ra = ku(w.ra, if s == "cieszy" and e > 0.40 then 1 else 0, dt, 12)
	w.sm = ku(w.sm, if lezy then 1 else 0, dt, 10)
	-- przechył całego kotka: w wślizgu jedzie na plecach nogami do przodu, po pudle leży, potem się podnosi
	local cel = if jedzie then 1.10 elseif lezy then 1.42 else 0
	w.prz = ku(w.prz, cel, dt, if s == "cieszy" then 14 elseif jedzie then 22 else 11)
	local skok = if s == "cieszy" and e > 0.40 then 0.9 * abs(sin((e - 0.40) * 6.5)) * (1 - max(0, e - 1.3) / 0.3) else 0
	local baza = C * CF(k.x, 0, k.z) * KAT(0, k.kat, 0)
	local pz = w.prz / 1.42
	local kiwa = if lezy then 0.10 * sin(e * 9) * exp(-1.2 * e) else 0
	local cf = baza * CF(0, 0.55 * pz, 0.4 * pz) * KAT(w.prz, 0, kiwa)
	w.kot:ustaw(cf, {
		t = t + k.nr * 1.9, dt = dt, bieg = w.bieg, faza = w.faza, skret = w.skret, broni = w.broni, zamach = w.zam, kop = w.kop,
		radosc = w.ra, smutek = w.sm, skok = max(0, skok), ped = Vector3.zero,
	})
	w.kuca = ku(w.kuca, if s == "znak" then 1 else 0, dt, 18)
	if w.kuca > 0.01 then -- przysiad: tułów i głowa niżej, stopy zostają na murawie
		local dol = V3(0, -0.42 * w.kuca, 0)
		for _, c in w.kot.cz do
			local ile = if c.k:find("Foot") then 0 elseif c.k:find("LowerLeg") then 0.45 elseif c.k:find("UpperLeg") then 0.8 else 1
			if ile > 0 then c.m.CFrame += dol * ile end
		end
		for _, o in w.kot.oczy do for _, p in { o.lid, o.a, o.b } do p.CFrame += dol end end
	end
	local dl = 1 + 0.35 * pz
	w.kot.cien.Size, w.kot.cien.CFrame = V3(0.04, 3.2, 3.2 * dl), baza * CF(0, 0.05, 1.3 * pz) * KAT(0, 0, pi / 2)
	-- znak nad głową: wyskakuje sprężyście, przed samym wślizgiem rośnie
	local zn = 0
	if s == "znak" then
		local x = min(1, e / 0.14)
		zn = (1 + 2.4 * (x - 1) ^ 3 + 1.4 * (x - 1) ^ 2) * (1 + 0.18 * max(0, e - 0.28) / 0.17)
	elseif jedzie then
		zn = 1 - min(1, e / 0.12)
	end
	for _, p in { w.kreska, w.kropka } do p.Transparency = if zn > 0.03 then 0 else 1 end
	if zn > 0.03 then
		local gora = baza * CF(0, 6.5, 0)
		w.kreska.Size, w.kreska.CFrame = V3(0.7, 1.4, 0.7) * zn, gora * CF(0, zn, 0)
		w.kropka.Size, w.kropka.CFrame = V3(0.7, 0.7, 0.7) * zn, gora * CF(0, -0.35 * zn, 0)
	end
	-- pas na murawie w kierunku wślizgu: pełne płytki wyskakują jedna za drugą, a na koniec maleją (nic nie prześwituje)
	local P = self.u.P
	local droga = P.wslizg * P.slizg * 0.78 + 1.5
	local kr = if s == "znak" then min(1, e / 0.12) elseif jedzie then 1 - min(1, e / 0.25) else 0
	local ile, krok = droga * (if s == "znak" then 0.35 + 0.65 * min(1, e / P.celuje) else 1), droga / #w.pas
	for j, p in w.pas do
		local widac = kr > 0.02 and (j - 0.5) * krok < ile
		p.Transparency = if widac then 0 else 1
		if widac then
			p.Size = V3(1.7 * kr, 0.05, 0.65 * krok * kr)
			p.CFrame = C * CF(k.x, 0.07, k.z) * CFrame.lookAlong(Vector3.zero, V3(k.sx, 0, k.sz)) * CF(0, 0, -(j - 0.5) * krok - 1)
		end
	end
	-- kurz spod wślizgu i przy biegu
	w.kurOd -= dt
	if (jedzie or (w.bieg > 0.75 and pred > 10)) and w.kurOd <= 0 then
		w.kurOd = if jedzie then 0.055 else 0.21
		w.nrK = w.nrK % #w.kur + 1
		local q = w.kur[w.nrK]
		q.od, q.w = t, (if jedzie then 0.85 else 0.42) * (0.7 + 0.6 * math.random())
		q.x = C * V3(k.x + (math.random() - 0.5) * 1.2, 0.2, k.z + (math.random() - 0.5) * 1.2)
	end
	for _, q in w.kur do
		local d = (t - q.od) / 0.5
		if d < 0 or d >= 1 then
			q.p.Transparency = 1
		else
			local r = q.w * min(1, d / 0.2 + 0.2) * (1 - max(0, (d - 0.35) / 0.65) ^ 2)
			q.p.Transparency, q.p.Size, q.p.CFrame = 0, V3(r, r, r), CF(q.x + V3(0, 0.9 * d, 0)) * KAT(0, q.w * 9, 0)
		end
	end
	-- kostki krążą nad ogłuszoną głową
	local ogl = if lezy then min(1, e / 0.2) * (1 - max(0, e - self.u:lezy(k) + 0.2) / 0.2) else 0
	for j, p in w.gw do
		p.Transparency = if ogl > 0.05 then 0 else 1
		if ogl > 0.05 then
			local f = t * 5.5 + j / 3 * 2 * pi
			local gl = baza * V3(0, 0, 4.3)
			p.Size = V3(0.38, 0.38, 0.38) * ogl
			p.CFrame = CF(gl + V3(cos(f) * 1.5, 2.6 + 0.2 * sin(f * 2), sin(f) * 1.5)) * KAT(0, -f, 0)
		end
	end
end
function S:reset() self.u:reset() end
function S:wracaj() self.u:wracaj() end
function S:pokaz(tak)
	self.widac = tak
	self.dom.Parent = if tak then self.rodzic else nil
	for _, w in self.wid do w.kot:pokaz(true, self.dom) end
end
function S:usun()
	self.koniec = true
	for _, w in self.wid do w.kot:usun() end
	self.dom:Destroy()
end
return O
