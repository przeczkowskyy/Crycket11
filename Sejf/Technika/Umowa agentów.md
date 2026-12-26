---
status: propozycja
tags: [technika]
---
# Umowa agentów

Techniczna strona gry z [[Polecenie Pawła 25.12.2026]]: co budujemy, kto co robi, jak części się łączą. Gra po angielsku, kod i komentarze po polsku.
Zasady skilli: plik `KONTRAKT.md`. Opis gry dla ludzi: [[00 Start]].

## Piąta runda ([[Polecenie Pawła – trzy krainy i dziesięć strzałów 26.12.2026]])
**Ma pierwszeństwo przed wcześniejszymi.** Szkielet stoi: wszystkie `id` są w `Katalog`, `Skille`, `Atlas`, `Nieba`, a pod nimi leżą pliki zastępcze (komentarz „ZASTĘPCZY” albo kopia: nowe strzały = kopia `lod`, nowe obrony = kopia `dziura`, z gotowym `Napisy*.luau`). Autor podmienia pliki swojej rzeczy. `id` i nazwy są stałe. Zasady wyglądu i limity: [[Styl MIX]], zasady skilli: `KONTRAKT.md`.

| Kraina (nr) | Bramkarz i obrona | Zwierzaki: common, uncommon, epic, legendary, mythic |
|---|---|---|
| `lodowiec` AURORA GLACIER (7) | Avalanche Yeti 雪崩雪男, `lawina` | `mors`, `sowa`, `mamut`, `yeti`, `narwal` |
| `miasto` NEON CITY (8) | Neon Ronin 電光浪人, `ronin` | `mysz`, `szop`, `kameleon`, `pantera`, `trex` |
| `olimp` SKY OLYMPUS (9) | Golden Gates 黄金天門, `wrota` | `golab`, `baran`, `lewek`, `hydra`, `kirin` |

- **Strzały, od najsłabszego:** `kraken` Kraken Crush, `wir` Typhoon Drill, `cien` Shadow Swarm, `pixel` Glitch Break, `pociag` Bullet Express, `mech` Mecha Meow, `ksiezyc` Moonfall Howl, `rydwan` Solar Chariot. **Sekretne:** `otchlan` Abyss Breaker (gotowy, poprawki), `lotos` Silent Lotus, `geneza` Genesis Paw.
- **Buty** `but19`–`but24`, **bramki** `bramka16`–`bramka21`, **notatniki** `notes7`–`notes9`, **kapsuły** `kapsula_lodowiec|miasto|olimp`. Nazwy: `Katalog.luau`.

### Arkusze wzorów (`assets/raw/Crycket11/`)
`mix17_krainy.png` (2 kolumny × 3 rzędy: lodowiec, miasto, olimp), `mix18_zwierzaki.png` (5 × 3, rząd = kraina), `mix19_rzeczy.png` (6 × 3: buty; bramki; 3 notatniki i 3 kapsuły), `mix20_skille.png` (6 × 3 kafle: wir, kraken, cien, pixel, pociag, mech / ksiezyc, rydwan, otchlan, lotos, geneza, lawina / ronin, wrota, lodowiec, miasto, olimp, złoty „?”), `mix21_banery.png` (wir, kraken, cien, pixel, pociag, mech), `mix22_banery.png` (ksiezyc, rydwan, otchlan, lotos, geneza), `mix23_efekty.png` (3 klatki × 7 rzędów: wir, kraken, cien, pixel, pociag, mech, ksiezyc), `mix24_efekty.png` (3 × 6: rydwan, lotos, geneza, lawina, ronin, wrota). Wzór pokazuje pomysł i barwy; liczby i napisy z arkuszy są przypadkowe.

