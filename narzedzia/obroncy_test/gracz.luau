-- Udawany gracz: biega po boisku z piłką, aż uzbiera pełne szczęście (droga ze strefy), i ucieka obrońcom. Ruch i piłka liczą się jak w pętli gry.
-- Ruletka (`obrot`): nil, „wyczucie” (wciska ją, gdy zobaczy zapowiedź wślizgu: opóźnienie jak przy skręcaniu i 0–0,15 s zwłoki, co szóstą przegapia) albo „spam” (wciska, gdy tylko się odnowi).
-- Trzy rodzaje: „omija” (widzi z opóźnieniem 0,22 s i skręca), „wolny” (opóźnienie 0,38 s, co trzeci znak przegapia), „prosto” (kręci kółka i na nic nie patrzy).
local SZER, PRZOD, TYL, RP = 32, -22, 74, 0.9 -- jak BoiskoDane; PRZOD: ten gracz nie zapuszcza się pod samą bramkę, choć obrońcy dobiegają dalej, aż do płotu (pilnuje tego stoi.py)
local sin, cos, max, min, exp, abs, sqrt, pi = math.sin, math.cos, math.max, math.min, math.exp, math.abs, math.sqrt, math.pi
local function dal(x, z) return sqrt(x * x + z * z) end

local function proba(strefa, szyb, kto, ziarno, obrot)
	local S = K.wg.STREFY[strefa]
	local rng = ziarno * 7919 + 17
	local function los() rng = (rng * 1103515245 + 12345) % 2147483648 return rng / 2147483648 end
	local u = O.logika(strefa, S.obroncy, los)
	local DT = 1 / 60
	local px, pz, vx, vz, kat, faza = (los() - 0.5) * 6, TYL - 14, 0, 0, 0, 0
	local bx, by, bz, bvx, bvy, bvz = px, RP, pz - 2, 0, 0, 0
	local ma, wolna, droga, t = true, 0, 0, 0
	local strat, dotk, pierwsza, trafien, wslizgow = 0, 0, nil, 0, 0
	local historia, kier = {}, los() * 2 * pi
	local opoz = if kto == "omija" then 13 else 23
	local przegapia, bylZnak, decyzja = false, false, 0
	local kolo = if los() < 0.5 then 1 else -1
	local rul, unikow, obrotow, wcisnij, widzialZnak = R.nowa(K.RULETKA), 0, 0, nil, false
	local rngR = ziarno * 104729 + 71 -- osobne losy, żeby gracz bez ruletki miał dokładnie te same próby co dawniej
	local function losR() rngR = (rngR * 1103515245 + 12345) % 2147483648 return rngR / 2147483648 end
	local moze = 0 -- ile drogi uznałby serwer
	while t < 150 do
		t += DT
		-- co widzi gracz: obraz sprzed `opoz` klatek
		local obraz = {}
		for i, k in u.koty do obraz[i] = { x = k.x, z = k.z, vx = k.vx, vz = k.vz, sx = k.sx, sz = k.sz, s = k.stan } end
		table.insert(historia, obraz)
		if #historia > opoz then table.remove(historia, 1) end
		local W = historia[1]
		local chx, chz = 0, 0
		if not ma then
			chx, chz = bx - px, bz - pz
			local m = max(0.1, dal(chx, chz))
			chx, chz = chx / m, chz / m
		elseif kto == "prosto" then
			kier += kolo * szyb / 13 * DT -- kółko o promieniu 13
			local sx, sz = -px * 0.03, (38 - pz) * 0.03
			chx, chz = cos(kier) + sx, sin(kier) + sz
			local m = max(1, dal(chx, chz))
			chx, chz = chx / m, chz / m
		else
			if t >= decyzja then
				decyzja = t + 0.10
				local znak = false
				for _, k in W do if k.s == "znak" or k.s == "wslizg" then znak = true end end
				if znak and not bylZnak then przegapia = kto == "wolny" and los() < 0.34 end
				bylZnak = znak
				local naj, nk = -1e9, kier
				for i = 0, 19 do
					local a = i / 20 * 2 * pi
					local cx, cz = cos(a), sin(a)
					local w = 1.6 * cos(a - kier) + 0.15 * los()
					for _, tt in { 0.30, 0.65 } do
						local x, z = px + cx * szyb * tt, pz + cz * szyb * tt
						if abs(x) > SZER - 5 then w -= 1.6 * (abs(x) - SZER + 5) end
						if z > TYL - 6 then w -= 1.6 * (z - TYL + 6) elseif z < PRZOD + 5 then w -= 1.6 * (PRZOD + 5 - z) end
						for _, k in W do
							if k.s == "znak" or k.s == "wslizg" then
								if not przegapia then -- schodzi z toru wślizgu
									local ax, az = x - k.x, z - k.z
									local wzd = ax * k.sx + az * k.sz
									local bok = abs(ax * k.sz - az * k.sx)
									if wzd > -1 and wzd < 17 and bok < 5 then w -= 2.6 * (5 - bok) end
								end
							elseif k.s ~= "lezy" and k.s ~= "wstaje" then
								local d = dal(x - k.x - k.vx * tt * 0.7, z - k.z - k.vz * tt * 0.7)
								if d < 11 then w -= 0.75 * (11 - d) end
								if d < 4 then w -= 5 * (4 - d) end
							end
						end
					end
					if w > naj then naj, nk = w, a end
				end
				kier = nk
			end
			chx, chz = cos(kier), sin(kier)
		end
		local sz, tempo = szyb, 9
		if obrot then
			if obrot == "spam" then wcisnij = t
			else
				local znak = false
				for _, k in W do if k.s == "znak" then znak = true end end
				if znak and not widzialZnak and losR() > 1 / 6 then wcisnij = t + 0.15 * losR() end
				widzialZnak = znak
			end
			if wcisnij and t >= wcisnij then
				if ma and t > 1.5 and rul:gotowa() then
					local m = max(0.1, dal(chx, chz))
					local a = (math.atan2(-(bx - px), -(bz - pz)) - kat + pi) % (2 * pi) - pi
					rul:start(chx / m, chz / m, if losR() < 0.5 then 1 else -1, a, dal(bx - px, bz - pz), by)
					obrotow += 1
				end
				wcisnij = nil
			end
			if rul.trwa and not ma then rul:przerwij() end
			rul:krok(DT)
			if rul.trwa then
				chx, chz = rul:kierunek(DT, chx, chz)
				sz, tempo = szyb * K.RULETKA.szybkosc, 14
			end
		end
		local x = 1 - exp(-DT * tempo)
		vx, vz = vx + (chx * sz - vx) * x, vz + (chz * sz - vz) * x
		px, pz = math.clamp(px + vx * DT, -SZER + 1.4, SZER - 1.4), math.clamp(pz + vz * DT, PRZOD, TYL - 2)
		local pred = dal(vx, vz)
		-- piłka jak w pętli gry
		if not ma and t > wolna and dal(bx - px, bz - pz) < 3.1 and by < 3 then ma = true end
		if pred > 1.2 then
			local r = (math.atan2(-vx, -vz) - kat + pi) % (2 * pi) - pi
			kat += r * (1 - exp(-DT * 11))
		end
		local fx, fz = -sin(kat), -cos(kat)
		faza += pred / (4.4 * max(1, pred / 24)) * 2 * pi * DT
		moze += szyb * max(1, szyb / K.GRACZ.szybkosc) ^ (K.PED - 1) * DT
		if ma and rul.trwa then
			local a, d, y = rul:pilka()
			a += kat + rul.obrot
			bx, by, bz = px - sin(a) * d, y, pz - cos(a) * d
			pred = min(pred, szyb)
			droga += pred * max(1, pred / K.GRACZ.szybkosc) ^ (K.PED - 1) * DT
		elseif ma then
			local bieg = min(1, pred / 17)
			local d = 2.0 + 0.95 * bieg * sin(pi * ((faza / pi) % 1) ^ 0.8)
			local q = 1 - exp(-DT * 24)
			bx, by, bz = bx + (px + fx * d - bx) * q, RP, bz + (pz + fz * d - bz) * q
			droga += pred * max(1, pred / K.GRACZ.szybkosc) ^ (K.PED - 1) * DT -- jak Wzory.ladowanie
		else
			bvy -= 60 * DT
			bx, by, bz = bx + bvx * DT, by + bvy * DT, bz + bvz * DT
			if by < RP then by, bvy = RP, if bvy < -3 then -0.55 * bvy else 0 end
			if by < RP + 0.02 then bvx, bvz = bvx * exp(-1.5 * DT), bvz * exp(-1.5 * DT) end
			if abs(bx) > SZER - 0.9 then bx, bvx = math.clamp(bx, -SZER + 0.9, SZER - 0.9), -0.6 * bvx end
			if bz > TYL - 0.9 then bz, bvz = TYL - 0.9, -0.6 * bvz end
			if bz < -28 then bvz = max(bvz, 16) end -- zza bramki piłka sama wraca na boisko
		end
		local bylo = u.kto and u.kto.stan
		local co, wx, wy, wz = u:krok(DT, px, pz, vx, vz, bx, by, bz, ma and t > 1.5, rul:chroni())
		if u.kto and u.kto.stan == "wslizg" and bylo == "znak" then wslizgow += 1 end
		if co == "unik" then
			rul:unik()
			unikow += 1
			droga = max(droga, min(droga + K.RULETKA.premia * S.droga, moze * (1 + (K.STRZAL.zapas - 1) / 2)))
		elseif co == "wybita" then
			ma, bvx, bvy, bvz, wolna = false, wx, wy, wz, t + 0.45
			dotk += 1
		elseif co == "wykopana" then
			strat += 1
			ma, wolna, droga = false, t + 0.6, 0
			local cx, cz = (los() - 0.5) * 8, TYL - 13
			local T = 0.75 + dal(cx - bx, cz - bz) / 60
			bvx, bvy, bvz = (cx - bx) / T, (RP - by) / T + 30 * T, (cz - bz) / T
			if not pierwsza then pierwsza = t end
		end
		if droga >= S.droga then return true, strat, dotk, t, wslizgow, obrotow, unikow end
	end
	return false, strat, dotk, t, wslizgow, obrotow, unikow
