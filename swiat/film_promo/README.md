# Film zapowiadający grę

35,2 s, 30 kl./s, dwie wersje z osobnymi kamerami: pion 1080×1920 i poziom 1920×1080. Cały obraz pochodzi z kodu gry: `eksport.py` uruchamia go poza Studio i zapisuje ruch każdej części, a potem rysuje to albo zwykły program na procesorze (animatik), albo Blender 5.3 (EEVEE, karta graficzna).
Tutaj są tylko pliki tekstowe. Klatki, sceny, muzyka i gotowe filmy leżą w `robocze/film_promo/` (poza gitem). Pliki drugiej wersji mają w nazwie dwójkę: `zapowiedz2_*`, `sceny2`, `klatki2`, `miks2.wav`. Pierwsza wersja (`zapowiedz_*`, 30 s) zostaje obok.

## Nowy tytuł (liczy się tylko ostatnie ujęcie)
1. W `plan.py` zmień `TYTUL` (2–3 krótkie wiersze, wielkie litery bez polskich znaków). Litery, barwy i piłkę zamiast „O” rysuje logo gry (`narzedzia/mix/logo.py`), a wielkość dobierze się sama. `PODPIS` to dwa napisy pod tytułem.
2. `PYTHONUTF8=1 python -B swiat/film_promo/zloz.py pelny oba` (samo składanie, bez Blendera; potrzebne są klatki z `robocze/film_promo/klatki2/`).

## Całość od zera
```
PYTHONUTF8=1 python -B swiat/film_promo/eksport.py                  # sceny z gry, ok. 5 min; po zmianie w kodzie gry: eksport.py <scena …>
PYTHONUTF8=1 python -B swiat/film_promo/dzwiek.py                   # miks
PYTHONUTF8=1 python -B swiat/film_promo/szybki.py --wszystko oba    # klatki animatiku bez Blendera, ok. 30 min; pomija te, które już są
PYTHONUTF8=1 python -B swiat/film_promo/zloz.py szkic oba           # zapowiedz2_animatik_pion.mp4, zapowiedz2_animatik_poziom.mp4
PYTHONUTF8=1 python -B swiat/film_promo/render.py pelny oba --brak  # pełne klatki w Blenderze, ok. 25 min za obie wersje; przerwany zaczyna tam, gdzie skończył
PYTHONUTF8=1 python -B swiat/film_promo/zloz.py pelny oba           # ok. 3 min za wersję: zapowiedz2_<wersja>.mp4, zapowiedz2_<wersja>_podglad.mp4, okladka2.jpg, okladka2_poziom.jpg
PYTHONUTF8=1 python -B swiat/film_promo/blyski.py pion robocze/film_promo/zapowiedz2_pion.mp4   # czy gotowy film nie miga (kod 1: miga)
```
- Po zmianie kamery albo tempa sceny usuń jej folder w `szybkie2/<wersja>/` i `klatki2/<wersja>/`, bo gotowe klatki nie rysują się drugi raz. Zmiana napisów i dźwięku nie wymaga nowych klatek.
- `render.py` sam bierze, odnawia i oddaje zamek Blendera i ma priorytet poniżej normalnego. Jeden Blender bierze ok. 1,3 GB; rysowanie rusza, gdy po starcie zostaną co najmniej 2 GB, a gdy zrobi się mniej (albo dysku mniej niż 15 GB), kończy bieżącą klatkę i wychodzi z kodem 7. Kawałek sceny: `render.py szkic pion smoki:36-72 --co 6`, wybrane klatki: `render.py pelny oba lew:16 sen:8,18`, potem `plansza.py`.
- `zapowiedz2_<wersja>.mp4` (dźwięk AAC) jest do wrzucenia, `…_podglad.mp4` (ten sam obraz) i animatik mają dźwięk MP3 i są do oglądania: podgląd w VS Code nie odtwarza AAC.
- Kopia do wysłania w rozmowie (limit 30 MB): `ffmpeg -i zapowiedz2_pion_podglad.mp4 -c:v libx264 -preset fast -b:v 6000k -maxrate 8500k -bufsize 12000k -pix_fmt yuv420p -c:a copy -movflags +faststart zapowiedz2_pion_telefon.mp4` (ok. 26 MB).

## Co gdzie
| Plik | Co w nim jest |
|---|---|
| `plan.py` | tytuł, kolejność i długość scen, tempo (klatka → chwila sceny z gry), kamery, drgania, przygaszanie |
| `kamera.py` | płynny ruch między kluczami kamery; kamera z gry (`gra(...)`) z poprawkami na szerokość, odległość i bok |
| `sceny/*.luau.txt` | szablony scen, które nie są strzałami: bieg, notatnik, kapsuła, kraina, zagroda, finał (`%STREFA%` i `%KTO%` wypełnia `eksport.py`) |
| `zrzut.luau`, `eksport.py` | zapis części i ruchu z gry |
| `szybki.py` | rysowanie bez Blendera (`narzedzia/podglad/maluj.js`): animatik i próby kamer |
| `scena_blender.py`, `render.py` | światło, ostrość, rozmycie ruchu, pełne klatki |
| `litery.py` | napisy, tabliczki rzadkości i tytuł z liter i ramek gry |
| `dzwiek.py` | lista dźwięków co do klatki, synteza uderzeń i narastań, miks |
| `zloz.py` | napisy, uderzenia kadru, pasek TAP, kwoty zwierzaków (u olbrzymów na brzuchu, żeby nie leżały na pysku), tytuł i złożenie mp4 |
| `blyski.py` | film oglądają dzieci: najwyżej 3 błyski na sekundę w całym kadrze i w każdej ćwiartce; `zloz.py` sam przygasza chwile, które by to przekroczyły |
| `plansza.py` | plansza zbiorcza klatek do obejrzenia |

Szanse i liczby w napisach są z `zrodla/wspolne/Katalog.luau`; po zmianie w grze popraw je w `NAPISY` w `zloz.py`.
Muzyka: `robocze/film_promo/dzwiek/muzyka.wav`, jeden utwór z Higgsfield (26.12.2026, 4,51 kredytu), równo 150 uderzeń na minutę, więc uderzenie to 12 klatek. Cięcia stoją na uderzeniach, a sklejki muzyki w ciszy albo pod uderzeniem.
