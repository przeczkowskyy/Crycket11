---
status: propozycja
tags: [gra, sklep]
---
# Sklep za Robux

Zamówił Paweł ([[Polecenie Pawła – sklep za Robux 26.12.2026]], [[Polecenie Pawła – sklep, grupa i strzał premium 28.12.2026]]). Nazwy, szanse, ceny i liczby poniżej to `propozycja` agenta. Źródło: `zrodla/wspolne/Oferta.luau`.

![[sklep_robux.png]]

Pięć zakładek: **ORBS** (kula), **STRIKE** (strzał premium), **PACKS** (siła i łapki), **2X** (przepustki), **FREE** (prezenty za grupę). Na padzie przełączają je L1 i R1.

## ORBS i 2X

| Zwierzak | Rzadkość | Szansa | Zarobek (razy najlepszy zwykły zwierzak gracza) |
|---|---|---|---|
| Goalie Panda | RARE | 45% | ×0,8 |
| Royal Penguin | EPIC | 28% | ×1,2 |
| Crystal Wolf | LEGENDARY | 15% | ×2 |
| Crown Griffin | MYTHIC | 8,5% | ×3 |
| Angel Pegasus | DIVINE | 3% | ×5 |
| Midnight Kitsune | SECRET | 0,5% | ×10 |

- **ROYAL ORB:** kula z jednym z sześciu zwierzaków, których nie ma nigdzie indziej. Paczki: 1, 5 i 10.
- **Szanse** widać w procentach przed zakupem, razem 100. Szczęście i 2X LUCK ich nie zmieniają. Kula nie losuje wariantu ani wielkości.
- **Zarobek** to mnożnik najlepszego zwykłego zwierzaka gracza, więc taki zwierzak nie starzeje się i nie psuje początku gry. W sklepie widać gotową liczbę dla tego gracza, a podpis pod logo mówi „THEY GROW WITH YOU”.
- **Ceny:** 1 kula 79, 5 kul 349, 10 kul 649 Robuxów. Przepustki na zawsze: 2X KICK POWER 249, 2X PAWS 299, 2X LUCK 329, 2X SPEED 149. Obniżone 29.12.2026 ([[Polecenie Pawła – niższe ceny Robux 29.12.2026]], C-36); wcześniej 99, 449, 799 oraz 299, 349, 399, 199.
- **2X KICK POWER** podwaja też postęp paska poziomu. 2X LUCK ma okno DETAILS z szansami przed i po, bo wymaga tego Roblox.
- **Kupione kule czekają,** aż gracz je otworzy: po jednej albo do dziesięciu naraz. Bez miejsca w plecaku nie da się ich otworzyć, a zwierzak z kuli sprzedaje się tylko ręcznie, po drugim stuknięciu w SELL.
- **Przycisk SHOP** stoi nad plecakiem, na placu i na boisku (klawisz B, na padzie strzałka w górę), co kilka sekund przebiega po nim światło ([[Polecenie Pawła – przycisk SHOP i nazwy nad zwierzakami 28.12.2026]]). Otwarte okno zatrzymuje grę, także na boisku. Przycisk pokazuje liczbę nieotwartych kul, a bez kul „!”, dopóki czeka nagroda za grupę i gracz w tej sesji do niej nie zajrzał. W samouczku pojawia się od kroku 6.
- **2X SPEED** działa w pełni na placu i między krainami. Na boisku z piłką jest to +25%, bo dwa razy szybszy kotek nie dałby się sterować i obrońcy nie mieliby sensu. Karta mówi o tym wprost.
- **Kraje z zakazem** (PolicyService): nie da się kupić kuli, 2X LUCK ani paczek łapek. Pilnuje tego serwer; gdy nie da się sprawdzić, też nie sprzedaje. Kule kupione wcześniej czekają wtedy nieotwarte.
- Bez fałszywych odliczań i udawanych przecen: w grę grają dzieci, a Roblox tego nie lubi.

