# Jak złożony jest pojedynek (umowa dla każdego strzału i każdej obrony)

Każdy strzał ma działać z każdą obroną i z obydwoma wynikami. `Skladanka.luau` bierze pliki z `Wspolne/`, dokłada `Ataki/<strzał>/`, potem `Obrony/<obrona>/` (plik o tej samej nazwie zastępuje wcześniejszy) i nazywa całość `…Gol` albo `…Obrona`.

| Strzał | folder | | Obrona | folder |
|---|---|---|---|---|
| Galaxy Yarn | `klebek` (wzór) | | Cardboard Titan | `tytan` (wzór) |
| Inkborn Dragon | `smok` | | Lucky Fortress | `twierdza` |
| Nine Lives | `zycia` | | Tidal Claw | `fala` |
| Sonic Fracture | `dzwiek` | | | |
| Zero Hour | `czas` | | | |
| Plain Kick (bez skilla) | `zwykly` | | Rookie Keeper (bez skilla) | `zwykla` |

## Folder strzału
- `Strzal.luau` — `nowy(dom, sc)`, `ustaw(t, r)`, `schowaj()`, `sila(t)`; funkcje modułu `pilka(t)`, `obrot(t)`, tabela `WSTRZASY`.
- `Kot.luau`, `DaneKota.luau` — strzelec: pozy, strój. Metody budowy i portretu muszą zostać takie jak w `klebek/Kot.luau`, bo korzysta z nich `Bramkarz.luau` i `Starcie.luau`. Po golu kot się cieszy, po obronie jest zawiedziony.
- `StylAtaku.luau` — barwy planszy, `moc` (siła na planszy i na karcie skilla; im więcej gwiazdek, tym większa), błysk.
- Wpis w `zrodla/wspolne/Skille.luau` (`jp`, `ikona`, `nastroj`, barwy pasów) i w `Katalog.luau` (rzadkość, siła, szczęście). `jp` to te same cztery znaki co `Z1`–`Z4` w `NapisyAtaku.luau`. Liczby na planszach podaje gra (`Skladanka.sily`), a `moc` służy tylko podglądowi.
- `NapisyAtaku.luau` — gotowe, nie ruszać.
- Własne siatki w plikach o niepowtarzalnych nazwach (np. `SiatkiStrzalu.luau`, `DaneSmoka.luau`).
- Duża rzecz przy bramce staje po stronie, którą zostawia obrona: pyta o `StylObrony.odjazd` (zegar Zero Hour: poniżej 0,5 po prawej, inaczej po lewej).
- Skill nie ma własnego świata: gra na boisku. Nastrój boiska na czas skilla (`noc`, `papier` albo `szary`) wybiera pole `nastroj` w `Skille.luau`. `szary` (na razie tylko `bracia`) to czarno-biała noc: bierze osobne atlasy krain z `narzedzia/mix/szary.py`: po każdej zmianie atlasu krainy trzeba je zrobić i wgrać od nowa.
- Opcjonalnie `Strzal.NITKI = true`: Cardboard Titan zostawia wtedy resztki włóczki.
- Opcjonalnie (na razie tylko `otchlan`): `Strzal.miejsce(G, kier)` woła się raz, gdy strzał dostaje miejsce na boisku; `Strzal.ujecie(t, kamera, piłka, pół)` może poprawić kamerę na swoją chwilę; `StylAtaku.FINAL` to liczba sekund sceny, o które po golu dłużej trwa naturalne tempo, zanim gra przejdzie do kapsuły (dzień wraca wtedy na `Tempo.DZIEN`).
- Opcjonalnie (na razie tylko `skrzydla`): `StylAtaku.WOLNO` to własne tempo kawałka siłowania (klucze jak w `Tempo.luau`, najwcześniej od 7,50 s sceny), a `StylAtaku.SILY` to własny przebieg liczb na planszach, osobno dla gola i obrony. Strzał z `WOLNO` potrzebuje też wpisu w `CISZE` w `Dzwiek.luau`, bo w tym miejscu przeskakuje tor bramkarza; pilnuje tego `swiat/strzaly_dzwiek/test_gry.py`.
- Opcjonalnie (na razie tylko `bracia`): `StylAtaku.DZIEN` to chwila sceny, od której po golu wracają zwykłe barwy (bez tego 12,9 + `FINAL`), a `Strzal.CIECIA` to lista chwil, w których `Strzal.ujecie` przeskakuje kamerą; `tor_test.py` nie liczy ich jako skoku, ale piłka na boisku musi wtedy lecieć płynnie, chyba że ta sama chwila stoi też w `Strzal.SKOKI` (przy tym cięciu wolno przestawić także piłkę).
- Opcjonalnie `Strzal.DYSTANS` (`final`, `otchlan`, `sen`, `bracia`): najbliższe miejsce strzału w studach, gdy z bliska kamera weszłaby w bramkę albo w kotka (bez tego 21; kotek najpierw tam odskakuje).
- Strzał z drugim okrzykiem tuż przed kopnięciem (na razie tylko `bracia`) pada w środku okrzyku bramkarza. Potrzebuje więc ciszy w `CISZE` i chwili w `GLOS_PO` (obie tabele w `Dzwiek.luau`): okrzyk bramkarza rusza wtedy po kopnięciu, osobno, z kawałka `gl_<obrona>`, który robi `swiat/strzaly_dzwiek/gra.py gl`. Czy słowa słychać przy każdej obronie, mierzy `test_gry.py`.

