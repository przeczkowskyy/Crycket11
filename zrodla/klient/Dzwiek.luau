-- Dźwięk strzałów, boiska i okien. Każdy skill i każda obrona ma własny tor nagrany od razu w czasie gry (swiat/strzaly_dzwiek/gra.py),
-- więc pojedynek to dwa tory puszczone raz, od początku do końca. W trakcie toru NIE zmieniamy TimePosition: samo przewinięcie
-- to 0,07–0,12 s ciszy (zmierzone 25.12.2026) i właśnie ono rwało słowa. Gdy scena rozjedzie się z dźwiękiem (długa klatka,
-- czekanie na serwer), drugi odtwarzacz rusza po cichu we właściwym miejscu i dopiero wtedy przejmuje tor.
-- PIĘĆ NAGRAŃ: w pierwszym jest pięć pierwszych strzałów i cztery pierwsze obrony, w drugim następne skille oraz krótkie dźwięki kapsuły, notatnika i trybun,
-- w trzecim skille piątej rundy, klasy DIVINE i SECRET oraz popisy zwierzaków, w czwartym skille siódmej rundy, Supernova Lion z nowym rykiem, TAP, popisy krain widmo i smocza,
-- akty trzech sekretnych zwierzaków, a w notatniku sceny SECRET, własne otwierania i sceny najlepszych skilli,
-- w piątym dalsi bohaterowie filmu (Big One, Nine the Fox), otwieranie kul za Robux (Royal Orb) i strzał premium Midas Paw. Para może wziąć strzelca z jednego, a bramkarza z drugiego. Gdy ten sam tor jest w dwóch, gra nowszy.
-- Dopóki któreś z nowszych nie jest wgrane (numer pusty) albo się nie wczyta, to, co w nim leży, gra z podobnego toru (ZAMIAST) albo z dźwięków wbudowanych w Roblox,
-- DIVINE i SECRET z przerobionego MYTHIC, a trybuny (drugie) milczą. Gdy brak pierwszego, gra poprzednie nagranie KOTKI pocięte na kawałki, a gdy i jego brak, dźwięki wbudowane.
-- Wgranie i wpisanie numeru: python swiat/strzaly_dzwiek/wgraj_gre.py. Zwykły strzał gra zawsze z wbudowanych.
--   D.przygotuj(atak, obrona, gol, tempo, za)   układa plan (za: za ile sekund ruszy scena, można pominąć);  D.graj(g) — g to czas GRY, co klatkę;  D.cisza()
--   D.poziom(i), D.dotyk(siła), D.kop(siła), D.kup(), D.koniczynka(i), D.proba(co, seria), D.notatnik(co, klasa, i)
--   D.kapsula(co, ile, u, za)   nazwy i liczby z o.CH.dzwieki w Otwieranie.luau, do tego "tasma" (u 0–1: jak daleko jest losowanie) i "wynik" (klasa 1–8);
--                               za: za ile sekund ma zabrzmieć (można pominąć). Do lądowania zwierzaka nic nie zdradza jego klasy.
--   D.kula(co, nr)              otwieranie kul za Robux; nazwy kk_… i liczby z KulaKrolaCzas.luau; zwraca true, gdy umie zagrać (piąte nagranie jest wczytane)
--   D.sekretny(id, chwila, cf)  popisy sekretnych zwierzaków i bohaterów filmu w zagrodzie, im dalej od kamery, tym ciszej; pasuje wprost do Sekrety.dzwiek (Zwierzaki/Sekrety.luau)
--   D.doping(moc, dt)           szum trybun, wołany co klatkę na boisku i w scenie strzału; moc 0–1 (Kibice: d.doping), nil: gracz zszedł z boiska
--   D.trybuny(co, moc)          "gol" | "jek" | "impuls" | "cisza" | "zacheta"; pasuje wprost do d.naChwile z Kibice.luau
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local D = {}
local NAGRANIE = "rbxassetid://118194305715774" -- crycket11_pojedynki.ogg, wgrane 25.12.2026
local NAGRANIE2 = "rbxassetid://77221466172315" -- crycket11_pojedynki2.ogg, wgrane 26.12.2026
local NAGRANIE3 = "rbxassetid://98603409541445" -- crycket11_pojedynki3.ogg, wgrane 26.12.2026
local NAGRANIE4 = "rbxassetid://93136416699937" -- crycket11_pojedynki4.ogg, wgrane 27.12.2026; gdyby numer był pusty, gra zapas
local NAGRANIE5 = "" -- crycket11_pojedynki5.ogg: na koncie go nie ma, gra stoi na grupie (GRUPA5); przy pustym numerze gra zapas
local KOTKI = "rbxassetid://98242704767304" -- poprzednie nagranie: bez okrzyków włóczki i kartonu
-- Gra zapisana na grupie nie ma dostępu do dźwięków z konta człowieka, więc te same pliki są wgrane drugi raz jako własność grupy (wgraj_gre.py … --grupa).
local GRUPA = "rbxassetid://110473530624701"
local GRUPA2 = "rbxassetid://109624807382570"
local GRUPA3 = "rbxassetid://119008302442146"
local GRUPA4 = "rbxassetid://98998341616372"
local GRUPA5 = "rbxassetid://132743993569584"
if game.CreatorType and game.CreatorType == Enum.CreatorType.Group then
	NAGRANIE, NAGRANIE2, NAGRANIE3, NAGRANIE4, NAGRANIE5 = GRUPA, GRUPA2, GRUPA3, GRUPA4, GRUPA5
end
local SILA = 1.15

---------------------------------------------------------------- nagranie: tor → początek i długość (drukuje gra.py, spis w swiat/strzaly_dzwiek/gra.json)
-- Wszystkie pięć tabel wpisuje gra.py. Tory są złożone pod obecne Tempo.luau i Czas.luau. Po ich zmianie trzeba złożyć i wgrać nowy plik; pilnuje tego swiat/strzaly_dzwiek/test_gry.py.
local TORY = {
	dzwiek_Obrona = { 0.4, 6.1 },
	zycia_Obrona = { 6.9, 6.1 },
	smok_Obrona = { 13.4, 6.1 },
	czas_Obrona = { 19.9, 6.1 },
	klebek_Obrona = { 26.4, 6.1 },
	twierdza_Obrona = { 32.9, 8.75 },
	fala_Obrona = { 42.05, 8.75 },
	tytan_Obrona = { 51.2, 8.75 },
	zwykla_Obrona = { 60.35, 8.75 },
	dzwiek_Gol = { 69.5, 8.45 },
	zycia_Gol = { 78.35, 8.45 },
	smok_Gol = { 87.2, 8.45 },
	czas_Gol = { 96.05, 8.45 },
	klebek_Gol = { 104.9, 8.45 },
	twierdza_Gol = { 113.75, 8.45 },
	fala_Gol = { 122.6, 8.45 },
	tytan_Gol = { 131.45, 8.45 },
	zwykla_Gol = { 140.3, 8.45 },
	miau = { 149.15, 1.6 },
	miau_br = { 151.15, 1.6 },
}
local TORY2 = { -- tor → początek i długość w nagraniu (swiat/strzaly_dzwiek/gra2.json)
	lod_Obrona = { 0.4, 8.45 },
	grom_Obrona = { 9.25, 7.7 },
	pryzmat_Obrona = { 17.35, 7.9 },
	feniks_Obrona = { 25.65, 8.1 },
	lew_Obrona = { 34.15, 8.45 },
	paszcza_Obrona = { 43, 8.75 },
	dziura_Obrona = { 52.15, 8.75 },
	lod_Gol = { 61.3, 8.45 },
	grom_Gol = { 70.15, 8.45 },
	pryzmat_Gol = { 79, 8.45 },
	feniks_Gol = { 87.85, 8.45 },
	lew_Gol = { 96.7, 8.45 },
	paszcza_Gol = { 105.55, 8.45 },
	dziura_Gol = { 114.4, 8.45 },
	awans2 = { 123.25, 1 },
	awans3 = { 124.65, 1.1 },
	awans4 = { 126.15, 1.2 },
	awans5 = { 127.75, 1.4 },
	mrok = { 129.55, 0.81 },
	mythic = { 130.76, 3.6 },
	wdech = { 134.76, 0.3 },
	otwarcie = { 135.46, 0.9 },
	laduje = { 136.76, 0.7 },
	rosnie = { 137.86, 0.3 },
	lomot1 = { 138.56, 1.1 },
	lomot2 = { 140.06, 1.6 },
	lomot3 = { 142.06, 2.4 },
	wariant = { 144.86, 1.1 },
	peka = { 146.36, 0.86 },
	godlo = { 147.62, 0.6 },
	korona = { 148.62, 1.2 },
	trybuny_gol = { 150.22, 4.5 },
	trybuny_jek = { 155.12, 2.4 },
	trybuny_zacheta = { 157.92, 2.3 },
	trybuny_hej = { 160.62, 1 },
	wynik1 = { 162.02, 1.9 },
	wynik2 = { 164.32, 1.9 },
	wynik3 = { 166.62, 1.9 },
	wynik4 = { 168.92, 1.9 },
	wynik5 = { 171.22, 1.9 },
	wynik6 = { 173.52, 1.9 },
	trybuny_tlo = { 175.82, 8 },
	trybuny_doping = { 184.22, 8.6 },
}
local TORY3 = { -- tor → początek i długość w nagraniu (swiat/strzaly_dzwiek/gra3.json)
	kraken_Obrona = { 0.4, 8.45 },
	wir_Obrona = { 9.25, 8.45 },
	cien_Obrona = { 18.1, 8.45 },
	pixel_Obrona = { 26.95, 8.45 },
	ksiezyc_Obrona = { 35.8, 8.45 },
	rydwan_Obrona = { 44.65, 8.45 },
	otchlan_Obrona = { 53.5, 8.45 },
	lotos_Obrona = { 62.35, 8.45 },
	geneza_Obrona = { 71.2, 8.45 },
	pociag_Obrona = { 80.05, 8.45 },
	mech_Obrona = { 88.9, 8.45 },
	lawina_Obrona = { 97.75, 8.75 },
	ronin_Obrona = { 106.9, 8.75 },
	wrota_Obrona = { 116.05, 8.75 },
	kraken_Gol = { 125.2, 9.03 },
	wir_Gol = { 134.63, 9.03 },
	cien_Gol = { 144.06, 8.45 },
	pixel_Gol = { 152.91, 8.45 },
	ksiezyc_Gol = { 161.76, 9.03 },
	rydwan_Gol = { 171.19, 9.03 },
	otchlan_Gol = { 180.62, 9.41 },
	lotos_Gol = { 190.43, 9.41 },
	geneza_Gol = { 200.24, 9.41 },
	pociag_Gol = { 210.05, 8.45 },
	mech_Gol = { 218.9, 8.84 },
	lawina_Gol = { 228.14, 8.45 },
	ronin_Gol = { 236.99, 8.45 },
	wrota_Gol = { 245.84, 8.45 },
	awans7 = { 254.69, 1.4 },
	swit = { 256.49, 0.8 },
	divine = { 257.69, 4 },
	secret = { 262.09, 4.6 },
	wynik7 = { 267.09, 1.9 },
	wynik8 = { 269.39, 1.9 },
	rysa = { 271.69, 0.7 },
	rozpad = { 272.79, 1.8 },
	wstecz = { 274.99, 1.95 },
	pytajnik = { 277.34, 0.9 },
	zbiera = { 278.64, 0.42 },
	znak = { 279.46, 1.3 },
	serce = { 281.16, 0.6 },
	trabi = { 282.16, 1 },
	ryk = { 283.56, 1.35 },
	tupie = { 285.31, 0.7 },
	macha = { 286.41, 0.34 },
	plusk = { 287.15, 0.8 },
	glitch = { 288.35, 0.24 },
}
local TORY4 = { -- tor → początek i długość w nagraniu (swiat/strzaly_dzwiek/gra4.json)
	karty_Obrona = { 0.4, 8.45 },
	lustro_Obrona = { 9.25, 8.45 },
	szachy_Obrona = { 18.1, 8.45 },
	poludnie_Obrona = { 26.95, 8.45 },
	duchy_Obrona = { 35.8, 8.45 },
	smoki_Obrona = { 44.65, 8.45 },
	sen_Obrona = { 53.5, 8.45 },
	final_Obrona = { 62.35, 8.45 },
	lew_Obrona = { 71.2, 8.45 },
	dynia_Obrona = { 80.05, 8.75 },
	dzwon_Obrona = { 89.2, 8.75 },
	karty_Gol = { 98.35, 8.45 },
	lustro_Gol = { 107.2, 8.45 },
	szachy_Gol = { 116.05, 9.16 },
	poludnie_Gol = { 125.61, 9.29 },
	duchy_Gol = { 135.3, 9.03 },
	smoki_Gol = { 144.73, 9.03 },
	sen_Gol = { 154.16, 9.41 },
	final_Gol = { 163.97, 9.41 },
	lew_Gol = { 173.78, 8.45 },
	dynia_Gol = { 182.63, 8.45 },
	dzwon_Gol = { 191.48, 8.45 },
	nb_cien = { 200.33, 2.7 },
	nb_wieloryb = { 203.43, 1.7 },
	nb_plusk = { 205.53, 1.9 },
	nb_platek = { 207.83, 1.4 },
	nb_pedzel = { 209.63, 0.4 },
	nb_lapa = { 210.43, 0.95 },
	nb_ksiezyc = { 211.78, 2.4 },
	nb_olowek = { 214.58, 0.42 },
	nb_wstazka = { 215.4, 0.95 },
	nb_zakladka = { 216.75, 0.7 },
	nb_rekord = { 217.85, 0.95 },
	tap_stuk = { 219.2, 0.17 },
	tap_moc = { 219.77, 1.1 },
	tap_slabo = { 221.27, 0.9 },
	g_kapelusz = { 222.57, 0.36 },
	g_otrzepuje = { 223.33, 0.36 },
	g_czapka = { 224.09, 0.45 },
	g_nitka = { 224.94, 0.66 },
	g_nozki = { 226, 0.16 },
	g_siec = { 226.56, 0.42 },
	g_krok = { 227.38, 0.17 },
	g_klap = { 227.95, 0.22 },
	g_piesci = { 228.57, 0.8 },
	g_dynie = { 229.77, 0.42 },
	g_blask = { 230.59, 0.62 },
	g_beczka = { 231.61, 0.66 },
	g_duchy = { 232.67, 0.62 },
	g_wracaja = { 233.69, 0.36 },
	g_papier = { 234.45, 0.3 },
	g_zagiecie = { 235.15, 0.16 },
	g_rozklada = { 235.71, 0.45 },
	g_beben = { 236.56, 0.55 },
	g_lampion = { 237.51, 0.34 },
	g_iskry = { 238.25, 0.6 },
	g_platki = { 239.25, 0.6 },
	g_perla = { 240.25, 0.75 },
	g_zwija = { 241.4, 0.46 },
	o_kopie = { 242.26, 0.3 },
	o_glowka = { 242.96, 0.24 },
	o_skrzyp = { 243.6, 0.16 },
	o_klamra = { 244.16, 0.18 },
	o_bicz = { 244.74, 0.26 },
	o_kamienie = { 245.4, 0.38 },
	o_zapadka = { 246.18, 0.17 },
	o_pieczec = { 246.75, 0.34 },
	o_banka = { 247.49, 0.42 },
	o_pazurek = { 248.31, 0.3 },
	o_peka_banka = { 249.01, 0.38 },
	o_pyk = { 249.79, 0.1 },
	o_plask = { 250.29, 0.18 },
	o_zapala = { 250.87, 0.34 },
	o_meteor = { 251.61, 0.2 },
	o_uderza = { 252.21, 0.55 },
	o_lawa = { 253.16, 0.32 },
	o_parzy = { 253.88, 0.22 },
	o_bez_ciazenia = { 254.5, 0.5 },
	o_pierscien = { 255.4, 0.48 },
	o_ciazenie = { 256.28, 0.15 },
	o_tup = { 256.83, 0.32 },
	o_zamarza = { 257.55, 0.42 },
	o_puk = { 258.37, 0.2 },
	o_chuch = { 258.97, 0.3 },
	o_lod_peka = { 259.67, 0.62 },
	o_paski = { 260.69, 0.2 },
	o_skan = { 261.29, 0.44 },
	o_na_wylot = { 262.13, 0.2 },
	o_prawdziwa = { 262.73, 0.24 },
	o_wzlot = { 263.37, 0.32 },
	o_swiatlo = { 264.09, 0.72 },
	o_chlup = { 265.21, 0.38 },
	o_duszki = { 265.99, 0.42 },
	o_szarpie = { 266.81, 0.22 },
	o_uciekaja = { 267.43, 0.74 },
	o_smok = { 268.57, 0.5 },
	o_oczy = { 269.47, 0.55 },
	o_niuch = { 270.42, 0.13 },
	o_uznaje = { 270.95, 0.42 },
	naj_smok_tusz = { 271.77, 0.48 },
	naj_smok_pedzel = { 272.65, 0.36 },
	naj_smok_lot = { 273.41, 0.9 },
	naj_smok_ryk = { 274.71, 0.8 },
	naj_smok_nur = { 275.91, 0.34 },
	naj_smok_wybuch = { 276.65, 1 },
	naj_lod_start = { 278.05, 0.3 },
	naj_lod_spirala = { 278.75, 0.95 },
	naj_lod_spada = { 280.1, 0.35 },
	naj_lod_uderza = { 280.85, 0.17 },
	naj_lod_stop = { 281.42, 0.6 },
	naj_lod_trzask = { 282.42, 0.12 },
	naj_lod_peka = { 282.94, 0.9 },
	naj_lod_korona = { 284.24, 0.65 },
	naj_feniks_zar = { 285.29, 0.65 },
	naj_feniks_apsik = { 286.34, 0.36 },
	naj_feniks_krzyk = { 287.1, 0.8 },
	naj_feniks_uderza = { 288.3, 0.35 },
	naj_feniks_wybuch = { 289.05, 0.8 },
	naj_feniks_herb = { 290.25, 0.7 },
	naj_lew_niebo = { 291.35, 0.5 },
	naj_lew_gwiazda = { 292.25, 0.18 },
	naj_lew_oczy = { 292.83, 0.36 },
	naj_lew_ryk = { 293.59, 0.95 },
	naj_lew_supernowa = { 294.94, 1.3 },
	naj_lew_grzywa = { 296.64, 0.6 },
	naj_cien_hop = { 297.64, 0.17 },
	naj_cien_bieg = { 298.21, 0.8 },
	naj_cien_wskok = { 299.41, 0.09 },
	naj_cien_wybuch = { 299.9, 1.1 },
	naj_cien_chor = { 301.4, 0.8 },
	a_szybka = { 302.6, 1 },
	a_tecza = { 304, 1.7 },
	a_staje = { 306.1, 0.75 },
	a_cofa = { 307.25, 1 },
	a_dwunasta = { 308.65, 2.2 },
	a_slizg = { 311.25, 1.5 },
	a_disco = { 313.15, 1.6 },
	naj_smoki_luski = { 315.15, 0.45 },
	naj_smoki_strzal = { 316, 1 },
	naj_smoki_ryk = { 317.4, 0.7 },
	naj_smoki_cios = { 318.5, 0.5 },
	naj_smoki_wir = { 319.4, 0.66 },
	naj_smoki_wybuch = { 320.46, 0.9 },
	naj_smoki_straz = { 321.76, 0.55 },
	naj_szachy_plansza = { 322.71, 0.36 },
	naj_szachy_figura = { 323.47, 0.32 },
	naj_szachy_cien = { 324.19, 0.42 },
	naj_szachy_mat = { 325.01, 1 },
	naj_szachy_domino = { 326.41, 0.44 },
	naj_szachy_wybuch = { 327.25, 0.9 },
	naj_rydwan_wschod = { 328.55, 0.74 },
	naj_rydwan_wyskok = { 329.69, 0.36 },
	naj_rydwan_rzenie = { 330.45, 0.66 },
	naj_rydwan_cwal = { 331.51, 0.46 },
	naj_rydwan_nad = { 332.37, 0.55 },
	naj_rydwan_moneta = { 333.32, 0.5 },
	naj_rydwan_wybuch = { 334.22, 0.9 },
	naj_pociag_tory = { 335.52, 0.38 },
	naj_pociag_dzwonek = { 336.3, 0.55 },
	naj_pociag_swiatla = { 337.25, 0.42 },
	naj_pociag_wypada = { 338.07, 0.75 },
	naj_pociag_zwrotnica = { 339.22, 0.24 },
	naj_pociag_mija = { 339.86, 0.66 },
	naj_pociag_nurek = { 340.92, 0.46 },
	naj_pociag_wybuch = { 341.78, 0.9 },
	skrzydla_Obrona = { 343.08, 9.55 },
	dw_pusto = { 353.03, 3 },
	dw_tup = { 356.43, 0.2 },
	dw_pof = { 357.03, 0.28 },
	dw_toczy = { 357.71, 1.05 },
	dw_trzask = { 359.16, 0.55 },
	dw_pisk = { 360.11, 0.5 },
	naj_skrzydla_wylot = { 361.72, 0.8 },
	naj_skrzydla_siada = { 362.92, 0.36 },
	naj_skrzydla_mach = { 363.68, 0.9 },
	naj_skrzydla_podmuch = { 364.98, 1 },
	naj_skrzydla_olbrzym = { 366.38, 0.8 },
	naj_skrzydla_mruk = { 367.58, 0.62 },
	naj_skrzydla_lyk = { 368.6, 0.28 },
	naj_skrzydla_zamach = { 369.28, 0.34 },
	naj_skrzydla_klask = { 370.02, 1.1 },
	naj_skrzydla_godlo = { 371.52, 1.1 },
	naj_skrzydla_oko = { 373.02, 0.6 },
	skrzydla_Gol = { 374.02, 9.9 },
	dw_sypie = { 384.32, 1.4 },
	dw_ping = { 386.12, 1.8 },
	dw_razem = { 388.32, 3.2 },
	da_gasnie = { 391.92, 1 },
	da_oko = { 393.32, 0.75 },
	da_bach = { 394.47, 1.6 },
	da_smiech = { 396.47, 1.15 },
	da_klawesyn = { 398.02, 2.4 },
	da_klask = { 400.82, 0.85 },
	da_druty = { 402.07, 0.92 },
}
local TORY5 = { -- tor → początek i długość w nagraniu (swiat/strzaly_dzwiek/gra5.json)
	bo_leci = { 0.4, 1.02 },
	bo_laduje = { 1.82, 1.25 },
	kk_cisza = { 3.47, 0.315 },
	bo_lap = { 4.43, 0.95 },
	bo_szczypie = { 5.78, 0.56 },
	bo_pop = { 6.74, 0.9 },
	bo_bum = { 8.04, 0.7 },
	bo_cisza = { 9.14, 0.42 },
	bo_tuli = { 9.96, 1.05 },
	bo_placz = { 11.41, 3.55 },
	bo_plusk = { 15.36, 1.05 },
	bo_lapie = { 16.81, 0.3 },
	bo_kreci = { 17.51, 0.95 },
	bo_peka = { 18.86, 0.85 },
	bo_lzy = { 20.11, 1.9 },
	bo_ociera = { 22.41, 0.8 },
	ni_wychodzi = { 23.61, 1.75 },
	ni_ogon = { 25.76, 1.05 },
	ni_kopie = { 27.21, 0.62 },
	ni_podanie = { 28.23, 1.25 },
	ni_gwiazda = { 29.88, 1.4 },
	ni_gora = { 31.68, 0.98 },
	ni_liczy = { 33.06, 1.1 },
	ni_bach = { 34.56, 1.55 },
	ni_numer = { 36.51, 0.85 },
	ni_wstyd = { 37.76, 3.25 },
	ni_puf = { 41.41, 0.6 },
	ni_tok = { 42.41, 0.3 },
	ni_siatka = { 43.11, 1.15 },
	ni_klik = { 44.66, 0.95 },
	ni_ogony = { 46.01, 1.25 },
	bo_oczy = { 47.66, 0.6 },
	kk_sala = { 48.66, 1.06 },
	kk_staje = { 50.12, 1.1 },
	kk_pochodnia = { 51.62, 0.58 },
	kk_slup = { 52.6, 0.98 },
	kk_orszak = { 53.98, 1.25 },
	kk_kula = { 55.63, 3.65 },
	kk_serce1 = { 59.68, 0.85 },
	kk_serce2 = { 60.93, 0.85 },
	kk_serce3 = { 62.18, 0.85 },
	kk_serce4 = { 63.43, 0.85 },
	kk_serce5 = { 64.68, 0.85 },
	kk_serce6 = { 65.93, 0.85 },
	kk_obrecz = { 67.18, 1.22 },
	kk_peka3 = { 68.8, 0.62 },
	kk_peka4 = { 69.82, 0.62 },
	kk_duza5 = { 70.84, 1.25 },
	kk_duza6 = { 72.49, 1.3 },
	kk_duza7 = { 74.19, 1.35 },
	kk_duza8 = { 75.94, 1.4 },
	kk_brama = { 77.74, 0.95 },
	kk_gasnie = { 79.09, 1.02 },
	kk_zacmienie = { 80.51, 1.18 },
	kk_oczy = { 82.09, 0.95 },
	kk_ognik = { 83.44, 1.08 },
	kk_kwiat = { 84.92, 0.72 },
	kk_kwiat6 = { 86.04, 0.9 },
	kk_kwiat7 = { 87.34, 1.4 },
	kk_kwiat8 = { 89.14, 0.8 },
	kk_tron3 = { 90.34, 2.2 },
	kk_tron4 = { 92.94, 2.6 },
	kk_tron5 = { 95.94, 3.6 },
	kk_tron6 = { 99.94, 4.3 },
	kk_tron7 = { 104.64, 4.9 },
	kk_tron8 = { 109.94, 5.4 },
	kk_korona = { 115.74, 1.35 },
	kk_gest_panda = { 117.49, 1.6 },
	kk_gest_pingwin = { 119.49, 1.5 },
	kk_gest_wilk = { 121.39, 2.05 },
	kk_gest_gryf = { 123.84, 1.75 },
	kk_gest_pegaz = { 125.99, 1.75 },
	kk_gest_kitsune = { 128.14, 1.9 },
	kk_grupa = { 130.44, 2.05 },
	midas_Obrona = { 132.89, 8.8 },
	midas_Gol = { 142.09, 9.25 },
	bracia_Obrona = { 151.74, 8.8 },
	bracia_Gol = { 160.94, 9.09 },
	rt_wiatr = { 170.43, 1.32 },
	rt_plask = { 172.15, 0.5 },
	rt_odkleja = { 173.05, 0.46 },
	rt_prostuje = { 173.91, 0.44 },
	rt_zyje = { 174.75, 1 },
	rt_smig = { 176.15, 0.55 },
	rt_dol = { 177.1, 0.95 },
	rt_scieg = { 178.45, 0.62 },
	rt_pisze = { 179.47, 1 },
	rt_kokarda = { 180.87, 0.8 },
	gl_twierdza = { 182.07, 1.219 },
	gl_fala = { 183.816, 1.096 },
	gl_tytan = { 185.312, 1.284 },
	gl_paszcza = { 186.996, 0.946 },
	gl_dziura = { 188.342, 1.229 },
	gl_lawina = { 189.971, 1.389 },
	gl_ronin = { 191.76, 1.287 },
	gl_wrota = { 193.447, 1.23 },
	gl_dynia = { 195.077, 1.466 },
	gl_dzwon = { 196.943, 1.435 },
	mlot_Obrona = { 198.778, 9.02 },
	mlot_Gol = { 208.198, 9.48 },
	ufo_Obrona = { 218.078, 9.45 },
	ufo_Gol = { 227.928, 10.21 },
	rozdymka_Obrona = { 238.538, 9.8 },
	planety_Obrona = { 248.738, 9.3 },
	rozdymka_Gol = { 258.438, 10.3 },
	planety_Gol = { 269.138, 10.1 },
}
D.TORY, D.TORY2, D.TORY3, D.TORY4, D.TORY5 = TORY, TORY2, TORY3, TORY4, TORY5

