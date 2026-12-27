# Odcinek 3: „Just a two” (ただの2)

Paweł, 27.12.2026: „zróbmy 3 filmik, tylko żeby nie był taka aż migawka, tylko rzeczywiście z sensem, **dialogami między bohaterami** i jakaś **zakreślona fabuła**”. Odcinek 2 miał 37 ujęć w 40 sekund. Ten ma mało miejsc, dłuższe ujęcia i jest rozmową. Efekty są tylko tam, gdzie historia na nie zapracowała: waga w finale.

Czas co do klatki liczy się sam z długości głosów: `ODC=3 PYTHONUTF8=1 python -B swiat/film_anime/odc3/scenariusz.py [scena]`. Tu jest fabuła i reżyseria.

## O czym to jest
Żeby wejść na turniej Animal Cup, trzeba mieć siłę **100**. Mały pingwin ma **2**. Bez niego reszta drużyny może wejść. Dawny kapitan kusi kotka, żeby wrócił do mistrzów i „zostawił dwójkę”, a kotek nic nie odpowiada. Mały po cichu odchodzi, żeby inni mogli zagrać. Oni w tym samym czasie postanawiają, że bez niego nie wchodzą.

Kotek znajduje go na pagórku i opowiada, kim był: numerem 11, który wygrał wszystko, tylko że sam. Mały zauważa, że 11 to dwie jedynki obok siebie. „**One is a player. Two is a team.**” Wracają w ostatniej chwili, stają na wadze wszyscy razem i wtedy z wyświetlacza spada śnieg: obok „2” cały czas był zasłonięty znak **×**. To nigdy nie była dwójka. To było „razy dwa”.

**Co ma zostać w głowie:** nie ma ludzi „tylko od czegoś”; jest ktoś, przy kim wszyscy robią się dwa razy lepsi.

**Podłożone od pierwszego ujęcia (dla tych, co obejrzą drugi raz):** czapa śniegu na lewym polu wyświetlacza, a pod nią ledwie widoczna poświata; tabliczka mówi tylko „MIN. POWER 100” i nic o tym, że w pojedynkę.

**Dwie części:** cięcie między `cisza` i `pagorek` dzieli film na dwa kawałki poniżej minuty. Pierwszy kończy się słowami „Lost and found” i kotkiem, którego już nie ma.

## Kto gra
| id | Kto | W tym odcinku |
|---|---|---|
| `pisklak` | mały pingwin, wszyscy mówią na niego „Two” | szczery, ruchliwy, nigdy nie narzeka; najsmutniejszy jest wtedy, kiedy się uśmiecha |
| `kotek` | nasz kotek, kiedyś numer 11 mistrzów („Eleven”) | oszczędny: małe ruchy, długie spojrzenia; mówi mało, więc każde słowo waży. Modelu nie zmieniamy, tylko nakładki |
| `goryl` | dawny bramkarz-kolos | wielkie gesty, serce na dłoni, płacze fontannami |
| `pajeczyca` | Lady Eight | udaje, że jej nie zależy; zdradzają ją rękawice, które robią co innego niż twarz |
| `golab` | trener | zero emocji, wszystko wie |
| `mama`, `tata` | rodzice | ciepłe tło, mama ma jedno zdanie |
| `urzednik` | **nowy:** kapibara w okienku | śmiertelnie spokojny, uprzejmy; mandarynka na głowie nigdy nie spada, aż do finału. Na końcu okazuje się, że pod kamizelką jest **Cosmic Capybara**, sekretny zwierzak z naszej gry (`urzednik_kosmos`) |
| `dziewiatka` | **nowy:** Nine, kapitan mistrzów | nasz **Midnight Kitsune** na dwóch nogach: granat, złoto, dziewięć ogonów, które robią za ręce. Elegancki, nie zły; nie rozumie, po co komu ktoś słaby |

Rozmiary w studach: mały 2,2 · gołąb 3,4 · mama i urzędnik 3,6 · kotek 4,6 · tata 5,5 · Nine 6,2 · goryl i Lady Eight ok. 10. Tym razem skala jest **stała**: w rozmowie widz musi wierzyć, że stoją obok siebie.

