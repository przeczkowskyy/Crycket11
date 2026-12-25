---
status: propozycja
tags: [wygląd]
---
# Styl i grafika

**Cała gra ma styl MIX: klocki, a na każdej ściance piksele** (C-08, Paweł 25.12.2026). Od 25.12.2026 tak wygląda już wszystko: świat, modele, strzały, obrony i ekran. Kotki zostają takie, jakie są, gładkie. Zasady, wzory i limity: [[Styl MIX]].

## Cztery wyglądy, z których Paweł wybrał MIX
Plac startowy stał na próbę w czterech wyglądach. W grze został jeden, MIX. Pozostałe trzy leżą ze swoimi bibliotekami w `odlozone/wspolne/` i gra ich nie wczytuje.

![[Cztery wyglądy placu.jpg]]

| Wygląd | Co to jest | Trójkąty |
|---|---|---|
| MIX | klocki, a na każdej ściance piksele | ok. 178 tys. |
| BRICKS | same klocki z wypustkami | ok. 347 tys. |
| PIXEL | sam pixel art | ok. 88 tys. |
| CANDY | dawny, gładki | ok. 237 tys. |

Plac MIX w dniu wyboru, jeszcze z dawnym ekranem i gładkim boiskiem:

![[plac_w_grze.jpg|600]]

## Arkusze MIX (Higgsfield, GPT Image 2.6, 25.12.2026)
Dziewięć arkuszy `mix1_ui` … `mix9_plansze`: opis i podglądy w [[Styl MIX]]. Z pierwszych siedmiu wycięte są obrazki ekranu ([[Ekrany]]), a modele, skille i strefy powstały na ich wzór w kodzie.

## Starsze arkusze (Higgsfield, Nano Banana 2.1)
Gra już z nich nie korzysta. Oryginały leżą lokalnie w `assets/raw/Crycket11/` (poza GitHubem). Wycięte z nich części usunięto z repo 25.12.2026; zostały w historii gita i na Roblox.

| Plik | Co na nim jest |
|---|---|
| `arkusz1`, `arkusz2` | przyciski, ikony skilli, okna (24–25.12) |
| `gra1_buty` | 12 butów: ikony w sklepie i wzory modeli |
| `gra2_bramki` | 9 bramek: ikony i wzory modeli |
| `gra3_zwierzaki` | 12 zwierzaków: ikony i wzory modeli |
| `gra4_ikony` | monety, koniczynka, siła, szybkość, notatniki, kapsuła |
| `gra5_okna` | okno sklepu, karty w pięciu kolorach, paski, sloty |
| `gra6_banery` | banery pięciu skilli |

## Zasady
- Modele z małych kostek (`modele/woksele.py`), wzór z arkusza. Z Blendera są już tylko kotki.
- Żółty wychodzi w Roblox zielonkawo, a krem szaro: palety o ton cieplejsze.
- Bez kolczastych gwiazdek i rozbłysków.
- Duże liczby z literą: 12.3K.