### Kto co robi
| Kto | Pliki (tylko on je zmienia) |
|---|---|
| **PAS** (po jednym na krainę) | `wspolne/Strefy/<id>.luau`, `wspolne/MieszankaAtlas<Id>.luau`, `narzedzia/mix/<id>.py`, swój wiersz w `Nieba.luau` |
| **PETY** (po jednym na krainę) | `modele/kostki_<id>.py`, `Zwierzaki/Dane/{pięć zwierzaków, kapsula_<id>}.luau` |
| **RZECZY** | `modele/kostki_{buty,bramki,notatniki}.py`, `wspolne/Modele/{Buty,Bramki,Notatniki}/<nowe>.luau`, `Notes.GRUB` w `klient/Rzeczy` |
| **strzał** `<id>` | `pojedynek/Ataki/<id>/**` (bez `NapisyAtaku`), `modele/skille/<id>*`, `swiat/postacie/<id>*` |
| **obrona** `<id>` | `pojedynek/Obrony/<id>/**` (bez `NapisyObrony`), `modele/skille/<id>*`, `swiat/postacie/<id>*` |
| **LOGIKA** | `wspolne/{Katalog,Wzory,Liczby}`, `serwer/**`, `narzedzia/balans/**` |
| **ŚWIAT** | `wspolne/{LobbyDane,Lobby,Boisko,BoiskoDane,Swiat,Kibice}`, `klient/Obroncy`, `Zwierzaki/{Zagroda,Zarobki}`, `narzedzia/obroncy_test/**`, `podglad/{pasy_test,podglad_strefy,podglad_placu}.py` |
| **EKRAN** | `klient/Interfejs/{init,Hud,Okna,Pokaz,Baza,Admin}`, `wspolne/{Atlas,Grafiki}`, `narzedzia/mix/ui.py`, `Wspolne/Godla`, `podglad/ekran_*.luau` |
| **NOTATNIK** | `klient/Interfejs/Ksiega`, `klient/{Notatnik,NotatnikEfekty,Rzeczy}`, `podglad/podglad_notatnik.py` |
| **KAPSUŁA** | `klient/{Otwieranie,OtwieranieEfekty}`, `podglad/{podglad_kapsuly.py,test_kapsuly.luau,podglad_modeli.py}` |
| **DŹWIĘK** | `klient/Dzwiek`, `swiat/strzaly_dzwiek/**` |
| **sesja główna** | `klient/init.client`, reszta `pojedynek/Wspolne`, `Skille.luau`, `skille_test.py`, `film_skilla.py`, `sprawdz.py`, Studio, wgrywanie, sejf, `assets/manifest.json`, git |

Potrzebujesz zmiany w cudzym pliku: nie rób jej, dopisz ją do raportu (plik, miejsce, gotowy kod). Agenci nie robią commitów, nie używają Studio, Higgsfield ani wgrywania.

## Czwarta runda ([[Polecenie Pawła – większe pety, ruletka, tajny strzał 26.12.2026]])
**Ma pierwszeństwo przed trzecią, ale nie przed piątą.** Własność plików:
| Kto | Pliki (tylko on je zmienia) |
|---|---|
| **ZAGRODA** | `wspolne/{LobbyDane,Lobby}`, `Zwierzaki/{Zagroda,Zarobki}`, `K.ROZMIARY` w Katalogu, `klient/Podpowiedzi`, w `init.client` tylko zagroda i krąg E |
| **KAPSUŁA** | `klient/{Otwieranie,OtwieranieEfekty,Dzwiek}`, `Interfejs/Pokaz`, `podglad/{podglad_kapsuly.py,test_kapsuly.luau}` |
| **RULETKA** | `klient/{Obroncy,Trening}`, `wspolne/Postac`, `Interfejs/Hud`, `narzedzia/obroncy_test/**`, w `init.client` ruch na boisku i sterowanie |
| **LOGIKA** | `wspolne/{Katalog,Wzory,Liczby}` (reszta), `serwer/**`, `narzedzia/balans/**`, `narzedzia/boty.luau` |
| **WARIANTY** | `Zwierzaki/{Siatka,init}`, `Interfejs/{Okna,Admin,Baza}`, `wspolne/{Atlas,Grafiki}`, `narzedzia/mix/ui.py`, `podglad/{podglad_modeli.py,ekran_*}` |
| **SKLEP-PETY** | `modele/kostki_krol.py`, `Zwierzaki/Dane/{panda,pingwin,wilk,gryf,pegaz,kitsune,kapsula_krol}.luau` |
| **SKLEP-EKRAN** | nowe: `Interfejs/Robux.luau`, `wspolne/AtlasSklep.luau`, `narzedzia/mix/ui_sklep.py`, `podglad/sklep_*.luau` |
| **ZAKUPY** | nowe: `wspolne/Oferta.luau`, `serwer/Zakupy.luau`, `narzedzia/balans/testy_zakupow.luau` |
| **BOISKO** | osobna kopia repo `robocze/boisko` (gałąź `wieksze-boiska`): `BoiskoDane`, `Boisko`, `Strefy/**`, `Swiat`, `Kibice`, część o pasach w `LobbyDane`, `pojedynek/Wspolne/Bramka` |
| **SEKRET** | osobna kopia repo `robocze/sekret` (gałąź `tajny-strzal`); do `main` dopiero po zgodzie Pawła |
| **sesja główna** | reszta, próby w Studio, sejf, git |

## Trzecia runda: duży update ([[Polecenie Pawła – duży update 26.12.2026]])
**Ta część ma pierwszeństwo przed resztą notatki.** Wszystko w stylu MIX ([[Styl MIX]]). Modeli kotków nie zmieniamy.