## Miejsca
**Przełęcz** (`A.przelecz`, sześć scen): zaśnieżona przełęcz pod murem stadionu z klocków. Środek wagi to (0, 0, 0). Kamera jest prawie zawsze po stronie +Z i patrzy w −Z.
- **Waga**: okrągła platforma (promień ok. 6, wysokość 1), ugina się, gdy ktoś wchodzi. Za nią na dwóch słupach **wyświetlacz**: cztery pola z cyframi z klocków (5 × 7), na lewym polu czapa śniegu. Liczby zaczynają się od drugiego pola, bo pierwsze jest na znak.
- **Okienko urzędnika**: budka z prawej (x ≈ 9), lada, roleta, nad ladą tabliczka „MIN. POWER 100”, obok zegar słoneczny.
- **Schody i brama** w głębi (z ≈ −30 … −40): wielka krata z łapką na łańcuchach, mur, flagi. Słońce wisi za murem i świeci nam w twarz, więc wszyscy mają złotą obwódkę i długie cienie do kamery.
- **Kolejka** z lewej: kilka ogromnych zwierzaków z gry jako ciemne sylwetki ze świecącymi oczami. Droga i ślady idą w +Z.

**Pagórek** (`A.pagorek`, sceny `pagorek` i `jedenascie`): kadr ze słynnego filmiku z samotnym pingwinem i z naszego odcinka 1, tylko o zachodzie. Ogromne góry, pusto, daleko z tyłu światełko bramy.

**Pusty stadion** (`wspomnienie`): szaro, jeden reflektor, konfetti, tysiące pustych miejsc.

Światła: `zloty` (późne popołudnie, jest) → `zachod` (pomarańcz i fiolet) → `zmierzch` (granat, ostatni pasek słońca, zapalone lampy) → `swieto` (złoto z otwartej bramy). `wspomnienie`: szary błękit bez koloru, tylko numer 11 jest wyraźny. Dzień gaśnie razem z nadzieją i wraca z bramy.

## Ujęcia
### 1. `waga`: okienko
1. **Od pierwszej klatki cały żart:** nisko od przodu, na dole maleńki pingwin na ogromnej platformie, nad nim wyświetlacz, po bokach olbrzymy patrzące w dół, z prawej wychyla się urzędnik. Cyfry stają na czerwonym „2”, buczek. Mały ogląda się na wyświetlacz, odwraca się do nas, pierś do przodu, skrzydła w górę: „Yep! TWO!”. Olbrzymy wymieniają spojrzenia. Bardzo wolny najazd.
2. Okienko dokładnie na wprost, symetrycznie: urzędnik, mandarynka, stos formularzy, dzwonek, tabliczka. Rusza się tylko pyszczek i jedno powolne mrugnięcie między zdaniami. „Next, please” mówi już ponad głową małego.
3. Z góry, z okienka: mały podskakuje, żeby go było widać, i macha formularzem większym od siebie. W kadr z góry zaglądają goryl, Lady Eight, gołąb i niezręcznie machają.
4. Pieczątka w łapie idzie powoli w górę, „Rules are rules”, i spada prosto w obiektyw: czerwień na cały kadr.

### 2. `tytul3` (sama grafika)
Formularz: zdjęcie dumnego małego, NAME: TWO, POWER: 2, ukośny odcisk REJECTED. Tytuł „JUST A TWO” i 「ただの2」.

### 3. `druzyna`: „ten two mnie pokonał”
1. Zza pleców urzędnika, okienko jest ramą. Pięść w ladę: podskakuje wszystko, mandarynka robi obrót i siada z powrotem. Gęba goryla wypełnia okienko. Po „beat ME!” dociera do niego, co powiedział: źrenice maleją, powoli wycofuje się z ramy.
2. Lady Eight z profilu ogląda swoje rękawice, z dołu gołąb. „…Me too. Technically.” Gołąb skokami odwraca do niej głowę; jedna jej rękawica bez patrzenia odwraca mu dziób z powrotem.
3. Urzędnik przekłada kartkę: siedem łapek, sześć zielonych, jedna mała szara. Pazur wskazuje szarą.
4. Prosto z góry: krąg olbrzymów, w środku mały. Patrzy na jednego, drugiego, trzeciego. Nikt nic nie mówi. Uśmiech powoli schodzi.
5. Zegar słoneczny, „Decide by sunset”, roleta. Mandarynka została na parapecie; po chwili zabiera ją łapa.

### 4. `dziewiec`: propozycja
1. Od dołu po schodach, pod słońce. Trzy powolne klaśnięcia. Sylwetka rozkłada dziewięć ogonów jak promienie. Schodzi po stopniu na zdanie; twarz wychodzi z cienia na słowie „Eleven”.
2. Goryl schyla wielkie ucho do gołębia. Za nimi plecy kotka: na słowo „ace” kładą mu się uszy.
3. Profil na profil. Ogon wyjmuje złożoną koszulkę i rozwija ją jednym strzepnięciem: biała, granatowa 11. „Your spot is still open”: szczerze.
4. Z wysokości małego: Nine patrzy w dół, ogon uprzejmie przestawia małego o krok, jak walizkę. „…Leave the two.” Odchodzi, ogony przechodzą przed obiektywem jak kurtyna.
5. **Jedno długie ujęcie, najważniejsze w pierwszej połowie.** Z przodu na dole twarz małego, za nim i nad nim kotek z białą koszulką w łapach, oczy w cieniu. Mały zadziera głowę i czeka, aż kotek powie „nie”. Kotek patrzy na numer i milczy. Wiatr. Mały spuszcza wzrok i łapie skrzydełkami swój szalik.

