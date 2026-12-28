-- POMIAR samouczka w AnalyticsService (Creator Dashboard → Analytics → Funnels): ilu nowych graczy dochodzi do którego kroku (K.SAMOUCZEK.lejek) i na którym dają SKIP.
-- Kroki liczy serwer ze stanu gracza (Stan.postep), a nie z tego, co mówi klient, i każdy idzie raz w życiu: g.lejek, czyli ile już poszło, stoi w zapisie. nil: gracz sprzed samouczka albo próba z panelu admina.
-- Po SKIP liczymy dalej: tylko wtedy widać, czy bez samouczka też się dochodzi do gola.
-- Zaczyna się, gdy gracz naprawdę widzi grę (Player.Presence): przedtem może mu jeszcze lecieć reklama i „Player Joined” liczyłby kogoś, kto nie mógł nic zrobić.
-- Usługa działa tylko w opublikowanej grze; w Studio niczego nie zapisuje.
local AnalyticsService = game:GetService("AnalyticsService")
local K = require(game:GetService("ReplicatedStorage"):WaitForChild("Crycket"):WaitForChild("Katalog"))
local Stan = require(script.Parent:WaitForChild("Stan"))
local Pomiar = {}
local KROKI = K.SAMOUCZEK.lejek

local function bezpiecznie(f) -- pomiar nie może zepsuć gry
	local ok, blad = pcall(f)
	if not ok then warn("Pomiar: " .. tostring(blad)) end
end

-- wysyła to, co doszło od ostatniego razu; Siec woła to przy każdym wysłaniu stanu
function Pomiar.sprawdz(gracz, g)
	if not g.obecny then return end
	if g.pominiety then
		local krok = g.pominiety
		g.pominiety = nil
		if g.lejek then
			bezpiecznie(function()
				AnalyticsService:LogCustomEvent(gracz, "Tutorial Skipped", krok, { [Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = "Step - " .. K.SAMOUCZEK.kroki[krok] })
			end)
		end
	end
	if not g.lejek or g.lejek >= #KROKI then return end
	local doszedl = Stan.postep(g) + 1 -- pierwszy krok to samo wejście do gry
	while g.lejek < doszedl do -- każdy po kolei: przeskoczony i tak liczy się jako przejście
		g.lejek += 1
		local nr = g.lejek
		bezpiecznie(function() AnalyticsService:LogOnboardingFunnelStepEvent(gracz, nr, KROKI[nr]) end)
	end
end

-- gracz ma już stan: czeka, aż naprawdę tu będzie
function Pomiar.wszedl(gracz, g)
	local function jest()
		if g.obecny or gracz.Presence ~= Enum.PlayerPresence.Connected then return end
		g.obecny = true
		Pomiar.sprawdz(gracz, g)
	end
	gracz:GetPropertyChangedSignal("Presence"):Connect(jest)
	jest()
end
return Pomiar
