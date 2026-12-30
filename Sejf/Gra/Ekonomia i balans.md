---
status: propozycja
tags: [gra, balans]
---
# Ekonomia i balans

Jedyne źródło liczb: `zrodla/wspolne/Katalog.luau`. Tu jest cel i wynik, a nie kopia tabel.

## Cel tempa
| Kiedy | Co |
|---|---|
| 60–90 s | pierwszy gol i zwierzak |
| do 3 min | pierwsze buty i druga bramka |
| ok. 3–4 min | pierwszy notatnik (z prezentem od Two) |
| 12–16 min | pokonany bramkarz pustyni |
| 40–55 min | pokonany bramkarz candy |
| 1,5–2 h | pokonany bramkarz Coral Cove |
| 30–40 h | pokonany ostatni bramkarz (z łączeniem zwierzaków) |

Cele od pustyni w dół są nowe (29.12.2026, `propozycja` agenta).

- Zawsze jest coś do kupienia w ciągu 2–4 minut grania.
- Najlepiej wychodzi się na mieszaniu treningu i boiska. Samo stanie i kopanie nie może wygrywać.
- Późniejsza strefa zawsze daje więcej niż wcześniejsza.

## Prezent od Two (29.12.2026, `propozycja` agenta)
[[Polecenie Pawła – zakupy w samouczku 29.12.2026]]: 1350 monet przy drugim golu ([[Samouczek]]). Symulacja, 20 gier: pierwszy notatnik po ok. 3,3 min, pustynia po 13,4 min (było 13,6), candy po 46 min (bez zmian). Prezent przyspiesza tylko pierwsze minuty.

## Łączenie zwierzaków a tempo (29.12.2026, `propozycja` agenta)
[[Polecenie Pawła – łączenie zwierzaków 29.12.2026]], zasady: [[Zwierzaki]]. Symulacja, te same 10 gier po 60 h, raz bez łączenia, raz z łączeniem wszystkiego po każdym golu (mediana):

| Kraina | Bez łączenia | Z łączeniem |
|---|---|---|
| Pustynia | 13,6 min | 13,6 min |
| Candy | 48 min | **46 min** |
| Coral Cove | 1,8 h | **1,6 h** |
| Volcano Forge | 3,7 h | **3,1 h** |
| Cosmic Arena | 6,5 h | **5,3 h** |
| Aurora Glacier | 11,2 h | **7,9 h** |
| Neon City | 17,6 h | **12,3 h** |
| Sky Olympus | 24,7 h | **17 h** |
| Haunted Hollow | 32,8 h | **23,7 h** |
| Dragon Shrine | 41 h | **32,6 h** |

Start zostaje taki sam, a później łączenie daje ok. 20–30% krótszą drogę. To celowe: powtórki mają coś dawać. Siły bramkarzy i ceny są bez zmian. Bez łączenia: `symulacja tempo 10 60 bezlaczenia`.

## Szybsze tempo (29.12.2026, `propozycja` agenta)
Liczby w tej części są sprzed łączenia zwierzaków.
Z polecenia [[Polecenie Pawła – optymalizacja i balans gry 29.12.2026]]. Między pustynią a candy były prawie dwie godziny bez nowej krainy, a dalej przerwy po 4–8 godzin. Zmienione są siły bramkarzy oraz ceny butów, bramek, notatników i miejsc w zagrodzie. Bez zmian: zarobki zwierzaków, skille, szanse i wszystko za Robuxy.

Mediana pierwszego gola w krainie (40 gier, trening 40% czasu, bez stukania):

| Kraina | Przed | Teraz |
|---|---|---|
| Trawa | 1,4 min | 1,4 min |
| Pustynia | 20,6 min | **14,5 min** |
| Candy | 2,2 h | **52 min** |
| Coral Cove | 3,2 h | **1,9 h** |
| Volcano Forge | 7,3 h | **3,7 h** |
| Cosmic Arena | 15,3 h | **6,5 h** |
| Aurora Glacier | 22,2 h | **10,8 h** |
| Neon City | 30,3 h | **16,8 h** |
| Sky Olympus | 41,6 h | **24 h** |
| Haunted Hollow | 56,5 h | **33 h** |
| Dragon Shrine | 68,3 h | **44 h** |

