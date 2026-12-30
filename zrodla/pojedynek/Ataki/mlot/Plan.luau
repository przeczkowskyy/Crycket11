-- MAGMA HAMMER, wspólny plan: chwile sceny. Czyta go strzał (Strzal.luau) i kotek (Kot.luau), dlatego własnych kopii tych liczb nikt nie robi.
-- Historia: kotek kowal kuje piłkę na kowadle (kling, kling, KLANG), rozżarzoną kopie, a z pękniętej murawy wyskakuje olbrzymi młot i wbija ją w obronę jak gwóźdź.
-- Co robi mały młotek, to samo robi olbrzym: uderzenia w siłowaniu wypadają razem z pchnięciami plansz.
-- Do 10,92 oba zakończenia są identyczne, bo w 7,34 (Tempo.TAP) gra może podmienić jedno na drugie.
-- Czas gry (Tempo.luau) nie płynie równo: trzy uderzenia kowala są tu co 0,78 i 0,62 sceny, ale w grze co 0,30 i 0,31 s, a uderzenia olbrzyma co ok. 0,4 s.
local Czas = require(script.Parent.Czas)
return {
	KOW_WYS = 1.05, -- wysokość kowadła (modele/skille/mlot.py), studa
	KOWADLO = 0.20, KOWADLO_STOI = 0.46, -- murawa pęka i spod piłki wysuwa się kowadło
	MLOTEK = 0.50, -- kotek łapie młotek
	KUJE = { 1.10, 1.88, 2.50 }, -- KLING, KLING, KLANG: za każdym razem piłka jaśniejsza, a pęknięcia dalej; przed trzecim chwila ciszy (2,30–2,44)
	WYSKOK = 2.60, -- piłka wyskakuje z kowadła w górę, kowadło chowa się w murawie
	GOGLE = 2.86, -- kotek zsuwa gogle na oczy
	KOP = Czas.U1, -- 3,10 kopnięcie z powietrza
	PEKA = 3.60, -- murawa przed bramką się wybrzusza
	MLOT = 3.76, -- olbrzymi młot wyskakuje z krateru …
	MLOT_STOI = 4.14, -- … i zawisa: łapka na obuchu się zapala
	ZAMACH = 4.42, CISZA = 4.74, -- odchyla się do tyłu i na chwilę zamiera
	UDERZA = Czas.KON, -- 5,00 pierwsze uderzenie: piłka przybita do obrony
	BICIA = { 5.90, 7.05, 8.35, 9.60 }, -- siłowanie: kolejne uderzenia, płyty murawy wypychane coraz wyżej wokół obrońcy
	STYGNIE = 7.30, SLABY = 8.35, ZAR = 8.80, -- po drugim uderzeniu młot stygnie, ciemnieje i dymi, trzecie jest głuche; potem lawa bucha z krateru i rozżarza go na nowo
	NAPINA = 10.22, CIEN = 10.66, -- wielki zamach zza kadru; na boisku rośnie cień młota, cisza do 10,82
	PRZEBIJA = 10.92, -- ostatnie uderzenie (Czas.KR); tu rozchodzą się oba zakończenia
	SIATKA = 11.32, -- (gol) piłka w siatce, bramka rozgrzana do żółtości
	GORA = 11.56, GORA_STOI = 12.06, -- (gol) za bramką wyrastają słupy bazaltu: od środka na boki
	KOT_LADUJE = 11.86, -- (gol) kotek ląduje przed kamerą, plecami do tego, co się zaraz stanie
	WBIJA = 12.16, -- (gol) młot spada z nieba i wbija się trzonkiem w szczyt: wybuch lawy, wszystko podskakuje
	GOGLE_GORA = 12.62, -- (gol) kotek podnosi gogle
	DMUCHA = 12.92, -- (gol) zdmuchuje dymek z młotka; bramka stygnie na ciemne żelazo
	MRUGA = 13.34, -- (gol) puszcza oko
	DZWONI = 11.00, -- (obrona) Czas.SM: młot dzwoni jak dzwon i cały drży
	SPADL = 11.58, -- (obrona) drganie przechodzi na kotka: ląduje przed kamerą i trzęsie się razem z zębami i uszami
	OBUCH_SPADA = 11.42, OBUCH_LEZY = 11.72, -- (obrona) obuch zsuwa się z trzonka i łupie o ziemię; żar gaśnie
	PRZESTAJE = 12.22, -- (obrona) kotek przestaje się trząść, z ulgą ogląda młotek …
	GLOWICA = 12.52, NA_LAPE = 12.78, -- (obrona) … a wtedy jego głowica też się zsuwa i spada mu na łapę
	SKACZE = 13.50, -- (obrona) do tej chwili skacze na jednej nodze
}