### Szkielet
Wszystkie nowe `id` są już w `Katalog.luau`, `Skille.luau`, `Atlas.luau`, a pod nimi leżą **pliki zastępcze** (kopie albo przekierowania istniejących rzeczy). Gra kompiluje się i działa cały czas; autor podmienia zastępcze pliki na swoje. `id` są stałe.

| Kraina (nr) | Bramkarz i obrona | Zwierzaki: common, uncommon, epic, legendary, mythic |
|---|---|---|
| `ocean` CORAL COVE (4) | Tidal Claw, `fala` (istnieje) | `krab`, `foka`, `osmiornica`, `rekin`, `wieloryb` |
| `wulkan` VOLCANO FORGE (5) | Magma Maw 溶岩獣口, `paszcza` | `salamandra`, `nietoperz`, `byk`, `feniksik`, `cerber` |
| `kosmos` COSMIC ARENA (6) | Event Horizon 事象地平, `dziura` | `ufoludek`, `robopies`, `meduza`, `jednorozec`, `tygrys` |

- **Strzały:** `lod` Frost Comet, `grom` Thunder Pounce, `pryzmat` Prism Overdrive, `feniks` Phoenix Flare, `lew` Supernova Lion.
- **Buty** `but13`–`but18`, **bramki** `bramka10`–`bramka15`, **notatniki** `notes4`–`notes6` (Pearl, Molten, Cosmic), **kapsuły** `kapsula_ocean|wulkan|kosmos`. Nazwy: `Katalog.luau`.
- **Szósta rzadkość MYTHIC** (`mythic`, nr 6, różowo-czerwona). `Wzory.klasa` zwraca teraz 1–6, także w starych krainach (`K.MYTHIC`).
- **Niebo i światło krainy:** `wspolne/Nieba.luau`, po jednym wierszu na krainę.

### Arkusze wzorów (`assets/raw/Crycket11/`)
`mix10_krainy.png` (2 kolumny × 3 rzędy: ocean, wulkan, kosmos), `mix11_zwierzaki.png` (5 × 3), `mix12_rzeczy.png` (6 × 3: buty, bramki, 3 notatniki i 3 kapsuły), `mix13_skille.png` (5 × 2: kafle strzałów; paszcza, dziura, latarnia, wulkan, planeta), `mix14_banery.png` (5 banerów), `mix15_efekty.png` (3 × 7: klatki efektów, rzędy lod, grom, pryzmat, feniks, lew, paszcza, dziura), `mix16_wczytywanie.png` (ekran wczytywania). Wzór pokazuje pomysł i barwy; liczby i napisy z arkuszy są przypadkowe.

### Kto co robi
| Kto | Pliki (tylko on je zmienia) |
|---|---|
| **OCEAN**, **WULKAN**, **KOSMOS** (pas) | `wspolne/Strefy/<id>.luau`, `wspolne/MieszankaAtlas<Id>.luau`, `narzedzia/mix/<id>.py`, swój wiersz w `Nieba.luau` |
| **PETY** (po jednym na krainę) | `modele/kostki_<id>.py`, `wspolne/Zwierzaki/Dane/{pięć zwierzaków, kapsula_<id>}.luau` |
| **strzały** `lod`, `grom`, `pryzmat`, `feniks`, `lew` | `pojedynek/Ataki/<id>/**`, `modele/skille/<id>*`, `swiat/postacie/<id>*` |
| **obrony** `paszcza`, `dziura` | `pojedynek/Obrony/<id>/**`, `modele/skille/<id>*`, `swiat/postacie/<id>*` |
| **RZECZY** | `modele/kostki_{buty,bramki,notatniki}.py`, `wspolne/Modele/{Buty,Bramki,Notatniki}/<nowe>.luau` |
| **ŚWIAT** | `wspolne/{LobbyDane,Lobby,Boisko,BoiskoDane,Swiat,Nieba}`, `Strefy/{Czesci,Bryly}`, `klient/Obroncy`, `Zwierzaki/Zarobki`, `Zwierzaki/Zagroda`, część o pasach w `klient/init.client` |
| **LOGIKA** | `wspolne/{Katalog,Wzory,Liczby}`, `serwer/**`, `narzedzia/balans/**` |
| **EKRAN** | `klient/Interfejs/{init,Hud,Okna,Pokaz,Baza,Admin}`, `wspolne/{Atlas,Grafiki}`, `narzedzia/mix/ui.py`, `pojedynek/Wspolne/Godla`, ekran wczytywania |
| **NOTATNIK** | `klient/Interfejs/Ksiega`, `klient/Notatnik`, `klient/Rzeczy` |
| **KAPSUŁA** | `klient/Otwieranie`, `narzedzia/podglad/{podglad_kapsuly.py,test_kapsuly.luau}` |
| **DŹWIĘK** | `klient/Dzwiek`, `swiat/strzaly_dzwiek/**` |
| **sesja główna** | reszta `klient/init.client`, `pojedynek/Wspolne` (oprócz Godeł), `Skille.luau`, próby w Studio, wgrywanie, sejf, `assets/manifest.json`, git |

