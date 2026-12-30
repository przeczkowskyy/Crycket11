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

![[zakladka_pets.jpg]]
*Podgląd zakładki PETS na telefonie, 27.12.2026.*

| Ekran | Elementy | Stan |
|---|---|---|
| **Ekran ładowania** | nazwa SCORE ANIME GOALS FOR ANIMALS z klocków, obraz ze strzałem dwóch smoków i jedenastoma krainami, pasek z 22 klocków w barwach krain, tocząca się piłka, 16 porad; na koniec ściana klocków się rozsuwa. Postęp jest prawdziwy | działa w Studio |
| **Przejścia** | cztery pasy z klocków ze schodkowym brzegiem zakrywają ekran, LOADING z ruszającymi się kropkami | działa w Studio |
| **Plac** | w lewym górnym rogu monety, w lewym dolnym siła, oba bez tła; między nimi kolumna przycisków: SHOP, plecak, INDEX, na komputerze nieco nad środkiem ekranu ([[Polecenie Pawła – przycisk SHOP i nazwy nad zwierzakami 28.12.2026]]; na telefonie wszystkie trzy stoją u góry obok monet), sloty na dole (tylko zajęte), nad nimi pasek poziomu; przy sklepie zielony przycisk | działa w Studio |
| **Próba w treningu** | koło z klocków wokół kotka ze złotym polem, „PERFECT! x2”, znaczek x2 przy sile | działa w Studio |
| **Sklep** (3) | cztery karty na stronę, przewijanie; na karcie przycisk z ceną, po zakupie EQUIP albo EQUIPPED | działa w Studio |
| **Ekwipunek** | zakładki: skille (tylko zdobyte), notatniki, buty, bramki, zwierzaki; po lewej kafelki, po prawej opis i przyciski; na komputerze i tablecie okno jest wyższe niż na telefonie. Zwierzaki mają własny układ, opisany niżej | działa w Studio |
| **PET INDEX** | własny przycisk pod plecakiem, na telefonie obok niego (klawisz X, na padzie strzałka w dół; I zabiera kamera Robloxa) i własne okno: u góry łączny postęp, pod nim zakładki TEAM, WORLDS, SPECIAL, SIZES, MATERIALS i zielony przycisk SKILLS, który przełącza na SKILL INDEX (ten ma zakładki notatników i przycisk PETS); po stuknięciu lista przewija się do karty z banerem. Nieodkryty zwierzak to ciemna sylwetka, nieodkryty SECRET to złoty „?”. Po prawej opis krainy z bonusem za komplet albo opis wskazanego zwierzaka, w rogu suma bonusów | działa w Studio |
| **Sklep za Robux** | pięć zakładek: ORBS (żywa kula, sześć kart z szansą i zarobkiem, 1, 5 i 10 kul, YOUR ORBS), STRIKE, PACKS, 2X i FREE; otwieranie do dziesięciu kul ze SKIP. Opis: [[Sklep za Robux]] | okno z pięcioma zakładkami (28.12.2026) sprawdzone w podglądzie i testach, w Studio jeszcze nie |
| **Boisko** | wskaźnik szczęścia u samej góry (w pasku Robloxa, żeby nie zasłaniał siły bramkarza), po lewej ta sama kolumna co na placu, HOME pod INDEX-em, na telefonie pod plecakiem, przycisk strzału z obrazkiem skilla, obok SPIN z odliczaniem (ruletka), wymagana siła nad bramkarzem | działa w Studio |
| **Muzyka** | nuta w prawym górnym rogu, na wysokości ikon Robloxa, na placu i na boisku; stuknięcie, klawisz M albo strzałka w prawo na padzie przekreśla ją i wycisza muzykę, a wybór zostaje po wyjściu z gry. W scenach i w oknach nuty nie ma | sprawdzona w podglądzie na 12 ekranach i w Studio, na prawdziwym telefonie jeszcze nie |
| **Strzał** | plansze starcia z liczbami ATTACK i DEFENSE, koniczynka i rosnące szczęście bez tła, GOAL! albo SAVED!, przycisk SKIP | działa w Studio |
| **Notatnik** | biegnące żarówki, tabliczka z nazwą rzadkości przy każdym awansie, znaki wyskakujące z kartek, znak skilla z klocków, baner skilla: znaki u góry, pod nimi angielska nazwa, na końcu „1 in N”, wszystko bez teł, a liczba tym większa, im rzadszy skill; przy najlepszym dotąd skillu złote BEST YET! i licznik szczęścia nad EQUIP | działa w Studio |
| **Kapsuła** | czarne pasy i zbliżenie na bramkarza, nazwa rzadkości przy każdym awansie orbu ([[Rzadkości]]), zmieniające się sylwetki, rosnące „1 in N”, nazwa na tablicy w złotej ramie i w barwie rzadkości, wariant, wielkość, monety na sekundę bez tła | działa w Studio |

