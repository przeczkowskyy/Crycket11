# -*- coding: utf-8 -*-
"""Plan odcinka 4 filmu anime „One step short” (TikTok, pion 1080 × 1920, 30 kl./s): sceny, ujęcia, chwile zdarzeń i rozmowy. Jedyne miejsce z czasem: czytają to sceny, Blender, napisy i dźwięk.
Czas wynika z głosów (plan.py): PLAN mówi, co po czym następuje i jakie są oddechy, DL ile klatek trwa każda nagrana kwestia. Fabuła i ujęcia: SCENARIUSZ.md obok.
ODC=4 PYTHONUTF8=1 python -B swiat/film_anime/odc4/scenariusz.py [scena]   → tabela: sceny, ujęcia, zdarzenia i kwestie z klatkami (klatka sceny)
W scenach nie wpisuje się liczb z tej tabeli, tylko UJECIA[n], ZD.<nazwa>, GLOS.<id>.od i GLOS.<id>.do_: po zmianie długości głosu wszystko ma się samo przesunąć."""
import os, sys
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # na końcu: pliki odcinka mają pierwszeństwo przed wspólnymi
import plan as PL  # noqa: E402
KL, UD, TAKT = 30, 12, 48
ROZMIAR = (1080, 1920)

# Kwestie w kolejności. rom: czytanie, en: napis (^ przed słowem = akcent), gra: jak to zagrać
GLOSY = [
    dict(id="g01", kto="pingwin", jp="えっ…ひとり？", rom="E… hitori?", en="WAIT… / JUST ^ONE ^GUY?", gra="szczere zdziwienie, półszeptem do kotka; ta sama kwestia zamyka pętlę filmu"),
    dict(id="g02", kto="dziewiatka", jp="…数えなおせ。", rom="…Kazoenaose.", en="…COUNT ^AGAIN.", gra="aksamitnie, z uśmiechem, bez podnoszenia głosu"),
    dict(id="g03", kto="goryl", jp="きゅ、九人！？", rom="Kyu, kyūnin!?", en="N-^NINE?!", gra="liczy na palcach i mu nie starcza"),
    dict(id="g04", kto="komentator", jp="王者、たったひとりで九人だーっ！", rom="Ōja, tatta hitori de kyūnin dā!", en="THE CHAMPION IS A / ^ONE-FOX ^TEAM!", gra="szał, komentator meczu życia, na jednym oddechu"),
    dict(id="g05", kto="narrator", jp="第四話。", rom="Dai yon wa.", en=None, gra="spokojna zapowiedź, jak w odcinku 3"),
    dict(id="g06", kto="golab", jp="…自分にしか、渡さない。", rom="…Jibun ni shika, watasanai.", en="HE ONLY PASSES / TO ^HIMSELF.", gra="sucho, kątem dzioba; to jest diagnoza"),
    dict(id="g07", kto="pajeczyca", jp="おーほほほ！取りましたわ！", rom="Ō-hohoho! Torimashita wa!", en="OHOHO! ^GOT IT!", gra="triumf diwy"),
    dict(id="g08", kto="sedzia", jp="ハンド。…ハンド。…ハンド。", rom="Hando. …Hando. …Hando.", en="^HANDBALL. …^HANDBALL. / …^HANDBALL.", gra="zero emocji, zaspany nastolatek; liczy, bo musi"),
    dict(id="g09", kto="goryl", jp="おれが、決める！", rom="Ore ga, kimeru!", en="^I'LL SCORE!", gra="wielki, dumny, zapomniał, że jest bramkarzem"),
    dict(id="g10", kto="urzednik", jp="…どうぞ、お通りください。", rom="…Dōzo, o-tōri kudasai.", en="…GO RIGHT ^AHEAD.", gra="uprzejmie, jak do petenta; mówi to do piłki"),
    dict(id="g11", kto="komentator", jp="ゴール！0対1！", rom="Gōru! Zero tai ichi!", en="^GOAL! ZERO–^ONE!", gra="krzyk"),
    dict(id="g12", kto="komentator", jp="ああっ！あと一歩！", rom="Aa! Ato ippo!", en="OHH! / ^ONE ^STEP ^SHORT!", gra="jęk zawodu całego stadionu"),
    dict(id="g13", kto="dziewiatka", jp="君はいつも、あと一歩だ。", rom="Kimi wa itsumo, ato ippo da.", en="YOU'RE ALWAYS / ^ONE ^STEP ^SHORT.", gra="uprzejmie, prawie ze współczuciem; dlatego boli"),
    dict(id="g14", kto="goryl", jp="次は、おれが決める！", rom="Tsugi wa, ore ga kimeru!", en="NEXT TIME ^I'LL SCORE!", gra="uderza się w pierś"),
    dict(id="g15", kto="pajeczyca", jp="いいえ、わたくしですわ！", rom="Iie, watakushi desu wa!", en="NO, ^I WILL!", gra="wchodzi mu w słowo"),
    dict(id="g16", kto="golab", jp="「おれ」が、八人。…チームじゃない。", rom="„Ore” ga, hachinin. …Chīmu ja nai.", en="EIGHT ^‘ME’S. / …NO ^‘WE.’", gra="cicho i płasko; w szatni robi się cisza"),
    dict(id="g17", kto="urzednik", jp="一歩。…一歩。…また、一歩。", rom="Ippo. …Ippo. …Mata, ippo.", en="ONE STEP. …ONE STEP. / …ONE STEP ^AGAIN.", gra="mierzy i notuje; za trzecim razem coś w nim drga"),
    dict(id="g18", kto="urzednik", jp="…いちども、外していません。", rom="…Ichido mo, hazushite imasen.", en="…HE HAS ^NEVER ^MISSED.", gra="szept kogoś, kto całe życie mierzy i pierwszy raz widzi ideał"),
    dict(id="g19", kto="pingwin", jp="じゃあ…一歩手前まで、つれてって！", rom="Jā… ippo temae made, tsuretette!", en="THEN… GET ME / ^ONE ^STEP FROM THE ^GOAL!", gra="myśl rodzi się w połowie zdania; na końcu cały się świeci"),
    dict(id="g20", kto="kotek", jp="…全員で、運ぶぞ。", rom="…Zen'in de, hakobu zo.", en="…WE ^CARRY HIM. / ^ALL OF US.", gra="cicho, pewnie; pierwszy raz mówi „wszyscy”"),
    dict(id="g21", kto="pingwin", jp="…ゆきだ！", rom="…Yuki da!", en="…IT'S ^SNOWING!", gra="zachwyt; dla pingwina to najlepsza wiadomość świata"),
    dict(id="g22", kto="komentator", jp="後半戦！ピッチは、まっしろ！", rom="Kōhansen! Picchi wa, masshiro!", en="SECOND HALF! / THE PITCH IS ^WHITE!", gra="z nową energią"),
    dict(id="g23", kto="dziewiatka", jp="ひとりで来い。…昔のように。", rom="Hitori de koi. …Mukashi no yō ni.", en="COME ^ALONE, ELEVEN. / …LIKE ^BEFORE.", gra="zaproszenie, tęskni za tym"),
    dict(id="g46", kto="dziewiatka", jp="閉じろ。…九尾の門。", rom="Tojiro. …Kyūbi no mon.", en="SHUT. …^NINE-TAIL ^GATE.", gra="spokojnie, prawie leniwie: nikt nigdy przez to nie strzelił"),
    dict(id="g24", kto="komentator", jp="同点だーっ！！", rom="Dōten dā!", en="^ONE–^ONE!!", gra="zdziera gardło"),
    dict(id="g25", kto="dziewiatka", jp="そうだ。それが、君だ。", rom="Sō da. Sore ga, kimi da.", en="THERE. ^THAT'S YOU.", gra="szczęśliwy, choć właśnie stracił gola"),
    dict(id="g26", kto="kotek", jp="1対1じゃ…終わらない。", rom="Ichi tai ichi ja… owaranai.", en="ONE ON ONE… / ^NEVER ^ENDS.", gra="patrzy na tablicę 1:1 i coś rozumie"),
    dict(id="g27", kto="goryl", jp="今度は…動かねえ！", rom="Kondo wa… ugokanē!", en="THIS TIME… / I'M ^NOT ^MOVING!", gra="przez zęby, z całej siły"),
    dict(id="g28", kto="komentator", jp="残り、10秒！", rom="Nokori, jūbyō!", en="^TEN ^SECONDS!", gra="panika"),
    dict(id="g29", kto="urzednik", jp="失礼します。…失礼します。", rom="Shitsurei shimasu. …Shitsurei shimasu.", en="^EXCUSE ME. / …^EXCUSE ME.", gra="idzie jak przez kolejkę na poczcie; wszyscy się od niego odbijają"),
    dict(id="g30", kto="pajeczyca", jp="ボールには、触ってませんわ！", rom="Bōru ni wa, sawattemasen wa!", en="I'M ^NOT TOUCHING / THE ^BALL!", gra="triumfalnie, prosto do sędziego"),
    dict(id="g31", kto="golab", jp="九引く八は…一。", rom="Kyū hiku hachi wa… ichi.", en="^NINE MINUS ^EIGHT… / IS ^ONE.", gra="jak nauczyciel; po pauzie prawie się uśmiecha"),
    dict(id="g32", kto="dziewiatka", jp="撃て。…君は、いつも撃つ。", rom="Ute. …Kimi wa, itsumo utsu.", en="SHOOT. / …YOU ^ALWAYS SHOOT.", gra="spokojnie, zna go najlepiej na świecie"),
    dict(id="g33", kto="kotek", jp="…ひとりの時はな。", rom="…Hitori no toki wa na.", en="…WHEN I WAS ^ALONE.", gra="z uśmiechem w głosie"),
    dict(id="g34", kto="kotek", jp="あと、一歩だ。", rom="Ato, ippo da.", en="^ONE ^STEP.", gra="cicho, ciepło; to samo „ato ippo”, które wcześniej było porażką"),
    dict(id="g35", kto="urzednik", jp="…ぴったり、一歩。", rom="…Pittari, ippo.", en="…^EXACTLY ONE STEP.", gra="szeptem, z miarką w łapie"),
    dict(id="g36", kto="sedzia", jp="…ゴール。", rom="…Gōru.", en="…^GOAL.", gra="równie obojętnie jak „handball”"),
    dict(id="g37", kto="komentator", jp="2対1！！2対1だーっ！！", rom="Ni tai ichi! Ni tai ichi dā!", en="^TWO–^ONE!! / ^TWO–^ONE!!", gra="płacze i krzyczy"),
    dict(id="g38", kto="dziewiatka", jp="…なぜ、渡した。", rom="…Naze, watashita.", en="…WHY DID YOU ^PASS?", gra="pierwszy raz bez aksamitu, po prostu pyta"),
    dict(id="g39", kto="kotek", jp="ふたりのほうが、楽しい。", rom="Futari no hō ga, tanoshii.", en="IT'S MORE ^FUN… / WITH ^TWO.", gra="zwyczajnie"),
    dict(id="g40", kto="pingwin", jp="席、あいてるよ！", rom="Seki, aiteru yo!", en="YOUR SPOT IS ^STILL ^OPEN!", gra="radośnie; dokładnie zdanie Dziewiątki z odcinka 3"),
    dict(id="g41", kto="dziewiatka", jp="…置いて、いかないのか。", rom="…Oite, ikanai no ka.", en="…YOU'RE NOT / ^LEAVING ME?", gra="maleńkim głosem"),
    dict(id="g42", kto="pingwin", jp="だれも、おいてかないよ。", rom="Dare mo, oitekanai yo.", en="WE DON'T LEAVE ^ANYONE.", gra="jakby to było oczywiste"),
    dict(id="g43", kto="dziewiatka", jp="…尻尾が、勝手に。", rom="…Shippo ga, katte ni.", en="…THE ^TAIL DID IT.", gra="odwraca wzrok, ratuje resztki godności"),
    dict(id="g44", kto="pajeczyca", jp="まあ、素直じゃないこと。", rom="Mā, sunao ja nai koto.", en="SOMEONE'S IN ^DENIAL.", gra="akurat ona to mówi"),
    dict(id="g45", kto="komentator", jp="次の相手は…えっ、太陽が！？", rom="Tsugi no aite wa… e, taiyō ga!?", en="NEXT OPPONENT… / WHERE'S THE ^SUN?!", gra="zaczyna pewnie, kończy piskiem"),
]
KTO = dict(narrator="niski, spokojny (jak w odcinkach 1–3)", pingwin="maleńki, piskliwy, szczery", kotek="młody, chłodny, oszczędny w słowach", goryl="bardzo niski, chrapliwy, serce na dłoni", golab="suchy, krótki", pajeczyca="wyniosła dama, tsundere",
           urzednik="kapibara: miękki, płaski, niespieszny, bardzo uprzejmy", dziewiatka="aksamitny, elegancki, trochę senny", komentator="NOWY: kaczor w słuchawkach, komentator, który przeżywa każdy mecz jak ostatni; wysoki, szybki, zdarty", sedzia="NOWY: szary kot z trybun (odcinki 1 i 2), sędzia; zaspany nastolatek, zero emocji")