## Druga runda ([[Uwagi Pawła po pierwszym graniu 25.12.2026]])
**Ma pierwszeństwo przed resztą notatki, ale nie przed trzecią rundą.**

### Świat: jeden ciąg, bez portali
- Jeden korytarz między ścianami: **rząd sześciu zagród** (najdalej w +Z) → pusty plac → łąka → pustynia → candy (coraz dalej w −Z). Gracz przechodzi z pasa do pasa na nogach, bez ekranu przejścia.
- **Lobby i wszystkie boiska mają tę samą orientację**, różnią się tylko przesunięciem w Z. Bramka każdego pasa stoi przy −Z.
- Zagrody mają wejście w −Z (na plac). Kotek startuje na placu i patrzy w −Z, na pasy. Lewa i prawa strona placu są puste.
- Sklepy stoją na końcu placu, po bokach wejścia na łąkę, przodem do zagród. Środek jest wolny i widać przez niego boisko.
- Z pasa do pasa przechodzi się po obu stronach bramki. Nad przejściem łuk z nazwą następnego pasa i wymaganą siłą.
- **Skille grają zawsze w jednym miejscu świata** (`BoiskoDane.CF`), więc to świat się przesuwa: przed strzałem pas, na którym stoi gracz, trafia dokładnie w `BoiskoDane.CF`. Robi to `Swiat.kotwicz(nr)`, rzadko, raz po zmianie pasa.
- Wszystkie trzy pasy i lobby są zbudowane naraz. Budżet razem: do 3000 instancji. Żywa siatka bramki (`Bramka.em`) tylko na czynnym pasie, bo edytowalnych siatek może być naraz 8.

**`wspolne/Swiat.luau`** (MAPA):
- `Swiat.nr` — który pas stoi w `BoiskoDane.CF` (na starcie 1); `Swiat.pas(nr) → CFrame` układu boiska tego pasa; `Swiat.lobby() → CFrame` układu lobby. Nigdy nie zapamiętuj ich wyniku na stałe.
- `Swiat.Z[nr]` — przesunięcie: punkt boiska = punkt lobby − `V3(0, 0, Swiat.Z[nr])`.
- `Swiat.gdzie(p) → nr` — `p` w układzie lobby; 0 = plac. Granica pasa to jego tylna linia (`TYL`).
- `Swiat.wypchnij(p, r) → p` — kolizje całego świata w układzie lobby (sklepy, zagrody, ściany, płoty, bramki, trybuny).
- `Swiat.dodaj(folder | funkcja(v))` — co ma jechać ze światem przy przesunięciu. Części liczone co klatkę ze `Swiat.pas/lobby` też mogą tu być, niczego to nie psuje.
- `Swiat.kotwicz(nr) → Vector3` — przesuwa świat i zwraca, o ile (zero, gdy nic nie trzeba).
- `LobbyDane.CF` zostaje jako wartość na start (używa jej serwer). U klienta: `Swiat.lobby()`.
**`Boisko.nowe(rodzic, strefa)`** — metody jak dotąd, buduje się w miejscu swojego pasa. Nowe: `s:czynne(tak)` (piłka i żywa siatka). `s:nastroj` i `s:fala` woła się tylko na czynnym; niebo i sąsiednie pasy załatwia MAPA.
**`LobbyDane`**: `BRAMY` znikają. `ZAGRODY[i].ulepsz = { p, r }` — miejsce przed zagrodą, gdzie wciska się E. `Lobby`: `s:mojaZagroda(nr)` — świecący krąg w tym miejscu, tylko u właściciela.

### Kto co robi teraz
| Kto | Pliki (tylko on je zmienia) |
|---|---|
| **MAPA** | `wspolne/LobbyDane`, `Lobby`, `Boisko`, `BoiskoDane`, `Swiat` (nowy), `Strefy/*` |
| **LOGIKA** | `wspolne/Katalog`, `wspolne/Wzory`, `serwer/**`, `narzedzia/balans/**` |
| **EKRAN** | `klient/Interfejs/{init,Hud,Okna,Pokaz,Baza}`, `wspolne/{Atlas,Grafiki}` (pisze je `narzedzia/mix/ui.py`) |
| **NOTATNIK** | `klient/Interfejs/Ksiega`, `klient/Notatnik` (nowy), `klient/Rzeczy`, `wspolne/Postac`, `modele/kostki_notatniki.py`, `wspolne/Modele/Notatniki/*` |
| **KAPSULA** | `klient/Otwieranie`, `wspolne/Zwierzaki/**`, `modele/kostki_{zwierzaki,laka,candy}.py` |
| **DZWIEK** | `klient/Dzwiek`, `swiat/strzaly_dzwiek/**` |
| **sesja główna** | `klient/init.client`, `Inni`, `Trening`, `Podpowiedzi`, `Aura`, `Obroncy`, banery skilli, złożenie, dokumenty, git |

