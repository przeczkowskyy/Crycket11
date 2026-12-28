# -*- coding: utf-8 -*-
"""Plan odcinka 5 filmu anime „I can't see you” (TikTok, pion 1080 × 1920, 30 kl./s): sceny, ujęcia, chwile zdarzeń i rozmowy. Fabuła i reżyseria: SCENARIUSZ.md obok.
Długości kwestii (NAGRANE) są z prawdziwych nagrań (glosy.py); po zmianie czasu od razu `glosy.py czasy`.
ODC=5 PYTHONUTF8=1 python -B swiat/film_anime/odc5/scenariusz.py [scena]"""
import os, sys
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # na końcu: pliki odcinka mają pierwszeństwo przed wspólnymi
import plan as PL  # noqa: E402
KL, UD, TAKT = 30, 12, 48
ROZMIAR = (1080, 1920)

# Kwestie w kolejności. rom: czytanie, en: napis (^ przed słowem = akcent), gra: jak to zagrać
GLOSY = [
    dict(id="g01", kto="smok_wielki", jp="誰だ。…見えないな。", rom="Dare da. …Mienai na.", en="WHO'S THERE? / …I ^CAN'T ^SEE YOU.", gra="grzmot spod ziemi, znudzony; patrzy ponad głową małego"),
    dict(id="g02", kto="pingwin", jp="ここ！ここだよ！", rom="Koko! Koko da yo!", en="HERE! / ^DOWN HERE!", gra="skacze i macha, zero strachu"),
    dict(id="g03", kto="smok_wielki", jp="…誰も、いない。", rom="…Dare mo, inai.", en="…^NOBODY.", gra="po długiej chwili, jakby stwierdzał pogodę"),
    dict(id="g04", kto="komentator", jp="宇宙チームだーっ！！", rom="Uchū chīmu dā!!", en="THE ^COSMIC ^TEAM!", gra="szeptem zaczyna, kończy krzykiem; latarka pod dziobem"),
    dict(id="g05", kto="kotek", jp="…知り合いか。", rom="…Shiriai ka.", en="…YOU ^KNOW THEM?", gra="nie odwraca głowy"),
    dict(id="g06", kto="urzednik", jp="…いいえ。", rom="…Iie.", en="…^NO.", gra="za szybko jak na niego"),
    dict(id="g07", kto="narrator", jp="第五話。", rom="Dai go wa.", en=None, gra="szeptem, bo jest ciemno"),
    dict(id="g08", kto="leniwiec", jp="ゼー……ロー……", rom="Zē… rō…", en="ZE……RO……", gra="najwolniej na świecie, dobroduszny"),
    dict(id="g09", kto="leniwiec", jp="…アワー。", rom="…Awā.", en="…^HOUR.", gra="kończy słowo, gdy jest już po wszystkim"),
    dict(id="g10", kto="goryl", jp="…もう、始まった？", rom="…Mō, hajimatta?", en="…DID IT ^START?", gra="wybudzony ze środka ziewnięcia"),
    dict(id="g11", kto="pingwin", jp="…食べちゃった。", rom="…Tabechatta.", en="…HE ^ATE IT.", gra="cicho, oczy jak spodki"),
    dict(id="g12", kto="smok_wielki", jp="月よ。…落ちろ。", rom="Tsuki yo. …Ochiro.", en="MOON. …^FALL.", gra="rozkaz, nie okrzyk"),
    dict(id="g13", kto="goryl", jp="カードボード…タイタン！！", rom="Kādobōdo… taitan!!", en="CARDBOARD… / ^TITAN!!", gra="ryk całym ciałem"),
    dict(id="g14", kto="pajeczyca", jp="手なら、貸しますわ。…八本！", rom="Te nara, kashimasu wa. …Happon!", en="NEED A HAND? / …TAKE ^EIGHT!", gra="nonszalancko, a potem z całej siły"),
    dict(id="g15", kto="dziewiatka", jp="ナイン・ライブズ。", rom="Nain raibuzu.", en="^NINE ^LIVES.", gra="aksamit wrócił, ale teraz jest nasz"),
    dict(id="g16", kto="golab", jp="九引く八は…", rom="Kyū hiku hachi wa…", en="NINE MINUS ^EIGHT…", gra="unosi pióro jak dyrygent"),
    dict(id="g17", kto="druzyna", jp="一！！", rom="Ichi!!", en="IS ^ONE!!", gra="cała drużyna naraz, każdy swoim głosem"),
    dict(id="g53", kto="komentator", jp="止めた！…止めた！…止めたーっ！！", rom="Tometa! …Tometa! …Tometā!!", en="^SAVED! …^SAVED! / …^SAVED!!", gra="coraz wyżej, za trzecim razem bez powietrza"),
    dict(id="g18", kto="smok_wielki", jp="…消灯だ。", rom="…Shōtō da.", en="…^LIGHTS ^OUT.", gra="cicho; to jest straszniejsze niż krzyk"),
    dict(id="g19", kto="komentator", jp="え、ゴール？…ゴール！？1対2！？", rom="E, gōru? …Gōru!? Ichi tai ni!?", en="WAS THAT A GOAL? / …^ONE–^TWO?!", gra="sam nie wie, nic nie widzi"),
    dict(id="g20", kto="goryl", jp="これ、だれの手だ！？", rom="Kore, dare no te da!?", en="WHOSE ^HAND IS THIS?!", gra="panika w ciemności"),
    dict(id="g21", kto="pajeczyca", jp="…どの手ですの？", rom="…Dono te desu no?", en="…^WHICH ONE?", gra="szczere pytanie kogoś, kto ma ich osiem"),
    dict(id="g54", kto="mama", jp="…あの子は？", rom="…Ano ko wa?", en="…WHERE IS ^HE?", gra="nagle poważnie; to samo pytanie co w odcinku 3"),
    dict(id="g22", kto="kotek", jp="…今の音。もう一回。", rom="…Ima no oto. Mō ikkai.", en="…THAT SOUND. / ^AGAIN.", gra="cicho, już wie"),
    dict(id="g23", kto="golab", jp="耳で、見ろ。", rom="Mimi de, miro.", en="LOOK WITH / YOUR ^EARS.", gra="najkrótsza odprawa świata"),
    dict(id="g24", kto="kotek", jp="やつらには、見えない。…行け。", rom="Yatsura ni wa, mienai. …Ike.", en="THEY ^CAN'T ^SEE YOU. / …^GO.", gra="obelga z pierwszej sceny jako najlepszy plan; z uśmiechem"),
    dict(id="g25", kto="pingwin", jp="…しつれいしまーす。", rom="…Shitsurei shimāsu.", en="…EXCUSE ME.", gra="szept, dokładnie jak urzędnik w odcinku 4"),
    dict(id="g26", kto="pingwin", jp="…入っちゃった。", rom="…Haitchatta.", en="…IT WENT ^IN.", gra="szeptem do siebie, nikt inny nie wie"),
    dict(id="g27", kto="smok_wielki", jp="見えん！誰も、見えんぞ！", rom="Mien! Dare mo, mien zo!", en="I CAN'T SEE / ^ANYONE!", gra="ten sam grzmot, ale teraz słychać, że idzie z megafonu"),
    dict(id="g28", kto="smok", jp="…ふう。", rom="…Fū.", en="…^PHEW.", gra="opuszcza megafon: cieniutki, zmęczony głosik"),
    dict(id="g29", kto="smok", jp="…ぼくが、見えるの？", rom="…Boku ga, mieru no?", en="…YOU CAN / ^SEE ME?", gra="przerażony i trochę z nadzieją"),
    dict(id="g30", kto="pingwin", jp="見えるよ！", rom="Mieru yo!", en="I ^SEE ^YOU!", gra="tak samo radośnie, jak powiedziałby to każdemu; tytuł odcinka na opak"),
    dict(id="g31", kto="smok", jp="言わないで。…みんな、いなくなる。", rom="Iwanaide. …Minna, inakunaru.", en="DON'T TELL. / …THEY'LL ^ALL ^LEAVE.", gra="szybko, potem ledwo słychać"),
    dict(id="g32", kto="pingwin", jp="ぼくのみんなは、いるよ。", rom="Boku no minna wa, iru yo.", en="MINE ^STAYED.", gra="ogląda się na swoich olbrzymów błądzących po ciemku"),
    dict(id="g33", kto="smok", jp="影がないと…ただの、1だよ。", rom="Kage ga nai to… tada no, ichi da yo.", en="WITHOUT THE SHADOW… / I'M ^JUST A ^ONE.", gra="patrzy na jedynkę na swojej koszulce; echo „I'm just a two”"),
    dict(id="g34", kto="pingwin", jp="影は、けれないよ。", rom="Kage wa, kerenai yo.", en="SHADOWS / ^CAN'T ^KICK.", gra="myśli na głos, po prostu to zauważył"),
    dict(id="g35", kto="pingwin", jp="けったのは…きみだよ。", rom="Ketta no wa… kimi da yo.", en="THAT WAS… / ^YOU.", gra="ciepło, wolno; najważniejsze zdanie filmu"),
    dict(id="g36", kto="komentator", jp="2対2！？いつのまに！？", rom="Ni tai ni!? Itsu no ma ni!?", en="^TWO–^TWO?! / SINCE ^WHEN?!", gra="patrzy na tablicę i traci rozum"),
    dict(id="g37", kto="tygrys", jp="…キャプテン。", rom="…Kyaputen.", en="…^CAPTAIN.", gra="niski, ciepły, bez cienia zdziwienia"),
    dict(id="g38", kto="urzednik", jp="みんな、知ってました。…測ったの、わたしです。", rom="Minna, shittemashita. …Hakatta no, watashi desu.", en="WE ^ALWAYS KNEW. / …I ^MEASURED YOU.", gra="urzędowo, a pod spodem wzruszony"),
    dict(id="g39", kto="smok", jp="…じゃあ、勝負だ！", rom="…Jā, shōbu da!", en="…THEN / ^LET'S ^PLAY!", gra="swoim małym głosem i pierwszy raz pełną piersią"),
    dict(id="g40", kto="komentator", jp="最後の、一本だーっ！", rom="Saigo no, ippon dā!", en="^LAST ^SHOT!", gra="zdziera resztkę gardła"),
    dict(id="g41", kto="smok", jp="ツイン・ドラゴンズ！！", rom="Tsuin doragonzu!!", en="^TWIN ^DRAGONS!!", gra="mały głos, wielki ryk"),
    dict(id="g42", kto="kotek", jp="行くぞ、相棒。", rom="Iku zo, aibō.", en="READY, / ^PARTNER?", gra="pierwszy raz mówi do niego „partnerze”"),
    dict(id="g43", kto="pingwin", jp="かける、2！！", rom="Kakeru, nī!!", en="^TIMES ^TWO!!", gra="hasło z odcinka 3 jako okrzyk bojowy"),
    dict(id="g44", kto="ufoludek", jp="…けっこうです。", rom="…Kekkō desu.", en="…NO, ^THANK YOU.", gra="bardzo grzecznie, przełykając ślinę"),
    dict(id="g45", kto="komentator", jp="3対2！！決まったーっ！！", rom="San tai ni!! Kimattā!!", en="^THREE–^TWO!!", gra="krzyk i szloch"),
    dict(id="g46", kto="smok", jp="…2？…たった、2で！？", rom="…Ni? …Tatta, ni de!?", en="…BY ^TWO?!", gra="niedowierzanie, które zamienia się w śmiech"),
    dict(id="g47", kto="pingwin", jp="うん！2！", rom="Un! Ni!", en="YEP! ^TWO!", gra="dokładnie jak pierwsze słowa odcinka 3"),
    dict(id="g48", kto="pingwin", jp="きみは1。ぼくは2。…えっと…", rom="Kimi wa ichi. Boku wa ni. …Etto…", en="YOU'RE ^ONE. I'M ^TWO. / …UM…", gra="liczy na skrzydełkach, które nie mają palców"),
    dict(id="g49", kto="druzyna", jp="3！！", rom="San!!", en="^THREE!!", gra="obie drużyny naraz"),
    dict(id="g50", kto="dziewiatka", jp="…ここは、いつもこうだ。", rom="…Koko wa, itsumo kō da.", en="…THEY DO THIS / TO ^EVERYONE.", gra="kątem pyska, nowy do nowszego"),
    dict(id="g51", kto="leniwiec", jp="…キャプテン…ちっちゃい……？", rom="…Kyaputen… chitchai…?", en="…THE CAPTAIN IS… / ^SMALL?", gra="dopiero teraz do niego dotarło"),
    dict(id="g52", kto="kotek", jp="…兄さん。", rom="…Niisan.", en="…^BROTHER.", gra="bez tchu; pierwszy raz w serialu się boi"),
]
KTO = dict(smok_wielki="ten sam smok przez megafon: bardzo niski, pogłos, trzask głośnika", smok="NOWY: maleńki smok, chłopięcy, ostrożny, ciepły", leniwiec="NOWY: Chrono Sloth, basowy, zaspany, każda sylaba po sekundzie",
           tygrys="NOWY: Nebula Tiger, niski kobiecy alt, spokojny", ufoludek="NOWY: Blobby Alien, malutki, bulgoczący, wzorowo grzeczny", druzyna="chór ze wszystkich głosów", narrator="jak w odcinkach 1–4, tu szeptem",
           pingwin="jak dotąd", kotek="jak dotąd", goryl="jak dotąd", golab="jak dotąd", pajeczyca="jak dotąd", urzednik="jak dotąd", dziewiatka="jak dotąd", mama="jak dotąd", komentator="jak w odcinku 4")