### 5. `szalik`: umowa
1. Zza lady. W głębi, pod zachód, drużyna się kłóci: wielkie gesty, słychać tylko pomruk. Nad krawędź lady wysuwa się czub, potem dwoje oczu. Ogląda się na nich, szepcze.
2. Urzędnik patrzy na niego, na drużynę, znowu na niego. Mandarynka lekko się przechyla. „…Yes.”
3. Mały: pusto; „Oh.”; kiwa głową; i najszerszy uśmiech, oczy w łuczki. „Good!”
4. Lada z góry. Skrzydełka kładą równo złożony szalik i dwa razy go klepią.
5. Mały idzie prosto na kamerę i się uśmiecha. Za nim nikt niczego nie zauważył, tylko urzędnik wstał i podniósł łapę. Kiedy twarz wypełnia kadr, uśmiech drży i pęka; wiatr zabiera jedną łzę.

### 6. `cisza`: za późno
1. Od dołu ze środka kręgu: wszyscy pochylają się nad nami. „No two, no me!” „…Agreed. For once.” Łapy, rękawice i skrzydła lądują jedna na drugiej tuż nad obiektywem. Zostaje jedno małe puste miejsce.
2. Mama przy ziemi, między nogami olbrzymów: „Where… is he?”
3. Roleta uchylona, urzędnik nie podnosi oczu i przesuwa po ladzie złożony szalik.
4. Szalik ostro z przodu, nad nim nieruchome twarze. Pada na niego śnieg. Na końcu drży broda goryla.
5. Lada: jedna łapa zabiera szalik, druga kładzie równo złożoną białą 11. „Lost and found.” Podmuch, śnieg, kotka nie ma, mandarynka obraca się na głowie. Urzędnik uśmiecha się o jeden piksel.

### 7. `pagorek`: dwa plecy
1. Kadr z memu. Mały idzie, zwalnia, siada: „plop”.
2. Od tyłu: jedne małe plecy. Z prawej wchodzą łapy i ogon, siadają obok, o jedną łapę dalej. Patrzą na góry, nie na siebie.
3. Od przodu we dwóch. Kotek podsuwa szalik bokiem, bez patrzenia. Mały patrzy na szalik i nie bierze.
4. Zbliżenie: „I'm… just a two.”
5. Kotek z profilu pod słońce. Długo nic. Drga mu ucho. „I was number eleven.” Wolny najazd; ten sam profil otwiera następną scenę.

### 8. `wspomnienie`: jedynka
1. Ten sam profil, ale szary i w białej 11. Odjazd: puchar dwa razy większy od niego, konfetti, puste trybuny.
2. Prosto z góry: gasną światła, zostaje jeden reflektor i jeden długi cień: wygląda jak **1**.

### 9. `jedenascie`: dwa cienie
1. Skrzydełko rysuje w śniegu kreskę i obok drugą. Mały zadziera głowę, szczerze zdziwiony, że on tego nie widzi.
2. Ten sam kadr z góry co we wspomnieniu, tylko ciepły: dwie postacie i dwa długie cienie obok siebie: **11**. Kotkowi podnosi się ucho.
3. Kotek owija małego szalikiem tak samo jak w odcinku 1 (scena `kotek`), kładzie mu łapę na głowie. „One is a player.” Oddech. „Two… is a team.” Nie spieszyć się.
4. Z bliska: łzy i uśmiech naraz. „…Say it again?” Za nim kotek błyskawicznie odwraca zaczerwienioną buzię: „No.” Mały chichocze.
5. Gong. Obie głowy w bok, słońce dotyka gór. Mrugnięcie i na pagórku zostaje obłok śniegu i 11.