---------------------------------------------------------------- nagranie KOTKI (swiat/strzaly_dzwiek/arkusz.json): gdzie co jest
-- strzelec: początek ścieżki; okrzyk (od, do), kopnięcie, skąd brać dźwięk lotu, piłka w siatce; swist: o ile głośniej gra lot
local STRZELEC = {
	dzwiek = { p = 0, nazwa = { 1.51, 2.66 }, kop = 3.00, lot = 3.14, gol = 4.15, swist = 1.5 },
	zycia = { p = 9.4, nazwa = { 2.29, 3.42 }, kop = 3.60, lot = 4.05, gol = 5.10 },
	smok = { p = 20.2, nazwa = { 1.98, 3.20 }, kop = 3.70, lot = 4.65, gol = 5.70 },
	czas = { p = 31.6, nazwa = { 2.16, 3.14 }, kop = 4.12, lot = 4.30, gol = 5.17 },
	klebek = { p = 0, wstep = { 0.76, 1.44 }, kop = 3.00, lot = 3.14, gol = 4.15, swist = 1.5 }, -- pożyczone wejście planszy, kopnięcie i lot, bez okrzyku
}
-- bramkarz: pojedynek w czasie sceny { obronił, gol }; glos: do kiedy woła nazwę (zaczyna przy klaśnięciu)
local BRAMKARZ = {
	twierdza = { Obrona = 43.6, Gol = 60.6, glos = 3.88 }, fala = { Obrona = 77.6, Gol = 94.6, glos = 3.92 },
	tytan = { Obrona = 43.6, Gol = 60.6 }, zwykla = { Obrona = 43.6, Gol = 43.6 }, -- pożyczone uderzenia i plansze, bez okrzyku
}
for _, o in { "paszcza", "dziura", "lawina", "ronin", "wrota", "dynia", "dzwon" } do BRAMKARZ[o] = BRAMKARZ.tytan end
local PELNE = { smok = { "twierdza", 1.34, 2.36 }, zycia = { "fala", 1.18, 2.38 } } -- pary nagrane razem i okrzyk strzelca w tym nagraniu
local KL, U1, KON, ZDERZENIE, PEK, KR, U2, LAP = 2.45, 3.10, 5.00, 6.12, 10.35, 10.92, 11.32, 11.70 -- chwile sceny (Czas.luau), takie same w nagraniu

