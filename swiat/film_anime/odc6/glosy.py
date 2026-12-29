# -*- coding: utf-8 -*-
"""Głosy odcinka 6 (japońskie, 104 kwestie). Te same narzędzia, wzory głosów i charakteryzacja co w odcinkach 3–5 (../odc3/glosy.py wczytane, nie skopiowane); tu są kwestie, sześcioro nowych aktorów, chórki i trybuny.
Rodzina ma być słyszalna: Siódemka to nowy aktor zmieszany z głosem kotka, czarny kociak to ten sam aktor co Siódemka, a rudy kociak to aktor kotka; obaj grają siebie z dzieciństwa („ta sama osoba jako małe dziecko”), a nie są przerobieni z dorosłych.
PYTHONUTF8=1 python -B swiat/film_anime/odc6/glosy.py dlugosci             → słownik NAGRANE do scenariusza: ile klatek trwa każda kwestia
PYTHONUTF8=1 python -B swiat/film_anime/odc6/glosy.py                      → robocze/film_anime6/dzwiek/glosy_surowe.npy (czyta je dzwiek.py), w miejscach z aktualnego scenariusza
PYTHONUTF8=1 python -B swiat/film_anime/odc6/glosy.py czasy                → to samo i nowy glosy.json (kto, od, do, głośność klatka po klatce); uwaga: według niego ruszają się usta
PYTHONUTF8=1 python -B swiat/film_anime/odc6/glosy.py generuj [ile] [folder …] → brakujące podejścia do robocze/film_anime6/glosy_podejscia/
PYTHONUTF8=1 python -B swiat/film_anime/odc6/glosy.py posluchaj            → robocze/film_anime6/dzwiek/glosy_po_kolei.mp3, _opis.txt (sceny z czasami) i .mp4 (to samo z napisami, dźwięk AAC, na telefon): rozmowy po kolei, do odsłuchu"""
import functools, importlib.util, math, os, shutil, subprocess, sys
os.environ.update(ODC="6", OMP_NUM_THREADS="4", OPENBLAS_NUM_THREADS="4")
TU = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [os.path.dirname(TU)]
import odcinek as OD  # noqa: E402  (najpierw odcinek i scenariusz tego odcinka: narzędzia z odcinka 3 biorą potem te same)
import scenariusz as S  # noqa: E402
_p = importlib.util.spec_from_file_location("glosy_odc3", os.path.join(OD.WSP, "odc3", "glosy.py")); G = importlib.util.module_from_spec(_p); _p.loader.exec_module(G); os.environ["ODC"] = "6"
import numpy as np  # noqa: E402
from scipy.io import wavfile  # noqa: E402
from scipy.ndimage import maximum_filter1d, uniform_filter1d  # noqa: E402
from scipy.signal import butter, sosfilt  # noqa: E402
W, K, R, KL = G.W, G.K, G.R, G.KL
assert G.S is S and "film_anime6" in G.POD
_wz = lambda k: os.path.join(G.POD, "wzory", k)
if not os.path.isdir(_wz("")): shutil.copytree(os.path.join(OD.DOM + "/../film_anime5/glosy_podejscia/wzory"), _wz(""))  # głosy znanych postaci: te same wzory co w odcinku 5

# ------------------------------------------------------------------ obsada: nowi aktorzy z przesłuchań (28.12); każdy wzór da się odtworzyć z folderów poniżej
NOWI = dict(siodemka="s4/001", czarny="n4/003", rudy="r4/001", mlody_nine="e2/003", kaczorek="y2/002", szop="o1/005")  # wysokość: 100, 230, 255, 260, 500 i 146 Hz
G.OPIS.update(
    s2="A low-pitched young man's voice, cool and hushed, slightly hoarse, gentle underneath, slow and steady.", o1="A huge, rough street thug's voice, low register, gravelly, hoarse and nasal.",
    p1="A big, gentle, slow little boy's voice, low for a child, nasal and stuffy, good-natured.", p2="A yappy puppy-like little boy's voice, high register, bright, nasal and bouncy.", p3="A shy, bubbly little girl's voice, high register, soft, round and wet.",
    kibic1="A young adult man's voice, mid register, bright, loud and energetic.", kibic2="A middle-aged man's voice, low register, rough and hoarse.", kibic3="A teenage boy's voice, high register, bright and cracking.", kibic4="An adult woman's voice, high register, bright and powerful.",
    kibic5="A young woman's voice, very high register, thin and excited.", kibic6="An older man's voice, low register, thick and loud.", kibic7="A small child's voice, very high-pitched, shrill and happy.", kibic8="A husky adult man's voice, mid-low register, strong chest resonance.")
_S, _C, _R, _Y, _KA, _SZ, _P, _K, _G, _L, _B, _U, _D, _N, _Q, _MM, _SE = ("wzory/" + k for k in ("siodemka", "czarny", "rudy", "mlody_nine", "kaczorek", "szop", "pingwin", "kotek", "goryl", "dama", "golab", "urzednik", "dziewiatka", "narrator", "komentator", "mama", "sedzia"))
_ST, _SG = "渡したな。……あいつに。……決勝で会おう。手加減は、するな。……先に跳べ。俺が、いる。", "A calm older brother of few words hides how much he cares. Low, slow, quiet, unhurried, a hint of warmth under the surface."
_OT, _OG = "子猫が、二匹？　……こっちは、五匹だぞ。……おい。もう一回だ！", "A huge, scruffy bully looks down at two tiny opponents, amused, then secretly has the time of his life. Rough, low, growling."
_YT = "さあ、始まりました！　パドルズ対、王者だーっ！　残り、十秒ーっ！"
_DZ = "The same person as a small child: high, light, childish little-boy voice. "  # dorosły aktor gra siebie z dzieciństwa