## Folder obrony
- `Obrona.luau` — te same metody co strzał; funkcje modułu `pilka(t, bramkarz)` (od `SM` do `WRACA`, tylko obrona), `lapy(t)`, `nadgarstki(t)`, `tulow(t)`, tabela `BRYLA` (wymiary bryły, wokół której strzał może coś owinąć), `WSTRZASY`.
  - `lapy(t)` → `{prawa, lewa}`: CFrame dwóch miejsc trzymających piłkę; `nadgarstki(t)` → lista `{cf, bok, dl}`: walce tuż za nimi; `tulow(t)` → CFrame środka bryły. Wszystko w świecie, z tego samego obliczenia, którym rysuje się obrona.
- `Bramkarz.luau`, `DaneBramkarza.luau` — bramkarz: pozy, strój.
- `StylObrony.luau` — jak u strzału, a do tego `PK` (środek piłki w siłowaniu, w układzie bramki) i `odjazd` (0–1, ile miejsca kamera robi obronie).
- `NapisyObrony.luau` — gotowe, nie ruszać.
- Opcjonalnie `Obrona.WODA = true`: strzał może zareagować na wodę (mokre duchy i para w Nine Lives).

## Zasady wspólne
- Czas (`Wspolne/Czas.luau`): kopnięcie `U1`, klaśnięcie bramkarza `KL`, uderzenie w obronę `KON`, plansze `S1`…`PEK`, wynik `KR`/`U2` (gol) albo `SM`/`LAP` (obrona), powrót piłki `WRACA`. Własne chwile trzymaj w swoim pliku. `Czas.GOL` mówi, który wynik.
- Od `U1` do `KON` piłkę prowadzi strzał i kończy w `U.PK`. W siłowaniu piłka jest w `U.PK` (wolno jej drżeć). Gol: od `KR` strzał prowadzi ją do `U.T` w `U2`, potem sam przyprowadza ją do nóg strzelca na `WRACA`. Obrona: od `SM` do `WRACA` prowadzi obrona.
- Strzał nie zakłada, co stoi w bramce: o obronę pyta tylko przez `lapy`, `nadgarstki`, `tulow`, `BRYLA`. Obrona nie zakłada, co leci: nie używa barw ani części konkretnego strzału (woda gasi ogień → woda łapie piłkę).
- **Skill gra tam, gdzie stoi gracz.** Moduły liczą w układzie sceny (`U.O`, `U.B0`, `U.PK`, `U.T`), a `Wspolne/Klocki.luau` przekłada to na boisko: przy strzelcu sztywno, przy bramce bez zmian, w drodze płynnie. Dlatego:
  - każdy zapis `x.m.CFrame = cf` i `lampa.CFrame = cf` to `= L.W(cf)`, a wierzchołki żywej siatki przechodzą przez `L.P(punkt)`; siatka, która jeździ ze swoją częścią (kłębek na piłce), tego nie potrzebuje,
  - `Wstega`, `Smuga`, `dysk` i `Siec` przekładają się same, więc dostają punkty sceny,
  - kierunek do kamery bierz tylko z `r.kcf`, `r.prawo`, `r.naKamere`, `r.przod`,
  - siatki z wierzchołkami w świecie potrzebują narożników co najmniej 100 (`L.naroza(em, 100)`).
