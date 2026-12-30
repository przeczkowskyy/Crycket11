---
status: propozycja
tags: [gra, zwierzaki, skille]
---
# Rzadkości

Paweł 26.12.2026: późniejsze krainy mają mieć wyższe rzadkości, bez common i rare, z nowymi nazwami w rodzaju „primal”; to samo skille z dalszych notatników; SECRET zawsze najlepszy ([[Polecenie Pawła – nowe rzadkości i animacje zdobywania 26.12.2026]]). Nazwy, kolejność i barwy to `propozycja` agenta.

## Drabina
COMMON → UNCOMMON → RARE → EPIC → LEGENDARY → MYTHIC → DIVINE → **PRIMAL → ASTRAL → ASCENDED → ETERNAL → GODLY → OMEGA** → SECRET

Najrzadsze wydania zwykłych zwierzaków mają osobne nazwy: **IMMORTAL → SUPREME → LIMITLESS** (niżej).

- Pogrubione są nowe. Każda z nich ma **dwie barwy**, które przechodzą jedna w drugą, bo jednolitych, które dziecko odróżni, już nie ma.
- Im dalsza kraina albo droższy notatnik, tym wyżej na drabinie zaczyna to, co z nich wypada. Szanse i zarobki się od tego nie zmieniły.
- Gold, ruby, HUGE i dalsze wydania podnoszą rzadkość zwierzaka tak jak dotąd, najwyżej o jeden–dwa szczeble nad najrzadszy gatunek krainy; dalej jest IMMORTAL, SUPREME i LIMITLESS.

## Nad drabiną: IMMORTAL, SUPREME, LIMITLESS
Zwykły zwierzak nigdy nie nazywa się SECRET, nawet w największej wielkości ([[Polecenie Pawła – nowe rzadkości zamiast SECRET 30.12.2026]]). SECRET mają tylko prawdziwe sekretne, Midnight Kitsune z kuli i sekretne strzały. Nazwy, progi i wygląd to `propozycja` agenta.

| Rzadkość | Od kiedy | Przykład | Wygląd |
|---|---|---|---|
| IMMORTAL | dotychczasowy próg SECRET krainy (klasa 8) | zwykły Winger Fox BEYOND | szmaragd w złotych rogach |
| SUPREME | 10 razy rzadziej | zwykły Winger Fox ABSOLUTE | róż z błękitnymi błyskawicami |
| LIMITLESS | 100 razy rzadziej | zwykły Winger Fox ULTIMATE | tęczowe promienie, iskry jak na SECRET |

- Progi 100 i 10 000 były za wysokie, z kapsuły nikt by tych nazw nie zobaczył. Paweł kazał obniżyć „tak, żeby było dobrze” (30.12.2026); liczby 10 i 100 wybrał agent.
- Szansa na gol przy pełnym pasku: w Cosmic Arena ze strzałem ×100 IMMORTAL 1 na 24 tys., SUPREME 1 na 160 tys., LIMITLESS 1 na 1,3 mln; w Dragon Shrine z ×560 1 na 16 tys., 1 na 137 tys., 1 na 1,1 mln. Dowolny SECRET: zawsze 1 na 4255.
- Szanse, zarobki i długość sceny w kapsule się nie zmieniły. Do ostatniego awansu orb wygląda tak samo jak przy sekretnym, więc niespodzianka zostaje.
- Strzałów w tych rzadkościach nie ma, więc nie mają obręczy przycisku.

## Poza drabiną: HERO
Bohaterowie filmu (Two the Penguin, Lady Eight) mają własną rzadkość **HERO**: czerwień szalika i złoto, czerwony kafelek z gwiazdkami i czerwono-złota tabliczka. Nie da się ich wylosować, przychodzą za liczbę goli, więc zamiast „1 IN N” gracz widzi „2 GOALS!” (`propozycja` agenta, szczegóły: [[Zwierzaki]]).
Tak samo HERO jest strzał braci: „77 GOALS!” ([[Strzał braci Red Thread]]).

## Jak wyglądają
![[rzadkosci.png]]
Od PRIMAL w górę każda rzadkość ma własny kafelek, ramę tabliczki i obręcz przycisku strzału (`propozycja` agenta):
- **PRIMAL** pazury i liście, **ASTRAL** gwiazdy i mgławica, **ASCENDED** pióra i schody światła;
- **ETERNAL** wstęga bez końca i kryształy, **GODLY** promienie i wawrzyn, **OMEGA** pękające klocki z ogniem;
- **SECRET** czarne klocki w złotej oprawie z koroną. Przerysowany, żeby przy OMEGA dalej wyglądał na najlepszy.

## Zwierzaki
| Kraina | najzwyklejszy | drugi | trzeci | czwarty | najrzadszy gatunek |
|---|---|---|---|---|---|
| MEADOW PITCH | COMMON | UNCOMMON | EPIC | LEGENDARY | – |
| DESERT ARENA | COMMON | UNCOMMON | EPIC | LEGENDARY | – |
| CANDY STADIUM | UNCOMMON | RARE | LEGENDARY | MYTHIC | – |
| CORAL COVE | UNCOMMON | RARE | LEGENDARY | MYTHIC | DIVINE |
| VOLCANO FORGE | RARE | EPIC | MYTHIC | DIVINE | PRIMAL |
| COSMIC ARENA | RARE | EPIC | MYTHIC | DIVINE | PRIMAL |
| AURORA GLACIER | EPIC | LEGENDARY | DIVINE | PRIMAL | ASTRAL |
| NEON CITY | EPIC | LEGENDARY | DIVINE | PRIMAL | ASTRAL |
| SKY OLYMPUS | LEGENDARY | MYTHIC | PRIMAL | ASTRAL | ASCENDED |
| HAUNTED HOLLOW | MYTHIC | DIVINE | ASTRAL | ASCENDED | ETERNAL |
| DRAGON SHRINE | DIVINE | PRIMAL | ASCENDED | ETERNAL | GODLY |

## Skille
| Notatnik | Losowanie zaczyna od | Najlepszy zwykły skill |
|---|---|---|
| School | COMMON | Inkborn Dragon (LEGENDARY) |
| Leather | COMMON | Inkborn Dragon (LEGENDARY) |
| Ancient | COMMON | Frost Comet (LEGENDARY) |
| Pearl | UNCOMMON | Phoenix Flare (DIVINE) |
| Molten | RARE | Butterfly Effect (PRIMAL) |
| Cosmic | EPIC | Supernova Lion (PRIMAL) |
| Frozen | EPIC | Shadow Swarm (ASTRAL) |
| Neon | LEGENDARY | Bullet Express (ASCENDED) |
| Divine | MYTHIC | Solar Chariot (ETERNAL) |
| Haunted | DIVINE | Royal Checkmate (GODLY) |
| Dragon | DIVINE | Twin Dragons (OMEGA) |

- Skill ma jedną rzadkość wszędzie, niezależnie od notatnika, z którego wypadł. Lista: [[Notatniki i skille]].

## Dla programisty
- **Rzadkość** (nazwa, barwa, miejsce na drabinie) i **klasa** (rozmach sceny, 1–8) to dwie różne rzeczy: `K.DRABINA`, `K.RZADKOSCI`, pole `start` w `K.STREFY` i `K.NOTATNIKI`; liczą je `Wzory.klasa`, `Wzory.rzadkosc`, `Wzory.klasaSkilla`. IMMORTAL, SUPREME i LIMITLESS to `K.NAD`, próg to pole `od`.
- Przesunięcie całej krainy to jedna liczba: `start`.