G.ROLE.clear(); G.ROLE.update({  # folder: (kwestia z uwagami dla aktora, opis gry, głos: nazwa z OPIS albo wzór „folder/numer”, najwyżej tyle odcinków po 40 ms)
    # ---------------- przesłuchania, z których są wzory
    "s2": (_ST, _SG, "s2", 250), "s4": (_ST, _SG, "wzory/mieszany", 230), "o1": (_OT, _OG, "o1", 190), "y2": (_YT, _DZ + "A tiny duckling plays sports commentator, deadly serious, very fast, squeaky.", _Q, 170),
    "n4": ("先に跳んで。……ぼくが、いるから。……お前が、一番だ。……だから、行け。", _DZ + "Quiet, warm and steady, a small smile, unhurried.", _S, 170), "r4": ("ねえ、兄ちゃん。……間に合わなかったら、どうする？　……もう一回！　もう一回、やろうよ！", _DZ + "Curious, breathless, happy, a little husky, not shouting.", _K, 170),
    "e2": ("泥は、ちょっと……。王者の席は、ひとつだけ。……あの黒いほうを、止めなさい。", "An elegant little prince with a silky, slightly sleepy little-boy voice speaks politely and slowly. Calm, childish, aristocratic.", _D, 210),
    # ---------------- lampa6, tytul6, dach6
    "g001a": ("[low, flat, unreadable]……パスしたな。……あいつに。", "A quiet young man steps out of the dark and states a fact. Low, slow, flat, almost a threat, yet with a hidden trace of pride.", _S, 56),
    "g001b": ("[low, quiet]……パス、したな。……<soft>あいつに。</soft>", "A quiet young man steps out of the dark and states a fact. Low, slow, flat, almost a threat, yet with a hidden trace of pride.", _S, 60),
    "g002a": ("[cheerful, waving]やっほー！", "A tiny child waves at a dangerous-looking stranger as if he were an old friend. Bright, cheerful, fearless.", _P, 20),
    **{"c003" + k: ("[shocked, all at once]<forceful>兄さん！？</forceful>", "A whole team cries out one word together in total disbelief. Short, loud, shocked, rising sharply at the end.", g, 22) for k, g in dict(p=_P, g=_G, l=_L, b=_B, u=_U, d=_D, m=_MM).items()},
    "g004a": ("[low, calm, walking away]決勝は、あしただ。……<emphasis>手を、抜くな。</emphasis>", "A quiet young man is already walking away and does not turn his head. Low, unhurried, an order that is really a request.", _S, 60),
    "g005a": ("<whisper>[terrified]……こわっ。</whisper>", "A huge, tough man hides behind a tiny child and whispers one frightened word. Deep, breathy, comical fear.", _G, 22), "g005b": ("[hushed, terrified]<soft>……こわっ。</soft>", "A huge, tough man hides behind a tiny child and mutters one frightened word. Deep, hushed, comical fear.", _G, 22), "g005c": ("[scared, quiet]こわっ……！", "A huge, tough man is suddenly scared and hides behind a tiny child. Deep, quiet, clear, comical fear.", _G, 22),
    "g005d": ("[scared, hushed]こえぇ……。", "A huge, tough man is suddenly scared and hides behind a tiny child. Deep, quiet, clear, comical fear.", _G, 24), "g005e": ("[scared, hushed]……こわい……。", "A huge, tough man is suddenly scared and hides behind a tiny child. Deep, quiet, clear, comical fear.", _G, 26),
    "g005f": ("[scared, hushed]うわ……。こわっ……。あいつ、こわっ……。", "A huge, tough man is suddenly scared and hides behind a tiny child. Deep, quiet, clearly pronounced, comical fear.", _G, 70),  # samo „kowa” wychodziło niewyraźnie: wycięte z dłuższego zdania
    "g006a": ("[quiet, amazed]……わらってたよ。", "A tiny child has noticed something that nobody else saw. Quiet, amazed, completely certain, soft.", _P, 30),
    "g007a": ("[hushed, calm]第六話。", "A narrator softly opens a new chapter, like the beginning of an old story by the fire. Low, calm, warm, unhurried.", _N, 28),
    "g008a": ("[gentle, quiet]……こわいんだね。", "A tiny child gently says out loud what his big friend is hiding. Soft, kind, simple, no teasing at all.", _P, 32),
    "g009a": ("[curt]<fast>べつに。</fast>", "A cool young man denies something far too quickly. Low, dry, curt, avoiding everyone's eyes.", _K, 18), "g009b": ("[dry, too quick]……べつに。", "A cool young man denies something far too quickly. Low, dry, curt, avoiding everyone's eyes.", _K, 22),
    "g010a": ("[careful, hushed]……いじわる、されたの？", "A tiny child asks a very careful question, afraid of the answer. Hushed, worried, rising at the end.", _P, 40),
    "g011a": ("[quiet]違う。……[very quiet, heavy with guilt]俺が、置いていった。", "A cool young man says out loud for the first time what he has been ashamed of for years. Very quiet, low, slow, honest, no tears.", _K, 64),
    "g011b": ("[quiet, broken]ちがう。……<soft>俺が……置いていった。</soft>", "After a long silence a cool young man confesses his greatest guilt. Barely audible, low, voice almost fails on the last words.", _K, 72),
    "g011c": ("[low, honest, ashamed]違う。……俺が……<emphasis>置いていった。</emphasis>", "A cool young man finally admits that it was his own fault. Low, quiet, steady until the last word, then it sinks.", _K, 68),
    # ---------------- bloto6, trener6, koszulki6
    "g012c": ("[amused, mocking]子猫が、二匹？", "A huge, scruffy street bully looks down at two tiny opponents and grins. Rough, low, growling, amused, rising.", _SZ, 32),  # w jednym nagraniu aktor gubił drugie zdanie, więc są dwa kawałki
    "g012d": ("[growling, amused, incredulous]五人、相手に？", "A huge, scruffy street bully cannot believe what two tiny opponents are asking for. Rough, low, growling, amused, rising.", _SZ, 32),
    "g012e": ("[amused, laughing at them]五人相手に？", "A huge street bully laughs at two tiny opponents. Rough, low, hoarse, clearly pronounced, rising at the end.", _SZ, 32),
    "g013a": ("[ecstatic, out of breath]<forceful>もう一回！！</forceful>", "The happiest, muddiest little boy in the world begs for one more game. High, breathless, laughing, loud.", _R, 26), "g013b": ("[laughing, breathless]もう、いっかい！！", "The happiest, muddiest little boy in the world begs for one more game. High, breathless, laughing, loud.", _R, 28),
    "g014a": ("[warm, remembering]あいつがパスして、俺が決める。……<soft>いつも。</soft>", "A cool young man remembers the best days of his childhood. Low, quiet, close to the microphone, warm, an almost audible smile.", _K, 72),
    "g014b": ("[quiet, close, smiling]あいつが、パスして。俺が、決める。……いつも。", "A cool young man remembers the best days of his childhood. Low, quiet, close to the microphone, warm, an almost audible smile.", _K, 76),
    "g015a": ("[eager, proud]こいつを、とって！　<fast>点、決めるから！</fast>", "A quiet little boy pushes his little brother forward and praises him with all his heart. Quick, eager, bright, very proud.", _C, 50),
    "g015b": ("[quick, pushing him forward]こいつを取って！　点、決めるから！", "A quiet little boy pushes his little brother forward and praises him with all his heart. Quick, eager, bright, very proud.", _C, 50),
    "g016a": ("[deadpan, dry]知ってる。……誰がパスしたかも、見た。", "A dry old coach says the most important thing in a little boy's life as if it were a weather report. Flat, quiet, unhurried.", _B, 62),
    "g017a": ("[curt, dry]あした、六時。……練習だ。", "A tough old coach closes his notebook and gives a short order. Deadpan, dry, curt.", _B, 44),
    "g018a": ("[puzzled, innocent]<fast>どっちが？</fast>", "A little boy honestly does not know which of the two of them is meant. Quick, surprised, innocent, rising.", _R, 20),
    "g019a": ("[deadpan]……半分だけ、取って、どうする。", "A dry old coach answers a silly question without turning his head. Flat, low, matter-of-fact, kind underneath.", _B, 50),
    "g020a": ("[gentle, showing something]じゅういち。……お前と、おれだ。", "A quiet little boy explains a secret to his little brother, pointing with one finger. Soft, slow, gentle, a small proud smile.", _C, 54),
    "g020b": ("[gentle, warm]十一。……おまえと、おれだ。", "A quiet little boy explains a secret to his little brother, pointing with one finger. Soft, slow, gentle, a small proud smile.", _C, 54),
    "g021a": ("[curious, muffled]じゃあ、兄ちゃんのは？", "A little boy with his head stuck in a huge shirt asks a curious question. Bright, quick, rising at the end.", _R, 32),
    "g022a": ("[soft, inventing it]なな。……屋根つきの、いちだ。", "A quiet little boy invents something beautiful for his little brother on the spot. Soft, slow, shy, warm smile.", _C, 56),
    "g022b": ("[soft, smiling]七。……やねつきの、<emphasis>いち</emphasis>だ。", "A quiet little boy invents something beautiful for his little brother on the spot. Soft, slow, shy, warm smile.", _C, 56),
    # ---------------- kartka6, karton6, polnoc6
    "g022c": ("[soft, inventing it]なな。屋根つきの、いちだ。", "A quiet little boy invents something beautiful for his little brother on the spot. Soft, slow, shy, warm smile.", _C, 56), "g022d": ("[soft, slow, shy smile]屋根つきの、いちだ。", "A quiet little boy invents something beautiful for his little brother on the spot. Soft, slow, shy, warm smile.", _C, 42),
    "g023a": ("<whisper>[excited]ひみつの、シュートだ！</whisper>　……[puzzled]つづきは？", "A little boy finds a secret and tries to whisper, but it almost becomes a shout. Then he turns the page and is puzzled.", _R, 58),
    "g023b": ("[excited hush, bursting]ひみつの、シュートだ！　……[confused, small]つづきは？", "A little boy finds a secret and tries to whisper, but it almost becomes a shout. Then he turns the page and is puzzled.", _R, 56),
    "g024a": ("[calm, certain]……おれたちで、作るんだ。", "A quiet little boy says something wonderful as if it were obvious. Soft, calm, sure.", _C, 42),
    "g025a": ("[amazed]これ……<emphasis>赤い！</emphasis>", "A little boy pulls a red thread out of a box and discovers what it means. Hushed at first, then bright with joy.", _R, 34),
    "g026a": ("[quiet]<soft>……いと。</soft>", "A quiet little boy calmly finishes his little brother's thought with one word. Soft, clear, certain.", _C, 20), "g026b": ("[quiet, finishing the thought]……糸。", "A quiet little boy calmly finishes his little brother's thought with one word. Soft, clear, certain.", _C, 20),
    **{"c027" + k: ("[shouting together, joyful]<forceful>赤い、糸！！</forceful>", "Two little brothers shout the name of their secret shot together for the first time. Loud, joyful, proud.", g, 32) for k, g in dict(r=_R, c=_C).items()},
    "g028a": ("[suddenly quiet, worried]でも……間に合わなかったら？", "A little boy suddenly becomes worried in the middle of a game. Small, quiet, uncertain, rising at the end.", _R, 50),
    "g029a": ("[calm, gentle, certain]先に跳べ。……おれは、そこにいる。", "A quiet little boy makes a promise to his little brother without thinking twice. Soft, calm, completely sure, a small smile in the voice.", _C, 60),
    "g029b": ("[quiet, smiling]先に、跳べ。……<emphasis>おれは、そこにいる。</emphasis>", "A quiet little boy makes a promise to his little brother without thinking twice. Soft, calm, completely sure, a small smile in the voice.", _C, 62),
    "g029c": ("[soft, steady]さきにとべ。……おれは……そこに、いる。", "A quiet little boy makes a promise to his little brother without thinking twice. Soft, calm, completely sure, a small smile in the voice.", _C, 66),
    # ---------------- zawołanie strzału: jeden folder na głos, każde użycie to inne podejście (g030, g032, g043 i g031, g033, g044)
    "g030a": ("[battle cry]<forceful>赤い！！</forceful>", "A little boy running at full speed shouts the first word of his secret technique. Loud, bright, fearless, short.", _R, 18), "g030b": ("[shouting with all his might]<forceful>あかい！！</forceful>", "A little boy running at full speed shouts the first word of his secret technique. Loud, bright, fearless, short.", _R, 20),
    "g031a": ("[battle cry]<forceful>糸ーっ！！</forceful>", "A little boy kicks the ball with all his strength and shouts the second word of the secret technique. Explosive, short, sharp attack.", _C, 22), "g031b": ("[shouting at the moment of the kick]<forceful>いとーっ！！</forceful>", "A little boy kicks the ball with all his strength and shouts the second word of the secret technique. Explosive, short, sharp attack.", _C, 22),
    **{"c034" + k: ("[roaring together with the whole crowd]<forceful>赤い！！</forceful>", "A fan in a packed stadium roars one word together with half of the stadium. Loud, rhythmic, ecstatic, short.", "kibic%d" % (n + 1), 20) for n, k in enumerate("abcdefgh")},
    **{"c035" + k: ("[roaring together with the whole crowd]<forceful>いとーっ！！</forceful>", "A fan in a packed stadium roars one word together with half of the stadium. Loud, rhythmic, ecstatic, short.", "kibic%d" % (n + 1), 22) for n, k in enumerate("abcdefgh")},
    # „いと” kaną aktorzy krzyczą jak nazwisko 伊藤 (niżej–wyżej); znak 糸 daje właściwy akcent (wyżej–niżej), więc trybuny nagrane drugi raz
    **{"c035" + k: ("[roaring together with the whole crowd]<forceful>糸ーっ！！</forceful>", "A fan in a packed stadium roars one word together with half of the stadium. Loud, rhythmic, ecstatic, short.", "kibic%d" % (n + 1), 22) for n, k in enumerate("ijklmnop")},
    "g036a": ("[shocked]兄ちゃん、まだ、<emphasis>ゼロ点</emphasis>だよ！", "A little boy looks at the scoreboard and is outraged on behalf of his big brother. Loud, quick, shocked, loving.", _R, 44),
    "g037a": ("[shy, shrugging]……おれは、パスするだけ。", "A quiet little boy shrugs shyly and answers modestly, hiding how happy he is. Soft, warm, small.", _C, 42), "g037b": ("[small, shy smile]……<soft>おれは、パスするだけ。</soft>", "A quiet little boy shrugs shyly and answers modestly, hiding how happy he is. Soft, warm, small.", _C, 42),
    "g038a": ("[deadpan, dry]決勝。……日曜日。……相手は、王者だ。", "A dry old coach reads three facts from his notebook, the last one is terrible news. Flat, slow, serious.", _B, 68),
    # ---------------- mecz6, podanie6
    "g038b": ("[deadpan, dry]決勝。日曜日。相手は、王者だ。", "A dry old coach reads three facts from his notebook, the last one is terrible news. Flat, slow, serious.", _B, 68), "g038c": ("[deadpan, dry]決勝。日曜日。", "A dry old coach reads two facts from his notebook. Flat, slow, serious.", _B, 40), "g038d": ("[flat, serious]相手は、王者だ。", "A dry old coach reads terrible news from his notebook. Flat, slow, serious.", _B, 36),
    "g039a": ("[polite, disgusted]泥は……専門外でして。", "A very elegant, spoiled little prince looks at the mud with a faint smile. Silky, polite, slow, slightly disgusted.", _Y, 50),
    "g040a": ("[screaming, very fast]<fast>パドルズ対、チャンピオンズだーっ！！</fast>", "A tiny duckling announces a match like a professional sports commentator, deadly serious. Squeaky, very fast, out of breath.", _KA, 48),
    "g041a": ("[lecturing, patient]三引く、二は？", "A dry old coach asks his tiny pupils a very simple sum and waits for the answer. Flat, patient, slightly rising.", _B, 34),
    **{"c042" + k: ("[sad, small]……いち……。", "A little child gives the right answer to a sum, but it is sad news. Small, slow, disappointed, falling.", g, 24) for k, g in dict(a="p1", b="p2", c="p3").items()},
    "g045a": ("[quiet, cold order]……黒いほうを、止めなさい。", "An elegant little prince gives a quiet order without raising his voice. Smooth, light, polite, cold.", _Y, 48),
    "g046a": ("[shouting over a storm]<forceful>あと、十秒ーっ！！</forceful>", "A tiny duckling commentator screams over thunder and rain that time is running out. Squeaky, hoarse, desperate.", _KA, 32),
    "g046b": ("[shouting over a storm]<forceful>あと、じゅうびょうーっ！！</forceful>", "A tiny duckling commentator screams over thunder and rain that time is running out. Squeaky, desperate, clearly pronounced.", _KA, 34),
    "g047a": ("[shouting, full of trust]<forceful>赤い！！</forceful>", "A little boy jumps high into the storm and calls out, completely sure that his big brother will answer. Loud, bright, trusting.", _R, 20),
    "g048a": ("[through clenched teeth, in pain]<soft>……いと。</soft>", "A little boy is badly hurt but keeps his promise. One word pressed out through clenched teeth, almost without voice, trembling, determined.", _C, 26),
    "g048b": ("[gasping in pain]……っ、<emphasis>いと……っ。</emphasis>", "A little boy is badly hurt but keeps his promise. One word pressed out through clenched teeth, almost without voice, trembling, determined.", _C, 30),
    "g048c": ("<whisper>[straining, in pain]……いとっ……。</whisper>", "A little boy is badly hurt but keeps his promise. One word pressed out through clenched teeth, almost without voice, trembling, determined.", _C, 28),
    "g048d": ("[through clenched teeth, in pain]<soft>……糸……っ。</soft>", "A little boy is badly hurt but keeps his promise. One word pressed out through clenched teeth, almost without voice, trembling, determined.", _C, 26),
    "g048e": ("[gasping in pain]……っ、糸っ……。", "A little boy is badly hurt but keeps his promise. One word pressed out through clenched teeth, almost without voice, trembling, determined.", _C, 30),
    "g049a": ("[sobbing with joy, screaming]<forceful>二対一！！　パドルズの、勝ちーっ！！</forceful>", "A tiny duckling commentator bursts into tears of joy and screams the final score. Squeaky, voice breaking, ecstatic.", _KA, 58),
    "g050a": ("[laughing, breathless]兄ちゃん！　<emphasis>見た！？</emphasis>", "A little boy lying in the mud after the greatest goal of his life calls his big brother. Laughing, breathless, overjoyed.", _R, 34),
    "g051a": ("[weak, smiling through pain]……ああ。……見てた。", "A little boy hides terrible pain from his little brother and answers warmly. Soft, weak, short of breath, smiling.", _C, 42), "g051b": ("[hiding pain]<soft>……ああ。……見てた。</soft>", "A little boy hides terrible pain from his little brother and answers warmly. Soft, weak, short of breath, smiling.", _C, 42),
    # ---------------- jedno6, szalik6
    "g052a": ("[quieter than usual, heavy]サッカーは、禁止。……三か月。", "A dry old coach gives bad news to a small boy with a bandaged paw. Quieter than usual, slow, flat, sorry.", _B, 58),
    "g053a": ("[stubborn, instant]<fast>じゃあ、ぼくも、やらない！</fast>", "A little boy refuses immediately and proudly, out of pure loyalty. Loud, stubborn, quick.", _R, 36),
    "g054a": ("[polite, reluctant]王者のチームに、あきは……<emphasis>ひとつ。</emphasis>", "An elegant little prince makes a generous offer as if it were slightly beneath him. Silky, slow, polite.", _Y, 60),
    "g054b": ("[polite, reluctant]王者のチームに、空きは……<emphasis>ひとつ。</emphasis>", "An elegant little prince makes a generous offer as if it were slightly beneath him. Silky, slow, polite.", _Y, 62),  # „あき” kaną brzmiało jak jesień (秋)
    "g054c": ("[polite, reluctant]王者のチームに空きは、<emphasis>ひとつ。</emphasis>", "An elegant little prince makes a generous offer, but he does not like the news himself. Silky, slow, polite.", _Y, 60),
    "g055a": ("[small, confused]……ひとつ？", "A little boy repeats one word and slowly understands that two people do not fit into one place. Small, quiet, rising.", _R, 24),
    "g056a": ("[polite, turning to someone]その席は、あなたの……", "An elegant little prince calmly turns to the quiet boy to tell him the news. Silky, polite, level, not finished.", _Y, 46),
    "g057a": ("[instant, firm]<fast>こいつのだ。</fast>", "A quiet little boy interrupts before anyone can finish, giving away the thing he wanted most. Quick, firm, calm.", _C, 22), "g057b": ("[interrupting, firm]こいつのだ。", "A quiet little boy interrupts before anyone can finish, giving away the thing he wanted most. Quick, firm, calm.", _C, 24),
    "g058a": ("[stubborn, near tears, teeth clenched]やだ！　……ここが、うちだもん！", "A little boy holds on to his home with his teeth and refuses to leave. Loud, stubborn, on the verge of tears.", _R, 50),
    "g059a": ("[gentle, patient]おれたち、何を、描いた？", "A quiet little boy asks his crying little brother a question they both know the answer to. Very gentle, slow, warm.", _C, 48),
    "g060a": ("[sniffling]ぐすっ……<soft>チャンピオン。</soft>", "A crying little boy sniffles and answers in a tiny voice. Wet, small, reluctant.", _R, 40), "g060b": ("[tearful, tiny]……<soft>チャンピオン……。</soft>", "A crying little boy answers in a tiny voice. Wet, small, reluctant, trembling.", _R, 36),
    "g060c": ("[tearful, small voice]……チャンピオン。", "A crying little boy answers his big brother in a small voice. Tearful, reluctant, clearly pronounced.", _R, 38), "g060d": ("[sniffling, small voice]ぐすっ……。ちゃんぴおん。", "A crying little boy sniffles and answers his big brother in a small voice. Tearful, reluctant, clearly pronounced.", _R, 44),
    "g061a": ("[warm, proud]お前が、一番だ。……[firm, holding back tears]だから、行け。", "A quiet little boy sends his little brother away for his own good. Warm, proud, steady, holding back tears on the last word.", _C, 66),
    "g061b": ("[gentle, slow]おまえが……いちばんだ。……<soft>だから……いけ。</soft>", "A quiet little boy sends his little brother away for his own good. Warm, proud, steady, holding back tears on the last word.", _C, 76),
    "g062a": ("[crying, desperate]兄ちゃんも、いっしょじゃなきゃ、<forceful>やだ！</forceful>", "A little boy cries out from the bottom of his heart that he will not go alone. Loud, sobbing, desperate, voice cracking.", _R, 58),
    "g062b": ("[sobbing]にいちゃんも……いっしょじゃなきゃ、やだ！", "A little boy cries out from the bottom of his heart that he will not go alone. Sobbing, desperate, voice cracking, out of breath.", _R, 62),
    "g063a": ("[very soft, slow]これが、お前。……これが、おれ。", "A quiet little boy draws two lines on a tiny shirt and explains them to his crying little brother. Very soft, slow, tender.", _C, 66),
    "g063b": ("[tender, almost a whisper]<soft>これが、おまえ。……これが、おれ。</soft>", "A quiet little boy draws two lines on a tiny shirt and explains them to his crying little brother. Very soft, slow, tender.", _C, 66),
    "g064a": ("[soft, warm, slow]先に……跳べ。", "A quiet little boy repeats an old promise to his little brother, smiling through tears. Soft, slow, warm.", _C, 36), "g064b": ("[gentle, holding back tears]<soft>さきに、とべ。</soft>", "A quiet little boy repeats an old promise to his little brother, smiling through tears. Soft, slow, warm.", _C, 34),
    "g065a": ("[tiny, tearful]<soft>……兄ちゃん、いる？</soft>", "A crying little boy asks the only question that matters. Tiny, trembling, hopeful, rising.", _R, 38), "g065b": ("[tearful, hopeful]……にいちゃん……いる？", "A crying little boy asks the only question that matters. Tiny, trembling, hopeful, rising.", _R, 42),
    "g066a": ("[steady, quiet]……そこに、いる。", "A quiet little boy promises something with all his heart and his voice stays steady until the very last syllable. Soft, low, warm.", _C, 36),
    "g066b": ("[soft, holding back tears]……そこに……<soft>いる。</soft>", "A quiet little boy promises something with all his heart and his voice stays steady until the very last syllable. Soft, low, warm.", _C, 42),
    # ---------------- nikt6, komin6
    "g067a": ("[shouting with complete trust]<forceful>赤い！！</forceful>", "A young man jumps high into the light of a stadium and calls out, completely sure that someone will answer. Loud, clear, joyful.", _K, 22), "g067b": ("[calling out with a full chest]<forceful>あかーい！！</forceful>", "A young man jumps high into the light of a stadium and calls out, completely sure that someone will answer. Loud, clear, joyful.", _K, 26),
    "g068a": ("[quiet, empty]跳んだ。……[very quiet]兄さんは、来なかった。", "A cool young man remembers the worst moment of his life without blaming anyone. Low, slow, quiet, empty, honest.", _K, 68),
    "g068b": ("[quiet, empty]とんだ。……<soft>兄さんは……こなかった。</soft>", "A cool young man remembers the worst moment of his life without blaming anyone. Low, slow, quiet, empty, honest.", _K, 74),
    "g068c": ("[flat, tired]跳んだ。……[barely audible]兄さんは……来なかった。", "A cool young man says one sentence that still hurts after all these years. Low, flat, slow, his voice sinks at the end.", _K, 72),
    "g069a": ("[soft, simple]いま、いるよ。", "A tiny child says something simple and comforting. Soft, warm, certain, smiling.", _P, 28),
    "g070a": ("[caught crying, sniffling]ぐすっ……えっ、なに？", "A huge, tough man has been secretly crying and pretends that he was not. Deep, wet, startled, rising.", _G, 34), "g070b": ("[startled, wet voice]……えっ、なに？", "A huge, tough man has been secretly crying and pretends that he was not. Deep, wet, startled, rising.", _G, 30),
    "g070c": ("[startled, deep wet voice]え？　なに？", "A huge, tough man has been secretly crying and pretends that he was not. Deep, low, startled, rising.", _G, 30),
    **{"c071" + k: ("[too quick, guilty]<fast>何でもない。</fast>", "A serious man hides something behind his back and answers much too quickly. Flat, short, guilty.", g, 24) for k, g in dict(d=_D, b=_B).items()},
    # ---------------- druga_strona, miski6, trening6, kaluze6
    "g072a": ("[polite, calling up]すみませーん。……[curious, gentle]なんで、来なかったの？", "A tiny child politely greets a dangerous stranger on a roof and asks him the hardest question. Innocent, clear, kind.", _P, 66),
    "g073a": ("[gruff, quiet]……もう、寝ろ。……二番。", "A quiet young man sends a small child to bed. Low, gruff, short, kind underneath.", _S, 42),
    "g074a": ("[very quiet, honest]向かってた。……ずっとな。", "A quiet young man says one true sentence that he has never told anyone. Low, slow, honest, almost to himself.", _S, 50), "g074b": ("[low, slow, to himself]……向かってた。……<soft>ずっと、な。</soft>", "A quiet young man says one true sentence that he has never told anyone. Low, slow, honest, almost to himself.", _S, 54),
    "g075a": ("[alone, quiet, resolute]おいつく。……約束だ。", "A little boy is alone in an empty home and makes a promise to a drawing on the wall. Quiet, trembling, then firm, holding back tears.", _C, 58),
    "g075b": ("[whispering to himself, tearful]<soft>追いつく。</soft>……<emphasis>約束だ。</emphasis>", "A little boy is alone in an empty home and makes a promise to a drawing on the wall. Quiet, trembling, then firm, holding back tears.", _C, 62),
    "g075c": ("[small, determined]おいつく。……[firm, voice trembling]やくそくだ。", "A lonely little boy promises his brother, who is already far away, that he will catch up with him. Small, brave, trembling.", _C, 60),
    "g076a": ("[counting steps, proud]いっぽ！　……ぼくと、いっしょ！", "A tiny child sees that someone else also began with a single step. Bright, happy, moved.", _P, 42),
    "g076b": ("[counting steps, proud]一歩！　ぼくと、いっしょ！", "A tiny child sees that someone else also began with a single step. Bright, happy, moved.", _P, 44),
    "g077a": ("[tired, smiling]点、決めたい、やつ？", "A quiet little boy asks his hopeless team who would like to score a goal. Warm, tired, smiling, rising at the end.", _C, 40),
    "g078a": ("[confused, then screaming]七番、ゴールは、ゼロ！　……パスは……<forceful>全部だーっ！！</forceful>", "An overexcited sports commentator reads strange statistics and then realizes how amazing they are. Hoarse, ecstatic.", _Q, 72),
    "g077b": ("[tired, smiling]てん、決めたいやつ？", "A quiet little boy asks his hopeless team who would like to score a goal. Warm, tired, smiling, rising at the end.", _C, 40),
    "g078b": ("[hoarse, confused, fast]七番、ゴールは、ゼロ！", "An overexcited sports commentator reads very strange statistics and cannot believe them. Hoarse, fast, breathless.", _Q, 46), "g078c": ("[ecstatic, screaming]パスは……<forceful>全部だーっ！！</forceful>", "An overexcited sports commentator suddenly realizes how amazing a player is. Hoarse, ecstatic, screaming.", _Q, 48),
    "g078d": ("[hoarse, very fast]<fast>七番、ゴールはゼロ！</fast>", "An overexcited sports commentator reads very strange statistics and cannot believe them. Hoarse, very fast, breathless.", _Q, 36), "g078e": ("[screaming, ecstatic]<fast>パスは、</fast><forceful>全部だーっ！！</forceful>", "An overexcited sports commentator suddenly realizes how amazing a player is. Hoarse, ecstatic, screaming.", _Q, 38),
    "g079a": ("[deadpan]……十人しか、いないけど。", "A tired referee counts the players and states a problem. Flat, dry, slightly embarrassed.", _SE, 50),
    "g080a": ("[calm, flat]十一番は、留守だ。", "A quiet young man answers the referee as if it were the most normal thing in the world. Low, calm, short, proud.", _S, 42),
    # ---------------- razem6, prawda6, notes6
    "g081a": ("[excited, guessing]十一番に、勝つためだ！", "A tiny child is sure that he has guessed the secret. Bright, quick, proud.", _P, 46),
    "g082a": ("[soft, low]違う。……もう一度、いっしょに、やるためだ。", "A quiet young man corrects a child and admits what he has been longing for all these years. Low, soft, slow, warm.", _S, 72),
    "g082b": ("[low, honest]ちがう。……もういちど……いっしょに、やるためだ。", "A quiet young man corrects a child and admits what he has been longing for all these years. Low, soft, slow, warm.", _S, 78),
    "g083a": ("[serious, quiet]あの席の話は、しないのか。", "An elegant champion asks a serious question, for once without a smile. Smooth, low, quiet.", _D, 50),
    "g084a": ("[hard, short]……しない。", "A quiet young man closes the subject with one word. Low, hard, final.", _S, 22),
    "g085a": ("[polite, offering a gift]席は、ひとつ。……<emphasis>あなた</emphasis>のです。", "An elegant little prince brings great news and finds it perfectly natural. Silky, polite, slow, clear.", _Y, 60),
    "g086a": ("[stunned, tiny]……おれの？", "A quiet little boy cannot believe that someone chose him. Tiny, breathless, hopeful, rising.", _C, 24),
    "g086b": ("[stunned, tiny]え……？　……おれの？", "A quiet little boy cannot believe that someone chose him. Tiny, breathless, hopeful, rising.", _C, 44),
    "g087a": ("[sincere, without a smile]シュートは、誰でも打てる。……あのパスは、<emphasis>君だけだ。</emphasis>", "An elegant little prince is completely sincere for the first time. Quiet, clear, respectful, slow.", _Y, 82),
    "g087b": ("[sincere, without a smile]シュートは誰でも打てる。あのパスは、<emphasis>君だけだ。</emphasis>", "An elegant little prince is completely sincere for the first time. Quiet, clear, respectful, natural pace.", _Y, 88),  # z „……” aktor nie zdążał z końcem zdania, więc całe bez niej i w dwóch kawałkach
    "g087c": ("[sincere, without a smile]シュートは誰でも打てる。", "An elegant little prince is completely sincere for the first time. Quiet, clear, respectful, natural pace.", _Y, 44), "g087d": ("[sincere, quiet]あのパスは、<emphasis>君だけだ。</emphasis>", "An elegant little prince is completely sincere for the first time. Quiet, clear, respectful, natural pace.", _Y, 42),
    "g088a": ("[quiet, sad smile]……あいつを、取って。……点、決めるから。", "A quiet little boy looks at the thing he wants most and gives it away to his little brother. Soft, slow, sad, smiling.", _C, 62),
    "g088b": ("[soft, letting go]<soft>……あいつを、とって。</soft>……てん、きめるから。", "A quiet little boy looks at the thing he wants most and gives it away to his little brother. Soft, slow, sad, smiling.", _C, 66),
    "g089a": ("[shocked]<emphasis>おにいさんの、</emphasis>席だったの！？", "A tiny child suddenly understands an enormous secret. Shocked, loud, high, rising.", _P, 44),
    "g090a": ("[dry, admitting it]……ノートも、な。", "A dry old coach admits a secret kindness without looking at anyone. Low, flat, short, embarrassed.", _B, 32),
    "g091a": ("[delighted]伝書バトだ！", "A tiny child is delighted with his own discovery. Bright, quick, laughing.", _P, 28),
    "g091b": ("[delighted]でんしょばとだ！", "A tiny child is delighted with his own discovery. Bright, laughing, clearly pronounced.", _P, 30),
    "g092a": ("[offended, dry]……監督だ。", "A dry old coach is offended and corrects a child with one word. Flat, grumpy, short.", _B, 26),
    "g093a": ("[very quiet, gentle, shrugging]……俺は、パスするだけだ。", "A quiet young man shrugs, and it is the greatest confession of love in the whole story. Low, soft, slow, modest, warm.", _S, 56),
    "g093b": ("[soft, low]<soft>……おれは……パスする、だけだ。</soft>", "A quiet young man shrugs, and it is the greatest confession of love in the whole story. Low, soft, slow, modest, warm.", _S, 62),
    "g093c": ("[low, almost a smile]……俺は……<soft>パスするだけだ。</soft>", "A quiet young man says a modest sentence that hides years of love for his little brother. Low, soft, slow, warm.", _S, 60),
    # ---------------- sekret6, szatnia6, tunel6, gwizdek6
    "g094a": ("[running away, shouting]<forceful>言ってくるーっ！！</forceful>", "A tiny child runs off to tell the biggest secret in the world. Loud, excited, unstoppable.", _P, 28),
    "g095a": ("[low, stopping him]言うな。……あいつ、わざと、負ける。", "A quiet young man stops a child and explains why the secret must stay a secret. Low, calm, a hidden tenderness.", _S, 60),
    "g096a": ("[quiet, honest]明日は……本物の、十一番が、見たい。", "A quiet young man asks for something for himself for the first time in his life. Low, slow, soft, longing.", _S, 76),
    "g096b": ("[soft, longing]あしたは……ほんものの、じゅういちばんが、見たい。", "A quiet young man asks for something for himself for the first time in his life. Low, slow, soft, longing.", _S, 78),
    "g097a": ("[muffled, excited]……屋根つきの、いちだ！", "A tiny child holds his beak shut with both hands, but the secret slips out. Excited, squeezed, bright.", _P, 40),
    "g098a": ("[stunned, voice almost breaking]……あいつ……覚えてるのか。", "A quiet young man hears that his little brother has not forgotten. Low, stunned, breathless, his voice almost breaks.", _S, 54),
    "g098b": ("[breathless, moved]<soft>……あいつ……おぼえてる、のか。</soft>", "A quiet young man hears that his little brother has not forgotten. Low, stunned, breathless, his voice almost breaks.", _S, 56),
    "g099a": ("[calm, decided]俺が、置いていった。……だから今日は、勝たせてやる。", "A cool young man has decided to lose on purpose as an apology. Low, calm, sad, determined.", _K, 80),
    "g099b": ("[quiet, sad, firm]俺が……置いていった。……だから、今日は……勝たせてやる。", "A cool young man has decided to lose on purpose as an apology. Low, calm, sad, determined.", _K, 88),
    "g100a": ("[worried, hushed]二番？　……だいじょうぶか？", "A huge, tough man worries about the smallest member of his team. Deep, gentle, worried, rising.", _G, 44),
    "g100b": ("[worried, hushed]二番？　だいじょうぶか？", "A huge, tough man worries about the smallest member of his team. Deep, gentle, worried, rising.", _G, 44), "g100c": ("[worried, gentle]だいじょうぶか？", "A huge, tough man worries about the smallest member of his team. Deep, gentle, worried, rising.", _G, 30),
    "g101a": ("[mouth shut, about to burst]<emphasis>んむーーーっ！！</emphasis>", "A tiny child keeps his mouth shut with both hands and is about to explode with a secret. A loud muffled hum.", _P, 28), "g101b": ("[humming with closed mouth, straining]んんーーーっ！！", "A tiny child keeps his mouth shut with both hands and is about to explode with a secret. A loud muffled hum.", _P, 28),
    "g102a": ("[building up, then screaming]決勝の相手は……<forceful>パドルズーっ！！</forceful>", "An overexcited sports commentator announces the most surprising finalist in history. Hoarse, breathless, ecstatic.", _Q, 58),
    "g102b": ("[building up, then screaming]決勝の相手は、<forceful>パドルズ！！</forceful>", "An overexcited sports commentator announces the most surprising finalist in history. Hoarse, breathless, ecstatic.", _Q, 56),
    "g103a": ("[polite, counting, confused]十名。……こちらも、十名？", "A polite office clerk counts two teams and finds the same strange number twice. Soft, flat, puzzled at the end.", _U, 56),
    "g104a": ("[shouting, desperate]十一番！　あの席は、<emphasis>おにいさんの</emphasis>席だったの！！", "A tiny child can no longer keep the secret and shouts it across the whole pitch. Loud, desperate, tearful, urgent.", _P, 78),
})

