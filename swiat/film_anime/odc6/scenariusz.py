# -*- coding: utf-8 -*-
"""Plan odcinka 6 filmu anime „The last pass” (TikTok, pion 1080 × 1920, 30 kl./s): sceny, ujęcia, chwile zdarzeń i rozmowy. Fabuła i reżyseria: SCENARIUSZ.md obok.
Dziewiętnaście scen ze scenariusza jest tu podzielonych na krótsze, po jednym miejscu i świetle na scenę (na przykład „polnoc6” ze scenariusza to kartka6, karton6 i polnoc6).
Długości kwestii (NAGRANE) są z prawdziwych nagrań (glosy.py); póki kwestii nie nagrano, liczy się długość szacowana. Po zmianie czasu od razu `glosy.py czasy`.
ODC=6 PYTHONUTF8=1 python -B swiat/film_anime/odc6/scenariusz.py [scena]"""
import os, sys
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # na końcu: pliki odcinka mają pierwszeństwo przed wspólnymi
import plan as PL  # noqa: E402
KL, UD, TAKT = 30, 12, 48
ROZMIAR = (1080, 1920)

# Kwestie w kolejności. rom: czytanie, en: napis (^ przed słowem = akcent), gra: jak to zagrać
GLOSY = [
    # ------------------------------------------------------------------ CZĘŚĆ 1
    dict(id="g001", kto="siodemka", jp="…パスしたな。…あいつに。", rom="…Pasu shita na. …Aitsu ni.", en="YOU ^PASSED. / …TO ^HIM.", gra="nisko, płasko; za pierwszym razem brzmi jak groźba, po obejrzeniu całości jak duma (tą kwestią film się zapętla)"),
    dict(id="g002", kto="pingwin", jp="やっほー！", rom="Yahhō!", en="^HI!", gra="jak do starego znajomego"),
    dict(id="g003", kto="druzyna", jp="兄さん！？", rom="Niisan!?", en="^BROTHER?!", gra="cała drużyna naraz, każdy swoim głosem"),
    dict(id="g004", kto="siodemka", jp="決勝は、明日だ。…手を抜くな。", rom="Kesshō wa, ashita da. …Te o nuku na.", en="THE FINAL. ^TOMORROW. / …^DON'T ^HOLD ^BACK.", gra="już odchodzi, nie odwraca głowy; to jest prośba, choć brzmi jak rozkaz"),
    dict(id="g005", kto="goryl", jp="あいつ、こわっ。", rom="Aitsu, kowa.", en="HE'S ^SCARY.", gra="szeptem, wielki goryl za małym pingwinem"),
    dict(id="g006", kto="pingwin", jp="…わらってたよ。", rom="…Waratteta yo.", en="…HE ^SMILED.", gra="cicho, zdziwiony, że nikt tego nie widział"),
    dict(id="g007", kto="narrator", jp="第六話。", rom="Dai roku wa.", en=None, gra="cicho, jak początek opowieści"),
    dict(id="g008", kto="pingwin", jp="…こわいんだね。", rom="…Kowain da ne.", en="YOU'RE ^SCARED.", gra="stwierdza, bez przyganiania"),
    dict(id="g009", kto="kotek", jp="…べつに。", rom="…Betsu ni.", en="…^NO.", gra="za szybko i za krótko"),
    dict(id="g010", kto="pingwin", jp="…いじわる、されたの？", rom="…Ijiwaru, sareta no?", en="DID HE ^HURT YOU?", gra="ostrożnie"),
    dict(id="g011", kto="kotek", jp="違う。…俺が、置いていった。", rom="Chigau. …Ore ga, oite itta.", en="NO. / …I ^LEFT ^HIM.", gra="po bardzo długiej ciszy; pierwszy raz mówi to na głos"),
    dict(id="g012", kto="szop", jp="子猫が二匹？…五人相手に？", rom="Koneko ga nihiki? …Gonin aite ni?", en="TWO ^KITTENS? / …AGAINST ^FIVE?", gra="wielki, chropowaty, rozbawiony"),
    dict(id="g013", kto="rudy", jp="もう一回！！", rom="Mō ikkai!!", en="^AGAIN!!", gra="najszczęśliwszy kociak na świecie, bez tchu"),
    dict(id="g014", kto="kotek", jp="あいつがパスして、俺が決める。…いつも。", rom="Aitsu ga pasu shite, ore ga kimeru. …Itsumo.", en="HE ^PASSED. I ^SCORED. / …^ALWAYS.", gra="z offu, ciepło, prawie słychać uśmiech"),
    dict(id="g015", kto="czarny", jp="こいつを取って！点、決めるから！", rom="Koitsu o totte! Ten, kimeru kara!", en="TAKE ^HIM! / HE ^SCORES!", gra="szybko, z dumą, wypycha brata; o sobie nawet nie pomyślał"),
    dict(id="g016", kto="golab", jp="知ってる。…誰がパスしたかも、見た。", rom="Shitteru. …Dare ga pasu shita ka mo, mita.", en="I KNOW. / …I SAW WHO ^PASSED.", gra="sucho; najważniejsze zdanie w życiu czarnego kociaka powiedziane jak prognoza pogody"),
    dict(id="g017", kto="golab", jp="明日、六時。練習だ。", rom="Ashita, rokuji. Renshū da.", en="TRAINING. / TOMORROW. ^SIX.", gra="już zamyka notatnik"),
    dict(id="g018", kto="rudy", jp="どっちが？", rom="Docchi ga?", en="^WHICH ONE OF US?", gra="szczerze nie wie, o którego chodzi"),
    dict(id="g019", kto="golab", jp="…半分だけ、取ってどうする。", rom="…Hanbun dake, totte dō suru.", en="…WHY WOULD I / TAKE ^HALF?", gra="bez odwracania głowy, jakby pytanie było niemądre"),
    dict(id="g020", kto="czarny", jp="十一。…お前と、おれだ。", rom="Jūichi. …Omae to, ore da.", en="ELEVEN. / …THAT'S ^YOU AND ^ME.", gra="pokazuje pazurem najpierw jedną kreskę, potem drugą"),
    dict(id="g021", kto="rudy", jp="じゃあ、兄ちゃんのは？", rom="Jā, niichan no wa?", en="AND ^YOURS?", gra="z głową w za dużej koszulce"),
    dict(id="g022", kto="czarny", jp="七。…屋根つきの、一だ。", rom="Nana. …Yane tsuki no, ichi da.", en="SEVEN. / …A ONE WITH A ^ROOF.", gra="wymyśla to w tej chwili, trzymając łapę nad bratem"),
    dict(id="g023", kto="rudy", jp="ひみつのシュートだ！…つづきは？", rom="Himitsu no shūto da! …Tsuzuki wa?", en="A ^SECRET ^SHOT! / …WHERE'S THE ^REST?", gra="szept, który chce być krzykiem"),
    dict(id="g024", kto="czarny", jp="…おれたちで、作るんだ。", rom="…Oretachi de, tsukurun da.", en="…WE ^MAKE IT UP.", gra="spokojnie, jakby to było oczywiste"),
    dict(id="g025", kto="rudy", jp="これ…赤い！", rom="Kore… akai!", en="IT'S… ^RED!", gra="odkrycie"),
    dict(id="g026", kto="czarny", jp="…糸。", rom="…Ito.", en="…^THREAD.", gra="cicho, dopowiada; dokładnie tak będzie potem w strzale"),
    dict(id="g027", kto="bracia", jp="…赤い糸！！", rom="…Akai ito!!", en="^RED ^THREAD!!", gra="obaj naraz, wrzask na cały karton"),
    dict(id="g028", kto="rudy", jp="でも…間に合わなかったら？", rom="Demo… ma ni awanakattara?", en="BUT… WHAT IF / YOU'RE ^LATE?", gra="pierwszy raz ciszej, naprawdę się boi"),
    dict(id="g029", kto="czarny", jp="先に跳べ。…おれは、そこにいる。", rom="Saki ni tobe. …Ore wa, soko ni iru.", en="JUMP ^FIRST. / …I'LL ^BE ^THERE.", gra="najważniejsze zdanie filmu: bez namysłu, spokojnie, pewnie"),
    dict(id="g030", kto="rudy", jp="赤い！！", rom="Akai!!", en="^RED!!", gra="okrzyk bojowy, w locie urywa go błoto"),
    dict(id="g031", kto="czarny", jp="糸ーっ！！", rom="Itō!!", en="^THREAD!!", gra="dopiero przy samym kopnięciu, pełną piersią"),
    dict(id="g032", kto="rudy", jp="赤い！！", rom="Akai!!", en="^RED!!", gra="pewny siebie, na boisku"),
    dict(id="g033", kto="czarny", jp="糸ーっ！！", rom="Itō!!", en="^THREAD!!", gra="przy kopnięciu"),
    dict(id="g034", kto="trybuny_a", jp="赤い！！", rom="Akai!!", en="^RED!!", gra="połowa trybun, wszyscy razem"),
    dict(id="g035", kto="trybuny_b", jp="糸ーっ！！", rom="Itō!!", en="^THREAD!!", gra="druga połowa trybun, przy kopnięciu"),
    dict(id="g036", kto="rudy", jp="兄ちゃん、まだ0点だよ！", rom="Niichan, mada zero ten da yo!", en="YOU HAVE / ^ZERO ^GOALS!", gra="odkrył to w tej chwili i jest wstrząśnięty"),
    dict(id="g037", kto="czarny", jp="…おれは、パスするだけ。", rom="…Ore wa, pasu suru dake.", en="…I ^JUST ^PASS.", gra="wzrusza ramionami, nieśmiało"),
    dict(id="g038", kto="golab", jp="決勝。日曜日。…相手は、王者だ。", rom="Kesshō. Nichiyōbi. …Aite wa, ōja da.", en="THE FINAL. SUNDAY. / …THE ^CHAMPIONS.", gra="jak zawsze; tylko ślimak na jego głowie chowa się do skorupy"),
    # ------------------------------------------------------------------ CZĘŚĆ 2
    dict(id="g039", kto="mlody_nine", jp="泥は…専門外でして。", rom="Doro wa… senmongai deshite.", en="WE DON'T DO… / ^MUD.", gra="bardzo elegancko, z obrzydzeniem"),
    dict(id="g040", kto="kaczorek", jp="パドルズ対、チャンピオンズだーっ！！", rom="Padoruzu tai, chanpionzu dā!!", en="^PUDDLES… / AGAINST ^CHAMPIONS!!", gra="komentator życia, ma sześć lat i marchewkę"),
    dict(id="g041", kto="golab", jp="三引く二は。", rom="San hiku ni wa.", en="THREE MINUS ^TWO…", gra="jak nauczyciel, bez złości"),
    dict(id="g042", kto="puddles", jp="…いち…。", rom="…Ichi…", en="…IS ^ONE.", gra="smutny chórek"),
    dict(id="g043", kto="rudy", jp="赤い！！", rom="Akai!!", en="^RED!!", gra="w locie nad głowami"),
    dict(id="g044", kto="czarny", jp="糸ーっ！！", rom="Itō!!", en="^THREAD!!", gra="przy kopnięciu"),
    dict(id="g045", kto="mlody_nine", jp="…黒いほうを、止めなさい。", rom="…Kuroi hō o, tomenasai.", en="…STOP THE / ^BLACK ONE.", gra="cicho; jedyny, który zrozumiał"),
    dict(id="g046", kto="kaczorek", jp="あと十秒ーっ！！", rom="Ato jūbyō!!", en="^TEN ^SECONDS!!", gra="przekrzykuje burzę"),
    dict(id="g047", kto="rudy", jp="赤い！！", rom="Akai!!", en="^RED!!", gra="z całkowitym zaufaniem"),
    dict(id="g048", kto="czarny", jp="…糸。", rom="…Ito.", en="…^THREAD.", gra="przez zęby, z bólu prawie bez głosu, ale dotrzymuje słowa"),
    dict(id="g049", kto="kaczorek", jp="2対1！！パドルズの、勝ちーっ！！", rom="Ni tai ichi!! Padoruzu no, kachī!!", en="^TWO–^ONE!! / PUDDLES ^WIN!!", gra="traci głos ze szczęścia"),
    dict(id="g050", kto="rudy", jp="兄ちゃん！見た！？", rom="Niichan! Mita!?", en="BROTHER! / DID YOU ^SEE?!", gra="ze szczytu sterty, śmieje się"),
    dict(id="g051", kto="czarny", jp="…ああ。見てた。", rom="…Ā. Miteta.", en="…I ^SAW.", gra="z uśmiechem, ukrywa ból"),
    dict(id="g052", kto="golab", jp="サッカーは禁止。…三か月。", rom="Sakkā wa kinshi. …Sankagetsu.", en="NO FOOTBALL. / …^THREE ^MONTHS.", gra="ciszej niż zwykle"),
    dict(id="g053", kto="rudy", jp="じゃあ、ぼくもやらない！", rom="Jā, boku mo yaranai!", en="THEN I'M NOT / PLAYING ^EITHER!", gra="natychmiast, z całego serca"),
    dict(id="g054", kto="mlody_nine", jp="王者のチームに、空きは…ひとつ。", rom="Ōja no chīmu ni, aki wa… hitotsu.", en="THE CHAMPIONS HAVE / ^ONE ^SPOT.", gra="uprzejmie; sam nie lubi tej wiadomości"),
    dict(id="g055", kto="rudy", jp="…ひとつ？", rom="…Hitotsu?", en="…^ONE?", gra="patrzy na dwa ucha kubka"),
    dict(id="g056", kto="mlody_nine", jp="その席は、あな…", rom="Sono seki wa, ana…", en="IT'S FOR—", gra="zaczyna mówić „twoje”, do czarnego; urwane w pół słowa"),
    dict(id="g057", kto="czarny", jp="こいつのだ。", rom="Koitsu no da.", en="FOR ^HIM.", gra="natychmiast, wchodzi mu w słowo"),
    dict(id="g058", kto="rudy", jp="やだ！ここが、うちだもん！", rom="Yada! Koko ga, uchi da mon!", en="NO! / THIS IS ^HOME!", gra="przez zęby, trzyma się kartonu"),
    dict(id="g059", kto="czarny", jp="おれたち、何を描いた？", rom="Oretachi, nani o kaita?", en="WHAT DID WE ^DRAW?", gra="łagodnie"),
    dict(id="g060", kto="rudy", jp="…チャンピオン。", rom="…Chanpion.", en="…^CHAMPIONS.", gra="pociąga nosem"),
    dict(id="g061", kto="czarny", jp="お前が、一番だ。…だから、行け。", rom="Omae ga, ichiban da. …Dakara, ike.", en="YOU'RE THE ^BEST. / …SO ^GO.", gra="pierwsza część ciepła, „idź” twardo, żeby samemu nie pęknąć"),
    dict(id="g062", kto="rudy", jp="兄ちゃんも、いっしょじゃなきゃ、やだ！", rom="Niichan mo, issho ja nakya, yada!", en="NOT WITHOUT ^YOU!", gra="płacze na dobre"),
    dict(id="g063", kto="czarny", jp="これが、お前。…これが、おれ。", rom="Kore ga, omae. …Kore ga, ore.", en="THAT'S ^YOU. / …THAT'S ^ME.", gra="cicho, każde słowo z jedną kreską na koszulce"),
    dict(id="g064", kto="czarny", jp="先に、跳べ。", rom="Saki ni, tobe.", en="JUMP ^FIRST.", gra="te same słowa co o północy, tylko wolniej"),
    dict(id="g065", kto="rudy", jp="…兄ちゃん、いる？", rom="…Niichan, iru?", en="…AND YOU'LL ^BE THERE?", gra="ledwo słychać"),
    dict(id="g066", kto="czarny", jp="…そこに、いる。", rom="…Soko ni, iru.", en="^I'LL ^BE ^THERE.", gra="uśmiecha się, głos mu nie drży aż do ostatniej sylaby"),
    dict(id="g067", kto="kotek", jp="赤い！！", rom="Akai!!", en="^RED!!", gra="dorosły głos, to samo zaufanie; odpowiada mu tylko echo"),
    dict(id="g068", kto="kotek", jp="跳んだ。…兄さんは、来なかった。", rom="Tonda. …Niisan wa, konakatta.", en="I JUMPED. / …HE ^NEVER ^CAME.", gra="bez pretensji, i to jest najsmutniejsze"),
    dict(id="g069", kto="pingwin", jp="いま、いるよ。", rom="Ima, iru yo.", en="HE'S HERE ^NOW.", gra="po prostu; to samo słowo co w obietnicy brata"),
    dict(id="g070", kto="goryl", jp="…え、なに？", rom="…E, nani?", en="…^WHAT?", gra="przez łzy, widzi, że tamci dwaj coś wiedzą"),
    dict(id="g071", kto="nine_golab", jp="何でもない。", rom="Nandemo nai.", en="^NOTHING.", gra="obaj naraz, za szybko"),
    # ------------------------------------------------------------------ CZĘŚĆ 3
    dict(id="g072", kto="pingwin", jp="すみませーん。…なんで、来なかったの？", rom="Sumimasēn. …Nande, konakatta no?", en="EXCUSE ME. / …WHY DIDN'T YOU ^COME?", gra="grzecznie, prosto w sedno"),
    dict(id="g073", kto="siodemka", jp="…もう寝ろ、2番。", rom="…Mō nero, niban.", en="…GO TO ^SLEEP, ^TWO.", gra="nie odwraca się; ale zna jego numer"),
    dict(id="g074", kto="siodemka", jp="向かってた。…ずっとな。", rom="Mukatteta. …Zutto na.", en="I WAS ON MY WAY. / …THE ^WHOLE ^TIME.", gra="pierwszy raz bez pancerza"),
    dict(id="g075", kto="czarny", jp="追いつく。…約束だ。", rom="Oitsuku. …Yakusoku da.", en="I'LL ^CATCH ^UP. / …I ^PROMISE.", gra="do rysunku na ścianie; sam"),
    dict(id="g076", kto="pingwin", jp="一歩！…ぼくと、いっしょ！", rom="Ippo! …Boku to, issho!", en="^ONE ^STEP! / …LIKE ^ME!", gra="z offu, zachwycony"),
    dict(id="g077", kto="czarny", jp="点、決めたいやつ？", rom="Ten, kimetai yatsu?", en="WHO WANTS / TO ^SCORE?", gra="zmęczony, ubłocony i uśmiechnięty"),
    dict(id="g078", kto="komentator", jp="7番、ゴールはゼロ！パスは…全部だーっ！！", rom="Nanaban, gōru wa zero! Pasu wa… zenbu dā!!", en="GOALS BY SEVEN: ^ZERO! / PASSES: …^ALL ^OF ^THEM!!", gra="najpierw współczująco, potem sam nie wierzy"),
    dict(id="g079", kto="sedzia", jp="…十人しか、いないけど。", rom="…Jūnin shika, inai kedo.", en="…YOU'RE ONLY ^TEN.", gra="zaspany nastolatek, zero emocji"),
    dict(id="g080", kto="siodemka", jp="11番は、留守だ。", rom="Jūichiban wa, rusu da.", en="^ELEVEN'S ^AWAY.", gra="jakby brat wyszedł na chwilę po mleko"),
    dict(id="g081", kto="pingwin", jp="11番に、勝つためだ！", rom="Jūichiban ni, katsu tame da!", en="YOU TRAINED / TO ^BEAT HIM!", gra="wydaje mu się, że wszystko zrozumiał"),
    dict(id="g082", kto="siodemka", jp="違う。…もう一度、いっしょにやるためだ。", rom="Chigau. …Mō ichido, issho ni yaru tame da.", en="NO. …TO PLAY ^WITH HIM. / ^AGAIN.", gra="cicho, patrzy na drugą stronę dachu"),
    dict(id="g083", kto="dziewiatka", jp="あの席の話は、しないのか。", rom="Ano seki no hanashi wa, shinai no ka.", en="TELL HIM ABOUT / THE ^SPOT.", gra="z cienia, aksamitnie, ale poważnie"),
    dict(id="g084", kto="siodemka", jp="…しない。", rom="…Shinai.", en="…^NO.", gra="twardo"),
    dict(id="g085", kto="mlody_nine", jp="席は、ひとつ。…あなたのです。", rom="Seki wa, hitotsu. …Anata no desu.", en="ONE SPOT. / …IT'S ^YOURS.", gra="z szacunkiem; dokańcza „twoje”, które w g056 urwał mu czarny"),
    dict(id="g086", kto="czarny", jp="え、…おれの？", rom="E, …ore no?", en="…^MINE?", gra="nikt nigdy mu nic takiego nie powiedział"),
    dict(id="g087", kto="mlody_nine", jp="シュートは誰でも打てる。…あのパスは、君だけだ。", rom="Shūto wa dare demo uteru. …Ano pasu wa, kimi dake da.", en="ANYONE CAN SHOOT. / ^NOBODY ^PASSES LIKE THAT.", gra="pierwszy raz bez elegancji, po prostu szczerze"),
    dict(id="g088", kto="czarny", jp="…あいつを取って。点、決めるから。", rom="…Aitsu o totte. Ten, kimeru kara.", en="…TAKE ^HIM. / HE ^SCORES.", gra="te same słowa co kiedyś do trenera, tylko ciszej"),
    dict(id="g089", kto="pingwin", jp="おにいさんの、席だったの！？", rom="Oniisan no, seki datta no!?", en="IT WAS ^YOUR ^SPOT?!", gra="oburzenie, żal i zachwyt naraz; te same słowa, które w g104 utnie gwizdek"),
    dict(id="g090", kto="golab", jp="…ノートも、な。", rom="…Nōto mo, na.", en="…THE ^NOTEBOOK, TOO.", gra="wystaje mu sam dziób; przyznaje się"),
    dict(id="g091", kto="pingwin", jp="伝書バトだ！", rom="Densho bato da!", en="YOU'RE A / ^CARRIER ^PIGEON!", gra="olśnienie"),
    dict(id="g092", kto="golab", jp="…監督だ。", rom="…Kantoku da.", en="…I'M A ^COACH.", gra="urażony po raz pierwszy w serialu"),
    dict(id="g093", kto="siodemka", jp="…俺は、パスするだけだ。", rom="…Ore wa, pasu suru dake da.", en="…I ^JUST ^PASS.", gra="to samo wzruszenie ramionami co w dzieciństwie; największe wyznanie w serialu"),
    dict(id="g094", kto="pingwin", jp="言ってくるーっ！！", rom="Itte kurū!!", en="I'LL ^TELL ^HIM!!", gra="już w biegu"),
    dict(id="g095", kto="siodemka", jp="言うな。…あいつ、わざと負ける。", rom="Iu na. …Aitsu, waza to makeru.", en="DON'T. / …HE'D LET ME ^WIN.", gra="zna brata lepiej niż siebie"),
    dict(id="g096", kto="siodemka", jp="明日は…本物の11番が、見たい。", rom="Ashita wa… honmono no jūichiban ga, mitai.", en="TOMORROW… I WANT / THE ^REAL ^ELEVEN.", gra="prosi; pierwszy raz o coś dla siebie"),
    dict(id="g097", kto="pingwin", jp="…屋根つきの、一だ！", rom="…Yane tsuki no, ichi da!", en="…A ONE WITH / A ^ROOF!", gra="przez łapki zakrywające dziób"),
    dict(id="g098", kto="siodemka", jp="…あいつ、覚えてるのか。", rom="…Aitsu, oboeteru no ka.", en="…HE ^REMEMBERS?", gra="głos mu się prawie łamie"),
    dict(id="g099", kto="kotek", jp="俺が、置いていった。…だから今日は、勝たせてやる。", rom="Ore ga, oite itta. …Dakara kyō wa, katasete yaru.", en="I LEFT HIM. …SO TODAY, / I'LL LET HIM ^WIN.", gra="spokojnie, zadowolony ze swojej decyzji"),
    dict(id="g100", kto="goryl", jp="2番？…だいじょうぶか？", rom="Niban? …Daijōbu ka?", en="TWO? / …YOU ^OKAY?", gra="szczera troska"),
    dict(id="g101", kto="pingwin", jp="むーーーっ！！", rom="Mūū!!", en="^MMMMMH!!", gra="z zamkniętym dziobem, zaraz pęknie"),
    dict(id="g102", kto="komentator", jp="決勝の相手は…パドルズーっ！！", rom="Kesshō no aite wa… Padoruzū!!", en="THE FINAL… / ^THE ^PUDDLES!!", gra="głos mu się łamie: to drużyna jego dzieciństwa"),
    dict(id="g103", kto="urzednik", jp="十名。…こちらも、十名？", rom="Jūmei. …Kochira mo, jūmei?", en="TEN. / …AND ^TEN?", gra="liczy, bo musi; coś mu się nie zgadza"),
    dict(id="g104", kto="pingwin", jp="11番！あの席は、おにいさんの…", rom="Jūichiban! Ano seki wa, oniisan no…", en="ELEVEN! / IT WAS ^HIS ^SP—", gra="wybucha; ucina go gwizdek"),
]
KTO = dict(siodemka="NOWY: starszy brat kotka, młody, niski, spokojny, mówi mało; pod spodem ciepło", czarny="NOWY: ten sam aktor jako dziecko, spokojny i łagodny", rudy="kotek jako dziecko: ten sam aktor, wyżej, gada bez przerwy", mlody_nine="Nine jako dziecko, bardzo elegancki",
           kaczorek="komentator jako dziecko", szop="NOWY: wielki, chropowaty, wesoły", puddles="chórek: mamut, trzy głowy, ośmiorniczka", bracia="rudy i czarny naraz", nine_golab="Nine i gołąb naraz", trybuny_a="połowa trybun", trybuny_b="druga połowa trybun", druzyna="chór naszej drużyny",
           narrator="jak w odcinkach 1–5", pingwin="jak dotąd", kotek="jak dotąd", goryl="jak dotąd", golab="jak dotąd", dziewiatka="jak dotąd", urzednik="jak dotąd", komentator="jak dotąd", sedzia="jak w odcinku 4")