Wszystko ma działać na telefonie, klawiaturze i padzie. Sprawdzone po zmianie stylu (25.12.2026) w Studio: klawiatura oraz udawane Galaxy A06, iPhone 7, iPhone 13 i iPad 9. Ekran ładowania, zakładka PETS i PET INDEX sprawdzone 27.12.2026 na udawanym iPhonie 7 albo 13. Pad tylko w podglądzie. Niesprawdzone: prawdziwy telefon i pad. „Reset Character” w menu Robloxa jest wyłączone, bo psuło sterowanie.

- Pasek pokazuje tylko zajęte sloty; na telefonie najwyżej sześć, na wąskim ekranie komputera tyle, ile się mieści. Reszta jest w plecaku.
- Na dole zawsze jedno zdanie, co teraz zrobić, a cel pokazuje złota strzałka.
- Na telefonie monety stoją u góry po lewej, plecak obok nich, Home pod plecakiem, a siła tuż nad gałką.
- Gałka na telefonie to dalej gałka Robloxa, tylko w naszych obrazkach: ramka slotu i biały klocek (`GALKA` w `klient/init.client.luau`).
- Na padzie: Y trening, X strzał i otwieranie, B dom i zamknięcie, Select plecak. Pierwszy slot ma znak Y, reszta slotów nie ma cyfr.
- Slot, o którym mówi podpowiedź, podskakuje.
- „LUCK x2” (mnożnik skilla) i „x1.8 FAST” (tempo z butów) stoją bez tła po prawej stronie wskaźnika szczęścia.
- **Ramy są złote** ([[Uwagi Pawła po trzecim graniu 25.12.2026]]): okna, zakładki, sloty, pasek poziomu, liczniki, ADMIN i SKIP. Wybrany slot ma jasną ramę i bursztynowy środek. Fioletowe zostało tylko to, co znaczy rzadkość, i sam plecak.
- Siła bramkarza to sama ikona, liczba i nazwa, przyklejone nad nim. Poza ekranem znika.
- Przycisk strzału ma tym bogatszą obręcz, im rzadszy skill. MYTHIC: różowo-czerwona, z koroną i skrzydłami. Rzadkości wyżej na drabinie też mają swoje, dwubarwne.
- Tablica z nazwą zwierzaka MYTHIC ma mieniące się tło.
- Kogo nie stać, widzi szary przycisk z czerwoną ceną.
- Kafelek w plecaku: tło to rzadkość (buty, bramki, notatniki: kolor karty ze sklepu), ramka to wariant zwierzaka, korona to wielkość od BIG w górę, ptaszek znaczy „założone” albo „w zagrodzie”.
- **Bohaterowie filmu** ([[Zwierzaki]]; układ to `propozycja` agenta): w PET INDEX nad krainami rząd THE TEAM z sylwetkami i licznikiem goli; pod monetami licznik następnej nagrody za gole, „NEXT HERO” albo „NEXT SHOT” z paskiem „12/77” (na placu na stałe, na boisku po golu przez ok. 3 sekundy); na końcu sceny zdobywania „2 GOALS!” i czerwono-złota tabliczka; w plecaku zamiast SELL stoi „STAYS FOREVER”.
- **Zakładka PETS** ([[Polecenie Pawła – zakładka zwierzaków 27.12.2026]]; układ to `propozycja` agenta):
  - **Pasek na stałe u góry:** „IN PEN 7/9” (złote, gdy zagroda pełna), łączny dochód na sekundę, EQUIP BEST i MULTI SELL. Gdy dochód się zmienia, liczba rośnie na oczach, a obok ulatuje różnica.
  - **Zagroda:** trawa z miejscami, po sześć w rzędzie. Kupione i wolne miejsca mają odcisk łapki, a ostatni kafelek to „+” z ceną następnego. Po kupnie rząd rośnie, aż do dwudziestu.
  - **Plecak:** pod zagrodą, od najlepszego. Gdy duża zagroda zasłania go na telefonie, na dole listy czeka pasek „BAG 60/100”, który do niego przewija.
  - **Opis po prawej:** TO PEN, TAKE OUT albo SWAP i od razu, o ile zmieni się dochód. Przy pełnej zagrodzie niebieska obwódka pokazuje najsłabszego, który ustąpi miejsca.
  - **Dwa szybkie stuknięcia** w zwierzaka przenoszą go od razu; kafelek leci na swoje miejsce, a odpowiedź serwera przychodzi w tym czasie.
  - **Łączenie:** znaczek 2X na zwierzakach z parą, MERGE w miejscu SELL, a bez wskazanego zwierzaka MERGE ALL. Dwa kafelki zlatują się na środek i na 1,6 s staje tam nowy zwierzak z nazwą i zarobkiem ([[Zwierzaki]]). Gdy jest para, plecak otwiera się od razu na zwierzakach.
  - **EQUIP BEST** jest szary, gdy w zagrodzie stoją już najlepsi. Na ekranie gry plecak ma wtedy znaczek z liczbą lepszych, które czekają, i otwiera się od razu na zwierzakach.
  - **MULTI SELL:** stuknięcia zaznaczają (pomarańczowa obwódka i moneta), po prawej widać ile sztuk i ile monet. PICK WEAK zaznacza wszystkich słabszych od najsłabszego w zagrodzie, ale nigdy cennych (klasa 7 i 8, sekretne, z kuli). Cennego w grupie sprzedaje dopiero drugie SELL, a pojedynczego klasy 4 i lepszego też.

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