# ------------------------------------------------------------------ wybrane podejścia; stałe przeróbki postaci
_MA, _KM, _GO, _GB, _NA, _SD = dict(gardlo=1.06), dict(gardlo=1.05), dict(ton=0.84, gardlo=0.86), dict(ton=0.95), dict(ton=0.90, gardlo=0.95), dict(tempo=1.12)
_CZ, _RU, _NI, _KC, _SP = dict(ton=1.06, gardlo=1.10), dict(ton=1.10, gardlo=1.12), dict(ton=1.08, gardlo=1.05), dict(ton=1.10, gardlo=1.20), dict(ton=0.92, gardlo=0.88, chrypa=0.15)  # dzieci mają krótsze gardła; Siódemka gra bez przeróbek
_NIC = lambda u: 1.06 * float(np.interp(u, [0.25, 0.30, 0.85], [1.14, 1.04, 0.78]))  # 糸 „nić” opada po pierwszej sylabie; śpiewane równo brzmi jak nazwisko 伊藤
_J = lambda k, **w: dict(k, **w)  # dodatki tego odcinka: szept=ile szeptu w głosie, tlum=górna granica (Hz) dla zatkanego dzioba, atak=próg ostrego początku, ciach=urwane po tylu sekundach
G.WYBRANE.clear(); G.WYBRANE.update(
    g001=K("g001a/004", db=-16, pauzy=(0.5,)), g002=K("g002a/002", db=-15, **_MA), g004=K("g004a/001", db=-16.5, pauzy=(0.48,)), g005=_J(K(("g005f/003", 1.53, 2.394, 0, 0), db=-18.5, tempo=0.673, ton=0.92, gardlo=0.95), szept=0.2), g006=K("g006a/002", db=-17.5, **_MA), g007=K("g007a/004", db=-17.5, **_NA),
    g008=K("g008a/001", db=-17.5, **_MA), g009=K("g009a/002", db=-16.5), g010=K("g010a/003", db=-17.5, **_MA), g011=K("g011b/005", db=-18, pauzy=(0.55,0.42), luz=True), g012=K(("g012c/001", 0.003, 1.204, 0, 0.22), ("g012e/004", 0.0, 1.222, 0, 0), db=-14.5, tempo=0.944, **_SP), g013=K("g013a/004", db=-14, **_RU),
    g014=K("g014a/002", db=-17, pauzy=(0.4,)), g015=K("g015a/004", db=-15, pauzy=(None,0.15), **_CZ), g016=K("g016a/004", db=-16.5, pauzy=(None,0.35), **_GB), g017=K("g017a/002", db=-16.5, pauzy=(0.25,), **_GB), g018=K("g018a/002", db=-15.5, **_RU), g019=K("g019a/004", db=-16.5, pauzy=(0.2,), **_GB),
    g020=K("g020a/003", db=-17, pauzy=(0.35,), **_CZ), g021=_J(K("g021a/001", db=-16, **_RU), tlum=3200), g022=K("g022c/002", db=-17, pauzy=(0.45,), **_CZ), g023=K("g023b/002", db=-16.5, pauzy=(0.4,), **_RU), g024=K("g024a/002", db=-17, pauzy=(0.25,), **_CZ), g025=K("g025a/003", db=-16, pauzy=(0.25,), **_RU),
    g026=K("g026b/002", db=-18, **_CZ), g028=K("g028a/003", db=-17.5, pauzy=(0.3,), tempo=0.94, **_RU), g029=K("g029a/003", db=-17.5, pauzy=(0.45,), **_CZ), g030=K("g030a/002", db=-13.5, **_RU), g031=_J(K("g031a/008", db=-13, ton=_NIC, gardlo=1.10), atak=0.2), g032=K("g030a/007", db=-13.5, **_RU),
    g033=_J(K("g031a/004", db=-13, **_CZ), atak=0.2), g036=K("g036a/002", db=-14.5, **_RU), g037=K("g037a/004", db=-17, pauzy=(0.24,), tempo=0.984, **_CZ), g038=K("g038b/003", db=-16.5, pauzy=(0.2,0.2,0.13), **_GB), g039=K("g039a/001", db=-16.5, pauzy=(0.25,), **_NI), g040=K("g040a/002", db=-14, **_KC),
    g041=K("g041a/004", db=-16.5, **_GB), g043=K("g030b/003", db=-13.5, **_RU), g044=_J(K("g031a/007", db=-13, **_CZ), atak=0.2), g045=K("g045a/002", db=-17, **_NI), g046=K("g046b/005", db=-13, tempo=0.98, **_KC), g047=K("g047a/004", db=-13, **_RU),
    g048=_J(K(("g048e/007", 0.009, 0.469, -7, 0.1), ("g048e/004", 0.765, 1.135, 0, 0), db=-18, **_CZ), szept=0.3), g049=K("g049a/001", db=-13, pauzy=(0.15,), **_KC), g050=K("g050a/003", db=-14.5, pauzy=(0.15,), **_RU), g051=K("g051b/004", db=-18, pauzy=(0.42,), **_CZ), g052=K("g052a/003", db=-17, pauzy=(None,None,0.33), tempo=0.97, **_GB), g053=K("g053a/003", db=-14.5, **_RU),
    g054=K("g054b/006", db=-16.5, pauzy=(None,0.34), **_NI), g055=K("g055a/002", db=-17.5, tempo=0.988, **_RU), g056=_J(K("g056a/001", db=-16.5, pauzy=(0.15,), **_NI), ciach=1.17), g057=K("g057b/001", db=-15.5, **_CZ), g058=K("g058a/002", db=-15, pauzy=(0.3,), tempo=0.988, **_RU), g059=K("g059a/001", db=-17.5, pauzy=(0.25,), **_CZ),
    g060=K(("g060d/001", 0.006, 0.296, -9, 0.55), ("g060d/002", 1.07, 1.732, 0, 0), db=-18, **_RU), g061=K("g061b/003", db=-17, pauzy=(0.5,), **_CZ), g062=K("g062b/005", db=-14.5, tempo=0.963, **_RU), g063=K("g063a/002", db=-18, pauzy=(0.45,), tempo=0.969, **_CZ), g064=K("g064b/007", db=-17.5, pauzy=(0.4,), tempo=1.05, **_CZ), g065=K("g065b/003", db=-18.5, pauzy=(0.29,), **_RU),
    g066=K("g066b/003", db=-17.5, pauzy=(None,0.35), **_CZ), g067=K("g067b/005", db=-13), g068=K("g068b/005", db=-18, pauzy=(0.55,0.3), tempo=0.995, luz=True), g069=K("g069a/004", db=-17, **_MA), g070=K("g070b/004", db=-16, **_GO), g072=K("g072a/004", db=-16.5, pauzy=(0.44,), **_MA),
    g073=K("g073a/004", db=-16.5, pauzy=(0.25,)), g074=K("g074b/007", db=-17.5, pauzy=(None,0.36), tempo=0.99, luz=True), g075=K("g075b/006", db=-17.5, pauzy=(0.6,), **_CZ), g076=K("g076b/004", db=-15.5, pauzy=(None,0.4), **_MA), g077=K("g077b/001", db=-16.5, tempo=0.972, **_CZ), g078=K(("g078d/002", 0.004, 1.402, 0, 0.1), ("g078e/002", 0.005, 1.419, 0, 0), db=-13.5, **_KM),
    g079=K("g079a/001", db=-16.5, pauzy=(0.25,), tempo=1.12), g080=K("g080a/003", db=-16.5), g081=K("g081a/002", db=-15.5, **_MA), g082=K("g082a/003", db=-17.5, pauzy=(0.44,)), g083=K("g083a/004", db=-17), g084=K("g084a/003", db=-16.5),
    g085=K("g085a/004", db=-16.5, pauzy=(0.42,), **_NI), g086=K("g086b/003", db=-18, pauzy=(0.18,), **_CZ), g087=K("g087b/005", db=-17, pauzy=(0.22,), tempo=0.92, **_NI), g088=K("g088a/008", db=-18, pauzy=(None,None,0.42), tempo=0.994, **_CZ), g089=K("g089a/004", db=-14.5, **_MA), g090=K("g090a/001", db=-17, **_GB),
    g091=K("g091a/004", db=-15, **_MA), g092=K("g092a/002", db=-16.5, **_GB), g093=K("g093b/007", db=-18, pauzy=(0.42,)), g094=K("g094a/002", db=-14, tempo=0.986, **_MA), g095=K("g095a/003", db=-16.5, pauzy=(0.3,0.12), tempo=0.949), g096=K("g096a/004", db=-17.5, pauzy=(0.45,)),
    g097=_J(K("g097a/002", db=-16, tempo=0.99, **_MA), tlum=1800), g098=K("g098b/007", db=-18.5, pauzy=(0.42,), luz=True), g099=K("g099a/001", db=-17.5, pauzy=(None,0.43)), g100=K("g100b/004", db=-17, pauzy=(0.25,), tempo=0.99, **_GO), g101=_J(K("g101a/002", db=-14.5, **_MA), tlum=1300), g102=K("g102b/003", db=-13.5, pauzy=(0.2,), **_KM),
    g103=K("g103a/002", db=-16.5, pauzy=(0.3,), tempo=0.954), g104=_J(K("g104a/001", db=-13.5, pauzy=(0.15,), **_MA), ciach=2.02),
)
def _T(f, kto, od, do, roz, inaczej=""):  # trybuny: „a1” = głos a, podejście 1; pierwszych pięć prowadzi tłum, każdy trochę inny i kiedy indziej (roz: w ilu sekundach zaczynają wszyscy), „inaczej”: te same głosy jeszcze raz, wyżej albo niżej
    L = [(k, 1 + 0.02 * (n % 3 - 1), 1 + 0.03 * (n * 2 % 3 - 1)) for n, k in enumerate(kto.split())] + [(k, *((0.90, 0.94) if n % 2 else (1.11, 1.08))) for n, k in enumerate(inaczej.split())]; N = len(L)
    return [("%s%s/00%s" % (f, k[0], k[1]), -13.5 if n < 5 else -18, od + (do - od) * (n * 11 % N) / (N - 1), ton, gardlo, roz * (n * 7 % N) / (N - 1)) for n, (k, ton, gardlo) in enumerate(L)]