- W starciu (5,3–10,35 s) boisko widać między planszami, więc `ustaw(t)` musi się siłować bez skoków.
- **TAP TAP TAP!!!: w 7,34 s sceny (`Tempo.TAP.zamiana`) obrona może przejść w gola tej samej pary.** Oba wyniki mają wtedy w kadrze te same części w tych samych miejscach, a kierunek naporu bierz z `tor(0.99)`, nie z miejsca zależnego od wyniku. Pliki `Dane*`, `Napisy*`, `Styl*`, `Siatki`, `Klocki`, `Mix` i `Bramka` są wspólne dla obu wyników, więc nie zależą od `Czas.GOL`. `Kot.SCENA` zeruje się przy każdym strzale. Sprawdzian: `test_tap.py --strzal X --wszystkie`.
- Kamerę prowadzi `Atak:ujecie(t)` we `Wspolne/init.luau`: za kotkiem, nad nim, potem z boku toru piłki.
- Żaden plik poza własnym folderem nie jest twój. Zmianę we `Wspolne/` zgłoś głównej sesji.
- Budowa: kawałki, nie jedna wielka siatka na raz; pamięć na siatki jest wspólna z grą.

## Efekty w stylu MIX
Każdy efekt jest z kostek. Energia to rój w dwóch, trzech tonach, duże rzeczy to rzeźby, napisy to piksele. Nic nie jest przezroczyste ani rozmyte: rzecz znika, bo maleje. Wzór w całości: `Ataki/klebek/Strzal.luau`.

**`Wspolne/Mix.luau`** (punkty w układzie sceny, przekłada się na boisko sam; rusza się razem z resztą jednym `BulkMoveTo` z `init.luau`):
```lua
-- nowy(): pula budowana raz; barwy z ekranu, numer tonu = miejsce na liście; obr = wspólny obrót kostek (tu: równo z kierunkiem strzału)
s.roj = Mix.roj(dom, 160, { JASNY, SREDNI, CIEMNY }, { obr = CFrame.lookAlong(Vector3.zero, U.F) })
s.gw = Mix.roj(dom, 16, { BIEL }, { wzor = "krzyz" })          -- gwiazdki: krzyżyki z pięciu pikseli
-- ustaw(t): dowolnie wiele kształtów z tej samej puli, między zacznij a skoncz
s.roj:zacznij()
Mix.wstega(s.roj, 30, function(x) return punkt end, function(x) return 0.5 * (1 - x) end, function(x, i) return i % 3 + 1 end)
Mix.pierscien(s.roj, 18, CFrame.lookAlong(U.PK, kier) * CFrame.Angles(math.pi / 2, 0, 0), R, 0.6, 1, { kat = 4 })  -- fala uderzeniowa; kat 2 koło, 6 prawie kwadrat
Mix.wybuch(s.roj, 18, U.PK, t - Czas.KON, { zas = 5, bok = 0.45, zyc = 0.85, ton = { 1, 2 } })
Mix.klab(s.roj, 14, p, R, x, ziarno, { 1, 2, 3 })                 -- dym, piana, para; x = wiek 0–1; tony: góra, środek, dół
Mix.plomien(s.roj, 24, p, kier, dl, szer, t, ziarno, { 1, 2, 3 })  -- ogień, strumień; tony od nasady do czubka
Mix.aura(s.roj, 7, p, R, t, 0.24, 1, sila)                         -- zamiast poświaty
s.roj:kostka(p, bok, ton)                                          -- pojedyncza kostka, po r:grupa(srodek, obrot)
s.roj:skoncz()                                                     -- niewykorzystane kostki znikają; schowaj() chowa całą pulę
```
- Wstęga za piłką: `local m = Mix.miarka(tor, glowa, 14)` i punkt `tor(m(d))`, bo droga na boisku jest dłuższa niż w scenie i kostki by się rozjechały. Liczba kostek ≈ długość ÷ bok.
- `n` w kształcie jest stałe przez całe jego życie; kostka zmienia tylko miejsce i wielkość, więc nic nie miga.
- Rzeźba: `s.rz = Mix.rzezba(dom, require(script.Parent.DaneX))`, potem `s.rz:ustaw(cf, skala, { Glowa = CFrame.Angles(…) })`, `s.rz:schowaj()`, miejsce kości `s.rz.k.Glowa.cf`. Wiele takich samych brył: `Mix.czesc(DaneX, "Pudlo"):Clone()` i `L.stan(m, L.W(cf))`.
- Kość bez spoin (para, piana): `m.model(…, gladkie=("Para1",))`; rzadsze spoiny na dużej bryle: `spoina=2` (`modele/woksele.py`).
- Rzeźba, która ma odlecieć w całości: `s.rz:odlot(e, skad, sila, zyc)`. Wybuch zastępujący bryłę w tej samej klatce: `Mix.wybuch(…, { odRazu = true })`, wtedy kostki od początku są pełnej wielkości.
- Rozpad rzeźby (tylko przy bramce): `s.rz:ustaw(cf, skala, poza, true)`, potem `Mix.rozpad(s.roj, 60, s.rz, e, { zas = 4, bok = 0.7 })`.
- Napis: `Mix.napis(Napisy[id], STYL[styl].pismo)` daje część tej samej wielkości i o tym samym środku co `napis(id, styl, wybor)` w `Starcie.luau`, więc wystarczy podmienić treść tej funkcji (trzeci argument: `{ wybor = … }`). Napis ma 1–2,5 tys. trójkątów, cyfra ok. 0,3 tys.
- Własne części przesuwaj przez `L.stan(czesc, L.W(cf))` zamiast `czesc.CFrame = …`.
- Zmiana barwy w trakcie efektu na bryle z cegiełkami (piłka, rzeźba): `Mix.barwa(czesc, kolor)`. Zwykłe `czesc.Color` nic tam nie zmienia, bo Roblox go nie słucha, gdy część ma obrazek; podgląd wypisze wtedy UWAGA.

