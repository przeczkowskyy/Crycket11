# Ikona i miniatury gry

Zrobione z modeli gry w Blenderze i z kodu, bez generatorów obrazów. Wyniki: `robocze/promocja/` (poza gitem).

| Plik | Co to jest |
|---|---|
| `ikona_blekit_1024.png`, `ikona_fiolet_1024.png` | ikona, kwadrat (polecana niebieska) |
| `miniatura_gra.png` | miniatura „cała gra”: kotek w butach ze sklepu, pingwin, Supernova Lion, bramkarz, 11 krain, karty strzałów z notatnikiem, kapsuła, sekretne zwierzaki, monety |
| `miniatura_lew.png` | druga miniatura: sam strzał Supernova Lion |

Od nowa: `PYTHONUTF8=1 python -B swiat/promocja/zrob.py swiaty`, potem `… zrob.py wszystko miniatura3` (albo `miniatura`, `ikona`).

- `sceny/*.luau.txt` ustawia postacie, `swiatla.py` światła, `scenariusz_promo.py` rozmiary, `skladanie.py` tło, karty, monety i napisy, `napisy.py` krój liter.
- Rysuje ten sam potok co film (`swiat/film_anime/`), więc wygląd jest wspólny.

Wymagania Roblox (sprawdzone 27.12.2026): ikona kwadratowa od 512 × 512, miniatura 1920 × 1080 poniżej 3 MB, nic ważnego przy samej dolnej krawędzi. Od dwóch miniatur Roblox sam pokazuje każdemu graczowi tę, która lepiej działa.
