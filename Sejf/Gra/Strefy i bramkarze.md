---
status: polecenie
tags: [gra, strefy]
---
# Strefy i bramkarze

| Strefa | Bramkarz | Obrona | Szczęście do | Obrońcy |
|---|---|---|---|---|
| Trawa — MEADOW PITCH | Rookie Keeper | bez skilla | ×3 | 1 |
| Pustynia — DESERT ARENA | Lucky Fortress | Lucky Fortress | ×6 | 2 |
| Candy — CANDY STADIUM | Cardboard Titan | Cardboard Titan | ×12 | 3 |
| Ocean — CORAL COVE | Tidal Claw | Tidal Claw | ×20 | 3 |
| Wulkan — VOLCANO FORGE | Magma Maw | Magma Maw | ×32 | 3 |
| Kosmos — COSMIC ARENA | Event Horizon | Event Horizon | ×50 | 3 |
| Lodowiec — AURORA GLACIER | Avalanche Yeti | Avalanche Yeti | ×58 | 3 |
| Miasto — NEON CITY | Neon Ronin | Neon Ronin | ×66 | 3 |
| Olimp — SKY OLYMPUS | Golden Gates | Golden Gates | ×75 | 3 |
| Nawiedzone miasteczko — HAUNTED HOLLOW | Pumpkin Reaper | Pumpkin Reaper | ×82 | 3 |
| Smocza świątynia — DRAGON SHRINE | Temple Bellkeeper | Temple Bellkeeper | ×90 | 3 |

Podział bramkarzy, mnożniki i liczba obrońców to `propozycja` agenta. Od Pawła: trzy strefy na start, pierwszy bramkarz łatwy i bez skilla, wymagana siła nad głową, a od 26.12.2026 trzy nowe krainy, każda z bramkarzem, który ma własny skill ([[Polecenie Pawła – duży update 26.12.2026]]), i jeszcze trzy ([[Polecenie Pawła – trzy krainy i dziesięć strzałów 26.12.2026]]), a na końcu dwie ([[Polecenie Pawła – dwie krainy i osiem strzałów 26.12.2026]]).

- Gol pada zawsze, gdy siła strzału dorównuje sile bramkarza. Bez losowania.
- **Boiska od 26.12.2026 są większe** ([[Polecenie Pawła – pasek exp i większe boiska 26.12.2026]]): 64 × 107 studów zamiast 52 × 91, bramka 16 zamiast 12,4. Wymiary: `BoiskoDane.luau`.
- Pasy leżą jeden za drugim. Można przejść dalej bez pokonania bramkarza; nad przejściem widać nazwę i siłę następnego.
- Wymagana siła jest przyklejona nad bramkarzem: zielona, gdy gracz da radę, czerwona, gdy nie.
- Piłka, bramkarz i obrońcy są tylko dla gracza. Na boisku gracz jest sam: innych graczy widać tylko na placu ([[Polecenie Pawła – sześciu graczy i osobne boiska 29.12.2026]]).
- Siła bramkarzy od 29.12.2026: 25, 3K, 140K, 2.5M, 70M, 4.5B, 300B, 9T, 160T, 1.3Qa, 7Qa. Niższa niż przedtem, żeby nowe krainy przychodziły częściej ([[Ekonomia i balans]]).
- **Nowe obrony:** Magma Maw to wielka paszcza z zastygłej lawy, która łapie piłkę zębami. Event Horizon to czarna dziura z pierścieniem i księżycami, która wciąga strzał.
- **Druga trójka:** Avalanche Yeti wstaje z lawiny i zamyka piłkę w wielkich dłoniach. Neon Ronin jednym cięciem świecącej klingi rozpina siatkę z neonów. Golden Gates zatrzaskuje przed piłką złote wrota.
- **Dwie najnowsze:** Pumpkin Reaper budzi za bramką dyniowego olbrzyma z ogrodową kosą; kosa grzęźnie w murawie, więc olbrzym łapie piłkę zębami. Temple Bellkeeper pcha belkę w olbrzymi dzwon, który spadł z nieba, a pierścienie dźwięku zatrzymują piłkę w powietrzu.

## Trybuny
Kibice dopingują gracza ([[Polecenie Pawła – kibice 26.12.2026]]; szczegóły to `propozycja` agenta):
- Patrzą za graczem, a im więcej szczęścia, tym głośniej: idzie fala, w górę lecą szaliki i flagi, wyjeżdżają tabliczki GO!, MEOW!, łapka i serce.
- Przed strzałem milkną na pół sekundy.
- Po golu skaczą i strzelają konfetti, tym dłużej, im rzadszy skill. Drugi raz cieszą się, gdy kamera wraca do kotka, bo w scenie strzału trybun nie widać.
- Po obronie i po stracie piłki jęczą, a zaraz potem dopingują dalej.
- Kod: `wspolne/Kibice.luau`, liczby w tabeli `L` na górze.

## Okno świata
Jedenaście pasów naraz przeciążyłoby telefon. W całości stoi tylko pas gracza i jego sąsiedzi, dalszy to zarys, reszta jest schowana i dochodzi po trochu podczas biegu. Gdy pas nie zdąży się zbudować, stoi zapora LOADING. Pilnuje tego test „pasy”: najwyżej 1066 części i 406 tys. trójkątów naraz (cały świat ma 3183 części). Niebo każdej krainy widać tylko w niej.
