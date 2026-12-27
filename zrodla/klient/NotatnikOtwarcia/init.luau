--!strict
-- WŁASNE OTWIERANIE KAŻDEGO NOTATNIKA (Paweł, 26.12.2026): [id notatnika] = moduł; dopóki moduł zwraca false, notatnik otwiera się po staremu.
-- Scena trwa od pierwszej klatki do otwartych stron, dalej idzie zwykła wspinaczka. Zegar rusza przed zerem (Notatnik.graj), więc późniejsze chwile nie zależą od długości otwierania.
-- Moduł zwraca tabelę (sekundy q liczone od pierwszej klatki, miejsca w układzie kotka: −Z przed nim, stopy w zerze, strony są w (0; 4,2; −3,66)):
--   czas      kiedy strony są otwarte i kamera stoi nad ramieniem (zwykłe otwieranie: 1,00)
--   lapie     kiedy książka siada w łapkach: ugięcie książki i kolan robi Notatnik.luau
--   otwiera   kiedy strzela okładka, najpóźniej czas − 0,16; 0,05 s później sypią się pierwsze literki (Ksiega.luau)
--   ustaw(s, q, o) → pola, które mają być inne niż zwykle, każde wolno pominąć; wołane tylko do `czas`. o = { start = książka pod pachą, strona = książka w łapkach, skala0, otw }
--       srodek (CFrame środka książki, X w lewo od kotka, Y w górę strony, strony patrzą w −Z), sk (rozmiar), otw (0 zamknięta – 1 otwarta), lapy 0–1 (łapki przy książce), niesie 0–1 (lewa łapka przy boku),
--       skok, kuca, sklon (stopnie w przód), strach 0–1, radosc 0–1, glowa = { w górę, w lewo }, prawa i lewa (CFrame dłoni), pozy = { inne pola Postac:ustaw: kop, zamach, broni, zaGlowe… }
--       W ostatniej klatce srodek = o.strona, sk = 1, otw = nil, lapy = 1, bo dalej książkę prowadzi już zwykła scena. Od czas − 0,14 prawa łapka sama idzie po pierwszą kartkę.
--   kamera(s, q) → { miejsce, na co patrzy, kąt, waga 0–1, przechył w radianach | nil } albo nil; waga 0 na początku i na końcu, inaczej obraz skoczy
--   rysuj(ef, s, q, T)  kostki: do `czas` wolna jest cała pula (ef:_plytka(i, cf, rozmiar, barwa) i ef:_kostka(i, cf, bok, barwa), i od 1 do Efekty.KOSTEK = 81, wszystkie świecą), potem przez `ogon` sekund tylko własne; T = trzy barwy światła
--   kostek    { neon = ile, plastik = ile }: własne kostki, i = ef.otwP.n + nr (świecące) albo ef.otwP.p + nr (gładkie); razem z pulą najwyżej 90 w ruchu
--   wzory     siatki, tak samo jak WZORY w NotatnikEfekty: { { pole, { { klucz, budowa } }, ile } } → ef[pole]; budowane, gdy kotek bierze notatnik pod pachę. Nowa siatka tylko przez L.siatka()
--   chwile    { { q, nazwa, i }, … } po kolei: dźwięki (Dzwiek.notatnik)
--   ogon      ile sekund po otwarciu resztki jeszcze dogasają
-- Wszystko ma być funkcją q (bez pamięci między klatkami), bo po dotknięciu ekranu czas biegnie szybciej, a podgląd rysuje dowolną chwilę.
local T: { [string]: any } = {}
for i = 1, 11 do
	T["notes" .. i] = (require :: any)(script:WaitForChild("Otwarcie" .. i)) or nil
end
return T