NAGRANE = dict(g001=52, g002=20, g003=22, g004=62, g005=18, g006=33, g007=24, g008=30, g009=21, g010=45, g011=72, g012=75, g013=29, g014=80, g015=52, g016=69, g017=47, g018=21, g019=56, g020=53, g021=37, g022=58, g023=60, g024=45, g025=33, g026=17, g027=38, g028=50, g029=67, g030=20, g031=25, g032=20, g033=25, g034=23, g035=25, g036=51, g037=46, g038=78, g039=48, g040=56, g041=37, g042=26, g043=20, g044=25, g045=45, g046=36, g047=20, g048=28, g049=61, g050=37, g051=34, g052=65, g053=38, g054=65, g055=27, g056=36, g057=25, g058=49, g059=53, g060=46, g061=74, g062=70, g063=62, g064=40, g065=38, g066=38, g067=21, g068=74, g069=30, g070=30, g071=23, g072=75, g073=33, g074=46, g075=56, g076=48, g077=45, g078=90, g079=60, g080=49, g081=51, g082=73, g083=46, g084=21, g085=58, g086=24, g087=76, g088=64, g089=49, g090=28, g091=29, g092=23, g093=60, g094=29, g095=57, g096=78, g097=43, g098=55, g099=88, g100=46, g101=30, g102=65, g103=53, g104=62)
DL = {g["id"]: NAGRANE.get(g["id"]) or PL.szacuj(g["rom"]) for g in GLOSY}

