# Film zapowiadający grę

30 s, 30 kl./s, dwie wersje z osobnymi kamerami: pion 1080×1920 i poziom 1920×1080. Cały obraz pochodzi z kodu gry: `eksport.py` uruchamia go poza Studio i zapisuje ruch każdej części, a Blender 5.3 (EEVEE, karta graficzna) to oświetla i rysuje.
Tutaj są tylko pliki tekstowe. Klatki, sceny, muzyka i gotowe filmy leżą w `robocze/film_promo/` (poza gitem).

## Nowy tytuł (liczy się tylko ostatnie ujęcie)
1. W `plan.py` zmień `TYTUL` (2–3 krótkie wiersze, wielkie litery bez polskich znaków). Wielkość dobierze się sama.
2. ```
   PYTHONUTF8=1 python -B swiat/film_promo/render.py pelny oba final:18-120
   PYTHONUTF8=1 python -B swiat/film_promo/zloz.py pelny oba
   ```
Potrzebne są do tego klatki reszty filmu w `robocze/film_promo/klatki/`. `PODPIS` (COMING SOON ON ROBLOX) zmienia się tak samo.

## Całość od zera
```
PYTHONUTF8=1 python -B swiat/film_promo/eksport.py                  # sceny z gry, ok. 2 min
PYTHONUTF8=1 python -B swiat/film_promo/dzwiek.py                   # miks
PYTHONUTF8=1 python -B swiat/film_promo/render.py szkic oba         # tani animatik
PYTHONUTF8=1 python -B swiat/film_promo/zloz.py szkic oba           # animatik_pion.mp4, animatik_poziom.mp4
PYTHONUTF8=1 python -B swiat/film_promo/render.py pelny oba --brak  # pełne klatki; przerwany zaczyna tam, gdzie skończył
PYTHONUTF8=1 python -B swiat/film_promo/zloz.py pelny oba           # zapowiedz_pion.mp4, zapowiedz_poziom.mp4, okladka.jpg
```
`render.py` sam bierze, odnawia i oddaje zamek Blendera. Jedna scena albo jej kawałek: `render.py szkic pion mecha:48-96 --co 6`, a potem `plansza.py`.

## Co gdzie
| Plik | Co w nim jest |
|---|---|
| `plan.py` | tytuł, kolejność i długość scen, tempo (klatka → chwila sceny z gry), kamery, drgania |
| `kamera.py` | płynny ruch między kluczami kamery |
| `sceny/*.luau.txt` | szablony scen, które nie są strzałami: bieg, kapsuła, kraina, zagroda, finał (`%STREFA%` i `%KTO%` wypełnia `eksport.py`) |
| `zrzut.luau`, `eksport.py` | zapis części i ruchu z gry |
| `scena_blender.py`, `render.py` | światło, ostrość, rozmycie ruchu, rysowanie |
| `dodatki.py`, `pismo.py` | tytuł z klocków 3D i litery (Silkscreen, SIL OFL 1.1) |
| `dzwiek.py` | lista dźwięków co do klatki i miks |
| `zloz.py` | napisy na obrazie i złożenie mp4 |
| `plansza.py` | plansza zbiorcza klatek do obejrzenia |

Muzyka: `robocze/film_promo/dzwiek/muzyka.wav`, jeden utwór z Higgsfield (26.12.2026, 4,51 kredytu), równo 150 uderzeń na minutę, więc uderzenie to 12 klatek. Cięcia stoją na uderzeniach.
