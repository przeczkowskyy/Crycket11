-- Miejsca na boisku w jego układzie: bramka stoi przy −Z, gracz zaczyna przy +Z. Każdy pas świata ma takie samo boisko.
-- Skille grają zawsze w CF: tam bramka boiska stoi dokładnie tam, gdzie bramka pojedynku (U.BRAMA w Wspolne/Uklad.luau).
-- Przed strzałem Swiat.kotwicz(nr) przesuwa świat tak, żeby pas gracza trafił w CF.
local V3 = Vector3.new
-- Wymiary boiska zmienia się tylko tutaj: płot, wejścia, trybuny, ozdoby, kolizje i obrońcy liczą się z nich (LobbyDane.luau, Strefy/Czesci.luau, klient/Obroncy.luau).
-- SZER dzieli się przez 4, a TYL = 4n + 2: tak leżą płytki ziemi. SZER_BRAMKI jest ta sama co w Pojedynek/Wspolne/Bramka.luau (pilnuje tego Boisko.luau).
local SZER, DL, TYL = 32, 34, 74
return {
	CF = CFrame.fromMatrix(V3(13.5, 0, -7.5), V3(0.78, 0, 0.626).Unit, Vector3.yAxis) * CFrame.new(0, 0, 33),
	SZER = SZER, DL = DL, -- połowa szerokości; DL: linia za bramką leży przy z = −DL
	TYL = TYL, -- tylna linia boiska (z); gracz wbiega stamtąd i ma miejsce na uciekanie obrońcom
	BRAMKA = CFrame.new(0, 0, -33), -- +Z wychodzi z bramki w stronę boiska
	SZER_BRAMKI = 8, -- połowa, od środka do słupka
	START = V3(0, 0, TYL - 6), -- gracz
	PILKA = V3(0, 0.9, TYL - 12), -- piłka na początku strefy
	RP = 0.90, -- promień piłki, taki sam jak w pojedynkach
	TRYBUNA = { x = SZER + 7, z = (TYL - DL) / 2, sk = (TYL + DL) / 92 }, -- środek trybuny; sk: ile razy jest dłuższa niż 66 studów
}