PLAN = """
== lampa6 lampa6
| KADR 0: koniec odcinka 5 i pierwsza klatka tego filmu. Ostatnia lampa, krąg światła; czarny kot stoi o krok od kotka, nikt nie słyszał, jak podszedł
! PSTRYK  zapala się lampa
8
g001
8
| Siódemka patrzy w dół: mały macha do niego całym skrzydłem
g002
! usmiech  kącik pyszczka Siódemki idzie w górę na cztery klatki, tak że prawie nikt tego nie widzi
12
| Zbliżenie: prawa łapa owinięta wyblakłą wełną; Siódemka przesuwa ją w cień, kotek to widzi
! lapa
26
| Cała drużyna, głowa nad głową, wszystkie oczy okrągłe
g003
4
| Siódemka już wychodzi z kręgu światła; lekko utyka na tę samą łapę
g004
10
| Goryl chowa się za małym; mały patrzy za odchodzącym
g005
4
g006
10
== tytul6 -
| Czerwona wstęga szalika przecina ekran i napina się: THE LAST PASS
! TYTUL  plansza odcinka
6
g007
! peka  wstęga pęka w połowie
15
== dach6 dach6
| Dach stadionu, noc, śnieg: kotek siedzi sam na krawędzi, mały przychodzi i siada o jedną łapę dalej (kadr z pagórka z odcinka 3, role odwrócone)
20
! plop  mały siada
12
g008
6
g009
4
| Zbliżenie na ogon: napuszony jak szczotka do butelek; obaj na niego patrzą, kotek przykrywa go łapą
! ogon
32
| Dwa profile, między nimi pada śnieg
g010
32
g011
10
| Kamera spada razem z jednym płatkiem śniegu
! platek
16
== bloto6 lato6
| Płatek dotyka kałuży, a kałuża jest już letnia: CHLUP prosto w obiektyw
! CHLUP
22
| Dwa zupełnie brązowe kociaki na środku kałuży, przed nimi pięć wielkich szopów; nie widać, który kociak jest który
g012
6
! kich  jeden kicha, błoto z niego spada: rudy
16
! otrzas  drugi się otrząsa: czarny; widać jeden długi, czerwony szalik na obu
20
| Czarny podaje, nie patrząc, między nogami dwóch szopów; rudy jedzie na brzuchu przez całą kałużę
! podanieA
36
! GOLA  kopnięcie; kalosze zostają w błocie
18
| Bramka z patyków skrzypi i się przewraca; bracia stawiają ją razem, jeden za jeden słupek, drugi za drugi
! padaA
40
g013
4
| Z góry: gol, bramka pada, gol, bramka pada; szopy leżą w błocie, jeden bije brawo
! GOLB  drugi gol
!+34 GOLC  trzeci gol
4
g014
14
== trener6 lato6
| Kamera cofa się znad boiska za płot, a tam w kałuży po kostki stoi gołąb z gwizdkiem; na głowie ślimak, z dzioba kap, kap, kap; nikt nie wie, od kiedy
! kap  pierwsza kropla, następne co 12
42
| Czarny wypycha brata do przodu obiema łapami
g015
6
| Gołąb, zero ruchu; tylko ślimak na jego głowie odwraca się do czarnego
g016
8
| Czarny ogląda się za siebie: nikogo; powoli pokazuje łapą na siebie; gołąb kiwa głową, raz
! ja  pokazuje na siebie
30
! kiwa  gołąb kiwa
20
| Gołąb zamyka notatnik; bracia razem w kadrze
g017
4
g018
8
| Gołąb odchodzi, nie odwraca głowy
g019
6
| W notatniku jedno działanie: 1 + 1 = 11, nad jedynkami głowy obu braci; obok postrzępiony brzeg, jednej kartki brakuje
! notes
30
== koszulki6 lato6
| Karton LOST & FOUND: lecą z niego dwie ostatnie granatowe koszulki i spadają kociakom na głowy; za duże, sięgają do połowy ud
! koszulki
30
g020
6
| Rudy obraca się w za dużej koszulce i pokazuje łapą na brata
g021
8
| Pierwsze krople; czarny bez słowa wyciąga łapę nad głową brata
! krople
26
| Na płocie ich cień: kreska z daszkiem
! cien7
12
g022
22
== kartka6 deszcz6
| Wieczór po deszczu, ciepłe okienko w kartonie; wiatr przykleja rudemu do pyszczka starą kartkę
! wiatr
12
! plask  kartka na pyszczku
18
| Kartka z bliska: dwa koty, piłka, jedna czerwona kreska; dół oderwany; NEEDS TWO
! kartka
36
| Obaj nad kartką, głowa przy głowie; czarny odwraca ją na drugą stronę, szuka dołu
g023
8
g024
10
== karton6 karton6
| Karton od środka, latarka: na ścianie rysunek CHAMPIONS, w dziurze w suficie gwiazdy; rudy jedzie pazurem po czerwonej kresce na kartce
! kreska
30
| Pazur zjeżdża z kartki i jedzie dalej po szaliku, który mają na sobie obaj
! szalik  ta sama czerwień
24
g025
8
g026
12
| Cisza, obaj patrzą na siebie; potem zrywają się naraz, sufit kartonu podskakuje
16
g027
12
== polnoc6 polnoc6
| Boisko, dwunasta w nocy, gwiazdy w kałużach; bracia stoją naprzeciwko siebie, między nimi szalik
g028
8
| Zbliżenie na czarnego; odpowiada od razu
g029
14
| Próba pierwsza: rudy skacze, plask, buzią w błoto
g030
8
! plaskA
12
| Próba druga: obaj leżą związani szalikiem jak paczka i mrugają
! paczka
26
| Próba trzecia: rudy skacze i zamyka oczy; świat szarzeje, czerwona zostaje tylko nitka; piłka jedzie po niej jak koralik
! SKOK6
8
! szarzeje
20
! koralik  podanie
22
| Kopnięcie, równo ze słowem
! STRZAL6
g031
4
| Szeroko: czerwona kreska leci przez czarne boisko i zawiązuje na bramce z patyków kokardę; kolory wracają
! KOKARDA6
24
! pada6  bramka chwilę stoi, potem się przewraca; szopy na płocie biją brawo
30
== droga6 lato6
| Mecz pierwszy, trybuny: trzy szopy i wiadro; rudy w locie
g032
4
| Kopnięcie; bramkarz zawiązany w kokardę
! STRZALd1
g033
10
| Mecz drugi, prawdziwe ławki; bramkarz znowu w kokardzie
! STRZALd2
24
| Mecz trzeci: wołają całe trybuny, jedna połowa
g034
4
| Bramkarz czeka w pudełku na prezent i wzdycha; druga połowa trybun
! STRZALd3
g035
12
| Bracia wracają drogą w zachodzie słońca; rudy liczy na pazurach
g036
6
g037
10
| Nad nimi staje gołąb; za nim ciemnieje niebo
g038
6
! GRZMOT  koniec części 1
12
== mecz6 lato6>burza6:0.45
| Na boisko wchodzą młodzi mistrzowie, biali jak śnieg, i rozwijają przed sobą dywan; dywan kończy się tuż przed kałużą
! dywan
36
| Młody Nine unosi łapkę nad błotem
g039
6
| Robi krok, jedzie na brzuchu przez pół boiska i wstaje, jakby tak miało być
! slizg
38
| Kaczorek na płocie, marchewka jak mikrofon
g040
6
| Z trzech ogonów młodego Nine robi się trzech jego i trzy piłki naraz; mamut łapie jedną trąbą, ośmiorniczka drugą, trzecia wpada
! TRZECH
28
! GOL01  0:1
14
| Gołąb liczy przy płocie; trzy głowy szczeniaka i reszta stoją smutni
g041
4
g042
8
| Kontratak: trzy głowy kopią w trzy strony, osiem kaloszy rozpędza błoto, mistrzowie są brązowi i podają już do przeciwników
! MLYN
50
| Rudy wybija się w górę, szalik się rozwija
g043
6
| Rudy fruwa na szaliku nad głowami mistrzów, wszyscy się schylają
! mlot
30
| Kopnięcie, równo ze słowem
! STRZAL11
g044
4
| Kokarda, bramka z patyków się przewraca: 1:1
! GOL11
34
| Wszyscy rzucają się na rudego; tylko młody Nine patrzy gdzie indziej
16
g045
12
== podanie6 burza6
| Burza: deszcz leci w poprzek, bramka trzeszczy; kaczorek trzyma się płotu
g046
4
| Rudy zamyka oczy i skacze pierwszy; szalik rozwija się za nim
g047
8
| Mistrzowie rzucają się na czarnego; mija jednego, mija drugiego
! mija1
18
! mija2
16
! TRZASK  łapa wpada w dziurę pod błotem; może to patyk
8
| Wszystko zwalnia i szarzeje: czarny leży, krok od niego, w kałuży, stoi piłka
! zwalnia
40
| Wysoko nad nim wisi w deszczu brat, uśmiechnięty, z zamkniętymi oczami; łączy ich tylko czerwona nitka
! wisi
42
| Czarny patrzy na łapę. Na brata. Na łapę
! patrzy
46
| Zbliżenie: zęby, oczy jak lód
g048
4
| Kopie tą łapą; zupełna cisza, piłka jedzie po nitce jak koralik przez cały deszcz
! PODANIE
52
| Prosto pod łapę rudego; dźwięk i kolory wracają naraz
! STRZAL21
14
| Czerwona nitka owija bramkę i zaciska kokardę; bramka z patyków się przewraca
! GOL21  2:1
30
| Kaczorek wpada z płotu w błoto i mówi dalej
g049
6
| Cała drużyna na rudym, rudy na samym szczycie sterty
g050
10
| Czarny oparty o słupek, na trzech łapach, w błocie po uszy; uśmiecha się
g051
16
| Wszyscy patrzą na strzelca. Jeden patrzy na tego, kto podał: gołąb biegnie
! BIEGNIE  raz w całym serialu
44
== jedno6 karton6
| Wieczór, deszcz bębni o karton; blaszany kubek z dwoma uszami, każdy brat trzyma jedno; łapa czarnego w bandażu
! bebni
30
g052
6
| Rudy zrywa się z miejsca
g053
12
| Pod klapę zagląda parasol, pod nim młody Nine i biała koszulka na wieszaku
! parasol
20
g054
8
| Dwaj bracia i kubek między nimi
g055
6
| Młody Nine otwiera pyszczek
g056
-6
| Czarny, natychmiast
g057
10
| Nine zamyka pyszczek; patrzy na czarnego o sekundę za długo
! zadlugo
30
== szalik6 rano6
| Świt: rudy trzyma się kartonu wszystkimi pazurami, czarny ciągnie go za nogę; jadą po błocie razem: kociak, kociak i karton
! ciagnie
28
g058
14
| Czarny puszcza, siada obok i pokazuje rysunek na ścianie kartonu
g059
10
| Rudy pociąga nosem
g060
8
| Dwaj, głowa przy głowie
g061
6
g062
10
| Biała koszulka bez numeru; pazur umoczony w błocie rysuje jedną kreskę, potem drugą
! kreska1
12
g063
!-22 kreska2  druga kreska przy słowie „ja”
10
| Wciąga mu ją przez głowę; rudemu trzęsie się broda
! koszulka11
24
g064
14
| Zbliżenie na rudego
g065
12
| Zbliżenie na czarnego
g066
8
| Przytulają się tak mocno, że nie widać, gdzie kończy się jeden, a zaczyna drugi
! przytul
46
| Wzgórze: rudy idzie pod górę obok Nine'a; szalik, który obaj trzymają w łapach, rozwija się coraz dalej, aż się napina
! idzie6
40
! NAPINA  obaj stają
16
| Rudy się odwraca; czarny uśmiecha się do niego i przegryza wełnę
20
! GRYZIE
10
| Czerwony koniec odlatuje pod górę jak ptak; w kałuży zostaje stara kartka: NEEDS TWO
! odlatuje
46
== nikt6 szary6
| Szary stadion z odcinka 3, konfetti, puste trybuny; kotek w białej jedenastce zamyka oczy i skacze
! SKOKn
8
g067
4
| Rzuca przed siebie koniec szalika; szalik leci w puste miejsce
! echo1
22
! echo2
18
| Szalik opada na trawę, kotek ląduje sam; obok puchar z dwoma uszami, trzyma go za jedno
! opada
42
== komin6 dach6
| Dach, noc: kotek i mały obok siebie
g068
12
g069
12
| Za kominem podsłuchuje cała drużyna; goryl płacze fontannami; Nine'owi stają dęba wszystkie ogony, gołębiowi spada pióro
! komin
20
g070
4
g071
10
| Kamera płynie po obręczy dachu aż na drugą stronę: tam, plecami do nas, siedzi czarny kot i zwija w łapach swoją połowę szalika
! obrecz  koniec części 2
58
== druga_strona dach6
| Z góry: okrąg dachu, dwie kropki i jedna wędrująca kropka między nimi; tup, tup, tup
! tup  pierwszy krok, następne co 5
38
| Siódemka od tyłu; mały staje za nim
g072
8
g073
10
| Mały już siedzi obok; przykłada przegryziony koniec swojego szalika do przegryzionego końca jego: złote paski schodzą się co do nitki, a w tym miejscu wełna znowu jest czerwona
! pasuje
40
| Zbliżenie na Siódemkę; powoli wysuwa z cienia prawą łapę
! lapa2
12
g074
18
== sam6 rano6
| Ten sam świt, zostajemy na dole: czarny kociak macha i się uśmiecha; macha
! macha
40
| Wzgórze jest puste; uśmiech gaśnie dopiero teraz
! gasnie
44
== miski6 karton6
| Z przyzwyczajenia nalewa mleko do dwóch misek; patrzy na drugą
! mleko1
18
! mleko2
28
| Siada pod rysunkiem i kładzie łapę na rudym kocie z kredki
! dotyka
16
g075
16
== trening6 deszcz6
| Owija chorą łapę swoim kawałkiem szalika, wychodzi na deszcz i kopie; piłka toczy się o jeden krok
! owija
22
! pofT  pof, jeden krok
14
g076
8
| Kuśtyka do piłki, pof; kuśtyka, pof; deszcz, śnieg, słońce, deszcz, a wełna na łapie blaknie
! seria  kopnięcia coraz mocniejsze i coraz częstsze: po 0, 22, 41, 57, 70, 81, 90, 97 klatkach
104
| Kałuża się rozstępuje, piłka wylatuje z kadru
! BUM
30
== kaluze6 lato6
| THE PUDDLES bez braci: mamut dłubie w błocie, trzy głowy płaczą na trzy głosy, osiem kaloszy wisi na sznurku; piłka wtacza się i staje mamutowi pod nogą
! wtacza
46
| Czarny kociak, ubłocony po uszy, uśmiecha się
g077
8
| On podaje, oni strzelają: mamut; każda głowa po golu; ośmiornica osiem; stadiony coraz większe, granatowa koszulka coraz mniej za duża
! Gmamut
16
! Gglowy
20
! Gosiem
24
| Komentator, papiery w powietrzu
g078
8
| Sędzia liczy drużynę; obok Siódemki, już dorosłego, jedno wolne miejsce
g079
4
g080
14
== razem6 dach6
| Dach: mały zrywa się na nogi
g081
8
| Siódemka patrzy na drugą stronę dachu
g082
16
| Z cienia wychodzi Nine; szedł za małym przez cały dach
! nine
12
g083
6
g084
10
== prawda6 deszcz6
| Płot, deszcz, minutę przed tamtą rozmową w kartonie: młody Nine pod parasolem, czarny na trzech łapach
! cofa
10
g085
8
| Zbliżenie na czarnego
g086
8
| Młody Nine, poważnie
g087
8
| Okienko kartonu: rudy poleruje kubek własnym ogonem i śpiewa
! spiewa
40
| Czarny patrzy w okienko, potem na Nine'a
g088
16
== notes6 dach6
| Dach: mały nie może uwierzyć
g089
6
| Zza komina wysuwa się dziób
! dziob
10
g090
6
| Mignięcie z odcinka 1: gołąb rzuca kotkowi notatnik (USE IT.)
! mig
26
| Mały pokazuje skrzydłem na gołębia
g091
4
g092
8
| Siódemka wzrusza ramionami, dokładnie tak jak wtedy, gdy był mały
! wzrusza
8
g093
18
== sekret6 dach6
| Mały już biegnie, czarny ogon łapie go w pasie i nóżki przebierają w powietrzu
g094
! lapie
22
| Siódemka trzyma go przed sobą, oczy w oczy
g095
8
g096
10
| Mały zatyka dziób obiema łapkami i kiwa głową; zaczyna padać mokry śnieg; Siódemka bez zastanowienia wyciąga nad nim łapę
! daszek
34
| Na dachu cień: kreska z daszkiem
g097
10
| Siódemka zastyga
g098
8
| Mały kiwa tak mocno, że śnieg spada mu z czuba; Siódemka odwraca się szybko, a my widzimy jego twarz
! twarz
44
== szatnia6 szatnia6
| Rano, szatnia; na haczyku z siódemką pusto; kotek wiąże but na dwa węzły
! wezel
20
g099
10
| Mały robi się okrągły jak balon
! balon
12
g100
4
g101
8
== tunel6 tunel6
| Tunel, na końcu białe światło; obok staje druga drużyna, cała w granacie: wielki mamut, trzy głowy, osiem kaloszy, ani jednej pary
! staja
42
| Kotek powoli podnosi wzrok i poznaje ich wszystkich; ośmiornica nieśmiało macha
! poznaje
28
g102
8
| Urzędnik liczy po głowach, najpierw jednych, potem drugich
g103
8
| Dwa rzędy z przodu: w naszym puste miejsce z siódemką, w ich z jedenastką; bracia patrzą przed siebie i ruszają w tej samej chwili, z tej samej łapy
! ruszaja
42
== gwizdek6 poludnie
| Światło, ryk stadionu, piłka na środku; mały już nie może
! ryk
10
g104
! GWIZDEK  ucina go w pół słowa
6
== koniec6 -
| Czerń: EPISODE 7: THE MATCH; pod spodem SHOULD TWO TELL HIM?
! KARTA7
64
! pstryk2  lampa; film zaczyna się od nowa
4
"""
SCENY, ZDARZENIA, N = PL.policz(PLAN, DL, GLOSY)
KOLEJ = list(SCENY)
ZD = {n: f for f, n, _ in ZDARZENIA}
CZESCI = [0, SCENY["mecz6"]["od"], SCENY["druga_strona"]["od"], N]  # trzy części: „PART 2” po grzmocie, „PART 3” gdy widać brata po drugiej stronie dachu
POLOWA = CZESCI[1]
KROK = 2.0  # „jeden krok” w studach, jak w odcinkach 4 i 5
TABLICA = [(SCENY["mecz6"]["od"], "0:0"), (ZD["GOL01"], "0:1"), (ZD["GOL11"], "1:1"), (ZD["GOL21"], "2:1")]  # finał z dzieciństwa, THE PUDDLES z lewej; tylko w scenach mecz6 i podanie6
DROGA = [(ZD["STRZALd1"], "3:0"), (ZD["STRZALd2"], "5:0"), (ZD["STRZALd3"], "9:0")]  # trzy mecze po drodze
SERIA = [ZD["seria"] + k for k in (0, 22, 41, 57, 70, 81, 90, 97)]  # kopnięcia czarnego w trening6, od „pof” do huku
SZARE = [(ZD["szarzeje"], ZD["KOKARDA6"]), (ZD["zwalnia"], ZD["STRZAL21"])]  # świat bez koloru, czerwona tylko nitka
WARSTWY, STOI = {}, [(SCENY["tytul6"]["od"], SCENY["tytul6"]["do"]), (SCENY["koniec6"]["od"], SCENY["koniec6"]["do"])]
CZARNE = [(SCENY["koniec6"]["od"], SCENY["koniec6"]["do"])]
CISZA = [(ZD["PODANIE"] + 4, ZD["STRZAL21"] - 2, "podanie chorą łapą"), (ZD["echo2"] + 14, ZD["opada"] + 10, "nikt nie odpowiedział")]  # tu ma być naprawdę cicho; mierzy to ../kontrola.py
OKLADKA = dict(numer="EPISODE 6", wiersze=["THE LAST", "PASS"], jp="最後のパス")


def gdzie(f):  # klatka filmu → (scena, klatka sceny)
    for k, s in SCENY.items():
        if s["od"] <= f < s["do"]:
            return k, f - s["od"]
    return KOLEJ[-1], SCENY[KOLEJ[-1]]["n"] - 1


if __name__ == "__main__":
    PL.tabela(sys.modules["__main__"], sys.argv[1:])
    if not sys.argv[1:]:
        print("części: " + ", ".join("%.1f s" % ((b - a) / KL) for a, b in zip(CZESCI, CZESCI[1:])) + "; nagranych kwestii %d z %d" % (len(NAGRANE), len(GLOSY)))
