---
status: polecenie
tags: [wygląd, styl]
---
# Styl MIX

**Świat z klocków, na których ktoś namalował piksele.** Bryła jest prawdziwa i ma wypustki, a każda jej ścianka to mały obrazek z pikseli. Decyzja: C-08 w [[Rejestr decyzji]] (Paweł, 25.12.2026), cała gra oprócz modeli kotków. Od 25.12.2026 styl jest już wszędzie: świat, modele, skille i ekran.

![[gra_telefon.jpg]]

## Wzory
Oryginały w pełnym rozmiarze leżą na komputerze Pawła w `assets/raw/Crycket11/mix*.png` (GPT Image 2.6, 25.12.2026).

| Arkusz | Do czego |
|---|---|
| ![[mix9_plansze.jpg\|300]] | plansze: łąka, pustynia, candy |
| ![[mix8_efekty.jpg\|300]] | strzały i obrony |
| ![[mix1_ui.jpg\|300]] | okna, karty, przyciski, paski |
| ![[mix2_ikony.jpg\|300]] | ikony |
| ![[mix3_skille.jpg\|300]] | kafle skilli |
| ![[mix4_banery.jpg\|300]] | banery skilli |
| ![[mix5_zwierzaki.jpg\|300]] | zwierzaki |
| ![[mix6_buty.jpg\|300]] | buty |
| ![[mix7_bramki.jpg\|300]] | bramki |
| `mix10` … `mix16` (26.12.2026, tylko na komputerze) | nowe krainy, zwierzaki, skille, banery, buty, bramki, ikony |

## Zasady dla wszystkiego
- **Kotki zostają.** Gracz, bramkarze, obrońcy, sprzedawcy i ich portrety mają te same modele i stroje. Publiczność na trybunach, posągi i Cardboard Titan to dekoracje i efekty, więc są w MIX.
- **Kształt ze schodków, nie z łuków.** Koło to ośmiokąt albo pierścień z kostek, skos to schodki, wstęga to rząd kostek.
- **Ruch zostaje płynny.** Kanciasty jest kształt, nie animacja: nic nie przeskakuje po siatce, nie drży i nie miga.
- **Barwa ma sześć tonów** od światła do cienia, a cień idzie w fiolet. Palety: `narzedzia/mix/rysuj.py`. Nasycone, ale spokojne; duże powierzchnie prawie bez drobnicy.
- **Światło z lewej u góry:** jasny brzeg u góry i z lewej, ciemny u dołu i z prawej. To jest spoina klocka.
- **Wypustki tylko na wierzchach** rzeczy, które widać na tle nieba albo z boku: dachy, bramy, posągi, mury, góra przycisku. Nie na ziemi i nie na ścianach.
- **Żadnych rozmyć, gładkich przejść, okrągłych rogów i lśniących bąbli.** Zamiast blasku jaśniejszy ton i kilka jaśniejszych kostek. Jedyny wyjątek: przy notatniku brzegi ekranu ciemnieją miękko, bo to światło, a nie rysunek.
- **Bez kolczastych gwiazd i rozbłysków.** Krzyżyk z pięciu pikseli jest w porządku.
- **Własne wzory.** Nic wziętego z innych gier i zestawów: żadnych cudzych znaków, napisów na wypustkach, ludzików.
- **Najpierw telefon:** kształt ma być czytelny z kamery gracza na małym ekranie, dopiero potem szczegół.

## Wielkość piksela
| Gdzie | Piksel | Klocek |
|---|---|---|
| Świat: plac, plansze, duże rekwizyty | 0,25 studa (4 na stud) | pole 2 study, płytka 0,75, wypustka 1,5 × 1,5 × 0,5 |
| Modele przy graczu: zwierzaki, buty, bramki, notatniki, kapsuła, piłka | kostka 0,1–0,15 studa | spoina co 4 × 2 kostki, sama z obrazka |
| Efekty skilli | kostki 0,15–0,9 studa | duże rzeczy z kostek 0,25–0,5 |
| Ekran | jeden piksel rysunku = 4 jednostki, w ikonach 2 | ramka z klocków, wypustki na górnym brzegu |

## Świat
- Ziemia i murawa: płaskie, dwa spokojne pasy, linie schodkami. Ozdoby stoją poza murawą.
- Strefy różnią się barwą i jednym wielkim znakiem widocznym z daleka: łąka (zieleń, wiatrak i stodoła), pustynia (piasek i turkus, piramida), candy (róż i lila, tęcza), Coral Cove (turkus, wrak i latarnia), Volcano Forge (ciepły bazalt, wulkan i kuźnia), Cosmic Arena (fiolet, rakieta i planeta).
- Szyldy: granatowa tablica w ramce z klocków, kremowe litery z małych klocków.
- **Każda barwa siedzi w obrazku albo w wierzchołkach.** Roblox nie miesza `Part.Color` z obrazkiem na siatce: barwiona kopia wychodzi w grze biała (zmierzone 25.12). Odmiana barwy to osobny wzór ze skórą z atlasu. Podgląd poza Studio liczy to już tak samo.
- **Nastroje skilli mają własne obrazki.** Każda strefa ma atlas w trzech wersjach: dzień (`C11AMixLaka`), noc (`C11AMixLakaNoc`: Sonic Fracture, Galaxy Yarn, Zero Hour, Nine Lives) i papier (`C11AMixLakaPapier`: Inkborn Dragon); tak samo `Pustynia` i `Candy`. Robi je `nastroje()` w `rysuj.py`, a boisko podmienia je, gdy przechodzi fala. Dopóki obrazek się nie pobierze, zostają zwykłe barwy. Bramka i piłka zostają w nocy jasne.
- Ekran startowy czeka na obrazki świata (najwyżej 6 s), bo bez obrazka klocki są szare. Przed jego odsłonięciem powstaje tylko plac i łąka; reszta w tle.
- Między bramką a wejściem następnego pasa nic nie zasłania kotka: przy |x| < 28 i z od 47 do 72 najwyżej 2,5 studa.

