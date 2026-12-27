# -*- coding: utf-8 -*-
"""Plan odcinka 3 filmu anime „Just a two” (TikTok, pion 1080 × 1920, 30 kl./s): sceny, ujęcia, chwile zdarzeń i rozmowy. Jedyne miejsce z czasem: czytają to sceny, Blender, napisy i dźwięk.
Ten odcinek to rozmowa, więc czas wynika z głosów: PLAN mówi, co po czym następuje i jakie są oddechy, DL ile klatek trwa każda nagrana kwestia, a reszta liczy się sama. Fabuła i ujęcia: SCENARIUSZ.md obok.
ODC=3 PYTHONUTF8=1 python -B swiat/film_anime/odc3/scenariusz.py [scena]   → tabela: sceny, ujęcia, zdarzenia i kwestie z klatkami (klatka sceny i klatka filmu)
W scenach nie wpisuje się liczb z tej tabeli, tylko UJECIA[n], ZD.<nazwa>, GLOS.<id>.od i GLOS.<id>.do_: po zmianie długości głosu wszystko ma się samo przesunąć."""
KL, UD, TAKT = 30, 12, 48
ROZMIAR = (1080, 1920)

# Kwestie w kolejności. rom: czytanie, en: napis (^ przed słowem = akcent), gra: jak to zagrać
GLOSY = [
    dict(id="g01", kto="urzednik", jp="パワー、2。", rom="Pawā, ni.", en="POWER: ^TWO.", gra="kompletnie bez emocji, jak z automatu"),
    dict(id="g02", kto="pingwin", jp="うん！2だよ！", rom="Un! Ni da yo!", en="YEP! ^TWO!", gra="dumny jak paw, najszczęśliwszy na świecie"),
    dict(id="g03", kto="urzednik", jp="100以上です。…次の方。", rom="Hyaku ijō desu. …Tsugi no kata.", en="MINIMUM IS ^100. / …NEXT, PLEASE.", gra="bez emocji; „następny” już patrząc ponad nim"),
    dict(id="g04", kto="pingwin", jp="待って！ぼくも、おなじチームなの！", rom="Matte! Boku mo, onaji chīmu na no!", en="WAIT! I'M ON THE ^TEAM ^TOO!", gra="szybko, błagalnie, ale z wiarą, że to pomyłka"),
    dict(id="g05", kto="urzednik", jp="規則ですので。", rom="Kisoku desu node.", en="^RULES ARE ^RULES.", gra="uprzejmie i nieodwołalnie"),
    dict(id="g06", kto="narrator", jp="第三話。", rom="Dai san wa.", en=None, gra="spokojna zapowiedź, ciszej niż w odcinkach 1 i 2"),
    dict(id="g07", kto="goryl", jp="おい！おれに勝ったのは、その2だぞ！", rom="Oi! Ore ni katta no wa, sono ni da zo!", en="HEY! ^THAT ^TWO / BEAT ^ME!", gra="wielkie oburzenie; na końcu dociera do niego, co powiedział"),
    dict(id="g08", kto="pajeczyca", jp="わ、わたくしにも、ね…。", rom="Wa, watakushi ni mo, ne…", en="…ME TOO. ^TECHNICALLY.", gra="odwraca wzrok, półgłosem, zawstydzona"),
    dict(id="g09", kto="urzednik", jp="彼がいなければ、皆さん入れます。", rom="Kare ga inakereba, minasan hairemasu.", en="WITHOUT ^HIM, / YOU'RE ALL ^IN.", gra="zwykła informacja, nie zdaje sobie sprawy, ile waży"),
    dict(id="g10", kto="urzednik", jp="日没までに、どうぞ。", rom="Nichibotsu made ni, dōzo.", en="DECIDE BY ^SUNSET.", gra="bez emocji"),
    dict(id="g11", kto="dziewiatka", jp="まだ、子守りか？…イレブン。", rom="Mada, komori ka? …Irebun.", en="STILL BABYSITTING? / …^ELEVEN.", gra="aksamitnie, z uśmiechem, bez podnoszenia głosu"),
    dict(id="g12", kto="golab", jp="王者の、元エースだ。", rom="Ōja no, moto ēsu da.", en="HE WAS THE ^CHAMPIONS' ACE.", gra="suchy szept do goryla, kątem dzioba"),
    dict(id="g13", kto="dziewiatka", jp="席は、空けてある。", rom="Seki wa, akete aru.", en="YOUR SPOT IS ^STILL ^OPEN.", gra="szczerze, prawie ciepło"),
    dict(id="g14", kto="dziewiatka", jp="…その2は、置いてこい。", rom="…Sono ni wa, oite koi.", en="…LEAVE THE ^TWO.", gra="chłodno, mimochodem, jak o bagażu"),
    dict(id="g15", kto="pingwin", jp="ぼくがいなかったら…みんな、入れる？", rom="Boku ga inakattara… minna, haireru?", en="IF I'M ^GONE… / DOES EVERYONE GET ^IN?", gra="cichutko, żeby nikt nie usłyszał; bardzo mu zależy na odpowiedzi"),
    dict(id="g16", kto="urzednik", jp="…はい。", rom="…Hai.", en="…YES.", gra="pierwszy raz się waha; ciepło i ze smutkiem"),
    dict(id="g17", kto="pingwin", jp="そっか。…よかった！", rom="Sokka. …Yokatta!", en="OH. / …^GOOD!", gra="najpierw maleńkie „aha”, potem najszerszy uśmiech, na jaki go stać"),
    dict(id="g18", kto="goryl", jp="あいつ抜きなら、おれも出ねえ！", rom="Aitsu nuki nara, ore mo denē!", en="NO ^TWO, NO ^ME!", gra="z głębi piersi, uderza się w klatkę"),
    dict(id="g19", kto="pajeczyca", jp="…同感だわ。", rom="…Dōkan da wa.", en="…AGREED. ^FOR ^ONCE.", gra="niechętnie, ale szczerze"),
    dict(id="g20", kto="mama", jp="あの子は…どこ？", rom="Ano ko wa… doko?", en="WHERE… IS HE?", gra="ciepło, z rosnącym niepokojem"),
    dict(id="g21", kto="urzednik", jp="…もう、行かれました。", rom="…Mō, ikaremashita.", en="…HE ALREADY ^LEFT.", gra="nie patrzy im w oczy"),
    dict(id="g22", kto="kotek", jp="落とし物だ。", rom="Otoshimono da.", en="^LOST AND ^FOUND.", gra="krótko, twardo; decyzja już zapadła"),
    dict(id="g23", kto="pingwin", jp="…大会、始まっちゃうよ。", rom="…Taikai, hajimatchau yo.", en="…YOU'LL MISS THE ^CUP.", gra="nie odwraca głowy; pociąga dziobem"),
    dict(id="g24", kto="kotek", jp="忘れ物。", rom="Wasuremono.", en="YOU FORGOT ^THIS.", gra="jakby nic się nie stało"),
    dict(id="g25", kto="pingwin", jp="ぼく…ただの2だよ。", rom="Boku… tada no ni da yo.", en="I'M… ^JUST A ^TWO.", gra="pęka mu głos, ale nie płacze"),
    dict(id="g26", kto="kotek", jp="俺は、11番だった。", rom="Ore wa, jūichi-ban datta.", en="I WAS NUMBER ^ELEVEN.", gra="po długiej chwili, patrząc na góry"),
    dict(id="g27", kto="kotek", jp="全部、勝った。", rom="Zenbu, katta.", en="I WON ^EVERYTHING.", gra="bez dumy"),
    dict(id="g28", kto="kotek", jp="…ひとりで。", rom="…Hitori de.", en="…^ALONE.", gra="prawie szeptem"),
    dict(id="g29", kto="pingwin", jp="でも、11って…1が、ふたり並んでるよ？", rom="Demo, jūichi tte… ichi ga, futari naranderu yo?", en="BUT ELEVEN IS… / ^TWO ^ONES, SIDE BY SIDE.", gra="szczerze zdziwiony, że on tego nie widzi"),
    dict(id="g30", kto="kotek", jp="1は、選手。", rom="Ichi wa, senshu.", en="^ONE IS A PLAYER.", gra="spokojnie, ciepło"),
    dict(id="g31", kto="kotek", jp="2は…チームだ。", rom="Ni wa… chīmu da.", en="^TWO… IS A ^TEAM.", gra="najważniejsze zdanie filmu: cicho, pewnie, z uśmiechem w głosie"),
    dict(id="g32", kto="pingwin", jp="…もう一回、言って？", rom="…Mō ikkai, itte?", en="…SAY IT AGAIN?", gra="przez łzy i uśmiech"),
    dict(id="g33", kto="kotek", jp="断る。", rom="Kotowaru.", en="^NO.", gra="natychmiast, zawstydzony"),
    dict(id="g34", kto="urzednik", jp="閉門です。", rom="Heimon desu.", en="GATES ^CLOSING.", gra="bez emocji, ale z ociąganiem"),
    dict(id="g35", kto="pingwin", jp="待ってーっ！", rom="Mattē!", en="^WAAAIT!", gra="z daleka, co sił w płucach"),
    dict(id="g36", kto="goryl", jp="遅いぞぉーっ！", rom="Osoi zō!", en="YOU'RE ^LAAATE!", gra="szlocha ze szczęścia i udaje, że się gniewa"),
    dict(id="g37", kto="kotek", jp="「ひとりで」とは、書いてない。", rom="„Hitori de” to wa, kaite nai.", en="IT NEVER SAYS ^“ALONE.”", gra="spokojnie, pewny siebie; to samo „hitori de” co na pagórku"),
    dict(id="g38", kto="urzednik", jp="…2じゃ、ない。", rom="…Ni ja, nai.", en="…THAT'S ^NOT A TWO.", gra="szept; pierwszy raz w życiu coś go zdziwiło"),
    dict(id="g39", kto="urzednik", jp="2倍だ！", rom="Ni-bai da!", en="IT'S ^TIMES ^TWO!", gra="krzyk! pierwszy w jego życiu"),
    dict(id="g40", kto="urzednik", jp="合格です。", rom="Gōkaku desu.", en="^APPROVED.", gra="znowu spokojny, ale z uśmiechem"),
    dict(id="g41", kto="pajeczyca", jp="べ、別に、徹夜なんてしてないわよ！", rom="Be, betsu ni, tetsuya nante shite nai wa yo!", en="I DID ^NOT STAY UP / ALL NIGHT!", gra="tsundere, coraz wyżej, niewyspana"),
    dict(id="g42", kto="dziewiatka", jp="初戦で会おう。…ふたりとも。", rom="Shosen de aō. …Futari tomo.", en="SEE YOU IN ^MATCH ^ONE. / …BOTH OF YOU.", gra="z szacunkiem; „ich dwóch” mówi po raz pierwszy poważnie"),
    dict(id="g43", kto="urzednik", jp="あの…ディフェンダー、要りませんか。", rom="Ano… difendā, irimasen ka.", en="UM… NEED A ^DEFENDER?", gra="nieśmiało, pierwszy raz prosi o coś dla siebie"),
    dict(id="g44", kto="urzednik", jp="次の方。", rom="Tsugi no kata.", en="^NEXT, PLEASE.", gra="prosto do widza, z błyskiem w oku"),
]
KTO = dict(narrator="niski, spokojny (jak w odcinkach 1 i 2)", pingwin="maleńki, piskliwy, szczery", kotek="młody, chłodny, oszczędny w słowach", goryl="bardzo niski, chrapliwy, serce na dłoni", golab="suchy, krótki",
           pajeczyca="wyniosła dama, tsundere", mama="ciepła, łagodna", urzednik="NOWY: kapibara, młody mężczyzna, głos miękki, płaski, niespieszny, bardzo uprzejmy", dziewiatka="NOWY: lis o dziewięciu ogonach, kapitan mistrzów, aksamitny, elegancki, trochę senny")