# Ile klatek trwa kwestia: prawdziwe długości nagrań wpisuje się po glosy.py; bez wpisu liczy się szacunek z liczby sylab
NAGRANE = dict(g01=32, g02=30, g03=33, g04=68, g05=23, g06=50, g07=61, g08=69, g09=38, g10=51, g11=48, g12=39, g13=52, g14=41, g15=37, g16=68, g17=78, g18=60, g19=74, g20=41, g21=31, g22=58, g23=60, g46=55, g24=40, g25=48, g26=64, g27=48, g28=35, g29=60, g30=50, g31=59, g32=55, g33=46, g34=41, g35=42, g36=11, g37=64, g38=30, g39=51, g40=36, g41=47, g42=47, g43=41, g44=50, g45=67)  # zmierzone na nagraniach (glosy.py dlugosci)
DL = {g["id"]: NAGRANE.get(g["id"]) or PL.szacuj(g["rom"]) for g in GLOSY}

PLAN = """
== otwarcie poludnie
| KADR 0 (i ostatni): od tyłu nasza ósemka w czerwonych koszulkach, przed nimi ogromna pusta połowa boiska i na niej jeden lis
6
g01
6
| Dziewiątka od dołu, słońce za nim, ogony złożone jak wachlarz
4
g02
2
! kopie  ogony rozkładają się i zza niego wychodzi ośmiu takich samych, na zmianę z lewej i z prawej, co 3 klatki
42
| Nasi z przodu: goryl liczy na palcach rękawic, Lady Eight podaje mu swoje, bo mu brakuje
g03
6
| Budka komentatora: kaczor w słuchawkach krzyczy w mikrofon, pióra lecą
g04
4
| Sędzia, szary kot: oczy w połowie zamknięte, gwizdek
! gwizdek  gwizdek na początek meczu
26
== tytul4 -
| Plansza: tablica wyników 0 : 0 i tytuł odcinka
! TYTUL  plansza odcinka: cyfry na tablicy przeskakują
6
g05
10
== mecz1 poludnie
| Lisy podają piłkę dookoła naszych: tok, tok, tok; wszystkie głowy chodzą jak na tenisie; z przodu gołąb z tablicą taktyczną
! podania  pierwsze podanie, następne co 9 klatek (sześć)
26
g06
12
| Lady Eight spada w kadr i łapie piłkę wszystkimi ośmioma rękawicami
! lapie  osiem rękawic zamyka się na piłce
2
g07
4
| Sędzia z kartką; za nim Lady Eight opuszcza rękawice, po jednej na każde „handball”
! reka  gwizdek i pierwsza kartka
4
g08
8
| Goryl pędzi prosto przez kamerę na drugą bramkę; za nim, daleko, jego bramka stoi pusta, a piłkę ma lis
4
g09
8
| Nasza bramka na wprost, symetrycznie: pusta; obok słupka urzędnik; piłka toczy się powoli
! strzal1  piłka wtacza się w kadr
8
g10
4
! GOL1  piłka w siatce, 0:1, buczek
4
g11
6
| Szansa: z boku, przy samej trawie: mały, piłka, pusta bramka pięć kroków dalej i nikogo dookoła
14
! bieg  rozbieg krótkich nóg
12
! POF  „pof”: piłka toczy się dokładnie jeden krok i staje
26
g12
4
| Z wysokości małego: biała łapa stawia stopę na piłce, a nad nią schyla się uprzejma twarz
8
g13
6
! koniec1  gwizdek na przerwę; lis odchodzi z piłką, mały patrzy na miejsce, w którym stanęła, i przykłada do niego stopę
30
== szatnia szatnia
| Szatnia na wprost: ławka, na niej wszyscy ściśnięci według wzrostu, za nimi szafki 1–11; trzy puste: 3, 7 i 9; kapie woda
18
g14
-8
g15
4
| Gołąb z profilu zamyka notatnik; za nim dwoje kłócących się zastyga
4
g16
16
! pof1  w ciszy, z kąta: „pof”
12
| Kąt szatni, podłoga w płytki, jedna płytka to jeden krok: mały kopie, piłka toczy się płytkę i staje na kresce; obok klęczy urzędnik z miarką
! pof2  następne kopnięcie; dalsze w pauzach kwestii g17
14
g17
10
| Zbliżenie: urzędnik, miarka przed oczami, źrenice powoli rosną
4
g18
18
| Z góry, zza wielkich głów: wszyscy pochylają się nad małym; mały patrzy na nich, potem na swoją stopę
12
g19
14
| Kotek wstaje z ławki
6
g20
2
! dlonie4  wszystkie łapy na środek i na sam wierzch małe skrzydełko: miejsce, które w odcinku 3 było puste
26
| Drzwi: białe światło, do środka wpada pierwszy płatek; mały biegnie na próg
! drzwi  drzwi się otwierają
18
g21
! doslizgu  mama i tata za jego plecami patrzą na siebie i bez słowa kładą się na brzuchach
26
== snieg sniezny
| Biały stadion z góry, wielkie płatki, zapalone lampy; nasza ósemka wychodzi rzędem z tunelu
! polowa2  gwizdek na drugą połowę
6
g22
4
| Kotek z piłką w kręgu dziewięciu lisów; naprzeciw prawdziwy Dziewiątka
4
g23
8
| Pojedynek: SUPERNOVA LION kontra NINE-TAIL GATE. W środku ujęcia są cięcia przy BRAMA i STARCIE
! strzalK  kopnięcie: jedna klatka błysku i huk, najgłośniejszy w filmie; piłka zapala się na stopie
5
! LEW  z piłki wstaje lew i ryczy
31
! BRAMA  cięcie na bramkę: Dziewiątka unosi łapę, kopie wskakują na siebie, wszystkie ogony rozkładają się w jedną tarczę na całą bramkę
2
g46
6
! STARCIE  cięcie z boku: pysk lwa wbija się w tarczę, iskry, pięty Dziewiątki jadą po śniegu
32
! PEKA  tarcza pęka od środka, cisza na trzy klatki
8
! GOL2  lisy lecą jak kręgle, siatka, 1:1
6
g24
8
| Twarzą w twarz, między nimi w głębi tablica 1 : 1; z ogonów znowu wychodzą kopie
6
g25
8
| Kotek patrzy na tablicę
8
g26
! macha  daleko z boku mały podskakuje i macha do niego oboma skrzydłami
16
== niesiemy sniezny
| Nasza bramka: strzał Dziewiątki jak pocisk; tym razem goryl w niej stoi
! strzal2  strzał
8
! trzyma4  łapie oburącz i jedzie w tył aż na linię; stoi
6
g27
2
! rzut  wyrzut przez całe boisko, prosto w obiektyw
10
| Budka komentatora: kaczor trzyma się mikrofonu
g28
4
| Jedno długie ujęcie przy śniegu: tata, mały i mama jadą na brzuchach z piłką między sobą; przed nimi idzie urzędnik i lisy się od niego odbijają
! slizg  rusza rodzinny ślizg
16
g29
10
| Ośmiu lisów skacze na małego ze wszystkich stron; każdego łapie za kark jedna rękawica
! osiem  osiem rękawic, osiem lisów: stop-klatka
10
g30
6
| Gołąb pisze na tablicy taktycznej: 9 − 8 =
! rachunek  kreda stawia znak „=”
g31
4
| Śnieg się rozstępuje: na drodze do bramki stoi już tylko jeden
! jeden  jeden lis, jeden długi cień
22
== podanie sniezny
| Z boku, szeroko: kotek z piłką, naprzeciw Dziewiątka, płatki wiszą w powietrzu
10
g32
6
| Zamach kotka z bliska; Dziewiątka skacze i rozkłada dziewięć ogonów jak mur
! zamach  noga idzie w tył
10
g33
! PODAJE  piętą, bez patrzenia: piłka idzie w bok, pod ogonami
12
| Dziewiątka w powietrzu odwraca głowę za piłką
! widzi  źrenice maleją: tam stoi mały
14
| Przy śniegu: piłka staje jeden krok przed linią; mały wjeżdża na brzuchu, wstaje, otrzepuje się; nad nim wielka pusta bramka
! staje4  piłka stoi, mały też
20
g34
8
| Ten sam kadr co w pierwszej połowie: z boku, przy ziemi
! POF2  „pof”: piłka toczy się jeden krok, coraz wolniej, i staje
36
| Nikt nie oddycha: rząd twarzy, na końcu lisy w rękawicach
! cisza4  cisza na całym stadionie
22
| Z góry na linię: urzędnik leży w śniegu z miarką, nad nim pochyla się sędzia
! mierzy  miarka dotyka linii
14
g35
8
g36
10
! GOL3  tablica: 2:1, dwójka z czerwonej robi się złota
4
| Cały stadion: mały leci w górę nad drużyną
g37
22
== wolne po_meczu
| Pusty środek boiska, śnieg przestaje padać: siedzi jeden lis, kopie rozwiewają się po kolei; za nim ławka z jedenastoma białymi koszulkami, których nikt nie założył
! znikaja  pierwsza kopia znika, następne co 5 klatek
44
g38
8
g39
12
| Przy śniegu: małe łapki ciągną wielką czerwoną koszulkę; staje, podnosi ją nad głowę: 9
! koszulka9  koszulka z numerem 9 na cały kadr
12
g40
12
| Zbliżenie: Dziewiątka
6
g41
10
| Mały kręci głową i się uśmiecha
g42
8
| Jeden z ogonów już trzyma koszulkę; Dziewiątka patrzy na ogon
! ogon9  ogon zabiera koszulkę
12
g43
6
g44
10
== cien4 po_meczu
| Zdjęcie drużyny: dziewięcioro w czerwonym, dwa puste miejsca z cieniami i znakami zapytania
! zdjecie4  błysk aparatu, napis „WHO GETS 3 AND 7?”
56
| Niebo nad stadionem: na słońce nachodzi czarne koło
! gasnie  robi się ciemno
4
g45
8
| KADR 0 jeszcze raz: ta sama ósemka od tyłu, tylko ciemno, a naprzeciw stoi ktoś ogromny
! oko  otwierają się dwoje złotych oczu
34
"""
SCENY, ZDARZENIA, N = PL.policz(PLAN, DL, GLOSY)
KOLEJ = list(SCENY)
ZD = {n: f for f, n, _ in ZDARZENIA}
_g = {g["id"]: g for g in GLOSY}
POLOWA = SCENY["snieg"]["od"]  # część 1 kończy się w szatni słowami „It's snowing!”, część 2 to druga połowa
KROK = 2.0  # „jeden krok” w studach: tyle toczy się piłka po kopnięciu małego, tyle ma płytka w szatni i tyle brakuje do linii na końcu
TABLICA = [(0, "0:0"), (ZD["GOL1"], "0:1"), (ZD["GOL2"], "1:1"), (ZD["GOL3"], "2:1")]  # nasi zawsze z lewej
NUMERY = dict(goryl=1, pisklak=2, golab=4, urzednik=5, mama=6, pajeczyca=8, tata=10, kotek=11)  # wolne: 3, 7 i 9; dziewiątkę dostaje Dziewiątka
WOLNE = (3, 7)
WARSTWY, STOI = {}, [(SCENY["tytul4"]["od"], SCENY["tytul4"]["do"])]
ZASTEPCY = dict(komentator="kaczka")
CISZA = [(ZD["cisza4"] + 4, ZD["cisza4"] + 20, "nikt nie oddycha"), (ZD["jeden"] + 8, ZD["jeden"] + 20, "zostaje jeden")]
OKLADKA = dict(numer="EPISODE 4", wiersze=["ONE STEP", "SHORT"], jp="あと一歩")


def gdzie(f):  # klatka filmu → (scena, klatka sceny)
    for k, s in SCENY.items():
        if s["od"] <= f < s["do"]:
            return k, f - s["od"]
    return KOLEJ[-1], SCENY[KOLEJ[-1]]["n"] - 1


if __name__ == "__main__":
    import sys
    PL.tabela(sys.modules["__main__"], sys.argv[1:])
