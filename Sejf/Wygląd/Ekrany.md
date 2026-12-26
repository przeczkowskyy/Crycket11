---
status: propozycja
tags: [wygląd, ui]
---
# Ekrany

Układ rysuje agent, elementy wymienił Paweł. Wszystkie ekrany są w stylu MIX: ramki z klocków, ikony i litery z pikseli. Zasady: [[Styl MIX]].

![[gra_okna.jpg]]
*Zrzuty z gry, 25.12.2026: sklepy, plecak, panel admina.*

![[gra_telefon.jpg]]
*Udawany telefon w Studio: plac, próba w treningu, boisko, starcie, kapsuła.*

| Ekran | Elementy | Stan |
|---|---|---|
| **Ekran ładowania** | obraz gry składa się z klocków, nazwa gry na klockach, pasek z 18 klocków w barwach sześciu krain, tocząca się piłka, 13 porad; na koniec ściana klocków się rozsuwa. Postęp jest prawdziwy | działa w Studio |
| **Przejścia** | cztery pasy z klocków ze schodkowym brzegiem zakrywają ekran, LOADING z ruszającymi się kropkami | działa w Studio |
| **Plac** | w lewym górnym rogu monety, w lewym dolnym siła, oba bez tła; między nimi przycisk plecaka, sloty na dole (tylko zajęte), nad nimi pasek poziomu; przy sklepie zielony przycisk | działa w Studio |
| **Próba w treningu** | koło z klocków wokół kotka ze złotym polem, „PERFECT! x2”, znaczek x2 przy sile | działa w Studio |
| **Sklep** (3) | cztery karty na stronę, przewijanie; na karcie przycisk z ceną, po zakupie EQUIP albo EQUIPPED | działa w Studio |
| **Ekwipunek** | zakładki: skille (tylko zdobyte), notatniki, buty, bramki, zwierzaki; po lewej kafelki, po prawej opis i przyciski; w zwierzakach zakup miejsca w zagrodzie | działa w Studio |
| **Sklep za Robux** | baner z żywą kulą i zwierzakami, sześć kart z szansą i zarobkiem, paczki 1, 5 i 10, zakładka 2X PASSES, YOUR ORBS, otwieranie do dziesięciu kul ze SKIP | w grze; sprawdzony w Studio i na udawanym iPhonie 7, zakup udawany |
| **Boisko** | wskaźnik szczęścia u samej góry (w pasku Robloxa, żeby nie zasłaniał siły bramkarza), HOME pod plecakiem, przycisk strzału z obrazkiem skilla, obok SPIN z odliczaniem (ruletka), wymagana siła nad bramkarzem | działa w Studio |
| **Strzał** | plansze starcia z liczbami ATTACK i DEFENSE, koniczynka i rosnące szczęście bez tła, GOAL! albo SAVED!, przycisk SKIP | działa w Studio |
| **Notatnik** | biegnące żarówki, tabliczka z nazwą rzadkości przy każdym awansie, znaki wyskakujące z kartek, znak skilla z klocków, baner skilla: znaki u góry, pod nimi angielska nazwa, na końcu „1 in N” | działa w Studio |
| **Kapsuła** | czarne pasy i zbliżenie na bramkarza, napis klasy przy każdym awansie orbu (UNCOMMON! … MYTHIC!), zmieniające się sylwetki, rosnące „1 in N”, nazwa na tablicy w złotej ramie i w barwie rzadkości, wariant, wielkość, monety na sekundę bez tła | działa w Studio |

Wszystko ma działać na telefonie, klawiaturze i padzie. Sprawdzone po zmianie stylu (25.12.2026) w Studio: klawiatura oraz udawane Galaxy A06, iPhone 7, iPhone 13 i iPad 9. Pad tylko w podglądzie. Niesprawdzone: prawdziwy telefon i pad. „Reset Character” w menu Robloxa jest wyłączone, bo psuło sterowanie.