## Ekran ładowania (polecenia Pawła, 26 i 27.12.2026)
![[ekran_ladowania.jpg]]
- **Nazwa** ([[Rejestr decyzji]], C-20) to jeden obrazek z klocków (`narzedzia/mix/logo.py`). Litery spadają jedna po drugiej, a „O” w SCORE to piłka, która co parę sekund podskakuje z obrotem. Gdy obrazek się nie wczyta, nazwa pokazuje się zwykłymi literami.
- **Miejsce nazwy:** nad uszami kotka, obok ikon Robloxa albo pod nimi, tam, gdzie wychodzi większa. Nie zasłania kotka, krain ani ikon; pilnuje tego test w pięciu rozmiarach ekranu.
- **Obraz:** arkusz `mix32_wczytywanie.png` (GPT Image 2.6, jeden wariant). Kotek i piłka zostały z pierwszego obrazu, doszły dwa smoki, Disco Flamingo, Prism Butterfly i wszystkie jedenaście krain.
- **Ruch:** klocki lecą za piłką, z wulkanu idą iskry, gwiazdy mrugają, nowy klocek paska zapala się na biało.
- Plik: `zrodla/pierwsze/Wczytywanie.client.luau`, w grze w ReplicatedFirst, żeby pokazał się przed resztą.
- Postęp bierze z tego, co gra naprawdę zrobiła (`Krok`, `Obrazki`, `Koniec`). Najdłużej 60 s, potem odsłania grę mimo wszystko.
- W Studio przy zajętym komputerze trwał 11,6 s. Test: `sprawdz.py --tylko "ładowanie"`.

## Panel admina (polecenie Pawła, 25.12.2026)
- **Otwieranie:** klawisz P albo przycisk ADMIN po prawej, na placu i na boisku.
- **Kto go widzi:** w Studio każdy, w opublikowanej grze tylko jej właściciel (gdy gra należy do grupy: właściciel grupy). Pilnuje tego serwer (`g.proby` w `serwer/Siec.luau`).
- **Zakładka PLAY:** skill, bramkarz, wynik (GOAL albo SAVED), zwierzak z wielkością i wariantem. PLAY SHOT i CAPSULE tylko pokazują animację, bez nagród. NOTEBOOK, GIVE SKILL i GIVE PET dają rzecz naprawdę.
- **Zakładka GIVE:** PAW COINS i KICK POWER (dodaj albo ZERO; pomarańczowy TAP ustawia siłę tuż pod bramkarzem krainy, w której stoi gracz, żeby od razu obejrzeć TAP TAP TAP!!!), SKILLS, BOOTS, GOALS, 20 SLOTS, RESET ALL.
- **R** powtarza ostatnią animację.
- W zwierzakach dotknięcie nazwy przełącza krainę.
- **GOAL REWARDS** (`zrodla/klient/Interfejs/Nagrody.luau`; układ to `propozycja` agenta): okno otwiera się z licznika pod monetami na placu. Wszystkie nagrody za gole wiszą na jednej nitce: przebyta część jest czerwona, a piłka stoi tam, gdzie gracz. Zdobyte mają ptaszka, następna napis NEXT. Niżej karta wybranej nagrody: co daje i pasek postępu. Nowa nagroda to pole `gole` w Katalogu, reszta układa się sama.
- **Podgląd bohaterów:** przy łapce strzałka w lewo raz (Lady Eight) albo dwa razy (Two the Penguin), potem CAPSULE. „GOALS: 87” ustawia licznik tuż przed golem, za który bohater przychodzi.
- **Kod:** `klient/Interfejs/Admin.luau` (okno), `Pokazy` w `klient/init.client.luau` (animacje), akcja `proba` w `serwer/Akcje.luau`.
