---
status: polecenie
tags: [gra, skille]
---
# Strzał braci: Red Thread

Z poleceń [[Polecenie Pawła – braterski strzał i nowa historia braci 28.12.2026]] i [[Polecenie Pawła – budowa strzału braci i szkic odcinka 6 28.12.2026]]: nowy strzał do zdobycia, w którym gracz **przywołuje czarnego kota**, brata bohatera, i strzelają razem.

**Ustalił Paweł:** nazwa RED THREAD; jeden krzyczy „RED!!”, drugi przy strzale dokłada „THREAD!!”; pewna nagroda za **77 goli** (C-31); w grze ma być miejsce, w którym gracz sprawdzi nagrody za gole. Reszta tej notatki to `propozycja` agenta.

- **Pomysł:** nitką jest szalik, który bracia nosili razem i który czarny przegryzł przy pożegnaniu (odcinek 6, [[Film anime na TikToka]]). W Japonii czerwona nitka (赤い糸) łączy tych, którzy mają się spotkać. To motyw ludowy, więc wolno go użyć każdemu.
- **Japoński napis na planszy (cztery znaki):** 運命赤糸, skrót od 運命の赤い糸, „czerwona nitka przeznaczenia”.
- **Rzadkość:** HERO, czerwień i złoto, poza drabiną, jak bohaterowie filmu. Zamiast „1 IN N” stoi „77 GOALS!”.
- **Siła i szczęście:** jak najlepszy strzał gracza, bez premii, którą ma płatny Midas Paw.

