---
status: propozycja
tags: [technika, publikacja]
---
# Gra na Roblox

Od 27.12.2026 gra „Score Anime Goals For Animals” stoi w Creator Hub, na razie **prywatnie** (widzi ją tylko Paweł i osoby z prawem edycji). Wypuszczenie do wszystkich to osobna decyzja Pawła.

- Miejsce 113012981630118, gra 10795851868. Właścicielem jest **grupa** Pawła, ta sama, na której stoi druga gra.
- Studio otwiera grę z chmury. Ctrl+S zapisuje wersję w chmurze, ale jej nie publikuje. `Crycket11.rbxl` zostaje jako kopia na tym komputerze.
- Narzędzia (`narzedzia/okno.py` i inne) poznają okno po numerze miejsca, a gdy go nie ma, po nazwie pliku.

## Przełączniki, których gra potrzebuje
| Przełącznik | Gdzie | Po co |
|---|---|---|
| **Enable Mesh / Image APIs** | Creator Dashboard → gra → Configure → Settings (w Studio: Experience Settings → Security → Allow Mesh / Image APIs) | cała gra jest składana z siatek w kodzie; bez tego po wejściu jest pusty ekran i błąd „EditableMesh is not accessible” |
| **Enable Studio Access to API Services** | to samo miejsce (Security) | zapis postępu w próbach w Studio; w prawdziwej grze zapis działa bez tego |

**Stan 27.12.2026, 23:17:** pierwszy przełącznik Paweł włączył i gra w Play wczytuje się cała (726 siatek, bez błędu). Drugi jest wyłączony, więc w próbach w Studio postęp znika po wyjściu.

Dopóki gra była plikiem na dysku, Roblox niczego takiego nie wymagał, dlatego wcześniej działało.

## Miniatury są w dwóch miejscach
Creator Dashboard → gra → Configurations → Places → Thumbnails ma dwie osobne listy: **Home Page** (strona główna Roblox) i **Experience Detail Page** (strona gry). Obrazek dodany w jednej nie pokazuje się w drugiej. Druga lista zapisuje się w całości, więc przy zmianie trzeba podać wszystkie miniatury, które mają zostać. Miniatura na stronę gry musi być „Open Use” (każdy twórca może użyć obrazka, nie da się cofnąć), a nasze wgrywają się jako zastrzeżone. Przy nowych trzeba to ustawić po wgraniu albo podać `assetPrivacy: OpenUse` przy wgrywaniu, za zgodą Pawła.

## Start gry i siatki (pomiary 29.12.2026, Play w Studio na komputerze)
- Budowa placu i łąki za ekranem ładowania: **6,5 s**, wcześniej 7,7 s. Plac, łąka, niebo i kotki powstają naraz. W czasie gry kotki dalej powstają po jednej części, żeby nie szarpało.
- Silnik zamienia siatki na części w tempie ok. 40 na sekundę, a na start potrzeba ich ok. 230. Krócej będzie tylko wtedy, gdy przed odsłonięciem ekranu powstanie ich mniej.
- Siatki nie mają dokładnych kształtów do zderzeń (`CollisionFidelity.Box`), bo gra ich nie używa. Duża powstaje przez to ok. półtora raza szybciej.
- Zacięcie na ok. 3 s zaraz po wciśnięciu Play robi samo Studio: zostaje także z wyłączonym skryptem gry u gracza albo z wyłączonym serwerem. Do pomiarów trzeba je odjąć.
- `StartCzas` i `StartKroki` w atrybutach `workspace` mówią, ile trwał start, a podpisy „C11 …” w MicroProfilerze (Ctrl+F6), ile klatki bierze każda część gry. Skrypt gry to 1,3–2,1 ms na klatkę.
- Prawdziwy telefon: niesprawdzony.

## Płynność w czasie gry (pomiary 30.12.2026, Play w Studio na komputerze)
- **Lobby:** 60 klatek na sekundę, najdłuższa klatka 31 ms, 278 tys. trójkątów, 302 wywołania rysowania.
- **Sceny strzałów i obrony (17, w tym cztery nowe):** 60 klatek, żadnej klatki powyżej 50 ms, najwyżej 208 tys. trójkątów. Nowe strzały nie są cięższe od starych. Po ponad 10 scenach pamięć wróciła do poziomu sprzed prób, więc nie widać wycieku.
- **Bieganie po boisku, gdy nic się nie buduje:** najdłuższa klatka 18–20 ms.
- **Znane szarpnięcie:** gdy po zmianie skilla albo krainy nowy strzał szykuje się w tle (4–6 s), trafia się zwykle jedna do trzech klatek po 50–140 ms, raz 226 ms. Tak samo przy starych i nowych strzałach.
- **Co już wiadomo:** w pięciu przebiegach z pięciu najdłuższa klatka wypadła wtedy, gdy spadała pamięć skryptów, czyli przy sprzątaniu po poprzednim strzale. Nie wiadomo jeszcze, co dokładnie trwa tak długo.
- **Trzy próby, które nie pomogły i są cofnięte:** wspólny limit czasu na klatkę dla rysunków; oddawanie siatek silnikowi po jednej (budowa wydłużyła się do 14–18 s); kasowanie starych części po kilka na klatkę. Następny krok to MicroProfiler (Ctrl+F6) na tej jednej klatce.
- **Pamięć komputera:** jedno okno Studio z grą zajmuje 5,6 GB w Edit i 6,8 GB w Play. Przy dwóch oknach w Play i innych programach komputerowi zabrakło pamięci, oba okna padły, a system wstał na nowo. Do pomiarów zostawiać jedno okno.
- **Niezmierzone:** wszystkie krainy po kolei, pełna zagroda z pełnym plecakiem, prawdziwy telefon.

## Zasoby a gra grupy
- **Obrazki** z konta Pawła działają w grze grupy (domyślnie są „Open Use”).
- **Dźwięki** z konta Pawła nie działają („Requester does not have permission”). Te same cztery nagrania są wgrane drugi raz jako własność grupy (`tools/roblox_upload_audio.py wgraj … --grupa`), a `Dzwiek.luau` sam wybiera numery według tego, kto jest właścicielem gry.
- **Muzyka** to dwa pliki z `assets/audio/muzyka/`, numery (własność grupy) w `Muzyka.luau` w tabeli GRUPA. Pusty numer to cisza, bez błędu. Głośność to jedna liczba na górze tego pliku. Gdy utwór zostanie policzony od nowa, `swiat/muzyka_gry/komponuj.py` wypisze wiersz z długością pętli do wklejenia, a pilnuje tego `swiat/muzyka_gry/test_plikow.py`.
- Każde następne nagranie wgrywać z `--grupa`, przez okno tej gry. Okno drugiej gry nie jest już do tego potrzebne.

## Jak odświeżyć wersję na telefonie bez wypuszczania gry
Studio: File → Publish As → kafelek tej gry → obecne miejsce startowe → Overwrite. Zwykłe Publish otwiera wypuszczenie do wszystkich (ankieta o treści, potem gracze od 16 lat). Znajomych do próby dodaje się w File → Invite early testers (do 10 osób).