## Otwieranie kul: „Tron o północy”
Nad nocny stadion zjeżdża z chmur sala tronowa. Kula to pąk spięty trzema złotymi obręczami: każde uderzenie serca łamie jedną, a wielki księżyc za tronem bierze barwę rzadkości. Potem chwila ciszy, kula rozkwita i zwierzak siada na tronie z imieniem i zarobkiem.
- **Bez oszukiwania:** barwa rośnie od RARE najwyżej do prawdziwej rzadkości. Czwarte, piąte i szóste uderzenie jest tylko przy MYTHIC, DIVINE i SECRET.
- **Każdy z sześciu zwierzaków ma własny gest.** DIVINE otwiera księżyc jak bramę nieba, SECRET gasi go i robi z niego głowę lisa.
- **Czas:** od 6 s (RARE) do 9 s (SECRET). Pięć albo dziesięć kul to jedna scena, 10–15 s: słabsze pękają szybko, najlepsza na końcu, u góry suma zarobków.
- **SKIP działa zawsze.** Kto wyłączył animacje w ustawieniach Robloxa, nie ma przelotów i wstrząsów kamery. Gdy sali nie da się zbudować, kula otwiera się na dawnym płaskim rysunku.
- Kod: `zrodla/klient/KulaKrola*.luau`, kształty i ruch z Blendera: `swiat/kula_krola/`, podgląd i próby: `narzedzia/podglad/podglad_kuli.py`.

## PACKS: siła i łapki
| Paczka | Ile daje | Najmniej | Robuxy |
|---|---|---|---|
| POWER SNACK, MEAL, FEAST | siła z 1 godziny, 8 godzin i 1 dnia ciągłego treningu gracza | 4000, 32K, 96K | 39, 119, 329 |
| PAW POUCH, CHEST, VAULT | łapki z 1 godziny, 8 godzin i 2 dni zarobku jego zagrody | 10K, 80K, 480K | 39, 119, 329 |

- Na karcie stoi gotowa liczba dla tego gracza i zdanie, skąd się bierze, na przykład „= 8 HOURS OF YOUR PEN”. Gracz nigdy nie dostaje mniej, niż widział przed zakupem.
- **Granica: siła z jednej paczki otwiera od razu najwyżej jedną krainę.** Gdy pełna sięgnęłaby drugiej bramy, gra zmniejsza liczbę na karcie, a zdanie pod nią mówi prawdziwy czas („= 2.9 HOURS OF TRAINING”). Mniejsze paczki maleją wtedy razem z dużą, więc duża nigdy nie jest gorszą okazją.
- **Ile to daje** (`uruchom.py symulacja paczki`, 60 gier, a w najsłabszych miejscach, czyli w Desert, Volcano, Olympus i Haunted, od 300 do 1200; paczka kupiona zaraz po wejściu do krainy): o tyle krótsza jest droga do następnej krainy.

| | mała | średnia | duża |
|---|---|---|---|
| siła | 1–8%, na łące 46%, w Candy 99% | 12% (Volcano) do 99% | 55% (Volcano) do 100% |
| łapki | 0–19% | 10% (Olympus) do 39% | 30% (Haunted) do 70% |

- Mała siła domyka drogę tuż przed bramą: wystarcza na jej ostatnie 8–30% (od 9 minut w Desert do 2 godzin w Volcano).
- Łapki nie mają twardej granicy, bo kupuje się za nie notatniki, a te losują strzał.
- W kwadrans od kupna dużej paczki druga brama pada w Desert w 1 albo 2 grach na 100, przy sile i przy łapkach: gracz w tym czasie dalej trenuje i losuje strzały, czasem sekretny.
- Za łapki kupuje się notatniki, a one losują strzał, więc dla Robloxa to też płatne losowanie. Dlatego karta notatnika pokazuje przed kupnem szansę każdego strzału, także sekretnego, z nazwą ([[Notatniki i skille]]).

