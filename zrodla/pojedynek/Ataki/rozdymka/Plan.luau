-- PUFFERFISH PANIC, wspólny plan: chwile sceny. Czyta go strzał (Strzal.luau), kotek (Kot.luau) i dźwięk, dlatego własnych kopii tych liczb nikt nie robi.
-- Historia: piłka tonie w kałuży i wyskakuje z niej jako mała obrażona rozdymka. Każde dotknięcie to PUF: robi się większa. Leci tyłem, więc cały czas widać jej minę,
-- odbija się od murawy jak piłka plażowa i napiera na obronę zadkiem. Uchodzi z niej powietrze, kotek dmucha w rurkę, „hik!”, PUUUF: (gol) zatyka całą bramkę jak korek,
-- potem lata po stadionie jak puszczony balon i siada kotkowi na głowie; (obrona) jeden pazurek, pfffft, i w łapach bramkarza ląduje malutka rybka, która pluje mu w nos.
-- Do 10,92 oba zakończenia są identyczne, bo w 7,34 (Tempo.TAP) gra może podmienić jedno na drugie.
local Czas = require(script.Parent.Czas)
return {
	KALUZA = 0.12, -- pod piłką robi się kałuża, piłka się chwieje
	PLUM = 0.30, -- piłka tonie: „plum”
	WYNURZA = 0.66, -- z kałuży wyskakuje mała rozdymka, kotek aż odskakuje
	LAGUNA = 0.66, -- z kałuży rozlewa się na całe boisko ciepła, płytka laguna (do ok. 1,7), a z góry zsuwa się złoto-turkusowe niebo
	SIADA = 1.02, -- ryba siada w kałuży: obrażona mina
	-- Gra puszcza 0,42–2,10 sceny 2,6 raza szybciej, a od 2,62 idzie naturalnie (Tempo.luau), dlatego długie patrzenie na siebie i oba szturchnięcia tak późno
	SZTURCH1 = 1.86, -- pazurek: PUF, odrobinę większa
	SZTURCH2 = 2.26, -- drugi raz: PUF
	POMYSL = 2.40, -- kotek szczerzy się do kamery: ma pomysł
	KOP = Czas.U1, -- 3,10 kopnięcie
	ODBICIA = { 3.62, 4.10, 4.58 }, -- odbija się od murawy jak piłka plażowa, za każdym razem PUF, plusk i coraz mocniejszy wstrząs
	UDERZA = Czas.KON, -- 5,00 rozpłaszcza się na obronie
	PUFY = { 5.62, 6.38, 7.12 }, -- siłowanie: kolejne PUF, wyskakują kolce
	PUSZCZA = 7.66, -- powietrze ucieka dzióbkiem: pffft …
	MALA = 8.36, -- … i znowu jest malutka: prawie przegrywa
	KOT_WPADA = 8.44, -- kotek wskakuje w kadr z rurką
	WDECH = 8.72, -- nabiera powietrza: policzki jak dwa balony
	DMUCHA = { 8.98, 9.24, 9.50 }, -- trzy dmuchnięcia: ryba rośnie, kotek czerwienieje
	ODPYCHA = 9.74, -- czwarte PUF wypycha kotka z kadru
	DUMNA = 9.90, -- ryba dumna, napiera
	WCIAGA = 10.34, -- nabiera powietrza
	CISZA = 10.64, -- wstrzymuje oddech: cisza
	HIK = 10.80, -- malutkie „hik!”
	PUUUF = 10.92, -- (Czas.KR) rośnie na cały kadr; tu rozchodzą się oba zakończenia
	KOREK = 11.32, -- (gol) Czas.U2: zatyka całą bramkę
	KOT_LADUJE = 11.86, -- (gol) kotek ląduje przed kamerą
	SPUSZCZA = 12.46, -- (gol) powietrze ucieka i ryba lata po stadionie jak puszczony balon
	NA_GLOWIE = 13.22, -- (gol) siada kotkowi na głowie
	BANKA = 13.46, -- (gol) zadowolona wypuszcza bańkę
	WSKAKUJE = 14.40, -- (gol) plum: znowu jest piłką i wraca do strzelca
	ODPLYWA = if Czas.GOL then 14.40 else 13.60, -- laguna spływa z powrotem i wraca zwykłe boisko
	PAZUREK = 11.00, -- (obrona) Czas.SM: bramkarz dotyka jej pazurkiem i powietrze ucieka: wielka pętla po niebie, za rybą smuga bąbelków, a ona maleje w oczach
	W_LAPACH = 11.70, -- (obrona) Czas.LAP: malutka siedzi w łapach
	SPADL = 11.30, -- (obrona) kotek ląduje przed kamerą z nadętymi policzkami i razem z bramkarzem wodzi głową za rybą
	PLUJE = 11.94, -- (obrona) strumyczek wody prosto w nos bramkarza
	WYDECH = 12.16, -- (obrona) z kotka też schodzi powietrze: pffft …
	USIADL = 12.46, -- (obrona) … i siada ze zmęczenia
	PILKA = 14.30, -- (obrona) plum: w łapach znowu jest piłka
}
