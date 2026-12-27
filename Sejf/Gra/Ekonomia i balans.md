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
| ok. 5 min | pierwszy notatnik |
| 20–30 min | pokonany bramkarz pustyni |
| 2–3 h | pokonany bramkarz candy |
| ok. 10 h | najdroższe rzeczy |

- Zawsze jest coś do kupienia w ciągu 2–4 minut grania.
- Najlepiej wychodzi się na mieszaniu treningu i boiska. Samo stanie i kopanie nie może wygrywać.
- Późniejsza strefa zawsze daje więcej niż wcześniejsza.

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
Monety mają sufit 1e22 (10Sx), siła 1e18, a skróty idą do Sx: K, M, B, T, Qa, Qi, Sx. Na ekranie liczba ma najwyżej 7 znaków.

## Miejsca w zagrodzie
Od 5 do 20, po jednym za monety. Miejsca 17–20 kosztują 25B, 180B, 8T i 30T. Szóste wypada ok. 6. minuty, dziesiąte ok. 15. minuty, piętnaste ok. 2 h, dwudzieste ok. 19 h.

## Słabe miejsca
- **Po ok. 120 godzinach** wszystko jest kupione i zostają zwierzaki MYTHIC i wyżej oraz sekretne strzały → [[Pytania otwarte]] 3.
- **Między 6. a 9. godziną** nowa rzecz do kupienia trafia się co ok. 30 minut. To najwolniejsze miejsce gry.
- **Trening leci sam,** więc zostawiona gra nabija siłę.
- Między trawą a pustynią ceny skaczą ok. 25 razy, bo tak skacze dochód.

Powtórzenie: `python -B narzedzia/balans/uruchom.py symulacja` (wymaga zmiennej `LUAU` ze ścieżką do `luau.exe`).