CHOR = dict(  # kwestia → [(podejście, dB, strona, ton, gardło, spóźnienie w sekundach), …]
    g003=[("c003l/002", -16, -0.6, 1.0, 1.0, 0.0), ("c003b/003", -16, 0.75, 0.95, 1.0, 0.02), ("c003u/003", -17, -0.35, 1.0, 1.0, 0.03), ("c003m/002", -18, -0.8, 1.0, 1.0, 0.018), ("c003p/003", -19, 0.10, 1.0, 1.06, 0.01), ("c003g/001", -23, 0.55, 0.84, 0.86, 0.01), ("c003d/004", -23, 0.35, 1.0, 1.0, 0.03)],
    g027=[("c027r/003", -16, -0.25, 1.10, 1.12, 0.0), ("c027c/002", -16.5, 0.25, 1.06, 1.10, 0.03)], g071=[("c071d/002", -16.5, -0.3, 1.0, 1.0, 0.0), ("c071b/002", -16.5, 0.3, 0.95, 1.0, 0.02)],
    g042=[("c042a/002", -17, -0.6, 0.95, 0.95, 0.0), ("c042b/001", -20, 0.05, 1.0, 1.05, 0.05), ("c042b/002", -20, 0.2, 1.04, 1.08, 0.08), ("c042b/004", -19, 0.35, 0.97, 1.02, 0.03), ("c042c/004", -18, 0.75, 1.05, 1.1, 0.10)],  # mamut, trzy głowy szczeniaka, ośmiorniczka
    g034=_T("c034", "c2 a2 d1 g2 e1 b1 g1 d2 h1 f1 e2 c1 a1 b2 h2 f2 a3 c3 e3 b3 g3 d3 h3 f3", -0.95, -0.15, 0.03), g035=_T("c035", "k2 n2 p2 k1 i1 o1 j2 p1 i2 j1 o2 o3 i3 l3 p3 j3", 0.15, 0.95, 0.015, "k2 n2 p2 k1 o1 i1"))