## Co widać (tak jest w grze, 29.12.2026)
1. **„RED!!”** Kotek krzyczy z zamkniętymi oczami i rzuca swój urwany szalik w ciemność, która wyrasta z murawy. Od jego nóg rozchodzi się szarość jak na starej kartce, czerwona zostaje nitka. Szalik nagle staje w powietrzu, bo ktoś go złapał. W ciemności otwiera się dwoje oczu jak lód.
2. **Brat.** Szarpnięcie, ciemność rozpada się na kostki i wychodzi z niej czarny kot w granatowej koszulce z siódemką.
3. **Młot.** Brat kręci kotkiem na szaliku jak na karuzeli, a za kotkiem zostaje w powietrzu czerwony krąg.
4. **„THREAD!!”** Naciągnięty szalik podrzuca piłkę jak trampolina i obaj kopią ją w tej samej chwili. Szalik pęka na dwie połówki, a z każdej wychodzi nitka.
5. **Lot.** Dwie nitki splatają się za piłką w ogromną kocią głowę, przeplecioną jak w zabawie sznurkiem na palcach (po angielsku *cat's cradle*, „kocia kołyska”).
6. **Siłowanie.** Głowa z nitki napiera na bramkarza, a zza kotka na planszy wychyla się brat i ciągnie tę samą nitkę.

**Gol:** nitka owija bramkę jak paczkę i zaciska wielką **kokardę**. Razem z nią kolory wracają falą od bramki, a bracia zeskakują przed bramkę i przybijają piątkę.
**Obrona:** nitka mięknie i opada. Bracia wtaczają się razem z czerwonym motkiem i siadają po jego bokach, a w głowach im się kręci. Świat zostaje szary jeszcze przez chwilę (ok. sekundy po złapaniu piłki), potem kolory wracają same, zanim skończy się scena.

**Dla dzieci:** szalik i nitka przez cały strzał są w łapach albo w powietrzu, zawsze z dala od szyi i pyszczków obu braci i bramkarza: przy jego głowie nitka po prostu się urywa, a wstążka na bramce biegnie nad nim. Pilnuje tego test ze wszystkimi bramkarzami (`narzedzia/podglad/tor_test.py`). Dlatego po obronie bracia nie są zawinięci w kłębek, jak było w pierwszym pomyśle.

**Różni się od innych:** jedyny strzał, w którym świat traci kolory. Od Galaxy Yarn (kosmiczne kłębki) odróżnia go cienka, prosta kreska zamiast kuli włóczki.

## Zdobywanie
Najpierw kapsuła ze zwierzakiem za tego samego gola, jak zawsze. Zaraz po niej wiatr przynosi starą, wyrwaną kartkę, tę samą, którą bracia znaleźli w odcinku 6, i przykleja ją kotkowi do pyszczka. Kotek ją odkleja i czyta: dwa koty, piłka i czerwona kreska, dół oderwany, napis NEEDS TWO. Kreska ożywa, schodzi z kartki, wraca z brakującym dołem, przyszywa go pięcioma ściegami i wyszywa napis RED THREAD, a na końcu wiąże się w kokardę. Potem godło, baner z japońskim napisem, „77 GOALS!” i przyciski, po ok. 13 sekundach (dotknięcie przyspiesza). Kto ma już ponad 77 goli, dostaje kartkę przy następnym golu.

## Nagrody za gole w jednym miejscu
Zrobione 29.12.2026. Okno **GOAL REWARDS** otwiera licznik pod monetami na placu: ile goli ma gracz i wszystkie nagrody po kolei na czerwonej nitce, zdobyte z ptaszkiem, następna z paskiem ([[Ekrany]]).

| Gole | Nagroda |
|---|---|
| 2 | Two the Penguin |
| **77** | **Red Thread** |
| 88 | Lady Eight |
| 250 | Big One |
| 999 | Nine the Fox |

**Ile to trwa:** 77 goli to zwykle ok. 1,6 godziny gry (symulacja: 71 minut przy małym treningu, 2,4 godziny przy dużym). Tempo gry się nie zmienia, bo strzał jest dokładnie tak dobry, jak najlepszy strzał gracza z notatników. Red Thread i Lady Eight dzieli tylko 11 goli, a między 2 a 77 golami nie ma żadnej nagrody.

## Pomysły, z których Paweł wybierał
Midnight Sun (noc i słońce; odpadł, bo strzałów ze słońcem jest już dużo), One Heartbeat (dwa serca), Cardboard Rocket (karton jako rakieta), Unlucky Seven (pech bramkarza), Mudball (kula błota), Pinball Brothers (boisko jak fliper; przez chwilę wybrany, ale to też nazwa prawdziwej firmy).

## Dla programisty
- **Strzał:** `zrodla/pojedynek/Ataki/bracia/`. `Plan.luau` ma wszystkie chwile i ruch obu braci, `Strzal.luau` szalik, nitkę, głowę, bramkę i motek. Modele: `modele/skille/bracia_kot.py` (rudy bez zmian, czarny to te same bryły w innych barwach) i `bracia.py` (motek).
- **Szary świat:** nastrój `szary` (`Boisko.luau`, `Swiat.luau`), jedenaście wyblakłych atlasów krain robi `narzedzia/mix/szary.py`. Po golu kolory wracają od `StylAtaku.DZIEN`, po obronie jak w innych strzałach.
- **Kartka:** `zrodla/klient/Kartka.luau`, ruch z Blendera w `KartkaDane.luau` (pisze go `swiat/bracia/kartka_zapiecz.py`). Podgląd: notatnik `kartka` w `podglad_notatnik.py`. W grze puszcza ją panel admina: wybrać Red Thread i nacisnąć NOTEBOOK.
- **Baner i ikona:** `swiat/bracia/baner.py`, `narzedzia/mix/ui.py` (`SkillBracia`).
- **Dźwięk:** sama synteza, bez głosów z filmu. Nitka brzmi jak struna i prowadzi melodię: samotne A, gdy ktoś łapie szalik, akord przy „THREAD!!”, trzy pociągnięcia coraz wyżej, C-dur, gdy wracają kolory (`swiat/strzaly_dzwiek/gra_runda10.py`).
- Zasady: `KONTRAKT.md`.
