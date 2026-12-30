-- SATURN SLINGSHOT, wspólny plan: chwile sceny. Czyta go strzał (Strzal.luau) i kotek (Kot.luau), dlatego własnych kopii tych liczb nikt nie robi.
-- Historia: piłka budzi trzy maleńkie planety, zza kotka wschodzi olbrzymi Saturn. Kotek naciąga jego pierścień jak gumę procy i wystrzeliwuje sam siebie w piłkę. Piłka mija coraz większe planety,
-- a one ruszają za nią i ustawiają się w rząd (惑星直列). Siłowanie to kołyska Newtona: tuk, tuk, TUK. PIERŚCIEŃ JEST JEDEN PRZEZ CAŁĄ SCENĘ: proca → guma dookoła rzędu → (gol) hula-hop
-- dookoła bramki → (obrona) zjeżdża Saturnowi na oczy.
-- Do 10,92 oba zakończenia są identyczne, bo w 7,34 (Tempo.TAP) gra może podmienić jedno na drugie.
local L = require(script.Parent.Klocki)
local Czas = require(script.Parent.Czas)
local gladko, klucze = L.gladko, L.klucze
local sin = math.sin
local P = {
	PAC = 0.20, -- kotek trąca piłkę łapą: wyskakują z niej trzy planety-zabawki, a gwiazdy zapalają się od niej na zewnątrz
	WSCHOD = 0.36, WZESZEDL = 1.06, -- za piłką z murawy wschodzi olbrzymi Saturn, na końcu lekko podskakuje; śpi
	LAPIE = 1.20, -- kotek chwyta pierścień obiema łapami
	KROKI = { 1.42, 1.72, 2.02 }, -- odchodzi do tyłu: przy każdym kroku guma skrzypi o ton wyżej
	NACIAGNIETA = 2.18, -- najdalej: guma drży, Saturn otwiera oczy
	CISZA = 2.32, -- wszystko zastyga, kotek puszcza oko do kamery
	PUSZCZA = 2.80, -- guma strzela, kotek leci
	KOP = Czas.U1, -- 3,10 kopnięcie w locie
	MIJA = { 3.42, 3.80, 4.22 }, -- piłka okrąża Marsa, Neptuna, Jowisza; każda planeta budzi się i rusza za nią, a orbita zostaje w powietrzu
	USTAWIA = { 4.50, 4.62, 4.74, 4.88 }, -- klik, klik, klik, KLIK: Mars, Neptun, Jowisz i Saturn wskakują w rząd za piłką
	UDERZA = Czas.KON, -- 5,00 cały rząd wpada na piłkę jak wagony: cztery zderzenia co 0,035 s
	GUMA = 5.36, -- pierścień obejmuje cały rząd
	STUKI = { 5.95, 7.10, 9.42, 9.92 }, -- kołyska Newtona: Saturn cofa się na gumie i stuka, impuls biegnie do piłki; coraz mocniej, dwa ostatnie szybko po sobie
	WYGINA = 7.72, NAJGORZEJ = 8.45, PROSTUJE = 8.98, -- obrona napiera: rząd wygina się w łuk i prawie się rozsypuje, Saturn zapiera się i prostuje go jednym szarpnięciem
	PROBUJE = { 8.50, 8.92 }, -- Saturn próbuje się podnieść, prawie mu się udaje i znowu się przechyla
	NAPINA = 10.30, -- wszystkie planety cofają się naraz, gwiazdy gasną
	WIDZ = 10.48, -- cięcie: kamera stoi tam, gdzie piłka, i patrzy na cztery planety w jednej linii, a guma biegnie od Saturna po obu stronach widza
	CISZA2 = 10.62, -- guma naciągnięta do końca, nic się nie rusza
	RUSZAJA = 10.84, -- wszystkie naraz pędzą na widza
	SKLADA = 10.92, -- (Czas.KR) TUK: cały rząd składa się w jedno uderzenie; w tej samej chwili cięcie z powrotem
	SIATKA = 11.32, -- (gol) piłka w siatce, planety przelatują nad bramkę, pierścień spada na nią jak hula-hop
	SIADA = 11.80, -- (gol) Saturn siada na poprzeczce i kręci pierścieniem dookoła bramki
	KOT_LADUJE = 12.02, -- (gol) kotek wjeżdża w kadr na Marsie
	MACHA = 12.24, -- (gol) macha, sypią się spadające gwiazdy
	ODBITA = 11.00, -- (obrona) Czas.SM: impuls wraca przez rząd w drugą stronę
	W_NOS = 11.13, -- (obrona) Saturn dostaje w nos i kręci mu się w głowie
	NA_OCZY = 11.50, -- (obrona) pierścień zsuwa mu się na oczy
	KLAP = 11.56, -- (obrona) kotek ląduje na ogonie przed kamerą
	MARS_TOCZY = 11.98, -- (obrona) mały Mars dotacza się do jego stóp
	PRZYTULA = 12.40, -- (obrona) kotek ma go w łapach jak piłkę
}
P.STUK = 0.035 -- tyle trwa przejście impulsu przez jedną planetę
P.WSZYSTKIE = { P.UDERZA + 3 * P.STUK, P.STUKI[1], P.STUKI[2], P.STUKI[3], P.STUKI[4] } -- chwile, w których Saturn dochodzi do rzędu

-- (gol) jazda na Marsie: czas, w przód od miejsca przed kamerą, w prawo kotka, wysokość środka Marsa. Tak samo liczy to Kot.luau (siedzi na nim) i Strzal.luau (rysuje Marsa).
P.MARS_R = 1.70
local JAZDA = { { 11.34, -17, -11, 20 }, { 11.46, -12, -8, 9.5 }, { 11.64, -8, -6, 6.4 }, { 11.86, -2, -1.8, 2.2 }, { P.KOT_LADUJE, 0, 0, 1.50 }, { 12.20, 0.1, -0.1, 2.05 }, { 12.42, 0, 0, 1.88 }, { 14.40, 0, 0, 1.95 }, { 14.72, 6, 9, 9 } }
function P.jazda(t)
	local b = gladko(12.3, 12.7, t)
	return klucze(JAZDA, t, 2), klucze(JAZDA, t, 3), klucze(JAZDA, t, 4) + 0.10 * b * sin(3.4 * (t - 12.3))
end
return P
