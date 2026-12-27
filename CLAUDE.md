# Crycket 11

Osobna gra na Roblox (Paweł, od 24.12.2026). Od 25.12.2026 ma własny folder i własne repo git; BLOCKY & CRYCKET to inny projekt w `C:\Users\przec\Desktop\Blocky&Crycket`.

## Zacznij tutaj
- **Mózgiem gry jest sejf Obsidian `Sejf/`** (decyzja C-06). Kolejność: `Sejf/00 Start.md` → `Sejf/Produkcja/Zadania.md` → `Sejf/Technika/Umowa agentów.md` → notatka do zadania. Jak uruchomić narzędzia: `README.md`. Zasady strzału i obrony: `KONTRAKT.md`.
- Paweł mówi po polsku: odpowiadaj po polsku, krótko, konkretnymi krokami w Studio. Pytanie do niego: jedno zdanie o co chodzi i 2–4 opcje, z twoją rekomendacją.
- Teksty w grze są po angielsku, kod i komentarze po polsku.

## Po każdej pracy
1. Odhacz `Sejf/Produkcja/Zadania.md`, dopisz wpis na górze `Sejf/Produkcja/Dziennik zmian.md`, popraw notatkę, której dotyczy zmiana.
2. Zapisz zmianę w gicie (niżej).
- `Sejf/Źródła/` to słowa Pawła: starych notatek nie zmieniamy, nowe polecenie dostaje nową notatkę.
- Statusy: `polecenie` (powiedział człowiek), `propozycja` (wypełnił agent), `przyjęte` (człowiek zobaczył i zaakceptował; kto i kiedy w `Rejestr decyzji.md`). Nie podpisuj decyzji za człowieka.
- W sejfie pisz po polsku, `[[wikilinki]]` do istniejących notatek, `Sejf/.obsidian/` tylko na prośbę.

## Zgody
- Paweł 25.12.2026: grafiki, dźwięki i modele potrzebne tej grze wolno wgrywać do Roblox **bez pytania**.
- **Osobnej zgody wymaga:** publikacja gry, założenie albo upublicznienie repo na GitHubie, wydawanie Robuxów, wszystko poza tą grą.
- Higgsfield tylko tam, gdzie naprawdę potrzebna jest nowa grafika albo dźwięk; po jednym wariancie, cały zestaw na jednym arkuszu. Arkusze wzorów: GPT Image 2.6 Sunburst.
- Sekretów (`.env`, klucze, tokeny) nie wypisuj i nie zapisuj w repo. Danych Pawła nie wysyłaj do obcych usług.

## Granica z BLOCKY & CRYCKET
- Z tego projektu niczego tam nie zmieniaj. Czytać wolno (na przykład skille `modele-z-ikon` i `asset`, których tu nie ma).
- Okna Studio CatCraftia nie dotykaj. Wyjątek: wysłanie dźwięku na konto, dopóki okno Crycket11 nie ma zgód Open Cloud (`tools/roblox_upload_audio.py`).
- Skille w `.claude/skills` przyszły stamtąd. Gdy wspominają `B&C/`, `src/`, panel albo `swiat/pety_proba`, chodzi o tamto repo; zasady i liczby z nich obowiązują, ścieżki nie.

## Studio
- Jedno okno: `Crycket11.rbxl` z tego folderu. Przed użyciem zamek, po użyciu zwrot: `python -B narzedzia/zamek.py wez|oddaj studio <KTO>`, do tego zmienna `C11_KTO=<KTO>`. Tak samo `blender`.
- `python -B narzedzia/okno.py wgraj|graj|stop|luau|zrzut|konsola`; próby krok po kroku: `narzedzia/bieg.py`.
- **Gdy gra Paweł** (`okno.py` kończy się kodem 4): nie przerywaj, nie obchodź, pracuj poza Studio. Własne Play krótko i zawsze zakończ.
- Odmowy Studio (brak dostępu do folderu, brak zgód) nie obchodź: poproś człowieka.
- Po wgraniu zmian zapisz plik gry. `.rbxl` jest lokalny; odtworzy go `rojo build . -o Crycket11.rbxl`.

## Zasady kodu
- **Przed commitem:** `python -B narzedzia/sprawdz.py --testy` (składnia, serwer, ekran, próba, kapsuła, zagrody, notatnik, skille, tory piłki, tap, dźwięk, świat; kilka minut, więc w tle). Jedna część: `--tylko "ekran" --bez-kompilacji`; gdy ktoś jeszcze pracuje albo gra: `--procesy 3`.
- **Wygląd:** styl MIX, zasady i limity w `Sejf/Wygląd/Styl MIX.md`. Modele kotków zostają bez zmian. Zanim wgrasz do Studio, obejrzyj zmianę w podglądzie (`narzedzia/podglad/podglad_{strefy,placu,modeli,gry,ekranu,kapsuly,notatnik}.py`).
- Liczby gry tylko w `zrodla/wspolne/Katalog.luau`. Duże liczby na ekranie zawsze ze skrótem K, M, B (`Liczby.skrot`).
- Nowa siatka tylko przez `L.siatka()`: u gracza działa naraz najwyżej 8 edytowalnych siatek, a w Edit tego limitu nie widać.
- Serwer rozstrzyga, klient rysuje. Telefon najpierw: przyciski na kciuk, tekst czytelny na 667 × 375.
- W grze, plikach i grafikach nie ma słowa „Lego”, logo na wypustkach, minifigurek ani niczego skopiowanego z Minecrafta.

## Git
- Gałąź `main`, zdalne `origin`: https://github.com/przeczkowskyy/Crycket11, **publiczne** (decyzja C-27, żeby Karol mógł czerpać z workflow). Wszystko, co tam trafi, widzi każdy: przed wysłaniem sprawdź, czy nie ma sekretów ani prywatnych danych. Po każdej skończonej i sprawdzonej zmianie commit, z wymienionymi plikami (nie `git add -A`), bez `--force`. Po każdym commicie na `main` od razu `git push` (stała zgoda Pawła 28.12.2026); boczne gałęzie tylko na prośbę.
- Lokalnie zostają: `.rbxl`, `assets/raw/`, `swiat/*/podglad/`, `oryginaly/`, `narzedzia/bin/`, `robocze/`.
- Historia sprzed 25.12.2026 13:20 jest przeniesiona z repo BLOCKY & CRYCKET (tylko ścieżki tej gry, inne numery commitów).

## Prawo do sprzeciwu
Celem jest gra, która zarabia i ma szansę na viral. Przy większej decyzji użyj skilla `krytyczne-myslenie`: jeśli uważasz polecenie za błąd, powiedz to na początku (dlaczego, co lepsze, koszt obu). Drogiej i trudnej do cofnięcia pracy, którą uważasz za błąd, nie zaczynaj bez wyraźnego „mimo to rób”.
