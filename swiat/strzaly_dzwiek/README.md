# Dźwięki do strzałów z kotkiem (szkic, `propozycja`)

Efekty dźwiękowe do czterech strzałów (Sonic Fracture, Nine Lives, Inkborn Dragon, Zero Hour) i trzech pojedynków z bramkarzem. Zlecił Paweł 24.12.2026.
**W Roblox:** osiem ścieżek (cztery strzały z mocniejszym japońskim akcentem i oba zakończenia dwóch pojedynków) w jednym pliku, zasób `98242704767304` (zgoda Pawła 24.12.2026, moderacja w toku). Szkic gra z niego całe ścieżki, a Crycket 11 tymczasowo wycięte kawałki.
**Wgrane 25.12.2026:** `assets/audio/arkusz/crycket11_pojedynki.ogg` = 118194305715774, tory do gry Crycket 11 z okrzykami Galaxy Yarn i Cardboard Titan (opis niżej). Okno Crycket11 nie ma zgód Open Cloud, dopóki gra nie jest na Roblox, więc plik poszedł przez okno drugiej gry (dziś polecenie to `python -B tools/roblox_upload_audio.py wgraj <plik> --nazwa "…" --studio <id okna>`), a numer wpisuje się w `NAGRANIE` w `Dzwiek.luau`.
**Wgrane 26.12.2026:** `assets/audio/arkusz/crycket11_pojedynki2.ogg` = 77221466172315, drugie nagranie: pięć nowych strzałów, dwie nowe obrony, krótkie dźwięki kapsuły i notatnika oraz trybuny. Też poszło przez okno drugiej gry (`wgraj_gre.py --studio <id okna>`), numer jest w `NAGRANIE2`. Gdy się nie wczyta, nowe skille, kapsuła i notatnik grają z dźwięków wbudowanych, a trybuny milczą.
**Wgrane 26.12.2026:** `assets/audio/arkusz/crycket11_pojedynki3.ogg` = 98603409541445, trzecie nagranie: jedenaście strzałów i trzy obrony piątej rundy, DIVINE i SECRET w kapsule i notatniku, popisy zwierzaków. Numer jest w `NAGRANIE3`.
**Gotowe, niewgrane:** `assets/audio/arkusz/crycket11_pojedynki4.ogg`, czwarte nagranie: strzały siódmej rundy (Joker's Trick, Mirror Maze, Royal Checkmate, High Noon, Phantom Parade, Twin Dragons, Infinite Dream, Final Chapter i Supernova Lion od nowa), obrony Pumpkin Reaper i Temple Bellkeeper, popisy zwierzaków dwóch ostatnich krain, akty trzech sekretnych zwierzaków, TAP TAP TAP, a w notatniku sceny SECRET, jedenaście własnych otwierań i sceny najlepszych skilli. Numer trafi do `NAGRANIE4`. Dopóki jest pusty, strzał bez toru gra kawałek podobnego (tabela `ZAMIAST`), a reszta dźwięki wbudowane.
Starsze zasoby, już nieużywane: `100879512869430` (sześć ścieżek, słabszy akcent), `136223659477602` (strzały z głosem), `78606464129902` (pojedynek), `134887974120675` (strzały bez głosu).

| Plik | Co to jest |
|---|---|
| `sciezki/<strzał>.ogg` | gotowa ścieżka strzału, długości jego pętli; gra w kółko razem z animacją |
| `dzwieki.json` | 167 nagrań z Higgsfield (Mirelo SFX 2.0 i Seed Audio 1.0): opis, prompt, numer zlecenia; `_b` i `_c` to powtórki, `_jp`…`_jp6` to próby akcentu (gra strzelec `_jp4` i bramkarz `_jp6`, w drugim nagraniu `glos_strzelca_nowe` i `glos_bramkarza_nowe`, w trzecim `glos_strzelca_runda5` i `glos_bramkarza_runda5`, w czwartym `glos_strzelca_runda7` i `glos_bramkarza_runda7`) |
| `kiedy.py` | kiedy co gra w czterech strzałach: chwila, głośność, obróbka |
| `kiedy_pojedynek.py` | to samo dla pojedynku; chwile czyta z `swiat/pojedynek_bramkarz/zdarzenia.json` |
| `kiedy_fala.py` | to samo dla drugiego pojedynku; chwile czyta z `swiat/pojedynek_fala/zdarzenia.json` |
| `kiedy_klebek.py` | to samo dla trzeciego pojedynku; chwile czyta z `swiat/pojedynek_klebek/zdarzenia.json` |
| `miks.py` | obróbka i składanie ścieżek |
| `arkusz.py <nazwa>` | jeden plik do Roblox z kilku ścieżek w `assets/audio/arkusz/`: `kotki_komplet` (wszystkie dziesięć; tak wgrywać kolejne wersje). `strzaly_kotka_glos` i `pojedynek` to pliki już wgrane, nie przebudowywać; `arkusz.json` mówi, gdzie zaczyna się która |
| `gra.py` | tory do gry Crycket 11: osobno strzelec i osobno bramkarz, od razu w czasie gry. Bez argumentów składa czwarte nagranie (`crycket11_pojedynki4.ogg`, `gra4.json`), `gra.py trzecie`, `drugie` i `stare` wcześniejsze; tabelę miejsc w pliku sam wpisuje do `Dzwiek.luau`. Nowe kawałki czwartego dokładają się na końcu, więc ustawione wcześniej się nie przesuwają |
| `gra_nowe.py` | kiedy co gra w nowych skillach: `lod`, `grom`, `pryzmat`, `feniks`, `lew`, `paszcza`, `dziura` |
| `gra_runda5.py` | to samo dla trzeciego nagrania: `kraken`, `wir`, `cien`, `pixel`, `pociag`, `mech`, `ksiezyc`, `rydwan`, `otchlan`, `lotos`, `geneza` i obrony `lawina`, `ronin`, `wrota` |
| `gra_runda7.py` | to samo dla czwartego nagrania: `karty`, `lustro`, `szachy`, `poludnie`, `duchy`, `smoki`, `sen`, `final`, `lew` (zastępuje stary) i obrony `dynia`, `dzwon` |
| `pojedyncze.py` | krótkie dźwięki: w drugim nagraniu awanse rzadkości, `mythic`, kapsuła, notatnik, trybuny i ich dwie pętle; w trzecim (`TRZECIE`) `divine`, `secret`, rozpad i „???” w notatniku, popisy zwierzaków; w czwartym (`CZWARTE`) po przedrostkach: `nb_` sceny SECRET, `o_` otwierania notatników, `naj_` sceny najlepszych skilli, `g_` popisy i `a_` akty zwierzaków w kapsule, `tap_` TAP TAP TAP |
| `synteza.py` | dźwięki policzone ze wzorów (dzwonki, szkło, chór, pomruk, cały tłum kotów): bez generatora, zawsze takie same |
| `test_gry.py` | bez Studio: czy każda para strzał + obrona ma okrzyki, kopnięcie, lot, uderzenie i wynik, także bez nowszych nagrań, i czy nagrania pasują do `Tempo.luau` (ok. 7 minut, więc w tle; `test_gry.py karty dzwon` tylko pary z tymi skillami) |
| `test_ogona.py` | bez Studio: czy przy żadnej parze odtwarzacz nie wchodzi w cudzy tor, czy każda nazwa z kapsuły (także każdy gest popisu), notatnika, TAP i zagrody coś gra, czy otwarcie nie zdradza klasy, czy cudzą zagrodę ledwo słychać i czy pętle trybun nie mają dziur; `test_ogona.py 4 3 2 1`: ile najstarszych nagrań jest wczytanych (domyślnie po kolei wszystkie warianty). Wypisuje też chwile z modułów notatnika, które nie mają jeszcze dźwięku. Uruchamia go też `sprawdz.py --testy` |
| `odsluch.py` | miksuje kapsułę i notatnik każdej klasy, popisy zwierzaków, otwierania notatników, sceny najlepszych skilli, TAP, zagrodę oraz boisko z trybunami prawdziwym `Dzwiek.luau` do `podglad/odsluch_*.wav`; pilnuje granic: 6 dźwięków naraz, szczyt 1,0. Słowo wybiera sceny (`odsluch.py naj_smok kapsula_motyl`), `--nowe` czyta najpierw ich chwile z kodu gry |
| `wgraj_gre.py` | wgranie czwartego nagrania (`trzecie`, `drugie`, `stare`: wcześniejszych) przez Studio w trybie Edit i wpisanie numeru do `Dzwiek.luau` |
| `film.py` | podkłada ścieżki pod nagrania szkiców (`podglad/`, lokalnie) |
| `pobierz.py` | pobiera oryginały do `oryginaly/` (lokalnie; adresy zawierają numer konta) |

Po zmianie w którymś `kiedy*.py`: `python swiat/strzaly_dzwiek/miks.py` (albo tylko zmienione ścieżki, np. `miks.py fala_obrona fala_gol`), potem `film.py`, `film.py pojedynek`, `film.py pojedynek2`, `film.py pojedynek3` i `arkusz.py kotki_komplet` z tego samego folderu.

## Crycket 11: dźwięk w grze
Gra skraca scenę nierówno (`Tempo.luau`), więc całej ścieżki szkicu nie da się w niej puścić. `gra.py` składa surowe nagrania od nowa na chwile gry: po jednym torze na każdy skill i wynik. Klient puszcza dwa tory naraz, raz, od początku do końca.
**Cztery nagrania:** trzy pierwsze mają już numery w Roblox i zostają bez zmian, nowe rzeczy idą do czwartego (limit Roblox: 420 s na plik). Para może wziąć strzelca z jednego, a bramkarza z drugiego.
- **Nowy skill:** funkcja w `gra_runda7.py`, wpis w `STRZELCY` albo `BRAMKARZE`, `gra.py <nazwa>`, testy, wgranie czwartego nagrania od nowa (całe idzie jako nowy zasób, więc lepiej zebrać kilka zmian).
- **Nowy krótki dźwięk:** wpis w `CZWARTE` (`pojedyncze.py`), `gra.py <nazwa>`, a w `Dzwiek.luau` wpis w tabeli: `OTWARCIA` i `NAJ` (notatnik), `POPISY` (kapsuła), `SEKRETNE` (zagroda). Zapis wszystkich jest ten sam: nagranie, a za nim dźwięki wbudowane, które grają, gdy nagrania nie ma. Potem `odsluch.py --nowe <scena>`.
- **Royal Checkmate** ma w torze trzy lądowania konia. Gdy strzał pada bliżej niż 24 albo z 62 i więcej studów, scena ma ich dwa albo cztery, więc środkowe stuki mogą się rozejść z obrazem.
- **Kolejność:** `gra.py` (albo tylko zmienione, np. `gra.py karty naj_smok`; zmieniać można tylko czwarte nagranie), `gra.py sprawdz`, `test_gry.py`, `test_ogona.py`, `odsluch.py`, wpis zgody (`tools/roblox_upload_audio.py zgoda`), `wgraj_gre.py`.
- **Po zmianie `Tempo.luau` albo `Czas.luau`** trzeba złożyć i wgrać nowy plik; `test_gry.py` kończy się wtedy błędem.
- **Nie przewijać grającego dźwięku.** Zmiana `TimePosition` w trakcie to 0,07–0,12 s ciszy (zmierzone w Play 25.12.2026). Stary kod robił to co 0,5 s, bo odtwarzacz rusza po ok. 0,12 s, a zakładał 0,05 s: 8–13 przewinięć na pojedynek, porwane słowa i lot. Start planować z wyprzedzeniem: `Play(SoundService:GetMixerTime() + 0,16)` trafia z błędem do 0,02 s.
- **Bez pierwszego nagrania** `Dzwiek.luau` gra kawałki z zasobu `98242704767304` (włóczka i karton bez okrzyku), a gdy i on się nie wczyta, dźwięki wbudowane w Roblox.
- **Pętla trybun:** na końcu pliku pętli jest 0,6 s jej początku. W tym czasie przejmuje ją drugi odtwarzacz zaplanowany w zegarze miksera, więc nic się nie przewija.
- **Rzadkości 1–8 mają jeden język** w kapsule i w notatniku: „da-da-DAA” na stopniach C, D, F i G, MYTHIC z chórem, dzwonem i wybuchem gwiazdy, DIVINE oktawę wyżej z anielskim chórem i fanfarą, SECRET ta sama figura wspak i w dół, serce, niski chór i dopiero po 1,5 s jasny powrót. Do awansu nic nie może zdradzać klasy.
- **Cisze najrzadszych strzałów** (tabela `CISZE` w `Dzwiek.luau`): przed wybuchem gwiazdy, upadkiem księżyca, klapnięciem ogona i rozkwitem lotosu klient ścisza tor bramkarza (do 4–12%) i trybuny do zera, a potem gra tor strzelca o 25% głośniej (`sily` w `D.plan`). Ryk trybun czeka na koniec ciszy.
- **Dłuższy finał** (`FINAL` w `StylAtaku.luau`): tor strzelca liczy `zegar(FINAL)`, a tor bramkarza jest nagrany bez niego, więc klient puszcza jego końcówkę osobno (`DOGRYWKA`). Po 12,72 + FINAL sceny gra przechodzi do kapsuły, więc najważniejszy dźwięk gola musi paść wcześniej.

## Zasady, które się sprawdziły
- **Czasy z kodu animacji**, nie na oko: U1 (kopnięcie), U2 (gol), kroki kotka przez jego tabelę `MAPA`, odbicia piłki z tych samych wzorów.
- **Telefon nie gra basu.** Generator daje uderzenia głównie poniżej 60 Hz. Opcja `cieplo` dorabia im składowe 100–1400 Hz, a `gora` podnosi resztę.
- **Cisza przed uderzeniem.** Ok. 0,08 s przed kopnięciem i golem trwające dźwięki spadają do 18%, więc uderzenie się wybija.
- **Wspak zamiast generowania.** Kurtyna światła i cofanie czasu to dźwięki puszczone od tyłu.
- **Ogon wchodzi w początek**, dzięki czemu pętla nie ma szwu.
- **Głosy zwierząt robi Seed Audio 1.0**, resztę Mirelo SFX 2.0. Z Mirelo ryk był szumem, a miauknięcie piskiem zabawki.
- **Odsłuch bez uszu:** film z dźwiękiem wysłany do analizy wideo w Higgsfield (tryb `deep`) z pytaniami o konkretne sekundy. Wyłapał sztuczne miauknięcie i za ostry ryk, których nie widać na wykresach. Ostateczna ocena należy do człowieka.
- **Głos:** wszystkie cztery nazwy w jednym nagraniu, więc mówi je ta sama postać (`glos_strzelca_jp4`). Nazwa pada, gdy wchodzi plansza, i kończy się przed kopnięciem; w tym czasie reszta dźwięków cichnie do 42%. W pojedynku LUCKY pada tuż przed kopnięciem, a FORTRESS tuż po nim (`glos_bramkarza_jp6`), więc kopnięcie nie zagłusza słów.
- **Akcent robi pisownia, nie opis:** prośba o „japońskiego aktora” dała 0/10. Nazwy w katakanie dały 8/10, ale kilka słów było niezrozumiałych. Jedno zmienione słowo („Sonikku Fracture”) było u strzelca za słabe: Paweł nie słyszał akcentu. Wybrał całą nazwę zapisaną łacinką: „Sonikku Frakchaa”, „Nain Laivzu”, „Inku-born Doragon”, „Zero Awaa”. U bramkarza wystarczyło „Lucky Fortoresu”, a w drugim pojedynku woła „Taidaru Kuroo”. W trzecim: „Gyarakushii Yaan” i „Kaadoboodo Taitan”.
- **Głos zawsze sprawdzać osobno i bez podpowiedzi:** pierwsze nagranie bramkarza zamiast LUCKY FORTRESS miało zdanie po chińsku. Prosić analizę o wypisanie słów, nie podając, jakie mają być.
- **Woda z pierwszego nagrania brzmiała sztucznie** (rosnąca fala, deszcz, wrzenie, otrząsanie). Pomogły powtórki z opisem prawdziwej wody, bez słów o grze i stylu; w ścieżkach grają wersje `_b`.
- **Nitka to nie „magiczna nitka”.** Opis owijania dał kliknięcia, a zaciskania grzechotkę. Pomogły rzeczy, które istnieją: kołowrotek wędkarski i skrzypiąca lina okrętowa (`_b`).
- **Nowa nazwa tym samym głosem:** nagranie jako wzór głosu dostaje własne, starsze nagranie tej postaci (`_jp4`, `_jp6`). Wszystkie pięć nazw w jednym zleceniu kosztowało 1,8 kredytu.
- **Nie ucinać cichego „s”, „f” i „h” przed samogłoską:** stoją 20 dB ciszej, więc na wykresie wyglądają jak cisza. Bez nich rozpoznawanie mowy słyszało „Do you find a lion” zamiast „Supernova Lion”.
- **Przygotowanie strzału nie może przykryć okrzyku.** Po złożeniu toru warto puścić pierwsze 1,7 s przez rozpoznawanie mowy: przy Glitch Break i Mecha Meow nie słyszało nic, dopóki tło nie zeszło o 5–9 dB (`PRZED_STRZALEM`).
- **Szept wielu głosów** z generatora wyszedł płaskim szumem; w grze jest policzony ze wzoru (`syn_szept`).
- **Ściśnięte słowo zmienia sens:** „Yarn” przyspieszone o 24% i ucięte na końcu słychać jako „Young”. Lepiej zacząć okrzyk wcześniej niż go ściskać.
- **Filmy z dźwiękiem MP3, nie AAC:** podgląd w VS Code nie gra AAC i film wydaje się niemy.
- **W Studio** dźwięk prowadzi czas animacji (`Pokaz.client.luau`, funkcja `graj`): zwolnienie obniża ton, pauza ucisza. Po zmianie ścieżek trzeba wgrać nowy plik (za zgodą) i wpisać nowy numer.

Głośność wszystkich ścieżek: ok. −15 LUFS, szczyt najwyżej −1 dB.
