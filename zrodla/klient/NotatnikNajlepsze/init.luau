--!strict
-- WŁASNA SCENA NAJRZADSZEGO ZWYKŁEGO SKILLA Z NOTATNIKA (Paweł, 26.12.2026): [id skilla] = moduł; dopóki moduł zwraca false, skill ma zwykły finał swojej klasy.
-- Który skill jest najlepszy, liczy Wzory.najlepszySkill (najmniejsza szansa oprócz SECRET). Akt gra tylko w notatniku, w którym ten skill jest najlepszy, i dopiero, gdy prawdziwa barwa już się zapaliła:
-- przedtem nic nie może go zdradzić.
-- Czas: …STAJE (prawdziwa barwa) → AKT = STAJE + od → WYBUCH = AKT + akt → GODLO → BANER → PELNA. Miejsca w układzie kotka: −Z przed nim, stopy w zerze, strony są w (0; 4,2; −3,66).
-- Moduł zwraca tabelę (q: sekundy od AKT, wyb: sekundy od WYBUCH, ujemne przed nim):
--   od, akt      sekundy; akt od 1,6 do 3,2, bo po dotknięciu ekranu biegnie tylko dwa razy szybciej
--   godlo, baner sekundy od wybuchu do godła i do uderzenia banera (bez nich: jak w klasie)
--   wiersz       { miejsce i bok godła przed kamerą, miejsce i bok nad książką, obrotów na początku, obrotów przy pełnej liczbie, skąd wychodzi } (bez tego: jak w klasie)
--   noc          { barwa, barwa }: ściana z wielkich klocków za kotkiem, układa się od początku aktu i stoi do końca; odcien: barwa światła całego obrazu
--   kotek(s, q, wyb) → dodatki do pozy, każdy wolno pominąć: skok, kuca, sklon, strach, radosc, glowa = { w górę, w lewo }, pozy = { inne pola Postac:ustaw }
--   kamera(s, q, wyb) → { miejsce, na co patrzy, kąt, waga 0–1, przechył | nil } albo nil; waga 0 na początku, a przed banerem z powrotem 0
--   rysuj(ef, s, q, wyb, o)  o = { zam: sekundy od zamknięcia albo −1; po wybuchu też fin: od pełnej liczby, g: od godła, gb: bok godła, srG: środek godła }
--       przed wybuchem wolna jest cała pula 81 świecących kostek (ef:_plytka, ef:_kostka), po wybuchu gra nią zwykły finał, a moduł ma tylko własne kostki
--   finalWlasny  true: po wybuchu też cała pula jest modułu, a zwykły finał nie rysuje nic oprócz godła i fal po ziemi; o ma wtedy jeszcze tw (czas z zatrzymaniem klatki) i ekran (płaszczyzna godła przodem do kamery)
--   kostek       { neon = ile, plastik = ile }: własne kostki, i = ef.najP.n + nr (świecące) albo ef.najP.p + nr (gładkie); razem najwyżej 90 w ruchu
--   wzory        siatki, tak samo jak WZORY w NotatnikEfekty: { { pole, { { klucz, budowa } }, ile } } → ef[pole]; powstają w tle po odpowiedzi serwera, więc na początku pola może jeszcze nie być (nil)
--   chwile       { { "AKT" | "WYBUCH" | "GODLO" | "BANER" | "PELNA", sekundy po niej, nazwa, i }, … }: dźwięki (Dzwiek.notatnik)
-- Wszystko ma być funkcją czasu (bez pamięci między klatkami), bo po dotknięciu ekranu czas biegnie szybciej, a podgląd rysuje dowolną chwilę. Po zamknięciu (zam > 0) rzeczy maleją w ok. 0,3 s.
local T: { [string]: any } = {}
for id, nazwa in { smok = "NajSmok", lod = "NajLod", feniks = "NajFeniks", lew = "NajLew", cien = "NajCien", pociag = "NajPociag", rydwan = "NajRydwan", szachy = "NajSzachy", smoki = "NajSmoki", skrzydla = "NajSkrzydla" } do
	T[id] = (require :: any)(script:WaitForChild(nazwa)) or nil
end
return T