# Ile klatek trwa kwestia: prawdziwe długości wybranych nagrań (glosy.py, 27.12.2026)
DL = dict(g01=31, g02=30, g03=59, g04=58, g05=31, g06=23, g07=70, g08=44, g09=70, g10=41, g11=59, g12=39, g13=36, g14=42, g15=72, g16=18, g17=56, g18=57, g19=30, g20=45, g21=45, g22=26,
          g23=49, g24=25, g25=69, g26=56, g27=30, g28=25, g29=95, g30=43, g31=46, g32=43, g33=17, g34=26, g35=34, g36=44, g37=53, g38=38, g39=35, g40=25, g41=67, g42=61, g43=66, g44=23)

# „== scena światło” · „| ujęcie” cięcie · liczba: oddech w klatkach · „gNN”: kwestia (czas idzie dalej po niej) · „! nazwa opis”: zdarzenie w tej chwili („!+6 nazwa”: o 6 klatek później, „!-6 nazwa”: wcześniej; czas stoi)
PLAN = """
== waga zloty
| Mały na wielkiej wadze, nad nim ogromny wyświetlacz, obok kolejka olbrzymów
8
! cyfry  cyfry przestają się kręcić i stają na czerwonym „2”; buczek, mruga czerwona lampka
8
g01
3
g02
8
| Okienko urzędnika: symetrycznie, mandarynka na głowie, tabliczka MIN. POWER 100
4
g03
4
| Z góry, zza okienka: mały wymachuje formularzem, za nim stopy całej drużyny
2
g04
6
| Zbliżenie: pieczątka w łapie
2
g05
0
! pieczatka  pieczątka spada prosto w kadr
4
== tytul3 -
| Formularz ze zdjęciem i czerwonym REJECTED, tytuł odcinka
! TYTUL  plansza odcinka: odcisk pieczątki
6
g06
10
== druzyna zloty
| Zza pleców urzędnika: goryl wali pięścią w ladę i wpycha gębę w okienko
4
! piesc  pięść w ladę: budka podskakuje, mandarynka wylatuje i wraca na głowę w 16 klatek
4
g07
8
| Dwójka: Lady Eight ogląda swoje rękawice, gołąb powoli odwraca do niej głowę
g08
8
| Urzędnik przekłada stronę: siedem łapek, sześć zielonych, jedna szara
2
! strona  strona z łapkami staje w kadrze
g09
6
| Z góry: krąg olbrzymów, w środku mały patrzy po kolei na każdego; nikt nic nie mówi
! narada  wszyscy milkną i patrzą na małego
46
| Okienko: zegar słoneczny, roleta w dół
2
g10
0
! roleta  roleta spada z trzaskiem; mandarynka zostaje na parapecie, po chwili zabiera ją łapa
14
== dziewiec zloty
| Od dołu po schodach: pod słońce schodzi ktoś o dziewięciu ogonach
! klask  pierwsze powolne klaśnięcie, następne co 12 klatek (jeszcze dwa)
14
! ogony  dziewięć ogonów rozkłada się jak promienie słońca
14
g11
6
| Dwójka: gołąb szepcze do pochylonego goryla, w tle plecy kotka
2
g12
6
| Profil na profil: Dziewiątka i kotek; ogon rozwija białą koszulkę z numerem 11
6
! koszulka  koszulka 11 rozwija się w kadrze
4
g13
8
| Dziewiątka patrzy w dół: jeden ogon delikatnie odsuwa małego o krok na bok
4
! ogon  ogon odsuwa małego
4
g14
10
| Jedno długie ujęcie: z przodu na dole mały patrzy w górę na kotka, który stoi za nim z koszulką w łapach i oczami w cieniu
26
! milczy  kotek nie odpowiada; muzyka znika, zostaje wiatr
48
! spuszcza  mały spuszcza oczy i łapie skrzydełkami za swój szalik
24
== szalik zachod
| Zachód; w głębi drużyna kłóci się i macha rękami. Nad ladę wysuwa się czubek i dwoje oczu
14
! oczka  oczy małego pojawiają się nad ladą
8
g15
8
| Urzędnik patrzy na niego, na drużynę i znowu na niego
14
g16
10
| Mały: sekunda pustki i najszerszy uśmiech
6
g17
8
| Lada z góry: skrzydełka kładą złożony szalik i klepią go dwa razy
! sciaga  złożony szalik ląduje na ladzie; klepnięcia w 14. i 20. klatce ujęcia
30
| Mały idzie prosto na kamerę, za nim kłócąca się drużyna i urzędnik, który wstał; przy samej kamerze uśmiech się łamie
! odchodzi  pierwszy krok
40
! lza  uśmiech pęka, wiatr zabiera jedną łzę
22
== cisza zachod
| Drużyna w kręgu: goryl uderza się w pierś, dama kiwa głową, wszystkie łapy na środek
4
g18
4
g19
0
! dlonie  łapy, rękawice i skrzydła lądują na sobie: jedno miejsce zostaje puste
24
| Mama rozgląda się przy ziemi
g20
6
| Urzędnik przesuwa po ladzie złożony szalik
4
! przesuwa  szalik wjeżdża w kadr
6
g21
4
| Szalik na ladzie, pada na niego śnieg; ponad nim twarze całej drużyny
! pustka  cisza: nikt się nie rusza
34
| Łapa kotka zabiera szalik, druga kładzie na jego miejscu białą koszulkę 11
4
! oddaje  koszulka ląduje na ladzie
6
g22
4
! rusza  kotka już nie ma: podmuch, śnieg, mandarynka obraca się na głowie
32
== pagorek zachod
| Kadr jak w memie: ogromne góry, zachód, maleńki pingwin bez szalika idzie i siada
40
! siada_maly  siada w śniegu
12
| Od tyłu: mały na szczycie pagórka; siada obok niego kotek
24
! siada_kotek  kotek siada, śnieg się ugina
10
g23
8
| Od przodu, we dwóch: kotek podsuwa szalik, nie patrząc na małego
4
! podaje  szalik przed małym
g24
12
| Zbliżenie: mały
4
g25
14
| Profil kotka pod słońce
12
g26
6
== wspomnienie wspomnienie
| Pusty, szary stadion: kotek w białej 11 z wielkim pucharem, pada konfetti
! puchar  konfetti i puchar
6
g27
10
| Z góry: zapalony jest jeden reflektor; nikogo obok
! pusto  reszta świateł gaśnie
4
g28
16
== jedenascie zachod
| Skrzydełko rysuje w śniegu dwie kreski
8
! rysuje  pierwsza kreska; druga 14 klatek później
16
g29
8
| Od tyłu i z góry: dwa długie cienie obok siebie układają się w 11
! cienie  kotek patrzy na cienie
50
| Kotek owija małego szalikiem
4
! owija  szalik wraca na szyję (jak w odcinku 1)
12
g30
8
g31
18
| Zbliżenie: mały, łzy i uśmiech; za nim kotek odwraca głowę
6
g32
8
g33
14
| Daleki gong: obie głowy w bok; słońce dotyka gór; po pagórku zostaje obłok śniegu i 11
! gong  gong znad bramy
16
! pedza  już ich nie ma
12
== brama zmierzch
| Schody przed bramą: cała drużyna siedzi z brodami w łapach, nikt nie wszedł; urzędnik patrzy na słońce
12
g34
4
! opada  wielka brama rusza w dół na łańcuchach
10
| Z daleka: kotek pędzi, mały stoi mu na głowie, szalik jak flaga
4
g35
6
| Goryl zrywa się, łzy jak fontanny, łapie bramę na barki
4
g36
2
! trzyma  brama siada mu na barkach; osiem rękawic, mama i tata pomagają
18
| Kotek hamuje przed okienkiem i pokazuje tabliczkę, nie patrząc na nią
! hamuje  poślizg i bryzg śniegu
12
g37
8
! czyta  urzędnik czyta własną tabliczkę
24
== waga2 zmierzch
| Waga od dołu: wchodzą po kolei, licznik rośnie
4
! w_kotek  kotek: 999
14
! w_goryl  stopa goryla (barkami trzyma bramę): 1.9K
12
! w_dama  rękawice Lady Eight: 8.0M, wszyscy się cieszą
18
| Mały waha się na brzegu; kotek podaje mu łapę; hop
12
! w_maly  mały wskakuje: wszystko gaśnie i zostaje „2”, ten sam buczek co na początku
32
| Wyświetlacz: czapa śniegu trzeszczy i zjeżdża
! skrzypi  śnieg pęka
14
! spada  śnieg spada gołębiowi na głowę
4
! RAZY  spod śniegu świeci „×”: czyste „ping”; widać ×2
18
| Urzędnik: oczy szeroko otwarte, mandarynka spada mu z głowy
4
g38
6
g39
10
| Cała waga: 8.0M podwaja się, złote światło, brama wylatuje w górę razem z gorylem
! mnozy  licznik rusza: 8.0M → 16.0M
24
! SWIATLO  16.0M: brama strzela w górę, widać stadion i trybuny
30
== zapisani swieto
| Ten sam formularz: zielona pieczątka na czerwonej
6
! pieczatka2  APPROVED
3
g40
8
| Lady Eight z podkrążonymi oczami daje małemu koszulkę z numerem 2; za plecami chowa resztę
4
g41
8
| Od tyłu, na tle otwartej bramy: 2 i czerwona 11 obok siebie
! numery  kotek zapina swoją nową, czerwoną 11
28
| Dziewiątka na szczycie schodów ogląda się przez ramię
6
g42
6
| Urzędnik zdejmuje daszek i kamizelkę: pod spodem ma cały kosmos
4
g43
4
! kosmos  Cosmic Capybara; goryl podnosi go nad głowę
26
| Ten sam kadr co w klatce 0: pusta waga, kolejka cieni; urzędnik zagląda z boku i patrzy na widza
6
g44
! pytanie  „WE NEED 3 MORE. WHO'S NEXT?”; cyfry znowu się kręcą
46
"""


