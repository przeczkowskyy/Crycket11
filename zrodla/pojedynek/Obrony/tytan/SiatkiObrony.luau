--!native
--!optimize 2
-- Części obrony „Cardboard Titan”: rzeźby z kostek z modele/tytan.py w wielkościach, w jakich stawia je Obrona.luau. Przód każdej bryły patrzy w +Z.
local U = require(script.Parent.Uklad)
local Mix = require(script.Parent.Mix)
local Tytan, Pudla = require(script.Parent.DaneTytana), require(script.Parent.DanePudel)
local V3 = Vector3.new
local KROK = 0.4 -- bok kostki w danych (modele/tytan.py)
local S = {}
S.OTWOR = { y = 1.26 } -- wysokość środka otworu na oczy w wielkim pudle
S.CZAPKA = V3(3.48, 2.32, 3.19)
-- nazwa = { dane, kość, wymiary w kostkach, wymiary na scenie przy skali 1 }
local W, P = U.TYTAN, U.PUDLO.bryla
local WZORY = {
	tulow = { Tytan, "Tulow", V3(20, 16, 12), W.tulow },
	biodra = { Tytan, "Biodra", V3(18, 8, 10), V3(7.2, 3.2, 3.8) },
	pas = { Tytan, "Pas", V3(16, 12, 9), V3(1, 1, 1) },
	glowa = { Tytan, "Glowa", V3(18, 12, 12), W.glowa },
	bark1 = { Tytan, "Bark1", V3(7, 7, 8), V3(2.9, 2.9, 3.1) },
	bark2 = { Tytan, "Bark2", V3(7, 7, 8), V3(2.9, 2.9, 3.1) },
	ramie = { Tytan, "Ramie", V3(5, 7, 5), V3(2.1, 2.9, 2.1) },
	przed = { Tytan, "Przed", V3(6, 8, 6), V3(2.44, 3, 2.44) },
	lokiec = { Tytan, "Lokiec", V3(6, 6, 6), V3(2.32, 2.32, 2.32) },
	rekaw = { Tytan, "Rekaw", V3(4, 9, 4), V3(1, 1, 1) },
	dlon = { Tytan, "Dlon", V3(8, 6, 4), V3(2, 1.5, 1) },
	palec = { Tytan, "Palec", V3(3, 5, 3), V3(0.48, 0.8, 0.52) },
	ucho = { Tytan, "Ucho", V3(8, 8, 4), V3(2.3, 2.3, 1.1) },
	oko = { Tytan, "Oko", V3(6, 5, 1), V3(2, 1.7, 0.4) }, -- połowa szerokości = 1
	usta = { Tytan, "Usta", V3(11, 4, 1), V3(2.6, 0.95, 0.24) },
	ustaO = { Tytan, "UstaO", V3(6, 6, 1), V3(1.2, 1.2, 0.2) },
	wasy = { Tytan, "Wasy", V3(6, 7, 1), V3(1.2, 1.4, 0.2) },
	duze = { Pudla, "Duze", V3(10, 8, 6), V3(4, 3.2, 2.4) },
	male1 = { Pudla, "Male1", V3(5, 5, 5), V3(2, 2, 2) },
	male2 = { Pudla, "Male2", V3(5, 5, 5), V3(2, 2, 2) },
	skrawek = { Pudla, "Skrawek", V3(3, 3, 3), V3(0.75, 0.75, 0.75) },
	arkusz = { Pudla, "Arkusz", V3(12, 10, 1), V3(4, 4, 0.2) },
	arkuszMaly = { Pudla, "ArkuszMaly", V3(6, 6, 1), V3(4, 4, 0.2) },
	oslona = { Pudla, "Oslona", V3(24, 3, 1), V3(1, 1.12, 0.25) },
	oslonaMala = { Pudla, "OslonaMala", V3(15, 3, 1), V3(1, 1.12, 0.25) },
	tasma = { Pudla, "Tasma", V3(2, 8, 1), V3(1, 3, 0.1) },
	wstazka = { Pudla, "Wstazka", V3(10, 3, 2), V3(2.6, 0.78, 0.52) },
	wielkie = { Pudla, "Wielkie", V3(24, 15, 14), P },
	sciana = { Pudla, "Sciana", V3(24, 15, 1), V3(P.X, P.Y, 0.2) },
	czapka = { Pudla, "Czapka", V3(12, 8, 11), S.CZAPKA },
	petla1 = { Pudla, "Petla1", V3(16, 16, 16), V3(2, 2, 2) }, -- promień 1
	petla2 = { Pudla, "Petla2", V3(16, 16, 16), V3(2, 2, 2) },
	petla3 = { Pudla, "Petla3", V3(16, 16, 16), V3(2, 2, 2) },
	zwis = { Pudla, "Zwis", V3(12, 12, 12), V3(2.4, 2.4, 2.4) }, -- luźny koniec: zwisa od y = 0
	lezy = { Pudla, "Lezy", V3(16, 16, 16), V3(3.4, 3.4, 3.4) }, -- luźny koniec: leży wzdłuż +X
}
function S.wym(n) return WZORY[n][4] end
function S.daj(n) -- → część i jej rozmiar przy skali 1
	local w = WZORY[n]
	local m = Mix.czesc(w[1], w[2]):Clone()
	m.Name = "Karton"
	return m, m.Size * (w[4] / (w[3] * KROK))
end
return S