CHOR_RAZEM = dict(g003=0.25, g034=0.20, g035=0.19)  # pierwsza samogłoska u każdego tak samo długa (s): „s”, „k” i „t” padają razem i w tłumie słychać słowo
CHOR_DL, CHOR_DB, CHOR_PAUZY = dict(g003=0.73, g034=0.755, g035=0.82), dict(g042=-17.5, g071=-16.5), dict(g042=(0.09,))  # razem urywają (s); głośność całego chóru; przerwy w środku słowa jak w K(pauzy=…)
_charakter, _lagodnie, _zagraj, _na_strony = G.charakter, G.lagodnie, G.zagraj, G.na_strony
G.WYSOCY = G.WYSOCY + ("komentator", "rudy", "czarny", "mlody_nine", "kaczorek")
_OD = {q["id"]: q["od"] for q in S.GLOSY}; _CISZA = {i: min([a - f for a, *_ in S.CISZA if a > f] or [10 ** 6]) for i, f in _OD.items()}  # ile klatek po początku kwestii zapada zapisana w planie cisza: pogłos musi wtedy zgasnąć
_ECHO = [S.ZD[k] - _OD["g067"] for k in ("echo1", "echo2")]  # „赤い！！” dorosłego kotka wraca z pustych trybun dwa razy
G.SALA.clear(); G.SALA.update(  # pogłos miejsca: otwarte pole i ogród prawie bez, karton krótki i ciasny, pusty stadion i tunel długo
    lampa6=(0.06, 1.3), tytul6=(0.14, 1.4), **{k: (0.03, 0.8) for k in ("dach6", "komin6", "druga_strona", "razem6", "notes6", "sekret6", "mecz6", "trening6")}, **{k: (0.02, 0.6) for k in ("bloto6", "trener6", "koszulki6", "kartka6", "prawda6", "szalik6", "sam6")}, **{k: (0.10, 0.2) for k in ("karton6", "jedno6", "miski6")},
    **{k: (0.04, 0.9) for k in ("polnoc6", "droga6", "podanie6", "kaluze6")}, nikt6=(0.30, 2.6), szatnia6=(0.10, 0.7), tunel6=(0.14, 1.2), gwizdek6=(0.06, 1.2), koniec6=(0.06, 1.2))