### Funkcje na styku
- `Wzory.cenaMiejsca(miejsca) → cena | nil`; akcja serwera `"zagroda", "powieksz"` → `{ miejsca, dochod }`. Pole stanu `miejsca` (na start 5, najwięcej 20) zapisuje się.
- `Wzory.ladowanie(predkosc)` — ile drogi na sekundę dolicza się do szczęścia. Klient i serwer używają tej samej.
- `Wzory.klasa(id, wariant, rozmiar) → 1–5` (kolejność `K.RZADKOSCI`) — barwa orbu.
- `Poz`: pozycja zawsze w układzie lobby, także na boisku; `co`: 0 nic, 1 trenuje, 2 czyta notatnik, 3 prowadzi piłkę, 4 strzela.
- `hud:szczescie(x, maks, skill, tempo)` — `tempo`: ile razy szybciej niż bez butów ładuje się szczęście.
- `hud:bramkarze(lista | nil)` — `{ { p = Vector3 w świecie, nazwa, sila, ma = czy gracz go pokona }, … }`; zastępuje `hud:bramkarz`.
- `pokaz:lot(x, u, kolor, skad)` — `skad`: miejsce piłki w świecie; stamtąd lecą małe koniczynki. `pokaz:lot(nil)` chowa.
- `Notatnik.graj({ id, m = model z Rzeczy.notatnik }) → n`; `n:wynik(w)`; `n:ustaw(t, dt, cf) → pozy` (`cf`: kotek w świecie; wynik trafia wprost do `Postac:ustaw`, np. `{ czyta = 0–1 }`); `n:rysuj(R)` po ustawieniu kotka; `n:kamera() → CFrame, FOV`; `n:usun()`. Napisy: `ksiega:notatnik(t, w, skad, koniec)` jak dotąd.
- Banery skilli: `B.obraz(rodzic, "baner_" .. id, …)`; obrazy robi `narzedzia/mix/ui.py` razem z resztą ekranu. Skill bez banera dostaje barwy i ikonę z `Skille.A[id]`.

- `Akcja "traf"`: trafiona próba w treningu, najwyżej raz na 4 kopnięcia i tylko na placu. Pole stanu `podwojne`: ile kopnięć liczy się jeszcze podwójnie (nie zapisuje się).
- `Wzory.napisSzansy(n)`: jedyne miejsce, które pisze „1 in N” (plecak, notatnik, kapsuła, panel).
- `Interfejs/Poziom.luau`: pasek poziomu; `Interfejs/Proba.luau`: koło próby w treningu.

### Okno Studio
Gdy w oknie gra Paweł, `okno.py` kończy się **kodem 4** i niczego nie rusza. Nie obchodź tego, pracuj poza Studio: `narzedzia/podglad` rysuje moduły bez niego, a testy czystych funkcji idą w `luau.exe`.

## Pętla gry
1. **Lobby:** zagrody graczy, plac, trzy sklepy; dalej prosto łąka, pustynia i candy. Gracz biega rudym kotkiem.
2. **Trening:** klawisz 1 → kotek stawia bramkę, staje naprzeciwko i sam w nią kopie. Każde kopnięcie: +siła i pasek poziomu. Lepsza bramka = więcej siły.
3. **Strefa (boisko):** od każdego kroku rośnie szczęście, od ×1 do maksimum strefy. Koci obrońcy gonią: lekko wybijają piłkę albo ją przejmują i wykopują na początek strefy (szczęście wraca do ×1).
4. **Strzał** (można wcześniej, ale to się nie opłaca): gra animacja skilla. W locie piłki szczęście dolicza się aż do `szczęście strefy × szczęście skilla`.
5. **Wynik:** gol, gdy `siła gracza ≥ siła bramkarza`. Bez losowania. Nad bramkarzem stale widać wymaganą siłę.
6. **Nagroda po golu:** odrzucona piłka zmienia się w kapsułę, trzęsie się, otwiera, wypada orb światła i losuje się zwierzak („1 in N”; im większe szczęście, tym rzadszy). Zwierzak idzie do zagrody i daje monety na sekundę.
7. **Monety** (PAWS) → buty (szybkość), bramki (siła za kopnięcie), notatniki (losują skill). Skill daje siłę i mnożnik szczęścia.