- **Miejsca w zagrodzie wreszcie się opłacają:** każde kupione daje na stałe +5% zarobku całej zagrody (`K.ZA_MIEJSCE`), od razu przy zakupie. Wcześniej prawie nic nie dawały, bo niemal cały zarobek robią rekord i bohaterowie. Kto kupuje miejsca, jest w Neon City po 16,5 h, a kto nie kupuje, po 20 h.
- **Zakupy:** w pierwszej godzinie średnio co 2 min, w 2.–4. godzinie co 16 min, w 4.–6. co 24 min. Częściej się nie da bez nowych przedmiotów w sklepach.
- **Paczki siły i monet za Robuxy** niosą na początku dalej niż przedtem: mała paczka siły skraca drogę z trawy na pustynię o ok. 89% zamiast 53%, a z pustyni na candy o ok. 85% zamiast 5% (5 gier, więc orientacyjnie). Największa paczka monet otworzyła dwie krainy naraz 5 razy w 300 grach.
- **Nagrody za gole** wypadają trochę później: Red Thread po ok. 1,9 h, Lady Eight 2,2 h, Big One 5,8 h.
- To model, a nie prawdziwi gracze. Nikt jeszcze nie sprawdził na żywo, jak gra się w dalszych krainach w słabszych butach niż dawniej.

Tabele niżej są sprzed tej zmiany i zostają jako historia.

## Co wyszło w symulacji (25.12.2026, po poprawkach; 100 gier po 24 h)
| Co | Mediana | Cel |
|---|---|---|
| pierwszy gol | 1,3 min | 60–90 s |
| pierwsze buty / druga bramka | 2,0 / 2,4 min | do 3 min |
| bramkarz pustyni | 22 min | 20–30 min |
| bramkarz candy | 2,6 h | 2–3 h |
| najdroższe buty | 9,0 h | ok. 10 h |
| ostatnie, dwudzieste miejsce w zagrodzie | 19,3 h | — |

**Sześć krain (26.12.2026, 300 gier po 42 h, trening 40% czasu):** mediana pierwszego gola

| Pustynia | Candy | Coral Cove | Volcano Forge | Cosmic Arena |
|---|---|---|---|---|
| 22 min | 2,5 h | 3,7 h | 9,9 h | 22,6 h |

Pierwsza godzina gry nie zmieniła liczb.

**Po nowych wariantach, wielkościach i pasku poziomu (26.12.2026, 600 gier po 42 h):** 22 min, 2,5 h, 3,7 h, 9,5 h, 21,3 h. Później gra idzie najwyżej o ok. 6% szybciej.

**Dziewięć krain (26.12.2026, 30 gier po 110 h, trudność obrońców zmierzona):** Aurora Glacier 35 h, Neon City 52 h, Sky Olympus 72 h; pierwsze sześć krain bez zmian. Do końca dochodzą wszyscy, najszybsi po ok. 59 h, najwolniejsi po ok. 85 h. Nowa rzecz do kupienia trafia się tam co 3–5 h.

**Jedenaście krain (26.12.2026, 24 gry po 160 h):** mediana pierwszego gola

| Aurora Glacier | Neon City | Sky Olympus | Haunted Hollow | Dragon Shrine |
|---|---|---|---|---|
| 34 h | 51 h | 71 h | 90 h | 109 h |

Pierwsze sześć krain bez zmian. Do końca dochodzą wszyscy: najszybsi po ok. 83 h, najwolniejsi po ok. 130 h.