end

local function srednio(S, b, kto, obrot, ile) -- → napis: bez straty, straty, kontakty, czas
	local w = { 0, 0, 0, 0, 0, 0, 0 }
	for z = 1, ile do
		local ok, s, d, t, _, o, u = proba(S.id, 17 * (1 + b / 100), kto, z, obrot)
		for i, x in { if s == 0 and ok then 1 else 0, s, d, t, if ok then 1 else 0, o, u } do w[i] += x end
	end
	for i in w do w[i] /= ile end
	return w
end
if RULETKA then
	print(("Prób w polu: %d. W polu: bez straty (%% prób), straty na próbę, czas do pełnego szczęścia, ile prób się udało, uniki / ruletki na próbę."):format(ILE))
	for _, S in K.STREFY do
		if STREFA and S.id ~= STREFA then continue end
		print(("\n%s — obrońców %d"):format(S.nazwa, S.obroncy))
		for _, kto in { "omija", "wolny", "prosto" } do
			for _, b in BUTY[S.id] do
				local w = ("  %-6s +%3d%% "):format(kto, b)
				for _, obrot in { "", "wyczucie", "spam" } do
					local x = srednio(S, b, kto, if obrot == "" then nil else obrot, ILE)
					w ..= ("| %-8s %3.0f%% %4.1f %4.0f s %3.0f%%  %4.1f/%4.1f "):format(if obrot == "" then "bez" else obrot, 100 * x[1], x[2], x[4], 100 * x[5], x[7], x[6])
				end
				print(w)
			end
		end
	end
	return