def charakter(kto, x):  # komentator i sędzia jak w odcinku 4, nowi tutaj, reszta jak w odcinku 3
    if kto not in _PASMA: return _charakter(kto, x)
    dol, prog, st, *pasma = _PASMA[kto]; x = sosfilt(butter(2, dol, "high", fs=R, output="sos"), x); x = x / np.abs(x).max(); x = np.tanh(1.5 * x) if kto == "szop" else x; return W.eq(W.scisnij(x, prog, st), *pasma)


_PASMA = dict(komentator=(190, 0.22, 2.6, (900, 2200, 2), (2600, 6500, 3)), sedzia=(80, 0.2, 2.5, (1500, 4500, 3)), siodemka=(60, 0.2, 2.4, (90, 220, 2), (2000, 5200, 3.5)), czarny=(130, 0.22, 2.0, (220, 600, 1.5), (2400, 6000, 2.5)), rudy=(170, 0.22, 2.2, (2400, 6500, 3)),
              mlody_nine=(130, 0.22, 2.2, (250, 700, 1.5), (2400, 6500, 3)), kaczorek=(230, 0.22, 2.6, (900, 2200, 2), (2600, 6500, 3)), szop=(55, 0.2, 3, (90, 250, 4), (1000, 3000, 3)))


def lagodnie(kto, x):  # najważniejsze zdania (luz=True): bez ściskania, cicha sylaba zostaje cicha; tylko trochę ciepła i czytelności
    if kto not in ("siodemka", "czarny", "rudy"): return _lagodnie(kto, x)
    x = sosfilt(butter(2, dict(siodemka=60, czarny=130, rudy=170)[kto], "high", fs=R, output="sos"), x); return W.eq(x, *dict(siodemka=((90, 220, 2), (2000, 5200, 2.5)), czarny=((220, 600, 1.5), (2400, 6000, 2)), rudy=((2400, 6500, 2),))[kto])


