---
status: polecenie
tags: [gra]
---
# Szczęście i strzał

1. Po wejściu na boisko u góry pojawia się wskaźnik szczęścia: ×1.
2. Każdy krok z piłką go podnosi, aż do maksimum strefy. **Im szybszy kotek, tym szybciej rośnie**, więc buty przydają się podwójnie.
3. Strzał pod **E**. Można wcześniej, ale szczęście zostaje niższe.
   - **Najpierw bieg** ([[Polecenie Pawła – najpierw bieg, potem strzał 29.12.2026]]): bez nabitej jednej piątej wskaźnika strzału nie ma, na łące to ok. 2,6 s biegu bez butów. Znak na przycisku SHOOT jest do tego czasu przygaszony, a gra mówi RUN WITH THE BALL FIRST! Pilnuje tego serwer, który sam liczy, ile kotek mógł przebiec, więc stanie i klikanie E nic nie daje. Próg to `propozycja`: `K.STRZAL.minimum`.
4. W locie piłki małe koniczynki lecą z niej do dużej u góry i cyferki rosną na żywo, aż do **szczęście strefy × szczęście skilla**. Największa liczba pojawia się dokładnie wtedy, gdy piłka dolatuje do bramki.

Przykład Pawła: strefa ×3, skill ×2, razem ×6.

To szczęście decyduje, jak rzadki będzie zwierzak → [[Zwierzaki]]. O golu decyduje siła → [[Trening i siła]], a gdy brakuje jej mało, także stukanie (niżej).

Szczęście przepada, gdy obrońca wykopie piłkę → [[Obrońcy]], i przy przejściu na inny pas.

Kamerę na boisku gracz obraca sam, tak samo jak na placu.

## TAP TAP TAP!!!
Pomysł i wybór wariantu A: [[Polecenie Pawła – tapowanie w pojedynku 26.12.2026]]. Liczby to `propozycja`, siedzą w `Katalog.STRZAL.tap`.
- **Kiedy:** tylko gdy graczowi brakuje **najwyżej 25%** siły bramkarza, czyli gdy stukanie może zmienić wynik. Do 27.12.2026 było 15% i Paweł nie mógł na to trafić ([[Polecenie Pawła – bonus, karty, INDEX i TAP 27.12.2026]]).
- **Skąd gracz o tym wie, zanim strzeli:** liczba nad takim bramkarzem jest złota (zielona: wpadnie, czerwona: za słabo), a podpowiedź mówi „ALMOST! SHOOT AND TAP TO BEAT …!”. Przy pełnym szczęściu: „PRESS E, THEN TAP TAP TAP!”.
- **Co widać:** w środku siłowania scena zwalnia, między planszami wyskakuje TAP TAP TAP!!!, na dole jest pasek z łapką i zegar z 12 klocków. Każde stuknięcie podnosi liczbę ATTACK.
- **Jak stukać:** gdziekolwiek na ekranie, każdy palec liczy się osobno. Na komputerze mysz, spacja albo E, na padzie A albo X.
- **Ile:** 2,8 sekundy na 7–14 stuknięć, im więcej siły brakuje, tym więcej.
- **Zdąży:** POWER UP!, liczba gracza przebija bramkarza i obrona zamienia się w gola, z kapsułą i zwierzakiem jak zawsze.
- **Nie zdąży:** SO CLOSE! TAP FASTER! i zwykła obrona.
- **SKIP** jest wtedy schowany, żeby nikt nie pominął własnego gola.
- **Uczciwość:** szansę daje serwer, jedną na strzał. Skrypt udający stukanie zyska najwyżej te same 25%.
- **Skutek dla liczb:** kto stuka, dla tego każdy bramkarz jest do 25% słabszy ([[Ekonomia i balans]]).
- **Strzał zaraz po zmianie strzału albo krainy:** kotek czeka z kopnięciem do 6 sekund (GET READY...), aż przygotuje się także scena gola. Wcześniej TAP wtedy przepadał.
- **Do obejrzenia od ręki:** panel ADMIN, zakładka GIVE, pomarańczowy TAP w rzędzie KICK POWER ustawia siłę tuż pod bramkarzem.