end
print(("Prób w wierszu: %d. „bez straty”: pełne szczęście bez ani jednej utraty piłki. „straty”: ile razy średnio przepada, zanim się uda."):format(ILE))
for _, S in K.STREFY do
	if STREFA and S.id ~= STREFA then continue end
	print(("\n%s — obrońców %d, droga %d"):format(S.nazwa, S.obroncy, S.droga))
	print("  buty   szybkość | omija: bez straty, straty, kontakty, czas s | wolny: bez straty, straty, kontakty, czas s | prosto: bez straty, straty")
	for _, b in { 0, 33, 54, 80, 95, 105, 110, 112, 114, 116 } do
		local w = ("  +%2d%%   %4.1f    "):format(b, 17 * (1 + b / 100))
		for _, kto in { "omija", "wolny", "prosto" } do
			local czyste, straty, dotk, czas, udane = 0, 0, 0, 0, 0
			local ile = if kto == "prosto" then ILE // 2 else ILE
			for z = 1, ile do
				local ok, s, d, t = proba(S.id, 17 * (1 + b / 100), kto, z)
				if s == 0 and ok then czyste += 1 end
				straty += s
				dotk += d
				czas += t
				if ok then udane += 1 end
			end
			w ..= if kto == "prosto" then ("| %3.0f%%  %4.1f"):format(100 * czyste / ile, straty / ile) else ("| %3.0f%%  %4.1f  %4.1f  %4.0f s%s    "):format(100 * czyste / ile, straty / ile, dotk / ile, czas / ile, if udane < ile then (" (udało się %d%%)"):format(100 * udane / ile) else "")
		end
		print(w)
	end
end