### 10. `brama`: nikt nie wszedł
1. Schody pod otwartą bramą: siedzą wszyscy z brodami w łapach i rękawicach. „Gates closing.” Urzędnik ociąga się i ciągnie dźwignię; cień bramy przesuwa się po drużynie, nikt nie wstaje.
2. Z daleka, długi obiektyw: kotek pędzi, mały stoi mu na głowie, szalik jak flaga.
3. Goryl zrywa się ze łzami jak fontanny, „You're LAAATE!”, i łapie bramę na barki. Pomaga osiem rękawic, mama i tata; gołąb podpiera ją jednym piórem.
4. **Jedno ujęcie:** kotek wjeżdża ślizgiem w kadr i zasypuje urzędnika śniegiem. Pokazuje tabliczkę, nie patrząc na nią: „It never says ‘alone’.” Urzędnik wychyla się, czyta własną tabliczkę, powoli mruga.

### 11. `waga2`: razy dwa
1. Od dołu: łup, kotek, 999. Stopa goryla, 1.9K. Rękawice, 8.0M. Radość.
2. Mały stoi na brzegu. Łapa kotka w kadrze. Hop. **Wszystko gaśnie. Czerwone „2”. Ten sam buczek.** Wszyscy zastygają z rękami w górze.
3. Wyświetlacz: czapa śniegu trzeszczy, zjeżdża, ląduje na głowie gołębia (mina bez zmian). Spod śniegu złote **×**, „ping”. Dwójka z czerwonej robi się złota.
4. Urzędnik: złoto w oczach, mandarynka pierwszy raz spada. Szept: „…That's not a two.” Obie łapy w ladę, krzyk: „It's TIMES TWO!”
5. Od dołu cała drużyna na wadze: 8.0M → 16.0M, światło rośnie, brama strzela w górę razem z uczepionym gorylem. Za nią stadion, trybuny, konfetti.

### 12. `zapisani`: następny
1. Ten sam formularz, zielone APPROVED na czerwonym.
2. Lady Eight ma sińce pod oczami, przekrzywioną kokardę i druty we włosach. Jedną rękawicą podaje małemu koszulkę „2”, siedmioma chowa za plecami resztę, która się wysypuje. Mały przytula się do rękawicy.
3. Od tyłu, na tle otwartej bramy: „2” i nowa, **czerwona** 11 obok siebie.
4. Nine na szczycie schodów, przez ramię: „See you in match one. …Both of you.”
5. Urzędnik przed budką zdejmuje daszek: „Um… need a defender?” Wszyscy na niego patrzą. Rozpina kamizelkę, a tam galaktyka: Cosmic Capybara. Goryl podnosi go nad głowę.
6. **Kadr z klatki 0** (ta sama kamera i światło `zloty`, znowu śnieg na wyświetlaczu): pusta waga, w kolejce trzy cienie ze znakami zapytania. Urzędnik wychyla się z boku i patrzy na widza: „Next, please.” Cyfry się kręcą. W klatce 0 stają na „2”.

## Jak grać rozmowę
- **Najpierw oczy, potem głowa, na końcu ciało**, każde o 2–3 klatki później. Zmiana myśli = mrugnięcie.
- **Kto mówi:** otwiera pyszczek z `A.usta(id, f)`, akcentuje głową słowa z `^`, ma jeden gest na zdanie, nie trzy. **Kto słucha:** patrzy na mówiącego i reaguje 4–8 klatek po najważniejszym słowie. Nikt nie stoi martwy, nikt nie kradnie ujęcia.
- Zdanie to: wdech (4–6 klatek) → kwestia → chwila po niej. **Cisza też jest kwestią:** w `narada`, `milczy`, `pustka`, `cienie` rusza się tylko wiatr, śnieg i oczy.
- Kamera w rozmowie stoi albo bardzo wolno jedzie. Bez drżenia. Wstrząsy tylko: `piesc`, `trzyma`, `waga2`.
- Postacie na dwójkach, jak dotąd. Kierunki stałe: urzędnik z prawej patrzy w lewo, drużyna odwrotnie.
- Twarze i akcja w x 60–940, y 200–1200. Pas y 1200–1420 zostaje spokojny pod napis; napis nie może zasłaniać buzi tego, kto mówi.
- Dla dzieci: smutno, ale bezpiecznie. Najwyżej 3 błyski na sekundę.

## Dźwięk
Wiatr i skrzypiący śnieg są bohaterem. Temat małego (A D E F z odcinka 1) wraca cztery razy: pizzicato w okienku, fortepian jednym palcem, gdy odchodzi, smyczki przy „Two is a team”, cała orkiestra przy ×2. Urzędnik ma swój rytm: marimba, pieczątka, dzwonek. Nine: aksamitna, śliska, trochę za ładna muzyka. W `milczy` i `pustka` muzyki nie ma. Buczek w `cyfry` i `w_maly` to dokładnie ten sam dźwięk; `RAZY` to jego rozwiązanie w dur.