def _licz():  # PLAN + DL → sceny, zdarzenia, czasy kwestii
    sc, zd, t, id = {}, [], 0, None
    kw = {g["id"]: g for g in GLOSY}
    for w in PLAN.strip().splitlines():
        z, _, r = w.strip().partition(" ")
        if z == "==":
            id, sw = r.split(); sc[id] = dict(od=t, do=t, swiatlo=None if sw == "-" else sw, ujecia=[], opisy=[])
        elif z == "|":
            sc[id]["ujecia"].append(t - sc[id]["od"]); sc[id]["opisy"].append(r)
        elif z[0] == "!":
            n, _, o = r.partition(" "); zd.append((t + int(z[1:] or 0), n, o.strip()))
        elif z in kw:
            kw[z].update(od=t, do=t + DL[z]); t += DL[z]
        else:
            t += int(z)
        sc[id]["do"] = t
    for s in sc.values(): s["n"] = s["do"] - s["od"]
    return sc, sorted(zd, key=lambda q: q[0]), t


_sc, ZDARZENIA, N = _licz()
KOLEJ = list(_sc)


class _Sceny(dict):  # obrazy spoza filmu: SCENY["okladka"] działa, ale na liście scen ich nie ma, więc napisy, dźwięk i kontrola o nich nie wiedzą
    def __missing__(self, n):
        return {"okladka": dict(od=0, do=1, n=1, swiatlo="zloty", ujecia=[0], opisy=["okładka"]), "proba": dict(od=0, do=60, n=60, swiatlo="zloty", ujecia=[0], opisy=["próba"])}[n]