## STRIKE: Midas Paw
- Przepustka na zawsze, **319 Robuxów w promocji na start**, potem 399 (C-36). Sklep pokazuje „20% OFF” i „LAUNCH PRICE, 399 LATER”. Promocja musi się naprawdę skończyć, bo inaczej to udawana przecena. Wtedy w `Oferta.luau`: `robux = 399`, bez pola `potem`, i nowa cena w Creator Hub; gdyby ktoś zapomniał o grze, napis znika sam, gdy cena w Creator Hub wróci do 399.
- **Szczęście** takie jak najlepszy strzał, który gracz zdobył sam, **siła** 1,5 raza większa niż jego najmocniejszy. Rośnie razem z graczem i nie wypada z notatników.
- Po zakupie strzał trzeba założyć (EQUIP w sklepie albo w plecaku). WATCH pokazuje go przed zakupem i wraca do sklepu.
- Czego dotknie złota łapa, zamienia się w złoto. Przebieg strzału: [[Notatniki i skille]].

## FREE: nagroda za grupę
- Za dołączenie do grupy, która jest właścicielem gry: zwierzak klubowy **Captain Corgi** (0,6 zarobku najlepszego zwierzaka, nie na sprzedaż) i **2X LUCK na 30 minut gry**. Raz na konto, bez losowania, we wszystkich krajach.
- Zegar szczęścia stoi, gdy gracza nie ma w grze, i mnoży się z przepustką 2X LUCK. Na ekranie gry widać „2X LUCK 29:41”.
- Członkostwo sprawdza serwer. Roblox bywa spóźniony do minuty: kto dołączył, dostanie nagrodę najpóźniej przy następnym wejściu.
- Roblox radzi, żeby prezent za dołączenie nie był zbyt duży ([ogłoszenie](https://devforum.roblox.com/t/prompt-players-to-join-communities-from-in-experience/4135599)). Nasz jest umiarkowany: zwierzak zarabia mniej niż najlepszy gracza, a szczęście trwa pół godziny.

## Ruch w oknie
Jedno światło biegnie po przyciskach kupna od lewej do prawej, ikony paczek unoszą się i przechylają, kula, monety i pioruny się kręcą, a za kulami, przy strzale i przy nagrodzie jest ruchomy baner. Rusza się tylko otwarta zakładka. Kto wyłączył animacje w ustawieniach Robloxa, widzi nieruchome okno.

## Zanim zacznie sprzedawać
**Podłączony 29.12.2026** (C-37, [[Polecenie Pawła – powtórki skilli i sklep Robux 29.12.2026]]): 9 produktów i 5 przepustek jest na Roblox, z ikonami i cenami z `Oferta.luau`, a ich numery są w grze. Zakup w grze to od teraz prawdziwe Robuxy, także u testerów, gdy tylko Paweł wgra tę wersję.
- **Zmiana ceny** wymaga poprawki w dwóch miejscach: `Oferta.luau` i Creator Hub. Lista: `python -B narzedzia/produkty.py`, ceny zawsze z `Oferta.luau`, numery wpisuje to samo polecenie z `wpisz`.
- Produktu w Creator Hub nie da się skasować, tylko wycofać ze sprzedaży.
- **Niczego nie oznaczać jako „Listed”** (Creator Hub → Monetization → Shop). Wtedy nic nie sprzedaje się poza grą, gdzie sprzedaż omija nasze sprawdzenie kraju przy kuli, łapkach i 2X LUCK.
- **Bez próbnych przepustek** (free trial): gra ich nie obsługuje, a Roblox w czasie próby zgłasza przepustkę jak kupioną.
- **Do zrobienia przez Pawła przed wypuszczeniem gry:** w ankiecie o wieku zaznaczyć płatne losowanie.

Gra musi należeć do grupy (nie do konta Pawła), inaczej FREE mówi COMING SOON.
