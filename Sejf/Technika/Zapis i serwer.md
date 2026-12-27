---
status: propozycja
tags: [technika]
---
# Zapis i serwer

- Serwer trzyma stan gracza i liczy wszystko, co ma wartość: siłę, monety, gole, losowania. Klient tylko rysuje i prosi.
- Szczęście nabija się u klienta, a serwer przycina je do tego, co dało się wybiegać.
- Zapis w DataStore z UserId w kluczu. Prototyp otwierany z pliku nie ma DataStore, więc postęp żyje tylko do końca sesji.
- Nazwy akcji i pola stanu: [[Umowa agentów]].

- **Stare zapisy** dostają poziom przeliczony na nowy pasek; nikt nie traci poziomu (`Zapis.WERSJA = 2`).
- **Zakupy za Robux** (`serwer/Zakupy.luau`): kule i numer paragonu zapisują się razem, a Roblox słyszy „przyznane” dopiero po udanym zapisie. Ten sam paragon drugi raz niczego nie daje. Bez działającego zapisu prawdziwych zakupów nie przyjmujemy. Testy: `python -B narzedzia/balans/uruchom.py testy_zakupow`.
- **Kolejka zapisu** trzyma ściśle kolejność próśb. Wcześniej szybkie wyjście i powrót mogły nadpisać świeży zakup.

## Kiedy zapis zacznie działać
Gra jest na Roblox jako osobne miejsce od 27.12.2026 (prywatnie, [[Gra na Roblox]]), więc w prawdziwej grze zapis ma już gdzie działać. Niesprawdzone, dopóki Paweł nie włączy przełączników opisanych w tamtej notatce.