---------------------------------------------------------------- plan
-- kawałek: gra od chwili `od` do `do_` (czas gry), w pliku nr `plik` zaczyna się w `z`; kawałki z KOTKI mają też głośność `sila` oraz `wej` i `wyj`: narastanie i ściszenie po `do_`
-- `sily`: lista { chwila, ile razy głośniej }, po kolei: od tej chwili kawałek gra tyle razy głośniej albo ciszej
-- stuk: w chwili `g` wbudowany dźwięk `co` (patrz PULE)
-- zrodlo pierwszego nagrania: "tory" (domyślnie), "kotki" albo "wbudowane"; drugie, trzecie, czwarte, piate: czy jest to nagranie
-- CISZE: najrzadsze strzały mają chwile, w których milknie wszystko, także tor bramkarza i trybuny, żeby następne uderzenie spadło z ciszy. W czasie sceny, dla wyniku: { od, do, ile zostaje z bramkarza, (można pominąć) do kiedy tyle z niego zostaje }; w ciszy strzału, który zwalnia siłowanie, przeskakuje też tor bramkarza (PRZESKOK)
local CISZE = {
	lew = { Gol = { { 11.02, 11.32, 0.12 } } }, -- przed wybuchem gwiazdy
	ksiezyc = { Gol = { { 11.38, 11.68, 0.12 } } }, -- przed upadkiem księżyca
	otchlan = { Gol = { { 10.58, 10.90, 0.12 } } }, -- przed klapnięciem ogona
	skrzydla = { Obrona = { { 0, 2.40, 0.06 }, { 8.10, 9.46, 0.05 } }, Gol = { { 0, 2.40, 0.06 }, { 8.10, 9.46, 0.05 }, { 10.70, 10.90, 0.10 } } }, -- jedno machnięcie motylka, potem drugie i klaśnięcie
	lotos = { Obrona = { { 0, 3.20, 0.08 }, { 3.20, 4.90, 0.60 }, { 10.96, 12.75, 0.60 } }, Gol = { { 0, 3.20, 0.08 }, { 3.20, 4.90, 0.60 }, { 10.62, 11.66, 0.04 } } }, -- cisza jest częścią dźwięku
	bracia = { Obrona = { { 0, 2.96, 0.10 }, { 2.96, 4.02, 0, 4.84 } }, Gol = { { 0, 2.96, 0.10 }, { 2.96, 4.02, 0, 4.84 } } }, -- szary świat milknie aż do kopnięcia: słychać tylko nitkę i braci. Drugi okrzyk, „THREAD!!”, pada tam, gdzie bramkarze mają swój, więc ich okrzyk rusza później (GLOS_PO)
	mlot = { Obrona = { { 0, 3.06, 0.08 }, { 4.76, 4.98, 0.15 }, { 7.95, 8.72, 0.30 }, { 10.62, 10.90, 0.04 } }, Gol = { { 0, 3.06, 0.08 }, { 4.76, 4.98, 0.15 }, { 7.95, 8.72, 0.30 }, { 10.62, 10.90, 0.04 } } }, -- kling „MAGMA” KLANG „HAMMER!!”, zamach olbrzyma, głuche „klop”, cień młota
	ufo = { Obrona = { { 0, 3.06, 0.08 }, { 7.80, 9.30, 0.05 }, { 10.50, 10.92, 0.10 } }, Gol = { { 0, 3.06, 0.08 }, { 7.80, 9.30, 0.05 }, { 10.50, 10.92, 0.10 } } }, -- „UFO INVASION!!”; bez prądu: puk … BONK; potem wydęte policzki i „plop”
	rozdymka = { Obrona = { { 0, 3.06, 0.08 }, { 7.90, 9.74, 0.10 }, { 10.64, 10.90, 0.08 } }, Gol = { { 0, 3.06, 0.08 }, { 7.90, 9.74, 0.10 }, { 10.64, 10.90, 0.08 } } }, -- „PUFFERFISH PANIC!!”; z ryby ucieka powietrze, a kotek dmucha w rurkę; cisza i „hik!”
	planety = { Obrona = { { 0, 3.06, 0.08 }, { 8.30, 8.94, 0.08 }, { 10.50, 10.92, 0.04 } }, Gol = { { 0, 3.06, 0.08 }, { 8.30, 8.94, 0.08 }, { 10.50, 10.92, 0.04 } } }, -- „SATURN SLINGSHOT!!”; rząd planet prawie się rozsypał; cztery buzie patrzą na widza
	midas = { Gol = { { 11.70, 12.47, 0.12 } } }, -- bramkarz stoi zamieniony w złoty posąg, więc nic nie mówi, a trybuny wstrzymują oddech: wybuchają razem z pstryknięciem
}
-- Strzelec krzyczy drugi raz w środku okrzyku bramkarza: ten w swoim torze milczy (CISZE), a jego okrzyk rusza w tej chwili sceny, cały i osobno (kawałki gl_… z piątego nagrania). Czyta to też gra.py.
local GLOS_PO = { bracia = 4.09 }
-- Po golu najrzadsze strzały trwają dłużej (FINAL w StylAtaku.luau), a tor bramkarza jest nagrany bez tego. Dlatego jego końcówka (wiadro, głowa tytana) rusza osobno, o tyle później.
local DOGRYWKA, DOGRYWKA_NAGR = 12.85, 7.752 -- chwila sceny i gdzie leży w nagranym torze; pilnuje tego test_gry.py
-- Strzał, który zwalnia kawałek siłowania (WOLNO w StylAtaku.luau), ma tor w swoim tempie, ale tor bramkarza jest nagrany w zwykłym. Dlatego milknie on w ciszy strzału (CISZE), a dalszy ciąg rusza później:
-- o tyle, o ile spóźnia się PRZESKOK, czyli chwila, w której scena idzie już znowu zwykłym tempem.
-- Strzał może zwolnić dwa razy: w środku siłowania i jeszcze raz tuż przed końcem (UFO Invasion). Między nimi pęka plansza (PEKA), a jej trzask jest w torze bramkarza, więc wtedy tor przeskakuje dwa razy, za każdym razem w innej ciszy.
local PEKA, PEKA_NAGR = 10.35, 5.632 -- chwila sceny i gdzie leży w nagranym torze; pilnuje tego test_gry.py
local PRZESKOK, PRZESKOK_NAGR = 10.92, 6.169 -- tak samo
local BEZ_CISZY = { { 8.30, 9.35 }, { 10.62, 10.90 } } -- (scena) tu przeskakuje przed pęknięciem planszy i po nim, gdy taki strzał nie ma swojej ciszy
-- Skill, którego nagrania jeszcze nie ma: gra podobny, dopiero od kopnięcia (bramkarz od uderzenia), więc bez cudzego okrzyku
local ZAMIAST = {
	karty = "dzwiek", lustro = "pryzmat", szachy = "rydwan", poludnie = "zycia", duchy = "cien", smoki = "smok", sen = "geneza", final = "smok",
	dynia = "paszcza", dzwon = "wrota", midas = "rydwan", bracia = "klebek",
	mlot = "mech", ufo = "pixel", rozdymka = "klebek", planety = "ksiezyc",
}
D.ZAMIAST, D.GLOS_PO = ZAMIAST, GLOS_PO
local kotki
function D.plan(atak, obrona, gol, tempo, zrodlo, drugie, trzecie, czwarte, piate)
	zrodlo = zrodlo or "tory"
	local kawalki, stuki, cisza = {}, {}, nil
	local gra = tempo.gra
	local wynik = if gol then "_Gol" else "_Obrona"
	local function stuk(g, co, sila, szybkosc, od, dl)
		table.insert(stuki, { g = g, co = co, sila = sila, szybkosc = szybkosc or 1, od = od or 0, dl = dl })
	end
	local function jest(nazwa) -- → miejsce i numer nagrania; najpierw najnowsze, bo mają nowsze wersje
		if piate and TORY5[nazwa] then return TORY5[nazwa], 5 end
		if czwarte and TORY4[nazwa] then return TORY4[nazwa], 4 end
		if zrodlo == "tory" and TORY[nazwa] then return TORY[nazwa], 1 end
		if drugie and TORY2[nazwa] then return TORY2[nazwa], 2 end
		if trzecie and TORY3[nazwa] then return TORY3[nazwa], 3 end
		return nil, 0
	end
	local function tor(nazwa, od)
		local t, plik = jest(nazwa)
		if t then table.insert(kawalki, { od = od, do_ = math.min(od + t[2], tempo.KONIEC), z = t[1], nazwa = nazwa, plik = plik }) end
		return t ~= nil
	end
	local function podobny(kto, od, do_) -- kawałek toru podobnego skilla, od chwili `od`
		local nazwa = (ZAMIAST[kto] or "") .. wynik
		local t, plik = jest(nazwa)
		if t then table.insert(kawalki, { od = od, do_ = math.min(do_, t[2], tempo.KONIEC), z = t[1] + od, nazwa = nazwa, plik = plik, wej = 0.03, wyj = 0.12 }) end
		return t ~= nil
	end
	local function kopniecie(g)
		stuk(g, "kop", 7, 1.15)
		stuk(g, "huk", 0.34, 2.3, 0.04, 0.16)
	end
	local function siatka(g)
		stuk(g, "woda", 0.55, 2.4, 0.08, 0.30) -- krótki szum sznurka, nie plusk
		stuk(g + 0.02, "kop", 5, 0.75)
	end
	local function rekawice(g) -- piłka w rękawicach
		stuk(g, "kop", 9, 1.5)
		stuk(g, "huk", 0.45, 2.8, 0.04, 0.12)
	end
	local function dzwonki(g, wesolo)
		for i, w in if wesolo then { 1, 1.26, 1.5, 2 } else { 1, 0.84, 0.67 } do stuk(g + 0.085 * (i - 1), "ton", 0.42, w) end
	end
	local function kroki(g) for i, x in { 0.96, 0.72, 0.48, 0.24 } do if g > x then stuk(g - x, "krok", 1.8 + 0.5 * i, 1.1, 0.6 * (i - 1), 0.12) end end end

	-- kawałek nagrania KOTKI od `r1` do `r2`, w którym chwila `r` wypada dokładnie w chwili gry `g`
	local function gram(p, g, r, r1, r2, o)
		o = o or {}
		local od, do_, wyj = g + r1 - r, g + r2 - r, o.wyj or 0.10
		if do_ + wyj > tempo.KONIEC - 0.05 then
			wyj = 0.40
			do_ = tempo.KONIEC - 0.05 - wyj
		end
		if od < 0 then od, r1 = 0, r1 - od end
		if do_ - od > 0.05 then table.insert(kawalki, { od = od, do_ = do_, z = p + r1, sila = o.sila or 1, wej = o.wej or 0.05, wyj = wyj }) end
	end
	local function miau(nazwa, g)
		if zrodlo ~= "kotki" then tor(nazwa, g) elseif nazwa == "miau" then gram(9.4, g + 0.2, 6.10, 6.10, 7.00, { sila = 1.5 }) else gram(43.6, g + 0.15, 12.99, 12.99, 13.60) end
	end

	if tempo.SZYBKO then -- zwykły strzał kontra zwykły bramkarz: krótka scena, same dźwięki wbudowane i miauknięcie
		local kop, reka = tempo.LOT[1], tempo.LOT[2]
		kroki(kop)
		kopniecie(kop)
		stuk(kop + 0.03, "swist", 7, 1.9, 0.5, reka - kop - 0.1)
		stuk(reka - 0.42, "skok", 3.5, 0.9) -- bramkarz się wybija
		if gol then siatka(tempo.BRAMKA) else rekawice(reka) end
		dzwonki(tempo.NAPIS, gol)
		miau(if gol then "miau" else "miau_br", tempo.NAPIS + 0.30)
		stuk(reka + 0.62, "kop", 5, 0.7) -- spada na trawę
		return kawalki, stuki
	end

	local maS, maB = jest(atak .. wynik) ~= nil, jest(obrona .. wynik) ~= nil
	if zrodlo == "kotki" and not maS and not maB then
		kotki(atak, obrona, gol, tempo, gram, stuk, kroki, kopniecie, siatka, rekawice, dzwonki, miau)
		return kawalki, stuki
	end
	local kop, reka = tempo.LOT[1], tempo.LOT[2]
	local ciche = CISZE[atak] and CISZE[atak][if gol then "Gol" else "Obrona"]
	local poslizg = gra(PRZESKOK) - PRZESKOK_NAGR -- o tyle później niż w nagraniu dzieje się wszystko po zwolnionym kawałku
	if poslizg < 0.03 then poslizg = 0 end
	local przedPeka = gra(PEKA) - PEKA_NAGR -- z tego tyle już przy pęknięciu planszy; reszta przybywa po nim
	if przedPeka < 0.03 then przedPeka = 0 elseif poslizg - przedPeka < 0.03 then przedPeka = poslizg end
	local function przeskocz() -- ostatni kawałek jest nagrany w zwykłym tempie: rusza w ciszy strzału o tyle później, o ile spóźnia się scena
		for nr, razem in { przedPeka, poslizg } do
			local ile = razem - (if nr == 2 then przedPeka else 0)
			if ile == 0 then continue end
			local k, c = kawalki[#kawalki], BEZ_CISZY[nr]
			for _, x in ciche or {} do if x[1] >= (if nr == 1 then 7.5 else PEKA) and x[2] <= (if nr == 1 then PEKA else PRZESKOK) then c = x end end
			local od = math.max(gra(c[2]) - 0.15, gra(7.5) + razem) -- przed końcem ciszy, ale nie od miejsca, w którym dopiero zderzają się plansze
			table.insert(kawalki, { od = od, do_ = math.min(k.do_ + ile, tempo.KONIEC), z = k.z - k.od + od - ile, nazwa = k.nazwa, plik = k.plik, wej = 0.05, wyj = k.wyj })
			k.do_, k.wyj = gra(c[1]) + (if nr == 1 then 0.10 else 0.05), 0.10 -- ta druga cisza jest krótka: odtwarzacz musi zdążyć się zwolnić, zanim ruszy następny kawałek
			if nr == 1 then k.do_ = math.min(k.do_, PEKA_NAGR - 0.20) end -- dalej w nagraniu pęka już plansza
		end
	end
	local zaB = not tor(obrona .. wynik, 0) and podobny(obrona, reka - 0.06, tempo.KONIEC)
	if maB or zaB then przeskocz() end
	local dlugi = gol and gra(DOGRYWKA) > DOGRYWKA_NAGR + poslizg + 0.03
	if (maB or zaB) and dlugi then
		local k, w = kawalki[#kawalki], gra(DOGRYWKA) - 0.10
		local ile = k.do_ - poslizg - DOGRYWKA_NAGR + 0.10
		table.insert(kawalki, { od = w, do_ = math.min(w + ile, tempo.KONIEC), z = k.z - k.od + poslizg + DOGRYWKA_NAGR - 0.10, nazwa = k.nazwa, plik = k.plik, wej = 0.05 })
		k.do_, k.wyj = DOGRYWKA_NAGR + poslizg - 0.20, 0.08
	end
	local bram = #kawalki
	tor(atak .. wynik, 0)
	if ciche and maS then
		cisza = {}
		local koniec, silaB = 0, {}
		for _, c in ciche do
			koniec = gra(c[2])
			table.insert(cisza, { gra(c[1]), koniec })
			table.insert(silaB, { gra(c[1]), c[3] })
			table.insert(silaB, { (if c[4] then gra(c[4]) else koniec) - 0.05, if gol and c[1] > 10 then 0.75 else 1 }) -- po wielkiej chwili bramkarz zostaje trochę w tle
		end
		if gol then kawalki[#kawalki].sily = { { koniec - 0.12, 1.25 } } end
		for i = 1, bram do kawalki[i].sily = silaB end
		if GLOS_PO[atak] and tor("gl_" .. obrona, gra(GLOS_PO[atak])) and gol then kawalki[#kawalki].sily = { { 0, 1.15 } } end -- po golu strzelec gra głośniej, więc bramkarz też; zwykły nic nie woła i takiego kawałka nie ma
	end
	if not maS then -- strzelec bez własnego toru
		local zaS = podobny(atak, kop - 0.05, if dlugi then tempo.BRAMKA - poslizg + 0.30 else tempo.KONIEC) -- finał dłuższy niż w tamtym torze: dalej grają wbudowane
		if zaS then przeskocz() end
		kroki(kop)
		if not zaS then
			kopniecie(kop)
			stuk(kop + 0.03, "swist", 7, 1.7, 0.5, reka - kop - 0.1)
		end
		if gol then
			if not zaS then siatka(tempo.BRAMKA) end
			if dlugi or not zaS then miau("miau", tempo.NAPIS + 0.25) end
		end
	end
	if not maB then -- obrona bez własnego toru: uderzenie, pęknięcie planszy, wynik
		stuk(gra(KL), "kop", 7, 1.35)
		if not zaB then
			rekawice(reka)
			stuk(gra(PEK), "huk", 0.6, 1.3, 0.04, 0.5)
			if not gol then
				rekawice(tempo.BRAMKA)
			end
		end
	end
	if not (maB or zaB) or (gol and not maS) then dzwonki(tempo.NAPIS, gol) end
	return kawalki, stuki, cisza
end

-- skille z nagrania KOTKI: scena w grze biegnie nierówno (Tempo), więc każdy kawałek jest przypięty jedną chwilą sceny
function kotki(atak, obrona, gol, tempo, gram, stuk, kroki, kopniecie, siatka, rekawice, dzwonki, miau)
	local gra = tempo.gra
	local s, b = STRZELEC[atak], BRAMKARZ[obrona]
	local p, pelne = b[if gol then "Gol" else "Obrona"], PELNE[atak]
	local razem = pelne ~= nil and pelne[1] == obrona
	local kop, reka, gZD, gPEK = gra(U1), gra(KON), gra(ZDERZENIE), gra(PEK)
	if razem then
		gram(p, 0.02, pelne[2], pelne[2], pelne[3])
		gram(p, kop, U1, KL - 0.03, U1 + gZD - 0.05 - kop) -- klaśnięcie, okrzyk bramkarza, kopnięcie, lot i uderzenie jednym ciągiem
	else
		if s and s.nazwa then gram(s.p, 0.02, s.nazwa[1], s.nazwa[1], s.nazwa[2]) else kroki(kop) end
		if s and s.wstep then gram(s.p, 0.02, s.wstep[1], s.wstep[1], s.wstep[2]) end
		if b.glos then -- samo kopnięcie wycięte, bo w nagraniu należy do innego strzelca
			gram(p, kop, U1, KL - 0.03, U1 - 0.05, { wyj = 0.05 })
			gram(p, kop, U1, U1 + 0.15, b.glos, { wej = 0.04, wyj = 0.15 })
		else
			stuk(gra(KL), "kop", 7, 1.35)
			stuk(gra(KL), "huk", 0.22, 3, 0.04, 0.10)
		end
		if s then
			gram(s.p, kop, s.kop, s.kop - 0.35, s.kop + 1.02, { sila = if b.glos then 0.8 else 1, wej = 0.15, wyj = 0.15 })
			gram(s.p, reka, s.gol - 0.02, s.lot, s.gol - 0.06, { sila = s.swist or 0.9, wej = 0.15, wyj = 0.06 })
		else
			kopniecie(kop)
			stuk(kop + 0.03, "swist", 7, 1.7, 0.5, reka - kop - 0.1)
		end
		gram(p, reka, KON, KON - 0.04, KON + gZD - 0.05 - reka, { wej = 0.03 })
		if atak == "zycia" then rekawice(reka) end -- lot ducha zagłusza uderzenie
	end
	local zryw = gPEK - 0.56 -- zderzenie, potem od razu ostatni zryw i pęknięcie (środek nagrania to samo tykanie)
	gram(p, gZD, ZDERZENIE, ZDERZENIE - 0.05, ZDERZENIE + zryw - gZD, { wyj = 0.15 })
	gram(p, gPEK, PEK, PEK - 0.56, PEK + gra(if gol then KR else LAP - 0.75) - 0.05 - gPEK)
	if gol then
		if obrona ~= "zwykla" then gram(p, gra(U2), U2, KR - 0.05, if razem then 99 else U2 - 0.04) else stuk(gra(KR), "kop", 8, 0.8) end
		if s and not razem then
			gram(s.p, gra(U2), s.gol, s.gol - 0.04, s.gol + 2.6, { wej = 0.03 })
		elseif not s then
			miau("miau", tempo.NAPIS + 0.25)
		end
		siatka(gra(U2))
		dzwonki(tempo.NAPIS, true)
	elseif obrona == "zwykla" then
		stuk(gra(LAP) - 0.62, "skok", 4, 0.9) -- piłka odbita w górę, bramkarz skacze po nią
		stuk(gra(LAP) - 0.58, "swist", 9, 2.2, 0.5, 0.5)
		gram(p, gra(LAP), LAP, LAP - 0.04, LAP + 0.65, { wej = 0.03, wyj = 0.25 }) -- piłka w rękawicach i napis, bez deszczu monet
		gram(p, gra(LAP), LAP, LAP + 1.29, LAP + 1.90) -- zadowolony bramkarz
	else
		gram(p, gra(LAP), LAP, LAP - 0.75, 99)
		if obrona == "fala" then rekawice(gra(LAP)) end -- chlust zagłusza złapanie piłki
	end
end

---------------------------------------------------------------- odtwarzacze
local wyjscie = Instance.new("AudioDeviceOutput")
wyjscie.Name, wyjscie.Parent = "WyjscieGry", SoundService
local ogranicznik, przewod = Instance.new("AudioLimiter"), Instance.new("Wire") -- kilka dźwięków naraz nie może przesterować telefonu
ogranicznik.Name, ogranicznik.Parent = "OgranicznikGry", SoundService
przewod.SourceInstance, przewod.TargetInstance, przewod.Parent = ogranicznik, wyjscie, ogranicznik
local function odtwarzacz(nazwa, numer, plik)
	local g, k = Instance.new("AudioPlayer"), Instance.new("Wire")
	g.Name, g.Asset, g.Volume = nazwa, numer, 0
	k.SourceInstance, k.TargetInstance = g, ogranicznik
	g.Parent, k.Parent = SoundService, g
	return { a = g, bilet = 0, plik = plik }
end
local zrodlo = if NAGRANIE ~= "" then "tory" else "kotki"
local glosy, drugie, trzecie, czwarte, piate = {}, {}, {}, {}, {} -- tory: dwa tory pary i dwa wolne do przejęcia; kotki: kawałki na zmianę; nowsze: następne skille, krótkie dźwięki i pętle trybun (drugie)
for i = 1, 5 do glosy[i] = odtwarzacz("Pojedynek" .. i, if zrodlo == "tory" then NAGRANIE else KOTKI, 1) end
if NAGRANIE2 ~= "" then
	for i = 1, 8 do
		drugie[i] = odtwarzacz("Drugie" .. i, NAGRANIE2, 2)
		table.insert(glosy, drugie[i])
	end
end
if NAGRANIE3 ~= "" then
	for i = 1, 6 do
		trzecie[i] = odtwarzacz("Trzecie" .. i, NAGRANIE3, 3)
		table.insert(glosy, trzecie[i])
	end
end
if NAGRANIE4 ~= "" then
	for i = 1, 6 do
		czwarte[i] = odtwarzacz("Czwarte" .. i, NAGRANIE4, 4)
		table.insert(glosy, czwarte[i])
	end
end
if NAGRANIE5 ~= "" then
	for i = 1, 8 do -- więcej, bo w scenach bohaterów i króla krótkie dźwięki szybko idą jeden po drugim
		piate[i] = odtwarzacz("Piate" .. i, NAGRANIE5, 5)
		table.insert(glosy, piate[i])
	end
end
local function maDrugie() return drugie[1] ~= nil and drugie[1].a.IsReady end
local function maTrzecie() return trzecie[1] ~= nil and trzecie[1].a.IsReady end
local function maCzwarte() return czwarte[1] ~= nil and czwarte[1].a.IsReady end
local function maPiate() return piate[1] ~= nil and piate[1].a.IsReady end
if zrodlo == "tory" then
	task.delay(20, function() -- nagranie się nie wczytało (np. czeka na moderację): poprzednie
		if glosy[1].a.IsReady then return end
		zrodlo = "kotki"
		for i = 1, 5 do glosy[i].a.Asset = KOTKI end
	end)
end
local PULE = { -- wbudowane: nazwa → plik i ile naraz
	kop = { "action_jump_land.mp3", 3 }, krok = { "action_footsteps_plastic.mp3", 3 }, skok = { "action_jump.mp3", 2 }, ton = { "volume_slider.ogg", 6 },
	swist = { "action_falling.ogg", 1 }, huk = { "impact_explosion_03.mp3", 2 }, woda = { "impact_water.mp3", 1 },
}
for nazwa, d in PULE do
	local p = { nr = 0 }
	for i = 1, d[2] do p[i] = odtwarzacz(nazwa .. i, "rbxasset://sounds/" .. d[1]) end
	PULE[nazwa] = p
end
local function glosnosc(o, cel, czas, za) -- płynnie, żeby nic nie trzasnęło
	if o.zmiana then o.zmiana:Cancel() end
	o.zmiana = TweenService:Create(o.a, TweenInfo.new(czas, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, za or 0), { Volume = cel })
	o.zmiana:Play()
end
local function wycisz(o, czas) -- krótkie ściszenie zamiast ucięcia
	o.bilet += 1
	local moj = o.bilet
	o.ma, o.krotki, o.petla = nil, nil, nil
	glosnosc(o, 0, czas)
	task.delay(czas + 0.03, function() if o.bilet == moj then o.a:Stop() end end)
end
local function zagraj(co, sila, szybkosc, od, dl, za) -- za: za ile sekund ma zabrzmieć (planowane w zegarze miksera, niezależnie od klatek)
	local p = PULE[co]
	p.nr = p.nr % #p + 1
	local o = p[p.nr]
	if not o.a.IsReady then return end
	o.bilet += 1
	local moj = o.bilet
	if o.zmiana then o.zmiana:Cancel() end
	o.a.Volume, o.a.PlaybackSpeed, o.a.TimePosition = sila, szybkosc or 1, od or 0
	if za then o.a:Play(SoundService:GetMixerTime() + za) else o.a:Play() end
	if dl then task.delay(dl + (za or 0), function() if o.bilet == moj then wycisz(o, 0.08) end end) end
end
local function wolny(plik) -- odtwarzacz tego nagrania, który nic nie robi; najchętniej taki, który już nie wybrzmiewa
	local o
	for _, x in glosy do
		if x.plik == plik and not x.ma and not x.krotki and not x.petla and x.a.IsReady and (not o or (o.a.IsPlaying and not x.a.IsPlaying)) then o = x end
	end
	return o
end
-- krótki dźwięk z drugiego albo nowszego nagrania; false: nie ma go, trzeba zagrać zastępczy. sila 1 = tak głośno jak najmocniejsze uderzenia w pojedynku
local function krotki(nazwa, sila, szybkosc, za)
	local t = TORY2[nazwa] or TORY3[nazwa] or TORY4[nazwa] or TORY5[nazwa]
	local o = if t then wolny(if TORY2[nazwa] then 2 elseif TORY3[nazwa] then 3 elseif TORY4[nazwa] then 4 else 5) else nil
	if not o then return false end
	szybkosc, za = szybkosc or 1, za or 0
	o.bilet += 1
	local moj = o.bilet
	if o.zmiana then o.zmiana:Cancel() end
	o.krotki = nazwa
	o.a:Stop()
	o.a.Volume, o.a.PlaybackSpeed, o.a.TimePosition = sila, szybkosc, t[1]
	if za > 0 then o.a:Play(SoundService:GetMixerTime() + za) else o.a:Play() end
	task.delay(za + t[2] / szybkosc + math.min(0.12, 0.25 / szybkosc), function() if o.bilet == moj then wycisz(o, 0.05) end end) -- 0,4 s dalej w pliku zaczyna się następny
	return true
end
local function przycisz(czas, tylko, za) -- wszystko, co jeszcze wybrzmiewa z kapsuły, notatnika i trybun (albo tylko nazwy zaczynające się od `tylko`); za: za ile sekund zacząć
	local lista = {}
	for _, zestaw in { drugie, trzecie, czwarte, piate } do for _, o in zestaw do if o.krotki and (not tylko or o.krotki:sub(1, #tylko) == tylko) then table.insert(lista, { o, o.bilet }) end end end
	if not tylko then
		for _, nazwa in { "ton", "huk", "swist" } do for _, o in ipairs(PULE[nazwa]) do if o.a.IsPlaying then table.insert(lista, { o, o.bilet }) end end end
	end
	local function teraz() for _, x in lista do if x[1].bilet == x[2] then wycisz(x[1], czas) end end end -- kto w tym czasie zaczął grać co innego, temu nie przeszkadzamy
	if za and za > 0.02 then task.delay(za, teraz) else teraz() end
end

---------------------------------------------------------------- granie
local kawalki, stuki, teraz, ruch, stoi, przejecie = nil, nil, 0, 0, false, 0
local cisza = nil -- lista { od, do } w czasie gry: wtedy trybuny milczą (CISZE)
local cichoDo = 0 -- do tej chwili (os.clock) trybuny milczą: mrok przed MYTHIC
local rozruch = 0.16 -- tyle przed czasem trzeba zaplanować start, żeby odtwarzacz ruszył punktualnie; na wolnym telefonie rośnie samo
local LUZ = 0.12 -- o tyle dźwięk może się rozejść ze sceną, zanim przejmie go drugi odtwarzacz
local function ruszaj(k, g, za) -- wolny odtwarzacz staje tam, gdzie tor będzie za `za` sekund, i startuje po cichu
	local o = wolny(k.plik or 1)
	if not o then return nil end
	o.bilet += 1
	if o.zmiana then o.zmiana:Cancel() end
	o.ma, o.start, o.odch, o.zmierzone, o.skad = k, os.clock(), 0, false, k.z + g - k.od + za
	o.a:Stop()
	o.a.Volume, o.a.PlaybackSpeed, o.a.TimePosition = 0, 1, o.skad
	o.a:Play(SoundService:GetMixerTime() + za)
	return o
end
local function cichoTeraz(g) -- → nil albo koniec ciszy, która właśnie trwa
	for _, c in if kawalki and cisza then cisza else {} do if g >= c[1] and g < c[2] then return c[2] end end
	return nil
end
local function silaTeraz(k, g) -- głośność kawałka w chwili g
	local m = 1
	for _, x in k.sily or {} do if g >= x[1] then m = x[2] end end
	return (k.sila or SILA) * m
end
function D.przygotuj(atak, obrona, gol, tempo, za) -- za: za ile sekund ruszy scena; podane z góry daje wolnemu telefonowi czas na start odtwarzaczy
	D.cisza()
	kawalki, stuki, cisza = D.plan(atak, obrona, gol, tempo, if glosy[1].a.IsReady then zrodlo else "wbudowane", maDrugie(), maTrzecie(), maCzwarte(), maPiate())
	teraz, ruch, stoi, przejecie = -0.001, os.clock(), false, 0
	if not za or za < 0.05 then return end
	for _, k in kawalki do
		if k.od > 0.05 then continue end
		k.o = ruszaj(k, k.od - za, za)
		if k.o then k.o.luz, k.o.a.Volume = LUZ, silaTeraz(k, 0) end
	end
end
function D.graj(g)
	if not kawalki then return end
	local zegar = os.clock()
	if g == teraz then -- scena czeka na serwer: nagranie też
		if zegar - ruch > 0.12 and not stoi then
			stoi = true
			for _, o in glosy do if o.ma then wycisz(o, 0.08) end end
			for _, k in kawalki do k.o, k.nowy = nil, nil end
		end
		return
	end
	local wraca = stoi
	stoi = false
	for _, z in stuki do
		if not z.bylo and g >= z.g - rozruch then
			z.bylo = true
			if g - z.g < 0.3 then zagraj(z.co, z.sila, z.szybkosc, z.od, z.dl, math.max(0, z.g - g)) end
		end
	end
	teraz, ruch = g, zegar
	local rozjazd = false
	for _, k in kawalki do
		if g < k.od - rozruch then continue end
		if g >= k.do_ then -- koniec kawałka. Tor też trzeba zatrzymać: w pliku 0,4 s dalej zaczyna się następny (po obronionym Inkborn Dragon było słychać okrzyk „Zero Hour”)
			for _, x in { k.o or false, k.nowy or false } do if x then wycisz(x, k.wyj or 0.12) end end
			k.o, k.nowy = nil, nil
			continue
		end
		if g > k.do_ - 0.1 then continue end
		local sila = silaTeraz(k, g)
		if not k.o then
			-- po czekaniu na serwer lepiej zagrać o 0,1 s za późno niż zgubić początek uderzenia, więc bez wyprzedzenia
			k.o = ruszaj(k, g, if wraca then 0 else rozruch)
			if k.o then
				k.o.luz = if wraca then 0.25 else LUZ
				if g < k.od + 0.1 and not k.wej then k.o.a.Volume = sila -- tor zaczyna się ciszą
				else glosnosc(k.o, sila, k.wej or 0.05, if wraca then 0.04 else rozruch) end
			end
			k.gra = sila
			continue
		end
		if sila ~= (k.gra or k.sila or SILA) then
			k.gra = sila
			glosnosc(k.o, sila, 0.08)
		end
		local o, od = k.nowy or k.o, k.z + g - k.od
		if k.nowy and (k.nowy.a.TimePosition > k.nowy.skad + 0.01 or not k.o.a.IsPlaying) then -- nowy już gra: przejmuje w 0,06 s
			glosnosc(k.nowy, sila, 0.06)
			wycisz(k.o, 0.06)
			k.o, k.nowy = k.nowy, nil
		elseif zegar - o.start > rozruch + 0.1 then
			local d = o.a.TimePosition - od
			o.odch = if o.zmierzone then o.odch + (d - o.odch) * 0.12 else d
			o.zmierzone = true
			if not k.nowy and (math.abs(o.odch) > o.luz or not o.a.IsPlaying) and zegar - o.start > 0.6 then rozjazd = true end
		end
	end
	if rozjazd and zegar - przejecie > 1.2 then
		przejecie = zegar
		for _, k in kawalki do
			if k.o and not k.nowy then
				if k.o.odch < -0.05 and k.o.odch > -0.4 then rozruch = math.clamp(rozruch - k.o.odch, 0.16, 0.45) end -- ten telefon startuje wolniej
				k.nowy = ruszaj(k, g, rozruch)
				if k.nowy then k.nowy.luz = LUZ end
			end
		end
	end
end
function D.cisza()
	if kawalki then for _, k in kawalki do k.o, k.nowy = nil, nil end end
	kawalki, stuki = nil, nil
	for _, o in glosy do if o.ma then wycisz(o, 0.3) end end -- koniec toru wybrzmiewa, nie urywa się; dłużej nie można, bo 0,4 s za nim leży w pliku następny
	if PULE.swist[1].a.IsPlaying then wycisz(PULE.swist[1], 0.05) end
end

---------------------------------------------------------------- boisko
function D.poziom(i) -- nowy poziom mocy: ten sam dźwięk coraz wyżej
	zagraj("ton", 0.8, 0.8 + 0.3 * i)
end
local noga = 0
function D.dotyk(sila) -- łapa trąca piłkę: jeden z czterech kroków w nagraniu, trochę inna wysokość
	noga = noga % 4 + 1
	zagraj("krok", 0.9 * sila, 0.85 + 0.2 * math.random(), 0.6 * (noga - 1), 0.12)
end
function D.kop(sila) -- mocne kopnięcie: trening, wykop obrońcy
	zagraj("kop", 6 * sila, 1.15 + 0.2 * math.random())
	zagraj("huk", 0.25 * sila, 2.4, 0.04, 0.14)
end
-- próba przy bramce: "kolo" (pojawia się), "traf" (z każdym kolejnym trafieniem z rzędu wyżej), "zlote" (podwójne kopnięcie), "pudlo"
local STOPNIE = { 0, 2, 4, 7, 9 } -- półtony, które w każdej kolejności brzmią zgodnie
function D.proba(co, seria)
	if co == "traf" or co == "lapka" then -- lapka: środek pola, więc na końcu jeszcze trzy dzwonki wyżej
		local n = math.clamp(seria or 1, 1, 9) - 1
		local w = 2 ^ ((STOPNIE[n % 5 + 1] + 12 * (n // 5)) / 12)
		zagraj("kop", 5, 1.7)
		for i, x in { 1, 1.26, 1.5, 2 } do zagraj("ton", 0.34 + 0.06 * i, w * x, 0, nil, 0.055 * (i - 1)) end
		if co == "lapka" then for i, x in { 3, 4, 6 } do zagraj("ton", 0.22, x, 0, nil, 0.20 + 0.06 * i) end end
	elseif co == "kolo" then
		zagraj("ton", 0.24, 1, 0, 0.1)
		zagraj("ton", 0.24, 1.5, 0, 0.12, 0.09)
	elseif co == "zlote" then
		zagraj("ton", 0.13, 2.24, 0, 0.12)
	else
		zagraj("krok", 1.1, 0.7, 0, 0.12)
	end
end

---------------------------------------------------------------- okna
local GAMA = { 1, 1.125, 1.26, 1.5, 1.68, 2 } -- pentatonika: dowolna kolejność brzmi zgodnie
local function nuty(sila, odstep, za, lista, ile)
	for i = 1, math.min(ile or #lista, #lista) do zagraj("ton", sila, lista[i], 0, nil, za + odstep * (i - 1)) end
end
function D.kup() -- zakup: brzdęk i dwie nuty w górę
	zagraj("krok", 1.6, 1.8, 0, 0.1)
	nuty(0.55, 0.08, 0, { 1.5, 2, 2.52 })
end
function D.komplet(i, ile) -- odkryta cała kraina (Interfejs/Komplet.luau): każdy kafelek o nutę wyżej, a za ostatnim (i > ile) fanfara
	if i <= ile then
		zagraj("ton", 0.40, GAMA[(i - 1) % #GAMA + 1])
		zagraj("kop", 2.4, 1.5, 0, 0.12)
	elseif not krotki("wynik5", 0.70) then
		nuty(0.5, 0.085, 0, { 1.335, 2, 2.67, 3.36, 4 })
	end
end
-- zwierzaki w plecaku (Interfejs/Pety.luau): "wybor" (nr 2: zaznaczony do sprzedaży), "wstaw", "zdejmij", "najlepsze", "polacz" (nr: ile par), "para" (nr: która z kolei), "zderzenie" i "laduje" (nr: szczebel 0–10), "sprzedaz" (nr: ile sztuk); głuchy koniec lotu kafelka jest po 0,2 s
function D.pety(co, nr)
	if co == "wybor" then
		zagraj("ton", 0.16, if nr == 2 then 2 else 1.5, 0, 0.06)
	elseif co == "wstaw" then
		zagraj("swist", 3, 1.6, 0.3, 0.2)
		zagraj("kop", 3, 1.3, 0, 0.12, 0.2)
		nuty(0.36, 0.06, 0.2, { 1.5, 2 })
	elseif co == "zdejmij" then
		zagraj("swist", 3, 1.3, 0.3, 0.2)
		nuty(0.28, 0.06, 0.2, { 1.26, 1 })
	elseif co == "polacz" then -- zwierzaki krążą do środka (Interfejs/Laczenie.luau): świst i coraz gęstsze nuty w górę; dźwięk zderzenia przychodzi osobno, bo czeka na odpowiedź serwera
		zagraj("swist", 3, 0.9, 0.3, 0.3)
		zagraj("swist", 4, 1.35, 0.3, 0.3, 0.34)
		for i, za in { 0.06, 0.20, 0.32, 0.42, 0.50, 0.57 } do zagraj("ton", 0.14 + 0.03 * i, 0.75 * GAMA[i], 0, 0.09, za) end
	elseif co == "para" then -- MERGE ALL: każda połączona para o nutę wyżej
		zagraj("kop", 2.6, 1.4, 0, 0.12)
		zagraj("ton", 0.34, GAMA[((nr or 1) - 1) % #GAMA + 1], 0, 0.2)
	elseif co == "zderzenie" then -- im wyższy szczebel, tym wyżej, dłużej i mocniej; na szczycie fanfara
		local s = math.clamp(nr or 1, 0, 10)
		local w = 2 ^ (s / 12)
		zagraj("kop", 5 + 0.3 * s, 0.95 - 0.02 * s, 0, 0.25)
		if s >= 5 then zagraj("huk", 0.3 + 0.03 * s, 1.5, 0.04, 0.5) end
		if s < 9 or not krotki("wynik5", 0.70, 1, 0.08) then nuty(0.6, 0.065, 0.09, { w, 1.26 * w, 1.5 * w, 2 * w, 2.52 * w, 3 * w }, 3 + s // 2) end
	elseif co == "laduje" then -- nowy siada na swoim kafelku
		zagraj("kop", 3, 1.3, 0, 0.12)
		nuty(0.34, 0.06, 0, { 1.5, 2 })
	elseif co == "najlepsze" then
		zagraj("swist", 4, 1.2, 0.3, 0.3)
		nuty(0.42, 0.05, 0.05, { 1, 1.26, 1.5, 2, 2.52 })
	else
		for i = 0, math.min(4, (nr or 1) - 1) do zagraj("krok", 1.2, 1.8 + 0.08 * i, 0, 0.08, 0.05 * i) end
		nuty(0.5, 0.06, 0.12, { 1.5, 2 })
	end
end
-- „TAP TAP TAP!!!”: "start" (okno się otwiera), "stuk" (u: 0–1 postęp, coraz wyżej), "moc" (dobite: krótki błysk), "slabo" (zabrakło: miękkie „ojej”)
function D.tap(co, u)
	if co == "moc" or co == "slabo" then przycisz(0.06, "tap_stuk") end
	if co == "stuk" then
		local n = math.floor(9 * math.clamp(u or 0, 0, 1) + 0.5)
		if krotki("tap_stuk", 0.45 + 0.25 * math.clamp(u or 0, 0, 1), 0.80 * GAMA[n % 5 + 1] * 2 ^ (n // 5)) then return end
		zagraj("ton", 0.30 + 0.16 * (u or 0), 0.75 * GAMA[n % 5 + 1] * 2 ^ (n // 5), 0, 0.12)
		zagraj("kop", 2.0 + 1.6 * (u or 0), 1.5 + 0.6 * (u or 0), 0, 0.14)
	elseif co == "start" then
		zagraj("kop", 4, 0.9)
		nuty(0.4, 0.07, 0, { 1, 1.5, 2 })
	elseif krotki("tap_" .. co, if co == "moc" then 0.90 else 0.60) then
		return
	elseif co == "moc" then
		zagraj("kop", 7, 0.8)
		zagraj("huk", 0.5, 1.5, 0.04, 0.5)
		nuty(0.6, 0.05, 0, { 1.5, 1.89, 2.25, 3 })
	else
		nuty(0.34, 0.14, 0, { 1.26, 1, 0.84 })
	end
end
local listekOd = 0
function D.koniczynka(i) -- mała koniczynka wpada w licznik: krótka nuta, z każdą kolejną wyżej (i od 1)
	local teraz2 = os.clock()
	if teraz2 - listekOd < 0.045 then return end -- dwie w tej samej chwili brzmią jak jedna
	listekOd = teraz2
	local n = math.clamp(i or 1, 1, 14) - 1
	zagraj("ton", 0.22, 1.1 * GAMA[n % 5 + 1] * 2 ^ (n // 5), 0, 0.07)
end

---------------------------------------------------------------- rzadkości 1–8: wspólny język kapsuły i notatnika
-- Awans to zawsze ta sama figura „da-da-DAA”, za każdym razem wyżej i mocniej (stopnie C, D, F, G). G zostawia pytanie: rozwiązuje je fanfara wyniku albo MYTHIC,
-- jedyne miejsce w grze z chórem, wielkim dzwonem i wybuchem gwiazdy naraz. Nagrania: swiat/strzaly_dzwiek/{pojedyncze,synteza}.py.
local STOPIEN = { [2] = 1.335, [3] = 1.498, [4] = 1.782, [5] = 2.0 } -- wysokość pierwszej nuty z wbudowanego dźwięku
local SILA_AWANSU = { [2] = 0.35, [3] = 0.45, [4] = 0.58, [5] = 0.78 }
local function awans(k, za, ile) -- ile: o ile ciszej (notatnik)
	if krotki("awans" .. k, SILA_AWANSU[k] * ile, 1, za) then return end
	local r, s = STOPIEN[k], (0.20 + 0.06 * k) * ile
	for i, m in { 1, 1.5, 2 } do zagraj("ton", s * (0.5 + 0.2 * i), r * m, 0, if i < 3 then 0.12 else nil, za + 0.075 * (i - 1)) end
	if k >= 4 then zagraj("ton", 0.6 * s, 0.5 * r, 0, nil, za + 0.15) end
	if k >= 4 then zagraj("huk", 0.07 * k * ile, 1.5 - 0.1 * k, 0.04, 0.5, za + 0.15) end
end
local iskry = 0 -- numer ostatniej zastępczej fanfary: jej iskry nie grają, gdy zaczęło się już coś następnego
local function legenda(za, m) -- szósta klasa; m: wysokość zastępczych dźwięków, gdy udają siódmą albo ósmą
	m = m or 1
	if m == 1 and krotki("mythic", 1.02, 1, za) then return end
	zagraj("kop", 5, 0.75 * m, 0, nil, za)
	zagraj("huk", 0.65, 0.55 * m, 0.04, 2.2, za)
	nuty(0.40, 0.012, za, { 0.667 * m, 1.335 * m, 2 * m, 2.67 * m })
	iskry += 1
	local moje = iskry
	task.delay(za + 0.7, function() if iskry == moje then nuty(0.18, 0.11, 0, { 5.34, 4, 3.36, 4, 5.34, 4 }) end end)
end

-- DIVINE (7): figura oktawę wyżej, anielski chór i fanfara słońca. SECRET (8): figura wspak i w dół, serce, niski chór, i dopiero po 1,5 s jasny powrót.
-- Bez trzeciego nagrania: DIVINE to fanfara MYTHIC wyżej, z dzwoneczkami w górę, a SECRET niżej, z ciężkim uderzeniem i nutami w dół
local function boska(za)
	if krotki("divine", 1.05, 1, za) then return end
	if not krotki("mythic", 0.95, 1.26, za) then return legenda(za, 1.26) end
	nuty(0.26, 0.07, za + 0.10, { 2, 2.52, 3, 4, 5.04 })
end
local function tajna(za, moc)
	if krotki("secret", moc or 1.05, 1, za) then return end
	if not krotki("mythic", 0.80, 0.80, za) then return legenda(za, 0.80) end
	zagraj("huk", 0.35, 0.50, 0.04, 2.4, za)
	krotki("lomot3", 0.45, 0.84, za)
	nuty(0.24, 0.10, za + 0.16, { 4, 3, 2, 1.5, 1 })
end
local function swit(za) -- przed DIVINE (0,78 s): z każdym klockiem kolumny nuta wyżej
	iskry += 1
	if krotki("swit", 0.75, 1, za) then return end
	zagraj("swist", 1.6, 1.2, 0.5, 0.7, za)
	for i, x in { 1, 1.5, 2, 3, 4 } do zagraj("ton", 0.14 + 0.03 * i, 1.335 * x, 0, 0.07, za + 0.05 + 0.12 * i) end
end

---------------------------------------------------------------- kapsuła: nazwy i liczby daje Otwieranie.luau (o.CH.dzwieki)
local SZARPNIECIE = { { 1.8, 0.75 }, { 2.4, 0.92 }, { 3.2, 1.12 } } -- głośność, wysokość
local POCZATEK = { -- bramkarz i piłka, zanim zacznie się kapsuła: { co, siła, szybkość, od, długość, za ile }
	podnosi = { { "krok", 1.1, 0.95, 0, 0.12 }, { "skok", 0.35, 0.8, 0, 0.16, 0.10 } },
	unosi = { { "ton", 0.30, 1.0 }, { "ton", 0.30, 1.5, 0, nil, 0.12 } },
	zamach = { { "swist", 0.30, 1.7, 0.1, 0.24 } },
	rzut = { { "kop", 1.6, 1.15 }, { "skok", 0.7, 1.25, 0, 0.25 } },
	odbicie = { { "kop", 1.5, 1.35 }, { "krok", 1.0, 0.8, 0, 0.12 } },
	ladowanie = { { "kop", 2.2, 0.95 }, { "krok", 1.6, 0.7, 0, 0.14 } },
}
-- popisy zwierzaków: nazwa gestu z tabeli POPIS w Otwieranie.luau → { nagranie, siła, szybkość }, a potem dźwięki wbudowane { co, siła, szybkość, od, długość, za ile }.
-- `sam`: wbudowane grają tylko wtedy, gdy pierwszego nagrania nie ma. W dalszych wpisach też może stać nazwa krótkiego nagrania; gdy się nie wczytało, ten wpis milczy.
-- `zapas` przy dalszym wpisie: to nagranie gra tylko zamiast pierwszego. `naraz`: nagranie ma w sobie wszystkie powtórki gestu (KOLEJNE, pierwsza wysokość to 1), więc następne grają tylko z zapasu. `ucina`: w tej chwili milknie wszystko inne (liczba: w tyle sekund).
-- `cicho`: przez tyle sekund milczą trybuny, każdy następny gest może to przedłużyć; 0: właśnie wracają. `bohater`: od tego gestu gra scena bohatera filmu i fanfarą jest jego temat, a nie fanfara klasy („wynik”).
local POPISY = {
	tupie = { "tupie", 0.75, 1, sam = true, { "kop", 4.5, 0.62 }, { "huk", 0.20, 1.1, 0.04, 0.3 } }, -- mamut i trex: ziemia drży
	ryk = { "ryk", 0.85, 1, sam = true, { "huk", 0.45, 0.75, 0.04, 0.8 }, { "swist", 4, 0.5, 0.5, 0.7 } },
	trabi = { "trabi", 0.75, 1, sam = true, { "ton", 0.30, 1.0, 0, 0.16 }, { "ton", 0.34, 1.5, 0, 0.30, 0.14 } },
	macha = { "macha", 0.60, 1, sam = true, { "swist", 1.4, 1.5, 0.5, 0.14 } },
	plusk = { "plusk", 0.70, 1, sam = true, { "woda", 0.6, 1.3, 0, 0.6 } },
	glitch = { "glitch", 0.50, 1, sam = true, { "ton", 0.16, 3.2, 0, 0.04 }, { "ton", 0.16, 2.1, 0, 0.04, 0.05 } },
	klapie = { "laduje", 0.45, 1.05, { "krok", 1.8, 0.6, 0, 0.14, 0.03 } }, -- mors na brzuch
	laduje = { "laduje", 0.36, 1.2, { "kop", 1.6, 1.0 } },
	skok = { { "skok", 0.8, 1.05, 0, 0.25 } },
	wyskok = { "plusk", 0.45, 1.35, { "skok", 0.7, 1.2, 0, 0.25 } },
	stopien = { { "ton", 0.26, 1.5, 0, 0.14 }, { "krok", 0.9, 1.6, 0, 0.06 } },
	piers = { { "krok", 2.0, 0.55, 0, 0.12 }, { "kop", 1.6, 0.8 } }, -- yeti bije się w pierś
	kly = { { "ton", 0.22, 2.52 } }, blysk = { { "ton", 0.22, 3.0 }, { "ton", 0.22, 4.0, 0, nil, 0.06 } }, rog = { { "ton", 0.24, 2.0 }, { "ton", 0.24, 3.0, 0, nil, 0.07 }, { "ton", 0.24, 4.0, 0, nil, 0.14 } },
	snieg = { { "krok", 1.0, 1.9, 0, 0.08 }, { "krok", 0.9, 2.1, 0.6, 0.08, 0.09 }, { "krok", 0.7, 2.3, 1.2, 0.08, 0.18 } },
	runo = { { "krok", 1.1, 1.3, 0, 0.09 }, { "krok", 1.0, 1.4, 0.6, 0.09, 0.09 }, { "krok", 0.8, 1.5, 1.2, 0.09, 0.18 } },
	biegnie = { { "krok", 0.9, 2.0, 0, 0.05 }, { "krok", 0.9, 2.1, 0.6, 0.05, 0.10 }, { "krok", 0.9, 2.2, 1.2, 0.05, 0.20 }, { "krok", 0.9, 2.3, 1.8, 0.05, 0.30 } },
	hamuje = { { "swist", 1.2, 2.6, 0.5, 0.12 }, { "krok", 1.3, 1.1, 0, 0.10 } }, uszy = { { "krok", 0.6, 2.4, 0, 0.04 }, { "krok", 0.6, 2.4, 0.6, 0.04, 0.07 }, { "krok", 0.6, 2.4, 1.2, 0.04, 0.14 } },
	taniec = { { "ton", 0.20, 1.5, 0, 0.09 }, { "ton", 0.20, 2.0, 0, 0.09, 0.12 }, { "krok", 0.9, 1.6, 0, 0.06 } }, obrot = { { "swist", 1.6, 1.9, 0.5, 0.3 } },
	czai = { { "swist", 0.8, 0.9, 0.5, 0.25 } }, kopyto = { { "krok", 1.6, 1.0, 0, 0.08 }, { "krok", 1.6, 0.95, 0.6, 0.08, 0.13 } }, taran = { { "swist", 1.8, 2.0, 0.5, 0.18 } }, stop = { { "kop", 4.0, 0.85 }, { "krok", 1.8, 0.7, 0, 0.14 } },
	wdech = { "wdech", 0.45, 0.8, sam = true, { "swist", 1.2, 1.3, 0.5, 0.25 } }, deba = { { "swist", 1.2, 1.2, 0.5, 0.25 } },
	glowa = { { "skok", 0.5, 0.9, 0, 0.14 }, { "ton", 0.16, 1.26, 0, 0.08 } }, meander = { { "ton", 0.20, 2.0 }, { "ton", 0.20, 2.52, 0, nil, 0.07 }, { "ton", 0.20, 3.0, 0, nil, 0.14 }, { "ton", 0.20, 4.0, 0, nil, 0.21 } },
	-- trzy sekretne: akty dłuższe od popisów, więc każdy gest ma tu cięższy dźwięk
	otchlan = { "mrok", 0.60, 0.70, { "huk", 0.25, 0.55, 0.04, 1.2 } }, -- aksolotl: w murawie otwiera się czarna woda
	nurkuje = { "plusk", 0.80, 0.62, { "kop", 3.0, 0.60 }, { "woda", 0.5, 0.7, 0, 0.8 } },
	wynurza = { "plusk", 0.30, 1.60, { "ton", 0.16, 1.5, 0, 0.09, 0.10 }, { "ton", 0.16, 1.89, 0, 0.12, 0.24 } }, -- same oczy nad taflą: dwie nuty jak pytanie
	fontanna = { "plusk", 0.85, 0.85, { "lomot3", 0.60, 1.05 }, { "skok", 0.8, 0.8, 0, 0.3 }, { "ton", 0.24, 2.0, 0, nil, 0.10 }, { "ton", 0.24, 3.0, 0, nil, 0.17 }, { "ton", 0.24, 4.0, 0, nil, 0.24 } },
	skrzela = { "korona", 0.55, 1.26, { "ton", 0.18, 4.0 }, { "ton", 0.18, 5.04, 0, nil, 0.06 }, { "ton", 0.18, 6.0, 0, nil, 0.12 } },
	planeta = { { "ton", 0.26, 1.0, 0, 0.16 }, { "ton", 0.18, 2.0, 0, 0.12, 0.05 }, { "krok", 0.8, 1.5, 0, 0.07 } }, -- kapibara: każda następna planeta wyżej
	rozped = { "wstecz", 0.50, 0.95, { "swist", 1.0, 0.8, 0.5, 1.2, 0.3 } }, -- układ rozkręca się aż do ciszy przed wybuchem
	wciaga = { "zbiera", 0.80, 0.80, sam = true, { "swist", 2.0, 2.4, 0.5, 0.4 } },
	supernowa = { "lomot3", 0.80, 0.88, { "wynik8", 0.62, 1, 0, nil, 0.06 }, { "huk", 0.48, 0.60, 0.04, 2.0 }, { "ton", 0.26, 2.0, 0, nil, 0.03 }, { "ton", 0.26, 3.0, 0, nil, 0.05 }, { "ton", 0.26, 5.04, 0, nil, 0.07 } },
	mruga = { { "krok", 0.8, 2.4, 0, 0.04 }, { "krok", 0.7, 2.2, 0.6, 0.04, 0.12 } }, -- cała reakcja kapibary: dwa ciche klapnięcia powiek
	wzbija = { "macha", 0.80, 0.70, { "skok", 0.7, 0.7, 0, 0.3 }, { "swist", 1.6, 0.9, 0.5, 0.35 } }, -- smok: ciężkie skrzydła
	gasnie = { "mrok", 0.80, 1.20, sam = true, { "swist", 3.0, 0.6, 0.5, 0.62 } }, -- milknie dokładnie wtedy, gdy zapala się korona
	korona = { "korona", 0.85, 0.75, { "awans7", 0.55, 1 }, { "huk", 0.30, 0.8, 0.04, 1.0 }, { "ton", 0.22, 1.335, 0, nil, 0.02 }, { "ton", 0.22, 2.0, 0, nil, 0.04 }, { "ton", 0.22, 4.0, 0, nil, 0.06 } },
	smoczy = { "ryk", 0.92, 0.72, { "lomot3", 0.50, 0.80 }, { "huk", 0.44, 0.55, 0.04, 1.6 } },
	-- krainy widmo i smocza (czwarte nagranie)
	kapelusz = { "g_kapelusz", 0.60, 1, sam = true, { "swist", 1.0, 2.2, 0.5, 0.10 }, { "krok", 1.2, 0.9, 0, 0.08, 0.06 } }, -- spada krukowi na oczy
	otrzepuje = { "g_otrzepuje", 0.60, 1, sam = true, { "krok", 0.9, 1.9, 0, 0.05 }, { "krok", 0.9, 2.1, 0.6, 0.05, 0.08 }, { "krok", 0.9, 2.0, 1.2, 0.05, 0.16 }, { "krok", 0.8, 2.2, 1.8, 0.05, 0.24 } },
	czapka = { "g_czapka", 0.65, 1, sam = true, { "krok", 1.3, 1.4, 0, 0.07 }, { "ton", 0.18, 2.52, 0, 0.12, 0.02 } }, -- kapelusz sam wraca na głowę
	nitka = { "g_nitka", 0.55, 1, sam = true, { "ton", 0.16, 2.0, 0, 0.06 }, { "swist", 0.8, 2.4, 0.5, 0.45, 0.05 } },
	nozki = { "g_nozki", 0.55, 1, sam = true, { "krok", 0.8, 2.2, 0, 0.04 }, { "krok", 0.8, 2.3, 0.6, 0.04, 0.05 }, { "krok", 0.8, 2.4, 1.2, 0.04, 0.10 } },
	siec = { "g_siec", 0.65, 1, sam = true, { "ton", 0.16, 2.52, 0, 0.06 }, { "skok", 0.5, 1.5, 0, 0.14, 0.12 } },
	krok = { "g_krok", 0.65, 1, sam = true, { "krok", 1.7, 0.7, 0, 0.10 }, { "kop", 1.2, 0.9 } }, -- sztywny marsz mumii
	klap = { "g_klap", 0.60, 1, sam = true, { "kop", 1.8, 1.7 }, { "krok", 1.2, 1.2, 0, 0.06 } },
	piesci = { "g_piesci", 0.85, 1, sam = true, { "kop", 5.0, 0.60 }, { "huk", 0.30, 1.0, 0.04, 0.4 } },
	dynie = { "g_dynie", 0.65, 1, sam = true, { "skok", 0.5, 1.4, 0, 0.10 }, { "skok", 0.5, 1.7, 0, 0.10, 0.10 }, { "ton", 0.16, 1.5, 0, 0.08, 0.20 } },
	blask = { "g_blask", 0.55, 1, sam = true, { "ton", 0.18, 2.0 }, { "ton", 0.18, 3.0, 0, nil, 0.06 }, { "ton", 0.18, 4.0, 0, nil, 0.12 } },
	beczka = { "g_beczka", 0.60, 1, sam = true, { "swist", 1.5, 1.6, 0.5, 0.45 } },
	duchy = { "g_duchy", 0.60, 1, sam = true, { "skok", 0.5, 1.6, 0, 0.12 }, { "ton", 0.14, 2.24, 0, 0.08, 0.08 }, { "ton", 0.14, 1.89, 0, 0.12, 0.18 } }, -- strząsa duszki
	wracaja = { "g_wracaja", 0.60, 1, sam = true, { "swist", 1.4, 2.4, 0.5, 0.30 }, { "ton", 0.14, 2.52, 0, 0.08, 0.30 } },
	papier = { "g_papier", 0.65, 1, sam = true, { "swist", 1.0, 2.2, 0.5, 0.16 }, { "krok", 0.8, 2.3, 0, 0.05 } },
	zagiecie = { "g_zagiecie", 0.65, 1, sam = true, { "krok", 1.2, 1.9, 0, 0.06 } },
	rozklada = { "g_rozklada", 0.65, 1, sam = true, { "krok", 1.2, 1.7, 0, 0.08 }, { "ton", 0.18, 1.5, 0, nil, 0.06 }, { "ton", 0.18, 2.0, 0, nil, 0.12 }, { "ton", 0.18, 2.52, 0, nil, 0.18 } },
	beben = { "g_beben", 0.80, 1, { "kop", 2.6, 0.80 }, { "krok", 1.2, 0.60, 0, 0.12 } }, -- lewa, prawa, obie
	lampion = { "g_lampion", 0.55, 1, sam = true, { "skok", 0.35, 1.8, 0, 0.08 }, { "ton", 0.20, 1.5, 0, 0.16 } }, -- zapalają się po kolei
	iskry = { "g_iskry", 0.65, 1, sam = true, { "ton", 0.12, 5.34, 0, 0.06 }, { "ton", 0.12, 4.0, 0, 0.06, 0.08 }, { "ton", 0.12, 6.0, 0, 0.06, 0.15 }, { "ton", 0.12, 4.5, 0, 0.06, 0.24 } },
	platki = { "g_platki", 0.60, 1, sam = true, { "ton", 0.14, 2.0 }, { "ton", 0.14, 2.52, 0, nil, 0.05 }, { "ton", 0.14, 3.0, 0, nil, 0.10 }, { "ton", 0.14, 4.0, 0, nil, 0.15 } },
	perla = { "g_perla", 0.70, 1, sam = true, { "ton", 0.26, 2.67 }, { "ton", 0.18, 4.0, 0, nil, 0.05 } },
	zwija = { "g_zwija", 0.60, 1, sam = true, { "swist", 1.8, 1.8, 0.5, 0.42 } },
	-- akt PRISM BUTTERFLY (chwile trzech aktów: POPIS w Otwieranie.luau); chwile główne mają własne nagranie „a_…”
	owija = { { "swist", 1.4, 1.2, 0.5, 0.40 }, { "krok", 0.7, 1.9, 0, 0.05, 0.10 }, { "krok", 0.8, 1.7, 0.6, 0.05, 0.20 }, { "krok", 0.9, 1.5, 1.2, 0.05, 0.30 }, { "krok", 1.0, 1.3, 1.8, 0.06, 0.40 } }, -- szare klocki, jeden po drugim
	poczwarka = { { "kop", 1.8, 0.85 }, { "krok", 1.0, 0.8, 0, 0.10 } }, serce = { { "kop", 3.2, 0.62 } }, -- cisza i pojedyncze, głuche uderzenia
	rysa = { "rysa", 0.70, 1.5, sam = true, { "krok", 1.2, 2.2, 0, 0.04 }, { "krok", 1.2, 2.5, 0.6, 0.04, 0.09 }, { "krok", 1.3, 2.8, 1.2, 0.04, 0.18 } },
	peka = { "o_lod_peka", 0.80, 1.15, { "rozpad", 0.50, 1.35, zapas = true }, { "lomot2", 0.45, 1.2 }, { "ton", 0.30, 2.0 }, { "ton", 0.30, 3.0, 0, nil, 0.05 }, { "ton", 0.30, 4.0, 0, nil, 0.10 } }, -- skorupa pryska, promień w niebo
	witraz = { "macha", 1.00, 0.55, { "swist", 1.6, 0.8, 0.5, 0.45 } }, skrzydla = { "wdech", 0.80, 0.9, sam = true, { "swist", 1.4, 1.6, 0.5, 0.25 } }, -- olbrzymie skrzydła; zbierają się do machnięcia
	szybka = { "a_szybka", 0.85, 1, naraz = true, sam = true, { "ton", 0.34, 1.335 }, { "krok", 0.35, 2.8, 0, 0.03 } }, -- jedenaście szybek witrażu
	tecza = { "a_tecza", 0.90, 1, sam = true, { "wynik7", 0.80, 1, zapas = true }, { "awans7", 0.55, 1, 0, nil, 0.04, zapas = true }, { "lomot3", 0.60, 1.05 }, { "ton", 0.26, 2.67, 0, nil, 0.02 }, { "ton", 0.26, 4.0, 0, nil, 0.06 }, { "ton", 0.26, 5.34, 0, nil, 0.10 } }, -- szczyt
	stadko = { { "ton", 0.16, 4.0, 0, 0.06 }, { "ton", 0.16, 5.04, 0, 0.06, 0.07 }, { "ton", 0.16, 6.0, 0, 0.06, 0.14 }, { "ton", 0.14, 5.04, 0, 0.06, 0.21 }, { "krok", 0.5, 2.4, 0, 0.04, 0.05 }, { "krok", 0.5, 2.6, 0.6, 0.04, 0.12 } },
	wserce = { "godlo", 0.45, 1.26, { "kop", 1.8, 0.7 }, { "ton", 0.26, 2.0 }, { "ton", 0.26, 2.52 }, { "ton", 0.26, 3.0 } },
	kolory = { "macha", 1.10, 0.65, { "swist", 1.8, 1.0, 0.5, 0.6 }, { "ton", 0.24, 2.0, 0, nil, 0.06 }, { "ton", 0.24, 2.52, 0, nil, 0.11 }, { "ton", 0.24, 3.0, 0, nil, 0.16 }, { "ton", 0.24, 4.0, 0, nil, 0.21 } },
	-- akt CHRONO SLOTH
	grudy = { { "kop", 2.6, 0.85 }, { "krok", 1.6, 0.7, 0, 0.14 }, { "swist", 0.8, 2.0, 0.5, 0.22 } }, chrapie = { "o_chuch", 0.60, 0.65, sam = true, { "swist", 2.2, 0.55, 0.5, 0.34 } },
	staje = { "a_staje", 0.90, 1, sam = true, { "glitch", 0.50, 0.7, zapas = true }, { "kop", 3.2, 0.7 }, { "ton", 0.26, 2.0, 0, 0.10 }, { "ton", 0.26, 1.5, 0, 0.12, 0.07 }, { "ton", 0.26, 1.0, 0, 0.16, 0.15 }, { "ton", 0.24, 0.6, 0, 0.30, 0.25 } }, -- zatrzymana płyta, potem cisza
	budzik = { { "ton", 0.95, 5.34, 0, 0.04 }, { "ton", 0.95, 4.5, 0, 0.04, 0.05 }, { "ton", 0.95, 5.34, 0, 0.04, 0.10 }, { "ton", 0.95, 4.5, 0, 0.04, 0.15 }, { "ton", 0.95, 5.34, 0, 0.04, 0.20 }, { "skok", 0.5, 1.5, 0, 0.16 } },
	cofa = { "a_cofa", 1.00, 1, sam = true, { "wstecz", 0.60, 1.85, zapas = true }, { "swist", 1.2, 0.7, 0.5, 0.90 } }, -- melodyjka od tyłu, coraz szybciej, aż do „cyk”
	tyka = { { "krok", 1.0, 2.0, 0, 0.04 }, { "krok", 1.1, 2.1, 0.6, 0.04, 0.13 }, { "krok", 1.2, 2.2, 1.2, 0.04, 0.24 }, { "krok", 1.3, 2.3, 1.8, 0.04, 0.33 }, { "krok", 1.4, 2.4, 0, 0.04, 0.40 } }, cyk = { { "krok", 1.8, 2.0, 0, 0.05 }, { "ton", 0.24, 1.335, 0, 0.05 } },
	dwunasta = { "a_dwunasta", 0.95, 1, sam = true, { "awans5", 0.60, 0.75, 0, nil, 0.02, zapas = true }, { "lomot3", 0.45, 0.95 }, { "ton", 0.40, 0.667 }, { "ton", 0.34, 1.335, 0, nil, 0.02 }, { "ton", 0.28, 2.0, 0, nil, 0.04 }, { "huk", 0.45, 0.7, 0.04, 1.4 } }, -- szczyt: BONG
	smyk = { "macha", 0.80, 1.7, sam = true, { "swist", 3.0, 2.6, 0.5, 0.12 } }, kreci = { { "krok", 1.2, 1.6, 0, 0.06 }, { "ton", 0.22, 3.0, 0, 0.08 }, { "ton", 0.22, 4.0, 0, nil, 0.08 } },
	chowa = { { "krok", 0.9, 1.9, 0, 0.05 }, { "krok", 0.9, 1.7, 0.6, 0.05, 0.08 }, { "krok", 0.9, 1.5, 1.2, 0.05, 0.16 }, { "krok", 1.2, 1.2, 1.8, 0.06, 0.24 } },
	-- akt DISCO FLAMINGO: 120 uderzeń na minutę
	zgas = { { "krok", 2.0, 0.9, 0, 0.08 }, { "swist", 1.2, 0.6, 0.5, 0.30 } }, kulka = { { "skok", 0.8, 1.3, 0, 0.22 }, { "ton", 0.20, 3.0, 0, 0.10, 0.06 }, { "ton", 0.20, 4.0, 0, 0.10, 0.12 } },
	kafel = { { "kop", 1.6, 1.1, 0, 0.12 }, { "krok", 1.4, 1.2, 0, 0.07 }, { "ton", 0.30, 1.0, 0, 0.16 } }, zjezdza = { { "kop", 1.8, 0.8 }, { "ton", 0.22, 4.0 }, { "ton", 0.22, 5.04, 0, nil, 0.06 }, { "ton", 0.22, 6.0, 0, nil, 0.12 } },
	slizg = { "a_slizg", 1.10, 1, naraz = true, sam = true, { "kop", 2.0, 0.9, 0, 0.12 }, { "swist", 0.7, 2.2, 0.5, 0.12 }, { "krok", 0.9, 1.9, 0, 0.05, 0.125 } }, -- disco pod krokiem tyłem i piruetem
	piruet = { { "swist", 1.8, 1.9, 0.5, 0.40 }, { "ton", 0.20, 2.0, 0, 0.10 }, { "ton", 0.20, 2.52, 0, 0.10, 0.08 }, { "ton", 0.20, 3.0, 0, 0.10, 0.16 }, { "ton", 0.20, 4.0, 0, 0.10, 0.24 }, { "ton", 0.20, 5.04, 0, 0.10, 0.32 } },
	stoi = { ucina = true, { "kop", 4.5, 1.2, 0, 0.10 }, { "swist", 2.4, 3.0, 0.5, 0.08 } }, okulary = { "pytajnik", 0.35, 1.3, sam = true, { "ton", 0.20, 3.0, 0, 0.07 }, { "ton", 0.20, 2.25, 0, 0.10, 0.07 } }, -- muzyka urywa się w pół taktu
	disco = { "a_disco", 1.10, 1, sam = true, { "awans5", 0.80, 1, zapas = true }, { "lomot2", 0.45, 1.05 }, { "kop", 4.0, 0.8 }, { "ton", 0.30, 2.0, 0, 0.30, 0.02 }, { "ton", 0.30, 3.0, 0, 0.30, 0.02 }, { "ton", 0.26, 4.0, 0, nil, 0.25 }, { "ton", 0.26, 5.04, 0, nil, 0.37 } }, -- szczyt: muzyka wraca z hukiem
	poza = { { "kop", 2.6, 0.9 }, { "ton", 0.26, 2.25 }, { "ton", 0.26, 3.0 }, { "ton", 0.26, 4.5 } }, naglowe = { { "kop", 1.6, 1.2 }, { "ton", 0.22, 4.0, 0, nil, 0.03 } },
	parkiet = { { "krok", 0.9, 1.6, 0, 0.05 }, { "krok", 0.9, 1.45, 0.6, 0.05, 0.07 }, { "krok", 0.9, 1.3, 1.2, 0.05, 0.14 }, { "krok", 1.1, 1.15, 1.8, 0.06, 0.21 } },
	-- bohaterowie filmu (Katalog.BOHATEROWIE). Two the Penguin: pusta kapsuła i wiatr, tup tup, „pof”, piłka staje, czapa śniegu pęka i zjeżdża, „ping!” i temat małego z filmu, który tu wreszcie kończy się w dur (A | D E F … A)
	dw_pusto = { "dw_pusto", 0.80, 1, sam = true, ucina = 0.35, cicho = 2.5, bohater = true, { "swist", 0.6, 0.45, 0.5, 2.0 } },
	dw_tup = { "dw_tup", 0.90, 1, sam = true, cicho = 1.5, { "krok", 1.0, 2.2, 0, 0.05 } },
	dw_pof = { "dw_pof", 0.80, 1, sam = true, cicho = 1.5, { "kop", 1.8, 1.9, 0, 0.10 } },
	dw_toczy = { "dw_toczy", 0.85, 1, sam = true, cicho = 1.5, { "krok", 0.6, 1.7, 0, 0.05 }, { "krok", 0.5, 1.6, 0.6, 0.05, 0.20 }, { "krok", 0.8, 1.2, 1.2, 0.06, 0.75 } }, -- staje w 0,75 s
	dw_trzask = { "dw_trzask", 0.95, 1, sam = true, cicho = 1.5, { "krok", 1.3, 2.4, 0, 0.04 }, { "krok", 1.3, 2.7, 0.6, 0.04, 0.12 }, { "krok", 1.4, 3.0, 1.2, 0.04, 0.21 } },
	dw_sypie = { "dw_sypie", 0.75, 1, sam = true, cicho = 1.5, { "swist", 1.4, 1.1, 0.5, 0.42 }, { "kop", 2.4, 0.7, 0, nil, 0.45 }, { "krok", 1.0, 1.6, 0, 0.08, 0.47 } }, -- spada w 0,45 s
	dw_ping = { "dw_ping", 0.90, 1, sam = true, cicho = 0, { "ton", 0.60, 4.49 }, { "ton", 0.45, 2.245 } },
	dw_razem = { "dw_razem", 1.00, 1, sam = true, { "ton", 0.50, 2.997, 0, 0.14 }, { "ton", 0.50, 3.364, 0, 0.14, 0.15 }, { "ton", 0.55, 3.564, 0, nil, 0.30 }, { "ton", 0.45, 1.782, 0, nil, 0.30 }, { "ton", 0.60, 4.49, 0, nil, 0.62 } }, -- akord w 0,30 s
	dw_pisk = { "dw_pisk", 0.62, 1, sam = true, { "ton", 0.22, 4.0, 0, 0.05 }, { "ton", 0.24, 5.04, 0, 0.14, 0.11 }, { "skok", 0.5, 1.7, 0, 0.16 } },
	-- Lady Eight: gasną światła, sześć oczu po kolei (coraz wyżej), reflektory, „ohohoho!” (temat małego od końca), klawesyn po niej powtarza, osiem rękawic klaszcze
	da_gasnie = { "da_gasnie", 0.80, 1, sam = true, ucina = 0.10, cicho = 2.0, bohater = true, { "krok", 2.0, 0.8, 0, 0.10 }, { "swist", 1.4, 0.5, 0.5, 0.50, 0.04 } },
	da_oko = { "da_oko", 0.80, 1, sam = true, cicho = 1.5, { "ton", 0.26, 1.498, 0, 0.16 } },
	da_bach = { "da_bach", 0.80, 1, sam = true, cicho = 0, { "kop", 6.0, 0.80 }, { "huk", 0.42, 1.0, 0.04, 0.8 }, { "ton", 0.26, 1.498, 0, nil, 0.04 }, { "ton", 0.26, 2.245, 0, nil, 0.06 } },
	da_smiech = { "da_smiech", 0.85, 1, sam = true, { "ton", 0.50, 2.245, 0, 0.24 }, { "ton", 0.45, 1.782, 0, 0.12, 0.33 }, { "ton", 0.45, 1.682, 0, 0.12, 0.53 }, { "ton", 0.45, 1.498, 0, 0.20, 0.73 } },
	da_klawesyn = { "da_klawesyn", 0.75, 1, sam = true, { "ton", 0.20, 2.245, 0, 0.07 }, { "ton", 0.20, 1.782, 0, 0.07, 0.09 }, { "ton", 0.20, 1.498, 0, 0.07, 0.27 }, { "ton", 0.30, 1.498, 0, nil, 0.48 }, { "ton", 0.28, 1.888, 0, nil, 0.49 }, { "ton", 0.28, 2.245, 0, nil, 0.50 } }, -- „ta-DAM” w 0,48 s
	da_klask = { "da_klask", 0.80, 1, sam = true, { "krok", 1.4, 1.2, 0, 0.06 }, { "kop", 1.4, 2.0, 0, 0.06, 0.085 }, { "krok", 1.5, 1.3, 0.6, 0.06, 0.17 }, { "kop", 1.6, 2.2, 0, 0.06, 0.255 }, { "krok", 1.6, 1.4, 1.2, 0.06, 0.34 }, { "kop", 2.2, 2.4, 0, 0.07, 0.425 } }, -- osiem klaśnięć co 0,085 s w jednym nagraniu
	-- Big One: kapsuła leci jak strzał i gaśnie światło, ktoś ciężki ląduje na linii, oczy i „動かねえ！” przez zęby, ŁAP, dwa palce, „pyk”, trzy razy w pierś (D F G), cisza, tuli bramkarza (B-dur)
	-- i płacze ze szczęścia: ten sam marsz z filmu dochodzi do A (napis „250 GOALS!” w 0,22 s) i do F-dur
	bo_leci = { "bo_leci", 0.80, 1, sam = true, ucina = 0.12, cicho = 2.0, bohater = true, { "kop", 4.5, 1.1, 0, nil, 0.10 }, { "swist", 2.6, 1.3, 0.5, 0.85, 0.10 } },
	bo_laduje = { "bo_laduje", 0.85, 1, sam = true, cicho = 1.5, { "kop", 6.5, 0.55 }, { "huk", 0.34, 0.8, 0.04, 0.6 }, { "ton", 0.14, 1.26, 0, 0.30, 0.02 } },
	bo_oczy = { "bo_oczy", 0.80, 1, sam = true, cicho = 1.5, { "ton", 0.26, 0.749, 0, 0.30 }, { "ton", 0.28, 0.841, 0, 0.34, 0.055 } },
	bo_lap = { "bo_lap", 0.85, 1, sam = true, cicho = 1.5, { "kop", 6.0, 1.0 }, { "krok", 2.4, 0.7, 0, 0.12 }, { "huk", 0.30, 1.6, 0.04, 0.2 } },
	bo_szczypie = { "bo_szczypie", 0.80, 1, sam = true, cicho = 1.5, { "swist", 0.5, 2.2, 0.5, 0.50 }, { "ton", 0.14, 2.0, 0, 0.06, 0.20 }, { "ton", 0.16, 2.378, 0, 0.06, 0.34 }, { "ton", 0.18, 2.828, 0, 0.06, 0.46 } },
	bo_pop = { "bo_pop", 0.80, 1, sam = true, cicho = 1.0, { "skok", 1.0, 2.0, 0, 0.12 }, { "ton", 0.36, 3.4, 0, 0.05 }, { "krok", 1.2, 1.7, 0, 0.06, 0.42 } },
	bo_bum = { "bo_bum", 0.85, 1, sam = true, cicho = 0, { "kop", 6.0, 0.75 }, { "krok", 2.0, 0.6, 0, 0.12 }, { "ton", 0.34, 0.891, 0, 0.20 } },
	bo_cisza = { "bo_cisza", 0.75, 1, sam = true, ucina = 0.05, cicho = 0.8, { "ton", 0.10, 1.0, 0, 0.10 }, { "ton", 0.10, 1.06, 0, 0.10, 0.14 }, { "ton", 0.10, 1.12, 0, 0.10, 0.28 } }, -- wszystko milknie, słychać tylko drżącą brodę
	bo_tuli = { "bo_tuli", 0.80, 1, sam = true, cicho = 0.8, { "ton", 0.26, 1.189, 0, 0.45 }, { "ton", 0.24, 1.498, 0, 0.45, 0.03 }, { "ton", 0.24, 1.782, 0, 0.45, 0.06 }, { "skok", 0.4, 1.9, 0, 0.14, 0.10 } },
	bo_placz = { "bo_placz", 1.00, 1, sam = true, ucina = 0.15, cicho = 0, bohater = true, { "ton", 0.34, 1.498, 0, 0.07 }, { "ton", 0.36, 1.782, 0, 0.07, 0.073 }, { "ton", 0.40, 2.0, 0, 0.07, 0.147 }, { "ton", 0.60, 2.245, 0, nil, 0.22 }, { "ton", 0.45, 1.782, 0, nil, 0.22 }, { "ton", 0.40, 1.335, 0, nil, 0.22 }, { "woda", 0.30, 1.5, 0, 0.9, 0.05 } },
	bo_plusk = { "bo_plusk", 0.70, 1, sam = true, { "woda", 0.5, 1.7, 0, 0.5 } },
	-- Nine the Fox: wyskakuje z obrotem i gra jego aksamit (Des-dur), wachlarz dziewięciu ogonów, ośmiu takich samych, dziewięć podań i licznik w jednym nagraniu (rytm sceny), gwiazda, kapsuła w górę i na głowę,
	-- numer (F, As) i „shippo ga, katte ni” („to ogon”): jego F Es C As przeniesione do tonacji drużyny, A G E C
	ni_wychodzi = { "ni_wychodzi", 0.80, 1, sam = true, ucina = 0.35, cicho = 2.0, bohater = true, { "swist", 1.8, 2.0, 0.5, 0.30, 0.20 }, { "ton", 0.24, 1.414, 0, nil, 0.50 }, { "ton", 0.22, 2.119, 0, nil, 0.50 }, { "ton", 0.24, 3.564, 0, 0.30, 0.50 }, { "ton", 0.26, 4.238, 0, nil, 0.60 } },
	ni_ogon = { "ni_ogon", 0.80, 1, sam = true, cicho = 1.5, { "swist", 1.6, 2.4, 0.5, 0.18 }, { "ton", 0.20, 1.414, 0, 0.10 }, { "ton", 0.21, 1.782, 0, 0.10, 0.04 }, { "ton", 0.22, 2.119, 0, 0.10, 0.08 }, { "ton", 0.23, 2.828, 0, 0.10, 0.12 }, { "ton", 0.24, 4.238, 0, nil, 0.16 }, { "krok", 1.2, 1.5, 0, 0.06, 0.16 } },
	ni_kopie = { "ni_kopie", 0.80, 1, sam = true, cicho = 1.5, { "skok", 0.6, 1.5, 0, 0.16 }, { "krok", 0.9, 1.8, 0, 0.05, 0.10 }, { "krok", 0.9, 1.9, 0.6, 0.05, 0.16 }, { "krok", 0.9, 2.0, 1.2, 0.05, 0.28 } },
	ni_podanie = { "ni_podanie", 0.80, 1, naraz = true, sam = true, cicho = 1.5, { "kop", 1.6, 1.8, 0, 0.08 }, { "ton", 0.30, 1.414, 0, 0.10 } },
	ni_gwiazda = { "ni_gwiazda", 0.80, 1, sam = true, cicho = 1.5, { "ton", 0.34, 1.414 }, { "ton", 0.32, 2.119, 0, nil, 0.02 }, { "ton", 0.32, 2.828, 0, nil, 0.04 }, { "ton", 0.32, 3.564, 0, nil, 0.06 }, { "ton", 0.30, 4.238, 0, nil, 0.08 } },
	ni_gora = { "ni_gora", 0.80, 1, sam = true, cicho = 1.2, { "kop", 3.5, 1.4, 0, 0.12 }, { "swist", 2.0, 1.4, 0.5, 0.90, 0.02 } },
	ni_liczy = { "ni_liczy", 0.80, 1, naraz = true, sam = true, cicho = 1.0, { "ton", 0.30, 1.414, 0, 0.09 }, { "krok", 0.5, 2.2, 0, 0.04 } },
	ni_bach = { "ni_bach", 0.80, 1, sam = true, cicho = 0, { "kop", 6.0, 0.9 }, { "huk", 0.36, 1.2, 0.04, 0.6 }, { "ton", 0.34, 1.414, 0, nil, 0.01 }, { "ton", 0.34, 1.782, 0, nil, 0.01 }, { "ton", 0.34, 2.119, 0, nil, 0.01 }, { "ton", 0.24, 5.657, 0, 0.12, 0.34 } }, -- korona siada w 0,34 s
	ni_numer = { "ni_numer", 0.80, 1, sam = true, ucina = 0.25, cicho = 0.7, { "ton", 0.24, 0.707 }, { "ton", 0.34, 3.564, 0, 0.24 }, { "ton", 0.36, 4.238, 0, nil, 0.22 } },
	ni_wstyd = { "ni_wstyd", 1.00, 1, sam = true, ucina = 0.15, cicho = 0, bohater = true, { "ton", 0.42, 4.49, 0, 0.12 }, { "ton", 0.40, 4.0, 0, 0.10, 0.10 }, { "ton", 0.40, 3.364, 0, 0.10, 0.167 }, { "ton", 0.46, 2.67, 0, nil, 0.233 }, { "ton", 0.30, 1.782, 0, nil, 0.233 }, { "ton", 0.28, 3.564, 0, nil, 1.84 } },
}
local KOLEJNE = { -- gesty, które w jednym popisie wracają: { wysokości, ile razy głośniej }, każdy następny bierze następną liczbę
	planeta = { GAMA }, -- planety kapibary wchodzą po kolei, każda o stopień wyżej
	lampion = { GAMA }, beben = { { 1, 1.08, 0.90 }, { 0.85, 0.85, 1.20 } },
	szybka = { { 1, 1.125, 1.26, 1.5, 1.68, 2, 2.25, 2.52, 3, 3.36, 4 } }, kafel = { { 1, 1.125, 1.26, 1.5 } }, slizg = { { 1, 0.84, 0.75, 0.89 } },
	dw_tup = { { 1, 1.09, 0.95, 1.06, 0.98, 1.11, 0.96, 1.05, 1.0, 1.08, 0.94, 1.07 }, { 0.50, 0.56, 0.62, 0.69, 0.76, 0.83, 0.90, 0.95, 1, 1, 1, 1 } }, -- łapki nadchodzą z daleka
	da_oko = { { 1, 1.189, 1.414, 1.682, 2, 2.378 }, { 0.70, 0.76, 0.82, 0.90, 1.0, 1.12 } }, -- oczy co małą tercję, jak w filmie
	bo_bum = { { 0.841, 1, 1.122 }, { 0.86, 0.93, 1 } }, -- D F G: tak zaczyna się marsz goryla
	ni_podanie = { { 1, 1.498, 1.122, 1.682, 1.26, 2, 1.498, 2.245, 2.52 } }, ni_liczy = { { 1, 1.122, 1.26, 1.498, 1.682, 2, 2.245, 2.52, 2.997 } }, -- tylko dla zapasu: w nagraniach są wszystkie dziewięć
}
local kolejOd, kolejNr, kolejNagrany = {}, {}, {}
local function wpis(d, moc, szyb, wys, za) -- gra jeden wpis z POPISY, OTWARCIA albo NAJ: nagranie (szyb: ile razy wyżej), a do niego albo zamiast niego dźwięki wbudowane (wys)
	local nagrany = type(d[1]) == "string" and krotki(d[1], d[2] * moc, d[3] * szyb, za)
	for _, x in d do
		if type(x) ~= "table" or nagrany and (x.zapas or d.sam and PULE[x[1]]) then continue end
		if PULE[x[1]] then zagraj(x[1], x[2] * moc, x[3] * wys, x[4], x[5], za + (x[6] or 0)) else krotki(x[1], x[2] * moc, x[3], za + (x[6] or 0)) end
	end
	return nagrany
end
-- Popisy sekretnych zwierzaków w zagrodzie: chwile z tabel `chwile` w Zwierzaki/Sekrety.luau. Popis wraca co kilkanaście sekund, a gracz stoi obok długo, więc nawet z bliska gra cicho.
-- Zapis jak w POPISY; `razy`, `co`: ile powtórek i co ile sekund (gra podaje tylko pierwszą), `wyzej`: wysokość kolejnych, `kolejne`: wysokości chwil, które gra podaje osobno jedna po drugiej, `rozne`: o ile za każdym razem trochę wyżej albo niżej.
local SEKRETNE = {
	aksolotl = {
		pekniecie = { "o_peka_banka", 0.26, 1, sam = true, { "skok", 0.35, 1.9, 0, 0.06 }, { "woda", 0.14, 1.6, 0, 0.30, 0.02 } },
		obrot = { { "swist", 1.2, 1.4, 0.5, 0.34 } },
		banka = { "o_banka", 0.24, 1.2, sam = true, { "ton", 0.09, 1.5, 0, 0.18, 0.04 }, { "ton", 0.09, 1.9, 0, 0.20, 0.14 } }, -- krople wracają
	},
	flaming = {
		parkiet = { { "ton", 0.12, 2.0, 0, 0.08 }, { "ton", 0.12, 1.5, 0, 0.08, 0.10 }, { "ton", 0.13, 1.0, 0, 0.12, 0.20 } },
		takt = { razy = 8, co = 0.50, wyzej = { 1, 1.19, 1.335, 1.19, 1, 1.19, 1.5, 1.335 }, { "kop", 0.70, 1.0, 0, 0.10 }, { "ton", 0.07, 1.0, 0, 0.10 }, { "krok", 0.30, 2.0, 0, 0.04, 0.25 } },
		piruet = { { "swist", 0.60, 1.8, 0.5, 0.40 } },
		poza = { { "kop", 0.80, 0.9 }, { "ton", 0.08, 1.5, 0, 0.22 }, { "ton", 0.08, 1.89, 0, 0.22 }, { "ton", 0.08, 2.52, 0, 0.22 } },
		okulary = { { "ton", 0.10, 2.52, 0, 0.06 }, { "ton", 0.10, 2.0, 0, 0.10, 0.09 } },
	},
	kapibara = {
		siada = { { "kop", 0.70, 0.7 }, { "krok", 0.35, 0.7, 0, 0.10 } },
		wznosi = { "o_bez_ciazenia", 0.26, 1, sam = true, { "ton", 0.09, 0.95, 0, 0.30 }, { "ton", 0.09, 1.42, 0, 0.30, 0.15 } },
		opada = { { "ton", 0.10, 1.42, 0, 0.30 }, { "ton", 0.10, 0.95, 0, 0.35, 0.18 } },
		ziemia = { { "kop", 1.0, 0.62 }, { "krok", 0.50, 0.6, 0, 0.12 } },
	},
	leniwiec = {
		tyka = { razy = 4, co = 0.22, wyzej = { 1, 0.8, 1, 0.8 }, { "krok", 1.2, 2.4, 0, 0.04 } },
		stop = { { "kop", 0.90, 0.6 }, { "swist", 0.50, 0.6, 0.5, 0.25 } }, -- czas staje, potem cisza aż do „rusza”
		rusza = { { "swist", 0.80, 2.2, 0.5, 0.16 }, { "krok", 1.0, 2.4, 0, 0.04, 0.05 }, { "krok", 1.0, 1.9, 0, 0.04, 0.17 }, { "ton", 0.09, 2.52, 0, 0.05 } },
	},
	zacmienie = {
		cien = { "mrok", 0.22, 1.1, sam = true, { "swist", 1.2, 0.5, 0.5, 0.60 } },
		korona = { "korona", 0.22, 1, sam = true, { "ton", 0.11, 2.0 }, { "ton", 0.11, 3.0, 0, nil, 0.05 } },
		pierscien = { "o_pierscien", 0.22, 0.85, sam = true, { "ton", 0.09, 1.9, 0, 0.10 }, { "ton", 0.09, 2.39, 0, 0.16, 0.08 } },
		swiatlo = { { "ton", 0.09, 1.5, 0, 0.30 }, { "ton", 0.09, 2.0, 0, 0.30, 0.06 }, { "ton", 0.09, 3.0, 0, 0.40, 0.12 } },
	},
	motyl = {
		sklada = { "macha", 0.24, 0.85, sam = true, { "swist", 0.90, 1.5, 0.5, 0.14 } },
		otwiera = { "macha", 0.32, 0.65, sam = true, { "swist", 1.1, 1.1, 0.5, 0.20 } },
		witraz = { "g_platki", 0.20, 1, sam = true, { "ton", 0.10, 1.5 }, { "ton", 0.10, 1.89, 0, nil, 0.07 }, { "ton", 0.10, 2.24, 0, nil, 0.14 }, { "ton", 0.10, 3.0, 0, nil, 0.21 } },
		gasnie = { { "ton", 0.09, 2.24, 0, 0.12 }, { "ton", 0.09, 1.5, 0, 0.16, 0.12 } },
	},
	-- bohaterowie filmu
	dwojka = { -- tupta, kopie maleńką piłkę i cieszy się, jakby strzelił gola
		tup = { "dw_tup", 0.29, 1, sam = true, rozne = 0.09, { "krok", 0.30, 2.2, 0, 0.05 } },
		pof = { "dw_pof", 0.25, 1, sam = true, rozne = 0.04, { "kop", 0.80, 1.9, 0, 0.08 } },
		ping = { "dw_ping", 0.13, 1, sam = true, { "ton", 0.12, 4.49 }, { "ton", 0.08, 2.245 } },
		pisk = { "dw_pisk", 0.14, 1, sam = true, rozne = 0.05, { "ton", 0.08, 4.0, 0, 0.05 }, { "ton", 0.09, 5.04, 0, 0.12, 0.11 } },
	},
	dama = { -- robi na drutach i podśmiewa się pod nosem
		druty = { "da_druty", 0.27, 1, sam = true, rozne = 0.03, { "krok", 0.60, 2.8, 0, 0.03 }, { "krok", 0.50, 3.1, 0.6, 0.03, 0.10 }, { "krok", 0.60, 2.8, 1.2, 0.03, 0.20 } },
		hoho = { "da_smiech", 0.12, 1, sam = true, rozne = 0.03, { "ton", 0.12, 2.245, 0, 0.24 }, { "ton", 0.10, 1.782, 0, 0.12, 0.33 }, { "ton", 0.10, 1.682, 0, 0.12, 0.53 }, { "ton", 0.10, 1.498, 0, 0.20, 0.73 } },
	},
	jedynka = { -- łapie piłkę, kręci nią na palcu, bije się w pierś, aż piłka pęka; płacze po niej i ociera łzy
		lap = { "bo_lapie", 0.20, 1, sam = true, rozne = 0.04, { "kop", 1.0, 1.1, 0, 0.10 } },
		kreci = { "bo_kreci", 0.32, 1, sam = true, rozne = 0.03, { "swist", 0.50, 1.8, 0.5, 0.85 } },
		bum = { "bo_bum", 0.09, 1, sam = true, kolejne = { 0.841, 1, 1.122 }, { "kop", 1.2, 0.75 }, { "ton", 0.08, 0.891, 0, 0.16 } },
		pyk = { "bo_peka", 0.17, 1, sam = true, rozne = 0.04, { "skok", 0.40, 1.9, 0, 0.10 }, { "krok", 0.40, 1.8, 0, 0.05, 0.12 }, { "krok", 0.35, 2.0, 0.6, 0.05, 0.24 } },
		lzy = { "bo_lzy", 0.22, 1, sam = true, rozne = 0.03, { "woda", 0.10, 1.5, 0, 0.9 } },
		ociera = { "bo_ociera", 0.27, 1, sam = true, rozne = 0.03, { "swist", 0.30, 2.6, 0.5, 0.12 } },
	},
	dziewiatka = { -- gra sam ze sobą: „puf” i jest ich dwóch, podania coraz szybciej i wyżej, piłka między nogami, „klik” i znów jest jeden, a ogony biją brawo
		puf = { "ni_puf", 0.20, 1, sam = true, rozne = 0.03, { "skok", 0.35, 1.5, 0, 0.14 }, { "ton", 0.09, 2.828, 0, 0.16, 0.03 } },
		podanie = { "ni_tok", 0.20, 1, sam = true, kolejne = { 0.749, 1.122, 0.841, 1.26, 0.944, 1.498, 1.888 }, { "kop", 0.70, 1.8, 0, 0.07 }, { "ton", 0.09, 1.888, 0, 0.10 } },
		siatka = { "ni_siatka", 0.20, 1, sam = true, { "kop", 0.70, 1.8, 0, 0.07 }, { "swist", 0.50, 2.2, 0.5, 0.25, 0.03 }, { "ton", 0.09, 2.828, 0, 0.10, 0.26 }, { "ton", 0.09, 3.564, 0, 0.10, 0.56 }, { "ton", 0.09, 4.238, 0, 0.12, 0.86 } },
		klik = { "ni_klik", 0.20, 1, sam = true, rozne = 0.02, { "krok", 0.60, 2.4, 0, 0.04 }, { "ton", 0.07, 5.657, 0, 0.12, 0.33 } },
		ogony = { "ni_ogony", 0.28, 1, sam = true, rozne = 0.04, { "krok", 0.35, 1.3, 0, 0.05 }, { "krok", 0.40, 1.5, 0.6, 0.05, 0.12 }, { "krok", 0.40, 1.2, 1.2, 0.05, 0.24 }, { "krok", 0.35, 1.4, 1.8, 0.05, 0.37 } },
	},
}
local ZBLISKA, ZDALEKA = 16, 62 -- studów od kamery do zwierzaka: do tylu pełna głośność, dalej coraz mniejsza aż do ciszy; zagrody stoją co 38, więc cudzą ledwo słychać
local scenaOd = -9 -- ostatnia chwila kapsuły albo notatnika: przy nich zagroda milczy
function D.sekretny(id, chwila, cf) -- init.client.luau: Sekrety.dzwiek = Dzwiek.sekretny
	local d = SEKRETNE[id] and SEKRETNE[id][chwila]
	if not d then return end
	for i = 1, d.razy or 1 do
		local function gra()
			local kam = workspace.CurrentCamera
			local moc = if kam then math.clamp((ZDALEKA - (kam.CFrame.Position - cf.Position).Magnitude) / (ZDALEKA - ZBLISKA), 0, 1) ^ 2 else 0
			if moc < 0.02 or kawalki or os.clock() - scenaOd < 4 then return end
			local szyb, wys = if d.rozne then 1 + d.rozne * (2 * math.random() - 1) else 1, if d.wyzej then d.wyzej[i] else 1
			if d.kolejne then
				local k = id .. chwila
				local nr = if os.clock() - (kolejOd[k] or -9) < 1 then kolejNr[k] % #d.kolejne + 1 else 1
				kolejOd[k], kolejNr[k] = os.clock(), nr
				szyb, wys = d.kolejne[nr], d.kolejne[nr]
			end
			wpis(d, moc, szyb, wys, 0)
		end
		if i == 1 then gra() else task.delay(d.co * (i - 1), gra) end
	end
end
local wdechOd = -9 -- lewek bierze przed rykiem wdech, a trex nie: ten sam „ryk” gra wtedy wyżej
local bohaterOd = -99 -- kiedy zaczęła się ostatnia scena bohatera filmu
function D.kapsula(co, ile, u, za) -- ile: klasa, numer szarpnięcia albo wielkości; za: za ile sekund ma zabrzmieć
	za, scenaOd = za or 0, os.clock()
	if POCZATEK[co] then
		for _, d in POCZATEK[co] do zagraj(d[1], d[2], d[3], d[4], d[5], za + (d[6] or 0)) end
		return
	end
	if co == "popis" then
		local d = POPISY[ile]
		if not d then return end
		local maly = ile == "ryk" and os.clock() - wdechOd < 1
		if ile == "wdech" then wdechOd = os.clock() end
		local wys, moc, kol = if maly then 1.4 else 1, if maly then 0.75 else 1, KOLEJNE[ile]
		if kol then
			local nr = if os.clock() - (kolejOd[ile] or -9) < 1 then kolejNr[ile] % #kol[1] + 1 else 1
			kolejOd[ile], kolejNr[ile] = os.clock(), nr
			if d.naraz and nr > 1 and kolejNagrany[ile] then return end -- wszystkie powtórki są w nagraniu puszczonym przy pierwszej
			wys, moc = kol[1][nr], if kol[2] then kol[2][nr] else 1
		end
		if d.bohater then bohaterOd = os.clock() end
		if d.ucina then przycisz(if d.ucina == true then 0.03 else d.ucina, nil, za) end
		if d.cicho then cichoDo = if d.cicho > 0 then math.max(cichoDo, os.clock() + za + d.cicho) else os.clock() + za end
		local nagrany = wpis(d, moc, if maly then 1.45 else wys, wys, za)
		if d.naraz then kolejNagrany[ile] = nagrany end
		return
	end
	local n = math.floor(tonumber(ile) or 1)
	local klasa, nr = math.clamp(n, 1, 6), math.clamp(n, 1, 3)
	local szcz, ponad = math.clamp(n, 1, 6), math.clamp(n - 6, 0, 3) -- ponad: BEYOND 1, ABSOLUTE 2, ULTIMATE 3, grają jak INFINITE z dodatkami. szcz: szczebel wielkości 1–6; dla 4–6 te same nagrania grają niżej albo wyżej, z dodatkami
	if co == "drga" then -- trzy szarpnięcia, każde mocniejsze i wyższe
		local s = SZARPNIECIE[nr]
		zagraj("krok", s[1], s[2], 0, 0.12, za)
		zagraj("krok", 0.7 * s[1], 1.15 * s[2], 0.6, 0.10, za + 0.09) -- kapsuła odbija się z powrotem
		if nr == 3 then zagraj("huk", 0.2, 2.6, 0.04, 0.14, za) end
	elseif co == "cisza" then -- światło wraca do środka, potem nic aż do otwarcia
		if not krotki("wdech", 0.55, 1, za) then zagraj("swist", 1.6, 2.6, 0.5, 0.2, za) end
	elseif co == "otwarcie" then -- zawsze takie samo: tu gracz nie może jeszcze usłyszeć, co wylosował
		zagraj("huk", 0.30, 2.0, 0.04, 0.35, za)
		zagraj("kop", 4, 1.7, 0, nil, za)
		krotki("otwarcie", 0.6, 1, za)
	elseif co == "awans" then -- orb wskakuje na klasę 2–8
		if n >= 8 then tajna(za) elseif n == 7 then boska(za) elseif klasa == 6 then legenda(za) elseif klasa > 1 then awans(klasa, za, 1) end
	elseif co == "mrok" then -- przed MYTHIC i SECRET wszystko milknie, trybuny też, a z ciszy narasta pomruk (0,81 s)
		przycisz(0.12)
		iskry += 1
		cichoDo = os.clock() + za + 0.8
		if not krotki("mrok", 0.8, 1, za) then
			zagraj("swist", 5, 0.6, 0.5, 0.76, za)
			for i = 1, 5 do zagraj("krok", 0.7 + 0.35 * i, 0.5 + 0.05 * i, 0.6 * (i % 4), 0.12, za + 0.15 * i) end
		end
	elseif co == "zapowiedz" then -- tylko sekretne zwierzaki, już po awansie na SECRET: otwiera się kocie oko (1,3 s), szuka, a gdy patrzy na gracza, bije serce
		cichoDo = os.clock() + za + 1.3
		krotki("pytajnik", 0.55, 0.70, za)
		zagraj("ton", 0.20, 0.75, 0, 0.30, za)
		zagraj("ton", 0.20, 0.80, 0, 0.30, za + 0.34)
		if not krotki("serce", 0.62, 0.9, za + 0.86) then -- pod nim wybrzmiewa jeszcze fanfara SECRET
			zagraj("kop", 3.5, 0.6, 0, nil, za + 0.86)
			zagraj("kop", 3, 0.68, 0, nil, za + 1.08)
		end
	elseif co == "swit" then -- przed DIVINE: fanfara MYTHIC cichnie i coś jeszcze się wspina
		przycisz(0.25)
		swit(za)
	elseif co == "tasma" then -- jedno tyknięcie przesuwającej się taśmy
		zagraj("ton", 0.22 + 0.10 * (u or 0), 1.5 * 2 ^ (u or 0.7), 0, 0.05, za)
	elseif co == "wynik" then -- bańka pęka; fanfara rusza dopiero z lądowaniem zwierzaka, więc go nie zagłusza
		zagraj("skok", 0.9, 1.6, 0, 0.12, za)
		if os.clock() - bohaterOd < 9 then return end -- bohater filmu ma własną muzykę
		if n >= 7 and krotki("wynik" .. math.min(n, 8), 0.70, 1, za + 0.27) then return end
		if not krotki("wynik" .. klasa, 0.40 + 0.06 * klasa, 1, za + 0.27) then nuty(0.34 + 0.04 * klasa, 0.085, za + 0.27, { 1.335, 2, 2.67, 3.36, 4, 5.34 }, math.min(6, klasa + 1)) end
		if n >= 7 then nuty(0.20, 0.07, za + 0.45, if n == 7 then { 4, 5.04, 6 } else { 1, 1.5, 2, 3 }) end
	elseif co == "nadyma" then -- SMALL wciąga powietrze, coraz wyżej (0,42 s)
		krotki("wdech", 0.45, 0.72, za)
		for i = 0, 4 do zagraj("ton", 0.10 + 0.02 * i, 1.5 * 1.09 ^ i, 0, 0.05, za + 0.08 * i) end
	elseif co == "pyk" then -- SMALL: „pyk” i śmieszny zjazd w dół
		zagraj("ton", 0.42, 3.4, 0, 0.06, za)
		zagraj("skok", 0.8, 1.9, 0, 0.14, za)
		for i, x in { 2.8, 2.4, 2.05, 1.75 } do zagraj("ton", 0.22 - 0.03 * i, x, 0, 0.05, za + 0.05 + 0.055 * i) end
	elseif co == "laduje" then -- im rzadszy, tym cięższy
		przycisz(0.3, if n == 8 then "secret" else "divine") -- ogon fanfary ustępuje miejsca lądowaniu
		local nagrany = krotki("laduje", if n > 6 then 0.70 else 0.36 + 0.08 * klasa, 1.12 - 0.04 * klasa, za)
		zagraj("kop", (3.2 + 0.7 * klasa) * (if nagrany then 0.5 else 1), 1.15 - 0.06 * klasa, 0, nil, za)
		if klasa >= 3 then zagraj("huk", 0.05 * klasa, 2.0 - 0.15 * klasa, 0.04, 0.2 + 0.05 * klasa, za) end
		if not nagrany then zagraj("krok", 1.6 + 0.2 * klasa, 0.7, 0, 0.14, za) end
	elseif co == "nabiera" then -- „czy będzie jeszcze większy?”: przysiada, a nuty drżą i pną się; każdy szczebel zaczyna wyżej i trwa dłużej
		local ile = 3 + szcz
		krotki("wdech", 0.32 + 0.05 * szcz, math.max(0.40, 1.05 - 0.13 * szcz), za)
		for i = 0, ile - 1 do zagraj("ton", 0.07 + 0.09 * i / ile, 1.12 ^ (szcz - 1) * 1.07 ^ i, 0, 0.05, za + (0.18 + 0.07 * szcz) * i / ile) end
	elseif co == "rosnie" then -- wybija się w kolejną wielkość: coraz wyżej
		if not krotki("rosnie", 0.32 + 0.05 * szcz, 1.19 ^ (szcz - 1), za) then
			zagraj("skok", 0.7 + 0.12 * szcz, 0.8 + 0.15 * szcz, 0, 0.16, za)
			zagraj("ton", 0.30, 1.335 * 1.19 ^ szcz, 0, 0.10, za)
		end
	elseif co == "lomot" then -- spada całym ciężarem i pada nazwa: uderzenie coraz niżej, akord coraz wyżej
		if not krotki("lomot" .. nr, if szcz == 6 then 0.80 else 0.66 + 0.10 * nr, if szcz > 3 then 1.08 - 0.09 * (szcz - 3) else 1, za) then
			zagraj("kop", 6.5, 1.0 - 0.09 * szcz, 0, nil, za)
			zagraj("huk", 0.22 + 0.10 * nr, 1.45 - 0.16 * szcz, 0.04, 0.3 + 0.2 * szcz, za)
		end
		local w = 2 ^ (({ 0, 2, 4, 7, 9, 12 })[szcz] / 12)
		for i, x in { 1, 1.26, 1.5, 2 } do if i <= 2 + szcz // 2 then zagraj("ton", 0.15 + 0.02 * szcz, 1.335 * w * x, 0, nil, za + 0.03 + 0.045 * (i - 1)) end end
		if szcz == 4 then for i = 1, 3 do zagraj("krok", 2.2 - 0.4 * i, 0.55, 0.6 * i, 0.14, za + 0.07 * i) end -- TITANIC: pęka ziemia
		elseif szcz == 5 then nuty(0.15, 0.06, za + 0.25, { 4, 5.04, 6, 8 }) -- GALACTIC: gwiazdy
		elseif szcz == 6 then krotki("mythic", 0.68, 1.12, za + 0.05) end -- INFINITE: największy finał kapsuły
		for i = 1, ponad do nuty(0.13, 0.05, za + 0.30 + 0.16 * i, { 4 * 1.12 ^ i, 5.04 * 1.12 ^ i, 6 * 1.12 ^ i }) end -- za każdą wielkość ponad INFINITE jedna figura dzwonków wyżej
	elseif co == "wariant" then -- fala koloru; ile: 1 gold, 2 rainbow, 3 diamond, 4 emerald, 5 ruby, 6–10 amethyst … stellar
		local moc = math.clamp(n, 1, 5)
		if not krotki("wariant", 0.52 + 0.03 * moc, 0.94 + 0.03 * moc, za) then nuty(0.24, 0.045, za, { 1.5, 2, 2.52, 3, 4, 5.04 }) end
		if moc >= 4 then -- z ziemi wychodzą kryształy
			krotki("korona", 0.35 + 0.08 * moc, if moc == 5 then 0.89 else 1.12, za + 0.32)
			for i = 1, 2 * moc - 5 do zagraj("krok", 1.4, 1.2 + 0.15 * i, 0.6 * (i % 4), 0.08, za + 0.30 + 0.05 * i) end
		end
		for i = 1, math.clamp(n - 5, 0, 5) do nuty(0.11, 0.05, za + 0.36 + 0.07 * i, { ({ 4, 5.04, 6, 8, 10.08 })[i] }) end -- za każdy szczebel ponad RUBY jeden dzwonek wyżej
	elseif co == "skok" then
		zagraj("skok", 0.8, 1.15, 0, 0.25, za)
	end
end

---------------------------------------------------------------- Royal Orb: kule za Robux w sali tronowej króla (KulaKrola.luau; nazwy i chwile liczy KulaKrolaCzas.luau)
-- D.kula(co, nr) → true: dźwięk sceny poszedł; false: piątego nagrania nie ma i ekran gra podobny dźwięk zwykłej kapsuły (RobuxPokaz.luau, PODOBNE)
-- Muzyka jest w C: serce wspina się całymi tonami (C D E Fis Gis B), a rozwiązuje je dopiero fanfara (C-dur). Do ostatniego uderzenia nic nie zależy od klasy kuli.
-- Fanfara od LEGENDARY ma szczyt razem z koroną (0,50 s po lądowaniu), a SECRET zaczyna ciemno i rozjaśnia się dopiero z gestem na tronie (0,92 s).
-- Rzadsza klasa gra bogaciej i dłużej, a od MYTHIC już nie głośniej: żadna nie jest głośniejsza od fanfary SECRET z kapsuły i notatnika.
local KULA = { -- nagranie → siła
	kk_sala = 0.55, kk_staje = 0.70, kk_pochodnia = 0.40, kk_slup = 0.45, kk_orszak = 0.50, kk_kula = 0.60, kk_obrecz = 0.50,
	kk_serce1 = 0.60, kk_serce2 = 0.65, kk_serce3 = 0.70, kk_serce4 = 0.75, kk_serce5 = 0.80, kk_serce6 = 0.85,
	kk_peka3 = 0.55, kk_peka4 = 0.58, kk_duza5 = 0.72, kk_duza6 = 0.75, kk_duza7 = 0.75, kk_duza8 = 0.75,
	kk_brama = 0.70, kk_gasnie = 0.55, kk_zacmienie = 0.60, kk_oczy = 0.60, kk_ognik = 0.55, kk_cisza = 0.60,
	kk_kwiat = 0.70, kk_kwiat6 = 0.80, kk_kwiat7 = 0.80, kk_kwiat8 = 0.85,
	kk_tron3 = 0.72, kk_tron4 = 0.80, kk_tron5 = 0.95, kk_tron6 = 0.88, kk_tron7 = 0.74, kk_tron8 = 0.80,
	kk_korona = 0.60, kk_gest_panda = 0.65, kk_gest_pingwin = 0.60, kk_gest_wilk = 0.65, kk_gest_gryf = 0.70, kk_gest_pegaz = 0.70, kk_gest_kitsune = 0.70, kk_grupa = 0.80,
}
local szybkaKula = 0 -- która zwykła kula z kilku właśnie pęka: każda o ton wyżej, potem od nowa
function D.kula(co, nr) -- nr: numer uderzenia serca, pochodni albo ognika, klasa 3–8, a przy kk_gest id zwierzaka
	if not maPiate() then return false end
	scenaOd, cichoDo = os.clock(), math.max(cichoDo, os.clock() + 6)
	local n = if type(nr) == "number" then nr else 1
	local nazwa, szyb = co, 1
	if co == "kk_stop" then -- scena zeszła z ekranu albo zaraz zacznie się następna kula
		przycisz(0.2)
		cichoDo = os.clock()
		return true
	elseif co == "kk_pochodnia" then szyb = 1.12 ^ (n - 1)
	elseif co == "kk_obrecz" then szyb = ({ 1, 1.06, 0.94 })[math.clamp(n, 1, 3)]
	elseif co == "kk_serce" then nazwa = co .. math.clamp(n, 1, 6)
	elseif co == "kk_orszak" then szybkaKula = 0
	elseif co == "kk_peka" then
		nazwa, szyb = co .. math.clamp(n, 3, 4), 1.122 ^ (szybkaKula % 3)
		szybkaKula += 1
	elseif co == "kk_peka_duza" then -- ma własną krótką fanfarę: poprzednia robi jej miejsce
		przycisz(0.10, "kk_duza")
		nazwa = "kk_duza" .. math.clamp(n, 5, 8)
	elseif co == "kk_kula" then przycisz(0.25, "kk_duza")
	elseif co == "kk_gasnie" then przycisz(0.4, "kk_kula") -- razem z pochodniami gaśnie nuta kuli
	elseif co == "kk_ognik" then
		if n > 1 then return true end -- w nagraniu puszczonym przy pierwszym są wszystkie siedem
	elseif co == "kk_cisza" then -- wdech ucina wszystko, co grało; tylko ostatni ognik dogasa razem z nim
		przycisz(0.26, "kk_ognik")
		przycisz(0.05)
	elseif co == "kk_kwiat" then -- od MYTHIC każda klasa leci na tron po swojemu
		if n >= 6 then nazwa = co .. math.min(n, 8) else szyb = 1.06 ^ (math.max(n, 3) - 3) end
	elseif co == "kk_tron" then -- SKIP woła tylko tę chwilę, więc nic wcześniejszego nie może tu już grać
		przycisz(0.08)
		nazwa = co .. math.clamp(n, 3, 8)
	elseif co == "kk_gest" then nazwa = co .. "_" .. tostring(nr)
	elseif co == "kk_grupa" then przycisz(0.2, "kk_tron") end -- reszta zwierzaków ma własny akord
	krotki(nazwa, KULA[nazwa] or 0.6, szyb)
	return true
end

---------------------------------------------------------------- notatnik; klasa 1–8 = rzadkość skilla (przy kartce: barwa tej kartki)
-- D.notatnik(co, klasa, i); woła Interfejs/Ksiega.luau, każde dokładnie w chwili, w której to widać. Kolejno:
--   początek "budzi" | "skok" | "lapie" | "otwiera", a w notatnikach z własnym otwieraniem jeszcze nazwy z OTWARCIA; sceny najlepszych skilli: nazwy z NAJ (między „staje” a „godlo”); bęben "kartka" (szelest) | "barwa" (nuta, gdy zmienia się światło; i = 0: wspinaczka) | "staje";
--   "waha" (kartka drży w pół drogi; klasa: szczebel, z którego się wyrywa) | "cisza" (świat gaśnie) | "peka" (6: złoto pęka i z ciszy narasta pomruk; 7: czerwień pęka i wspina się świt);
--   strzał "wciaga" | "wybuch" | "godlo" (kostki zderzają się w godło) | "baner" | "litera" | "korona" (od MYTHIC: tabliczka siada na banerze);
--   SECRET (klasa zawsze 8): "rysa" (i 1–3) | "rozpad" | "wstecz" (i 1–15: strony lecą wstecz, 2 s) | "pytajnik" (i 1–3) | "zbiera" | "znak" (i 1–4), "cisza" po kartkach i przed wybuchem
--     chwile jednego sekretu: "cien" | "wieloryb" | "plusk" (ABYSS BREAKER), "platek" | "pedzel" (i 1–4) (SILENT LOTUS), "serce" (i 1–3) | "lapa" (GENESIS PAW),
--     "ksiezyc" (INFINITE DREAM), "olowek" (i 1–4) | "wstazka" | "zakladka" (FINAL CHAPTER)
--   finał "liczba" | "zarowki" | "final" | "ziemia" (i: która fala kostek) | "rekord" („BEST YET!”); "zamyka"
-- Napięcie rośnie wysokością i gęstością, a nie głośnością: szybkie kartki ledwo szeleszczą, dopiero wspinaczka śpiewa tą samą figurą co kapsuła, a przed wybuchem jest cisza.
-- Rzadszy skill brzmi bogaciej (więcej nut, głębszy wybuch), a tylko trochę głośniej. Naraz słychać najwyżej sześć dźwięków.
local NUTA_KLASY = { 1, 1.125, 1.26, 1.5, 1.68, 2, 2.25, 2.52 } -- każda rzadkość ma swoją nutę: światło i dźwięk wspinają się razem
local ZNAKI = { 1, 1.26, 1.5, 2 }
local DO_WYBUCHU = { 0.26, 0.30, 0.36, 0.42, 0.50, 0.74, 0.80, 0.62 } -- od prawdziwej barwy do wybuchu (FINAL.cisza w Notatnik.luau); „cisza” przychodzi 0,08 s po barwie, a w scenie najlepszego skilla (N.naj) dopiero 0,40 s przed wybuchem
local tykOd, nutaOd, barwaOd, cienOd = 0, 0, 0, -99
local STALE = { -- { co, siła, szybkość, od, długość, za ile }
	budzi = { { "krok", 0.8, 1.9, 0, 0.05 }, { "krok", 0.9, 2.1, 0.6, 0.05, 0.06 }, { "krok", 1.0, 2.3, 1.2, 0.05, 0.12 } }, -- drży pod pachą
	skok = { { "skok", 0.45, 1.35, 0, 0.22 } },
	lapie = { { "kop", 2.2, 1.5 }, { "krok", 0.8, 1.5, 0.6, 0.05, 0.07 }, { "krok", 1.0, 1.8, 1.2, 0.05, 0.13 } }, -- w łapkach i jeszcze się szarpie
	otwiera = { { "kop", 3.2, 1.9 }, { "krok", 1.5, 1.2, 0, 0.09 }, { "ton", 0.24, 1.26, 0, 0.14, 0.03 }, { "ton", 0.24, 1.88, 0, 0.18, 0.10 } }, -- klap i dwie nuty w górę
	wciaga = { { "swist", 1.8, 2.8, 0.5, 0.13 } }, -- literki wpadają do książki; milknie przed wybuchem
	zamyka = { { "kop", 2.0, 1.7 }, { "krok", 1.2, 1.0, 0, 0.09 }, { "ton", 0.18, 1.88, 0, 0.10, 0.16 }, { "ton", 0.18, 2.52, 0, 0.12, 0.26 } }, -- klap i światło wpada w kotka
}
-- Własne otwierania notatników (klient/NotatnikOtwarcia), chwile podają ich moduły. Zapis jak w POPISY; `wyzej`, `mocniej`: wysokość i siła kolejnych powtórek (i).
-- Pierwsze trzy notatniki otwiera się setki razy, więc grają ciszej niż klaśnięcie okładki. Nic tu nie zdradza, co wypadnie.
local OTWARCIA = {
	kopie = { "o_kopie", 0.42, 1, sam = true, { "kop", 2.2, 1.25 }, { "swist", 0.7, 1.9, 0.5, 0.20, 0.03 } }, -- 1 School: kopnięcie i świst w górę
	glowka = { "o_glowka", 0.40, 1, sam = true, { "kop", 1.6, 1.75 }, { "krok", 0.7, 2.2, 0.6, 0.05, 0.05 }, { "krok", 0.6, 2.5, 1.2, 0.05, 0.10 } },
	skrzyp = { "o_skrzyp", 0.42, 1, sam = true, wyzej = { 1, 1.12, 1.26 }, { "krok", 0.9, 0.70, 0.6, 0.12 }, { "ton", 0.06, 0.60, 0, 0.10 } }, -- 2 Leather: naciągana skóra
	klamra = { "o_klamra", 0.40, 1, sam = true, { "ton", 0.16, 3.4, 0, 0.08 }, { "krok", 1.2, 2.4, 0, 0.05 } },
	bicz = { "o_bicz", 0.45, 1, sam = true, { "swist", 0.9, 2.6, 0.5, 0.06 }, { "kop", 2.2, 2.6, 0, 0.06, 0.05 }, { "krok", 0.7, 1.7, 0.6, 0.06, 0.12 } },
	kamienie = { "o_kamienie", 0.42, 1, sam = true, { "huk", 0.16, 0.8, 0.04, 0.30 }, { "krok", 0.7, 0.8, 0, 0.09, 0.05 }, { "krok", 0.7, 0.9, 1.2, 0.09, 0.17 } }, -- 3 Ancient: ziemia dudni
	zapadka = { "o_zapadka", 0.38, 1, sam = true, wyzej = { 1, 1.122, 1.26, 1.498, 1.682, 2 }, { "kop", 1.3, 1.5, 0, 0.07 }, { "ton", 0.15, 1.26, 0, 0.12, 0.01 } }, -- sześć tabliczek, sześć nut
	pieczec = { "o_pieczec", 0.48, 1, sam = true, { "kop", 2.6, 1.2 }, { "huk", 0.18, 1.3, 0.04, 0.25 }, { "krok", 0.9, 2.2, 0.6, 0.05, 0.05 } },
	banka = { "o_banka", 0.55, 1, sam = true, { "swist", 0.4, 0.9, 0.5, 0.35 }, { "ton", 0.10, 1.5, 0, 0.18, 0.06 }, { "ton", 0.10, 1.9, 0, 0.20, 0.18 } }, -- 4 Pearl
	pazurek = { "o_pazurek", 0.70, 1, sam = true, { "ton", 0.20, 3.8, 0, 0.12 } }, -- „dzyń”, potem cisza
	peka_banka = { "o_peka_banka", 0.60, 1, sam = true, { "kop", 1.8, 2.6, 0, 0.05 }, { "woda", 0.45, 1.5, 0, 0.35, 0.02 } },
	pyk = { "o_pyk", 0.55, 1, sam = true, wyzej = { 1, 1.12, 1.26 }, { "skok", 0.35, 2.4, 0, 0.05 } },
	plask = { "o_plask", 0.55, 1, sam = true, { "krok", 1.5, 1.0, 0, 0.09 } }, -- razem z „lapie”
	zapala = { "o_zapala", 0.55, 1, sam = true, { "swist", 1.3, 0.8, 0.5, 0.12 }, { "huk", 0.18, 1.6, 0.04, 0.20 } }, -- 5 Molten
	meteor = { "o_meteor", 0.60, 1, sam = true, { "swist", 1.8, 1.7, 0.5, 0.18 } },
	uderza = { "o_uderza", 0.80, 1, sam = true, { "kop", 4.0, 0.8 }, { "huk", 0.36, 0.8, 0.04, 0.45 }, { "krok", 1.3, 0.8, 0, 0.09, 0.08 }, { "krok", 1.0, 1.0, 1.2, 0.09, 0.17 } },
	lawa = { "o_lawa", 0.60, 1, sam = true, { "huk", 0.22, 1.3, 0.04, 0.25 }, { "skok", 0.5, 0.9, 0, 0.20 } },
	parzy = { "o_parzy", 0.60, 1, sam = true, wyzej = { 1, 1.15 }, { "krok", 0.9, 2.6, 0.6, 0.05 }, { "swist", 0.6, 3.0, 0.5, 0.14, 0.02 } },
	bez_ciazenia = { "o_bez_ciazenia", 0.60, 1, sam = true, { "swist", 0.6, 0.6, 0.5, 0.40 }, { "ton", 0.10, 0.95, 0, 0.26 }, { "ton", 0.10, 1.42, 0, 0.20, 0.12 } }, -- 6 Cosmic
	pierscien = { "o_pierscien", 0.65, 1, sam = true, { "ton", 0.12, 1.9, 0, 0.10 }, { "ton", 0.12, 2.39, 0, 0.10, 0.08 }, { "ton", 0.12, 2.85, 0, 0.24, 0.16 } },
	zamiera = {}, -- celowa cisza
	ciazenie = { "o_ciazenie", 0.55, 1, sam = true, { "swist", 1.5, 2.4, 0.5, 0.11 } },
	tup = { "o_tup", 0.65, 1, sam = true, { "kop", 3.4, 0.85 }, { "krok", 0.8, 1.9, 0.6, 0.05, 0.10 }, { "krok", 0.7, 2.2, 1.2, 0.05, 0.16 } },
	zamarza = { "o_zamarza", 0.60, 1, sam = true, { "krok", 0.7, 2.5, 0, 0.05, 0.04 }, { "krok", 0.8, 2.8, 0.6, 0.05, 0.12 }, { "krok", 0.9, 3.1, 1.2, 0.05, 0.19 }, { "ton", 0.12, 3.8, 0, 0.12, 0.28 } }, -- 7 Frozen
	puk = { "o_puk", 0.60, 1, sam = true, wyzej = { 1, 1.06, 1.12 }, mocniej = { 0.75, 0.90, 1.10 }, { "kop", 2.6, 1.9, 0, 0.08 }, { "krok", 1.4, 2.2, 0, 0.05 }, { "ton", 0.14, 3.0, 0, 0.08, 0.01 } },
	chuch = { "o_chuch", 0.60, 1, sam = true, { "swist", 0.7, 0.75, 0.5, 0.26 } },
	lod_peka = { "o_lod_peka", 0.95, 1, sam = true, { "kop", 4.0, 1.5 }, { "huk", 0.34, 1.6, 0.04, 0.35 }, { "krok", 1.5, 2.4, 0, 0.05, 0.03 }, { "krok", 1.3, 2.8, 0.6, 0.05, 0.09 }, { "ton", 0.18, 3.8, 0, 0.16, 0.02 }, { "ton", 0.16, 5.1, 0, 0.22, 0.09 } },
	paski = { "o_paski", 0.55, 1, sam = true, { "ton", 0.10, 2.4, 0, 0.04 }, { "ton", 0.10, 3.0, 0, 0.04, 0.05 }, { "ton", 0.10, 3.8, 0, 0.04, 0.10 } }, -- 8 Neon
	skan = { "o_skan", 0.60, 1, sam = true, wyzej = { 1, 2 }, mocniej = { 0.85, 1.15 }, { "swist", 0.8, 1.3, 0.5, 0.30 }, { "ton", 0.10, 1.9, 0, 0.10 }, { "ton", 0.10, 2.39, 0, 0.10, 0.08 }, { "ton", 0.10, 2.85, 0, 0.12, 0.16 } },
	na_wylot = { "o_na_wylot", 0.65, 1, sam = true, { "swist", 0.9, 2.6, 0.5, 0.12 }, { "ton", 0.12, 1.12, 0, 0.08, 0.02 } },
	zaklocenie = { "glitch", 0.40, 1.9, sam = true, { "ton", 0.16, 0.63, 0, 0.05 }, { "ton", 0.16, 2.7, 0, 0.03, 0.05 }, { "ton", 0.16, 0.80, 0, 0.05, 0.08 } },
	prawdziwa = { "o_prawdziwa", 0.70, 1, sam = true, { "kop", 3.6, 1.0 }, { "ton", 0.24, 1.9, 0, 0.16, 0.01 } }, -- obraz staje się książką i buczenie milknie
	ciezka = { "laduje", 0.55, 0.85, sam = true, { "kop", 4.2, 0.72 }, { "huk", 0.34, 0.8, 0.04, 0.40 }, { "krok", 1.2, 0.8, 0, 0.09, 0.07 } },
	wzlot = { "o_wzlot", 0.60, 1, sam = true, { "swist", 1.3, 1.5, 0.5, 0.28 } }, -- 9 Divine; chóru tu nie ma, bo ten należy do MYTHIC i DIVINE
	swiatlo = { "o_swiatlo", 0.60, 1, sam = true, { "ton", 0.12, 1.5, 0, 0.30 }, { "ton", 0.12, 1.9, 0, 0.30, 0.08 }, { "ton", 0.12, 2.25, 0, 0.36, 0.16 } },
	macha = { "macha", 0.55, 0.80, sam = true, wyzej = { 1, 0.94, 0.88 }, { "swist", 1.1, 0.8, 0.5, 0.24 }, { "skok", 0.3, 0.6, 0, 0.18 } },
	wieniec = { "o_pierscien", 0.45, 1.26, sam = true, { "o_pierscien", 0.45, 1.68, 0, nil, 0.19 }, { "ton", 0.12, 1.9, 0, 0.12 }, { "ton", 0.12, 2.25, 0, 0.12, 0.09 }, { "ton", 0.12, 2.85, 0, 0.12, 0.18 }, { "ton", 0.14, 3.8, 0, 0.30, 0.27 } },
	sklada = { "macha", 0.28, 1.5, sam = true, { "macha", 0.24, 1.7, 0, nil, 0.12 }, { "swist", 0.8, 1.4, 0.5, 0.14 }, { "krok", 0.8, 0.9, 0, 0.09, 0.12 } },
	chlup = { "o_chlup", 0.65, 1, sam = true, { "woda", 0.6, 1.2, 0, 0.35 }, { "kop", 2.0, 0.8, 0, 0.08 } }, -- 10 Haunted
	bulgot = { "o_pyk", 0.55, 0.72, sam = true, { "o_pyk", 0.55, 0.90, 0, nil, 0.06 }, { "o_pyk", 0.50, 1.12, 0, nil, 0.11 }, { "kop", 0.9, 2.0, 0, 0.05, 0.02 }, { "kop", 0.9, 2.4, 0, 0.05, 0.07 }, { "kop", 0.9, 2.9, 0, 0.05, 0.12 } },
	duszki = { "o_duszki", 0.70, 1, sam = true, { "skok", 0.7, 1.5, 0, 0.20 }, { "ton", 0.16, 2.0, 0, 0.12, 0.03 }, { "ton", 0.16, 2.52, 0, 0.16, 0.12 } },
	szarpie = { "o_szarpie", 0.65, 1, sam = true, wyzej = { 1, 1.30, 1.12 }, { "swist", 0.6, 1.4, 0.5, 0.12 }, { "skok", 0.4, 1.8, 0, 0.14, 0.02 } }, -- na zmianę dwa głosy
	wytrzeszcz = { "o_pyk", 0.95, 0.80, sam = true, { "skok", 0.6, 2.4, 0, 0.12 }, { "ton", 0.18, 3.0, 0, 0.08, 0.03 } },
	uciekaja = { "o_uciekaja", 0.60, 1, sam = true, { "swist", 1.2, 2.3, 0.5, 0.42 }, { "ton", 0.14, 3.0, 0, 0.09 }, { "ton", 0.14, 3.57, 0, 0.09, 0.08 }, { "ton", 0.12, 4.24, 0, 0.12, 0.16 } }, -- w nagraniu jest też mlaśnięcie gluta przy „otwiera”
	unosi = { "g_iskry", 0.40, 1.5, sam = true, { "swist", 0.6, 1.1, 0.5, 0.26 } }, -- 11 Dragon
	smok = { "o_smok", 0.65, 1, sam = true, { "huk", 0.28, 0.6, 0.04, 0.45 }, { "swist", 1.2, 0.7, 0.5, 0.35 } },
	przelot = { "macha", 0.85, 0.58, sam = true, { "swist", 2.2, 0.55, 0.5, 0.45 }, { "huk", 0.24, 0.5, 0.04, 0.40, 0.05 } },
	owija = { "g_zwija", 0.50, 1.3, sam = true, { "krok", 0.9, 1.6, 0, 0.06 }, { "krok", 0.9, 1.9, 1.2, 0.06, 0.11 }, { "krok", 1.0, 2.1, 0, 0.06, 0.19 }, { "krok", 1.0, 2.4, 1.2, 0.06, 0.25 } },
	sciska = { "o_klamra", 0.50, 0.84, { "kop", 3.4, 0.80, 0, 0.12 }, { "krok", 1.2, 0.8, 0, 0.08 } }, -- krótko, bo zaraz potem jest cisza przed „oczy”
	oczy = { "o_oczy", 0.85, 1, sam = true, { "huk", 0.42, 0.45, 0.04, 0.50 }, { "ton", 0.28, 0.95, 0, 0.30 }, { "ton", 0.24, 1.42, 0, 0.30, 0.02 } },
	wacha = { "o_niuch", 0.60, 1, sam = true, { "o_niuch", 0.60, 1.12, 0, nil, 0.15 }, { "swist", 0.6, 1.6, 0.5, 0.07 }, { "krok", 0.4, 2.6, 0, 0.04, 0.15 } },
	platki = { "g_platki", 0.55, 1.15, sam = true, { "ton", 0.10, 3.8, 0, 0.12 }, { "ton", 0.10, 3.38, 0, 0.12, 0.09 }, { "ton", 0.10, 2.85, 0, 0.12, 0.18 }, { "ton", 0.10, 2.25, 0, 0.16, 0.30 } },
	uznaje = { "o_uznaje", 0.65, 1, sam = true, { "ton", 0.16, 1.9, 0, 0.12 }, { "ton", 0.16, 2.39, 0, 0.18, 0.08 } },
	-- stara kartka, nagroda za 77 goli (Kartka.luau): wiatr przynosi ją prosto w pyszczek, a czerwona kreska z rysunku ożywa, przyciąga oderwaną połowę i zszywa ją z górną
	kartka_wiatr = { "rt_wiatr", 0.60, 1, sam = true, { "swist", 0.5, 0.8, 0.5, 0.50 }, { "krok", 0.5, 2.2, 0, 0.05, 0.45 }, { "krok", 0.6, 2.4, 0.6, 0.05, 0.62 }, { "krok", 0.7, 2.2, 1.2, 0.05, 0.77 }, { "krok", 0.8, 2.4, 0, 0.05, 0.90 }, { "krok", 0.9, 2.2, 0.6, 0.05, 1.02 }, { "krok", 1.0, 2.4, 1.2, 0.05, 1.13 } },
	kartka_plask = { "rt_plask", 0.75, 1, sam = true, { "kop", 2.2, 1.9, 0, 0.08 }, { "krok", 1.4, 1.5, 0, 0.09 } },
	kartka_odkleja = { "rt_odkleja", 0.60, 1, sam = true, { "skok", 0.3, 1.6, 0, 0.10 }, { "krok", 0.9, 2.4, 0, 0.05, 0.26 } },
	kartka_prostuje = { "rt_prostuje", 0.60, 1, sam = true, { "krok", 0.9, 1.9, 0, 0.06 }, { "krok", 1.2, 1.6, 0.6, 0.08, 0.12 } },
	nitka_zyje = { "rt_zyje", 0.65, 1, sam = true, { "ton", 0.08, 1.68, 0, 0.08 }, { "ton", 0.09, 2.0, 0, 0.07, 0.30 }, { "ton", 0.10, 2.24, 0, 0.07, 0.38 }, { "ton", 0.11, 2.52, 0, 0.07, 0.46 }, { "ton", 0.12, 3.0, 0, 0.10, 0.54 } },
	nitka_smig = { "rt_smig", 0.70, 1, sam = true, { "swist", 1.6, 2.2, 0.5, 0.26 } },
	kartka_dol = { "rt_dol", 0.75, 1, sam = true, { "ton", 0.12, 0.84, 0, 0.10 }, { "swist", 0.9, 1.2, 0.4, 0.40, 0.10 }, { "krok", 1.2, 1.5, 0, 0.08, 0.58 } },
	nitka_scieg = { "rt_scieg", 0.75, 1, sam = true, wyzej = { 1, 1.1225, 1.2599, 1.4983, 1.6818 }, { "krok", 0.8, 2.6, 0, 0.04 }, { "ton", 0.16, 1.0, 0, 0.14, 0.03 } }, -- pięć ściegów: C D E G A
	nitka_pisze = { "rt_pisze", 0.80, 1, sam = true, { "ton", 0.08, 1.0, 0, 0.05 }, { "ton", 0.09, 1.26, 0, 0.05, 0.12 }, { "ton", 0.10, 1.5, 0, 0.05, 0.24 }, { "ton", 0.11, 2.0, 0, 0.05, 0.35 }, { "ton", 0.12, 2.52, 0, 0.10, 0.47 } },
	nitka_kokarda = { "rt_kokarda", 0.85, 1, sam = true, { "swist", 0.7, 2.6, 0.5, 0.07 }, { "swist", 0.8, 3.0, 0.5, 0.07, 0.085 }, { "ton", 0.18, 1.5, 0, 0.12, 0.17 }, { "ton", 0.20, 2.0, 0, 0.30, 0.19 } }, -- dwa ucha i węzeł
}
-- Własne sceny najlepszych skilli (klient/NotatnikNajlepsze): od zatrzymania bębna do godła, chwile podają ich moduły. Zapis jak w OTWARCIA; `gasi`: figura awansu milknie, bo zaczyna się scena;
-- `ucina`: w tej chwili milknie wszystko inne. `miejsce`: fanfara MYTHIC cichnie do tylu razy, żeby było słychać ten dźwięk. Chwile „W+0” (wybuch, peka, supernowa) grają razem z fanfarą klasy, więc są o połowę ciszej.
local NAJ = {
	naj_smok_tusz = { "naj_smok_tusz", 0.70, 1, sam = true, gasi = true, { "woda", 0.30, 0.6, 0, 0.40 }, { "skok", 0.3, 0.7, 0, 0.12, 0.08 } }, -- Inkborn Dragon
	naj_smok_pedzel = { "naj_smok_pedzel", 0.85, 1, sam = true, { "swist", 1.6, 1.6, 0.5, 0.26 } },
	naj_smok_lot = { "naj_smok_lot", 0.95, 1, sam = true, { "swist", 2.0, 0.6, 0.3, 0.80 }, { "huk", 0.20, 0.6, 0.04, 0.60 } },
	naj_smok_ryk = { "naj_smok_ryk", 1.20, 1, sam = true, { "huk", 0.50, 0.55, 0.04, 0.55 }, { "kop", 4.0, 0.6 }, { "ton", 0.24, 0.50, 0, 0.40 } },
	naj_smok_nur = { "naj_smok_nur", 0.85, 1, sam = true, { "woda", 0.60, 1.2, 0, 0.30 }, { "kop", 3.0, 0.8 } },
	naj_smok_wybuch = { "naj_smok_wybuch", 0.60, 1, sam = true, { "woda", 0.50, 0.8, 0, 0.70 } },
	naj_lod_mroz = { "o_zamarza", 0.70, 0.85, sam = true, gasi = true, { "krok", 0.7, 2.5, 0, 0.05, 0.04 }, { "krok", 0.8, 2.8, 0.6, 0.05, 0.14 }, { "krok", 0.9, 3.1, 1.2, 0.05, 0.23 }, { "ton", 0.12, 3.8, 0, 0.12, 0.32 } }, -- Frostbite
	naj_lod_para = { "o_chuch", 0.55, 0.9, sam = true, { "swist", 0.6, 0.75, 0.5, 0.26 } },
	naj_lod_start = { "naj_lod_start", 0.85, 1, sam = true, { "kop", 2.4, 1.6 }, { "krok", 1.2, 2.4, 0, 0.05, 0.02 } },
	naj_lod_spirala = { "naj_lod_spirala", 0.90, 1, sam = true, { "swist", 1.4, 0.9, 0.2, 0.85 }, { "ton", 0.08, 1.5, 0, 0.10, 0.10 }, { "ton", 0.08, 2.0, 0, 0.10, 0.35 }, { "ton", 0.09, 3.0, 0, 0.12, 0.60 } },
	naj_lod_spada = { "naj_lod_spada", 1.00, 1, sam = true, { "swist", 2.0, 1.4, 0.5, 0.30 } },
	naj_lod_uderza = { "naj_lod_uderza", 1.20, 1, sam = true, { "kop", 5.0, 0.8, 0, 0.14 }, { "huk", 0.50, 1.0, 0.04, 0.12 } }, -- urwane w pół
	naj_lod_stop = { "naj_lod_stop", 0.75, 1, sam = true, ucina = true, { "ton", 0.10, 3.8, 0, 0.30 } },
	naj_lod_trzask = { "naj_lod_trzask", 0.95, 1, sam = true, { "krok", 1.8, 2.8, 0, 0.05 } },
	naj_lod_peka = { "naj_lod_peka", 0.50, 1, sam = true, { "krok", 1.5, 2.4, 0, 0.06, 0.03 }, { "ton", 0.16, 5.1, 0, 0.22, 0.05 } },
	naj_lod_korona = { "naj_lod_korona", 0.65, 1, sam = true, { "ton", 0.14, 2.0, 0, 0.14 }, { "ton", 0.14, 2.52, 0, 0.14, 0.07 }, { "ton", 0.14, 3.0, 0, 0.14, 0.14 }, { "ton", 0.14, 4.0, 0, 0.30, 0.21 } },
	naj_feniks_zar = { "naj_feniks_zar", 0.80, 1, sam = true, gasi = true, { "swist", 0.5, 2.6, 0.5, 0.40 } }, -- Phoenix
	naj_feniks_serce = { { "kop", 2.6, 0.62 } },
	naj_feniks_apsik = { "naj_feniks_apsik", 0.65, 1, sam = true, { "skok", 0.5, 2.0, 0, 0.06 }, { "swist", 1.2, 3.0, 0.5, 0.12, 0.08 } },
	naj_feniks_krzyk = { "naj_feniks_krzyk", 0.95, 1, sam = true, { "huk", 0.50, 1.0, 0.04, 0.50 }, { "ton", 0.22, 3.0, 0, 0.30 }, { "ton", 0.20, 3.57, 0, 0.30, 0.03 } },
	naj_feniks_skrzydla = { "macha", 0.85, 0.62, sam = true, { "swist", 2.0, 0.6, 0.5, 0.30 } },
	naj_feniks_nur = { "o_meteor", 0.70, 0.85, sam = true, { "swist", 1.8, 1.4, 0.5, 0.22 } },
	naj_feniks_uderza = { "naj_feniks_uderza", 0.85, 1, sam = true, { "kop", 4.2, 0.72 }, { "huk", 0.30, 0.9, 0.04, 0.22 } },
	naj_feniks_wybuch = { "naj_feniks_wybuch", 0.45, 1, sam = true, { "swist", 3.0, 0.5, 0.5, 0.70, 0.25 } },
	naj_feniks_herb = { "naj_feniks_herb", 0.42, 1, sam = true, { "swist", 1.0, 0.8, 0.5, 0.20 }, { "ton", 0.12, 1.5, 0, 0.30, 0.03 }, { "ton", 0.12, 1.89, 0, 0.30, 0.06 }, { "ton", 0.12, 2.24, 0, 0.36, 0.09 } },
	naj_lew_niebo = { "naj_lew_niebo", 0.75, 1, sam = true, gasi = true, { "huk", 0.20, 0.45, 0.04, 0.40 } }, -- Supernova Lion
	naj_lew_gwiazda = { "naj_lew_gwiazda", 0.65, 1, sam = true, wyzej = { 1, 1.125, 1.26, 1.5, 1.68, 2, 2.25 }, { "ton", 0.12, 1.9, 0, 0.12 } },
	naj_lew_oczy = { "naj_lew_oczy", 0.80, 1, sam = true, { "ton", 0.24, 0.95, 0, 0.12 }, { "ton", 0.24, 1.0, 0, 0.16, 0.10 }, { "kop", 2.4, 0.7 } },
	naj_lew_ryk = { "naj_lew_ryk", 1.25, 1, sam = true, { "huk", 0.55, 0.5, 0.04, 0.60 }, { "kop", 4.0, 0.6 }, { "ton", 0.24, 0.53, 0, 0.45 } },
	naj_lew_zapada = { "zbiera", 0.70, 1.05, sam = true, { "swist", 2.4, 1.6, 0.5, 0.36 } },
	naj_lew_punkt = { "o_pazurek", 0.60, 1, sam = true, { "ton", 0.16, 3.8, 0, 0.14 } },
	naj_lew_supernowa = { "naj_lew_supernowa", 0.42, 1, sam = true, { "huk", 0.40, 0.4, 0.04, 1.00, 0.25 } },
	naj_lew_grzywa = { "naj_lew_grzywa", 0.50, 1, sam = true, { "ton", 0.10, 1.5, 0, 0.12, 0.03 }, { "ton", 0.10, 2.0, 0, 0.12, 0.12 }, { "ton", 0.10, 3.0, 0, 0.20, 0.21 } },
	naj_cien_mrok = { "naj_lew_niebo", 0.65, 1.3, sam = true, gasi = true, { "huk", 0.18, 0.5, 0.04, 0.30 } }, -- Thousand Shadows
	naj_cien_oczy = { "o_pyk", 0.32, 1.3, sam = true, { "skok", 0.25, 2.4, 0, 0.05 } },
	naj_cien_hop = { "naj_cien_hop", 0.70, 1, sam = true, wyzej = { 1, 1.125, 1.26, 1.335, 1.5, 1.68, 1.89, 2, 2.25 }, { "skok", 0.5, 1.2, 0, 0.10 } },
	naj_cien_bieg = { "naj_cien_bieg", 0.85, 1, sam = true, { "krok", 0.8, 1.6, 0, 0.05 }, { "krok", 0.8, 1.9, 0.6, 0.05, 0.13 }, { "krok", 0.9, 1.7, 1.2, 0.05, 0.25 }, { "krok", 0.9, 2.0, 0, 0.05, 0.36 },
		{ "krok", 1.0, 1.8, 0.6, 0.05, 0.46 }, { "krok", 1.0, 2.1, 1.2, 0.05, 0.55 }, { "krok", 1.1, 1.9, 0, 0.05, 0.63 } },
	naj_cien_wskok = { "naj_cien_wskok", 0.75, 1, sam = true, wyzej = { 1.5, 1.41, 1.335, 1.26, 1.125, 1, 0.94, 0.84, 0.75 }, { "skok", 0.5, 1.1, 0, 0.06 } },
	naj_cien_cisza = { ucina = true, { "ton", 0.05, 4.0, 0, 0.40 } },
	naj_cien_mrug = { "o_pyk", 0.30, 1.6, sam = true, { "skok", 0.22, 2.6, 0, 0.05 } },
	naj_cien_wybuch = { "naj_cien_wybuch", 0.48, 1, sam = true, { "skok", 0.6, 1.5, 0, 0.20, 0.25 } },
	naj_cien_chor = { "naj_cien_chor", 0.80, 1, sam = true, { "skok", 0.7, 1.26, 0, 0.20 }, { "ton", 0.14, 1.5, 0, 0.30 }, { "ton", 0.14, 2.0, 0, 0.30, 0.03 }, { "ton", 0.14, 2.52, 0, 0.36, 0.06 } },
	naj_smoki_luski = { "naj_smoki_luski", 0.80, 1, sam = true, gasi = true, { "krok", 0.8, 1.9, 0, 0.05 }, { "krok", 0.9, 2.1, 0.6, 0.05, 0.09 }, { "krok", 1.0, 2.3, 1.2, 0.05, 0.18 }, { "krok", 1.0, 2.5, 0, 0.05, 0.27 } }, -- Twin Dragons
	naj_smoki_oczy = { "o_oczy", 0.60, 1.15, sam = true, { "huk", 0.30, 0.5, 0.04, 0.40 }, { "ton", 0.22, 0.95, 0, 0.25 } },
	naj_smoki_strzal = { "naj_smoki_strzal", 0.90, 1, sam = true, { "swist", 2.4, 0.7, 0.3, 0.90 }, { "kop", 3.0, 0.9 } },
	naj_smoki_ryk = { "naj_smoki_ryk", 1.10, 1, sam = true, { "huk", 0.50, 0.5, 0.04, 0.60 }, { "kop", 4.0, 0.6 }, { "ton", 0.24, 0.50, 0, 0.40 } },
	naj_smoki_cios = { "naj_smoki_cios", 0.72, 1, sam = true, { "kop", 5.0, 0.75 }, { "huk", 0.40, 0.8, 0.04, 0.35 } },
	naj_smoki_wir = { "naj_smoki_wir", 0.85, 1, sam = true, { "swist", 2.2, 1.2, 0.3, 0.60 } },
	naj_smoki_wybuch = { "naj_smoki_wybuch", 0.42, 1, sam = true, { "swist", 3.0, 0.5, 0.5, 0.70, 0.25 } },
	naj_smoki_straz = { "naj_smoki_straz", 0.70, 1, sam = true, { "kop", 3.0, 0.8 }, { "kop", 3.0, 0.9, 0, nil, 0.10 } },
	naj_smoki_ryk2 = { "naj_smoki_ryk", 0.70, 1.1, sam = true, { "huk", 0.35, 0.6, 0.04, 0.50 }, { "kop", 3.0, 0.7 } },
	naj_szachy_plansza = { "naj_szachy_plansza", 0.85, 1, sam = true, gasi = true, { "krok", 1.0, 1.4, 0, 0.05 }, { "krok", 1.0, 1.6, 0.6, 0.05, 0.08 }, { "krok", 1.1, 1.8, 1.2, 0.05, 0.16 }, { "krok", 1.1, 2.0, 0, 0.05, 0.24 } }, -- Royal Checkmate
	naj_szachy_hop = { "naj_cien_hop", 0.80, 0.9, sam = true, { "skok", 0.5, 1.3, 0, 0.12 } },
	naj_szachy_figura = { "naj_szachy_figura", 0.85, 1, sam = true, wyzej = { 1, 1.06, 1.12, 1.19, 1.26, 1.335 }, { "kop", 3.4, 0.9, 0, 0.12 }, { "krok", 1.4, 0.8, 0, 0.09 } },
	naj_szachy_cien = { "naj_szachy_cien", 0.85, 1, sam = true, { "swist", 1.6, 1.0, 0.5, 0.36 } },
	naj_szachy_mat = { "naj_szachy_mat", 1.10, 1, sam = true, { "kop", 6.0, 0.6 }, { "huk", 0.55, 0.6, 0.04, 0.80 }, { "ton", 0.30, 0.667 }, { "ton", 0.30, 1.335, 0, nil, 0.03 } },
	naj_szachy_domino = { "naj_szachy_domino", 0.80, 1, sam = true, { "krok", 1.2, 1.2, 0, 0.07 }, { "krok", 1.2, 1.35, 0.6, 0.07, 0.08 }, { "krok", 1.2, 1.5, 1.2, 0.07, 0.15 }, { "krok", 1.2, 1.65, 0, 0.07, 0.21 }, { "krok", 1.2, 1.8, 0.6, 0.07, 0.27 } },
	naj_szachy_zwija = { "g_zwija", 0.75, 1.1, sam = true, { "swist", 1.6, 1.8, 0.5, 0.35 } },
	naj_szachy_wybuch = { "naj_szachy_wybuch", 0.38, 1, sam = true, { "krok", 1.5, 0.8, 0, 0.12, 0.25 } },
	naj_rydwan_wschod = { "naj_rydwan_wschod", 0.85, 1, sam = true, gasi = true, { "swist", 0.9, 0.6, 0.3, 0.60 }, { "ton", 0.12, 1.0, 0, 0.30, 0.10 }, { "ton", 0.12, 1.335, 0, 0.30, 0.35 } }, -- Solar Chariot
	naj_rydwan_wyskok = { "naj_rydwan_wyskok", 0.90, 1, sam = true, { "swist", 2.4, 1.2, 0.5, 0.26 }, { "kop", 3.0, 0.9 } },
	naj_rydwan_rzenie = { "naj_rydwan_rzenie", 0.95, 1, sam = true, { "ton", 0.24, 3.0, 0, 0.16 }, { "ton", 0.24, 2.52, 0, 0.20, 0.14 } },
	naj_rydwan_cwal = { "naj_rydwan_cwal", 1.00, 1, sam = true, { "kop", 2.4, 1.0 }, { "kop", 2.6, 1.1, 0, nil, 0.10 }, { "kop", 2.8, 1.0, 0, nil, 0.20 }, { "kop", 3.0, 1.1, 0, nil, 0.29 }, { "swist", 1.8, 0.9, 0.5, 0.40 } },
	naj_rydwan_nad = { "naj_rydwan_nad", 1.00, 1, sam = true, { "swist", 3.0, 0.8, 0.5, 0.45 } },
	naj_rydwan_moneta = { "naj_rydwan_moneta", 1.05, 1, sam = true, { "ton", 0.12, 3.0, 0, 0.06 }, { "ton", 0.12, 3.2, 0, 0.06, 0.12 }, { "ton", 0.12, 3.4, 0, 0.05, 0.22 }, { "ton", 0.12, 3.6, 0, 0.04, 0.30 }, { "ton", 0.12, 3.8, 0, 0.04, 0.36 } },
	naj_rydwan_wybuch = { "naj_rydwan_wybuch", 0.30, 1, sam = true, { "swist", 3.0, 0.5, 0.5, 0.70, 0.25 } },
	naj_pociag_tory = { "naj_pociag_tory", 0.80, 1, sam = true, gasi = true, { "krok", 0.9, 1.9, 0, 0.05 }, { "krok", 0.9, 2.0, 0.6, 0.05, 0.08 }, { "krok", 1.0, 2.1, 1.2, 0.05, 0.16 }, { "krok", 1.0, 2.2, 0, 0.05, 0.24 } }, -- Bullet Express
	naj_pociag_dzwonek = { "naj_pociag_dzwonek", 0.75, 1, sam = true, { "ton", 0.22, 3.0, 0, 0.10 }, { "ton", 0.22, 2.52, 0, 0.10, 0.125 }, { "ton", 0.22, 3.0, 0, 0.10, 0.25 }, { "ton", 0.22, 2.52, 0, 0.10, 0.375 } },
	naj_pociag_swiatla = { "naj_pociag_swiatla", 0.85, 1, sam = true, { "huk", 0.24, 0.5, 0.04, 0.40 } },
	naj_pociag_wypada = { "naj_pociag_wypada", 0.80, 1, sam = true, { "ton", 0.50, 1.0, 0, 0.40 }, { "ton", 0.50, 1.26, 0, 0.40 }, { "huk", 0.45, 0.9, 0.04, 0.50 }, { "kop", 4.0, 0.8 } },
	naj_pociag_zwrotnica = { "naj_pociag_zwrotnica", 1.00, 1, sam = true, { "kop", 2.6, 2.2, 0, 0.06 }, { "krok", 1.6, 2.4, 0, 0.05, 0.05 } },
	naj_pociag_mija = { "naj_pociag_mija", 1.00, 1, sam = true, { "swist", 3.0, 0.9, 0.4, 0.55 }, { "huk", 0.24, 0.8, 0.04, 0.45 } },
	naj_pociag_nurek = { "naj_pociag_nurek", 0.85, 1, sam = true, { "skok", 0.6, 1.5, 0, 0.07 }, { "skok", 0.6, 1.3, 0, 0.07, 0.085 }, { "skok", 0.6, 1.15, 0, 0.07, 0.17 }, { "skok", 0.6, 1.0, 0, 0.07, 0.255 }, { "skok", 0.6, 0.9, 0, 0.08, 0.34 } },
	naj_pociag_para = { "o_chuch", 0.55, 1.2, sam = true, { "swist", 0.8, 0.9, 0.5, 0.26 } },
	naj_pociag_wybuch = { "naj_pociag_wybuch", 0.42, 1, sam = true, { "swist", 3.0, 0.5, 0.5, 0.70, 0.25 } },
	naj_skrzydla_wylot = { "naj_skrzydla_wylot", 0.75, 1, sam = true, gasi = true, { "krok", 0.30, 3.0, 0, 0.03 }, { "krok", 0.30, 3.3, 0.6, 0.03, 0.10 }, { "krok", 0.32, 3.0, 1.2, 0.03, 0.20 }, { "krok", 0.34, 3.3, 0, 0.03, 0.30 }, { "krok", 0.36, 3.0, 0.6, 0.03, 0.41 }, { "krok", 0.38, 3.3, 1.2, 0.03, 0.52 }, { "krok", 0.36, 3.0, 0, 0.03, 0.64 } }, -- Butterfly Effect
	naj_skrzydla_siada = { "naj_skrzydla_siada", 0.60, 1, sam = true, { "ton", 0.05, 4.0, 0, 0.12 } },
	naj_skrzydla_mach = { "naj_skrzydla_mach", 0.85, 1, sam = true, ucina = true, { "ton", 0.12, 4.0, 0, 0.06 }, { "ton", 0.12, 3.36, 0, 0.06, 0.07 }, { "ton", 0.16, 5.34, 0, 0.35, 0.14 } }, -- trzy malutkie nuty, ostatnia razem z machnięciem
	naj_skrzydla_podmuch = { "naj_skrzydla_podmuch", 1.15, 1, sam = true, { "swist", 3.0, 0.5, 0.5, 0.75 }, { "huk", 0.35, 0.55, 0.04, 0.60 } },
	naj_skrzydla_olbrzym = { "naj_skrzydla_olbrzym", 1.10, 1, sam = true, { "kop", 5.0, 0.6 }, { "huk", 0.50, 0.5, 0.04, 0.55 }, { "swist", 2.2, 0.7, 0.5, 0.30 } },
	naj_skrzydla_mruk = { "naj_skrzydla_mruk", 1.10, 1, sam = true, { "huk", 0.40, 0.42, 0.04, 0.50 } },
	naj_skrzydla_lyk = { "naj_skrzydla_lyk", 0.85, 1, sam = true, { "skok", 0.5, 0.9, 0, 0.07 }, { "skok", 0.5, 1.4, 0, 0.09, 0.11 } },
	naj_skrzydla_zamach = { "naj_skrzydla_zamach", 0.85, 1, sam = true, { "swist", 2.2, 1.5, 0.5, 0.30 } },
	naj_skrzydla_klask = { "naj_skrzydla_klask", 0.50, 1, sam = true, { "swist", 3.0, 0.5, 0.5, 0.70, 0.25 } },
	naj_skrzydla_godlo = { "naj_skrzydla_godlo", 0.45, 1, sam = true, miejsce = 0.6, { "ton", 0.14, 2.0, 0, 0.12 }, { "ton", 0.14, 1.68, 0, 0.12, 0.10 }, { "ton", 0.18, 2.67, 0, 0.45, 0.20 } }, -- ten sam motyw, wielki
	naj_skrzydla_oko = { "naj_skrzydla_oko", 0.75, 1, sam = true, { "ton", 0.14, 5.34, 0, 0.35 } },
	naj_skrzydla_podmuch2 = { "naj_skrzydla_podmuch", 0.40, 1.1, sam = true, { "swist", 1.4, 0.6, 0.5, 0.60 } }, -- olbrzym macha przy pełnej liczbie
}
local function staje6() -- bęben stanął na MYTHIC
	zagraj("kop", 5, 1.35)
	zagraj("huk", 0.5, 1.0, 0.04, 0.5)
	if not krotki("awans5", 1, 1.335) then nuty(0.45, 0.05, 0, { 2.67, 4, 5.34 }) end
end
function D.notatnik(co, klasa, i)
	scenaOd = os.clock()
	klasa = math.clamp(math.floor(tonumber(klasa) or 1), 1, 8)
	local do6 = math.min(klasa, 6) -- głośności i ciężar rosną do MYTHIC; wyżej różni się już sam dźwięk
	i = i or 0
	if co == "staje" or (co == "barwa" and i == 0) then barwaOd = os.clock() end
	if STALE[co] then
		for _, x in STALE[co] do zagraj(x[1], x[2], x[3], x[4], x[5], x[6]) end
	elseif OTWARCIA[co] or NAJ[co] then
		local d = OTWARCIA[co] or NAJ[co]
		if d.gasi then przycisz(0.6, "awans") elseif d.ucina then przycisz(0.04) end
		for _, o in if d.miejsce then drugie else {} do
			if o.krotki == "mythic" then glosnosc(o, o.a.Volume * d.miejsce, 0.03) end
		end
		local w, m = if d.wyzej then d.wyzej[math.clamp(i, 1, #d.wyzej)] else 1, if d.mocniej then d.mocniej[math.clamp(i, 1, #d.mocniej)] else 1
		wpis(d, m, w, w, 0)
	elseif co == "kartka" then -- i: która kartka; sam szelest
		if os.clock() - tykOd < 0.06 then return end -- przyspieszone kartki nie terkoczą
		tykOd = os.clock()
		zagraj("krok", 1.0, 1.7 + 0.05 * math.min(i, 12), 0.6 * (i % 4), 0.06)
	elseif co == "barwa" then -- i: która kartka na oślep, coraz pewniej; 0: szczebel wspinaczki, wyżej i dłużej
		if os.clock() - nutaOd < 0.06 then return end
		nutaOd = os.clock()
		if i > 0 then
			zagraj("ton", 0.09 + 0.010 * math.min(i, 7), 0.95 * NUTA_KLASY[klasa], 0, 0.07)
		elseif klasa == 6 then
			staje6() -- szósty szczebel w drodze do DIVINE brzmi dokładnie jak MYTHIC: nie wiadomo, że to nie koniec
		elseif klasa == 1 or klasa > 6 then
			zagraj("ton", 0.24 + 0.035 * do6, 1.9 * NUTA_KLASY[klasa], 0, 0.16)
		else
			awans(klasa, 0, 0.75)
		end
	elseif co == "waha" then -- drży coraz szybciej, a nuta czeka
		for i, s in { 0, 0.10, 0.18, 0.25, 0.31 } do
			zagraj("krok", 0.8 + 0.15 * i, 1.5 + 0.08 * i, 0.6 * (i % 4), 0.05, s)
			zagraj("ton", 0.07 + 0.02 * i, 0.95 * NUTA_KLASY[klasa] * (1 + 0.012 * i), 0, 0.05, s)
		end
	elseif co == "staje" then -- bęben stanął na prawdziwej rzadkości
		if klasa == 8 then -- wszystkie znaki wiszą w ciszy: jedno uderzenie serca
			if not krotki("serce", 0.9) then
				zagraj("kop", 3.5, 0.6)
				zagraj("kop", 3, 0.68, 0, nil, 0.21)
			end
			return
		end
		if klasa == 6 then return staje6() end
		zagraj("kop", 5, 1.35)
		if klasa == 1 then zagraj("ton", 0.34, 1.9, 0, 0.14)
		elseif klasa < 6 then awans(klasa, 0, 1)
		else
			zagraj("huk", 0.5, 0.9, 0.04, 0.5)
			if not krotki("awans7", 1) then nuty(0.45, 0.05, 0, { 3, 4, 5.34, 6 }) end
		end
	elseif co == "cisza" then -- „DAA” jeszcze wybrzmiewa, a ostatnie 0,05 s przed wybuchem nie gra nic
		przycisz(0.12, nil, (if klasa < 8 and os.clock() - barwaOd > 0.3 then 0.40 else DO_WYBUCHU[klasa] - 0.08) - 0.17)
	elseif co == "peka" and klasa >= 7 then
		przycisz(0.30) -- figura szóstego szczebla zdąży wybrzmieć
		zagraj("kop", 4, 1.4)
		swit(0)
	elseif co == "rysa" then -- coś jest nie tak: baner pęka, za każdym razem wyżej
		if not krotki("rysa", 0.55 + 0.10 * i, 0.84 + 0.12 * i) then
			zagraj("krok", 2.2, 1.5 + 0.2 * i, 0.6 * (i % 4), 0.08)
			zagraj("ton", 0.30, 1.89 * 1.12 ^ i, 0, 0.12)
		end
	elseif co == "rozpad" then -- zwykły wynik przestaje istnieć, a z nim jego muzyka
		przycisz(0.05)
		if not krotki("rozpad", 1) then
			zagraj("huk", 0.6, 0.8, 0.04, 1.2)
			zagraj("kop", 5, 0.8)
			nuty(0.26, 0.07, 0.05, { 4, 3, 2.24, 1.5, 1 })
		end
	elseif co == "wstecz" then -- czas się cofa: jeden długi, wspinający się dźwięk na wszystkie kartki i szelest każdej
		if i == 1 and not krotki("wstecz", 0.75) then zagraj("swist", 3, 0.5, 0.2, 1.9) end
		zagraj("krok", 0.9 + 0.03 * i, 2.3 - 0.06 * i, 0.6 * (i % 4), 0.05)
	elseif co == "pytajnik" then -- trzy złote „?”: nuty, które się nie rozwiązują
		if not krotki("pytajnik", 0.65, 1.19 ^ (i - 1)) then
			zagraj("ton", 0.34, 1.335 * 1.19 ^ (i - 1))
			zagraj("krok", 1.6, 0.9, 0, 0.1)
		end
	elseif co == "zbiera" then
		if not krotki("zbiera", 0.7) then zagraj("swist", 2.4, 1.6, 0.5, 0.36) end
	elseif co == "znak" then -- znak nazwy staje na środku: kocioł i misa, z każdym znakiem wyżej
		if not krotki("znak", 0.75 + 0.06 * i, ({ 0.75, 0.84, 1, 1.125 })[math.clamp(i, 1, 4)]) then
			zagraj("kop", 5 + 0.5 * i, 0.7 + 0.05 * i)
			zagraj("huk", 0.16 + 0.05 * i, 1.2, 0.04, 0.3)
			zagraj("ton", 0.40, 0.75 * ZNAKI[math.clamp(i, 1, 4)])
		end
	elseif co == "peka" then
		przycisz(0.05)
		zagraj("kop", 4, 1.1)
		if not krotki("peka", 0.95) then
			zagraj("huk", 0.55, 1.3, 0.04, 0.5)
			zagraj("swist", 5, 0.6, 0.5, 0.78, 0.05)
		end
	elseif co == "godlo" then
		if not krotki("godlo", if klasa > 6 then (if os.clock() - cienOd < 9 then 0.42 else 0.50) else 0.34 + 0.07 * do6, 1.12 - 0.04 * klasa) then
			for i, s in { 0, 0.035, 0.075 } do zagraj("krok", 1.1 + 0.4 * i, 1.6 - 0.2 * i, 0.6 * (i % 4), 0.08, s) end
			zagraj("kop", 3 + 0.4 * do6, 1.2, 0, nil, 0.075)
		end
	elseif co == "korona" then
		if not krotki("korona", 0.85, if klasa == 7 then 1.19 elseif klasa == 8 then 0.84 else 1) then
			zagraj("kop", 6, 0.85)
			nuty(0.35, 0.05, 0, { 2, 3, 4 })
		end
	elseif co == "cien" then -- ABYSS BREAKER: nad kotkiem przepływa olbrzym i śpiewa; ucisza go „cisza” po kartkach
		cienOd = os.clock()
		if not krotki("nb_cien", 0.75) then
			zagraj("huk", 0.26, 0.42, 0.04, 2.2)
			zagraj("ton", 0.30, 0.50, 0, 0.5, 0.30)
			zagraj("ton", 0.30, 0.42, 0, 0.6, 1.00)
		end
	elseif co == "wieloryb" then -- przebija taflę: woda i długi głos (zapas: trąba mamuta prawie oktawę niżej)
		if not krotki("nb_wieloryb", 0.78) then
			if not krotki("plusk", 0.55, 0.85) then zagraj("woda", 0.5, 0.9, 0, 0.7) end
			krotki("trabi", 0.40, 0.55, 0.08)
		end
	elseif co == "plusk" then -- cały wieloryb wraca do wody
		if not krotki("nb_plusk", 0.82) then
			if not krotki("plusk", 0.80, 0.62) then zagraj("woda", 0.7, 0.7, 0, 0.9) end
			zagraj("kop", 3.2, 0.60)
		end
	elseif co == "platek" then -- SILENT LOTUS: czerwony płatek dotyka czarnej wody, jedna kropla w ciszy. Rusza chwilę później, bo „cisza” przychodzi 0,02 s po nim i ucięłaby jego echo
		task.delay(0.03, function() if not krotki("nb_platek", 0.60) and not krotki("pytajnik", 0.26, 1.5) then zagraj("ton", 0.6, 3.0) end end)
	elseif co == "pedzel" then -- miękkie pociągnięcie, 0,36 s, z każdym znakiem ciut wyżej; kończy się uderzeniem „znak”
		if not krotki("nb_pedzel", 0.75, 0.95 + 0.05 * i) and not krotki("macha", 0.70, 0.92 + 0.05 * i) then zagraj("swist", 4, 1.7 + 0.1 * i, 0.5, 0.26) end
	elseif co == "serce" then -- GENESIS PAW: punkt światła bije coraz mocniej
		if not krotki("serce", 0.34 + 0.13 * i, 0.94 + 0.06 * i) then
			zagraj("kop", 2.4 + 0.6 * i, 0.6)
			zagraj("kop", 2.0 + 0.6 * i, 0.68, 0, nil, 0.21)
		end
	elseif co == "lapa" then -- cztery palce wyskakują co 0,10 s, każdy o stopień wyżej
		if not krotki("nb_lapa", 0.85) then nuty(0.55, 0.10, 0.11, { 2, 2.52, 3, 4 }) end
	elseif co == "ksiezyc" then -- INFINITE DREAM: wstaje księżyc-kot, senna pozytywka
		if not krotki("nb_ksiezyc", 0.80) then
			zagraj("ton", 0.60, 0.5, 0, nil, 0.03)
			zagraj("swist", 3.5, 0.6, 0.2, 0.9, 0.03)
		end
	elseif co == "olowek" then -- FINAL CHAPTER: ołówek pisze znak pięcioma pociągnięciami, 0,36 s
		if not krotki("nb_olowek", 0.80, 0.94 + 0.04 * i) then
			for k = 0, 4 do zagraj("krok", 3.0, 2.4 + 0.15 * (k % 2) + 0.05 * i, 0.6 * (k % 4), 0.05, 0.072 * k) end
		end
	elseif co == "wstazka" then
		if not krotki("nb_wstazka", 0.70) then zagraj("swist", 5, 1.3, 0.3, 0.9) end
	elseif co == "zakladka" then
		przycisz(1.1, "secret") -- książka się domyka: fanfara gaśnie i robi miejsce stukom ostatnich znaków
		if not krotki("nb_zakladka", 0.55) then
			zagraj("krok", 2.6, 1.1, 0, 0.1)
			zagraj("ton", 0.50, 1.5)
		end
	elseif co == "rekord" then -- „BEST YET!”: licznik szczęścia dobił do nowego rekordu
		if not krotki("nb_rekord", 0.65) then
			zagraj("kop", 2.2, 1.6)
			nuty(0.30, 0.06, 0, { 1.68, 2.24, 2.82, 3.36 })
		end
	elseif co == "ziemia" then
		zagraj("krok", 1.3 + 0.15 * do6, 1.0 - 0.05 * math.min(i, 6), 0.6 * (i % 4), 0.12)
		zagraj("kop", 1.4 + 0.35 * do6, 1.35 - 0.06 * math.min(i, 6))
	elseif co == "wybuch" then
		if klasa == 8 then tajna(0, if os.clock() - cienOd < 9 then 0.72 else nil) -- ABYSS BREAKER: zaraz po wybuchu z wody wyskakuje wieloryb i jego głos ma być na wierzchu
		elseif klasa == 7 then boska(0)
		elseif klasa == 6 then legenda(0)
		else
			zagraj("huk", 0.24 + 0.025 * klasa, 2.1 - 0.22 * klasa, 0.04, 0.30 + 0.10 * klasa)
			zagraj("kop", 6, 1.05)
			zagraj("swist", 5, 2.3, 0.5, 0.24) -- baner spada, a litery przelatują obok kamery; przy MYTHIC spada dopiero po 1,95 s
		end
	elseif co == "baner" then -- klocek uderza
		zagraj("kop", if klasa == 8 then 5.3 else 4.5 + 0.3 * do6, 0.95 - 0.04 * do6) -- przy SECRET pod spodem gra jeszcze fanfara
		zagraj("krok", 1.8, 0.7, 0, 0.12)
	elseif co == "litera" then -- i-ty znak wbija się w baner: nuta wyżej i stuk, ostatni najmocniej
		zagraj("ton", 0.36 + 0.02 * do6, 1.12 * ZNAKI[math.clamp(i, 1, 4)], 0, 0.22)
		zagraj("krok", 1.9, 1.15 + 0.08 * i, 0.6 * (i % 4), 0.09)
		if i == 4 then zagraj("kop", 3.0 + 0.4 * do6, 1.25) end
	elseif co == "liczba" then -- i: 0–1, jak blisko pełnej liczby
		zagraj("ton", 0.07 + 0.06 * i, 2.0 + 0.9 * i, 0, 0.04)
	elseif co == "zarowki" then -- mrugnięcie wszystkich naraz; pierwsze ginie w finale, więc gra dopiero od drugiego
		if i > 1 then zagraj("ton", 0.13, if i == 2 then 2.24 else 2.82, 0, 0.08) end
	elseif co == "final" then -- pełna liczba: tyle nut, ile wynosi klasa i jedna, od epickich z hukiem
		local nagrany = krotki("wynik" .. klasa, 0.34 + 0.06 * do6) or klasa > 6 and krotki("wynik6", 0.70, if klasa == 7 then 1.12 else 0.84)
		if not nagrany then nuty(0.34 + 0.03 * do6, 0.075, 0, { 1.12, 1.41, 1.68, 2.24, 2.82, 3.36 }, math.min(6, klasa + 1)) end
		if klasa >= 4 then zagraj("huk", 0.20 + 0.03 * (do6 - 3), 1.3 - 0.1 * (klasa - 4), 0.04, 0.45) end
		if klasa >= 5 and not nagrany then task.delay(0.55, nuty, 0.16, 0.15, 0, { 3.36, 2.24, 2.82, 3.78, 2.52, 3.36 }) end -- deszcz złota
	end
end

---------------------------------------------------------------- trybuny pełne kotów
-- Dwie pętle z drugiego nagrania: gwar (zawsze, gdy gracz jest na boisku) i doping (klap, klap, klap-klap-klap, „miau!”), który wchodzi razem z liczbą 0–1.
-- Tło ma być ledwo obecne: w scenie strzału gra o ponad połowę ciszej, a przed kopnięciem milknie, bo Kibice zbijają wtedy moc do zera.
-- W pliku pętla ma na końcu 0,6 s swojego początku. W tym czasie przejmuje ją drugi odtwarzacz, więc nic się nie przewija i nie ma szwu.
local ZAKLADKA = 0.6
local GWAR, DOPING = { nazwa = "trybuny_tlo", g = 0 }, { nazwa = "trybuny_doping", g = 0, rytm = true }
-- Klaskanie idzie w takt muzyki boiska: ze 120 uderzeń na minutę przyspiesza do jej tempa (przy 132 to 1,1 raza), a klapnięcie na „raz” wypada na początku taktu.
-- D.takt wpina init.client (Muzyka.takt). Gdy muzyki nie słychać (wyłączona, jeszcze niewczytana, bez numeru), pętla gra zwyczajnie, od początku i bez czekania.
local function rytm(w, kiedy) -- → ile sekund przed chwilą `kiedy` pętla powinna się była zacząć i jej szybkość
	local ile, cztery
	if w.rytm and D.takt then ile, cztery = D.takt(kiedy) end -- cztery: tyle trwają cztery takty muzyki; pętla też ma cztery
	local v = if cztery then (TORY2[w.nazwa][2] - ZAKLADKA) / cztery else 1
	if not ile or v < 0.9 or v > 1.2 then return 0, 1 end
	ile %= cztery / 4 -- klaskanie powtarza się co takt, więc wchodzimy zawsze w pierwszy: do końca pętli zostają co najmniej trzy
	return if cztery / 4 - ile < 0.005 then 0 else ile, v
end
local bylDoping, pilnuje, jekOd, hejOd = 0, false, -9, -9
local function staj(w)
	for _, o in { w.o or false, w.nast or false } do if o and o.petla == w then wycisz(o, 0.25) end end
	w.o, w.nast, w.g = nil, nil, 0
end
local function rusz(w, kiedy) -- nowy odtwarzacz pętli zaczyna jej początek w chwili `kiedy` zegara miksera
	local o = wolny(2)
	if not o then return nil end
	o.bilet += 1
	if o.zmiana then o.zmiana:Cancel() end
	o.petla = w
	o.a:Stop()
	local ile, v = rytm(w, kiedy)
	o.petlaOd, o.petlaV = kiedy - ile, v
	o.a.Volume, o.a.PlaybackSpeed, o.a.TimePosition = 0, v, TORY2[w.nazwa][1] + ile * v
	o.a:Play(kiedy)
	return o
end
local function warstwa(w, cel, dt)
	local t = TORY2[w.nazwa]
	if not t or (cel < 0.002 and w.g < 0.004) then
		if w.o then staj(w) end
		return
	end
	w.g += (cel - w.g) * (1 - math.exp(-dt * (if cel < w.g then 7 else 2.5)))
	local teraz2, dl = SoundService:GetMixerTime(), t[2] - ZAKLADKA
	if w.o and w.o.petla ~= w then w.o = nil end
	if w.nast and w.nast.petla ~= w then w.nast = nil end
	-- gdy następny przebieg jest już w drodze, zacięta klatka niczego nie urywa, tylko od razu go przejmuje
	if not w.o or not w.nast and teraz2 > w.od + (dl + ZAKLADKA) / w.v then -- start albo długa przerwa w klatkach
		staj(w)
		w.o = rusz(w, teraz2 + 0.2)
		if w.o then w.od, w.v = w.o.petlaOd, w.o.petlaV end
		return
	end
	local koniec = w.od + dl / w.v
	if w.rytm and not w.nast and koniec - teraz2 > 0.7 then
		local _, v = rytm(w, teraz2)
		if v ~= 1 and math.abs(v - w.v) > 0.001 then -- muzyka weszła w środku pętli: na jej rytm przechodzimy od razu, a nie dopiero po ośmiu sekundach
			koniec = teraz2 + 0.7
			w.od = koniec - dl / w.v
		end
	end
	if not w.nast and teraz2 > koniec - 0.5 then w.nast = rusz(w, math.max(koniec, teraz2 + 0.16)) end
	local u = if w.nast then math.clamp((teraz2 - koniec) * w.v / (ZAKLADKA - 0.1), 0, 1) else 0
	w.o.a.Volume = w.g * (1 - u)
	if w.nast then w.nast.a.Volume = w.g * u end
	if u >= 1 then
		wycisz(w.o, 0.02)
		w.o, w.nast, w.od, w.v = w.nast, nil, w.nast.petlaOd, w.nast.petlaV
	end
end
local function pilnuj() -- gdy nikt już nie woła D.doping, trybuny same milkną
	if os.clock() - bylDoping < 0.4 then
		task.delay(0.4, pilnuj)
		return
	end
	pilnuje = false
	staj(GWAR)
	staj(DOPING)
end
function D.doping(moc, dt)
	if not maDrugie() then return end
	if not moc then
		if GWAR.o or DOPING.o then
			staj(GWAR)
			staj(DOPING)
		end
		return
	end
	bylDoping = os.clock()
	if not pilnuje then
		pilnuje = true
		task.delay(0.4, pilnuj)
	end
	moc = math.clamp(moc, 0, 1)
	local ile = if bylDoping < cichoDo or cichoTeraz(teraz) then 0 elseif kawalki then 0.4 else 1
	warstwa(GWAR, (0.07 + 0.16 * moc) * ile, dt)
	warstwa(DOPING, 0.30 * math.clamp((moc - 0.22) / 0.78, 0, 1) ^ 1.2 * ile, dt)
end
function D.trybuny(co, moc)
	moc = math.clamp(tonumber(moc) or 1, 0, 1)
	local t2 = os.clock()
	local ile = if kawalki then 0.55 else 1 -- w scenie strzału ryk gwiazdy albo lwa jest ważniejszy niż trybuny
	if co == "cisza" then -- zamach: wszyscy wstrzymują oddech
		przycisz(0.15, "trybuny")
	elseif co == "gol" then
		przycisz(0.1, "trybuny")
		local koniec = cichoTeraz(teraz)
		krotki("trybuny_gol", (0.16 + 0.42 * moc) * ile, 1, if koniec then koniec - teraz + 0.05 else 0) -- rzadszy skill, głośniejsza radość; drugi raz, gdy kamera wraca do kotka, moc przychodzi o połowę mniejsza
	elseif co == "jek" then
		przycisz(0.1, "trybuny")
		jekOd = t2
		krotki("trybuny_jek", 0.34 * moc * ile)
	elseif co == "zacheta" or (co == "impuls" and t2 - jekOd < 1.8) then -- po jęku Kibice same dają jeden podskok: „nic się nie stało, jeszcze raz!”
		jekOd = -9
		krotki("trybuny_zacheta", 0.27 * ile)
	elseif co == "impuls" and t2 - hejOd > 0.7 then
		hejOd = t2
		krotki("trybuny_hej", (0.11 + 0.12 * moc) * ile)
	end
end
return D
