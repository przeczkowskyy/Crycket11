-- MIDAS PAW, wspólny plan: chwile sceny. Czyta go strzał (Strzal.luau) i kotek (Kot.luau), dlatego własnych kopii tych liczb nikt nie robi.
-- Historia: czego dotknie złota łapa, zamienia się w złoto. Rękawica → piłka i murawa → łapa odciska się na niebie i spada jak pieczęć → siłowanie →
-- (gol) siatka i bramkarz złoci, pstryknięcie, deszcz monet; (obrona) złoto pęka i opada jak skorupa.
-- Do 10,92 oba zakończenia są identyczne, bo w 7,34 (Tempo.TAP) gra może podmienić jedno na drugie.
local Czas = require(script.Parent.Czas)
return {
	ZBIERA = 0.26, -- kotek unosi łapę, wokół niej wirują złote kostki
	REKAWICA = 0.86, -- złota rękawica gotowa: pokazuje opuszki do kamery, w oczach monety
	-- Gra puszcza 0,42–2,10 sceny 2,6 raza szybciej (Tempo.luau), a od 2,62 idzie naturalnie. Dlatego pokaz rękawicy jest długi, a uderzenie wypada dopiero wtedy, gdy scena już zwalnia:
	-- przy uderzeniu w 1,92 pokaz trwał w grze ćwierć sekundy, a potem kotek 0,7 s stał tyłem i nic się nie działo.
	SKOK = 1.90, -- wyskok do piłki z łapą w górze
	DOTYK = 2.30, -- ŁAPA NA PIŁCE: piłka złota, po murawie biegnie złoty krąg
	ODSKOK = 2.54,
	KOP = Czas.U1, -- 3,10 kopnięcie
	PODUSZKA = 3.60, OPUSZKI = { 3.68, 3.75, 3.82, 3.89 }, -- piłka uderza w niebo i dookoła niej odciskają się rubinowe opuszki, jedna po drugiej
	LAPA = 3.97, -- złoto wypełnia całą łapę, za nią strzelają promienie
	COFA = 4.32, SPADA = 4.48, -- łapa bierze zamach i spada za piłką jak pieczęć
	UDERZA = Czas.KON, -- 5,00
	BICIA = { 5.90, 7.05, 8.35, 9.60 }, -- siłowanie: pchnięcia łapy, za każdym razem złoto zachodzi dalej na obrońcę
	NAPINA = 10.35, -- wielki zamach
	PRZEBIJA = 10.92, -- ostatnie pchnięcie (Czas.KR); tu rozchodzą się oba zakończenia
	SIATKA = 11.32, -- (gol) łapa odciska się w siatce, siatka i słupki złote, wybrzuszenie zastyga
	POSAG = 11.40, ZASTYGA = 11.64, POSAG_CALY = 11.74, -- (gol) złoto rozchodzi się po bramkarzu, od brzucha do uszu; w tej pozie zastyga (przy każdej obronie widać go wtedy od przodu)
	KOT_LADUJE = 11.86, -- (gol) kotek ląduje przed kamerą
	PSTRYK = 12.46, -- (gol) zaciska złotą łapę: siatka, posąg i pieczęć pękają w deszcz monet
	MONETA = 13.12, -- (gol) jedna moneta spada mu prosto na łapę
	PEKA = 11.00, -- (obrona) Czas.SM: przez złoto idą pęknięcia
	OPADA = 11.12, -- (obrona) skorupa się rozpada
	SPADL = 11.58, -- (obrona) podmuch rzuca kotka przed kamerę: ląduje na łapach
	GOLA_LAPA = 11.82, -- (obrona) rękawica rozsypuje mu się na łapie
	KORONA = 12.04, -- (obrona) kawałek złotej skorupy spada mu na głowę i korona zjeżdża na oczy
	POPRAWIA = 13.40, -- (obrona) podnosi koronę
}
