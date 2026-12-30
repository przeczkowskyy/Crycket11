-- UFO INVASION, wspólny plan: chwile sceny. Czyta go strzał (Strzal.luau) i kotek (Kot.luau), dlatego własnych kopii tych liczb nikt nie robi. Potem czyta go też agent od dźwięku.
-- Historia: kotek w opasce z czułkami woła kosmitów → spodek hamuje z piskiem nad piłką i podnosi ją (i kotka!) zielonym promieniem → kopnięcie w powietrzu → trzy spodki podają sobie piłkę
-- ostrymi skokami → z nieba zjeżdża statek-matka: latający talerz z ogromną zieloną kocią buzią → siłowanie: promień z jego ust i trzy spodki ciągną → prąd gaśnie, cisza,
-- mały kosmita wali w statek kluczem, BONK, lampki wracają mocniej → (gol) statek siorbie piłkę, nadyma policzki i WYPLUWA ją jak pestkę; krąg w zbożu, bramkarz w czułkach, wspólny taniec
-- → (obrona) promień pęka, spodki stukają się jak talerzyki, lądują, a kosmita wręcza kotkowi mandat.
-- Do 10,92 oba zakończenia są identyczne, bo w 7,34 (Tempo.TAP) gra może podmienić jedno na drugie.
-- Tempo gry: 0,42–2,10 idzie 2,6 raza szybciej, 2,62–5,14 naturalnie, siłowanie ok. 3 razy szybciej (kawałek WOLNO w StylAtaku zwalnia ciszę i BONK), od 10,62 naturalnie.
local Czas = require(script.Parent.Czas)
return {
	NIEBO = 0.36, -- wschodzi własna noc: granatowe niebo z gwiazdami podnosi się dookoła boiska (do 0,96)
	WOLA = 0.26, -- kotek wyrzuca łapy w górę i macha do nieba, kulki na czułkach migają na przemian (HALO, KOSMICI!)
	GWIAZDA = 0.62, -- jedna gwiazda na niebie robi się coraz większa i spada prosto na niego
	HAMUJE = 1.24, -- spodek zatrzymuje się nad piłką z piskiem: przechyla się i kołysze, podmuch przydusza kotka
	PROMIEN = 1.62, -- zapala się zielony promień: pierścienie i plama światła na murawie
	UNOSI = 1.78, -- piłka i kępki trawy odrywają się od ziemi
	PLYWA = 2.10, -- kotek też odlatuje i macha łapami w powietrzu
	KCIUK = 2.36, -- pilot-kotek wychyla się z kabiny i macha
	KOP = Czas.U1, -- 3,10 kopnięcie w powietrzu
	CHWYTA = 3.30, -- pierwszy spodek łapie piłkę w promień
	SKOKI = { 3.42, 3.68, 3.94 }, -- ruch UFO: nagły skok pod ostrym kątem i zawis (drugi i trzeci to podanie do następnego spodka)
	SKOK = 0.15, -- ile trwa jeden skok
	TALERZ = 3.86, -- nad kamerą przesuwa się olbrzymi talerz (nie mieści się w kadrze), jego cień zakrywa całą murawę
	RZEDY = { 4.10, 4.22, 4.34 }, -- lampki talerza zapalają się rząd za rzędem
	MATKA = 4.14, -- spod talerza zjeżdża statek-matka: wielka zielona kocia buzia
	MATKA_STOI = 4.42, -- zatrzymuje się nad bramką (ciężkie BUM), oczy patrzą na bramkarza
	LAMPKI = 4.44, -- lampki zapalają się dookoła
	ODDAJE = 4.22, -- trzeci spodek podrzuca piłkę statkowi-matce
	WCISKA = 4.70, -- promień z ust wciska piłkę w obronę
	UDERZA = Czas.KON, -- 5,00
	BICIA = { 5.62, 6.38, 7.12 }, -- siłowanie: szarpnięcia promienia, za każdym razem spodki ciągną, a graty lecą w górę
	MIGA = 7.50, -- lampki migają, oczy się rozjeżdżają …
	GASNIE = 7.80, -- … i prąd gaśnie: promień znika, wszystkie graty spadają na ziemię, cisza
	WYCHODZI = 8.10, -- na czubek statku wskakuje mały kosmita z ogromnym kluczem
	PUK = 8.78, -- puka raz, delikatnie: nic
	BONK = 9.30, -- wali z całej siły: BONK
	WSTAJE = 9.36, -- lampki, oczy i promień wracają, mocniejsze niż przedtem
	BICIA2 = { 9.96 }, -- jedno szarpnięcie po powrocie
	WCIAGA = 10.40, -- promień zwęża się w cienką kreskę, statek wciąga powietrze
	WDECH = 10.50, -- zbliżenie na buzię: usta w mały dzióbek, brwi w górę, policzki rosną; cisza przed szczytem
	SIORB = 10.92, -- (Czas.KR) piłka wpada mu do ust jak kluska; tu rozchodzą się oba zakończenia
	POLICZKI = 11.00, -- (gol) piłka w policzku: wypycha go od środka
	SUNIE = 11.10, -- (gol) piłka przesuwa się z policzka za dzióbek
	PTUI = 11.19, -- (gol) WYPLUWA piłkę jak pestkę, prosto na widza
	CIECIE = 11.262, -- (gol) cięcie kamery na całą bramkę (Strzal.CIECIA)
	SIATKA = 11.32, -- (gol) piłka w siatce
	GRATY = { 11.36, 11.47, 11.58, 11.69 }, -- (gol) za piłką wypadają: pachołek, kaczka, ryba, mleko (ptu, ptu, ptu, ptu)
	BLE = 11.38, -- (gol) statek wystawia język: ble, piłka
	ZBOZE = 11.42, PALCE = { 11.60, 11.66, 11.72, 11.78 }, -- (gol) na murawie kładzie się krąg w zbożu: obręcz i poduszka, potem palce łapki, jeden po drugim
	CZULKI = 11.80, -- (gol) bramkarzowi wyskakują na głowie takie same czułki
	KOT_LADUJE = 11.86, -- (gol) kotek spada z promienia na cztery łapy, przodem do kamery
	KOSMITA_LADUJE = 12.04, -- (gol) obok niego ląduje mały kosmita
	TANIEC = 12.26, TAKT = 0.34, -- (gol) wszyscy tańczą razem: kotek, kosmita, spodki i statek-matka; TAKT: co ile sekund ruch
	DNIEJE = if Czas.GOL then 14.15 else 12.95, -- własna noc opada za horyzont razem z powrotem dnia nad boiskiem (Tempo.DZIEN)
	ODLATUJA = 13.58, -- (gol) kosmita macha i odlatuje w promieniu
	TING = 13.92, -- (gol) statek-matka kurczy się w gwiazdkę
	PEKA = 11.00, -- (obrona) Czas.SM: promień pęka jak gumka, statek dostaje czkawki
	BONK2 = 11.12, -- (obrona) dwa rozpędzone spodki stukają się nad boiskiem, bez wybuchu
	SPADA = 11.62, -- (obrona) jeden ląduje obok kotka i kołysze się jak talerzyk na stole, dymiąc kostkami
	KOT_SPADL = 11.56, -- (obrona) kotek wypada z promienia i siada na trawie
	WYSIADA = 11.80, -- (obrona) z kabiny wyskakuje kosmita, ogląda wgniecenie i wzrusza ramionami
	MANDAT = 12.02, -- (obrona) wręcza kotkowi MANDAT
	CZYTA = 12.30, -- (obrona) kotek patrzy na kartkę, czułki mu opadają
	ZWIEWA = 13.90, -- (obrona) kosmici odlatują
}