## Jak stoi świat
- **Wszystko rysuje klient.** Serwer trzyma stan gracza i liczy wyniki.
- **Lobby** jest wspólne: `LobbyDane.CF`, daleko od boiska. Widać innych graczy i ich zagrody.
- **Trzy pasy z boiskami** stoją za placem jeden za drugim (`Swiat.luau`, `LobbyDane.Z`) i wszystkie są naraz w pamięci. Kotki innych graczy widać, ale piłkę, bramkarza i obrońców każdy ma swoich.
- **Skill gra zawsze w tym samym miejscu świata.** Gdy gracz bierze piłkę na innym pasie, przesuwa się cały świat, a na ekranie nic się nie zmienia.
- Układ boiska: bramka przy z = −33, tył boiska z = `TYL` (+58), gracz startuje przy z = 50. Układ lobby: opisuje go `LobbyDane`.
- Kamera wszędzie krąży wokół kotka tak, jak obróci ją gracz (`klient/Kamera.luau`). Skill, kapsuła i notatnik przejmują ją na chwilę: `Kamera.scena()`, potem `Kamera.wroc` albo `Kamera.postaw`.
- Scena strzału (`gotowa` w `init.client.luau`) buduje się w tle ok. 5 s. Na placu powstaje od razu ta dla najdalszego bramkarza, którego gracz już pokona.
- Postać gracza: niewidoczny znacznik z Humanoidem (`serwer/Start.server.luau`), kotka rysuje `Postac.luau`. Ruch liczy klient, kolizje to listy kół i prostokątów, nie fizyka.

## Kto co robi
| Kto | Pliki (tylko on je zmienia) |
|---|---|
| **MAPA** | `wspolne/LobbyDane.luau`, `wspolne/Lobby.luau`, `wspolne/Boisko.luau`, `wspolne/BoiskoDane.luau`, `wspolne/Strefy/*.luau` |
| **LOGIKA** | `wspolne/Katalog.luau` (liczby), `wspolne/Wzory.luau`, `serwer/**`, `narzedzia/balans/**` |
| **MODELE** | `modele/*.py`, `wspolne/Modele/**` (oprócz `init.luau`) |
| **ZWIERZAKI** | `modele/kostki_{zwierzaki,laka,candy}.py`, `wspolne/Zwierzaki/**`, `klient/Otwieranie.luau` |
| **MECZ** | `pojedynek/Ataki/zwykly/**`, `pojedynek/Obrony/zwykla/**`, `klient/Obroncy.luau`, `wspolne/Skladanka.luau`, `pojedynek/Wspolne/**` |
| **sesja główna** | `klient/init.client.luau`, `klient/Interfejs*`, trening, notatnik, okna, grafiki, złożenie całości, dokumenty, git |

Cudzego pliku nie zmieniasz. Potrzebna zmiana → napisz w raporcie końcowym. Nikt poza sesją główną nie robi commitów ani nie rusza sejfu i `assets/manifest.json`.

## Wspólne części
- `Katalog.luau` — wszystkie przedmioty, skille, strefy, zwierzaki. **`id` są stałe**; liczby stroi LOGIKA.
- `Modele/init.luau` — siatki z tabel: `Modele.nowy(dane, skala) → { dom = Folder, cz = { { m = MeshPart, kosc = "..." } }, st = { [kosc] = Vector3 } }`. Dane pisze `modele/woksele.py` w zapisie „v + q”: `v` to cztery rogi każdej ścianki w tysięcznych studa, `q` to jeden numer barwy na ściankę; rozwija je `Cegielki.trojkaty`. Trójkąty z numerem barwy mają już tylko kotki (`DaneKota.luau`, `DaneBramkarza.luau`), a zwierzaki mają własny zapis w napisach (`Zwierzaki/Siatka.luau`). Kształty wczytują się raz, potem są kopiowane.
- `Mix.luau` (w `pojedynek/Wspolne`) — efekty strzałów i obron z kostek. Zasady i limity: `KONTRAKT.md`, „Efekty w stylu MIX”.
- **Jeden skrypt ma najwyżej 199 999 znaków** (granica Roblox). `sprawdz.py` zgłasza błąd już od 199 000.
- `Liczby.luau` — `skrot(n)`: duże liczby z literą (12.3K).
- `L.siatka()` (w `pojedynek/Wspolne/Klocki.luau`) — **jedyny sposób na nową siatkę.** U gracza w Play działa naraz tylko 8 edytowalnych siatek; dziewiąta kończy się błędem „memory budget limits” i lobby się nie wczytuje. Kolejka daje najwyżej 5 i zwalnia miejsce po upieczeniu, a gdy silnik odmówi, próbuje do sześciu razy. Nie wołaj wprost `AssetService:CreateEditableMesh()`. W Edit tego limitu nie widać.
- **Siatki nie buduje się w funkcji klatki** (`BindToRenderStep`): budowa oddaje klatki, więc funkcja rusza od nowa i buduje jeszcze raz. Pilnuje tego strażnik: „Siatka powstaje w środku klatki gry” albo „Klatka … czekała w połowie” w konsoli.
- **Barwa części z obrazkiem:** samo `Color` nic nie zmienia. Używaj `Cegielki.barwa` albo `Mix.barwa`.
- **Wczytywanie obrazków z wyprzedzeniem** działa tylko przez obiekty (`MeshPart.TextureID`, `ImageLabel.Image`). Same numery podane do `PreloadAsync` niczego nie pobierają.
- **Kopia skryptu po `require` nie znika z pamięci,** dopóki nie wyczyści się tabeli, którą zwróciła. Robi to `Skladanka.zwolnij` po każdym skillu.
- **Opublikowana gra** potrzebuje włączonego „Enable Mesh / Image APIs” ([[Zadania]]).
- `Atlas.luau` i `Grafiki.luau` — części ekranu i numery wgranych obrazów. Pisze je `narzedzia/mix/ui.py` ([[Ekrany]]), numery wstawia `narzedzia/wgraj_obrazki.py`.
- Arkusze wzorów: `assets/raw/Crycket11/mix1_ui.png` … `mix9_plansze.png` (podglądy: [[Styl MIX]]). Kolejność na arkuszu jest inna niż w `Katalog.luau`; która część to która rzecz, mówią listy w `narzedzia/mix/ui.py`. Starsze `gra1` … `gra6` są sprzed stylu MIX ([[Styl i grafika]]).