**Bonus za komplet krainy (27.12.2026, 40 gier po 160 h, z bonusem i bez):** pierwsze pięć krain bez zmian, od Cosmic Arena gra idzie o 3–6% szybciej: Neon City 47,6 h zamiast 49 h, Haunted Hollow 79 h zamiast 84 h, Dragon Shrine 98,5 h zamiast 102 h. Czyli mały, tak jak chciał Paweł.

**Bohaterowie filmu (27.12.2026, 120 gier po 160 h, z nimi i bez nich; `propozycja` agenta):** Two the Penguin przychodzi przy 2. golu i zarabia ×1 najlepszego zwierzaka, Lady Eight przy 88. golu i zarabia ×3 ([[Zwierzaki]]). O ile krócej idzie się przez to do pierwszego gola w krainie (typowy czas, dokładność ok. ±3 punkty):

| Kraina | Bez bohaterów | Z obojgiem | Krócej | Sam Two |
|---|---|---|---|---|
| Pustynia | 21,9 min | 20,9 min | **5%** | 5% |
| Candy | 2,4 h | 2,2 h | **11%** | 9% |
| Coral Cove | 3,7 h | 3,2 h | **13%** | 8% |
| Volcano Forge | 9,3 h | 7,3 h | **22%** | 10% |
| Cosmic Arena | 20,2 h | 15,9 h | **21%** | 8% |
| Aurora Glacier | 32,7 h | 25,3 h | **22%** | 9% |
| Neon City | 46,1 h | 36,6 h | **21%** | 9% |
| Sky Olympus | 63,6 h | 51,3 h | **19%** | 8% |
| Haunted Hollow | 83,3 h | 68,6 h | **18%** | 8% |
| Dragon Shrine | 100,4 h | 83,7 h | **17%** | 7% |

- Pierwsze krainy mieszczą się w celu (najwyżej 10–15% szybciej). Dalsze miały być poniżej 10%, a idą o ok. jedną piątą szybciej.
- Mniejszy mnożnik Lady Eight prawie tego nie zmienia: przy ×2 jest 16–19%, przy ×4 20–26%. Dlatego zostaje ×3.
- Bramkarzy nie wzmacniamy. Gdyby od Volcano Forge mieli ×1,6 siły, zostałoby 4–15%, ale zmieniłaby się gra tym, którzy już tam są.
- W pierwszych 10 minutach Two daje ok. 1,3–1,4 raza więcej monet, a pustynię przybliża o minutę, więc drugi gol nie wymaga łagodzenia.

**Czworo bohaterów (28.12.2026, 160 gier po 160 h; `propozycja` agenta):** do Two i Lady Eight dochodzą Big One przy 250. golu (×4, po ok. 5,2 h) i Nine the Fox przy 999. golu (×6, po ok. 21 h). O ile krócej idzie się do pierwszego gola w krainie niż bez bohaterów (dokładność ok. ±2 punkty):

| Kraina | Bez bohaterów | Z dwojgiem | Z czworgiem |
|---|---|---|---|
| Pustynia, Candy, Coral Cove | 22 min / 2,5 h / 3,7 h | 6 / 12 / 13% | bez zmian |
| Volcano Forge | 9,3 h | 21% | **24%** (7,1 h) |
| Cosmic Arena | 20,3 h | 21% | **28%** (14,5 h) |
| Aurora Glacier | 32,7 h | 21% | **30%** (22,7 h) |
| Neon City | 45,8 h | 19% | **31%** (31,7 h) |
| Sky Olympus | 62,9 h | 18% | **31%** (43,2 h) |
| Haunted Hollow | 81,9 h | 16% | **30%** (57,5 h) |
| Dragon Shrine | 98,9 h | 14% | **28%** (71,3 h) |

- Początek gry się nie zmienia, a dalej droga jest krótsza o prawie jedną trzecią zamiast jednej piątej.
- Większy mnożnik prawie nic by nie dał: przy ×5 i ×9 koniec gry przybliża się o 31% zamiast 28%. Mniejszy też niewiele zmienia: przy ×2 i ×4 jest 24%.
- Nine zostaje poniżej pierwszego zwierzaka SECRET (×8), więc sekretne dalej są najlepsze.

