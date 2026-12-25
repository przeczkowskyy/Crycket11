-- Udawani gracze do prób w Play: pięć kotków na placu i na łące, z imionami, butami, strojami, piłkami i pełnymi zagrodami.
-- Puszcza się to na serwerze: python -B narzedzia/bieg.py <folder> graj czekaj:9 splik:narzedzia/boty.luau czekaj:6 zrzut:a
-- CZAS: po ilu sekundach gracze wychodzą. ODSTEP: co ile zmieniają wszystko; mały (3) sprawdza wycieki: po wyjściu graczy
-- liczba obiektów w Workspace ma wrócić do tej sprzed próby. Zagroda gracza to zwykle nr 3, więc udawani biorą 1, 2, 4, 5 i 6.
local RS = game:GetService("ReplicatedStorage")
local Siec = RS:WaitForChild("Siec")
local Pub, Poz = Siec:WaitForChild("Publiczne"), Siec:WaitForChild("Poz")
local gracz = game.Players:GetPlayers()[1]
local GAT = { "krolik", "kaczka", "lis", "jelen", "jez", "fenek", "skarabeusz", "sfinks", "mis", "chomik", "owca", "smoczek" }
local WAR = { "zwykly", "gold", "rainbow", "diamond" }
local nazwy = { "MittensTheGreat", "xX_Paw_Xx", "Bob", "SuperLongPlayerName99", "KittyKat2015" }
local skille = { "smok", "klebek", "czas", "zycia", "dzwiek", "zwykly" }
local nr = { 1, 2, 5, 6, 4 }
local function wpisy(r)
	local W = {}
	for i = 1, 5 do
		local pety = {}
		for j = 1, ({ 20, 12, 5, 20, 1 })[(i + r) % 5 + 1] do
			local roz = if j == 1 and i ~= 3 then "colossal" elseif j <= 3 then "huge" elseif j <= 7 then "big" else "normal"
			pety[j] = { uid = "u" .. r .. i .. "_" .. j, id = GAT[(i * 5 + j * 3 + r) % #GAT + 1], wariant = WAR[(i + j + r) % 4 + 1], rozmiar = roz }
		end
		W[tostring(900 + i)] = { nazwa = nazwy[i], zagroda = nr[i], pety = pety, but = string.format("but%02d", (i * 5 + r * 3) % 12 + 1), skill = skille[(i + r) % 6 + 1], poziom = i * 7, strefa = 1 }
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