## Moduły i ich funkcje
**LobbyDane** (MAPA): `CF`; `START` (Vector3 w układzie lobby); `SKLEPY = { buty, bramki, notatniki }`, każdy `{ p = Vector3, r = promień wejścia, kasa = CFrame sprzedawcy }`; `BRAMY = { trawa, pustynia, candy }`, każda `{ p, r }`; `ZAGRODY[1..6] = { cf = CFrame środka (−Z to wejście), szer, gl }`; `KOLIZJE = { { x, z, r } | { x, z, sx, sz, kat } }`; `GRANICE = { x0, x1, z0, z1 }`.
**Lobby** (MAPA): `Lobby.nowe(rodzic) → s`; `s:ustaw(t, dt, { gracz = Vector3 })` (sprzedawcy, bramy, ozdoby); `s:pokaz(tak)`; `s:tabliczka(nr, tekst)` — podpis zagrody.
**Boisko** (MAPA): `Boisko.nowe(rodzic, strefa)`; dotychczasowe metody bez zmian (`ustaw`, `ustawPilke`, `oddaj`, `nastroj`, `fala`, pola `bramka`, `pilka`, `domBramki`), do tego `s:usun()`. `strefa`: `"trawa" | "pustynia" | "candy"`.
**Zwierzaki** (ZWIERZAKI): `Zwierzaki.nowy(id, wariant, rozmiar) → z`; `z:ustaw(cf, { t, dt, bieg, skok })`; `z:sylwetka(tak)`; `z:pokaz(tak, rodzic)`; `z:usun()`. `Zagroda.nowa(rodzic, zagroda)` (wpis z `LobbyDane.ZAGRODY`, liczone od `LobbyDane.CF`); `:pety(lista)`; `:ustaw(t, dt)`; `:usun()`.
**Otwieranie** (ZWIERZAKI): `Otwieranie.graj({ wynik, pilka = CFrame, kotek = CFrame, kamera, napis = function(co, dane) end }) → o`; `o:ustaw(dt) → koniec?`, `o:kamera() → CFrame, FOV`, `o:przyspiesz()`. `wynik = { id, wariant, rozmiar, szansa, dochod, nowy }`. Napisy rysuje interfejs: moduł woła `napis("tasma", { szansa, nazwa })`, `napis("wynik", wynik)`, `napis("koniec")`.
**Obroncy** (MECZ): `Obroncy.nowe(rodzic, strefa) → s`; `s:ustaw(t, dt, { p, v, pilka, ma }) → nil | { co = "wybita", v = Vector3 } | { co = "wykopana" }`; `s:reset()`; `s:pokaz(tak)`; `s:usun()`. Pozycje w układzie boiska.
**Skladanka** (MECZ): `S.zbuduj(atak, obrona, gol, silaA, silaO)`; dwie ostatnie to prawdziwe liczby na planszach.
**Wzory** (LOGIKA): czyste funkcje, te same na serwerze i u klienta: `silaRazem(stan)`, `szybkosc(stan)`, `zaKopniecie(stan)`, `xpMax(poziom)`, `szczescie(strefa, skill)`, `szansa(...)`.

