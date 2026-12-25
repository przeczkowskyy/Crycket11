---
status: propozycja
tags: [wygląd]
---
# Styl i grafika

**Cała gra ma styl MIX: klocki, a na każdej ściance piksele** (C-08, Paweł 25.12.2026). Kotki zostają takie, jakie są. Zasady, wzory i limity: [[Styl MIX]].

## Cztery wyglądy, z których Paweł wybrał MIX
Plac startowy stał na próbę w czterech wyglądach. W grze został jeden, MIX; kod pozostałych leży w `odlozone/wspolne/`.

![[Cztery wyglądy placu.jpg]]

| Wygląd | Co to jest | Trójkąty |
|---|---|---|
| MIX | klocki, a na każdej ściance piksele | ok. 178 tys. |
| BRICKS | same klocki z wypustkami | ok. 347 tys. |
| PIXEL | sam pixel art | ok. 88 tys. |
| CANDY | dotychczasowy, gładki | ok. 237 tys. |

## Arkusze MIX (Higgsfield, GPT Image 2.6, 25.12.2026)
Dziewięć arkuszy `mix1_ui` … `mix9_plansze`: opis i podglądy w [[Styl MIX]].

## Starsze arkusze (Higgsfield, Nano Banana 2.1)
Oryginały leżą lokalnie w `assets/raw/Crycket11/` (poza GitHubem), wycięte części w `assets/processed/Crycket11/`.

| Plik | Co na nim jest |
|---|---|
| `arkusz1`, `arkusz2` | przyciski, ikony skilli, okna (24–25.12) |
| `gra1_buty` | 12 butów: ikony w sklepie i wzory modeli |
| `gra2_bramki` | 9 bramek: ikony i wzory modeli |
| `gra3_zwierzaki` | 12 zwierzaków: ikony i wzory modeli |
| `gra4_ikony` | monety, koniczynka, siła, szybkość, notatniki, kapsuła |
| `gra5_okna` | okno sklepu, karty w pięciu kolorach, paski, sloty |

## Zasady
- Modele z małych kostek (`modele/woksele.py`), wzór z arkusza. Z Blendera są już tylko kotki.
- Żółty wychodzi w Roblox zielonkawo, a krem szaro: palety o ton cieplejsze.
- Bez kolczastych gwiazdek i rozbłysków.
- Duże liczby z literą: 12.3K.