def szept(x, ile, ziarno=3):  # jak w odcinku 5: ta sama wymowa bez strun głosowych, zmieszana z tym, co powiedział aktor
    n, h = 1024, 256; r = np.random.default_rng(ziarno); o = np.hanning(n + 1)[:n]; y = np.concatenate([np.zeros(n), x, np.zeros(n)]); K_ = (len(y) - n) // h; S_ = np.fft.rfft(np.stack([y[k * h:k * h + n] * o for k in range(K_)]), axis=1); c = np.fft.irfft(np.log(np.abs(S_) + 1e-7), axis=1); c[:, 84:-83] = 0
    E = np.exp(np.fft.rfft(c, axis=1).real) * np.interp(np.fft.rfftfreq(n, 1 / R), [0, 250, 700, 2500, 6000, 24000], [0.05, 0.12, 0.5, 1.3, 1.5, 0.8]); Z = np.fft.irfft(E * (r.normal(size=E.shape) + 1j * r.normal(size=E.shape)), axis=1) * o; w = np.zeros(len(y))
    for k in range(K_): w[k * h:k * h + n] += Z[k]
    w = w[n:n + len(x)]; return ile * w * 10 ** ((W.glosno(x) - W.glosno(w)) / 20) + (1 - ile) * x


def ostro(x, prog=0.22):  # krzyk równo z kopnięciem: zaczyna się tam, gdzie głos ma już siłę, bez rozbiegu i bez ciszy
    e = np.sqrt(np.convolve(x ** 2, np.ones(480) / 480, "same")); a = max(0, int(np.nonzero(e > prog * e.max())[0][0]) - int(0.006 * R)); return x[a:]


def bez_igiel(x):  # aktor Siódemki ma w „cz”, „ć” i „ts” pojedyncze trzaski (ułamek milisekundy, głośne jak samogłoska): zejdź z nimi do szumu obok
    a, b = int(0.004 * R), int(0.00035 * R); J = np.ones(2 * a + 1); J[a - b:a + b + 1] = 0; J /= J.sum(); ot = lambda y: np.sqrt(np.convolve(np.pad(y ** 2, a), J, "valid")) + 1e-6
    o = ot(x); szum = ot(sosfilt(butter(2, 2500, "high", fs=R, output="sos"), x)) > 0.6 * o; g = np.where(szum & (np.abs(x) > 4.5 * o) & (np.abs(x) > 0.05 * np.abs(x).max()), 3.2 * o / np.maximum(np.abs(x), 1e-6), 1.0)
    if g.min() == 1: return x
    return x * uniform_filter1d(-maximum_filter1d(-g, 2 * b + 1), b)


def zagraj(i):  # → gotowa kwestia mono, od pierwszej do ostatniej słyszalnej chwili
    if i in CHOR: return chor(i).mean(1)
    q = G.WYBRANE[i]; y = bez_igiel(_zagraj(i))
    if not any(q.get(k) for k in ("szept", "tlum", "atak", "ciach")): return y
    if q.get("szept"): y = szept(y, q["szept"])
    if q.get("tlum"): y = sosfilt(butter(3, q["tlum"], "low", fs=R, output="sos"), y) + 0.10 * y  # skrzydła na dziobie: tylko dół i trochę przecieku
    if q.get("atak"): y = ostro(y, q["atak"])
    if q.get("ciach"): y = y[:int(q["ciach"] * R)]
    y = W.brzegi(y, 0.002 if q.get("atak") else 0.004, 0.008 if q.get("ciach") else 0.02); return y * 10 ** ((q["db"] - W.glosno(y)) / 20)


def zwarcie(x, syk=False):  # koniec pierwszej samogłoski (próbka): przy „k” i „t” najciszej, przy „s” najmniej dołu (poniżej 1,2 kHz)
    y, n, a, b = (sosfilt(butter(4, 1200, "low", fs=R, output="sos"), x[::-1])[::-1], 1440, 0.06, 0.36) if syk else (x, 720, 0.04, 0.33)
    e = np.sqrt(np.convolve(y ** 2, np.ones(n) / n, "same")); return int(a * R) + int(np.argmin(e[int(a * R):int(b * R)]))


@functools.lru_cache(None)
def chor(i):  # każdy swoim głosem, trochę kiedy indziej i skądinąd → stereo; głosy zrównane tym, kiedy naprawdę zaczynają
    w = np.zeros((4 * R, 2)); dl = 0
    for p, db, strona, ton, gardlo, po in CHOR[i]:
        if i in CHOR_RAZEM: x = W.wez(p); x = ostro(W.tnij(W.scisnij(x / np.abs(x).max(), 0.25, 2.2)), 0.12); z = zwarcie(x, i == "g003"); x = W.brzegi(W.psola(x, lambda u: CHOR_RAZEM[i] * R / z if u * len(x) < z else 1.0, ton, gardlo), 0.003, 0.05)
        else: x = G.ustaw_pauzy(W.wez(p), CHOR_PAUZY.get(i, ())); x = W.psola(x, 1.0, ton, gardlo) if (ton, gardlo) != (1, 1) else x; x = W.brzegi(ostro(W.tnij(W.scisnij(x / np.abs(x).max(), 0.25, 2.2)), 0.12), 0.003, 0.05)
        x = x * 10 ** ((db - W.glosno(x)) / 20); a = int(po * R); w[a:a + len(x)] += _na_strony(x, strona); dl = max(dl, a + len(x))
    dl = min(dl, int(CHOR_DL[i] * R)) if i in CHOR_DL else dl; w = w[:dl]; n = int(0.07 * R); w[-n:] *= np.linspace(1, 0, n)[:, None]; return w * 10 ** ((CHOR_DB.get(i, -13.5) - W.glosno(w.mean(1))) / 20)


def skladaj():  # kwestie w miejscach ze scenariusza; pogłos gaśnie przed zapisaną ciszą, a trybuny i echo pustego stadionu mają swoje
    from muzyka_instrumenty import poglos
    wy = np.zeros((G.N, 2)); J = {}
    for q in S.GLOSY:
        i, f = q["id"], q["od"]; y = zagraj(i); sala = CHOR_SALA.get(i) or (G.WYBRANE[i]["sala"] if i in G.WYBRANE else None) or G.SALA[S.gdzie(f)[0]]; s = chor(i) if i in CHOR else _na_strony(y, G.WYBRANE[i]["strona"]); s = np.concatenate([s, np.zeros((int(sala[1] * R), 2))])
        if i == "g067":  # dwa razy z pustych trybun, za każdym razem dalej, ciszej i ciemniej
            for k, db, strona, gora in ((_ECHO[0], -9, -0.55, 2300), (_ECHO[1], -16, 0.55, 1300)): c = sosfilt(butter(3, gora, "low", fs=R, output="sos"), y); a = G.P(k); c = c[:max(0, len(s) - a)]; s[a:a + len(c)] += _na_strony(c, strona) * 10 ** (db / 20)
        s = s + poglos(s, *sala); kon = G.P(_CISZA[i])
        if len(s) > kon: n = min(kon, int(0.22 * R)); s = s[:kon].copy(); s[-n:] *= (np.linspace(1, 0, n) ** 1.5)[:, None]
        p = G.P(f); s = s[:max(0, G.N - p)]; wy[p:p + len(s)] += s; such = np.zeros(G.N); such[p:p + len(y)] = y[:G.N - p]
        e = np.array([math.sqrt((such[k * 1600:(k + 1) * 1600] ** 2).mean()) for k in range(S.N)]); k = np.nonzero(e > 0.02 * e.max())[0]; a, b = int(k[0]), int(k[-1]); J[i] = dict(kto=q["kto"], od=a, do=b, glosnosc=[round(float(v / e.max()), 3) for v in e[a:b + 1]])
        if len(y) > G.P(q["do"] - f): print("  UWAGA %s: głos trwa %.1f klatki, w scenariuszu %d" % (i, len(y) / R * KL, q["do"] - f))
    return wy, J


CHOR_SALA = {k: (0.34, 2.2) for k in ("g034", "g035")}
G.charakter, G.lagodnie, G.zagraj, G.skladaj = charakter, lagodnie, zagraj, skladaj


def dlugosci():
    D = {q["id"]: math.ceil(len(zagraj(q["id"])) / R * KL) for q in S.GLOSY if q["id"] in G.WYBRANE or q["id"] in CHOR}; print("NAGRANE = dict(" + ", ".join("%s=%d" % q for q in D.items()) + ")"); print("razem %.1f s mowy, %d kwestii" % (sum(D.values()) / KL, len(D)))
    for i, d in D.items():
        if d > S.DL[i]: print("  %s: %d klatek, w scenariuszu %d" % (i, d, S.DL[i]))
    return D


_IMIE = dict(siodemka="SIÓDEMKA", pingwin="MAŁY", kotek="KOTEK", goryl="GORYL", golab="TRENER GOŁĄB", urzednik="URZĘDNIK", dziewiatka="NINE", komentator="KOMENTATOR", narrator="NARRATOR", sedzia="SĘDZIA", szop="SZOP", rudy="RUDY KOCIAK (mały kotek)", czarny="CZARNY KOCIAK (mała Siódemka)",
             mlody_nine="MŁODY NINE", kaczorek="KACZOREK KOMENTATOR", druzyna="CAŁA DRUŻYNA", bracia="OBAJ BRACIA", puddles="THE PUDDLES", trybuny_a="TRYBUNY, LEWA POŁOWA", trybuny_b="TRYBUNY, PRAWA POŁOWA", nine_golab="NINE I GOŁĄB")


