---
status: polecenie
tags: [gra, zwierzaki]
---
# Zwierzaki

## Jak się je zdobywa
Po golu bramkarz podnosi piłkę nad głowę (zbliżenie, gracza nie widać) i rzuca ją przed kamerę. Już w łapach piłka dostaje barwy krainy, a przy lądowaniu wyskakują z niej kocie uszy, zamek z łapką i ozdoby: to kapsuła. Trzęsie się i dopiero potem otwiera. Wypada świecący orb, który **uczciwie mówi, co jest w środku**: szary to przeciętny zwierzak, fioletowy i złoty coś lepszego, a wielkość orbu idzie za wielkością zwierzaka. Na ziemi staje sylwetka ze znakiem zapytania i zaczyna się losowanie: sylwetki zmieniają się jedna za drugą, a u góry rośnie „1 in N”. To zawsze liczba całkowita, od „1 in 2” w górę. Im rzadszy zwierzak, tym mocniej reaguje bramkarz. Całość trwa 9–12 s; dotknięcie skraca początek, SKIP resztę. Po pokazaniu model zwierzaka znika z boiska.

![[gra_notatnik_kapsula.jpg]]
*Dolny rząd: bramkarz z piłką, kapsuła, odsłonięty zwierzak.*

**Każda kraina ma swoją kapsułę** ([[Uwagi Pawła po trzecim graniu 25.12.2026]]; wygląd to `propozycja` agenta):
- **Łąka:** zielone wieko z trawą, czterolistna koniczyna, stokrotka i malinowy kwiat.
- **Pustynia:** turkusowo-piaskowe pasy, schodkowa piramida, skrzydła skarabeusza.
- **Candy:** cukierek w papierku, lukier z posypką, bita śmietana z wisienką.

Skin mówi tylko, z której krainy jest zwierzak. Rzadkość pokazuje dopiero orb.

## Jakie są (`propozycja` agenta: dobór i nazwy)
| Strefa | Common | Uncommon | Epic | Legendary |
|---|---|---|---|---|
| Trawa | Clover Bunny | Striker Duck | Winger Fox | Golden Stag |
| Pustynia | Cactus Hedgehog | Dune Fennec | Golden Scarab | Little Sphinx |
| Candy | Gummy Bear | Cupcake Hamster | Cotton Sheep | Rainbow Dragon |

- **Warianty:** zwykły, gold, rainbow, diamond.
- **Wielkości:** small, normalna, big, huge, colossal.
- Rodzaj, wariant i wielkość razem dają monety na sekundę.
- **Wygląd:** zwierzaki, kapsuła i orb są z małych kostek ([[Styl MIX]]). Wariant to te same kostki w innych barwach, po których biegnie blask, tęcza albo błyski.

## Zagroda
Na start mieści się 5 zwierzaków, kolejne miejsca kupuje się po jednym za monety, do 20. Reszta czeka w ekwipunku.

Liczba na start to `propozycja`: Paweł powiedział „na początek masz max 10”, a zaraz potem „możesz mieć 6, 7, 8, 9, 10, max tak do 20”. Zmiana to jedna liczba (`K.MIEJSCA` w Katalogu).

Gdy zagroda i plecak są pełne, najsłabszy zwierzak sprzedaje się sam, a gracz widzi za ile. Gdy pełna jest tylko zagroda, nowy idzie do plecaka, a jeśli zarabiałby więcej od któregoś w zagrodzie, podpowiedź mówi „BETTER PET IN YOUR BAG!” ([[Pytania otwarte]] 5).

Zwierzaki chodzą po zagrodzie w swojej wielkości, trochę większe niż w kapsule (`K.ROZMIARY` w Katalogu, pole `wZagrodzie`). Gdy nie mieszczą się bez ścisku, maleją wszystkie razem: w większych zagrodach zdarza się to już tylko dwudziestu kolosalnym lisom, do ok. 91%.

**Nad każdym zwierzakiem stoi jego zarobek,** na przykład „+540K/s”, bez tła, także w zagrodach innych graczy. Widać go z ok. 66 studów od kamery; gdy dwa napisy zachodzą na siebie, zostaje bliższy. Moduł: `wspolne/Zwierzaki/Zarobki.luau`.

Inni gracze widzą zagrodę, więc duży i rzadki zwierzak jest powodem do dumy.
