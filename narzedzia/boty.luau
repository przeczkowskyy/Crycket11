-- Udawani gracze do prób w Play: pięć kotków na placu i na łące, z imionami, butami, strojami, piłkami i pełnymi zagrodami.
-- Puszcza się to na serwerze: python -B narzedzia/bieg.py <folder> graj czekaj:9 splik:narzedzia/boty.luau czekaj:6 zrzut:a
-- CZAS: po ilu sekundach gracze wychodzą. ODSTEP: co ile zmieniają wszystko; mały (3) sprawdza wycieki: po wyjściu graczy
-- liczba obiektów w Workspace ma wrócić do tej sprzed próby. Zagroda gracza to zwykle nr 3, więc udawani biorą 1, 2, 4, 5 i 6.
-- Zwierzaki, buty i skille idą z Katalogu, więc nowe rzeczy same trafiają do próby, wymieszane ze starymi. `strefa`: pas, na którym gracz stoi (kotek nr 3 biega po łące).
local RS = game:GetService("ReplicatedStorage")
local Siec = RS:WaitForChild("Siec")
local Pub, Poz = Siec:WaitForChild("Publiczne"), Siec:WaitForChild("Poz")
local K = require(RS:WaitForChild("Crycket"):WaitForChild("Katalog"))
local gracz = game.Players:GetPlayers()[1]
-- w dużych zagrodach kolejno każda wielkość i każdy wariant z Katalogu, od najrzadszego: przy każdej zmianie zaczyna się od innego, więc po kilku widać wszystkie pary
local function rzadkie(lista, n) return lista[#lista - n % (#lista - 2)].id end -- bez dwóch najzwyklejszych
local nazwy = { "MittensTheGreat", "xX_Paw_Xx", "Bob", "SuperLongPlayerName99", "KittyKat2015" }
local nr = { 1, 2, 5, 6, 4 }
local function z(lista, n) return lista[n % #lista + 1].id end
local function wpisy(r)
	local W = {}
	for i = 1, 5 do
		local pety = {}
		for j = 1, ({ 20, 12, 5, 20, 1 })[(i + r) % 5 + 1] do
			local roz = if j == 1 and i ~= 3 then rzadkie(K.ROZMIARY, i + r) elseif j <= 3 then "huge" elseif j <= 7 then "big" else "normal"
			local war = if j <= 2 then rzadkie(K.WARIANTY, i + j + 2 * r) else z(K.WARIANTY, i + j + r)
			pety[j] = { uid = "u" .. r .. i .. "_" .. j, id = z(K.PETY, i * 5 + j * 7 + r), wariant = war, rozmiar = roz }
		end
		W[tostring(900 + i)] = { nazwa = nazwy[i], zagroda = nr[i], pety = pety, but = z(K.BUTY, i * 7 + r * 5), skill = z(K.SKILLE, i * 2 + r), poziom = i * 7, strefa = i == 3 and "trawa" }
	end
	return W
end
_G.C11Boty = (_G.C11Boty or 0) + 1
local moj = _G.C11Boty
local CZAS, ODSTEP = 40, 400
task.spawn(function()
	local t0, r, nast = os.clock(), 0, 0
	while _G.C11Boty == moj and os.clock() - t0 < CZAS do
		local t = os.clock() - t0
		if t >= nast then
			nast = t + ODSTEP
			Pub:FireAllClients(wpisy(r))
			r += 1
		end
		Poz:FireClient(gracz, {
			["901"] = { Vector3.new(14 * math.sin(t * 0.9), 0, 6 + 10 * math.cos(t * 0.9)), -t * 0.9 % (2 * math.pi), 1, 0 },
			["902"] = { Vector3.new(-16, 0, 14), 0.4, 0, 1 },
			["903"] = { Vector3.new(9, 0, -100 + 18 * math.sin(t * 0.7)), if math.cos(t * 0.7) > 0 then math.pi else 0, 1, 3 },
			["904"] = { Vector3.new(6, 0, 16), math.pi, 0, 0 },
			["905"] = { Vector3.new(-6 + 3 * math.sin(t * 2), 0, 2), math.pi / 2 * math.sign(-math.cos(t * 2)), 0.6, 0 },
		})
		task.wait(0.1)
	end
	if _G.C11Boty == moj then
		local W = {}
		for i = 1, 5 do W[tostring(900 + i)] = false end
		Pub:FireAllClients(W)
	end
end)
return "boty ruszyly"