- Pasek pokazuje tylko zajęte sloty; na telefonie najwyżej sześć, na wąskim ekranie komputera tyle, ile się mieści. Reszta jest w plecaku.
- Na dole zawsze jedno zdanie, co teraz zrobić, a cel pokazuje złota strzałka.
- Na telefonie monety stoją u góry po lewej, plecak obok nich, Home pod plecakiem, a siła tuż nad gałką.
- Gałka na telefonie to dalej gałka Robloxa, tylko w naszych obrazkach: ramka slotu i biały klocek (`GALKA` w `klient/init.client.luau`).
- Na padzie: Y trening, X strzał i otwieranie, B dom i zamknięcie, Select plecak. Pierwszy slot ma znak Y, reszta slotów nie ma cyfr.
- Slot, o którym mówi podpowiedź, podskakuje.
- „LUCK x2” (mnożnik skilla) i „x1.8 FAST” (tempo z butów) stoją bez tła po prawej stronie wskaźnika szczęścia.
- **Ramy są złote** ([[Uwagi Pawła po trzecim graniu 25.12.2026]]): okna, zakładki, sloty, pasek poziomu, liczniki, ADMIN i SKIP. Wybrany slot ma jasną ramę i bursztynowy środek. Fioletowe zostało tylko to, co znaczy rzadkość, i sam plecak.
- Siła bramkarza to sama ikona, liczba i nazwa, przyklejone nad nim. Poza ekranem znika.
- Przycisk strzału ma tym bogatszą obręcz, im rzadszy skill. MYTHIC: różowo-czerwona, z koroną i skrzydłami. DIVINE i SECRET też mają już swoje.
- Tablica z nazwą zwierzaka MYTHIC ma mieniące się tło.
- Kogo nie stać, widzi szary przycisk z czerwoną ceną.
- Kafelek w plecaku: tło to rzadkość (buty, bramki, notatniki: kolor karty ze sklepu), ramka to wariant zwierzaka, korona to wielkość od BIG w górę, ptaszek znaczy „założone” albo „w zagrodzie”.
- W zwierzakach: ile jest w zagrodzie („IN PEN 1/5”), BEST PETS i „+1 SLOT” z ceną. Epickiego i legendarnego sprzedaje dopiero drugie stuknięcie w SELL.

## Z czego są okna i przyciski
`narzedzia/mix/ui.py` tnie arkusze `mix1_ui` … `mix7_bramki` ([[Styl MIX]]) i robi z nich osiem atlasów `C11UIMix1` … `C11UIMix8` (szósty, siódmy i ósmy od 26.12.2026; ósmy jest prawie pełny) i dziesięć banerów skilli `C11BanerMix…`. Sklep za Robux ma osobne cztery arkusze `C11UISklep1` … `4` i własny generator `ui_sklep.py`. `ui.py` pisze też `zrodla/wspolne/Atlas.luau` i `zrodla/wspolne/Grafiki.luau`, więc tych dwóch plików nie poprawia się ręcznie.

| Co | Miara |
|---|---|
| Piksel rysunku | 4 jednostki ekranu, w ikonach 2 |
| Okno sklepu | 220 × 108 pikseli rysunku |
| Plecak i panel admina | 240 × 108 |
| Karta w sklepie | 190 × 20, karta notatnika 190 × 27 |
| Przyciski | wysokość 11, 14 albo 17, sześć barw |
| Litery (Silkscreen) | umowny piksel litery (`Px`): 3 w opisach, 4 w nazwach i na przyciskach, 5–6 w tytułach; na ekranie wszystko razy 8/9 (`PISMO` w `Baza.luau`) |

- **Nowy rozmiar:** dopisz go w `czesci()` (przyciski w `GUZIKI`), uruchom `ui.py`, obejrzyj w `narzedzia/podglad/podglad_ekranu.py`, wgraj przez `narzedzia/wgraj_obrazki.py --wgraj`.
- **Mnożnik to litera x**, nie znak ×, bo × zlewał się z obrysem. Litera skrótu (K, M, B, T) jest złota, bo B wyglądało jak 8.
- **Wciśnięty przycisk** zjeżdża o jeden piksel rysunku i ciemnieje. Na telefonie niskie przyciski mają większe, niewidoczne pole dotyku.

## Ekran ładowania (polecenie Pawła, 26.12.2026)
- Plik: `zrodla/pierwsze/Wczytywanie.client.luau`, w grze w ReplicatedFirst, żeby pokazał się przed resztą.
- Postęp bierze z tego, co gra naprawdę zrobiła (`Krok`, `Obrazki`, `Koniec`). Najdłużej 60 s, potem odsłania grę mimo wszystko.
- W Studio przy zajętym komputerze trwał 11,6 s. Test: `sprawdz.py --tylko "ładowanie"`.

## Panel admina (polecenie Pawła, 25.12.2026)
- **Otwieranie:** klawisz P albo przycisk ADMIN po prawej, na placu i na boisku.
- **Kto go widzi:** w Studio każdy, w opublikowanej grze tylko jej właściciel. Pilnuje tego serwer (`g.proby` w `serwer/Siec.luau`).
- **Zakładka PLAY:** skill, bramkarz, wynik (GOAL albo SAVED), zwierzak z wielkością i wariantem. PLAY SHOT i CAPSULE tylko pokazują animację, bez nagród. NOTEBOOK, GIVE SKILL i GIVE PET dają rzecz naprawdę.
- **Zakładka GIVE:** PAW COINS i KICK POWER (dodaj albo ZERO), SKILLS, BOOTS, GOALS, 20 SLOTS, RESET ALL.
- **R** powtarza ostatnią animację.
- W zwierzakach dotknięcie nazwy przełącza krainę.
- **Kod:** `klient/Interfejs/Admin.luau` (okno), `Pokazy` w `klient/init.client.luau` (animacje), akcja `proba` w `serwer/Akcje.luau`.
