---
status: polecenie
tags: [gra, lobby]
---
# Lobby i sklepy

Wspólne dla graczy na serwerze. Cały świat to jeden korytarz między ścianami, pas za pasem ([[Uwagi Pawła po pierwszym graniu 25.12.2026]]):

1. **Rząd sześciu zagród**, obok siebie, w odstępach. Każda ma 34 × 68 studów (od 26.12.2026, wcześniej 34 × 60) i stoi 14 studów dalej od placu niż dawniej, za deptakiem wzdłuż bram, a dziedziniec jest przy nich szerszy od reszty korytarza, żeby zmieściły się największe zwierzaki. Pierwszy gracz dostaje zagrodę na środku, następni coraz dalej od niego.
2. **Pusty plac** do treningu, tu kotek zaczyna. Po bokach po jednym klombie z kwiatami i ławkami. Drzewa zasłaniały skrajne zagrody, więc od 26.12.2026 ich tam nie ma (uwaga Pawła); wielkie drzewa stoją za murem.
3. **Trzy sklepy** po bokach wejścia na łąkę (`propozycja` agenta; w ich dawnym miejscu stoją teraz zagrody).
4. **Dziewięć pasów z boiskami**: łąka, pustynia, candy, Coral Cove, Volcano Forge, Cosmic Arena, Aurora Glacier, Neon City, Sky Olympus. Portali nie ma, przechodzi się po bokach bramki → [[Strefy i bramkarze]]

**Tabliczka przed zagrodą** ([[Polecenie Pawła – większe pety, ruletka, tajny strzał 26.12.2026]]): „PETS 7/12”, a u właściciela pod spodem „E +1” z ceną następnego miejsca. E, X na padzie albo dotyk w kręgu obok kupuje miejsce, a tabliczka podskakuje i strzela kostkami. Przy 20/20 pisze MAX. Tabliczki innych graczy pokazują samo „ile na ile”.

**Gracze na serwerze** ([[Polecenie Pawła – sześciu graczy i osobne boiska 29.12.2026]]):
- Najwyżej **sześciu**, tyle ile zagród. Limit ustawia się na stronie gry (`serverSize`, przedtem 50), a w kodzie to `K.GRACZE`. Nowa liczba zagród wymaga zmiany w obu miejscach.
- **Widzą się tylko na placu:** kotki, nazwy, zagrody i zwierzaki. Kto wszedł na boisko, znika innym z oczu i sam nie widzi nikogo.
- **Do cudzej ani wolnej zagrody nie da się wejść:** w bramie stoi furtka. Własna jest otwarta, każdy widzi to po swojemu. Miejsca w zagrodzie kupuje tylko właściciel.

Sklep za Robux nie stoi na placu, otwiera go przycisk SHOP na ekranie → [[Sklep za Robux]]

| Sklep | Co daje | Karta |
|---|---|---|
| **Buty** (24) | szybkość, od czwartej pary też mnożnik siły | obrazek butów, szybkość `+5%`, siła `x1.05` |
| **Bramki** (21) | więcej siły za każde kopnięcie | obrazek bramki, `+1 PER KICK` |
| **Notatniki** (9) | losują skill | obrazek notatnika, szansa na każdy skill w procentach |

- Podejście do kręgu przed ladą i **E** otwiera okno. Cztery karty na stronę, reszta w dół.
- Sklep otwiera się od razu na pierwszej rzeczy, na którą gracza stać.
- GOALS i NOTEBOOKS stoją od 26.12.2026 bliżej drogi, a szyld GOALS jest niższy, więc nie wchodzi pod monety na ekranie.
- Co trzy przedmioty inny kolor karty: zielony, niebieski, różowy, złoty. Notatniki mają każdy swój.
- Cena stoi na zielonym przycisku. Kogo nie stać, widzi szary przycisk i czerwoną cenę; kupiona rzecz ma EQUIP albo EQUIPPED.
- Kupione buty od razu widać na łapach. Bramkę widać przy treningu.
- Ceny i liczby: `zrodla/wspolne/Katalog.luau`, opis w [[Ekonomia i balans]].
- **Wygląd:** plac jest z klocków w pixel arcie ([[Styl MIX]]). Nad sklepami szyldy BOOTS, GOALS i NOTEBOOKS, nad zagrodą nazwa gracza albo FREE SPOT. Sprzedawcy to dalej gładkie kotki. Zdjęcia okien: [[Ekrany]].

Buty nie dają szczęścia (poprawka Pawła z tego samego nagrania).