NAGRANE = dict(g01=66, g02=39, g03=50, g04=42, g05=28, g06=14, g07=22, g08=59, g09=30, g10=38, g11=29, g12=52, g13=55, g14=60, g15=34, g16=38, g17=22, g53=73, g18=41, g19=74, g20=34, g21=36, g54=24, g22=50, g23=28, g24=59, g25=47, g26=33, g27=70, g28=19, g29=50, g30=24, g31=71, g32=44, g33=79, g34=54, g35=58, g36=47, g37=39, g38=89, g39=46, g40=47, g41=40, g42=31, g43=30, g44=36, g45=54, g46=52, g47=30, g48=80, g49=24, g50=42, g51=72, g52=25)
DL = {g["id"]: NAGRANE.get(g["id"]) or PL.szacuj(g["rom"]) for g in GLOSY}

PLAN = """
== ciemno zacmienie
| KADR 0 (i ostatni): od tyłu nasza dziewiątka w czerwonym, po drugiej stronie w ciemności ogromny cień smoka; otwierają się złote oczy
8
g01
4
g02
4
| Z wysokości smoka: czarno, a na samym dole podskakuje jedna mała kropka
6
g03
8
| Za smokiem zapalają się kontury jego drużyny, jeden po drugim; leniwiec otwiera oczy sekundę po wszystkich
! swieca  pierwszy kontur, następne co 5 klatek
28
g04
4
| Za nogą goryla: nad jego kolanem wystaje tylko mandarynka
g05
4
g06
10
== tytul5 -
| Czarna plansza: litery widać tylko dlatego, że mają oczy; mrugają
! TYTUL  plansza odcinka
6
g07
12
== pojedynki zacmienie
| Pojedynek 1: ZERO HOUR. Leniwiec idzie do piłki; w przyspieszeniu sędzia patrzy na zegarek, goryl ziewa
! idzie  leniwiec rusza, reszta świata przyspiesza
38
g08
2
! STOP  tarcza zegara na całe boisko, wszystko szarzeje i staje; rusza się tylko piłka, bardzo powoli
52
! GOL_A  czas wraca, piłka jest w siatce: 0:1
4
g09
4
g10
8
| Pojedynek 2: SUPERNOVA LION kontra EVENT HORIZON
! strzalB  kopnięcie, huk
5
! LEWB  lew zapala pół stadionu; przez trzy klatki w jego świetle olbrzym jest płaski jak plakat
34
! PANELB  panel pojedynku jak w naszej grze: kotek ATTACK 999, kosmita DEFENSE i znak nieskończoności
22
! DZIURA  mały kosmita otwiera buzię, a w środku jest czarna dziura; lew wydłuża się jak makaron
44
! beknal  „burp”, kółko dymu w kształcie grzywy
16
g11
8
| Pojedynek 3: MOONFALL HOWL kontra CARDBOARD TITAN
g12
2
! KSIEZYC  księżyc zrywa się z nieba i leci na naszą bramkę
30
g13
2
! TYTAN  robot z pudełek łapie księżyc; kolana mu się gną, panel: ATTACK 7.2K kontra DEFENSE 900, pasek obrony leci w dół
36
g14
2
! RAZY8  osiem rękawic pcha robota w plecy: 900 ×8 = 7.2K, remis; wszystko drży
34
! OBRONA  księżyc staje dwa palce przed linią; robot rozsypuje się na goryla, z pudeł wystaje kciuk
24
| Pojedynek 4: NINE LIVES kontra EVENT HORIZON
g15
2
! ZYCIA  dziewięć piłek; kosmita łyka jedną po drugiej, policzki rosną, w panelu DEFENSE: ROOM FOR 8
54
g16
2
! GOL_B  ósma już się nie mieści, dziewiąta turla się pod nim: 1:1
g17
6
| Drużyna rzuca się na Nine'a; on stoi sztywno, a ogony same oddają uścisk
! uscisk  ogon obejmuje goryla
26
| Wymiana: trzy pojedynki po półtorej sekundy, cios za cios, tablica cały czas 1:1
! W1  BULLET EXPRESS psa-robota kontra AVALANCHE taty i mamy: pociąg zasypany śniegiem po dach
44
! W2  PRISM OVERDRIVE jednorożca kontra sieć Lady Eight: tęcza złapana i zawiązana na kokardę
44
! W3  HIGH NOON gołębia (nasz trener strzela pierwszy raz w życiu) kontra meduza: porażona piłka wraca mu na głowę
44
g53
8
== zgaslo czern
| Cień smoka podnosi łapę do pierścienia na niebie i zaciska ją
g18
4
! CIEMNO  pierścień gaśnie, lampy strzelają jedna po drugiej, aż zostaje czerń
30
! ROJ  SHADOW SWARM: tysiąc skrzydeł i czerwonych oczu przelatuje przez kadr
30
! GOL_C  siatka: 1:2, widać tylko cyfry na tablicy
4
g19
6
| Czerń, same pary oczu; każde inne, więc wiadomo, kto mówi
g20
4
g21
8
g54
16
! pofA  w ciszy: pof. Wszystkie oczy obracają się w jedną stronę
24
== sonar czern
| Zbliżenie na oczy kotka: rozszerzają się
g22
4
! pofB  pof: od piłki rozchodzi się krąg światła i przez chwilę rysuje kreską wszystkich, których mija
20
g23
4
! SONAR  podania na słuch: pof, tok, pof, tok; każdy dźwięk na moment zapala kontury (sześć podań co 14)
84
| Las nóg olbrzymów. Kotek stawia piłkę przed małym
4
g24
8
== nogi czern
| Mały idzie między nogami: łapy tygrysa, kopyta jednorożca, macki meduzy; głowy wysoko szukają go nie tam
! tuptup  pierwszy krok, następne co 6
24
g25
20
| Bramka: kosmita wypatruje w górze; mały przechodzi pod nim. Jeden krok do linii
! pofC  pof; piłka toczy się; puf
40
g26
6
| Za kulisami: odwraca się i widzi wszystko od tyłu. Z przodu jego plecy, dalej pudełko, na pudełku ktoś mały, a na mgle przed nim wielki cień
! KULISY  zwrot akcji
44
== lampa lampa
| Mały smok na pudełku, tyłem do słońca na własnych plecach, robi pazury jak w teatrzyku cieni
g27
2
g28
10
! widzi  odwraca się: dwie pary oczu na tej samej wysokości; obaj zastygają
20
g29
4
g30
10
| Dwa profile naprzeciw siebie, za nimi na mgle cienie olbrzymów
g31
6
g32
10
| Zbliżenie na smoka: patrzy na jedynkę na swojej koszulce
g33
14
| Zbliżenie na małego: patrzy na cień, na stopę smoka, na piłkę
g34
10
g35
18
| Smok patrzy na swoją stopę; w piersi zapala mu się iskra
! iskra
20
== swiatlo swit5
| Smok łapie obiema łapami za czarną pokrywę na słońcu
! pokrywa  waha się, zdejmuje
24
! SLONCE  słońce wyskakuje w niebo: biel
30
| Cały stadion mruży oczy. Mgła znika razem z cieniem. Na pudełku malutki smok z megafonem i zaciśniętymi oczami; tablica 2:2
14
g36
8
| Tygrys schyla się do samej ziemi, aż mają oczy na jednej wysokości
g37
8
| Cała kosmiczna drużyna klęka; urzędnik wychodzi zza goryla i zdejmuje daszek
g38
12
| Smok ociera oczy, odkłada megafon na pudełko
g39
8
== final5 dzien5
| Dwa rozbiegi na zmianę: smok zeskakuje z głowy tygrysa; kotek i mały biegną ramię w ramię, za nimi wszyscy
g40
2
g41
2
! SMOKI  TWIN DRAGONS: jadeitowy i karmazynowy oplatają piłkę
24
g42
2
g43
2
! LWY  z piłki wstaje lew, a obok niego drugi
22
| Pojedynek 5: zderzenie na środku boiska
! ZDERZENIE  16,000,000 kontra 8,000,000 ×2: remis; murawa pęka na pół, obie drużyny pchają swoich w plecy
74
! pofD  wszystko cichnie: mały podskakuje i kopie lwa w kuper: pof, +2
24
! PEKNIE  16,000,002; smoki rozsypują się w płatki
14
| Kosmita otwiera buzię, patrzy na dwa lwy, zamyka buzię i odsuwa się od bramki
g44
2
! GOL_D  3:2
4
g45
8
== trzy dzien5
| Smok siedzi na pudełku i patrzy na tablicę
g46
4
g47
12
| Mały pokazuje na jego jedynkę, potem na siebie; wszyscy olbrzymi z obu drużyn pochylają się nad nimi
g48
14
g49
4
! koszulka3  czerwona trójka spada smokowi na głowę: wystają tylko rogi
22
| Nine nachyla się do dwóch rogów wystających z koszulki
g50
12
== cien5 zmierzch5
| Zdjęcie drużyny: dziesięcioro i jedno puste miejsce z numerem 7; daleko w tle leniwiec wolno podnosi łapę
! zdjecie5  błysk aparatu, napis „WHO IS 7?”
14
g51
8
| Lampy gasną jedna po drugiej, od naszej strony; pod ostatnią stoi czarny kot z białą siódemką
! lampy5  pierwsza gaśnie, następne co 6 klatek
34
g52
6
! oczy5  gaśnie ostatnia; w ciemności otwierają się dwoje złotych oczu: to już jest klatka 0
22
"""
SCENY, ZDARZENIA, N = PL.policz(PLAN, DL, GLOSY)
KOLEJ = list(SCENY)
ZD = {n: f for f, n, _ in ZDARZENIA}
POLOWA = SCENY["sonar"]["od"]  # część 1 kończy się w zupełnej ciemności jednym „pof”
KROK = 2.0  # „jeden krok” w studach, jak w odcinku 4
TABLICA = [(0, "0:0"), (ZD["GOL_A"], "0:1"), (ZD["GOL_B"], "1:1"), (ZD["GOL_C"], "1:2"), (ZD["pofC"] + 38, "2:2"), (ZD["GOL_D"], "3:2")]  # nasi zawsze z lewej
WOLNE = (7,)
WARSTWY, STOI = {}, [(SCENY["tytul5"]["od"], SCENY["tytul5"]["do"]), (SCENY["cien5"]["od"] + 160, SCENY["cien5"]["do"])]  # na końcu lampy gasną i zostaje czerń
CZARNE = [*((f, f + 3) for f in (SCENY["ciemno"]["ujecia"][1], SCENY["tytul5"]["od"])), (SCENY["cien5"]["od"] + 160, SCENY["cien5"]["od"] + 168)]  # widok z wysokości smoka i tytuł zaczynają się od czerni, a na końcu gaśnie ostatnia lampa
CISZA = [(ZD["beknal"] - 5, ZD["beknal"] - 2, "przed „burp”"), (ZD["pofA"] - 12, ZD["pofA"] - 2, "przed pierwszym „pof”"), (ZD["pofD"] - 5, ZD["pofD"] - 2, "przed ostatnim „pof”")]  # tu ma być naprawdę cicho; mierzy to ../kontrola.py
OKLADKA = dict(numer="EPISODE 5", wiersze=["I CAN'T", "SEE YOU"], jp="見えない")


def gdzie(f):  # klatka filmu → (scena, klatka sceny)
    for k, s in SCENY.items():
        if s["od"] <= f < s["do"]:
            return k, f - s["od"]
    return KOLEJ[-1], SCENY[KOLEJ[-1]]["n"] - 1


if __name__ == "__main__":
    PL.tabela(sys.modules["__main__"], sys.argv[1:])