## Modele
- Duża głowa, duże oczy 2 × 3 kostki z jednym jasnym pikselem, różowe policzki, mały pyszczek.
- Wariant (gold, rainbow, diamond) to te same kostki w innych barwach i ruchomy obrazek cegiełek.
- Spoiny na modelach są słabe, żeby nie kłóciły się z rysunkiem. Kartki notatników i twarze ich nie mają.
- Biały odblask w oku musi stać na ciemnym tle ze wszystkich stron, inaczej z daleka oko wygląda na puste.

## Strzały i obrony
![[gra_skille.jpg]]

Dwadzieścia jeden strzałów, zwykłe kopnięcie i dziewięć obron jest z kostek. Buduje je `zrodla/pojedynek/Wspolne/Mix.luau` (rój, wstęga, pierścień, płomień, wybuch, rzeźba, napis). Zasady dla autora skilla: `KONTRAKT.md`, „Efekty w stylu MIX”.
- Czas, kamera, kotki i dźwięki zostają takie, jakie są. Zmienia się to, z czego zrobiony jest efekt.
- Nic nie jest przezroczyste: rzecz znika, bo maleje.
- Energia: rój kostek w dwóch, trzech tonach, które rosną i maleją. Wstęga: schodkowa z kostek. Fala: kwadratowy pierścień z kostek. Ogień i dym: bryły z kostek w płaskich tonach.
- Duże rzeczy (smok, kot szczęścia, zegar, fala, tytan z kartonów) to rzeźby z kostek z pikselową skórą.
- **Świeci tylko akcent** (`propozycja`, z prób w Studio 26.12.2026). Neon z poświatą świeci w grze dużo mocniej niż w podglądzie i zjada kształt. Najwyżej ok. jedna trzecia powierzchni: brzegi, oczy, pazury, rdzenie promieni. Twarze i duże bryły są zwykłe, bez czystej bieli na dużych ścianach. `M:sila(t)` do ok. 0,5, pełne 1 tylko na ułamek sekundy przy golu. Wspólna poświata: 0,05 + 0,08 × siła (`Wspolne/init.luau`).
- Żółcie i pomarańcze trzeba dać cieplejsze, niż wyglądają w podglądzie: nocne światło sceny robi z nich cytrynę.
- Plansze starcia: schodkowa krawędź zamiast gładkiego skosu, napisy z klocków, pasek mocy z klocków. Kotki na planszach bez zmian.

## Ekran
- Okna, przyciski, ikony i kafle wyłącznie z arkuszy `mix1_ui` … `mix7_bramki`, przycięte do siatki pikseli przez `narzedzia/mix/ui.py`. Nie rysujemy przybliżeń ramkami z kodu; z kodu są tylko zwykłe prostokąty: pasy przejścia, poświaty, ciemne tła pod liczbami. Miary i dodawanie części: [[Ekrany]].
- Obrys i cień liter: granat `241A4E`. Kremowy tekst na granacie, granatowy na kremie.
- Czcionka: Silkscreen (`rbxassetid://12187371840`), same wielkie litery. Tytuły okien mogą być z klocków.
- Kolor znaczy to samo co dotąd: zielony kupuje i zakłada, czerwony zamyka, szary nie działa, złoty nagradza.
- Wciśnięty przycisk zjeżdża o jeden piksel rysunku i ciemnieje. Bez sprężynowania rozmiaru.

## Limity (telefon)
| Rzecz | Najwyżej |
|---|---|
| Jeden pas z boiskiem | 110 tys. trójkątów na mapie |
| Zwierzak | 1500 trójkątów |
| But / bramka / notatnik | 900 / 2000 / 1200 |
| Jeden skill razem z obroną | 25 tys. trójkątów na ekranie, ok. 250 ruchomych części |
| Plansze starcia z portretami | osobno: 15 tys. trójkątów, ok. 100 ruchomych części |
| Atlas | 256 × 256 pikseli rysunku, zapisany jako 1024 × 1024 |

## Narzędzia
| Do czego | Plik |
|---|---|
| Klocki z pikselową skórą, osobny atlas dla każdej strefy | `zrodla/wspolne/Mieszanka.luau` (`Mieszanka.zestaw`) |
| Rysowanie atlasów świata | `narzedzia/mix/rysuj.py`; plac: `narzedzia/mieszanka_atlas.py`, strefy: `narzedzia/mix/laka.py`, `pustynia.py`, `candy.py`, `ocean.py`, `wulkan.py`, `kosmos.py` |
| Okna, przyciski, ikony, banery | `narzedzia/mix/ui.py` |
| Modele z małych kostek | `modele/woksele.py`, przykład: `modele/kostki_zwierzaki.py` |
| Efekty skilli z kostek | `zrodla/pojedynek/Wspolne/Mix.luau` |
| Rzeźba do skilla z gładkiego modelu | `narzedzia/mix/wokselizuj.py`; rzeźba od zera: wzór `modele/klebek.py` |
| Spoiny na modelach | `zrodla/pojedynek/Wspolne/Cegielki.luau`, obrazek z `narzedzia/mix/cegielki.py` |
| Podgląd poza Studio | `narzedzia/podglad/podglad_{strefy,placu,modeli,mix,gry,ekranu,kapsuly,notatnik}.py` |
| Wgranie nowych obrazków | `narzedzia/wgraj_obrazki.py` (sam: lista, `--wgraj`: wgranie i wpisanie numerów) |