SCENY = _Sceny(_sc)
ZD = {n: f for f, n, _ in ZDARZENIA}
_g = {g["id"]: g for g in GLOSY}
POLOWA = SCENY["pagorek"]["od"]  # tu film dzieli się na dwie części po niecałej minucie: pierwsza kończy się słowami „…he already left. / lost and found.”
SILY = dict(pisklak=2, kotek=999, goryl=1000, pajeczyca=8000000)  # jak w odcinkach 1 i 2; razem 8 001 999, a z małym dwa razy tyle
WYSWIETLACZ = [(ZD["w_kotek"], "999"), (ZD["w_goryl"], "1.9K"), (ZD["w_dama"], "8.0M"), (ZD["w_maly"], "2"), (ZD["RAZY"], "×2"), (ZD["SWIATLO"], "16.0M")]
ZAJETE, WOLNE = ("pisklak", "kotek", "goryl", "golab", "mama", "tata", "pajeczyca", "urzednik"), 3  # 8 + 3 = drużyna jedenastu
WARSTWY = {}
ZASTEPCY = dict(urzednik="kapibara", urzednik_kosmos="kapibara", dziewiatka="kitsune", pajeczyca="pajak", tata="pingwin")  # zanim obsada zrobi modele
CISZA = [(ZD["milczy"] + 14, ZD["milczy"] + 40, "kotek milczy"), (ZD["pustka"] + 8, ZD["pustka"] + 30, "szalik na ladzie"), (ZD["w_maly"] + 18, ZD["w_maly"] + 30, "po buczku")]
STOI = [(SCENY["tytul3"]["od"], SCENY["tytul3"]["do"]), (ZD["czyta"], ZD["czyta"] + 24)]
OKLADKA = dict(numer="EPISODE 3", wiersze=["JUST A", "TWO"], jp="ただの2")


