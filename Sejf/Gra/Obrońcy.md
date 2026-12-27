---
status: polecenie
tags: [gra]
---
# Obrońcy

Koci obrońcy sprawiają, że szybkość z butów ma sens.

- Gonią gracza z piłką. Lekki kontakt **wybija** piłkę na bok, trzeba ją dogonić.
- Gdy obrońca **przejmie** piłkę, wykopuje ją na początek strefy. Szczęście wraca do ×1.
- Gracz ma ich omijać, a strzelić może w każdej chwili.
- **Ruletka** ([[Polecenie Pawła – większe pety, ruletka, tajny strzał 26.12.2026]]): kotek kładzie łapę na piłce i obraca się z nią, a obrońca przejeżdża obok. Q na komputerze, RB na padzie, przycisk SPIN na telefonie.
  - `propozycja`: obrót 0,55 s, odnowienie 3 s, po udanym uniku 2,2 s. Najlepiej 0,2–0,4 s po wykrzykniku; równo z nim jest za wcześnie. Udany unik daje „ROULETTE!”, złote kostki i trochę szczęścia. Liczby: `K.RULETKA`.
- Otwarte okno (plecak) zatrzymuje obrońców, bo kotek wtedy stoi. Oddychają i mrugają, tylko nie ruszają się z miejsca.

`propozycja`: obrońca zapowiada wślizg: przysiada, nad głową wyskakuje mu wykrzyknik z klocków, a czerwone płytki na murawie pokazują, którędy pojedzie. Po nieudanym leży chwilę ogłuszony, a nad głową krążą mu kostki. Im dalsza strefa, tym jest ich więcej i są szybsi.

- Po wejściu na boisko i po powrocie ze strzału albo z kapsuły obrońcy przez chwilę nie atakują (1,5 i 2,5 s), żeby nikt nie stracił piłki, ciesząc się nagrodą.

## Nikt nie zamarza ([[Polecenie Pawła – obrońcy zamarzają 27.12.2026]])
Przyczyny były trzy, wszystkie naprawione 27.12.2026 (`propozycja`):
- **Niewidzialna linia przed bramką.** Obrońcom nie było wolno wejść na ostatnie 12 studów boiska, więc gdy gracz stał tam z piłką, dochodzili do linii i stawali. Teraz biegną wszędzie, aż do płotu, także do rogów obok bramki; omijają tylko bramkarza.
- **Czekanie na strzał.** Po naciśnięciu E, zanim strzał się zbudował („GET READY...”), i przez 2,5 s po scenie nikt nie gonił i wszyscy ledwo szli. Teraz dobiegają i stają przed graczem murem, jak przy rzucie wolnym. Piłki dalej nie zabierają.
- **Bezruch.** Obrońca, który doszedł na miejsce, stawał jak słup. Teraz drobi w bok, a bez piłki u gracza wszyscy truchtają.
- W przejściu do następnej krainy, za płotem, obrońcy nie gonią, więc szczęście tam nie rośnie.
- Trudność się nie zmieniła: te same udawane gry przed i po dały te same wyniki we wszystkich 11 krainach.
- Pilnuje tego test „obrońcy” w `narzedzia/sprawdz.py` (`narzedzia/obroncy_test/stoi.py`): gracz z piłką w 31 miejscach boiska, w każdej krainie.

Sami obrońcy to gładkie kotki w zielonej opasce, takie jak przed stylem [[Styl MIX|MIX]]. W nowych krainach mają własne barwy: koralowe w granacie (Coral Cove), popielate z żarzącymi pręgami (Volcano Forge), błękitne w białym skafandrze (Cosmic Arena), granatowe husky w bieli (Aurora Glacier), neonowo różowe w granacie (Neon City), marmurowe w fiolecie ze złotem (Sky Olympus).

**W dwóch ostatnich krainach** (Haunted Hollow, Dragon Shrine) obrońcy atakują we dwóch (`propozycja`): gdy pierwszy rusza, drugi, zawsze sprzed gracza, dopiero zapowiada swój wślizg, tak samo długo jak zwykle. W Haunted Hollow tak jest co trzeci wślizg, w Dragon Shrine co drugi.

## Jak trudno (test poza Studio, 26.12.2026, większe boiska)
Gracz, który omija obrońców, bez ruletki; po jakim czasie ma pełne szczęście (gdy nie zawsze się udaje w 150 s, obok stoi, ile razy na sto):

| Kraina | bez butów | buty +54% | buty +80% | buty +110% |
|---|---|---|---|---|
| Coral Cove | 0 na 100 | 22 s | 13 s | 8 s |
| Volcano Forge | 0 na 100 | 34 s | 16 s | 10 s |
| Cosmic Arena | 0 na 100 | 46 s | 23 s | 12 s |

**Pięć ostatnich krain** (100 prób; ile biegów na sto kończy się bez ani jednej straty piłki, w butach, jakie gracz ma na wejściu):

| Kraina | omija obrońców | omija i używa ruletki | biegnie wolno, z ruletką |
|---|---|---|---|
| Aurora Glacier (+105%) | 61 | 85 | 54 |
| Neon City (+112%) | 57 | 79 | 67 |
| Sky Olympus (+114%) | 52 | 74 | 49 |
| Haunted Hollow (+116%) | 46 | 73 | – |
| Dragon Shrine (+116%) | 42 | 67 | – |

Buty są więc prawdziwą przepustką do nowych krain. Od Candy wzwyż obrońcy przyspieszyli razem z powiększeniem boisk (`propozycja`), żeby było mniej więcej tak trudno jak przedtem; ruletka wyraźnie pomaga. Powtórzenie: `python -B narzedzia/obroncy_test/uruchom.py 60 ocean`, z ruletką `--ruletka`.