## Sieć (`ReplicatedStorage.Siec`, tworzy serwer)
- `Akcja` (RemoteFunction): `(nazwa, ...) → ok, wynik | "powód po angielsku"`
  - `"kup", "buty"|"bramki"|"notatniki", id` · `"zaloz", "buty"|"bramki"|"skille", id` (skill `"zwykly"` = bez skilla)
  - `"otworzNotatnik", nr` → `{ skill, rzadkosc, szansa, nowy }`
  - `"strefa", id | nil` (wejście i wyjście) · `"strzal", szczescie` → `{ gol, sila, wymagana, szczescie, pet = wynik | nil }`
  - `"zagroda", "wstaw"|"zdejmij"|"najlepsze"|"sprzedaj", uid`
- `Kop` (RemoteEvent, klient → serwer): jedno kopnięcie treningowe; serwer pilnuje tempa.
- `Stan` (RemoteEvent, serwer → klient): kawałek stanu do scalenia; pierwszy raz całość.
- `Publiczne` (RemoteEvent, serwer → wszyscy): `{ [userId] = { nazwa, zagroda = nr, pety = lista, but, skill, poziom } }`, tylko zmiany; `false`, gdy gracz wyszedł.
- `Poz` (UnreliableRemoteEvent): pozycja kotka w lobby, serwer rozsyła innym.

**Stan gracza:** `monety, sila, poziom, xp, xpMax, buty = { [id] = true }, but, bramki = { [id] = true }, bramka, notesy = { id, … }, skille = { [id] = ile }, skill, zagroda = { pet, … }, plecak = { pet, … }, miejsca, nrZagrody, strefa, dochod`. Pet: `{ uid, id, wariant, rozmiar, dochod }`.

## Praca na jednym komputerze
Komputer jest obciążony: **jedno okno Studio i jeden Blender naraz.** Przed użyciem weź zamek, po użyciu oddaj:
```
python -B narzedzia/zamek.py wez studio <KTO>      # kod 3 = zajęte, rób coś innego i wróć
python -B narzedzia/zamek.py oddaj studio <KTO>
```
Tak samo `blender`. Zamek sam wygasa po 6 minutach; nie trzymaj go podczas pisania kodu.
- Okno Studio: tylko `Crycket11.rbxl`, przez `narzedzia/okno.py` (`wgraj`, `luau`, `zrzut`…). Okna CatCraftia nie dotykać.
- Swój moduł pokazuj w trybie Edit w folderze `workspace.Podglad_<KTO>` i kasuj go po sobie. Kamera i zrzut: `zrzut_edit` w `okno.py`.
- Sprawdzenie całości: `python -B narzedzia/sprawdz.py` (składnia i długość skryptów) i `--testy` (ok. 40 s, co w nich jest: „Próby i pomiary”).
- Polecenia do ok. minuty. Obrazy oglądaj na jednej planszy zbiorczej, nie po jednym.

## Próby i pomiary
- **Testy poza Studio** (`sprawdz.py --testy`): serwer i liczby, ekran, próba w treningu, kapsuła, zagrody, osiem par skilli i budowa świata (plac z trzema strefami). Wszystkie 48 scen skilli: `python -B narzedzia/podglad/skille_test.py <folder> --wszystkie`.
- **Próba w Play krok po kroku:** `python -B narzedzia/bieg.py <folder na zrzuty> krok krok …`. Wszystkie kroki są opisane na górze pliku. Nowe:
  - `pokaz:klebek|tytan|gol` — zagra dowolną scenę tak jak panel admina: strzał, obrona, na końcu `gol` albo `obrona`,
  - `klatki`, a po scenie `klatki:koniec` — czas klatki w każdej sekundzie sceny i najdłuższe klatki,
  - `pam` — pamięć skryptów gry u gracza i całego Studio,
  - `splik:<plik>` — uruchamia plik na serwerze próby.
- **Udawani gracze:** `bieg.py <folder> graj czekaj:9 splik:narzedzia/boty.luau czekaj:6 zrzut:a`. Pięć kotków biega, zmienia buty i skille i ma pełne zagrody.
- **Udawany telefon:** `narzedzia/telefon.py`. Prawdziwego telefonu nie zastępuje.
- **Nowe obrazki:** kod woła je po nazwie (`rbxassetid://C11Nazwa`). `python -B narzedzia/wgraj_obrazki.py` pokazuje, co czeka na numer, a z `--wgraj` wgrywa i wpisuje numery.

## Styl
MIX, czyli klocki w pixel arcie: [[Styl MIX]] (zasady, wielkość piksela, limity, narzędzia). Żółty wychodzi w Roblox zielonkawo, a krem szaro, więc palety o ton cieplejsze.