def gdzie(f):  # klatka filmu → (scena, klatka sceny)
    for k, s in SCENY.items():
        if s["od"] <= f < s["do"]:
            return k, f - s["od"]
    return KOLEJ[-1], SCENY[KOLEJ[-1]]["n"] - 1


if __name__ == "__main__":
    import sys
    assert len(ZD) == len(ZDARZENIA) and all("od" in g for g in GLOSY) and [g["od"] for g in GLOSY] == sorted(g["od"] for g in GLOSY) and set(DL) == set(_g)
    for id, s in SCENY.items():
        if sys.argv[1:] and id not in sys.argv[1:]: continue
        print("\n%s  film %d–%d (%.1f s), światło %s" % (id, s["od"], s["do"], s["n"] / KL, s["swiatlo"]))
        r = [(u, 0, "| ujęcie %d: %s" % (i + 1, o)) for i, (u, o) in enumerate(zip(s["ujecia"], s["opisy"]))] + [(f - s["od"], 1, "! %s: %s" % (n, o)) for f, n, o in ZDARZENIA if s["od"] <= f < s["do"]] + [(g["od"] - s["od"], 2, "%s–%d %s: %s  /  %s" % (g["id"], g["do"] - s["od"], g["kto"], g["jp"], g["en"])) for g in GLOSY if s["od"] <= g["od"] < s["do"]]
        for f, _, o in sorted(r): print("  %4d  %s" % (f, o))
    print("\nrazem %.1f s (%d klatek), część 1: %.1f s, część 2: %.1f s; scen %d, ujęć %d (średnio %.1f s), kwestii %d (%.0f s mowy)" % (N / KL, N, POLOWA / KL, (N - POLOWA) / KL, len(SCENY), sum(len(s["ujecia"]) for s in SCENY.values()), N / KL / sum(len(s["ujecia"]) for s in SCENY.values()), len(GLOSY), sum(DL.values()) / KL))