**Dawne nazwy, nowy wygląd** (`Klocki.luau`, `Siatki.luau`; argumenty bez zmian): `Wstega` = rząd kostek, `Smuga` = jedna wyciągnięta kostka, `dysk` = pusty w środku krąg z kwadratów, `Siec` = schodkowe pioruny, `krag`, `ksiezyc` = piksele, `wypukly` = kostki. Zamiast krycia zmienia się grubość, `LightEmission` nic nie robi. Płaskie obrazki z pikseli (kręgi na ziemi, tarcze, pieczęcie): `L.plaskorzezba(n, r, function(x, y) return barwa, wysokosc end, { lezy = true })`.

**Rzeźba z dotychczasowego modelu:** `narzedzia/mix/wokselizuj.py` (opis w pliku) robi z gładkiej siatki albo części sceny plik tekstowy z warstwami kostek, który można poprawić ręcznie, a z niego dane dla `Mix.rzezba`:
```
python -B narzedzia/mix/wokselizuj.py zrob modele/skille/lapa.txt klebek twierdza 0.09 "Lapa=SiatkiObrony.lapa()" --lustro --rampy ZLOTO,KREM,ZIEL
python -B narzedzia/mix/wokselizuj.py dane modele/skille/lapa.txt zrodla/pojedynek/Obrony/twierdza/DaneLapy.luau
```
Krok liczy się w studach modelu; po przeskalowaniu na scenie kostka ma mieć 0,25–0,5 studa. Od zera: klasa `Woksele` (wzór: `modele/klebek.py`).

**Limity na strzał z obroną:** 25 tys. trójkątów na ekranie i ok. 250 ruchomych części. Podział: strzał do 150 ruchomych, obrona do 100. Plansze starcia i dwa portrety (`Starcie.luau`) liczą się osobno: do 15 tys. trójkątów i ok. 100 ruchomych, więc w siłowaniu razem do 40 tys. i 350. Liczby wypisuje `podglad_gry.py` (wiersze `SKILL`), a `UWAGA Mix.roj: zabrakło kostek` znaczy, że pula jest za mała. Kostka to 12 trójkątów. Same kształty bez boiska: `python -B narzedzia/podglad/podglad_mix.py <plik.jpg> [scena.luau] [czasy…]`.

## Podgląd bez Studio (ok. 7 s)
```
PYTHONUTF8=1 python -B narzedzia/podglad/podglad_gry.py klebek tytan Gol <folder poza repo> -7,13 1.8 2.9 3.4 4.2 5.0 7.6 11.6 12.6 --roz 640x296 --kol 3
```
`-7,13` to miejsce gracza na boisku. Sprawdź kilka: `16,4`, `0,28`, `20,-6`. Wystrój: `--strefa trawa|pustynia|candy`.

Sam ekran (HUD, sklepy, plecak) też da się narysować bez Studio; przykładowa scena: `narzedzia/podglad/ekran_scena.luau`, test przycisków: `ekran_test.luau`.
```
PYTHONUTF8=1 python -B narzedzia/podglad/podglad_ekranu.py <scena.luau> <folder poza repo>
```

## Tempo w grze
Scena trwa 15,7 s, a w grze ok. 8,7 s: `Wspolne/Tempo.luau` przelicza czas gry na czas sceny. Zwykły strzał kontra zwykły bramkarz ma własną krótką oś (`Czas.SZYBKO`, 4,4 s gol, 4,9 s obrona), bo oba pliki stylu mają `PROSTY = true`. Ten sam zbudowany skill gra wiele razy, więc `ustaw(t)` musi zależeć tylko od `t`, bez pamięci poprzednich klatek.

Siatki bierz z `L.siatka()`: u gracza mieści się naraz tylko 8 edytowalnych.