**Stukanie (27.12.2026):** kto stuka w pojedynku, dla tego każdy bramkarz jest do 25% słabszy ([[Szczęście i strzał]]). Symulacja gra bez stukania, więc prawdziwi gracze przejdą każdą krainę trochę wcześniej niż w tabelach.

**Zakupy za Robux (24 gry po 30 h, wszystko kupione na starcie):**

| Zakup | Pustynia | Candy | Coral Cove | Volcano Forge | Cosmic Arena |
|---|---|---|---|---|---|
| nic | 22 min | 2,3 h | 3,6 h | 9,2 h | 21,2 h |
| 10 kul | 13 min | 1,4 h | 2,3 h | 5,6 h | 11,6 h |
| komplet przepustek | 12 min | 1,2 h | 1,8 h | 4,6 h | 10,5 h |
| komplet i 50 kul | 7 min | 39 min | 1 h | 2,1 h | 4,4 h |

- To model z założeniami agenta. Prawdziwi gracze będą wolniejsi.
- Samo kopanie nigdy nie dochodzi do pustyni, samo bieganie dochodzi tam rzadko.

## Szybkość i szczęście
Szybszy kotek ładuje szczęście więcej niż proporcjonalnie (`K.PED`). Ile sekund czystego biegu do pełnego wskaźnika:

| Buty | Tempo | Trawa | Pustynia | Candy |
|---|---|---|---|---|
| bez | ×1 | 13 s | 22 s | 37 s |
| piąte | ×1,8 | 7 s | 12 s | 20 s |
| dziewiąte | ×2,9 | 4 s | 8 s | 12 s |
| ostatnie | ×4,4 | 3 s | 5 s | 8 s |

Na candy bez butów obrońcy prawie nigdy nie dają dobiec do pełna.

Od trzynastej pary butów szybkość rośnie już tylko po trochu (osiemnasta para +110%, od dwudziestej czwartej do ostatniej, dwudziestej ósmej, +116%, czyli 36,7 studa na sekundę), za to mocniej rośnie siła. Szybszy kotek byłby na boisku nie do opanowania.

## Limity liczb
Monety mają sufit 1e27 (1Oc), siła 1e18, a skróty idą do Oc: K, M, B, T, Qa, Qi, Sx, Sp, Oc. Sufit podniosły wielkości po INFINITE: najdroższy zwierzak gry, STELLAR ULTIMATE Blossom Dragon, zarabia 240Sx na sekundę. Na ekranie liczba ma najwyżej 7 znaków.

## Miejsca w zagrodzie
Od 5 do 20, po jednym za monety. Od 29.12.2026 każde kupione daje na stałe +5% zarobku całej zagrody, czyli z kompletem dwudziestu +75%. Miejsca 17–20 kosztują 5B, 100B, 500B i 250T.

## Słabe miejsca
- **Po ok. 45–50 godzinach** prawie wszystko jest kupione i zostają zwierzaki MYTHIC i wyżej oraz sekretne strzały → [[Pytania otwarte]] 3.
- **Po 10. godzinie** nowa rzecz do kupienia trafia się co ok. godzinę, po 20. co ok. 2 godziny. Pomogą tylko nowe przedmioty.
- **Trening leci sam,** więc zostawiona gra nabija siłę.
- Między trawą a pustynią ceny skaczą ok. 25 razy, bo tak skacze dochód.

Powtórzenie: `python -B narzedzia/balans/uruchom.py symulacja` (wymaga zmiennej `LUAU` ze ścieżką do `luau.exe`). Z bohaterami filmu i bez nich: `… symulacja bohaterowie 60 160 dama=3` (ok. 2 min; liczy grę bez nich, z dwojgiem i z całą drużyną z Katalogu; przy mniejszej liczbie gier wynik skacze o kilka punktów).