_SCENA = dict(lampa6="Podałeś. Ostatnia lampa, noc przed finałem. Siódemka staje obok kotka, mały mu macha.", tytul6="Tytuł: odcinek szósty.", dach6="Na dachu. Mały pyta, dlaczego kotek boi się brata.", bloto6="Dwa brązowe kociaki. Przeszłość: błoto, bramka z patyków, pięciu wielkich przeciwko dwóm.",
              trener6="Zza płotu. Gołąb widział, kto podawał, i bierze obu.", koszulki6="Jedynka z daszkiem. Dwie koszulki: 11 to „ty i ja”, 7 to jedynka z dachem.", kartka6="Wyrwana kartka z tajnym strzałem.", karton6="W kartonie. Bracia wymyślają nazwę: RED THREAD.", polnoc6="Północ. Pierwszy raz: rudy krzyczy RED, a czarny dopiero przy kopnięciu THREAD.",
              droga6="Do finału. Strzał przy każdym golu, krzyczą go już całe trybuny.", mecz6="Finał THE PUDDLES z młodzikami mistrzów.", podanie6="Ostatnie podanie. Dziesięć sekund, burza, skręcona łapa. Czarny i tak podaje.", jedno6="Jedno miejsce. Trzy miesiące bez piłki i jedno wolne miejsce u mistrzów.",
              szalik6="Pożegnanie. Jedenaście to „ty i ja”.", nikt6="Nikt nie odpowiedział. Pierwszy mecz kotka u mistrzów: krzyczy RED i nikt nie dokańcza.", komin6="Na dachu. Skoczyłem, a on nie przyszedł.", druga_strona="Po drugiej stronie dachu. Mały idzie zapytać Siódemkę wprost.", miski6="Dwie miski. Czarny zostaje sam i przysięga.",
              trening6="Jeden krok. Siódemka uczy się kopać od nowa.", kaluze6="Zero goli. Drużyna, w której strzelają wszyscy oprócz kapitana.", razem6="Po co to wszystko. Nine pyta o tamto miejsce.", prawda6="Prawda. Miejsce u mistrzów było dla czarnego. Oddał je bratu.", notes6="Mały już wie. Kartkę z notesu też podłożył gołąb.",
              sekret6="Nie mów mu. Bo da mi wygrać.", szatnia6="Przed meczem. Kotek też postanowił przegrać dla brata.", tunel6="Tunel. Dwie drużyny po dziesięciu.", gwizdek6="Gwizdek. Mały nie wytrzymuje.", koniec6="Koniec.")


def posluchaj():  # rozmowy ułożone jak w filmie (przerwa między kwestiami najwyżej 1,2 s, bo akcji tu nie widać), dzwoneczek to nowa scena; MP3, opis scen z czasami i to samo z napisami jako MP4 (AAC, żeby grał telefon)
    f, nowe, skad, gdzie, wy, przed, sceny = 24, [], {}, S.gdzie, os.path.join(G.WY, "glosy_po_kolei"), None, []
    for q in S.GLOSY:
        sc = gdzie(q["od"])[0]; nowa = not sceny or sceny[-1][0] != sc; f += 0 if not przed else 54 if nowa else min(max(q["od"] - przed, 0), 36); przed = q["do"]
        if nowa: sceny.append((sc, f - 22))
        d = math.ceil(len(zagraj(q["id"])) / R * KL); nowe.append(dict(q, od=f, do=f + d)); skad[f] = q["od"]; f += d + (max(_ECHO) if q["id"] == "g067" else 0)
    S.GLOSY[:], S.N, S.gdzie, G.N = nowe, f + 40, lambda k: gdzie(skad[k]), (f + 40) * R // KL
    w = skladaj()[0]; w *= 10 ** ((-15 - W.glosno(w.mean(1))) / 20); s = np.arange(R) / R; ding = (np.sin(2 * np.pi * 1318.5 * s) + 0.5 * np.sin(2 * np.pi * 1975.5 * s)) * np.exp(-5.5 * s) * 0.05
    for _, k in sceny: a = max(0, G.P(k)); w[a:a + R] += ding[:len(w) - a, None]
    m = np.minimum(1, 0.85 / np.maximum(maximum_filter1d(np.abs(w).max(1), 481), 1e-9)); w *= uniform_filter1d(m, 241)[:, None]; os.makedirs(G.WY, exist_ok=True); wavfile.write(wy + ".wav", R, (np.clip(w, -1, 1) * 32767).astype(np.int16))
    ff = lambda *a: subprocess.run(["ffmpeg", "-v", "error", "-y", *a], cwd=G.WY, check=True, stdin=subprocess.DEVNULL); ff("-i", "glosy_po_kolei.wav", "-c:a", "libmp3lame", "-b:a", "192k", "-metadata", "title=Odcinek 6: same głosy", "glosy_po_kolei.mp3")
    mm = lambda k: "%d:%02d" % (max(0, k) // KL // 60, max(0, k) // KL % 60); czysty = lambda s, n=" ": (s or "„odcinek szósty”").replace("^", "").replace(" / ", n); L = ["ODCINEK 6 „THE LAST PASS”: same głosy, bez muzyki i efektów. Dzwoneczek to nowa scena; długie przerwy na akcję są skrócone do 1,2 s."]
    for n, (sc, k) in enumerate(sceny): L += ["", "%s  %d. %s" % (mm(k), n + 1, _SCENA[sc])] + ["      %s  %s  %s: %s" % (mm(q["od"]), q["id"], _IMIE[q["kto"]], czysty(q["en"])) for q in nowe if gdzie(skad[q["od"]])[0] == sc]
    open(wy + "_opis.txt", "w", encoding="utf-8-sig").write("\n".join(L) + "\n")
    czas = lambda k: "%d:%02d:%05.2f" % (max(0, k) // KL // 3600, max(0, k) // KL // 60 % 60, max(0, k) / KL % 60); A = ["[Script Info]", "PlayResX: 720", "PlayResY: 720", "WrapStyle: 0", "[V4+ Styles]", "Format: Name, Fontname, Fontsize, PrimaryColour, OutlineColour, Bold, Outline, Shadow, Alignment, MarginL, MarginR, MarginV"]
    A += ["Style: %s,%s,%d,%s,&H00301A10,%d,0,0,%d,40,40,%d" % s for s in (("scena", "Segoe UI", 24, "&H00B09880", 0, 8, 26), ("kto", "Segoe UI", 38, "&H0037C8FF", 1, 8, 170), ("en", "Segoe UI", 54, "&H00FFFFFF", 1, 5, 0), ("jp", "Yu Gothic", 28, "&H00D8B8A0", 0, 2, 130), ("gra", "Segoe UI", 24, "&H00D8B8A0", 0, 2, 44))] + ["[Events]", "Format: Layer, Start, End, Style, Text"]
    for (sc, k), (_, kon) in zip(sceny, sceny[1:] + [(None, S.N)]): A.append("Dialogue: 0,%s,%s,scena,%s" % (czas(k), czas(kon), _SCENA[sc]))
    for n, q in enumerate(nowe): kon = min(q["do"] + 18, nowe[n + 1]["od"] - 2 if n + 1 < len(nowe) else S.N); A += ["Dialogue: 0,%s,%s,%s,%s" % (czas(q["od"] - 2), czas(kon), s, x) for s, x in (("kto", "%s  ·  %s" % (q["id"], _IMIE[q["kto"]])), ("en", czysty(q["en"], "\\N")), ("jp", q["jp"]), ("gra", q["gra"]))]
    open(wy + ".ass", "w", encoding="utf-8-sig").write("\n".join(A)); ff("-f", "lavfi", "-i", "color=c=0x101A30:s=720x720:r=%d:d=%.3f" % (KL, S.N / KL), "-i", "glosy_po_kolei.wav", "-vf", "subtitles=glosy_po_kolei.ass", "-c:v", "libx264", "-preset", "veryfast", "-crf", "26", "-pix_fmt", "yuv420p", "-threads", "4", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", "glosy_po_kolei.mp4")
    os.remove(wy + ".ass"); os.remove(wy + ".wav"); print("%s.mp3 (.mp4, _opis.txt): %.1f s, %d kwestii, %d scen" % (wy, S.N / KL, len(nowe), len(sceny)))


def generuj(*a):  # jak w odcinku 3, ale trzy duże kodery opisów liczą wszystko naprzód i zwalniają pamięć (komputer dzielimy z Blenderem i resztą ekipy)
    import gc, onnxruntime as o
    ile = int(a[0]) if a and a[0].isdigit() else 6; F = [k for k in (list(a[1:] if a and a[0].isdigit() else a) or list(G.ROLE)) if not all(os.path.exists(os.path.join(G.POD, k, "%03d.wav" % z)) for z in range(1, ile + 1))]; zwykle = o.SessionOptions
    def oszczedne(): q = zwykle(); q.enable_cpu_mem_arena = q.enable_mem_pattern = False; return q
    o.SessionOptions = oszczedne; m = W.Mowca(4); o.SessionOptions = zwykle
    for k in F: t, gra, glos, _ = G.ROLE[k]; m.warunek("tekst", t.replace("？", "?").replace("！", "!").replace("　", " "), 128); m.warunek("gra", "Style: " + gra, 64); m.warunek("glos", "Voice: " + ("" if "/" in glos else G.OPIS[glos]), 64)
    for k in ("tekst", "gra", "glos"): del m.s[k]
    gc.collect(); W.generuj(F, ile, [m])


if __name__ == "__main__":
    {"generuj": lambda: generuj(*sys.argv[2:]), "czasy": lambda: G.main(True), "dlugosci": dlugosci, "posluchaj": posluchaj}.get("".join(sys.argv[1:2]), G.main)()
