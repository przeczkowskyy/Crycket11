# Crycket 11

Osobna gra na Roblox (pomysł Pawła, 24–25.12.2026). Rudy kotek trenuje kopnięcie w lobby, nabija szczęście na boisku, strzela skillem, a z pokonanej bramki wypada zwierzak, który zarabia monety.

Opis gry, zadania i decyzje: sejf Obsidian [`Sejf/`](Sejf/00%20Start.md). Status: gra w Studio, **nieopublikowana**. Niczego nie zmienia w BLOCKY & CRYCKET.

## Jak zagrać
Otwórz `Crycket11.rbxl` w Studio i naciśnij Play.

| Co | Klawiatura | Pad | Dotyk |
|---|---|---|---|
| ruch | WASD | lewa gałka | gałka na ekranie |
| trening kopnięć (kotek kopie sam, ruch przerywa) | 1 | Y | slot z bramką |
| weź notatnik do łapki | 2–9 | z plecaka: HOLD | slot z notatnikiem |
| otwórz sklep albo trzymany notatnik | E | X | zielony przycisk |
| plecak: skille, notatniki, buty, bramki, zwierzaki | Tab | Select | plecak |
| wejście na boisko | biegnij prosto przed siebie: łąka, za nią pustynia, za nią candy | to samo | to samo |
| strzał | E | X | SHOOT |
| pominięcie animacji albo losowania | Q | B | SKIP |
| powrót do lobby | H | B | domek |

Gol pada, gdy siła dorównuje liczbie nad bramkarzem. Szczęście decyduje, jak rzadki będzie zwierzak.

## Z czego się składa
- `zrodla/wspolne/Katalog.luau` — wszystkie przedmioty, strefy, zwierzaki i liczby; `Wzory.luau` — obliczenia wspólne dla serwera i klienta.
- `zrodla/serwer/` — stan gracza, zakupy, losowania, zapis, inni gracze. Klient niczego nie rozstrzyga.
- `zrodla/klient/init.client.luau` — pętla gry; `Interfejs/` — HUD, okna, wielkie chwile; `Trening`, `Obroncy`, `Otwieranie`, `Inni`, `Dzwiek`.
- `zrodla/wspolne/` — lobby, boisko w sześciu wystrojach (`Strefy/`), trybuny (`Kibice.luau`), modele butów, bramek i notatników (`Modele/`), zwierzaki.
- `zrodla/pojedynek/` — strzały (`Ataki/`), obrony (`Obrony/`) i wspólny silnik. Zasady dla nowego skilla: [KONTRAKT.md](KONTRAKT.md).
- `modele/` — skrypty Pythona (bez Blendera), z których powstają modele z małych kostek: `woksele.py` to narzędzie, `kostki_*.py` to modele.
- `narzedzia/okno.py` — wgranie źródeł do otwartego okna, Play, zrzuty; `zamek.py` — kto teraz używa Studio albo Blendera.
- `narzedzia/balans/uruchom.py` — testy serwera (`testy`) i symulacja tempa gry (`symulacja`), bez Studio.
- `narzedzia/podglad/podglad_gry.py` — podgląd skilla bez Studio. `narzedzia/mix/ui.py` — atlasy interfejsu, `Atlas.luau` i `Grafiki.luau`.
- `odlozone/` — dawne osobne światy skilli i trzy odrzucone wyglądy placu (klocki, piksele, cukierkowy), już nieużywane.

- `narzedzia/bieg.py` — próba w działającej grze krok po kroku (klawisze, kliknięcia, kamera, pomiary); `telefon.py` — udawany telefon w Studio; `czujka.py` — czeka, aż Paweł skończy grać.
- `narzedzia/podglad/podglad_ekranu.py`, `podglad_placu.py`, `podglad_notatnik.py`, `podglad_kapsuly.py`, `podglad_zagrod.py` — ekran, plac, notatnik, kapsuła i zagrody narysowane bez Studio.
- `swiat/` — szkice, z których powstały strzały, obrony i dźwięki (`strzaly_dzwiek/README.md`); `swiat/ogladarka` pokazuje je razem w jednym pliku Studio (`tools/szkic_vfx.py`).
- `tools/` — Studio z terminala, rejestr grafik (`assets/manifest.json`), wgrywanie grafik i dźwięków do Roblox.

Plik `.rbxl` nie jest w repozytorium: `rojo build . -o Crycket11.rbxl`. Program `luau` do testów: `narzedzia/bin/` (też lokalnie); skąd go wziąć, mówi `narzedzia/gdzie_luau.py`.

## Skąd ten folder
Do 25.12.2026 gra leżała w repo BLOCKY & CRYCKET jako `Crycket11/`. Historia zmian jest przeniesiona. Szkice strzałów zostały też tam, jako wzór dla efektów tamtej gry; rozwijamy je tylko tutaj.

## Pułapki
- U gracza może istnieć naraz tylko 8 edytowalnych siatek (w trybie Edit limitu nie ma). Siatki bierz z `L.siatka()` w `Klocki.luau`, nie wprost z `AssetService`.
- Zapis postępu ruszy dopiero po umieszczeniu gry na Roblox. Otwarta z pliku pamięta tylko bieżącą sesję.
